--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_inventory/lua/itemstore/items/jgrow_bud.lua <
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

-- Шишки Гровера (rp_jdrugs): можно положить в инвентарь (Ctrl + E), скупщик травы считывает их прямо из инвентаря
ITEM.Name = 'Шишки'
ITEM.Description = 'Трава. Продать — скупщику травы.'
ITEM.Model = 'models/katharsmodels/contraband/zak_wiet/zak_wiet.mdl'
ITEM.Base = 'base_entity'
ITEM.Stackable = false

function ITEM:SaveData(ent)
    self:SetData('Strain', ent:GetJI())
    self:SetData('Grams', ent:GetJA())
    self:SetData('Quality', ent:GetJC())
    self:SetData('Dried', ent:GetJOn())
end

function ITEM:LoadData(ent)
    timer.Simple(0, function()
        if not IsValid(ent) then return end
        ent:SetJI(self:GetData('Strain', 1))
        ent:SetJA(self:GetData('Grams', 0))
        ent:SetJC(self:GetData('Quality', 100))
        ent:SetJOn(self:GetData('Dried', false) == true)
    end)
end

function ITEM:GetName()
    local s = rp.jdrug and rp.jdrug.Strains[self:GetData('Strain', 1)]
    return (self:GetData('Dried') and 'Сухие шишки' or 'Сырые шишки') .. (s and (' «' .. s.name .. '»') or '')
end

function ITEM:GetDescription()
    local J = rp.jdrug
    local price = J and J.BudPrice(self:GetData('Strain', 1), self:GetData('Grams', 0), self:GetData('Quality', 100), self:GetData('Dried')) or 0
    return math.floor(self:GetData('Grams', 0)) .. ' г, качество ' .. math.floor(self:GetData('Quality', 100)) .. '%\nСкупщик даст: ' .. (J and J.Money(price) or price)
        .. (self:GetData('Dried') and '' or '\nВысуши в сушилке — будет вдвое дороже.')
end
