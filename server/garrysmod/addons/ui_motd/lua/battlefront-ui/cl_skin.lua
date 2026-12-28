--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_motd/lua/battlefront-ui/cl_skin.lua <
    > Callstack: addons/ui_motd/lua/autorun/battlefront-ui.lua:25
addons/ui_motd/lua/autorun/battlefront-ui.lua:37 <
]]

--[[
Server Name: ◄ WW2RP | ДНИ ОККУПАЦИИ ►
Server IP:   62.122.215.144:27015
File Path:   addons/ui_motd/lua/battlefront-ui/cl_skin.lua
		 __        __              __             ____     _                ____                __             __         
   _____/ /_____  / /__  ____     / /_  __  __   / __/____(_)__  ____  ____/ / /_  __     _____/ /____  ____ _/ /__  _____
  / ___/ __/ __ \/ / _ \/ __ \   / __ \/ / / /  / /_/ ___/ / _ \/ __ \/ __  / / / / /    / ___/ __/ _ \/ __ `/ / _ \/ ___/
 (__  ) /_/ /_/ / /  __/ / / /  / /_/ / /_/ /  / __/ /  / /  __/ / / / /_/ / / /_/ /    (__  ) /_/  __/ /_/ / /  __/ /    
/____/\__/\____/_/\___/_/ /_/  /_.___/\__, /  /_/ /_/  /_/\___/_/ /_/\__,_/_/\__, /____/____/\__/\___/\__,_/_/\___/_/     
                                     /____/                                 /____/_____/                                  
--]]

hook.Add( "loadFonts" , "fonts", function()
	local fontFace = bfUI.getClientData( "font", "FuturaBT-Book" )
	local secondaryFontFace = bfUI.getClientData( "font_secondary", "Roboto Condensed" )

	surface.CreateFont( "bfUIHuge-Secondary", {
		font = secondaryFontFace,
		size = 48,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUILarge", {
		font = fontFace,
		size = 32,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUILarge-Secondary", {
		font = secondaryFontFace,
		size = 32,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUIMediumLarge-Secondary", {
		font = secondaryFontFace,
		size = 28,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUIMediumLarge-Secondary-Blurred", {
		font = secondaryFontFace,
		size = 28,
		weight = 500,
		antialias = true,
		blursize = 2
	} )

	surface.CreateFont( "bfUILargeThin", {
		font = fontFace,
		size = 30,
		weight = 0,
		antialias = true
	} )

	surface.CreateFont( "bfUIMedium", {
		font = fontFace,
		size = 24,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUIMedium-Secondary", {
		font = secondaryFontFace,
		size = 24,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUIMedium-Blurred", {
		font = fontFace,
		size = 24,
		weight = 500,
		antialias = true,
		blursize = 2
	} )

	surface.CreateFont( "bfUIMedium-Secondary-Blurred", {
		font = secondaryFontFace,
		size = 24,
		weight = 500,
		antialias = true,
		blursize = 2
	} )

	surface.CreateFont( "bfUISmall", {
		font = fontFace,
		size = 16,
		weight = 500,
		antialias = true
	} )

	surface.CreateFont( "bfUISmall-Secondary", {
		font = secondaryFontFace,
		size = 18,
		weight = 500,
		antialias = true
	} )
end )

hook.Call( "loadFonts" )

local blur = Material( "pp/blurscreen" )
function bfUI.drawBlurAt( x, y, w, h, amount, passes )
	amount = amount or 4

	surface.SetMaterial( blur )
	surface.SetDrawColor( color_white )

	local scrW, scrH = ScrW(), ScrH()
	local _x, _y = x / scrW, y / scrH
	local _w, _h = ( x + w ) / scrW, ( y + h ) / scrH

	for i = - passes or 0.15, 1, 0.15 do
		blur:SetFloat( "$blur", i * amount )
		blur:Recompute()

		render.UpdateScreenEffectTexture()
		surface.DrawTexturedRectUV( x, y, w, h, _x, _y, _w, _h )
	end
end
