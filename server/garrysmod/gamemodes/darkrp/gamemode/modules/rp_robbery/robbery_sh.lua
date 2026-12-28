-- "gamemodes\\darkrp\\gamemode\\modules\\rp_robbery\\robbery_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.robbery = rp.robbery or {}
local R = rp.robbery

R.MinCriminals = 3
R.Duration = 180       -- 3 минуты
R.Radius = 450         -- радиус удержания
R.Cooldown = 3600      -- 1 час кулдаун
R.GovElimReward = 15000
R.LootTime = 5         -- 5 секунд на взятие доли/оружия
R.LootWindow = 300     -- 5 минут на вынос добычи после открытия

R.Configs = {
	bank = {
		title = "Хранилище банка",
		model = "models/mark2580/gtav/mp_office_03c/warehouse_crates/money_sc.mdl",
		reward = 500000,
		chunkPct = 25,
		chunkMoney = 125000,
		alertMilitary = false,
		wantedReason = "Ограбление банка",
	},
	armory = {
		title = "Оружейный склад",
		model = "models/mark2580/gtav/mp_office_03c/warehouse_crates/ammo_sc.mdl",
		minGuns = 5,
		maxGuns = 7,
		alertMilitary = true,
		wantedReason = "Ограбление оружейного склада",
	}
}

R.WeaponPool = {
	"rwp_tfa_assault_ak74",
	"rwp_tfa_assault_ak12",
	"rwp_tfa_assault_akm",
	"rwp_tfa_assault_aek971",
	"rwp_tfa_assault_val",
	"rwp_tfa_assault_groza",
	"rwp_tfa_assault_vikhr",
	"rwp_tfa_smg_aks74u",
	"rwp_tfa_smg_pp1901",
	"rwp_tfa_smg_9a91",
	"rwp_tfa_shotgun_saiga20k",
	"rwp_tfa_shotgun_ks23",
	"rwp_tfa_sniper_svd",
	"rwp_tfa_sniper_vss",
	"rwp_tfa_heavy_rpk74",
	"rwp_tfa_pist_tt33",
	"rwp_tfa_pist_mp443",
}

function R.IsCriminal(pl)
	if not IsValid(pl) then return false end
	local job = rp.teams and rp.teams[pl:Team()]
	return job and job.category == "Криминал" or false
end

local GOV_CATS = {
	["Полиция"] = true,
	["ФСИН"] = true,
	["Правительство"] = true,
}

function R.IsGov(pl, includeMilitary)
	if not IsValid(pl) then return false end
	local job = rp.teams and rp.teams[pl:Team()]
	if not job then return false end
	if GOV_CATS[job.category] then return true end
	if includeMilitary and job.category == "Военные" then return true end
	return false
end
