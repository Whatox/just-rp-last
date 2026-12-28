-- "gamemodes\\darkrp\\gamemode\\modules\\rp_petition\\petition_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Петиция против мэра: настройки
rp.petition = rp.petition or {}
local P = rp.petition

P.Model      = 'models/props_c17/Frame002a.mdl'
P.Scale      = 1      -- обычный размер рамки
P.MinOnline  = 10     -- петиция открывается от этого онлайна
P.Need       = 0.30   -- доля голосов ЗА от всего онлайна для увольнения
P.TeamBan    = 1800   -- запрет снова стать мэром (сек.)

function P.Mayor()
    for _, p in ipairs(player.GetAll()) do
        if p:IsMayor() then return p end
    end
end

function P.Votes() return GetGlobalInt('rp_pet_votes', 0) end
function P.Percent()
    local n = player.GetCount()
    return n > 0 and P.Votes() / n or 0
end
