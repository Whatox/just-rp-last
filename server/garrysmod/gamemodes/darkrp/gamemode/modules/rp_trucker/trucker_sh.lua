-- "gamemodes\\darkrp\\gamemode\\modules\\rp_trucker\\trucker_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Развозчик: аренда грузовика у диспетчера, заказ, погрузка коробок руками в точке А, доставка и разгрузка в точке Б.
-- Точки на карте ставит админ из Q-меню (категория «Развозчик JustRP») и сохраняет через PermaProps:
--   trucker_dispatcher — диспетчер (NPC), trucker_spawn — где появляется грузовик, trucker_point — точки погрузки/разгрузки.
rp.trucker = rp.trucker or {}
local T = rp.trucker

-- грузовики (пол кузова замерен трассой по физ-модели). bed — кузов в локальных координатах (перёд машины — +Y): x, y (от/до), z (пол кузова), сколько коробок влезает
T.Trucks = {
    {id = 1, class = 'crsk_zil_130bort', name = 'ЗИЛ-130 бортовой', price = 3000,  level = 1, mult = 1.00, cap = 8,
        bed = {x = 46, y0 = -172, y1 = -40, z = 59}},
    {id = 2, class = 'kamaz',            name = 'КамАЗ-43101',      price = 15000, level = 4, mult = 1.35, cap = 14,
        bed = {x = 50, y0 = -168, y1 = 10, z = 67}},
}

-- уровни развозчика: сколько доставок нужно и надбавка к оплате
T.Levels = {
    {need = 0,  mult = 1.00}, {need = 3,  mult = 1.06}, {need = 7,  mult = 1.12}, {need = 12, mult = 1.18}, {need = 18, mult = 1.25},
    {need = 25, mult = 1.32}, {need = 33, mult = 1.40}, {need = 42, mult = 1.48}, {need = 52, mult = 1.57}, {need = 65, mult = 1.70},
}
function T.LevelFor(done)
    local l = 1
    for i, v in ipairs(T.Levels) do if (done or 0) >= v.need then l = i end end
    return l
end

-- грузы: уровень, сколько коробок, базовая оплата, модель коробки
local BOX_S, BOX_M, BOX_L = 'models/props_junk/cardboard_box003a.mdl', 'models/props_junk/cardboard_box002a.mdl', 'models/props_junk/cardboard_box001a.mdl'
T.Cargo = {
    {id = 1,  name = 'Почта',                   desc = 'Посылки для почтового отделения',  level = 1,  boxes = 3,  pay = 6000,  model = BOX_S},
    {id = 2,  name = 'Продукты',                desc = 'Товар для «Пятёрочки»',            level = 1,  boxes = 4,  pay = 8000,  model = BOX_M},
    {id = 3,  name = 'Хлеб и выпечка',          desc = 'Свежий хлеб с хлебозавода',        level = 2,  boxes = 4,  pay = 9500,  model = BOX_S},
    {id = 4,  name = 'Бытовая химия',           desc = 'Коробки для хозмага',              level = 2,  boxes = 5,  pay = 11000, model = BOX_M},
    {id = 5,  name = 'Стройматериалы',          desc = 'Плитка и смеси для стройки',       level = 3,  boxes = 6,  pay = 13500, model = BOX_L},
    {id = 6,  name = 'Мебель',                  desc = 'Разобранная мебель в коробках',    level = 4,  boxes = 7,  pay = 16000, model = BOX_L},
    {id = 7,  name = 'Электроника',             desc = 'Телевизоры и техника',             level = 5,  boxes = 6,  pay = 19000, model = BOX_M},
    {id = 8,  name = 'Автозапчасти',            desc = 'Детали для автосервиса',           level = 5,  boxes = 8,  pay = 21000, model = BOX_M},
    {id = 9,  name = 'Медикаменты',             desc = 'Лекарства для больницы',           level = 6,  boxes = 7,  pay = 24000, model = BOX_S},
    {id = 10, name = 'Оборудование для завода', desc = 'Станки и инструмент',              level = 7,  boxes = 10, pay = 29000, model = BOX_L},
    {id = 11, name = 'Ценный груз',             desc = 'Ювелирные изделия под охраной',    level = 8,  boxes = 8,  pay = 34000, model = BOX_S},
    {id = 12, name = 'Оружие для части',        desc = 'Опечатанные ящики для воинской части', level = 9, boxes = 12, pay = 40000, model = BOX_L},
    {id = 13, name = 'Инкассация',              desc = 'Мешки для банка — только надёжным', level = 10, boxes = 10, pay = 48000, model = BOX_S},
}

T.OrderTime = 15 * 60       -- на заказ, секунд
T.MinDist = 2500            -- минимальное расстояние А → Б
T.UnloadDist = 520          -- в каком радиусе от точки Б можно разгружаться
T.DropRadius = 140          -- зона, куда носить коробки в точке Б

function T.Truck(id) for _, t in ipairs(T.Trucks) do if t.id == id then return t end end end
function T.CargoById(id) for _, c in ipairs(T.Cargo) do if c.id == id then return c end end end

-- множитель за расстояние (0.7 … 1.6)
function T.DistMult(d) return math.Clamp(d / 6000, 0.7, 1.6) end

-- оплата заказа без учёта расстояния (для меню)
function T.BasePay(c, truck, level)
    return c.pay * (truck and truck.mult or 1) * (T.Levels[level or 1] or T.Levels[1]).mult
end
