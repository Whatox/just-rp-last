-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\panels\\cl_frame.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local PANEL = {}
local col = upui.HexColor('1C1C1C', 0.75)
local stroke = upui.HexColor('FFFFFF', 0.2)
AccessorFunc(PANEL, 'upui_header','Header',FORCE_BOOL)
AccessorFunc(PANEL, 'upui_framestroke','Stroke',FORCE_BOOL)

function PANEL:Init()
	self:SetDraggable(true)
	self:SetSizable(false)
	self:SetStroke(true)
	self.framecol =  col
	self:SetScreenLock(false)
	if (self.InitDerived) then self:InitDerived() end
end

function PANEL:SetColor(colnew)
	self.framecol = colnew
end

function PANEL:Paint(w, h)
  
    RNDX.Draw(10, 0, 0, w, h, nil, RNDX.BLUR)
    

    RNDX.Draw(10, 0, 0, w, h, self.framecol or col)
    

    if self:GetStroke() then

        RNDX.DrawOutlined(10, 0, 0, w, h, stroke, 1.5) 
    end
end

vgui.Register('upui.Frame', PANEL, 'DFrame')