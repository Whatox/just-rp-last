


local PANEL = {}

do
	local hoveredColor = Color(255, 77, 119)
	local color = Color(26,26,26)
	local drawRoundedBox = draw.RoundedBox

	function PANEL:Paint(x, y)
		drawRoundedBox(8, 0, 0, x, y, self:IsHovered() and hoveredColor or color)
	end
end

function PANEL:Init()
	self:SetFont('ba_new_menu_font_combobox')
	self:SetColor(color_white)
end

vgui.Register('ba_new_menu_log_button', PANEL, 'DButton')



