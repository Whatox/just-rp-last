-- "gamemodes\\darkrp\\gamemode\\modules\\rp_court\\court_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.court = rp.court or {}
local C = rp.court
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 22}) do
        surface.CreateFont('ct.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('ct.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'court.fonts', fonts)

local K = {bg = Color(24, 22, 23, 242), card = Color(34, 32, 33, 250), card2 = Color(44, 42, 43), field = Color(30, 29, 30),
    line = Color(255, 255, 255, 22), white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42),
    green = Color(80, 190, 110), gold = Color(245, 195, 70), blue = Color(80, 140, 220)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or K.white) end
local function mmss(t) t = math.max(0, math.ceil(t)) return string.format('%d:%02d', t / 60, t % 60) end

-- объявления суда в чате
net.Receive('court.Announce', function()
    chat.AddText(Color(245, 195, 70), '[Суд] ', color_white, net.ReadString())
    surface.PlaySound('buttons/blip1.wav')
end)

local function readCase()
    return {id = net.ReadUInt(16), status = net.ReadString(), pSid = net.ReadString(), pName = net.ReadString(),
        dSid = net.ReadString(), dName = net.ReadString(), article = net.ReadUInt(5), text = net.ReadString(),
        at = net.ReadFloat(), clock = net.ReadString(), verdict = net.ReadString(), created = net.ReadUInt(32)}
end

local function window(title, icon, w, h)
    local f = vgui.Create('EditablePanel')
    f:SetSize(S(w), S(h))
    f:Center()
    f:MakePopup()
    f.OnKeyCodePressed = function(self, k) if k == KEY_ESCAPE then self:Remove() end end
    f.Paint = function(_, pw, ph)
        if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, pw, ph, nil, S(14), S(14), S(14), S(14)) end
        box(S(14), 0, 0, pw, ph, K.bg)
        outl(S(14), 0, 0, pw, ph, K.line)
        local tx = S(28)
        if ico(icon, S(24), S(22), S(32), K.gold) then tx = S(66) end
        draw.SimpleText(title, 'ct.B22', tx, S(38), K.white, 0, 1)
    end
    local x = f:Add('DButton')
    x:SetSize(S(32), S(32))
    x:SetPos(S(w) - S(52), S(22))
    x:SetText('')
    x.Paint = function(self, bw, bh) box(S(8), 0, 0, bw, bh, self:IsHovered() and K.red or K.card2) draw.SimpleText('✕', 'ct.F16', bw / 2, bh / 2, K.white, 1, 1) end
    x.DoClick = function() f:Remove() end
    return f
end

local function button(parent, text, col, fn, dis)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local d = isfunction(dis) and dis() or dis
        self.lh = Lerp(FrameTime() * 10, self.lh or 0, (self:IsHovered() and not d) and 1 or 0)
        box(S(8), 0, 0, w, h, d and K.card2 or Color(math.min(255, col.r + 30 * self.lh), math.min(255, col.g + 14 * self.lh), math.min(255, col.b + 14 * self.lh)))
        draw.SimpleText(isfunction(text) and text() or text, 'ct.B14', w / 2, h / 2, d and K.dim or K.white, 1, 1)
    end
    b.DoClick = function()
        local d = isfunction(dis) and dis() or dis
        if d then return end
        surface.PlaySound('ui/buttonclick.wav')
        fn()
    end
    return b
end

local function statusColor(c)
    if c.status == 'new' then return K.blue end
    if c.status == 'scheduled' then return K.gold end
    if c.status == 'rejected' then return K.red end
    return c.verdict == 'Осуждён' and K.red or K.green
end

