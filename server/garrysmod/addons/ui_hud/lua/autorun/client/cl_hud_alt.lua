--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_hud_alt.lua <
    > Callstack:  <
]]

-- ALT: информация о городе по бокам экрана + компас с координатами (стиль GloriousHUD)
-- законы города показываются только по ALT (панель из cl_laws.lua, справа сверху)
local alpha = 0
local dirs = {[0] = 'С', [45] = 'СВ', [90] = 'В', [135] = 'ЮВ', [180] = 'Ю', [225] = 'ЮЗ', [270] = 'З', [315] = 'СЗ'}

local function pct(v)
    v = tonumber(v) or 0
    if v <= 1 then v = v * 100 end
    return math.Round(v) .. '%'
end

local function canShow()
    if not input.IsKeyDown(KEY_LALT) then return false end
    if gui.IsGameUIVisible() or vgui.GetKeyboardFocus() then return false end
    local lp = LocalPlayer()
    return IsValid(lp) and lp:Alive()
end

-- ===== нарисованные иконки разделов =====
local function poly(pts, x, y, sz)
    local t = {}
    for i, p in ipairs(pts) do t[i] = {x = x + p[1] * sz, y = y + p[2] * sz} end
    draw.NoTexture()
    surface.DrawPoly(t)
end
local function rect(x, y, sz, a, b, c, d, col) draw.RoundedBox(0, x + a * sz, y + b * sz, c * sz, d * sz, col) end
local function circle(x, y, sz, cx, cy, r, col)
    local R = math.max(r * sz, 1)
    draw.RoundedBox(R, x + cx * sz - R, y + cy * sz - R, R * 2, R * 2, col)
end

local icons = {}
function icons.city(x, y, sz, col) -- три дома с окнами
    rect(x, y, sz, 0.12, 0.42, 0.22, 0.46, col)
    rect(x, y, sz, 0.38, 0.14, 0.26, 0.74, col)
    rect(x, y, sz, 0.68, 0.30, 0.20, 0.58, col)
    local dark = Color(40, 40, 40, col.a)
    for _, wy in ipairs({0.24, 0.40, 0.56}) do rect(x, y, sz, 0.45, wy, 0.12, 0.08, dark) end
    rect(x, y, sz, 0.18, 0.54, 0.10, 0.08, dark)
    rect(x, y, sz, 0.73, 0.42, 0.10, 0.08, dark)
end
function icons.shield(x, y, sz, col) -- армия
    surface.SetDrawColor(col)
    poly({{0.18, 0.14}, {0.82, 0.14}, {0.82, 0.50}, {0.50, 0.88}, {0.18, 0.50}}, x, y, sz)
    -- две полосы-шеврона
    surface.SetDrawColor(Color(40, 40, 40, col.a))
    for _, oy in ipairs({0, 0.18}) do -- каждый шеврон из двух выпуклых половинок
        poly({{0.30, 0.30 + oy}, {0.50, 0.42 + oy}, {0.50, 0.52 + oy}, {0.30, 0.40 + oy}}, x, y, sz)
        poly({{0.50, 0.42 + oy}, {0.70, 0.30 + oy}, {0.70, 0.40 + oy}, {0.50, 0.52 + oy}}, x, y, sz)
    end
end
function icons.tax(x, y, sz, col, G) -- монета с %
    circle(x, y, sz, 0.5, 0.5, 0.38, col)
    circle(x, y, sz, 0.5, 0.5, 0.30, Color(40, 40, 40, col.a))
    draw.SimpleText('%', G.font, x + sz * 0.5, y + sz * 0.5, col, 1, 1)
end
function icons.economy(x, y, sz, col) -- столбики графика со стрелкой вверх
    rect(x, y, sz, 0.14, 0.58, 0.16, 0.28, col)
    rect(x, y, sz, 0.40, 0.44, 0.16, 0.42, col)
    rect(x, y, sz, 0.66, 0.30, 0.16, 0.56, col)
    surface.SetDrawColor(col)
    poly({{0.58, 0.10}, {0.90, 0.10}, {0.90, 0.22}, {0.58, 0.22}}, x, y, sz)
    poly({{0.78, 0.10}, {0.90, 0.10}, {0.90, 0.40}, {0.78, 0.40}}, x, y, sz)
