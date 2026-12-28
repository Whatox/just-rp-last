--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_hud_vehicle.lua <
    > Callstack:  <
]]

-- Худ транспорта в стиле Glorious HUD:
--  * в машине — циферблат скорости, передача, состояние, топливо, поворотники/фары (справа внизу)
--  * взгляд на машину — плашка «марка + владелец»
local K = 1
local function P(v) return math.Round(v * K) end
local function fonts()
    K = math.Clamp(ScrH() / 1080, 0.6, 2) * 1.1
    surface.CreateFont('rp.veh.speed', {font = 'Montserrat Semibold', size = P(34), weight = 600, extended = true})
    surface.CreateFont('rp.veh.text', {font = 'Montserrat Medium', size = P(15), weight = 500, extended = true})
    surface.CreateFont('rp.veh.small', {font = 'Montserrat Medium', size = P(12), weight = 500, extended = true})
    surface.CreateFont('rp.veh.gear', {font = 'Montserrat Semibold', size = P(16), weight = 600, extended = true})
end
fonts()
hook.Add('OnScreenSizeChanged', 'rp.veh.fonts', fonts)

local C = {
    bg = Color(40, 40, 40, 170), shape = Color(40, 40, 40, 255), text = Color(255, 255, 255),
    dim = Color(255, 255, 255, 140), track = Color(255, 255, 255, 22),
    green = Color(70, 200, 90), orange = Color(255, 160, 0), red = Color(215, 20, 20), blue = Color(60, 120, 255),
    off = Color(255, 255, 255, 35),
}
local SPEED_MAX = 240

-- ===== помощники =====
local function poly(pts, x, y, sz, col)
    local t = {}
    for i, p in ipairs(pts) do t[i] = {x = x + p[1] * sz, y = y + p[2] * sz} end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(t)
end

local function iconCar(x, y, sz, col)
    poly({{0.04, 0.48}, {0.96, 0.48}, {0.96, 0.74}, {0.04, 0.74}}, x, y, sz, col)
    poly({{0.24, 0.48}, {0.32, 0.24}, {0.68, 0.24}, {0.78, 0.48}}, x, y, sz, col)
    local r = sz * 0.11
    draw.RoundedBox(r, x + sz * 0.26 - r, y + sz * 0.76 - r, r * 2, r * 2, col)
    draw.RoundedBox(r, x + sz * 0.74 - r, y + sz * 0.76 - r, r * 2, r * 2, col)
end

local function iconUser(x, y, sz, col)
    local r = sz * 0.2
    draw.RoundedBox(r, x + sz * 0.5 - r, y + sz * 0.12, r * 2, r * 2, col)
    poly({{0.18, 0.92}, {0.26, 0.58}, {0.74, 0.58}, {0.82, 0.92}}, x, y, sz, col)
end

-- иконки Flaticon со своим цветом (машина — голубая, владелец — зелёный); без набора — нарисованные
local drawnCar, drawnUser = iconCar, iconUser
local carCol, userCol = Color(90, 190, 255), Color(130, 220, 120)
iconCar = function(x, y, sz, col)
    local c = col and ColorAlpha(carCol, col.a) or carCol
    if FlatIcons and FlatIcons.Draw('car', x, y, sz, c) then return end
    drawnCar(x, y, sz, col)
end
iconUser = function(x, y, sz, col)
    local c = col and ColorAlpha(userCol, col.a) or userCol
    if FlatIcons and FlatIcons.Draw('user', x, y, sz, c) then return end
    drawnUser(x, y, sz, col)
end

