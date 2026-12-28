--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_towtruckdriverjob/lua/entities/npc_indicator/cl_init.lua <
    > Callstack:  <
]]



include("shared.lua")


function ENT:Initialize()
	self.Spin=0
end

function ENT:Draw()

		local realPos=self.Entity:GetPos()
		self.Spin=self.Spin+1
		self.Entity:SetAngles(Angle(0,self.Spin,0))
		 
		self.Entity:SetColor(Color(255,255,255,255))
		self.Entity:DrawModel()

end

