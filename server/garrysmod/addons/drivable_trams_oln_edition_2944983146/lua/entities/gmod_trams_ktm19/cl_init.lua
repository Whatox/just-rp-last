


include("shared.lua")

ENT.ClientProps = {}

function ENT:Draw()
	self.BaseClass.Draw(self)
	
	-- Distance cull
	local distance = self:GetPos():Distance(LocalPlayer():GetPos())
	if distance > 1024 then return end
	end

ENT.ClientProps["salon"] = {
    model = "models/drivtrams/m61/salon.mdl",
    pos = Vector( -8,0,7),
    ang = Angle(0,0,0),
    hideseat = 0,
}









