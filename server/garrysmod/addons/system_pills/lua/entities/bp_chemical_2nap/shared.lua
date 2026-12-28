--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/entities/bp_chemical_2nap/shared.lua <
    > Callstack: addons/system_pills/lua/entities/bp_chemical_2nap/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "bp_base"

ENT.PrintName = "2-Napththol"
ENT.Spawnable = true
ENT.Category = "Blue's Pharmaceuticals"

ENT.RenderGroup = RENDERGROUP_BOTH

ENT.ChemicalID = 6


function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "LiquidAmount")
end
