-- "gamemodes\\darkrp\\gamemode\\modules\\rp_robbery\\robbery_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.robbery = rp.robbery or {}
local R = rp.robbery

local RNDX = include("autorun/client/rndx.lua")
local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end

R.Markers = R.Markers or {}
local lootProg = nil

net.Receive("rp.robbery.LootProgress", function()
	local active = net.ReadBool()
	if not active then lootProg = nil return end
	lootProg = {
		title = net.ReadString(),
		till = net.ReadFloat(),
		dur = net.ReadFloat(),
	}
end)

net.Receive("rp.robbery.Marker", function()
	local idx = net.ReadUInt(16)
	local active = net.ReadBool()
	if not active then
		R.Markers[idx] = nil
		return
	end
	R.Markers[idx] = {
		pos = net.ReadVector(),
		title = net.ReadString(),
		till = CurTime() + R.Duration + 10,
	}
end)

net.Receive("rp.robbery.Open", function()
	local ent = net.ReadEntity()
	local kind = net.ReadString()
	local st = net.ReadUInt(4)
	local crims = net.ReadUInt(8)
	local stateEnd = net.ReadFloat()
	local lootLeft = net.ReadUInt(16)

	local J = rp.justui
	if not J then return end
	local C = J.col
	local cfg = R.Configs[kind] or R.Configs.bank
	local isCrim = R.IsCriminal(LocalPlayer())

	local W, H = s(706), s(540)
	local f = J.Frame(cfg.title, nil, W, H, true)

	local pad = s(32)
	local condW = (W - pad * 2 - s(16)) / 2

	-- Секция «Условия:»
	f.PaintExtra = function(_, pw, ph)
		draw.SimpleText("Условия:", "rpJust.22", pad, s(106), C.grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		-- Карточка 1: участники
		local c1x, cy = pad, s(130)
		RNDX.Draw(8, c1x, cy, condW, s(56), C.card)
		RNDX.DrawOutlined(8, c1x, cy, condW, s(56), C.line, 1)
		local crimCol = crims >= R.MinCriminals and C.green or C.white
		J.Icon("users", c1x + s(18), cy + s(18), s(20), crimCol)
		draw.SimpleText("Необходимо " .. R.MinCriminals .. " участника", "rpJust.16", c1x + s(48), cy + s(28), C.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(crims .. "/" .. R.MinCriminals, "rpJust.14", c1x + condW - s(16), cy + s(28), crims >= R.MinCriminals and C.green or C.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		-- Карточка 2: время ограбления / статус
		local c2x = pad + condW + s(16)
		RNDX.Draw(8, c2x, cy, condW, s(56), C.card)
		RNDX.DrawOutlined(8, c2x, cy, condW, s(56), C.line, 1)
		local timeLabel = "Время ограбления " .. J.Time(R.Duration)
		local timeCol = C.white
		if st == 1 then
			timeLabel = "Осталось: " .. J.Time(stateEnd - CurTime())
			timeCol = C.red
		elseif st == 2 then
			timeLabel = "Открыто: " .. lootLeft .. (kind == "bank" and "%" or " шт.")
			timeCol = C.green
		elseif st == 3 and stateEnd > CurTime() then
			timeLabel = "Кулдаун: " .. J.Time(stateEnd - CurTime())
			timeCol = C.yellow
		end
		J.Icon("clock", c2x + s(18), cy + s(18), s(20), timeCol)
		draw.SimpleText(timeLabel, "rpJust.16", c2x + s(48), cy + s(28), timeCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		-- Секция «Награда:»
		draw.SimpleText("Награда:", "rpJust.22", pad, s(222), C.grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local rw, rh = s(248), s(186)
		local rx, ry = pad, s(246)
		RNDX.Draw(10, rx, ry, rw, rh, C.card)
		RNDX.DrawOutlined(10, rx, ry, rw, rh, C.line, 1)

		local rewardTitle = kind == "bank" and J.Money(cfg.reward) or (cfg.minGuns .. "–" .. cfg.maxGuns .. " случайных оружий")
		draw.SimpleText(rewardTitle, "rpJust.18", rx + s(18), ry + s(24), C.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		-- Центральная иконка награды (FlatIcons)
		local icoCol = kind == "bank" and C.green or C.red
		RNDX.Draw(40, rx + rw * 0.5 - s(40), ry + rh * 0.5 - s(24), s(80), s(80), ColorAlpha(icoCol, 22))
		RNDX.DrawOutlined(40, rx + rw * 0.5 - s(40), ry + rh * 0.5 - s(24), s(80), s(80), ColorAlpha(icoCol, 60), 1)
		J.Icon(kind == "bank" and "money" or "gun", rx + rw * 0.5 - s(22), ry + rh * 0.5 - s(6), s(44), icoCol)
	end

	local canStart = isCrim and st == 0 and crims >= R.MinCriminals
	local btnText = "Начать ограбление"
	if not isCrim then
		btnText = "Доступно только криминальным профессиям"
	elseif st == 1 then
		btnText = "Идёт ограбление..."
	elseif st == 3 and stateEnd > CurTime() then
		btnText = "Объект восстанавливается"
	elseif crims < R.MinCriminals then
		btnText = "Недостаточно участников (" .. crims .. "/" .. R.MinCriminals .. ")"
	end

	local btn = J.Button(f, btnText, "robbery", function() return canStart end, function()
		net.Start("rp.robbery.Start")
			net.WriteEntity(ent)
		net.SendToServer()
		J.Close()
	end, C.red, "rpJust.18")
	btn:SetPos(pad, H - pad - s(54))
	btn:SetSize(W - pad * 2, s(54))
end)

hook.Add("HUDPaint", "rp.robbery.HUD", function()
	local U = rp.cui
	if lootProg and U then
		local left = math.max(0, lootProg.till - CurTime())
		local frac = 1 - (left / math.max(0.1, lootProg.dur))
		U.progress(lootProg.title, frac, string.format("%.1f с", left))
	end

	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end

	for idx, m in pairs(R.Markers) do
		if CurTime() > m.till then
			R.Markers[idx] = nil
			continue
		end
		local sp = (m.pos + Vector(0, 0, 56)):ToScreen()
		if sp.visible then
			local dist = math.Round(lp:GetPos():Distance(m.pos) / 40)
			local sz = s(38)
			RNDX.Draw(sz / 2, sp.x - sz / 2, sp.y - sz / 2, sz, sz, Color(16, 16, 16, 235))
			RNDX.DrawOutlined(sz / 2, sp.x - sz / 2, sp.y - sz / 2, sz, sz, Color(194, 56, 56), 2)
			if FlatIcons then
				FlatIcons.Draw("robbery", sp.x - s(10), sp.y - s(10), s(20), Color(194, 56, 56))
			end
			draw.SimpleText(m.title .. " · " .. dist .. " м", "rpJust.14", sp.x, sp.y + s(30), Color(255, 220, 220), 1, 1)
		end
	end
end)
