-- "addons\\ui_reskininv\\lua\\inventory\\vgui\\cl_accesory.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local surface = surface
local Color = Color
local vgui = vgui
local math = math
local IsValid = IsValid
local LocalPlayer = LocalPlayer
local draw = draw
local gui = gui
local net = net
local string = string
local hook = hook
local Vector = Vector
local ipairs = ipairs
local RNDX = include("autorun/client/rndx.lua")

local surface_SetMaterial = surface.SetMaterial
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawTexturedRect = surface.DrawTexturedRect
local surface_CreateFont = surface.CreateFont
local draw_SimpleText = draw.SimpleText
local draw_RoundedBox = draw.RoundedBox
local math_max = math.max
local math_abs = math.abs
local input_IsKeyDown = input.IsKeyDown

local color_white = Color(255, 255, 255)
local color_count = Color(255, 255, 255, 120)
local color_tooltip_bg = Color(37, 37, 37)
local mat_crate_mdl = "models/Items/item_item_crate.mdl"

local enc_h = enc.h
local enc_w = enc.w
local enc_clrs = enc.clrs

surface_CreateFont("inv.count", {
	font = "Inter Bold",
	extended = true,
	size = enc_h(15),
	weight = 1,
})

surface_CreateFont("inv.tptitle", {
	font = "Gilroy-Medium",
	extended = true,
	size = 17,
	weight = 112,
})

local function StubLayoutEntity() end

local PANEL = {}

function PANEL:Init()
	self:UpdateContent()
end

function PANEL:UpdateContent()
	local parent = self:GetParent()
	if not IsValid(parent) then return end

	local slot = parent.slot
	local iscrate = parent.crate
	local ply = LocalPlayer()
	local invData = (iscrate and iscrate or ply).inventory
	local slot2 = invData and invData[slot] or {}

	local item = enc_inv.getItem(slot2)
	local class = slot2.Class or ''

	if not class or class == '' then 
		if IsValid(self.mdl) then self.mdl:SetVisible(false) end
		self.Paint = nil
		return 
	end

	if class:sub(1, 1) == "_" then
		local id = string.TrimLeft(class, "_acc_")
		local tb = AAS.GetTableById(id)
		if tb then item.mdl = tb.model end
	end

	if item.GetModel then item.mdl = item:GetModel() end
	if item.GetIcon then item.mat = item:GetIcon() end

	if item.mdl then
		if not IsValid(self.mdl) then
			self.mdl = vgui.Create("DModelPanel", self)
			self.mdl:Dock(FILL)
			self.mdl:SetMouseInputEnabled(false)
			self.mdl.LayoutEntity = StubLayoutEntity
		end
		
		local mdlPanel = self.mdl
		mdlPanel:SetVisible(true)
		mdlPanel:SetModel(item.mdl)
		
		local ent = mdlPanel.Entity
		if IsValid(ent) then
			local mn, mx = ent:GetRenderBounds()
			local size = 0
			size = math_max(size, math_abs(mn.x) + math_abs(mx.x))
			size = math_max(size, math_abs(mn.y) + math_abs(mx.y))
			size = math_max(size, math_abs(mn.z) + math_abs(mx.z))
			
			local fov = 35
			mdlPanel:SetFOV(fov)
			ent:SetPos(Vector(0, 0, size/2 - fov/2 + 8))
			mdlPanel:SetCamPos(Vector(size, size, size))
			mdlPanel:SetLookAt((mn + mx) * 0.5)
		end
		self.Paint = nil
	elseif item.mat then
		if IsValid(self.mdl) then self.mdl:SetVisible(false) end
		
		local mat = item.mat
		self.Paint = function(s, w, h)
			surface_SetMaterial(mat)
			surface_SetDrawColor(color_white)
			surface_DrawTexturedRect(0, 0, w, h)
		end
	end
end

function PANEL:OnSizeChanged(w, h)
	self:UpdateContent()
end

vgui.Register("enc.inv.icon", PANEL, "Panel")

local PANEL = {}
local Tooltip
local mm

local function TooltipPaint(s, w, h)
	draw_RoundedBox(6, 0, 0, w, h, color_tooltip_bg)
	draw_RoundedBox(3, 8, 8, 28, 28, s.RarityColor)
	local _x = draw_SimpleText(s.ItemName, "inv.tptitle", 44, 7, color_white, 0)
	draw_SimpleText(s.RarityText, "inv.tptitle", 44, 20, s.RarityColor, 0)
end

local function TooltipThink(s)
	if IsValid(mm) then mm:Remove() end
end

local function ReceiverFunc(s, pnls, dropped)
	if !dropped then return end
	local pnl = pnls[1]
	net.Start("enc.inv.move")
	net.WriteInt(pnl.slot, 12)
	net.WriteInt(s.slot, 12)
	if s.crate or pnl.crate then
		net.WriteEntity(s.crate or pnl.crate)
		net.WriteBool(s.crate or false)
		net.WriteBool(pnl.crate or false)
	end
	net.SendToServer()
end

function PANEL:Init(slot)
	self.slot = slot or 0
	self.fr = 0

	self:Droppable("slot")
	self:Receiver("slot", ReceiverFunc)
end

