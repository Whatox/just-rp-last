-- "gamemodes\\darkrp\\gamemode\\modules\\rp_jdrugs\\jdrugs_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Свои системы Гровера и Варщика мета (JUST RP).
-- Гровер:  горшок + семена (3 сорта) + вода + лампа (+ удобрение) → урожай шишек → сушилка → скупщик травы.
-- Варщик:  метиламин + кислота + алюминий в плиту-реактор + газ → варка (держать температуру в зелёной зоне)
--          → поддон с жидким метом → морозильник → кристаллы → скупщик мета. Перегрев = взрыв плиты.
-- Полиция: госслужащий нажимает E на любой предмет — конфискация с наградой.
rp.jdrug = rp.jdrug or {}
local J = rp.jdrug

J.Strains = {
    [1] = {name = 'Северное сияние', time = 120, water = 0.55, yield = 22, ppg = 200, col = Color(120, 205, 120)},
    [2] = {name = 'Белая вдова',     time = 165, water = 0.60, yield = 28, ppg = 270, col = Color(210, 210, 235)},
    [3] = {name = 'Кушин Куш',       time = 210, water = 0.65, yield = 34, ppg = 350, col = Color(176, 98, 255)},
}
J.LampRadius = 170        -- лампа освещает горшки в этом радиусе
J.DryTime = 40            -- сушка шишек, сек
J.WetPrice = 0.5          -- сырые шишки скупщик берёт за полцены
J.TrimBonus = 0.35        -- мини-игра «Обрезка» при сборе: до +35% к весу

J.CookTime = 50           -- варка, сек (идёт, пока температура выше 40)
J.ZoneMin, J.ZoneMax = 65, 85   -- зелёная зона температуры
J.FreezeTime = 25         -- морозильник
J.AirFreezeTime = 90      -- поддон сам застынет без морозильника
J.MethPrice = 16000       -- партия кристаллов при качестве 100%
J.MixBonus = 15           -- мини-игра «Смешай реагенты» при старте: до +15% качества
J.CrackBonus = 10         -- мини-игра «Разбей кристаллы» в морозильнике: до +10% качества
J.Bounty = {              -- награда полиции за конфискацию
    jgrow_pot = 1000, jgrow_bud = 800, jgrow_dryer = 1000, jgrow_lamp = 300,
    jmeth_stove = 2500, jmeth_tray = 1200, jmeth_crystal = 1500, jmeth_freezer = 1000,
}

function J.IsGov(pl) return IsValid(pl) and rp.CivilProtection and rp.CivilProtection[pl:Team()] end
function J.Money(n) return rp.FormatMoney and rp.FormatMoney(math.floor(n)) or (math.floor(n) .. '₽') end

-- цена партии шишек
function J.BudPrice(strain, grams, quality, dried)
    local s = J.Strains[strain]
    if not s then return 0 end
    return math.floor(grams * s.ppg * math.Clamp(quality / 100, 0.2, 1) * (dried and 1 or J.WetPrice))
end
function J.MethValue(quality) return math.floor(math.max(3000, J.MethPrice * math.Clamp(quality / 100, 0, 1))) end
