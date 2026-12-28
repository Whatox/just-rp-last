


ENT.Type            = "anim"
ENT.Base            = "gmod_trams_base"

ENT.PrintName       = "Tatra T3 Service"
ENT.Author          = "Hule Ti Suda Smotrish"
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
		Pos = Vector(343, 22.5, -38),
		Ang = Angle(0, 0, 0),
	},
	[2] = {
		Pos = Vector(343, -24, -38),
		Ang = Angle(0, 0, 0),
	},
}

ENT.LightTableInner = {
	[1] = {
	Pos = Vector(300, 0, 48),
	size = 200,
	Col = Color(157,163,161),
	bright = 3
	},
	[2] = {
	Pos = Vector(210, 0, 48),
	size = 200,
	Col = Color(255,190,55),
	bright = 4
	},
}




