-- "gamemodes\\darkrp\\gamemode\\modules\\rp_ozon\\ozon_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Бизнес «Озон»: меню пункта выдачи, аукциона и бизнеса (клиент, стиль F4)
rp.ozon = rp.ozon or {}
local O = rp.ozon

local RNDX = include('autorun/client/rndx.lua')
local drawbox, drawoutline = RNDX.Draw, RNDX.DrawOutlined

local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end
local function LerpCol(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function money(n) return rp.FormatMoney(math.floor(n or 0)) end

local accent = Color(171, 43, 42)
local ozon = Color(215, 45, 40)      -- акцент (красный, как на сервере)
local base = Color(16, 16, 16, 204)
local dark = Color(24, 22, 23)
local dim = Color(255, 255, 255, 128)
local green = Color(134, 205, 72)

local function button(parent, text, enabled, onClick, col)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local on = enabled()
        local t = isfunction(text) and text() or text
        self.lerp = math.Clamp((self.lerp or 0) + ((self:IsHovered() and on) and FrameTime() * 6 or -FrameTime() * 6), 0, 1)
        drawbox(8, 0, 0, w, h, on and base or Color(16, 16, 16, 100))
        RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
        if self.lerp > 0.01 then
            drawbox(8, 0, 0, w, h, ColorAlpha(col or accent, 255 * self.lerp))
            drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 50 * self.lerp), 1)
        end
        draw.SimpleText(t, 'MKfont.18', w / 2, h / 2, on and LerpCol(self.lerp, dim, color_white) or Color(255, 255, 255, 50), 1, 1)
    end
    b.DoClick = function()
        if not enabled() then return end
        surface.PlaySound('ui/buttonclickrelease.wav')
        onClick()
    end
    return b
end

