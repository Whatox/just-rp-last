-- "addons\\eui\\lua\\eui\\modules\\gangs\\cl_main.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Публичные данные организаций (аватарка и цвет — видны всем) и помощники для UI/ника над головой
eui.gang = eui.gang or {}
eui.gang.list = eui.gang.list or {}
eui.gang.pub = eui.gang.pub or {}

net.Receive('eui.gang:SyncPublic', function()
    local id = net.ReadUInt(16)
    local avatar = net.ReadString()
    local r, g, b = net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)
    local has = net.ReadBool()
    eui.gang.pub[id] = {avatar = avatar, color = has and Color(r, g, b) or nil}
end)

-- цвет названия: выбран лидером или белый
function eui.gang.GetColor(id)
    local p = id and eui.gang.pub[id]
    if p and p.color then return p.color end
    local g = id and eui.gang.list[id]
    local c = g and g.data and g.data.color
    if c then return Color(c.r or 255, c.g or 255, c.b or 255) end
    return color_white
end

function eui.gang.GetAvatarURL(id)
    local p = id and eui.gang.pub[id]
    if p and p.avatar and p.avatar ~= '' then return p.avatar end
    local g = id and eui.gang.list[id]
    local a = g and g.data and g.data.avatar
    if a and a ~= '' then return a end
end

-- материал аватарки (картинки грузятся и кешируются тем же загрузчиком, что и голосовой фон)
function eui.gang.GetAvatar(id)
    local url = eui.gang.GetAvatarURL(id)
    if not url or not (rp.voicebg and rp.voicebg.GetMaterial) then return end
    return rp.voicebg.GetMaterial(url)
end

-- ===== вкладка «Главное» в меню организации =====
-- длина в символах (на сервере свой utf8 без utf8.len)
local function ulen(t) local _, n = tostring(t or ''):gsub('[^\128-\191]', '') return n end

local function W(x) return eui.ScaleWide(x) end
local function H(x) return eui.ScaleTall(x) end
local cCard, cField, cDim = Color(20, 20, 20), Color(32, 32, 32), Color(255, 255, 255, 120)
local cIn, cOut = Color(91, 227, 87), Color(255, 95, 80)

local function btn(parent, text, onClick, accent)
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local hov = self:IsHovered()
        draw.RoundedBox(6, 0, 0, w, h, hov and enc.clrs.white or (accent or enc.clrs.line))
        draw.SimpleText(text, 'IM_15', w / 2, h / 2, hov and enc.clrs.black or enc.clrs.white, 1, 1)
    end
    b.DoClick = function() surface.PlaySound('ui/buttonclickrelease.wav') onClick() end
    return b
end

local function entry(parent, placeholder)
    local e = parent:Add('DTextEntry')
    e:SetFont('IM_15')
    e:SetDrawLanguageID(false)
    if e.SetTextInset then e:SetTextInset(W(10), 0) end
    e.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, cField)
        if self:GetText() == '' and placeholder and not self:HasFocus() then
            draw.SimpleText(placeholder, 'IM_15', W(10), self:IsMultiline() and H(14) or h / 2, cDim, 0, 1)
        end
        self:DrawTextEntryText(color_white, enc.clrs.rose, color_white)
    end
    return e
end

