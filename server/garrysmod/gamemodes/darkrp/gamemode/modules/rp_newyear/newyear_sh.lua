-- "gamemodes\\darkrp\\gamemode\\modules\\rp_newyear\\newyear_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Новогодний ивент JustRP: шишки, 15 квестов, магазин, новогодняя локация
rp.newyear = rp.newyear or {}
local NY = rp.newyear

NY.Category = 'NewYear Events JustRP'
NY.Enabled = true

NY.ConeMin, NY.ConeMax = 5, 15      -- шишка на земле (ny_pinecone)
NY.ConeCooldown = 600              -- одну и ту же шишку игрок может собрать раз в 10 минут
NY.HoldRescue = 5                  -- освобождение посыльной (сек.)
NY.HoldLab = 10                    -- уничтожение лаборатории (сек.)

NY.Rarity = {
    ['Редкий']      = Color(66, 182, 241),
    ['Эпический']   = Color(176, 92, 255),
    ['Легендарный'] = Color(255, 180, 58),
}

-- типы задач:
--   collect <class>  — найти N предметов этого класса (каждый игрок собирает свои)
--   talk <class>     — поговорить с NPC
--   rescue           — освободить посыльную (ny_courier, удерживать E)
--   deliver          — взять подарок у Деда Мороза / из кучи подарков (ny_giftpile) и отнести в точку (ny_delivery)
--   riddle <set>     — отгадать загадки Гринча (ny_grinch_npc)
--   lab              — уничтожить лабораторию Гринчей (ny_lab, удерживать E)
--   kill             — победить Гринчей (их выпускает ny_grinch_spawner)
NY.Quests = {
    {title = 'Спасение посыльной', giver = 'Дед Мороз',
     desc = 'Гринчи захватили посыльную, которая доставляла подарки для обитателей города. Найдите и спасите её!',
     tasks = {{type = 'rescue', count = 1, text = 'Освободить посыльную'}},
     reward = {cones = 100, money = 50000, note = 'Ключ от посылки с подарками'}},
    {title = 'Поиск подарков', giver = 'Посыльная',
     desc = 'Гринчи разбросали подарки по всему городу. Найдите их все!',
     tasks = {{type = 'collect', class = 'ny_gift', count = 5, text = 'Найти подарки'}},
     reward = {cones = 200, money = 75000, note = 'Подарок со случайным предметом'}},
    {title = 'Отправка подарков', giver = 'Посыльная',
     desc = 'Посыльная попросила вас помочь ей доставить подарки по назначению.',
     tasks = {{type = 'deliver', count = 3, text = 'Доставить подарки'}},
     reward = {cones = 150, money = 75000, note = 'Ключ от склада с подарками'}},
    {title = 'Следы Снегурочки', giver = 'Дед Мороз',
     desc = 'Снегурочка пропала, и её следы ведут в лес. Найдите её!',
     tasks = {{type = 'collect', class = 'ny_footprint', count = 3, text = 'Найти следы Снегурочки'},
              {type = 'talk', class = 'ny_snowmaiden', count = 1, text = 'Найти Снегурочку'}},
     reward = {cones = 250, money = 100000, note = 'Ключ от снежного домика'}},
    {title = 'Помощь Снегурочке', giver = 'Снегурочка',
     desc = 'Снегурочка потеряла свои инструменты для создания снежных фигур. Помогите ей найти их!',
     tasks = {{type = 'collect', class = 'ny_tool', count = 3, text = 'Найти инструменты'},
              {type = 'talk', class = 'ny_snowmaiden', count = 1, text = 'Вернуть инструменты Снегурочке'}},
     reward = {cones = 200, money = 100000, note = 'Подарок со снежной фигурой'}},
    {title = 'Секретные документы', giver = 'Снегурочка',
     desc = 'Дед Мороз потерял секретные документы о Новом годе. Помогите Снегурочке найти их!',
     tasks = {{type = 'collect', class = 'ny_document', count = 2, text = 'Найти части документов'}},
     reward = {cones = 300, money = 125000, note = 'Ключ от комнаты Деда Мороза'}},
    {title = 'Игра в загадки', giver = 'Гринч',
     desc = 'Гринчи предложили вам сыграть в игру в загадки. Отгадайте их загаданные слова!',
     tasks = {{type = 'riddle', set = 1, count = 3, text = 'Отгадать загадки Гринча'}},
     reward = {cones = 350, money = 125000, note = 'Ключ от склада с подарками'}},
    {title = 'Поиск Гринчей', giver = 'Дед Мороз',
     desc = 'Гринчи разбежались по всему городу. Найдите их всех!',
     tasks = {{type = 'collect', class = 'ny_grinch_hidden', count = 5, text = 'Найти спрятавшихся Гринчей'}},
     reward = {cones = 400, money = 150000, note = 'Ключ от комнаты Деда Мороза'}},
    {title = 'Ответы на загадки', giver = 'Гринч',
     desc = 'Гринчи задали вам ещё несколько загадок. Отгадайте их!',
     tasks = {{type = 'riddle', set = 2, count = 3, text = 'Отгадать загадки Гринча'}},
     reward = {cones = 450, money = 150000, note = 'Ключ от склада с подарками'}},
    {title = 'Помощь Деду Морозу', giver = 'Дед Мороз',
     desc = 'Дед Мороз нуждается в вашей помощи для доставки подарков детям. Помогите ему!',
     tasks = {{type = 'deliver', count = 5, text = 'Доставить подарки'}},
     reward = {cones = 500, money = 200000, note = 'Подарок с новогодним костюмом'}},
    {title = 'Лаборатория Гринчей', giver = 'Дед Мороз',
     desc = 'Гринчи создали секретную лабораторию, где изготавливают свои зловещие планы. Найдите и уничтожьте её!',
     tasks = {{type = 'lab', count = 1, text = 'Уничтожить лабораторию'}},
     reward = {cones = 550, money = 200000, note = 'Ключ от комнаты Деда Мороза'}},
    {title = 'Новогодние украшения', giver = 'Дед Мороз',
     desc = 'Дед Мороз хочет украсить город новогодними украшениями, но ему не хватает некоторых компонентов. Помогите ему!',
     tasks = {{type = 'collect', class = 'ny_decoration', count = 5, text = 'Найти украшения'}},
     reward = {cones = 400, money = 200000, note = 'Ключ от комнаты Деда Мороза'}},
    {title = 'Гринчи в бегах', giver = 'Дед Мороз',
     desc = 'Гринчи сбежали из тюрьмы и хотят испортить новогодние праздники. Остановите их!',
     tasks = {{type = 'kill', count = 5, text = 'Победить Гринчей'}},
     reward = {cones = 600, money = 250000, note = 'Ключ от склада с подарками'}},
    {title = 'Новогоднее чудо', giver = 'Дед Мороз',
     desc = 'Дед Мороз хочет сделать новогоднее чудо для детей. Помогите ему!',
     tasks = {{type = 'deliver', count = 10, text = 'Доставить подарки'}},
     reward = {cones = 700, money = 300000, note = 'Подарок с новогодним костюмом и ключ от комнаты Деда Мороза'}},
    {title = 'Новогодний финал', giver = 'Дед Мороз',
     desc = 'Гринчи хотят испортить новогодние праздники в последний раз. Остановите их и завершите новогоднее приключение!',
     tasks = {{type = 'kill', count = 10, text = 'Победить Гринчей'}},
     reward = {cones = 1000, money = 500000, note = 'Подарок с новогодним костюмом и ключ от комнаты Деда Мороза'}},
}

