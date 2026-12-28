-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\cl_draw.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local surface = surface
local surface_DrawRect = surface.DrawRect
local select = select
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_SetTextColor = surface.SetTextColor
local surface_SetTextPos = surface.SetTextPos
local surface_DrawText = surface.DrawText
local Color = Color
local surface_SetDrawColor = surface.SetDrawColor
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local math_max = math.max
local math_Round = math.Round

do
    upui.DrawEdges = function(x, y, width, height, edge, edgeWidth)
        edgeWidth = edgeWidth or 2

        surface_DrawRect(x, y, edge, edgeWidth)
        surface_DrawRect(x, y + edgeWidth, edgeWidth, edge - edgeWidth)

        local xr = x + width
        surface_DrawRect(xr - edge, y, edge, edgeWidth)
        surface_DrawRect(xr - edgeWidth, y + edgeWidth, edgeWidth, edge - edgeWidth)

        local yb = y + height
        surface_DrawRect(xr - edge, yb - edgeWidth, edge, edgeWidth)
        surface_DrawRect(xr - edgeWidth, yb - edge, edgeWidth, edge - edgeWidth)
        surface_DrawRect(x, yb - edgeWidth, edge, edgeWidth)
        surface_DrawRect(x, yb - edge, edgeWidth, edge - edgeWidth)
    end

    upui.BorderStroke = function(x, y, w, h, col, th)
        surface_SetDrawColor(col)
        surface_DrawRect(x, y, th, h)
        surface_DrawRect(x + w, y, th, h)
    end

    upui.DrawTopEdge = function(x, y, w, h, edge)
        surface_DrawRect(x, y, w, 1)
        surface_DrawRect(x, y, 1, edge)
        surface_DrawRect(x + w - 1, y, 1, edge)
    end

    upui.DrawBottomEdge = function(x, y, w, h, edge)
        surface_DrawRect(x, h - 1, w, 1)
        surface_DrawRect(x, h - edge, 1, edge)
        surface_DrawRect(x + w - 1, h - edge, 1, edge)
    end

upui.DrawShadowBox = function(x, y, w, h, col, r)
    RNDX.Draw(0, x, y, w, h, col)
    local shadowCol = upui.HexColor('222222')
    RNDX.Draw(4, x + w - 5, y + 2, r + 5, h - 4, shadowCol, RNDX.BLUR)
end
end

do
    upui.GetTextWide = function(font, text)
        if not text then return 0 end
        surface_SetFont(font)
        return select(1, surface_GetTextSize(tostring(text)))
    end

    upui.GetTextTall = function(font, text)
        if not text then return 0 end
        surface_SetFont(font)
        return select(2, surface_GetTextSize(tostring(text)))
    end

    upui.GetTextSize = function(font, text)
        if not text then return 0, 0 end
        surface_SetFont(font)
        return surface_GetTextSize(tostring(text))
    end
end

do
    local textAlignMultiplier = {
        [TEXT_ALIGN_CENTER] = 0.5,
        [TEXT_ALIGN_BOTTOM] = 1,
        [TEXT_ALIGN_RIGHT] = 1,
        [TEXT_ALIGN_LEFT] = 0,
        [TEXT_ALIGN_TOP] = 0,
    }

    upui.simpleText = function(text, font, x, y, color, xAlign, yAlign)
        xAlign = xAlign or 0
        yAlign = yAlign or 0

        surface_SetFont(font)

        local textWidth, textHeight = surface_GetTextSize(text)
        surface_SetTextColor(color)
        surface_SetTextPos(x - textWidth * textAlignMultiplier[xAlign], y - textHeight * textAlignMultiplier[yAlign])
        surface_DrawText(text)

        return textWidth, textHeight
    end

    upui.poorShadowText = function(text, x, y, color)
        color.a = color.a > 255 and 255 or color.a
        surface_SetTextColor(0, 0, 0, color.a)
        surface_SetTextPos(x + drawShadow, y + drawShadow)
        surface_DrawText(text)

        surface_SetTextColor(color)
        surface_SetTextPos(x, y)
        surface_DrawText(text)
    end

    upui.shadowText = function(text, font, x, y, color, xAlign, yAlign)
        xAlign = xAlign or 0
        yAlign = yAlign or 0
        surface_SetFont(font)
        local textWidth, textHeight = surface_GetTextSize(text)
        x = x - textWidth * textAlignMultiplier[xAlign]
        y = y - textHeight * textAlignMultiplier[yAlign]
        color.a = color.a > 255 and 255 or color.a

        surface_SetTextColor(0, 0, 0, color.a)
        surface_SetTextPos(x + drawShadow, y + drawShadow)
        surface_DrawText(text)

        surface_SetTextColor(color)
        surface_SetTextPos(x, y)
        surface_DrawText(text)

        return textWidth, textHeight
    end

    upui.outlineText = function(text, font, x, y, color, xAlign, yAlign, outlineAlpha)
        xAlign = xAlign or 0
        yAlign = yAlign or 0

        surface_SetFont(font)

        local textWidth, textHeight = surface_GetTextSize(text)
        x = x - textWidth * textAlignMultiplier[xAlign]
        y = y - textHeight * textAlignMultiplier[yAlign]

        surface_SetTextColor(0, 0, 0, outlineAlpha or color.a)
        surface_SetTextPos(x - 1, y - 1)
        surface_DrawText(text)

        surface_SetTextPos(x + 1, y - 1)
        surface_DrawText(text)

        surface_SetTextPos(x - 1, y + 1)
        surface_DrawText(text)

        surface_SetTextPos(x + 1, y + 1)
        surface_DrawText(text)

        surface_SetTextColor(color)
        surface_SetTextPos(x, y)
        surface_DrawText(text)
    end

    upui.DrawMultiColorText = function(x, y, ax, ay, ...)
        ax = ax or 0
        ay = ay or 0

        local amount = select('#', ...)
        local totalWidth = 0
        local maxHeight = 0

        for index = 1, amount do
            local element = select(index, ...)

            surface_SetFont(element.font)

            element.width, element.height = surface_GetTextSize(element.text)
            totalWidth = totalWidth + element.width
            maxHeight = math_max(maxHeight, element.height)
        end

        if ax == TEXT_ALIGN_CENTER then
            x = x - math_Round(totalWidth * .5)
        end

        for index = 1, amount do
            local element = select(index, ...)
            local text = element.text
            local font = element.font
            local color = element.color
            local width = element.width
            local height = element.height
            local textY = y

            if ay == TEXT_ALIGN_CENTER or ay == -1 then
                if ay == -1 then textY = textY + math_Round(maxHeight * .5) end
                textY = textY - math_Round(height * .5)
            end

            surface_SetTextPos(x, textY)
            surface_SetTextColor(color)
            surface_SetFont(font)
            surface_DrawText(text)

            x = x + width
        end
        return totalWidth, maxHeight
    end
