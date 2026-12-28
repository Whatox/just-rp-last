-- "gamemodes\\darkrp\\gamemode\\modules\\rp_trucker\\trucker_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.trucker = rp.trucker or {}
local T = rp.trucker
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 20, 22, 24, 28, 36}) do
        surface.CreateFont('trk.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('trk.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'trucker.fonts', fonts)

local C = {
    bg = Color(24, 22, 23, 240), card = Color(32, 30, 31, 245), card2 = Color(40, 38, 39, 250),
    line = Color(255, 255, 255, 20), white = Color(255, 255, 255), dim = Color(255, 255, 255, 128), dim2 = Color(255, 255, 255, 60),
    red = Color(171, 43, 42), redHi = Color(205, 55, 54), green = Color(80, 190, 110), gold = Color(240, 190, 70), blue = Color(70, 150, 230),
}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function blur(r, x, y, w, h) if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(x, y, w, h, nil, r, r, r, r) end end
local function money(n) return rp.FormatMoney and rp.FormatMoney(n) or (n .. '₽') end
local function tw(t, f) surface.SetFont(f) return (surface.GetTextSize(t)) end
-- иконки Flaticon UIcons (общий набор FlatIcons, белые — красятся при рисовании)
local function ico(name, x, y, size, col) return FlatIcons and FlatIcons.Draw(name, x, y, size, col or C.white) end

local function myLevel()
    local done = LocalPlayer():GetNWInt('rp_courier_done', 0)
    local lvl = T.LevelFor(done)
    return lvl, done, T.Levels[lvl], T.Levels[lvl + 1]
end

function T.StageText(o)
    if o.stage == 'load' then return 'Погрузка: ' .. o.loaded .. ' / ' .. o.total .. ' коробок в кузове' end
    return 'Вези груз в точку Б'
end

-- ===== состояние =====
T.My = T.My or {}
net.Receive('trucker.State', function()
    local m = {}
    m.truckId = net.ReadUInt(4)
    m.truck = net.ReadEntity()
    if net.ReadBool() then
        m.order = {cargo = T.CargoById(net.ReadUInt(6)), stage = net.ReadString(), a = net.ReadVector(), b = net.ReadVector(),
            pay = net.ReadUInt(20), deadline = net.ReadFloat(), total = net.ReadUInt(6), loaded = net.ReadUInt(6),
            delivered = net.ReadUInt(6), lost = net.ReadUInt(6)}
    end
    T.My = m
    if IsValid(T.Frame) and T.Frame.Rebuild then T.Frame:Rebuild() end
end)

-- ===== окно диспетчера =====
local function button(parent, label, col, onClick, disabled)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        self.lh = Lerp(FrameTime() * 10, self.lh or 0, (self:IsHovered() and not disabled) and 1 or 0)
        local c = disabled and C.card2 or Color(math.min(255, col.r + 30 * self.lh), math.min(255, col.g + 10 * self.lh), math.min(255, col.b + 10 * self.lh))
        box(S(8), 0, 0, w, h, c)
        draw.SimpleText(label, 'trk.B16', w / 2, h / 2, disabled and C.dim or C.white, 1, 1)
    end
    b.DoClick = function() if disabled then return end surface.PlaySound('ui/buttonclick.wav') onClick() end
    return b
end

local function send(act, id) net.Start('trucker.Action') net.WriteString(act) net.WriteUInt(id or 0, 6) net.SendToServer() end

