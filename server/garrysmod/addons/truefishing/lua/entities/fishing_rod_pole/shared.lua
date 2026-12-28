--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/truefishing/lua/entities/fishing_rod_pole/shared.lua <
    > Callstack: addons/truefishing/lua/entities/fishing_rod_pole/cl_init.lua:2 <
]]



ENT.Type 			= "anim"
ENT.Base 			= "base_anim"
ENT.PrintName		= "Fishing Rod Pole"
ENT.Author			= "Tomasas"

function ENT:SetupDataTables()
	self:DTVar("Entity", 0, "Player")
	self:DTVar("Entity", 1, "Hook")
end



