-- "gamemodes\\darkrp\\gamemode\\modules\\rp_treasure\\treasure_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Металлоискатель: общие настройки
rp.treasure = rp.treasure or {}
local T = rp.treasure

T.MaxActive = 60        -- одновременно активных кладов на карте (было 15)
T.PoolSize = 1500       -- сколько мест для кладов ищется по карте (было 150)
T.HearDist = 600        -- дальше — тишина
T.DigDist = 60          -- с какого расстояния можно копать
T.DigTime = 3           -- секунд копать
T.RespawnTime = 90      -- новый клад через полторы минуты (было 5 минут)
T.BeepMin, T.BeepMax = 0.1, 1.5 -- интервал писка (близко / далеко)
T.PriceSwing = 0.10     -- цены скупщика гуляют ±10% раз в час

-- находки: шанс (%) и базовая цена
-- model/mat/color — как находка выглядит в меню скупщика
local GOLD, SILVER, RUST = Color(230, 180, 60), Color(205, 210, 220), Color(150, 95, 60)
T.Finds = {
    {id = 'can',      name = 'Ржавая банка',      chance = 40, price = 200,   model = 'models/props_junk/popcan01a.mdl', color = RUST},
    {id = 'coin',     name = 'Старая монета',     chance = 30, price = 800,   model = 'models/hunter/tubes/circle2x2.mdl', mat = 'models/shiny', color = GOLD, pitch = 60},
    {id = 'ring',     name = 'Серебряное кольцо', chance = 18, price = 2500,  model = 'models/hunter/tubes/tube2x2x025.mdl', mat = 'models/shiny', color = SILVER, pitch = 60},
    {id = 'chain',    name = 'Золотая цепочка',   chance = 9,  price = 70000, model = 'models/props_c17/pulleywheels_small01.mdl', mat = 'models/shiny', color = GOLD},
    {id = 'artifact', name = 'Редкий артефакт',   chance = 3,  price = 20000, model = 'models/props_combine/breenbust.mdl'},
}
T.ById = {}
for i, f in ipairs(T.Finds) do f.index = i T.ById[f.id] = f end

function T.Roll()
    local total = 0
    for _, f in ipairs(T.Finds) do total = total + f.chance end
    local r = math.Rand(0, total)
    for _, f in ipairs(T.Finds) do
        r = r - f.chance
        if r <= 0 then return f end
    end
    return T.Finds[1]
end
