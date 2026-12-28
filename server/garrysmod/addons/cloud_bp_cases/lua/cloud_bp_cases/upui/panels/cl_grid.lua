-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\panels\\cl_grid.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local function MakeRoundedSquarePoly(_x, _y, _w, _h, _r, _points)
    local _poly = {}
    local function insertArc(centerX, centerY, startAngle, endAngle)
        local _slices = (endAngle - startAngle) / _points
        for i = 0, _points do
            local _angle = startAngle + _slices * i
            local x = centerX + _r * math.cos(_angle)
            local y = centerY + _r * math.sin(_angle)
            table.insert(_poly, { x = x, y = y, u = _x + _w / 2, v = _y + _h / 2 })
        end
    end

    insertArc(_x + _r, _y + _r, math.pi, 3 * math.pi / 2)
    table.insert(_poly, { x = _x + _r, y = _y, u = _x + _w / 2, v = _y + _h / 2 })
    table.insert(_poly, { x = _x + _w - _r, y = _y, u = _x + _w / 2, v = _y + _h / 2 })
    insertArc(_x + _w - _r, _y + _r, 3 * math.pi / 2, 2 * math.pi)
    table.insert(_poly, { x = _x + _w, y = _y + _r, u = _x + _w / 2, v = _y + _h / 2 })
    table.insert(_poly, { x = _x + _w, y = _y + _h - _r, u = _x + _w / 2, v = _y + _h / 2 })
    insertArc(_x + _w - _r, _y + _h - _r, 0, math.pi / 2)
    table.insert(_poly, { x = _x + _w - _r, y = _y + _h, u = _x + _w / 2, v = _y + _h / 2 })
    table.insert(_poly, { x = _x + _r, y = _y + _h, u = _x + _w / 2, v = _y + _h / 2 })
    insertArc(_x + _r, _y + _h - _r, math.pi / 2, math.pi)
    table.insert(_poly, { x = _x, y = _y + _h - _r, u = _x + _w / 2, v = _y + _h / 2 })
    table.insert(_poly, { x = _x, y = _y + _r, u = _x + _w / 2, v = _y + _h / 2 })

    return _poly
end

local PANEL = {}
function PANEL:Init()
    self.Avatar = vgui.Create("AvatarImage", self)
    self.Avatar:SetPaintedManually(true)
    self.material = Material("effects/flashlight001")
    self:OnSizeChanged(self:GetWide(), self:GetTall())
end

function PANEL:PerformLayout()
    self:OnSizeChanged(self:GetWide(), self:GetTall())
end

function PANEL:SetSteamID(...)
    self.Avatar:SetSteamID(...)
end

function PANEL:SetPlayer(...)
    self.Avatar:SetPlayer(...)
end

function PANEL:OnSizeChanged(w, h)
    self.Avatar:SetSize(self:GetWide(), self:GetTall())
    self.points = math.max(self:GetWide() / 4, 32)
    self.poly = MakeRoundedSquarePoly(0, 0, self:GetWide(), self:GetTall(), math.min(self:GetWide(), self:GetTall()) / 10, self.points)
end

function PANEL:DrawMask(w, h)
    draw.NoTexture()
    surface.SetMaterial(self.material)
    surface.SetDrawColor(color_white)
    surface.DrawPoly(self.poly)
end

function PANEL:Paint(w, h)
    render.ClearStencil()
    render.SetStencilEnable(true)
    render.SetStencilWriteMask(1)
    render.SetStencilTestMask(1)
    render.SetStencilFailOperation(STENCILOPERATION_REPLACE)
    render.SetStencilPassOperation(STENCILOPERATION_ZERO)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_NEVER)
    render.SetStencilReferenceValue(1)
    self:DrawMask(w, h)
    render.SetStencilFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilPassOperation(STENCILOPERATION_REPLACE)
    render.SetStencilZFailOperation(STENCILOPERATION_ZERO)
    render.SetStencilCompareFunction(STENCILCOMPARISONFUNCTION_EQUAL)
    render.SetStencilReferenceValue(1)
    self.Avatar:SetPaintedManually(false)
    self.Avatar:PaintManual()
    self.Avatar:SetPaintedManually(true)
    render.SetStencilEnable(false)
    render.ClearStencil()
end

vgui.Register("AvatarMaskSquared", PANEL)
