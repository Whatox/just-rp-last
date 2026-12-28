-- "gamemodes\\darkrp\\gamemode\\modules\\rp_jdrugs\\jdrugs_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.jdrug = rp.jdrug or {}
local J = rp.jdrug
local RNDX = include('autorun/client/rndx.lua')

-- ===== шрифты =====
-- 3D2D (фиксированный размер, плашка сама масштабируется)
surface.CreateFont('jd.T', {font = 'Gilroy-Medium', size = 36, weight = 800, extended = true, antialias = true})
surface.CreateFont('jd.S', {font = 'Gilroy-Medium', size = 23, weight = 500, extended = true, antialias = true})
surface.CreateFont('jd.L', {font = 'Gilroy-Medium', size = 24, weight = 500, extended = true, antialias = true})
surface.CreateFont('jd.V', {font = 'Gilroy-Medium', size = 27, weight = 800, extended = true, antialias = true})
surface.CreateFont('jd.K', {font = 'Gilroy-Medium', size = 24, weight = 800, extended = true, antialias = true})
-- экран (мини-игры)
local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function screenFonts()
    surface.CreateFont('jd.gT', {font = 'Gilroy-Medium', size = S(30), weight = 800, extended = true, antialias = true})
    surface.CreateFont('jd.gS', {font = 'Gilroy-Medium', size = S(18), weight = 500, extended = true, antialias = true})
    surface.CreateFont('jd.gK', {font = 'Gilroy-Medium', size = S(34), weight = 800, extended = true, antialias = true})
end
screenFonts()
hook.Add('OnScreenSizeChanged', 'jd.fonts', screenFonts)

J.C = {
    bg = Color(20, 19, 20, 238), bg2 = Color(34, 32, 33, 255), bar = Color(255, 255, 255, 18),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 135), black = Color(16, 16, 16),
    red = Color(171, 43, 42), green = Color(80, 190, 110), amber = Color(240, 170, 60), blue = Color(66, 160, 230),
}
local C = J.C

