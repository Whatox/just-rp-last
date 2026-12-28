-- "gamemodes\\darkrp\\gamemode\\core\\interact\\nexus_load.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
Nexus = {}

hook.Run("Nexus.PreLoaded")

local folder = "darkrp/gamemode/core/interact/nexus_framework/"

plib.IncludeSH(folder.."core/load.lua")
plib.IncludeSH(folder.."core/class.lua")
plib.IncludeSH(folder.."core/languages.lua")
plib.IncludeSH(folder.."core/settings.lua")
plib.IncludeSH(folder.."core/testing.lua")
plib.IncludeSH(folder.."core/themes.lua")
local folder2 = "core/interact/nexus_framework/"
rp.include_dir(folder2.."vgui/modules")
rp.include_dir(folder2.."vgui/components")

hook.Run("Nexus.PostLoaded")