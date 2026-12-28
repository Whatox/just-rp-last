-- "gamemodes\\darkrp\\gamemode\\modules\\rp_atmheist\\atmheist_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ограбление банкоматов (клиент): прогресс взлома / сбора денег, жест
rp.atmheist = rp.atmheist or {}

net.Receive('rp.atm.Gesture', function()
    local pl = net.ReadEntity()
    if IsValid(pl) and pl.AnimRestartGesture then pl:AnimRestartGesture(GESTURE_SLOT_CUSTOM, ACT_GMOD_GESTURE_ITEM_GIVE, true) end
end)

local function bar(title, frac, left)
    local K = math.Clamp(ScrH() / 1080, 0.6, 2) * 1.1
    local w, h = math.Round(360 * K), math.Round(58 * K)
    local x, y = ScrW() / 2 - w / 2, ScrH() * 0.62
    draw.RoundedBox(0, x, y, w, h, Color(40, 40, 40, 170))
    draw.RoundedBox(0, x + 5 * K, y + 5 * K, w - 10 * K, h - 10 * K, Color(40, 40, 40, 255))
    draw.SimpleText(title .. '  ·  ' .. math.max(0, math.ceil(left)) .. ' сек.', 'glorioushud.font.hud', x + w / 2, y + 20 * K, color_white, 1, 1)
    local bx, by, bw, bh = x + 14 * K, y + 36 * K, w - 28 * K, 10 * K
    draw.RoundedBox(4, bx, by, bw, bh, Color(255, 255, 255, 25))
    draw.RoundedBox(4, bx, by, math.max(bw * math.Clamp(frac, 0, 1), 4), bh, Color(215, 20, 20))
end

hook.Add('HUDPaint', 'rp.atm.Progress', function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local H = rp.atmheist
    local t = lp:GetNWFloat('atm_take_end', 0) - CurTime()
    if t > 0 then return bar('Забираете деньги', 1 - t / (H.TakeTime or 5), t) end
    local d = lp:GetNWFloat('atm_drill_end', 0) - CurTime()
    if d > 0 then return bar('Взлом банкомата', 1 - d / (H.DrillTime or 20), d) end
end)


