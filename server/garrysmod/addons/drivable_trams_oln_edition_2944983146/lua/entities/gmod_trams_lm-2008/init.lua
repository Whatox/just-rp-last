


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.DoorOpenSound = Sound("trams/misc/door-ktm.wav")
ENT.DoorCloseSound = Sound("trams/misc/door-ktm.wav")//на шобы ты видел

ENT.Doors = {
	[1] = {
		pos = Vector(285.6, 59, -18.6),
		ang = Angle(0, -75, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-153/doors/71-153_1-1door.mdl",
		IsDriver = true,
	},
	[2] = {
		pos = Vector(65.3, 64, -19.6),
		ang = Angle(0, -90, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-153/doors/71-153_2doors.mdl",
	},
	
	[3] = {
		pos = Vector(-54.7, 64, -19.6),
		ang = Angle(0, -90, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-153/doors/71-153_2doors.mdl",
	},
	
	[4] = {
		pos = Vector(-289, 59, -18.6),
		ang = Angle(0, -105, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-153/doors/71-153_1-1door.mdl",
	},
}


--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "PTMZ",
		Name = "LM-2008",
	}

	-- Set model and initialize
	self:SetModel("models/drivtrams/71-153/lm-2008.mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(300,4,-28))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(250,-39.29,-36),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(203,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(196,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(166,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(159,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(127,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(120,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-139,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-136,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-177,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-143,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-214,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-218,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-253,41,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-257,-38,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(0,41,-60))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-41,41,-60))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-82,41,-60))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(203,15,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(166,15,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(127,15,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-177,15,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-214,15,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-253,15,-36))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(0,15,-60))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-41,15,-60))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-82,15,-60))
	
	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector( 183,0,-75),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-183,0,-75),Angle(0,0,0),false,"tatra")
	
	-- Create joins
	self.FrontJoin = self:CreateJoin(Vector(350,0,-73),false)
	self.RearJoin = self:CreateJoin(Vector(-360,0,-73),true)
	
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



