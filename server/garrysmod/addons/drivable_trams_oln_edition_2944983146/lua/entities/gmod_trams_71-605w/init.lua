


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

//267.500000 -48.250000 -4.531250

ENT.DoorOpenSound = Sound("trams/misc/door-ktm.wav")
ENT.DoorCloseSound = Sound("trams/misc/door-ktm.wav")

ENT.Doors = {
	[1] = {
		pos = Vector(267, 51, -3),
		ang = Angle(0, -87, 0),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/ktm-dver.mdl",
		IsDriver = true,
	},
}
ENT.DisabledAnnouncer = true
--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "UKVZ",
		Name = "71-605 Service",
	}

	-- Set model and initialize
	self:SetModel("models/metrostroi/KTM-5_worker/ktm-5_work.mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(297,14,-10))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(212,45,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(173,45,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(132,45,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(142,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(174,-34,-26))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(222,-34,-26),Angle(0,180,0))

	
	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector( 170,0,-70),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-184,0,-75),Angle(0,0,0),false,"tatra")
	
	-- Create joins
	self.FrontJoin = self:CreateJoin(Vector(340,0,-63),false)
	self.RearJoin = self:CreateJoin(Vector(-340,0,-70),true)
	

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
	local join = ents.Create("prop_physics")
	join:SetModel("models/metrostroi/tatra_t3/tatra_join.mdl")
	join:SetPos(self:LocalToWorld(pos))
	join:SetAngles(self:GetAngles() + ang)
	join:Spawn()
	join:SetOwner(self:GetOwner())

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