end

do
    local defaultShadowColor = Color(0, 0, 0, 200)

    upui.material = function(material, x, y, w, h, color)
        if not material then return end
        RNDX.DrawMaterial(0, x, y, w, h, color or color_white, material)
    end


    upui.materialrotated = function(material, x, y, w, h, ang, color)
        RNDX.DrawMaterial(0, x, y, w, h, color or color_white, material, nil, ang or 0)
    end

    upui.materialWithShadow = function(material, x, y, width, height, color, shadowColor)
        surface_SetMaterial(material)
        surface_SetDrawColor(shadowColor or defaultShadowColor)
        surface_DrawTexturedRect(x + drawShadow, y + drawShadow, width, height)

        surface_SetDrawColor(color)
        surface_DrawTexturedRect(x, y, width, height)
    end
end


do
    local SetStencilWriteMask = render.SetStencilWriteMask
    local SetStencilTestMask = render.SetStencilTestMask
    local SetStencilReferenceValue = render.SetStencilReferenceValue
    local SetStencilPassOperation = render.SetStencilPassOperation
    local SetStencilZFailOperation = render.SetStencilZFailOperation
    local ClearStencil = render.ClearStencil
    local SetStencilEnable = render.SetStencilEnable
    local SetStencilReferenceValue = render.SetStencilReferenceValue
    local SetStencilCompareFunction = render.SetStencilCompareFunction
    local SetStencilFailOperation = render.SetStencilFailOperation

    local MAX = 0xFF
    local STENCIL_KEEP = STENCIL_KEEP
    local STENCIL_REPLACE = STENCIL_REPLACE
    local STENCIL_NEVER = STENCIL_NEVER

    function upui.MaskFn(funcMask, funcDraw)
        SetStencilWriteMask(MAX)
        SetStencilTestMask(MAX)
        SetStencilReferenceValue(0)
        SetStencilPassOperation(STENCIL_KEEP)
        SetStencilZFailOperation(STENCIL_KEEP)
        ClearStencil()

        SetStencilEnable(true)
        SetStencilReferenceValue(1)
        SetStencilCompareFunction(STENCIL_NEVER)
        SetStencilFailOperation(STENCIL_REPLACE)

            funcMask()

        SetStencilCompareFunction(STENCIL_EQUAL)
        SetStencilFailOperation(STENCIL_KEEP)

            funcDraw()

        SetStencilEnable(false)
    end

    function upui.InverseMaskFn(funcMask, funcDraw)
        SetStencilWriteMask(MAX)
        SetStencilTestMask(MAX)
        SetStencilReferenceValue(0)
        SetStencilPassOperation(STENCIL_KEEP)
        SetStencilZFailOperation(STENCIL_KEEP)
        ClearStencil()

        SetStencilEnable(true)
        SetStencilReferenceValue(1)
        SetStencilCompareFunction(STENCIL_NEVER)
        SetStencilFailOperation(STENCIL_REPLACE)

            funcMask()

        SetStencilCompareFunction(STENCIL_GREATER)
        SetStencilFailOperation(STENCIL_KEEP)
        SetStencilZFailOperation(STENCIL_KEEP)

            funcDraw()

        SetStencilEnable(false)
    end
