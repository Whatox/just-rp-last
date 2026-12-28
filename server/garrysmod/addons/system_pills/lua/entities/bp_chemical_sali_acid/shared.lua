--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/entities/bp_chemical_sali_acid/shared.lua <
    > Callstack: addons/system_pills/lua/entities/bp_chemical_sali_acid/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "bp_base"

ENT.PrintName = "Salicylic Acid"
ENT.Spawnable = true
ENT.Category = "Blue's Pharmaceuticals"

ENT.RenderGroup = RENDERGROUP_BOTH

ENT.ChemicalID = 2


function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "LiquidAmount")
end
