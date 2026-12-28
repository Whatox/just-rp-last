-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\battlepass\\ui\\cl_scroll.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local PANEL = {}

AccessorFunc( PANEL, "m_iOverlap",			"Overlap" )
AccessorFunc( PANEL, "m_bShowDropTargets",	"ShowDropTargets", FORCE_BOOL )

function PANEL:Init()

	self.Panels = {}
	self.OffsetX = 0
	self.TargetOffsetX = 0
	self.FrameTime = 0

	self.pnlCanvas = vgui.Create( "DDragBase", self )
	self.pnlCanvas:SetDropPos( "6" )
	self.pnlCanvas:SetUseLiveDrag( false )
	self.pnlCanvas.OnModified = function() self:OnDragModified() end

	self.pnlCanvas.UpdateDropTarget = function( Canvas, drop, pnl )
		if ( !self:GetShowDropTargets() ) then return end
		DDragBase.UpdateDropTarget( Canvas, drop, pnl )
	end

	self.pnlCanvas.OnChildAdded = function( Canvas, child )

		local dn = Canvas:GetDnD()
		if ( dn ) then

			child:Droppable( dn )
			child.OnDrop = function()

				local x, y = Canvas:LocalCursorPos()
				local closest, id = self.pnlCanvas:GetClosestChild( x, Canvas:GetTall() / 2 ), 0

				for k, v in pairs( self.Panels ) do
					if ( v == closest ) then id = k break end
				end

				table.RemoveByValue( self.Panels, child )
				table.insert( self.Panels, id, child )

				self:InvalidateLayout()

				return child

			end
		end

	end

	self:SetOverlap( 0 )

	self.btnLeft = vgui.Create( "DButton", self )
	self.btnLeft:SetText( "" )

	self.btnLeft.Paint = function( self, w, h ) 
		--pluv.draw.Icon( w*0.5 - 24*0.5, h*0.5-24*0.5, 24, 24, BattlePass.Config.Mats.sl, self.Hovered and ColorAlpha( BattlePass.Config.Colors.white, 150) or BattlePass.Config.Colors.white )
	end

	self.btnRight = vgui.Create( "DButton", self )
	self.btnRight:SetText( "" )

	self.btnRight.Paint = function( self, w, h ) 
		--pluv.draw.Icon( w*0.5 - 24*0.5, h*0.5-24*0.5, 24, 24, BattlePass.Config.Mats.sr, self.Hovered and ColorAlpha( BattlePass.Config.Colors.white, 150) or BattlePass.Config.Colors.white )
	end

end

function PANEL:GetCanvas()
	return self.pnlCanvas
end

function PANEL:ScrollToChild( panel )

	self:InvalidateLayout( true )

	local x, y = self.pnlCanvas:GetChildPosition( panel )
	local w, h = panel:GetSize()

	x = x + w * 0.5
	x = x - self:GetWide() * 0.5

	self:SetScroll( x )

end

function PANEL:SetScroll( x )

	self.TargetOffsetX = x
	self:InvalidateLayout( true )

end

function PANEL:SetUseLiveDrag( bool )
	self.pnlCanvas:SetUseLiveDrag( bool )
end

function PANEL:MakeDroppable( name )
	self.pnlCanvas:MakeDroppable( name )
end

function PANEL:AddPanel( pnl )

	table.insert( self.Panels, pnl )

	pnl:SetParent( self.pnlCanvas )
	self:InvalidateLayout( true )

end

function PANEL:Clear()
	self.pnlCanvas:Clear()
	self.Panels = {}
end

function PANEL:OnMouseWheeled( dlta )

	local maxScroll = math.max(0, self.pnlCanvas:GetWide() - self:GetWide())

	self.TargetOffsetX = math.Clamp( self.TargetOffsetX + dlta * -120, 0, maxScroll )
	self:InvalidateLayout( true )

	return true

end

function PANEL:Think()
	local FrameRate = VGUIFrameTime() - self.FrameTime
	self.FrameTime = VGUIFrameTime()

	local maxScroll = math.max(0, self.pnlCanvas:GetWide() - self:GetWide())


	if ( self.btnRight:IsDown() ) then
		self.TargetOffsetX = math.Clamp( self.TargetOffsetX + ( 800 * FrameRate ), 0, maxScroll )
	end

	if ( self.btnLeft:IsDown() ) then
		self.TargetOffsetX = math.Clamp( self.TargetOffsetX - ( 800 * FrameRate ), 0, maxScroll )
	end

	if ( dragndrop.IsDragging() ) then

		local x, y = self:LocalCursorPos()
		if ( x < 30 ) then
			self.TargetOffsetX = math.Clamp( self.TargetOffsetX - ( 500 * FrameRate ), 0, maxScroll )
		elseif ( x > self:GetWide() - 30 ) then
			self.TargetOffsetX = math.Clamp( self.TargetOffsetX + ( 500 * FrameRate ), 0, maxScroll )
		end
	end


	local current = self.OffsetX
	local target = self.TargetOffsetX

	if current ~= target then
		self.OffsetX = math.Approach(current, target, 10 * math.abs(target - current) * FrameRate)
		self:InvalidateLayout( true )
	end

end

function PANEL:PerformLayout()

	local w, h = self:GetSize()

	self.pnlCanvas:SetTall( h )

	local x = 0

	for k, v in pairs( self.Panels ) do
		if ( !IsValid( v ) ) then continue end
		if ( !v:IsVisible() ) then continue end

		v:SetPos( x, 0 )
		v:SetTall( h )
		if ( v.ApplySchemeSettings ) then v:ApplySchemeSettings() end

		x = x + v:GetWide() - self.m_iOverlap

	end

	self.pnlCanvas:SetWide( x + self.m_iOverlap + 20	 )

	local maxScroll = math.max(0, self.pnlCanvas:GetWide() - self:GetWide())
	self.TargetOffsetX = math.Clamp( self.TargetOffsetX, 0, maxScroll )
	self.OffsetX = math.Clamp( self.OffsetX, 0, maxScroll )

	self.pnlCanvas.x = self.OffsetX * -1

	self.btnLeft:SetSize( 24, 24 )
	self.btnLeft:AlignLeft( 4 )
	self.btnLeft:AlignBottom( self:GetTall() * 0.5 - self.btnLeft:GetTall() * 0.5 )

	self.btnRight:SetSize( 24, 24 )
	self.btnRight:AlignRight( 4 )
	self.btnRight:AlignBottom( self:GetTall() * 0.5 - self.btnRight:GetTall() * 0.5 )

	self.btnLeft:SetVisible( self.pnlCanvas.x < 0 )
	self.btnRight:SetVisible( self.pnlCanvas.x + self.pnlCanvas:GetWide() > self:GetWide() )
end

vgui.Register("bp.scroll", PANEL, "EditablePanel")
