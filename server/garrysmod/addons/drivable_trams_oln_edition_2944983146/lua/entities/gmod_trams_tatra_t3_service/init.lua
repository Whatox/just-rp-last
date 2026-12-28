


AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.DoorOpenSound = Sound("trams/misc/door_t3su-1.wav")
ENT.DoorCloseSound = Sound("trams/misc/door_t3su-2.wav")//на шобы ты видел

ENT.Doors = {
	[1] = {
                pos = Vector(273, 51, -25),
		ang = Angle(0, 280, 0),
                size = Vector(0.9,0.9,1),
		openinst = "open",
		closeinst = "close",
		model = "models/drivtrams/other/tatra_doors.mdl",
		IsDriver = true,
	},
}

--------------------------------------------------------------------------------
function ENT:Initialize()
	-- Defined train information
	self.SubwayTrain = {
		Type = "Tatra",
		Name = "CHKD",
	}

	-- Set model and initialize
	self:SetModel("models/drivtrams/tatra_t3_service/tatra_t3_service(vrb).mdl")
	self.BaseClass.Initialize(self)
	self:SetPos(self:GetPos() + Vector(0,0,140))
	
	-- Create seat entities
	self.DriverSeat = self:CreateSeat("driver",Vector(300,11,-31))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(222,-43,-33),Angle(0,180,0))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(222,43,-33))
	self.PassengerSeat = self:CreateSeat("passenger",Vector(188,43,-33))
	
	-- Create bogeys
	self.FrontBogey = self:CreateBogey(Vector(175,0,-65),Angle(0,180,0),true,"tatra")
	self.RearBogey  = self:CreateBogey(Vector(-145,0,-65),Angle(0,0,0),false,"tatra")
	
	-- Create joins
	self.FrontJoin = self:CreateJoin(Vector(350,0,-62),false)
	
	-- Initialize key mapping
	self.KeyMap = {
		[KEY_W] = "Drive",
		[KEY_S] = "Brake",
		[KEY_R] = "Reverse"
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



