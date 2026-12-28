--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_inventory/lua/itemstore/items/jmeth_crystal.lua <
    > Callstack: addons/system_inventory/lua/itemstore/items.lua:243
addons/system_inventory/lua/itemstore/items.lua:279
[C]:-1
addons/system_inventory/lua/itemstore/shared.lua:62
[C]:-1
addons/system_inventory/lua/itemstore/cl_init.lua:7
[C]:-1
addons/system_inventory/lua/autorun/itemstore.lua:13
addons/lib_plibv2/lua/plib/libraries/hook.lua:42 <
]]

-- Кристаллы Варщика (rp_jdrugs): в инвентарь (Ctrl + E), скупщик мета считывает их из инвентаря
ITEM.Name = 'Кристаллы мета'
ITEM.Description = 'Продать — скупщику мета.'
ITEM.Model = 'models/props_junk/garbage_bag001a.mdl'
ITEM.Base = 'base_entity'
ITEM.Stackable = false

function ITEM:SaveData(ent) self:SetData('Quality', ent:GetJC()) end
function ITEM:LoadData(ent)
    timer.Simple(0, function() if IsValid(ent) then ent:SetJC(self:GetData('Quality', 50)) end end)
end
function ITEM:GetDescription()
    local J = rp.jdrug
    local q = self:GetData('Quality', 50)
    return 'Качество ' .. math.floor(q) .. '%\nСкупщик даст: ' .. (J and J.Money(J.MethValue(q)) or '')
end
