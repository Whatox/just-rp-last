--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/entities/bp_pill_press/shared.lua <
    > Callstack: addons/system_pills/lua/entities/bp_pill_press/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Pill Press"
ENT.Spawnable = true
ENT.Category = "Blue's Pharmaceuticals"

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RecipeID")
	self:NetworkVar("Float", 1, "PressedAmount")
	self:NetworkVar("Int", 1, "AnimationAngle")
	self:NetworkVar("Entity", 1, "owning_ent")
end
