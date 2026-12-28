--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_licenses/lua/autorun/licenses.lua <
    > Callstack:  <
]]

licensecar = licensecar or {}

licensecar.Categories = {
    [1] = {
        id = "car",
        name = "Легковой транспорт",
        price = 15000,
        desc = "Вы получите доступ к\nправам категории B",
        icon = "cloud/carlicense/car.png",
        maxMistakes = 2,
        questions = {
            {
                q = "Какой автомобиль разрешено поставить на стоянку указанным на табличке способ?",
                img = "cloud/carlicense/n20_12.png",
                ans = {"Только легковой.", "Легковой и грузовой с разрешенной максимальной массой не более 3,5 т.", "Любой."},
                correct = 1
            },
            {
                q = "Вы намерены продолжить движение прямо. Кому Вы обязаны уступить дорогу?",
                img = "cloud/carlicense/n7_15.png",
                ans = {"Только мотоциклу.", "Мотоциклу и легковому автомобилю.", "Никому."},
                correct = 3
            },
            {
                q = "Разрешено ли Вам произвести остановку в указанном месте?",
                img = "cloud/carlicense/n7_3.png",
                ans = {"Запрещено.", "Разрешено только для посадки или высадки пассажиров.", "Разрешено."},
                correct = 1
            },
            {
                q = "Какие из указанных знаков разрешают движение мопедов?",
                img = "cloud/carlicense/n12_4.png",
                ans = {"Только Г.", "Только В.", "Б, В и Г.",  "Все."},
                correct = 2
            } 
        }
    },
   /*
    [2] = {
        id = "heavy",
        name = "Грузовой транспорт",
        price = 25000,
        desc = "Вы получите доступ к\nправам категории C",
        icon = "cloud/carlicense/truck_icon.png",
        maxMistakes = 0,
        questions = {
            {
                q = "Максимальная скорость грузовиков в городе?",
                ans = {"40 км/ч", "60 км/ч", "50 км/ч"},
                correct = 2
            },
            {
                q = "Разрешена ли буксировка в гололед?",
                ans = {"Запрещена", "Разрешена", "Только на жесткой сцепке"},
                correct = 3
            },
        }
    }*/ 
}

local function IncludeDir(path)
    local f,d = file.Find(path..'/*','LUA')

    for k, v in ipairs(f) do 
        local a = path..'/'..v

        local pref = v:sub(1,3)
        if pref == 'cl_' then 
            if CLIENT then 
                include(a)
            else 
                AddCSLuaFile(a)
            end
        elseif pref == 'sv_' then
            include(a)
        else 
            AddCSLuaFile(a)
            include(a)
        end
    end

    for k,v in ipairs(d) do 
        IncludeDir(path..'/'..v)
    end
end

hook.Add('OnGamemodeLoaded', 'licenses.loaded', function()
    IncludeDir('licenses')
end)

