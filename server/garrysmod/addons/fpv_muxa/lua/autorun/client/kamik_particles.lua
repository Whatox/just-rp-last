--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/autorun/client/kamik_particles.lua <
    > Callstack:  <
]]

AddCSLuaFile()
game.AddParticles( "particles/kamik_bomb.pcf") 

if CLIENT then
    killicon.Add("drone", "vgui/killicons/kamikaze_k", Color(255, 80, 0, 191))
	killicon.Add("drone_shrapnel_burst", "vgui/killicons/kamikaze_k", Color(255, 80, 0, 191))
	killicon.Add("kamikaze", "vgui/killicons/kamikaze_k", Color(255, 80, 0, 191))
end

