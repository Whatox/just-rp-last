-- "gamemodes\\darkrp\\gamemode\\modules\\rp_sponsor\\sponsor_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Меню спонсора (привилегия sponsor): оружие, здоровье/броня, модели, уникальные модели, транспорт.
-- Открыть: C-меню → «Персонаж» → «Меню спонсора» или /sponsormenu
rp.sponsor = rp.sponsor or {}
local S = rp.sponsor

S.Groups = {sponsor = true}   -- кому доступно (root — тоже, для проверки)
S.HPMax = 100
S.ArmorMax = 100
S.Cooldown = {weapon = 3, hp = 60, armor = 60, model = 5, vehicle = 120}

-- уникальные модели спонсора (добавлять сюда): {name = 'Название', model = 'models/...mdl'}
S.Unique = {
}

-- оружие, которое нельзя брать даже спонсору
S.WeaponBlock = {
    weapon_physgun = true, gmod_tool = true, weapon_keypadchecker = true,
    pudgehook = true,                   -- Pudge Hook
    dpc_wand = true,                    -- Жезл регулировщика
    weapon_dronecontroller_ful = true,  -- БПЛА
    weapon_c4 = true,
    arrest_baton = true, unarrest_baton = true, -- Арестовать / Снять арест
    weapon_frost_lidargun = true,       -- Радар скорости
    weapon_taser = true,
    tfa_ins2_rpg7_scoped = true,        -- RPG-7
    rp_box_in_hands = true,             -- Коробка грузчика
    vc_jerrycan = true,
    handcuffs = true,                   -- Наручники
    door_sup = true,                    -- Настройка дверей
    weapon_finebook = true,             -- Штрафной бланк
}

function S.Can(pl)
    return IsValid(pl) and (S.Groups[pl:GetUserGroup()] or pl:IsRoot()) or false
end

-- всё оружие из контента сервера, которое можно взять
function S.Weapons()
    local list = {}
    for _, w in ipairs(weapons.GetList()) do
        local c = w.ClassName
        if c and w.Spawnable and not w.AdminOnly and not S.WeaponBlock[c] and not c:find('base') then
            list[#list + 1] = {class = c, name = (w.PrintName and w.PrintName ~= '') and w.PrintName or c, cat = w.Category or 'Другое'}
        end
    end
    table.sort(list, function(a, b) if a.cat ~= b.cat then return a.cat < b.cat end return a.name < b.name end)
    return list
end
function S.IsWeapon(class)
    local w = weapons.GetStored(class)
    return w and w.Spawnable and not w.AdminOnly and not S.WeaponBlock[class] and not class:find('base') or false
end

-- транспорт: обычный (list 'Vehicles') и simfphys
function S.Vehicles()
    local out = {}
    for id, v in pairs(list.Get('Vehicles') or {}) do
        out[#out + 1] = {id = id, name = v.Name or id, cat = v.Category or 'Транспорт', kind = 'std'}
    end
    for id, v in pairs(list.Get('simfphys_vehicles') or {}) do
        out[#out + 1] = {id = id, name = v.Name or id, cat = v.Category or 'simfphys', kind = 'simf'}
    end
    table.sort(out, function(a, b) if a.cat ~= b.cat then return a.cat < b.cat end return a.name < b.name end)
    return out
end

-- модели, которые носят профессии сервера — их в меню спонсора нет (остаются только уникальные, которые иначе не достать)
-- плюс закрытые модели (части пути): госструктуры, миньон СВО, Half-Life
S.ModelBlock = {
    -- госструктуры
    'models/player/mvd/', 'models/player/kerry/', 'models/kerry/russian_army', 'omon_russian_police', 'models/player/wisay/',
    'models/rashkinsk/fsin/', 'models/knyaje pack/', 'models/owo/', 'models/croissant/', 'models/player/sanitar_', 'models/cso2/ct_helga',
    -- миньон СВО
    'models/player/minyon',
    -- Half-Life и Black Mesa
    'models/player/group01/', 'models/player/group02/', 'models/player/group03', 'models/kayflife/', 'models/humans/bms_',
    'models/player/alyx', 'models/player/barney', 'models/addons/barney', 'models/player/breen', 'models/player/charple', 'models/player/combine_',
    'models/player/corpse1', 'models/player/eli', 'models/player/gman', 'models/player/kleiner', 'models/player/magnusson', 'models/player/monk',
    'models/player/mossman', 'models/player/odessa', 'models/player/police', 'models/player/soldier_stripped', 'models/player/zombie_',
    'models/majka/half-life',
}

local jobModels
function S.IsJobModel(mdl)
    local low = string.lower(mdl or '')
    for _, part in ipairs(S.ModelBlock) do
        if string.find(low, part, 1, true) then return true end
    end
    if not jobModels then
        jobModels = {}
        for _, t in pairs(rp.teams or {}) do
            local m = t.model
            if isstring(m) then jobModels[m:lower()] = true
            elseif istable(m) then for _, v in pairs(m) do if isstring(v) then jobModels[v:lower()] = true end end end
        end
    end
    return jobModels[string.lower(mdl or '')] == true
end

function S.IsUnique(mdl)
    for _, u in ipairs(S.Unique) do if u.model == mdl then return true end end
    return false
end
