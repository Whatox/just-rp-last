--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/entities/hb_nuclear_fission_rad_base.lua <
    > Callstack:  <
]]

AddCSLuaFile()

DEFINE_BASECLASS( "base_anim" )

--[[
This is a base for radiation/chemical damage entities.
--]]

ENT.Spawnable		            	 =  false
ENT.AdminSpawnable		             =  false     

ENT.PrintName		                 =  "Radiation"        
ENT.Author			                 =  ""      
ENT.Contact			                 =  ""    

ENT.HBOWNER                          =  nil             

function ENT:Initialize()
     if (SERVER) then
         self:SetModel("models/props_junk/watermelon01_chunk02c.mdl")
	     self:SetSolid( SOLID_NONE )
	     self:SetMoveType( MOVETYPE_NONE )
	     self:SetUseType( ONOFF_USE ) 
		 self.Bursts = 0
		 self.HBOWNER = self:GetVar("HBOWNER")
     end
end
function ENT:Think()
     if (SERVER) then
     if !self:IsValid() then return end
	 local pos = self:GetPos()
	 local dmg = DamageInfo()
	 dmg:SetDamage(self.DamageAmount)
	 dmg:SetDamageType(self.DamageType)
	 dmg:SetAttacker(self.HBOWNER)
	 for k, v in pairs(ents.FindInSphere(pos,self.DamageRadius)) do
         if v:IsPlayer() or v:IsNPC() then
		    v:TakeDamageInfo(dmg)
		 end
	 end
	 self.Bursts = self.Bursts + 1
	 if (self.Bursts >= self.Lifetime) then
	     self:Remove()
	 end
	 self:NextThink(CurTime() + self.DamageDelay)
	 return true
	 end
end

function ENT:Draw()
     return false
end
