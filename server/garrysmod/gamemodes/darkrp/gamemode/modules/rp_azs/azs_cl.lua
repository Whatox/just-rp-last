-- "gamemodes\\darkrp\\gamemode\\modules\\rp_azs\\azs_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Бизнес «АЗС»: меню колонки, аукциона и бизнеса (клиент, стиль как у «Озона»)
rp.azs = rp.azs or {}
local A = rp.azs

local RNDX = include('autorun/client/rndx.lua')
local drawbox, drawoutline = RNDX.Draw, RNDX.DrawOutlined

local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end
local function LerpCol(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function money(n) return rp.FormatMoney(math.floor(n or 0)) end

local accent = Color(235, 150, 30)    -- акцент АЗС (оранжевый)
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
        draw.SimpleText(t, 'MKfont.16', w / 2, h / 2, on and LerpCol(self.lerp, dim, color_white) or Color(255, 255, 255, 50), 1, 1)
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
        drawbox(4, s(28), s(22), s(6), s(30), accent)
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

-- ===================== колонка =====================
-- Слева — машина и кольцо-датчик бака (белое — сейчас в баке, цветное — сколько дольётся).
-- Справа — виды топлива (подходит / нет на колонке / не подходит машине), выбор литров, чек и оплата.
local ICON = {[0] = 'gaspump', [1] = 'oilcan', [2] = 'charging'}

local function icon(name, x, y, sz, col, fb)
    if FlatIcons and FlatIcons.Draw(name, math.Round(x), math.Round(y), sz, col) then return end
    if fb then draw.SimpleText(fb, 'MKfont.20', x + sz / 2, y + sz / 2, col, 1, 1) end
end

local function arc(cx, cy, r, th, a0, a1, col)
    local seg = math.max(2, math.ceil(math.abs(a1 - a0) / 4))
    draw.NoTexture()
    surface.SetDrawColor(col)
    local ri = r - th
    for i = 0, seg - 1 do
        local t1 = math.rad(a0 + (a1 - a0) * i / seg)
        local t2 = math.rad(a0 + (a1 - a0) * (i + 1) / seg)
        surface.DrawPoly({
            {x = cx + math.cos(t1) * r, y = cy + math.sin(t1) * r},
            {x = cx + math.cos(t2) * r, y = cy + math.sin(t2) * r},
            {x = cx + math.cos(t2) * ri, y = cy + math.sin(t2) * ri},
            {x = cx + math.cos(t1) * ri, y = cy + math.sin(t1) * ri},
        })
    end
end

local function iconButton(parent, ic, enabled, onClick)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local on = enabled()
        self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, (self:IsHovered() and on) and 1 or 0)
        drawbox(8, 0, 0, w, h, on and dark or Color(24, 22, 23, 120))
        drawbox(8, 0, 0, w, h, ColorAlpha(accent, 255 * self.lerp))
        drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        local is = s(22)
        icon(ic, math.Round((w - is) / 2), math.Round((h - is) / 2), is, on and color_white or Color(255, 255, 255, 50), ic == 'plus' and '+' or '−')
    end
    b.DoClick = function() if enabled() then surface.PlaySound('ui/buttonclickrelease.wav') onClick() end end
    return b
end

