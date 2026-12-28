


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.Doors = {
	[1] = {
		pos = Vector(304, 48, -15),
		ang = Angle(0, -76, 0),
		size = Vector(1,1,1.15),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/tatra_doors.mdl",
		IsDriver = true,
	},
	[2] = {
		pos = Vector(2, 58, -15),
		ang = Angle(0, -90, 0),
		openinst = "open",
		closeinst = "close",
		size = Vector(1,1.2,1.15),
		model = "models/drivtrams/other/tatra_doors.mdl",
	},
	[3] = {
		pos = Vector(-307, 48, -15),
		ang = Angle(0, -105, 0),
		size = Vector(1,1.2,1.15),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/tatra_doors.mdl",
	},
}

--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "Tatra",
		Name = "LM-68M",
	}

	-- Set model and initialize
	self:SetModel("models/metrostroi/LM-68M/lm-68m.mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(325,8,-30))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(162,40,-35),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(153,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(120,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(82,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(47,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(11,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-23,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-63,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-93,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(113,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(187,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(72,-41,-35),Angle(0,90,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(242,-41,-35),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-133,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-173,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-213,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-253,40,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-353,0,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-78,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-118,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-153,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-193,-41,-35))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-233,-41,-35))
	
	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector( 183,0,-75),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-183,0,-75),Angle(0,0,0),false,"tatra")
	
	-- Create joins
	self.FrontJoin = self:CreateJoin(Vector(375,0,-70),false)
	self.RearJoin = self:CreateJoin(Vector(-380,0,-70),true)
	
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



