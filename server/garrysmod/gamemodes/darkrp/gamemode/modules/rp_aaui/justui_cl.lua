-- "gamemodes\\darkrp\\gamemode\\modules\\rp_aaui\\justui_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Единый стиль меню в духе F4 «Выбор профессий» / JUST RP (Montserrat Medium, логотип JUST, скроллбар, FlatIcons)
rp.justui = rp.justui or {}
local J = rp.justui

local RNDX = include("autorun/client/rndx.lua")
J.RNDX = RNDX
local drawbox, drawoutl, drawmat = RNDX.Draw, RNDX.DrawOutlined, RNDX.DrawMaterial

local matLogo = Material("cloud/hud/logo_cloud.png", "smooth mips")
local matBtn = Material("cloud/f4/button.png", "smooth mips")
local matRobBg = Material("cloud/other/robbery_bg.png", "smooth mips")
local matClose = Material("cloud/f4/close.png", "smooth mips")
J.MatLogo = matLogo
J.MatRobBg = matRobBg

function J.s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end
local s = J.s

local function createFonts()
	for _, sz in ipairs({12, 14, 16, 18, 20, 22, 26, 30, 34}) do
		surface.CreateFont("rpJust." .. sz, {
			font = "Gilroy-Medium",
			size = math.max(10, s(sz)),
			weight = 350,
			extended = true,
			antialias = true,
		})
	end
end
createFonts()
hook.Add("OnScreenSizeChanged", "rp.justui.Fonts", createFonts)

J.col = {
	bg = Color(16, 16, 16, 248),
	card = Color(24, 24, 27, 238),
	card2 = Color(30, 30, 34, 240),
	line = Color(255, 255, 255, 24),
	red = Color(194, 56, 56),
	redDark = Color(150, 38, 38),
	green = Color(134, 205, 72),
	yellow = Color(255, 200, 80),
	blue = Color(72, 145, 235),
	pink = Color(230, 95, 140),
	grey = Color(180, 180, 180),
	dim = Color(255, 255, 255, 130),
	white = Color(255, 255, 255),
}
local C = J.col

function J.LerpCol(f, a, b)
	return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a))
end

function J.Icon(name, x, y, size, col)
	if FlatIcons then
		return FlatIcons.Draw(name, math.Round(x), math.Round(y), math.Round(size), col or C.white)
	end
	return false
end

function J.Money(n)
	return rp.FormatMoney and rp.FormatMoney(math.floor(n or 0)) or (tostring(math.floor(n or 0)) .. " ₽")
end

function J.Time(sec)
	sec = math.max(0, math.floor(sec or 0))
	if sec >= 3600 then
		return string.format("%d:%02d:%02d", math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60)
	end
	return string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
end

function J.StyleScroll(scroll)
	if not IsValid(scroll) then return end
	local bar = scroll:GetVBar()
	if not IsValid(bar) then return end
	bar:SetWide(s(6))
	bar:SetHideButtons(true)
	bar.Paint = function(_, w, h)
		drawbox(3, 0, 0, w, h, Color(255, 255, 255, 10))
	end
	bar.btnUp.Paint = function() end
	bar.btnDown.Paint = function() end
	bar.btnGrip.Paint = function(self, w, h)
		self._h = math.Approach(self._h or 0, (self:IsHovered() or self.Depressed) and 1 or 0, FrameTime() * 7)
		drawbox(3, 0, 0, w, h, J.LerpCol(self._h, Color(255, 255, 255, 45), C.red))
	end
end

