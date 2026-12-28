--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/effects/drone_sparks.lua <
    > Callstack:  <
]]

AddCSLuaFile()

function EFFECT:Init(data)
	self.Start = data:GetOrigin()
	self.Ang = data:GetAngles()

	self.Emitter = ParticleEmitter(self.Start)
	
	--for i = 1, 10 do
		local p = self.Emitter:Add("particle/smokesprites_000" .. math.random(1, 9), self.Start)

		p:SetDieTime(math.Rand(1.5, 2))
		p:SetStartAlpha(55)
		p:SetEndAlpha(0)
		p:SetStartSize(10)
		p:SetEndSize(60)
		p:SetRoll(math.Rand(-2, 2))
		p:SetRollDelta(math.Rand(-2, 2))

		p:SetVelocity(Vector(math.random(-20, 20), math.random(-10, 10), 80))
		p:SetGravity(Vector(0, 0, -15))
		p:SetColor(0, 0, 0)
	--end
	
	self.Emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end






