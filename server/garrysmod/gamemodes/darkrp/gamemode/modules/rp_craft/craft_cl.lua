-- "gamemodes\\darkrp\\gamemode\\modules\\rp_craft\\craft_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.craft = rp.craft or {}
local C = rp.craft

local RNDX = include("autorun/client/rndx.lua")
local craftProg = nil

net.Receive("rp.craft.Progress", function()
	local active = net.ReadBool()
	if not active then craftProg = nil return end
	craftProg = {
		title = net.ReadString(),
		till = net.ReadFloat(),
		dur = net.ReadFloat(),
	}
end)

hook.Add("HUDPaint", "rp.craft.HUD", function()
	if not craftProg or not rp.cui then return end
	local left = math.max(0, craftProg.till - CurTime())
	local frac = 1 - (left / math.max(0.1, craftProg.dur))
	rp.cui.progress(craftProg.title, frac, string.format("%.1f с", left))
end)

net.Receive("rp.craft.Open", function()
	local ent = net.ReadEntity()
	local mats = net.ReadUInt(32)

	local J = rp.justui
	if not J then return end
	local s, col = J.s, J.col
	local W, H = s(920), s(650)

	local f = J.Frame("Верстак крафта", function()
		return "Ваши материалы: " .. LocalPlayer():GetNWInt("rp_craft_mats", mats) .. " мат."
	end, W, H)

	local activeCat = "Все"
	local catBar = f:Add("DPanel")
	catBar:SetPos(s(28), s(96))
	catBar:SetSize(W - s(56), s(40))
	catBar.Paint = function() end

	local body = f:Add("DPanel")
	body:SetPos(s(28), s(148))
	body:SetSize(W - s(56), H - s(176))
	body.Paint = function() end

	local function buildList()
		body:Clear()
		local scroll = body:Add("DScrollPanel")
		scroll:Dock(FILL)
		J.StyleScroll(scroll)

		local listW = body:GetWide() - s(14)
		local myMats = LocalPlayer():GetNWInt("rp_craft_mats", mats)

		for _, r in ipairs(C.Recipes) do
			if activeCat ~= "Все" and r.cat ~= activeCat then continue end
			local canCraft = myMats >= r.mats

			local row = scroll:Add("DPanel")
			row:Dock(TOP)
			row:DockMargin(0, 0, s(8), s(10))
			row:SetTall(s(82))
			row.Paint = function(_, w, h)
				RNDX.Draw(10, 0, 0, w, h, col.card)
				RNDX.DrawOutlined(10, 0, 0, w, h, canCraft and Color(255, 255, 255, 28) or Color(255, 255, 255, 14), 1)
				RNDX.Draw(8, s(12), s(9), s(64), s(64), Color(16, 16, 18, 220))
				RNDX.DrawOutlined(8, s(12), s(9), s(64), s(64), col.line, 1)

				J.Icon("gun", s(90), s(17), s(18), col.red)
				draw.SimpleText(r.name, "rpJust.18", s(116), s(26), col.white, 0, 1)

				J.Icon("clock", s(90), s(47), s(14), col.grey)
				draw.SimpleText(r.cat .. "  ·  " .. r.time .. " сек.", "rpJust.14", s(110), s(54), col.grey, 0, 1)

				local costCol = canCraft and col.green or col.red
				J.Icon("boxes", w - s(296), h * 0.5 - s(9), s(18), costCol)
				draw.SimpleText(r.mats .. " мат.", "rpJust.18", w - s(270), h * 0.5, costCol, 0, 1)
			end

			local icon = row:Add("SpawnIcon")
			icon:SetPos(s(12), s(9))
			icon:SetSize(s(64), s(64))
			icon:SetModel(r.model or "models/weapons/w_rif_ak47.mdl")
			icon:SetMouseInputEnabled(false)

			local btn = J.Button(row, "Скрафтить", "tools", function()
				return LocalPlayer():GetNWInt("rp_craft_mats", mats) >= r.mats
			end, function()
				net.Start("rp.craft.Start")
					net.WriteEntity(ent)
					net.WriteUInt(r.id, 8)
				net.SendToServer()
				J.Close()
			end, col.red, "rpJust.16")
			btn:SetSize(s(154), s(44))
			btn:SetPos(listW - s(166), s(19))
		end
	end

	local cx = 0
	for _, catName in ipairs(C.Categories) do
		surface.SetFont("rpJust.14")
		local bw = select(1, surface.GetTextSize(catName)) + s(32)
		local b = catBar:Add("DButton")
		b:SetPos(cx, 0)
		b:SetSize(bw, s(38))
		b:SetText("")
		b.Paint = function(self, w, h)
			local sel = (activeCat == catName)
			self._h = math.Approach(self._h or 0, (self:IsHovered() or sel) and 1 or 0, FrameTime() * 7)
			RNDX.Draw(8, 0, 0, w, h, sel and col.red or J.LerpCol(self._h, col.card, col.card2))
			RNDX.DrawOutlined(8, 0, 0, w, h, sel and Color(255, 255, 255, 50) or col.line, 1)
			draw.SimpleText(catName, "rpJust.14", w * 0.5, h * 0.5, sel and col.white or col.grey, 1, 1)
		end
		b.DoClick = function()
			surface.PlaySound("ui/buttonclickrelease.wav")
			activeCat = catName
			buildList()
		end
		cx = cx + bw + s(8)
	end

	buildList()
end)
