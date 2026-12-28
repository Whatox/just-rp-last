-- "gamemodes\\darkrp\\gamemode\\modules\\rp_downed\\downed_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Тяжёлое ранение (клиент): круг-таймер, вид со стороны, метки над ранеными, вызов врачей.
RPDown = RPDown or {}
local D = RPDown
local RNDX
local function S(v) return math.Round(v * math.min(ScrW(), ScrH()) / 1080) end
local RED, WHITE, DIM, GREEN = Color(171, 43, 42), Color(255, 255, 255), Color(255, 255, 255, 150), Color(110, 200, 120)

-- кольцо: доля frac, начиная сверху по часовой
local function ring(cx, cy, r, th, frac, col, seg)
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

local function icon(name, x, y, s, col, fallback)
    if FlatIcons and FlatIcons.Draw(name, math.Round(x), math.Round(y), s, col) then return end
    if fallback then draw.SimpleText(fallback, 'MKfont.24', x + s / 2, y + s / 2, col, 1, 1) end
end

-- мышь не крутит ни камеру, ни модель
hook.Add('InputMouseApply', 'rp.down', function(cmd)
    if D.Is(LocalPlayer()) then
        cmd:SetMouseX(0) cmd:SetMouseY(0)
        return true
    end
end)
hook.Add('CreateMove', 'rp.down', function(cmd)
    local lp = LocalPlayer()
    if D.Is(lp) then cmd:SetViewAngles(lp:GetNWAngle('rp_down_ang')) end
end)

-- ЛКМ (умереть быстрее) и ПКМ (вызвать врачей) — отдельным сообщением серверу
local keySent = 0
hook.Add('Think', 'rp.down.keys', function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not D.Is(lp) then keySent = 0 return end
    local b = 0
    if not vgui.CursorVisible() and not gui.IsGameUIVisible() then
        if input.IsMouseDown(MOUSE_LEFT) then b = bit.bor(b, 1) end
        if input.IsMouseDown(MOUSE_RIGHT) then b = bit.bor(b, 2) end
    end
    if b ~= keySent then
        keySent = b
        net.Start('rp.down.Key') net.WriteUInt(b, 2) net.SendToServer()
    end
end)

-- вид со стороны: камера над лежащим, направление зафиксировано
hook.Add('CalcView', 'rp.down', function(pl, pos, ang, fov)
    if not D.Is(pl) or pl ~= LocalPlayer() then return end
    ang = pl:GetNWAngle('rp_down_ang')
    local base = pl:GetPos() + Vector(0, 0, 20)
    local want = base - ang:Forward() * 90 + Vector(0, 0, 55)
    local tr = util.TraceHull({start = base, endpos = want, filter = pl, mins = Vector(-6, -6, -6), maxs = Vector(6, 6, 6), mask = MASK_SOLID_BRUSHONLY})
    return {origin = tr.HitPos, angles = (base - tr.HitPos):Angle(), fov = fov, drawviewer = true}
end)
hook.Add('ShouldDrawLocalPlayer', 'rp.down', function(pl) if D.Is(pl) then return true end end)
hook.Add('HUDShouldDraw', 'rp.down', function(n)
    if (n == 'CHudCrosshair' or n == 'CHudWeaponSelection') and D.Is(LocalPlayer()) then return false end
end)

local cm = {['$pp_colour_addr'] = 0.06, ['$pp_colour_addg'] = 0, ['$pp_colour_addb'] = 0, ['$pp_colour_brightness'] = -0.06,
    ['$pp_colour_contrast'] = 1, ['$pp_colour_colour'] = 0.25, ['$pp_colour_mulr'] = 0, ['$pp_colour_mulg'] = 0, ['$pp_colour_mulb'] = 0}
hook.Add('RenderScreenspaceEffects', 'rp.down', function()
    if D.Is(LocalPlayer()) then DrawColorModify(cm) end
end)