-- загадки Гринча (q — вопрос, a — варианты, r — номер правильного)
NY.Riddles = {
    [1] = {
        {q = 'Зимой и летом одним цветом. Что это?', a = {'Ёлка', 'Снеговик', 'Сосулька'}, r = 1},
        {q = 'Без рук, без ног, а рисовать умеет. Что это?', a = {'Художник', 'Мороз', 'Ветер'}, r = 2},
        {q = 'Кто приходит в Новый год вместе с внучкой?', a = {'Гринч', 'Санта', 'Дед Мороз'}, r = 3},
        {q = 'Что растёт вниз головой?', a = {'Сосулька', 'Ёлка', 'Морковь'}, r = 1},
        {q = 'Белый, а не сахар, ног нет, а идёт. Что это?', a = {'Снег', 'Мука', 'Облако'}, r = 1},
    },
    [2] = {
        {q = 'Что можно увидеть с закрытыми глазами?', a = {'Сон', 'Снег', 'Луну'}, r = 1},
        {q = 'Сколько месяцев в году имеют 28 дней?', a = {'Один', 'Все двенадцать', 'Ни одного'}, r = 2},
        {q = 'Что в Новый год бьют, но никто не плачет?', a = {'Куранты', 'Тарелки', 'Окна'}, r = 1},
        {q = 'Чем больше из неё берёшь, тем больше она становится. Что это?', a = {'Яма', 'Ёлка', 'Сумка'}, r = 1},
        {q = 'Кто носит шубу летом и зимой, а снимает только в бане?', a = {'Медведь', 'Овца', 'Дед Мороз'}, r = 2},
    },
}

