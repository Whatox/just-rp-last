-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\cl_requests.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local fonts = {
	title = upui.Font("Gilroy-Semibold@29"),
	desc = upui.Font("Gilroy-Medium@16"),
	entry = upui.Font("Gilroy-Medium@18"),
	btn = upui.Font("Gilroy-Medium@18"),
	close = upui.Font("Gilroy-Medium@14"),
	player = upui.Font("Gilroy-Semibold@29"),
	search = upui.Font("Gilroy-Medium@18"),
	name = upui.Font("Gilroy-Semibold@19"),
	job = upui.Font("Gilroy-Medium@14"),
}

local colors = {
	bg = upui.HexColor("141414", 0.45),
	border = upui.HexColor("FFFFFF", 0.1),
	line = upui.HexColor("FFFFFF", 0.06),
	entry = upui.HexColor("FFFFFF", 0.02),
	entryBorder = upui.HexColor("FFFFFF", 0.1),
	placeholder = upui.HexColor("FFFFFF", 0.5),
	btn = upui.HexColor("C23838"),
	modal = upui.HexColor("141414", 0.8),
}

local icons = {
	close = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_cross.png') or Material('icon16/box.png')),
	check = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_yes.png') or Material('icon16/box.png')),
	search = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_search.png') or Material('icon16/box.png')),
}

local function OpenModal(panel)
	panel:SetAlpha(0)
	panel._animAlpha = 0
	pluv.anim.Create(panel, 0.25, {
		index = "modal_open",
		subject = panel,
		target = { _animAlpha = 255 },
		easing = "outCubic",
		think = function(anim, p)
			if not IsValid(p) then return end
			p:SetAlpha(p._animAlpha)
			if IsValid(p.centerMenu) then
				local cx, cy = (ScrW() - p.centerMenu:GetWide()) * 0.5, (ScrH() - p.centerMenu:GetTall()) * 0.5
				p.centerMenu:SetPos(cx, cy + upui.ScaleH(18) * (1 - p._animAlpha / 255))
			end
		end
	})
end

local function CloseModal(panel, callback)
	if not IsValid(panel) or panel._isClosing then return end
	panel._isClosing = true
	panel:SetMouseInputEnabled(false)
	panel:SetKeyboardInputEnabled(false)
	pluv.anim.Kill(panel, "modal_open")
	panel._animAlpha = panel:GetAlpha()
	pluv.anim.Create(panel, 0.2, {
		index = "modal_close",
		subject = panel,
		target = { _animAlpha = 0 },
		easing = "outCubic",
		think = function(anim, p)
			if not IsValid(p) then return end
			p:SetAlpha(p._animAlpha)
			if IsValid(p.centerMenu) then
				local cx, cy = (ScrW() - p.centerMenu:GetWide()) * 0.5, (ScrH() - p.centerMenu:GetTall()) * 0.5
				p.centerMenu:SetPos(cx, cy + upui.ScaleH(18) * (1 - p._animAlpha / 255))
			end
		end,
		onComplete = function(anim, p)
			if IsValid(p) then
				p:Remove()
			end
			if callback then callback() end
		end
	})
end

local function CreateExitButton(menu, parentModal)
	local btn = vgui.Create("DButton", menu)
	btn:SetSize(upui.ScaleW(126), upui.ScaleH(54))
	btn:SetPos(menu:GetWide() - upui.ScaleW(32) - upui.ScaleW(126), upui.ScaleH(32))
	btn:SetText("")
	btn:SetCursor("hand")
	btn.lerpHover = 0
	btn.Paint = function(s, w, h)
		s.lerpHover = math.Clamp(s:IsHovered() and s.lerpHover + FrameTime() * 10 or s.lerpHover - FrameTime() * 10, 0, 1)
		RNDX.Rect(0, 0, w, h):Rad(8):Color(upui.HexColor("FFFFFF", 0.02 + 0.03 * s.lerpHover)):Draw()
		RNDX.Rect(0, 0, w, h):Rad(8):Outline(1):Color(colors.border):Draw()

		surface.SetFont(fonts.close)
		local tw = surface.GetTextSize("Выйти")
		local startX = (w - (upui.ScaleW(11) + upui.ScaleW(8) + tw)) * 0.5
		local alpha = math.Round(128 + 127 * s.lerpHover)
		local clr = Color(255, 255, 255, alpha)

		local _m = uprp.ResolveWebMat(icons.close) if not _m then return end surface.SetMaterial(_m)
		surface.SetDrawColor(255, 255, 255, alpha)
		surface.DrawTexturedRect(startX, (h - upui.ScaleH(11)) * 0.5, upui.ScaleW(11), upui.ScaleH(11))

		draw.SimpleText("Выйти", fonts.close, startX + upui.ScaleW(11) + upui.ScaleW(8), h * 0.5, clr, 0, 1)
	end
	btn.DoClick = function()
		CloseModal(parentModal)
	end
	return btn