-- маленькое всплывающее окно поверх меню организации
local function popup(titleText, w, h)
    local bg = vgui.Create('EditablePanel')
    bg:SetSize(ScrW(), ScrH())
    bg:MakePopup()
    bg:SetAlpha(0)
    bg:AlphaTo(255, 0.12)
    bg.Paint = function(_, pw, ph) surface.SetDrawColor(0, 0, 0, 170) surface.DrawRect(0, 0, pw, ph) end
    bg.OnMousePressed = function(self) if not self.box:IsHovered() and not self.box:IsChildHovered() then self:Remove() end end
    bg.OnKeyCodePressed = function(self, key) if key == KEY_ESCAPE then self:Remove() end end

    local box = bg:Add('EditablePanel')
    bg.box = box
    box:SetSize(W(w), H(h))
    box:Center()
    box:DockPadding(W(20), H(56), W(20), H(20))
    box.Paint = function(_, bw, bh)
        draw.RoundedBox(8, 0, 0, bw, bh, cCard)
        draw.SimpleText(titleText, eui.Font('20:Bold'), W(20), H(28), color_white, 0, 1)
    end
    local x = box:Add('DButton')
    x:SetText('')
    x:SetSize(H(32), H(32))
    x:SetPos(W(w) - H(32) - W(12), H(12))
    x.Paint = function(self, bw, bh)
        draw.RoundedBox(6, 0, 0, bw, bh, self:IsHovered() and enc.clrs.rose or cField)
        draw.SimpleText('×', eui.Font('20:Bold'), bw / 2, bh / 2 - 1, color_white, 1, 1)
    end
    x.DoClick = function() bg:Remove() end
    return box, bg
end

local function moneyPopup(act, budget)
    local box, bg = popup(act == 1 and 'Пополнить бюджет' or 'Снять из бюджета', 420, 196)
    local info = box:Add('DLabel')
    info:Dock(TOP)
    info:SetFont('IM_15')
    info:SetTextColor(cDim)
    info:SetText(act == 1 and ('У вас: ' .. rp.FormatMoney(LocalPlayer():GetMoney() or 0)) or ('В бюджете: ' .. rp.FormatMoney(budget)))
    info:SizeToContents()
    local e = entry(box, 'Сумма')
    e:Dock(TOP)
    e:DockMargin(0, H(10), 0, 0)
    e:SetTall(H(42))
    e:SetNumeric(true)
    e:RequestFocus()
    local function send()
        local n = math.floor(tonumber(e:GetText()) or 0)
        if n < 1 then return end
        net.Start('eui.gang:Budget') net.WriteUInt(act, 2) net.WriteUInt(math.min(n, 4294967295), 32) net.SendToServer()
        bg:Remove()
    end
    e.OnEnter = send
    local ok = btn(box, act == 1 and 'Пополнить' or 'Снять', send, enc.clrs.rose)
    ok:Dock(TOP)
    ok:DockMargin(0, H(10), 0, 0)
    ok:SetTall(H(42))
end

local function historyPopup(D)
    local box = popup('История бюджета', 560, 520)
    local sc = box:Add('eui.ScrollPanel')
    sc:Dock(FILL)
    local function fill()
        sc:Clear()
        local list = D().history or {}
        if #list == 0 then
            local l = sc:Add('DLabel')
            l:Dock(TOP)
            l:SetFont('IM_15')
            l:SetTextColor(cDim)
            l:SetText('Пока никто не пополнял и не снимал.')
            l:SizeToContents()
            return
        end
        for _, e in ipairs(list) do
            local isIn = e.k == 'in'
            local r = sc:Add('Panel')
            r:Dock(TOP)
            r:DockMargin(0, 0, 0, H(4))
            r:SetTall(H(40))
            r.Paint = function(_, w, h)
                draw.RoundedBox(6, 0, 0, w, h, cField)
                draw.SimpleText(e.n or '?', eui.Font('16:SemiBold'), W(12), h / 2 - H(7), color_white, 0, 1)
                draw.SimpleText(os.date('%d.%m.%Y %H:%M', e.t or 0) .. ' · ' .. (isIn and 'пополнение' or 'снятие'), 'IM_15', W(12), h / 2 + H(9), cDim, 0, 1)
                draw.SimpleText((isIn and '+' or '−') .. rp.FormatMoney(e.a or 0), eui.Font('16:SemiBold'), w - W(12), h / 2, isIn and cIn or cOut, 2, 1)
            end
        end
    end
    fill()
    hook.Add('OnGangDataUpdate', sc, fill)
end

