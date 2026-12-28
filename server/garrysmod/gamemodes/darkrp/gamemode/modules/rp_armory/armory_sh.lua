-- "gamemodes\\darkrp\\gamemode\\modules\\rp_armory\\armory_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Государственный склад вооружения (общие настройки)
rp.armory = rp.armory or {}
local A = rp.armory

A.Max = 10000                 -- вместимость склада
A.PerBox = 10                 -- за коробку Грузчика
A.PerRation = 30              -- за рацион Фасовщика
A.Factions = {['Полиция'] = true, ['ФСИН'] = true, ['Военные'] = true}

-- цена оружия по типу (10–25 материалов)
local priceByType = {
    pist = 10,
    smg = 15,
    shotgun = 15,
    assault = 20,
    sniper = 25,
    heavy = 25,
}
-- точечные цены, если нужно поменять конкретный ствол
A.Prices = {
    -- ['rwp_tfa_assault_val'] = 22,
}

function A.IsFirearm(class)
    if not isstring(class) then return false end
    if class:find('^rwp_tfa_') or class:find('^tfa_') or class:find('^jin_') then return true end
    return weapons.IsBasedOn and weapons.IsBasedOn(class, 'tfa_gun_base') or false
end

function A.Price(class)
    if A.Prices[class] then return A.Prices[class] end
    local t = class:match('^rwp_tfa_(%a+)_')
    return math.Clamp(priceByType[t] or 20, 10, 25)
end

function A.IsGov(pl)
    local job = rp.teams and rp.teams[pl:Team()]
    return job and A.Factions[job.category] or false
end

-- список стволов профессии, которые выдаются со склада
function A.JobGuns(t)
    local job = rp.teams and rp.teams[t]
    local list, seen = {}, {}
    if not job or not job.weapons then return list end
    for _, class in ipairs(job.weapons) do
        if A.IsFirearm(class) and not seen[class] then
            seen[class] = true
            list[#list + 1] = class
        end
    end
    return list
end

-- ограбление склада криминалом
A.RobNeed     = 3      -- сколько криминалов должно быть у склада, чтобы начать
A.RobRadius   = 800    -- радиус «у склада»
A.RobMax      = 250    -- максимум материалов на одного грабителя
A.RobRate     = 10     -- материалов в секунду, пока зажата E
A.RobPrice10  = 10000  -- цена за 10 материалов у скупщика
A.RobDuration = 300    -- сколько длится ограбление (сек.)
A.RobCooldown = 1800   -- перерыв между ограблениями (сек.)
A.RobPolice   = 2      -- минимум полицейских в сети, чтобы можно было ограбить
A.WeaponPer   = 100    -- у скупщика: 100 материалов = одно случайное оружие

-- полицейские в сети (категория «Полиция»)
function A.PoliceOnline()
    local n = 0
    for _, p in ipairs(player.GetAll()) do
        local job = rp.teams and rp.teams[p:Team()]
        if job and job.category == 'Полиция' then n = n + 1 end
    end
    return n
end

function A.IsCrim(pl)
    local job = rp.teams and rp.teams[pl:Team()]
    return job and job.category == 'Криминал' or false
end
function A.RobActive() return GetGlobalFloat('rp_armory_rob_end', 0) > CurTime() end
function A.LootPrice(n) return math.floor((n or 0) * A.RobPrice10 / 10) end

function A.GetMaterials()
    return GetGlobalInt('rp_armory_mats', 0)
end
