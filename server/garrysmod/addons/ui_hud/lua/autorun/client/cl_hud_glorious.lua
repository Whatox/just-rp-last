--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_hud_glorious.lua <
    > Callstack:  <
]]

-- Общий стиль GloriousHUD для всех плашек худа + уведомления и новости
GloriousUI = GloriousUI or {}
local G = GloriousUI

-- масштаб под разрешение: 1.0 на 1080p, 0.67 на 720p, 1.33 на 1440p и т.д.
G.K = 1
function G.S(v) return math.Round(v * G.K) end
function G.Fonts()
    G.K = math.Clamp(ScrH() / 1080, 0.6, 2)
    local S = G.S
    surface.CreateFont('glorioushud.font.playerhud', {font = 'Montserrat Medium', size = S(19), weight = 500, extended = true})
    surface.CreateFont('glorioushud.font.small', {font = 'Montserrat Medium', size = S(16), weight = 500, extended = true})
    surface.CreateFont('glorioushud.font.top', {font = 'Montserrat Semibold', size = S(23), weight = 600, extended = true})
    surface.CreateFont('glorioushud.font.mid', {font = 'Montserrat Medium', size = S(18), weight = 500, extended = true})
    surface.CreateFont('glorioushud.font.glyph', {font = 'Montserrat Bold', size = S(14), weight = 800, extended = true})
    G.TopWidth = S(440) -- ширина плашки законов
end
G.Fonts()
hook.Add('OnScreenSizeChanged', 'GloriousUI.Scale', function() G.Fonts() hook.Run('GloriousUI.Rescale') end)
local S = G.S

G.col = {
    bg = Color(40, 40, 40, 170),
    shape = Color(40, 40, 40, 255),
    text = Color(255, 255, 255),
    dim = Color(255, 255, 255, 140),
    white = Color(255, 255, 255),
    blue = Color(0, 57, 230),
    red = Color(215, 20, 20),
    green = Color(0, 200, 80),
    orange = Color(255, 140, 0),
}

G.font = 'glorioushud.font.playerhud'
G.fontSmall = 'glorioushud.font.small'
G.fontTop = 'glorioushud.font.top'   -- заголовки законов, ком.час
G.fontMid = 'glorioushud.font.mid'   -- текст законов, причина ком.часа
G.fontGlyph = 'glorioushud.font.glyph' -- символ в кружке уведомлений

-- большой квадрат-слот (size x size) с иконкой icon x icon
-- mat может быть именем иконки Flaticon (строка) — см. aab_flaticons.lua
local function resolveMat(mat)
    if isstring(mat) then return FlatIcons and FlatIcons.Mat(mat) end
    return mat
end
G.ResolveMat = resolveMat

