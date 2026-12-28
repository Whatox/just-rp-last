-- "gamemodes\\darkrp\\gamemode\\modules\\rp_carjack\\carjack_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Угон автомобилей: автоотмычка (только у скупщика авто, только криминалу), мини-игра взлома, сдача машины скупщику.
-- Обычная отмычка машины не вскрывает. Свою машину сдать нельзя.
rp.carjack = rp.carjack or {}
local J = rp.carjack

J.PickPrice   = 12000      -- автоотмычка у скупщика
J.Pins        = 5          -- сколько штифтов нужно поймать
J.Mistakes    = 3          -- сколько промахов можно
J.BreakChance = 0.35       -- шанс сломать отмычку при провале
J.MinTime     = 3          -- быстрее взломать нельзя (защита от подделки)
J.MaxTime     = 30         -- на взлом
J.SellCooldown = 600       -- сдавать машину не чаще раза в 10 минут
J.RewardShare = 0.12       -- доля цены машины из автосалона
J.RewardMin, J.RewardMax = 12000, 150000
J.NoPriceReward = 20000    -- если цену машины узнать нельзя

function J.IsCrim(pl)
    local job = rp.teams and rp.teams[pl:Team()]
    return job and job.category == 'Криминал' or false
end

function J.IsOwnCar(pl, veh)
    if veh:GetNWEntity('RCD_Owner') == pl then return true end
    if veh.CPPIGetOwner and veh:CPPIGetOwner() == pl then return true end
    if veh.TruckerOwner == pl then return true end
    return false
end
