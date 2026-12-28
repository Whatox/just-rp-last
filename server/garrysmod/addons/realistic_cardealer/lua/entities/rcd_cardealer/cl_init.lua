--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/realistic_cardealer/lua/entities/rcd_cardealer/cl_init.lua <
    > Callstack:  <
]]

include("shared.lua")

local RNDX = RNDX or include("autorun/client/rndx.lua")
local mat_logo = Material("cloud/hud/logo_cloud.png", "noclamp smooth")
local mat_head = Material("cloud/other/over.png", "noclamp smooth")
local color_line = Color(100, 100, 100, 150)

function ENT:Draw()
    self:DrawModel()

    local dist = LocalPlayer():GetPos():DistToSqr(self:GetPos())
    if dist >= 250000 then return end

    local AngEyes = LocalPlayer():EyeAngles()
    local Pos = self:GetPos() + self:GetUp() * 80 

    local npcName = self:GetNWString("rcd_npc_name", "Продавец машин")

    if rp and rp.cui and rp.cui.overheadPos then rp.cui.overheadPos(Pos, npcName, 'Нажми "E", чтобы взаимодействовать') end
end
