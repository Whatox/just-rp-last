-- "gamemodes\\darkrp\\gamemode\\modules\\rp_downed\\act_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Общее «действие с анимацией» (перенесено с WW2RP): поднять раненого и т.п.
-- Пока действие идёт, игрок стоит на месте (можно только смотреть), над ним проигрывается жест,
-- внизу экрана — полоса прогресса. Отходишь / умираешь / ранен — действие сбрасывается.
RPAct = RPAct or {}
local A = RPAct

function A.Busy(pl) return IsValid(pl) and pl:GetNWFloat('rpact_end', 0) > CurTime() end

hook.Add('StartCommand', 'rp.act', function(pl, cmd)
    if not A.Busy(pl) then return end
    cmd:ClearMovement()
    cmd:RemoveKey(IN_JUMP)
    cmd:RemoveKey(IN_ATTACK)
    cmd:RemoveKey(IN_ATTACK2)
    -- IN_RELOAD оставляем для удержания R при поднятии раненого
    if pl:GetNWBool('rpact_duck', false) then cmd:AddKey(IN_DUCK) end
end)

if SERVER then
    -- opts: time, text, gesture, duck, check(pl) -> ok, why; done(pl); cancel(pl)
    function A.Start(pl, opts)
        if A.Busy(pl) or pl.rpact then return false end
        pl.rpact = {check = opts.check, done = opts.done, cancel = opts.cancel, pos = pl:GetPos()}
        pl:SetNWFloat('rpact_start', CurTime())
        pl:SetNWFloat('rpact_end', CurTime() + opts.time)
        pl:SetNWString('rpact_txt', opts.text or '')
        pl:SetNWInt('rpact_g', opts.gesture or ACT_GMOD_GESTURE_ITEM_PLACE)
        pl:SetNWBool('rpact_duck', opts.duck and true or false)
        pl:SetNWBool('rpact_circle', opts.circle and true or false)
        return true
    end

    function A.Stop(pl, why)
        local a = pl.rpact
        pl.rpact = nil
        pl:SetNWFloat('rpact_end', 0)
        pl:SetNWBool('rpact_duck', false)
        pl:SetNWBool('rpact_circle', false)
        if a then
            if why then rp.Notify(pl, NOTIFY_ERROR, why) end
            if a.cancel then a.cancel(pl) end
        end
    end

    timer.Create('rp.act', 0.2, 0, function()
        for _, pl in ipairs(player.GetAll()) do
            local a = pl.rpact
            if a then
                if not pl:Alive() or pl:GetNWBool('rp_down', false) then
                    A.Stop(pl, 'Действие прервано.')
                elseif pl:GetPos():DistToSqr(a.pos) > 48 ^ 2 then
                    A.Stop(pl, 'Действие прервано: вы сдвинулись с места.')
                else
                    local ok, why = true
                    if a.check then ok, why = a.check(pl) end
                    if ok == false then
                        A.Stop(pl, why or 'Действие прервано.')
                    elseif CurTime() >= pl:GetNWFloat('rpact_end', 0) then
                        pl.rpact = nil
                        pl:SetNWFloat('rpact_end', 0)
                        pl:SetNWBool('rpact_duck', false)
        pl:SetNWBool('rpact_circle', false)
                        if a.done then a.done(pl) end
                    end
                end
            end
        end
    end)

    hook.Add('PlayerDeath', 'rp.act', function(pl) if pl.rpact then A.Stop(pl) end end)
    hook.Add('EntityTakeDamage', 'rp.act', function(pl, d)
        if pl:IsPlayer() and pl.rpact and d:GetDamage() >= 1 and IsValid(d:GetAttacker()) and d:GetAttacker():IsPlayer() and d:GetAttacker() ~= pl then
            A.Stop(pl, 'Действие прервано: вас атакуют!')
        end
    end)