local fr
local function frame(title, sub, w, h)
    if IsValid(fr) then fr:Remove() end
    fr = vgui.Create('EditablePanel')
    fr:SetSize(w, h)
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.2)
    fr.Paint = function(self, pw, ph)
        RNDX.DrawBlur(0, 0, pw, ph, nil, s(12), s(12), s(12), s(12))
        drawbox(12, 0, 0, pw, ph, Color(16, 16, 16, 235))
        drawoutline(12, 0, 0, pw, ph, Color(255, 255, 255, 50), 1)
        drawbox(4, s(28), s(22), s(6), s(30), ozon)
        draw.SimpleText(title, 'MKfont.26', s(44), s(36), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        drawbox(0, s(28), s(62), pw - s(56), 1, Color(217, 217, 217, 12))
        if sub then draw.SimpleText(isfunction(sub) and sub() or sub, 'MKfont.14', s(28), s(80), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        if self.PaintExtra then self:PaintExtra(pw, ph) end
    end
    fr.OnKeyCodePressed = function(self, key)
        if key == KEY_ESCAPE then self:Remove() gui.HideGameUI() end
    end
    local close = button(fr, 'Закрыть', function() return true end, function() fr:Remove() end)
    close:SetSize(s(110), s(36))
    close:SetPos(w - s(28) - s(110), s(18))
    return fr
end

local function infoRow(parent, y, label, value, col)
    local p = parent:Add('DPanel')
    p:SetPos(s(28), y)
    p:SetSize(parent:GetWide() - s(56), s(44))
    p.Paint = function(_, w, h)
        drawbox(8, 0, 0, w, h, base)
        draw.SimpleText(label, 'MKfont.16', s(16), h / 2, dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(isfunction(value) and value() or value, 'MKfont.18', w - s(16), h / 2, col or color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return y + s(50)
end

-- ===================== заказ оформлен =====================
net.Receive('rp.ozon.Ordered', function()
    local name = net.ReadString()
    local has = net.ReadBool()
    local pos = has and net.ReadVector()
    notification.AddLegacy('Заказ «' .. name .. '» доставлен в пункт выдачи «Озон»' .. (has and ' — метка на карте' or ''), 3, 8)
    surface.PlaySound('buttons/button14.wav')
    if pos and AddGPSPos then AddGPSPos(pos, 180, 'Пункт выдачи «Озон»') end
end)

-- ===================== пункт выдачи =====================
net.Receive('rp.ozon.Orders', function()
    local list = net.ReadTable() or {}
    local f = frame('Пункт выдачи «Озон»', 'Аксессуары, купленные у NPC, выдаются здесь', s(620), s(160) + math.max(#list, 1) * s(82) + s(80))
    f.PaintExtra = function(_, w)
        if #list == 0 then draw.SimpleText('Заказов нет. Купите аксессуар у продавца аксессуаров.', 'MKfont.16', w / 2, s(130), dim, 1, 1) end
    end

    local y = s(100)
    for _, it in ipairs(list) do
        local tb = AAS and AAS.GetTableById and AAS.GetTableById(it.id)
        if istable(tb) and isstring(tb.model) and (not it.model or it.model == '' or string.find(it.model, 'TrafficCone', 1, true)) then
            it.model = tb.model
            it.skin = tonumber(istable(tb.options) and tb.options.skin) or it.skin
        end
        local row = f:Add('DPanel')
        row:SetPos(s(28), y)
        row:SetSize(f:GetWide() - s(56), s(72))
        row.Paint = function(_, w, h)
            drawbox(8, 0, 0, w, h, base)
            drawbox(6, s(8), s(6), s(64), h - s(12), dark)
            draw.SimpleText(it.name, 'MKfont.18', s(86), h / 2 - s(11), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText((it.cat and it.cat ~= '' and it.cat ~= 'AllItems' and (it.cat .. '  ·  ') or '') .. 'Оплачено: ' .. money(it.price), 'MKfont.15', s(86), h / 2 + s(11), dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        if it.model and it.model ~= '' then
            util.PrecacheModel(it.model)
            local mp = vgui.Create('DModelPanel', row)
            mp:SetPos(s(8), s(6))
            mp:SetSize(s(64), s(60))
            mp:SetMouseInputEnabled(false)
            mp:SetModel(it.model)
            local ent = mp.Entity
            if IsValid(ent) then
                ent:SetSkin(it.skin or 0)
                local mn, mx = ent:GetRenderBounds()
                local size = math.max(mn:Distance(mx), 1)
                mp:SetFOV(38)
                mp:SetCamPos(Vector(size * 0.85, size * 0.85, size * 0.5))
                mp:SetLookAt((mn + mx) / 2)
            end
            mp.LayoutEntity = function(_, e) e:SetAngles(Angle(0, (RealTime() * 45) % 360, 0)) end
        end
        local take = button(row, 'Получить', function() return true end, function()
            net.Start('rp.ozon.Take') net.WriteBool(false) net.WriteUInt(it.id, 32) net.SendToServer()
        end, ozon)
        take:SetSize(s(130), s(40))
        take:SetPos(row:GetWide() - s(146), s(16))
        y = y + s(82)
    end

    local all = button(f, 'Забрать всё (' .. #list .. ')', function() return #list > 0 end, function()
        net.Start('rp.ozon.Take') net.WriteBool(true) net.SendToServer()
    end, ozon)
    all:SetPos(s(28), f:GetTall() - s(28) - s(50))
    all:SetSize(f:GetWide() - s(56), s(50))
end)

-- ===================== аукцион (продавец бизнеса) =====================
local function timeLeft()
    local left = math.max(0, GetGlobalFloat('rp_ozon_auc_end', 0) - CurTime())
    return string.format('%02d:%02d', math.floor(left / 60), math.floor(left % 60))
end

net.Receive('rp.ozon.Auction', function()
    local d = net.ReadTable() or {}
    local W = s(560)

    if d.owner then
        local f = frame('Бизнес «Озон»', 'Продавец бизнеса', W, s(d.isOwner and 340 or 270))
        local y = s(100)
        y = infoRow(f, y, 'Владелец', d.owner, green)
        y = infoRow(f, y, 'Доход бизнеса', '3% с каждой покупки аксессуаров')
        f.PaintExtra = function(_, w, h)
            draw.SimpleText('Аукцион начнётся, когда владелец покинет город.', 'MKfont.16', w / 2, y + s(12), dim, 1, 1)
        end
        if d.isOwner then
            local b = button(f, 'Открыть меню бизнеса', function() return true end, function()
                net.Start('rp.ozon.BizReq') net.SendToServer()
            end, ozon)
            b:SetPos(s(28), f:GetTall() - s(28) - s(50))
            b:SetSize(W - s(56), s(50))
        end
        return
    end

    local f = frame('Аукцион: бизнес «Озон»', 'Побеждает самая высокая ставка. Деньги списываются только у победителя.', W, s(520))
    local y = s(100)
    y = infoRow(f, y, 'До конца аукциона', function() return d.active and timeLeft() or '—' end, Color(255, 200, 80))
    y = infoRow(f, y, 'Текущая ставка', function()
        local top = GetGlobalInt('rp_ozon_auc_top', 0)
        return top > 0 and money(top) or 'ставок нет'
    end, green)
    y = infoRow(f, y, 'Лидер', function()
        local l = GetGlobalString('rp_ozon_auc_lead', '')
        return l ~= '' and l or '—'
    end)
    y = infoRow(f, y, 'Ваша ставка', d.mine > 0 and money(d.mine) or '—')
    y = infoRow(f, y, 'Доход бизнеса', '3% с покупок аксессуаров')

    local entry = f:Add('DTextEntry')
    entry:SetPos(s(28), y + s(6))
    entry:SetSize(W - s(56), s(46))
    entry:SetFont('MKfont.18')
    entry:SetNumeric(true)
    entry:SetValue(tostring(d.min or O.StartBid))
    entry.Paint = function(self, w, h)
        drawbox(8, 0, 0, w, h, dark)
        drawoutline(8, 0, 0, w, h, self:HasFocus() and ozon or Color(255, 255, 255, 30), 1)
        if self:GetValue() == '' then draw.SimpleText('Сумма ставки', 'MKfont.16', s(14), h / 2, dim, 0, 1) end
        self:DrawTextEntryText(color_white, ozon, color_white)
    end
    entry:SetTextInset(s(14), 0)

    local bid = button(f, function()
        local min = O.MinBid(GetGlobalInt('rp_ozon_auc_top', 0))
        return 'Сделать ставку (мин. ' .. money(min) .. ')'
    end, function() return d.active and (tonumber(entry:GetValue()) or 0) > 0 end, function()
        net.Start('rp.ozon.Bid') net.WriteUInt(math.Clamp(math.floor(tonumber(entry:GetValue()) or 0), 0, 4294967295), 32) net.SendToServer()
    end, ozon)
    bid:SetPos(s(28), f:GetTall() - s(28) - s(50))
    bid:SetSize(W - s(56), s(50))
end)

-- ===================== меню бизнеса (владелец, C-меню) =====================
function O.OpenMenu()
    net.Start('rp.ozon.BizReq') net.SendToServer()
end

net.Receive('rp.ozon.Biz', function()
    local d = net.ReadTable() or {}
    local W = s(620)
    local f = frame('Бизнес «Озон»', 'Вы владелец с ' .. (d.since or '--:--') .. '. Бизнес слетает, если вы выйдете из игры.', W, s(720))
    local opened = RealTime()

    local y = s(100)
    y = infoRow(f, y, 'Счёт бизнеса', money(d.balance), green)
    y = infoRow(f, y, 'Заработано всего', money(d.total))
    y = infoRow(f, y, 'За текущий период', money(d.period))
    y = infoRow(f, y, 'Следующий замер через', function()
        local left = math.max(0, (d.nextLog or 0) - (RealTime() - opened))
        return string.format('%02d:%02d', math.floor(left / 60), math.floor(left % 60))
    end)
    y = infoRow(f, y, 'Доля с покупок / налог на бизнес', '3% / ' .. math.Round((d.tax or 0) * 100) .. '%')

    -- журнал доходов: старые записи сверху, новые снизу
    local logY = y + s(8)
    local logH = f:GetTall() - logY - s(28) - s(50) - s(12)
    local box = f:Add('DPanel')
    box:SetPos(s(28), logY)
    box:SetSize(W - s(56), logH)
    box.Paint = function(_, w, h)
        drawbox(8, 0, 0, w, h, base)
        draw.SimpleText('Журнал доходов (каждые 30 минут)', 'MKfont.16', s(16), s(20), dim, 0, 1)
        drawbox(0, s(16), s(38), w - s(32), 1, Color(217, 217, 217, 12))
        if #(d.log or {}) == 0 then draw.SimpleText('Первый замер появится через 30 минут владения.', 'MKfont.16', w / 2, h / 2, dim, 1, 1) end
    end

    local scroll = box:Add('DScrollPanel')
    scroll:SetPos(s(8), s(44))
    scroll:SetSize(box:GetWide() - s(16), logH - s(52))
    local vbar = scroll:GetVBar()
    vbar:SetWide(s(4))
    vbar:SetHideButtons(true)
    vbar.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(255, 255, 255, 10)) end
    vbar.btnGrip.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(255, 255, 255, 60)) end

    for _, e in ipairs(d.log or {}) do
        local line = scroll:Add('DPanel')
        line:Dock(TOP)
        line:DockMargin(0, 0, s(6), s(4))
        line:SetTall(s(34))
        line.Paint = function(_, w, h)
            drawbox(6, 0, 0, w, h, dark)
            draw.SimpleText(e.t .. ' — прибыль за период:', 'MKfont.16', s(12), h / 2, color_white, 0, 1)
            draw.SimpleText(money(e.sum), 'MKfont.18', w - s(12), h / 2, e.sum > 0 and green or dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end
    timer.Simple(0, function() if IsValid(scroll) then scroll:GetVBar():SetScroll(math.huge) end end)

    local wd = button(f, 'Вывести со счёта ' .. money(d.balance), function() return (d.balance or 0) > 0 end, function()
        net.Start('rp.ozon.Withdraw') net.SendToServer()
    end, ozon)
    wd:SetPos(s(28), f:GetTall() - s(28) - s(50))
    wd:SetSize(W - s(56), s(50))
end)
