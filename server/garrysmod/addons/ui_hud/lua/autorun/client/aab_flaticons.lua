--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/aab_flaticons.lua <
    > Callstack:  <
]]

-- Общий набор иконок Flaticon (UIcons, Freepik — «Icons by Flaticon»): HUD, ALT, админ-меню, объявления.
-- Данные (белые PNG 128x128 в base64) — в aab_flaticons_d*.lua; при первом обращении иконка распаковывается
-- в data/flaticons/<имя>.png и грузится как материал. Иконки белые — цвет задаётся при рисовании.
--   FlatIcons.Mat('heart')                      -> IMaterial или nil
--   FlatIcons.Draw('heart', x, y, size, color)  -> true, если нарисовано
FlatIcons = FlatIcons or {Data = {}}
local F = FlatIcons
F.Data = F.Data or {}
local VER = 1
local cache = {}

function F.Mat(name)
    local m = cache[name]
    if m ~= nil then return m or nil end
    local b64 = F.Data[name]
    if not b64 then cache[name] = false return nil end
    local path = 'flaticons/' .. name .. '_v' .. VER .. '.png'
    if not file.Exists(path, 'DATA') then
        file.CreateDir('flaticons')
        local raw = util.Base64Decode(b64)
        if not raw then cache[name] = false return nil end
        file.Write(path, raw)
    end
    m = Material('data/' .. path, 'smooth mips')
    if m:IsError() then cache[name] = false return nil end
    cache[name] = m
    return m
end

function F.Draw(name, x, y, size, col)
    local m = F.Mat(name)
    if not m then return false end
    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(m)
    surface.DrawTexturedRect(x, y, size, size)
    return true
end