else
    -- жест над игроком, пока идёт действие (виден всем)
    hook.Add('Think', 'rp.act', function()
        for _, pl in ipairs(player.GetAll()) do
            if A.Busy(pl) then
                if (pl.rpactG or 0) < CurTime() then
                    pl.rpactG = CurTime() + 1.2
                    pl:AnimRestartGesture(GESTURE_SLOT_CUSTOM, pl:GetNWInt('rpact_g', ACT_GMOD_GESTURE_ITEM_PLACE), true)
                end
            elseif pl.rpactG then
                pl.rpactG = nil
                pl:AnimResetGestureSlot(GESTURE_SLOT_CUSTOM)
            end
        end
    end)

    local RNDX
    local function S(v) return math.Round(v * math.min(ScrW(), ScrH()) / 1080) end
    local function drawRing(cx, cy, r, th, frac, col, seg)
        seg = seg or 72
        local n = math.floor(seg * math.Clamp(frac, 0, 1) + 0.5)
        if n <= 0 then return end
        draw.NoTexture()
        surface.SetDrawColor(col)
        local ri = r - th
        for i = 0, n - 1 do
            local a1 = math.rad(-90 + i / seg * 360)
            local a2 = math.rad(-90 + (i + 1) / seg * 360)
            surface.DrawPoly({
                {x = cx + math.cos(a1) * r, y = cy + math.sin(a1) * r},
                {x = cx + math.cos(a2) * r, y = cy + math.sin(a2) * r},
                {x = cx + math.cos(a2) * ri, y = cy + math.sin(a2) * ri},
                {x = cx + math.cos(a1) * ri, y = cy + math.sin(a1) * ri},
            })
        end
    end
    hook.Add('HUDPaint', 'rp.act', function()
        local lp = LocalPlayer()
        if not A.Busy(lp) then return end
        RNDX = RNDX or include('autorun/client/rndx.lua')
        local t0, t1 = lp:GetNWFloat('rpact_start', 0), lp:GetNWFloat('rpact_end', 0)
        local frac = math.Clamp((CurTime() - t0) / math.max(0.01, t1 - t0), 0, 1)
        if lp:GetNWBool('rpact_circle', false) then
            local cx, cy, r = ScrW() / 2, ScrH() * 0.68, S(54)
            RNDX.Draw(r, cx - r, cy - r, r * 2, r * 2, Color(14, 14, 14, 220))
            drawRing(cx, cy, r - S(3), S(7), 1, Color(255, 255, 255, 25))
            drawRing(cx, cy, r - S(3), S(7), frac, Color(110, 200, 120))
            if not (FlatIcons and FlatIcons.Draw('heart', math.Round(cx - S(14)), math.Round(cy - S(22)), S(28), Color(110, 200, 120))) then
                draw.SimpleText('+', 'MKfont.24', cx, cy - S(8), Color(110, 200, 120), 1, 1)
            end
            draw.SimpleText(math.ceil(t1 - CurTime()) .. ' сек', 'MKfont.16', cx, cy + S(20), color_white, 1, 1)
            draw.SimpleText(lp:GetNWString('rpact_txt', ''), 'MKfont.16', cx, cy + r + S(20), color_white, 1, 1)
            draw.SimpleText('Удерживайте E · не двигайтесь', 'MKfont.12', cx, cy + r + S(40), Color(255, 255, 255, 150), 1, 1)
            return
        end
        local w, h = S(420), S(64)
        local x, y = (ScrW() - w) / 2, ScrH() * 0.72
        RNDX.Draw(8, x, y, w, h, Color(14, 14, 14, 230))
        RNDX.Draw(6, x + S(10), y + S(10), S(44), S(44), Color(171, 43, 42))
        if not (FlatIcons and FlatIcons.Draw('heart', math.Round(x + S(20)), math.Round(y + S(20)), S(24), color_white)) then
            draw.SimpleText('+', 'MKfont.24', x + S(32), y + S(32), color_white, 1, 1)
        end
        draw.SimpleText(lp:GetNWString('rpact_txt', ''), 'MKfont.16', x + S(66), y + S(22), color_white, 0, 1)
        draw.SimpleText(math.ceil(t1 - CurTime()) .. ' сек  ·  не двигайтесь', 'MKfont.13', x + w - S(14), y + S(22), Color(255, 255, 255, 150), 2, 1)
        RNDX.Draw(3, x + S(66), y + S(40), w - S(80), S(8), Color(255, 255, 255, 20))
        RNDX.Draw(3, x + S(66), y + S(40), (w - S(80)) * frac, S(8), Color(235, 170, 70))
    end)
end
