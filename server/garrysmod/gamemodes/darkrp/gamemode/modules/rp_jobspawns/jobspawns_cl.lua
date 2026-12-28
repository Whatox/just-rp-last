-- "gamemodes\\darkrp\\gamemode\\modules\\rp_jobspawns\\jobspawns_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Окно «Спавны профессий» (C-меню, только root)
rp.jobspawns = rp.jobspawns or {}
local J = rp.jobspawns
local RNDX = include('autorun/client/rndx.lua')
local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 22}) do
        surface.CreateFont('js.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('js.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'jobspawns.fonts', fonts)

local K = {bg = Color(24, 22, 23, 244), card = Color(36, 34, 35), hover = Color(46, 43, 44), line = Color(255, 255, 255, 22),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 140), red = Color(171, 43, 42), green = Color(60, 140, 85), gold = Color(245, 195, 70), blue = Color(80, 140, 220)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end

local frame, sel, search, show = nil, nil, '', false
local data = {}

local function act(a, i, n)
    net.Start('jobspawns.Act')
    net.WriteUInt(a, 3)
    net.WriteUInt(i or 0, 8)
    net.WriteUInt(n or 0, 6)
    net.SendToServer()
end
function J.Request() act(0) end

local function button(parent, text, col, fn)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local t = isfunction(text) and text() or text
        local c = isfunction(col) and col() or col
        box(S(8), 0, 0, w, h, self:IsHovered() and Color(math.min(c.r + 22, 255), math.min(c.g + 18, 255), math.min(c.b + 18, 255)) or c)
        draw.SimpleText(t, 'js.B14', w / 2, h / 2, K.white, 1, 1)
    end
    b.DoClick = function() surface.PlaySound('ui/buttonclick.wav') fn() end
    return b
end

local function scroll(parent)
    local s = parent:Add('DScrollPanel')
    local bar = s:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) box(S(3), 0, 0, w, h, Color(255, 255, 255, 10)) end
    bar.btnGrip.Paint = function(g, w, h) box(S(3), 0, 0, w, h, g.Hovered and K.gold or Color(255, 255, 255, 60)) end
    return s
end

local function has(a, b)
    if utf8.lower then a, b = utf8.lower(a), utf8.lower(b) else a, b = string.lower(a), string.lower(b) end
    return a:find(b, 1, true) ~= nil
end

