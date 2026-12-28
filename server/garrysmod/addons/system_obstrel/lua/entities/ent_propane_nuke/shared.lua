--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_obstrel/lua/entities/ent_propane_nuke/shared.lua <
    > Callstack:  <
]]

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "hb_base_advanced_nuke"
ENT.PrintName = "Propane Payload"
ENT.Spawnable = true
ENT.Category = "My Nukes"

ENT.ExplosionRadius = 3500
ENT.SpecialRadius = 3500
ENT.ExplosionDamage = 10000
ENT.PhysForce = 10000
ENT.Effect = "explosion_huge_f"
ENT.ExplosionSound = "BaseExplosionEffect.Sound"

function ENT:Initialize()
    if SERVER then
        self:SetModel("models/props_junk/PropaneCanister001a.mdl")
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_NONE)
        self:SetNoDraw(true)


        self.HBOWNER = self
        if not self.IsPlayer then
            self.IsPlayer = function() return false end
        end

        self.Armed = true
        self.Exploded = false
    end
end

function ENT:Explode()
    if SERVER then
        if self.AlreadyExploded then return end
        self.AlreadyExploded = true
        self.Exploded = true

        self.HBOWNER = self

        local base = baseclass.Get("hb_base_advanced_nuke")
        if base and base.Explode then
            pcall(function() base.Explode(self) end)
        end

        timer.Simple(1, function() if IsValid(self) then self:Remove() end end)
    end
end

if CLIENT then
    function ENT:Draw() end
end