-- дуга из четырёхугольников; углы в градусах, 0 — вправо, по часовой (экран)
local function arc(cx, cy, r, thick, a0, a1, col)
    if a1 <= a0 then return end
    draw.NoTexture()
    surface.SetDrawColor(col)
    local seg = math.max(2, math.ceil((a1 - a0) / 4))
    local step = (a1 - a0) / seg
    local ri = r - thick
    for i = 0, seg - 1 do
        local s, e = math.rad(a0 + i * step), math.rad(a0 + (i + 1) * step + 0.3)
        surface.DrawPoly({
            {x = cx + math.cos(s) * r, y = cy + math.sin(s) * r},
            {x = cx + math.cos(e) * r, y = cy + math.sin(e) * r},
            {x = cx + math.cos(e) * ri, y = cy + math.sin(e) * ri},
            {x = cx + math.cos(s) * ri, y = cy + math.sin(s) * ri},
        })
    end
end

local function fit(text, font, maxw)
    text = tostring(text or '')
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 and surface.GetTextSize(text .. '…') > maxw do
        text = text:gsub('[%z\1-\127\194-\244][\128-\191]*$', '')
    end
    return text .. '…'
end

local names = {}
local function vehName(ent)
    if ent.VC_getName then
        local ok, n = pcall(ent.VC_getName, ent, false)
        if ok and isstring(n) and n ~= '' then return n end
    end
    local mdl = string.lower(ent:GetModel() or '')
    if names[mdl] == nil then
        local name = false
        for _, lst in ipairs({'Vehicles', 'simfphys_vehicles'}) do
            for _, v in pairs(list.Get(lst) or {}) do
                if v.Model and string.lower(v.Model) == mdl and v.Name then name = v.Name break end
            end
            if name then break end
        end
        names[mdl] = name
    end
    return names[mdl] or 'Транспорт'
end

local function vehOwner(ent)
    local o = ent:GetNWEntity('RCD_Owner')
    if isentity(o) and IsValid(o) and o:IsPlayer() then return o end
    if ent.DoorGetOwner then
        local ok, d = pcall(ent.DoorGetOwner, ent)
        if ok and isentity(d) and IsValid(d) and d:IsPlayer() then return d end
    end
    if ent.CPPIGetOwner then
        local ok, c = pcall(ent.CPPIGetOwner, ent)
        if ok and isentity(c) and IsValid(c) and c:IsPlayer() then return c end
    end
end

local function vcState(ent, key)
    if not VC or not VC.GetState then return false end
    local ok, v = pcall(VC.GetState, ent, key)
    return ok and v and true or false
end

-- ===== топливо VCMod: литры, бак, тип (0 — АИ-95, 1 — дизель, 2 — электричество) =====
local FUEL_KIND = {[0] = {'АИ-95', 'л'}, [1] = {'ДТ', 'л'}, [2] = {'Электро', 'кВт·ч'}}
local function vcNum(ent, names, ...)
    for _, n in ipairs(names) do
        local fn = ent[n]
        if isfunction(fn) then
            local ok, v = pcall(fn, ent, ...)
            if ok and isnumber(v) and v == v then return v end
        end
    end
end
function rpVehFuel(ent)
    local r = {}
    if not IsValid(ent) then return r end
    r.pct = vcNum(ent, {'VC_getFuel', 'VC_fuelGet', 'VC_GetFuel'}, true)
    r.liters = vcNum(ent, {'VC_fuelGet', 'VC_getFuel', 'VC_GetFuel'}, false)
    r.max = vcNum(ent, {'VC_fuelGetMax', 'VC_getMaxFuel', 'VC_GetMaxFuel'})
    local t = vcNum(ent, {'VC_fuelGetType'}) or 0
    r.type = t
    local k = FUEL_KIND[t] or FUEL_KIND[0]
    r.kind, r.unit = k[1], k[2]
    -- если литры не отдаются, считаем из процентов; если проценты — из литров
    if r.max and r.max > 0 then
        if r.liters and r.pct and math.abs(r.liters - r.pct) < 0.001 and r.max ~= 100 then r.liters = r.pct / 100 * r.max end
        if not r.liters and r.pct then r.liters = r.pct / 100 * r.max end
        if not r.pct and r.liters then r.pct = r.liters / r.max * 100 end
    else
        r.max, r.liters = nil, nil
    end
    return r
end

