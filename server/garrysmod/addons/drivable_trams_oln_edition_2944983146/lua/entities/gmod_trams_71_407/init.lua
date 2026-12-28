


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.DoorOpenSound = Sound("trams/misc/door-ktm.wav")
ENT.DoorCloseSound = Sound("trams/misc/door-ktm.wav")//на шобы ты видел

ENT.Doors = {
	[1] = {
		pos = Vector(300,57,-85),
		ang = Angle(0, 2, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-407/71_407door_prav.mdl",
                IsDriver = true,
	},
	[2] = {
		pos = Vector(269,58,-85),
		ang = Angle(0, 2, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-407/71_407door_lev.mdl",
                IsDriver = true,
	},
	
	[3] = {
		pos = Vector(5.6, 60,-85),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-407/71_407door_prav.mdl",
	},

        [4] = {
		pos = Vector(-26.2, 60,-85),
		ang = Angle(0, 0, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-407/71_407door_lev.mdl",
	},

        [5] = {
		pos = Vector(-299.5, 58.6,-85),
		ang = Angle(0, -2.5, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-407/71_407door_prav.mdl",
	},
	
	[6] = {
		pos = Vector(-331.2, 57.3,-85),
		ang = Angle(0, -2, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/71-407/71_407door_lev.mdl",
	},
}


--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "UTM",
		Name = "71-407",
	}

	-- Set model and initialize
	self:SetModel("models/drivtrams/71-407/71-407.mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(300,0,-40))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(235,-39,-55),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(165,-39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(115.2,-39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(195,39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(235,39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(152,39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(112,39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(87,-42,-78.6),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(87,43,-78.6),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(35,43,-78.6),Angle(0,0,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-55,43,-78.6),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-105,42,-78.6),Angle(0,0,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-105,-42,-78.6),Angle(0,0,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-160,39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-160,-39,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-205,39.5,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-205,-38,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-250,38.5,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-290,38.5,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-340,38,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-290,38.5,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-205,-18,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-255,-38,-55))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(-255,-18,-55))

	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector(178,0,-88),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-205,0,-88),Angle(0,0,0),false,"tatra")
	
	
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



