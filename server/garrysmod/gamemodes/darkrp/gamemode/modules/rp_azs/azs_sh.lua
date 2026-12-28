-- "gamemodes\\darkrp\\gamemode\\modules\\rp_azs\\azs_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Бизнес «АЗС»: колонки заправки (энтити rp_gas_pump / rp_gas_pump_elec), доля владельцу, аукцион.
-- Колонки и NPC продавца бизнеса (npc_azs_seller) ставятся через Q-меню → Энтити → «АЗС» и
-- сохраняются PermaProps. Топливо — VCMod: 0 — АИ-95, 1 — дизель (ДТ), 2 — электричество.
rp.azs = rp.azs or {}
local A = rp.azs

A.Name = '«АЗС»'
A.Types = {
    [0] = {name = 'АИ-95', unit = 'л', price = 420, col = Color(235, 170, 40)},
    [1] = {name = 'Дизель (ДТ)', unit = 'л', price = 460, col = Color(80, 140, 255)},
    [2] = {name = 'Электричество', unit = 'кВт·ч', price = 90, col = Color(90, 210, 120)},
}
A.Cut = 0.5                          -- владельцу бизнеса 50% с каждой заправки (минус налог на бизнес)
A.CarDist = 420                      -- машина должна стоять у колонки не дальше
A.AuctionMin, A.AuctionMax = 600, 900 -- аукцион 10–15 минут
A.StartBid = 50000                   -- минимальная первая ставка
A.BidStep = 0.05                     -- следующая ставка минимум на 5% больше
A.AntiSnipe = 60                     -- ставка в последнюю минуту продлевает аукцион до 60 сек
A.LogPeriod = 1800                   -- замер прибыли каждые 30 минут

function A.MinBid(top)
    if not top or top <= 0 then return A.StartBid end
    return math.ceil(top * (1 + A.BidStep) / 1000) * 1000
end

-- налог на бизнес — тот же, что у «Озона» (меню мэра)
function A.TaxRate()
    if rp.ozon and rp.ozon.TaxRate then return rp.ozon.TaxRate() end
    return 0
end

function A.Owner()
    local e = GetGlobalEntity('rp_azs_owner')
    return IsValid(e) and e:IsPlayer() and e or nil
end

-- VCMod: число из первой сработавшей функции машины
function A.VCNum(ent, names, ...)
    for _, n in ipairs(names) do
        local fn = IsValid(ent) and ent[n]
        if isfunction(fn) then
            local ok, v = pcall(fn, ent, ...)
            if ok and isnumber(v) and v == v then return v end
        end
    end
end

function A.Fuel(car)
    local max = A.VCNum(car, {'VC_fuelGetMax', 'VC_getMaxFuel', 'VC_GetMaxFuel'})
    local pct = A.VCNum(car, {'VC_getFuel', 'VC_fuelGet', 'VC_GetFuel'}, true)
    local l = A.VCNum(car, {'VC_fuelGet', 'VC_getFuel', 'VC_GetFuel'}, false)
    if max and max > 0 and l and pct and math.abs(l - pct) < 0.001 and max ~= 100 then l = pct / 100 * max end
    if max and max > 0 and not l and pct then l = pct / 100 * max end
    local t = A.VCNum(car, {'VC_fuelGetType'}) or 0
    return l, max, A.Types[t] and t or 0
end

function A.BaseCar(e)
    if not IsValid(e) then return end
    local p = e:GetParent()
    if e:IsVehicle() then return (IsValid(p) and p:IsVehicle()) and A.BaseCar(p) or e end
    if IsValid(p) then return A.BaseCar(p) end
end
