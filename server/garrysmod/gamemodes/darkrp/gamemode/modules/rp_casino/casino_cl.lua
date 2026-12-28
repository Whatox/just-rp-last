-- "gamemodes\\darkrp\\gamemode\\modules\\rp_casino\\casino_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.casino = rp.casino or {}
local C = rp.casino
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
C.S = S

local function fonts()
    for _, n in ipairs({14, 16, 18, 20, 24, 28, 36}) do
        surface.CreateFont('cas.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('cas.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
    surface.CreateFont('cas.UIcard', {font = 'Arial', size = S(22), weight = 800, extended = true, antialias = true})
    surface.CreateFont('cas.UIsuit', {font = 'Arial', size = S(30), weight = 500, extended = true, antialias = true})
end
fonts()
hook.Add('OnScreenSizeChanged', 'casino.fonts', fonts)

-- шрифты для 3D2D (размер в пикселях «экрана» на модели, не зависят от разрешения)
for _, n in ipairs({20, 28, 36, 44, 56, 72, 96, 140}) do
    surface.CreateFont('cas.W' .. n, {font = 'Gilroy-Medium', size = n, weight = 800, extended = true, antialias = true})
end
surface.CreateFont('cas.Wcard', {font = 'Arial', size = 48, weight = 800, extended = true, antialias = true})
surface.CreateFont('cas.Wsuit', {font = 'Arial', size = 100, weight = 500, extended = true, antialias = true})
surface.CreateFont('cas.Wcard2', {font = 'Arial', size = 36, weight = 800, extended = true, antialias = true})
surface.CreateFont('cas.Wsuit2', {font = 'Arial', size = 72, weight = 500, extended = true, antialias = true})
surface.CreateFont('cas.Wsym', {font = 'Arial', size = 150, weight = 900, extended = true, antialias = true})
surface.CreateFont('cas.Wbar', {font = 'Arial', size = 64, weight = 900, extended = true, antialias = true})

C.Col = {
    bg = Color(24, 22, 23, 242), card = Color(34, 32, 33, 250), card2 = Color(44, 42, 43, 255),
    line = Color(255, 255, 255, 22), white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), dim2 = Color(255, 255, 255, 60),
    red = Color(171, 43, 42), redHi = Color(205, 55, 54), green = Color(70, 185, 105), gold = Color(245, 195, 70),
    felt = Color(18, 92, 52), feltDark = Color(12, 66, 37), rred = Color(190, 30, 36), rblack = Color(22, 22, 24),
}
local Col = C.Col

