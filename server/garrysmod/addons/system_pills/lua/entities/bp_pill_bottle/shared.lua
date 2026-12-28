--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/entities/bp_pill_bottle/shared.lua <
    > Callstack: addons/system_pills/lua/entities/bp_pill_bottle/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "bp_base"

ENT.PrintName = "Pill Bottle"
ENT.Spawnable = false
ENT.Category = "Blue's Pharmaceuticals"

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RecipeID")
	self:NetworkVar("Int", 1, "UsesLeft")
end

rp.inv.Wl['bp_pill_bottle'] = 'Pill Bottle'
