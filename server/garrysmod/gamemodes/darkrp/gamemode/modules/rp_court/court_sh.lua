-- "gamemodes\\darkrp\\gamemode\\modules\\rp_court\\court_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Суд: любой игрок подаёт иск у NPC «Судебная канцелярия», судья рассматривает дело в C-меню → «Судебные дела»,
-- назначает открытое заседание (объявление в чате с игровым временем), выдаёт розыск неявившимся и выносит вердикт:
-- оправдан / осуждён (сразу в основную тюрьму) / штраф истцу за ложное обвинение. Одновременно идёт только одно заседание.
rp.court = rp.court or {}
local C = rp.court

C.Articles = {'Кража', 'Нападение', 'Убийство', 'Мошенничество', 'Угон автомобиля', 'Порча имущества', 'Угрозы',
    'Незаконное проникновение', 'Вымогательство', 'Другое'}
C.Delays = {5, 10, 15, 20}            -- через сколько реальных минут заседание
C.Fines = {5000, 15000, 30000}        -- штраф истцу за ложное обвинение
C.FileCooldown = 600                  -- подавать иск не чаще раза в 10 минут
C.MaxOpenPerPlaintiff = 3
C.TextMin, C.TextMax = 10, 300

function C.IsJudge(pl) return IsValid(pl) and TEAM_SUD and pl:Team() == TEAM_SUD end

-- игровое время (часы just_daynight) в момент t
function C.ClockAt(t)
    if not JDN or not JDN.Clock then return os.date('%H:%M', os.time() + (t - CurTime())) end
    local t0 = GetGlobalFloat('jdn_t0', 0)
    local h0 = GetGlobalFloat('jdn_h0', 12)
    local len = math.max(GetGlobalFloat('jdn_len', 48), 1) * 60
    return JDN.Clock((h0 + (t - t0) / len * 24) % 24)
end

C.StatusName = {new = 'Новое', scheduled = 'Назначено заседание', closed = 'Закрыто', rejected = 'Отказано'}