local function fillJobs()
    if not IsValid(frame) then return end
    local list = frame.jobs
    list:Clear()
    for i, t in ipairs(rp.teams) do
        if data[i] and (search == '' or has(t.name, search)) then
            local b = list:Add('DButton')
            b:Dock(TOP)
            b:DockMargin(0, 0, S(8), S(6))
            b:SetTall(S(42))
            b:SetText('')
            b.Paint = function(self, w, h)
                local d = data[i]
                box(S(8), 0, 0, w, h, sel == i and K.hover or (self:IsHovered() and K.hover or K.card))
                if sel == i then box(S(2), 0, S(8), S(3), h - S(16), K.gold) end
                draw.SimpleText(t.name, 'js.F16', S(14), h / 2, K.white, 0, 1)
                draw.SimpleText('в коде ' .. #d.base .. ', моих ' .. #d.pts, 'js.F14', w - S(12), h / 2, #d.pts > 0 and K.gold or K.dim, 2, 1)
            end
            b.DoClick = function() sel = i frame.fillPoints() end
        end
    end
end

local function row(list, label, col, tp, del)
    local p = list:Add('DPanel')
    p:Dock(TOP)
    p:DockMargin(0, 0, S(8), S(6))
    p:SetTall(S(42))
    p.Paint = function(_, w, h)
        box(S(8), 0, 0, w, h, K.card)
        box(S(4), S(14), h / 2 - S(4), S(8), S(8), col)
        draw.SimpleText(label, 'js.F14', S(32), h / 2, K.white, 0, 1)
    end
    if del then
        local d = button(p, 'Удалить', K.red, del)
        d:Dock(RIGHT) d:DockMargin(0, S(7), S(8), S(7)) d:SetWide(S(84))
    end
    local t = button(p, 'Телепорт', K.hover, tp)
    t:Dock(RIGHT) t:DockMargin(0, S(7), S(8), S(7)) t:SetWide(S(92))
end

local function open()
    if IsValid(frame) then fillJobs() frame.fillPoints() return end
    local W, H, pad = S(940), S(680), S(28)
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
        draw.SimpleText('Спавны профессий', 'js.B22', pad, S(40), K.white, 0, 1)
        draw.SimpleText('Встаньте в нужное место, выберите профессию и нажмите «Поставить здесь». Направление взгляда сохранится.', 'js.F14', pad, S(68), K.dim, 0, 1)
        surface.SetDrawColor(K.line)
        surface.DrawRect(pad, S(90), w - pad * 2, 1)
    end
    local x = button(f, '✕', K.card, function() f:Remove() end)
    x:SetSize(S(36), S(36))
    x:SetPos(W - pad - S(36), S(24))

    local lw = S(380)
    local e = f:Add('DTextEntry')
    e:SetPos(pad, S(106))
    e:SetSize(lw, S(38))
    e:SetFont('js.F16')
    e:SetPlaceholderText('Найти профессию')
    e:SetValue(search)
    e:SetUpdateOnType(true)
    e:SetPaintBackground(false)
    e.Paint = function(self, w, h)
        box(S(8), 0, 0, w, h, K.card)
        if self:GetValue() == '' and not self:HasFocus() then draw.SimpleText('Найти профессию', 'js.F16', S(12), h / 2, K.dim, 0, 1) end
        self:DrawTextEntryText(K.white, K.gold, K.white)
    end
    e.OnValueChange = function(_, v) search = string.Trim(v) fillJobs() end
    f.jobs = scroll(f)
    f.jobs:SetPos(pad, S(154))
    f.jobs:SetSize(lw, H - S(154) - S(24))

    local rx, rw = pad + lw + S(20), W - pad * 2 - lw - S(20)
    local right = f:Add('Panel')
    right:SetPos(rx, S(106))
    right:SetSize(rw, H - S(106) - S(24))
    f.fillPoints = function()
        right:Clear()
        local t, d = rp.teams[sel or 0], data[sel or 0]
        if not t or not d then
            right.Paint = function(_, w, h) draw.SimpleText('Выберите профессию слева', 'js.F16', w / 2, h / 2, K.dim, 1, 1) end
            return
        end
        right.Paint = function(_, w) draw.SimpleText(t.name, 'js.B16', 0, S(18), K.gold, 0, 1) end
        local add = button(right, 'Поставить здесь', K.green, function() act(1, sel) end)
        add:SetPos(0, S(44)) add:SetSize(S(160), S(38))
        local vis = button(right, function() return show and 'Скрыть метки' or 'Показать метки' end, K.card, function() show = not show end)
        vis:SetPos(S(170), S(44)) vis:SetSize(S(150), S(38))
        local y = S(92)
        if #d.pts > 0 then
            local clr = button(right, 'Удалить мои', K.red, function()
                ui.BoolRequest('Удалить точки', 'Удалить все ваши точки у «' .. t.name .. '»? Точки из кода останутся.', function(ok) if ok then act(6, sel) end end)
            end)
            clr:SetPos(S(330), S(44)) clr:SetSize(rw - S(330), S(38))
        end
        if #d.pts > 0 and #d.base > 0 then
            local only = button(right, d.only and 'Сейчас: только мои точки' or 'Сейчас: мои и точки из кода вместе', d.only and K.blue or K.card, function() act(5, sel) end)
            only:SetPos(0, y) only:SetSize(rw, S(36))
            y = y + S(46)
        end
        local list = scroll(right)
        list:SetPos(0, y)
        list:SetSize(rw, right:GetTall() - y)
        for n, p in ipairs(d.pts) do row(list, 'Моя точка №' .. n, K.gold, function() act(3, sel, n) end, function() act(2, sel, n) end) end
        for n in ipairs(d.base) do row(list, 'Из кода №' .. n, K.blue, function() act(4, sel, n) end) end
        if #d.pts + #d.base == 0 then
            local l = list:Add('DPanel')
            l:Dock(TOP) l:SetTall(S(60))
            l.Paint = function(_, w, h) draw.SimpleText('Своих точек нет, игроки появляются на общем спавне', 'js.F14', 0, h / 2, K.dim, 0, 1) end
        end
    end
    fillJobs()
    f.fillPoints()
end

net.Receive('jobspawns.Open', function()
    data = {}
    for i = 1, net.ReadUInt(8) do
        local d = {only = net.ReadBool(), base = {}, pts = {}}
        for k = 1, net.ReadUInt(6) do d.base[k] = net.ReadVector() end
        for k = 1, net.ReadUInt(6) do d.pts[k] = {net.ReadVector(), net.ReadFloat()} end
        data[i] = d
    end
    open()
end)

-- метки точек выбранной профессии в мире
local mins, maxs = Vector(-16, -16, 0), Vector(16, 16, 72)
hook.Add('PostDrawTranslucentRenderables', 'jobspawns', function(depth, sky)
    if depth or sky or not show or not data[sel or 0] then return end
    if not LocalPlayer():IsRoot() then show = false return end
    for _, p in ipairs(data[sel].base) do render.DrawWireframeBox(p, angle_zero, mins, maxs, K.blue, true) end
    for _, p in ipairs(data[sel].pts) do
        render.DrawWireframeBox(p[1], angle_zero, mins, maxs, K.gold, true)
        render.DrawLine(p[1] + Vector(0, 0, 40), p[1] + Vector(0, 0, 40) + Angle(0, p[2], 0):Forward() * 40, K.gold, true)
    end
end)
