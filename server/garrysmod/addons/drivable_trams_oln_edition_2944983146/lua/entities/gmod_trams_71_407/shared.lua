


ENT.Type            = "anim"
ENT.Base            = "gmod_trams_base"

ENT.PrintName       = "71-407"
ENT.Author          = "Zaebali"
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
		Pos = Vector(355, 35, -55),
		Ang = Angle(0, 0, 0),
	},
        [2] = {
		Pos = Vector(355, -35, -55),
		Ang = Angle(0, 0, 0),
        },
        
}

ENT.LightTableInner = {

    [1] = {
	Pos = Vector(300, 0, 37),
	size = 200,
	Col = Color(255, 244, 191),
	bright = 4
	},
	[2] = {
	Pos = Vector(220, 0, 37),
	size = 200,
	Col = Color(255, 244, 191),
	bright = 4
	},
	[3] = {
	Pos = Vector(130, 0, 37),
	size = 200,
	Col = Color(255, 244, 191),
	bright = 4
	},
	[4] = {
	Pos = Vector(-130, 0, 37),
	size = 200,
	Col = Color(255, 244, 191),
	bright = 4
	},
	[5] = {
	Pos = Vector(-220, 0, 37),
	size = 200,
	Col = Color(255, 244, 191),
	bright = 4
	},
	
	[6] = {
	Pos = Vector(-300, 0, 37),
	size = 200,
	Col = Color(255, 244, 191),
	bright = 4
	},
	
	
}