function J.Button(parent, text, iconName, enabled, onClick, accentCol, font)
	enabled = enabled or function() return true end
	local b = parent:Add("DButton")
	b:SetText("")
	b.Paint = function(self, w, h)
		local on = enabled()
		local t = isfunction(text) and text() or text
		self._h = math.Approach(self._h or 0, (self:IsHovered() and on) and 1 or 0, FrameTime() * 6)
		local col = accentCol or C.red
		local baseBg = on and C.card2 or Color(20, 20, 22, 170)
		drawbox(8, 0, 0, w, h, J.LerpCol(self._h, baseBg, col))
		if self._h > 0.01 and not matBtn:IsError() then
			drawmat(0, 0, 0, w, h, Color(255, 255, 255, math.floor(110 * self._h)), matBtn)
		end
		drawoutl(8, 0, 0, w, h, Color(255, 255, 255, on and math.floor(Lerp(self._h, 18, 65)) or 10), 1)

		local fnt = font or "rpJust.18"
		surface.SetFont(fnt)
		local tw = select(1, surface.GetTextSize(t))
		local icoSz = iconName and s(18) or 0
		local gap = iconName and s(10) or 0
		local totalW = icoSz + gap + tw
		local sx = math.Round((w - totalW) * 0.5)
		local txtCol = on and J.LerpCol(self._h, Color(225, 225, 225), C.white) or Color(255, 255, 255, 70)
		if iconName then
			J.Icon(iconName, sx, h * 0.5 - icoSz * 0.5, icoSz, txtCol)
		end
		draw.SimpleText(t, fnt, sx + icoSz + gap, h * 0.5, txtCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		if not enabled() then return end
		surface.PlaySound("ui/buttonclickrelease.wav")
		if onClick then onClick() end
	end
	return b
end

function J.Entry(parent, placeholder, numeric)
	local e = parent:Add("DTextEntry")
	e:SetFont("rpJust.18")
	e:SetNumeric(numeric and true or false)
	e:SetTextInset(s(14), 0)
	e:SetDrawLanguageID(false)
	e.Paint = function(self, w, h)
		drawbox(8, 0, 0, w, h, C.card)
		drawoutl(8, 0, 0, w, h, self:HasFocus() and C.red or C.line, 1)
		if self:GetValue() == "" then
			draw.SimpleText(placeholder or "", "rpJust.16", s(14), h * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(C.white, C.red, C.white)
	end
	return e
end

local activeFrame
function J.Close()
	if IsValid(activeFrame) then activeFrame:Remove() end
end

function J.Frame(title, sub, w, h, useRobBg)
	if IsValid(activeFrame) then activeFrame:Remove() end
	local f = vgui.Create("EditablePanel")
	activeFrame = f
	f:SetSize(w, h)
	f:Center()
	f:MakePopup()
	f:SetAlpha(0)
	f:AlphaTo(255, 0.18)
	f.Paint = function(self, pw, ph)
		RNDX.DrawBlur(0, 0, pw, ph, nil, s(12), s(12), s(12), s(12))
		drawbox(12, 0, 0, pw, ph, C.bg)
		if useRobBg and not matRobBg:IsError() then
			drawmat(0, 0, 0, pw, ph, C.white, matRobBg)
		end
		drawoutl(12, 0, 0, pw, ph, C.line, 1)

		-- Логотип JUST слева сверху
		if not matLogo:IsError() then
			drawmat(0, s(22), s(20), s(190), s(47), C.white, matLogo)
		end
		if title and title ~= "" then
			drawbox(2, s(224), s(28), s(2), s(32), Color(255, 255, 255, 28))
			draw.SimpleText(title, "rpJust.22", s(240), sub and s(35) or s(44), C.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if sub and sub ~= "" then
				local st = isfunction(sub) and sub() or sub
				draw.SimpleText(st, "rpJust.14", s(240), s(56), C.grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end

		drawbox(0, s(28), s(82), pw - s(56), 1, Color(255, 255, 255, 16))
		if self.PaintExtra then self:PaintExtra(pw, ph) end
	end
	f.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then
			self:Remove()
			gui.HideGameUI()
		end
	end

	local close = f:Add("DButton")
	close:SetSize(s(114), s(42))
	close:SetPos(w - s(28) - s(114), s(22))
	close:SetText("")
	close.Paint = function(self, cw, ch)
		self._h = math.Approach(self._h or 0, self:IsHovered() and 1 or 0, FrameTime() * 6)
		drawbox(8, 0, 0, cw, ch, J.LerpCol(self._h, C.card2, C.red))
		drawoutl(8, 0, 0, cw, ch, Color(255, 255, 255, math.floor(Lerp(self._h, 16, 55))), 1)
		local col = J.LerpCol(self._h, C.grey, C.white)
		if not matClose:IsError() then
			drawmat(0, s(18), ch * 0.5 - s(6), s(12), s(12), col, matClose)
		else
			J.Icon("crosscircle", s(16), ch * 0.5 - s(7), s(14), col)
		end
		draw.SimpleText("Выйти", "rpJust.16", s(38), ch * 0.5, col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	close.DoClick = function()
		surface.PlaySound("ui/buttonclickrelease.wav")
		f:Remove()
	end
	f.CloseBtn = close
	return f
end
