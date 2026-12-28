-- "addons\\ui_f4\\lua\\autorun\\client\\cl_f4_jobsx_cloud.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- JUST RP (перенесено с WW2RP): выбор профессии на весь экран (F4 → Профессии).
-- Категории и подкатегории сверху, список профессий слева, зарплата/здоровье/броня, оружие,
-- описание, большая модель (тянуть мышью), модель/скин/бодигруппы справа, «Сменить профессию».
-- ОТКАТ: F4JobsCloudEnabled = false — вернётся старая вкладка профессий внутри F4 (cl_f4menu.lua).
F4JobsCloudEnabled = true

local RNDX = include('autorun/client/rndx.lua')
local box, outl = RNDX.Draw, RNDX.DrawOutlined

local function SW(x) return math.Round(x * ScrW() / 1920) end
local function SH(y) return math.Round(y * ScrH() / 1080) end
local function fonts()
    for _, n in ipairs({11, 16, 19, 20, 24, 32, 37}) do
        surface.CreateFont('w2jc' .. n, {font = 'Montserrat Medium', size = math.max(9, SH(n)), weight = 500, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'w2jc.fonts', fonts)
local FT = {title = 'w2jc37', action = 'w2jc32', row = 'w2jc24', body = 'w2jc19', small = 'w2jc16', desc = 'w2jc20', micro = 'w2jc11'}

local RED = Color(194, 56, 56)
local PANEL = Color(20, 20, 20, 115)
local LINE = Color(255, 255, 255, 26)
local GREY = Color(180, 180, 180)
local DOT_OFF = Color(50, 50, 50, 150)

local function ico(name, x, y, size, col) return FlatIcons and FlatIcons.Draw(name, math.Round(x), math.Round(y), size, col) or false end
local function tw(txt, font) surface.SetFont(font) return (surface.GetTextSize(txt)) end
local function fmtHMS(sec)
    sec = math.max(0, math.ceil(tonumber(sec) or 0))
    return string.format('%02d:%02d:%02d', math.floor(sec / 3600), math.floor((sec % 3600) / 60), sec % 60)
end
local function money(n) return rp.FormatMoney and rp.FormatMoney(math.floor(n)) or ('$' .. math.floor(n)) end
local function lerpCol(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function anim(p, key, on, spd) p[key] = math.Approach(p[key] or (on and 1 or 0), on and 1 or 0, FrameTime() * (spd or 5)) return p[key] end

-- заглавные буквы для кириллицы (string.upper её не трогает)
local CH = '[%z\1-\127\194-\244][\128-\191]*'
local UMAP = {}
do
    local l, u = {}, {}
    for c in ('абвгдеёжзийклмнопрстуфхцчшщъыьэюя'):gmatch(CH) do l[#l + 1] = c end
    for c in ('АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ'):gmatch(CH) do u[#u + 1] = c end
    for i = 1, #l do UMAP[l[i]] = u[i] end
end
local function upper(s) return (s:gsub(CH, function(c) return UMAP[c] or c:upper() end)) end

-- вкладка → подкатегории → категории профессий из jobs.lua

-- ===== фоновые картинки по категориям профессий (кэшируются в data/just_jobbg_ru/) =====
local JOB_BG_URL = 'http://194.34.244.10:8080/mrp.jpg'
local jobBgMat, jobBgFetching = nil, false
local function getJobBgMat()
    if jobBgMat then return jobBgMat end
    local lp = 'just_jobbg_mrp/mrp.jpg'
    if file.Exists(lp, 'DATA') then
        local m = Material('data/' .. lp, 'smooth mips')
        if not m:IsError() then jobBgMat = m return m end
    end
    if not jobBgFetching then
        jobBgFetching = true
        file.CreateDir('just_jobbg_mrp')
        http.Fetch(JOB_BG_URL, function(body)
            if body and #body > 1000 then
                file.Write(lp, body)
                local m = Material('data/' .. lp, 'smooth mips')
                if not m:IsError() then jobBgMat = m end
            else
                jobBgFetching = false
            end
        end, function()
            jobBgFetching = false
        end)
    end
    return nil
end
timer.Simple(2, function() -- PreloadJobBgs
    getJobBgMat()
end)

local TABS = {
    {'Гражданские', {{'Гражданские', {'Гражданские'}}, {'Рабочие', {'Рабочие'}}, {'Водители', {'Водители'}}, {'Коммерция', {'Коммерция'}}, {'Поликлиника', {'Поликлиника'}}}},
    {'Гос. структуры', {{'Правительство', {'Правительство'}}, {'Полиция', {'Полиция'}}, {'ФСИН', {'ФСИН'}}, {'Военные', {'Военные'}}}},
    {'Криминал', {{'Криминал', {'Криминал'}}}},
    {'Администрация', {{'Администрация', {'Разное'}}}},
}

-- ===== доступность профессии (как PLAYER:ChangeTeam на сервере) =====
local function isFull(k, job)
    local max = job.max or 0
    if max == 0 then return false end
    if max >= 1 then return team.NumPlayers(k) >= max end
    return (team.NumPlayers(k) + 1) / player.GetCount() > max
end
local function limit(job)
    local max = job.max or 0
    if max == 0 then return 0 end
    if max < 1 then return math.max(1, math.floor(max * player.GetCount())) end
    return max
end
local function state(k)
    local lp, job = LocalPlayer(), rp.teams[k]
    if lp:Team() == k then return 'mine' end
    local unlocked = lp.HasUnlockedJob and lp:HasUnlockedJob(k)
    if not unlocked then
        local t = job.unlockTime and lp.GetPlayTime and job.unlockTime - lp:GetPlayTime() or 0
        if t > 0 then return 'time', t end
        if job.unlockCost then return 'cost', job.unlockCost end
    end
    if job.vip and lp.IsVIP and not lp:IsVIP() then return 'vip' end
    if job.donateItem and lp.KylDonate_HasItem and not lp:KylDonate_HasItem(job.donateItem) then return 'donate' end
    if WW2Zones and WW2Zones.JobDenied then
        local msg, why = WW2Zones.JobDenied(lp, k)
        if msg then return 'zone', why end
    end
    if isFull(k, job) then return 'full' end
    return job.vote and 'vote' or 'take'
end
local function visible(job)
    if not job.customCheck then return true end
    local ok, r = pcall(job.customCheck, LocalPlayer())
    return not ok or r ~= false
end
local function models(job) return istable(job.model) and job.model or {job.model} end

-- ===== оружие: полоски урон / отдача / темп =====
local HL2 = {
    weapon_pistol = {'Пистолет (USP)', 12, 2, 0.15}, weapon_smg1 = {'ПП (MP5)', 10, 3, 0.075}, weapon_ar2 = {'Импульсная винтовка', 15, 4, 0.1},
    weapon_shotgun = {'Дробовик', 45, 8, 1}, weapon_357 = {'Револьвер .357', 40, 9, 0.75}, weapon_crossbow = {'Арбалет', 100, 1, 1.5},
    weapon_rpg = {'РПГ', 150, 2, 2}, weapon_frag = {'Граната', 100, 1, 1}, weapon_crowbar = {'Монтировка'}, weapon_stunstick = {'Дубинка'},
}
local function wepName(class)
    if HL2[class] then return HL2[class][1] end
    local w = weapons.Get(class)
    local n = w and w.PrintName
    if isstring(n) and n ~= '' then return language.GetPhrase(n) end
    return class
end
local function isGun(class)
    local cl = class:lower()
    if HL2[cl] and HL2[cl][2] then return true end
    for _, k in ipairs({'passport', 'salute', 'med_kit', 'handcuff', 'baton', 'checker', 'door_ram', 'crowbar', 'stunstick', 'shield', 'radio', 'keys', 'hands', 'fists', 'document', 'poster', 'camera', 'phone'}) do
        if cl:find(k, 1, true) then return false end
    end
    local w = weapons.Get(class) or {}
    local ammo = w.Primary and w.Primary.Ammo
    if isstring(ammo) and ammo ~= '' and ammo:lower() ~= 'none' then return true end
    for _, k in ipairs({'tfa_', 'm9k_', 'cw_', 'arccw_', 'fas2_', 'leafy'}) do if cl:find(k, 1, true) then return true end end
    return false
end
local function gunStats(class)
    local w = weapons.Get(class) or {}
    local P = w.Primary or {}
    local h = HL2[class] or {}
    local dmg = tonumber(P.Damage or w.Damage or h[2]) or 0
    local delay = tonumber(P.Delay or w.FireDelay or h[4]) or ((tonumber(P.RPM) or 0) > 0 and 60 / P.RPM) or nil
    local recoil = tonumber(P.Recoil or w.Recoil or P.KickUp or h[3])
    local d = math.Clamp(math.Round(dmg / 100 * 5), 0, 5)
    local r = (recoil and delay) and math.Clamp(math.Round(recoil * delay * 60 / 14 * 5), 0, 5) or 0
    local rpm = delay and delay > 0 and math.Clamp(math.Round(60 / delay / 1400 * 5), 0, 5) or 0
    return d, r, rpm
end
local function dots(xr, y, val)
    local r = SH(4.5)
    local gap = SW(4)
    local x = xr - (5 * r * 2 + 4 * gap) + r
    for i = 1, 5 do
        box(r * 2, x + (i - 1) * (r * 2 + gap) - r, y - r, r * 2, r * 2, i <= val and color_white or DOT_OFF)
    end
end

-- ===== горизонтальная прокрутка вкладок со стрелками =====
local function hScroller(parent, x, y, w, h)
    local sc = parent:Add('Panel')
    sc:SetPos(x, y) sc:SetSize(w, h)
    local view = sc:Add('Panel')
    local canvas = view:Add('Panel')
    sc.target, sc.cur, sc.max = 0, 0, 0
    local function scroll(d) sc.target = math.Clamp(sc.target + d, 0, sc.max) end
    for _, p in ipairs({sc, view, canvas}) do p.OnMouseWheeled = function(_, d) scroll(-d * 150) end end
    local function arrow(left)
        local b = sc:Add('DButton')
        b:SetText('')
        b:SetVisible(false)
        b.Paint = function(self, bw, bh)
            local f = anim(self, 'hv', self:IsHovered())
            if RNDX.BLUR then box(6, 0, 0, bw, bh, nil, RNDX.BLUR) end
            box(6, 0, 0, bw, bh, Color(20 + 8 * f, 20 + 8 * f, 20 + 8 * f, 115 + 30 * f))
            outl(6, 0, 0, bw, bh, Color(255, 255, 255, 26 + 39 * f), 1)
            draw.SimpleText(left and '‹' or '›', FT.action, bw / 2 + (left and -1 or 1) * SW(3.5) * f, bh / 2 - SH(2), Color(255, 255, 255, 190 + 65 * f), 1, 1)
        end
        b.DoClick = function() scroll(left and -SW(220) or SW(220)) end
        b.OnMouseWheeled = function(_, d) scroll(-d * 150) end
        return b
    end
    local bl, br = arrow(true), arrow(false)
    function sc:Add2(p) p:SetParent(canvas) p.OnMouseWheeled = function(_, d) scroll(-d * 150) end self:InvalidateLayout() end
    function sc:Clear2() canvas:Clear() self.target, self.cur = 0, 0 canvas:SetPos(0, 0) self:InvalidateLayout() end
    sc.PerformLayout = function(self, pw, ph)
        local protrude = SW(22)
        local vw = pw - protrude
        view:SetPos(0, 0) view:SetSize(vw, ph)
        local cx = 0
        for _, p in ipairs(canvas:GetChildren()) do p:SetPos(cx, 0) p:SetTall(ph) cx = cx + p:GetWide() + SW(10) end
        cx = math.max(0, cx - SW(10))
        canvas:SetSize(cx, ph)
        self.max = math.max(0, cx - vw)
        self.target = math.Clamp(self.target, 0, self.max)
        bl:SetSize(ph, ph) bl:SetPos(0, 0)
        br:SetSize(ph, ph) br:SetPos(pw - ph, 0)
    end
    sc.Think = function(self)
        local d = self.target - self.cur
        if math.abs(d) > 0.1 then self.cur = self.cur + d * (1 - math.exp(-12 * FrameTime())) else self.cur = self.target end
        canvas:SetPos(-self.cur, 0)
        local over = canvas:GetWide() > view:GetWide()
        bl:SetVisible(over and self.cur > 5) br:SetVisible(over and self.cur < self.max - 5)
        if bl:IsVisible() then bl:MoveToFront() end
        if br:IsVisible() then br:MoveToFront() end
    end
    return sc
end

-- кнопка вкладки: тёмная, выбранная — красная
local function tabBtn(text, isSel, click)
    local b = vgui.Create('DButton')
    b:SetText('')
    local big = upper(text)
    b:SetWide(tw(big, FT.action) + SW(40))
    b.Paint = function(self, w, h)
        local f = anim(self, 'sel', isSel(), 3.5)
        local hov = anim(self, 'hv', self:IsHovered() and not isSel())
        box(6, 0, 0, w, h, lerpCol(f, Color(20 + 10 * hov, 20 + 10 * hov, 20 + 10 * hov, 115 + 40 * hov), RED))
        outl(6, 0, 0, w, h, LINE, 1)
        draw.SimpleText(big, FT.action, w / 2, h / 2, color_white, 1, 1)
    end
    b.DoClick = function() if isSel() then return end surface.PlaySound('ui/buttonclickrelease.wav') click() end
    return b
end

F4JobsCloud = F4JobsCloud or {}
local st = {tab = nil, sub = {}, sel = nil, mdl = {}}

function F4JobsCloud.Close(reopenF4)
    local f = F4JobsCloud.frame
    if not IsValid(f) then return end
    F4JobsCloud.frame = nil
    f:SetMouseInputEnabled(false)
    f:SetKeyboardInputEnabled(false)
    f:AlphaTo(0, 0.25, 0, function() if IsValid(f) then f:Remove() end end)
    if reopenF4 then RunConsoleCommand('gm_showspare2') end
end

function F4JobsCloud.Open()
    if IsValid(F4JobsCloud.frame) then F4JobsCloud.frame:Remove() end
    local lp = LocalPlayer()

    -- данные вкладок
    local byCat = {}
    for k, job in ipairs(rp.teams) do
        if job.category and job.category ~= '' and visible(job) then
            byCat[job.category] = byCat[job.category] or {}
            table.insert(byCat[job.category], k)
        end
    end
    local tabs, used = {}, {}
    for _, t in ipairs(TABS) do
        local subs = {}
        for _, sb in ipairs(t[2]) do
            local list = {}
            for _, cat in ipairs(sb[2]) do
                used[cat] = true
                for _, k in ipairs(byCat[cat] or {}) do list[#list + 1] = k end
            end
            if #list > 0 then subs[#subs + 1] = {name = sb[1], jobs = list} end
        end
        if #subs > 0 then tabs[#tabs + 1] = {name = t[1], subs = subs} end
    end
    for cat, list in SortedPairs(byCat) do
        if not used[cat] then tabs[#tabs + 1] = {name = cat, subs = {{name = cat, jobs = list}}} end
    end
    if #tabs == 0 then return false end
    local function findJob(k)
        for ti, t in ipairs(tabs) do for si, sb in ipairs(t.subs) do if table.HasValue(sb.jobs, k) then return ti, si end end end
    end
    local ti, si = findJob(st.sel or lp:Team())
    if not ti then ti, si = findJob(lp:Team()) end
    if not ti then ti, si = 1, 1 end
    st.tab, st.sub[ti] = ti, si
    if not st.sel or not findJob(st.sel) then st.sel = tabs[ti].subs[si].jobs[1] end

    -- ===== окно =====
    local fr = vgui.Create('EditablePanel')
    F4JobsCloud.frame = fr
    fr:SetSize(ScrW(), ScrH())
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.4)
    fr:MakePopup()
    fr._bgCat = 'Гражданские'
    getJobBgMat()
    fr.Paint = function(self, w, h)
        surface.SetDrawColor(14, 14, 14) surface.DrawRect(0, 0, w, h)
        local bg = getJobBgMat(self._bgCat) or (WW2Dealers and WW2Dealers.BgMat and WW2Dealers.BgMat())
        if bg then
            local sc = math.max(w / 1280, h / 720)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(bg)
            surface.DrawTexturedRect((w - 1280 * sc) / 2, (h - 720 * sc) / 2, 1280 * sc, 720 * sc)
        end
        if RNDX.BLUR then box(0, 0, 0, w, h, nil, RNDX.BLUR) end
        box(0, 0, 0, w, h, Color(20, 20, 20, 204))
        draw.SimpleText('ВЫБОР ПРОФЕССИИ:', FT.title, SW(286), SH(113), color_white, 1, 1)
    end
    fr.OnKeyCodePressed = function(_, key)
        if key == KEY_F4 then F4JobsCloud.Close() elseif key == KEY_ESCAPE then F4JobsCloud.Close() gui.HideGameUI() end
    end
    fr.Think = function(self)
        if F4JobsCloud.frame ~= self then return end
        if input.IsKeyDown(KEY_ESCAPE) then F4JobsCloud.Close() gui.HideGameUI() end
        if not lp:Alive() then F4JobsCloud.Close() end
    end

    local catSc = hScroller(fr, SW(550), SH(93), ScrW() - SW(655), SH(55))
    local subSc = hScroller(fr, SW(550), SH(158), ScrW() - SW(655), SH(55))

    -- закрыть / назад в F4 (правый верхний угол)
    local function cornerBtn(x, wide, label, iconName, click)
        local b = fr:Add('DButton')
        b:SetText('')
        b:SetSize(wide, SH(55))
        b:SetPos(x, SH(93))
        b.Paint = function(self, w, h)
            local f = anim(self, 'hv', self:IsHovered())
            box(6, 0, 0, w, h, lerpCol(f, PANEL, RED))
            outl(6, 0, 0, w, h, LINE, 1)
            if label ~= '' then draw.SimpleText(label, FT.body, w / 2, h / 2, color_white, 1, 1)
            elseif not ico(iconName, (w - SH(22)) / 2, (h - SH(22)) / 2, SH(22), color_white) then draw.SimpleText('✕', FT.row, w / 2, h / 2, color_white, 1, 1) end
        end
        b.DoClick = function() surface.PlaySound('ui/buttonclickrelease.wav') click() end
    end
    cornerBtn(ScrW() - SW(30) - SH(55), SH(55), '', 'exit', function() F4JobsCloud.Close() end)

    -- список профессий
    local list = fr:Add('DScrollPanel')
    list:SetPos(0, SH(220))
    list:SetSize(SW(530), ScrH() - SH(220) - SH(20))
    local vb = list:GetVBar()
    vb:SetWide(0) vb:SetHideButtons(true)

    local info = fr:Add('Panel')
    info:SetPos(SW(540), SH(250))
    info:SetSize(SW(1390), ScrH() - SH(250) - SH(30))
    local IW, IH = info:GetWide(), info:GetTall()

    local cur = {}
    local statsRow = info:Add('Panel')
    statsRow:SetPos(SW(30), SH(10))
    statsRow:SetSize(SW(600), SH(40))
    statsRow.Paint = function(_, w, h)
        local x, is = 0, SH(24)
        for _, it in ipairs({{'money', money(cur.salary or 0), Color(235, 200, 90)}, {'heart', tostring(cur.hp or 100), Color(230, 95, 95)}, {'shield', tostring(cur.armor or 0), Color(140, 190, 235)}}) do
            ico(it[1], x, h / 2 - is / 2, is, it[3])
            draw.SimpleText(it[2], FT.row, x + SW(32), h / 2, color_white, 0, 1)
            x = x + SW(32) + tw(it[2], FT.row) + SW(40)
        end
    end

    local gunsLbl = info:Add('DLabel')
    gunsLbl:SetPos(SW(30), SH(65))
    gunsLbl:SetFont(FT.small)
    gunsLbl:SetTextColor(color_white)
    gunsLbl:SetText('Огнестрельное оружие:')
    gunsLbl:SizeToContents()

    local details = info:Add('DScrollPanel')
    details:SetPos(SW(30), SH(95))
    details:SetSize(SW(470), IH - SH(95) - SH(10))
    local dvb = details:GetVBar()
    dvb:SetWide(0) dvb:SetHideButtons(true)

    local mdl = info:Add('DModelPanel')
    mdl:SetSize(SW(800), IH)
    mdl:SetPos(SW(430), 0)
    mdl:SetFOV(46)
    mdl.yVel = 0
    mdl.LayoutEntity = function(self) self:RunAnimation() end
    mdl.OnMousePressed = function(self, m) if m == MOUSE_LEFT then self.pressed = true end end
    mdl.Think = function(self)
        if not input.IsMouseDown(MOUSE_LEFT) then self.pressed = false end
        self.yVel = 0.9 * self.yVel
        if self.pressed then
            local mx = gui.MouseX()
            self.yVel = self.yVel + (mx - (self.lastMx or mx)) * 0.03
            self.lastMx = mx
        else
            self.lastMx = nil
        end
        local e = self:GetEntity()
        if IsValid(e) then e:SetAngles(e:GetAngles() + Angle(0, self.yVel, 0)) end
    end

    local look = info:Add('Panel')
    look:SetSize(SW(300), SH(420))
    look:SetPos(IW - SW(300) - SW(80), SH(10))

    local action = info:Add('DButton')
    action:SetText('')
    action:SetSize(SW(300), SH(55))
    action.Paint = function(self, w, h)
        local k = st.sel
        if not k or not rp.teams[k] then return end
        local what, val = state(k)
        local txt, off = 'Сменить профессию', false
        if what == 'mine' then txt, off = 'Вы уже на этой профессии', true
        elseif what == 'time' then txt, off = 'Разблокируется через: ' .. fmtHMS(val), true
        elseif what == 'cost' then
            if not lp:CanAfford(val) then txt, off = 'Не хватает денег: ' .. money(val), true
            elseif self.ask and self.ask > CurTime() then txt = 'Нажмите ещё раз, чтобы купить'
            else txt = 'Приобрести за ' .. money(val) end
        elseif what == 'vip' then txt = 'Приобрести VIP'
        elseif what == 'full' then txt, off = 'Мест нет', true
        elseif what == 'donate' then txt = 'Купить набор: F4 → Донат → Профессии'
        elseif what == 'zone' then txt, off = (val == 'factory' and 'Рабочим завода нельзя в эту армию' or 'Только на базе этой армии'), true
        elseif what == 'vote' then txt = 'Выдвинуться на голосование' end
        local need = math.max(SW(300), tw(txt, FT.small) + SH(40))
        if w ~= need then self:SetWide(need) self:SetPos(IW - need - SW(80), IH - SH(55) - SH(10)) end
        local f = anim(self, 'hv', self:IsHovered() and not off)
        local base = off and PANEL or RED
        box(6, 0, 0, w, h, off and base or Color(math.min(255, base.r + 30 * f), math.min(255, base.g + 30 * f), math.min(255, base.b + 30 * f)))
        outl(6, 0, 0, w, h, LINE, 1)
        draw.SimpleText(txt, FT.small, w / 2, h / 2, off and GREY or color_white, 1, 1)
    end
    action.DoClick = function(self)
        local k = st.sel
        if not k or not rp.teams[k] then return end
        local job = rp.teams[k]
        local what, val = state(k)
        if what == 'zone' then local m = WW2Zones.JobDenied(lp, k) if m then chat.AddText(Color(235, 120, 110), m) end surface.PlaySound('buttons/button10.wav') return end
        if what == 'donate' then chat.AddText(Color(255, 196, 40), 'Эта профессия из донат-набора. Купить: F4 → Донат → Профессии.') surface.PlaySound('buttons/button10.wav') return end
        if what == 'mine' or what == 'time' or what == 'full' or (what == 'cost' and not lp:CanAfford(val)) then surface.PlaySound('buttons/button10.wav') return end
        if what == 'cost' then
            if not self.ask or self.ask < CurTime() then self.ask = CurTime() + 3 return end
            self.ask = nil
            net.Start('job_unlock::Unlock') net.WriteUInt(k, 16) net.SendToServer()
            return
        end
        if what == 'vip' then
            ui.BoolRequest('VIP', 'Эта профессия только для VIP. Хотите приобрести VIP?', function(ans)
                if ans == true then F4JobsCloud.Close() RunConsoleCommand('say', '/donate') end
            end)
            return
        end
        if what == 'vote' then cmd.Run('vote' .. job.command)
        else
            if mdl.path then cmd.Run('model', mdl.path) end
            cmd.Run(job.command)
        end
        F4JobsCloud.Close()
    end
    action:SetPos(IW - SW(300) - SW(80), IH - SH(55) - SH(10))
    look:MoveToFront()
    action:MoveToFront()

    -- ===== модель и внешность =====
    local function setModel(path)
        mdl.path = path
        mdl:SetModel(path or '')
        mdl:SetLookAt(Vector(0, 0, 48))
        mdl:SetCamPos(Vector(64, 0, 50))
        local e = mdl:GetEntity()
        if not IsValid(e) then return end
        e:SetAngles(Angle(0, -20, 0))
        local q = e:LookupSequence('idle_all_01')
        if not q or q < 0 then q = e:LookupSequence('idle_subtle') end
        if q and q >= 0 then e:SetSequence(q) end
        if F4Bodygroups and F4Bodygroups.Apply then pcall(F4Bodygroups.Apply, e, path) end
    end

    local function selector(title, count, step)
        if count <= 1 then return end
        local p = look:Add('Panel')
        p:Dock(TOP)
        p:DockMargin(0, 0, 0, SH(5))
        p:SetTall(SH(35))
        p.Paint = function(_, w, h) box(6, 0, 0, w, h, PANEL) outl(6, 0, 0, w, h, LINE, 1) end
        local function arrow(dock, d, txt)
            local b = p:Add('DButton')
            b:Dock(dock)
            b:SetWide(SW(30))
            b:SetText('')
            b.Paint = function(self, w, h)
                if self:IsHovered() then box(6, 0, 0, w, h, Color(255, 255, 255, 13)) end
                draw.SimpleText(txt, FT.body, w / 2, h / 2 - 1, color_white, 1, 1)
            end
            b.DoClick = function() surface.PlaySound('ui/buttonclickrelease.wav') step(d) end
        end
        arrow(LEFT, -1, '‹')
        arrow(RIGHT, 1, '›')
        local l = p:Add('Panel')
        l:Dock(FILL)
        l:SetMouseInputEnabled(false)
        l.Paint = function(_, w, h) draw.SimpleText(title, FT.small, w / 2, h / 2, color_white, 1, 1) end
        p.random = function() step(math.random(1, count - 1)) end
        return p
    end

    local buildLook
    buildLook = function(k)
        look:Clear()
        local job = rp.teams[k]
        local ms = models(job)
        local any = false
        if selector('МОДЕЛЬ', #ms, function(d)
            local n = (st.mdl[k] or 1) + d
            n = (n - 1) % #ms + 1
            st.mdl[k] = n
            setModel(ms[n])
            timer.Simple(0, function() if IsValid(look) then buildLook(k) end end)
        end) then any = true end
        local e, path = mdl:GetEntity(), mdl.path
        local d = path and F4Bodygroups and F4Bodygroups.Data and F4Bodygroups.Data(path)
        local function changed()
            if not d then return end
            if IsValid(mdl:GetEntity()) and mdl.path == path then F4Bodygroups.Apply(mdl:GetEntity(), path) end
            F4Bodygroups.Changed(path)
        end
        if IsValid(e) and d then
            local skins = e:SkinCount() or 1
            if selector('СКИН', skins, function(dl)
                d.skin = ((d.skin or e:GetSkin() or 0) + dl) % skins
                changed()
            end) then any = true end
            for _, bg in ipairs(e:GetBodyGroups() or {}) do
                if bg.num and bg.num > 1 then
                    local id = tostring(bg.id)
                    if selector(upper((bg.name or ('Группа ' .. id)):gsub('_', ' ')), bg.num, function(dl)
                        local cv = d.bg[id] or (IsValid(mdl:GetEntity()) and mdl:GetEntity():GetBodygroup(bg.id)) or 0
                        d.bg[id] = (cv + dl) % bg.num
                        changed()
                    end) then any = true end
                end
            end
        end
        if any then
            local b = look:Add('DButton')
            b:Dock(TOP)
            b:SetTall(SH(35))
            b:SetText('')
            b.Paint = function(self, w, h)
                box(6, 0, 0, w, h, self:IsHovered() and Color(255, 255, 255, 13) or PANEL)
                outl(6, 0, 0, w, h, LINE, 1)
                draw.SimpleText('СЛУЧАЙНЫЙ ВЫБОР', FT.small, w / 2, h / 2, color_white, 1, 1)
            end
            b.DoClick = function()
                surface.PlaySound('ui/buttonclickrelease.wav')
                for _, c in ipairs(look:GetChildren()) do if c.random and c:IsValid() then c.random() end end
            end
        end
    end

    -- ===== характеристики и оружие =====
    local function fillDetails(k)
        details:Clear()
        local job = rp.teams[k]
        local guns, other, seen = {}, {}, {}
        local all = {}
        for _, c in ipairs(job.weapons or {}) do all[#all + 1] = c end
        for _, c in ipairs(rp.cfg and rp.cfg.DefaultWeapons or {}) do all[#all + 1] = c end
        for _, c in ipairs(all) do
            if isstring(c) and not seen[c] then
                seen[c] = true
                if isGun(c) then guns[#guns + 1] = c else other[#other + 1] = c end
            end
        end
        gunsLbl:SetVisible(#guns > 0)
        details:SetPos(SW(30), #guns > 0 and SH(95) or SH(65))
        details:SetTall(IH - (#guns > 0 and SH(95) or SH(65)) - SH(80))
        if #guns > 0 then
            local grid = details:Add('DIconLayout')
            grid:Dock(TOP)
            grid:SetSpaceX(SW(10))
            grid:SetSpaceY(SH(10))
            for _, c in ipairs(guns) do
                local name = wepName(c)
                local d, r, rpm = gunStats(c)
                local p = grid:Add('DPanel')
                p:SetSize((SW(460) - SW(10)) / 2, SH(80))
                p:SetAlpha(0)
                p:AlphaTo(255, 0.25)
                p.Paint = function(_, w, h)
                    box(6, 0, 0, w, h, PANEL)
                    outl(6, 0, 0, w, h, LINE, 1)
                    local n = name
                    while #n > 3 and tw(n, FT.small) > w - SW(20) do n = n:gsub(CH .. '$', '') end
                    draw.SimpleText(n, FT.small, SW(10), SH(15), color_white, 0, 1)
                    local y, gc = SH(35), Color(140, 140, 140)
                    draw.SimpleText('УРОН', FT.micro, SW(10), y, gc, 0, 1) dots(w - SW(10), y, d)
                    y = y + SH(13)
                    draw.SimpleText('ОТДАЧА', FT.micro, SW(10), y, gc, 0, 1) dots(w - SW(10), y, r)
                    y = y + SH(13)
                    draw.SimpleText('ТЕМП СТРЕЛЬБЫ', FT.micro, SW(10), y, gc, 0, 1) dots(w - SW(10), y, rpm)
                end
            end
        end
        local div = details:Add('DPanel')
        div:Dock(TOP)
        div:DockMargin(0, SH(15), SW(10), SH(15))
        div:SetTall(SH(2))
        div.Paint = function(_, w, h) box(2, 0, 0, w, h, LINE) end
        local function label(txt, col)
            local l = details:Add('DLabel')
            l:Dock(TOP)
            l:DockMargin(0, 0, SW(10), SH(10))
            l:SetFont(FT.desc)
            l:SetTextColor(col)
            l:SetWrap(true)
            l:SetAutoStretchVertical(true)
            l:SetText(txt)
            l:SetAlpha(0)
            l:AlphaTo(255, 0.25)
        end
        if #other > 0 then
            local names = {}
            for _, c in ipairs(other) do names[#names + 1] = wepName(c) end
            label('Снаряжение: ' .. table.concat(names, ', '), GREY)
        end
        local lim = limit(job)
        label('Места: ' .. team.NumPlayers(k) .. ' / ' .. (lim == 0 and '∞' or lim) .. (job.vip and '   ·   только VIP' or ''), GREY)
        local desc = string.Trim(job.description or '')
        if desc ~= '' then label(desc, color_white) end
    end

    local function showJob(k)
        st.sel = k
        action.ask = nil
        local job = rp.teams[k]
        cur.salary, cur.hp, cur.armor = job.salary or 0, job.health or 100, job.armor or job.armour or 0
        local ms = models(job)
        st.mdl[k] = math.Clamp(st.mdl[k] or 1, 1, #ms)
        setModel(ms[st.mdl[k]])
        fillDetails(k)
        timer.Simple(0.05, function() if IsValid(look) then buildLook(k) end end)
    end

    -- ===== список =====
    -- голова модели профессии в строке списка
    local function headIcon(parent, path, x, y, size)
        if not isstring(path) or path == '' then return end
        local p = parent:Add('DModelPanel')
        p:SetPos(x, y) p:SetSize(size, size) p:SetMouseInputEnabled(false)
        p:SetModel(path) p:SetFOV(32)
        local e = p.Entity
        if not IsValid(e) then return end
        if F4Bodygroups and F4Bodygroups.Apply then pcall(F4Bodygroups.Apply, e, path) end
        local q = e:LookupSequence('idle_all_01') if q and q > 0 then e:SetSequence(q) end
        e:SetAngles(Angle(0, 0, 0)) e:SetupBones()
        local head = Vector(0, 0, 64)
        local bone = e:LookupBone('ValveBiped.Bip01_Head1')
        local m = bone and e:GetBoneMatrix(bone)
        if m then head = m:GetTranslation() - e:GetPos() + Vector(0, 0, 2) end
        p:SetLookAt(head) p:SetCamPos(head + Vector(26, 4, 1))
        p.LayoutEntity = function() end
    end

    local function fillList()
        list:Clear()
        local t = tabs[st.tab]
        local sb = t.subs[st.sub[st.tab] or 1] or t.subs[1]
        if IsValid(fr) and sb and sb.name then fr._bgCat = sb.name end
        if not table.HasValue(sb.jobs, st.sel) then st.sel = sb.jobs[1] end
        for _, k in ipairs(sb.jobs) do
            local job = rp.teams[k]
            local b = list:Add('DButton')
            b:SetText('')
            b:Dock(TOP)
            b:DockMargin(SW(97), 0, SW(15), SH(10))
            b:SetTall(SH(85))
            b.Paint = function(self, w, h)
                local on = st.sel == k
                local f = anim(self, 'sel', on, 3.5)
                local hov = anim(self, 'hv', self:IsHovered() and not on)
                box(6, 0, 0, w, h, lerpCol(f, Color(20 + 10 * hov, 20 + 10 * hov, 20 + 10 * hov, 115 + 40 * hov), RED))
                outl(6, 0, 0, w, h, LINE, 1)
                local hs = h - SH(20)
                box(6, SW(10), SH(10), hs, hs, Color(0, 0, 0, 90))
                local nx = SW(10) + hs + SW(16)
                local name = job.name
                local maxW = w - nx - SW(110)
                while #name > 3 and tw(name, FT.body) > maxW do name = name:gsub(CH .. '$', '') end
                if name ~= job.name then name = name .. '…' end
                draw.SimpleText(name, FT.body, nx, h / 2, color_white, 0, 1)
                if job.vip then ico('crown', nx + SW(10) + tw(name, FT.body), h / 2 - SH(8), SH(16), Color(255, 196, 40)) end
                local what, val = state(k)
                local right, rIco
                if what == 'time' then right = fmtHMS(val) rIco = 'clock'
                elseif what == 'cost' then right = money(val) rIco = 'lock'
                elseif what == 'donate' then right = 'донат' rIco = 'lock'
                else
                    local lim = limit(job)
                    right = team.NumPlayers(k) .. '/' .. (lim == 0 and '∞' or lim)
                end
                local tx = w - SW(25)
                if rIco then ico(rIco, w - SW(35), h / 2 - SH(8), SH(16), color_white) tx = w - SW(45) end
                draw.SimpleText(right, FT.body, tx, h / 2, isFull(k, job) and what ~= 'mine' and Color(235, 120, 110) or GREY, 2, 1)
            end
            local ms = models(job)
            headIcon(b, ms[1], SW(10), SH(10), SH(85) - SH(20))
            b.DoClick = function()
                if st.sel == k then return end
                surface.PlaySound('ui/buttonclickrelease.wav')
                showJob(k)
            end
        end
        list:GetVBar():SetScroll(0)
        showJob(st.sel)
    end

    local function fillSubs()
        subSc:Clear2()
        local t = tabs[st.tab]
        subSc:SetVisible(#t.subs > 1)
        for i, sb in ipairs(t.subs) do
            subSc:Add2(tabBtn(sb.name, function() return (st.sub[st.tab] or 1) == i end, function()
                st.sub[st.tab] = i
                st.sel = sb.jobs[1]
                fillList()
            end))
        end
    end

    for i, t in ipairs(tabs) do
        catSc:Add2(tabBtn(t.name, function() return st.tab == i end, function()
            st.tab = i
            st.sub[i] = st.sub[i] or 1
            st.sel = t.subs[st.sub[i]].jobs[1]
            fillSubs()
            fillList()
        end))
    end

    fillSubs()
    fillList()
    return true
end

-- вызывается из cl_f4menu.lua (кнопка «Профессии»); при ошибке остаётся старая вкладка
function F4JobsCloud.TryOpen()
    if not F4JobsCloudEnabled then return false end
    local ok, r = pcall(F4JobsCloud.Open)
    if ok and r then return true end
    if not ok then ErrorNoHalt('[F4 jobs cloud] ' .. tostring(r) .. '\n') end
    if IsValid(F4JobsCloud.frame) then F4JobsCloud.frame:Remove() end
    return false
end
