--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_inventory/lua/itemstore/items/fish.lua <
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

ITEM.Name = "Неизвестная Рыба"
ITEM.Description = "Свежий улов."
ITEM.Model = "models/props/CS_militia/fishriver01.mdl" 
ITEM.Stackable = true
ITEM.MaxStack = 10 

local FishDB = {
	[1] = { Name = "Маленькая рыбка", Model = "models/props/prop_damselfish.mdl" },
	[2] = { Name = "Золотая рыбка", Model = "models/props/de_inferno/GoldFish.mdl" }, 
	[3] = { Name = "Окунь", Model = "models/props/CS_militia/fishriver01.mdl" },
	[4] = { Name = "Разноцветная рыба", Model = "models/FoodNHouseholdItems/fishrainbow.mdl" },
	[5] = { Name = "Золотая рыба", Model = "models/FoodNHouseholdItems/fishgolden.mdl" },
	[6] = { Name = "Сом", Model = "models/FoodNHouseholdItems/fishcatfish.mdl" },
	[7] = { Name = "Большеротый Басс", Model = "models/FoodNHouseholdItems/fishbass.mdl" },
	[8] = { Name = "Мусор", Model = "models/props_junk/garbage_metalcan001a.mdl" }
}

function ITEM:GetName()
	local id = tonumber(self:GetData("FishID"))
	
	if id and FishDB[id] then
		return FishDB[id].Name
	end
	
	if id then
		return "Рыба (ID: " .. id .. ")"
	end

	return self.Name
end

function ITEM:GetModel()
	local id = tonumber(self:GetData("FishID"))
	
	if id and FishDB[id] and FishDB[id].Model then
		return FishDB[id].Model
	end
	
	return self.Model
end

function ITEM:GetDescription()
	local str = "Эту рыбу можно продать скупщику."
	return str
end

function ITEM:CanMerge(other)
	if not other then return false end
	return tonumber(self:GetData("FishID")) == tonumber(other:GetData("FishID"))
end

function ITEM:Use(ply)
	local id = tonumber(self:GetData("FishID"))
	
	if id == 8 then
		ply:ChatPrint("Вы не можете съесть мусор!")
		return false
	end

	ply:SetHealth(math.min(ply:GetMaxHealth(), ply:Health() + 5))
	ply:EmitSound("npc/barnacle/barnacle_crunch"..math.random(2,3)..".wav")
	
	if rp and rp.Notify then
		rp.Notify(ply, 0, "Вы съели рыбу.")
	else
		ply:ChatPrint("Вы съели рыбу.")
	end
	
	return true 
end
