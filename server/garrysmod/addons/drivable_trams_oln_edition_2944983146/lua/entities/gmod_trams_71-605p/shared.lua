


ENT.Type            = "anim"
ENT.Base            = "gmod_trams_base"

ENT.PrintName       = "71-605"
ENT.Author          = ""
ENT.Contact         = ""
ENT.Purpose         = ""
ENT.Instructions    = ""
ENT.Category		= "Drivable Trams"

ENT.Spawnable       = true
ENT.AdminSpawnable  = false
ENT.ControllerPowered = true

function ENT:InitializeSystems()
	self:LoadSystem("KTM_Systems")
end

ENT.LightTables = {
	[1] = {
		Pos = Vector(348.6, 31.2, -35),
		Ang = Angle(0, 0, 0),
	},
	[2] = {
		Pos = Vector(348.6, -16, -35),
		Ang = Angle(0, 0, 0),
	},
}

ENT.LightTableInner = {
	[1] = {
		Pos = Vector(210, 10.523634, 55),
		size = 200,
		Col = Color(255,190,50),
		bright = 4
	},
	[2] = {
		Pos = Vector(27, 10.5, 55),
		size = 200,
		Col = Color(255,190,50),
		bright = 4
	},
	[3] = {
		Pos = Vector(-170, 10.5, 55),
		size = 200,
		Col = Color(255,190,50),
		bright = 4
	},
}