net.Receive('rp.azs.Pump', function()
    local d = net.ReadTable() or {}
    if IsValid(fr) then fr:Remove() end
    local W, H = s(1000), s(620)
    local hasCar = IsValid(d.car)
    local carType = hasCar and (A.Types[d.type] and d.type or 0) or nil
    local pumpHas = {}
    for _, t in ipairs(d.types or {}) do pumpHas[t] = true end
    local ok = hasCar and pumpHas[carType] or false
    local have, max = d.liters or 0, d.max or 0
    local free = hasCar and math.max(0, math.floor((max - have) * 10) / 10) or 0
    local sel = carType or (d.types or {0})[1] or 0
    local amount = math.min(free, 20)
    local shown = amount    -- плавная анимация кольца и полосы
    local unit = (A.Types[sel] or A.Types[0]).unit

    fr = vgui.Create('EditablePanel')
    fr:SetSize(W, H)
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.2)
    fr.OnKeyCodePressed = function(self, key) if key == KEY_ESCAPE then self:Remove() gui.HideGameUI() end end
    fr.Think = function(self)
        shown = Lerp(FrameTime() * 10, shown, amount)
        if IsValid(d.pump) and LocalPlayer():GetPos():DistToSqr(d.pump:GetPos()) > 250 * 250 then self:Remove() end
    end

    local LW = s(360)  -- ширина левой колонки
    fr.Paint = function(self, w, h)
        RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
        drawbox(12, 0, 0, w, h, Color(16, 16, 16, 235))
        drawoutline(12, 0, 0, w, h, Color(255, 255, 255, 50), 1)
        -- шапка
        drawbox(8, s(28), s(24), s(44), s(44), accent)
        icon('gaspump', s(38), s(34), s(24), color_white, '')
        draw.SimpleText('Заправка', 'MKfont.26', s(86), s(36), color_white, 0, 1)
        draw.SimpleText(d.owner and ('АЗС · владелец ' .. d.owner) or 'АЗС · бизнес свободен — продаётся на аукционе', 'MKfont.14', s(86), s(58), dim, 0, 1)
        drawbox(0, s(28), s(88), w - s(56), 1, Color(217, 217, 217, 12))

        -- левая колонка: машина и бак
        local lx, ly, lh = s(28), s(108), h - s(108) - s(28)
        drawbox(10, lx, ly, LW, lh, base)
        icon('carside', lx + s(18), ly + s(18), s(26), hasCar and color_white or dim, '')
        draw.SimpleText(hasCar and (d.name or 'Машина') or 'Машины нет', 'MKfont.18', lx + s(54), ly + s(31), color_white, 0, 1)
        if hasCar then
            local ct = A.Types[carType]
            surface.SetFont('MKfont.14')
            local tw = surface.GetTextSize(ct.name)
            drawbox(6, lx + LW - s(18) - tw - s(20), ly + s(19), tw + s(20), s(24), ColorAlpha(ct.col, 60))
            draw.SimpleText(ct.name, 'MKfont.14', lx + LW - s(18) - tw / 2 - s(10), ly + s(31), ct.col, 1, 1)
        end

        local cx, cy, r = lx + LW / 2, ly + s(194), s(118)
        local col = (A.Types[sel] or A.Types[0]).col
        arc(cx, cy, r, s(16), 135, 405, Color(255, 255, 255, 18))
        if hasCar and max > 0 then
            local f0 = math.Clamp(have / max, 0, 1)
            local f1 = math.Clamp((have + (ok and shown or 0)) / max, 0, 1)
            if f0 > 0 then arc(cx, cy, r, s(16), 135, 135 + 270 * f0, Color(255, 255, 255, 200)) end
            if f1 > f0 + 0.001 then arc(cx, cy, r, s(16), 135 + 270 * f0, 135 + 270 * f1, col) end
            draw.SimpleText(string.format('%.1f', have + (ok and shown or 0)), 'MKfont.40', cx, cy - s(10), color_white, 1, 1)
            draw.SimpleText('из ' .. math.Round(max) .. ' ' .. unit, 'MKfont.16', cx, cy + s(26), dim, 1, 1)
            draw.SimpleText('E', 'MKfont.14', cx - r * 0.72, cy + r * 0.78, dim, 1, 1)
            draw.SimpleText('F', 'MKfont.14', cx + r * 0.72, cy + r * 0.78, dim, 1, 1)
        else
            icon('fuelgauge', cx - s(36), cy - s(54), s(72), Color(255, 255, 255, 40), '')
            draw.SimpleText(hasCar and 'Бак не определён' or 'Подгоните машину', 'MKfont.18', cx, cy + s(54), color_white, 1, 1)
            draw.SimpleText(hasCar and 'VCMod не отдаёт топливо этой машины' or 'к колонке и нажмите E ещё раз', 'MKfont.14', cx, cy + s(78), dim, 1, 1)
        end

        -- легенда под кольцом
        if hasCar and max > 0 then
            local yy = ly + lh - s(74)
            drawbox(4, lx + s(24), yy, s(12), s(12), Color(255, 255, 255, 200))
            draw.SimpleText(string.format('В баке: %.1f %s', have, unit), 'MKfont.14', lx + s(44), yy + s(6), color_white, 0, 1)
            drawbox(4, lx + s(24), yy + s(26), s(12), s(12), col)
            draw.SimpleText(string.format('Дольём: %.1f %s', ok and amount or 0, unit), 'MKfont.14', lx + s(44), yy + s(32), color_white, 0, 1)
            draw.SimpleText(string.format('Свободно: %.1f', free), 'MKfont.14', lx + LW - s(24), yy + s(6), dim, 2, 1)
        end

        -- правая колонка: заголовки секций
        local rx = lx + LW + s(24)
        draw.SimpleText('Вид топлива', 'MKfont.18', rx, ly + s(10), color_white, 0, 1)
        draw.SimpleText('Сколько заправить', 'MKfont.18', rx, ly + s(176), color_white, 0, 1)
    end

    local rx = s(28) + LW + s(24)
    local RW = W - rx - s(28)

    -- закрыть
    local close = fr:Add('DButton')
    close:SetText('')
    close:SetSize(s(44), s(44))
    close:SetPos(W - s(28) - s(44), s(24))
    close.Paint = function(self, w, h)
        self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, self:IsHovered() and 1 or 0)
        drawbox(8, 0, 0, w, h, base)
        drawbox(8, 0, 0, w, h, ColorAlpha(accent, 255 * self.lerp))
        icon('crosscircle', s(12), s(12), s(20), color_white, '×')
    end
    close.DoClick = function() fr:Remove() end

    -- виды топлива
    local tw = (RW - s(12) * 2) / 3
    for i, t in ipairs({0, 1, 2}) do
        local ty = A.Types[t]
        local tile = fr:Add('DButton')
        tile:SetText('')
        tile:SetPos(rx + (i - 1) * (tw + s(12)), s(108) + s(28))
        tile:SetSize(tw, s(128))
        local state = not pumpHas[t] and 'none' or (hasCar and t ~= carType) and 'wrong' or 'ok'
        tile.Paint = function(self, w, h)
            local on = state == 'ok'
            local cur = sel == t and on
            self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, (self:IsHovered() and on) and 1 or 0)
            drawbox(10, 0, 0, w, h, cur and ColorAlpha(ty.col, 45) or base)
            drawoutline(10, 0, 0, w, h, cur and ty.col or Color(255, 255, 255, 20 + 40 * self.lerp), cur and 2 or 1)
            local a = on and 255 or 70
            drawbox(8, s(14), s(14), s(40), s(40), ColorAlpha(ty.col, on and 255 or 50))
            icon(ICON[t], s(22), s(22), s(24), Color(255, 255, 255, a), '')
            draw.SimpleText(ty.name, 'MKfont.16', s(14), s(74), Color(255, 255, 255, a), 0, 1)
            draw.SimpleText(money(ty.price) .. ' / ' .. ty.unit, 'MKfont.18', s(14), s(100), Color(255, 255, 255, on and 230 or 60), 0, 1)
            if state ~= 'ok' then
                draw.SimpleText(state == 'none' and 'нет на колонке' or 'не для вашей машины', 'MKfont.12', w - s(12), s(34), Color(235, 120, 110, 200), 2, 1)
            elseif cur then
                icon('checkcircle', w - s(34), s(22), s(20), ty.col, '✓')
            end
        end
        tile.DoClick = function() if state == 'ok' then sel = t end end
    end

    -- количество: [−] [значение / ползунок] [+]
    local qy = s(108) + s(196)
    local canFill = function() return ok and max > 0 and free >= 0.1 end
    local minus = iconButton(fr, 'minus', function() return canFill() and amount > 0.1 end, function() amount = math.max(0.1, math.ceil(amount) - 1) end)
    minus:SetPos(rx, qy) minus:SetSize(s(64), s(64))
    local plus = iconButton(fr, 'plus', function() return canFill() and amount < free end, function() amount = math.min(free, math.floor(amount) + 1) end)
    plus:SetPos(rx + RW - s(64), qy) plus:SetSize(s(64), s(64))

    local bar = fr:Add('DPanel')
    bar:SetPos(rx + s(76), qy)
    bar:SetSize(RW - s(152), s(64))
    bar:SetCursor('hand')
    bar.Paint = function(self, w, h)
        drawbox(8, 0, 0, w, h, dark)
        local col = (A.Types[sel] or A.Types[0]).col
        if canFill() then
            drawbox(6, s(4), s(4), math.max(s(8), (w - s(8)) * math.Clamp(shown / free, 0, 1)), h - s(8), ColorAlpha(col, 110))
            draw.SimpleText(string.format('%.1f %s', amount, unit), 'MKfont.28', w / 2, h / 2 - s(7), color_white, 1, 1)
            draw.SimpleText('тяните или крутите колесо мыши', 'MKfont.12', w / 2, h / 2 + s(17), dim, 1, 1)
        else
            local emptyTxt = not hasCar and '—' or (not ok and 'Колонка не подходит') or (max <= 0 and '—') or 'Бак полный'
            draw.SimpleText(emptyTxt, emptyTxt == '—' and 'MKfont.26' or 'MKfont.18', math.Round(w / 2), math.Round(h / 2), dim, 1, 1)
        end
    end
    local function setFrom(x) if canFill() then amount = math.Clamp(math.Round(x / bar:GetWide() * free, 1), 0.1, free) end end
    bar.OnMousePressed = function(self) self.drag = true setFrom(self:CursorPos()) end
    bar.OnMouseReleased = function(self) self.drag = false end
    bar.OnMouseWheeled = function(_, dlt) if canFill() then amount = math.Clamp(math.floor(amount) + dlt, 0.1, free) end end
    bar.Think = function(self)
        if self.drag then if not input.IsMouseDown(MOUSE_LEFT) then self.drag = false else setFrom(self:CursorPos()) end end
    end

    -- быстрые суммы
    local chips = {{'+5', 5}, {'+10', 10}, {'+20', 20}, {'Полный бак', -1}}
    local cw = (RW - s(10) * 3) / 4
    for i, c in ipairs(chips) do
        local b = fr:Add('DButton')
        b:SetText('')
        b:SetPos(rx + (i - 1) * (cw + s(10)), qy + s(76))
        b:SetSize(cw, s(40))
        b.Paint = function(self, w, h)
            local on = canFill()
            local act = on and ((c[2] == -1 and math.abs(amount - free) < 0.05) or (c[2] > 0 and math.abs(amount - math.min(c[2], free)) < 0.05))
            self.lerp = Lerp(FrameTime() * 12, self.lerp or 0, (self:IsHovered() and on) and 1 or 0)
            drawbox(8, 0, 0, w, h, act and ColorAlpha(accent, 200) or base)
            drawbox(8, 0, 0, w, h, ColorAlpha(accent, 90 * self.lerp))
            drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 25), 1)
            draw.SimpleText(c[1], 'MKfont.16', w / 2, h / 2, on and color_white or Color(255, 255, 255, 50), 1, 1)
        end
        b.DoClick = function()
            if not canFill() then return end
            surface.PlaySound('ui/buttonclickrelease.wav')
            amount = c[2] == -1 and free or math.min(c[2], free)
        end
    end

    -- чек и оплата
    local cost = function() return math.ceil(amount * (A.Types[sel] or A.Types[0]).price) end
    local check = fr:Add('DPanel')
    check:SetPos(rx, H - s(28) - s(64) - s(12) - s(70))
    check:SetSize(RW, s(70))
    check.Paint = function(self, w, h)
        drawbox(10, 0, 0, w, h, base)
        drawbox(3, 0, s(12), s(4), h - s(24), green)
        icon('receipt', s(20), (h - s(26)) / 2, s(26), color_white, '')
        draw.SimpleText('К оплате', 'MKfont.14', s(58), h / 2 - s(11), dim, 0, 1)
        draw.SimpleText(canFill() and money(cost()) or '—', 'MKfont.26', s(58), h / 2 + s(11), color_white, 0, 1)
        local wallet = LocalPlayer().GetMoney and LocalPlayer():GetMoney() or nil
        draw.SimpleText('Наличные', 'MKfont.14', w - s(20), h / 2 - s(11), dim, 2, 1)
        draw.SimpleText(wallet and money(wallet) or '—', 'MKfont.18', w - s(20), h / 2 + s(11), (wallet and canFill() and wallet < cost()) and Color(235, 110, 100) or color_white, 2, 1)
    end

    local pay = fr:Add('DButton')
    pay:SetText('')
    pay:SetPos(rx, H - s(28) - s(64))
    pay:SetSize(RW, s(64))
    local afford = function() return canFill() and amount >= 0.1 and LocalPlayer():CanAfford(cost()) end
    pay.Paint = function(self, w, h)
        local on = afford()
        self.lerp = Lerp(FrameTime() * 10, self.lerp or 0, (self:IsHovered() and on) and 1 or 0)
        drawbox(10, 0, 0, w, h, on and ColorAlpha(accent, 200 + 55 * self.lerp) or Color(40, 40, 40, 180))
        drawoutline(10, 0, 0, w, h, Color(255, 255, 255, 30 + 50 * self.lerp), 1)
        local txt = not hasCar and 'Нет машины у колонки' or not ok and 'Эта колонка не подходит' or max <= 0 and 'Бак не определён'
            or free < 0.1 and 'Бак полный'
            or (not LocalPlayer():CanAfford(cost()) and 'Не хватает денег') or ('Заправить ' .. string.format('%.1f %s', amount, unit) .. ' за ' .. money(cost()))
        surface.SetFont('MKfont.20')
        local tw2 = surface.GetTextSize(txt)
        local is = s(26)
        icon('wallet', (w - tw2) / 2 - is - s(10), (h - is) / 2, is, Color(255, 255, 255, on and 255 or 80), '')
        draw.SimpleText(txt, 'MKfont.20', w / 2, h / 2, Color(255, 255, 255, on and 255 or 110), 1, 1)
    end
    pay.DoClick = function()
        if not afford() then return end
        surface.PlaySound('ui/buttonclickrelease.wav')
        net.Start('rp.azs.Fill') net.WriteEntity(d.pump) net.WriteUInt(math.Clamp(math.floor(amount * 10 + 0.5), 1, 65535), 16) net.SendToServer()
    end
