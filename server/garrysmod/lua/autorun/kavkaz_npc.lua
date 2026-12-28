--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/kavkaz_npc.lua <
    > Callstack:  <
]]

//kavkaz

local Category = "Other"

local NPC = 
{   
	Name = "Shamil", 
    Class = "npc_citizen",
	KeyValues = { SquadName = "KavkazTeam", Numgrenades = 5, citizentype = 4 },
		Weapons = { "weapon_smg1" },
    Model = "models/player/kavkaz.mdl", 
    Health = "1000", 
	Category = Category
}
                               
list.Set( "NPC", "npc_kavkaz_ally", NPC )

local Category = "Other"

local NPC = 
{   
	Name = "Shamil Jihad", 
    Class = "npc_combine_s",
	Weapons = { "weapon_smg1" },
    Model = "models/player/kavkaz.mdl", 
    Health = "1000", 
	Category = Category
}
                               
list.Set( "NPC", "npc_kavkaz_hostile", NPC )