function PANEL:OnMousePressed(keyCode)
	local invData = LocalPlayer().inventory
	if not invData or not invData[self.slot] then return end
	if self.crate then return end
	if keyCode == MOUSE_RIGHT then
		local class = invData[self.slot].Class
		if not (isstring(class) and class:match('^_acc_%d+$')) then return end
		if IsValid(Tooltip) then Tooltip:Remove() end
		local id = tonumber(class:match('^_acc_(%d+)$'))
		local tb = AAS and AAS.GetTableById and AAS.GetTableById(id)
		local accName = tb and tb.name or 'аксессуар'
		local slotId = self.slot
		mm = DermaMenu()
		mm:AddOption(accName):SetIcon('icon16/box.png')
		mm:AddSpacer()
		mm:AddOption('Уничтожить', function()
			Derma_Query('Уничтожить «' .. accName .. '» навсегда? Деньги не вернутся.', 'Уничтожить аксессуар',
				'Уничтожить', function()
					net.Start('enc.inv.destroyacc') net.WriteInt(slotId, 12) net.SendToServer()
				end,
				'Отмена')
		end):SetIcon('icon16/bin.png')
		mm:Open()
		return
	end
	self.BaseClass.OnMousePressed(self, keyCode)
end

function PANEL:Rebuild(w, h)
	if not IsValid(self.icon) then
		self.icon = vgui.Create("enc.inv.icon", self)
		self.icon:Dock(FILL)
		self.icon:SetMouseInputEnabled(false)
	else
		self.icon:UpdateContent()
	end
end

function PANEL:OnSizeChanged(w, h)
	self:Rebuild(w, h)
end

function PANEL:SetSlot(id)
	self.slot = id
	self:Rebuild(self:GetSize())
end

function PANEL:Paint(w, h)
	RNDX.Draw(6, 0, 0, w, h, enc_clrs.areaslot)
	RNDX.DrawOutlined(6, 0, 0, w, h, enc_clrs.outline, 1)

	local invData = (self.crate or LocalPlayer()).inventory
	if not invData then return end
	
	local slotData = invData[self.slot]
	if not slotData then return end
	
	local data = slotData.Data
	if data and data.Count then
		draw_SimpleText(data.Count, 'inv.count', w - 5, h - 3, color_count, 2, 4)
	end
end

function PANEL:OnCursorEntered()
	if IsValid(Tooltip) then Tooltip:Remove() end
	if IsValid(mm) then return end

	local invData = (self.crate or LocalPlayer()).inventory
	if not invData then return end
	
	local slotData = invData[self.slot]
	if not slotData then return end
	
	local item = enc_inv.getItem(slotData)
	local model
	local name = ""
	local class = slotData.Class
	
	if class and class:sub(1, 1) == "_" then
		local id = string.TrimLeft(class, "_acc_")
		local tb = AAS.GetTableById(id)
		if tb then
			name = tb.name
			model = tb.model
		end
	else
		name = item:GetName()
	end

	Tooltip = vgui.Create("DPanel")
	Tooltip:SetMouseInputEnabled(false)
	Tooltip:MakePopup()
	Tooltip.Think = TooltipThink
	
	local rtable = enc_inv.Rarity[name] or {}
	Tooltip.RarityColor = rtable.color or color_white
	Tooltip.RarityText = rtable.rarity or ''
	Tooltip.ItemName = name
	
	local _x = 0 
	surface.SetFont("inv.tptitle")
	_x = surface.GetTextSize(name)

	Tooltip.Paint = TooltipPaint
	Tooltip:SetWide(7 + _x + 4 + 7 + 44)
	Tooltip:SetTall(44)

	local mdl = vgui.Create('SpawnIcon', Tooltip)
	mdl:SetSize(20, 20)
	mdl:SetPos(12, 12)
	mdl:SetModel(model or mat_crate_mdl)
	mdl:SetTooltip()
	mdl:SetDisabled(true)
	mdl:SetMouseInputEnabled(false)
	
	local mx, my = gui.MousePos()
	Tooltip:SetPos(mx + 13, my + 13)
end

function PANEL:OnCursorMoved()
	if IsValid(Tooltip) then
		local mx, my = gui.MousePos()
		Tooltip:SetPos(mx + 13, my + 13)
	end
end

function PANEL:OnCursorExited()
	if IsValid(Tooltip) then Tooltip:Remove() end
end

function PANEL:OnRemove()
	if IsValid(Tooltip) then Tooltip:Remove() end
end

vgui.Register("enc.inv.slot", PANEL, "DPanel")

local PANEL = {}

function PANEL:Init()
	self.mat = false
	self.iconW = enc_w(40)
	self.iconH = enc_h(40)
	self.iconX = 0
	self.iconY = 0
end

function PANEL:SetBackroung(mat)
	self.mat = mat
end

function PANEL:PerformLayout(w, h)
	self.iconX = w/2 - self.iconW/2
	self.iconY = h/2 - self.iconH/2
end

function PANEL:SetSlot(i)
	if IsValid(self.slot) then self.slot:Remove() end
    self.slot = vgui.Create('enc.inv.slot', self)
	self.slot:SetPos(0, 0)
	self.slot:SetSize(self:GetWide(), self:GetTall())
    self.slot:SetSlot(i * -1)
end

function PANEL:Paint(w, h)
	local invData = (self.crate or LocalPlayer()).inventory
	local slot = self.slot.slot
	
	if invData then
		local item = invData[slot]
		if item and item.Class and item.Class ~= '' then return end
	end

	if self.mat then
		surface_SetMaterial(self.mat)
		surface_SetDrawColor(color_white)
		surface_DrawTexturedRect(self.iconX, self.iconY, self.iconW, self.iconH)
	end
end

vgui.Register("enc.inv.accessory", PANEL, "Panel")

hook.Add("InitPostEntity", "VInventory.Init", function()
	LocalPlayer().inventory = {}
end)

net.Receive('enc.inv.sync', function()
	LocalPlayer().inventory = net.ReadTable()
end)
