AddCSLuaFile()

if SERVER then
    AddCSLuaFile("vcmod/init.lua")
    AddCSLuaFile("vcmod/client/init.lua")
    AddCSLuaFile("vcmod/client/language_init.lua")
    AddCSLuaFile("vcmod/client/data_gui.lua")
    AddCSLuaFile("vcmod/client/data_menu_shared.lua")
    AddCSLuaFile("vcmod/client/menu.lua")
    AddCSLuaFile("vcmod/client/main_hdl.lua")
    AddCSLuaFile("vcmod/shared/init_shared.lua")
    AddCSLuaFile("vcmod/shared/various_all.lua")
    AddCSLuaFile("vcmod/shared/init_hdl.lua")
    AddCSLuaFile("vcmod/info/hdl.lua")
end

vcmod_hdl = true
include("vcmod/init.lua")

if CLIENT then
    hook.Add("PopulateToolMenu", "VC_Menu_Hdl", function()
        spawnmenu.AddToolMenuOption("VCMod", "Tools", "VC_Menu_Hdl", "Handling editor", "", "", function(Pnl)
            if VC.Menu_Items_P and VC.Menu_Items_P.Handling then VC.Menu_Items_P.Handling[2](Pnl, 600) end
        end)
    end)
end

function VC.Include(script)
    if file.Exists(script, "LUA") then
        include(script)
    end
end

VC.Include("vcmod/shared/init_shared.lua")
VC.Include("vcmod/shared/various_all.lua")
VC.Include("vcmod/shared/init_hdl.lua")
VCPrint("VCMod Core & Handling loaded for Multiplayer.")
