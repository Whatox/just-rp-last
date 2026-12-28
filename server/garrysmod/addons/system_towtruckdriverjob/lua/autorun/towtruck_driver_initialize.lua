--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_towtruckdriverjob/lua/autorun/towtruck_driver_initialize.lua <
    > Callstack:  <
]]

-- INITIALIZE SCRIPT
if SERVER then
	for k, v in pairs( file.Find( "ch_tow_truck/server/*.lua", "LUA" ) ) do
		include( "ch_tow_truck/server/" .. v )
		--print("server: ".. v)
	end
	
	for k, v in pairs( file.Find( "ch_tow_truck/client/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_tow_truck/client/" .. v )
		--print("cs client: ".. v)
	end
	
	for k, v in pairs( file.Find( "ch_tow_truck/shared/*.lua", "LUA" ) ) do
		include( "ch_tow_truck/shared/" .. v )
		--print("shared: ".. v)
	end
	
	for k, v in pairs( file.Find( "ch_tow_truck/shared/*.lua", "LUA" ) ) do
		AddCSLuaFile( "ch_tow_truck/shared/" .. v )
		--print("cs shared: ".. v)
	end
end

if CLIENT then
	for k, v in pairs( file.Find( "ch_tow_truck/client/*.lua", "LUA" ) ) do
		include( "ch_tow_truck/client/" .. v )
		--print("client: ".. v)
	end
	
	for k, v in pairs( file.Find( "ch_tow_truck/shared/*.lua", "LUA" ) ) do
		include( "ch_tow_truck/shared/" .. v )
		--print("shared client: ".. v)
	end
end
