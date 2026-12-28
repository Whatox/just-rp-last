-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\panels\\cl_button.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local RNDX = RNDX
local PANEL = {}

AccessorFunc(PANEL, 'upui_stroke', 'Stroke', FORCE_BOOL)

AccessorFunc(PANEL, 'upui_toggleable', 'Toggleable', FORCE_BOOL) 

function PANEL:Init()
    pluv.trait.Import(self, "Click")
    pluv.trait.Import(self, "Hover.Color")  
    
    self:SetToggleable(false) 
    self:SetStroke(false)
    
    self.picked = false 
    
    self:SetIdleColor(upui.HexColor('383838', .2))
    self:SetHoverColor(upui.colors.hover)
    
    self:SetTextOffsetX(upui.ScaleW(5))
    self:SetContentAlignment(5)
end

function PANEL:SetButtonColor(c)
    self:SetIdleColor(c)
end


function PANEL:SetPicked(b)
    self.picked = b

    if b then
        self:SetIdleColor(upui.colors.hover)
    else
        self:SetIdleColor(upui.HexColor('383838', .2))
    end
end

function PANEL:DoClick()
    if not self:GetToggleable() then return end

    self:SetPicked(not self.picked)
    
    
    return true
end

function PANEL:PaintBackground(w, h)
    RNDX.Draw(6, 0, 0, w, h, self.color or self:GetIdleColor())
    
    if self:GetStroke() then
        RNDX.DrawOutlined(6, 0, 0, w, h, upui.colors.stroke, 1)
    end
end

vgui.Register('upui.Button', PANEL, 'pluv.Label')