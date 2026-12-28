-- "gamemodes\\darkrp\\gamemode\\modules\\rp_skills\\skills_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Навыки персонажа (покупаются в C-меню, сохраняются навсегда)
rp.skills = rp.skills or {}
local S = rp.skills

S.List = {
    {id = 'hp',    name = 'Здоровье', desc = '+10 к максимальному здоровью',  price = 1000000, max = 10, step = 10},
    {id = 'armor', name = 'Броня',    desc = '+10 брони при появлении',       price = 1000000, max = 10, step = 10},
    {id = 'jump',  name = 'Прыжок',   desc = '+1,5% к высоте прыжка',         price = 500000,  max = 20, step = 0.015},
    {id = 'speed', name = 'Скорость', desc = '+1% к скорости ходьбы и бега',  price = 500000,  max = 20, step = 0.01},
}
S.ById = {}
for _, v in ipairs(S.List) do S.ById[v.id] = v end

function S.Level(pl, id) return pl:GetNWInt('rp_sk_' .. id, 0) end

-- скорость: множитель поверх любой текущей скорости (работает с предсказанием)
hook.Add('SetupMove', 'rp.skills.Speed', function(pl, mv)
    local lvl = pl:GetNWInt('rp_sk_speed', 0)
    if lvl <= 0 then return end
    local m = 1 + lvl * S.ById.speed.step
    mv:SetMaxClientSpeed(mv:GetMaxClientSpeed() * m)
    mv:SetMaxSpeed(mv:GetMaxSpeed() * m)
end)
