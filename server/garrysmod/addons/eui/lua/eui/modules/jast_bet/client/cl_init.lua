-- "addons\\eui\\lua\\eui\\modules\\jast_bet\\client\\cl_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- JUSTBET: слева матчи или история, справа купон (команда, сумма, возможный выигрыш).
local RNDX = include('autorun/client/rndx.lua')
local J = eui.JustBet

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 22, 30}) do
        surface.CreateFont('jb.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('jb.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'eui.JustBet:OnScreenSizeChanged', fonts)

local C = {bg = Color(14, 15, 18, 224), side = Color(16, 17, 20, 225), card = Color(22, 23, 27, 220), card2 = Color(30, 32, 37, 235), line = Color(255, 255, 255, 24),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), redH = Color(205, 58, 56), green = Color(80, 190, 110), gold = Color(240, 190, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white) end
local function mix(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function hv(p, on) p.hvf = math.Approach(p.hvf or 0, on and 1 or 0, FrameTime() * 8) return p.hvf end
local function money(n) return rp.FormatMoney(math.floor(n)) end
-- буквы строки по одной (библиотеки utf8 на сервере нет)
local function chars(s)
    local t = {}
    for c in s:gmatch('[%z\1-\127\194-\244][\128-\191]*') do t[#t + 1] = c end
    return t
end
local function ulen(s) return #chars(s) end
local function usub(s, a, b)
    local t = chars(s)
    return table.concat(t, '', a, math.min(b, #t))
end

local function fit(txt, font, w)
    surface.SetFont(font)
    if surface.GetTextSize(txt) <= w then return txt end
    local n = ulen(txt)
    while n > 1 do
        n = n - 1
        local t = usub(txt, 1, n)
        if surface.GetTextSize(t .. '…') <= w then return t .. '…' end
    end
    return txt
end

local fr
local st = {open = {}, coof = {}, bets = {}, hist = {}, tab = 1}

-- кружок команды с первой буквой
local function badge(name, col, x, y, s)
    box(s / 2, x, y, s, s, Color(col.r, col.g, col.b, 60))
    draw.SimpleText(usub(name, 1, 1):upper(), 'jb.B18', x + s / 2, y + s / 2, Color(col.r, col.g, col.b), 1, 1)
end

local function build()
    if not IsValid(fr) then return end
    local sc = fr.Scroll
    sc:Clear()
    fr.EmptyText = nil
    if st.pick and (not st.open[st.pick.match] or st.bets[st.pick.match]) then st.pick = nil end

    if st.tab == 1 then
        local list = {}
        for k, m in pairs(J.cfg.matches) do
            if st.open[k] and st.coof[k] then list[#list + 1] = {k = k, m = m, left = st.open[k].hour * 60 + st.open[k].min} end
        end
        table.sort(list, function(a, b) return a.left < b.left end)
        for _, it in ipairs(list) do
            local k, m, left = it.k, it.m, it.left
            local bet = st.bets[k]
            local row = sc:Add('EditablePanel')
            row:Dock(TOP)
            row:DockMargin(0, 0, S(12), S(10))
            row:SetTall(S(92))
            row.Paint = function(_, w, h)
                box(S(14), 0, 0, w, h, C.card)
                box(S(10), S(14), S(16), S(60), S(60), C.side)
                eui.DrawMaterial(m.gameIcon, S(25), S(27), S(38), S(38))
                draw.SimpleText(m.start, 'jb.B18', S(90), h / 2 - S(11), C.white, 0, 1)
                draw.SimpleText(left >= 60 and ('через ' .. math.floor(left / 60) .. ' ч ' .. left % 60 .. ' м') or ('через ' .. left .. ' мин'), 'jb.F14', S(90), h / 2 + S(12), left <= 15 and C.gold or C.dim, 0, 1)
            end
            local x0, gap = S(210), S(10)
            local bw = math.floor((fr.ListW - S(12) - x0 - S(14) - gap) / 2)
            for i = 1, 2 do
                local team, col = m['team' .. i], m['color' .. i]
                local cf = st.coof[k][team] or 1
                local b = row:Add('DButton')
                b:SetText('')
                b:SetPos(x0 + (i - 1) * (bw + gap), S(14))
                b:SetSize(bw, S(64))
                b.Paint = function(s, w, h)
                    local on = (st.pick and st.pick.match == k and st.pick.team == team) or (bet and bet.team == team)
                    box(S(12), 0, 0, w, h, on and C.red or mix(hv(s, s:IsHovered() and not bet), C.side, C.card2))
                    badge(team, on and C.white or col, S(12), h / 2 - S(18), S(36))
                    draw.SimpleText(fit(team, 'jb.B16', w - S(140)), 'jb.B16', S(60), bet and on and h / 2 - S(9) or h / 2, (bet and not on) and C.dim or C.white, 0, 1)
                    if bet and on then draw.SimpleText('ваша ставка ' .. money(bet.money), 'jb.F14', S(60), h / 2 + S(11), Color(255, 255, 255, 200), 0, 1) end
                    draw.SimpleText(string.format('x%.2f', cf), 'jb.B18', w - S(14), h / 2, on and C.white or C.gold, 2, 1)
                end
                b.DoClick = function()
                    if bet then return end
                    surface.PlaySound('ui/buttonclick.wav')
                    st.pick = {match = k, team = team, coof = cf}
                end
            end
        end
        if #list == 0 then fr.EmptyText = 'Сегодня матчей больше нет — новые начнутся завтра' end
    else
        -- активные ставки (матч ещё не сыгран)
        local act = {}
        for k, b in pairs(st.bets or {}) do
            local m = J.cfg.matches[k]
            if m and b then act[#act + 1] = {k = k, m = m, b = b} end
        end
        table.sort(act, function(a, b) return tostring(a.m.start) < tostring(b.m.start) end)
        for _, it in ipairs(act) do
            local m, b = it.m, it.b
            local cf = st.coof[it.k] and st.coof[it.k][b.team] or 1
            local row = sc:Add('EditablePanel')
            row:Dock(TOP)
            row:DockMargin(0, 0, S(12), S(8))
            row:SetTall(S(72))
            row.Paint = function(_, w, h)
                box(S(12), 0, 0, w, h, C.card)
                box(S(3), 0, S(14), S(5), h - S(28), C.gold)
                if m.gameIcon then eui.DrawMaterial(m.gameIcon, S(22), h / 2 - S(16), S(32), S(32)) end
                draw.SimpleText(m.team1 .. '  —  ' .. m.team2, 'jb.B16', S(72), h / 2 - S(11), C.white, 0, 1)
                draw.SimpleText('Ставка на ' .. tostring(b.team) .. string.format(' (x%.2f), выигрыш ', cf) .. money((tonumber(b.money) or 0) * cf), 'jb.F14', S(72), h / 2 + S(12), C.dim, 0, 1)
                draw.SimpleText(money(tonumber(b.money) or 0), 'jb.B18', w - S(20), h / 2 - S(11), C.gold, 2, 1)
                draw.SimpleText('ожидает · матч в ' .. tostring(m.start), 'jb.F14', w - S(20), h / 2 + S(12), C.dim, 2, 1)
            end
        end
        for i = #st.hist, 1, -1 do
            local v = st.hist[i]
            local won = v.win == v.bet
            local m = J.GetItemByName(v.team1)
            local row = sc:Add('EditablePanel')
            row:Dock(TOP)
            row:DockMargin(0, 0, S(12), S(8))
            row:SetTall(S(72))
            row.Paint = function(_, w, h)
                box(S(12), 0, 0, w, h, C.card)
                box(S(3), 0, S(14), S(5), h - S(28), won and C.green or C.red)
                if m and m.gameIcon then eui.DrawMaterial(m.gameIcon, S(22), h / 2 - S(16), S(32), S(32)) end
                draw.SimpleText(v.team1 .. '  —  ' .. v.team2, 'jb.B16', S(72), h / 2 - S(11), C.white, 0, 1)
                draw.SimpleText('Вы ставили на ' .. tostring(v.bet) .. ', победила ' .. tostring(v.win), 'jb.F14', S(72), h / 2 + S(12), C.dim, 0, 1)
                draw.SimpleText((won and '+' or '-') .. money(tonumber(v.money) or 0), 'jb.B18', w - S(20), h / 2 - S(11), won and C.green or C.redH, 2, 1)
                draw.SimpleText(tostring(v.date), 'jb.F14', w - S(20), h / 2 + S(12), C.dim, 2, 1)
            end
        end
        if #st.hist == 0 and #act == 0 then fr.EmptyText = 'Вы ещё не делали ставок' end
    end
end

local function open()
    if IsValid(fr) then return build() end
    st.pick = nil
    st.tab = 1
    fr = vgui.Create('EditablePanel')
    local W, H = math.min(S(1440), ScrW() - 20), math.min(S(840), ScrH() - 20)
    fr:SetSize(W, H)
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.15)
    fr.Think = function(s) if input.IsKeyDown(KEY_ESCAPE) then s:Remove() gui.HideGameUI() end end
    fr.Paint = function(_, w, h)
        box(S(18), 0, 0, w, h, C.bg)
        outl(S(18), 0, 0, w, h, C.line)
        box(S(10), S(28), S(24), S(46), S(46), C.red)
        ico('trophy', S(39), S(35), S(24))
        draw.SimpleText('JUSTBET', 'jb.B30', S(90), S(38), C.white, 0, 1)
        draw.SimpleText('Ставки на матчи за игровую валюту', 'jb.F16', S(90), S(64), C.dim, 0, 1)
        local txt = money(LocalPlayer():GetMoney())
        surface.SetFont('jb.B18')
        local bw = surface.GetTextSize(txt) + S(58)
        local x = w - S(90) - bw
        box(S(10), x, S(26), bw, S(42), C.card)
        ico('wallet', x + S(14), S(37), S(20), C.green)
        draw.SimpleText(txt, 'jb.B18', x + S(44), S(47), C.white, 0, 1)
    end
    local x = fr:Add('DButton')
    x:SetText('')
    x:SetSize(S(42), S(42))
    x:SetPos(W - S(68), S(26))
    x.DoClick = function() fr:Remove() end
    x.Paint = function(s, w, h)
        box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.card, C.red))
        draw.SimpleText('✕', 'jb.B18', w / 2, h / 2, C.white, 1, 1)
    end
    local tx = S(28)
    for i, name in ipairs({'Матчи', 'Мои ставки'}) do
        local b = fr:Add('DButton')
        b:SetText('')
        surface.SetFont('jb.B16')
        local bw = surface.GetTextSize(name) + S(44)
        b:SetSize(bw, S(40))
        b:SetPos(tx, S(96))
        tx = tx + bw + S(10)
        b.DoClick = function() st.tab = i build() end
        b.Paint = function(s, w, h)
            box(S(10), 0, 0, w, h, st.tab == i and C.red or mix(hv(s, s:IsHovered()), C.card, C.card2))
            draw.SimpleText(name, 'jb.B16', w / 2, h / 2, C.white, 1, 1)
        end
    end

    local PW = S(380)
    fr.ListW = W - PW - S(80)
    local sc = fr:Add('DScrollPanel')
    sc:SetPos(S(28), S(152))
    sc:SetSize(fr.ListW, H - S(180))
    sc.PaintOver = function(_, w, h) if fr.EmptyText then draw.SimpleText(fr.EmptyText, 'jb.F22', w / 2, h / 2, C.dim, 1, 1) end end
    local bar = sc:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) box(S(3), 0, 0, w, h, C.side) end
    bar.btnGrip.Paint = function(_, w, h) box(S(3), 0, 0, w, h, C.red) end
    fr.Scroll = sc

    -- купон
    local cp = fr:Add('EditablePanel')
    cp:SetPos(W - PW - S(28), S(96))
    cp:SetSize(PW, H - S(124))
    local entry
    local function sum() return math.floor(tonumber(IsValid(entry) and entry:GetValue() or '') or 0) end
    local function problem()
        local n = sum()
        if n < J.cfg.price.min then return 'Минимум ' .. money(J.cfg.price.min) end
        if n > J.cfg.price.max then return 'Максимум ' .. money(J.cfg.price.max) end
        if not LocalPlayer():CanAfford(n) then return 'Не хватает денег' end
    end
    cp.Paint = function(_, w, h)
        box(S(16), 0, 0, w, h, C.side)
        draw.SimpleText('Купон', 'jb.B22', S(22), S(34), C.white, 0, 1)
        local p = st.pick
        if not p then
            ico('flag', w / 2 - S(30), h / 2 - S(70), S(60), Color(255, 255, 255, 30))
            draw.SimpleText('Выберите команду', 'jb.B18', w / 2, h / 2 + S(14), C.dim, 1, 1)
            draw.SimpleText('нажмите на неё в списке матчей', 'jb.F14', w / 2, h / 2 + S(38), Color(255, 255, 255, 80), 1, 1)
            return
        end
        local m = J.cfg.matches[p.match]
        box(S(12), S(18), S(66), w - S(36), S(96), C.card)
        draw.SimpleText(fit(m.team1 .. ' — ' .. m.team2, 'jb.F14', w - S(70)), 'jb.F14', S(34), S(90), C.dim, 0, 1)
        draw.SimpleText(fit(p.team, 'jb.B18', w - S(150)), 'jb.B18', S(34), S(122), C.white, 0, 1)
        draw.SimpleText(string.format('x%.2f', p.coof), 'jb.B22', w - S(34), S(122), C.gold, 2, 1)
        draw.SimpleText('Сумма ставки', 'jb.F14', S(22), S(188), C.dim, 0, 1)
        draw.SimpleText('Возможный выигрыш', 'jb.F14', S(22), S(370), C.dim, 0, 1)
        draw.SimpleText(money(sum() * p.coof), 'jb.B30', S(22), S(402), C.green, 0, 1)
    end
    local body = cp:Add('EditablePanel')
    body:SetPos(S(18), S(204))
    body:SetSize(PW - S(36), cp:GetTall() - S(222))
    cp.Think = function() body:SetVisible(st.pick ~= nil) end
    local bw = body:GetWide()
    entry = body:Add('DTextEntry')
    entry:SetPos(0, 0)
    entry:SetSize(bw, S(56))
    entry:SetNumeric(true)
    entry:SetFont('jb.B22')
    entry:SetValue(J.cfg.price.min)
    entry.Paint = function(s, w, h)
        box(S(12), 0, 0, w, h, C.card)
        outl(S(12), 0, 0, w, h, s:HasFocus() and C.red or C.line)
        s:DrawTextEntryText(C.white, C.red, C.white)
    end
    local quick = {{'Мин.', function() return J.cfg.price.min end}, {'+100к', function() return sum() + 100000 end}, {'+1млн', function() return sum() + 1000000 end},
        {'Всё', function() return math.min(LocalPlayer():GetMoney(), J.cfg.price.max) end}}
    local qg = S(8)
    local qw = math.floor((bw - qg * 3) / 4)
    for i, q in ipairs(quick) do
        local b = body:Add('DButton')
        b:SetText('')
        b:SetPos((i - 1) * (qw + qg), S(68))
        b:SetSize(qw, S(42))
        b.Paint = function(s, w, h)
            box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.card, C.card2))
            draw.SimpleText(q[1], 'jb.B14', w / 2, h / 2, C.white, 1, 1)
        end
        b.DoClick = function() entry:SetValue(math.Clamp(math.floor(q[2]()), 0, J.cfg.price.max)) end
    end
    local go = body:Add('DButton')
    go:SetText('')
    go:SetSize(bw, S(62))
    go:SetPos(0, body:GetTall() - S(62))
    go.Paint = function(s, w, h)
        local bad = problem()
        box(S(12), 0, 0, w, h, bad and C.card or mix(hv(s, s:IsHovered()), C.red, C.redH))
        draw.SimpleText(bad or ('Поставить ' .. money(sum())), 'jb.B18', w / 2, h / 2, bad and C.dim or C.white, 1, 1)
    end
    go.DoClick = function()
        if problem() or not st.pick or (go.cd or 0) > CurTime() then return end
        go.cd = CurTime() + 1
        net.Start('eui.JustBet:PlaceBet')
            net.WriteUInt(st.pick.match, 6)
            net.WriteString(st.pick.team)
            net.WriteUInt(sum(), 32)
        net.SendToServer()
    end
    build()
end

net.Receive('eui.JustBet:OpenMenu', function()
    st.open, st.coof, st.bets, st.hist = eui.nets.ReadTable(), eui.nets.ReadTable(), eui.nets.ReadTable(), eui.nets.ReadTable()
    open()
end)
