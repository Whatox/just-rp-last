-- "gamemodes\\darkrp\\gamemode\\modules\\rp_disease\\disease_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- rp.disease загружается в disease_sh.lua (после disease_cl.lua по алфавиту)
local curDisease = nil

net.Receive("rp.disease.Sync", function()
	local has = net.ReadBool()
	if has then
		curDisease = {
			id = net.ReadString(),
			stage = net.ReadUInt(4),
			expires = net.ReadFloat(),
		}
	else
		curDisease = nil
	end
end)

-- Subtle visual effect for severe stage / flu shake
hook.Add("RenderScreenspaceEffects", "rp.disease.FX", function()
	if not curDisease then return end
	local st = curDisease.stage or 1
	if st >= 2 then
		DrawColorModify({
			["$pp_colour_addr"] = 0,
			["$pp_colour_addg"] = st == 3 and 0.03 or 0.01,
			["$pp_colour_addb"] = 0,
			["$pp_colour_brightness"] = 0,
			["$pp_colour_contrast"] = 1,
			["$pp_colour_colour"] = st == 3 and 0.78 or 0.90,
		})
	end
end)

-- Compact GloriousHUD-matching disease bar right above the bottom-left HUD!
hook.Add("HUDPaint", "rp.disease.HUD", function()
	if not curDisease then return end
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return end
	local D = rp.disease
	if not D or not D.Diseases then return end
	local cfg = D.Diseases[curDisease.id]
	if not cfg then return end

	local G = GloriousUI
	local S = G and G.S or function(v) return v end
	local pad = S(5)
	local bnd = G and G._hudBounds
	local w = bnd and bnd.w or S(340)
	local h = S(40)
	local x = bnd and bnd.x or S(10)
	local y = bnd and (bnd.y - h - S(12)) or (ScrH() - S(268))

	local stageTxt = curDisease.stage == 1 and "Заражение" or (curDisease.stage == 2 and "Симптомы" or "Тяжёлая")
	local col = cfg.dangerCol or Color(235, 130, 45)

	if G and G.Box then
		G.Box(x, y, w, h)
		G.IconSlot(x + pad, y + pad, "medkit", col)
		G.Shape(x + S(40), y + pad, w - S(45), S(30))
		draw.SimpleText(cfg.name .. " · " .. stageTxt, G.fontSmall or "DermaDefaultBold", x + S(48), y + S(20), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("К врачу", G.fontSmall or "DermaDefault", x + w - S(12), y + S(20), Color(255, 255, 255, 150), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	else
		draw.RoundedBox(0, x, y, w, h, Color(40, 40, 40, 175))
		draw.SimpleText(cfg.name .. " (" .. stageTxt .. ") — обратитесь к врачу", "DermaDefaultBold", x + 10, y + h / 2, col, 0, 1)
	end
end)

-- Doctor Prescription Menu (opened by weapon_med_diag RMB/R)
local diagFrame
net.Receive("rp.disease.DiagOpen", function()
	local target = net.ReadEntity()
	local has = net.ReadBool()
	local disId = has and net.ReadString() or ""
	local stage = has and net.ReadUInt(4) or 0
	if not IsValid(target) then return end
	if IsValid(diagFrame) then diagFrame:Remove() end

	local D = rp.disease
	local cfg = (has and D and D.Diseases) and D.Diseases[disId] or nil
	local fr = vgui.Create("DFrame")
	diagFrame = fr
	fr:SetSize(460, has and 360 or 200)
	fr:Center()
	fr:SetTitle("")
	fr:ShowCloseButton(false)
	fr:MakePopup()
	fr.Paint = function(self, w, h)
		draw.RoundedBox(10, 0, 0, w, h, Color(18, 19, 23, 248))
		surface.SetDrawColor(255, 255, 255, 22)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText("ДИАГНОСТИКА И РЕЦЕПТ", "MKfont.20", 20, 18, color_white, 0, 0)
		draw.SimpleText("Пациент: " .. target:Nick(), "MKfont.16", 20, 46, Color(200, 205, 215), 0, 0)
		if not has then
			draw.SimpleText("Пациент полностью здоров!", "MKfont.18", w / 2, 120, Color(110, 220, 130), 1, 1)
		elseif cfg then
			draw.RoundedBox(8, 20, 76, w - 40, 86, Color(28, 30, 36, 230))
			draw.SimpleText("Диагноз: " .. cfg.name .. " (стадия " .. stage .. "/3)", "MKfont.18", 34, 90, cfg.dangerCol or color_white, 0, 0)
			draw.SimpleText("Препарат: " .. (cfg.cureName or "Таблетки"), "MKfont.15", 34, 116, Color(220, 225, 235), 0, 0)
			draw.SimpleText("Стоимость рецепта: " .. rp.FormatMoney(cfg.healCost or 3000) .. " (врачу 80%)", "MKfont.14", 34, 138, Color(150, 225, 160), 0, 0)
		end
	end

	local close = vgui.Create("DButton", fr)
	close:SetSize(32, 32)
	close:SetPos(fr:GetWide() - 42, 12)
	close:SetText("")
	close.Paint = function(s, w, h)
		draw.RoundedBox(6, 0, 0, w, h, s:IsHovered() and Color(194, 56, 56) or Color(35, 37, 44))
		draw.SimpleText("✕", "MKfont.16", w / 2, h / 2, color_white, 1, 1)
	end
	close.DoClick = function() fr:Remove() end

	if has and cfg then
		local meds = {
			{ id = "pills",       name = "Таблетки / Противовирусные (Простуда, Грипп)" },
			{ id = "antidote",    name = "Антидот / Промывание (Отравление)" },
			{ id = "antibiotics", name = "Антибиотики (Инфекция)" },
			{ id = "vaccine",     name = "Спецпрепарат (Чума)" },
		}
		local y = 176
		for _, m in ipairs(meds) do
			local rec = (m.id == cfg.cureItem)
			local btn = vgui.Create("DButton", fr)
			btn:SetPos(20, y)
			btn:SetSize(fr:GetWide() - 40, 38)
			btn:SetText("")
			btn.Paint = function(s, w, h)
				local bg = rec and (s:IsHovered() and Color(46, 165, 92) or Color(34, 135, 74)) or (s:IsHovered() and Color(50, 54, 66) or Color(30, 32, 39))
				draw.RoundedBox(6, 0, 0, w, h, bg)
				draw.SimpleText(m.name .. (rec and "  ✓" or ""), "MKfont.15", 14, h / 2, color_white, 0, 1)
			end
			btn.DoClick = function()
				surface.PlaySound("ui/buttonclickrelease.wav")
				net.Start("rp.disease.Prescribe")
					net.WriteEntity(target)
					net.WriteString(m.id)
				net.SendToServer()
				fr:Remove()
			end
			y = y + 44
		end
	end
end)