end)

-- ===================== аукцион (продавец бизнеса) =====================
local function timeLeft()
    local left = math.max(0, GetGlobalFloat('rp_azs_auc_end', 0) - CurTime())
    return string.format('%02d:%02d', math.floor(left / 60), math.floor(left % 60))
end

net.Receive('rp.azs.Auction', function()
    local d = net.ReadTable() or {}
    local W = s(560)
    local income = math.Round(A.Cut * 100) .. '% с каждой заправки'

    if d.owner then
        local f = frame('Бизнес «АЗС»', 'Продавец бизнеса', W, s(d.isOwner and 340 or 270))
        local y = s(100)
        y = infoRow(f, y, 'Владелец', d.owner, green)
        y = infoRow(f, y, 'Доход бизнеса', income)
        f.PaintExtra = function(_, w)
            draw.SimpleText('Аукцион начнётся, когда владелец покинет город.', 'MKfont.16', w / 2, y + s(12), dim, 1, 1)
        end
        if d.isOwner then
            local b = button(f, 'Открыть меню бизнеса', function() return true end, function()
                net.Start('rp.azs.BizReq') net.SendToServer()
            end)
            b:SetPos(s(28), f:GetTall() - s(28) - s(50))
            b:SetSize(W - s(56), s(50))
        end
        return
    end

    local f = frame('Аукцион: бизнес «АЗС»', 'Побеждает самая высокая ставка. Деньги списываются только у победителя.', W, s(520))
    local y = s(100)
    y = infoRow(f, y, 'До конца аукциона', function() return d.active and timeLeft() or '—' end, Color(255, 200, 80))
    y = infoRow(f, y, 'Текущая ставка', function()
        local top = GetGlobalInt('rp_azs_auc_top', 0)
        return top > 0 and money(top) or 'ставок нет'
    end, green)
    y = infoRow(f, y, 'Лидер', function()
        local l = GetGlobalString('rp_azs_auc_lead', '')
        return l ~= '' and l or '—'
    end)
    y = infoRow(f, y, 'Ваша ставка', d.mine > 0 and money(d.mine) or '—')
    y = infoRow(f, y, 'Доход бизнеса', income)

    local entry = f:Add('DTextEntry')
    entry:SetPos(s(28), y + s(6))
    entry:SetSize(W - s(56), s(46))
    entry:SetFont('MKfont.18')
    entry:SetNumeric(true)
    entry:SetValue(tostring(d.min or A.StartBid))
    entry.Paint = function(self, w, h)
        drawbox(8, 0, 0, w, h, dark)
        drawoutline(8, 0, 0, w, h, self:HasFocus() and accent or Color(255, 255, 255, 30), 1)
        if self:GetValue() == '' then draw.SimpleText('Сумма ставки', 'MKfont.16', s(14), h / 2, dim, 0, 1) end
        self:DrawTextEntryText(color_white, accent, color_white)
    end
    entry:SetTextInset(s(14), 0)

    local bid = button(f, function()
        return 'Сделать ставку (мин. ' .. money(A.MinBid(GetGlobalInt('rp_azs_auc_top', 0))) .. ')'
    end, function() return d.active and (tonumber(entry:GetValue()) or 0) > 0 end, function()
        net.Start('rp.azs.Bid') net.WriteUInt(math.Clamp(math.floor(tonumber(entry:GetValue()) or 0), 0, 4294967295), 32) net.SendToServer()
    end)
    bid:SetPos(s(28), f:GetTall() - s(28) - s(50))
    bid:SetSize(W - s(56), s(50))
end)

