-- "gamemodes\\darkrp\\gamemode\\modules\\rp_ozon\\ozon_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Бизнес «Озон»: настройки (общие для сервера и клиента)
rp.ozon = rp.ozon or {}
local O = rp.ozon

O.Name = '«Озон»'
O.Cut = 0.03                        -- доля бизнеса с каждой покупки аксессуаров (фиксированно 3%)
O.AuctionMin, O.AuctionMax = 600, 900 -- длительность аукциона 10–15 минут
O.StartBid = 50000                  -- минимальная первая ставка
O.BidStep = 0.05                    -- следующая ставка минимум на 5% больше
O.AntiSnipe = 60                    -- ставка в последнюю минуту продлевает аукцион до 60 сек
O.LogPeriod = 1800                  -- замер прибыли каждые 30 минут

function O.MinBid(top)
    if not top or top <= 0 then return O.StartBid end
    return math.ceil(top * (1 + O.BidStep) / 1000) * 1000
end

-- ставка налога на бизнес из системы мэра (в меню мэра 0..0.3, в пресетах партий целые проценты)
function O.TaxRate()
    if not (mayor_system and mayor_system.get_tax and mayor_system.tax and mayor_system.tax[4]) then return 0 end
    local r = tonumber(mayor_system:get_tax(4)) or 0
    if r > 1 then r = r / 100 end
    return math.Clamp(r, 0, 1)
end

function O.Owner()
    local e = GetGlobalEntity('rp_ozon_owner')
    return IsValid(e) and e:IsPlayer() and e or nil
end