local function settingsPopup(id, G, D)
    local box = popup('Настройки организации', 560, 560)

    local function label(t)
        local l = box:Add('DLabel')
        l:Dock(TOP)
        l:DockMargin(0, H(6), 0, H(6))
        l:SetFont('IM_15')
        l:SetTextColor(cDim)
        l:SetText(t)
        l:SizeToContents()
    end

    label('Аватарка (прямая ссылка imgur)')
    local av = box:Add('Panel')
    av:Dock(TOP)
    av:SetTall(H(40))
    local avE
    local avSave = btn(av, 'Сохранить', function()
        net.Start('eui.gang:SetAvatar') net.WriteString(string.Trim(avE:GetText())) net.SendToServer()
    end, enc.clrs.rose)
    avSave:Dock(RIGHT)
    avSave:DockMargin(W(6), 0, 0, 0)
    avSave:SetWide(W(110))
    avE = entry(av, 'https://i.imgur.com/xxxxxxx.png')
    avE:Dock(FILL)
    avE:SetText(D().avatar or '')

    label('Описание (до 200 символов)')
    local deE = entry(box, 'Пара слов об организации')
    deE:Dock(TOP)
    deE:SetTall(H(86))
    deE:SetMultiline(true)
    deE:SetText(D().desc or '')
    deE.AllowInput = function(self) return ulen(self:GetText()) >= 200 end
    local deRow = box:Add('Panel')
    deRow:Dock(TOP)
    deRow:DockMargin(0, H(6), 0, 0)
    deRow:SetTall(H(36))
    deRow.Paint = function(_, w, h)
        local n = ulen(deE:GetText())
        draw.SimpleText(n .. ' / 200', 'IM_15', 0, h / 2, n > 200 and cOut or cDim, 0, 1)
    end
    local deSave = btn(deRow, 'Сохранить', function()
        local t = deE:GetText()
        if ulen(t) > 200 then return end
        net.Start('eui.gang:SetDesc') net.WriteString(t) net.SendToServer()
    end, enc.clrs.rose)
    deSave:Dock(RIGHT)
    deSave:SetWide(W(110))

    label('Цвет названия')
    local co = box:Add('Panel')
    co:Dock(FILL)
    local mixer = co:Add('DColorMixer')
    mixer:Dock(LEFT)
    mixer:SetWide(W(290))
    mixer:SetPalette(false)
    mixer:SetAlphaBar(false)
    mixer:SetWangs(true)
    mixer:SetColor(eui.gang.GetColor(id))
    local coR = co:Add('Panel')
    coR:Dock(FILL)
    coR:DockMargin(W(12), 0, 0, 0)
    coR.Paint = function(_, w, h)
        draw.RoundedBox(6, 0, 0, w, H(60), cField)
        local c = mixer:GetColor()
        local g = G()
        draw.SimpleText(g and g.name or '', eui.Font('20:Bold'), w / 2, H(30), Color(c.r, c.g, c.b), 1, 1)
    end
    local coSave = btn(coR, 'Сохранить цвет', function()
        local c = mixer:GetColor()
        net.Start('eui.gang:SetColor') net.WriteUInt(c.r, 8) net.WriteUInt(c.g, 8) net.WriteUInt(c.b, 8) net.SendToServer()
    end, enc.clrs.rose)
    coSave:Dock(BOTTOM)
    coSave:SetTall(H(40))
end

