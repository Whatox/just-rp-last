-- "gamemodes\\darkrp\\gamemode\\modules\\rp_casino\\casino_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Казино JUST RP: игровой автомат, рулетка, колесо фортуны, блэкджек.
-- Свой код, модели — только базовые HL2/PHX (есть у всех игроков), вся графика рисуется 3D2D.
-- Ставятся из Q-меню (категория JUST RP), сохраняются через PermaProps. Все броски — на сервере.
rp.casino = rp.casino or {}
local C = rp.casino

C.Chips = {1000, 5000, 10000, 25000, 50000, 100000, 250000, 500000}

-- ===== игровой автомат (RTP ≈ 90.6%) =====
C.Slots = {min = 1000, max = 100000, spin = 2.6}
C.SlotSyms = {
    {id = 'cherry',  name = 'Вишня',   w = 30, pay3 = 6},
    {id = 'lemon',   name = 'Лимон',   w = 25, pay3 = 10},
    {id = 'bell',    name = 'Колокол', w = 18, pay3 = 20},
    {id = 'bar',     name = 'BAR',     w = 12, pay3 = 40},
    {id = 'seven',   name = 'Семёрка', w = 6,  pay3 = 120},
    {id = 'diamond', name = 'Алмаз',   w = 3,  pay3 = 400},
}
C.SlotPair = 1.5          -- два одинаковых на первых двух барабанах

function C.SlotMult(a, b, c)
    if a == b and b == c then return C.SlotSyms[a].pay3 end
    if a == b then return C.SlotPair end
    return 0
end

-- ===== рулетка (европейская, один зеро; RTP 97.3%) =====
C.Roulette = {min = 1000, max = 500000, betTime = 20, spinTime = 9, showTime = 6}
C.RouletteOrder = {0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26}
C.RouletteIndex = {}
for i, n in ipairs(C.RouletteOrder) do C.RouletteIndex[n] = i - 1 end
local RED = {}
for _, n in ipairs({1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36}) do RED[n] = true end
function C.IsRed(n) return RED[n] == true end
function C.NumColorName(n) return n == 0 and 'зеро' or (RED[n] and 'красное' or 'чёрное') end

-- виды ставок: номер вида передаётся по сети
C.BetKinds = {
    {id = 'n',     pay = 35, name = 'Число'},
    {id = 'red',   pay = 1,  name = 'Красное'},
    {id = 'black', pay = 1,  name = 'Чёрное'},
    {id = 'odd',   pay = 1,  name = 'Нечёт'},
    {id = 'even',  pay = 1,  name = 'Чёт'},
    {id = 'low',   pay = 1,  name = '1–18'},
    {id = 'high',  pay = 1,  name = '19–36'},
    {id = 'dozen', pay = 2,  name = 'Дюжина'},
    {id = 'col',   pay = 2,  name = 'Колонка'},
}
C.BetKindIndex = {}
for i, k in ipairs(C.BetKinds) do C.BetKindIndex[k.id] = i end

function C.BetValid(kind, val)
    local k = C.BetKinds[kind]
    if not k then return false end
    if k.id == 'n' then return val >= 0 and val <= 36 end
    if k.id == 'dozen' or k.id == 'col' then return val >= 1 and val <= 3 end
    return val == 0
end

function C.BetWins(kind, val, n)
    local id = C.BetKinds[kind] and C.BetKinds[kind].id
    if id == 'n' then return n == val end
    if n == 0 then return false end
    if id == 'red' then return RED[n] == true end
    if id == 'black' then return not RED[n] end
    if id == 'odd' then return n % 2 == 1 end
    if id == 'even' then return n % 2 == 0 end
    if id == 'low' then return n <= 18 end
    if id == 'high' then return n >= 19 end
    if id == 'dozen' then return math.ceil(n / 12) == val end
    if id == 'col' then return ((n - 1) % 3) + 1 == val end
    return false
end

function C.BetLabel(kind, val)
    local k = C.BetKinds[kind]
    if not k then return '?' end
    if k.id == 'n' then return 'Число ' .. val end
    if k.id == 'dozen' then return ({'1–12', '13–24', '25–36'})[val] or '?' end
    if k.id == 'col' then return 'Колонка ' .. val end
    return k.name
end

-- ===== колесо фортуны (24 сектора, RTP 93.75%) =====
C.Wheel = {price = 10000, spin = 7}
C.WheelSegs = {10, 0, 0.5, 0, 1, 0, 2, 0, 0.5, 0, 1, 0, 3, 0, 0.5, 0, 2, 0, 0.5, 0, 1, 0, 0.5, 0}

-- ===== блэкджек =====
C.Blackjack = {min = 5000, max = 500000, idle = 45}
-- карта: число 1..52, ранг (c-1)%13+1 (1 — туз, 11..13 — валет/дама/король), масть floor((c-1)/13)+1; 0 — рубашкой вверх
function C.CardRank(c) return (c - 1) % 13 + 1 end
function C.CardSuit(c) return math.floor((c - 1) / 13) + 1 end
function C.HandValue(cards)
    local sum, aces = 0, 0
    for _, c in ipairs(cards) do
        if c > 0 then
            local r = C.CardRank(c)
            if r == 1 then aces = aces + 1 sum = sum + 11
            elseif r >= 10 then sum = sum + 10
            else sum = sum + r end
        end
    end
    while sum > 21 and aces > 0 do sum = sum - 10 aces = aces - 1 end
    return sum
end
function C.ParseCards(s)
    local t = {}
    for v in string.gmatch(s or '', '%d+') do t[#t + 1] = tonumber(v) end
    return t
end

-- модели аддона «JUST RP Casino Content» (Workshop). ID аддона — после загрузки в Workshop вписать сюда.
C.WorkshopID = ''
local M = 'models/justrp/casino/'
C.Models = {
    slots = M .. 'slot.mdl', reel = M .. 'slot_reel.mdl',
    roulette = M .. 'roulette.mdl', head = M .. 'roulette_head.mdl', ball = M .. 'roulette_ball.mdl',
    blackjack = M .. 'blackjack.mdl', wheel = M .. 'wheel.mdl', disc = M .. 'wheel_disc.mdl',
    stool = M .. 'stool.mdl', post = M .. 'post.mdl', rope = M .. 'rope.mdl',
}

function C.Money(n) return rp.FormatMoney and rp.FormatMoney(math.floor(n)) or (math.floor(n) .. '₽') end
