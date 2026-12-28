-- "gamemodes\\darkrp\\gamemode\\modules\\rp_jailnpc\\jailnpc_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local RNDX = include("autorun/client/rndx.lua")
local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end

local accent = Color(55, 130, 235)
local red = Color(171, 43, 42)
local amber = Color(235, 150, 30)
local base = Color(18, 19, 22, 225)
local dark = Color(24, 25, 30)
local dim = Color(255, 255, 255, 135)

local presets = {"Неподчинение", "Нелегальное оружие", "Нападение", "Угон авто", "Ограбление", "Наркотики"}
local durations = {
	{ label = "КПЗ · 3 мин", mins = 3 },
	{ label = "5 мин", mins = 5 },
	{ label = "10 мин", mins = 10 },
	{ label = "15 мин", mins = 15 },
	{ label = "20 мин", mins = 20 },
	{ label = "30 мин", mins = 30 },
}

local fr
net.Receive("rp.jailnpc.Open", function()
	local npc = net.ReadEntity()
	local len = net.ReadUInt(32)
	local list = util.JSONToTable(util.Decompress(net.ReadData(len)) or "[]") or {}

	if IsValid(fr) then fr:Remove() end
	local W, H = s(640), s(560)
	local selEnt = list[1] and list[1].entIndex or nil
	local selMins = 5

	fr = vgui.Create("EditablePanel")
	fr:SetSize(W, H)
	fr:Center()
	fr:MakePopup()
	fr:SetAlpha(0)
	fr:AlphaTo(255, 0.2)
	fr.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then self:Remove() gui.HideGameUI() end
	end
	fr.Paint = function(_, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		RNDX.Draw(12, 0, 0, w, h, Color(14, 15, 18, 238))
		RNDX.DrawOutlined(12, 0, 0, w, h, Color(255, 255, 255, 36), 1)

		RNDX.Draw(8, s(24), s(22), s(44), s(44), accent)
		if FlatIcons then FlatIcons.Draw("handcuffs", s(34), s(32), s(24), color_white) end
		draw.SimpleText("Оформление задержанного", "MKfont.24", s(82), s(34), color_white, 0, 1)
		draw.SimpleText("Надзиратель КПЗ • Выберите нарушителя, статью и срок", "MKfont.14", s(82), s(56), dim, 0, 1)
		RNDX.Draw(0, s(24), s(82), w - s(48), 1, Color(255, 255, 255, 16))
	end

	local close = fr:Add("DButton")
	close:SetText("")
	close:SetSize(s(40), s(40))
	close:SetPos(W - s(24) - s(40), s(24))
	close.Paint = function(self, w, h)
		self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
		RNDX.Draw(8, 0, 0, w, h, base)
		RNDX.Draw(8, 0, 0, w, h, ColorAlpha(red, 255 * self.lh))
		if FlatIcons then FlatIcons.Draw("crosscircle", s(10), s(10), s(20), color_white) end
	end
	close.DoClick = function() fr:Remove() end

	-- Список задержанных рядом
	local y = s(98)
	local pLabel = fr:Add("DLabel")
	pLabel:SetPos(s(24), y)
	pLabel:SetFont("MKfont.16")
	pLabel:SetTextColor(color_white)
	pLabel:SetText("Задержанные рядом в наручниках:")
	pLabel:SizeToContents()

	local pScroll = fr:Add("DScrollPanel")
	pScroll:SetPos(s(24), y + s(26))
	pScroll:SetSize(W - s(48), s(104))
	local vb = pScroll:GetVBar()
	vb:SetWide(s(4))
	vb:SetHideButtons(true)
	vb.Paint = function(_, w, h) RNDX.Draw(2, 0, 0, w, h, Color(255, 255, 255, 10)) end
	vb.btnGrip.Paint = function(g, w, h)
		local down = g.Depressed or g.Dragging or (g:IsHovered() and input.IsMouseDown(MOUSE_LEFT))
		RNDX.Draw(2, 0, 0, w, h, down and red or Color(80, 82, 88))
	end

	if #list == 0 then
		local emp = pScroll:Add("DPanel")
		emp:Dock(TOP)
		emp:SetTall(s(90))
		emp.Paint = function(_, w, h)
			RNDX.Draw(8, 0, 0, w, h, base)
			draw.SimpleText("Рядом с Надзирателем нет задержанных в наручниках", "MKfont.14", w / 2, h / 2, dim, 1, 1)
		end
	else
		for _, item in ipairs(list) do
			local row = pScroll:Add("DButton")
			row:Dock(TOP)
			row:DockMargin(0, 0, s(6), s(6))
			row:SetTall(s(44))
			row:SetText("")
			row.Paint = function(self, w, h)
				local sel = selEnt == item.entIndex
				RNDX.Draw(8, 0, 0, w, h, sel and ColorAlpha(accent, 45) or base)
				RNDX.DrawOutlined(8, 0, 0, w, h, sel and accent or Color(255, 255, 255, 20), 1)
				draw.SimpleText(item.nick .. "  •  " .. item.job, "MKfont.14", s(14), h / 2, color_white, 0, 1)
				if item.wanted then
					draw.SimpleText("В РОЗЫСКЕ", "MKfont.12", w - s(14), h / 2, red, 2, 1)
				end
			end
			row.DoClick = function() selEnt = item.entIndex end
		end
	end

	-- Причина нарушения
	y = y + s(142)
	local rLabel = fr:Add("DLabel")
	rLabel:SetPos(s(24), y)
	rLabel:SetFont("MKfont.16")
	rLabel:SetTextColor(color_white)
	rLabel:SetText("Причина / статья нарушения:")
	rLabel:SizeToContents()

	local entry = fr:Add("DTextEntry")
	entry:SetPos(s(24), y + s(26))
	entry:SetSize(W - s(48), s(42))
	entry:SetFont("MKfont.16")
	entry:SetTextColor(color_white)
	entry:SetCursorColor(color_white)
	entry:SetTextInset(s(12), 0)
	entry.Paint = function(self, w, h)
		RNDX.Draw(8, 0, 0, w, h, dark)
		RNDX.DrawOutlined(8, 0, 0, w, h, self:HasFocus() and accent or Color(255, 255, 255, 24), 1)
		if self:GetValue() == "" then
			draw.SimpleText("Введите причину или выберите ниже...", "MKfont.14", s(12), h / 2, dim, 0, 1)
		end
		self:DrawTextEntryText(color_white, accent, color_white)
	end

	local pw = (W - s(48) - s(8) * 2) / 3
	for i, pr in ipairs(presets) do
		local colI = (i - 1) % 3
		local rowI = math.floor((i - 1) / 3)
		local b = fr:Add("DButton")
		b:SetText("")
		b:SetPos(s(24) + colI * (pw + s(8)), y + s(76) + rowI * s(36))
		b:SetSize(pw, s(30))
		b.Paint = function(self, w, h)
			self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
			RNDX.Draw(6, 0, 0, w, h, base)
			RNDX.Draw(6, 0, 0, w, h, ColorAlpha(accent, 90 * self.lh))
			RNDX.DrawOutlined(6, 0, 0, w, h, Color(255, 255, 255, 20), 1)
			draw.SimpleText(pr, "MKfont.12", w / 2, h / 2, color_white, 1, 1)
		end
		b.DoClick = function() entry:SetValue(pr) end
	end

	-- Срок заключения
	y = y + s(160)
	local tLabel = fr:Add("DLabel")
	tLabel:SetPos(s(24), y)
	tLabel:SetFont("MKfont.16")
	tLabel:SetTextColor(color_white)
	tLabel:SetText("Срок заключения (КПЗ 3 мин или от 5 до 30 мин):")
	tLabel:SizeToContents()

	local customW = s(108)
	local minsEntry = fr:Add("DTextEntry")
	minsEntry:SetPos(W - s(24) - customW, y + s(26))
	minsEntry:SetSize(customW, s(40))
	minsEntry:SetFont("MKfont.16")
	minsEntry:SetNumeric(true)
	minsEntry:SetValue(tostring(selMins))
	minsEntry:SetTextColor(color_white)
	minsEntry:SetCursorColor(color_white)
	minsEntry:SetTextInset(s(10), 0)
	minsEntry.Paint = function(self, w, h)
		RNDX.Draw(8, 0, 0, w, h, dark)
		RNDX.DrawOutlined(8, 0, 0, w, h, self:HasFocus() and accent or Color(255, 255, 255, 24), 1)
		self:DrawTextEntryText(color_white, accent, color_white)
		draw.SimpleText("мин", "MKfont.12", w - s(10), h / 2, dim, 2, 1)
	end
	minsEntry.OnChange = function(self)
		local v = math.floor(tonumber(self:GetValue()) or 0)
		if v >= 3 and v <= 30 then selMins = v end
	end

	local availW = W - s(48) - customW - s(10)
	local dw = (availW - s(6) * (#durations - 1)) / #durations
	for i, d in ipairs(durations) do
		local b = fr:Add("DButton")
		b:SetText("")
		b:SetPos(s(24) + (i - 1) * (dw + s(6)), y + s(26))
		b:SetSize(dw, s(40))
		b.Paint = function(self, w, h)
			local sel = selMins == d.mins
			local col = d.mins == 3 and amber or accent
			RNDX.Draw(8, 0, 0, w, h, sel and ColorAlpha(col, 190) or base)
			RNDX.DrawOutlined(8, 0, 0, w, h, sel and col or Color(255, 255, 255, 22), 1)
			draw.SimpleText(d.label, "MKfont.12", w / 2, h / 2, color_white, 1, 1)
		end
		b.DoClick = function()
			selMins = d.mins
			minsEntry:SetValue(tostring(d.mins))
		end
	end

	local submit = fr:Add("DButton")
	submit:SetText("")
	submit:SetPos(s(24), H - s(24) - s(50))
	submit:SetSize(W - s(48), s(50))
	submit.Paint = function(self, w, h)
		local ok = selEnt ~= nil and string.Trim(entry:GetValue() or "") ~= ""
		self.lh = Lerp(FrameTime() * 12, self.lh or 0, (self:IsHovered() and ok) and 1 or 0)
		RNDX.Draw(10, 0, 0, w, h, ok and ColorAlpha(red, 190 + 65 * self.lh) or Color(40, 42, 46, 180))
		RNDX.DrawOutlined(10, 0, 0, w, h, Color(255, 255, 255, 30), 1)
		draw.SimpleText("Оформить и посадить (" .. selMins .. " мин)", "MKfont.18", w / 2, h / 2, ok and color_white or dim, 1, 1)
	end
	submit.DoClick = function()
		if not selEnt or string.Trim(entry:GetValue() or "") == "" then return end
		surface.PlaySound("ui/buttonclickrelease.wav")
		net.Start("rp.jailnpc.Arrest")
			net.WriteEntity(npc)
			net.WriteEntity(Entity(selEnt))
			local sendMins = math.Clamp(math.floor(tonumber(minsEntry:GetValue()) or selMins), 3, 30)
			net.WriteUInt(sendMins, 8)
			net.WriteString(entry:GetValue())
		net.SendToServer()
		fr:Remove()
	end
end)
