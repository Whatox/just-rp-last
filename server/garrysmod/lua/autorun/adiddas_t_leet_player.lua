--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/adiddas_t_leet_player.lua <
    > Callstack:  <
]]

local function AddPlayerModel( name, model )

    list.Set( "PlayerOptionsModel", name, model )
    player_manager.AddValidModel( name, model )
    player_manager.AddValidHands( "adidas_Leet_Enhanced", "models/weapons/c_arms_cstrike.mdl", 0, "00000000" )	
end
AddPlayerModel( "adidas_Leet_Enhanced", "models/adidas/terror_leet_player.mdl" )
list.Set( "PlayerOptionsAnimations", "adidas_Leet_Enhanced", { "idle_knife" } )

