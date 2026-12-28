-- "addons\\ui_motd\\lua\\battlefront-ui\\config\\cl_config.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--[[
Server Name: ◄ WW2RP | ДНИ ОККУПАЦИИ ►
Server IP:   62.122.215.144:27015
File Path:   addons/ui_motd/lua/battlefront-ui/config/cl_config.lua
		 __        __              __             ____     _                ____                __             __         
   _____/ /_____  / /__  ____     / /_  __  __   / __/____(_)__  ____  ____/ / /_  __     _____/ /____  ____ _/ /__  _____
  / ___/ __/ __ \/ / _ \/ __ \   / __ \/ / / /  / /_/ ___/ / _ \/ __ \/ __  / / / / /    / ___/ __/ _ \/ __ `/ / _ \/ ___/
 (__  ) /_/ /_/ / /  __/ / / /  / /_/ / /_/ /  / __/ /  / /  __/ / / / /_/ / / /_/ /    (__  ) /_/  __/ /_/ / /  __/ /    
/____/\__/\____/_/\___/_/ /_/  /_.___/\__, /  /_/ /_/  /_/\___/_/ /_/\__,_/_/\__, /____/____/\__/\___/\__,_/_/\___/_/     
                                     /____/                                 /____/_____/                                  
--]]


-- Category registration, for the OPTIONS menu. You can change the icons if you wish, or the names for your own language. Do not edit the id.
bfUI.registerCategory( 
	{
		id = "general configuration",
		name = "GENERAL",
		image = Material( "bfui/cogwheel.png", "mips smooth" )
	}
)

bfUI.registerCategory( 
	{ 
		id = "appearance", 
		name = "APPEARANCE",
		image = Material( "bfui/avatar.png", "mips smooth" )
	}
)

-- Defines the key to use to open Battlefront UI
bfUI.registerUneditableConfig(
	{
		id = "menu_key",
		value = KEY_F1  --  Use a key from the KEY enumeration (https://wiki.garrysmod.com/page/Enums/KEY)
	}
)

 -- Disables material background image and uses main_color client configuration
bfUI.registerUneditableConfig( 
	{
		id = "background_material_disabled",
		value = false
	}
)

-- Material background path, make sure you FastDL/Workshop it. The default one doesn't require it as I provided content already. :)
bfUI.registerUneditableConfig( 
	{
		id = "background_material", 
		-- фон сервера: собирается из cl_bg_part*.lua (если не вышло — обычный poster.png)
		value = ( function()
			local parts = bfUI.bgParts
			if parts and util.Base64Decode then
				local b64 = ""
				for i = 1, bfUI.bgPartCount or #parts do b64 = b64 .. ( parts[ i ] or "" ) end
				local data = util.Base64Decode( b64 )
				if data then
					file.CreateDir( "just_motd" )
					if file.Size( "just_motd/bg.jpg", "DATA" ) ~= #data then file.Write( "just_motd/bg.jpg", data ) end
					local m = Material( "data/just_motd/bg.jpg" )
					if m and not m:IsError() then return m end
				end
			end
			return Material( "volver_scripts/poster.png" )
		end )()
	} 
)

-- Forces element button titles to be in UPPERCASE or not
bfUI.registerUneditableConfig( 
	{
		id = "element_title_force_uppercase",
		value = true
	}
)

-- Enforces the ability to set clientside customization
bfUI.registerUneditableConfig( 
	{
		id = "can_edit_clientside_settings",
		value = true
	}
)

-- Clientside configurations. These are the things that the Client can modify in the OPTIONS menu.

-- Whether the avatar image is displayed at the top left.
bfUI.registerClientConfig(
	{
		id = "show_avatar", 
		value = true, 
		description = "Whether avatar should be displayed",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Display avatars" 
		} 
	}
)

-- The theme's primary colour, that will dictate the button colours also.
bfUI.registerClientConfig(
	{
		id = "main_color", 
		value = Color( 230, 230, 230 ), 
		description = "The theme's primary colour",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Theme primary color" 
		} 
	}
)

-- The theme's secondary color, for example when you hover over a button.
bfUI.registerClientConfig(
	{
		id = "secondary_color", 
		value = Color( 255, 200, 0 ), 
		description = "The theme's secondary colour",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Theme secondary color" 
		} 
	}
)

-- The theme's background gradient colour. It's displayed when the image is out of your view, or you have the background disabled.
bfUI.registerClientConfig(
	{
		id = "gradient_color", 
		value = Color( 25, 25, 25 ), 
		description = "The theme's gradient colour",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Theme gradient color" 
		} 
	}
)

-- The fade time with animations.
bfUI.registerClientConfig(
	{
		id = "fade_time", 
		value = 0.5, 
		description = "Fade time for animations within the menu",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Fade time (general)" 
		} 
	}
)

-- The fade time with animations, but only when you press a section/element.
bfUI.registerClientConfig(
	{
		id = "element_pressed_fade_time", 
		value = 0.5, 
		description = "Fade time for when you press an element button",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Fade time (section click)" 
		} 
	}
)

-- The primary font used within the module.
bfUI.registerClientConfig(
	{
		id = "font", 
		value = "Futura ICG", 
		description = "The primary font",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Primary font" 
		},

		-- Do not edit this
		callback = function()
			hook.Call( "loadFonts" )
		end
	}
)

-- The secondary font used within the module.
bfUI.registerClientConfig(
	{
		id = "font_secondary", 
		value = "Roboto Condensed", 
		description = "The secondary font",

		-- Extra information
		data = { 
			category = "appearance", 
			niceName = "Secondary font" 
		},

		-- Do not edit this
		callback = function()
			hook.Call( "loadFonts" )
		end
	}
)

--[[ 
	As the description states, Whether to ask to close the frame when you press the close button. Using true will mean yes, and false will make it so it disappears
	without a prompt. Please note that when you use the hotkey, there will never be a prompt.
]]
bfUI.registerClientConfig(
	{
		id = "ask_on_close",
		value = false, -- «ИГРАТЬ» сразу закрывает меню (настроек больше нет)
		description = "Whether to ask to close the frame when you press the close button",

		-- Extra information
		data = { 
			category = "general configuration", 
			niceName = "Show prompt on quit" 
		} 
	}
)

-- This decides whether Battlefront UI will open when a player joins the server, for example like a Message of the Day.
bfUI.registerClientConfig(
	{
		id = "auto_open_on_join", 
		value = true, 
		description = "Whether Battlefront UI should auto-open on join",

		-- Extra information
		data = { 
			category = "general configuration", 
			niceName = "Open on initial join" 
		} 
	}
)

bfUI.registerElement( "ГЛАВНАЯ", {
	-- размытая панель: обзор, онлайн, соц. сети, правила (cl_main_tab.lua)
	callback = function( panel ) if bfUI.buildMain then bfUI.buildMain( panel ) end end,

	-- Currency is global, you only have to define it once.
	currency = {
		{
			--image = Material( "ww2rp_ui/money_ui.png" ),
			-- image = Material( "bfui/creditcard.png" ),
			darkrp = true,
			--pointshop = true,
		},
		--[[
		{
			image = Material( "bfui/creditcard.png" ),
			pointshop = true,
		},
		]]
	}
})

--[[
bfUI.registerElement( "ВКОНТАКТЕ", {
	showURL = "https://vk.com/muxosranskrp"
}) ]]

bfUI.registerElement( " НА СЕРВЕРЕ", {
	--customCheck = function( client, panel ) return client:IsAdmin() or client:IsSuperAdmin() end,

	headerMessage = "This list shows the current online Staff members, contact them if you have any issues.",
	staff = {
		[ "superadmin" ] = {
			name = "Developer",
			color = Color( 235, 51, 51 ),
		},
		[ "root" ] = {
			name = "Root",
			color = Color( 152, 46, 255 ),
		},
		[ "globaladmin" ] = {
			name = "Global Admin",
			color = Color( 28, 255, 29 ),
		},
		[ "supadmin" ] = {
			name = "Sup Admin",
			color = Color( 28, 255, 29 ),
		},
		[ "headadmin" ] = {
			name = "Head Admin",
			color = Color( 28, 255, 29 ),
		},
		[ "administrator" ] = {
			name = "Admin",
			color = Color( 28, 255, 29 ),
		},
		[ "moderator" ] = {
			name = "Moderator",
			color = Color( 37, 71, 172 ),
		},		
		[ "vip" ] = {
			name = "VIP",
			color = Color( 255, 200, 0 ),
		},
		
	}
})

--[[
	Servers element:
	You can register new servers by adding a new entry to the servers table, the design is like so:

	[ "Server Name" ] = {
		icon = Material( "my/path/to/icon.png" ),
		ip = "x.x.x.x", -- Server IP is important, it's used to connect to the server.
		desc = "Description of the server.",
		joinText = "JOIN THE SERVER", -- Replacement text for the join button.
	}
]]
/*
bfUI.registerElement( "SERVERS", {
	servers = {
		[ "Clone Wars" ] = {
			icon = Material( "bfui/server_icon3.png" ),
			ip = "66.70.165.246",
			desc = "CWRP - This One",

			joinText = "JOIN"
		}
	}
})
*/

bfUI.registerElement( "КОНТЕНТ", {
	-- This dictates whether a website should load here.
	showURL = "https://steamcommunity.com/sharedfiles/filedetails/?id=3083270510" -- коллекция сервера
})


	-- This shows a donation page URL which you can uncomment and set your own URL for.



-- вкладка настроек убрана
-- bfUI.registerElement( "ДРУГОЕ", { options = true } )