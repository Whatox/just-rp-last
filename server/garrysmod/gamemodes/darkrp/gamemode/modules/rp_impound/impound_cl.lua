-- "gamemodes\\darkrp\\gamemode\\modules\\rp_impound\\impound_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.impound = rp.impound or {}
local I = rp.impound
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({13, 14, 16, 18, 20, 24, 28}) do
        surface.CreateFont('imp.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('imp.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'impound.fonts', fonts)

local C = {
    bg = Color(24, 22, 23, 240), card = Color(32, 30, 31, 245), card2 = Color(40, 38, 39, 250), line = Color(255, 255, 255, 20),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 128), red = Color(171, 43, 42), redHi = Color(215, 60, 58),
    green = Color(80, 190, 110), amber = Color(240, 170, 60),
}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function blur(r, x, y, w, h) if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(x, y, w, h, nil, r, r, r, r) end end
local function money(n) return rp.FormatMoney and rp.FormatMoney(n) or (n .. '₽') end
local function tw(t, f) surface.SetFont(f) return (surface.GetTextSize(t)) end

-- ===== заявки механику =====
I.Jobs = {}
net.Receive('impound.Jobs', function()
    local t = {}
    for i = 1, net.ReadUInt(8) do t[i] = {ent = net.ReadEntity(), name = net.ReadString(), fine = net.ReadUInt(24)} end
    I.Jobs = t
end)

local function pill(x, y, title, sub, col)
    local w = math.max(tw(title, 'imp.B16'), tw(sub, 'imp.F13')) + S(30)
    local h = S(44)
    x = math.Clamp(x, w / 2 + S(10), ScrW() - w / 2 - S(10))
    y = math.Clamp(y, h / 2 + S(10), ScrH() - h / 2 - S(10))
    blur(S(9), x - w / 2, y - h / 2, w, h)
    box(S(9), x - w / 2, y - h / 2, w, h, C.bg)
    box(S(3), x - w / 2 + S(8), y - h / 2 + S(8), S(4), h - S(16), col)
    draw.SimpleText(title, 'imp.B16', x - w / 2 + S(20), y - S(8), C.white, 0, 1)
    draw.SimpleText(sub, 'imp.F13', x - w / 2 + S(20), y + S(10), C.dim, 0, 1)
end

