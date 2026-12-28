--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/mj_dbd_myers_lua.lua <
    > Callstack:  <
]]

player_manager.AddValidModel( "Michael Myers (The Shape)", 				"models/players/mj_dbd_myers.mdl" )
list.Set( "PlayerOptionsModel",  "Michael Myers (The Shape)",				"models/players/mj_dbd_myers.mdl" )
player_manager.AddValidHands(	"Michael Myers (The Shape)", "models/players/mj_dbd_myers_vm.mdl", 0, "00000000" )

local Category = "Dead by Daylight" 

local NPC =
{
	Name = "Michael Myers (The Shape) - Friendly",
	Class = "npc_citizen",
	Health = "100",
	KeyValues = { citizentype = 4 },
	Model = "models/players/mj_dbd_myers.mdl",
	Category = Category
}

list.Set( "NPC", "myers_ally", NPC )
