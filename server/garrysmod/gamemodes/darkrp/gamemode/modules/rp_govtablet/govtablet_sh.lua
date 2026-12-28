-- "gamemodes\\darkrp\\gamemode\\modules\\rp_govtablet\\govtablet_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.govtablet = rp.govtablet or {}
local T = rp.govtablet

T.MinFine = 500
T.MaxFine = 100000
T.MaxActiveFines = 10
T.FineCooldown = 10 -- секунд между штрафами от одного сотрудника

-- Профессии начальства среди госструктур (тревоги и приказы)
T.LeaderTeams = {}
local function initLeaders()
	local ids = {
		TEAM_MAYOR,
		TEAM_CHIEF,
		TEAM_NFBI,
		TEAM_SWATM,
		TEAM_SWATLEAD,
		TEAM_NACH,
		TEAM_KAPI,
	}
	for _, id in ipairs(ids) do
		if id then T.LeaderTeams[id] = true end
	end
end
hook.Add("InitPostEntity", "rp.govtablet.InitLeaders", initLeaders)
initLeaders()

function T.HasAccess(pl)
	if not IsValid(pl) or not pl:IsPlayer() then return false end
	if pl.IsGov and pl:IsGov() then return true end
	if pl.IsCP and pl:IsCP() then return true end
	if pl.IsMayor and pl:IsMayor() then return true end
	return false
end

function T.IsLeader(pl)
	if not T.HasAccess(pl) then return false end
	if pl.IsMayor and pl:IsMayor() then return true end
	if pl.IsChief and pl:IsChief() then return true end
	if T.LeaderTeams[pl:Team()] then return true end
	if mayor_system and mayor_system.militaryLeaders and mayor_system.militaryLeaders[pl:Team()] then return true end
	return false
end
