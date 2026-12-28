--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/slavic_father_pm-npc.lua <
    > Callstack:  <
]]

player_manager.AddValidModel( "Grigopnik", "models/Majka/Half-Life_2/Slavic_Father_PM.mdl" )
player_manager.AddValidHands( "Grigopnik", "models/Majka/Half-Life_2/Slavic_Father_c_arms.mdl", 0, "00000000" )


local Category = "Grigopnik"

local NPC = {	Name = "Slavic Father - Ally",
				Class = "npc_citizen",
				Model = "models/Majka/Half-Life_2/Slavic_Father_ally.mdl",
				Health = "100",
				KeyValues = { citizentype = 4 },
				Weapons = { "weapon_smg1", "weapon_ar2", "weapon_shotgun" },//weapon_pistol 
				Category = Category }
				

list.Set( "NPC", "Slavic_Father_Ally", NPC ) // materials/vgui/entities


local Category = "Grigopnik"

local NPC = {	Name = "Slavic Father - Enemy",
				Class = "npc_combine_s",
				Model = "models/Majka/Half-Life_2/Slavic_Father_enemy.mdl",
				Health = "100",
				Weapons = { "weapon_smg1", "weapon_ar2", "weapon_shotgun" }, //weapon_pistol or weapon_stunstick
				Category = Category }

list.Set( "NPC", "Slavic_Father_Enemy", NPC ) // materials/vgui/entities
