--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/dex/dex_style.lua <
    > Callstack: addons/dex_serialkiller/lua/autorun/sh_dex_config.lua:55 <
]]

-- Общая стилистика JUST RP для аддона Декстера: тёмные панели, красный акцент, Gilroy.
if SERVER then return end

DEX_UI = DEX_UI or {}
local U = DEX_UI

local RNDX
do
    local ok, lib = pcall(include, "autorun/client/rndx.lua")
    if ok and istable(lib) then RNDX = lib end
end

U.Col = {
    Bg        = Color(24, 22, 23, 235),
    Bg2       = Color(32, 30, 31, 240),
    Card      = Color(36, 34, 35, 245),
    Outline   = Color(255, 255, 255, 20),
    Outline2  = Color(255, 255, 255, 40),
    Accent    = Color(171, 43, 42),
    AccentDim = Color(171, 43, 42, 90),
    AccentHi  = Color(215, 35, 35),
    White     = Color(255, 255, 255),
    Dim       = Color(255, 255, 255, 128),
    Dim2      = Color(255, 255, 255, 70),
    Green     = Color(90, 200, 110),
    Shadow    = Color(0, 0, 0, 160),
}

function U.S(v) return math.ceil(v * (ScrH() / 1080)) end

local function makeFonts()
    local S = U.S
    for _, sz in ipairs({12, 14, 16, 18, 20, 22, 24, 28, 32, 40}) do
        surface.CreateFont("Dex.F" .. sz, {font = "Gilroy-Medium", size = S(sz), weight = 500, antialias = true, extended = true})
        surface.CreateFont("Dex.B" .. sz, {font = "Gilroy-Medium", size = S(sz), weight = 800, antialias = true, extended = true})
    end
    -- шрифты для 3D2D-экрана телефона (фиксированный размер, экран сам масштабируется)
    for _, sz in ipairs({16, 18, 20, 22, 24, 28, 32}) do
        surface.CreateFont("Dex.P" .. sz, {font = "Gilroy-Medium", size = sz, weight = 600, antialias = true, extended = true})
    end
end
makeFonts()
hook.Add("OnScreenSizeChanged", "Dex.UI.Fonts", makeFonts)

-- Скруглённая панель (через RNDX, если он есть; в 3D2D — обычный RoundedBox)
function U.Box(r, x, y, w, h, col, plain)
    if RNDX and not plain then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end
end

function U.Outline(r, x, y, w, h, col, th, plain)
    if RNDX and not plain then RNDX.DrawOutlined(r, x, y, w, h, col, th or 1) return end
    surface.SetDrawColor(col)
    for i = 0, (th or 1) - 1 do surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2) end
end

-- Фоновая панель HUD: размытие + тёмная подложка + тонкая обводка
function U.Panel(x, y, w, h, r)
    r = r or U.S(10)
    if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(x, y, w, h, nil, r, r, r, r) end
    U.Box(r, x, y, w, h, U.Col.Bg)
    U.Outline(r, x, y, w, h, U.Col.Outline, 1)
end

-- Подсказка «[клавиша] действие» в стиле HUD сервера
function U.KeyHint(key, text, cx, y, active)
    local S = U.S
    surface.SetFont("Dex.B18")
    local kw = math.max(S(30), select(1, surface.GetTextSize(key)) + S(16))
    surface.SetFont("Dex.F18")
    local tw = select(1, surface.GetTextSize(text))
    local h = S(34)
    local w = kw + S(10) + tw + S(18) + S(6)
    local x = cx - w / 2
    U.Panel(x, y, w, h, S(8))
    U.Box(S(6), x + S(3), y + S(3), kw, h - S(6), active == false and U.Col.Bg2 or U.Col.Accent)
    draw.SimpleText(key, "Dex.B18", x + S(3) + kw / 2, y + h / 2, U.Col.White, 1, 1)
    draw.SimpleText(text, "Dex.F18", x + S(3) + kw + S(10), y + h / 2, active == false and U.Col.Dim or U.Col.White, 0, 1)
    return h
end

function U.Money(n)
    if rp and rp.FormatMoney then return rp.FormatMoney(n) end
    return tostring(n) .. "₽"
end

-- Уведомление: 0 — успех, 1 — ошибка, 2 — инфо
function U.Notify(kind, msg)
    if rp and rp.Notify then
        rp.Notify(kind == 1 and NOTIFY_ERROR or (kind == 0 and NOTIFY_GENERIC or NOTIFY_HINT), msg)
    else
        notification.AddLegacy(msg, kind == 1 and NOTIFY_ERROR or NOTIFY_GENERIC, 5)
    end
    if kind == 1 then surface.PlaySound("buttons/button10.wav") end
end

