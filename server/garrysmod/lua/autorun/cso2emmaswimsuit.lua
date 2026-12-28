--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/cso2emmaswimsuit.lua <
    > Callstack:  <
]]

player_manager.AddValidModel( "CSO2Emmaswimsuit", "models/cso2/pm/emmaswimsuitpm.mdl" )

list.Set( "PlayerOptionsModel", "CSO2Emmaswimsuit", "models/cso2/pm/emmaswimsuitpm.mdl" )

player_manager.AddValidModel( "CSO2Emmaswimsuit2", "models/cso2/pm/emmaswimsuitpm2.mdl" )

list.Set( "PlayerOptionsModel", "CSO2Emmaswimsuit2", "models/cso2/pm/emmaswimsuitpm2.mdl" )

player_manager.AddValidHands( "CSO2Emmaswimsuit", "models/cso2/pm/emmaswimsuithand.mdl", 0, "0" )

player_manager.AddValidHands( "CSO2Emmaswimsuit2", "models/cso2/pm/emmaswimsuithand.mdl", 0, "0" )


--Add NPC
local Category = "Counter-Strike:Online 2"

--Friendly NPC
local NPC = 
{
    Name = "Emma[Swimsuit] - Friendly",
    Class = "npc_citizen",
	Model = "models/cso2/npc/emmaswimsuitnpcf.mdl",
	Health = "100",
	KeyValues = { citizentype = 4 },
	Category = Category
}
list.Set( "NPC", "emmaswimsuitnpcf", NPC )

--Hostile NPC
local NPC = 
{
    Name = "Emma[Swimsuit] - Hostile",
	Class = "npc_combine_s",
	Model = "models/cso2/npc/emmaswimsuitnpch.mdl",
	Health = "100",
	Category = Category
}
list.Set( "NPC", "emmaswimsuitnpch", NPC )

--Friendly NPC
local NPC = 
{
    Name = "Emma[Swimsuit] - Friendly2",
    Class = "npc_citizen",
	Model = "models/cso2/npc/emmaswimsuitnpcf2.mdl",
	Health = "100",
	KeyValues = { citizentype = 4 },
	Category = Category
}
list.Set( "NPC", "emmaswimsuitnpcf2", NPC )

--Hostile NPC
local NPC = 
{
    Name = "Emma[Swimsuit] - Hostile2",
	Class = "npc_combine_s",
	Model = "models/cso2/npc/emmaswimsuitnpch2.mdl",
	Health = "100",
	Category = Category
}
list.Set( "NPC", "emmaswimsuitnpch2", NPC )
