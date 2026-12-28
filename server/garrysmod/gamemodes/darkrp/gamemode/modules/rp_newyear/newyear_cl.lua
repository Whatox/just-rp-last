-- "gamemodes\\darkrp\\gamemode\\modules\\rp_newyear\\newyear_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Новогодний ивент (клиент): диалоги NPC, меню ивента (магазин и квесты), HUD.
-- Интерфейс сделан по макетам Figma: newyearnpc (диалог) и newyearmenu (Frame 124 — магазин, Frame 123 — квесты).
-- Все координаты ниже — в пикселях макета 1920x1080; под экран они масштабируются (K) и центрируются.
rp.newyear = rp.newyear or {}
local NY = rp.newyear
NY.My = NY.My or {}

local RNDX = include('autorun/client/rndx.lua')

-- ===== масштаб макета под любой экран =====
local K, OX, OY = 1, 0, 0
local function layout()
    K = math.min(ScrW() / 1920, ScrH() / 1080)
    OX = (ScrW() - 1920 * K) / 2
    OY = (ScrH() - 1080 * K) / 2
end
local function L(v) return math.Round(v * K) end          -- длина
local function X(v) return math.Round(OX + v * K) end     -- координата X макета
local function Y(v) return math.Round(OY + v * K) end     -- координата Y макета

