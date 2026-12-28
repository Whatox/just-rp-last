--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/entities/dex_memorial/shared.lua <
    > Callstack: addons/dex_serialkiller/lua/entities/dex_memorial/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = DEX_LANG.Get("memorial")
ENT.Category = "Dex's Addons"
ENT.Author = "Odinzz"
ENT.Spawnable = false
ENT.AdminSpawnable = true

function ENT:SetupDataTables()
    self:NetworkVar("String", 0, "VictimName")
    self:NetworkVar("String", 1, "VictimModel")
end
