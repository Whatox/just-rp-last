-- "addons\\system_inventory\\lua\\itemstore\\vgui\\container.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local RNDX = include("autorun/client/rndx.lua")

local PANEL = {}

function PANEL:Init()
	self.Page = 1
	self.Pages = {}
	self.Slots = {}
	self.ContainerID = nil

	table.insert(itemstore.containers.Panels, self)
end

function PANEL:SetContainerID(id)
	self.ContainerID = id
	self:Refresh()
end

function PANEL:GetContainerID()
	return self.ContainerID
end

function PANEL:GetPage()
	return self.Page
end

function PANEL:SetPage(page)
	self.Page = page
	
	for k, v in pairs(self.Pages) do
		if IsValid(v) then
			v:SetVisible(k == page)
		end
	end

	if IsValid(self.PageLabel) then
		self.PageLabel:SetText('Страница ' .. page)
		self.PageLabel:SizeToContents()
	end
end

function PANEL:CreateControls()
	if IsValid(self.ControlPanel) then return end

	self.ControlPanel = vgui.Create('Panel', self)
	self.ControlPanel:Dock(BOTTOM)
	self.ControlPanel:DockMargin(0, enc.w(16), 0, 0)
	self.ControlPanel:SetTall(enc.h(32))

	local backBtn = vgui.Create('DButton', self.ControlPanel)
	backBtn:Dock(LEFT)
	backBtn:SetWide(enc.w(32))
	backBtn:SetText('<')
	backBtn:SetTextColor(enc.clrs.white)
	backBtn.Paint = function(s, w, h)
		RNDX.Draw(6, 0, 0, w, h, enc.clrs.areaslot)
		RNDX.DrawOutlined(6, 0, 0, w, h, enc.clrs.outline, 1)
	end
	backBtn.DoClick = function()
		if self.Page <= 1 then return end
		self:SetPage(self.Page - 1)
	end

	local nextBtn = vgui.Create('DButton', self.ControlPanel)
	nextBtn:Dock(LEFT)
	nextBtn:DockMargin(enc.w(5), 0, 0, 0)
	nextBtn:SetWide(enc.w(32))
	nextBtn:SetText('>')
	nextBtn:SetTextColor(enc.clrs.white)
	nextBtn.Paint = function(s, w, h)
		RNDX.Draw(6, 0, 0, w, h, enc.clrs.areaslot)
		RNDX.DrawOutlined(6, 0, 0, w, h, enc.clrs.outline, 1)
	end
	nextBtn.DoClick = function()
		if self.Page >= table.Count(self.Pages) then return end
		self:SetPage(self.Page + 1)
	end

	self.PageLabel = vgui.Create('DLabel', self.ControlPanel)
	self.PageLabel:Dock(LEFT)
	self.PageLabel:DockMargin(enc.w(10), 0, 0, 0)
	self.PageLabel:SetFont('MKfont.16')
	self.PageLabel:SetTextColor(enc.clrs.white)
	self.PageLabel:SetText('Страница ' .. self.Page)
	self.PageLabel:SizeToContents()
end

function PANEL:Refresh()
	local id = self.ContainerID
	local con = itemstore.containers.Get(id)

	if not con then return end

	self:CreateControls()

	local size = con:GetSize()
	for i = 1, size do
		local pageId = con:GetPageFromSlot(i)
		local page = self.Pages[pageId]

		if not IsValid(page) then
			page = vgui.Create("DIconLayout", self)
			page:Dock(TOP)
			page:SetSpaceX(enc.w(9))
			page:SetSpaceY(enc.h(9))
			
			self.Pages[pageId] = page
			
			if pageId == 1 then
				page:SetVisible(true)
			else
				page:SetVisible(false)
			end
		end

		local slot = self.Slots[i]
		if not IsValid(slot) then
			slot = page:Add("ItemStoreSlot")
			slot:SetSize(enc.w(80), enc.h(80))
			slot:SetContainerID(id)
			slot:SetSlot(i)
			self.Slots[i] = slot
		end

		slot:SetItem(con:GetItem(i))
		slot:Refresh()
	end

	self:SetPage(self.Page)
	self:SetSize(enc.w(307), enc.h(660))
end

function PANEL:Paint(w, h)
end

vgui.Register("ItemStoreContainer", PANEL, "Panel")