-- "addons\\ui_cmenu\\lua\\autorun\\sh_cmenu_config.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher

enccmenu = enccmenu or {}
enccmenu.sorted = enccmenu.sorted or {}

local colors = {
    ['white_1'] = Color(255, 255, 255, 5),
    ['white_25'] = Color(255, 255, 255, 25),
    ['black_25'] = Color(0, 0, 0, 150),
    ['black34'] = Color(34, 34, 34, 80),
    ['main'] = Color(255, 77, 119),
}

-- ===== окно «Законы города» =====
local laws_menu
local OpenLaws = function() end

if CLIENT then
    local RNDX = include('autorun/client/rndx.lua')
    local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end

    local function fonts()
        surface.CreateFont('laws.title', {font = 'Gilroy-Medium', size = S(26), weight = 800, extended = true, antialias = true})
        surface.CreateFont('laws.sub', {font = 'Gilroy-Medium', size = S(16), weight = 500, extended = true, antialias = true})
        surface.CreateFont('laws.text', {font = 'Gilroy-Medium', size = S(19), weight = 500, extended = true, antialias = true})
        surface.CreateFont('laws.num', {font = 'Gilroy-Medium', size = S(18), weight = 800, extended = true, antialias = true})
        surface.CreateFont('laws.tag', {font = 'Gilroy-Medium', size = S(16), weight = 800, extended = true, antialias = true})
    end
    fonts()
    hook.Add('OnScreenSizeChanged', 'laws.fonts', fonts)

    local K = {bg = Color(24, 22, 23, 244), card = Color(36, 34, 35), hover = Color(46, 43, 44), line = Color(255, 255, 255, 22),
        white = Color(255, 255, 255), dim = Color(255, 255, 255, 140), red = Color(171, 43, 42), gold = Color(245, 195, 70)}
    local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end

    -- какой-то аддон подменяет глобальный utf8 без len/codes, поэтому свои функции на чистом Lua
    local function ulen(s) return select(2, string.gsub(s or '', '[^\128-\191]', '')) end
    local function uchars(s) return string.gmatch(s or '', '[%z\1-\127\194-\244][\128-\191]*') end

    -- цвет наказания справа
    local TAGS = {
        {'тюрьм', Color(225, 85, 80)}, {'арест', Color(225, 85, 80)}, {'расстрел', Color(225, 85, 80)}, {'запрещ', Color(225, 85, 80)}, {'нельзя', Color(225, 85, 80)},
        {'штраф', Color(245, 165, 60)}, {'розыск', Color(245, 165, 60)},
        {'разреш', Color(95, 200, 120)}, {'можно', Color(95, 200, 120)}, {'легал', Color(95, 200, 120)},
    }
    local function tagColor(t)
        t = (utf8 and isfunction(utf8.lower)) and utf8.lower(t) or string.lower(t)
        -- «Нелегал» не должен стать зелёным
        if t:find('нелегал', 1, true) or t:find('Нелегал', 1, true) then return TAGS[1][2] end
        for _, v in ipairs(TAGS) do
            -- первая буква может быть заглавной, поэтому ищем и без неё
            local tail = v[1]:sub(3)
            if t:find(tail, 1, true) then return v[2] end
        end
        return K.gold
    end

    -- перенос по ширине: сначала по словам, слишком длинное слово — по буквам
    local function wrap(text, font, maxW)
        surface.SetFont(font)
        local out, cur = {}, ''
        for _, word in ipairs(string.Explode(' ', text)) do
            local try = cur == '' and word or (cur .. ' ' .. word)
            if surface.GetTextSize(try) <= maxW then
                cur = try
            else
                if cur ~= '' then out[#out + 1] = cur cur = '' end
                if surface.GetTextSize(word) <= maxW then
                    cur = word
                else
                    for ch in uchars(word) do
                        if cur ~= '' and surface.GetTextSize(cur .. ch) > maxW then out[#out + 1] = cur cur = '' end
                        cur = cur .. ch
                    end
                end
            end
        end
        if cur ~= '' or #out == 0 then out[#out + 1] = cur end
        return out
    end

    -- «1. Оружие: Тюрьма» -> 'Оружие', 'Тюрьма'; строка без двоеточия — просто текст
    local function parse(raw)
        local list = {}
        for line in string.gmatch(string.gsub(raw or '', '\r', ''), '[^\n]+') do
            line = string.Trim(line)
            if line ~= '' then
                line = line:gsub('^%d+%s*[%.%)]%s+', '')
                local a, b = line:match('^(.-)%s*:%s+(.+)$')
                if a and a ~= '' and ulen(b) <= 24 then
                    list[#list + 1] = {text = a, tag = b}
                else
                    list[#list + 1] = {text = line}
                end
            end
        end
        return list
    end

    local function lawsWord(n)
        local d, h = n % 10, n % 100
        if d == 1 and h ~= 11 then return n .. ' закон' end
        if d >= 2 and d <= 4 and (h < 12 or h > 14) then return n .. ' закона' end
        return n .. ' законов'
    end

    local function mayorName()
        for _, p in ipairs(player.GetAll()) do
            if TEAM_MAYOR and p:Team() == TEAM_MAYOR then return p:Nick() end
        end
    end

    OpenLaws = function()
        if IsValid(laws_menu) then laws_menu:Remove() return end

        local W, H, pad = S(680), S(680), S(28)
        local f = vgui.Create('EditablePanel')
        laws_menu = f
        f:SetSize(W, H)
        f:Center()
        f:MakePopup()
        f:SetAlpha(0)
        f:AlphaTo(255, 0.15)
        f.count, f.mayor = 0, nil
        f.OnKeyCodePressed = function(self, k) if k == KEY_ESCAPE then self:Remove() end end
        f.Paint = function(s, w, h)
            if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h, nil, S(14), S(14), S(14), S(14)) end
            box(S(14), 0, 0, w, h, K.bg)
            if RNDX and RNDX.DrawOutlined then RNDX.DrawOutlined(S(14), 0, 0, w, h, K.line, 1) end
            box(S(10), pad, S(24), S(52), S(52), K.card)
            if not (FlatIcons and FlatIcons.Draw('gavel', pad + S(10), S(34), S(32), K.gold)) then
                draw.SimpleText('§', 'laws.title', pad + S(26), S(50), K.gold, 1, 1)
            end
            draw.SimpleText('Законы города', 'laws.title', pad + S(68), S(39), K.white, 0, 1)
            local sub = lawsWord(s.count) .. (s.mayor and ('   •   Мэр: ' .. s.mayor) or '   •   Мэра сейчас нет')
            draw.SimpleText(sub, 'laws.sub', pad + S(68), S(64), K.dim, 0, 1)
            surface.SetDrawColor(K.line)
            surface.DrawRect(pad, S(94), w - pad * 2, 1)
        end

        local x = f:Add('DButton')
        x:SetSize(S(36), S(36))
        x:SetPos(W - pad - S(36), S(32))
        x:SetText('')
        x.Paint = function(s, w, h)
            box(S(8), 0, 0, w, h, s:IsHovered() and K.red or K.card)
            draw.SimpleText('✕', 'laws.sub', w / 2, h / 2, K.white, 1, 1)
        end
        x.DoClick = function() f:Remove() end

        local scroll = f:Add('DScrollPanel')
        scroll:SetPos(pad, S(110))
        scroll:SetSize(W - pad * 2, H - S(110) - S(24))
        local bar = scroll:GetVBar()
        bar:SetWide(S(6))
        bar:SetHideButtons(true)
        bar.Paint = function(_, w, h) box(S(3), 0, 0, w, h, Color(255, 255, 255, 10)) end
        bar.btnGrip.Paint = function(s, w, h) box(S(3), 0, 0, w, h, s.Hovered and K.gold or Color(255, 255, 255, 60)) end

        local shown
        local function fill(raw)
            shown = raw
            scroll:Clear()
            local list = parse(raw)
            f.count = #list

            if #list == 0 then
                local e = scroll:Add('DPanel')
                e:Dock(TOP)
                e:SetTall(S(120))
                e.Paint = function(_, w, h) draw.SimpleText('Законов пока нет', 'laws.text', w / 2, h / 2, K.dim, 1, 1) end
                return
            end

            local rowW = W - pad * 2 - S(16)
            for i, law in ipairs(list) do
                local tagW = 0
                if law.tag then
                    surface.SetFont('laws.tag')
                    tagW = surface.GetTextSize(law.tag) + S(24)
                end
                local lines = wrap(law.text, 'laws.text', rowW - S(64) - S(18) - (tagW > 0 and (tagW + S(14)) or 0))
                local lh = S(25)
                local col = law.tag and tagColor(law.tag)

                local row = scroll:Add('DPanel')
                row:Dock(TOP)
                row:DockMargin(0, 0, S(10), S(8))
                row:SetTall(math.max(S(56), #lines * lh + S(26)))
                row.Paint = function(s, w, h)
                    box(S(10), 0, 0, w, h, s:IsHovered() and K.hover or K.card)
                    draw.SimpleText(i, 'laws.num', S(32), h / 2, K.gold, 1, 1)
                    local y = h / 2 - #lines * lh / 2 + lh / 2
                    for n, t in ipairs(lines) do draw.SimpleText(t, 'laws.text', S(64), y + (n - 1) * lh, K.white, 0, 1) end
                    if law.tag then
                        local th = S(32)
                        box(S(8), w - tagW - S(12), h / 2 - th / 2, tagW, th, Color(col.r, col.g, col.b, 36))
                        draw.SimpleText(law.tag, 'laws.tag', w - tagW / 2 - S(12), h / 2, col, 1, 1)
                    end
                end
            end
        end

        f.Think = function(s)
            if (s.nextCheck or 0) > CurTime() then return end
            s.nextCheck = CurTime() + 0.5
            s.mayor = mayorName()
            -- мэр поменял законы — окно обновится само
            local cur = nw.GetGlobal('TheLaws') or ''
            if cur ~= shown then fill(cur) end
        end
    end
end

-- hook.Add('PlayerButtonDown', 'open_laws', function(ply, button)
--     if button != KEY_F3 then return end

-- 	if CLIENT and not IsFirstTimePredicted() then
-- 		return
-- 	end

--     laws_menu:Remove()

-- end)

enccmenu = {
    {
        name = 'Выбросить оружие',
        cat = 'Основное',
        mat = Material('icon16/gun.png'),
        func = function()
            RunConsoleCommand("rp", "drop")
        end,
    },
    {
        name = 'Купить патроны',
        cat = 'Основное',
        mat = Material('icon16/application.png','noclamp'), -- иконка
        func = function() -- что будет при нажатии
            net.Start('eui.BuyAmmo')
            net.SendToServer()            
        end,
    },
    {
        name = 'Вызвать полицию',
        cat = 'Основное',
        mat = Material('icon16/phone_sound.png','noclamp'), -- иконка
        func = function()
            if LocalPlayer():IsCP() then chat.AddText(Color(255,125,125), "Вы не можете вызвать полицию!") return end
            ui.StringRequest("Вызов полиции", "Сообщение полиции?", "", function(text)
                RunConsoleCommand('say', '/911 ', text)
            end)
        end,
    },
    {
        name = 'Рандом', -- название
        cat = 'Основное', -- категория
        mat = Material('icon16/controller.png','noclamp'), -- иконка
        buts = {
            {
                name = 'Бросить кубики',
                mat = Material('icon16/controller.png','noclamp'),
                func = function()
                     RunConsoleCommand('rp','dice')
                end
            },
            {
                name = 'Вытащить карту',
                mat = Material('icon16/controller.png','noclamp'),
                func = function()
                    RunConsoleCommand('rp','cards')
                end
            },
            {
                name = 'Играть в рулетку',
                mat = Material('icon16/controller.png','noclamp'),
                func = function()
                    RunConsoleCommand('rp','roll')
                end
            },
        },
    },
    {
        name = 'Маскировка',
        cat = 'Основное',
        mat = Material('icon16/controller.png','noclamp'), -- иконка
        func = function()
            rp.DisguiseMenu()
        end,
        check = function(pl)
            return pl:GetTeamTable().candisguise
        end,
    },
    {
        name = 'Снять маскировку',
        cat = 'Основное',
        mat = Material('icon16/user_delete.png','noclamp'),
        func = function()
            net.Start('PlayerUnDisguise')
            net.SendToServer()
        end,
        check = function(pl)
            return pl:IsDisguised()
        end,
    },
    {
        name = 'Захват территории',
        cat = 'Основное',
        mat = Material('icon16/flag_red.png','noclamp'), -- иконка
        func = function()
            RunConsoleCommand("eui_start_capture")
        end,
        check = function(pl)
            return pl:GetGang()
        end,
    },
    {
        name = 'Анимации', -- название
        cat = 'Основное', -- категория
        mat = Material('icon16/thumb_up.png','noclamp'), -- иконка
        buts = {
            {
                name = 'Радость',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                     RunConsoleCommand('act2', 'cheer')
                end
            },
            {
                name = 'Смех',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','laugh')
                end
            },
            {
                name = 'Мышца',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','muscle')
                end
            },
            {
                name = 'Зомби',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','zombie')
                end
            },
            {
                name = 'Робот',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','robot')
                end
            },
            {
                name = 'Танец',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','dance')
                end
            },
            {
                name = 'Согласие',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','agree')
                end
            },
            {
                name = 'Крутость',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','becon')
                end
            },
            {
                name = 'Несогласие',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','disagree')
                end
            },
            {
                name = 'Салют',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','salute')
                end
            },
            {
                name = 'Помахать рукой',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','wave')
                end
            },
            {
                name = 'Вперед!',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','forward')
                end
            },
            {
                name = 'Перс',
                mat = Material('icon16/thumb_up.png','noclamp'),
                func = function()
                    RunConsoleCommand('act2','pers')
                end
            },
        },
    },
    {
        name = 'GPS', -- название
        cat = 'Основное', -- категория
        mat = Material('icon16/map.png','noclamp'), -- иконка
        func = function()
            -- все NPC на карте и места города: gamemodes/darkrp/gamemode/modules/rp_npcgps
            if rp.npcgps and rp.npcgps.Open then rp.npcgps.Open() end
        end,
    },
    {
        name = 'Остановить звуки',
        cat = 'Основное',
        mat = Material('icon16/sound_mute.png','noclamp'),
        func = function()
            RunConsoleCommand('stopsound')
        end,
    },
    {
        name = 'Продать все двери',
        cat = 'Основное',
        mat = Material('icon16/door.png','noclamp'), -- иконка
        func = function()
            RunConsoleCommand("rp", "sellall")
        end,
    },
    {
        name = 'Уволить',
        cat = 'Основное',
        mat = Material('icon16/user_delete.png','noclamp'), -- иконка
        func = function()
            ui.PlayerRequest(player.GetAll(), function(pl)
                ui.StringRequest('Уволить', 'Введите причину', '', function(str)
                    cmd.Run('demote', pl:Name(), str)
                end)
            end)
        end,
    },
    {
        name = 'Открыть законы',
        cat = 'Основное',
        mat = Material('icon16/plugin_add.png','noclamp'), -- иконка
        func = function()
            OpenLaws()
        end,
    },
    {
        name = 'Доступ к пропам',
        cat = 'Основное',
        mat = Material('icon16/plugin_add.png','noclamp'), -- иконка
        func = function()
            enc.SharePropMenu()
        end,
    },
    {
        name = 'Позвать администратора',
        cat = 'Основное',
        mat = Material('icon16/shield.png','noclamp'), -- иконка
        func = function()
                ui.StringRequest('Позвать администратора', 'Введите текст', '', function(str)
                    RunConsoleCommand('say','/report ' .. str)
            end)
        end
    },
    {
        name = 'Очистка', -- название
        cat = 'Основное', -- категория
        mat = Material('icon16/bin_closed.png','noclamp'), -- иконка
        buts = {
            {
                name = 'Удалить все энтити',
                mat = Material('icon16/cancel.png','noclamp'),
                func = function()
                     RunConsoleCommand('say','/udalitent')
                end
            },
            {
                name = 'Удалить все пропы',
                mat = Material('icon16/cancel.png','noclamp'),
                func = function()
                    RunConsoleCommand('say','/udalitpropi')
                end
            },
            {
                name = 'Удалить броню/хилку',
                mat = Material('icon16/cancel.png','noclamp'),
                func = function()
                    RunConsoleCommand('say','/udalitros')
                end
            },
        },
    },
    {
        name = 'Подать в розыск',
        cat = 'Полиция',
        mat = Material('icon16/flag_red.png','noclamp'), -- иконка
        func = function()
            ui.PlayerRequest(player.GetAll(), function(pl)
                ui.StringRequest('Подать в розыск', 'Введите причину', '', function(str)
                    RunConsoleCommand("rp", "want" , pl:SteamID(), str)
                end)
            end)
        end,
    },

    {
        name = 'Снять с розыска',
        cat = 'Полиция',
        mat = Material('icon16/flag_green.png','noclamp'), -- иконка
        func = function()
            local tbl = {}

            for k, v in ipairs(player.GetAll()) do
                if v:IsWanted() then
                    tbl[#tbl + 1] = v
                end
            end

            ui.PlayerRequest(tbl, function(pl)
                    RunConsoleCommand("rp", "unwant" , pl:SteamID())
            end)
        end,
    },
    {
        name = 'Запросить ордер',
        cat = 'Полиция',
        mat = Material('icon16/door_in.png','noclamp'), -- иконка
        func = function()
            ui.PlayerRequest(player.GetAll(), function(pl)
                ui.StringRequest('Взять ордер', 'Введите причину', '', function(str)
                    RunConsoleCommand("rp", "warrant" , pl:SteamID(), str)
                end)
            end)
        end,
    },
    {
        name = 'Купить лицензию',
        cat = 'Глава города',
        mat = Material('icon16/money_dollar.png','noclamp'), -- иконка
        func = function()
            RunConsoleCommand("say", "/buylic")
        end,
    },
    {
        name = 'Управление городом',
        cat = 'Глава города',
        mat = Material('icon16/application_add.png','noclamp'), -- иконка
        buts = {
            {
                name = 'Меню мэра',
                mat = Material('icon16/application_add.png','noclamp'),
                func = function()
                    RunConsoleCommand("say", "/mayormenu")
                end
            },
            {
                name = 'Экономика города',
                mat = Material('icon16/chart_line.png','noclamp'),
                func = function()
                    if rp.economy and rp.economy.OpenMenu then rp.economy.OpenMenu() end
                end
            },
        },
    },
    {
        name = 'Администрация', -- название
        cat = 'Администрация', -- категория
        mat = Material('icon16/shield_go.png','noclamp'), -- иконка
        buts = {
            {
                name = 'Логи',
                mat = Material('icon16/shield.png','noclamp'),
                func = function()
                     RunConsoleCommand('ba','logs')
                end
            },
            {
                name = 'Меню',
                mat = Material('icon16/shield.png','noclamp'),
                func = function()
                    RunConsoleCommand('ba','menu')
                end
            },
            {
                name = 'Админзона',
                mat = Material('icon16/shield.png','noclamp'),
                func = function()
                    RunConsoleCommand('ba','sit')
                end
            },
        },
    },
    {
        name = 'Админ-мод',
        cat = 'Администрация',
        mat = Material('icon16/shield.png','noclamp'), -- иконка
        func = function()
            RunConsoleCommand("ba", "adminmode")
        end,
    },
    {
        name = 'Статистика администрации',
        cat = 'Администрация',
        mat = Material('icon16/chart_bar.png','noclamp'),
        func = function()
            RunConsoleCommand('ba', 'adminstats')
        end,
        check = function(pl)
            return pl:HasAccess('M')
        end,
    },
    {
        name = 'Спавны профессий',
        cat = 'Администрация',
        mat = Material('icon16/map_edit.png','noclamp'),
        func = function()
            if rp.jobspawns and rp.jobspawns.Request then rp.jobspawns.Request() end
        end,
        check = function(pl)
            return pl:IsRoot()
        end,
    },
    {
        name = 'Военный транспорт (NPC)',
        cat = 'Администрация',
        mat = Material('icon16/car.png','noclamp'),
        check = function(pl)
            return pl:IsRoot()
        end,
        buts = {
            {
                name = 'Поставить NPC здесь',
                mat = Material('icon16/user_add.png','noclamp'),
                func = function() net.Start('rp.milnpc') net.WriteUInt(1, 3) net.SendToServer() end
            },
            {
                name = 'Добавить точку спавна техники здесь',
                mat = Material('icon16/car_add.png','noclamp'),
                func = function() net.Start('rp.milnpc') net.WriteUInt(2, 3) net.SendToServer() end
            },
            {
                name = 'Убрать все точки спавна техники',
                mat = Material('icon16/car_delete.png','noclamp'),
                func = function()
                    ui.BoolRequest('Точки спавна', 'Удалить все точки спавна военной техники?', function(ok)
                        if ok then net.Start('rp.milnpc') net.WriteUInt(3, 3) net.SendToServer() end
                    end)
                end
            },
            {
                name = 'Убрать NPC',
                mat = Material('icon16/user_delete.png','noclamp'),
                func = function()
                    ui.BoolRequest('Военный транспорт', 'Убрать NPC «Военный транспорт» вместе с точками спавна?', function(ok)
                        if ok then net.Start('rp.milnpc') net.WriteUInt(4, 3) net.SendToServer() end
                    end)
                end
            },
        },
    },
    {
        name = 'Спавны КПЗ',
        cat = 'Администрация',
        mat = Material('icon16/lock_edit.png','noclamp'),
        func = function()
            if rp.kpzspawns and rp.kpzspawns.Request then rp.kpzspawns.Request() end
        end,
        check = function(pl)
            return pl:IsRoot()
        end,
    },
    {
        name = 'Выдать донат всем',
        cat = 'Администрация',
        mat = Material('icon16/coins_add.png','noclamp'),
        func = function()
            ui.StringRequest('Выдать донат всем', 'Сколько донат рублей выдать каждому игроку онлайн?', '30', function(text)
                local n = math.floor(tonumber(text) or 0)
                if n < 1 or n > 1000 then
                    LocalPlayer():ChatPrint('Сумма должна быть от 1 до 1000.')
                    return
                end
                ui.BoolRequest('Подтверждение', 'Вы уверены, что хотите выдать ' .. n .. ' донат рублей всем игрокам (' .. #player.GetHumans() .. ' онлайн)?', function(ok)
                    if not ok then return end
                    net.Start('kyl.GiveAllDonate')
                    net.WriteUInt(n, 16)
                    net.SendToServer()
                end)
            end)
        end,
        check = function(pl)
            return pl:IsRoot()
        end,
    },
    {
        name = 'Начать мятеж',
        cat = 'Военные',
        mat = Material('icon16/door.png','noclamp'), -- иконка
        func = function()
            if nw.GetGlobal('loyality') > 30 then
                LocalPlayer():ChatPrint('Сейчас хорошая лояльность, ' .. nw.GetGlobal('loyality') .. '%!')

                return
            end

            ui.BoolRequest('Начать мятеж.', 'Вы действительно хотите начать мятеж?', function(bool)
                if not bool then return end
                
                net.Start('mayor_system:startRebellion')
                net.SendToServer()
            end)
        end,
    },
    {
        name = 'Лояльность',
        cat = 'Военные',
        mat = Material('icon16/bin_closed.png','noclamp'),
        buts = {
            {
                name = 'Выразить недовольство мэру (-10%)',
                mat = Material('icon16/cancel.png','noclamp'),
                func = function()
                    net.Start('mayor_system:militaryLoyality')
                    net.WriteUInt(1, 2)
                    net.SendToServer()
                end
            },
            {
                name = 'Где выплаты?',
                mat = Material('icon16/cancel.png','noclamp'),
                func = function()
                    net.Start('mayor_system:militaryLoyality')
                    net.WriteUInt(2, 2)
                    net.SendToServer()
                end
            },
            {
                name = 'Мэр, где, бл%%ь, боеприпасы?',
                mat = Material('icon16/cancel.png','noclamp'),
                func = function()
                    net.Start('mayor_system:militaryLoyality')
                    net.WriteUInt(3, 2)
                    net.SendToServer()
                end
            },
        },
    },
    {
        name = 'Бизнес «Озон»',
        cat = 'Бизнес',
        mat = Material('icon16/chart_bar.png','noclamp'),
        func = function()
            if rp.ozon and rp.ozon.OpenMenu then rp.ozon.OpenMenu() end
        end,
    },
    {
        name = 'Бизнес «АЗС»',
        cat = 'Бизнес',
        mat = Material('icon16/car.png','noclamp'),
        func = function()
            if rp.azs and rp.azs.OpenMenu then rp.azs.OpenMenu() end
        end,
    },
    {
        name = 'Меню организации',
        cat = 'Персонаж',
        mat = Material('icon16/group.png','noclamp'),
        func = function()
            local pl = LocalPlayer()
            if pl:GetGang() == nil then
                ui.StringRequest('Создать Организацию', 'Хотите создать Организацию, стоимость: ' .. rp.FormatMoney(rp.cfg.OrgCost) .. '?\n Напишите название вашей Организации.', '', function(resp)
                    net.Start('eui.gang:Create')
                    net.WriteString(resp)
                    net.SendToServer()
                end)
                return
            end
            if openOrg then openOrg() end
        end,
    },
    {
        name = 'Навыки',
        cat = 'Персонаж',
        mat = Material('icon16/chart_curve.png','noclamp'),
        func = function()
            if rp.skills and rp.skills.OpenMenu then rp.skills.OpenMenu() end
        end,
    },
    {
        name = 'Ежедневный бонус',
        cat = 'Персонаж',
        mat = Material('icon16/calendar.png','noclamp'),
        func = function()
            if rp.daily and rp.daily.OpenMenu then rp.daily.OpenMenu() end
        end,
    },
    {
        name = 'Голосовой фон',
        cat = 'Персонаж',
        mat = Material('icon16/sound.png','noclamp'),
        func = function()
            if rp.voicebg and rp.voicebg.OpenMenu then rp.voicebg.OpenMenu() end
        end,
    },
    {
        name = 'Фон в TAB',
        cat = 'Персонаж',
        mat = Material('icon16/picture.png','noclamp'),
        func = function()
            if rp.tabbg and rp.tabbg.OpenMenu then rp.tabbg.OpenMenu() end
        end,
    },
    {
        name = 'Работа адвоката',
        cat = 'Адвокат',
        mat = Material('icon16/user_suit.png','noclamp'),
        func = function()
            if rp.kpz and rp.kpz.OpenMenu then rp.kpz.OpenMenu() end
        end,
    },
    {
        name = 'Выдать кредит',
        cat = 'Банкир',
        mat = Material('icon16/money.png','noclamp'),
        func = function()
            if rp.loans and rp.loans.OpenBankerMenu then rp.loans.OpenBankerMenu() end
        end,
    },
    {
        name = 'Меню спонсора',
        cat = 'Персонаж',
        mat = Material('icon16/star.png','noclamp'),
        func = function()
            if rp.sponsor and rp.sponsor.OpenMenu then rp.sponsor.OpenMenu() end
        end,
        check = function(pl)
            return rp.sponsor and rp.sponsor.Can and rp.sponsor.Can(pl)
        end,
    },    {
        name = 'Политический режим',
        cat = 'Депутат',
        mat = Material('icon16/door.png','noclamp'), -- иконка
        func = function()
            mayor_system.DeputatsMenu()
        end,
    },
    {
        name = 'Оценка госорганов',
        cat = 'Следственный комитет',
        mat = Material('icon16/star.png','noclamp'),
        func = function()
            if rp.govrate and rp.govrate.Open then rp.govrate.Open() end
        end,
    },
    {
        name = 'Планшет гос. структур',
        cat = 'Полиция',
        mat = Material('icon16/application_view_detail.png', 'noclamp'),
        func = function()
            net.Start('rp.govtablet.Open')
            net.SendToServer()
        end,
    },
    {
        name = 'Дурка: добавить спавн шизов',
        cat = 'Администрация',
        mat = Material('icon16/add.png', 'noclamp'),
        func = function()
            net.Start('rp.durka.AdminAct')
            net.WriteString('add_asylum')
            net.SendToServer()
        end,
    },
    {
        name = 'Дурка: добавить точку выхода',
        cat = 'Администрация',
        mat = Material('icon16/door_out.png', 'noclamp'),
        func = function()
            net.Start('rp.durka.AdminAct')
            net.WriteString('add_exit')
            net.SendToServer()
        end,
    },
    {
        name = 'Дурка: удалить ближайшую точку',
        cat = 'Администрация',
        mat = Material('icon16/delete.png', 'noclamp'),
        func = function()
            net.Start('rp.durka.AdminAct')
            net.WriteString('del_nearest')
            net.SendToServer()
        end,
    },
    {
        name = 'Дурка: очистить все точки',
        cat = 'Администрация',
        mat = Material('icon16/bin.png', 'noclamp'),
        func = function()
            net.Start('rp.durka.AdminAct')
            net.WriteString('clear_all')
            net.SendToServer()
        end,
    },
    {
        name = 'Судебные дела',
        cat = 'Судья',
        mat = Material('icon16/script.png','noclamp'),
        func = function()
            if rp.court and rp.court.OpenJudge then rp.court.OpenJudge() end
        end,
    },
}

enccmenu.sorted = {
    {
        name = 'Основное',
    },
    {
        name = 'Персонаж',
    },
    {
        name = 'Полиция',
        checkcat = function(pl)
            return pl:isCP()
        end,
    },
    {
        name = 'Глава города',
        checkcat = function(pl)
            return pl:Team() == TEAM_MAYOR
        end,
    },
    {
        name = 'Военные',
        checkcat = function(pl)
            return mayor_system.militaryLeaders[pl:Team()]
        end,
    },
    {
        name = 'Депутат',
        checkcat = function(pl)
            return pl:Team() == TEAM_DEP
        end,
    },
    {
        name = 'Адвокат',
        checkcat = function(pl)
            return TEAM_LAWYER and pl:Team() == TEAM_LAWYER
        end,
    },
    {
        name = 'Следственный комитет',
        checkcat = function(pl)
            return TEAM_LEYPOLICE and pl:Team() == TEAM_LEYPOLICE
        end,
    },
    {
        name = 'Судья',
        checkcat = function(pl)
            return TEAM_SUD and pl:Team() == TEAM_SUD
        end,
    },
    {
        name = 'Банкир',
        checkcat = function(pl)
            return TEAM_BANKER and pl:Team() == TEAM_BANKER
        end,
    },
    {
        name = 'Бизнес',
        checkcat = function(pl)
            return GetGlobalEntity('rp_ozon_owner') == pl or GetGlobalEntity('rp_azs_owner') == pl
        end,
    },
    {
        name = 'Администрация',
        checkcat = function(pl)
            return pl:IsAdmin() or pl:HasAccess('m')
        end,
    },
}

if SERVER then
    util.AddNetworkString('eui.BuyAmmo')

    net.Receive('eui.BuyAmmo', function(_, pl)
        if pl:GetMoney() < 1000 then return end

        print(pl:GetActiveWeapon().Primary.Ammo)
        pl:GiveAmmo(50, pl:GetActiveWeapon().Primary.Ammo)
        pl:AddMoney(-1000)
    end)
end

--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher
