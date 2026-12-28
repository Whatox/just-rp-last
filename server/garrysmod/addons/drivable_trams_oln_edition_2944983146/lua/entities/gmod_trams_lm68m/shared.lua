


ENT.Type            = "anim"
ENT.Base            = "gmod_trams_base"

ENT.PrintName       = "LM-68M"
ENT.Author          = ""
ENT.Contact         = ""
ENT.Purpose         = ""
ENT.Instructions    = ""
ENT.Category		= "Drivable Trams"
ENT.ControllerPowered = true

ENT.Spawnable       = true
ENT.AdminSpawnable  = false


function ENT:InitializeSystems()
	self:LoadSystem("LM-68_Systems")
end

ENT.LightTables = {
	[1] = {
		Pos = Vector(367, 25, -44),
		Ang = Angle(0, 0, 0),
	},
	[2] = {
		Pos = Vector(367, -28, -43),
		Ang = Angle(0, 0, 0),
	},
}

ENT.LightTableInner = {
	[1] = {
	Pos = Vector(300, 10.523634, 55),
	size = 200,
	Col = Color(157,163,161),
	bright = 3
	},
	[2] = {
	Pos = Vector(210, 10.523634, 55),
	size = 200,
	Col = Color(255,190,55),
	bright = 4
	},
	[3] = {
	Pos = Vector(27, 10.5, 55),
	size = 200,
	Col = Color(255,190,50),
	bright = 4
	},
	[4] = {
	Pos = Vector(-170, 10.5, 55),
	size = 200,
	Col = Color(255,190,50),
	bright = 4
	},
}