function eui.gang.BuildMain(parent)
    local pl = LocalPlayer()
    local id = pl:GetGang()
    local function G() return eui.gang.list[pl:GetGang() or 0] end
    local function D() local g = G() return g and g.data or {} end
    local function isLeader() return (D().members or {})[pl:SteamID64()] == eui.gang.rank.LEADER end

    local root = vgui.Create('Panel', parent)
    net.Start('eui.gang:Rating') net.SendToServer()   -- PTS и место в рейтинге

    -- ===== карточка организации =====
    local card = root:Add('Panel')
    card:Dock(TOP)
    card:SetTall(H(170))
    card:DockPadding(H(170), H(20), W(20), H(20))
    local AV = H(130)
    card.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, cCard)
        draw.RoundedBox(8, H(20), H(20), AV, AV, cField)
        local m = eui.gang.GetAvatar(id)
        if m then
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(m)
            surface.DrawTexturedRect(H(20), H(20), AV, AV)
        else
            draw.SimpleText(eui.gang.GetAvatarURL(id) and '…' or 'нет фото', 'IM_15', H(20) + AV / 2, H(20) + AV / 2, cDim, 1, 1)
        end
    end

    local nameRow = card:Add('Panel')
    nameRow:Dock(TOP)
    nameRow:SetTall(H(34))
    nameRow.Paint = function(_, w, h)
        local g = G()
        draw.SimpleText(g and g.name or '', eui.Font('20:Bold'), 0, h / 2, eui.gang.GetColor(id), 0, 1)
    end
    if isLeader() then
        local set = btn(nameRow, 'Настройки', function() settingsPopup(id, G, D) end)
        set:Dock(RIGHT)
        set:SetWide(W(120))
    end

    local meta = card:Add('Panel')
    meta:Dock(TOP)
    meta:SetTall(H(22))
    meta.Paint = function(_, w, h)
        local d = D()
        local n, on, leaderName = 0, 0, '—'
        for sid, r in pairs(d.members or {}) do
            n = n + 1
            local p = player.GetBySteamID64(sid)
            if IsValid(p) then on = on + 1 end
            if r == eui.gang.rank.LEADER then leaderName = IsValid(p) and p:Name() or 'не в сети' end
        end
        local x = 0
        local function part(icon, text, col)
            if FlatIcons and FlatIcons.Draw(icon, x, h / 2 - H(8), H(16), col or cDim) then x = x + H(16) + W(6) end
            surface.SetFont('IM_15')
            draw.SimpleText(text, 'IM_15', x, h / 2, col or cDim, 0, 1)
            x = x + surface.GetTextSize(text) + W(18)
        end
        part('crown', 'Лидер: ' .. leaderName)
        part('users', n .. ' / ' .. eui.gang.GetLimit(G() or {data = d}) .. ' участников, в сети ' .. on)
        local R = eui.gang.rating
        if R and R.myPlace > 0 then part('ranking', string.Comma(R.myPts) .. ' PTS · ' .. R.myPlace .. ' место в рейтинге', Color(245, 195, 70)) end
    end

    local desc = card:Add('DLabel')
    desc:Dock(FILL)
    desc:DockMargin(0, H(8), 0, 0)
    desc:SetFont('IM_15')
    desc:SetWrap(true)
    desc:SetContentAlignment(7)
    local function refreshDesc()
        local t = D().desc
        local has = t and t ~= ''
        desc:SetText(has and t or 'Описание не задано.')
        desc:SetTextColor(has and color_white or cDim)
    end
    refreshDesc()

    -- ===== бюджет: сумма и все действия в одной строке =====
    local bud = root:Add('Panel')
    bud:Dock(TOP)
    bud:DockMargin(0, H(10), 0, 0)
    bud:SetTall(H(76))
    bud:DockPadding(W(20), H(18), W(18), H(18))
    bud.Paint = function(_, w, h)
        draw.RoundedBox(8, 0, 0, w, h, cCard)
        local bx = W(20)
        if FlatIcons and FlatIcons.Draw('wallet', W(20), h / 2 - H(14), H(28), cIn) then bx = W(62) end
        draw.SimpleText('Бюджет организации', 'IM_15', bx, h / 2 - H(10), cDim, 0, 1)
        draw.SimpleText(rp.FormatMoney(tonumber(D().budget) or 0), eui.Font('20:Bold'), bx, h / 2 + H(11), cIn, 0, 1)
    end
    local function add(text, fn, accent)
        local b = btn(bud, text, fn, accent)
        b:Dock(RIGHT)
        b:DockMargin(W(8), 0, 0, 0)
        b:SetWide(W(130))
    end
    add('История', function() historyPopup(D) end)
    if isLeader() then add('Снять', function() moneyPopup(2, tonumber(D().budget) or 0) end) end
    add('Пополнить', function() moneyPopup(1) end, enc.clrs.rose)

    function root:OnGangUpdate() refreshDesc() end

    return root
end
