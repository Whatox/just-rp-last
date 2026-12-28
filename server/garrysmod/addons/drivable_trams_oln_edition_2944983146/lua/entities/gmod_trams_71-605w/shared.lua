


ENT.Type            = "anim"
ENT.Base            = "gmod_trams_base"

ENT.PrintName       = "71-605 Service"
ENT.Author          = ""
ENT.Contact         = ""
ENT.Purpose         = ""
ENT.Instructions    = ""
ENT.Category		= "Drivable Trams"

ENT.Spawnable       = true
ENT.AdminSpawnable  = false
ENT.ControllerPowered = true

function ENT:InitializeSystems()
	self:LoadSystem("KTM-S_Systems")
end

ENT.LightTables = {
	[1] = {
		Pos = Vector(348.6, 29.2, -33),
		Ang = Angle(0, 0, 0),
	},
	[2] = {
		Pos = Vector(348.6, -19, -33),
		Ang = Angle(0, 0, 0),
	},
}

ENT.LightTableInner = {
	[1] = {
		Pos = Vector(200, 43, 55),
		size = 200,
		Col = Color(157,163,161),
		bright = 3
	},
	
	[2] = {
		Pos = Vector(140, 43, 55),
		size = 120,
		Col = Color(157,163,161),
		bright = 3
	},
	
	[3] = {
		Pos = Vector(140, -31, 55),
		size = 110,
		Col = Color(157,163,161),
		bright = 3
	},
	
	[4] = {
		Pos = Vector(200, -31, 55),
		size = 200,
		Col = Color(157,163,161),
		bright = 3
	},
	
	[5] = {
	Pos = Vector(300, 10.523634, 55),
	size = 200,
	Col = Color(157,163,161),
	bright = 3
	},
}



