-- "gamemodes\\darkrp\\gamemode\\modules\\rp_impound\\impound_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Штрафстоянка.
--   1) Госслужащий выписывает штраф на машину (штрафной бланк). Не оплатил / отказался / не успел —
--      владельцу розыск, машина арестована: в неё не сесть (кроме механика и госслужащих), заспавнить её
--      из салона нельзя, пока штраф не оплачен.
--   2) Механикам приходит заявка с меткой: эвакуировать машину на штрафстоянку (своим ходом или эвакуатором)
--      и сдать NPC «Штрафстоянка» (impound_lot_npc) — награда 15 000 ₽.
--   3) Владелец идёт в ПУ к NPC «Оплата штрафов» (impound_pay_npc), оплачивает штраф — машину снова можно спавнить.
rp.impound = rp.impound or {}
local I = rp.impound

I.TowReward = 15000          -- награда механику за эвакуацию
I.LotRadius = 900            -- машина должна стоять в этом радиусе от NPC штрафстоянки
I.MinFine = 1000             -- если в бланке сумма меньше — штраф за машину не бывает ниже

function I.IsMechanic(pl) return IsValid(pl) and TEAM_MECHANIC and pl:Team() == TEAM_MECHANIC end
function I.IsGov(pl) return IsValid(pl) and rp.CivilProtection and rp.CivilProtection[pl:Team()] end
