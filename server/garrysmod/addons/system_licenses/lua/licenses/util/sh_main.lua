--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_licenses/lua/licenses/util/sh_main.lua <
    > Callstack: addons/system_licenses/lua/autorun/licenses.lua:78
addons/system_licenses/lua/autorun/licenses.lua:83
addons/system_licenses/lua/autorun/licenses.lua:88
addons/lib_plibv2/lua/plib/libraries/hook.lua:42 <
]]

nw.Register('Licenses')
:Write(net.WriteTable)
:Read(net.ReadTable)
:SetPlayer()

nw.Register('VehiclePlates')
:Write(net.WriteTable)
:Read(net.ReadTable)
:SetPlayer()


local PLAYER = FindMetaTable("Player")

function PLAYER:Cloud_HasLicense(licenseName)
    local licenses = self:GetNetVar("Licenses") or {} 
    
    return licenses[licenseName] == true
end