-- ===== подача иска =====
net.Receive('court.FileMenu', function()
    local mine = {}
    for i = 1, net.ReadUInt(4) do mine[i] = readCase() end
    local cd = net.ReadFloat()
    local f = window('Судебная канцелярия — подать иск', 'courtorder', 760, 620)
    local pad = S(28)

    local lbl = function(text, y, x)
        local l = f:Add('DLabel') l:SetPos(x or pad, y) l:SetFont('ct.F14') l:SetTextColor(K.dim) l:SetText(text) l:SizeToContents()
        return l
    end
    lbl('На кого подаёте в суд', S(76))
    local who = f:Add('DComboBox')
    who:SetPos(pad, S(98)) who:SetSize(S(340), S(36)) who:SetFont('ct.F16') who:SetTextColor(K.white)
    who:SetValue('Выберите игрока')
    who.Paint = function(_, w, h) box(S(8), 0, 0, w, h, K.field) end
    for _, p in ipairs(player.GetAll()) do if p ~= LocalPlayer() then who:AddChoice(p:Nick(), p) end end

    lbl('Что нарушил', S(76), pad + S(360))
    local art = f:Add('DComboBox')
    art:SetPos(pad + S(360), S(98)) art:SetSize(S(344), S(36)) art:SetFont('ct.F16') art:SetTextColor(K.white)
    art:SetValue('Статья')
    art.Paint = function(_, w, h) box(S(8), 0, 0, w, h, K.field) end
    for i, a in ipairs(C.Articles) do art:AddChoice(a, i) end

    lbl('Опишите, что произошло (' .. C.TextMin .. '–' .. C.TextMax .. ' символов)', S(150))
    local txt = f:Add('DTextEntry')
    txt:SetPos(pad, S(172)) txt:SetSize(S(704), S(120))
    txt:SetMultiline(true) txt:SetFont('ct.F16') txt:SetDrawLanguageID(false)
    txt.Paint = function(self, w, h)
        box(S(8), 0, 0, w, h, K.field)
        self:DrawTextEntryText(K.white, K.gold, K.white)
    end

    local cdEnd = CurTime() + cd
    local send = button(f, function()
        local left = cdEnd - CurTime()
        return left > 0 and ('Новый иск через ' .. mmss(left)) or 'Подать иск'
    end, K.red, function()
        local _, p = who:GetSelected()
        local _, a = art:GetSelected()
        local _, n = string.gsub(string.Trim(txt:GetText()), '[^\128-\191]', '')
        local err = not IsValid(p) and 'Выберите, на кого подаёте в суд' or not a and 'Выберите статью'
            or (n < C.TextMin and 'Опишите, что произошло: минимум ' .. C.TextMin .. ' символов') or (n > C.TextMax and 'Слишком длинное описание: максимум ' .. C.TextMax .. ' символов')
        if err then
            notification.AddLegacy(err, 1, 4)
            surface.PlaySound('buttons/button10.wav')
            return
        end
        net.Start('court.File') net.WriteEntity(p) net.WriteUInt(a, 5) net.WriteString(txt:GetText()) net.SendToServer()
        f:Remove()
    end, function() return cdEnd > CurTime() end)
    send:SetPos(pad, S(306)) send:SetSize(S(704), S(44))

    -- мои иски
    local list = f:Add('DScrollPanel')
    list:SetPos(pad, S(392)) list:SetSize(S(704), S(206))
    list.Paint = nil
    lbl('Мои иски', S(366))
    if #mine == 0 then
        local l = list:Add('DLabel') l:Dock(TOP) l:SetFont('ct.F14') l:SetTextColor(K.dim) l:SetText('Вы ещё не подавали исков.') l:SizeToContents()
    end
    for _, c in ipairs(mine) do
        local r = list:Add('Panel')
        r:Dock(TOP) r:DockMargin(0, 0, 0, S(6)) r:SetTall(S(46))
        r.Paint = function(_, w, h)
            box(S(8), 0, 0, w, h, K.card)
            box(S(4), 0, 0, S(5), h, statusColor(c))
            draw.SimpleText('№' .. c.id .. '  ·  против ' .. c.dName .. '  ·  ' .. (C.Articles[c.article] or '?'), 'ct.B14', S(16), h / 2 - S(8), K.white, 0, 1)
            local st = C.StatusName[c.status] or c.status
            if c.status == 'scheduled' then st = st .. ' на ' .. c.clock end
            if c.verdict ~= '' then st = st .. ': ' .. c.verdict end
            draw.SimpleText(st, 'ct.F14', S(16), h / 2 + S(10), statusColor(c), 0, 1)
        end
    end
end)

