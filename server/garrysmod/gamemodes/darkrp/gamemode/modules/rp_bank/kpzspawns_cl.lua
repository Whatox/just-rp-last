-- "gamemodes\\darkrp\\gamemode\\modules\\rp_bank\\kpzspawns_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Окно «Спавны КПЗ» (C-меню, только root): точки, куда попадает арестованный на время КПЗ (до перевода в основную тюрьму)
rp.kpzspawns = rp.kpzspawns or {}
local KS = rp.kpzspawns
local RNDX = include('autorun/client/rndx.lua')
local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 22}) do
        surface.CreateFont('kpzs.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('kpzs.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'kpzspawns.fonts', fonts)

local K = {bg = Color(24, 22, 23, 244), card = Color(36, 34, 35), hover = Color(46, 43, 44), line = Color(255, 255, 255, 22),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 140), red = Color(171, 43, 42), green = Color(60, 140, 85), gold = Color(245, 195, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end

local frame, show, pts = nil, false, {}

local function act(a, n)
    net.Start('rp.kpz.Spawns')
    net.WriteUInt(a, 3)
    net.WriteUInt(n or 0, 8)
    net.SendToServer()
end
function KS.Request() act(0) end

local function button(parent, text, col, fn)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local t = isfunction(text) and text() or text
        box(S(8), 0, 0, w, h, self:IsHovered() and Color(math.min(col.r + 22, 255), math.min(col.g + 18, 255), math.min(col.b + 18, 255)) or col)
        draw.SimpleText(t, 'kpzs.B14', w / 2, h / 2, K.white, 1, 1)
    end
    b.DoClick = function() surface.PlaySound('ui/buttonclick.wav') fn() end
    return b
end

local function fill()
    if not IsValid(frame) then return end
    local list = frame.list
    list:Clear()
    for n in ipairs(pts) do
        local p = list:Add('DPanel')
        p:Dock(TOP)
        p:DockMargin(0, 0, S(8), S(6))
        p:SetTall(S(42))
        p.Paint = function(_, w, h)
            box(S(8), 0, 0, w, h, K.card)
            box(S(4), S(14), h / 2 - S(4), S(8), S(8), K.gold)
            draw.SimpleText('Точка КПЗ №' .. n, 'kpzs.F14', S(32), h / 2, K.white, 0, 1)
        end
        local d = button(p, 'Удалить', K.red, function() act(2, n) end)
        d:Dock(RIGHT) d:DockMargin(0, S(7), S(8), S(7)) d:SetWide(S(84))
        local t = button(p, 'Телепорт', K.hover, function() act(3, n) end)
        t:Dock(RIGHT) t:DockMargin(0, S(7), S(8), S(7)) t:SetWide(S(92))
    end
    if #pts == 0 then
        local l = list:Add('DPanel')
        l:Dock(TOP) l:SetTall(S(60))
        l.Paint = function(_, w, h) draw.SimpleText('Точек нет — арестованные сразу попадают в основную тюрьму', 'kpzs.F14', 0, h / 2, K.dim, 0, 1) end
    end
end

local function open()
    if IsValid(frame) then fill() return end
    local W, H, pad = S(620), S(600), S(28)
    local f = vgui.Create('EditablePanel')
    frame = f
    f:SetSize(W, H)
    f:Center()
    f:MakePopup()
    f.OnKeyCodePressed = function(self, k) if k == KEY_ESCAPE then self:Remove() end end
    f.Paint = function(_, w, h)
        if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h, nil, S(14), S(14), S(14), S(14)) end
        box(S(14), 0, 0, w, h, K.bg)
        if RNDX and RNDX.DrawOutlined then RNDX.DrawOutlined(S(14), 0, 0, w, h, K.line, 1) end
        draw.SimpleText('Спавны КПЗ', 'kpzs.B22', pad, S(40), K.white, 0, 1)
        draw.SimpleText('Куда попадает арестованный на время КПЗ, до перевода в основную тюрьму.', 'kpzs.F14', pad, S(68), K.dim, 0, 1)
        surface.SetDrawColor(K.line)
        surface.DrawRect(pad, S(90), w - pad * 2, 1)
    end
    local x = button(f, '✕', K.card, function() f:Remove() end)
    x:SetSize(S(36), S(36))
    x:SetPos(W - pad - S(36), S(24))

    local add = button(f, 'Поставить здесь', K.green, function() act(1) end)
    add:SetPos(pad, S(106)) add:SetSize(S(170), S(38))
    local vis = button(f, function() return show and 'Скрыть метки' or 'Показать метки' end, K.card, function() show = not show end)
    vis:SetPos(pad + S(180), S(106)) vis:SetSize(S(150), S(38))
    local clr = button(f, 'Удалить все', K.red, function()
        if #pts == 0 then return end
        ui.BoolRequest('Удалить точки КПЗ', 'Удалить все точки КПЗ (' .. #pts .. ')?', function(ok) if ok then act(4) end end)
    end)
    clr:SetPos(pad + S(340), S(106)) clr:SetSize(W - pad * 2 - S(340), S(38))

    local s = f:Add('DScrollPanel')
    local bar = s:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) box(S(3), 0, 0, w, h, Color(255, 255, 255, 10)) end
    bar.btnGrip.Paint = function(g, w, h) box(S(3), 0, 0, w, h, g.Hovered and K.gold or Color(255, 255, 255, 60)) end
    s:SetPos(pad, S(156))
    s:SetSize(W - pad * 2, H - S(156) - S(24))
    f.list = s
    fill()
end

net.Receive('rp.kpz.Spawns', function()
    pts = {}
    for i = 1, net.ReadUInt(8) do pts[i] = {net.ReadVector(), net.ReadFloat()} end
    open()
end)

-- метки точек КПЗ в мире (кнопка «Показать метки»)
local mins, maxs = Vector(-16, -16, 0), Vector(16, 16, 72)
hook.Add('PostDrawTranslucentRenderables', 'kpzspawns', function(depth, sky)
    if depth or sky or not show or #pts == 0 then return end
    if not LocalPlayer():IsRoot() then show = false return end
    for _, p in ipairs(pts) do
        render.DrawWireframeBox(p[1], angle_zero, mins, maxs, K.gold, true)
        render.DrawLine(p[1] + Vector(0, 0, 40), p[1] + Vector(0, 0, 40) + Angle(0, p[2], 0):Forward() * 40, K.gold, true)
    end
end)