function C.Box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
function C.Outline(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function blur(r, x, y, w, h) if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(x, y, w, h, nil, r, r, r, r) end end

function C.Send(ent, act, a, b)
    net.Start('casino.Act') net.WriteEntity(ent) net.WriteUInt(act, 4) net.WriteUInt(a or 0, 32) net.WriteUInt(b or 0, 32) net.SendToServer()
end

-- ===== примитивы =====
local circleCache = {}
function C.Circle(x, y, r, seg, col)
    seg = seg or 48
    local key = seg
    local unit = circleCache[key]
    if not unit then
        unit = {}
        for i = 0, seg - 1 do local a = i / seg * math.pi * 2 unit[#unit + 1] = {math.cos(a), math.sin(a)} end
        circleCache[key] = unit
    end
    local p = {}
    for i, v in ipairs(unit) do p[i] = {x = x + v[1] * r, y = y + v[2] * r} end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(p)
end

-- кольцевой сектор (углы в градусах, по часовой стрелке от оси X)
function C.Ring(x, y, r1, r2, a1, a2, col, steps)
    steps = steps or math.max(1, math.ceil((a2 - a1) / 6))
    draw.NoTexture()
    surface.SetDrawColor(col)
    local step = (a2 - a1) / steps
    for i = 0, steps - 1 do
        local b1, b2 = math.rad(a1 + step * i), math.rad(a1 + step * (i + 1))
        local c1, s1, c2, s2 = math.cos(b1), math.sin(b1), math.cos(b2), math.sin(b2)
        surface.DrawPoly({
            {x = x + c1 * r2, y = y + s1 * r2}, {x = x + c2 * r2, y = y + s2 * r2},
            {x = x + c2 * r1, y = y + s2 * r1}, {x = x + c1 * r1, y = y + s1 * r1},
        })
    end
end

-- сектор-«кусок пирога»
function C.Pie(x, y, r, a1, a2, col)
    local steps = math.max(1, math.ceil((a2 - a1) / 5))
    local p = {{x = x, y = y}}
    for i = 0, steps do
        local a = math.rad(a1 + (a2 - a1) * i / steps)
        p[#p + 1] = {x = x + math.cos(a) * r, y = y + math.sin(a) * r}
    end
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly(p)
end

-- текст, повёрнутый вокруг точки (deg — по часовой)
function C.RotText(text, font, x, y, deg, col)
    local m = Matrix()
    m:Translate(Vector(x, y, 0))
    m:Rotate(Angle(0, deg, 0))
    cam.PushModelMatrix(m, true)
        draw.SimpleText(text, font, 0, 0, col, 1, 1)
    cam.PopModelMatrix()
end

-- ===== символы автомата =====
local SYMCOL = {
    cherry = Color(225, 40, 55), lemon = Color(250, 215, 50), bell = Color(255, 170, 30),
    bar = Color(215, 215, 225), seven = Color(240, 50, 40), diamond = Color(80, 200, 255),
}
C.SymCol = SYMCOL
function C.DrawSym(id, x, y, s, a)
    a = a or 255
    if C.DrawIcon(id, x - s * 0.48, y - s * 0.48, s * 0.96, s * 0.96, Color(255, 255, 255, a)) then return end
    local function ca(c) return Color(c.r, c.g, c.b, a) end
    if id == 'cherry' then
        surface.SetDrawColor(60, 150, 50, a)
        for i = -2, 2 do
            surface.DrawLine(x - s * 0.22 + i, y + s * 0.05, x + s * 0.05 + i, y - s * 0.38)
            surface.DrawLine(x + s * 0.24 + i, y + s * 0.08, x + s * 0.05 + i, y - s * 0.38)
        end
        C.Circle(x - s * 0.22, y + s * 0.2, s * 0.2, 32, ca(SYMCOL.cherry))
        C.Circle(x + s * 0.24, y + s * 0.23, s * 0.2, 32, ca(SYMCOL.cherry))
        C.Circle(x - s * 0.28, y + s * 0.13, s * 0.05, 16, Color(255, 255, 255, a * 0.6))
        C.Circle(x + s * 0.18, y + s * 0.16, s * 0.05, 16, Color(255, 255, 255, a * 0.6))
    elseif id == 'lemon' then
        local p = {}
        for i = 0, 35 do
            local t = i / 36 * math.pi * 2
            p[#p + 1] = {x = x + math.cos(t) * s * 0.42, y = y + math.sin(t) * s * 0.3}
        end
        draw.NoTexture() surface.SetDrawColor(ca(SYMCOL.lemon)) surface.DrawPoly(p)
        C.Circle(x + s * 0.42, y, s * 0.07, 12, ca(SYMCOL.lemon))
        C.Circle(x - s * 0.42, y, s * 0.07, 12, ca(SYMCOL.lemon))
        C.Circle(x - s * 0.12, y - s * 0.1, s * 0.06, 12, Color(255, 255, 255, a * 0.55))
    elseif id == 'bell' then
        local c = ca(SYMCOL.bell)
        C.Circle(x, y - s * 0.12, s * 0.22, 32, c)
        draw.NoTexture() surface.SetDrawColor(c)
        surface.DrawPoly({{x = x - s * 0.22, y = y - s * 0.12}, {x = x + s * 0.22, y = y - s * 0.12}, {x = x + s * 0.4, y = y + s * 0.28}, {x = x - s * 0.4, y = y + s * 0.28}})
        C.Circle(x, y + s * 0.34, s * 0.09, 16, c)
        C.Circle(x, y - s * 0.38, s * 0.06, 12, c)
        C.Circle(x - s * 0.08, y - s * 0.16, s * 0.06, 12, Color(255, 255, 255, a * 0.5))
    elseif id == 'bar' then
        draw.RoundedBox(s * 0.1, x - s * 0.44, y - s * 0.22, s * 0.88, s * 0.44, Color(25, 25, 30, a))
        draw.RoundedBox(s * 0.08, x - s * 0.4, y - s * 0.18, s * 0.8, s * 0.36, ca(SYMCOL.bar))
        draw.SimpleText('BAR', 'cas.Wbar', x, y, Color(20, 20, 25, a), 1, 1)
    elseif id == 'seven' then
        draw.SimpleText('7', 'cas.Wsym', x + 4, y + 4, Color(80, 10, 10, a), 1, 1)
        draw.SimpleText('7', 'cas.Wsym', x, y, ca(SYMCOL.seven), 1, 1)
    elseif id == 'diamond' then
        local c = ca(SYMCOL.diamond)
        draw.NoTexture() surface.SetDrawColor(c)
        surface.DrawPoly({{x = x - s * 0.4, y = y - s * 0.1}, {x = x - s * 0.22, y = y - s * 0.32}, {x = x + s * 0.22, y = y - s * 0.32}, {x = x + s * 0.4, y = y - s * 0.1}, {x = x, y = y + s * 0.4}})
        surface.SetDrawColor(255, 255, 255, a * 0.45)
        surface.DrawPoly({{x = x - s * 0.22, y = y - s * 0.32}, {x = x, y = y - s * 0.32}, {x = x - s * 0.1, y = y - s * 0.1}, {x = x - s * 0.4, y = y - s * 0.1}})
    end
end

-- ===== карты =====
local SUITS = {'♠', '♥', '♦', '♣'}
local RANKS = {'A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'Q', 'K'}
function C.DrawCard(c, x, y, w, h, small)
    local fr, fs = 'cas.Wcard', 'cas.Wsuit'
    if small then fr, fs = 'cas.UIcard', 'cas.UIsuit' elseif h < 160 then fr, fs = 'cas.Wcard2', 'cas.Wsuit2' end
    if c == 0 then
        draw.RoundedBox(h * 0.08, x, y, w, h, Color(240, 240, 240))
        draw.RoundedBox(h * 0.06, x + w * 0.08, y + w * 0.08, w * 0.84, h - w * 0.16, Color(150, 25, 35))
        draw.RoundedBox(h * 0.04, x + w * 0.2, y + h * 0.2, w * 0.6, h * 0.6, Color(185, 40, 50))
        return
    end
    local r, s = C.CardRank(c), C.CardSuit(c)
    local red = s == 2 or s == 3
    local col = red and Color(200, 25, 35) or Color(20, 20, 25)
    draw.RoundedBox(h * 0.08, x, y, w, h, Color(250, 250, 248))
    draw.SimpleText(RANKS[r], fr, x + w * 0.1, y + h * 0.04, col, 0, 0)
    draw.SimpleText(SUITS[s], fs, x + w / 2, y + h * 0.58, col, 1, 1)
end

-- ===== окно управления (внизу экрана, чтобы сам автомат/стол было видно) =====
function C.Window(ent, title, w, h, icon)
    if IsValid(C.Frame) then C.Frame:Remove() end
    local f = vgui.Create('EditablePanel')
    C.Frame = f
    w, h = S(w), S(h)
    f:SetSize(w, h)
    f:SetPos((ScrW() - w) / 2, ScrH() - h - S(40))
    f:MakePopup()
    f:SetAlpha(0)
    f:AlphaTo(255, 0.15)
    f.ent = ent
    f.Paint = function(self, pw, ph)
        blur(S(14), 0, 0, pw, ph)
        C.Box(S(14), 0, 0, pw, ph, Col.bg)
        C.Outline(S(14), 0, 0, pw, ph, Col.line)
        local tx = S(22)
        if icon and C.DrawIcon(icon, S(18), S(16), S(36), S(36)) then tx = S(62)
        else C.Box(S(3), S(22), S(22), S(4), S(24), Col.gold) tx = S(36) end
        draw.SimpleText(title, 'cas.B24', tx, S(34), Col.white, 0, 1)
        if LocalPlayer().GetMoney then
            draw.SimpleText('Баланс: ' .. C.Money(LocalPlayer():GetMoney()), 'cas.F16', pw - S(70), S(34), Col.dim, 2, 1)
        end
        if self.PaintExtra then self:PaintExtra(pw, ph) end
    end
    f.Think = function(self)
        if not IsValid(self.ent) or not LocalPlayer():Alive() or LocalPlayer():GetPos():DistToSqr(self.ent:GetPos()) > 220 ^ 2 then self:Remove() end
    end
    local close = f:Add('DButton')
    close:SetSize(S(32), S(32))
    close:SetPos(w - S(52), S(18))
    close:SetText('')
    close.Paint = function(self, cw, ch)
        self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
        C.Box(S(8), 0, 0, cw, ch, Color(34 + 137 * self.lh, 32 + 11 * self.lh, 33 + 9 * self.lh))
        draw.SimpleText('✕', 'cas.F16', cw / 2, ch / 2, Col.white, 1, 1)
    end
    close.DoClick = function() f:Remove() end
    return f
end
hook.Add('OnPauseMenuShow', 'casino.Close', function()
    if IsValid(C.Frame) then C.Frame:Remove() return false end
end)

function C.Button(parent, label, col, onClick, isDisabled)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local dis = isDisabled and isDisabled()
        self.lh = Lerp(FrameTime() * 10, self.lh or 0, (self:IsHovered() and not dis) and 1 or 0)
        local c = dis and Col.card2 or Color(math.min(255, col.r + 30 * self.lh), math.min(255, col.g + 12 * self.lh), math.min(255, col.b + 12 * self.lh))
        C.Box(S(8), 0, 0, w, h, c)
        local text = isfunction(label) and label() or label
        draw.SimpleText(text, 'cas.B16', w / 2, h / 2, dis and Col.dim or Col.white, 1, 1)
    end
    b.DoClick = function()
        if isDisabled and isDisabled() then return end
        surface.PlaySound('ui/buttonclick.wav')
        onClick()
    end
    return b
end

-- выбор ставки: фишки из C.Chips в пределах min..max; значение запоминается для каждой игры
C.LastBet = C.LastBet or {}
function C.BetSelector(parent, key, min, max, x, y, w)
    local chips = {}
    for _, v in ipairs(C.Chips) do if v >= min and v <= max then chips[#chips + 1] = v end end
    local sel = C.LastBet[key] or chips[1]
    local p = parent:Add('Panel')
    p:SetPos(x, y)
    local cw = math.floor((w - S(6) * (#chips - 1)) / #chips)
    p:SetSize(w, S(44))
    for i, v in ipairs(chips) do
        local b = p:Add('DButton')
        b:SetText('')
        b:SetPos((i - 1) * (cw + S(6)), 0)
        b:SetSize(cw, S(44))
        b.Paint = function(self, bw, bh)
            local on = sel == v
            self.lh = Lerp(FrameTime() * 10, self.lh or 0, self:IsHovered() and 1 or 0)
            C.Box(S(8), 0, 0, bw, bh, on and Col.gold or Color(44 + 16 * self.lh, 42 + 16 * self.lh, 43 + 16 * self.lh))
            local t = v >= 1000000 and (v / 1000000 .. 'кк') or (v >= 1000 and (v / 1000 .. 'к') or tostring(v))
            draw.SimpleText(t, 'cas.B16', bw / 2, bh / 2, on and Color(30, 24, 10) or Col.white, 1, 1)
        end
        b.DoClick = function() sel = v C.LastBet[key] = v surface.PlaySound('buttons/lightswitch2.wav') end
    end
    function p:GetBet() return sel end
    return p
end
-- ===== модели: аддон JUST RP Casino Content из Workshop (серверу файлы лежат в addons/rp_casino_content) =====
-- корпус — модель самого энтити; подвижные части (барабаны, головка рулетки, шарик, диск колеса) — клиентские модели
function C.Part(ent, key, mdl)
    ent.casParts = ent.casParts or {}
    local p = ent.casParts[key]
    if IsValid(p) then return p end
    if not util.IsValidModel(mdl) then return end
    p = ClientsideModel(mdl, RENDERGROUP_OPAQUE)
    if not IsValid(p) then return end
    p:SetNoDraw(true)
    ent.casParts[key] = p
    return p
end
-- нарисовать часть в локальных координатах энтити
function C.DrawPart(ent, key, mdl, lpos, lang)
    local p = C.Part(ent, key, mdl)
    if not p then return end
    p:SetPos(ent:LocalToWorld(lpos))
    p:SetAngles(ent:LocalToWorldAngles(lang or Angle(0, 0, 0)))
    p:SetupBones()
    p:DrawModel()
end
function C.RemoveParts(ent)
    for _, p in pairs(ent.casParts or {}) do if IsValid(p) then p:Remove() end end
    ent.casParts = nil
end

-- ===== иконки Flaticon (цветные) =====
local iconMats = {}
function C.Icon(name)
    local m = iconMats[name]
    if m ~= nil then return m or nil end
    local b64 = rp.casinoIcons and rp.casinoIcons[name]
    if not b64 then iconMats[name] = false return end
    local path = 'casino_icons/' .. name .. '_v1.png'
    if not file.Exists(path, 'DATA') then
        file.CreateDir('casino_icons')
        file.Write(path, util.Base64Decode(b64))
    end
    m = Material('data/' .. path, 'smooth mips')
    if m:IsError() then iconMats[name] = false return end
    iconMats[name] = m
    return m
end
function C.DrawIcon(name, x, y, w, h, col)
    local m = C.Icon(name)
    if not m then return false end
    surface.SetMaterial(m)
    surface.SetDrawColor(col or color_white)
    surface.DrawTexturedRect(x, y, w, h)
    return true
end

net.Receive('casino.Open', function()
    local ent = net.ReadEntity()
    if IsValid(ent) and ent.OpenUI then ent:OpenUI() end
end)

-- кадр 3D2D на вертикальной грани с нормалью по локальной +X: ось x — вправо для зрителя, y — вниз
function C.FrontFrame(ent, localOrigin)
    return ent:LocalToWorld(localOrigin), ent:LocalToWorldAngles(Angle(0, 90, 90))
end
-- кадр на столешнице (нормаль +Z), зритель стоит со стороны локальной -X
function C.TopFrame(ent)
    local mx = ent:OBBMaxs()
    return ent:LocalToWorld(Vector(mx.x, mx.y, mx.z + 0.25)), ent:LocalToWorldAngles(Angle(0, -90, 0))
end

-- куда игрок смотрит в координатах 3D2D (или nil)
function C.CursorOn(origin, ang, scale, w, h, maxDist)
    local lp = LocalPlayer()
    local eye, dir = lp:EyePos(), lp:GetAimVector()
    local n = ang:Up()
    if (eye - origin):Dot(n) <= 0 then return end
    local hit = util.IntersectRayWithPlane(eye, dir, origin, n)
    if not hit or hit:DistToSqr(eye) > (maxDist or 150) ^ 2 then return end
    local d = hit - origin
    local x, y = d:Dot(ang:Forward()) / scale, d:Dot(ang:Right()) / scale
    if x < 0 or y < 0 or x > w or y > h then return end
    return x, y
end