local lotMark
hook.Add('HUDPaint', 'impound.HUD', function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    -- механик: метки арестованных машин и штрафстоянки
    if I.IsMechanic(lp) and #I.Jobs > 0 then
        for _, j in ipairs(I.Jobs) do
            if IsValid(j.ent) then
                local sp = (j.ent:GetPos() + Vector(0, 0, 90)):ToScreen()
                local m = math.floor(lp:GetPos():Distance(j.ent:GetPos()) * 0.019)
                if sp.visible then pill(sp.x, sp.y, 'Эвакуация: ' .. j.name, m .. ' м  •  награда ' .. money(I.TowReward), C.amber) end
            end
        end
        local lots = ents.FindByClass('impound_lot_npc')
        local driving = lp:InVehicle() and lp:GetVehicle():GetNWBool('Impound_Arrested')
        for _, n in ipairs(lots) do
            local sp = (n:GetPos() + Vector(0, 0, 100)):ToScreen()
            if sp.visible and driving then pill(sp.x, sp.y, 'Штрафстоянка', math.floor(lp:GetPos():Distance(n:GetPos()) * 0.019) .. ' м  •  поставь машину и нажми E на NPC', C.green) end
        end
        -- счётчик заявок
        local w, h = S(280), S(54)
        local x, y = ScrW() - w - S(24), S(170)
        blur(S(10), x, y, w, h)
        box(S(10), x, y, w, h, C.bg)
        outl(S(10), x, y, w, h, C.line)
        box(S(3), x + S(14), y + S(14), S(4), h - S(28), C.amber)
        draw.SimpleText('Заявки на эвакуацию: ' .. #I.Jobs, 'imp.B16', x + S(26), y + S(18), C.white, 0, 1)
        draw.SimpleText('Отвези машину на штрафстоянку', 'imp.F13', x + S(26), y + S(37), C.dim, 0, 1)
    end
    -- всем: пометка на арестованной машине вблизи
    local tr = lp:GetEyeTrace()
    local e = tr.Entity
    if IsValid(e) and e:IsVehicle() and e:GetNWBool('Impound_Arrested') and tr.HitPos:DistToSqr(lp:EyePos()) < 350 ^ 2 then
        local sp = (e:WorldSpaceCenter() + Vector(0, 0, 50)):ToScreen()
        pill(sp.x, sp.y, 'Автомобиль арестован', 'Штраф ' .. money(e:GetNWInt('Impound_Fine')) .. ' — оплата в ПУ', C.red)
    end
end)

-- ===== меню оплаты штрафов (NPC в ПУ) =====
local frame
local function close()
    if IsValid(frame) and not frame.closing then
        frame.closing = true
        frame:SetMouseInputEnabled(false)
        local x, y = frame:GetPos()
        frame:MoveTo(x, y + S(20), 0.18, 0, 0.25)
        frame:AlphaTo(0, 0.18, 0, function() if IsValid(frame) then frame:Remove() end end)
    end
end
hook.Add('OnPauseMenuShow', 'impound.Close', function() if IsValid(frame) and not frame.closing then close() return false end end)

net.Receive('impound.Open', function()
    local npc = net.ReadEntity()
    local rows = {}
    for i = 1, net.ReadUInt(6) do rows[i] = {vid = net.ReadUInt(20), name = net.ReadString(), fine = net.ReadUInt(24), reason = net.ReadString(), state = net.ReadString()} end
    local keep = IsValid(frame) and not frame.closing
    local px, py
    if keep then px, py = frame:GetPos() frame:Remove() end

    frame = vgui.Create('EditablePanel')
    local W = S(640)
    local H = S(130) + math.max(1, #rows) * S(84) + S(20)
    frame:SetSize(W, H)
    frame:Center()
    frame:MakePopup()
    if not keep then
        frame:SetAlpha(0) frame:AlphaTo(255, 0.18)
        local x, y = frame:GetPos() frame:SetPos(x, y + S(20)) frame:MoveTo(x, y, 0.22, 0, 0.25)
    end
    frame.Paint = function(_, w, h)
        blur(S(14), 0, 0, w, h)
        box(S(14), 0, 0, w, h, C.bg)
        outl(S(14), 0, 0, w, h, C.line)
        box(S(3), S(26), S(28), S(4), S(28), C.red)
        draw.SimpleText('Оплата штрафов', 'imp.B24', S(42), S(42), C.white, 0, 1)
        draw.SimpleText('Арестованные и эвакуированные автомобили', 'imp.F14', S(26), S(84), C.dim, 0, 1)
        if #rows == 0 then draw.SimpleText('У вас нет неоплаченных штрафов за автомобили.', 'imp.F16', w / 2, S(150), C.white, 1, 1) end
    end
    frame.Think = function(self)
        if not IsValid(npc) or LocalPlayer():GetPos():DistToSqr(npc:GetPos()) > 280 ^ 2 then close() end
    end
    local x = frame:Add('DButton')
    x:SetSize(S(34), S(34))
    x:SetPos(W - S(58), S(25))
    x:SetText('')
    x.Paint = function(self, w, h)
        self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
        box(S(8), 0, 0, w, h, Color(32 + 139 * self.lh, 30 + 13 * self.lh, 31 + 11 * self.lh))
        draw.SimpleText('✕', 'imp.F16', w / 2, h / 2, C.white, 1, 1)
    end
    x.DoClick = close

    for i, r in ipairs(rows) do
        local row = frame:Add('Panel')
        row:SetPos(S(26), S(110) + (i - 1) * S(84))
        row:SetSize(W - S(52), S(72))
        row.Paint = function(_, w, h)
            box(S(10), 0, 0, w, h, C.card)
            draw.SimpleText(r.name, 'imp.B18', S(18), S(22), C.white, 0, 1)
            local st = r.state == 'impounded' and 'на штрафстоянке' or 'арестован, ждёт эвакуации'
            draw.SimpleText(st .. (r.reason ~= '' and ('  •  ' .. r.reason) or ''), 'imp.F13', S(18), S(46), C.dim, 0, 1)
        end
        local b = row:Add('DButton')
        b:SetSize(S(200), S(44))
        b:SetPos(W - S(52) - S(214), S(14))
        b:SetText('')
        b.Paint = function(self, w, h)
            self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
            box(S(8), 0, 0, w, h, Color(171 + 40 * self.lh, 43 + 12 * self.lh, 42 + 12 * self.lh))
            draw.SimpleText('Оплатить ' .. money(r.fine), 'imp.B16', w / 2, h / 2, C.white, 1, 1)
        end
        b.DoClick = function()
            surface.PlaySound('ui/buttonclick.wav')
            net.Start('impound.Pay') net.WriteUInt(r.vid, 20) net.SendToServer()
        end
    end
    if keep and px then frame:SetPos(px, py) end
end)