-- магазин: kind = model / vip / weapon / car / money / govorilka
NY.Shop = {
    {id = 'm_snow',    name = 'Снегурочка',       kind = 'model', model = 'models/cso2/ct_helga01xmas/ct_helga01.mdl', price = 900,  rarity = 'Легендарный'},
    {id = 'm_santa',   name = 'Дед Мороз',        kind = 'model', model = 'models/player/christmas/santa.mdl',          price = 900,  rarity = 'Легендарный'},
    {id = 'm_grinch',  name = 'Гринч',            kind = 'model', model = 'models/polycapn/grinch.mdl',                 price = 700,  rarity = 'Эпический'},
    {id = 'vip30',     name = 'VIP на 30 дней',   kind = 'vip', days = 30,                                               price = 2500, rarity = 'Легендарный'},
    {id = 'vipperm',   name = 'VIP навсегда',     kind = 'vip',                                                          price = 4000, rarity = 'Легендарный'},
    {id = 'w_ppsh',    name = 'ППШ-41',           kind = 'weapon', class = 'rwp_tfa_smg_ppsh41',   model = 'models/weapons/w_smg_ppsh.mdl',     price = 2900, rarity = 'Эпический'},
    {id = 'w_ptrs',    name = 'ПТРС-41',          kind = 'weapon', class = 'rwp_tfa_sniper_ptrs41', model = 'models/weapons/w_snip_ptrscope.mdl', price = 3700, rarity = 'Легендарный'},
    {id = 'c_alpina',  name = 'Alpina BMW B10',   kind = 'car', class = 'crsk_alpina_b10',          price = 3500, rarity = 'Легендарный'},
    {id = 'c_accord',  name = 'Honda Accord 2008', kind = 'car', class = 'crsk_honda_accord_2008',  price = 2100, rarity = 'Эпический'},
    {id = 'w_tt33',    name = 'ТТ-33',            kind = 'weapon', class = 'rwp_tfa_pist_tt33',    model = 'models/weapons/w_pist_tt38.mdl',    price = 1000, rarity = 'Редкий'},
    {id = 'c_octavia', name = 'Skoda Octavia',    kind = 'car', class = 'crsk_skoda_octavia_mk3',   price = 2000, rarity = 'Эпический'},
    {id = 'c_vaz2107', name = 'ВАЗ 2107',         kind = 'car', class = 'crsk_vaz_2107',            price = 1450, rarity = 'Редкий'},
    {id = 'm_tyler',   name = 'Тайлер Дерден',    kind = 'model', model = 'models/player/tyler.mdl',                    price = 900,  rarity = 'Редкий'},
    {id = 'govorilka', name = 'Говорилка',        kind = 'govorilka',                                                    price = 1300, rarity = 'Редкий'},
    {id = 'money1m',   name = '1 000 000 ₽',      kind = 'money', amount = 1000000,                                      price = 1000, rarity = 'Редкий'},
    {id = 'w_butter',  name = 'Нож-бабочка | Дамская сталь', kind = 'weapon', class = 'csgo_butterfly_damascus',         price = 1400, rarity = 'Эпический', donateId = 'butterfly_damascus'},
    {id = 'c_tesla',   name = 'Tesla Model X',    kind = 'car', class = 'crsk_tesla_model_x_2015',  price = 4000, rarity = 'Легендарный'},
    {id = 'm_vdv',     name = 'ВДВшник',          kind = 'model', model = 'models/ded_vdv/ded_vdv.mdl',                 price = 1200, rarity = 'Эпический'},
    {id = 'w_vss',     name = 'ВСС «Винторез»',   kind = 'weapon', class = 'rwp_tfa_sniper_vss',   model = 'models/weapons/w_p4f_vss.mdl',      price = 2900, rarity = 'Легендарный'},
    {id = 'm_altushka', name = 'Альтушка',        kind = 'model', model = 'models/gruchk/oc/female_02.mdl',             price = 900,  rarity = 'Редкий'},
    {id = 'money100k', name = '100 000 ₽',        kind = 'money', amount = 100000,                                       price = 250,  rarity = 'Редкий'},
}
NY.ShopByID = {}
for _, it in ipairs(NY.Shop) do NY.ShopByID[it.id] = it end

-- данные игрока (сервер → клиент): cones, quest (номер текущего, 16 = всё пройдено), progress {[номер задачи] = n}, owned {id = true}, model
function NY.Data(pl)
    return (IsValid(pl) and pl.nyData) or {cones = 0, quest = 1, progress = {}, owned = {}}
end

function NY.Accepted(data) return data.accepted ~= nil and data.accepted == data.quest end

function NY.CurrentTask(data, kind, class)
    local q = NY.Quests[data.quest]
    if not q or not NY.Accepted(data) then return end -- задание ещё не взято
    for i, t in ipairs(q.tasks) do
        local done = (data.progress[i] or 0) >= t.count
        if not done then
            if t.type == kind and (class == nil or t.class == class) then return i, t end
            return -- задачи идут по порядку
        end
    end
end

-- ключ точки (сервер и клиент) по координатам: PermaProps пересоздаёт сущности, а место остаётся тем же
function NY.Key(ent)
    local p = ent:GetPos()
    return ent:GetClass() .. '_' .. math.floor(p.x / 16) .. '_' .. math.floor(p.y / 16) .. '_' .. math.floor(p.z / 16)
end