-- вызов для врача: звук + метка на карте (GPS сервера, если есть)
local calls = {}
net.Receive('rp.down.Call', function()
    local who, pos = net.ReadEntity(), net.ReadVector()
    surface.PlaySound('buttons/blip1.wav')
    calls[#calls + 1] = {pl = who, pos = pos, t = CurTime() + 90}
    if AddGPSPos then pcall(AddGPSPos, pos, 180, 'Раненый: ' .. (IsValid(who) and who:Name() or '')) end
    chat.AddText(RED, '[Вызов врача] ', WHITE, (IsValid(who) and who:Name() or 'Игрок') .. ' тяжело ранен. Метка на карте.')
end)

hook.Add('HUDPaint', 'rp.down', function()
    RNDX = RNDX or include('autorun/client/rndx.lua')
    local lp = LocalPlayer()
    if D.Is(lp) then
        local W, H = ScrW(), ScrH()
        local left = D.Left(lp)
        local secs = math.ceil(left)
        local cx, cy, r = W / 2, H * 0.42, S(78)
        RNDX.Draw(r, cx - r, cy - r, r * 2, r * 2, Color(10, 10, 10, 200))
        ring(cx, cy, r - S(4), S(9), 1, Color(255, 255, 255, 25))
        local pulse = secs <= 10 and (0.6 + 0.4 * math.abs(math.sin(RealTime() * 4))) or 1
        ring(cx, cy, r - S(4), S(9), secs / D.Time, Color(RED.r, RED.g, RED.b, 255 * pulse))
        local is = S(64)
        icon('skull', cx - is / 2, cy - is / 2 - S(10), is, WHITE, '✚')
        draw.SimpleText(secs .. ' сек', 'MKfont.18', cx, cy + S(38), WHITE, 1, 1)
        draw.SimpleText('ВЫ ТЯЖЕЛО РАНЕНЫ', 'MKfont.24', cx, cy + r + S(30), WHITE, 1, 1)
        local by = lp:GetNWEntity('rp_down_by')
        if IsValid(by) then
            draw.SimpleText(by:Name() .. ' оказывает вам помощь…', 'MKfont.16', cx, cy + r + S(60), GREEN, 1, 1)
        else
            local called = lp:GetNWFloat('rp_down_called', 0)
            if called > 0 then
                draw.SimpleText('Врачи вызваны ' .. math.floor(CurTime() - called) .. ' сек назад — ждите', 'MKfont.16', cx, cy + r + S(60), GREEN, 1, 1)
            else
                draw.SimpleText('ПКМ — вызвать врачей', 'MKfont.16', cx, cy + r + S(60), WHITE, 1, 1)
            end
            if input.IsMouseDown(MOUSE_LEFT) then
                draw.SimpleText('Вы теряете кровь быстрее…', 'MKfont.14', cx, cy + r + S(86), Color(RED.r, RED.g, RED.b, 220), 1, 1)
            else
                draw.SimpleText('Держите ЛКМ — умереть быстрее', 'MKfont.14', cx, cy + r + S(86), Color(255, 255, 255, 90), 1, 1)
            end
        end
        return
    end
    -- метки над ранеными рядом (врачам — дальше и с расстоянием)
    if not lp:Alive() then return end
    local medic = D.IsMedic(lp)
    local eye = lp:EyePos()
    local range = medic and 2500 or 700
    for _, t in ipairs(player.GetAll()) do
        if t ~= lp and D.Is(t) then
            local p = t:GetPos() + Vector(0, 0, 30)
            local dist = p:Distance(eye)
            if dist < range then
                local sp = p:ToScreen()
                if sp.visible then
                    local a = math.Clamp(1 - (dist - (range - 300)) / 300, 0, 1)
                    local s = S(30)
                    RNDX.Draw(s / 2, sp.x - s / 2, sp.y - s / 2, s, s, Color(RED.r, RED.g, RED.b, 220 * a))
                    icon('skull', sp.x - S(9), sp.y - S(9), S(18), Color(255, 255, 255, 255 * a), '+')
                    local txt = 'Ранен · ' .. math.ceil(D.Left(t)) .. ' сек'
                    if medic then txt = txt .. ' · ' .. math.floor(dist / 52.5) .. ' м' end
                    draw.SimpleText(txt, 'MKfont.14', sp.x, sp.y + S(26), Color(255, 255, 255, 230 * a), 1, 1)
                    if dist < D.UseDist + 60 then
                        local busy = IsValid(t:GetNWEntity('rp_down_by'))
                        local needT = medic and D.ReviveMedic or D.ReviveCivil
                        local msg = busy and 'Ему уже помогают' or ('Удерживайте R — поднять (' .. needT .. ' сек)')
                        draw.SimpleText(msg, 'MKfont.14', sp.x, sp.y + S(44), Color(110, 200, 120, 255 * a), 1, 1)
                    end
                end
            end
        end
    end
end)
