--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/just_daynight/lua/autorun/sh_daynight.lua <
    > Callstack:  <
]]

-- JUST RP: смена дня и ночи.
-- Небо: поверх 2D-скайбокса карты рисуется свой «купол» (закат → ночное небо со звёздами и луной → рассвет),
-- днём остаётся родное небо карты. Свет: стиль освещения карты (engine.LightStyle 0), туман, фонари.
--
-- Откат без рестарта:   jdn_enabled 0   (в консоли сервера) — всё возвращается как было.
-- Полный откат:          удалить папку addons/just_daynight и перезапустить сервер.
-- Время:                 jdn_settime 21.5  (часы, суперадмин/консоль),  длина суток: jdn_daylength 48 (минут)

JDN = JDN or {}

if SERVER then
    AddCSLuaFile()
    CreateConVar("jdn_enabled", "1", {FCVAR_ARCHIVE}, "Смена дня и ночи (0 — выключить и вернуть как было)")
    CreateConVar("jdn_daylength", "48", {FCVAR_ARCHIVE}, "Длина игровых суток в реальных минутах")
end

-- игровое время в часах [0..24)
function JDN.Hour()
    local t0 = GetGlobalFloat("jdn_t0", 0)
    local h0 = GetGlobalFloat("jdn_h0", 12)
    local len = math.max(GetGlobalFloat("jdn_len", 48), 1) * 60   -- секунд на сутки
    return (h0 + (CurTime() - t0) / len * 24) % 24
end

function JDN.Enabled() return GetGlobalBool("jdn_on", false) end

-- «ночность» 0 (день) .. 1 (глубокая ночь), плавно
local function smooth(a, b, x) x = math.Clamp((x - a) / (b - a), 0, 1) return x * x * (3 - 2 * x) end
function JDN.Night(h)
    h = h or JDN.Hour()
    if h >= 12 then return smooth(18, 21.5, h) end
    return 1 - smooth(4.5, 7.5, h)
end

-- «закатность» — тёплый оттенок у горизонта на закате и рассвете
function JDN.Dusk(h)
    h = h or JDN.Hour()
    local function bump(c, w) local d = math.abs(h - c) return math.Clamp(1 - d / w, 0, 1) end
    return math.max(bump(19, 2), bump(5.8, 1.6))
end

function JDN.Clock(h)
    h = h or JDN.Hour()
    return string.format("%02d:%02d", math.floor(h), math.floor((h % 1) * 60))
end

