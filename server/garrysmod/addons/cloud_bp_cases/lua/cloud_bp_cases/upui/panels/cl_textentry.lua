-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\panels\\cl_textentry.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local PANEL = {}

function PANEL:Init()
    pluv.trait.Import(self, "Hover.Color")

    self:SetIdleColor(upui.HexColor('161616'))
    self:SetHoverColor(pluv.util.OffsetColor(upui.colors.main, 0))
    self:SetActiveColor(pluv.util.OffsetColor(upui.HexColor('161616'), 10))
    self:SetFont(pluv.font.Create("Noto Sans Regular@15"))

    self.multiplier = 0

    self.colors = {}
    self.colors.text = upui.HexColor('969696')
    self.colors.highlighted = Color(28, 154, 228)
    self.colors.cursor = color_white
    self.colors.placeholder = Color(155, 155, 155)
end

function PANEL:OnGetFocus()
    self.hoverBlocked = true
    self:SetFont(pluv.font.Create("Noto Sans Regular@16"))
    surface.PlaySound('relume/ui/save_load2.wav')

    pluv.anim.Simple(self, 0.3, self.color, self.activeColor, 99)

    pluv.anim.Create(self, 0.2, {
        index = 1,
        target = {
            multiplier = 1
        }
    })
end

function PANEL:OnLoseFocus()
    self.hoverBlocked = false
    self:SetFont(pluv.font.Create("Noto Sans Regular@15"))
    surface.PlaySound('relume/ui/save_load3.wav')
    pluv.anim.Simple(self, 0.3, self.color, self.idleColor, 99)


    pluv.anim.Create(self, 0.2, {
        index = 1,
        target = {
            multiplier = 0
        }
    })
end

function PANEL:PaintBackground(w, h)
    
    RNDX.Draw(0, 0, 0, w, h, upui.HexColor('161616'))
    RNDX.DrawOutlined(0, 0, 0, w, h, upui.HexColor('212221'), 1)
    local wide = w * self.multiplier

    RNDX.Draw(4, w / 2 - wide / 2, h - 1, wide, 1, upui.colors.accent)
end


vgui.Register("upui.Entry", PANEL, "pluv.Entry")