end

local activeInputRequest
local function CreateInputRequest(isNumber, title, text, default, min, max, cback)
	if IsValid(activeInputRequest) then activeInputRequest:Remove() end

	local fr = vgui.Create("EditablePanel")
	activeInputRequest = fr
	fr:SetSize(ScrW(), ScrH())
	fr:SetPos(0, 0)
	fr:SetZPos(32767)
	fr:MakePopup()

	fr.Paint = function(s, w, h)
		local frac = s:GetAlpha() / 255
		RNDX.Rect(0, 0, w, h):Blur(2 * frac):Draw()
		RNDX.Rect(0, 0, w, h):Color(upui.HexColor("141414", 0.8 * frac)):Draw()
	end

	fr.OnMousePressed = function(s)
		CloseModal(s)
	end

	local menu = vgui.Create("EditablePanel", fr)
	menu:SetSize(upui.ScaleW(673), upui.ScaleH(392))
	menu:Center()
	menu.OnMousePressed = function() end
	fr.centerMenu = menu

	menu.Paint = function(s, w, h)
		RNDX.Rect(0, 0, w, h):Rad(25):Blur(1.5):Draw()
		RNDX.Rect(0, 0, w, h):Rad(25):Color(colors.bg):Draw()
		RNDX.Rect(0, 0, w, h):Rad(25):Outline(1):Color(colors.border):Draw()

		draw.SimpleText(title or "Действие", fonts.title, upui.ScaleW(49), upui.ScaleH(47), color_white, 0, 0)
		draw.SimpleText(text or (isNumber and "Введите число" or "Введите текст"), fonts.desc, upui.ScaleW(49), upui.ScaleH(87), colors.placeholder, 0, 0)

		RNDX.Rect(upui.ScaleW(67), upui.ScaleH(134), upui.ScaleW(539), 1):Color(colors.line):Draw()
		RNDX.Rect(upui.ScaleW(67), upui.ScaleH(246), upui.ScaleW(539), 1):Color(colors.line):Draw()
	end

	menu.Think = function()
		if (input.IsKeyDown(KEY_ESCAPE) or gui.IsGameUIVisible()) and not fr._isClosing then
			gui.HideGameUI()
			CloseModal(fr)
		end
	end

	CreateExitButton(menu, fr)

	local inputPanel = vgui.Create("EditablePanel", menu)
	inputPanel:SetSize(upui.ScaleW(571), upui.ScaleH(61))
	inputPanel:SetPos(upui.ScaleW(51), upui.ScaleH(160))
	inputPanel.Paint = function(s, w, h)
		RNDX.Rect(0, 0, w, h):Rad(8):Color(colors.entry):Draw()
		RNDX.Rect(0, 0, w, h):Rad(8):Outline(1):Color(colors.entryBorder):Draw()
	end

	local tentry = vgui.Create("DTextEntry", inputPanel)
	tentry:SetPos(upui.ScaleW(28), upui.ScaleH(16))
	tentry:SetSize(upui.ScaleW(571 - 56), upui.ScaleH(29))
	tentry:SetFont(fonts.entry)
	tentry:SetTextColor(color_white)
	tentry:SetPaintBackground(false)
	tentry:SetDrawLanguageID(false)
	if isNumber then
		tentry:SetNumeric(true)
	end
	if default and default ~= "" then
		tentry:SetValue(tostring(default))
		tentry:SetCaretPos(#tostring(default))
	end
	tentry:RequestFocus()
	timer.Simple(0, function()
		if IsValid(tentry) then
			tentry:RequestFocus()
		end
	end)

	tentry.Paint = function(s, w, h)
		local val = s:GetValue()
		if val == "" then
			draw.SimpleText(isNumber and "Введите число" or "Введите текст", fonts.desc, 0, h * 0.5, colors.placeholder, 0, 1)
		end
		s:DrawTextEntryText(color_white, colors.btn, color_white)
	end

	local btnAction = vgui.Create("DButton", menu)
	btnAction:SetSize(upui.ScaleW(341), upui.ScaleH(73))
	btnAction:SetPos(upui.ScaleW(51), upui.ScaleH(272))
	btnAction:SetText("")
	btnAction.lerpHover = 0
	btnAction.lerpActive = 0
	btnAction.isActive = false

	local function checkValid()
		local val = tentry:GetValue()
		if isNumber then
			local num = tonumber(val)
			if not num then return false end
			if min and num < min then return false end
			if max and num > max then return false end
			return true, num
		end
		if val == nil or string.Trim(val) == "" then return false end
		return true, val
	end

	local function submit()
		local valid, res = checkValid()
		if not valid then return end
		CloseModal(fr, function()
			if cback then cback(res) end
		end)
	end

	btnAction.Think = function(s)
		local valid = checkValid()
		s.isActive = valid
		s:SetCursor(valid and "hand" or "arrow")
		s.lerpActive = math.Clamp(s.lerpActive + ((valid and 1 or 0) - s.lerpActive) * FrameTime() * 10, 0, 1)
		s.lerpHover = math.Clamp(s.lerpHover + ((s:IsHovered() and valid and 1 or 0) - s.lerpHover) * FrameTime() * 10, 0, 1)
	end

	btnAction.Paint = function(s, w, h)
		local opac = 0.5 + 0.5 * s.lerpActive
		local bgCol = upui.LerpColor(s.lerpHover, upui.HexColor("FFFFFF", 0.02 * opac), upui.HexColor("C23838", opac))
		RNDX.Rect(0, 0, w, h):Rad(6):Color(bgCol):Draw()

		if s.lerpHover > 0.01 then
			RNDX.Rect(0, 0, w, h):Rad(6):Outline(1):Color(upui.HexColor("FFFFFF", 0.1 * s.lerpHover * opac)):Draw()
		end

		RNDX.Rect(upui.ScaleW(16), (h - upui.ScaleH(40)) * 0.5, upui.ScaleW(40), upui.ScaleH(40)):Rad(3):Color(upui.HexColor("FFFFFF", 0.04 * opac)):Draw()

		local _m = uprp.ResolveWebMat(icons.check) if not _m then return end surface.SetMaterial(_m)
		surface.SetDrawColor(255, 255, 255, math.Round(255 * opac))
		surface.DrawTexturedRect(upui.ScaleW(28), (h - upui.ScaleH(16)) * 0.5, upui.ScaleW(16), upui.ScaleH(16))

		draw.SimpleText("Действие", fonts.btn, upui.ScaleW(74), h * 0.5, Color(255, 255, 255, math.Round(255 * opac)), 0, 1)
	end

	btnAction.DoClick = submit
	tentry.OnEnter = submit

	OpenModal(fr)
	return fr
end

local activeBoolRequest
local function CreateBoolRequest(title, text, cback, btnText)
	if IsValid(activeBoolRequest) then activeBoolRequest:Remove() end
	if isfunction(text) then
		btnText = cback
		cback = text
		text = title
		title = nil
	end

	local fr = vgui.Create("EditablePanel")
	activeBoolRequest = fr
	fr:SetSize(ScrW(), ScrH())
	fr:SetPos(0, 0)
	fr:SetZPos(32767)
	fr:MakePopup()

	local answered = false
	local function finish(res)
		if answered then return end
		answered = true
		CloseModal(fr, function()
			if cback then cback(res) end
		end)
	end

	fr.Paint = function(s, w, h)
		local frac = s:GetAlpha() / 255
		RNDX.Rect(0, 0, w, h):Blur(2 * frac):Draw()
		RNDX.Rect(0, 0, w, h):Color(upui.HexColor("141414", 0.8 * frac)):Draw()
	end

	fr.OnMousePressed = function(s)
		finish(false)
	end

	local menu = vgui.Create("EditablePanel", fr)
	menu:SetSize(upui.ScaleW(673), upui.ScaleH(392))
	menu:Center()
	menu.OnMousePressed = function() end
	fr.centerMenu = menu

	menu.Paint = function(s, w, h)
		RNDX.Rect(0, 0, w, h):Rad(25):Blur(1.5):Draw()
		RNDX.Rect(0, 0, w, h):Rad(25):Color(colors.bg):Draw()
		RNDX.Rect(0, 0, w, h):Rad(25):Outline(1):Color(colors.border):Draw()

		draw.SimpleText(title or "Подтверждение", fonts.title, upui.ScaleW(49), upui.ScaleH(47), color_white, 0, 0)
		draw.SimpleText("Подтверждение действия", fonts.desc, upui.ScaleW(49), upui.ScaleH(87), colors.placeholder, 0, 0)

		RNDX.Rect(upui.ScaleW(67), upui.ScaleH(134), upui.ScaleW(539), 1):Color(colors.line):Draw()
		RNDX.Rect(upui.ScaleW(67), upui.ScaleH(246), upui.ScaleW(539), 1):Color(colors.line):Draw()
	end

	menu.Think = function()
		if (input.IsKeyDown(KEY_ESCAPE) or gui.IsGameUIVisible()) and not fr._isClosing then
			gui.HideGameUI()
			finish(false)
		elseif (input.IsKeyDown(KEY_ENTER) or input.IsKeyDown(KEY_PAD_ENTER)) and not fr._isClosing then
			finish(true)
		end
	end

	local btnExit = CreateExitButton(menu, fr)
	btnExit.DoClick = function()
		finish(false)
	end

	local msgPanel = vgui.Create("EditablePanel", menu)
	msgPanel:SetSize(upui.ScaleW(571), upui.ScaleH(72))
	msgPanel:SetPos(upui.ScaleW(51), upui.ScaleH(154))
	msgPanel.Paint = function(s, w, h)
		RNDX.Rect(0, 0, w, h):Rad(8):Color(colors.entry):Draw()
		RNDX.Rect(0, 0, w, h):Rad(8):Outline(1):Color(colors.entryBorder):Draw()

		local wrapped = string.Wrap(fonts.desc, text or "Вы уверены, что хотите продолжить?", w - upui.ScaleW(32))
		surface.SetFont(fonts.desc)
		local _, lineH = surface.GetTextSize("A")
		lineH = lineH + upui.ScaleH(3)
		local totalH = #wrapped * lineH
		local startY = (h - totalH) * 0.5
		for i, line in ipairs(wrapped) do
			draw.SimpleText(line, fonts.desc, upui.ScaleW(16), startY + (i - 1) * lineH, color_white, 0, 0)
		end
	end

	local btnAction = vgui.Create("DButton", menu)
	btnAction:SetSize(upui.ScaleW(341), upui.ScaleH(73))
	btnAction:SetPos(upui.ScaleW(51), upui.ScaleH(272))
	btnAction:SetText("")
	btnAction.lerpHover = 0

	btnAction.Think = function(s)
		s:SetCursor("hand")
		s.lerpHover = math.Clamp(s.lerpHover + ((s:IsHovered() and 1 or 0) - s.lerpHover) * FrameTime() * 10, 0, 1)
	end

	btnAction.Paint = function(s, w, h)
		local bgCol = upui.LerpColor(s.lerpHover, upui.HexColor("FFFFFF", 0.02), upui.HexColor("C23838", 1))
		RNDX.Rect(0, 0, w, h):Rad(6):Color(bgCol):Draw()

		if s.lerpHover > 0.01 then
			RNDX.Rect(0, 0, w, h):Rad(6):Outline(1):Color(upui.HexColor("FFFFFF", 0.1 * s.lerpHover)):Draw()
		end

		RNDX.Rect(upui.ScaleW(16), (h - upui.ScaleH(40)) * 0.5, upui.ScaleW(40), upui.ScaleH(40)):Rad(3):Color(upui.HexColor("FFFFFF", 0.04)):Draw()

		local _m = uprp.ResolveWebMat(icons.check) if not _m then return end surface.SetMaterial(_m)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(upui.ScaleW(28), (h - upui.ScaleH(16)) * 0.5, upui.ScaleW(16), upui.ScaleH(16))

		draw.SimpleText(btnText or "Действие", fonts.btn, upui.ScaleW(74), h * 0.5, color_white, 0, 1)
	end

	btnAction.DoClick = function()
		finish(true)
	end

	OpenModal(fr)
	return fr
end

uprp = uprp or {}
upui = upui or {}
ui = ui or {}

function uprp.StringRequest(title, text, default, cback)
	if isfunction(default) then
		cback = default
		default = nil
	end
	return CreateInputRequest(false, title, text, default, nil, nil, cback)
end

function uprp.NumberRequest(title, text, default, min, max, cback)
	if isfunction(default) then
		cback = default
		default = nil
		min = nil
		max = nil
	elseif isfunction(min) then
		cback = min
		min = nil
		max = nil
	elseif isfunction(max) then
		cback = max
		max = nil
	end
	return CreateInputRequest(true, title, text, default, min, max, cback)
end

function uprp.BoolRequest(title, text, cback, btnText)
	return CreateBoolRequest(title, text, cback, btnText)
end

local function check_text_match(text, ply)
	if not IsValid(ply) then return false end
	local name = utf8.lower and utf8.lower(ply:Name() or "") or string.lower(ply:Name() or "")
	if name:find(text, 1, true) then return true end
	local sid = string.lower(ply:SteamID() or "")
	if sid:find(text, 1, true) then return true end
	local sid64 = ply:SteamID64() or ""
	if sid64:find(text, 1, true) then return true end
	local job = (ply.GetJobName and ply:GetJobName()) or (ply.getDarkRPVar and ply:getDarkRPVar("job")) or team.GetName(ply:Team()) or ""
	job = utf8.lower and utf8.lower(job) or string.lower(job)
	if job:find(text, 1, true) then return true end
	return false
end

local activePlayerRequest
function uprp.PlayerRequest(players, cback, customTitle)
	if IsValid(activePlayerRequest) then activePlayerRequest:Remove() end
	if isfunction(players) and isfunction(cback) then
		local iter = players
		players = {}
		for _, ply in iter() do
			players[#players + 1] = ply
		end
	elseif isfunction(players) then
		cback = players
		players = nil
	end
	if not players then
		players = {}
		for _, ply in player.Iterator() do
			players[#players + 1] = ply
		end
	end

	local fr = vgui.Create("EditablePanel")
	activePlayerRequest = fr
	fr:SetSize(ScrW(), ScrH())
	fr:SetPos(0, 0)
	fr:SetZPos(32767)
	fr:MakePopup()

	fr.Paint = function(s, w, h)
		local frac = s:GetAlpha() / 255
		RNDX.Rect(0, 0, w, h):Blur(2 * frac):Draw()
		RNDX.Rect(0, 0, w, h):Color(upui.HexColor("141414", 0.8 * frac)):Draw()
	end

	fr.OnMousePressed = function(s)
		CloseModal(s)
	end

	local menu = vgui.Create("EditablePanel", fr)
	menu:SetSize(upui.ScaleW(673), upui.ScaleH(637))
	menu:Center()
	menu.OnMousePressed = function() end
	fr.centerMenu = menu

	menu.Paint = function(s, w, h)
		RNDX.Rect(0, 0, w, h):Rad(25):Blur(1.5):Draw()
		RNDX.Rect(0, 0, w, h):Rad(25):Color(colors.bg):Draw()
		RNDX.Rect(0, 0, w, h):Rad(25):Outline(1):Color(colors.border):Draw()

		draw.SimpleText(customTitle or "Выбор игрока", fonts.player, upui.ScaleW(49), upui.ScaleH(47), color_white, 0, 0)
		RNDX.Rect(upui.ScaleW(67), upui.ScaleH(130), upui.ScaleW(539), 1):Color(colors.line):Draw()
		RNDX.Rect(upui.ScaleW(67), upui.ScaleH(242), upui.ScaleW(539), 1):Color(colors.line):Draw()
	end

	menu.Think = function()
		if (input.IsKeyDown(KEY_ESCAPE) or gui.IsGameUIVisible()) and not fr._isClosing then
			gui.HideGameUI()
			CloseModal(fr)
		end
	end

	CreateExitButton(menu, fr)

	local searchBar = vgui.Create("EditablePanel", menu)
	searchBar:SetPos(upui.ScaleW(51), upui.ScaleH(156))
	searchBar:SetSize(upui.ScaleW(571), upui.ScaleH(61))
	searchBar.Paint = function(s, w, h)
		RNDX.Rect(0, 0, w, h):Rad(8):Color(colors.entry):Draw()
		RNDX.Rect(0, 0, w, h):Rad(8):Outline(1):Color(colors.entryBorder):Draw()

		local _m = uprp.ResolveWebMat(icons.search) if not _m then return end surface.SetMaterial(_m)
		surface.SetDrawColor(255, 255, 255, 128)
		surface.DrawTexturedRect(upui.ScaleW(21), (h - upui.ScaleH(20)) * 0.5, upui.ScaleW(20), upui.ScaleH(20))
	end

	local searchEntry = vgui.Create("DTextEntry", searchBar)
	searchEntry:Dock(FILL)
	searchEntry:DockMargin(upui.ScaleW(53), 0, upui.ScaleW(16), 0)
	searchEntry:SetFont(fonts.search)
	searchEntry:SetDrawLanguageID(false)
	searchEntry:SetPaintBackground(false)
	searchEntry:SetTextColor(color_white)
	searchEntry:SetCursorColor(color_white)
	searchEntry:SetPlaceholderText("Поиск игрока")
	searchEntry:SetPlaceholderColor(colors.placeholder)
	searchBar.OnMousePressed = function()
		searchEntry:RequestFocus()
	end

	local playerList = vgui.Create("upui.List", menu)
	playerList:SetPos(upui.ScaleW(51), upui.ScaleH(268))
	playerList:SetSize(upui.ScaleW(571), upui.ScaleH(337))

	local cards = {}
	local avClass = vgui.GetControlTable("pluv.SquareAvatar") and "pluv.SquareAvatar" or "AvatarImage"

	for _, ply in ipairs(players) do
		if ply == LocalPlayer() and #players > 1 then continue end

		local card = playerList:Add("DButton")
		card:Dock(TOP)
		card:DockMargin(0, 0, upui.ScaleW(8), upui.ScaleH(7))
		card:SetTall(upui.ScaleH(76))
		card:SetText("")
		card.ply = ply
		card.lerpHover = 0

		local teamColor = team.GetColor(ply:Team())
		local jobColor = Color(teamColor.r, teamColor.g, teamColor.b, math.Round((teamColor.a or 255) * 0.5))
		local jobName = (ply.GetJobName and ply:GetJobName()) or (ply.getDarkRPVar and ply:getDarkRPVar("job")) or team.GetName(ply:Team()) or ""
		local plyName = ply:Name() or ""

		card.Paint = function(s, w, h)
			s.lerpHover = math.Clamp(s:IsHovered() and s.lerpHover + FrameTime() * 10 or s.lerpHover - FrameTime() * 10, 0, 1)
			RNDX.Rect(0, 0, w, h):Rad(8):Color(upui.HexColor("FFFFFF", 0.02 + 0.03 * s.lerpHover)):Draw()

			draw.SimpleText(plyName, fonts.name, upui.ScaleW(76), h * 0.5 - upui.ScaleH(11), color_white, 0, 1)
			draw.SimpleText(jobName, fonts.job, upui.ScaleW(76), h * 0.5 + upui.ScaleH(10), jobColor, 0, 1)
		end

		card.DoClick = function()
			CloseModal(fr, function()
				if cback then cback(ply) end
			end)
		end

		card.Think = function(s)
			if not IsValid(ply) then
				s:Remove()
			end
		end

		local av = vgui.Create(avClass, card)
		av:SetPos(upui.ScaleW(16), upui.ScaleH(16))
		av:SetSize(upui.ScaleH(44), upui.ScaleH(44))
		if IsValid(ply) then
			av:SetPlayer(ply, 64)
		end
		av:SetMouseInputEnabled(false)
		av.PaintOver = function(s, aw, ah)
			RNDX.Rect(0, 0, aw, ah):Rad(8):Outline(1):Color(colors.border):Draw()
		end

		cards[#cards + 1] = card
	end

	searchEntry.OnChange = function(s)
		local val = (utf8.lower and utf8.lower(s:GetValue()) or string.lower(s:GetValue())):Trim()
		for _, card in ipairs(cards) do
			if IsValid(card) and IsValid(card.ply) then
				card:SetVisible(val == "" or check_text_match(val, card.ply))
			end
		end
		playerList:GetCanvas():InvalidateLayout(true)
	end

	OpenModal(fr)
	return fr
end

upui.StringRequest = uprp.StringRequest
upui.NumberRequest = uprp.NumberRequest
upui.PlayerRequest = uprp.PlayerRequest
upui.RequestPlayer = uprp.PlayerRequest
upui.BoolRequest = uprp.BoolRequest

ui.StringRequest = uprp.StringRequest
ui.NumberRequest = uprp.NumberRequest
ui.PlayerRequest = uprp.PlayerRequest
ui.RequestPlayer = uprp.PlayerRequest
ui.BoolRequest = uprp.BoolRequest

uprp.RequestPlayer = uprp.PlayerRequest

