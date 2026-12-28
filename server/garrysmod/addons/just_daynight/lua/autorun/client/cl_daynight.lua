--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/just_daynight/lua/autorun/client/cl_daynight.lua <
    > Callstack:  <
]]

-- Небо, туман и оттенок экрана для смены дня и ночи (сервер управляет светом карты и фонарями).
-- Небо: в нужное время суток текстуры 2D-скайбокса карты подменяются небом из Half-Life 2
-- (есть у всех игроков в базовом контенте игры), смена — через плавное затемнение.

net.Receive("jdn.relight", function()
    -- стиль освещения поменялся — перезагружаем лайтмапы (короткий фриз раз в несколько игровых часов)
    timer.Simple(0.05, function() render.RedownloadAllLightmaps(false) end)
end)
hook.Add("InitPostEntity", "jdn.relight", function()
    timer.Simple(2, function() render.RedownloadAllLightmaps(false) end)
end)

local function lerpC(t, a, b) return Color(Lerp(t, a.r, b.r), Lerp(t, a.g, b.g), Lerp(t, a.b, b.b), Lerp(t, a.a or 255, b.a or 255)) end

-- небо по времени суток: [с, до) часов → скайбокс HL2 (nil — родное небо карты), средний цвет (для тумана и перехода)
local PHASES = {
    {from = 7.5,  to = 17.0, sky = nil,            col = Color(184, 206, 216)},  -- день
    {from = 17.0, to = 19.0, sky = "sky_day01_07", col = Color(160, 112, 90)},   -- закат
    {from = 19.0, to = 20.5, sky = "sky_day02_09", col = Color(70, 86, 106)},    -- сумерки
    {from = 20.5, to = 5.0,  sky = "sky_day01_09", col = Color(34, 44, 54)},     -- ночь (луна в облаках)
    {from = 5.0,  to = 6.3,  sky = "sky_day02_09", col = Color(70, 86, 106)},    -- предрассветные сумерки
    {from = 6.3,  to = 7.5,  sky = "sky_day03_06", col = Color(96, 76, 92)},     -- рассвет
}
local function phaseAt(h)
    for i, p in ipairs(PHASES) do
        if p.from < p.to then
            if h >= p.from and h < p.to then return i end
        elseif h >= p.from or h < p.to then
            return i
        end
    end
    return 1
end

-- ===== подмена текстур скайбокса =====
local FACES = {"up", "dn", "lf", "rt", "ft", "bk"}
local orig = {}
local baseSky
local function faceMats(name)
    local out = {}
    for _, f in ipairs(FACES) do
        local m = Material("skybox/" .. name .. f)
        if m and not m:IsError() then out[f] = m end
        local mh = Material("skybox/" .. name .. "_hdr" .. f)
        if mh and not mh:IsError() then out[f .. "_hdr"] = mh end
    end
    return out
end

local currentSky = false     -- false = ещё не применяли, nil = родное
local function applySky(name)
    baseSky = baseSky or GetConVarString("sv_skyname")
    if not baseSky or baseSky == "" then return end
    local dst = faceMats(baseSky)
    for k, m in pairs(dst) do
        if not orig[k] then orig[k] = m:GetTexture("$basetexture") end
        local tex = orig[k]
        if name then
            local f = k:gsub("_hdr$", "")
            local src = Material("skybox/" .. name .. (k:find("_hdr$") and "_hdr" or "") .. f)
            if not src or src:IsError() then src = Material("skybox/" .. name .. f) end
            if src and not src:IsError() then tex = src:GetTexture("$basetexture") end
        end
        if tex and not tex:IsError() then m:SetTexture("$basetexture", tex) end
    end
    currentSky = name
end

-- ===== состояние =====
local state = {night = 0, dusk = 0, on = false, phase = 1, col = Color(184, 206, 216)}
local fade = {a = 0, dir = 0, target = nil, targetCol = nil}
local FADE_TIME = 1.4

hook.Add("Think", "jdn.state", function()
    local on = JDN and JDN.Enabled() or false
    if not on then
        if state.on or currentSky then applySky(nil) end
        state.on = false
        fade.a, fade.dir = 0, 0
        return
    end
    state.on = true
    local h = JDN.Hour()
    state.hour = h
    state.night = JDN.Night(h)
    state.dusk = JDN.Dusk(h)

    local ph = PHASES[phaseAt(h)]
    -- первое применение — сразу, без перехода
    if currentSky == false then applySky(ph.sky) state.col = ph.col end
    if fade.dir == 0 and ph.sky ~= currentSky then
        fade.dir, fade.target, fade.targetCol = 1, ph.sky, ph.col
    end
    local ft = FrameTime() / FADE_TIME
    if fade.dir == 1 then
        fade.a = math.min(1, fade.a + ft)
        if fade.a >= 1 then applySky(fade.target) fade.dir = -1 end
    elseif fade.dir == -1 then
        fade.a = math.max(0, fade.a - ft)
        if fade.a <= 0 then fade.dir = 0 end
    end
    -- цвет горизонта/тумана плавно тянется к цвету текущего неба
    state.col = lerpC(math.min(FrameTime() * 0.6, 1), state.col, ph.col)
end)

