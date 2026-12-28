


ENT.Type            = "anim"
ENT.Base            = "gmod_trams_base"

ENT.PrintName       = "71-619K"
ENT.Author          = "Gandon Pizdanov"
ENT.Contact         = ""
ENT.Purpose         = ""
ENT.Instructions    = ""
ENT.Category		= "Drivable Trams"
ENT.ControllerPowered = true

ENT.Spawnable       = true
ENT.AdminSpawnable  = false


function ENT:InitializeSystems()
	self:LoadSystem("LM-2008_Systems")
end
	
ENT.LightTables = {
	[1] = {
		Pos = Vector(343, 19, -33),
		Ang = Angle(0, 0, 0),
	},
	[2] = {
		Pos = Vector(343, -19, -33),
		Ang = Angle(0, 0, 0),
	},
}

ENT.LightTableInner = {
	[1] = {
	Pos = Vector(300, 0, 52),
	size = 200,
	Col = Color(157,163,161),
	bright = 3
	},
	[2] = {
	Pos = Vector(210, 0, 52),
	size = 200,
	Col = Color(255,190,55),
	bright = 4
	},
	[3] = {
	Pos = Vector(27, 0, 52),
	size = 200,
	Col = Color(255,190,50),
	bright = 4
	},
	[4] = {
	Pos = Vector(-170, 0, 52),
	size = 200,
	Col = Color(255,190,50),
	bright = 4
	},
}




