-- "gamemodes\\darkrp\\gamemode\\modules\\rp_govtablet\\govtablet_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.govtablet = rp.govtablet or {}
local T = rp.govtablet

local RNDX = include("autorun/client/rndx.lua")
local drawbox, drawoutline = RNDX.Draw, RNDX.DrawOutlined

local function s(y)
	return math.Round(y * math.min(ScrW(), ScrH()) / 1080)
end

local function fmtMoney(n)
	n = math.floor(tonumber(n) or 0)
	if rp and rp.FormatMoney then
		return rp.FormatMoney(n)
	end
	return string.Comma(n) .. "₽"
end

local function icon(name, x, y, sz, col, fb)
	if FlatIcons and FlatIcons.Draw(name, math.Round(x), math.Round(y), sz, col) then return end
	if fb then
		draw.SimpleText(fb, "MKfont.18", x + sz / 2, y + sz / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function LerpCol(f, a, b)
	return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a))
end

local accent = Color(55, 130, 235)
local base = Color(16, 16, 16, 204)
local dark = Color(24, 22, 23)
local dim = Color(255, 255, 255, 128)
local green = Color(134, 205, 72)
local amber = Color(235, 150, 30)
local red = Color(235, 95, 85)

local function styleVBar(scroll)
	local vbar = scroll:GetVBar()
	vbar:SetWide(s(4))
	vbar:SetHideButtons(true)
	vbar.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(255, 255, 255, 10)) end
	vbar.btnGrip.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(255, 255, 255, 60)) end
end

