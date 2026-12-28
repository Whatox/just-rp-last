


local flashnotes = {}

surface.CreateFont("Tetil", {font = "Benzin-Bold", extended = true, antialias = true, size = 22, weight = 500})

local PANEL = {}
function PANEL:Init()
	self.Title = ui.Create('DLabel', function(s, p)
		s:SetColor(ui.col.White)
		s:SetFont('Tetil')
	end, self)
end

function PANEL:SetInfo(title, text)
	local w, h = 275, 26
	local newW = 0

	text = string.Wrap('ui.20', text, w - 10)

	surface.SetFont('ui.22')
	local tW = surface.GetTextSize(title)
	newW = tW + 10

	surface.SetFont('ui.20')
	for k, v in ipairs(text) do
		if (v ~= '') then
			local tW = surface.GetTextSize(v)
			if (tW > newW) then
				newW = tW
			end

			ui.Create('DLabel', function(s, p)
				s:SetText(v)
				s:SetPos(5, 26 + ((k - 1) * s:GetTall()))
				s:SetColor(ui.col.White)
				s:SetFont('ui.18')
				s:SizeToContents()
				h = h + s:GetTall()
			end, self)
		end
	end

	self:SetSize(newW + 10, h + 2)
	self:SetAlpha(0)
	self:FadeIn(0.2)
	self:SetPos(ScrW() * .5 - self:GetWide() * .5, ScrH() * .1)

	self.End = CurTime() + 3.4

	self.Title:SetText(title)

	hook('Think', self, function()
		if (self.animation) then
			self.animation:Run()
		end
	end)

	timer.Simple(3, function()
		if IsValid(self) then
			self:FadeOut(0.2, function()
				flashnotes[self.ID] = nil
				self:Remove()
			end)
		end
	end)
end

function PANEL:PerformLayout()
	self.Title:SizeToContents()
	self.Title:SetPos((self:GetWide() * 0.5) - (self.Title:GetWide() * 0.5), 2)
end


local color_background = Color(15,17,18,240)
local color_outline = ui.col.Outline

local bar_color = ui.col.SUP:Copy()
bar_color.a = 255

function PANEL:Paint(w, h)
	if (hook.Call('HUDShouldDraw', GAMEMODE, 'FashNotes') == false) then return end
draw.RoundedBoxEx(5, 0, 26, w, h-26, color_background, false, false, true, true)
surface.SetMaterial(Material("vgui/gradient_up"))
surface.SetDrawColor(color_background)
surface.DrawTexturedRect(0, 0, w, 26)
//draw.RoundedBoxEx(5, 0, 0, w, 26, color_background, true, true, false, false)

draw.RoundedBoxEx(5, 0, 26-2, w * ((self.End - CurTime())/3.4), 2, bar_color, true, true, false, false)
end

function PANEL:FadeIn(speed, cback)
	self.animation = Derma_Anim('Fade Panel', self, function(panel, animation, delta, data)
		panel:SetAlpha(delta * 255)
		if (animation.Finished) then
			self.animation = nil
			if cback then cback() end
		end
	end)

	if (self.animation) then
		self.animation:Start(speed)
	end
end

function PANEL:FadeOut(speed, cback)
	self.animation = Derma_Anim('Fade Panel', self, function(panel, animation, delta, data)
		panel:SetAlpha(255 - (delta * 255))
		if (animation.Finished) then
			self.animation = nil
			if cback then cback() end
		end
	end)

	if (self.animation) then
		self.animation:Start(speed)
	end
end
vgui.Register('rp_flashnotification', PANEL, 'Panel')


function rp.FlashNotify(title, text)
	local note = ui.Create('rp_flashnotification')
	note:SetInfo(title, text)
	note.ID = 1

	for k, v in ipairs(flashnotes) do
		v.ID = v.ID + 1
		local x, y = v:GetPos()
		v:SetPos(x, y + note:GetTall() + 4, 0.2)
	end

	table.insert(flashnotes, 1, note)
end

net('rp.FlashString', function()
	if (not IsValid(LocalPlayer())) then return end
	rp.FlashNotify(net.ReadString(), rp.ReadMsg())
end)

net('rp.FlashTerm', function()
	if (not IsValid(LocalPlayer())) then return end
	rp.FlashNotify(net.ReadString(), net.ReadTerm())
end)

concommand.Add('flashnote_test', function()
	rp.FlashNotify('Test1', 'this is a test!!')
	rp.FlashNotify('Test1', 'this is a test!!')
	rp.FlashNotify('Test1', 'this is a test!!')
	rp.FlashNotify('Test1', 'this is a test!!')

	timer.Simple(1, function()
		rp.FlashNotify('Test2', 'this is a test!! this is a test!! this is a test!! this is a test!!')
	end)
	timer.Simple(1.5, function()
		rp.FlashNotify('Test3', 'this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!!')
	end)
	timer.Simple(2, function()
		rp.FlashNotify('Test4', 'this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!!')
	end)
	timer.Simple(2.5, function()
		rp.FlashNotify('Test5', 'this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!! this is a test!!')
	end)
end)

concommand.Add('flashnote_test102', function()

	timer.Simple(1, function()
		rp.FlashNotify('Новости', 'Андрей в розыске!\nПричина: Побег из тюрьмы')
	end)
end)



