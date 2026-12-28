





AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

ENT.AutomaticFrameAdvance = true 

function ENT:Initialize()
	self:SetModel(AAS.BodyGroupModel)
	self:PhysicsInit(SOLID_VPHYSICS)
	self:SetMoveType(MOVETYPE_VPHYSICS)
	self:SetSolid(SOLID_VPHYSICS)
	self:SetUseType(SIMPLE_USE)

	local AASPhys = self:GetPhysicsObject()
	if not IsValid(AASPhys) then return end 
	AASPhys:EnableMotion(false)
	AASPhys:Wake()
end

function ENT:Use(activator)
	if AAS.BlackListBodyGroup[team.GetName(activator:Team())] then activator:AASNotify(5, AAS.GetSentence("jobProblem")) return end

	activator.AASSpam = activator.AASSpam or CurTime()
    if activator.AASSpam > CurTime() then return end 
    activator.AASSpam = CurTime() + 1

	net.Start("AAS:Main")
		net.WriteUInt(4, 5)
	net.Send(activator)
end