-- ===== меню судьи =====
C.List = C.List or {}
local judgeFrame
local function buildJudge()
    if not IsValid(judgeFrame) then return end
    local f = judgeFrame
    if IsValid(f.body) then f.body:Remove() end
    local body = f:Add('DScrollPanel')
    f.body = body
    body:SetPos(S(28), S(76))
    body:SetSize(f:GetWide() - S(56), f:GetTall() - S(100))
    local sb = body:GetVBar() sb:SetWide(S(4)) sb.Paint = nil sb.btnUp.Paint = nil sb.btnDown.Paint = nil
    sb.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, K.dim) end

    local order = {scheduled = 1, new = 2, closed = 3, rejected = 3}
    local list = table.Copy(C.List)
    table.sort(list, function(a, b)
        if order[a.status] ~= order[b.status] then return order[a.status] < order[b.status] end
        return a.id > b.id
    end)
    if #list == 0 then
        local l = body:Add('DLabel') l:Dock(TOP) l:SetFont('ct.F16') l:SetTextColor(K.dim) l:SetText('Дел пока нет. Иски подают у NPC «Судебная канцелярия».') l:SizeToContents()
        return
    end
    local busy
    for _, c in ipairs(C.List) do if c.status == 'scheduled' then busy = c end end

    for _, c in ipairs(list) do
        local open = c.status == 'new' or c.status == 'scheduled'
        local card = body:Add('Panel')
        card:Dock(TOP)
        card:DockMargin(0, 0, S(8), S(10))
        card:SetTall(open and S(196) or S(86))
        local function online(sid) local p = player.GetBySteamID64(sid) return IsValid(p) end
        card.Paint = function(_, w, h)
            box(S(10), 0, 0, w, h, K.card)
            box(S(4), 0, 0, S(5), h, statusColor(c))
            ico('docsigned', S(18), S(14), S(22), K.dim)
            draw.SimpleText('Дело №' .. c.id .. '  ·  ' .. (C.Articles[c.article] or '?'), 'ct.B16', S(48), S(25), K.white, 0, 1)
            local st = C.StatusName[c.status] or c.status
            if c.status == 'scheduled' then
                local left = c.at - CurTime()
                st = left > 0 and ('Заседание в ' .. c.clock .. ' (через ' .. mmss(left) .. ')') or ('Идёт заседание (' .. c.clock .. ')')
            elseif c.verdict ~= '' then st = st .. ': ' .. c.verdict end
            draw.SimpleText(st, 'ct.B14', w - S(18), S(25), statusColor(c), 2, 1)
            local pOn, dOn = online(c.pSid), online(c.dSid)
            draw.SimpleText('Истец: ' .. c.pName .. (pOn and '' or ' (не в сети)'), 'ct.F14', S(18), S(52), pOn and K.white or K.dim, 0, 1)
            draw.SimpleText('Обвиняемый: ' .. c.dName .. (dOn and '' or ' (не в сети)'), 'ct.F14', w / 2, S(52), dOn and K.white or K.dim, 0, 1)
        end
        if open then
            local d = card:Add('DLabel')
            d:SetPos(S(18), S(66))
            d:SetSize(body:GetWide() - S(48), S(76))
            d:SetFont('ct.F14') d:SetTextColor(K.dim) d:SetWrap(true) d:SetContentAlignment(7)
            d:SetText(c.text)
        end
        if open then
            local row = card:Add('Panel')
            row:SetPos(S(18), S(146))
            row:SetSize(body:GetWide() - S(44), S(36))
            local x = 0
            local function add(text, col, fn, dis, wd)
                local b = button(row, text, col, fn, dis)
                b:SetPos(x, 0) b:SetSize(S(wd or 150), S(36))
                x = x + S(wd or 150) + S(8)
            end
            local function act(a, arg) net.Start('court.Judge') net.WriteUInt(a, 4) net.WriteUInt(c.id, 16) net.WriteUInt(arg or 0, 4) net.SendToServer() end
            if c.status == 'new' then
                for i, m in ipairs(C.Delays) do
                    add('Суд через ' .. m .. ' мин', K.blue, function() act(1, i) end, function() return busy ~= nil end, 124)
                end
                add('Отказать', K.card2, function() act(2) end, false, 110)
            else
                local started = function() return CurTime() < c.at end
                add('Оправдать', K.green, function() act(5) end, started, 120)
                add('Осудить — в тюрьму', K.red, function() act(6) end, started, 170)
                for i, fine in ipairs(C.Fines) do
                    add('Штраф истцу ' .. (fine / 1000) .. 'к', Color(150, 110, 30), function() act(7, i) end, started, 128)
                end
                add('Розыск обвиняемому', Color(120, 40, 40), function() act(3) end, started, 160)
                add('Розыск истцу', Color(120, 40, 40), function() act(4) end, started, 120)
                add('Отменить', K.card2, function() act(8) end, false, 100)
            end
        end
    end
end

net.Receive('court.Cases', function()
    local list = {}
    for i = 1, net.ReadUInt(7) do list[i] = readCase() end
    C.List = list
    buildJudge()
end)

function C.OpenJudge()
    if not C.IsJudge(LocalPlayer()) then return end
    if IsValid(judgeFrame) then judgeFrame:Remove() end
    judgeFrame = window('Судебные дела', 'scale', 1280, 760)
    local old = judgeFrame.Paint
    judgeFrame.Paint = function(self, w, h)
        old(self, w, h)
        draw.SimpleText('Одновременно проводится одно заседание. Вердикт — после начала заседания. Неявившимся можно объявить розыск.', 'ct.F14', w - S(96), S(38), K.dim, 2, 1)
    end
    buildJudge()
    net.Start('court.Judge') net.WriteUInt(0, 4) net.WriteUInt(0, 16) net.WriteUInt(0, 4) net.SendToServer()
end
concommand.Add('rp_court', function() C.OpenJudge() end)
