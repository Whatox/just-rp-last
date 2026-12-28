--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/entities/hb_nuclear_fizzion_rad.lua <
    > Callstack:  <
]]

AddCSLuaFile()

DEFINE_BASECLASS( "hb_nuclear_fission_rad_base" )


ENT.Spawnable		            	 =  false
ENT.AdminSpawnable		             =  false     

ENT.PrintName		                 =  "Radiation"        
ENT.Author			                 =  ""      
ENT.Contact			                 =  ""      

ENT.HBOWNER                          =  nil            
ENT.DAMAGE_MUL = 1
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
	 dmg:SetDamage(math.random(1,2)*self.DAMAGE_MUL)
	 dmg:SetDamageType(DMG_RADIATION)
	 dmg:SetAttacker(self.HBOWNER)
	 for k, v in pairs(ents.FindInSphere(pos,400)) do
         if v:IsPlayer() or v:IsNPC() then
		    v:EmitSound("player/geiger3.wav", 100, 100)
		    v:TakeDamageInfo(dmg)
		    timer.Simple(math.random(), function()
		   	v:EmitSound("player/geiger2.wav", 100, 100)
			if !v:IsNPC() then
				v:ConCommand("Rad")
			end
		    end)
		 end
	 end
	 self.Bursts = self.Bursts + 1
	 if (self.Bursts >= 30) then
	     self:Remove()
	 end
	 self:NextThink(CurTime() + (math.random() + 1))
	 return true
	 end
end

function ENT:Draw()
     return false
end
