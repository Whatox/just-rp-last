--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_licenses/lua/entities/exam_computer/shared.lua <
    > Callstack: addons/system_licenses/lua/entities/exam_computer/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "exam pc"
ENT.Author = "maxon"
ENT.Spawnable = true
ENT.Category = "carlicense"

function ENT:SetupDataTables()
    self:NetworkVar("Entity", 0, "User")
    self:NetworkVar("Int", 0, "ExamStage")
end
