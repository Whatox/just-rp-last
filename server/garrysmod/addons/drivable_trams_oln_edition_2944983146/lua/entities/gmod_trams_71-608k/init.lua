


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.DoorOpenSound = Sound("trams/misc/door-ktm.wav")
ENT.DoorCloseSound = Sound("trams/misc/door-ktm.wav")//�� ���� �� �����

ENT.Doors = {
	[1] = {
		pos = Vector(280, 63, -72.5),
		ang = Angle(0, -90, 0),
		openinst = "leftopen",
		closeinst = "leftclose",
		model = "models/drivtrams/71-608k/71-608door1.mdl",
		IsDriver = true,
	},
	[2] = {
		pos = Vector(90, 63, -72.5),
		ang = Angle(0, -90, 0),
		openinst = "rightopen",
		closeinst = "rightclose",
		model = "models/drivtrams/71-608k/71-608door1.mdl",
	},
	[3] = {
		pos = Vector(45, 63, -72.5),
		ang = Angle(0, -90, 0),
		openinst = "leftopen",
		closeinst = "leftclose",
		model = "models/drivtrams/71-608k/71-608door1.mdl",
	},
	[4] = {
		pos = Vector(-65, 63, -72.5),
		ang = Angle(0, -90, 0),
		openinst = "rightopen",
		closeinst = "rightclose",
		model = "models/drivtrams/71-608k/71-608door1.mdl",
	},
	[5] = {
		pos = Vector(-110, 63, -72.5),
		ang = Angle(0, -90, 0),
		openinst = "leftopen",
		closeinst = "leftclose",
		model = "models/drivtrams/71-608k/71-608door1.mdl",
	},
	[6] = {
		pos = Vector(-301.5, 63, -72.5),
		ang = Angle(0, -90, 0),
		openinst = "rightopen",
		closeinst = "rightclose",
		model = "models/drivtrams/71-608k/71-608door1.mdl",
	},
}


--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "UKVZ",
		Name = "71-608",
	}

	-- Set model and initialize
	self:SetModel("models/drivtrams/71-608k/71-608k.mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(325,-18,-19))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(212,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(108,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(70,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(70,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(108,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(173,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(132,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(91,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(50,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-47,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-88,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-133,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(142,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(142,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(174,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(174,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-58,-30,-26),Angle(0,90,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(243,-37,-26),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-133,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-176,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-213,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-258,40,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-101,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-101,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-135,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-135,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-167,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-167,-15,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-207,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-207,-15,-26))
	
	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector( 180,0,-60),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-205,0,-60),Angle(0,0,0),true,"tatra")
	
	-- Create joins
	self.FrontJoin = nil
	self.RearJoin = self:CreateJoin(Vector(-340,0,-60),true)
	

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
		Vector(-40,0,10),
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



