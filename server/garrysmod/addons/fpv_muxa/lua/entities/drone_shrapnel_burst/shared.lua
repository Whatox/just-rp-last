--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/entities/drone_shrapnel_burst/shared.lua <
    > Callstack:  <
]]


ENT.Type="anim"

ENT.PrintName		= "Small Shrapnel Explosion"
ENT.Author			= "Jackarunda"

ENT.Spawnable			= false
ENT.AdminSpawnable		= false

if(CLIENT)then
	killicon.Add("ent_jack_fragsplosion","vgui/killicons/ent_jack_fraggrenade_KI",Color(255,255,255,255))
end
