-- "gamemodes\\darkrp\\gamemode\\modules\\rp_bank\\kpzhud_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- HUD арестованного: сколько осталось в КПЗ (и что адвокат может выкупить), затем — сколько осталось в тюрьме
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    surface.CreateFont('kpz.B20', {font = 'Gilroy-Medium', size = S(20), weight = 800, extended = true, antialias = true})
    surface.CreateFont('kpz.B28', {font = 'Gilroy-Medium', size = S(28), weight = 800, extended = true, antialias = true})
    surface.CreateFont('kpz.F15', {font = 'Gilroy-Medium', size = S(15), weight = 500, extended = true, antialias = true})
    surface.CreateFont('kpz.F17', {font = 'Gilroy-Medium', size = S(17), weight = 500, extended = true, antialias = true})
end
fonts()
hook.Add('OnScreenSizeChanged', 'kpz.hud.fonts', fonts)

local bg, line, red, amber, white, dim = Color(24, 22, 23, 225), Color(255, 255, 255, 22), Color(171, 43, 42), Color(240, 170, 60), Color(255, 255, 255), Color(255, 255, 255, 140)

local function clock(sec)
    sec = math.max(0, math.floor(sec))
    if sec >= 3600 then return string.format('%d:%02d:%02d', sec / 3600, (sec / 60) % 60, sec % 60) end
    return string.format('%d:%02d', sec / 60, sec % 60)
end

hook.Add('HUDPaint', 'kpz.hud', function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    local info = lp:GetNetVar('ArrestedInfo')
    if not info or not info.Release then return end

    local now = CurTime()
    local total = info.Release - now
    local kpzUntil = lp:GetNWFloat('rp_kpz_until', 0)
    local inKPZ = lp:GetNetVar('InKPZ') and kpzUntil > now
    local reason = lp:GetNWString('rp_arrest_reason', '')

    local W = S(470)
    local H = inKPZ and S(150) or S(96)
    if reason ~= '' then H = H + S(22) end
    local x, y = ScrW() / 2 - W / 2, S(56)

    if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(x, y, W, H, nil, S(12), S(12), S(12), S(12)) end
    RNDX.Draw(S(12), x, y, W, H, bg)
    RNDX.DrawOutlined(S(12), x, y, W, H, line, 1)
    RNDX.Draw(S(3), x + S(18), y + S(18), S(4), S(26), inKPZ and amber or red)

    if inKPZ then
        draw.SimpleText('Вы в КПЗ', 'kpz.B20', x + S(32), y + S(31), white, 0, 1)
        draw.SimpleText(clock(kpzUntil - now), 'kpz.B28', x + W - S(20), y + S(31), amber, 2, 1)
        draw.SimpleText('до перевода в основную тюрьму', 'kpz.F15', x + W - S(20), y + S(55), dim, 2, 1)
        draw.SimpleText('Пока вы в КПЗ, адвокат может попытаться освободить вас за деньги —', 'kpz.F15', x + S(20), y + S(80), white, 0, 1)
        draw.SimpleText('дождитесь его предложения (/unprison) и согласитесь.', 'kpz.F15', x + S(20), y + S(99), white, 0, 1)
        draw.SimpleText('Общий срок: ' .. clock(total), 'kpz.F17', x + S(20), y + S(126), dim, 0, 1)
    else
        draw.SimpleText('Вы в тюрьме', 'kpz.B20', x + S(32), y + S(31), white, 0, 1)
        draw.SimpleText(clock(total), 'kpz.B28', x + W - S(20), y + S(31), red, 2, 1)
        draw.SimpleText('до освобождения', 'kpz.F15', x + W - S(20), y + S(55), dim, 2, 1)
        draw.SimpleText('Отбывайте срок или работайте (коробки) — так срок уменьшается.', 'kpz.F15', x + S(20), y + S(74), white, 0, 1)
    end
    if reason ~= '' then
        draw.SimpleText('Причина: ' .. reason, 'kpz.F15', x + S(20), y + H - S(18), dim, 0, 1)
    end
end)
