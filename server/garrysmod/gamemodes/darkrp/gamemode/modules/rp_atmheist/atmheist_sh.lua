-- "gamemodes\\darkrp\\gamemode\\modules\\rp_atmheist\\atmheist_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ограбление банкоматов инкассации (incass_bank) и событие «Денежный куш»
rp.atmheist = rp.atmheist or {}
local H = rp.atmheist

H.DrillTime   = 20            -- взлом отмычкой, сек.
H.TakeTime    = 5             -- сколько длится «забрать долю», сек.
H.TakeShare   = 0.25          -- доля от всей суммы за одно нажатие E
H.OpenTime    = 180           -- сколько открытый банкомат держит деньги, сек.
H.NormalMin   = 20000         -- обычное ограбление (07.12: было 10 000–50 000)
H.NormalMax   = 80000
H.Cooldown    = 600           -- перерыв между обычными ограблениями (на событие не действует)
H.EventEvery  = 4 * 3600      -- событие «Денежный куш» раз в 4 часа
H.EventWarn   = 120           -- через сколько после объявления можно ломать
H.EventWindow = 240           -- сколько доступен куш после появления метки
H.EventMin    = 100000
H.EventMax    = 500000
H.Lockpick    = 'lockpick'

-- состояния банкомата (NWInt 'atm_state')
H.IDLE, H.DRILL, H.OPEN = 0, 1, 2
