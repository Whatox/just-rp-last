--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_motd/lua/battlefront-ui/cl_button.lua <
    > Callstack: addons/ui_motd/lua/autorun/battlefront-ui.lua:25
addons/ui_motd/lua/autorun/battlefront-ui.lua:37 <
]]

--[[
Server Name: ◄ WW2RP | ДНИ ОККУПАЦИИ ►
Server IP:   62.122.215.144:27015
File Path:   addons/ui_motd/lua/battlefront-ui/cl_button.lua
		 __        __              __             ____     _                ____                __             __         
   _____/ /_____  / /__  ____     / /_  __  __   / __/____(_)__  ____  ____/ / /_  __     _____/ /____  ____ _/ /__  _____
  / ___/ __/ __ \/ / _ \/ __ \   / __ \/ / / /  / /_/ ___/ / _ \/ __ \/ __  / / / / /    / ___/ __/ _ \/ __ `/ / _ \/ ___/
 (__  ) /_/ /_/ / /  __/ / / /  / /_/ / /_/ /  / __/ /  / /  __/ / / / /_/ / / /_/ /    (__  ) /_/  __/ /_/ / /  __/ /    
/____/\__/\____/_/\___/_/ /_/  /_.___/\__, /  /_/ /_/  /_/\___/_/ /_/\__,_/_/\__, /____/____/\__/\___/\__,_/_/\___/_/     
                                     /____/                                 /____/_____/                                  
--]]


--[[
    Battlefront UI
    Created by http://steamcommunity.com/id/Devul/
    Do not redistribute this software without permission from authors

    Developer information: 76561198146682727 : 4601 : 16520
]]--

local BUTTON = {}

function BUTTON:Init()
    self:SetFont( "bfUIMedium-Secondary" )
    self:SetTextColor( Color( 0, 0, 0, 0 ) )
end

local topRight = Material( "bfui/button/button_topright.png" )
local topRightW, topRightH = 16, 16

function math.clampColor( val )
    return math.Clamp( val, 0, 255 )
end

function BUTTON:Paint( w, h )
    local pCol = bfUI.getClientData( "main_color", color_white )
    local sCol = bfUI.getClientData( "secondary_color", Color( 255, 200, 0 ) )
    local color = self.isActive and Color( pCol.r, pCol.g, pCol.b ) 
        or self:IsDown() and Color( math.clampColor( sCol.r - 35 ), math.clampColor( sCol.g - 35 ), math.clampColor( sCol.b - 35 ) ) 
            or self:IsHovered() and sCol or Color( math.clampColor( pCol.r - 55 ), math.clampColor( pCol.g - 55 ), math.clampColor( pCol.b - 55 ) )
    local colorAlpha = 255

    color = Color( color.r, color.g, color.b, colorAlpha )

    -- уголок-картинка (bfui/button/button_topright.png) убран: у игроков его нет, рисовался error
    surface.SetDrawColor( color )

    -- Bottom bar
    surface.DrawRect( 0, h - 2, w, 2 )

    -- Top bar
    surface.DrawRect( 0, 0, w, 2 )

    -- Left bar
    surface.DrawRect( 0, 0, 2, h )

    -- Right bar
    surface.DrawRect( w - 2, 0, 2, h )

    draw.SimpleText( self:GetText(), "bfUIMedium-Secondary", w / 2, h / 2, Color( color.r, color.g, color.b, 150 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
    draw.SimpleText( self:GetText(), "bfUIMedium-Secondary-Blurred", w / 2, h / 2, Color( color.r, color.g, color.b, 150 ), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
end

derma.DefineControl( "bfUIButton", nil, BUTTON, "DButton" )