end
function icons.people(x, y, sz, col) -- депутаты
    local back = Color(col.r, col.g, col.b, col.a * 0.55)
    circle(x, y, sz, 0.68, 0.30, 0.12, back)
    draw.RoundedBox(math.max(sz * 0.1, 1), x + sz * 0.50, y + sz * 0.46, sz * 0.36, sz * 0.34, back)
    circle(x, y, sz, 0.38, 0.34, 0.14, col)
    draw.RoundedBox(math.max(sz * 0.12, 1), x + sz * 0.16, y + sz * 0.52, sz * 0.44, sz * 0.36, col)
end

-- иконки Flaticon (aab_flaticons.lua), у каждого раздела свой цвет; без набора — нарисованные выше
local function flat(name, col, fallback)
    return function(x, y, sz, c, G)
        local cc = ColorAlpha(col, c.a)
        if FlatIcons and FlatIcons.Draw(name, x, y, sz, cc) then return end
        fallback(x, y, sz, cc, G)
    end
end
icons.city = flat('city', Color(90, 190, 255), icons.city)
icons.shield = flat('soldier', Color(120, 200, 110), icons.shield)
icons.economy = flat('chart', Color(255, 200, 80), icons.economy)
icons.tax = flat('percent', Color(240, 120, 90), icons.tax)
icons.people = flat('users', Color(185, 160, 255), icons.people)

-- ===== раздел: заголовок с иконкой + строки =====
local function section(G, S, a, x, y, w, title, icon, rows)
    local headH, rowH, pad = S(38), S(30), S(5)
    local h = pad + headH + pad + #rows * (rowH + S(4))
    G.Box(x, y, w, h, a)
    G.Shape(x + pad, y + pad, headH, headH, a)
    icon(x + pad + S(6), y + pad + S(6), headH - S(12), ColorAlpha(G.col.white, 255 * a), G)
    G.Shape(x + pad * 2 + headH, y + pad, w - pad * 3 - headH, headH, a)
    draw.SimpleText(title, G.fontTop, x + pad * 2 + headH + S(12), y + pad + headH / 2, ColorAlpha(G.col.text, 255 * a), 0, 1)

    local cy = y + pad * 2 + headH
    for _, r in ipairs(rows) do
        G.Shape(x + pad, cy, w - pad * 2, rowH, a)
        if r.bar then
            local bw = w - pad * 2 - S(20)
            draw.RoundedBox(S(4), x + pad + S(10), cy + S(8), bw, rowH - S(16), Color(255, 255, 255, 30 * a))
            local f = math.Clamp(r.bar, 0, 1)
            if f > 0 then draw.RoundedBox(S(4), x + pad + S(10), cy + S(8), bw * f, rowH - S(16), ColorAlpha(r.col or G.col.blue, 230 * a)) end
            draw.SimpleText(r.text or '', G.fontSmall, x + w / 2, cy + rowH / 2, Color(255, 255, 255, 255 * a), 1, 1)
        else
            draw.SimpleText(r[1], G.font, x + S(16), cy + rowH / 2, Color(255, 255, 255, 150 * a), 0, 1)
            local c = r[3] or G.col.text
            draw.SimpleText(r[2] or '', G.font, x + w - S(16), cy + rowH / 2, ColorAlpha(c, 255 * a), TEXT_ALIGN_RIGHT, 1)
        end
        cy = cy + rowH + S(4)
    end
    return y + h + S(10)
end