-- ===== иконки (белая заливка, рисуются кодом) =====
local function circlePoly(x, y, r, seg)
    local p = {}
    seg = seg or 24
    for i = 0, seg - 1 do
        local a = math.rad(i / seg * -360)
        p[#p + 1] = {x = x + math.cos(a) * r, y = y + math.sin(a) * r}
    end
    return p
end
local function circle(x, y, r, col) surface.SetDrawColor(col) draw.NoTexture() surface.DrawPoly(circlePoly(x, y, r)) end
local function bar(cx, cy, len, w, ang, col)            -- повёрнутый прямоугольник
    local a = math.rad(ang)
    local dx, dy = math.cos(a) * len / 2, math.sin(a) * len / 2
    local nx, ny = -math.sin(a) * w / 2, math.cos(a) * w / 2
    surface.SetDrawColor(col) draw.NoTexture()
    local q = {{x = cx - dx - nx, y = cy - dy - ny}, {x = cx + dx - nx, y = cy + dy - ny}, {x = cx + dx + nx, y = cy + dy + ny}, {x = cx - dx + nx, y = cy - dy + ny}}
    surface.DrawPoly(q)
    surface.DrawPoly({q[4], q[3], q[2], q[1]})          -- обе стороны: DrawPoly рисует только по часовой
end
local function tri(a, b, c, col) surface.SetDrawColor(col) draw.NoTexture() surface.DrawPoly({a, b, c}) surface.DrawPoly({c, b, a}) end

local ICON = {}
ICON.drop = function(x, y, s, col, bg)                   -- капля (вода)
    circle(x, y + s * 0.16, s * 0.32, col)
    tri({x = x, y = y - s * 0.46}, {x = x + s * 0.29, y = y + s * 0.04}, {x = x - s * 0.29, y = y + s * 0.04}, col)
end
ICON.sun = function(x, y, s, col)                        -- солнце (свет)
    for i = 0, 7 do bar(x + math.cos(math.rad(i * 45)) * s * 0.36, y + math.sin(math.rad(i * 45)) * s * 0.36, s * 0.2, s * 0.08, i * 45, col) end
    circle(x, y, s * 0.22, col)
end
ICON.star = function(x, y, s, col)                       -- звезда (качество)
    local pts = {}
    for i = 0, 9 do
        local r = (i % 2 == 0) and s * 0.48 or s * 0.2
        local a = math.rad(-90 + i * 36)
        pts[i] = {x = x + math.cos(a) * r, y = y + math.sin(a) * r}
    end
    for i = 0, 9 do tri({x = x, y = y}, pts[i], pts[(i + 1) % 10], col) end
end
ICON.clock = function(x, y, s, col, bg)                  -- часы (время)
    circle(x, y, s * 0.46, col)
    circle(x, y, s * 0.34, bg or C.bg)
    bar(x, y - s * 0.12, s * 0.26, s * 0.08, 90, col)
    bar(x + s * 0.09, y, s * 0.2, s * 0.08, 0, col)
end
ICON.leaf = function(x, y, s, col, bg)                   -- лист (растение)
    local p = {}
    for i = 0, 23 do
        local a = math.rad(i * 15)
        local px, py = math.cos(a) * s * 0.46, math.sin(a) * s * 0.22
        local r = math.rad(-40)
        p[#p + 1] = {x = x + px * math.cos(r) - py * math.sin(r), y = y + px * math.sin(r) + py * math.cos(r)}
    end
    surface.SetDrawColor(col) draw.NoTexture() surface.DrawPoly(p)
    local rp2 = {} for i = #p, 1, -1 do rp2[#rp2 + 1] = p[i] end surface.DrawPoly(rp2)
    bar(x, y, s * 0.7, s * 0.05, -40, bg or C.bg)
end
ICON.flame = function(x, y, s, col)                      -- пламя (температура/горелка)
    circle(x, y + s * 0.14, s * 0.3, col)
    tri({x = x + s * 0.06, y = y - s * 0.5}, {x = x + s * 0.3, y = y + s * 0.06}, {x = x - s * 0.3, y = y + s * 0.06}, col)
    tri({x = x - s * 0.24, y = y - s * 0.24}, {x = x - s * 0.02, y = y}, {x = x - s * 0.3, y = y + s * 0.1}, col)
end
ICON.gas = function(x, y, s, col)                        -- баллон
    draw.RoundedBox(s * 0.14, x - s * 0.24, y - s * 0.3, s * 0.48, s * 0.74, col)
    draw.RoundedBox(2, x - s * 0.1, y - s * 0.46, s * 0.2, s * 0.14, col)
end
ICON.coin = function(x, y, s, col, bg)                   -- деньги
    circle(x, y, s * 0.46, col)
    draw.SimpleText('₽', 'jd.K', x, y, bg or C.bg, 1, 1)
end
ICON.snow = function(x, y, s, col)                       -- снежинка (заморозка)
    for i = 0, 2 do bar(x, y, s * 0.9, s * 0.09, i * 60, col) end
    circle(x, y, s * 0.12, col)
end
ICON.box = function(x, y, s, col, bg)                    -- ящик (загрузка)
    draw.RoundedBox(4, x - s * 0.42, y - s * 0.28, s * 0.84, s * 0.66, col)
    bar(x, y - s * 0.06, s * 0.84, s * 0.06, 0, bg or C.bg)
end
ICON.check = function(x, y, s, col)                      -- галочка
    bar(x - s * 0.16, y + s * 0.08, s * 0.34, s * 0.12, 45, col)
    bar(x + s * 0.1, y - s * 0.04, s * 0.6, s * 0.12, -50, col)
end
ICON.flask = function(x, y, s, col)                      -- колба (химия)
    draw.RoundedBox(2, x - s * 0.08, y - s * 0.46, s * 0.16, s * 0.3, col)
    tri({x = x - s * 0.08, y = y - s * 0.18}, {x = x + s * 0.08, y = y - s * 0.18}, {x = x + s * 0.4, y = y + s * 0.4}, col)
    tri({x = x - s * 0.08, y = y - s * 0.18}, {x = x + s * 0.4, y = y + s * 0.4}, {x = x - s * 0.4, y = y + s * 0.4}, col)
end
ICON.weight = function(x, y, s, col, bg)                 -- гиря (вес)
    circle(x, y - s * 0.3, s * 0.16, col)
    circle(x, y - s * 0.3, s * 0.08, bg or C.bg)
    draw.RoundedBox(s * 0.12, x - s * 0.38, y - s * 0.16, s * 0.76, s * 0.6, col)
end
ICON.hand = function(x, y, s, col)                       -- рука (действие)
    draw.RoundedBox(s * 0.1, x - s * 0.3, y - s * 0.05, s * 0.6, s * 0.46, col)
    for i = 0, 3 do draw.RoundedBox(s * 0.05, x - s * 0.28 + i * s * 0.15, y - s * 0.42, s * 0.11, s * 0.44, col) end
end
-- иконки Flaticon (jdrugs_icons*_cl.lua): распаковываем PNG в data/ и берём как материал; если нет — рисуем векторную
local iconMats = {}
local function iconMat(name)
    local m = iconMats[name]
    if m ~= nil then return m or nil end
    local b64 = J.IconData and J.IconData[name]
    if not b64 then return nil end
    local data = util.Base64Decode(b64)
    if not data then iconMats[name] = false return end
    file.CreateDir('jdrug_icons')
    local path = 'jdrug_icons/' .. name .. '.png'
    if file.Size(path, 'DATA') ~= #data then file.Write(path, data) end
    local mat = Material('data/' .. path, 'smooth mips')
    iconMats[name] = (mat and not mat:IsError()) and mat or false
    return iconMats[name] or nil
end
function J.Icon(name, x, y, s, col, bg)
    local m = iconMat(name)
    if m then
        surface.SetMaterial(m)
        surface.SetDrawColor(col or C.white)
        surface.DrawTexturedRect(x - s / 2, y - s / 2, s, s)
        return
    end
    local f = ICON[name] or ICON.box
    f(x, y, s, col or C.white, bg)
end

-- ===== плашка над предметом =====
-- o = {title, sub, icon, accent, rows = {{icon, label, value, frac, col}}, hint = {key, text}, lift}
local gradDown = Material('vgui/gradient-d')
function J.Panel(ent, o)
    local acc = o.accent or C.red
    local W = 640
    local H = 104 + #o.rows * 66 + (o.hint and 66 or 8)
    local top = ent:LocalToWorld(Vector(0, 0, ent:OBBMaxs().z)) + Vector(0, 0, 14 + (o.lift or 0))
    -- IgnoreZ ниже рисует плашку поверх всего, поэтому сами проверяем, что между глазами и предметом нет стены
    local eye = EyePos()
    local tr = util.TraceLine({ start = eye, endpos = ent:WorldSpaceCenter(), filter = { LocalPlayer(), ent }, mask = MASK_OPAQUE })
    if tr.Hit then
        tr = util.TraceLine({ start = eye, endpos = top, filter = { LocalPlayer(), ent }, mask = MASK_OPAQUE })
        if tr.Hit then return end
    end
    cam.Start3D2D(top, Angle(0, LocalPlayer():EyeAngles().y - 90, 90), 0.072)
    cam.IgnoreZ(true)                                     -- плашку видно и если она «внутри» модели
        local x, y = -W / 2, -H
        draw.RoundedBox(18, x - 2, y - 2, W + 4, H + 4, Color(acc.r, acc.g, acc.b, 70))   -- тонкая цветная рамка
        draw.RoundedBox(18, x, y, W, H, C.bg)
        surface.SetMaterial(gradDown)
        surface.SetDrawColor(acc.r, acc.g, acc.b, 45)
        surface.DrawTexturedRect(x + 8, y + 4, W - 16, 92)
        -- шапка
        circle(x + 58, y + 52, 34, acc)
        J.Icon(o.icon or 'box', x + 58, y + 52, 40, C.white, acc)
        draw.SimpleText(o.title or '', 'jd.T', x + 108, y + 36, C.white, 0, 1)
        if o.sub then draw.SimpleText(o.sub, 'jd.S', x + 108, y + 70, C.dim, 0, 1) end
        -- строки
        local cy = y + 104
        for _, r in ipairs(o.rows) do
            draw.RoundedBox(12, x + 16, cy, W - 32, 58, C.bg2)
            J.Icon(r[1], x + 46, cy + 29, 30, r.col or C.white, C.bg2)
            draw.SimpleText(r[2] or '', 'jd.L', x + 76, cy + (r.frac and 19 or 29), C.dim, 0, 1)
            draw.SimpleText(r[3] or '', 'jd.V', x + W - 32, cy + (r.frac and 19 or 29), r.col or C.white, 2, 1)
            if r.frac then
                draw.RoundedBox(5, x + 76, cy + 38, W - 124, 10, C.bar)
                local f = math.Clamp(r.frac, 0, 1)
                if f > 0 then draw.RoundedBox(5, x + 76, cy + 38, math.max(10, (W - 124) * f), 10, r.col or acc) end
            end
            cy = cy + 66
        end
        -- подсказка с клавишей
        if o.hint then
            surface.SetFont('jd.K')
            local isIcon = o.hint[1] == 'hand'
            local kw = isIcon and 44 or math.max(44, surface.GetTextSize(o.hint[1]) + 22)
            draw.RoundedBox(10, x + 16, cy + 4, kw, 44, C.white)
            if isIcon then J.Icon('hand', x + 16 + kw / 2, cy + 28, 30, C.black, C.white)
            else draw.SimpleText(o.hint[1], 'jd.K', x + 16 + kw / 2, cy + 26, C.black, 1, 1) end
            draw.SimpleText(o.hint[2], 'jd.L', x + 30 + kw, cy + 26, C.white, 0, 1)
        end
    cam.IgnoreZ(false)
    cam.End3D2D()
end

function J.Time(sec)
    sec = math.max(0, math.floor(sec))
    return string.format('%d:%02d', sec / 60, sec % 60)
end

-- ===== мини-игры =====
-- keys  — «нажми клавиши по порядку» (6 клавиш, 6 секунд)
-- skill — «попади в зону»: бегунок ходит туда-сюда, жми ПРОБЕЛ, когда он в зелёной зоне (3 попытки)
local game
local function finish(score)
    if not game or game.done then return end
    game.done = true
    net.Start('jdrug.GameResult') net.WriteUInt(game.token, 16) net.WriteUInt(math.Clamp(math.floor(score * 100), 0, 100), 7) net.SendToServer()
    local p = game.panel
    if IsValid(p) then
        p.result = score
        timer.Simple(0.9, function() if IsValid(p) then p:AlphaTo(0, 0.2, 0, function() if IsValid(p) then p:Remove() end end) end end)
    end
    surface.PlaySound(score >= 0.67 and 'buttons/button14.wav' or (score > 0 and 'buttons/button17.wav' or 'buttons/button10.wav'))
end

local KEYS = {{KEY_W, 'W'}, {KEY_A, 'A'}, {KEY_S, 'S'}, {KEY_D, 'D'}, {KEY_Q, 'Q'}, {KEY_R, 'R'}}
net.Receive('jdrug.Game', function()
    local token, kind, title, sub = net.ReadUInt(16), net.ReadString(), net.ReadString(), net.ReadString()
    if game and IsValid(game.panel) then game.panel:Remove() end
    game = {token = token, kind = kind, start = RealTime(), done = false}

    local p = vgui.Create('EditablePanel')
    game.panel = p
    local W, H = S(560), S(250)
    p:SetSize(W, H)
    p:SetPos(ScrW() / 2 - W / 2, ScrH() * 0.62 - H / 2)
    p:MakePopup()
    p:SetKeyboardInputEnabled(true)
    p:SetMouseInputEnabled(false)
    p:SetAlpha(0)
    p:AlphaTo(255, 0.15)

    if kind == 'keys' then
        game.seq, game.pos, game.ok, game.limit = {}, 1, 0, 6.5
        for i = 1, 6 do game.seq[i] = KEYS[math.random(#KEYS)] end
        game.marks = {}
    else
        game.round, game.hits, game.limit = 1, 0, 14
        game.zone = math.Rand(0.15, 0.7)
        game.zw = 0.2
        game.speed = 0.9
        game.marks = {}
    end

    p.OnKeyCodePressed = function(_, key)
        if game.done then return end
        if key == KEY_ESCAPE then return finish(0) end
        if game.kind == 'keys' then
            local want = game.seq[game.pos]
            if not want then return end
            local good = key == want[1]
            game.marks[game.pos] = good
            if good then game.ok = game.ok + 1 surface.PlaySound('buttons/blip1.wav') else surface.PlaySound('buttons/button16.wav') end
            game.pos = game.pos + 1
            if game.pos > #game.seq then finish(game.ok / #game.seq) end
        elseif key == KEY_SPACE then
            local t = RealTime() - game.start
            local m = math.abs((t * game.speed) % 2 - 1)            -- 0..1..0
            local hit = m >= game.zone and m <= game.zone + game.zw
            game.marks[game.round] = hit
            if hit then game.hits = game.hits + 1 surface.PlaySound('buttons/blip1.wav') else surface.PlaySound('buttons/button16.wav') end
            game.round = game.round + 1
            if game.round > 3 then return finish(game.hits / 3) end
            game.zone = math.Rand(0.1, 0.72)
            game.zw = game.zw - 0.03
            game.speed = game.speed + 0.35
        end
    end
    p.Think = function()
        if not game.done and RealTime() - game.start > game.limit then
            finish(game.kind == 'keys' and (game.ok / #game.seq) or (game.hits / 3))
        end
    end
    p.Paint = function(self, w, h)
        if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h, nil, S(16), S(16), S(16), S(16)) end
        draw.RoundedBox(S(16), 0, 0, w, h, C.bg)
        draw.RoundedBox(S(3), S(24), S(26), S(5), S(30), C.red)
        draw.SimpleText(title, 'jd.gT', S(40), S(41), C.white, 0, 1)
        draw.SimpleText(sub, 'jd.gS', S(24), S(80), C.dim, 0, 1)
        local left = math.max(0, game.limit - (RealTime() - game.start))
        draw.RoundedBox(S(3), S(24), h - S(22), (w - S(48)) * (left / game.limit), S(6), C.red)
        if game.kind == 'keys' then
            local bw, gap = S(68), S(14)
            local total = #game.seq * bw + (#game.seq - 1) * gap
            local bx = w / 2 - total / 2
            for i, k in ipairs(game.seq) do
                local mk = game.marks[i]
                local col = mk == true and C.green or (mk == false and C.red or (i == game.pos and C.white or C.bg2))
                draw.RoundedBox(S(12), bx, S(110), bw, bw, col)
                draw.SimpleText(k[2], 'jd.gK', bx + bw / 2, S(110) + bw / 2, (i == game.pos and mk == nil) and C.black or C.white, 1, 1)
                bx = bx + bw + gap
            end
        else
            local bx, by, bw, bh = S(24), S(118), w - S(48), S(44)
            draw.RoundedBox(S(10), bx, by, bw, bh, C.bg2)
            draw.RoundedBox(S(8), bx + bw * game.zone, by, bw * game.zw, bh, Color(80, 190, 110, 200))
            local t = RealTime() - game.start
            local m = math.abs((t * game.speed) % 2 - 1)
            if game.done then m = m end
            draw.RoundedBox(S(4), bx + bw * m - S(4), by - S(8), S(8), bh + S(16), C.white)
            for i = 1, 3 do
                local mk = game.marks[i]
                draw.RoundedBox(S(6), w / 2 - S(54) + (i - 1) * S(40), S(178), S(28), S(10), mk == true and C.green or (mk == false and C.red or C.bar))
            end
        end
        if self.result then
            draw.RoundedBox(S(16), 0, 0, w, h, Color(20, 19, 20, 220))
            draw.SimpleText(self.result >= 0.67 and 'Отлично!' or (self.result > 0 and 'Неплохо' or 'Неудача'), 'jd.gT', w / 2, h / 2 - S(10), self.result >= 0.67 and C.green or (self.result > 0 and C.amber or C.red), 1, 1)
            draw.SimpleText('Бонус: ' .. math.floor(self.result * 100) .. '%', 'jd.gS', w / 2, h / 2 + S(26), C.dim, 1, 1)
        end
    end
end)