local function styledButton(parent, txt, col, onClick)
	local b = parent:Add("DButton")
	b:SetText("")
	b.Paint = function(self, w, h)
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		local c = col or accent
		drawbox(8, 0, 0, w, h, ColorAlpha(c, 35 + 185 * self.lerp))
		drawoutline(8, 0, 0, w, h, ColorAlpha(c, 130 + 125 * self.lerp), 1)
		draw.SimpleText(isfunction(txt) and txt() or txt, "MKfont.14", math.Round(w / 2), math.Round(h / 2), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		surface.PlaySound("ui/buttonclickrelease.wav")
		onClick()
	end
	return b
end

local function styledInput(parent, placeholder, numeric)
	local e = parent:Add("DTextEntry")
	e:SetFont("MKfont.16")
	e:SetTextColor(color_white)
	e:SetCursorColor(color_white)
	e:SetHighlightColor(accent)
	e:SetDrawLanguageID(false)
	e:SetTextInset(s(12), 0)
	if numeric then e:SetNumeric(true) end
	e.Paint = function(self, w, h)
		drawbox(8, 0, 0, w, h, dark)
		drawoutline(8, 0, 0, w, h, self:HasFocus() and accent or Color(255, 255, 255, 25), 1)
		if self:GetValue() == "" then
			draw.SimpleText(placeholder, "MKfont.14", s(12), math.Round(h / 2), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		self:DrawTextEntryText(color_white, accent, color_white)
	end
	return e
end

-- ===================== Модальное окно ввода =====================
local function openPrompt(title, sub, fields, onSubmit)
	local modal = vgui.Create("EditablePanel")
	modal:SetSize(ScrW(), ScrH())
	modal:MakePopup()
	modal.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then self:Remove() gui.HideGameUI() end
	end
	modal.Paint = function(_, w, h)
		draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 150))
	end

	local boxH = s(170) + #fields * s(58)
	local box = modal:Add("EditablePanel")
	box:SetSize(s(440), boxH)
	box:Center()
	box.Paint = function(_, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		drawbox(12, 0, 0, w, h, Color(16, 16, 16, 245))
		drawoutline(12, 0, 0, w, h, Color(255, 255, 255, 50), 1)
		draw.SimpleText(title, "MKfont.20", s(24), s(28), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(sub or "", "MKfont.14", s(24), s(52), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local inputs = {}
	local y = s(76)
	for i, f in ipairs(fields) do
		local inp = styledInput(box, f.placeholder, f.numeric)
		inp:SetPos(s(24), y)
		inp:SetSize(s(392), s(44))
		if f.value then inp:SetValue(tostring(f.value)) end
		inputs[i] = inp
		y = y + s(56)
	end

	local cancel = styledButton(box, "Отмена", Color(120, 120, 120), function() modal:Remove() end)
	cancel:SetPos(s(24), boxH - s(64))
	cancel:SetSize(s(190), s(42))

	local okBtn = styledButton(box, "Подтвердить", accent, function()
		local vals = {}
		for i, inp in ipairs(inputs) do vals[i] = inp:GetValue() end
		if onSubmit(vals) ~= false then
			modal:Remove()
		end
	end)
	okBtn:SetPos(s(226), boxH - s(64))
	okBtn:SetSize(s(190), s(42))
end

-- ===================== Режим камеры наблюдения =====================
local camState = nil
local savedHooks = nil

local function suppressThirdPerson()
	if savedHooks then return end
	savedHooks = {}
	local cv = hook.GetTable().CalcView
	if cv then
		for _, name in ipairs({"ThirdPersonCalcView", "thirdPersonView"}) do
			if cv[name] then
				savedHooks[name] = cv[name]
				hook.Remove("CalcView", name)
			end
		end
	end
end

local function restoreThirdPerson()
	if not savedHooks then return end
	for name, fn in pairs(savedHooks) do
		hook.Add("CalcView", name, fn)
	end
	savedHooks = nil
end

local function stopCameraView()
	if not camState then return end
	T.ViewingEntIndex = nil
	camState = nil
	restoreThirdPerson()
	net.Start("rp.govtablet.CamView")
		net.WriteBool(false)
	net.SendToServer()
end

local function startCameraView(camList, startIndex)
	if not istable(camList) or #camList == 0 then return end
	local idx = math.Clamp(startIndex or 1, 1, #camList)
	local c = camList[idx]

	suppressThirdPerson()

	T.ViewingEntIndex = c.entIndex
	camState = {
		list = camList,
		idx = idx,
		entIndex = c.entIndex,
		pos = c.pos or Vector(0, 0, 0),
		ang = Angle(0, 0, 0),
		name = c.name,
		yawOff = 0,
		pitchOff = 12,
		fov = 85,
	}

	net.Start("rp.govtablet.CamView")
		net.WriteBool(true)
		net.WriteUInt(c.entIndex, 16)
	net.SendToServer()
end

net.Receive("rp.govtablet.CamView", function()
	if not camState then return end
	local idx = net.ReadUInt(16)
	local pos = net.ReadVector()
	local ang = net.ReadAngle()
	local name = net.ReadString()
	if camState.entIndex == idx then
		camState.pos = pos
		camState.ang = ang
		camState.name = name
	end
end)

local function switchCamera(dir)
	if not camState or #camState.list <= 1 then return end
	local nextIdx = camState.idx + dir
	if nextIdx < 1 then nextIdx = #camState.list end
	if nextIdx > #camState.list then nextIdx = 1 end
	startCameraView(camState.list, nextIdx)
end

hook.Add("CalcView", "rp.govtablet.CamCalcView", function(pl, pos, angles, fov)
	if not camState then return end
	if not pl:Alive() or not T.HasAccess(pl) then
		stopCameraView()
		return
	end

	local ent = Entity(camState.entIndex or 0)
	local basePos = IsValid(ent) and ent:GetPos() or camState.pos
	local baseAng = IsValid(ent) and ent:GetAngles() or camState.ang
	local viewAng = Angle(
		math.Clamp(baseAng.p + camState.pitchOff, -45, 55),
		baseAng.y + camState.yawOff,
		0
	)
	local viewPos
	if IsValid(ent) then
		viewPos = ent:LocalToWorld(ent:OBBCenter()) + baseAng:Forward() * 20
	else
		viewPos = basePos + baseAng:Forward() * 28
	end

	return {
		origin = viewPos,
		angles = viewAng,
		fov = camState.fov,
		drawviewer = true,
	}
end)

hook.Add("ShouldDrawLocalPlayer", "rp.govtablet.CamDrawPlayer", function()
	if camState then return true end
end)

hook.Add("CreateMove", "rp.govtablet.CamControl", function(cmd)
	if not camState then return end
	local dx = cmd:GetMouseX()
	local dy = cmd:GetMouseY()
	if dx ~= 0 or dy ~= 0 then
		camState.yawOff = math.Clamp(camState.yawOff - dx * 0.04, -75, 75)
		camState.pitchOff = math.Clamp(camState.pitchOff + dy * 0.04, -35, 50)
	end
	local wheel = cmd:GetMouseWheel()
	if wheel ~= 0 then
		camState.fov = math.Clamp(camState.fov - wheel * 6, 35, 90)
	end
	cmd:SetViewAngles(LocalPlayer():EyeAngles())
	cmd:ClearMovement()
	cmd:ClearButtons()
end)

hook.Add("HUDPaint", "rp.govtablet.CamOverlay", function()
	if not camState then return end
	local w, h = ScrW(), ScrH()
	-- Лёгкие CCTV-рамки сверху и снизу
	draw.RoundedBox(0, 0, 0, w, s(56), Color(10, 12, 16, 210))
	draw.RoundedBox(0, 0, h - s(48), w, s(48), Color(10, 12, 16, 210))

	local pulse = math.sin(CurTime() * 4) > 0
	drawbox(6, s(24), s(20), s(14), s(14), pulse and red or Color(120, 40, 40))
	draw.SimpleText("REC  •  " .. (camState.name or "КАМЕРА"), "MKfont.18", s(48), s(27), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local zoom = string.format("ZOOM x%.1f  •  %s", 90 / camState.fov, os.date("%H:%M:%S"))
	draw.SimpleText(zoom, "MKfont.16", w - s(24), s(27), dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	draw.SimpleText("Мышь — обзор   •   Колёсико — зум   •   [A / D] — переключить камеру   •   [Пробел / ПКМ / ESC] — выход", "MKfont.14", w / 2, h - s(24), dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end)

-- ===================== Уведомления (тревоги и приказы) =====================
local activeToast = nil
net.Receive("rp.govtablet.Notify", function()
	local kind = net.ReadString()
	local title = net.ReadString()
	local body = net.ReadString()
	local level = net.ReadUInt(4)

	local now = CurTime()
	activeToast = {
		kind = kind,
		title = title,
		body = body,
		level = level,
		startTime = now,
		untilTime = now + 8,
	}

	if kind == "alert" and level == 2 then
		surface.PlaySound("ambient/alarms/klaxon1.wav")
	else
		surface.PlaySound("buttons/blip1.wav")
	end
end)

hook.Add("HUDPaint", "rp.govtablet.ToastHUD", function()
	if not activeToast then return end
	local now = CurTime()
	if now > activeToast.untilTime then
		activeToast = nil
		return
	end

	local dur = activeToast.untilTime - activeToast.startTime
	local elapsed = now - activeToast.startTime
	local rem = activeToast.untilTime - now

	local inT = math.Clamp(elapsed / 0.35, 0, 1)
	local outT = math.Clamp(rem / 0.45, 0, 1)
	local easeIn = 1 - math.pow(1 - inT, 3)
	local alpha = math.min(easeIn, outT)

	local w = ScrW()
	local bw, bh = s(540), s(78)
	local bx = math.Round((w - bw) / 2)
	local by = math.Round(Lerp(easeIn, -bh - s(20), s(24)) - (1 - outT) * s(18))
	local col = activeToast.kind == "alert" and (activeToast.level == 2 and red or amber) or accent

	drawbox(10, bx, by, bw, bh, Color(16, 16, 16, 235 * alpha))
	drawoutline(10, bx, by, bw, bh, ColorAlpha(col, 175 * alpha), 1)
	drawbox(3, bx, by + s(12), s(4), bh - s(28), ColorAlpha(col, 255 * alpha))
	icon(activeToast.kind == "alert" and "megaphone" or "doc", bx + s(18), by + s(21), s(28), ColorAlpha(col, 255 * alpha), "!")
	draw.SimpleText(activeToast.title, "MKfont.18", bx + s(58), by + s(24), ColorAlpha(color_white, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(activeToast.body, "MKfont.14", bx + s(58), by + s(48), ColorAlpha(dim, 160 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	-- Полоска оставшегося времени
	local frac = math.Clamp(rem / dur, 0, 1)
	drawbox(2, bx + s(12), by + bh - s(6), (bw - s(24)) * frac, s(3), ColorAlpha(col, 210 * alpha))
end)

-- ===================== Окно оплаты штрафов для гражданина =====================
local finesFrame
net.Receive("rp.govtablet.OpenFines", function()
	local len = net.ReadUInt(32)
	local data = util.JSONToTable(util.Decompress(net.ReadData(len)) or "[]") or {}

	if IsValid(finesFrame) then finesFrame:Remove() end
	local W, H = s(560), s(480)
	finesFrame = vgui.Create("EditablePanel")
	finesFrame:SetSize(W, H)
	finesFrame:Center()
	finesFrame:MakePopup()
	finesFrame:SetAlpha(0)
	finesFrame:AlphaTo(255, 0.2)
	finesFrame.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then self:Remove() gui.HideGameUI() end
	end
	finesFrame.Paint = function(_, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		drawbox(12, 0, 0, w, h, Color(16, 16, 16, 235))
		drawoutline(12, 0, 0, w, h, Color(255, 255, 255, 50), 1)
		drawbox(8, s(24), s(22), s(42), s(42), amber)
		icon("receipt", s(34), s(32), s(22), color_white, "₽")
		draw.SimpleText("Неоплаченные штрафы", "MKfont.24", s(80), s(34), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Оплатите выписанные вам штрафы", "MKfont.14", s(80), s(56), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		drawbox(0, s(24), s(82), w - s(48), 1, Color(217, 217, 217, 12))
		if #data == 0 then
			draw.SimpleText("У вас нет неоплаченных штрафов", "MKfont.18", w / 2, h / 2 + s(20), dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	local close = finesFrame:Add("DButton")
	close:SetText("")
	close:SetSize(s(40), s(40))
	close:SetPos(W - s(24) - s(40), s(22))
	close.Paint = function(self, w, h)
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		drawbox(8, 0, 0, w, h, base)
		drawbox(8, 0, 0, w, h, ColorAlpha(amber, 255 * self.lerp))
		icon("crosscircle", s(10), s(10), s(20), color_white, "×")
	end
	close.DoClick = function() finesFrame:Remove() end

	local scroll = finesFrame:Add("DScrollPanel")
	scroll:SetPos(s(24), s(96))
	scroll:SetSize(W - s(48), H - s(120))
	styleVBar(scroll)

	for _, f in ipairs(data) do
		local row = scroll:Add("DPanel")
		row:Dock(TOP)
		row:DockMargin(0, 0, s(6), s(8))
		row:SetTall(s(74))
		row.Paint = function(_, w, h)
			drawbox(10, 0, 0, w, h, base)
			drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 20), 1)
			draw.SimpleText(f.reason, "MKfont.16", s(14), s(24), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText("Выписал: " .. (f.issuer or "Полиция") .. " • " .. os.date("%d.%m %H:%M", f.ts or 0), "MKfont.12", s(14), s(48), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end

		local pay = styledButton(row, "Оплатить " .. fmtMoney(f.amount), green, function()
			net.Start("rp.govtablet.PayFine")
				net.WriteUInt(f.id, 32)
			net.SendToServer()
		end)
		pay:SetSize(s(160), s(42))
		pay:SetPos(W - s(48) - s(178), s(16))
	end
end)

-- ===================== Главное окно планшета =====================
local tabletFrame
local tabletData
local activeTab = "citizens"
local selectedSid = nil

local function buildTablet()
	if not tabletData then return end
	if IsValid(tabletFrame) then tabletFrame:Remove() end

	local W, H = s(1120), s(680)
	local fr = vgui.Create("EditablePanel")
	tabletFrame = fr
	fr:SetSize(W, H)
	fr:Center()
	fr:MakePopup()
	fr:SetAlpha(0)
	fr:AlphaTo(255, 0.18)

	fr.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then
			self:Remove()
			gui.HideGameUI()
		end
	end

	fr.Think = function(self)
		if not T.HasAccess(LocalPlayer()) then
			self:Remove()
		end
	end

	fr.Paint = function(_, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		drawbox(12, 0, 0, w, h, Color(16, 16, 16, 235))
		drawoutline(12, 0, 0, w, h, Color(255, 255, 255, 50), 1)

		-- Шапка
		drawbox(8, s(28), s(22), s(44), s(44), accent)
		icon("shield", s(38), s(32), s(24), color_white, "★")
		draw.SimpleText("Планшет госструктур", "MKfont.26", s(86), s(34), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local roleStr = team.GetName(LocalPlayer():Team()) or "Госслужащий"
		if tabletData.isLeader then roleStr = roleStr .. " • Руководитель" end
		draw.SimpleText(roleStr, "MKfont.14", s(86), s(56), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		drawbox(0, s(28), s(84), w - s(56), 1, Color(217, 217, 217, 12))
	end

	-- Кнопки шапки: Обновить и Закрыть
	local close = fr:Add("DButton")
	close:SetText("")
	close:SetSize(s(44), s(44))
	close:SetPos(W - s(28) - s(44), s(22))
	close.Paint = function(self, w, h)
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		drawbox(8, 0, 0, w, h, base)
		drawbox(8, 0, 0, w, h, ColorAlpha(red, 255 * self.lerp))
		icon("crosscircle", s(12), s(12), s(20), color_white, "×")
	end
	close.DoClick = function() fr:Remove() end

	local refresh = fr:Add("DButton")
	refresh:SetText("")
	refresh:SetSize(s(44), s(44))
	refresh:SetPos(W - s(28) - s(96), s(22))
	refresh.Paint = function(self, w, h)
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		drawbox(8, 0, 0, w, h, base)
		drawbox(8, 0, 0, w, h, ColorAlpha(accent, 255 * self.lerp))
		icon("refresh", s(12), s(12), s(20), color_white, "↻")
	end
	refresh.DoClick = function()
		surface.PlaySound("ui/buttonclickrelease.wav")
		net.Start("rp.govtablet.Open")
		net.SendToServer()
	end

	-- Подсчёт бейджей
	local unpaidTotal = 0
	for _, f in ipairs(tabletData.allFines or {}) do
		if not f.paid then unpaidTotal = unpaidTotal + 1 end
	end
	local alertCount = #(tabletData.alerts or {})
	local unreadOrders = 0
	for _, o in ipairs(tabletData.orders or {}) do
		if not o.read then unreadOrders = unreadOrders + 1 end
	end

	-- Левый сайдбар
	local sideW = s(220)
	local content = fr:Add("DPanel")
	content:SetPos(s(28) + sideW + s(20), s(102))
	content:SetSize(W - s(56) - sideW - s(20), H - s(130))
	content.Paint = nil

	local tabs = {
		{ id = "citizens", name = "Граждане", ic = "users", badge = #(tabletData.players or {}) },
		{ id = "orders", name = "Тревоги и приказы", ic = "megaphone", badge = alertCount + unreadOrders, badgeCol = alertCount > 0 and red or accent },
		{ id = "cameras", name = "Камеры", ic = "eye", badge = #(tabletData.cameras or {}) },
	}

	local renderTab

	for i, tb in ipairs(tabs) do
		local b = fr:Add("DButton")
		b:SetText("")
		b:SetPos(s(28), s(102) + (i - 1) * s(58))
		b:SetSize(sideW, s(48))
		b.Paint = function(self, w, h)
			local cur = activeTab == tb.id
			self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, (self:IsHovered() or cur) and 1 or 0)
			drawbox(10, 0, 0, w, h, cur and ColorAlpha(accent, 45) or base)
			drawoutline(10, 0, 0, w, h, cur and accent or Color(255, 255, 255, 18 + 30 * self.lerp), cur and 1.5 or 1)
			icon(tb.ic, s(14), s(14), s(20), cur and accent or color_white, "")
			draw.SimpleText(tb.name, "MKfont.14", s(42), math.Round(h / 2), cur and color_white or LerpCol(self.lerp, dim, color_white), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			if (tb.badge or 0) > 0 then
				local bCol = tb.badgeCol or Color(255, 255, 255, 35)
				drawbox(6, w - s(38), s(13), s(28), s(22), ColorAlpha(bCol, tb.badgeCol and 200 or 40))
				draw.SimpleText(tostring(tb.badge), "MKfont.12", w - s(24), math.Round(h / 2), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		b.DoClick = function()
			surface.PlaySound("ui/buttonclickrelease.wav")
			activeTab = tb.id
			renderTab()
		end
	end

	-- ===================== Отрисовка вкладок =====================
	renderTab = function()
		content:Clear()
		local cw, ch = content:GetWide(), content:GetTall()

		-- 1. ВКЛАДКА: ГРАЖДАНЕ
		if activeTab == "citizens" then
			local listW = s(300)
			local search = styledInput(content, "Поиск по нику или SteamID...")
			search:SetPos(0, 0)
			search:SetSize(listW, s(42))

			local pScroll = content:Add("DScrollPanel")
			pScroll:SetPos(0, s(52))
			pScroll:SetSize(listW, ch - s(52))
			styleVBar(pScroll)

			local dossier = content:Add("DPanel")
			dossier:SetPos(listW + s(18), 0)
			dossier:SetSize(cw - listW - s(18), ch)
			dossier.Paint = nil

			local function renderDossier(plData)
				dossier:Clear()
				if not plData then
					dossier.Paint = function(_, w, h)
						drawbox(10, 0, 0, w, h, base)
						draw.SimpleText("Выберите гражданина из списка слева", "MKfont.16", w / 2, h / 2, dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					end
					return
				end
				dossier.Paint = nil

				local dw, dh = dossier:GetWide(), dossier:GetTall()
				local targetEnt = Entity(plData.entIndex)
				local jCol = Color(plData.jobCol[1], plData.jobCol[2], plData.jobCol[3])

				-- Шапка досье
				local head = dossier:Add("DPanel")
				head:SetPos(0, 0)
				head:SetSize(dw, s(128))
				head.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 22), 1)
					drawbox(4, s(16), s(16), s(6), s(44), jCol)
					draw.SimpleText(plData.nick, "MKfont.20", s(32), s(28), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(plData.job .. "  •  " .. plData.steamid, "MKfont.14", s(32), s(52), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

					local stTxt = "Статус: нарушений не зафиксировано"
					local stCol = green
					if plData.arrested then
						stTxt = "Статус: арестован (в камере)"
						stCol = amber
					elseif plData.wanted then
						stTxt = "В РОЗЫСКЕ: " .. (plData.wantedReason ~= "" and plData.wantedReason or "Без причины")
						stCol = red
					elseif plData.warranted then
						stTxt = "Статус: выдан ордер на обыск"
						stCol = amber
					end
					draw.SimpleText(stTxt, "MKfont.14", s(32), s(76), stCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end

				-- Кнопки действий (розыск, ордер, штраф)
				local bw = (dw - s(32) - s(16)) / 3
				local bWanted = styledButton(head, plData.wanted and "Снять розыск" or "Объявить в розыск", plData.wanted and green or red, function()
					if not IsValid(targetEnt) then return end
					if plData.wanted then
						net.Start("rp.govtablet.Wanted")
							net.WriteEntity(targetEnt)
							net.WriteBool(false)
							net.WriteString("")
						net.SendToServer()
					else
						openPrompt("Объявить в розыск", "Гражданин: " .. plData.nick, {
							{ placeholder = "Причина розыска..." }
						}, function(vals)
							if string.Trim(vals[1] or "") == "" then return false end
							net.Start("rp.govtablet.Wanted")
								net.WriteEntity(targetEnt)
								net.WriteBool(true)
								net.WriteString(vals[1])
							net.SendToServer()
						end)
					end
				end)
				bWanted:SetPos(s(16), s(90))
				bWanted:SetSize(bw, s(30))

				local bWarrant = styledButton(head, plData.warranted and "Снять ордер" or "Ордер на обыск", amber, function()
					if not IsValid(targetEnt) then return end
					if plData.warranted then
						net.Start("rp.govtablet.Warrant")
							net.WriteEntity(targetEnt)
							net.WriteBool(false)
							net.WriteString("")
						net.SendToServer()
					else
						openPrompt("Запросить ордер", "Гражданин: " .. plData.nick, {
							{ placeholder = "Основание для обыска..." }
						}, function(vals)
							if string.Trim(vals[1] or "") == "" then return false end
							net.Start("rp.govtablet.Warrant")
								net.WriteEntity(targetEnt)
								net.WriteBool(true)
								net.WriteString(vals[1])
							net.SendToServer()
						end)
					end
				end)
				bWarrant:SetPos(s(16) + bw + s(8), s(90))
				bWarrant:SetSize(bw, s(30))

	

				-- Скролл деталей досье: Транспорт, Штрафы, История преступлений
				local dScroll = dossier:Add("DScrollPanel")
				dScroll:SetPos(0, s(140))
				dScroll:SetSize(dw, dh - s(140))
				styleVBar(dScroll)

				local function addSection(title, icName, icCol, rows, emptyText)
					local sec = dScroll:Add("DPanel")
					sec:Dock(TOP)
					sec:DockMargin(0, 0, s(6), s(12))
					local itemH = s(36)
					local count = math.max(1, #rows)
					sec:SetTall(s(44) + count * itemH + s(10))
					sec.Paint = function(_, w, h)
						drawbox(10, 0, 0, w, h, base)
						drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 18), 1)
						icon(icName, s(14), s(12), s(18), icCol, "")
						draw.SimpleText(title, "MKfont.16", s(40), s(21), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						drawbox(0, s(14), s(38), w - s(28), 1, Color(217, 217, 217, 12))
						if #rows == 0 then
							draw.SimpleText(emptyText, "MKfont.14", s(16), s(58), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
						else
							for idx, r in ipairs(rows) do
								local ry = s(44) + (idx - 1) * itemH
								drawbox(6, s(12), ry + s(2), w - s(24), itemH - s(6), dark)
								draw.SimpleText(r.left, "MKfont.14", s(22), ry + itemH / 2 - s(1), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
								draw.SimpleText(r.right or "", "MKfont.12", w - s(22), ry + itemH / 2 - s(1), r.col or dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
							end
						end
					end
				end

				local vehRows = {}
				for _, v in ipairs(plData.vehicles or {}) do
					vehRows[#vehRows + 1] = {
						left = v.name,
						right = v.spawned and "На карте" or "В гараже",
						col = v.spawned and green or dim,
					}
				end
				addSection("Транспорт (" .. #vehRows .. ")", "car", accent, vehRows, "Зарегистрированного транспорта нет")

				local fineRows = {}
				for _, f in ipairs(plData.fines or {}) do
					fineRows[#fineRows + 1] = {
						left = fmtMoney(f.amount) .. " — " .. f.reason,
						right = (f.paid and "Оплачен" or "Не оплачен") .. " • " .. os.date("%d.%m %H:%M", f.ts or 0),
						col = f.paid and green or red,
					}
				end
				addSection("Штрафы (неоплаченных: " .. (plData.unpaidCount or 0) .. ")", "receipt", amber, fineRows, "Штрафов нет")

				local histRows = {}
				for _, hItem in ipairs(plData.history or {}) do
					histRows[#histRows + 1] = {
						left = "[" .. hItem.kind .. "] " .. hItem.reason,
						right = hItem.actor .. " • " .. os.date("%d.%m %H:%M", hItem.ts or 0),
						col = hItem.kind == "Розыск" and red or (hItem.kind == "Арест" and amber or dim),
					}
				end
				addSection("История правонарушений (" .. #histRows .. ")", "doc", red, histRows, "Ранее нарушений не зафиксировано")
			end

			local function populatePlayers(query)
				pScroll:Clear()
				query = string.lower(string.Trim(query or ""))
				local firstItem, selectedItem
				for _, plData in ipairs(tabletData.players or {}) do
					local match = query == ""
						or string.find(string.lower(plData.nick), query, 1, true)
						or string.find(string.lower(plData.steamid), query, 1, true)
						or string.find(string.lower(plData.job), query, 1, true)
					if match then
						if not firstItem then firstItem = plData end
						if selectedSid == plData.sid then selectedItem = plData end

						local row = pScroll:Add("DButton")
						row:Dock(TOP)
						row:DockMargin(0, 0, s(6), s(6))
						row:SetTall(s(58))
						row:SetText("")
						local jCol = Color(plData.jobCol[1], plData.jobCol[2], plData.jobCol[3])
						row.Paint = function(self, w, h)
							local sel = selectedSid == plData.sid
							self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, (self:IsHovered() or sel) and 1 or 0)
							drawbox(8, 0, 0, w, h, sel and ColorAlpha(accent, 45) or base)
							drawoutline(8, 0, 0, w, h, sel and accent or Color(255, 255, 255, 16 + 30 * self.lerp), 1)
							drawbox(3, s(8), s(10), s(4), h - s(20), jCol)
							draw.SimpleText(plData.nick, "MKfont.14", s(20), s(20), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							draw.SimpleText(plData.job, "MKfont.12", s(20), s(40), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
							if plData.wanted then
								drawbox(4, w - s(70), s(10), s(60), s(18), ColorAlpha(red, 210))
								draw.SimpleText("РОЗЫСК", "MKfont.12", w - s(40), s(19), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
							elseif (plData.unpaidCount or 0) > 0 then
								drawbox(4, w - s(84), s(10), s(74), s(18), ColorAlpha(amber, 190))
								draw.SimpleText("ШТРАФЫ: " .. plData.unpaidCount, "MKfont.12", w - s(47), s(19), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
							end
						end
						row.DoClick = function()
							surface.PlaySound("ui/buttonclickrelease.wav")
							selectedSid = plData.sid
							renderDossier(plData)
						end
					end
				end
				if selectedItem then
					renderDossier(selectedItem)
				elseif firstItem then
					selectedSid = firstItem.sid
					renderDossier(firstItem)
				else
					renderDossier(nil)
				end
			end

			search.OnValueChange = function(self, val) populatePlayers(val) end
			search.OnChange = function(self) populatePlayers(self:GetValue()) end
			populatePlayers("")

		-- 2. ВКЛАДКА: ШТРАФЫ
		elseif activeTab == "fines" then
			local scroll = content:Add("DScrollPanel")
			scroll:SetPos(0, 0)
			scroll:SetSize(cw, ch)
			styleVBar(scroll)

			if #(tabletData.allFines or {}) == 0 then
				local emp = content:Add("DPanel")
				emp:SetSize(cw, ch)
				emp.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					draw.SimpleText("В базе пока нет выписанных штрафов", "MKfont.16", w / 2, h / 2, dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return
			end

			for _, f in ipairs(tabletData.allFines or {}) do
				local row = scroll:Add("DPanel")
				row:Dock(TOP)
				row:DockMargin(0, 0, s(6), s(8))
				row:SetTall(s(62))
				row.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 18), 1)
					drawbox(3, s(10), s(12), s(4), h - s(24), f.paid and green or red)
					draw.SimpleText(f.target .. "  •  " .. fmtMoney(f.amount), "MKfont.16", s(24), s(21), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText("Причина: " .. f.reason .. "  •  Выписал: " .. f.issuer, "MKfont.12", s(24), s(43), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(f.paid and "ОПЛАЧЕН" or "НЕ ОПЛАЧЕН", "MKfont.14", w - s(18), s(21), f.paid and green or red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
					draw.SimpleText(os.date("%d.%m %H:%M", f.ts or 0), "MKfont.12", w - s(18), s(43), dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
				end
			end

		-- 3. ВКЛАДКА: ТРЕВОГИ И ПРИКАЗЫ
		elseif activeTab == "orders" then
			local leftW = tabletData.isLeader and math.floor(cw * 0.58) or cw
			local feed = content:Add("DScrollPanel")
			feed:SetPos(0, 0)
			feed:SetSize(leftW, ch)
			styleVBar(feed)

			for _, a in ipairs(tabletData.alerts or {}) do
				local card = feed:Add("DPanel")
				card:Dock(TOP)
				card:DockMargin(0, 0, s(6), s(8))
				card:SetTall(s(76))
				local col = a.level == 2 and red or amber
				card.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, ColorAlpha(col, 32))
					drawoutline(10, 0, 0, w, h, col, 1)
					icon("megaphone", s(14), s(16), s(22), col, "!")
					draw.SimpleText("ТРЕВОГА: " .. a.title, "MKfont.16", s(44), s(24), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(a.reason .. " • " .. a.author, "MKfont.12", s(44), s(48), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				if tabletData.isLeader then
					local rem = styledButton(card, "Снять", col, function()
						net.Start("rp.govtablet.Alert")
							net.WriteString("remove")
							net.WriteUInt(a.id, 32)
						net.SendToServer()
					end)
					rem:SetSize(s(90), s(34))
					rem:SetPos(leftW - s(112), s(21))
				end
			end

			for _, o in ipairs(tabletData.orders or {}) do
				local card = feed:Add("DPanel")
				card:Dock(TOP)
				card:DockMargin(0, 0, s(6), s(8))
				card:SetTall(s(76))
				local col = o.isPersonal and amber or accent
				card.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					drawoutline(10, 0, 0, w, h, o.read and Color(255, 255, 255, 18) or col, 1)
					icon("doc", s(14), s(16), s(20), col, "")
					local tag = o.isPersonal and ("Личный приказ (" .. (o.targetName or "") .. "): ") or "Общий приказ: "
					draw.SimpleText(tag .. o.title, "MKfont.16", s(42), s(24), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText(o.text .. " • От: " .. o.author .. " (" .. os.date("%H:%M", o.ts or 0) .. ")", "MKfont.12", s(42), s(48), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
				if not o.read then
					local rd = styledButton(card, "Принято", green, function()
						net.Start("rp.govtablet.OrderRead")
							net.WriteUInt(o.id, 32)
						net.SendToServer()
					end)
					rd:SetSize(s(96), s(34))
					rd:SetPos(leftW - s(118), s(21))
				end
			end

			if #(tabletData.alerts or {}) == 0 and #(tabletData.orders or {}) == 0 then
				local emp = feed:Add("DPanel")
				emp:Dock(TOP)
				emp:SetTall(s(120))
				emp.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					draw.SimpleText("Активных тревог и приказов нет", "MKfont.16", w / 2, h / 2, dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
			end

			-- Панель управления для начальства
			if tabletData.isLeader then
				local rx = leftW + s(16)
				local rw = cw - rx
				local panel = content:Add("DPanel")
				panel:SetPos(rx, 0)
				panel:SetSize(rw, ch)
				panel.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 22), 1)
					draw.SimpleText("Панель руководства", "MKfont.18", s(18), s(26), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					drawbox(0, s(18), s(46), w - s(36), 1, Color(217, 217, 217, 12))
					draw.SimpleText("Объявить тревогу", "MKfont.14", s(18), s(66), amber, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText("Отправить приказ", "MKfont.14", s(18), s(262), accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end

				local aTitle = styledInput(panel, "Заголовок тревоги (напр. Код Красный)")
				aTitle:SetPos(s(18), s(82))
				aTitle:SetSize(rw - s(36), s(38))

				local aReason = styledInput(panel, "Причина / указания составу...")
				aReason:SetPos(s(18), s(128))
				aReason:SetSize(rw - s(36), s(38))

				local bWarn = styledButton(panel, "Тревога (Жёлтая)", amber, function()
					net.Start("rp.govtablet.Alert")
						net.WriteString("create")
						net.WriteString(aTitle:GetValue())
						net.WriteString(aReason:GetValue())
						net.WriteUInt(1, 4)
					net.SendToServer()
				end)
				bWarn:SetPos(s(18), s(176))
				bWarn:SetSize((rw - s(46)) / 2, s(40))

				local bRed = styledButton(panel, "Тревога (Красная)", red, function()
					net.Start("rp.govtablet.Alert")
						net.WriteString("create")
						net.WriteString(aTitle:GetValue())
						net.WriteString(aReason:GetValue())
						net.WriteUInt(2, 4)
					net.SendToServer()
				end)
				bRed:SetPos(s(28) + (rw - s(46)) / 2, s(176))
				bRed:SetSize((rw - s(46)) / 2, s(40))

				-- Приказы
				local targetBox = panel:Add("DComboBox")
				targetBox:SetPos(s(18), s(280))
				targetBox:SetSize(rw - s(36), s(38))
				targetBox:SetFont("MKfont.14")
				targetBox:SetTextColor(color_white)
				targetBox:AddChoice("Все госслужащие (общий приказ)", 0, true)
				for _, plData in ipairs(tabletData.players or {}) do
					if plData.isGov then
						targetBox:AddChoice(plData.nick .. " (" .. plData.job .. ")", plData.entIndex)
					end
				end
				targetBox.Paint = function(_, w, h)
					drawbox(8, 0, 0, w, h, dark)
					drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 25), 1)
				end

				local oTitle = styledInput(panel, "Заголовок приказа...")
				oTitle:SetPos(s(18), s(326))
				oTitle:SetSize(rw - s(36), s(38))

				local oText = styledInput(panel, "Текст приказа...")
				oText:SetPos(s(18), s(372))
				oText:SetSize(rw - s(36), s(38))

				local bOrder = styledButton(panel, "Отправить приказ", accent, function()
					local _, idxVal = targetBox:GetSelected()
					local isPers = isnumber(idxVal) and idxVal > 0
					net.Start("rp.govtablet.Order")
						net.WriteBool(isPers)
						if isPers then net.WriteEntity(Entity(idxVal)) end
						net.WriteString(oTitle:GetValue())
						net.WriteString(oText:GetValue())
					net.SendToServer()
				end)
				bOrder:SetPos(s(18), s(422))
				bOrder:SetSize(rw - s(36), s(44))
			end

		-- 4. ВКЛАДКА: КАМЕРЫ
		elseif activeTab == "cameras" then
			local scroll = content:Add("DScrollPanel")
			scroll:SetPos(0, 0)
			scroll:SetSize(cw, ch)
			styleVBar(scroll)

			if #(tabletData.cameras or {}) == 0 then
				local emp = content:Add("DPanel")
				emp:SetSize(cw, ch)
				emp.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					draw.SimpleText("Камеры наблюдения (rp_gov_camera) ещё не расставлены на карте", "MKfont.16", w / 2, h / 2, dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				end
				return
			end

			local myPos = LocalPlayer():GetPos()
			for idx, c in ipairs(tabletData.cameras or {}) do
				local dist = math.Round(myPos:Distance(c.pos or myPos) / 40)
				local row = scroll:Add("DPanel")
				row:Dock(TOP)
				row:DockMargin(0, 0, s(6), s(8))
				row:SetTall(s(70))
				row.Paint = function(_, w, h)
					drawbox(10, 0, 0, w, h, base)
					drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 20), 1)
					drawbox(8, s(14), s(14), s(42), s(42), ColorAlpha(c.active and accent or red, 35))
					icon("eye", s(24), s(24), s(22), c.active and accent or red, "◉")
					draw.SimpleText(c.name, "MKfont.18", s(70), s(24), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
					draw.SimpleText((c.active and "Онлайн" or "Отключена") .. "  •  ~" .. dist .. " м", "MKfont.12", s(70), s(48), c.active and green or red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end

				local btnW = s(150)
				local watch = styledButton(row, "Подключиться", accent, function()
					fr:Remove()
					startCameraView(tabletData.cameras, idx)
				end)
				watch:SetSize(btnW, s(40))
				watch:SetPos(cw - s(24) - btnW, s(15))

				if tabletData.isAdmin then
					local ren = styledButton(row, "Название", Color(120, 120, 120), function()
						openPrompt("Переименовать камеру", "Текущее: " .. c.name, {
							{ placeholder = "Новое название точки", value = c.name }
						}, function(vals)
							if string.Trim(vals[1] or "") == "" then return false end
							net.Start("rp.govtablet.CamRename")
								net.WriteEntity(Entity(c.entIndex))
								net.WriteString(vals[1])
							net.SendToServer()
						end)
					end)
					ren:SetSize(s(120), s(40))
					ren:SetPos(cw - s(24) - btnW - s(130), s(15))
				end
			end
		end
	end

	renderTab()
end

net.Receive("rp.govtablet.Open", function()
	local len = net.ReadUInt(32)
	local raw = util.Decompress(net.ReadData(len)) or "{}"
	tabletData = util.JSONToTable(raw)
	buildTablet()
end)

-- ===================== Горячие клавиши (M — планшет, управление камерой) =====================
local lastPress = 0
hook.Add("PlayerButtonDown", "rp.govtablet.Hotkeys", function(pl, key)
	if not IsFirstTimePredicted() then return end
	if pl ~= LocalPlayer() then return end

	if camState then
		if key == KEY_ESCAPE or key == KEY_SPACE or key == MOUSE_RIGHT then
			stopCameraView()
			if key == KEY_ESCAPE then gui.HideGameUI() end
			return
		elseif key == KEY_A or key == KEY_LEFT then
			switchCamera(-1)
			return
		elseif key == KEY_D or key == KEY_RIGHT then
			switchCamera(1)
			return
		end
		return
	end

	if key == KEY_M then
		if gui.IsGameUIVisible() or vgui.CursorVisible() then return end
		if CurTime() - lastPress < 0.35 then return end
		lastPress = CurTime()
		if not T.HasAccess(pl) then return end

		if IsValid(tabletFrame) then
			tabletFrame:Remove()
		else
			net.Start("rp.govtablet.Open")
			net.SendToServer()
		end
	end
end)