local function drawCompass(G, S, a)
    local lp = LocalPlayer()
    local yaw = (-lp:EyeAngles().y + 90) % 360 -- 0 = север (+Y карты)
    local w, h = S(460), S(58)
    local x, y = ScrW() / 2 - w / 2, (G.TopOffset or S(10))
    G.Box(x, y, w, h, a)
    G.Shape(x + S(5), y + S(5), w - S(10), S(30), a)

    local cx, half = x + w / 2, (w - S(10)) / 2
    local span = 90 -- видно ±90°
    render.SetScissorRect(x + S(5), y + S(5), x + w - S(5), y + S(35), true)
    for deg = 0, 359, 15 do
        local d = (deg - yaw + 540) % 360 - 180
        if math.abs(d) <= span + 10 then
            local px = cx + d / span * half
            local label = dirs[deg]
            local fade = 1 - math.abs(d) / (span + 10)
            if label then
                draw.SimpleText(label, G.font, px, y + S(20), ColorAlpha(deg == 0 and G.col.red or G.col.text, 255 * a * fade), 1, 1)
            else
                draw.RoundedBox(0, px - 1, y + S(14), 2, S(12), Color(255, 255, 255, 120 * a * fade))
            end
        end
    end
    render.SetScissorRect(0, 0, 0, 0, false)
    draw.RoundedBox(0, cx - 1, y + S(5), 2, S(6), ColorAlpha(G.col.red, 255 * a))

    local p = lp:GetPos()
    local info = string.format('%d°   X %d   Y %d   Z %d', math.Round(yaw) % 360, p.x, p.y, p.z)
    draw.SimpleText(info, G.fontSmall, cx, y + S(46), Color(255, 255, 255, 200 * a), 1, 1)
end

hook.Add('HUDPaint', 'GloriousUI.AltInfo', function()
    local G = GloriousUI
    if not G or not G.S then return end
    alpha = math.Approach(alpha, canShow() and 1 or 0, FrameTime() * 6)
    G.AltAlpha = alpha -- по нему показывается панель законов
    if alpha <= 0 then return end
    local S, a = G.S, alpha
    local W = ScrW()

    drawCompass(G, S, a)

    -- ===== слева: город, армия, налоги =====
    local lw = S(400)
    local lx, ly = S(10), S(115) -- ниже плашки безопасной зоны
    local mayors = TEAM_MAYOR and team.GetPlayers(TEAM_MAYOR) or {}
    local party = nw.GetGlobal('party')
    ly = section(G, S, a, lx, ly, lw, 'Город', icons.city, {
        {'Мэр', IsValid(mayors[1]) and mayors[1]:Name() or 'не избран', IsValid(mayors[1]) and Color(255, 200, 80) or nil},
        {'Казна города', rp.FormatMoney(tonumber(GetGlobalString('rp_kazna', '0')) or 0), Color(134, 205, 72)},
        {'Партия', (party and party ~= '') and party or 'не выбрана'},
    })

    local loy = nw.GetGlobal('loyality') or 0
    ly = section(G, S, a, lx, ly, lw, 'Армия', icons.shield, {
        {bar = loy / 100, text = 'Лояльность: ' .. loy .. '%', col = loy <= 30 and G.col.red or G.col.blue},
    })

    -- экономика города (вопросы мэру у хранилища банка)
    local E = rp and rp.economy
    if E then
        local lvl = E.Level()
        local ecol = lvl >= 50 and G.col.green or (lvl >= 25 and G.col.orange or G.col.red)
        ly = section(G, S, a, lx, ly, lw, 'Экономика', icons.economy, {
            {bar = lvl / 100, text = 'Экономика: ' .. lvl .. '%', col = ecol},
        })
    end

    local taxRows = {}
    local taxNet = nw.GetGlobal('taxData') or {}
    for i, t in ipairs(mayor_system and mayor_system.tax or {}) do
        taxRows[#taxRows + 1] = {t.name, pct(taxNet[i] or t.default)}
    end
    section(G, S, a, lx, ly, lw, 'Налоги', icons.tax, taxRows)

    -- ===== справа: депутаты под законами =====
    local rw = (G.TopWidth or S(440))
    local rx = W - S(10) - rw
    local ry = S(10)
    if IsValid(_G.LAWS_PANEL) then
        local _, py = _G.LAWS_PANEL:GetPos()
        ry = py + _G.LAWS_PANEL:GetTall() + S(10)
    end
    local partyOf = {}
    for p, list in pairs(nw.GetGlobal('deputats') or {}) do
        for pl in pairs(list) do if IsValid(pl) then partyOf[pl] = p end end
    end
    local depRows = {}
    for _, pl in ipairs(TEAM_DEP and team.GetPlayers(TEAM_DEP) or {}) do
        depRows[#depRows + 1] = {pl:Name(), partyOf[pl] or 'без партии', partyOf[pl] and Color(255, 200, 80) or Color(255, 255, 255, 120)}
    end
    if #depRows == 0 then depRows[1] = {'Депутатов нет', ''} end
    section(G, S, a, rx, ry, rw, 'Депутаты', icons.people, depRows)
end)

