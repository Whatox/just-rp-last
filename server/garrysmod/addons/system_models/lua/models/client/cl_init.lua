-- "addons\\system_models\\lua\\models\\client\\cl_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Меню моделей: слева карточки, справа большой просмотр и покупка (донат-рубли или игровая валюта).
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 22, 30}) do
        surface.CreateFont('jm.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('jm.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'just_models.fonts', fonts)

local C = {bg = Color(14, 15, 18, 224), side = Color(16, 17, 20, 225), card = Color(22, 23, 27, 220), card2 = Color(30, 32, 37, 235), line = Color(255, 255, 255, 24),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), redH = Color(205, 58, 56), green = Color(70, 170, 100), greenH = Color(88, 196, 120), gold = Color(240, 190, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local rub = Material('cloud/f4/rubles.png', 'mips smooth') -- та же иконка, что у счёта в F4
local function ico(name, x, y, s, col)
    if name == 'rub' then
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(rub)
        surface.DrawTexturedRect(x, y, s, s)
        return true
    end
    return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white)
end
local function mix(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function hv(p, on) p.hvf = math.Approach(p.hvf or 0, on and 1 or 0, FrameTime() * 8) return p.hvf end
local function money(n) return rp.FormatMoney(n) end

local fr
local st = {owned = {}, equip = 'nil', sel = nil, tab = 1}

local function has(id) return table.HasValue(st.owned, id) end
local function sorted()
    local t = {}
    for id, v in pairs(just_models.selling) do
        if st.tab == 1 or (st.tab == 2 and has(id)) or (st.tab == 3 and not has(id)) then t[#t + 1] = {id = id, v = v} end
    end
    table.sort(t, function(a, b)
        if a.v.cost ~= b.v.cost then return a.v.cost < b.v.cost end
        return a.id < b.id
    end)
    return t
end

local function button(parent, icon, label, sub, base, hover, click)
    local b = parent:Add('DButton')
    b:SetText('')
    b.DoClick = click
    b.Paint = function(s, w, h)
        local f = hv(s, s:IsHovered() and not s.off)
        box(S(12), 0, 0, w, h, s.off and C.card or mix(f, base, hover))
        local x = S(18)
        if ico(icon, x, h / 2 - S(11), S(22), s.off and C.dim or C.white) then x = x + S(34) end
        local ask = s.ask and s.ask > CurTime()
        draw.SimpleText(ask and 'Нажмите ещё раз' or label, 'jm.B18', x, sub and h / 2 - S(10) or h / 2, s.off and C.dim or C.white, 0, 1)
        if sub then draw.SimpleText(ask and 'чтобы подтвердить покупку' or (isfunction(sub) and sub() or sub), 'jm.F14', x, h / 2 + S(11), Color(255, 255, 255, s.off and 90 or 200), 0, 1) end
    end
    return b
end

local function build()
    if not IsValid(fr) then return end
    fr.Grid:Clear()
    local list = sorted()
    if not st.sel or not just_models.selling[st.sel] then st.sel = (st.equip ~= 'nil' and st.equip) or (list[1] and list[1].id) end
    local cw, ch = math.floor((fr.ListW - S(20) - S(14) * 3) / 4), S(270)
    for _, it in ipairs(list) do
        local id, v = it.id, it.v
        local c = fr.Grid:Add('DButton')
        c:SetText('')
        c:SetSize(cw, ch)
        c.Paint = function(s, w, h)
            local on = st.sel == id
            local f = hv(s, s:IsHovered() or on)
            box(S(14), 0, 0, w, h, mix(f, C.card, C.card2))
            box(S(14), 0, h - S(5), w, S(5), v.color)
            if on then outl(S(14), 0, 0, w, h, v.color) end
            draw.SimpleText(v.name, 'jm.B16', w / 2, h - S(66), C.white, 1, 1)
            draw.SimpleText(v.type, 'jm.F14', w / 2, h - S(46), v.color, 1, 1)
            local own = has(id)
            if own then
                draw.SimpleText(st.equip == id and 'Надета' or 'Куплена', 'jm.F14', w / 2, h - S(25), C.greenH, 1, 1)
            else
                surface.SetFont('jm.B16')
                local tw = surface.GetTextSize(v.cost)
                local px = w / 2 - (tw + S(24)) / 2
                ico('rub', px, h - S(34), S(18))
                draw.SimpleText(v.cost, 'jm.B16', px + S(24), h - S(25), C.white, 0, 1)
            end
        end
        c.DoClick = function() st.sel = id surface.PlaySound('ui/buttonclick.wav') fr.Show() end
        local icon = c:Add('SpawnIcon')
        icon:SetSize(S(160), S(160))
        icon:SetPos(cw / 2 - S(80), S(14))
        icon:SetModel(v.model)
        icon:SetTooltip(false)
        icon:SetMouseInputEnabled(false)
        icon.PaintOver = function() end
    end
    fr.Empty = #list == 0
    fr.Show()
end

local function open()
    if IsValid(fr) then return build() end
    fr = vgui.Create('EditablePanel')
    local W, H = math.min(S(1520), ScrW() - 20), math.min(S(860), ScrH() - 20)
    fr:SetSize(W, H)
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.15)
    fr.OnKeyCodePressed = function(s, k) if k == KEY_ESCAPE then s:Remove() gui.HideGameUI() end end
    fr.Think = function(s) if input.IsKeyDown(KEY_ESCAPE) then s:Remove() gui.HideGameUI() end end
    fr.Paint = function(_, w, h)
        box(S(18), 0, 0, w, h, C.bg)
        outl(S(18), 0, 0, w, h, C.line)
        box(S(10), S(28), S(24), S(46), S(46), C.red)
        ico('user', S(39), S(35), S(24))
        draw.SimpleText('Модели', 'jm.B30', S(90), S(38), C.white, 0, 1)
        draw.SimpleText('Куплено ' .. #st.owned .. ' из ' .. table.Count(just_models.selling), 'jm.F16', S(90), S(64), C.dim, 0, 1)
        -- балансы
        local x = w - S(90)
        local function bal(icon, txt, col)
            surface.SetFont('jm.B18')
            local tw = surface.GetTextSize(txt)
            local bw = tw + S(58)
            x = x - bw
            box(S(10), x, S(26), bw, S(42), C.card)
            ico(icon, x + S(14), S(37), S(20), col)
            draw.SimpleText(txt, 'jm.B18', x + S(44), S(47), C.white, 0, 1)
            x = x - S(12)
        end
        bal('rub', string.Comma(LocalPlayer():GetNWInt('kyl_balance')), C.white)
        bal('wallet', money(LocalPlayer():GetMoney()), C.greenH)
    end

    local x = fr:Add('DButton')
    x:SetText('')
    x:SetSize(S(42), S(42))
    x:SetPos(W - S(68), S(26))
    x.DoClick = function() fr:Remove() end
    x.Paint = function(s, w, h)
        box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.card, C.red))
        draw.SimpleText('✕', 'jm.B18', w / 2, h / 2, C.white, 1, 1)
    end

    -- вкладки
    local tx = S(28)
    for i, name in ipairs({'Все модели', 'Мои модели', 'Не куплены'}) do
        local b = fr:Add('DButton')
        b:SetText('')
        surface.SetFont('jm.B16')
        local bw = surface.GetTextSize(name) + S(40)
        b:SetSize(bw, S(40))
        b:SetPos(tx, S(96))
        tx = tx + bw + S(10)
        b.DoClick = function() st.tab = i build() end
        b.Paint = function(s, w, h)
            box(S(10), 0, 0, w, h, st.tab == i and C.red or mix(hv(s, s:IsHovered()), C.card, C.card2))
            draw.SimpleText(name, 'jm.B16', w / 2, h / 2, C.white, 1, 1)
        end
    end

    local PW = S(440)
    local scroll = fr:Add('DScrollPanel')
    scroll:SetPos(S(28), S(152))
    scroll:SetSize(W - PW - S(80), H - S(180))
    local bar = scroll:GetVBar()
    bar:SetWide(S(6))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) box(S(3), 0, 0, w, h, C.side) end
    bar.btnGrip.Paint = function(_, w, h) box(S(3), 0, 0, w, h, C.red) end
    scroll.PaintOver = function(_, w, h) if fr.Empty then draw.SimpleText('Здесь пока пусто', 'jm.F22', w / 2, h / 2, C.dim, 1, 1) end end
    local grid = scroll:Add('DIconLayout')
    grid:Dock(TOP)
    grid:SetSpaceX(S(14))
    grid:SetSpaceY(S(14))
    fr.Grid = grid
    fr.ListW = scroll:GetWide()

    -- просмотр
    local pv = fr:Add('EditablePanel')
    pv:SetSize(PW, H - S(124))
    pv:SetPos(W - PW - S(28), S(96))
    pv.Paint = function(_, w, h)
        box(S(16), 0, 0, w, h, C.side)
        local v = st.sel and just_models.selling[st.sel]
        if not v then return end
        draw.SimpleText(v.name, 'jm.B22', S(22), S(32), C.white, 0, 1)
        surface.SetFont('jm.B14')
        local tw = surface.GetTextSize(v.type)
        box(S(8), S(22), S(52), tw + S(22), S(26), ColorAlpha(v.color, 50))
        draw.SimpleText(v.type, 'jm.B14', S(33), S(65), v.color, 0, 1)
    end
    local mdl = pv:Add('DModelPanel')
    mdl:SetPos(0, S(84))
    mdl:SetSize(PW, pv:GetTall() - S(84) - S(190))
    mdl:SetFOV(26)
    mdl:SetCursor('sizewe')
    mdl.yaw = 0
    mdl.DragMousePress = function(s) s.px = gui.MouseX() s.drag = true end
    mdl.DragMouseRelease = function(s) s.drag = false end
    mdl.LayoutEntity = function(s, ent)
        if s.drag then
            local mx = gui.MouseX()
            s.yaw = s.yaw + (mx - (s.px or mx)) * 0.7
            s.px = mx
        else
            s.yaw = s.yaw + FrameTime() * 8
        end
        ent:SetAngles(Angle(0, s.yaw, 0))
    end
    local btns = pv:Add('EditablePanel')
    btns:SetPos(S(22), pv:GetTall() - S(176))
    btns:SetSize(PW - S(44), S(156))

    fr.Show = function()
        btns:Clear()
        local id = st.sel
        local v = id and just_models.selling[id]
        mdl:SetVisible(v ~= nil)
        if not v then return end
        if mdl.cur ~= v.model then
            mdl.cur = v.model
            mdl:SetModel(v.model)
            mdl.yaw = 0
            local e = mdl.Entity
            if IsValid(e) then
                -- рост по костям головы: границы у некоторых моделей неверные
                local top = 72
                local bone = e:LookupBone('ValveBiped.Bip01_Head1')
                if bone then
                    e:SetupBones()
                    local m = e:GetBoneMatrix(bone)
                    if m then top = math.Clamp(m:GetTranslation().z - e:GetPos().z + 12, 66, 95) end
                end
                mdl:SetCamPos(Vector(top * 3, 0, top * 0.5 + 6))
                mdl:SetLookAt(Vector(0, 0, top * 0.5))
                local seq = e:LookupSequence('pose_standing_02')
                if seq <= 0 then seq = e:LookupSequence('idle_all_01') end
                if seq > 0 then e:SetSequence(seq) end
            end
        end
        local bw = btns:GetWide()
        if has(id) then
            local on = st.equip == id
            local b = button(btns, on and 'exit' or 'user', on and 'Снять модель' or 'Надеть модель', nil, on and C.card2 or C.red, on and C.redH or C.redH, function()
                net.Start('just_models_equip') net.WriteString(id) net.WriteBool(not on) net.SendToServer()
            end)
            b:SetSize(bw, S(66))
            b:SetPos(0, S(84))
            return
        end
        local function buy(y, icon, label, donate, base, hover, lack)
            local b
            b = button(btns, icon, label, function() return lack() and 'не хватает средств' or (donate and 'оплата донат-рублями' or 'оплата игровой валютой') end, base, hover, function()
                if b.off then surface.PlaySound('buttons/button10.wav') return end
                if not b.ask or b.ask < CurTime() then b.ask = CurTime() + 3 return end
                b.ask = nil
                net.Start('just_models_buy') net.WriteString(id) net.WriteBool(donate) net.SendToServer()
            end)
            b.Think = function(s) s.off = lack() end
            b:SetSize(bw, S(70))
            b:SetPos(0, y)
        end
        buy(0, 'wallet', money(v.money or 0), false, C.green, C.greenH, function() return not LocalPlayer():CanAfford(v.money or math.huge) end)
        buy(S(82), 'rub', string.Comma(v.cost), true, C.card2, Color(66, 61, 63), function() return not KylDonate.CanAfford(LocalPlayer(), v.cost) end)
    end
    build()
end

net.Receive('just_models.OpenMenu', function()
    st.owned = net.ReadTable()
    st.equip = net.ReadString()
    open()
end)
