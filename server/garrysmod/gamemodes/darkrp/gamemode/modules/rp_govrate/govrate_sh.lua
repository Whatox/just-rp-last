-- "gamemodes\\darkrp\\gamemode\\modules\\rp_govrate\\govrate_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Оценка госорганов следственным комитетом (C-меню → «Оценка госорганов»).
-- 5★ — зарплата ×2 на час, 4★ — премия 10 000 ₽ каждому в сети, 3★ — ничего, 2★ — зарплата −10% на час, 1★ — −50% на час.
-- Каждую фракцию можно оценить раз в 30 минут.
rp.govrate = rp.govrate or {}
local G = rp.govrate

G.Factions = {
    {id = 'fsin',   name = 'ФСИН',            cat = 'ФСИН',    icon = 'handcuffs'},
    {id = 'police', name = 'Полиция',         cat = 'Полиция', icon = 'userpolice'},
    {id = 'army',   name = 'Воинская часть',  cat = 'Военные', icon = 'soldier'},
}
G.Cooldown = 30 * 60
G.Duration = 60 * 60
G.Bonus4 = 10000
G.Effects = {
    [5] = {mult = 2.0, text = 'зарплата ×2 на час'},
    [4] = {bonus = true, text = 'премия 10 000 ₽ каждому'},
    [3] = {text = 'без изменений'},
    [2] = {mult = 0.9, text = 'зарплата −10% на час'},
    [1] = {mult = 0.5, text = 'зарплата −50% на час'},
}

function G.CanRate(pl) return IsValid(pl) and TEAM_LEYPOLICE and pl:Team() == TEAM_LEYPOLICE end

-- фракция игрока (СК не оценивает сам себя: он в категории «Полиция», но эффекты на него не действуют)
function G.FactionOf(pl)
    if G.CanRate(pl) then return end
    if TEAM_BANNED and pl:Team() == TEAM_BANNED then return end
    local job = rp.teams and rp.teams[pl:Team()]
    if not job then return end
    for i, f in ipairs(G.Factions) do if job.category == f.cat then return i, f end end
end

-- состояние фракции: оценка, до какого времени действует эффект, когда можно оценить снова
function G.State(i)
    local s = string.Explode(';', GetGlobalString('rp_govrate_' .. i, '0;0;0'))
    return tonumber(s[1]) or 0, tonumber(s[2]) or 0, tonumber(s[3]) or 0
end
