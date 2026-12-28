


include("shared.lua")

ENT.ClientProps = {}

function ENT:Draw()
	self.BaseClass.Draw(self)
	
	-- Distance cull
        local distance = self:GetPos():Distance(LocalPlayer():GetPos())
	if distance > 1024 then return end
end

ENT.ClientProps["salon"] = {
    model = "models/drivtrams/71-407/71-407_salon.mdl",
    pos = Vector( 0,0,-112.9),
    ang = Angle(0,0,0),
    hideseat = 0,
}







