-- "addons\\system_printer\\lua\\entities\\derma_printer\\cl_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher

include("shared.lua")
include("autorun/client/cl_settings.lua")
local config = DermaConfig

function ENT:Initialize()
--sound--
	self.sound = CreateSound(self, Sound("ambient/levels/labs/equipment_printer_loop1.wav"))
    self.sound:SetSoundLevel(52)
	self.sound:PlayEx(1, 100)
--Initail temperature display color--	
	self.TempColor = Color(45,45,45)
--initailizing spin vars--
	self.spin = 0
	self.spin2 = 0
end

local function LerpColor( fr, cstart, cend )
    return Color( Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a, cend.a) )
end
local function ss( w )
    return w * ( ScrW() / 1920 )
end
local addl, marginBoth = ss(5), ss(37)

local vec1 = Vector(0.1,0.1,0.1)
local vec2 = Vector(0.18,0.18,0.18)
local colgre = Color(27,194,0)
local col1 = Color(237,221,93)
local col2 = Color(194,0,0)
local col3 = Color(0,133,255)
local col4 = Color(255,255,255)
local col5 = Color(150,150,150)
local col6 = Color(0, 115, 0, 255)
local col7 = Color(0,0,0)
local col8 = Color(0,221,0)
local col9 = Color(155, 155, 155, 100)
local mat1 = Material( "printer/dollar.png", "noclamp smooth" )
local mat2 = Material( "printer/snowflake.png", "noclamp smooth" )
local mat3 = Material( "phoenixprinters/printeron.png", "noclamp smooth" )
local mat4 = Material( "phoenixprinters/printeroff.png", "noclamp smooth" )
--animation and sound zone--
function ENT:Think()
	--owner check--
    local owner = self:Getowning_ent()
    self.owner = (IsValid(owner) and owner:Nick()) or "unknown"
	
	if self:Gettoggle() == true then
		if self:GetCharge() > 0 then
			self.sound:PlayEx(1, 100)
		end
	else
		if self.sound then
			self.sound:Stop()
		end
	end