local function openMenu(ent)
    if IsValid(T.Frame) then T.Frame:Remove() end
    local f = vgui.Create('EditablePanel')
    T.Frame = f
    local W, H = S(1180), S(760)
    f:SetSize(W, H)
    f:Center()
    f:MakePopup()
    f:SetAlpha(0)
    f:AlphaTo(255, 0.18)
    local fx, fy = f:GetPos()
    f:SetPos(fx, fy + S(24))
    f:MoveTo(fx, fy, 0.22, 0, 0.25)
    f.ent = ent
    function f:Close()
        if self.closing then return end
        self.closing = true
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        local x, y = self:GetPos()
        self:MoveTo(x, y + S(24), 0.18, 0, 0.25)
        self:AlphaTo(0, 0.18, 0, function() if IsValid(self) then self:Remove() end end)
        surface.PlaySound('ui/buttonclickrelease.wav')
    end
    f.Paint = function(self, w, h)
        blur(S(14), 0, 0, w, h)
        box(S(14), 0, 0, w, h, C.bg)
        outl(S(14), 0, 0, w, h, C.line)
        local tx = S(44)
        if ico('truckmoving', S(26), S(27), S(36), C.red) then tx = S(72) else box(S(3), S(28), S(30), S(4), S(30), C.red) end
        draw.SimpleText('Диспетчер доставки', 'trk.B28', tx, S(45), C.white, 0, 1)

        -- уровень развозчика
        local lvl, done, cur, nxt = myLevel()
        local bx, bw = w - S(470), S(380)
        ico('staricon', bx, S(24), S(24), C.gold)
        draw.SimpleText('Уровень ' .. lvl, 'trk.B20', bx + S(32), S(36), C.gold, 0, 1)
        draw.SimpleText(nxt and ('доставок: ' .. done .. ' / ' .. nxt.need) or ('доставок: ' .. done .. ' · максимум'), 'trk.F14', bx + bw, S(36), C.dim, 2, 1)
        box(S(4), bx, S(54), bw, S(8), C.card2)
        local frac = nxt and math.Clamp((done - cur.need) / (nxt.need - cur.need), 0, 1) or 1
        box(S(4), bx, S(54), bw * frac, S(8), C.gold)

        ico('truck', S(28), S(86), S(20), C.dim)
        draw.SimpleText('Грузовики', 'trk.B20', S(54), S(96), C.white, 0, 1)
        draw.SimpleText('Аренда до конца смены. КамАЗ везёт больше коробок и платит больше.', 'trk.F16', S(164), S(96), C.dim, 0, 1)
        ico('boxes', S(28), S(320), S(20), C.dim)
        draw.SimpleText('Заказы', 'trk.B20', S(54), S(330), C.white, 0, 1)
        draw.SimpleText('В точке А бери коробки из штабеля (E) и неси в кузов, затем вези в точку Б. Выше уровень — дороже заказы.', 'trk.F16', S(136), S(330), C.dim, 0, 1)
    end
    f.Think = function(self)
        if not IsValid(self.ent) or LocalPlayer():GetPos():DistToSqr(self.ent:GetPos()) > 280 ^ 2 or not LocalPlayer():Alive() then self:Close() end
    end
    local close = f:Add('DButton')
    close:SetSize(S(36), S(36))
    close:SetPos(W - S(60), S(27))
    close:SetText('')
    close.Paint = function(self, w, h)
        self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
        box(S(8), 0, 0, w, h, Color(32 + 139 * self.lh, 30 + 13 * self.lh, 31 + 11 * self.lh))
        draw.SimpleText('✕', 'trk.F18', w / 2, h / 2, C.white, 1, 1)
    end
    close.DoClick = function() f:Close() end
    f.closeBtn = close

    function f:Rebuild()
        if IsValid(self.body) then self.body:Remove() end
        local body = self:Add('Panel')
        self.body = body
        body:SetPos(0, 0)
        body:SetSize(W, H)
        body:SetMouseInputEnabled(true)
        body.Paint = nil
        if self.built then body:SetAlpha(0) body:AlphaTo(255, 0.15) end
        self.built = true
        local my = T.My or {}
        local lvl = myLevel()

        -- карточки грузовиков
        local cw = (W - S(28) * 2 - S(16)) / 2
        for i, t in ipairs(T.Trucks) do
            local x, y = S(28) + (i - 1) * (cw + S(16)), S(118)
            local card = body:Add('Panel')
            card:SetPos(x, y)
            card:SetSize(cw, S(186))
            local mine = my.truckId == t.id and IsValid(my.truck)
            local locked = lvl < t.level
            card.Paint = function(_, w, h)
                box(S(12), 0, 0, w, h, C.card)
                if mine then outl(S(12), 0, 0, w, h, C.red) end
                draw.SimpleText(locked and ('С ' .. t.level .. '-го уровня') or (t.level > 1 and 'Большой грузовик' or 'Начальный'), 'trk.F14', S(18), S(18), locked and C.redHi or (t.level > 1 and C.gold or C.dim), 0, 0)
                draw.SimpleText(t.name, 'trk.B20', S(18), S(38), C.white, 0, 0)
                ico('boxalt', S(18), S(68), S(16), C.dim)
                draw.SimpleText('до ' .. t.cap .. ' коробок   •   оплата ×' .. string.format('%.2f', t.mult), 'trk.F14', S(40), S(76), C.dim, 0, 1)
            end
            local mp = card:Add('DModelPanel')
            mp:SetSize(S(220), S(110))
            mp:SetPos(cw - S(230), S(10))
            mp:SetMouseInputEnabled(false)
            local v = list.Get('Vehicles')[t.class]
            if v then
                mp:SetModel(v.Model)
                if IsValid(mp.Entity) then
                    local mn, mx = mp.Entity:GetRenderBounds()
                    local sz, cen = mn:Distance(mx), (mn + mx) / 2
                    mp:SetFOV(30) mp:SetLookAt(cen) mp:SetCamPos(cen + Vector(sz * 0.9, sz * 0.7, sz * 0.35))
                    mp.LayoutEntity = function(_, e) e:SetAngles(Angle(0, 25, 0)) end
                end
            end
            local b = button(card, mine and 'Сдать грузовик' or (locked and ('Нужен ' .. t.level .. ' уровень') or ('Арендовать — ' .. money(t.price))), mine and C.card2 or C.red, function()
                if mine then send('return') else send('rent', t.id) end
            end, my.order ~= nil or (locked and not mine))
            b:SetPos(S(18), S(130))
            b:SetSize(cw - S(36), S(40))
        end

        -- заказы
        local truck = T.Truck(my.truckId or 0)
        local scroll = body:Add('DScrollPanel')
        scroll:SetPos(S(28), S(352))
        scroll:SetSize(W - S(56), H - S(352) - (my.order and S(96) or S(24)))
        local sb = scroll:GetVBar()
        sb:SetWide(S(4))
        sb.Paint = nil
        sb.btnUp.Paint = nil sb.btnDown.Paint = nil
        sb.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, C.dim2) end
        for _, c in ipairs(T.Cargo) do
            local row = scroll:Add('Panel')
            row:Dock(TOP)
            row:DockMargin(0, 0, S(8), S(8))
            row:SetTall(S(58))
            local locked = c.level > lvl
            local fits = truck and c.boxes <= truck.cap
            row.Paint = function(_, w, h)
                box(S(10), 0, 0, w, h, locked and Color(28, 26, 27, 235) or C.card)
                if not ico(locked and 'lock' or 'boxes', S(14), S(13), S(32), locked and C.dim2 or C.gold) then box(S(3), S(14), S(14), S(4), h - S(28), C.gold) end
                draw.SimpleText(c.name, 'trk.B18', S(58), S(18), locked and C.dim or C.white, 0, 1)
                draw.SimpleText(c.desc .. '   •   ' .. c.boxes .. ' коробок   •   с ' .. c.level .. '-го уровня', 'trk.F14', S(58), S(40), C.dim, 0, 1)
                local pay = T.BasePay(c, truck, lvl)
                draw.SimpleText('от ' .. money(math.Round(pay * 0.7 / 100) * 100) .. ' до ' .. money(math.Round(pay * 1.6 / 100) * 100), 'trk.B16', w - S(200), h / 2, (not locked and fits) and C.green or C.dim, 2, 1)
            end
            local reason = locked and ('С ' .. c.level .. ' уровня') or (not IsValid(my.truck) and 'Нет грузовика') or (not fits and 'Не влезет') or (my.order and 'Есть заказ') or nil
            local b = button(row, reason or 'Взять заказ', C.red, function() send('order', c.id) end, reason ~= nil)
            b:SetSize(S(170), S(38))
            b:SetPos(W - S(56) - S(8) - S(170) - S(10), S(10))
        end

        -- текущий заказ
        if my.order and my.order.cargo then
            local bar = body:Add('Panel')
            bar:SetPos(S(28), H - S(84))
            bar:SetSize(W - S(56), S(60))
            bar.Paint = function(_, w, h)
                box(S(10), 0, 0, w, h, C.card2)
                outl(S(10), 0, 0, w, h, C.red)
                draw.SimpleText('Текущий заказ: ' .. my.order.cargo.name, 'trk.B18', S(18), S(19), C.white, 0, 1)
                local left = math.max(0, my.order.deadline - CurTime())
                draw.SimpleText(T.StageText(my.order) .. '   •   оплата ' .. money(my.order.pay) .. '   •   осталось ' .. string.format('%d:%02d', left / 60, left % 60), 'trk.F14', S(18), S(41), C.dim, 0, 1)
            end
            local b = button(bar, 'Отменить заказ', C.card, function() send('cancel') end)
            b:SetSize(S(170), S(38))
            b:SetPos(W - S(56) - S(170) - S(11), S(11))
        end
    end
    f:Rebuild()
    local rb = f.Rebuild
    function f:Rebuild() rb(self) if IsValid(self.closeBtn) then self.closeBtn:MoveToFront() end end
    close:MoveToFront()