-- ===== звуки (Mixkit): распаковка из atmheist_snd*_cl.lua в data/atm_snd/*.mp3 =====
local function sndPath(name)
    local S = rp.atmheist.Snd
    local parts = S and S[name]
    if not parts or #parts == 0 then return end
    local path = 'atm_snd/' .. name .. (name == 'alarm' and '_v3' or '_v1') .. '.mp3'   -- v3: звонок охранной сигнализации «Classic alarm»
    if not file.Exists(path, 'DATA') then
        local raw = util.Base64Decode(table.concat(parts))
        if not raw then return end
        file.CreateDir('atm_snd')
        file.Write(path, raw)
    end
    return 'data/' .. path
end

-- ===== объявление «Денежный куш»: чуть выше центра экрана 5 секунд + дубль в чат =====
local RNDXa = include('autorun/client/rndx.lua')
local function Sa(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function annFonts()
    surface.CreateFont('atm.annT', {font = 'Gilroy-Medium', size = Sa(34), weight = 800, extended = true, antialias = true})
    surface.CreateFont('atm.annS', {font = 'Gilroy-Medium', size = Sa(20), weight = 500, extended = true, antialias = true})
end
annFonts()
hook.Add('OnScreenSizeChanged', 'atm.ann.fonts', annFonts)
local GOLD = Color(240, 190, 70)
local ann
net.Receive('rp.atm.Announce', function()
    local text = net.ReadString()
    ann = {lines = string.Explode('\n', text), t = RealTime()}
    chat.AddText(GOLD, '[Денежный куш] ', color_white, (text:gsub('\n', ' ')))
    -- звон монет; если файла нет — стандартный звук
    local p = sndPath('coins')
    if p then
        sound.PlayFile(p, 'noblock', function(ch) if IsValid(ch) then ch:SetVolume(0.8) ch:Play() else surface.PlaySound('garrysmod/content_downloaded.wav') end end)
    else
        surface.PlaySound('garrysmod/content_downloaded.wav')
    end
end)
hook.Add('HUDPaint', 'atm.Announce', function()
    if not ann then return end
    local age = RealTime() - ann.t
    if age > 5 then ann = nil return end
    local a = math.min(1, age / 0.25, (5 - age) / 0.4)
    local isz = Sa(64)
    surface.SetFont('atm.annS')
    local w = Sa(420)
    for _, l in ipairs(ann.lines) do w = math.max(w, select(1, surface.GetTextSize(l)) + Sa(80)) end
    local h = Sa(86) + isz + Sa(6) + #ann.lines * Sa(28)
    -- сверху по центру, сразу под часами (just_daynight: y = 10, высота 34 при 1080p)
    local x, y = ScrW() / 2 - w / 2, math.ceil(52 * ScrH() / 1080) - (1 - a) * Sa(20)
    surface.SetAlphaMultiplier(a)
    if RNDXa and RNDXa.DrawBlur then RNDXa.DrawBlur(x, y, w, h, nil, Sa(16), Sa(16), Sa(16), Sa(16)) end
    RNDXa.Draw(Sa(16), x, y, w, h, Color(24, 22, 23, 235))
    RNDXa.DrawOutlined(Sa(16), x, y, w, h, Color(240, 190, 70, 120), 2)
    -- иконка ограбления (Flaticon) в золотом круге, лёгкая «пульсация»
    local cx, cy = x + w / 2, y + Sa(18) + isz / 2
    local pulse = 1 + 0.05 * math.sin(RealTime() * 6)
    local r = isz / 2 * pulse
    RNDXa.Draw(r, cx - r, cy - r, r * 2, r * 2, Color(240, 190, 70, 40))
    local iz = isz * 0.66
    if not (FlatIcons and FlatIcons.Draw('robbery', cx - iz / 2, cy - iz / 2, iz, GOLD)) then
        draw.SimpleText('₽', 'atm.annT', cx, cy, GOLD, 1, 1)
    end
    local ty = y + Sa(18) + isz + Sa(26)
    draw.SimpleText('ДЕНЕЖНЫЙ КУШ', 'atm.annT', x + w / 2, ty, GOLD, 1, 1)
    for i, l in ipairs(ann.lines) do draw.SimpleText(l, 'atm.annS', x + w / 2, ty + Sa(36) + (i - 1) * Sa(28), color_white, 1, 1) end
    RNDXa.Draw(Sa(3), x + Sa(24), y + h - Sa(14), (w - Sa(48)) * (1 - age / 5), Sa(5), GOLD)
    surface.SetAlphaMultiplier(1)
end)

-- ===== сигнализация банкомата: настоящая охранная сирена (Mixkit), 3D-звук у банкомата, пока идёт взлом =====
local alarms = {}   -- [ent] = channel | true (грузится)
local function stopAlarm(ent)
    local ch = alarms[ent]
    if IsValid(ch) then ch:Stop() end
    alarms[ent] = nil
end
timer.Create('atm.AlarmSound', 0.5, 0, function()
    local H = rp.atmheist
    for ent, ch in pairs(alarms) do
        if not IsValid(ent) or ent:GetNWInt('atm_state', 0) ~= H.DRILL then stopAlarm(ent)
        elseif IsValid(ch) then ch:SetPos(ent:GetPos() + Vector(0, 0, 50)) end
    end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    for _, ent in ipairs(ents.FindByClass('incass_bank')) do
        if not alarms[ent] and ent:GetNWInt('atm_state', 0) == H.DRILL and lp:GetPos():DistToSqr(ent:GetPos()) < 2500 ^ 2 then
            local p = sndPath('alarm')
            if not p then return end
            alarms[ent] = true
            sound.PlayFile(p, '3d noblock', function(c)
                if not IsValid(c) then alarms[ent] = nil return end
                if alarms[ent] ~= true or not IsValid(ent) or ent:GetNWInt('atm_state', 0) ~= H.DRILL then c:Stop() if alarms[ent] == true then alarms[ent] = nil end return end
                alarms[ent] = c
                c:SetPos(ent:GetPos() + Vector(0, 0, 50))
                c:Set3DFadeDistance(250, 0)
                c:EnableLooping(true)
                c:SetVolume(0.45)
                c:Play()
            end)
        end
    end
end)