end


do

    function upui.Create(t, f, p)
	local parent
	if (not isfunction(f)) and (f ~= nil) then
		parent = f
	elseif not isfunction(p) and (p ~= nil) then
		parent = p
	end

	local v = vgui.Create(t, parent)
//	v:SetSkin('SUP')

//	if vguiFucs[t] then vguiFucs[t](v, parent) end

	if isfunction(f) then f(v, parent) elseif isfunction(p) then p(v, f) end

	return v
end


end


do


    function upui.Pluralize(n, one, few, many)
        n = math.abs(tonumber(n) or 0)
        local mod10, mod100 = n % 10, n % 100

        if mod100 >= 11 and mod100 <= 14 then
            return many
        elseif mod10 == 1 then
            return one
        elseif mod10 >= 2 and mod10 <= 4 then
            return few
        else
            return many
        end
    end


end



do
local PANEL = {}

function PANEL:Init()
    local vbar = self:GetVBar()

    vbar:SetWide(2)
    vbar:SetHideButtons(true)

    vbar.btnUp:SetSize(0, 0)
    vbar.btnDown:SetSize(0, 0)
    vbar.btnUp:SetVisible(false)
    vbar.btnDown:SetVisible(false)
    vbar.btnUp.Paint = function() end
    vbar.btnDown.Paint = function() end

    self.scrollGripColor = upui.HexColor('C23838')

    vbar.Scroll = 0
    vbar.Current = 0

    vbar.GetOffset = function(s)
        if not s.Enabled then return 0 end
        return (s.Current or 0) * -1
    end

    vbar.SetScroll = function(s, scrll)
        if not s.Enabled then s.Scroll = 0 return end
        s.Scroll = math.Clamp(scrll, 0, s.CanvasSize or 0)
    end

    vbar.SetUp = function(s, barSize, canvasSize)
        s.BarSize = barSize
        s.CanvasSize = math.max(canvasSize - barSize, 1)
        s.Scroll = math.Clamp(s.Scroll or 0, 0, s.CanvasSize)
        s.Current = math.Clamp(s.Current or 0, 0, s.CanvasSize)
        s:SetEnabled(canvasSize > barSize)
        s:InvalidateLayout()
    end

    vbar.OnMouseWheeled = function(s, dlta)
        if not s:IsVisible() or not s.Enabled then return false end
        local step = (upui.ScaleH(38)) or 38
        s:SetScroll((s.Scroll or 0) - dlta * step)
        return true
    end

    vbar.PerformLayout = function(s)
        local wide = s:GetWide()
        local barSize = math.min(100, s:GetTall())
        s.btnUp:SetSize(0, 0)
        s.btnDown:SetSize(0, 0)
        s.btnUp:SetVisible(false)
        s.btnDown:SetVisible(false)
        s.btnGrip:SetSize(wide, barSize)
        local track = s:GetTall() - barSize + 1
        local frac = (s.CanvasSize and s.CanvasSize > 0) and math.Clamp((s.Current or 0) / s.CanvasSize, 0, 1) or 0
        s.btnGrip:SetPos(0, math.Round(frac * track))
    end

    vbar.Think = function(s)
        local current = s.Current or 0
        local target = s.Scroll or 0
        if s.Dragging then
            s.Current = target
        else
            local dt = FrameTime()
            s.Current = Lerp(1 - math.exp(-8 * dt), current, target)
            if math.abs(target - s.Current) < 0.25 then
                s.Current = target
            end
        end

        if current ~= s.Current or s.Dragging then
            local p = s:GetParent()
            if IsValid(p) and p.OnVScroll then
                p:OnVScroll(s:GetOffset())
            end
        end

        local barSize = s.btnGrip:GetTall()
        local track = s:GetTall() - barSize + 1
        local frac = (s.CanvasSize and s.CanvasSize > 0) and math.Clamp((s.Current or 0) / s.CanvasSize, 0, 1) or 0
        s.btnGrip:SetPos(0, math.Round(frac * track))
    end

    vbar.btnGrip.Paint = function(panel, w, h)
        RNDX.Rect(0, 0, w, h):Rad(8):Color(self.scrollGripColor):Draw()
    end

    vbar.Paint = function(panel, w, h)
        RNDX.Rect(0, 0, w, h):Rad(8):Color(upui.HexColor('FFFFFF', 0.02)):Draw()
    end
end

function PANEL:OnMouseWheeled(dlta)
    return self:GetVBar():OnMouseWheeled(dlta)
end

function PANEL:OnChildAdded(child)
    self:AddItem(child)
    if not child.OnMouseWheeled then
        child.OnMouseWheeled = function(s, dlta)
            return self:OnMouseWheeled(dlta)
        end
    end
end

function PANEL:Reset()
    self:GetCanvas():Clear(true)
    local vbar = self:GetVBar()
    vbar.Scroll = 0
    vbar.Current = 0
    self:GetCanvas():SetPos(0, 0)
    self:PerformLayout()
end

vgui.Register('upui.List', PANEL, 'DScrollPanel')

end
