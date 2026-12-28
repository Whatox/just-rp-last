--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_motd/lua/battlefront-ui/cl_hooks.lua <
    > Callstack: addons/ui_motd/lua/autorun/battlefront-ui.lua:25
addons/ui_motd/lua/autorun/battlefront-ui.lua:37 <
]]

--[[
Server Name: ◄ WW2RP | ДНИ ОККУПАЦИИ ►
Server IP:   62.122.215.144:27015
File Path:   addons/ui_motd/lua/battlefront-ui/cl_hooks.lua
		 __        __              __             ____     _                ____                __             __         
   _____/ /_____  / /__  ____     / /_  __  __   / __/____(_)__  ____  ____/ / /_  __     _____/ /____  ____ _/ /__  _____
  / ___/ __/ __ \/ / _ \/ __ \   / __ \/ / / /  / /_/ ___/ / _ \/ __ \/ __  / / / / /    / ___/ __/ _ \/ __ `/ / _ \/ ___/
 (__  ) /_/ /_/ / /  __/ / / /  / /_/ / /_/ /  / __/ /  / /  __/ / / / /_/ / / /_/ /    (__  ) /_/  __/ /_/ / /  __/ /    
/____/\__/\____/_/\___/_/ /_/  /_.___/\__, /  /_/ /_/  /_/\___/_/ /_/\__,_/_/\__, /____/____/\__/\___/\__,_/_/\___/_/     
                                     /____/                                 /____/_____/                                  
--]]

hook.Add( "PlayerButtonUp", "bfUI_keybinds", function( player, buttonId )
	if not IsFirstTimePredicted() then return end
	if player ~= LocalPlayer() then return end
	if gui.IsGameUIVisible() then return end
	if player:IsTyping() then return end

    local chosenKey = bfUI.getUnEditableData( "menu_key", KEY_F6 )
    if buttonId ~= chosenKey then return end

    bfUI.toggleMenu()
end )

concommand.Add( "bfui_toggle", bfUI.toggleMenu )

if bfUI.getClientData( "auto_open_on_join", true ) then
    hook.Add( "InitPostEntity", "bfUI", bfUI.toggleMenu )
end
