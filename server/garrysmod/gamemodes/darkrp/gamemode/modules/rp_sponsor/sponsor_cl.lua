-- "gamemodes\\darkrp\\gamemode\\modules\\rp_sponsor\\sponsor_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Меню спонсора (клиент)
rp.sponsor = rp.sponsor or {}
local S = rp.sponsor

local function send(act, fn)
    net.Start('rp.sponsor.Act') net.WriteUInt(act, 3) if fn then fn() end net.SendToServer()
end

function S.OpenMenu()
    local U = rp.cui
    local s, C = U.s, U.col
    local W, H = s(820), s(640)
    local f = U.frame('Меню спонсора', 'Привилегия «Спонсор»: оружие, здоровье, модели и транспорт.', W, H)

    local tabs = f:Add('Panel')
    tabs:SetPos(s(28), s(100))
    tabs:SetSize(W - s(56), s(40))

    local body = f:Add('Panel')
    body:SetPos(s(28), s(150))
    body:SetSize(W - s(56), H - s(150) - s(28))

    local cur
    local function clearBody() body:Clear() end

    -- строка поиска + прокручиваемый список
    local function searchList(placeholder, fill)
        local e = body:Add('DTextEntry')
        e:Dock(TOP)
        e:SetTall(s(40))
        e:SetFont('MKfont.16')
        e:SetDrawLanguageID(false)
        e.Paint = function(self, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            if self:GetText() == '' and not self:HasFocus() then draw.SimpleText(placeholder, 'MKfont.16', s(12), h / 2, C.dim, 0, 1) end
            self:DrawTextEntryText(color_white, C.red, color_white)
        end
        if e.SetTextInset then e:SetTextInset(s(12), 0) end
        local sc = body:Add('DScrollPanel')
        sc:Dock(FILL)
        sc:DockMargin(0, s(8), 0, 0)
        local bar = sc:GetVBar()
        bar:SetWide(s(4))
        bar:SetHideButtons(true)
        bar.Paint = function() end
        bar.btnGrip.Paint = function(_, w, h) U.RNDX.Draw(2, 0, 0, w, h, Color(255, 255, 255, 40)) end
        local function refresh() sc:Clear() fill(sc, string.lower(e:GetText())) end
        e.OnChange = refresh
        refresh()
    end

    local function row(parent, title, sub, btnText, onClick)
        local r = parent:Add('DPanel')
        r:Dock(TOP)
        r:DockMargin(0, 0, s(6), s(4))
        r:SetTall(s(44))
        r.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            draw.SimpleText(title, 'MKfont.16', s(14), sub and h / 2 - s(8) or h / 2, color_white, 0, 1)
            if sub then draw.SimpleText(sub, 'MKfont.14', s(14), h / 2 + s(10), C.dim, 0, 1) end
        end
        local b = U.button(r, btnText, nil, onClick, C.red)
        b:Dock(RIGHT)
        b:DockMargin(0, s(6), s(6), s(6))
        b:SetWide(s(120))
    end

    local pages = {}
    pages[1] = {'Оружие', function()
        local all = S.Weapons()
        searchList('Поиск оружия…', function(sc, q)
            local n = 0
            for _, w in ipairs(all) do
                if q == '' or string.find(string.lower(w.name .. ' ' .. w.class .. ' ' .. w.cat), q, 1, true) then
                    n = n + 1
                    if n > 300 then break end
                    row(sc, w.name, w.cat, 'Взять', function() send(1, function() net.WriteString(w.class) end) end)
                end
            end
        end)
    end}
    pages[2] = {'Здоровье и броня', function()
        local function block(title, act, maxv, getv)
            local p = body:Add('DPanel')
            p:Dock(TOP)
            p:DockMargin(0, 0, 0, s(10))
            p:SetTall(s(96))
            p.Paint = function(_, w, h)
                U.RNDX.Draw(8, 0, 0, w, h, C.base)
                draw.SimpleText(title, 'MKfont.18', s(16), s(22), color_white, 0, 1)
                draw.SimpleText('Сейчас: ' .. getv() .. '  ·  максимум ' .. maxv .. '  ·  раз в ' .. (S.Cooldown[act == 2 and 'hp' or 'armor']) .. ' сек.', 'MKfont.14', s(16), s(46), C.dim, 0, 1)
            end
            local x = s(16)
            for _, v in ipairs({25, 50, maxv}) do
                local b = U.button(p, (v == maxv and 'Полностью (' .. v .. ')' or ('+' .. v)), nil, function()
                    send(act, function() net.WriteUInt(v == maxv and maxv or math.min(maxv, getv() + v), 8) end)
                end, C.red)
                b:SetPos(x, s(58))
                b:SetSize(s(150), s(30))
                x = x + s(160)
            end
        end
        block('Здоровье', 2, S.HPMax, function() return LocalPlayer():Health() end)
        block('Броня', 3, S.ArmorMax, function() return LocalPlayer():Armor() end)
    end}
    local function modelGrid(models, empty)
        if #models == 0 then
            local l = body:Add('DLabel')
            l:Dock(TOP)
            l:SetFont('MKfont.16')
            l:SetTextColor(C.dim)
            l:SetText(empty)
            l:SizeToContents()
            return
        end
        local sc = body:Add('DScrollPanel')
        sc:Dock(FILL)
        local grid = sc:Add('DIconLayout')
        grid:Dock(TOP)
        grid:SetSpaceX(s(6))
        grid:SetSpaceY(s(6))
        for _, m in ipairs(models) do
            local ic = grid:Add('SpawnIcon')
            ic:SetSize(s(84), s(84))
            ic:SetModel(m.model)
            ic:SetTooltip(m.name)
            ic.DoClick = function() send(4, function() net.WriteString(m.model) end) end
        end
    end
    pages[3] = {'Модели', function()
        local list = {}
        for name, path in SortedPairs(player_manager.AllValidModels()) do
            if not S.IsJobModel(path) then list[#list + 1] = {name = name, model = path} end   -- модели профессий не показываем
        end
        searchList('Поиск модели…', function(sc, q)
            local grid = sc:Add('DIconLayout')
            grid:Dock(TOP)
            grid:SetSpaceX(s(6))
            grid:SetSpaceY(s(6))
            local n = 0
            for _, m in ipairs(list) do
                if q == '' or string.find(string.lower(m.name .. ' ' .. m.model), q, 1, true) then
                    n = n + 1
                    if n > 240 then break end
                    local ic = grid:Add('SpawnIcon')
                    ic:SetSize(s(84), s(84))
                    ic:SetModel(m.model)
                    ic:SetTooltip(m.name)
                    ic.DoClick = function() send(4, function() net.WriteString(m.model) end) end
                end
            end
        end)
    end}
    pages[4] = {'Уникальные', function()
        modelGrid(S.Unique, 'Уникальные модели спонсора скоро появятся.')
    end}
    pages[5] = {'Транспорт', function()
        local all = S.Vehicles()
        searchList('Поиск транспорта…', function(sc, q)
            local n = 0
            for _, v in ipairs(all) do
                if q == '' or string.find(string.lower(v.name .. ' ' .. v.cat), q, 1, true) then
                    n = n + 1
                    if n > 300 then break end
                    row(sc, v.name, v.cat, 'Создать', function()
                        send(5, function() net.WriteString(v.id) net.WriteString(v.kind) end)
                        U.close()
                    end)
                end
            end
        end)
    end}

    local function open(i)
        cur = i
        clearBody()
        pages[i][2]()
    end
    local tw = (W - s(56) - s(8) * (#pages - 1)) / #pages
    for i, p in ipairs(pages) do
        local b = U.button(tabs, p[1], nil, function() open(i) end)
        b:SetPos((i - 1) * (tw + s(8)), 0)
        b:SetSize(tw, s(40))
        local old = b.Paint
        b.Paint = function(self, w, h)
            if cur == i then U.RNDX.Draw(8, 0, 0, w, h, C.red) draw.SimpleText(p[1], 'MKfont.16', w / 2, h / 2, color_white, 1, 1) return end
            old(self, w, h)
        end
    end
    open(1)
end

net.Receive('rp.sponsor.Open', function() S.OpenMenu() end)