-- средний расход: литры за последние ~15 сек езды / пройденный путь
local rate = {ent = nil, samples = {}, last = 0}
function rpVehFuelRate(ent, f)
    if rate.ent ~= ent then rate.ent, rate.samples, rate.last = ent, {}, 0 end
    if not f.liters then return end
    local now = RealTime()
    if now - rate.last >= 1 then
        rate.last = now
        local s = rate.samples
        local km = (s[#s] and s[#s].km or 0) + ent:GetVelocity():Length() * 0.01905 / 1000 * math.min(now - (s[#s] and s[#s].t or now), 2)
        -- заправились — начинаем заново
        if s[#s] and f.liters > s[#s].l + 0.05 then s = {} rate.samples = s km = 0 end
        s[#s + 1] = {t = now, l = f.liters, km = km}
        while #s > 16 do table.remove(s, 1) end
    end
    local s = rate.samples
    if #s < 4 then return end
    local dkm, dl = s[#s].km - s[1].km, s[1].l - s[#s].l
    if dkm < 0.05 then return end
    return math.max(0, dl / dkm * 100)
end

-- ===== в машине =====
local speedLerp = 0
function GloriousVehicleHUD(lp)
    if not lp:InVehicle() then speedLerp = 0 return end
    local veh = lp:GetVehicle()
    if not IsValid(veh) then return end
    local base = IsValid(veh:GetParent()) and veh:GetParent() or veh

    local signed
    if base.VC_getSpeedKmH then
        local ok, v = pcall(base.VC_getSpeedKmH, base)
        if ok and isnumber(v) then signed = v end
    end
    signed = signed or base:GetVelocity():Dot(base:GetForward()) * 0.06858
    local kmh = math.abs(base:GetVelocity():Length() * 0.06858)
    speedLerp = Lerp(math.min(FrameTime() * 8, 1), speedLerp, kmh)
    local spd = math.floor(speedLerp + 0.5)
    local gear = spd < 2 and 'N' or (signed < -1 and 'R' or 'D')

    local W, H = P(380), P(196)
    local x0, y0 = ScrW() - P(10) - W, ScrH() - P(10) - H
    draw.RoundedBox(0, x0, y0, W, H, C.bg)

    -- циферблат
    local gs = H - P(10)
    draw.RoundedBox(0, x0 + P(5), y0 + P(5), gs, gs, C.shape)
    local cx, cy = x0 + P(5) + gs / 2, y0 + P(5) + gs / 2 + P(8)
    local R, T = P(64), P(7)
    local A0, A1 = 135, 405
    local frac = math.Clamp(speedLerp / SPEED_MAX, 0, 1)
    arc(cx, cy, R, T, A0, A1, C.track)
    arc(cx, cy, R, T, A0, A0 + (A1 - A0) * frac, frac > 0.75 and C.red or (frac > 0.5 and C.orange or C.text))
    for v = 0, SPEED_MAX, 10 do
        local a = math.rad(A0 + (A1 - A0) * v / SPEED_MAX)
        local major = v % 30 == 0
        local r1, r2 = R + P(3), R + P(major and 9 or 6)
        surface.SetDrawColor(major and C.text or C.dim)
        surface.DrawLine(cx + math.cos(a) * r1, cy + math.sin(a) * r1, cx + math.cos(a) * r2, cy + math.sin(a) * r2)
        if major then
            local rl = R + P(17)
            draw.SimpleText(v, 'rp.veh.small', cx + math.cos(a) * rl, cy + math.sin(a) * rl, v <= speedLerp and C.text or C.dim, 1, 1)
        end
    end
    draw.SimpleText(spd, 'rp.veh.speed', cx, cy - P(8), C.text, 1, 1)
    draw.SimpleText('км/ч', 'rp.veh.small', cx, cy + P(14), C.dim, 1, 1)
    local gw = P(26)
    draw.RoundedBox(0, cx - gw / 2, cy + P(28), gw, P(22), Color(255, 255, 255, 18))
    draw.SimpleText(gear, 'rp.veh.gear', cx, cy + P(39), gear == 'R' and C.orange or (gear == 'D' and C.green or C.text), 1, 1)

    -- правая колонка
    local rx = x0 + P(10) + gs
    local rw = x0 + W - P(5) - rx
    -- название
    draw.RoundedBox(0, rx, y0 + P(5), P(30), P(30), C.shape)
    iconCar(rx + P(3), y0 + P(8), P(24), C.text)
    draw.RoundedBox(0, rx + P(35), y0 + P(5), rw - P(35), P(30), C.shape)
    draw.SimpleText(fit(vehName(base), 'rp.veh.text', rw - P(50)), 'rp.veh.text', rx + P(43), y0 + P(20), C.text, 0, 1)

    -- полосы «Состояние» и «Топливо»
    local function bar(y, label, pct, col, rtext)
        draw.RoundedBox(0, rx, y, rw, P(44), C.shape)
        draw.SimpleText(label, 'rp.veh.small', rx + P(8), y + P(11), C.dim, 0, 1)
        draw.SimpleText(rtext or (pct and (math.floor(pct + 0.5) .. '%') or '—'), 'rp.veh.small', rx + rw - P(8), y + P(11), C.text, 2, 1)
        local bx, by, bw, bh = rx + P(8), y + P(24), rw - P(16), P(12)
        draw.RoundedBox(P(4), bx, by, bw, bh, C.track)
        if pct and pct > 0 then draw.RoundedBox(P(4), bx, by, math.max(bw * math.Clamp(pct / 100, 0, 1), P(6)), bh, col) end
    end
    local hp
    if base.VC_getHealth then local ok, v = pcall(base.VC_getHealth, base, true) if ok and isnumber(v) then hp = v end end
    local f = rpVehFuel(base)
    bar(y0 + P(40), 'Состояние', hp, (hp or 100) < 30 and C.red or C.green)
    local fuelLabel = 'Топливо' .. (f.kind and (' · ' .. f.kind) or '')
    local fuelR = f.liters and f.max and (string.format('%.1f / %d %s', f.liters, math.Round(f.max), f.unit)) or nil
    bar(y0 + P(89), fuelLabel, f.pct, (f.pct or 100) < 15 and C.red or C.orange, fuelR)

    -- расход (средний за последние ~15 сек езды) и на сколько хватит
    local cons = rpVehFuelRate(base, f)
    local cy2 = y0 + P(148)
    if cons then
        draw.SimpleText(string.format('Расход: %.1f %s/100 км', cons, f.unit), 'rp.veh.small', rx, cy2, C.dim, 0, 1)
        if f.liters and cons > 0.05 then draw.SimpleText(string.format('≈ %d км', math.floor(f.liters / cons * 100)), 'rp.veh.small', rx + rw, cy2, C.dim, 2, 1) end
    else
        draw.SimpleText('Расход: —', 'rp.veh.small', rx, cy2, C.dim, 0, 1)
    end

    -- индикаторы: поворотники, аварийка, ближний / дальний свет
    local blink = math.floor(RealTime() * 2.5) % 2 == 0
    local haz = vcState(base, 'HazardLightsOn')
    local left = haz or vcState(base, 'TurnLightLeftOn')
    local right = haz or vcState(base, 'TurnLightRightOn')
    local low, high = vcState(base, 'LowBeamsOn'), vcState(base, 'HighBeamsOn')
    local iy, isz = y0 + H - P(5) - P(30), P(30)
    local n = 5
    local gap = (rw - n * isz) / (n - 1)
    local function slot(i, draw_fn, on, col)
        local ix = rx + (i - 1) * (isz + gap)
        draw.RoundedBox(0, ix, iy, isz, isz, C.shape)
        draw_fn(ix + P(5), iy + P(5), P(20), on and col or C.off)
    end
    slot(1, function(x, y, s, c) poly({{0.1, 0.5}, {0.55, 0.12}, {0.55, 0.88}}, x, y, s, c) poly({{0.55, 0.36}, {0.92, 0.36}, {0.92, 0.64}, {0.55, 0.64}}, x, y, s, c) end, left and blink, C.green)
    slot(2, function(x, y, s, c) poly({{0.5, 0.08}, {0.95, 0.9}, {0.05, 0.9}}, x, y, s, c) end, haz and blink, C.red)
    slot(3, function(x, y, s, c) poly({{0.45, 0.12}, {0.9, 0.5}, {0.45, 0.88}}, x, y, s, c) poly({{0.08, 0.36}, {0.45, 0.36}, {0.45, 0.64}, {0.08, 0.64}}, x, y, s, c) end, right and blink, C.green)
    local function beam(x, y, s, c, up)
        draw.RoundedBox(s * 0.25, x, y + s * 0.2, s * 0.45, s * 0.6, c)
        for k = 0, 2 do
            local yy = y + s * (0.28 + k * 0.22)
            draw.RoundedBox(0, x + s * 0.55, yy + (up and 0 or s * 0.06), s * 0.4, math.max(1, s * 0.08), c)
        end
    end
    slot(4, function(x, y, s, c) beam(x, y, s, c, false) end, low, C.green)
    slot(5, function(x, y, s, c) beam(x, y, s, c, true) end, high, C.blue)
end

-- ===== взгляд на машину: марка и владелец =====
local look = {ent = nil, a = 0}
hook.Add('HUDPaint', 'rp.veh.Look', function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local target
    if not lp:InVehicle() then
        local tr = lp:GetEyeTrace()
        local e = tr.Entity
        if IsValid(e) and not e:IsVehicle() and IsValid(e:GetParent()) and e:GetParent():IsVehicle() then e = e:GetParent() end
        if IsValid(e) and e:IsVehicle() and tr.HitPos:DistToSqr(lp:EyePos()) < 400 ^ 2 then target = e end
    end
    if target then look.ent = target end
    look.a = math.Approach(look.a, target and 1 or 0, FrameTime() * 6)
    local e = look.ent
    if look.a <= 0 or not IsValid(e) then return end

    local a = look.a
    local name = vehName(e)
    local owner = vehOwner(e)
    local otext = IsValid(owner) and owner:Name() or 'нет владельца'

    surface.SetFont('rp.veh.text')
    local w = math.max(surface.GetTextSize(name), surface.GetTextSize('Владелец: ' .. otext)) + P(60)
    local h = P(75)
    local top = e:LocalToWorld(Vector(0, 0, e:OBBMaxs().z + 12)):ToScreen()
    local x, y = math.Clamp(top.x - w / 2, P(10), ScrW() - w - P(10)), math.Clamp(top.y - h, P(10), ScrH() - h - P(10))

    local function A(c) return ColorAlpha(c, c.a * a) end
    draw.RoundedBox(0, x, y, w, h, A(C.bg))
    draw.RoundedBox(0, x + P(5), y + P(5), P(30), P(30), A(C.shape))
    iconCar(x + P(8), y + P(8), P(24), A(C.text))
    draw.RoundedBox(0, x + P(40), y + P(5), w - P(45), P(30), A(C.shape))
    draw.SimpleText(name, 'rp.veh.text', x + P(48), y + P(20), A(C.text), 0, 1)

    draw.RoundedBox(0, x + P(5), y + P(40), P(30), P(30), A(C.shape))
    iconUser(x + P(8), y + P(43), P(24), A(IsValid(owner) and C.text or C.dim))
    draw.RoundedBox(0, x + P(40), y + P(40), w - P(45), P(30), A(C.shape))
    draw.SimpleText('Владелец: ' .. otext, 'rp.veh.text', x + P(48), y + P(55), A(IsValid(owner) and C.text or C.dim), 0, 1)
end)

-- встроенный спидометр автосалона (RCD) отключаем — вместо него наш
local function killRCD() hook.Remove('HUDPaint', 'RCD:HUDPaint:Speedometers') end
hook.Add('InitPostEntity', 'rp.veh.killRCD', function() killRCD() timer.Simple(5, killRCD) end)
killRCD()

