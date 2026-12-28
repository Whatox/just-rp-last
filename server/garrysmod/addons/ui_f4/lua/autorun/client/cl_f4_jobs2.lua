-- "addons\\ui_f4\\lua\\autorun\\client\\cl_f4_jobs2.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Меню выбора профессий на весь экран (F4 → Профессии).
-- ОТКАТ: поставить F4JobsNew = false — вернётся старая вкладка профессий внутри F4 (она осталась в cl_f4menu.lua).
F4JobsNew = false

local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 22, 46}) do
        surface.CreateFont('fj.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('fj.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'f4.jobs2.fonts', fonts)

local C = {panel = Color(16, 15, 16, 215), card = Color(34, 32, 33, 235), card2 = Color(50, 47, 48, 245), line = Color(255, 255, 255, 18),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), faint = Color(255, 255, 255, 70), red = Color(171, 43, 42), redH = Color(205, 58, 56),
    green = Color(60, 150, 90), greenH = Color(78, 178, 110), ok = Color(100, 210, 130), bad = Color(235, 95, 90), gold = Color(224, 172, 62), dark = Color(28, 26, 27, 240)}
local gradR, gradU = Material('vgui/gradient-r'), Material('vgui/gradient-u')
local bgMat = Material('cloud/f4/bg.png')

