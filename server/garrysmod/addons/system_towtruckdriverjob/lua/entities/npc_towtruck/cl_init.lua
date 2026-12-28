--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_towtruckdriverjob/lua/entities/npc_towtruck/cl_init.lua <
    > Callstack:  <
]]

include( "shared.lua" )

local color_white = ui.col.White:Copy()
local color_black = ui.col.Black:Copy()

local complex_off = Vector(0, 0, 9)
local simple_off = Vector(0, 0, 75)
local RNDX = RNDX or include("autorun/client/rndx.lua")
local mat_logo = Material("cloud/hud/logo_cloud.png", "noclamp smooth")
local mat_head = Material("cloud/other/over.png", "noclamp smooth")
local color_line = Color(100, 100, 100, 150)
local ang = Angle(0, 90, 90)
function ENT:Draw()
	self:DrawModel()

	local bone = self:LookupBone('ValveBiped.Bip01_Head1')
	if bone then
		pos = self:GetBonePosition(bone) + complex_off
	else
		pos = self:GetPos() + simple_off
	end

	ang.y = (LocalPlayer():EyeAngles().y - 90)

	local inView, dist = self:InDistance(150000)

	if (not inView) then return end

	local alpha = 255 - (dist/590)
	color_white.a = alpha
	color_black.a = alpha

	local x = math.sin(CurTime() * math.pi) * 30
	
	local Ang = self:GetAngles()
	local AngEyes = LocalPlayer():EyeAngles()

    if rp and rp.cui and rp.cui.overheadPos then rp.cui.overheadPos(pos, "Начальник", 'Нажми "E", чтобы взаимодействовать') end
end


