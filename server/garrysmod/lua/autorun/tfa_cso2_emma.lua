--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/tfa_cso2_emma.lua <
    > Callstack:  <
]]

if SERVER then
	AddCSLuaFile()
end

player_manager.AddValidModel("TFA-CSO2-Emma", "models/player/tfa_cso2/ct_emma.mdl")
player_manager.AddValidHands("TFA-CSO2-Emma", "models/weapons/tfa_cso2/arms/ct_emma.mdl", 0, "0000")

local BGT = {
	["TFA-CSO2-Emma"] = {
	[2] = {
		["key"] = 1,
		[0] = 0,
		[1] = 1,
		[2] = 1
	}
}
}

hook.Add("PlayerSpawn","Manage_Hands_BGT_CSO2_Emma", function(ply)
	timer.Simple(0, function()
		if not IsValid(ply) then return end
		local hands = ply:GetHands()
		if not IsValid(hands) then return end
		local pm = player_manager.TranslateToPlayerModelName( ply:GetModel() )
		if BGT[pm] then
			local t = BGT[pm]
			for k,v in pairs(t) do
				local bg = ply:GetBodygroup( k )
				hands:SetBodygroup( v.key, v[bg or 0] or 0)
			end
		end
	end)
end)
