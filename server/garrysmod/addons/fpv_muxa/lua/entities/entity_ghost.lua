--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/entities/entity_ghost.lua <
    > Callstack:  <
]]

AddCSLuaFile()

ENT.Type = "anim"
ENT.Spawnable 	= false

function ENT:Draw()
	if SERVER then return end

	local ply = self:GetNWEntity("user")
	self.GetPlayerColor = function() if ply:IsValid() then return ply:GetPlayerColor() end end
 
	self:DrawModel()
end

function ENT:Initialize()
	if CLIENT then return end

	self:DrawShadow(false)
	self:PhysicsInit(SOLID_NONE)
	self:SetMoveType(MOVETYPE_NONE)
	self:SetSolid(SOLID_NONE)

	-- ✅ 嘗試啟用 idle 動畫
	local seq = self:LookupSequence("cidle_camera") -- 確保模型有這個序列 idle_all_01
	if seq and seq >= 0 then
		self:ResetSequence(seq)
		self:SetSequence(seq)
		self:SetPlaybackRate(1)
		self:SetCycle(0)
		print("[Ghost] Idle sequence applied.")
	else
		print("[Ghost] No idle sequence found for model: " .. self:GetModel())
	end
end

function ENT:OnTakeDamage(dmg)
	if CLIENT then return end

	local ply = self:GetNWEntity("user")
	if ply:IsValid() then 
		ply:SetHealth(ply:Health() - dmg:GetDamage())
		if ply:Health() <= 0 then
			ply:GodDisable()
			ply:TakeDamageInfo(dmg)
		end
	end
end

function ENT:Think()
	if CLIENT then return end

	local ply = self:GetNWEntity("user")

	if (not IsValid(ply)) or (not ply:Alive()) or not ply:GetNetVar("kamikaze_") or (not IsValid(ply:GetNetVar("kamikaze_"))) then
		self:Remove()
		return
	end

	self:SetSequence(self:GetSequence())
	self:FrameAdvance(FrameTime())

	self:NextThink(CurTime())
	return true
end