-- ===================== меню бизнеса (владелец, C-меню) =====================
function A.OpenMenu()
    net.Start('rp.azs.BizReq') net.SendToServer()
end

net.Receive('rp.azs.Biz', function()
    local d = net.ReadTable() or {}
    local W = s(620)
    local f = frame('Бизнес «АЗС»', 'Вы владелец с ' .. (d.since or '--:--') .. '. Бизнес слетает, если вы выйдете из игры.', W, s(720))
    local opened = RealTime()

    local y = s(100)
    y = infoRow(f, y, 'Счёт бизнеса', money(d.balance), green)
    y = infoRow(f, y, 'Заработано всего', money(d.total))
    y = infoRow(f, y, 'За текущий период', money(d.period))
    y = infoRow(f, y, 'Следующий замер через', function()
        local left = math.max(0, (d.nextLog or 0) - (RealTime() - opened))
        return string.format('%02d:%02d', math.floor(left / 60), math.floor(left % 60))
    end)
    y = infoRow(f, y, 'Доля с заправок / налог на бизнес', math.Round(A.Cut * 100) .. '% / ' .. math.Round((d.tax or 0) * 100) .. '%')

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
        net.Start('rp.azs.Withdraw') net.SendToServer()
    end)
    wd:SetPos(s(28), f:GetTall() - s(28) - s(50))
    wd:SetSize(W - s(56), s(50))
end)