-- переход между небами: купол цвета нового неба плавно закрывает старое, затем открывает новое
local fadeMat = CreateMaterial("jdn_sky_fade", "UnlitGeneric", {
    ["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1,
    ["$translucent"] = 1, ["$nocull"] = 1, ["$ignorez"] = 1,
})
hook.Add("PostDraw2DSkyBox", "jdn.sky", function()
    if not state.on or fade.a <= 0.01 then return end
    local c = fade.targetCol or state.col
    render.OverrideDepthEnable(true, false)
    cam.Start3D(Vector(0, 0, 0), EyeAngles())
        render.SetMaterial(fadeMat)
        local a = 255 * fade.a
        local col = Color(c.r, c.g, c.b, a)
        for _, n in ipairs({Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1)}) do
            render.DrawQuadEasy(n * 60, -n, 130, 130, col, 0)
        end
    cam.End3D()
    render.OverrideDepthEnable(false, false)
end)

-- туман: цвет — как у текущего неба, дальность чуть меньше ночью
local function applyFog(scale)
    if not state.on then return end
    local n = state.night
    local col = state.col
    render.FogMode(MATERIAL_FOG_LINEAR)
    render.FogStart(Lerp(n, 1024, 500) * (scale or 1))
    render.FogEnd(Lerp(n, 2900, 2300) * (scale or 1))
    render.FogMaxDensity(Lerp(n, 1, 0.9))
    render.FogColor(col.r, col.g, col.b)
    return true
end
hook.Add("SetupWorldFog", "jdn.fog", function() return applyFog(1) end)
hook.Add("SetupSkyboxFog", "jdn.fog", function(scale) return applyFog(scale) end)

-- лёгкий холодный оттенок ночью и тёплый на закате
local cm = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1, ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}
hook.Add("RenderScreenspaceEffects", "jdn.tint", function()
    if not state.on then return end
    local n, d = state.night, state.dusk
    if n < 0.02 and d < 0.02 then return end
    cm["$pp_colour_addr"] = d * 0.025 * (1 - n)
    cm["$pp_colour_addg"] = d * 0.008 * (1 - n)
    cm["$pp_colour_addb"] = n * 0.018
    cm["$pp_colour_brightness"] = -n * 0.03
    cm["$pp_colour_contrast"] = 1 + n * 0.06
    cm["$pp_colour_colour"] = 1 - n * 0.28
    DrawColorModify(cm)
end)

-- при выгрузке/перезагрузке Lua возвращаем родное небо
hook.Add("ShutDown", "jdn.sky", function() applySky(nil) end)


-- ===== игровое время сверху по центру экрана =====
local function clockFont()
    local s = math.max(14, math.ceil(20 * ScrH() / 1080))
    surface.CreateFont('jdn.Clock', {font = 'Montserrat Medium', size = s, weight = 700, extended = true, antialias = true})
    surface.CreateFont('jdn.ClockSub', {font = 'Montserrat Medium', size = math.max(11, math.ceil(13 * ScrH() / 1080)), weight = 500, extended = true, antialias = true})
end
clockFont()
hook.Add('OnScreenSizeChanged', 'jdn.ClockFont', clockFont)

local RNDX_ok, RNDX = pcall(include, 'autorun/client/rndx.lua')
hook.Add('HUDPaint', 'jdn.Clock', function()
    if not state.on or not state.hour then return end
    local k = ScrH() / 1080
    local t = JDN.Clock(state.hour)
    local sub = state.night > 0.6 and 'ночь' or (state.hour < 12 and state.night > 0.05 and 'утро') or (state.night > 0.05 and 'вечер') or 'день'
    surface.SetFont('jdn.Clock')
    local tw, th = surface.GetTextSize(t)
    surface.SetFont('jdn.ClockSub')
    local sw = surface.GetTextSize(sub)
    local w, h = tw + sw + math.ceil(34 * k), math.ceil(34 * k)
    local topOff = (GloriousUI and GloriousUI.TopOffset and GloriousUI.TopOffset > math.ceil(20 * k)) and GloriousUI.TopOffset or math.ceil(10 * k)
    local x, y = ScrW() / 2 - w / 2, topOff
    if RNDX_ok and istable(RNDX) then
        RNDX.Draw(math.ceil(8 * k), x, y, w, h, Color(24, 22, 23, 200))
        RNDX.DrawOutlined(math.ceil(8 * k), x, y, w, h, Color(255, 255, 255, 20), 1)
    else
        draw.RoundedBox(8, x, y, w, h, Color(24, 22, 23, 200))
    end
    draw.SimpleText(t, 'jdn.Clock', x + math.ceil(12 * k), y + h / 2, Color(255, 255, 255), 0, 1)
    draw.SimpleText(sub, 'jdn.ClockSub', x + math.ceil(12 * k) + tw + math.ceil(10 * k), y + h / 2 + 1, Color(255, 255, 255, 128), 0, 1)
end)
