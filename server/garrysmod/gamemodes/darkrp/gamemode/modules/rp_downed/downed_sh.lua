-- "gamemodes\\darkrp\\gamemode\\modules\\rp_downed\\downed_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Тяжёлое ранение вместо мгновенной смерти (перенесено с WW2RP).
-- Смертельный урон → игрок падает и лежит D.Time секунд (в центре экрана круг-таймер).
--   ПКМ           — вызвать врачей (всем врачам Поликлиники приходит вызов и метка на карте)
--   зажатая ЛКМ   — истечь кровью быстрее (в D.HoldMult раз)
-- Поднять может врач Поликлиники (E рядом с раненым, D.Revive сек). Раненый встаёт с D.HP хп.
-- Добить лежачего можно: у него ещё D.DownHP «запаса».
-- Без ранения (сразу смерть): в машине, утопление, урон больше D.Instant, команда kill, бог-режим.
RPDown = RPDown or {}
local D = RPDown

D.Time        = 60   -- сколько секунд лежит раненый до смерти
D.Revive      = 5     -- сколько секунд врач поднимает раненого
D.ReviveMedic = 5     -- скорость подъёма врачом
D.ReviveCivil = 20    -- скорость подъёма обычным игроком
D.HP          = 30    -- здоровье после подъёма
D.Armor       = 0     -- броня после подъёма (если было больше — станет столько)
D.DownHP      = 40    -- сколько урона выдержит лежачий, прежде чем умрёт (добивание)
D.Instant     = 999999 -- отключение мгновенной смерти от большого урона
D.GiveUpDelay = 2     -- ЛКМ работает через столько секунд после падения (чтобы не умереть случайно, стреляя)
D.HoldMult    = 5     -- пока зажата ЛКМ, время до смерти убывает во столько раз быстрее
D.CallCD      = 45    -- вызывать врачей не чаще, чем раз в столько секунд
D.UseDist     = 90

-- кто может поднимать: врачи Поликлиники (+ админ-профессии)
function D.IsMedic(pl)
    if not IsValid(pl) then return false end
    local t = pl:Team()
    if (TEAM_DOCTOR and t == TEAM_DOCTOR) or (TEAM_glDOCTOR and t == TEAM_glDOCTOR) or (TEAM_SDOCTOR and t == TEAM_SDOCTOR) then return true end
    return pl.IsAdmjob and pl:IsAdmjob() or false
end

function D.Is(pl) return IsValid(pl) and pl:IsPlayer() and pl:GetNWBool('rp_down', false) end
function D.Left(pl) return math.max(0, pl:GetNWFloat('rp_down_end', 0) - CurTime()) end

-- лежачий не ходит, не стреляет и не крутится: взгляд зафиксирован в момент падения.
-- ЛКМ/ПКМ клиент шлёт отдельным net-сообщением (rp.down.Key), см. downed_cl.lua
hook.Add('StartCommand', 'rp.down', function(pl, cmd)
    if not D.Is(pl) then return end
    cmd:ClearMovement()
    cmd:ClearButtons()
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    cmd:SetViewAngles(pl:GetNWAngle('rp_down_ang'))
end)

-- поза лежащего (общая для сервера и клиента — по ней же считаются хитбоксы)
local SEQ = {'zombie_slump_idle_01', 'zombie_slump_idle_02', 'sit_zen'}
hook.Add('CalcMainActivity', 'rp.down', function(pl)
    if not D.Is(pl) then return end
    local mdl = pl:GetModel()
    if pl.rpdownMdl ~= mdl then
        pl.rpdownMdl, pl.rpdownSeq = mdl, nil
        for _, n in ipairs(SEQ) do
            local q = pl:LookupSequence(n)
            if q and q > 0 then pl.rpdownSeq = q break end
        end
    end
    if pl.rpdownSeq then return ACT_MP_STAND_IDLE, pl.rpdownSeq end
    return ACT_HL2MP_SIT, -1
end)

hook.Add('PlayerSwitchWeapon', 'rp.down', function(pl) if D.Is(pl) then return true end end)
hook.Add('PlayerFootstep', 'rp.down', function(pl) if D.Is(pl) then return true end end)