function G.BigSlot(x, y, size, icon, mat, col, glyph)
    G.Shape(x, y, size, size)
    mat = resolveMat(mat)
    col = col or G.col.white
    if mat and not mat:IsError() then
        surface.SetDrawColor(col)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(x + (size - icon) / 2, y + (size - icon) / 2, icon, icon)
    elseif glyph then
        draw.SimpleText(glyph, G.fontTop, x + size / 2, y + size / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

function G.Box(x, y, w, h, a)
    local c = G.col.bg
    draw.RoundedBox(0, x, y, w, h, a and ColorAlpha(c, c.a * a) or c)
end

function G.Shape(x, y, w, h, a)
    local c = G.col.shape
    draw.RoundedBox(0, x, y, w, h, a and ColorAlpha(c, c.a * a) or c)
end

-- квадрат 30x30 с иконкой 24x24 (или символом, если иконки нет)
function G.IconSlot(x, y, mat, col, a, glyph)
    G.Shape(x, y, S(30), S(30), a)
    mat = resolveMat(mat)
    col = col or G.col.white
    if a then col = ColorAlpha(col, col.a * a) end
    if mat and not mat:IsError() then
        surface.SetDrawColor(col)
        surface.SetMaterial(mat)
        surface.DrawTexturedRect(x + S(3), y + S(3), S(24), S(24))
    elseif glyph then
        -- символ в кружке (как «ⓘ» на референсе)
        local cx, cy, r = x + S(15), y + S(15), S(10)
        local th = math.max(S(2), 2)
        draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, col)
        local inner = G.col.shape
        draw.RoundedBox(r - th, cx - r + th, cy - r + th, (r - th) * 2, (r - th) * 2, a and ColorAlpha(inner, inner.a * a) or inner)
        draw.SimpleText(glyph, G.fontGlyph or G.fontSmall, cx, cy, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- строка «иконка + текст» высотой 40, возвращает ширину
function G.Row(x, y, mat, text, textcol, iconcol, a, glyph)
    surface.SetFont(G.font)
    local tw = surface.GetTextSize(text)
    local w = S(40) + tw + S(21)
    G.Box(x, y, w, S(40), a)
    G.IconSlot(x + S(5), y + S(5), mat, iconcol, a, glyph)
    G.Shape(x + S(40), y + S(5), tw + S(16), S(30), a)
    local tc = textcol or G.col.text
    draw.SimpleText(text, G.font, x + S(48), y + S(20), a and ColorAlpha(tc, tc.a * a) or tc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    return w
end

function G.RowWidth(text)
    surface.SetFont(G.font)
    return S(40) + surface.GetTextSize(text) + S(21)
end

-- ===================== Уведомления (notification.AddLegacy) =====================
local notifs = {}
local typeInfo = {
    [NOTIFY_GENERIC or 0] = {G.col.white, 'i'},
    [NOTIFY_ERROR or 1] = {G.col.red, '!'},
    [NOTIFY_UNDO or 2] = {G.col.orange, '«'},
    [3] = {G.col.green, '+'}, -- в нашем режиме 3 = NOTIFY_SUCCESS
    [NOTIFY_CLEANUP or 4] = {G.col.green, '+'},
}

local function addLegacy(text, ntype, length)
    text = tostring(text or ''):Trim()
    if text:sub(1, 1) == '#' then text = language.GetPhrase(text) end
    if text == '' then return end
    table.insert(notifs, 1, {text = text, type = ntype or 0, die = CurTime() + (length or 5), alpha = 0, y = 0})
    if cvar and cvar.GetValue and cvar.GetValue('notification_sound') then
        surface.PlaySound('ambient/water/drip4.wav')
    end
end

local function addProgress(id, text, frac)
    for _, v in ipairs(notifs) do
        if v.id == id then v.text = text v.frac = frac return end
    end
    table.insert(notifs, 1, {text = text, id = id, progress = true, frac = frac, alpha = 0, y = 0})
end

local function kill(id)
    for _, v in ipairs(notifs) do
        if v.id == id then v.die = CurTime() end
    end
end

local function installNotify()
    notification.AddLegacy = addLegacy
    notification.AddProgress = addProgress
    notification.Kill = kill
    hook.Remove('DrawOverlay', 'NotificationSystem_Final')
end
installNotify()

hook.Add('HUDPaint', 'GloriousUI.Notify', function()
    local W, H = ScrW(), ScrH()
    local bottom = H - S(110) -- над блоком патронов
    local lp = LocalPlayer()
    if IsValid(lp) and lp:InVehicle() then bottom = H - S(245) end -- над худом транспорта

    local stack = 0
    for i = #notifs, 1, -1 do
        local v = notifs[i]
        local alive = v.progress and not v.die or (v.die and v.die > CurTime())
        v.alpha = math.Approach(v.alpha, alive and 1 or 0, FrameTime() * 4)
        if not alive and v.alpha <= 0 then table.remove(notifs, i) end
    end

    for _, v in ipairs(notifs) do
        surface.SetFont(G.font)
        local tw = surface.GetTextSize(v.text)
        local w = S(40) + tw + S(21)
        v.y = Lerp(FrameTime() * 10, v.y, stack)
        local x, y = W - S(10) - w, bottom - S(40) - v.y
        local info = typeInfo[v.type] or typeInfo[0]

        G.Row(x, y, nil, v.text, nil, info[1], v.alpha, v.progress and '…' or info[2])
        if v.progress then
            local pw = w - S(40)
            if v.frac then
                draw.RoundedBox(0, x + S(40), y + S(35), pw * math.Clamp(v.frac, 0, 1), S(5), ColorAlpha(G.col.green, 255 * v.alpha))
            else
                local p = (pw / 2 - S(10)) * math.sin(CurTime() * 5)
                draw.RoundedBox(0, x + S(40) + pw / 2 - S(10) + p, y + S(35), S(20), S(5), ColorAlpha(G.col.green, 255 * v.alpha))
            end
        else
            -- полоска оставшегося времени в цвет типа
            local left = math.Clamp((v.die - CurTime()) / 5, 0, 1)
            draw.RoundedBox(0, x, y + S(38), w * left, math.max(S(2), 1), ColorAlpha(info[1], 255 * v.alpha))
        end
        stack = stack + S(50)
    end
end)

-- ===================== Новости (rp.FlashNotify) =====================
local flashes = {}
local newsMat = Material('cloud/hud/rules_cloud.png', 'smooth mips')

local function flashNotify(title, text)
    table.insert(flashes, 1, {title = tostring(title or ''), text = tostring(text or ''), die = CurTime() + 4, alpha = 0})
    while #flashes > 4 do table.remove(flashes) end
end

local function installFlash()
    if rp then rp.FlashNotify = flashNotify end
end

hook.Add('HUDPaint', 'GloriousUI.Flash', function()
    local W = ScrW()
    local y = G.TopOffset or S(60)
    for i = #flashes, 1, -1 do
        local v = flashes[i]
        v.alpha = math.Approach(v.alpha, v.die > CurTime() and 1 or 0, FrameTime() * 4)
        if v.die <= CurTime() and v.alpha <= 0 then table.remove(flashes, i) end
    end
    for _, v in ipairs(flashes) do
        local lines = string.Explode('\n', v.text)
        surface.SetFont(G.font)
        local tw = surface.GetTextSize(v.title)
        for _, l in ipairs(lines) do tw = math.max(tw, surface.GetTextSize(l)) end
        local w = S(40) + tw + S(21)
        local lh = S(22)
        local bodyH = #lines * lh + S(10)
        local x = W / 2 - w / 2
        local a = v.alpha

        G.Box(x, y, w, S(45) + bodyH, a)
        G.IconSlot(x + S(5), y + S(5), 'newspaper', Color(90, 200, 255), a, 'i')
        G.Shape(x + S(40), y + S(5), w - S(45), S(30), a)
        draw.SimpleText(v.title, G.font, x + S(48), y + S(20), ColorAlpha(G.col.text, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        G.Shape(x + S(5), y + S(40), w - S(10), bodyH, a)
        for i, l in ipairs(lines) do
            draw.SimpleText(l, G.font, x + S(13), y + S(45) + (i - 1) * lh, ColorAlpha(G.col.text, 255 * a), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
        -- полоса времени
        draw.RoundedBox(0, x, y + S(43) + bodyH, w * math.Clamp((v.die - CurTime()) / 4, 0, 1), math.max(S(2), 1), ColorAlpha(G.col.red, 255 * a))
        y = y + S(55) + bodyH
    end
end)

hook.Add('InitPostEntity', 'GloriousUI.Install', function()
    installNotify()
    installFlash()
    timer.Simple(3, function() installNotify() installFlash() end)
end)
hook.Add('OnGamemodeLoaded', 'GloriousUI.Install', function() installFlash() end)
installFlash()

concommand.Add('glorious_test', function()
    notification.AddLegacy('Тестовое уведомление', NOTIFY_GENERIC, 5)
    notification.AddLegacy('Ошибка: что-то пошло не так', NOTIFY_ERROR, 5)
    notification.AddLegacy('Успешно!', NOTIFY_SUCCESS or 3, 5)
    rp.FlashNotify('Новости', 'Андрей в розыске!\nПричина: Побег из тюрьмы')
end)

