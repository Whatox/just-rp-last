-- "gamemodes\\darkrp\\gamemode\\modules\\rp_patrol\\patrol_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.patrol = rp.patrol or {}
local P = rp.patrol

P.GoalPoints = 30          -- точек для автопатруля
P.FootGoalPoints = 20      -- точек для пешего патруля
P.InspectEvery = 20        -- каждые 20 авто-меток — пеший осмотр
P.InspectSubPoints = 3     -- сколько пеших точек при осмотре
P.Reward = 25000           -- премия за автопатруль
P.FootReward = 18000       -- премия за пеший патруль
P.Cooldown = 120           -- кулдаун между патрулями (сек)
P.DriveRadius = 260        -- радиус засчитывания авто-точки
P.FootRadius = 95          -- радиус засчитывания пешей точки
