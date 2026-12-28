--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/entities/bp_bunsen_burner/shared.lua <
    > Callstack: addons/system_pills/lua/entities/bp_bunsen_burner/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "bp_base"

ENT.PrintName = "Bunsen Burner"
ENT.Spawnable = true
ENT.Category = "Blue's Pharmaceuticals"

ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Entity", 0, "ConnectedBeaker")
	self:NetworkVar("Float", 0, "BurnCookTime")
	self:NetworkVar("Float", 1, "BurnStartTime")
	self:NetworkVar("Float", 2, "MixAmount")
	self:NetworkVar("Entity", 1, "owning_ent")
end