local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white) end
local function mix(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function hv(p, on) p.hvf = math.Approach(p.hvf or 0, on and 1 or 0, FrameTime() * 8) return p.hvf end
local function money(n) return rp.FormatMoney(math.floor(n)) end
local function tw(txt, font) surface.SetFont(font) return (surface.GetTextSize(txt)) end
local function fit(txt, font, w)
    if tw(txt, font) <= w then return txt end
    local t = {}
    for c in txt:gmatch('[%z\1-\127\194-\244][\128-\191]*') do t[#t + 1] = c end
    while #t > 1 do
        t[#t] = nil
        local s = table.concat(t) .. '…'
        if tw(s, font) <= w then return s end
    end
    return txt
end
local function left(sec)
    sec = math.max(0, math.ceil(sec))
    local h, m = math.floor(sec / 3600), math.floor(sec % 3600 / 60)
    if h > 0 then return h .. ' ч ' .. m .. ' мин' end
    if m > 0 then return m .. ' мин' end
    return sec .. ' сек'
end
-- тёмные цвета профессий подсвечиваем, иначе их не видно на чёрном
local function accent(job)
    local h, s, v = ColorToHSV(job.color or C.red)
    return HSVToColor(h, math.min(s, 0.75), math.max(v, 0.75))
end

local ORDER = {'Гражданские', 'Криминал', 'Полиция', 'Правительство', 'Военные', 'ФСИН', 'Поликлиника', 'Разное'}
local CAT_ICON = {['Гражданские'] = 'users', ['Криминал'] = 'skull', ['Полиция'] = 'police', ['Правительство'] = 'city', ['Военные'] = 'soldier',
    ['ФСИН'] = 'lock', ['Поликлиника'] = 'heart', ['Разное'] = 'star'}

local FEATURES = {
    {'hasLicense', 'docsigned', 'Лицензия на оружие'}, {'police', 'police', 'Служба в полиции'}, {'mayor', 'crown', 'Управляет городом'},
    {'medic', 'heart', 'Лечит игроков'}, {'cook', 'burger', 'Готовит еду'}, {'hitman', 'gun', 'Берёт заказы'},
    {'CanRaid', 'robbery', 'Может рейдить'}, {'CanMug', 'sack', 'Может грабить'}, {'CanHostage', 'handcuffs', 'Может брать заложников'},
    {'candisguise', 'user', 'Может маскироваться'}, {'vote', 'megaphone', 'Выбирают голосованием'}, {'CannotOwnDoors', 'doorclosed', 'Нельзя покупать двери'},
}

local function allowed(job)
    if not job.customCheck then return true end
    local ok, res = pcall(job.customCheck, LocalPlayer())
    return ok and res and true or false
end

local function limit(job)
    local max = job.max or 0
    if max == 0 then return 0 end
    if max < 1 then return math.max(1, math.floor(max * player.GetCount())) end
    return max
end
local function isFull(k, job)
    local max = job.max or 0
    if max == 0 then return false end
    if max >= 1 then return team.NumPlayers(k) >= max end
    return (team.NumPlayers(k) + 1) / player.GetCount() > max
end

-- состояние профессии для игрока; порядок проверок как на сервере (PLAYER:ChangeTeam)
local function state(k)
    local lp, job = LocalPlayer(), rp.teams[k]
    if lp:Team() == k then return 'mine' end
    local unlocked = lp.HasUnlockedJob and lp:HasUnlockedJob(k)
    if not unlocked then
        local t = job.unlockTime and job.unlockTime - lp:GetPlayTime() or 0
        if t > 0 then return 'time', t end
        if job.unlockCost then return 'cost', job.unlockCost end
    end
    if job.donateItem and not (lp.KylDonate_HasItem and lp:KylDonate_HasItem(job.donateItem)) then return 'donate', job.donateCost or 0 end
    if job.vip and not lp:IsVIP() then return 'vip' end
    if isFull(k, job) then return 'full' end
    return job.vote and 'vote' or 'take'
end

local fr
local st = {cat = nil, sel = nil, mdl = {}}

local function models(job) return istable(job.model) and job.model or {job.model} end

local function iconButton(parent, txt, w, h, click)
    local b = parent:Add('DButton')
    b:SetText('')
    b:SetSize(w, h)
    b.DoClick = function() surface.PlaySound('ui/buttonclick.wav') click() end
    b.Paint = function(s, pw, ph)
        box(S(8), 0, 0, pw, ph, mix(hv(s, s:IsHovered()), C.card, C.red))
        draw.SimpleText(txt, 'fj.B16', pw / 2, ph / 2, C.white, 1, 1)
    end
    return b
end

local function skinBar(sc)
    local bar = sc:GetVBar()
    bar:SetWide(S(5))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, Color(255, 255, 255, 45)) end
end

local function close(reopen)
    if not IsValid(fr) then return end
    local f = fr
    fr = nil
    f:SetMouseInputEnabled(false)
    f:SetKeyboardInputEnabled(false)
    f:AlphaTo(0, 0.15, 0, function() if IsValid(f) then f:Remove() end end)
    if reopen then RunConsoleCommand('gm_showspare2') end
end

function F4OpenJobs()
    if IsValid(fr) then fr:Remove() end
    local W, H = ScrW(), ScrH()
    local M = S(44)

    fr = vgui.Create('EditablePanel')
    local f = fr
    f:SetSize(W, H)
    f:MakePopup()
    f:SetAlpha(0)
    f:AlphaTo(255, 0.2)
    f.col = Color(171, 43, 42)
    f.OnKeyCodePressed = function(_, key)
        if key == KEY_ESCAPE then close() gui.HideGameUI() elseif key == KEY_F4 then close() end
    end
    f.Think = function()
        if fr == f and input.IsKeyDown(KEY_ESCAPE) then close() gui.HideGameUI() end
        if fr == f and not LocalPlayer():Alive() then close() end
    end
    f.Paint = function(_, w, h)
        surface.SetDrawColor(13, 12, 13)
        surface.DrawRect(0, 0, w, h)
        if not bgMat:IsError() then
            surface.SetDrawColor(255, 255, 255, 120)
            surface.SetMaterial(bgMat)
            surface.DrawTexturedRect(0, 0, w, h)
        end
        -- мягкий свет цвета профессии за моделью
        local target = st.sel and rp.teams[st.sel] and accent(rp.teams[st.sel]) or C.red
        f.col = mix(math.min(1, FrameTime() * 5), f.col, Color(target.r, target.g, target.b))
        surface.SetMaterial(gradR)
        surface.SetDrawColor(f.col.r, f.col.g, f.col.b, 46)
        surface.DrawTexturedRect(w * 0.35, 0, w * 0.65, h)
        surface.SetMaterial(gradU)
        surface.SetDrawColor(0, 0, 0, 200)
        surface.DrawTexturedRect(0, 0, w, S(220))
    end

    -- ===== модель (на заднем плане) =====
    local mdl = f:Add('DModelPanel')
    local mx, mw = math.floor(W * 0.5), math.floor(W * 0.36)
    mdl:SetPos(mx, S(140))
    mdl:SetSize(mw, H - S(150))
    mdl:SetCursor('sizeall')
    local FOV = 30
    mdl:SetFOV(FOV)
    local view = {yaw = 20, zoom = 1, pan = 0, top = 72}
    mdl.OnMousePressed = function(s, b)
        if b == MOUSE_LEFT then
            if RealTime() - (s.lastC or 0) < 0.3 then view.yaw, view.zoom, view.pan = 20, 1, 0 end
            s.lastC = RealTime()
        end
        s.drag = b
        s.px, s.py = gui.MousePos()
        s:MouseCapture(true)
    end
    mdl.OnMouseReleased = function(s) s.drag = nil s:MouseCapture(false) end
    mdl.OnMouseWheeled = function(_, d) view.zoom = math.Clamp(view.zoom - d * 0.08, 0.3, 1.3) return true end
    mdl.LayoutEntity = function(s, ent)
        if s.drag then
            local x, y = gui.MousePos()
            if s.drag == MOUSE_LEFT then
                view.yaw = view.yaw + (x - s.px) * 0.5
            else
                view.pan = math.Clamp(view.pan + (y - s.py) * 0.1 * view.zoom, -view.top * 0.45, view.top * 0.45)
            end
            s.px, s.py = x, y
        end
        ent:SetAngles(Angle(0, view.yaw, 0))
        s:RunAnimation()
        -- расстояние, при котором человек целиком помещается по высоте
        local need = view.top * 1.18 * s:GetWide() / s:GetTall()
        local dist = need / (2 * math.tan(math.rad(FOV / 2))) * view.zoom
        local z = view.top * 0.5 + view.pan + (1 - view.zoom) * view.top * 0.35
        s:SetCamPos(Vector(dist, 0, z + 4))
        s:SetLookAt(Vector(0, 0, z))
    end

    local function setModel(path)
        mdl.path = path
        mdl:SetModel(path)
        local e = mdl.Entity
        if not IsValid(e) then return end
        for _, n in ipairs({'idle_all_01', 'pose_standing_02', 'idle_subtle', 'idle01'}) do
            local q = e:LookupSequence(n)
            if q and q > 0 then e:SetSequence(q) break end
        end
        view.top = 72
        local bone = e:LookupBone('ValveBiped.Bip01_Head1')
        if bone then
            e:SetupBones()
            local m = e:GetBoneMatrix(bone)
            if m then view.top = math.Clamp(m:GetTranslation().z - e:GetPos().z + 10, 62, 95) end
        end
        if F4Bodygroups and F4Bodygroups.Apply then F4Bodygroups.Apply(e, path) end
    end

    -- ===== шапка =====
    local head = f:Add('EditablePanel')
    head:SetPos(M, S(30))
    head:SetSize(W - M * 2, S(52))
    head.Paint = function(_, w, h)
        box(S(10), 0, 0, S(50), S(50), C.red)
        ico('briefcase', S(13), S(13), S(24))
        draw.SimpleText('Профессии', 'fj.B22', S(66), S(16), C.white, 0, 1)
        draw.SimpleText('Сейчас вы: ' .. (LocalPlayer().GetJobName and LocalPlayer():GetJobName() or team.GetName(LocalPlayer():Team())), 'fj.F16', S(66), S(40), C.dim, 0, 1)
    end
    local function headButton(label, w, x, click)
        local b = head:Add('DButton')
        b:SetText('')
        b:SetSize(w, S(46))
        b:SetPos(x, S(2))
        b.DoClick = click
        b.Paint = function(s, pw, ph)
            box(S(10), 0, 0, pw, ph, mix(hv(s, s:IsHovered()), C.card, C.red))
            draw.SimpleText(label, 'fj.B16', pw / 2, ph / 2, C.white, 1, 1)
        end
    end
    headButton('✕', S(46), W - M * 2 - S(46), function() close() end)
    headButton('Назад в F4', S(150), W - M * 2 - S(46) - S(12) - S(150), function() close(true) end)
    local bal = head:Add('EditablePanel')
    bal:SetSize(S(260), S(46))
    bal:SetPos(W - M * 2 - S(46) - S(24) - S(150) - S(260), S(2))
    bal.Paint = function(_, w, h)
        local t = money(LocalPlayer():GetMoney())
        local bw = tw(t, 'fj.B16') + S(58)
        box(S(10), w - bw, 0, bw, h, C.card)
        ico('wallet', w - bw + S(14), h / 2 - S(10), S(20), C.ok)
        draw.SimpleText(t, 'fj.B16', w - bw + S(44), h / 2, C.white, 0, 1)
    end

    -- ===== данные =====
    local cats = {}
    for k, job in ipairs(rp.teams) do
        if table.HasValue(ORDER, job.category) and allowed(job) then
            cats[job.category] = cats[job.category] or {}
            table.insert(cats[job.category], k)
        end
    end
    local list = {}
    for _, c in ipairs(ORDER) do if cats[c] then list[#list + 1] = c end end
    if not st.sel or not rp.teams[st.sel] then st.sel = LocalPlayer():Team() end
    local selJob = rp.teams[st.sel]
    if not selJob or not cats[selJob.category] or not table.HasValue(cats[selJob.category], st.sel) then
        st.sel = list[1] and cats[list[1]][1]
        selJob = st.sel and rp.teams[st.sel]
    end
    st.cat = selJob and selJob.category or list[1]

    -- ===== категории =====
    local topY = S(104)
    local catBar = f:Add('DHorizontalScroller')
    catBar:SetPos(M, topY)
    catBar:SetSize(W - M * 2, S(48))
    catBar:SetOverlap(-S(8))
    catBar.btnLeft.Paint = function() end
    catBar.btnRight.Paint = function() end

    -- ===== список профессий =====
    local LW = S(400)
    local bodyY = topY + S(64)
    local bodyH = H - bodyY - S(36)
    local lst = f:Add('DScrollPanel')
    lst:SetPos(M, bodyY)
    lst:SetSize(LW, bodyH)
    skinBar(lst)

    -- ===== информация =====
    local IX, IW = M + LW + S(20), S(470)
    local info = f:Add('EditablePanel')
    info:SetPos(IX, bodyY)
    info:SetSize(IW, bodyH)
    info.Paint = function(_, w, h) box(S(16), 0, 0, w, h, C.panel) outl(S(16), 0, 0, w, h, C.line) end
    local inner = info:Add('DScrollPanel')
    inner:SetPos(S(24), S(20))
    inner:SetSize(IW - S(34), bodyH - S(40))
    skinBar(inner)

    -- ===== внешний вид =====
    local AW = S(290)
    local look = f:Add('DScrollPanel')
    look:SetPos(W - M - AW, bodyY)
    look:SetSize(AW, bodyH - S(150))
    skinBar(look)

    local showJob

    local function title(txt)
        local p = inner:Add('EditablePanel')
        p:Dock(TOP)
        p:DockMargin(0, S(14), 0, S(6))
        p:SetTall(S(22))
        p.Paint = function(_, w, h) draw.SimpleText(txt, 'fj.B16', 0, h / 2, C.dim, 0, 1) end
    end

    -- плашки с переносом по строкам
    local function chips(items)
        local wrap = inner:Add('DIconLayout')
        wrap:Dock(TOP)
        wrap:DockMargin(0, 0, S(10), 0)
        wrap:SetSpaceX(S(6))
        wrap:SetSpaceY(S(6))
        local maxw = IW - S(50)
        for _, it in ipairs(items) do
            local txt = fit(it[2], 'fj.F14', maxw - S(50))
            local has = it[1] and FlatIcons and FlatIcons.Mat(it[1])
            local p = wrap:Add('EditablePanel')
            p:SetSize(tw(txt, 'fj.F14') + (has and S(48) or S(24)), S(32))
            p.Paint = function(_, w, h)
                box(S(8), 0, 0, w, h, C.card)
                if has then ico(it[1], S(12), h / 2 - S(8), S(16), C.dim) end
                draw.SimpleText(txt, 'fj.F14', has and S(36) or S(12), h / 2, C.white, 0, 1)
            end
        end
    end

    -- строка условия: галочка или крестик
    local function cond(okFn, txtFn)
        local p = inner:Add('EditablePanel')
        p:Dock(TOP)
        p:DockMargin(0, 0, S(10), S(6))
        p:SetTall(S(38))
        p.Paint = function(_, w, h)
            local ok = okFn()
            box(S(8), 0, 0, w, h, C.card)
            box(S(2), 0, S(9), S(3), h - S(18), ok and C.ok or C.bad)
            draw.SimpleText(txtFn(), 'fj.F14', S(16), h / 2, C.white, 0, 1)
            draw.SimpleText(ok and '✓' or '✕', 'fj.B16', w - S(16), h / 2, ok and C.ok or C.bad, 2, 1)
        end
    end

    local function wang(name, get, max, set)
        local p = look:Add('EditablePanel')
        p:Dock(TOP)
        p:DockMargin(0, 0, S(8), S(8))
        p:SetTall(S(66))
        p.Paint = function(_, w, h)
            box(S(12), 0, 0, w, h, C.panel)
            draw.SimpleText(fit(name, 'fj.F14', w - S(24)), 'fj.F14', w / 2, S(16), C.dim, 1, 1)
            draw.SimpleText((get() + 1) .. ' / ' .. (max + 1), 'fj.B16', w / 2, S(45), C.white, 1, 1)
        end
        local function step(d)
            local v = get() + d
            if v < 0 then v = max elseif v > max then v = 0 end
            set(v)
        end
        local a = iconButton(p, '<', S(36), S(30), function() step(-1) end)
        a:SetPos(S(10), S(30))
        local b = iconButton(p, '>', S(36), S(30), function() step(1) end)
        b:SetPos(AW - S(8) - S(46), S(30))
    end

    local function buildLook(k)
        look:Clear()
        local job = rp.teams[k]
        local ms = models(job)
        local path = mdl.path
        local lbl = look:Add('EditablePanel')
        lbl:Dock(TOP)
        lbl:DockMargin(0, 0, 0, S(8))
        lbl:SetTall(S(26))
        lbl.Paint = function(_, w, h) draw.SimpleText('Внешний вид', 'fj.B16', 0, h / 2, C.white, 0, 1) end
        if #ms > 1 then
            wang('Модель', function() return (st.mdl[k] or 1) - 1 end, #ms - 1, function(v)
                st.mdl[k] = v + 1
                setModel(ms[v + 1])
                -- панель перестраиваем на следующем кадре: нельзя удалять кнопку внутри её нажатия
                timer.Simple(0, function() if fr == f then buildLook(k) end end)
            end)
        end
        local e = mdl.Entity
        local rows = #ms > 1
        if IsValid(e) and F4Bodygroups and F4Bodygroups.Data then
            local d = F4Bodygroups.Data(path)
            local function changed()
                if IsValid(mdl.Entity) and mdl.path == path then F4Bodygroups.Apply(mdl.Entity, path) end
                F4Bodygroups.Changed(path)
            end
            local skins = e:SkinCount() or 1
            if skins > 1 then
                rows = true
                wang('Скин', function() return math.Clamp(d.skin or 0, 0, skins - 1) end, skins - 1, function(v) d.skin = v changed() end)
            end
            for _, bg in ipairs(e:GetBodyGroups() or {}) do
                if bg.num and bg.num > 1 then
                    rows = true
                    local id = tostring(bg.id)
                    local cur = e:GetBodygroup(bg.id)
                    wang((bg.name or ('Группа ' .. id)):gsub('_', ' '), function() return d.bg[id] or cur end, bg.num - 1, function(v) d.bg[id] = v changed() end)
                end
            end
        end
        if not rows then
            local n = look:Add('EditablePanel')
            n:Dock(TOP)
            n:SetTall(S(24))
            n.Paint = function(_, w, h) draw.SimpleText('У этой модели выбора нет', 'fj.F14', 0, h / 2, C.faint, 0, 1) end
        end
    end
    -- «Случайная модель»
    local rnd = f:Add('DButton')
    rnd:SetText('')
    rnd:SetSize(AW - S(8), S(42))
    rnd:SetPos(W - M - AW, bodyY + bodyH - S(142))
    rnd.Paint = function(s, w, h)
        box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.card, C.card2))
        local t = 'Случайная модель'
        local x = w / 2 - (tw(t, 'fj.B16') + S(28)) / 2
        if ico('refresh', x, h / 2 - S(9), S(18)) then x = x + S(28) end
        draw.SimpleText(t, 'fj.B16', x, h / 2, C.white, 0, 1)
    end
    rnd.DoClick = function()
        local k = st.sel
        local ms = k and models(rp.teams[k]) or {}
        if #ms < 2 then return end
        local n = math.random(#ms - 1)
        if n >= (st.mdl[k] or 1) then n = n + 1 end
        st.mdl[k] = n
        setModel(ms[n])
        buildLook(k)
    end

    -- ===== главная кнопка =====
    local go = f:Add('DButton')
    go:SetText('')
    go:SetSize(AW - S(8), S(84))
    go:SetPos(W - M - AW, bodyY + bodyH - S(84))
    go.Paint = function(s, w, h)
        local k = st.sel
        if not k then return end
        local job = rp.teams[k]
        local what, val = state(k)
        local a, b, base, hover, off = '', nil, C.red, C.redH, false
        if what == 'mine' then a, b, off = 'Ваша профессия', 'вы уже на ней работаете', true
        elseif what == 'time' then a, b, off = 'Ещё ' .. left(val), 'нужно отыграть на сервере', true
        elseif what == 'cost' then
            a, b = 'Открыть за ' .. money(val), 'платится один раз'
            base, hover = C.green, C.greenH
            if not LocalPlayer():CanAfford(val) then
                off, b = true, 'не хватает ' .. money(val - LocalPlayer():GetMoney())
            elseif s.ask and s.ask > CurTime() then a, b = 'Нажмите ещё раз', 'чтобы подтвердить покупку' end
        elseif what == 'donate' then a, b, base, hover = 'Купить за ' .. money(val), 'F4 → Донат → Профессии', C.gold, Color(240, 190, 80)
        elseif what == 'vip' then a, b, base, hover = 'Нужен VIP', 'нажмите, чтобы купить', C.gold, Color(240, 190, 80)
        elseif what == 'full' then a, b, off = 'Мест нет', 'занято ' .. team.NumPlayers(k) .. ' из ' .. limit(job), true
        elseif what == 'vote' then a, b = 'Выдвинуться', 'профессию получит победитель голосования'
        else a, b = 'Взять профессию', job.name end
        s.off = off
        box(S(14), 0, 0, w, h, off and C.dark or mix(hv(s, s:IsHovered()), base, hover))
        if off then outl(S(14), 0, 0, w, h, C.line) end
        draw.SimpleText(fit(a, 'fj.B22', w - S(24)), 'fj.B22', w / 2, h / 2 - S(12), off and C.dim or C.white, 1, 1)
        if b then draw.SimpleText(fit(b, 'fj.F14', w - S(24)), 'fj.F14', w / 2, h / 2 + S(17), Color(255, 255, 255, off and 90 or 215), 1, 1) end
    end
    go.DoClick = function(s)
        local k = st.sel
        if not k then return end
        local job = rp.teams[k]
        local what, val = state(k)
        if what == 'mine' or what == 'time' or what == 'full' or (what == 'cost' and not LocalPlayer():CanAfford(val)) then
            surface.PlaySound('buttons/button10.wav')
            return
        end
        if what == 'cost' then
            if not s.ask or s.ask < CurTime() then s.ask = CurTime() + 3 return end
            s.ask = nil
            net.Start('job_unlock::Unlock') net.WriteUInt(k, 16) net.SendToServer()
            return
        end
        if what == 'donate' then notification.AddLegacy('Купите эту профессию: F4 → Донат → Профессии', 1, 6) end
        if what == 'vip' or what == 'donate' then
            close()
            RunConsoleCommand('say', '/donate')
            return
        end
        if what == 'vote' then
            cmd.Run('vote' .. job.command)
        else
            if mdl.path then cmd.Run('model', mdl.path) end
            cmd.Run(job.command)
        end
        close()
    end

    showJob = function(k)
        st.sel = k
        go.ask = nil
        local job = rp.teams[k]
        local ms = models(job)
        st.mdl[k] = math.Clamp(st.mdl[k] or 1, 1, #ms)
        view.yaw, view.zoom, view.pan = 20, 1, 0
        setModel(ms[st.mdl[k]])
        buildLook(k)
        rnd:SetVisible(#ms > 1)

        inner:Clear()
        local col = accent(job)
        local hd = inner:Add('EditablePanel')
        hd:Dock(TOP)
        hd:SetTall(S(78))
        local font = tw(job.name, 'fj.B46') <= IW - S(60) and 'fj.B46' or 'fj.B22'
        hd.Paint = function(_, w, h)
            draw.SimpleText(fit(job.name, font, w - S(10)), font, 0, S(24), C.white, 0, 1)
            box(S(2), 0, S(54), S(64), S(4), col)
            local x = S(78)
            draw.SimpleText(job.category, 'fj.F14', x, S(56), C.dim, 0, 1)
            if job.vip then
                x = x + tw(job.category, 'fj.F14') + S(12)
                box(S(9), x, S(46), S(44), S(20), C.gold)
                draw.SimpleText('VIP', 'fj.B14', x + S(22), S(56), C.white, 1, 1)
            end
        end
        -- зарплата и места
        local nums = inner:Add('EditablePanel')
        nums:Dock(TOP)
        nums:DockMargin(0, S(6), S(10), 0)
        nums:SetTall(S(64))
        nums.Paint = function(_, w, h)
            local cw = (w - S(10)) / 2
            box(S(10), 0, 0, cw, h, C.card)
            ico('money', S(14), h / 2 - S(12), S(24), C.ok)
            draw.SimpleText('Зарплата', 'fj.F14', S(50), S(21), C.dim, 0, 1)
            draw.SimpleText(money(job.salary or 0), 'fj.B18', S(50), S(43), C.white, 0, 1)
            local x = cw + S(10)
            local lim, n = limit(job), team.NumPlayers(k)
            local full = isFull(k, job)
            box(S(10), x, 0, cw, h, C.card)
            ico('users', x + S(14), h / 2 - S(12), S(24), full and C.bad or col)
            draw.SimpleText('Занято мест', 'fj.F14', x + S(50), S(21), C.dim, 0, 1)
            draw.SimpleText(n .. ' / ' .. (lim == 0 and '∞' or lim), 'fj.B18', x + S(50), S(43), full and C.bad or C.white, 0, 1)
            if lim > 0 then
                box(S(2), x + S(12), h - S(7), cw - S(24), S(3), C.card2)
                if n > 0 then box(S(2), x + S(12), h - S(7), (cw - S(24)) * math.min(1, n / lim), S(3), full and C.bad or col) end
            end
        end

        -- условия
        local lp = LocalPlayer()
        if job.unlockTime or job.unlockCost or job.vip or job.donateItem then
            title('Что нужно')
            if job.unlockTime then
                cond(function() return lp:HasUnlockedJob(k) or lp:GetPlayTime() >= job.unlockTime end, function()
                    local t = job.unlockTime - lp:GetPlayTime()
                    if t <= 0 or lp:HasUnlockedJob(k) then return 'Отыграть ' .. left(job.unlockTime) end
                    return 'Отыграть ' .. left(job.unlockTime) .. '  (осталось ' .. left(t) .. ')'
                end)
            end
            if job.unlockCost then cond(function() return lp:HasUnlockedJob(k) end, function() return 'Открыть за ' .. money(job.unlockCost) end) end
            if job.donateItem then cond(function() return lp:KylDonate_HasItem(job.donateItem) end, function() return 'Купить: F4 → Донат → Профессии (' .. money(job.donateCost or 0) .. ')' end) end
            if job.vip then cond(function() return lp:IsVIP() end, function() return 'Статус VIP' end) end
        end

        local feats = {}
        for _, x in ipairs(FEATURES) do if job[x[1]] then feats[#feats + 1] = {x[2], x[3]} end end
        if #feats > 0 then title('Особенности') chips(feats) end

        local weps, seen = {}, {}
        for _, class in ipairs(job.weapons or {}) do
            local w = weapons.Get(class)
            local name = w and w.PrintName and language.GetPhrase(w.PrintName) or class
            if name == '' then name = class end
            if not seen[name] then
                seen[name] = true
                weps[#weps + 1] = {nil, name}
            end
        end
        if #weps > 0 then title('Снаряжение') chips(weps) end

        if job.description and job.description ~= '' then
            title('Описание')
            local l = inner:Add('DLabel')
            l:Dock(TOP)
            l:DockMargin(0, 0, S(12), S(10))
            l:SetFont('fj.F16')
            l:SetTextColor(Color(255, 255, 255, 185))
            l:SetWrap(true)
            l:SetAutoStretchVertical(true)
            l:SetText(string.Trim(job.description))
        end
    end

    local function fill(cat)
        st.cat = cat
        lst:Clear()
        for _, k in ipairs(cats[cat] or {}) do
            local job = rp.teams[k]
            local col = accent(job)
            local b = lst:Add('DButton')
            b:SetText('')
            b:Dock(TOP)
            b:DockMargin(0, 0, S(10), S(8))
            b:SetTall(S(82))
            b.DoClick = function()
                if st.sel == k then return end
                surface.PlaySound('ui/buttonclick.wav')
                showJob(k)
            end
            local ic = b:Add('SpawnIcon')
            ic:SetSize(S(62), S(62))
            ic:SetPos(S(18), S(10))
            ic:SetModel(models(job)[1])
            ic:SetTooltip(false)
            ic:SetMouseInputEnabled(false)
            ic.PaintOver = function() end
            b.Paint = function(s, w, h)
                local on = st.sel == k
                local fl = hv(s, s:IsHovered() or on)
                box(S(12), 0, 0, w, h, mix(fl, C.panel, C.card2))
                box(S(3), S(6), S(14), S(4), h - S(28), Color(col.r, col.g, col.b, on and 255 or 130))
                box(S(8), S(18), S(10), S(62), S(62), Color(0, 0, 0, 90))
                -- состояние считаем два раза в секунду: этого хватает
                if (s.nextS or 0) < RealTime() then
                    s.nextS = RealTime() + 0.5
                    s.what, s.val = state(k)
                end
                local what = s.what
                local lock = what == 'time' or what == 'donate' or what == 'cost' or what == 'vip' or what == 'full'
                local nw = w - S(94) - S(16)
                if job.vip then nw = nw - S(54) end
                local name = fit(job.name, 'fj.B18', nw)
                draw.SimpleText(name, 'fj.B18', S(94), S(28), lock and Color(255, 255, 255, 170) or C.white, 0, 1)
                if job.vip then
                    local x = S(94) + tw(name, 'fj.B18') + S(10)
                    box(S(9), x, S(18), S(42), S(20), C.gold)
                    draw.SimpleText('VIP', 'fj.B14', x + S(21), S(28), C.white, 1, 1)
                end
                local lim = limit(job)
                draw.SimpleText(team.NumPlayers(k) .. ' / ' .. (lim == 0 and '∞' or lim), 'fj.F14', S(94), S(56), what == 'full' and C.bad or C.dim, 0, 1)
                local txt, tc, icn
                if what == 'mine' then txt, tc = 'вы здесь', C.ok
                elseif what == 'time' then txt, tc, icn = left(s.val), C.white, 'clock'
                elseif what == 'cost' then txt, tc, icn = money(s.val), C.ok, 'lock'
                elseif what == 'donate' then txt, tc, icn = 'донат ' .. money(s.val), C.gold, 'lock'
                elseif what == 'full' then txt, tc = 'мест нет', C.bad
                elseif what == 'vote' then txt, tc = 'голосование', C.dim
                else txt, tc = money(job.salary or 0), C.dim end
                local t = tw(txt, 'fj.B14')
                local bw = t + (icn and S(38) or S(20))
                box(S(8), w - S(14) - bw, S(44), bw, S(24), Color(0, 0, 0, 110))
                if icn then ico(icn, w - S(14) - bw + S(8), S(49), S(14), tc) end
                draw.SimpleText(txt, 'fj.B14', w - S(24), S(56), tc, 2, 1)
            end
        end
        lst:GetVBar():SetScroll(0)
    end

    for _, cat in ipairs(list) do
        local b = vgui.Create('DButton', catBar)
        b:SetText('')
        local label = cat .. '  ' .. #cats[cat]
        local iconOk = FlatIcons and CAT_ICON[cat] and FlatIcons.Mat(CAT_ICON[cat])
        b:SetSize(tw(label, 'fj.B16') + (iconOk and S(68) or S(40)), S(48))
        b.Paint = function(s, w, h)
            local on = st.cat == cat
            box(S(12), 0, 0, w, h, on and C.red or mix(hv(s, s:IsHovered()), C.panel, C.card2))
            local x = S(20)
            if iconOk then ico(CAT_ICON[cat], x, h / 2 - S(9), S(18), on and C.white or C.dim) x = x + S(28) end
            draw.SimpleText(cat, 'fj.B16', x, h / 2, C.white, 0, 1)
            draw.SimpleText(#cats[cat], 'fj.B16', w - S(20), h / 2, on and Color(255, 255, 255, 190) or C.faint, 2, 1)
        end
        b.DoClick = function()
            if st.cat == cat then return end
            surface.PlaySound('ui/buttonclick.wav')
            fill(cat)
            showJob(cats[cat][1])
        end
        catBar:AddPanel(b)
    end

    local hint = f:Add('EditablePanel')
    hint:SetPos(IX + IW + S(20), H - S(34))
    hint:SetSize(W - M - AW - IX - IW - S(40), S(24))
    hint:SetMouseInputEnabled(false)
    hint.Paint = function(_, w, h) draw.SimpleText(fit('ЛКМ — вращать   ·   ПКМ — выше или ниже   ·   колесо — ближе   ·   двойной клик — сброс', 'fj.F14', w), 'fj.F14', w / 2, h / 2, C.faint, 1, 1) end

    if st.cat and st.sel then
        fill(st.cat)
        showJob(st.sel)
    end
end
