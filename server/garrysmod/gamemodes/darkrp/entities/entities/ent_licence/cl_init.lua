


plib.IncludeSH 'shared.lua'

local color_white = ui.col.White:Copy()

function ENT:Draw()
	self:DrawModel()

	local pos = self:GetPos()
	local ang = self:GetAngles()

	local inView, dist = self:InDistance(125000)

	if (not inView) then return end

	color_white.a = 255 - (dist/500)

	ang:RotateAroundAxis(ang:Up(), 90)

	cam.Start3D2D(pos + ang:Up() * 0.59, ang, 0.0095)
		draw.SimpleTextOutlined('Лицензия', '3d2d', 0, 150, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER,3,color_black)
	cam.End3D2D()
end



