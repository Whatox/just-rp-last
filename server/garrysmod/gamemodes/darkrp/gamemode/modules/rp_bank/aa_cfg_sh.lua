-- "gamemodes\\darkrp\\gamemode\\modules\\rp_bank\\aa_cfg_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Общие настройки банкира и адвоката (сервер + клиент: нужны для меню в C-меню).
-- Имя файла начинается с aa_, чтобы он подключался раньше bank_sv / lawyer_sv.
rp.loans = rp.loans or {}
rp.kpz = rp.kpz or {}

-- запросы банкира и адвоката — только лицом к лицу
rp.loans.FaceDist = 150   -- банкир ↔ клиент
rp.kpz.FaceDist = 220     -- адвокат ↔ заключённый (через решётку КПЗ)

rp.loans.cfg = {
    Min = 10000,
    Max = 1000000,
    NeedPercent = 0.30,      -- на счету должно быть >= 30% суммы
    Cooldown = 120,           -- пауза банкира между выдачами, сек (0 — без ограничений)
    MinMinutes = 15,         -- минимальный срок
    MinutesPer10k = 9,       -- +9 минут за каждые 10 000
    RetryDelay = 600,        -- повтор списания через 10 минут
    CheckInterval = 60,      -- фоновая проверка раз в минуту
    RemindDelay = 5,         -- напоминание через N сек после захода
    RewardMin = 5000,        -- вознаграждение банкиру за выданный кредит
    RewardMax = 20000,
}

function rp.loans.Minutes(amount)
    local C = rp.loans.cfg
    return math.max(C.MinMinutes, math.floor(amount / 10000 * C.MinutesPer10k))
end

function rp.loans.FmtDuration(min)
    local h, m = math.floor(min / 60), min % 60
    if h > 0 and m > 0 then return h .. ' ч ' .. m .. ' мин' end
    if h > 0 then return h .. ' ч' end
    return m .. ' мин'
end

-- уровни адвоката: need = сколько всего освобождённых нужно для уровня (требования уменьшены в 2 раза)
rp.kpz.Levels = {
    {need = 0, chance = 25, limit = 50000},
    {need = 3, chance = 30, limit = 55000},
    {need = 5, chance = 35, limit = 60000},
    {need = 8, chance = 40, limit = 65000},
    {need = 10, chance = 45, limit = 70000},
    {need = 13, chance = 50, limit = 75000},
    {need = 15, chance = 55, limit = 80000},
    {need = 18, chance = 60, limit = 90000},
    {need = 20, chance = 65, limit = 95000},
    {need = 25, chance = 70, limit = 100000},
}

function rp.kpz.LevelFor(freed)
    local lvl = 1
    for i, l in ipairs(rp.kpz.Levels) do
        if freed >= l.need then lvl = i end
    end
    return lvl
end