end
-- Esc закрывает окно диспетчера (а не открывает меню игры)
hook.Add('OnPauseMenuShow', 'trucker.Close', function()
    if IsValid(T.Frame) and not T.Frame.closing then T.Frame:Close() return false end
end)

net.Receive('trucker.Open', function() openMenu(net.ReadEntity()) end)

-- ===== HUD: метка цели, карточка заказа, подсветка своих коробок =====
local function marker(pos, icon, label, sub, col)
    local sp = (pos + Vector(0, 0, 80)):ToScreen()
    local x, y = math.Clamp(sp.x, S(60), ScrW() - S(60)), math.Clamp(sp.y, S(60), ScrH() - S(60))
    if not sp.visible then y = ScrH() - S(160) end
    sub = sub or (math.Round(LocalPlayer():GetPos():Distance(pos) * 0.019) .. ' м')
    local w, h = math.max(tw(label, 'trk.B16'), tw(sub, 'trk.F14')) + S(54), S(46)
    blur(S(10), x - w / 2, y - h / 2, w, h)
    box(S(10), x - w / 2, y - h / 2, w, h, C.bg)
    box(S(6), x - w / 2 + S(6), y - h / 2 + S(6), S(30), h - S(12), col)
    ico(icon, x - w / 2 + S(11), y - S(10), S(20))
    draw.SimpleText(label, 'trk.B16', x - w / 2 + S(44), y - S(9), C.white, 0, 1)
    draw.SimpleText(sub, 'trk.F14', x - w / 2 + S(44), y + S(10), C.dim, 0, 1)