--Refreshing parent and location for models preventing issues i encountered with models not staying in place--
	self.Angle = self:GetAngles()
	self.Pos = self:GetPos()
	
		--size matrix--
	local mat = Matrix()
	mat:Scale(vec1)
	
	local matC = Matrix()
	matC:Scale(vec2)
	
	if IsValid(self.S_Model) then
		self.S_Model:SetParent( self )
		self.S_Model:SetPos(self.Pos + self.Angle:Forward()*-0.5 + self.Angle:Right()*8 + self.Angle:Up() *7.6 )
		self.S_Model:SetAngles( self.Angle )
	else
		self.S_Model = ClientsideModel("models/phoenixprinters/DermaPrinterScreen.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.S_Model:SetPos(self.Pos + self.Angle:Forward()*-0.5 + self.Angle:Right()*8 + self.Angle:Up() *7.6 )
		self.S_Model:SetAngles( self.Angle )
		self.S_Model:SetParent( self )
		
	end
	
	if IsValid(self.Sh1_Model) then
		self.Sh1_Model:SetParent( self )
		self.Sh1_Model:SetPos(self.Pos + self.Angle:Forward()*-9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
		self.Sh1_Model:SetAngles( self.Angle )
	else
		self.Sh1_Model = ClientsideModel("models/phoenixprinters/dermaprintershroud.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.Sh1_Model:SetPos(self.Pos + self.Angle:Forward()*-9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
		self.Sh1_Model:SetAngles( self.Angle )
		self.Sh1_Model:EnableMatrix( "RenderMultiply", matC )
		self.Sh1_Model:SetParent( self )
		self.Sh1_Model:SetMaterial("hunter/myplastic")

		
	end
	
	if IsValid(self.Sh2_Model) then
		self.Sh2_Model:SetParent( self )
		self.Sh2_Model:SetPos(self.Pos + self.Angle:Forward()*9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
		self.Sh2_Model:SetAngles( self.Angle )
	else
		self.Sh2_Model = ClientsideModel("models/phoenixprinters/dermaprintershroud.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.Sh2_Model:SetPos(self.Pos + self.Angle:Forward()*9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
		self.Sh2_Model:SetAngles( self.Angle )
		self.Sh2_Model:EnableMatrix( "RenderMultiply", matC )
		self.Sh2_Model:SetParent( self )
		self.Sh2_Model:SetMaterial("hunter/myplastic")
		
	end
	
	if !IsValid(self.C_Model) then 
		self.C_Model = ClientsideModel("models/XQM/cylinderx2large.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.C_Model:SetPos(self.Pos + self.Angle:Forward()*11.5 + self.Angle:Right()*-5 + self.Angle:Up() *-4 )
		self.C_Model:SetAngles( self.Angle )
		self.C_Model:EnableMatrix( "RenderMultiply", mat )
		self.C_Model:SetParent( self )
		self.C_Model:SetMaterial("phoenix_storms/officewindow_1-1.vmt")
		
	end
	
	if !IsValid(self.C2_Model) then 
		self.C2_Model = ClientsideModel("models/XQM/cylinderx2large.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.C2_Model:SetPos(self.Pos + self.Angle:Forward()*11.5 + self.Angle:Right()*-5 + self.Angle:Up() *2 )
		self.C2_Model:SetAngles( self.Angle )
		self.C2_Model:EnableMatrix( "RenderMultiply", mat )
		self.C2_Model:SetParent( self )
		self.C2_Model:SetMaterial("phoenix_storms/officewindow_1-1.vmt")
		 
	end
	
	if !IsValid(self.B1_Model) then 
		self.B1_Model = ClientsideModel("models/phoenixprinters/dermaprinterblade.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.B1_Model:SetPos(self.Pos + self.Angle:Forward()*9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
		self.B1_Model:SetAngles( self.Angle )
		self.B1_Model:EnableMatrix( "RenderMultiply", matC )
		self.B1_Model:SetParent( self )
		self.B1_Model:SetMaterial("hunter/myplastic")
		
	end
	
	if !IsValid(self.B2_Model) then 
		self.B2_Model = ClientsideModel("models/phoenixprinters/dermaprinterblade.mdl", RENDER_GROUP_VIEW_MODEL_OPAQUE)
		self.B2_Model:SetPos(self.Pos + self.Angle:Forward()*-9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
		self.B2_Model:SetAngles( self.Angle )
		self.B2_Model:EnableMatrix( "RenderMultiply", matC )
		self.B2_Model:SetParent( self )
		self.B2_Model:SetMaterial("hunter/myplastic")
		
	end

	--spin on off check and render distance--
	if(LocalPlayer():GetPos():Distance(self:GetPos()) < 500) then
		if self:Gettoggle() == true then
			self.spin = self.spin+1
			self.spin2 = self.spin2+10
		end
		self.S_Model:SetModel("models/phoenixprinters/DermaPrinterScreen.mdl")
		self.C_Model:SetModel("models/XQM/cylinderx2large.mdl")
		self.C2_Model:SetModel("models/XQM/cylinderx2large.mdl")
		self.Sh1_Model:SetModel("models/phoenixprinters/dermaprintershroud.mdl")
		self.Sh2_Model:SetModel("models/phoenixprinters/dermaprintershroud.mdl")
		self.B1_Model:SetModel("models/phoenixprinters/dermaprinterblade.mdl")
		self.B2_Model:SetModel("models/phoenixprinters/dermaprinterblade.mdl")
	else
		self.S_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self.C_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self.C2_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self.Sh1_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self.Sh2_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self.B1_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
		self.B2_Model:SetModel("models/hunter/blocks/cube025x025x025.mdl")
	end
	
	--creating seperate angles for the Rollers(C-C2) to spin--
	local AngleC = self:GetAngles()
	AngleC:RotateAroundAxis(AngleC:Forward(), self.spin*-1)
	AngleC:RotateAroundAxis(AngleC:Right(), 0)
	AngleC:RotateAroundAxis(AngleC:Up(), 0)
	self.C_Model:SetParent( self )
	self.C_Model:SetPos(self.Pos + self.Angle:Forward()*11.5 + self.Angle:Right()*-5 + self.Angle:Up() *-4 )
	self.C_Model:SetAngles( AngleC )
	
	local AngleC2 = self:GetAngles()
	AngleC2:RotateAroundAxis(AngleC2:Forward(), self.spin)
	AngleC2:RotateAroundAxis(AngleC2:Right(), 0)
	AngleC2:RotateAroundAxis(AngleC2:Up(), 0)
	self.C2_Model:SetParent( self )
	self.C2_Model:SetPos(self.Pos + self.Angle:Forward()*11.5 + self.Angle:Right()*-5 + self.Angle:Up() *2 )
	self.C2_Model:SetAngles( AngleC2 )
	
	--creating seperate angle for the fan(B1-B2) to spin--
	local AngleB = self:GetAngles()
	AngleB:RotateAroundAxis(AngleB:Forward(), 0)
	AngleB:RotateAroundAxis(AngleB:Right(), self.spin2)
	AngleB:RotateAroundAxis(AngleB:Up(), 0)
	self.B1_Model:SetParent( self )
	self.B1_Model:SetPos(self.Pos + self.Angle:Forward()*9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
	self.B1_Model:SetAngles( AngleB )
	self.B2_Model:SetParent( self )
	self.B2_Model:SetPos(self.Pos + self.Angle:Forward()*-9 + self.Angle:Right()*13 + self.Angle:Up() *0.5 )
	self.B2_Model:SetAngles( AngleB )
end

function ENT:OnRemove()

	--stopping sound on remove and deleting external models--
	if self.sound then
		self.sound:Stop()
	end
	self.C_Model:Remove()
	self.C2_Model:Remove()
	self.S_Model:Remove()
	self.Sh1_Model:Remove()
	self.Sh2_Model:Remove()
	self.B1_Model:Remove()
	self.B2_Model:Remove()
end

function ENT:Draw()

	--color vars tanslated into local vars--
	local MR = self:GetMainColorR()
	local MG = self:GetMainColorG()
	local MB = self:GetMainColorB()
	
	local BR = self:GetBgColorR()
	local BG = self:GetBgColorG()
	local BB = self:GetBgColorB()
	
	--temperature color change--

	if self:GetPTemp() > config.GreenGauge then 
		self.TempColor = colgre
	end

	if self:GetPTemp() > config.YellowGauge then 
		self.TempColor = col1
	end
	
	if self:GetPTemp() > config.RedGauge then 
		self.TempColor = col2
	end
	
	if self:GetPTemp() < config.WhiteGauge then 
		self.TempColor = col3
	end
	--charge value--
	local Charge = self:GetCharge()
	
	
	
	self.Angle = self:GetAngles()
	self.Pos = self:GetPos()
	
	--Cam3D2D Panal top and display--
	self.Angle:RotateAroundAxis(self.Angle:Up(), 180)
	if(EyePos():Distance(self.S_Model:GetPos())<1000)then self.Entity:DrawModel()
	cam.Start3D2D(self.Pos + self.Angle:Up() *8.25 , self.Angle , 0.108)
	
	draw.RoundedBox(0,-125,-90,250,170,Color(BR,BG,BB)) 
	draw.RoundedBox(0,-97,17,200,50,Color(MR,MG,MB))
	draw.RoundedBox(5,-87,22,180,40,col7)
	draw.DrawText( self.owner:sub(1,14), "MKfont.24", 3, 30, col4,1)
	draw.RoundedBox(0,-97,-30,97,40,Color(MR,MG,MB))
	draw.RoundedBox(0,6,-30,97,40,Color(MR,MG,MB))
	draw.RoundedBox(0,-97,-77,200,40,Color(MR,MG,MB))
	draw.RoundedBox(0,-87,-72,Charge,30,col8)
	surface.SetDrawColor( 255, 255, 255, 255 ) 
	surface.SetMaterial( mat1 )
	surface.DrawTexturedRect( -95, -30, 40, 40 ) 
	surface.SetDrawColor( 255, 255, 255, 255 ) 
	surface.SetMaterial( mat2 )
	surface.DrawTexturedRect( 10, -30, 40, 40 ) 
	draw.RoundedBox(5,-53,-28,50,35,col5)
	draw.RoundedBox(5,50,-28,50,35,col5)
	draw.DrawText( math.floor(self:GetPTemp()).."°C", "MKfont.24", 75, -23, self.TempColor,1)
	draw.DrawText("Ур"..self:GetUpgradelvl(), "MKfont.24", -28, -23, col4,1)
	cam.End3D2D() 

	--display money value--
	local money = self:GetMoney()
	
	--Cam3D2D Panal Front--
	self.Angle:RotateAroundAxis(self.Angle:Forward(), 90)
	cam.Start3D2D(self.Pos + self.Angle:Up() *18.50 , self.Angle , 0.1)
	draw.DrawText( money .. '₽', "MKfont.24", 77, -48, col4,1)
	cam.End3D2D() 
	end  
end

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
		draw.SimpleText(fb, "MKfont.20", x + sz / 2, y + sz / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local accent = Color(235, 150, 30)
local base = Color(16, 16, 16, 204)
local dark = Color(24, 22, 23)
local dim = Color(255, 255, 255, 128)
local green = Color(134, 205, 72)
local blue = Color(80, 175, 255)
local red = Color(235, 95, 85)

local function getCoolingPrice(p)
	local lvl = p:GetCoolinglvl()
	if lvl >= 4 then return nil end
	if lvl == 3 then return p:GetCooling3price() end
	if lvl == 2 then return p:GetCooling2price() end
	return p:GetCooling1price()
end

local function getUpgradePrice(p)
	local lvl = p:GetUpgradelvl()
	if lvl >= 4 then return nil end
	if lvl == 3 then return p:Getlvl4price() end
	if lvl == 2 then return p:Getlvl3price() end
	return p:Getlvl2price()
end

local function actionRow(parent, x, y, w, h, ic, icCol, title, subFn, valFn, valColFn, onClick)
	local b = parent:Add("DButton")
	b:SetText("")
	b:SetPos(x, y)
	b:SetSize(w, h)
	b.Paint = function(self, pw, ph)
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		drawbox(10, 0, 0, pw, ph, base)
		drawbox(10, 0, 0, pw, ph, ColorAlpha(icCol, 28 * self.lerp))
		drawoutline(10, 0, 0, pw, ph, Color(255, 255, 255, 20 + 45 * self.lerp), 1)

		local boxSz = s(42)
		local bx, by = s(14), math.Round((ph - boxSz) / 2)
		drawbox(8, bx, by, boxSz, boxSz, ColorAlpha(icCol, 38 + 45 * self.lerp))
		icon(ic, bx + (boxSz - s(22)) / 2, by + (boxSz - s(22)) / 2, s(22), icCol, "")

		local tx = bx + boxSz + s(14)
		draw.SimpleText(title, "MKfont.18", tx, math.Round(ph / 2 - s(10)), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local subTxt = isfunction(subFn) and subFn() or subFn
		draw.SimpleText(subTxt, "MKfont.12", tx, math.Round(ph / 2 + s(11)), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		local valTxt = isfunction(valFn) and valFn() or valFn
		local vCol = isfunction(valColFn) and valColFn() or (valColFn or color_white)
		draw.SimpleText(valTxt, "MKfont.18", pw - s(16), math.Round(ph / 2), vCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function()
		surface.PlaySound("ui/buttonclickrelease.wav")
		onClick()
	end
	return b
end

local fr
local function openPrinter(_, newprinter)
	if IsValid(fr) then
		fr:Remove()
	end

	local printer = newprinter and newprinter or net.ReadEntity()
	if not IsValid(printer) then return end

	local W, H = s(980), s(620)
	local LW = s(440)
	local rx = s(28) + LW + s(24)
	local RW = W - rx - s(28)

	local chargeShown = printer:GetCharge() or 0

	fr = vgui.Create("EditablePanel")
	fr:SetSize(W, H)
	fr:Center()
	fr:MakePopup()
	fr:SetAlpha(0)
	fr:AlphaTo(255, 0.2)

	fr.OnKeyCodePressed = function(self, key)
		if key == KEY_ESCAPE then
			self:Remove()
			gui.HideGameUI()
		end
	end

	fr.Think = function(self)
		if not IsValid(printer) or printer:GetDestroyed() or printer:GetActivator() ~= LocalPlayer() then
			self:Remove()
			return
		end
		chargeShown = Lerp(FrameTime() * 10, chargeShown, math.Clamp(printer:GetCharge() or 0, 0, 180))
	end

	fr.Paint = function(self, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		drawbox(12, 0, 0, w, h, Color(16, 16, 16, 235))
		drawoutline(12, 0, 0, w, h, Color(255, 255, 255, 50), 1)

		-- Шапка
		drawbox(8, s(28), s(24), s(44), s(44), accent)
		icon("money", s(38), s(34), s(24), color_white, "₽")
		draw.SimpleText("Денежный принтер", "MKfont.26", s(86), s(36), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Управление, улучшения и настройка внешнего вида", "MKfont.14", s(86), s(58), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		drawbox(0, s(28), s(88), w - s(56), 1, Color(217, 217, 217, 12))

		-- Заголовок правой колонки
		icon("palette", rx, s(108), s(22), accent, "")
		draw.SimpleText("Цвет принтера", "MKfont.18", rx + s(30), s(119), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("Выберите оттенок и примените к нужному элементу", "MKfont.14", rx, s(144), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	-- Кнопка закрытия
	local close = fr:Add("DButton")
	close:SetText("")
	close:SetSize(s(44), s(44))
	close:SetPos(W - s(28) - s(44), s(24))
	close.Paint = function(self, w, h)
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		drawbox(8, 0, 0, w, h, base)
		drawbox(8, 0, 0, w, h, ColorAlpha(accent, 255 * self.lerp))
		icon("crosscircle", s(12), s(12), s(20), color_white, "×")
	end
	close.DoClick = function()
		surface.PlaySound("ui/buttonclickrelease.wav")
		fr:Remove()
	end

	-- Карточка владельца, температуры и питания
	local lx, ly = s(28), s(108)
	local infoCard = fr:Add("DPanel")
	infoCard:SetPos(lx, ly)
	infoCard:SetSize(LW, s(76))
	infoCard.Paint = function(_, w, h)
		drawbox(10, 0, 0, w, h, base)
		drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 20), 1)

		local ownerEnt = IsValid(printer) and printer:Getowning_ent() or nil
		local ownerName = IsValid(ownerEnt) and ownerEnt:Nick() or "Неизвестно"
		local tx = s(74)
		icon("user", tx, s(18), s(16), dim, "")
		draw.SimpleText("Владелец", "MKfont.12", tx + s(22), s(26), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(ownerName, "MKfont.18", tx, s(50), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		-- Температура
		local temp = IsValid(printer) and math.floor(printer:GetPTemp()) or 0
		local tCol = temp >= 55 and red or (temp >= 45 and accent or (temp >= 26 and green or blue))
		local tw = s(86)
		local tbx = w - s(14) - s(50) - s(10) - tw
		drawbox(8, tbx, s(13), tw, s(50), ColorAlpha(tCol, 32))
		drawoutline(8, tbx, s(13), tw, s(50), ColorAlpha(tCol, 120), 1)
		icon("flame", tbx + s(10), s(29), s(18), tCol, "")
		draw.SimpleText(temp .. "°C", "MKfont.16", tbx + tw - s(10), s(38), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local avatar = infoCard:Add("AvatarImage")
	avatar:SetPos(s(14), s(14))
	avatar:SetSize(s(48), s(48))
	if IsValid(printer:Getowning_ent()) then
		avatar:SetPlayer(printer:Getowning_ent(), 64)
	end

	local power = infoCard:Add("DButton")
	power:SetText("")
	power:SetSize(s(50), s(50))
	power:SetPos(LW - s(14) - s(50), s(13))
	power.Paint = function(self, w, h)
		local on = IsValid(printer) and printer:Gettoggle()
		local col = on and green or red
		self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
		drawbox(8, 0, 0, w, h, ColorAlpha(col, 40 + 60 * self.lerp))
		drawoutline(8, 0, 0, w, h, col, 1)
		icon("bolt", math.Round((w - s(24)) / 2), math.Round((h - s(24)) / 2), s(24), color_white, on and "ON" or "OFF")
	end
	power.DoClick = function()
		if not IsValid(printer) then return end
		surface.PlaySound("ui/buttonclickrelease.wav")
		net.Start("Togglep")
			net.WriteEntity(printer)
		net.SendToServer()
	end

	-- Заряд батареи
	local chargeY = ly + s(86)
	local chargeCard = fr:Add("DPanel")
	chargeCard:SetPos(lx, chargeY)
	chargeCard:SetSize(LW, s(66))
	chargeCard.Paint = function(_, w, h)
		drawbox(10, 0, 0, w, h, base)
		drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 20), 1)
		local pct = math.Clamp(chargeShown / 180, 0, 1)
		local barCol = pct < 0.25 and red or accent
		icon("batterybolt", s(14), s(13), s(18), barCol, "")
		draw.SimpleText("Заряд батареи", "MKfont.14", s(38), s(22), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(math.Round(pct * 100) .. "%", "MKfont.16", w - s(16), s(22), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

		local bx, by, bw, bh = s(14), s(40), w - s(28), s(12)
		drawbox(6, bx, by, bw, bh, dark)
		if pct > 0.01 then
			drawbox(6, bx, by, math.max(s(12), bw * pct), bh, barCol)
		end
	end

	-- Кнопки действий
	local ay = chargeY + s(78)
	local rowH = s(70)
	local gap = s(10)

	actionRow(fr, lx, ay, LW, rowH, "wallet", green, "Снять деньги",
		"Забрать накопленную прибыль",
		function() return IsValid(printer) and fmtMoney(printer:GetMoney()) or fmtMoney(0) end,
		green,
		function()
			if not IsValid(printer) then return end
			net.Start("withdrawp")
				net.WriteEntity(printer)
			net.SendToServer()
		end
	)

	actionRow(fr, lx, ay + (rowH + gap) * 1, LW, rowH, "bolt", accent, "Перезарядка",
		"Восстановить заряд до 100%",
		function() return IsValid(printer) and fmtMoney(printer:GetRechargeprice()) or "—" end,
		color_white,
		function()
			if not IsValid(printer) then return end
			net.Start("RechargeP")
				net.WriteEntity(printer)
			net.SendToServer()
		end
	)

	actionRow(fr, lx, ay + (rowH + gap) * 2, LW, rowH, "snow", blue, "Охлаждение",
		function() return IsValid(printer) and ("Уровень " .. printer:GetCoolinglvl() .. " / 4") or "" end,
		function()
			if not IsValid(printer) then return "—" end
			local pr = getCoolingPrice(printer)
			return pr and fmtMoney(pr) or "Макс."
		end,
		function() return (IsValid(printer) and getCoolingPrice(printer)) and color_white or green end,
		function()
			if not IsValid(printer) then return end
			net.Start("CoolingP")
				net.WriteEntity(printer)
			net.SendToServer()
		end
	)

	actionRow(fr, lx, ay + (rowH + gap) * 3, LW, rowH, "rocket", accent, "Скорость печати",
		function() return IsValid(printer) and ("Уровень " .. printer:GetUpgradelvl() .. " / 4") or "" end,
		function()
			if not IsValid(printer) then return "—" end
			local pr = getUpgradePrice(printer)
			return pr and fmtMoney(pr) or "Макс."
		end,
		function() return (IsValid(printer) and getUpgradePrice(printer)) and color_white or green end,
		function()
			if not IsValid(printer) then return end
			net.Start("UpgradeP")
				net.WriteEntity(printer)
			net.SendToServer()
		end
	)

	-- Правая колонка: выбор цвета
	local mixBox = fr:Add("DPanel")
	mixBox:SetPos(rx, s(166))
	mixBox:SetSize(RW, H - s(166) - s(28) - s(64) - s(56))
	mixBox.Paint = function(_, w, h)
		drawbox(10, 0, 0, w, h, base)
		drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 20), 1)
	end

	local mixer = mixBox:Add("DColorMixer")
	mixer:Dock(FILL)
	mixer:DockMargin(s(14), s(14), s(14), s(14))
	mixer:SetPalette(true)
	mixer:SetAlphaBar(false)
	mixer:SetWangs(true)
	mixer:SetColor(Color(
		math.Clamp(printer:GetMainColorR(), 0, 255),
		math.Clamp(printer:GetMainColorG(), 0, 255),
		math.Clamp(printer:GetMainColorB(), 0, 255)
	))

	-- Полоска предпросмотра выбранного цвета
	local preview = fr:Add("DPanel")
	preview:SetPos(rx, H - s(28) - s(54) - s(50))
	preview:SetSize(RW, s(40))
	preview.Paint = function(_, w, h)
		local c = mixer:GetColor()
		drawbox(8, 0, 0, w, h, base)
		drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 20), 1)
		drawbox(6, s(8), s(8), s(44), h - s(16), c)
		draw.SimpleText(string.format("Выбранный цвет: #%02X%02X%02X", c.r, c.g, c.b), "MKfont.14", s(64), math.Round(h / 2), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(string.format("RGB(%d, %d, %d)", c.r, c.g, c.b), "MKfont.12", w - s(14), math.Round(h / 2), dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	-- Кнопки применения цвета
	local colorBtns = {
		{
			label = "Цвет принтера",
			apply = function(c)
				net.Start("ColorP")
					net.WriteEntity(printer)
					net.WriteColor(Color(c.r, c.g, c.b))
				net.SendToServer()
			end
		},
		{
			label = "Основной цвет",
			apply = function(c)
				printer:SetMainColorR(c.r)
				printer:SetMainColorG(c.g)
				printer:SetMainColorB(c.b)
				net.Start("ColorDep")
					net.WriteEntity(printer)
					net.WriteColor(Color(c.r, c.g, c.b))
				net.SendToServer()
			end
		},
		{
			label = "Цвет фона",
			apply = function(c)
				printer:SetBgColorR(c.r)
				printer:SetBgColorG(c.g)
				printer:SetBgColorB(c.b)
				net.Start("ColorDep")
					net.WriteEntity(printer)
					net.WriteColor(Color(c.r, c.g, c.b))
				net.SendToServer()
			end
		},
	}

	local bw = (RW - s(10) * 2) / 3
	for i, cb in ipairs(colorBtns) do
		local b = fr:Add("DButton")
		b:SetText("")
		b:SetPos(rx + (i - 1) * (bw + s(10)), H - s(28) - s(54))
		b:SetSize(bw, s(54))
		b.Paint = function(self, w, h)
			self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
			drawbox(8, 0, 0, w, h, base)
			drawbox(8, 0, 0, w, h, ColorAlpha(accent, 255 * self.lerp))
			drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 25 + 50 * self.lerp), 1)
			draw.SimpleText(cb.label, "MKfont.16", math.Round(w / 2), math.Round(h / 2), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		b.DoClick = function()
			if not IsValid(printer) then return end
			surface.PlaySound("ui/buttonclickrelease.wav")
			cb.apply(mixer:GetColor())
		end
	end
end

net.Receive("ActiveP", openPrinter)
