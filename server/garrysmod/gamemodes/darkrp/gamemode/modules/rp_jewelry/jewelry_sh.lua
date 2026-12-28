-- "gamemodes\\darkrp\\gamemode\\modules\\rp_jewelry\\jewelry_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ограбление ювелирного магазина: настройки (модели — из коллекции сервера, пак AJR)
rp.jewelry = rp.jewelry or {}
local J = rp.jewelry

J.PoliceMin  = 2       -- минимум полицейских онлайн
J.Duration   = 300     -- сколько длится тревога (сек.)
J.Cooldown   = 1500    -- перерыв между ограблениями (сек.)
J.RestoreDelay = 900  -- через сколько секунд после начала ограбления госслужащие могут восстановить витрины
J.AutoReset  = 1500   -- 07.12: витрины восстанавливаются сами, когда проходит перерыв (= J.Cooldown); полиции чинить их не нужно
J.GlassHits  = 6       -- ударов молотком по стеклу витрины
J.Capacity   = 8       -- сколько украшений помещается в сумку
J.HammerPrice = 5000   -- цена молотка у скупщика
J.BagPrice   = 10000   -- цена рюкзака у скупщика (без рюкзака украшения не взять)
J.BagModel   = 'models/sterling/ajr_backpack.mdl'
J.PoliceCut  = 0.25    -- доля стоимости украшений полицейскому, убившему вора с добычей

J.Items = {
    {name = 'Часы',           model = 'models/sterling/ajr_stand_watch.mdl',    price = 15000},
    {name = 'Колье',          model = 'models/sterling/ajr_stand_necklace.mdl', price = 25000},
    {name = 'Кольцо в футляре', model = 'models/sterling/ajr_ringbox.mdl',      price = 40000},
}

-- витрины: модель, сдвиг по высоте при установке, раскладка украшений (как в AJR)
J.Cases = {
    {name = 'Витрина', model = 'models/sterling/ajr_cabnet.mdl', lift = 37.8, text = 26,
        slots = {{0, 0, 2.2}, {0, -20, 2.2}, {0, 20, 2.2}}},
    {name = 'Угловая витрина', model = 'models/sterling/ajr_cabnet2.mdl', lift = 0, text = 66,
        slots = {{50, 0, 39}, {30, -30, 39, 45}, {10, -50, 39, 45}, {-10, -70, 39, 45}, {30, 30, 39, -45}, {10, 50, 39, -45}, {-10, 70, 39, -45}}},
    {name = 'Стойка', model = 'models/sterling/ajr_cabnet3.mdl', lift = 0, text = 76,
        slots = {{0, 0, 51}}},
}

function J.RestoreLeft() return math.max(0, GetGlobalFloat('rp_jewel_start', 0) + J.RestoreDelay - CurTime()) end
-- молоток и рюкзак продаются только профессиям категории «Криминал»
function J.IsCrim(pl)
    local job = rp.teams and rp.teams[pl:Team()]
    return job and job.category == 'Криминал' or false
end
function J.HasBag(pl) return pl:GetNWBool('rp_jbag', false) end
function J.Active() return GetGlobalFloat('rp_jewel_end', 0) > CurTime() end
function J.CooldownLeft() return math.max(0, GetGlobalFloat('rp_jewel_cd', 0) - CurTime()) end
