--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/barney_pivozavr.lua <
    > Callstack:  <
]]

player_manager.AddValidModel( "barney (Pivozavr)", "models/addons/barney_pivozavr_pm.mdl" )
player_manager.AddValidHands( "barney (Pivozavr)", "models/addons/barney_pivozavr_pm_hand.mdl", 1, "00000000" )

local Category = "Humans + Resistance"

local NPC = { 	Name = "Barney (Pivozavr)", 
				Class = "npc_barney",
				Model = "models/addons/barney_pivozavr.mdl",
				Health = "100",
                                Category = Category,
				Weapons = { "weapon_smg1", "weapon_shotgun", "weapon_ar2" },
				KeyValues = { SquadName = "resistance" }    
}

list.Set( "NPC", "npc_barney_pivozavr", NPC )