end

hook.Add('HUDPaint', 'trucker.HUD', function()
    local my = T.My
    if not my or not my.order or not my.order.cargo then return end
    if TEAM_TRUCKER and LocalPlayer():Team() ~= TEAM_TRUCKER then return end
    local o = my.order
    local m = math.Round(LocalPlayer():GetPos():Distance(o.stage == 'load' and o.a or o.b) * 0.019) .. ' м'
    if o.stage == 'load' then
        marker(o.a, 'boxes', 'Погрузка: ' .. o.cargo.name, o.loaded .. ' / ' .. o.total .. ' в кузове · ' .. m, C.red)
    else
        marker(o.b, 'finish', 'Доставка: ' .. o.cargo.name, m, C.green)
    end

    local w, h = S(380), S(96)
    local x, y = ScrW() - w - S(24), S(260)
    blur(S(12), x, y, w, h)
    box(S(12), x, y, w, h, C.bg)
    outl(S(12), x, y, w, h, C.line)
    ico(o.stage == 'deliver' and 'route' or 'truckmoving', x + S(14), y + S(17), S(24), o.stage == 'deliver' and C.green or C.red)
    draw.SimpleText(o.cargo.name, 'trk.B18', x + S(46), y + S(29), C.white, 0, 1)
    local hint = o.stage == 'load' and (LocalPlayer():GetNWBool('CourierBox') and 'Неси коробку к кузову (не бегай и не прыгай!)' or 'Возьми коробку из штабеля (E)') or 'Въедь в точку Б и остановись — оплата сразу'
    draw.SimpleText(hint, 'trk.F14', x + S(16), y + S(56), C.dim, 0, 1)
    local left = math.max(0, o.deadline - CurTime())
    local prog = o.stage == 'load' and (o.loaded .. '/' .. o.total) or ''
    draw.SimpleText(money(o.pay) .. '   •   ' .. string.format('%d:%02d', left / 60, left % 60) .. (prog ~= '' and ('   •   ' .. prog) or ''), 'trk.B14', x + S(16), y + S(78), left < 60 and C.redHi or C.green, 0, 1)
end)

-- свой штабель груза подсвечивается
hook.Add('PreDrawHalos', 'trucker.Boxes', function()
    local my = T.My
    if not my or not my.order or my.order.stage ~= 'load' then return end
    local lp, list = LocalPlayer(), {}
    for _, e in ipairs(ents.FindByClass('courier_stack')) do
        if e:GetNWEntity('CourierOwner') == lp then list[#list + 1] = e end
    end
    if #list > 0 then halo.Add(list, Color(240, 190, 70), 2, 2, 1, true, false) end
end)