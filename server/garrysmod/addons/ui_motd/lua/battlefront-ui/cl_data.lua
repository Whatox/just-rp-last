--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_motd/lua/battlefront-ui/cl_data.lua <
    > Callstack: addons/ui_motd/lua/autorun/battlefront-ui.lua:25
addons/ui_motd/lua/autorun/battlefront-ui.lua:37 <
]]

--[[
Server Name: ◄ WW2RP | ДНИ ОККУПАЦИИ ►
Server IP:   62.122.215.144:27015
File Path:   addons/ui_motd/lua/battlefront-ui/cl_data.lua
		 __        __              __             ____     _                ____                __             __         
   _____/ /_____  / /__  ____     / /_  __  __   / __/____(_)__  ____  ____/ / /_  __     _____/ /____  ____ _/ /__  _____
  / ___/ __/ __ \/ / _ \/ __ \   / __ \/ / / /  / /_/ ___/ / _ \/ __ \/ __  / / / / /    / ___/ __/ _ \/ __ `/ / _ \/ ___/
 (__  ) /_/ /_/ / /  __/ / / /  / /_/ / /_/ /  / __/ /  / /  __/ / / / /_/ / / /_/ /    (__  ) /_/  __/ /_/ / /  __/ /    
/____/\__/\____/_/\___/_/ /_/  /_.___/\__, /  /_/ /_/  /_/\___/_/ /_/\__,_/_/\__, /____/____/\__/\___/\__,_/_/\___/_/     
                                     /____/                                 /____/_____/                                  
--]]

bfUI.data = bfUI.data or {}

bfUI.data.playerData = bfUI.data.playerData or {}
bfUI.data.stored = bfUI.data.stored or {}
bfUI.data.categories = bfUI.data.categories or {}

bfUI.data.unEditableConfig = bfUI.data.unEditableConfig or {}

bfUI.data.folderName = "bfUI"
bfUI.data.fileName = "configuration.txt"

local function saveData()
    file.Write( bfUI.data.folderName .. "/" .. bfUI.data.fileName, util.TableToJSON( bfUI.data.playerData ) )
end

local function getAllData()
    return util.JSONToTable( file.Read( bfUI.data.folderName .. "/" .. bfUI.data.fileName, "DATA" ) or "[]" ) or {}
end

function bfUI.registerClientConfig( tbl )
    local var = tbl.id or tbl.val
    local val = tbl.value or tbl.val
    local description = tbl.desc or tbl.description
    local callback = tbl.callback or tbl.func
    local data = tbl.data or tbl.extraData

    local oldCfg = bfUI.data.stored[ var ]

    bfUI.data.stored[ var ] = {
        data = data,
        value = oldCfg and oldCfg.value or val,
        default = val,
        description = description,
        callback = callback
    }
end

function bfUI.registerCategory( tbl )
    local id = tbl.id
    local name = tbl.name
    local image = tbl.image or tbl.material 

    print( id, name, image )

    bfUI.data.categories[ id ] = { id = id, name = name, image = image }
end

function bfUI.registerUneditableConfig( tbl )
    local var = tbl.id or tbl.val
    local val = tbl.value or tbl.val
    if not var or not val then return end

    bfUI.data.unEditableConfig[ var ] = val
end

function bfUI.getUnEditableData( var, fallbackVal )
    return bfUI.data.unEditableConfig[ var ] or fallbackVal
end

function bfUI.getClientData( var, fallbackVal )
    local curVal = bfUI.data.playerData[ var ]
    if isbool( curVal ) then
        return curVal
    else
        return curVal or fallbackVal
    end
end

function bfUI.setClientData( var, val )
    local oldVal = bfUI.data.playerData[ var ]
    bfUI.data.playerData[ var ] = val

    saveData()

    if bfUI.data.stored[ var ] and bfUI.data.stored[ var ].callback then
        bfUI.data.stored[ var ].callback( oldVal, val )
    end
end

bfUI.data.playerData = getAllData()

--[[----------------------------------------
    ELEMENTS SETUP
------------------------------------------]]

bfUI.config = bfUI.config or {}
bfUI.config.ELEMENTS = {}
bfUI.config.ELEMENTS_TO_ID = {}

bfUI.registerElement = function( name, data )
    data = data or {}
    data.name = name

    if bfUI.config.ELEMENTS_TO_ID[ name ] then
        local id = bfUI.config.ELEMENTS_TO_ID[ name ]

        bfUI.config.ELEMENTS[ id ] = data
    else
        local id = table.insert( bfUI.config.ELEMENTS, data )

        bfUI.config.ELEMENTS_TO_ID[ name ] = id
    end
end
