-- "addons\\system_admin\\lua\\ba\\modules\\menu\\vgui\\ba_new_menu_command_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher

local PANEL = {}

local function resizeElements(pnl, x, y)
	pnl.label:SetPos(ba.ui.NewMenuScreenScale(61, 22))
	pnl.label:SizeToContents()

	pnl.desc:SetPos(15/331*x, 67/118*y)
	pnl.desc:SetSize(240/331*x, 40/118*y)

	local x, y = pnl:GetSize()

	pnl.checkbox:SetPos(263/331*x, 85/118*y)
	pnl.checkbox:SetSize(ba.ui.NewMenuScreenScale(40, 23))
end

function PANEL:Init()
	self.label = self:Add('DLabel')
	self.label:SetFont('ba_new_menu_font_player')

	self.desc = self:Add('DLabel')
	self.desc:SetFont('ba_new_menu_font_desc')
	self.desc:SetWrap(true)

	self.checkbox = self:Add('ba_new_menu_checkbox')

	self.checkbox.OnChangeCustom = function(pnl, val) 
		if val then 
			self:OnSelected()
		else
			self:OnDeSelected()
		end 
	end
end

function PANEL:OnSelected() end
function PANEL:OnDeSelected() end

function PANEL:SetCommand(cmd)
	self.command = cmd

	self.label:SetText('/' .. cmd.Name)
	self.desc:SetText(cmd.Help or '')
	self.desc:SetColor( Color(137, 137, 137) )	
end

do
	local color = Color(23,23,23)
	local drawRoundedBox = draw.RoundedBox

	local mat = Material('menu/icon.png')

	local setMaterial = surface.SetMaterial
	local setDrawColor = surface.SetDrawColor
	local drawTexturedRect = surface.DrawTexturedRect

	function PANEL:Paint(x, y)
		local AM = ba.ui.AM
		local sel = self.checkbox and self.checkbox:GetChecked()
		local hv = AM.Hover(self, self:IsHovered() or self:IsChildHovered() or sel, 8)
		AM.Box(12, 0, 0, x, y, AM.Lerp(hv, AM.card, AM.card2))
		if sel then AM.Outline(12, 0, 0, x, y, Color(171, 43, 42, 140), 1) end
		-- значок команды: акцентный квадрат с «/»
		local posX, posY = (15/331) * x, (14/118) * y
		local size = (34/118) * y
		-- значок команды: иконка Flaticon своего цвета на тёмном квадрате (при наведении/выборе — квадрат цвета иконки)
		local ic = self.cmdIcon
		if not ic then ic = ba.ui.CommandIcon(self.command and self.command.Name or '') self.cmdIcon = ic end
		local base = Color(ic[2].r * 0.22, ic[2].g * 0.22, ic[2].b * 0.22)
		AM.Box(8, posX, posY, size, size, sel and ic[2] or AM.Lerp(hv, base, Color(ic[2].r * 0.45, ic[2].g * 0.45, ic[2].b * 0.45)))
		local isz = math.floor(size * 0.6)
		if not (FlatIcons and FlatIcons.Draw(ic[1], posX + (size - isz) / 2, posY + (size - isz) / 2, isz, sel and color_white or ic[2])) then
			draw.SimpleText('/', 'ba_new_menu_font_player', posX + size / 2, posY + size / 2, color_white, 1, 1)
		end
		self.label:SetTextColor(color_white)
	end
end

PANEL.PerformLayout = resizeElements

vgui.Register('ba_new_menu_command', PANEL)

--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher
