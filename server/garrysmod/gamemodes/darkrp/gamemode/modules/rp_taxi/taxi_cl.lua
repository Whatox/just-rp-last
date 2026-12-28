-- "gamemodes\\darkrp\\gamemode\\modules\\rp_taxi\\taxi_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.taxi = rp.taxi or {}
local T = rp.taxi

local RNDX = include("autorun/client/rndx.lua")
local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end

T.Grind = nil
T.Order = nil
T.AdminPoints = T.AdminPoints or {}

net.Receive("rp.taxi.AdminSync", function()
	local len = net.ReadUInt(32)
	local raw = util.Decompress(net.ReadData(len)) or "[]"
	local tbl = util.JSONToTable(raw) or {}
	T.AdminPoints = {}
	for _, v in ipairs(tbl) do
		if istable(v) and v.x and v.y and v.z then
			T.AdminPoints[#T.AdminPoints + 1] = Vector(v.x, v.y, v.z)
		end
	end
end)
local activeOffer

net.Receive("rp.taxi.GrindState", function()
	local active = net.ReadBool()
	if not active then T.Grind = nil return end
	T.Grind = {
		hasPassenger = net.ReadBool(),
		targetPos = net.ReadVector(),
		trips = net.ReadUInt(16),
	}
end)

net.Receive("rp.taxi.OrderState", function()
	local active = net.ReadBool()
	if not active then T.Order = nil return end
	T.Order = {
		isDriver = net.ReadBool(),
		phase = net.ReadString(),
		otherNick = net.ReadString(),
		dest = net.ReadString(),
		rate = net.ReadUInt(16),
		meters = net.ReadUInt(16),
		fare = net.ReadUInt(32),
		otherEnt = net.ReadEntity(),
		targetPos = net.ReadVector(),
	}
end)

net.Receive("rp.taxi.OpenMode", function()
	local curMode = net.ReadString()
	local curRate = net.ReadUInt(16)
	local J = rp.justui
	if not J then return end
	local C = J.col
	local W, H = s(720), s(470)
	local f = J.Frame("Служба такси", "Выберите режим работы (/taximenu — открыть меню)", W, H)

	local rate = math.Clamp(curRate, T.MinRate, T.MaxRate)
	local cardW = (W - s(28) * 2 - s(16)) / 2
	local cardH = s(336)
	local cy = s(106)

	-- Карточка 1: Гринд-заработок
	local c1 = f:Add("DPanel")
	c1:SetPos(s(28), cy)
	c1:SetSize(cardW, cardH)
	c1.Paint = function(_, w, h)
		RNDX.Draw(10, 0, 0, w, h, C.card)
		RNDX.DrawOutlined(10, 0, 0, w, h, curMode == "grind" and C.yellow or C.line, 1)
		RNDX.Draw(8, s(18), s(18), s(46), s(46), ColorAlpha(C.yellow, 28))
		J.Icon("route", s(29), s(29), s(24), C.yellow)
		draw.SimpleText("Гринд-заработок", "rpJust.20", s(76), s(31), C.white, 0, 1)
		draw.SimpleText("Перевозка NPC у дорог", "rpJust.14", s(76), s(52), C.grey, 0, 1)

		local items = {
			{"mappin", "Пассажиры ждут на остановках", C.grey},
			{"car", "Подъезжайте к обочине", C.grey},
			{"coins", "Оплата: 1 500 ₽ — 5 000 ₽ за рейс", C.green},
		}
		for i, it in ipairs(items) do
			local iy = s(92) + (i - 1) * s(36)
			RNDX.Draw(6, s(18), iy, w - s(36), s(30), Color(255, 255, 255, 6))
			J.Icon(it[1], s(28), iy + s(7), s(16), it[3])
			draw.SimpleText(it[2], "rpJust.14", s(52), iy + s(15), it[3], 0, 1)
		end
	end
	local b1 = J.Button(c1, curMode == "grind" and "Активен (новый рейс)" or "Выбрать гринд", "route", nil, function()
		net.Start("rp.taxi.SetMode")
			net.WriteUInt(1, 2)
			net.WriteUInt(rate, 16)
		net.SendToServer()
		J.Close()
	end, C.yellow)
	b1:SetPos(s(18), cardH - s(62))
	b1:SetSize(cardW - s(36), s(44))

	-- Карточка 2: Настоящий заработок
	local c2 = f:Add("DPanel")
	c2:SetPos(s(28) + cardW + s(16), cy)
	c2:SetSize(cardW, cardH)
	c2.Paint = function(_, w, h)
		RNDX.Draw(10, 0, 0, w, h, C.card)
		RNDX.DrawOutlined(10, 0, 0, w, h, curMode == "real" and C.green or C.line, 1)
		RNDX.Draw(8, s(18), s(18), s(46), s(46), ColorAlpha(C.green, 28))
		J.Icon("users", s(29), s(29), s(24), C.green)
		draw.SimpleText("Настоящий заработок", "rpJust.20", s(76), s(31), C.white, 0, 1)
		draw.SimpleText("Заказы от игроков (/taxi)", "rpJust.14", s(76), s(52), C.grey, 0, 1)

		RNDX.Draw(8, s(18), s(90), w - s(36), s(96), Color(16, 16, 18, 220))
		RNDX.DrawOutlined(8, s(18), s(90), w - s(36), s(96), C.line, 1)
		draw.SimpleText("Тариф за 10 метров", "rpJust.14", w * 0.5, s(110), C.grey, 1, 1)
		draw.SimpleText(J.Money(rate) .. " / 10 м", "rpJust.26", w * 0.5, s(142), C.green, 1, 1)
		draw.SimpleText("Диапазон: 100 ₽ — 500 ₽", "rpJust.12", w * 0.5, s(170), C.dim, 1, 1)
	end

	local minus = J.Button(c2, "50 ₽", "minus", function() return rate > T.MinRate end, function()
		rate = math.max(T.MinRate, rate - 50)
	end, C.red, "rpJust.16")
	minus:SetPos(s(18), s(202))
	minus:SetSize((cardW - s(46)) / 2, s(38))

	local plus = J.Button(c2, "50 ₽", "plus", function() return rate < T.MaxRate end, function()
		rate = math.min(T.MaxRate, rate + 50)
	end, C.green, "rpJust.16")
	plus:SetPos(s(28) + (cardW - s(46)) / 2, s(202))
	plus:SetSize((cardW - s(46)) / 2, s(38))

	local b2 = J.Button(c2, curMode == "real" and "Обновить тариф" or "Выйти на линию", "car", nil, function()
		net.Start("rp.taxi.SetMode")
			net.WriteUInt(2, 2)
			net.WriteUInt(rate, 16)
		net.SendToServer()
		J.Close()
	end, C.green)
	b2:SetPos(s(18), cardH - s(62))
	b2:SetSize(cardW - s(36), s(44))
end)

net.Receive("rp.taxi.OpenCall", function()
	local J = rp.justui
	if not J then return end
	local C = J.col
	local f = J.Frame("Вызов такси", "Укажите пункт назначения", s(520), s(260))
	local entry = J.Entry(f, "Например: Мэрия, Банк, Больница...", false)
	entry:SetPos(s(28), s(112))
	entry:SetSize(s(464), s(48))

	local btn = J.Button(f, "Вызвать такси", "car", nil, function()
		net.Start("rp.taxi.PlaceOrder")
			net.WriteString(entry:GetValue() or "")
		net.SendToServer()
		J.Close()
	end, C.red)
	btn:SetPos(s(28), s(178))
	btn:SetSize(s(464), s(48))
end)

net.Receive("rp.taxi.Offer", function()
	local id = net.ReadUInt(32)
	local nick = net.ReadString()
	local dest = net.ReadString()
	local distM = net.ReadUInt(16)
	local dur = net.ReadUInt(8)

	if IsValid(activeOffer) then activeOffer:Remove() end
	local till = RealTime() + dur
	local J = rp.justui
	if not J then return end
	local C = J.col

	local f = vgui.Create("EditablePanel")
	activeOffer = f
	f:SetSize(s(440), s(164))
	f:SetPos(ScrW() / 2 - s(220), ScrH() - s(265))
	f:MakePopup()
	f:SetKeyboardInputEnabled(false)
	f.Think = function(self)
		if RealTime() > till then self:Remove() end
	end
	f.Paint = function(_, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		RNDX.Draw(12, 0, 0, w, h, C.bg)
		RNDX.DrawOutlined(12, 0, 0, w, h, C.line, 1)
		RNDX.Draw(8, s(16), s(16), s(46), s(46), ColorAlpha(C.yellow, 28))
		J.Icon("car", s(27), s(27), s(24), C.yellow)
		draw.SimpleText("Новый заказ · " .. distM .. " м", "rpJust.18", s(74), s(29), C.white, 0, 1)
		draw.SimpleText(nick .. " → " .. dest, "rpJust.14", s(74), s(52), C.grey, 0, 1)
		local left = math.max(0, math.ceil(till - RealTime()))
		draw.SimpleText(left .. " с", "rpJust.14", w - s(18), s(29), C.yellow, 2, 1)
	end

	local yesBtn = J.Button(f, "Принять", "checkcircle", nil, function()
		net.Start("rp.taxi.Respond")
			net.WriteUInt(id, 32)
			net.WriteBool(true)
		net.SendToServer()
		if IsValid(f) then f:Remove() end
	end, C.green, "rpJust.16")
	yesBtn:SetPos(s(16), s(100))
	yesBtn:SetSize(s(198), s(44))

	local noBtn = J.Button(f, "Отклонить", "crosscircle", nil, function()
		net.Start("rp.taxi.Respond")
			net.WriteUInt(id, 32)
			net.WriteBool(false)
		net.SendToServer()
		if IsValid(f) then f:Remove() end
	end, C.red, "rpJust.16")
	noBtn:SetPos(s(226), s(100))
	noBtn:SetSize(s(198), s(44))
	surface.PlaySound("buttons/button17.wav")
end)

local function drawJustMarker(worldPos, iconName, label, distM, accentCol)
	local sp = (worldPos + Vector(0, 0, 52)):ToScreen()
	if not sp.visible then return end
	local txt = label .. " · " .. distM .. " м"
	surface.SetFont("rpJust.14")
	local tw = select(1, surface.GetTextSize(txt))
	local padX, icoSz = s(12), s(16)
	local bw = padX + icoSz + s(8) + tw + padX
	local bh = s(34)
	local x, y = math.Round(sp.x - bw * 0.5), math.Round(sp.y - bh * 0.5)
	RNDX.DrawBlur(x, y, bw, bh, nil, s(8), s(8), s(8), s(8))
	RNDX.Draw(8, x, y, bw, bh, Color(16, 16, 16, 232))
	RNDX.DrawOutlined(8, x, y, bw, bh, ColorAlpha(accentCol, 150), 1)
	if FlatIcons then
		FlatIcons.Draw(iconName, x + padX, math.Round(y + (bh - icoSz) * 0.5), icoSz, accentCol)
	end
	draw.SimpleText(txt, "rpJust.14", x + padX + icoSz + s(8), y + bh * 0.5, color_white, 0, 1)
end

hook.Add("HUDPaint", "rp.taxi.HUD", function()
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end
	local J = rp.justui
	local C = J and J.col or { bg = Color(16, 16, 16, 238), card = Color(24, 24, 27, 238), line = Color(255, 255, 255, 24), yellow = Color(255, 200, 80), green = Color(134, 205, 72), red = Color(194, 56, 56), grey = Color(180, 180, 180), white = color_white }

	local g = T.Grind
	if g and g.targetPos then
		local dist = math.Round(lp:GetPos():Distance(g.targetPos) / T.UnitsPerMeter)
		drawJustMarker(g.targetPos, g.hasPassenger and "flag" or "mappin", g.hasPassenger and "Высадка" or "Пассажир", dist, C.yellow)

		local w, h = s(340), s(92)
		local x, y = ScrW() - w - s(24), s(202)
		RNDX.DrawBlur(x, y, w, h, nil, s(10), s(10), s(10), s(10))
		RNDX.Draw(10, x, y, w, h, C.bg)
		RNDX.DrawOutlined(10, x, y, w, h, C.line, 1)
		RNDX.Draw(8, x + s(14), y + s(14), s(40), s(40), ColorAlpha(C.yellow, 28))
		if FlatIcons then FlatIcons.Draw("car", x + s(23), y + s(23), s(22), C.yellow) end

		draw.SimpleText("Такси · Гринд", "rpJust.18", x + s(64), y + s(24), C.white, 0, 1)
		draw.SimpleText("Рейсов: " .. g.trips, "rpJust.14", x + w - s(16), y + s(24), C.green, 2, 1)
		draw.SimpleText((g.hasPassenger and "Довезите пассажира" or "Заберите пассажира") .. " · " .. dist .. " м", "rpJust.14", x + s(64), y + s(46), C.grey, 0, 1)

		RNDX.Draw(6, x + s(14), y + s(64), w - s(28), s(18), Color(255, 255, 255, 8))
		draw.SimpleText("/taximenu — сменить режим", "rpJust.12", x + w * 0.5, y + s(73), C.dim or C.grey, 1, 1)
	end

	local o = T.Order
	if o then
		local pos = IsValid(o.otherEnt) and o.otherEnt:GetPos() or o.targetPos
		if o.phase == "pickup" and pos then
			drawJustMarker(pos, o.isDriver and "user" or "car", o.otherNick, o.meters, C.green)
		end

		local w, h = s(360), s(112)
		local x, y = ScrW() - w - s(24), s(202)
		RNDX.DrawBlur(x, y, w, h, nil, s(10), s(10), s(10), s(10))
		RNDX.Draw(10, x, y, w, h, C.bg)
		RNDX.DrawOutlined(10, x, y, w, h, C.line, 1)
		RNDX.Draw(8, x + s(14), y + s(14), s(40), s(40), ColorAlpha(C.green, 28))
		if FlatIcons then FlatIcons.Draw("car", x + s(23), y + s(23), s(22), C.green) end

		if o.isDriver then
			draw.SimpleText("Заказ: " .. o.otherNick, "rpJust.18", x + s(64), y + s(24), C.white, 0, 1)
			draw.SimpleText(rp.FormatMoney(o.rate) .. "/10м", "rpJust.14", x + w - s(16), y + s(24), C.yellow, 2, 1)
			draw.SimpleText("Куда: " .. o.dest, "rpJust.14", x + s(64), y + s(46), C.grey, 0, 1)
			local bot = o.phase == "pickup" and ("До клиента: " .. o.meters .. " м") or ("Проехали: " .. o.meters .. " м · К оплате: " .. rp.FormatMoney(o.fare))
			RNDX.Draw(6, x + s(14), y + s(68), w - s(28), s(30), Color(255, 255, 255, 8))
			draw.SimpleText(bot, "rpJust.14", x + w * 0.5, y + s(83), C.green, 1, 1)
		else
			draw.SimpleText("Таксист: " .. o.otherNick, "rpJust.18", x + s(64), y + s(24), C.white, 0, 1)
			draw.SimpleText(rp.FormatMoney(o.rate) .. "/10м", "rpJust.14", x + w - s(16), y + s(24), C.yellow, 2, 1)
			draw.SimpleText("Маршрут: " .. o.dest, "rpJust.14", x + s(64), y + s(46), C.grey, 0, 1)
			local bot = o.phase == "pickup" and ("Такси в пути · " .. o.meters .. " м") or ("В пути: " .. o.meters .. " м · Счётчик: " .. rp.FormatMoney(o.fare))
			RNDX.Draw(6, x + s(14), y + s(68), w - s(28), s(30), Color(255, 255, 255, 8))
			draw.SimpleText(bot, "rpJust.14", x + w * 0.5, y + s(83), C.green, 1, 1)
		end
	end
end)
