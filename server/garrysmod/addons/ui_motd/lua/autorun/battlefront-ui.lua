--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_motd/lua/autorun/battlefront-ui.lua <
    > Callstack:  <
]]

--[[
Server Name: ◄ WW2RP | ДНИ ОККУПАЦИИ ►
Server IP:   62.122.215.144:27015
File Path:   addons/ui_motd/lua/autorun/battlefront-ui.lua
		 __        __              __             ____     _                ____                __             __         
   _____/ /_____  / /__  ____     / /_  __  __   / __/____(_)__  ____  ____/ / /_  __     _____/ /____  ____ _/ /__  _____
  / ___/ __/ __ \/ / _ \/ __ \   / __ \/ / / /  / /_/ ___/ / _ \/ __ \/ __  / / / / /    / ___/ __/ _ \/ __ `/ / _ \/ ___/
 (__  ) /_/ /_/ / /  __/ / / /  / /_/ / /_/ /  / __/ /  / /  __/ / / / /_/ / / /_/ /    (__  ) /_/  __/ /_/ / /  __/ /    
/____/\__/\____/_/\___/_/ /_/  /_.___/\__, /  /_/ /_/  /_/\___/_/ /_/\__,_/_/\__, /____/____/\__/\___/\__,_/_/\___/_/     
                                     /____/                                 /____/_____/                                  
--]]

bfUI = bfUI or {}

local function findInFolder( currentFolder )
	currentFolder = currentFolder or rootFolder

	local files, folders = file.Find( currentFolder .. "*", "LUA" )

	for _, File in pairs( files ) do
		if SERVER and File:find( "sv_" ) then
			include( currentFolder .. File )
		elseif File:find( "cl_" ) then
			if SERVER then AddCSLuaFile( currentFolder .. File )
			else include( currentFolder .. File ) end
		elseif File:find( "sh_" ) then
			if SERVER then AddCSLuaFile( currentFolder .. File ) end
			include( currentFolder .. File )
		end
	end

	for _, folder in pairs( folders ) do
		findInFolder( currentFolder .. folder .. "/" )
	end
end

findInFolder( "battlefront-ui/" )

if SERVER then
	--resource.AddWorkshop( "1165844047" )
end


