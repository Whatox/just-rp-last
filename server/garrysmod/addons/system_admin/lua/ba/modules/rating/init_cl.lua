-- "addons\\system_admin\\lua\\ba\\modules\\rating\\init_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Окна жалоб (оформление в стиле админ-меню /adminmenu): оценка администратора, «жалоба в работе» у игрока,
-- панель управления жалобой у администратора. Сетевые сообщения и команды те же, что и раньше.
local RNDX = include('autorun/client/rndx.lua')

local function ss(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end

local C = {
	bg     = Color(20, 19, 20, 245),
	card   = Color(33, 31, 32, 255),
	card2  = Color(42, 40, 41, 255),
	line   = Color(255, 255, 255, 14),
	accent = Color(171, 43, 42),
	accH   = Color(205, 58, 56),
	dim    = Color(255, 255, 255, 120),
	white  = Color(255, 255, 255),
	gold   = Color(255, 196, 70),
	green  = Color(110, 210, 110),
}

local function fonts()
	surface.CreateFont('rep.title', {font = 'Gilroy-Medium', size = ss(24), weight = 800, extended = true, antialias = true})
	surface.CreateFont('rep.text',  {font = 'Gilroy-Medium', size = ss(18), weight = 500, extended = true, antialias = true})
	surface.CreateFont('rep.bold',  {font = 'Gilroy-Medium', size = ss(18), weight = 800, extended = true, antialias = true})
	surface.CreateFont('rep.small', {font = 'Gilroy-Medium', size = ss(15), weight = 500, extended = true, antialias = true})
	surface.CreateFont('rep.timer', {font = 'Gilroy-Medium', size = ss(30), weight = 800, extended = true, antialias = true})
	surface.CreateFont('rep.btn',   {font = 'Gilroy-Medium', size = ss(17), weight = 700, extended = true, antialias = true})
end
fonts()
hook.Add('OnScreenSizeChanged', 'ba.report.fonts', fonts)

local function box(r, x, y, w, h, col)
	if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end
end
local function outline(r, x, y, w, h, col)
	if RNDX and RNDX.DrawOutlined then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end
end
local function lerpCol(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a or 255, b.a or 255)) end
local function hover(pnl, on, speed)
	pnl.hv = math.Approach(pnl.hv or 0, on and 1 or 0, FrameTime() * (speed or 8))
	return pnl.hv
end
local function icon(name, x, y, s, col)
	return FlatIcons and FlatIcons.Draw(name, x, y, s, col)
end
local function clock(sec)
	sec = math.max(0, math.floor(sec))
	return string.format('%02d:%02d', math.floor(sec / 60), sec % 60)
end
ba.ui = ba.ui or {}
ba.ui.Report = {C = C, box = box, outline = outline, lerpCol = lerpCol, hover = hover, icon = icon, ss = ss, clock = clock}

-- кнопка: иконка + подпись (+ подсказка клавиш справа), accent — красная заливка
local function button(parent, label, ico, keys, accent, onClick)
	local b = vgui.Create('DButton', parent)
	b:SetText('')
	b.DoClick = onClick
	b.Paint = function(self, w, h)
		local hv = hover(self, self:IsHovered())
		local base = accent and lerpCol(hv, C.accent, C.accH) or lerpCol(hv, C.card, C.card2)
		box(ss(10), 0, 0, w, h, base)
		surface.SetFont('rep.btn')
		local tw = surface.GetTextSize(label)
		local is = ss(18)
		local total = tw + (ico and is + ss(10) or 0)
		local x = w / 2 - total / 2
		if ico and icon(ico, x, h / 2 - is / 2, is, accent and C.white or lerpCol(hv, C.dim, C.white)) then x = x + is + ss(10) end
		draw.SimpleText(label, 'rep.btn', x, h / 2, C.white, 0, 1)
		if keys then draw.SimpleText(keys, 'rep.small', w - ss(12), h / 2, Color(255, 255, 255, 90), 2, 1) end
	end
	return b
end
ba.ui.Report.button = button

-- круглая аватарка (stencil)
local PANEL = {}
function PANEL:Init()
	self.avatar = vgui.Create('AvatarImage', self)
	self.avatar:SetPaintedManually(true)
