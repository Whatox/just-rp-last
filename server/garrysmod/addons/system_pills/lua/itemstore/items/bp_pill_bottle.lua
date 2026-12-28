--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_pills/lua/itemstore/items/bp_pill_bottle.lua <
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

ITEM.Name = "Pills"
ITEM.Description = "Nig"
ITEM.Model = "models/blues_pharm/pill_bottle.mdl"
ITEM.Stackable = false
ITEM.DropStack = false
ITEM.Base = "base_darkrp"

-- Because all of you feel the need to fuck with your shipments on a daily basis.
function ITEM:GetName()
	if not self:GetData("RecipeID") then return end
	return "Pills ("..BLUES_PHARMA.Medicines[self:GetData("RecipeID")].name..")"
end

function ITEM:GetDescription()
	if not self:GetData("RecipeID") then return end
	return BLUES_PHARMA.Medicines[self:GetData("RecipeID")].name.."\n\n"..self:GetData("UsesLeft").." Pills Left.\n\n"..BLUES_PHARMA.Pages[self:GetData("RecipeID") + 1].effects
end

function ITEM:CanPickup( pl, ent )
	return true
end

function ITEM:CanMerge( item )
	return false
end
 
function ITEM:SaveData( ent )
	self:SetData("UsesLeft", ent:GetUsesLeft())
	self:SetData("RecipeID", ent:GetRecipeID())
end

function ITEM:LoadData( ent )
	ent:SetUsesLeft(self:GetData("UsesLeft"))
	ent:SetRecipeID(self:GetData("RecipeID"))
end

function ITEM:Use( pl )
	if not self:GetData("RecipeID") then return end
	if not BLUES_PHARMA.CONFIG.CanConsumePills  then return end

	local uses = self:GetData("UsesLeft")
	uses = uses - 1
	self:SetData("UsesLeft", uses)

	self.Description = BLUES_PHARMA.Medicines[self:GetData("RecipeID")].name.."\n\n"..self:GetData("UsesLeft").." Pills Left.\n\n"

	--Call use func
	local useFunc = BLUES_PHARMA.Medicines[self:GetData("RecipeID")].onConsumed
	useFunc(BLUES_PHARMA.Medicines[self:GetData("RecipeID")], pl)

	pl:BPAddOverdose(BLUES_PHARMA.Medicines[self:GetData("RecipeID")].overdoseRate)

	if uses <= 0 then
		return true
	end

	return false
end

