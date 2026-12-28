


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.DoorOpenSound = Sound("trams/misc/door-ktm.wav")
ENT.DoorCloseSound = Sound("trams/misc/door-ktm.wav")//на шобы ты видел

ENT.Doors = {
	[1] = {
		pos = Vector(247, 53, 7.5),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm19doors.mdl",
		IsDriver = true,
	},
	[2] = {
		pos = Vector(-54.2, 67.5, 10),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm19door2-2.mdl",
	},
	
	[3] = {
		pos = Vector(-94, 55, 7.5),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm19door1.mdl",
	},

        [4] = {
		pos = Vector(42, 55, 7.5),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm19door1.mdl",
	},

        [5] = {
		pos = Vector(82, 67.5, 10),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm19door2-2.mdl",
	},
	
	[6] = {
		pos = Vector(-271, 53, 7.5),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm19doors.mdl",
	},
}


--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "UKVZ",
		Name = "KTM-19",
	}

	-- Set model and initialize
	self:SetModel("models/drivtrams/m61/71-619.mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(305,0,-20))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(210,-46,-26),Angle(0,90,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(174,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(170,-30,-30))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(145,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(140,-46,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(206,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(110,-44,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-153,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-183,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-220,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(240,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(112,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(77,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(47,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(13,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(8,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-19,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-49,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-83,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-115,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-147,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-179,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-216,43.5,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-250,43.5,-26))
	
	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector(164.6,0,-55),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-175.2,0,-55),Angle(0,0,0),false,"tatra")
	
	
	-- Initialize key mapping
	self.KeyMap = {
		[KEY_W] = "Drive",
		[KEY_S] = "Brake",
		[KEY_R] = "Reverse",
	}
end

function ENT:CreateJoin(pos,rev)
	local ang = Angle(0,0,0)
	if rev then ang = Angle(0,180,0) end
	local join = ents.Create("gmod_trams_coupler")
	join:SetModel("models/metrostroi/tatra_t3/tatra_join.mdl")
	join:SetPos(self:LocalToWorld(pos))
	join:SetAngles(self:GetAngles() + ang)
	join:Spawn()
	join:SetOwner(self:GetOwner())
	join.Rev = rev
	join.Train = self

	-- Constraint join to the train
	--[[constraint.Axis(join,self,0,0,
		Vector(0,0,0),Vector(0,0,0),
		0,0,0,1,Vector(0,0,1),false)]]--
	local xmin = -5
	local xmax = 2
	if rev then
		xmin = -2
		xmax = 5
	end
	
	constraint.AdvBallsocket(
		join,
		self,
		0, --bone
		0, --bone
		Vector(-41,0,10),
		pos,
		0, --forcelimit
		0, --torquelimit
		xmin, --xmin
		0, --ymin
		-30, --zmin
		xmax, --xmax
		0, --ymax
		30, --zmax
		0, --xfric
		0, --yfric
		0, --zfric
		0, --rotonly
		1 --nocollide
	)

	-- Add to cleanup list
	table.insert(self.TrainEntities,join)
	return join
end