end
function PANEL:PerformLayout() self.avatar:SetSize(self:GetWide(), self:GetTall()) end
function PANEL:SetPlayer(ply, size) self.avatar:SetPlayer(ply, size) end
function PANEL:Paint(w, h)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(1)
	render.SetStencilTestMask(1)
	render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
	render.SetStencilPassOperation(STENCILOPERATION_ZERO)
	render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
	render.SetStencilReferenceValue(1)
	draw.NoTexture()
	surface.SetDrawColor(color_white)
	local pts, r = {}, w / 2
	for i = 0, 31 do local a = i / 32 * math.pi * 2 pts[#pts + 1] = {x = r + math.cos(a) * r, y = r + math.sin(a) * r} end
	surface.DrawPoly(pts)
	render.SetStencilFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
	render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
	render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
	render.SetStencilReferenceValue(1)
	self.avatar:PaintManual()
	render.SetStencilEnable(false)
	render.ClearStencil()
end
vgui.Register('RoundedAvatarImageReports', PANEL)

-- ===================== оценка администратора =====================
local LABELS = {'Плохо', 'Так себе', 'Нормально', 'Хорошо', 'Отлично'}
local starMat = Material('justreport/star2.png', 'smooth')
function ba.OpenRating(admname, admsid)
	if IsValid(ba.RatingFrame) then ba.RatingFrame:Remove() end
	local W, H = ss(520), ss(300)
	local mn = vgui.Create('EditablePanel')
	ba.RatingFrame = mn
	mn:SetSize(W, H)
	mn:Center()
	mn:MakePopup()
	mn:SetAlpha(0)
	mn:AlphaTo(255, 0.15)
	local cur, picked = 0, false

	local function send(rate)
		if picked then return end
		picked = true
		net.Start('ba.closeRatingAdmin')
			net.WriteString(admsid)
			net.WriteString(admname)
			net.WriteFloat(rate)
		net.SendToServer()
		if rate > 0 then notification.AddLegacy('Вы оценили работу ' .. admname .. ' на ' .. rate .. ' из 5!', NOTIFY_GENERIC, 5) end
		mn:AlphaTo(0, 0.12, 0, function() if IsValid(mn) then mn:Remove() end end)
	end

	mn.Paint = function(self, w, h)
		box(ss(16), 0, 0, w, h, C.bg)
		outline(ss(16), 0, 0, w, h, C.line)
		local is = ss(34)
		box(ss(10), ss(24), ss(24), is + ss(12), is + ss(12), C.accent)
		if not icon('star', ss(30), ss(30), is, C.white) then draw.SimpleText('★', 'rep.title', ss(24) + (is + ss(12)) / 2, ss(24) + (is + ss(12)) / 2, C.white, 1, 1) end
		draw.SimpleText('Оценка администратора', 'rep.title', ss(84), ss(36), C.white, 0, 1)
		draw.SimpleText('Вашу жалобу разбирал ' .. admname, 'rep.text', ss(84), ss(60), C.dim, 0, 1)
		box(0, ss(24), ss(90), w - ss(48), 1, C.line)
		box(ss(12), ss(24), ss(104), w - ss(48), ss(118), C.card)
		local lbl = cur > 0 and LABELS[cur] or 'Наведите на звезду и нажмите'
		draw.SimpleText(lbl, 'rep.bold', w / 2, ss(204), cur > 0 and C.gold or C.dim, 1, 1)
	end

	local size, gap = ss(54), ss(14)
	local sx = W / 2 - (size * 5 + gap * 4) / 2
	for i = 1, 5 do
		local st = vgui.Create('DButton', mn)
		st:SetText('')
		st:SetSize(size, size)
		st:SetPos(sx + (i - 1) * (size + gap), ss(120))
		st.OnCursorEntered = function() cur = i end
		st.DoClick = function() send(i) end
		st.Paint = function(self, w, h)
			local on = cur >= i
			local f = hover(self, on, 10)
			local col = lerpCol(f, Color(70, 66, 68), C.gold)
			local pad = math.floor((1 - f) * ss(3))
			if not icon('star', pad, pad, w - pad * 2, col) then
				surface.SetDrawColor(col) surface.SetMaterial(starMat) surface.DrawTexturedRect(pad, pad, w - pad * 2, h - pad * 2)
			end
		end
	end
	mn.OnCursorExited = function() end

	local skip = button(mn, 'Пропустить', 'exit', nil, false, function() send(0) end)
	skip:SetSize(W - ss(48), ss(44))
	skip:SetPos(ss(24), H - ss(24) - ss(44))
end

net.Receive('ba.openRatingPlayer', function()
	ba.OpenRating(net.ReadString(), net.ReadString())
end)

-- ===================== шапка активной жалобы (общая) =====================
-- сверху по центру, под часами и плашками событий
local TOPY = 58
local function header(parent, targ, time1, title, who)
	parent.Paint = function(self, w, h)
		box(ss(14), 0, 0, w, h, C.bg)
		outline(ss(14), 0, 0, w, h, C.line)
		box(ss(14), 0, 0, ss(5), h, C.accent)
		-- заголовок
		local is = ss(18)
		icon('comment', ss(20), ss(16), is, C.accent)
		draw.SimpleText(title, 'rep.small', ss(20) + is + ss(8), ss(16) + is / 2, C.accH, 0, 1)
		-- кто
		local nx = ss(96)
		draw.SimpleText(who, 'rep.text', nx, ss(56), C.dim, 0, 1)
		draw.SimpleText(IsValid(targ) and targ:Name() or 'игрок вышел', 'rep.bold', nx, ss(80), C.white, 0, 1)
		if IsValid(targ) then
			surface.SetFont('rep.bold')
			local nw = surface.GetTextSize(targ:Name())
			draw.SimpleText(targ:SteamID(), 'rep.small', nx + nw + ss(10), ss(81), C.dim, 0, 1)
		end
		-- таймер
		local t = clock(CurTime() - time1)
		surface.SetFont('rep.timer')
		local tw = surface.GetTextSize(t)
		box(ss(10), w - ss(20) - tw - ss(28), ss(46), tw + ss(28), ss(46), C.card)
		draw.SimpleText(t, 'rep.timer', w - ss(20) - (tw + ss(28)) / 2, ss(69), C.white, 1, 1)
		draw.SimpleText('прошло', 'rep.small', w - ss(20) - (tw + ss(28)) / 2, ss(30), C.dim, 1, 1)
	end
	local av = vgui.Create('RoundedAvatarImageReports', parent)
	av:SetSize(ss(58), ss(58))
	av:SetPos(ss(24), ss(40))
	if IsValid(targ) then av:SetPlayer(targ, 64) end
end

local function openPanel(h, minW)
	if IsValid(fractive11) then fractive11:Remove() end
	local w = math.max(ss(minW), ss(560))
	fractive11 = vgui.Create('DPanel')
	fractive11:SetSize(w, h)
	fractive11:SetPos(ScrW() / 2 - w / 2, ss(TOPY))
	fractive11:SetAlpha(0)
	fractive11:AlphaTo(255, 0.15)
	return fractive11
end

-- игрок: «Ваша жалоба в работе»
net.Receive('OpenMenuUser', function()
	local targ = net.ReadEntity()
	local time1 = net.ReadFloat()
	local p = openPanel(ss(112), 560)
	header(p, targ, time1, 'ЖАЛОБА В РАБОТЕ', 'Вашей жалобой занимается')
end)

-- администратор: управление жалобой
net.Receive('OpenMenuAdmin', function()
	local targ = net.ReadEntity()
	local time1 = net.ReadFloat()
	local bh, gap, pad = ss(44), ss(8), ss(20)
	local p = openPanel(ss(112) + (bh + gap) * 3 + pad - gap, 620)
	header(p, targ, time1, 'АКТИВНАЯ ЖАЛОБА', 'Жалоба игрока')
	local W = p:GetWide()
	local half = (W - pad * 2 - gap) / 2
	local y0 = ss(112)

	local function sid() return IsValid(targ) and targ:SteamID() or '' end
	local b1 = button(p, 'Скопировать SteamID', 'idbadge', nil, false, function()
		if not IsValid(targ) then return end
		SetClipboardText(targ:SteamID())
		notification.AddLegacy('SteamID скопирован: ' .. targ:SteamID(), NOTIFY_GENERIC, 3)
	end)
	b1:SetSize(half, bh) b1:SetPos(pad, y0)
	local b2 = button(p, 'Следить', 'eye', nil, false, function() RunConsoleCommand('ba', 'spec', sid()) end)
	b2:SetSize(half, bh) b2:SetPos(pad + half + gap, y0)

	local b3 = button(p, 'Телепортировать к себе', 'users', 'ALT+T', false, function() RunConsoleCommand('ba', 'tp', sid()) end)
	b3:SetSize(half, bh) b3:SetPos(pad, y0 + bh + gap)
	local b4 = button(p, 'Телепортироваться', 'marker', 'ALT+G', false, function() RunConsoleCommand('ba', 'goto', sid()) end)
	b4:SetSize(half, bh) b4:SetPos(pad + half + gap, y0 + bh + gap)
	-- горячие клавиши
	local function hotkey(btn, key)
		btn.Think = function(self)
			if self.LastPress and self.LastPress > CurTime() - 1 then return end
			if input.IsKeyDown(KEY_LALT) and input.IsKeyDown(key) then self.LastPress = CurTime() self:DoClick() end
		end
	end
	hotkey(b3, KEY_T)
	hotkey(b4, KEY_G)

	local b5 = button(p, 'Закрыть жалобу', 'exit', nil, true, function() RunConsoleCommand('ba', 'creq', sid()) end)
	b5:SetSize(W - pad * 2, bh) b5:SetPos(pad, y0 + (bh + gap) * 2)
end)

net.Receive('CloseMenusWow', function()
	if IsValid(fractive11) then fractive11:Remove() end
end)
