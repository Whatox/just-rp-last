AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

function ENT:Initialize()
    self:SetModel("models/Humans/Group01/male_02.mdl")
    self:SetHullType(HULL_HUMAN)
    self:SetHullSizeNormal()
    self:SetNPCState(NPC_STATE_SCRIPT)
    self:SetSolid(SOLID_BBOX)
    self:SetUseType(SIMPLE_USE)
    self:SetMaxYawSpeed(0)
    self:CapabilitiesAdd(CAP_MOVE_GROUND)
end

function ENT:Use(ply)
    if not IsValid(ply) then return end
    net.Start("licenses.numbers")
    net.Send(ply)
end
