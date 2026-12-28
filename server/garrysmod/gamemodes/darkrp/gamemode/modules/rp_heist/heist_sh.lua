-- "gamemodes\\darkrp\\gamemode\\modules\\rp_heist\\heist_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ограбление банка и кража казны мэром: настройки
rp.heist = rp.heist or {}
local H = rp.heist

H.VaultModel   = 'models/props_vtmb/safe.mdl'
H.BagModel     = 'models/props_c17/BriefCase001a.mdl'

-- ограбление
H.PoliceMin    = 2        -- минимум полицейских онлайн
H.Time         = 150      -- секунд на взлом хранилища
H.Radius       = 450      -- грабитель не должен отходить дальше
H.UseDist      = 150      -- дистанция взаимодействия
H.Cooldown     = 1800     -- перерыв между ограблениями
H.BaseLoot     = 50000    -- деньги банка (не из казны)
H.TreasuryPct  = 0.15     -- доля казны, уходящая грабителям
H.MaxLoot      = 600000   -- потолок добычи
H.Bags         = 4        -- сколько кейсов с деньгами выпадает
H.BagLife      = 600      -- через сколько секунд кейс сам вернётся в казну
H.PoliceReward = 0.10     -- полицейскому за возврат кейса

-- кража казны мэром
H.MayorPct     = 0.20     -- доля казны
H.MayorMax     = 2000000  -- потолок
H.MayorTime    = 0        -- секунд у хранилища (0 — сразу, без ожидания; ограничения за срок нет)
H.MayorExpose  = 180      -- через сколько секунд город узнает о краже
H.MayorCooldown = 240     -- кулдаун на каждую кражу из казны (4 минуты)
H.MayorLoyalty = 25       -- падение лояльности армии

function H.Active() return GetGlobalFloat('rp_heist_end', 0) > CurTime() end
function H.CooldownLeft() return math.max(0, GetGlobalFloat('rp_heist_cd', 0) - CurTime()) end