-- шрифты макета: Montserrat Medium / SemiBold, размеры из Figma (у диалога в макете Gilroy — у игроков его нет, заменён на Montserrat)
local FONT_SIZES = {13, 16, 18, 19, 20, 22, 24, 32, 40}
local function fonts()
    layout()
    for _, n in ipairs(FONT_SIZES) do
        surface.CreateFont('nym' .. n, {font = 'Montserrat Medium', size = math.max(8, L(n)), weight = 500, extended = true, antialias = true})
        surface.CreateFont('nys' .. n, {font = 'Montserrat SemiBold', size = math.max(8, L(n)), weight = 600, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'ny.fonts', fonts)

-- цвета макета
local C = {
    white   = Color(255, 255, 255),
    half    = Color(255, 255, 255, 128),     -- #ffffff 50%
    grey    = Color(138, 138, 138),          -- #8a8a8a «Баланс»
    line    = Color(255, 255, 255, 51),      -- линии и обводки карточек: #ffffff 20%
    cardBg  = Color(217, 217, 217, 13),      -- #d9d9d9 5%
    blueTop = Color(66, 183, 241, 51),       -- градиент #42b7f1, непрозрачность заливки 20%
    blue    = Color(66, 183, 241),           -- #42b7f1 кнопки
    bar     = Color(69, 173, 225),           -- #45ade1 ползунок
    pill    = Color(255, 255, 255, 51),      -- #ffffff 20% плашки/кнопки
    price   = Color(217, 217, 217, 51),      -- #d9d9d9 20% кнопка цены
    panel   = Color(217, 217, 217, 26),      -- #d9d9d9 10% плашка баланса
    sep     = Color(124, 131, 126),          -- #7c837e разделитель у логотипа
    dlgBlue = Color(81, 162, 255),           -- #51a2ff кнопки диалога
    dlgLine = Color(255, 255, 255, 26),      -- #ffffff 10% обводка кнопок диалога
    dlgDark = Color(20, 20, 20, 153),        -- #141414 60%
}

-- ===== картинки из макета (встроены в newyear_img*_cl.lua) =====
local mats = {}
function NY.Mat(name)
    if mats[name] ~= nil then return mats[name] or nil end
    local t = NY.Img and NY.Img[name]
    if not t then return end
    local b64 = ''
    for i = 1, t.n do
        if not t.parts[i] then return end
        b64 = b64 .. t.parts[i]
    end
    local data = util.Base64Decode(b64)
    if not data then mats[name] = false return end
    file.CreateDir('ny_img')
    local path = 'ny_img/' .. name .. '.' .. t.ext
    if file.Size(path, 'DATA') ~= #data then file.Write(path, data) end
    local m = Material('data/' .. path, 'smooth mips')
    mats[name] = (m and not m:IsError()) and m or false
    return mats[name] or nil
end

-- ===== примитивы =====
local function rect(r, x, y, w, h, col) draw.RoundedBox(r, x, y, w, h, col) end
local function outline(r, x, y, w, h, col, t)
    if RNDX and RNDX.DrawOutlined then RNDX.DrawOutlined(r, x, y, w, h, col, t or 1) end
end
local function blur(r, x, y, w, h)
    if RNDX and RNDX.Draw and RNDX.BLUR then RNDX.Draw(r, x, y, w, h, nil, RNDX.BLUR) end
end
local function image(name, r, x, y, w, h, col)
    local m = NY.Mat(name)
    if not m then return end
    if r > 0 and RNDX and RNDX.DrawMaterial then return RNDX.DrawMaterial(r, x, y, w, h, col or C.white, m) end
    surface.SetDrawColor(col or C.white)
    surface.SetMaterial(m)
    surface.DrawTexturedRect(x, y, w, h)
end
local gradUp = Material('gui/gradient_up')
local function gradient(r, x, y, w, h, col)
    if RNDX and RNDX.DrawMaterial then return RNDX.DrawMaterial(r, x, y, w, h, col, gradUp) end
    surface.SetDrawColor(col) surface.SetMaterial(gradUp) surface.DrawTexturedRect(x, y, w, h)
end
local function text(t, font, x, y, col, ax, ay) return draw.SimpleText(t, font, x, y, col, ax or 0, ay or 0) end
local function tw(t, font) surface.SetFont(font) return (surface.GetTextSize(t)) end

-- карточка макета («Rectangle 51»): #d9d9d9 5% + линейный градиент #42b7f1 (0 → 20%) сверху вниз + обводка #fff 20%, R15
local function glow(x, y, w, h)
    local r = L(15)
    for i = 1, 8 do outline(r + L(i * 2), x - L(i * 2), y - L(i * 2), w + L(i * 4), h + L(i * 4), Color(66, 183, 241, 26 - i * 3), L(2)) end
end
local function card(x, y, w, h, current, noGlow)
    local r = L(15)
    if current and not noGlow then
        -- DROP_SHADOW #42b7f1 30%, размытие 15.9, растяжка 5 → мягкое свечение вокруг
        for i = 1, 8 do outline(r + L(i * 2), x - L(i * 2), y - L(i * 2), w + L(i * 4), h + L(i * 4), Color(66, 183, 241, 26 - i * 3), L(2)) end
    end
    rect(r, x, y, w, h, C.cardBg)
    gradient(r, x, y, w, h, C.blueTop)
    if current then outline(r, x, y, w, h, C.blue, L(2)) else outline(r, x, y, w, h, C.line, 1) end
end

local function money(n)
    local s = tostring(math.floor(n or 0)):reverse():gsub('(%d%d%d)', '%1 '):reverse()
    return (s:gsub('^ ', ''))
end

local function wrap(t, font, maxw)
    surface.SetFont(font)
    local lines, line = {}, ''
    for word in string.gmatch(t, '%S+') do
        local s = line == '' and word or (line .. ' ' .. word)
        if surface.GetTextSize(s) > maxw and line ~= '' then lines[#lines + 1] = line line = word else line = s end
    end
    if line ~= '' then lines[#lines + 1] = line end
    return lines
end

-- ===== синхронизация =====
net.Receive('ny.Sync', function()
    local len = net.ReadUInt(32)
    local t = util.JSONToTable(util.Decompress(net.ReadData(len)) or '') or {}
    local p = {}
    for k, v in pairs(t.progress or {}) do p[tonumber(k)] = v end
    t.progress = p
    t.owned, t.got = t.owned or {}, t.got or {}
    NY.My = t
    if IsValid(NY.Frame) and NY.Frame.Refresh then NY.Frame:Refresh() end
end)

-- ===================================================================================
-- ДИАЛОГ NPC — макет «новогодний ивент диалог 1 вариант»
--   градиент «image 526»: чёрный 0% → 100% сверху вниз, непрозрачность 68%, на весь экран
--   блок 609 шириной по центру; имя Semibold 32 [655,785]; бейдж #51a2ff R6 107x31 (+9 от имени, y+3), текст Semibold 19 по центру
--   реплика Medium 22 [655,833] ширина 609; кнопки 278x54 R9 #51a2ff, обводка #fff 10%, шаг 290 по X и 66 по Y, текст Medium 20 с отступом 28
--   «Нет, спасибо»: #141414 60% + размытие фона 15, ширина по тексту (179 в макете)
-- ===================================================================================
local dlg
local function closeDialog()
    if IsValid(dlg) then dlg:Remove() end
    dlg = nil
end

-- координаты диалога привязаны к низу по центру экрана
local function DX(v) return math.Round(ScrW() / 2 + (v - 960) * K) end
local function DY(v, shift) return math.Round(ScrH() - (1080 - v + (shift or 0)) * K) end

net.Receive('ny.Dialog', function()
    local ent = net.ReadEntity()
    local name, tag, msg = net.ReadString(), net.ReadString(), net.ReadString()
    local buttons = {}
    for i = 1, net.ReadUInt(4) do buttons[i] = {id = net.ReadString(), label = net.ReadString(), secondary = net.ReadBool()} end
    closeDialog()
    if not IsValid(ent) then return end
    layout()

    local lines = wrap(msg, 'nym22', L(609))
    local extraText = math.max(0, #lines - 2) * 27               -- в макете реплика в 2 строки
    local rows = math.ceil(#buttons / 2)
    local shift = math.max(0, rows - 2) * 66 + extraText          -- чем больше строк, тем выше блок; низ остаётся на 1026
    local gradUpMat = Material('gui/gradient_up')

    dlg = vgui.Create('EditablePanel')
    dlg:SetSize(ScrW(), ScrH())
    dlg:MakePopup()
    dlg:SetKeyboardInputEnabled(false)
    dlg.ent = ent
    dlg.lockAng = LocalPlayer():EyeAngles()
    dlg:SetAlpha(0)
    dlg:AlphaTo(255, 0.15)
    dlg.Paint = function(self, w, h)
        -- image 526: прозрачный сверху → чёрный снизу, 68%
        surface.SetDrawColor(0, 0, 0, 173)
        surface.SetMaterial(gradUpMat)
        surface.DrawTexturedRect(0, 0, w, h)
        local x0, y0 = DX(655), DY(785, shift)
        text(name, 'nys32', x0, y0, C.white)
        local nw = tw(name, 'nys32')
        local bw = math.max(L(107), tw(tag, 'nys19') + L(22))
        local bx, by = x0 + nw + L(9), y0 + L(3)
        rect(L(6), bx, by, bw, L(31), C.dlgBlue)
        outline(L(6), bx, by, bw, L(31), C.dlgLine, 1)
        text(tag, 'nys19', bx + bw / 2, by + L(31) / 2, C.white, 1, 1)
        for i, l in ipairs(lines) do text(l, 'nym22', x0, y0 + L(48) + (i - 1) * L(27), C.white) end
    end
    dlg.Think = function(self)
        if not IsValid(self.ent) or LocalPlayer():GetPos():DistToSqr(self.ent:GetPos()) > 260 ^ 2 or not LocalPlayer():Alive() then closeDialog() end
    end

    for i, b in ipairs(buttons) do
        local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
        local w = b.secondary and math.Clamp(tw(b.label, 'nym20') + L(56), L(179), L(278)) or L(278)
        local btn = dlg:Add('DButton')
        btn:SetPos(DX(655 + col * 290), DY(785 + 121 + extraText + row * 66, shift))
        btn:SetSize(w, L(54))
        btn:SetText('')
        btn.Paint = function(self, bw, bh)
            local hov = self:IsHovered()
            if b.secondary then
                blur(L(9), 0, 0, bw, bh)
                rect(L(9), 0, 0, bw, bh, hov and Color(40, 40, 40, 190) or C.dlgDark)
            else
                rect(L(9), 0, 0, bw, bh, hov and Color(110, 180, 255) or C.dlgBlue)
            end
            outline(L(9), 0, 0, bw, bh, C.dlgLine, 1)
            text(b.label, 'nym20', L(28), bh / 2, C.white, 0, 1)
        end
        btn.DoClick = function()
            surface.PlaySound('ui/buttonclickrelease.wav')
            if b.id ~= 'close' then net.Start('ny.DialogPick') net.WriteEntity(ent) net.WriteString(b.id) net.SendToServer() end
            closeDialog()
        end
    end
end)

-- во время диалога нельзя ходить, прыгать, стрелять и крутить камеру
hook.Add('CreateMove', 'ny.DialogFreeze', function(cmd)
    if not IsValid(dlg) then return end
    cmd:ClearMovement()
    cmd:ClearButtons()
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    if dlg.lockAng then cmd:SetViewAngles(dlg.lockAng) end
end)
hook.Add('InputMouseApply', 'ny.DialogFreeze', function(cmd)
    if IsValid(dlg) then cmd:SetMouseX(0) cmd:SetMouseY(0) return true end
end)
hook.Add('PlayerBindPress', 'ny.DialogFreeze', function(_, bind)
    if IsValid(dlg) and not bind:find('messagemode') then return true end
end)

-- камера плавно поворачивается к собеседнику
local camAng
hook.Add('CalcView', 'ny.DialogCam', function(pl, origin, angles, fov)
    if not IsValid(dlg) or not IsValid(dlg.ent) then camAng = nil return end
    local want = (dlg.ent:GetPos() + Vector(0, 0, 62) - origin):Angle()
    camAng = camAng and LerpAngle(math.min(FrameTime() * 6, 1), camAng, want) or angles
    return {origin = origin, angles = camAng, fov = fov}
end)

-- ===================================================================================
-- МЕНЮ ИВЕНТА — макет newyearmenu
--   фон: картинка-заливка + «Rectangle 172» (#d9d9d9 10% + #000 42%, размытие 23.8 — размытие запечено в картинку)
-- ===================================================================================
local function background(w, h)
    surface.SetDrawColor(10, 16, 34) surface.DrawRect(0, 0, w, h)
    local m = NY.Mat('bg')
    if m then
        local sc = math.max(w / 1280, h / 720)
        surface.SetDrawColor(255, 255, 255)
        surface.SetMaterial(m)
        surface.DrawTexturedRect((w - 1280 * sc) / 2, (h - 720 * sc) / 2, 1280 * sc, 720 * sc)
    end
    -- белёсую дымку (#d9d9d9 10%) убрали по просьбе — оставили только затемнение
    surface.SetDrawColor(0, 0, 0, 115) surface.DrawRect(0, 0, w, h)
end

-- «Group 65»: плашка баланса 205x74 R10 #d9d9d9 10% + размытие; логотип 50, разделитель, «Баланс» Medium 16 #8a8a8a, сумма SemiBold 20 + шишка 19
local function balance(bx)
    local x, y = X(bx), Y(33)
    blur(L(10), x, y, L(205), L(74))
    rect(L(10), x, y, L(205), L(74), C.panel)
    image('logo', 0, X(bx + 19), Y(45), L(50), L(50))
    surface.SetDrawColor(C.sep)
    surface.DrawRect(X(bx + 81), Y(59), 1, L(25))
    text('Баланс', 'nym16', X(bx + 100), Y(50), C.grey)
    local c = money(NY.My.cones or 0)
    text(c, 'nys20', X(bx + 100), Y(68), C.white)
    image('cone', 0, X(bx + 100) + tw(c, 'nys20') + L(4), Y(70), L(19), L(19))
end

-- «Group 58»: «Выход» SemiBold 20 + клавиша Esc (белый 54x48 R5, чёрный текст)
local escAnim = {hover = 0, press = 0}
local function exitKey(label)
    local mx, my = gui.MousePos()
    local hov = mx >= X(1740) and my <= Y(100) and mx <= X(1890) and my >= Y(40)
    escAnim.hover = Lerp(math.min(FrameTime() * 12, 1), escAnim.hover, hov and 1 or 0)
    escAnim.press = math.max(0, escAnim.press - FrameTime() * 5)
    local lift = L(3) * escAnim.hover - L(3) * escAnim.press        -- клавиша приподнимается при наведении и «нажимается» по клику
    local grow = L(4) * escAnim.hover
    local lbl = label or 'Выход'
    text(lbl, 'nys20', X(1820) - tw(lbl, 'nys20') - L(6) * escAnim.hover, Y(58), Color(255, 255, 255, 200 + 55 * escAnim.hover))
    local x, y, w, h = X(1831) - grow / 2, Y(46) - lift - grow / 2, L(54) + grow, L(48) + grow
    rect(L(5), x, y + L(4), w, h, Color(0, 0, 0, 60 + 40 * escAnim.hover))          -- тень клавиши
    rect(L(5), x, y, w, h, Color(255, 255, 255))
    text('Esc', 'nys20', x + w / 2, y + h / 2, Color(0, 0, 0), 1, 1)
end

-- заголовок раздела: SemiBold 32 + линия #fff 20% до правого края блока
local function sectionTitle(t, x, y, right)
    text(t, 'nys32', X(x), Y(y), C.white)
    local lx = X(x) + tw(t, 'nys32') + L(20)
    surface.SetDrawColor(C.line)
    surface.DrawRect(lx, Y(y + 21), X(right) - lx, 1)
end

local function priceLabel(it)
    local d = NY.My
    local owned = (d.owned or {})[it.id]
    if it.kind == 'model' and owned then return d.model == it.id and 'Снять' or 'Надеть' end
    if owned and it.kind ~= 'money' and not (it.kind == 'vip' and it.days) then return 'Получено' end
end

-- картинка товара: в макете «image» 198x253 у правого края карточки (65,10)
local function itemPreview(cardPanel, it)
    local mdl = it.model
    if it.kind == 'car' then
        local v = list.Get('Vehicles')[it.class]
        mdl = v and v.Model
    end
    if not mdl then return end
    local mp = cardPanel:Add('DModelPanel')
    mp:SetPos(L(65), L(10))
    mp:SetSize(L(198), L(253))
    mp:SetMouseInputEnabled(false)
    mp:SetModel(mdl)
    mp:SetZPos(-1)
    local ent = mp.Entity
    if not IsValid(ent) then return end
    local mn, mx = ent:GetRenderBounds()
    local size = math.max(mn:Distance(mx), 1)
    local center = (mn + mx) / 2
    if it.kind == 'model' then
        mp:SetFOV(24)
        mp:SetLookAt(center + Vector(0, 0, size * 0.05))
        mp:SetCamPos(center + Vector(size * 1.9, size * 0.5, size * 0.15))
        local seq = ent:LookupSequence('idle_all_01')
        if seq and seq > 0 then ent:ResetSequence(seq) end
        mp.LayoutEntity = function(self, e) self:RunAnimation() e:SetAngles(Angle(0, 20, 0)) end
    else
        mp:SetFOV(it.kind == 'car' and 38 or 42)
        mp:SetLookAt(center)
        mp:SetCamPos(center + Vector(size * 0.85, size * 0.85, size * 0.4))
        local yaw = it.kind == 'car' and 35 or 0
        mp.LayoutEntity = function(_, e)
            if it.kind == 'car' then e:SetAngles(Angle(0, yaw, 0)) else e:SetAngles(Angle(0, (RealTime() * 30) % 360, 0)) end
        end
    end
end

-- ===== Frame 124: магазин =====
local function buildShop(root)
    root.PaintOver = nil
    root.Paint = function()
        balance(36)
        exitKey('Выход')
        -- «О ивенте» [36,143], карточка [36,196 520x849]
        sectionTitle('О ивенте', 36, 143, 556)
        card(X(36), Y(196), L(520), L(849))
        text('Мероприятие', 'nym20', X(67), Y(232), C.half)
        text('Новогодний ивент', 'nys40', X(67), Y(253), C.white)
        image('banner', L(15), X(67), Y(328), L(455), L(328))
        -- «Group 40» [67,674 455x59] #fff 20% R10: шишка 30 [81,688], «-» [122,691], текст [139,691] Medium 20
        rect(L(10), X(67), Y(674), L(455), L(59), C.pill)
        image('cone', 0, X(81), Y(688), L(30), L(30))
        text('-', 'nym20', X(122), Y(691), C.white)
        text('шишки, валюта этого ивента', 'nym20', X(139), Y(691), C.white)
        -- «Описание:» [67,756] SemiBold 24, текст [67,792] Medium 18, 50%, ширина 455
        text('Описание:', 'nys24', X(67), Y(756), C.white)
        for i, l in ipairs(root.desc) do if i <= 6 then text(l, 'nym18', X(67), Y(792) + (i - 1) * L(22), C.half) end end
        -- «Товары» [689,143], линия до 1888
        sectionTitle('Товары', 689, 143, 1888)
    end
    root.desc = wrap('Новый год пришёл в Мухосранск! Гринчи хотят испортить праздник: помогите Деду Морозу и Снегурочке, выполняйте квесты, собирайте шишки и меняйте их на награды — модели, оружие, машины, VIP и деньги.', 'nym18', L(455))

    -- кнопка «Открыть ветку квестов» [67,963 455x59] #42b7f1 R10, текст Medium 20 по центру
    local qb = root:Add('DButton')
    qb:SetPos(X(67), Y(963))
    qb:SetSize(L(455), L(59))
    qb:SetText('')
    qb.Paint = function(self, w, h)
        rect(L(10), 0, 0, w, h, self:IsHovered() and Color(98, 197, 246) or C.blue)
        text('Открыть ветку квестов', 'nym20', w / 2, h / 2, C.white, 1, 1)
    end
    qb.DoClick = function() surface.PlaySound('ui/buttonclickrelease.wav') root:AlphaTo(0, 0.12, 0, function() if IsValid(NY.Frame) then NY.Frame:Open('quests') end end) end

    -- сетка товаров [689,196], 4 колонки по 263, шаг 293; скроллбар [1881,196 7x849] #fff 20% / #45ade1, R12
    local sc = root:Add('DScrollPanel')
    sc:SetPos(X(689), Y(196))
    sc:SetSize(L(1199), L(849))
    local bar = sc:GetVBar()
    bar:SetWide(L(7))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) rect(L(4), 0, 0, w, h, C.line) end
    bar.btnGrip.Paint = function(_, w, h) rect(L(4), 0, 0, w, h, C.bar) end
    local grid = sc:Add('DIconLayout')
    grid:Dock(TOP)
    grid:DockMargin(0, 0, L(1199) - L(7) - L(1142) - 1, 0) -- 4 колонки по 263 + 3 промежутка по 30 = 1142
    grid:SetSpaceX(L(30))
    grid:SetSpaceY(L(30))
    for _, it in ipairs(NY.Shop) do
        local cp = grid:Add('DPanel')
        cp:SetSize(L(263), L(263))
        local rcol = NY.Rarity[it.rarity] or C.blue
        local title = wrap(it.name, 'nys24', L(170))
        cp.Paint = function(self, w, h)
            card(0, 0, w, h)
            if it.kind == 'vip' or it.kind == 'money' or it.kind == 'govorilka' then
                local big = it.kind == 'vip' and 'VIP' or (it.kind == 'money' and '₽' or '♫')
                text(big, 'nys40', L(196), L(132), Color(255, 255, 255, 210), 1, 1)
                if it.kind == 'vip' then text(it.days and (it.days .. ' дней') or 'навсегда', 'nym18', L(196), L(162), C.half, 1, 1) end
            end
        end
        cp.PaintOver = function(self, w, h)
            -- название [19,22] SemiBold 24, подпись редкости [19,51] Medium 16 (в макете #42b7f1)
            for i, l in ipairs(title) do text(l, 'nys24', L(19), L(22) + (i - 1) * L(29), C.white) end
            text(it.rarity, 'nym16', L(19), L(51) + (#title - 1) * L(29), rcol)
        end
        itemPreview(cp, it)
        -- кнопка цены [15,205 234x47] #d9d9d9 20% + обводка #fff 20% + размытие, R10; «1 000» SemiBold 20 + шишка 21
        local b = cp:Add('DButton')
        b:SetPos(L(15), L(205))
        b:SetSize(L(234), L(47))
        b:SetText('')
        b.Paint = function(self, w, h)
            blur(L(10), 0, 0, w, h)
            rect(L(10), 0, 0, w, h, self:IsHovered() and Color(217, 217, 217, 90) or C.price)
            outline(L(10), 0, 0, w, h, C.line, 1)
            local lbl = priceLabel(it)
            if lbl then return text(lbl, 'nys20', w / 2, h / 2, C.white, 1, 1) end
            local pt = money(it.price)
            local pw = tw(pt, 'nys20')
            local x = w / 2 - (pw + L(25)) / 2
            text(pt, 'nys20', x, h / 2, (NY.My.cones or 0) >= it.price and C.white or Color(255, 140, 140), 0, 1)
            image('cone', 0, x + pw + L(4), h / 2 - L(11), L(21), L(21))
        end
        b.DoClick = function()
            local lbl = priceLabel(it)
            if lbl == 'Надеть' then net.Start('ny.Equip') net.WriteString(it.id) net.SendToServer() return end
            if lbl == 'Снять' then net.Start('ny.Equip') net.WriteString('') net.SendToServer() return end
            if lbl then return end
            Derma_Query('Обменять ' .. money(it.price) .. ' шишек на «' .. it.name .. '»?', 'Новогодний магазин', 'Да', function()
                net.Start('ny.Buy') net.WriteString(it.id) net.SendToServer()
            end, 'Нет')
        end
    end
    grid:InvalidateLayout(true)
end

-- ===== Frame 123: ветка квестов =====
-- карточки 590x849, y=160, x = 30 + 633*n; горизонтальный скроллбар [30,1048 1855x12] #fff 20% / #45ade1
local function buildQuests(root)
    root.Paint = function()
        balance(30)
        exitKey('Назад')
    end
    local cur = NY.My.quest or 1
    local wrapW = L(517)
    local holder = root:Add('Panel')
    holder:SetPos(X(30) - L(20), Y(160) - L(20))
    holder:SetSize(math.min(ScrW() - X(30) + L(20), L(1855) + L(40)), L(849) + L(40))
    local canvas = holder:Add('Panel')
    local total = #NY.Quests * L(633) - L(43)
    canvas:SetSize(total + L(40), holder:GetTall())
    -- свечение текущей карточки (DROP_SHADOW) рисуем под карточками, чтобы оно не обрезалось
    canvas.Paint = function()
        if NY.Quests[cur] then glow(L(20) + (cur - 1) * L(633), L(20), L(590), L(849)) end
    end
    local scroll = 0
    local maxScroll = math.max(0, total + L(40) - holder:GetWide())
    local target = 0
    local function setScroll(v, instant)
        target = math.Clamp(v, 0, maxScroll)
        if instant then scroll = target canvas:SetPos(-scroll, 0) end
    end
    holder.Think = function()
        if math.abs(scroll - target) > 0.5 then
            scroll = Lerp(math.min(FrameTime() * 10, 1), scroll, target)
            canvas:SetPos(-math.Round(scroll), 0)
        end
    end
    for n, q in ipairs(NY.Quests) do
        local state = n < cur and 'done' or (n == cur and 'cur' or 'lock')
        local cp = canvas:Add('Panel')
        cp:SetPos(L(20) + (n - 1) * L(633), L(20))
        cp:SetSize(L(590), L(849))
        local desc = wrap(q.desc, 'nym18', wrapW)
        cp.Paint = function(self, w, h)
            -- свечение текущей карточки рисуем со смещением внутрь панели
            card(0, 0, w, h, state == 'cur', true)
            text('Квест #' .. n, 'nym20', L(35), L(34), C.half)
            text(q.title, 'nys40', L(35), L(53), C.white)
            image('banner', L(15), L(35), L(121), L(517), L(238), state == 'lock' and Color(130, 130, 130) or C.white)
            text('Описание:', 'nys24', L(35), L(380), C.white)
            for i, l in ipairs(desc) do if i <= 5 then text(l, 'nym18', L(35), L(416) + (i - 1) * L(22), C.half) end end
            text('Задачи:', 'nys24', L(35), L(546), C.white)
            for i, t in ipairs(q.tasks) do
                local have = state == 'done' and t.count or ((state == 'cur' and NY.Accepted(NY.My)) and ((NY.My.progress or {})[i] or 0) or 0)
                text(t.text .. ' (' .. have .. '/' .. t.count .. ')', 'nym18', L(35), L(582) + (i - 1) * L(29), have >= t.count and Color(150, 230, 160, 200) or C.half)
            end
            text('Награды:', 'nys24', L(35), L(655), C.white)
            local r = q.reward or {}
            local ct = money(r.cones or 0) .. ' '
            text(ct, 'nym18', L(35), L(691), C.half)
            image('cone', 0, L(35) + tw(ct, 'nym18'), L(691), L(19), L(19), C.half)
            if (r.money or 0) > 0 then text(money(r.money) .. ' ₽', 'nym18', L(35), L(720), C.half) end
            if r.note then text(r.note, 'nym16', L(35), L(746), Color(255, 255, 255, 100)) end
            -- кнопка статуса [35,767 517x59] R10: текущий #42b7f1, остальные #fff 20%; текст Medium 20 по центру
            if state ~= 'cur' then
                rect(L(10), L(35), L(767), L(517), L(59), C.pill)
                text(state == 'done' and 'Выполнен' or 'Заблокирован', 'nym20', L(35) + L(517) / 2, L(767) + L(59) / 2, C.white, 1, 1)
            end
        end
        if state == 'cur' then
            local ab = cp:Add('DButton')
            ab:SetPos(L(35), L(767))
            ab:SetSize(L(517), L(59))
            ab:SetText('')
            ab.Paint = function(self, w, h)
                local taken = NY.Accepted(NY.My)
                rect(L(10), 0, 0, w, h, (not taken and self:IsHovered()) and Color(98, 197, 246) or C.blue)
                text(taken and 'Текущий' or 'Взять задание', 'nym20', w / 2, h / 2, C.white, 1, 1)
            end
            ab.DoClick = function()
                if NY.Accepted(NY.My) then return end
                surface.PlaySound('ui/buttonclickrelease.wav')
                net.Start('ny.Accept') net.SendToServer()
            end
        end
    end
    -- скроллбар
    local sb = root:Add('Panel')
    sb:SetPos(X(30), Y(1048))
    sb:SetSize(math.min(L(1855), ScrW() - X(30) - L(10)), L(12))
    sb.Paint = function(_, w, h)
        rect(L(6), 0, 0, w, h, C.line)
        local frac = maxScroll > 0 and holder:GetWide() / (total + L(40)) or 1
        local tw_ = math.max(L(60), w * frac)
        rect(L(6), (w - tw_) * (maxScroll > 0 and scroll / maxScroll or 0), 0, tw_, h, C.bar)
    end
    sb.OnMousePressed = function(self)
        local mx = self:CursorPos()
        setScroll(mx / self:GetWide() * maxScroll)
        self.drag = true
    end
    sb.OnMouseReleased = function(self) self.drag = false end
    sb.Think = function(self)
        if self.drag then
            if not input.IsMouseDown(MOUSE_LEFT) then self.drag = false return end
            local mx = self:CursorPos()
            setScroll(mx / self:GetWide() * maxScroll)
        end
    end
    root.OnMouseWheeled = function(_, d) setScroll(target - d * L(633)) return true end
    holder.OnMouseWheeled = root.OnMouseWheeled
    setScroll(math.max(0, (cur - 2) * L(633)), true)
end

function NY.OpenMenu(page)
    if IsValid(NY.Frame) then NY.Frame:Remove() end
    layout()
    local f = vgui.Create('EditablePanel')
    NY.Frame = f
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f:SetAlpha(0)
    f:AlphaTo(255, 0.2)
    f.Paint = function(_, w, h) background(w, h) end
    function f:Close()
        if self.closing then return end
        self.closing = true
        self:SetMouseInputEnabled(false)
        self:AlphaTo(0, 0.25, 0, function() if IsValid(self) then self:Remove() end end)
    end
    function f:Back()
        escAnim.press = 1
        surface.PlaySound('ui/buttonclickrelease.wav')
        if self.page == 'quests' then
            if IsValid(self.content) then self.content:AlphaTo(0, 0.12, 0, function() if IsValid(self) then self:Open('shop') end end) end
        else
            self:Close()
        end
    end
    function f:Open(p)
        if IsValid(self.content) then self.content:Remove() end
        self.page = p
        local c = self:Add('Panel')
        self.content = c
        c:SetSize(ScrW(), ScrH())
        c.OnMousePressed = function(pnl)
            local x, y = pnl:CursorPos()
            if x >= X(1740) and y <= Y(100) then self:Back() end
        end
        if p == 'quests' then buildQuests(c) else buildShop(c) end
        c:SetAlpha(0)
        c:AlphaTo(255, 0.18)
    end
    function f:Refresh() self:Open(self.page or 'shop') end
    f:Open(page or 'shop')
end
net.Receive('ny.Menu', function() NY.OpenMenu('shop') end)
hook.Add('OnPauseMenuShow', 'ny.Menu', function()
    if IsValid(NY.Frame) and not NY.Frame.closing then NY.Frame:Back() return false end
    if IsValid(dlg) then closeDialog() return false end
end)

-- ===== HUD: удержание E (как «Group 37024» в макете), трекер квеста, метки доставки =====
hook.Add('HUDPaint', 'ny.HUD', function()
    local lp = LocalPlayer()
    if not IsValid(lp) or IsValid(NY.Frame) or IsValid(dlg) then return end
    layout()
    local hold = lp:GetNWFloat('ny_hold_end', 0) - CurTime()
    if hold > 0 then
        local len = math.max(lp:GetNWFloat('ny_hold_len', 1), 0.1)
        local w, h = L(521), L(97)
        local x, y = ScrW() / 2 - w / 2, ScrH() - L(589)
        blur(L(5), x, y, w, h)
        rect(L(5), x, y, w, h, Color(0, 0, 0, 128))
        text(lp:GetNWString('ny_hold_text', '') .. ' · ' .. math.ceil(hold) .. ' сек.', 'nys20', x + L(36), y + L(26), C.white)
        rect(0, x + L(36), y + L(66), L(450), L(5), Color(28, 28, 28))
        rect(0, x + L(36), y + L(66), L(450) * (1 - hold / len), L(5), Color(255, 76, 119))
    end
    local d = NY.My
    local q = d.quest and NY.Accepted(d) and NY.Quests[d.quest]
    if q and NY.QuestHidden then
        -- свёрнутый трекер: маленькая плашка
        local label = 'Квест #' .. d.quest .. ' скрыт'
        local w, h = tw(label, 'nym16') + L(70), L(36)
        local x, y = ScrW() - L(12) - w, ScrH() * 0.5
        blur(L(9), x, y, w, h)
        rect(L(9), x, y, w, h, Color(217, 217, 217, 13))
        outline(L(9), x, y, w, h, C.line, 1)
        text(label, 'nym16', x + L(14), y + h / 2, C.half, 0, 1)
        rect(L(5), x + w - L(42), y + L(6), L(30), h - L(12), C.pill)
        text('H', 'nys16', x + w - L(27), y + h / 2, C.white, 1, 1)
        q = nil
    end
    if q then
        local rows = {}
        for i, t in ipairs(q.tasks) do rows[#rows + 1] = {t.text .. ': ' .. ((d.progress or {})[i] or 0) .. '/' .. t.count, ((d.progress or {})[i] or 0) >= t.count} end
        if d.carry then rows[#rows + 1] = {'Подарок в руках — несите в точку доставки', false} end
        local w = L(340)
        local h = L(70) + #rows * L(24)
        local x, y = ScrW() - L(12) - w, ScrH() * 0.5
        blur(L(10), x, y, w, h)
        rect(L(10), x, y, w, h, Color(217, 217, 217, 13))
        gradient(L(10), x, y, w, h, C.blueTop)
        outline(L(10), x, y, w, h, C.line, 1)
        text('Квест #' .. d.quest, 'nym16', x + L(16), y + L(12), C.half)
        text('H — скрыть', 'nym13', x + w - L(14), y + L(14), C.half, 2, 0)
        text(q.title, 'nys20', x + L(16), y + L(32), C.white)
        for i, r in ipairs(rows) do text(r[1], 'nym16', x + L(16), y + L(62) + (i - 1) * L(24), r[2] and Color(150, 230, 160) or C.white) end
    end
    if d.carry then
        for _, e in ipairs(ents.FindByClass('ny_delivery')) do
            if not (d.got or {})[NY.Key(e)] then
                local sp = (e:GetPos() + Vector(0, 0, 60)):ToScreen()
                if sp.visible then
                    local m = math.floor(lp:GetPos():Distance(e:GetPos()) * 0.01905)
                    local label = 'Доставка · ' .. m .. ' м'
                    local w = tw(label, 'nym16') + L(28)
                    blur(L(9), sp.x - w / 2, sp.y - L(18), w, L(36))
                    rect(L(9), sp.x - w / 2, sp.y - L(18), w, L(36), C.dlgBlue)
                    outline(L(9), sp.x - w / 2, sp.y - L(18), w, L(36), C.dlgLine, 1)
                    text(label, 'nym16', sp.x, sp.y, C.white, 1, 1)
                end
            end
        end
    end
end)

-- ===== уведомления по центру экрана (в стиле карточек макета) =====
-- kind: 1 — шаг задачи, 2 — задача выполнена, 3 — квест выполнен, 4 — задание взято
local toasts = {}
net.Receive('ny.Toast', function()
    local kind, title, sub, cones = net.ReadUInt(3), net.ReadString(), net.ReadString(), net.ReadUInt(16)
    table.insert(toasts, {kind = kind, title = title, sub = sub, cones = cones, born = RealTime(), life = kind >= 3 and 5 or 3})
    while #toasts > 3 do table.remove(toasts, 1) end
    surface.PlaySound(kind == 3 and 'garrysmod/save_load4.wav' or (kind == 1 and 'buttons/button17.wav' or 'garrysmod/content_downloaded.wav'))
end)

local HEAD = {[1] = 'Прогресс задания', [2] = 'Задача выполнена', [3] = 'Квест выполнен', [4] = 'Новое задание'}
hook.Add('HUDPaint', 'ny.Toasts', function()
    if #toasts == 0 then return end
    layout()
    local y = ScrH() * 0.16
    for i = #toasts, 1, -1 do
        local t = toasts[i]
        local age = RealTime() - t.born
        if age > t.life then table.remove(toasts, i) else
            local a = math.Clamp(math.min(age / 0.25, (t.life - age) / 0.4), 0, 1)
            local slide = (1 - math.min(age / 0.25, 1)) * L(30)
            local big = t.kind >= 2
            local tf, sf = big and 'nys32' or 'nys24', 'nym20'
            local w = math.max(tw(t.title, tf), tw(t.sub, sf) + (t.cones > 0 and L(110) or 0), tw(HEAD[t.kind] or '', 'nym16')) + L(70)
            local h = big and L(122) or L(100)
            local x = ScrW() / 2 - w / 2
            local yy = y - slide
            local accent = t.kind == 3 and Color(255, 190, 70) or C.blue
            surface.SetAlphaMultiplier(a)
            blur(L(15), x, yy, w, h)
            rect(L(15), x, yy, w, h, Color(10, 16, 34, 170))
            gradient(L(15), x, yy, w, h, Color(accent.r, accent.g, accent.b, 60))
            outline(L(15), x, yy, w, h, t.kind == 3 and accent or C.line, t.kind == 3 and L(2) or 1)
            text(HEAD[t.kind] or '', 'nym16', ScrW() / 2, yy + L(16), Color(accent.r, accent.g, accent.b), 1, 0)
            text(t.title, tf, ScrW() / 2, yy + L(36), C.white, 1, 0)
            local sy = yy + L(big and 80 or 70)
            if t.cones > 0 then
                local ct = '+' .. money(t.cones)
                local cw = tw(ct, 'nys20') + L(26)
                local sw = t.sub ~= '' and (tw(t.sub, sf) + L(16)) or 0
                local sx = ScrW() / 2 - (cw + sw) / 2
                text(ct, 'nys20', sx, sy, C.white, 0, 0)
                image('cone', 0, sx + tw(ct, 'nys20') + L(4), sy + L(2), L(20), L(20))
                if sw > 0 then text(t.sub, sf, sx + cw + L(16), sy, C.half, 0, 0) end
            elseif t.sub ~= '' then
                text(t.sub, sf, ScrW() / 2, sy, C.half, 1, 0)
            end
            -- полоска времени показа
            rect(L(2), x + L(20), yy + h - L(10), (w - L(40)) * (1 - age / t.life), L(3), Color(accent.r, accent.g, accent.b, 200))
            surface.SetAlphaMultiplier(1)
            y = y + h + L(12)
        end
    end
end)

-- ===================================================================================
-- ЕЖЕДНЕВНЫЙ ПОДАРОК (сущность ny_daily_gift): окно в стиле ивента + прокрутка призов
-- ===================================================================================
local RAR = {
    {name = 'Обычное',     col = Color(150, 170, 190)},
    {name = 'Необычное',   col = Color(90, 205, 120)},
    {name = 'Редкое',      col = Color(66, 183, 241)},
    {name = 'Эпическое',   col = Color(176, 98, 255)},
    {name = 'Легендарное', col = Color(255, 190, 60)},
}
local GIFT_LEGEND = {
    {t = 'Деньги 50 000 – 300 000 ₽', r = 1, p = 36},
    {t = 'Донат-рубли 10 – 50', r = 2, p = 30},
    {t = 'Аксессуар', r = 3, p = 13},
    {t = 'Модель', r = 4, p = 8},
    {t = 'Донат-оружие', r = 4, p = 8},
    {t = 'Автомобиль', r = 5, p = 5},
}
local CARD_W, CARD_H, CARD_GAP = 220, 280, 16

local function clock(s)
    s = math.max(0, math.floor(s))
    return string.format('%02d:%02d:%02d', math.floor(s / 3600), math.floor(s / 60) % 60, s % 60)
end

local function ellipsis(t, font, maxw)
    if tw(t, font) <= maxw then return t end
    while #t > 1 and tw(t .. '…', font) > maxw do t = utf8.sub and utf8.sub(t, 1, -2) or t:sub(1, -2) end
    return t .. '…'
end

-- карточка приза в ленте
local function giftCard(parent, c)
    local p = parent:Add('Panel')
    p:SetSize(L(CARD_W), L(CARD_H))
    p:SetMouseInputEnabled(false)
    local rc = (RAR[c.rarity] or RAR[1]).col
    p.Paint = function(self, w, h)
        local x = self:LocalToScreen(0, 0)
        local d = math.abs(x + w / 2 - ScrW() / 2) / (ScrW() / 2)
        surface.SetAlphaMultiplier(math.Clamp(1.35 - d * 1.1, 0, 1))
        rect(L(15), 0, 0, w, h, Color(10, 16, 34, 200))
        gradient(L(15), 0, 0, w, h, Color(rc.r, rc.g, rc.b, self.win and 90 or 45))
        outline(L(15), 0, 0, w, h, self.win and rc or C.line, self.win and L(2) or 1)
        text(c.sub, 'nym16', L(16), L(14), C.half)
        if c.model == '' then
            local big = c.kind == 'coins' and tostring(c.title):match('^(%d+)') or tostring(c.title):gsub(' ₽', '')
            text(big, 'nys40', w / 2, h * 0.42, C.white, 1, 1)
            text(c.kind == 'coins' and 'донат-рублей' or 'рублей', 'nym18', w / 2, h * 0.42 + L(32), C.half, 1, 1)
        end
        text(ellipsis(c.title, 'nys18', w - L(28)), 'nys18', w / 2, h - L(44), C.white, 1, 0)
        rect(L(3), L(16), h - L(14), w - L(32), L(5), rc)
        surface.SetAlphaMultiplier(1)
    end
    if c.model ~= '' then
        local ic = p:Add('SpawnIcon')
        ic:SetSize(L(150), L(150))
        ic:SetPos((L(CARD_W) - L(150)) / 2, L(42))
        ic:SetModel(c.model)
        ic:SetMouseInputEnabled(false)
        ic.PaintOver = function() end
        ic.Think = function(s)
            local x = p:LocalToScreen(0, 0)
            local d = math.abs(x + p:GetWide() / 2 - ScrW() / 2) / (ScrW() / 2)
            s:SetAlpha(255 * math.Clamp(1.35 - d * 1.1, 0, 1))
        end
    end
    return p
end

local giftUI
local function closeGift()
    if IsValid(giftUI) and not giftUI.closing then
        giftUI.closing = true
        giftUI:SetMouseInputEnabled(false)
        giftUI:AlphaTo(0, 0.2, 0, function() if IsValid(giftUI) then giftUI:Remove() end end)
    end
end

local function openGift(ent, can, left)
    if IsValid(giftUI) then giftUI:Remove() end
    layout()
    local f = vgui.Create('EditablePanel')
    giftUI = f
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetKeyboardInputEnabled(false)
    f:SetAlpha(0)
    f:AlphaTo(255, 0.2)
    f.ent, f.can, f.left, f.recv = ent, can, left, CurTime()
    f.state = 'idle'          -- idle → spin → result

    f.Paint = function(self, w, h)
        background(w, h)
        exitKey('Выход')
        text('Новогодний подарок', 'nys40', w / 2, Y(120), C.white, 1, 0)
        text('Каждый день — новый подарок. Нажми «Получить» и испытай удачу!', 'nym20', w / 2, Y(178), C.half, 1, 0)
        -- шансы
        surface.SetFont('nym16')
        local pw, gap, total = {}, L(12), 0
        for i, g in ipairs(GIFT_LEGEND) do pw[i] = L(34) + tw(g.t, 'nym16') + L(14) + tw(g.p .. '%', 'nys18') + L(14) total = total + pw[i] + (i > 1 and gap or 0) end
        local lx, ly = w / 2 - total / 2, Y(990)
        text('Шансы выпадения', 'nys20', w / 2, ly - L(44), C.white, 1, 0)
        for i, g in ipairs(GIFT_LEGEND) do
            local rc = RAR[g.r].col
            blur(L(10), lx, ly, pw[i], L(40))
            rect(L(10), lx, ly, pw[i], L(40), C.panel)
            outline(L(10), lx, ly, pw[i], L(40), C.line, 1)
            rect(L(4), lx + L(14), ly + L(14), L(12), L(12), rc)
            text(g.t, 'nym16', lx + L(34), ly + L(20), C.white, 0, 1)
            text(g.p .. '%', 'nys18', lx + pw[i] - L(12), ly + L(20), rc, 2, 1)
            lx = lx + pw[i] + gap
        end
    end
    f.Think = function(self)
        if not IsValid(self.ent) or LocalPlayer():GetPos():DistToSqr(self.ent:GetPos()) > 320 ^ 2 or not LocalPlayer():Alive() then
            if self.state ~= 'spin' then closeGift() end
        end
    end
    f.OnMousePressed = function(pnl)
        local x, y = pnl:CursorPos()
        if x >= X(1740) and y <= Y(100) and pnl.state ~= 'spin' then escAnim.press = 1 surface.PlaySound('ui/buttonclickrelease.wav') closeGift() end
    end

    -- область ленты / превью подарка
    local stripX, stripY, stripW, stripH = X(60), Y(300), L(1800), L(CARD_H + 40)
    local area = f:Add('Panel')
    area:SetPos(stripX, stripY)
    area:SetSize(stripW, stripH)
    f.area = area

    local preview = area:Add('DModelPanel')
    preview:SetSize(L(420), stripH)
    preview:SetPos(stripW / 2 - L(210), 0)
    preview:SetModel('models/pg_props/pg_winter/pg_gift2.mdl')
    preview:SetMouseInputEnabled(false)
    if IsValid(preview.Entity) then
        local mn, mx = preview.Entity:GetRenderBounds()
        local size, center = math.max(mn:Distance(mx), 1), (mn + mx) / 2
        preview:SetFOV(32)
        preview:SetLookAt(center)
        preview:SetCamPos(center + Vector(size * 1.3, size * 1.3, size * 0.9))
        preview.LayoutEntity = function(_, e)
            e:SetAngles(Angle(0, (RealTime() * 40) % 360, 0))
            e:SetPos(Vector(0, 0, math.sin(RealTime() * 2) * 1.5))
        end
    end
    f.preview = preview

    -- кнопка
    local btn = f:Add('DButton')
    btn:SetSize(L(360), L(64))
    btn:SetPos(ScrW() / 2 - L(180), Y(690))
    btn:SetText('')
    btn.Paint = function(self, w, h)
        local st = f.state
        local leftNow = f.left - (CurTime() - f.recv)
        local active = (st == 'idle' and f.can) or st == 'result'
        local hov = active and self:IsHovered()
        if active then
            rect(L(12), 0, 0, w, h, hov and Color(110, 200, 255) or C.blue)
        else
            blur(L(12), 0, 0, w, h)
            rect(L(12), 0, 0, w, h, C.dlgDark)
        end
        outline(L(12), 0, 0, w, h, C.dlgLine, 1)
        local label = st == 'spin' and 'Открываем…' or (st == 'result' and 'Забрать') or (f.can and 'Получить') or ('Следующий через ' .. clock(leftNow))
        text(label, 'nys22', w / 2, h / 2, C.white, 1, 1)
    end
    btn.DoClick = function()
        if f.state == 'result' then surface.PlaySound('ui/buttonclickrelease.wav') closeGift() return end
        if f.state ~= 'idle' or not f.can then return end
        surface.PlaySound('ui/buttonclick.wav')
        f.state = 'wait'
        net.Start('nygift.Claim') net.SendToServer()
        timer.Simple(5, function() if IsValid(f) and f.state == 'wait' then f.state = 'idle' end end)
    end
    f.btn = btn

    -- маркер центра ленты
    local mark = f:Add('Panel')
    mark:SetPos(0, 0)
    mark:SetSize(ScrW(), ScrH())
    mark:SetMouseInputEnabled(false)
    mark.Paint = function()
        if f.state ~= 'spin' and f.state ~= 'result' then return end
        local cx = ScrW() / 2
        rect(L(2), cx - L(2), stripY - L(14), L(4), stripH + L(28), C.blue)
        draw.NoTexture()
        surface.SetDrawColor(C.blue)
        surface.DrawPoly({{x = cx - L(12), y = stripY - L(26)}, {x = cx + L(12), y = stripY - L(26)}, {x = cx, y = stripY - L(10)}})
        surface.DrawPoly({{x = cx, y = stripY + stripH + L(10)}, {x = cx + L(12), y = stripY + stripH + L(26)}, {x = cx - L(12), y = stripY + stripH + L(26)}})
    end
    f.mark = mark
end

net.Receive('nygift.Open', function()
    local ent, can, left = net.ReadEntity(), net.ReadBool(), net.ReadUInt(17)
    if IsValid(giftUI) and not giftUI.closing and giftUI.state ~= 'spin' then
        giftUI.can, giftUI.left, giftUI.recv = can, left, CurTime()
        if giftUI.state == 'wait' then giftUI.state = 'idle' end
        return
    end
    openGift(ent, can, left)
end)

net.Receive('nygift.Result', function()
    local winIdx, n = net.ReadUInt(8), net.ReadUInt(8)
    local strip = {}
    for i = 1, n do strip[i] = {kind = net.ReadString(), title = net.ReadString(), sub = net.ReadString(), model = net.ReadString(), rarity = net.ReadUInt(3)} end
    local left = net.ReadUInt(17)
    local f = giftUI
    if not IsValid(f) then return end
    f.can, f.left, f.recv = false, left, CurTime()
    f.state = 'spin'
    if IsValid(f.preview) then f.preview:AlphaTo(0, 0.25, 0, function(_, p) if IsValid(p) then p:Remove() end end) end

    local area = f.area
    local step = L(CARD_W + CARD_GAP)
    local track = area:Add('Panel')
    track:SetSize(step * n, area:GetTall())
    track:SetMouseInputEnabled(false)
    local cards = {}
    for i, c in ipairs(strip) do
        local p = giftCard(track, c)
        p:SetPos((i - 1) * step, L(20))
        cards[i] = p
    end
    -- лента едет так, чтобы выигрышная карточка остановилась под маркером (со случайным сдвигом внутри карточки)
    local center = area:GetWide() / 2
    local jitter = (math.random() - 0.5) * L(CARD_W) * 0.7
    local startX = center - L(CARD_W) / 2 - step * 2
    local endX = center - ((winIdx - 1) * step + L(CARD_W) / 2) + jitter
    local t0, dur, lastIdx = RealTime(), 7.2, -1
    track:SetPos(startX, 0)
    track.Think = function(self)
        local t = math.Clamp((RealTime() - t0) / dur, 0, 1)
        local e = 1 - (1 - t) ^ 4
        local x = Lerp(e, startX, endX)
        self:SetPos(x, 0)
        local idx = math.floor((center - x) / step)
        if idx ~= lastIdx then lastIdx = idx if t < 1 then surface.PlaySound('ui/buttonrollover.wav') end end
        if t >= 1 and f.state == 'spin' then
            f.state = 'result'
            self.Think = nil
            local win = strip[winIdx]
            if IsValid(cards[winIdx]) then cards[winIdx].win = true end
            surface.PlaySound('garrysmod/content_downloaded.wav')
            -- окно с призом
            local rc = (RAR[win.rarity] or RAR[1]).col
            local res = f:Add('Panel')
            res:SetSize(L(640), L(150))
            res:SetPos(ScrW() / 2 - L(320), Y(650))
            res:SetMouseInputEnabled(false)
            res:SetAlpha(0)
            res:AlphaTo(255, 0.3)
            res.Paint = function(_, w, h)
                blur(L(15), 0, 0, w, h)
                rect(L(15), 0, 0, w, h, Color(10, 16, 34, 190))
                gradient(L(15), 0, 0, w, h, Color(rc.r, rc.g, rc.b, 70))
                outline(L(15), 0, 0, w, h, rc, L(2))
                text('Ты получил', 'nym18', w / 2, L(18), C.half, 1, 0)
                text(ellipsis(win.title, 'nys32', w - L(40)), 'nys32', w / 2, L(46), C.white, 1, 0)
                text(win.sub .. '  •  ' .. (RAR[win.rarity] or RAR[1]).name, 'nym18', w / 2, L(100), rc, 1, 0)
            end
            f.btn:SetPos(ScrW() / 2 - L(180), Y(822))
        end
    end
end)

hook.Add('OnPauseMenuShow', 'nygift.Close', function()
    if IsValid(giftUI) and not giftUI.closing then
        if giftUI.state ~= 'spin' then escAnim.press = 1 closeGift() end
        return false
    end
end)

-- ===== скрыть/показать трекер квеста клавишей H (запоминается) =====
NY.QuestHidden = cookie.GetNumber('ny_quest_hidden', 0) == 1
local hDown = false
hook.Add('Think', 'ny.QuestHideKey', function()
    local down = input.IsKeyDown(KEY_H)
    if down and not hDown and not LocalPlayer():IsTyping() and not vgui.GetKeyboardFocus() and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() and not (IsValid(NY.Frame) or IsValid(giftUI)) then
        local d = NY.My or {}
        if d.quest and NY.Accepted(d) then
            NY.QuestHidden = not NY.QuestHidden
            cookie.Set('ny_quest_hidden', NY.QuestHidden and 1 or 0)
            surface.PlaySound('ui/buttonclick.wav')
        end
    end
    hDown = down
end)
concommand.Add('ny_quest_toggle', function() NY.QuestHidden = not NY.QuestHidden cookie.Set('ny_quest_hidden', NY.QuestHidden and 1 or 0) end)