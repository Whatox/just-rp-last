-- "gamemodes\\darkrp\\gamemode\\modules\\rp_gunstall\\gunstall_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.gunstall = rp.gunstall or {}
local G = rp.gunstall

G.MaxSlots = 12
G.HandMinPrice = 5000
G.HandMaxPrice = 250000
G.UseDist = 220

G.BlockedWeapons = {
	weapon_physgun = true,
	weapon_physcannon = true,
	gmod_tool = true,
	gmod_camera = true,
	keys = true,
	pocket = true,
	weapon_medkit = true,
	weapon_fists = true,
	hands = true,
}

function G.GetCatalog()
	local out, seen = {}, {}
	if not rp.shipments then return out end
	for _, s in ipairs(rp.shipments) do
		if s.allowed and s.allowed[TEAM_GUN] and s.entity and not seen[s.entity] then
			seen[s.entity] = true
			local basePrice = math.max(1000, math.floor(s.price or 10000))
			local wholesale = math.max(500, math.floor(basePrice * 0.70))
			local maxSell = math.max(wholesale + 1000, math.floor(basePrice * 1.50))
			out[#out + 1] = {
				class = s.entity,
				name = s.name or s.entity,
				model = s.model or "models/weapons/w_rif_ak47.mdl",
				wholesale = wholesale,
				minSell = wholesale,
				maxSell = maxSell,
				recSell = math.floor(basePrice * 1.05),
			}
		end
	end
	table.sort(out, function(a, b) return a.wholesale < b.wholesale end)
	return out
end

function G.FindCatalogItem(class)
	for _, v in ipairs(G.GetCatalog()) do
		if v.class == class then return v end
	end
	return nil
end

function G.GetPriceBounds(class)
	local item = class and G.FindCatalogItem(class)
	if item then
		return item.minSell, item.maxSell
	end
	return G.HandMinPrice, G.HandMaxPrice
end
