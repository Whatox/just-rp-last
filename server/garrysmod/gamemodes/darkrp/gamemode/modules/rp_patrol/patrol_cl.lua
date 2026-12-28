-- "gamemodes\\darkrp\\gamemode\\modules\\rp_patrol\\patrol_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.patrol = rp.patrol or {}
local P = rp.patrol

local RNDX = include("autorun/client/rndx.lua")
local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end

local red = Color(194, 56, 56)
local blue = Color(72, 145, 235)
local amber = Color(255, 200, 80)
local green = Color(134, 205, 72)
local dim = Color(180, 180, 180)

P.ClientState = nil
P.AdminRoute = P.AdminRoute or {}

net.Receive("rp.patrol.State", function()
	local active = net.ReadBool()
	if not active then
		P.ClientState = nil
		return
	end
	local isFootMode = net.ReadBool()
	P.ClientState = {
		mode = isFootMode and "foot" or "car",
		score = net.ReadUInt(8),
		goal = net.ReadUInt(8),
		step = net.ReadUInt(16),
		onFoot = net.ReadBool(),
		footLeft = net.ReadUInt(4),
		waitCar = net.ReadBool(),
		targetPos = net.ReadVector(),
	}
end)

net.Receive("rp.patrol.AdminSync", function()
	local len = net.ReadUInt(32)
	local raw = util.Decompress(net.ReadData(len)) or "[]"
	local tbl = util.JSONToTable(raw) or {}
	P.AdminRoute = {}
	for _, v in ipairs(tbl) do
		if istable(v) and v.pos then
			P.AdminRoute[#P.AdminRoute + 1] = { pos = Vector(v.pos.x, v.pos.y, v.pos.z), foot = v.foot == true }
		end
	end
end)

net.Receive("rp.patrol.OpenMenu", function()
	local active = net.ReadBool()
	local cd = net.ReadUInt(16)
	local ptCount = net.ReadUInt(16)

	local J = rp.justui
	if not J then return end
	local C = J.col
	local W = s(680)
	local H = s(active and 310 or 440)
	local f = J.Frame("Патрулирование", active and "Вы сейчас на дежурстве" or "Выберите формат несения службы", W, H)

	if active then
		local st = P.ClientState
		f.PaintExtra = function(_, pw)
			local y = s(106)
			local cw = (pw - s(28) * 2 - s(16)) / 2
			RNDX.Draw(10, s(28), y, cw, s(82), C.card)
			RNDX.DrawOutlined(10, s(28), y, cw, s(82), C.line, 1)
			J.Icon(st and st.mode == "foot" and "userpolice" or "car", s(46), y + s(27), s(28), C.red)
			draw.SimpleText("Формат", "rpJust.14", s(88), y + s(28), C.grey, 0, 1)
			draw.SimpleText(st and (st.mode == "foot" and "Пеший патруль" or "Автопатруль") or "Активен", "rpJust.18", s(88), y + s(54), C.white, 0, 1)

			local x2 = s(28) + cw + s(16)
			RNDX.Draw(10, x2, y, cw, s(82), C.card)
			RNDX.DrawOutlined(10, x2, y, cw, s(82), C.line, 1)
			J.Icon("flag", x2 + s(18), y + s(27), s(28), C.green)
			draw.SimpleText("Прогресс", "rpJust.14", x2 + s(60), y + s(28), C.grey, 0, 1)
			draw.SimpleText(st and (st.score .. " / " .. st.goal) or "—", "rpJust.18", x2 + s(60), y + s(54), C.green, 0, 1)
		end

		local stopBtn = J.Button(f, "Завершить патрулирование", "crosscircle", nil, function()
			net.Start("rp.patrol.Start")
				net.WriteUInt(0, 2)
			net.SendToServer()
			J.Close()
		end, C.red, "rpJust.18")
		stopBtn:SetPos(s(28), H - s(28) - s(52))
		stopBtn:SetSize(W - s(56), s(52))
		return
	end

	local cardW = (W - s(28) * 2 - s(16)) / 2
	local cardH = s(304)
	local cy = s(106)

	local function makeCard(x, title, desc, iconName, col, reward, goalPts, modeId)
		local p = f:Add("DPanel")
		p:SetPos(x, cy)
		p:SetSize(cardW, cardH)
		p.Paint = function(_, w, h)
			RNDX.Draw(10, 0, 0, w, h, C.card)
			RNDX.DrawOutlined(10, 0, 0, w, h, C.line, 1)
			RNDX.Draw(8, s(18), s(18), s(46), s(46), ColorAlpha(col, 28))
			J.Icon(iconName, s(29), s(29), s(24), col)
			draw.SimpleText(title, "rpJust.20", s(76), s(31), C.white, 0, 1)
			draw.SimpleText(desc, "rpJust.14", s(76), s(52), C.grey, 0, 1)

			local rows = {
				{"route", "Точек маршрута: " .. goalPts, C.grey},
				{"coins", "Премия: " .. J.Money(reward), C.green},
			}
			if cd > 0 then
				rows[#rows + 1] = {"clock", "Перерыв: " .. J.Time(cd), C.yellow}
			elseif ptCount == 0 then
				rows[#rows + 1] = {"mappin", "Точки ещё не расставлены", C.red}
			else
				rows[#rows + 1] = {"shield", "Доступно к выходу", C.white}
			end

			for i, r in ipairs(rows) do
				local ry = s(88) + (i - 1) * s(38)
				RNDX.Draw(6, s(18), ry, w - s(36), s(32), Color(255, 255, 255, 6))
				J.Icon(r[1], s(28), ry + s(8), s(16), r[3])
				draw.SimpleText(r[2], "rpJust.14", s(52), ry + s(16), r[3], 0, 1)
			end
		end

		local btn = J.Button(p, "Заступить", iconName, function() return cd <= 0 and ptCount > 0 end, function()
			net.Start("rp.patrol.Start")
				net.WriteUInt(modeId, 2)
			net.SendToServer()
			J.Close()
		end, col, "rpJust.16")
		btn:SetPos(s(18), cardH - s(62))
		btn:SetSize(cardW - s(36), s(44))
	end

	makeCard(s(28), "Пеший патруль", "Обход улиц пешком", "userpolice", amber, P.FootReward, P.FootGoalPoints, 1)
	makeCard(s(28) + cardW + s(16), "Автопатруль", "На служебном авто", "car", red, P.Reward, P.GoalPoints, 2)
end)

hook.Add("HUDPaint", "rp.patrol.HUD", function()
	local st = P.ClientState
	if not st then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end

	local isFoot = st.mode == "foot" or st.onFoot
	local col = isFoot and amber or red
	local dist = math.Round(lp:GetPos():Distance(st.targetPos) / 40)

	-- 2D маркер в стилистике JUST (плашка с размытием и FlatIcons)
	local sp = (st.targetPos + Vector(0, 0, 52)):ToScreen()
	if sp.visible then
		local txt = (isFoot and "Пеший осмотр" or "Точка патруля") .. " · " .. dist .. " м"
		surface.SetFont("rpJust.14")
		local tw = select(1, surface.GetTextSize(txt))
		local padX, icoSz = s(12), s(16)
		local bw, bh = padX + icoSz + s(8) + tw + padX, s(34)
		local mx, my = math.Round(sp.x - bw * 0.5), math.Round(sp.y - bh * 0.5)
		RNDX.DrawBlur(mx, my, bw, bh, nil, s(8), s(8), s(8), s(8))
		RNDX.Draw(8, mx, my, bw, bh, Color(16, 16, 16, 232))
		RNDX.DrawOutlined(8, mx, my, bw, bh, ColorAlpha(col, 150), 1)
		if FlatIcons then
			FlatIcons.Draw(isFoot and "userpolice" or "car", mx + padX, math.Round(my + (bh - icoSz) * 0.5), icoSz, col)
		end
		draw.SimpleText(txt, "rpJust.14", mx + padX + icoSz + s(8), my + bh * 0.5, color_white, 0, 1)
	end

	-- HUD-плашка патруля в стилистике JUST
	local w, h = s(340), s(102)
	local x, y = ScrW() - w - s(24), s(90)
	RNDX.DrawBlur(x, y, w, h, nil, s(10), s(10), s(10), s(10))
	RNDX.Draw(10, x, y, w, h, Color(16, 16, 16, 238))
	RNDX.DrawOutlined(10, x, y, w, h, Color(255, 255, 255, 24), 1)

	RNDX.Draw(8, x + s(14), y + s(14), s(40), s(40), ColorAlpha(col, 28))
	if FlatIcons then
		FlatIcons.Draw(st.mode == "foot" and "userpolice" or "car", x + s(23), y + s(23), s(22), col)
	end

	draw.SimpleText(st.mode == "foot" and "Пеший патруль" or "Автопатруль", "rpJust.18", x + s(64), y + s(24), color_white, 0, 1)
	draw.SimpleText(st.score .. " / " .. (st.goal or P.GoalPoints), "rpJust.16", x + w - s(16), y + s(24), green, 2, 1)

	local sub = "Следуйте к метке · " .. dist .. " м"
	if st.mode == "foot" then
		sub = lp:InVehicle() and "Выйдите из автомобиля для обхода" or ("Идите к точке · " .. dist .. " м")
	elseif st.onFoot then
		sub = "Пеший осмотр · осталось " .. st.footLeft
	elseif st.waitCar or not lp:InVehicle() then
		sub = "Сядьте в служебный автомобиль"
	end
	draw.SimpleText(sub, "rpJust.14", x + s(64), y + s(46), dim, 0, 1)

	local frac = math.Clamp(st.score / math.max(1, st.goal or P.GoalPoints), 0, 1)
	RNDX.Draw(4, x + s(14), y + s(72), w - s(28), s(12), Color(255, 255, 255, 14))
	if frac > 0.01 then
		RNDX.Draw(4, x + s(14), y + s(72), (w - s(28)) * frac, s(12), col)
	end
end)

local function drawWorldRing(pos, r, col)
	local segs = 32
	local pts = {}
	for i = 0, segs do
		local a = (i / segs) * math.pi * 2
		pts[#pts + 1] = { x = math.cos(a) * r, y = math.sin(a) * r }
	end
	cam.Start3D2D(pos + Vector(0, 0, 3), Angle(0, 0, 0), 1)
		surface.SetDrawColor(col.r, col.g, col.b, col.a or 160)
		for i = 1, segs do
			surface.DrawLine(pts[i].x, pts[i].y, pts[i + 1].x, pts[i + 1].y)
		end
	cam.End3D2D()
	render.SetColorMaterial()
	render.DrawBeam(pos, pos + Vector(0, 0, 110), 6, 0, 1, Color(col.r, col.g, col.b, 140))
end

hook.Add("PostDrawTranslucentRenderables", "rp.patrol.World", function()
	local st = P.ClientState
	if st and st.targetPos then
		local isFoot = st.mode == "foot" or st.onFoot
		local col = isFoot and Color(255, 200, 80, 200) or Color(72, 145, 235, 200)
		local r = isFoot and 45 or 90
		drawWorldRing(st.targetPos, r, col)
	end
end)
