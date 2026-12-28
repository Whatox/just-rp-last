-- "addons\\system_admin\\lua\\ba\\modules\\logs\\main_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Логи для администрации: слева категории, справа поиск и список. Рисуются только видимые строки,
-- поэтому сотни записей не нагружают клиент.
local RNDX = include('autorun/client/rndx.lua')
local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
	for _, n in ipairs({13, 15, 17, 28}) do
		surface.CreateFont('lg.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
		surface.CreateFont('lg.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
	end
end
fonts()
hook.Add('OnScreenSizeChanged', 'ba.logs.fonts', fonts)

local C = {bg = Color(20, 19, 20, 250), side = Color(26, 24, 25), card = Color(34, 32, 33), card2 = Color(46, 43, 44), line = Color(255, 255, 255, 18),
	white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), redH = Color(205, 58, 56), gold = Color(240, 190, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white) end
local function mix(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function hv(p, on) p.hvf = math.Approach(p.hvf or 0, on and 1 or 0, FrameTime() * 8) return p.hvf end

-- string.lower не знает кириллицы, поэтому поиск без учёта регистра делаем сами
local low = {}
do
	local up = 'АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ'
	local dn = 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя'
	local a, b = {}, {}
	for c in up:gmatch('[%z\1-\127\194-\244][\128-\191]*') do a[#a + 1] = c end
	for c in dn:gmatch('[%z\1-\127\194-\244][\128-\191]*') do b[#b + 1] = c end
	for i = 1, #a do low[a[i]] = b[i] end
end
local function lower(s) return (string.lower(s):gsub('[\208\209][\128-\191]', low)) end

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
	local lo, hi = 1, ulen(txt)
	while lo < hi do
		local mid = math.ceil((lo + hi) / 2)
		if surface.GetTextSize(usub(txt, 1, mid) .. '…') <= w then lo = mid else hi = mid - 1 end
	end
	return usub(txt, 1, lo) .. '…'
end

local ICONS = {['Подключения'] = 'dooropen', ['Команды'] = 'terminal', ['Чат'] = 'comment', ['Роллы'] = 'star', ['Sit'] = 'megaphone'}
local GUESS = {{'Убий', 'skull'}, {'Урон', 'gun'}, {'Смерт', 'skull'}, {'Арест', 'handcuffs'}, {'Розыск', 'police'}, {'Деньг', 'money'}, {'Проп', 'boxalt'}, {'Бан', 'gavel'},
	{'Наказ', 'gavel'}, {'Двер', 'housekey'}, {'Профес', 'briefcase'}, {'Работ', 'briefcase'}, {'Оруж', 'gun'}, {'Орган', 'users'}, {'Ограб', 'robbery'}, {'Наёмн', 'bullet'}, {'Лут', 'sack'}}
local function iconFor(name)
	if ICONS[name] then return ICONS[name] end
	for _, g in ipairs(GUESS) do if name:find(g[1], 1, true) then return g[2] end end
	return 'list'
end

local fr

-- список строк с поиском; source() возвращает таблицу записей {Time, Data, Copy}
local function makeList(parent, x, y, w, h, source)
	local search = parent:Add('DTextEntry')
	search:SetPos(x, y)
	search:SetSize(w, S(44))
	search:SetFont('lg.F15')
	search:SetUpdateOnType(true)
	search.Paint = function(s, pw, ph)
		box(S(10), 0, 0, pw, ph, C.card)
		outl(S(10), 0, 0, pw, ph, s:HasFocus() and C.red or C.line)
		if s:GetValue() == '' then
			ico('search', pw - S(34), ph / 2 - S(9), S(18), C.dim)
			if not s:HasFocus() then draw.SimpleText('Поиск: ник, SteamID или текст', 'lg.F15', S(12), ph / 2, C.dim, 0, 1) end
		end
		s:DrawTextEntryText(C.white, C.red, C.white)
	end

	local lst = parent:Add('EditablePanel')
	lst:SetPos(x, y + S(56))
	lst:SetSize(w, h - S(56))
	lst:SetCursor('hand')
	lst.off, lst.target, lst.rows = 0, 0, {}
	local RH, GAP = S(42), S(6)

	local function maxOff() return math.max(0, #lst.rows * (RH + GAP) - GAP - lst:GetTall()) end
	function lst:Refresh(reset)
		local q = lower(string.Trim(search:GetValue()))
		local out = {}
		for _, v in ipairs(source() or {}) do
			local txt = tostring(v.Data or '')
			if q == '' or lower(txt):find(q, 1, true) then out[#out + 1] = v end
		end
		self.rows = out
		if reset then self.off, self.target = 0, 0 end
		self.target = math.Clamp(self.target, 0, maxOff())
	end
	search.OnValueChange = function() lst:Refresh(true) end
	lst.OnMouseWheeled = function(s, d) s.target = math.Clamp(s.target - d * (RH + GAP) * 3, 0, maxOff()) return true end
	lst.Think = function(s)
		s.off = Lerp(math.min(1, FrameTime() * 14), s.off, s.target)
		if math.abs(s.off - s.target) < 0.5 then s.off = s.target end
		-- пока окно открыто, приходят новые записи
		if (s.nextR or 0) < RealTime() then
			s.nextR = RealTime() + 0.5
			local src = source() or {}
			if s.last ~= src[1] or s.cnt ~= #src then
				s.last, s.cnt = src[1], #src
				s:Refresh()
			end
		end
	end
	local function rowAt(s)
		local mx, my = s:CursorPos()
		if mx < 0 or mx > s:GetWide() - S(14) or my < 0 or my > s:GetTall() then return end
		local i = math.floor((my + s.off) / (RH + GAP)) + 1
		if (my + s.off) % (RH + GAP) > RH then return end
		return s.rows[i], i
	end
	lst.Paint = function(s, pw, ph)
		local _, hi = nil, nil
		if s:IsHovered() then _, hi = rowAt(s) end
		local first = math.floor(s.off / (RH + GAP)) + 1
		local last = math.min(#s.rows, math.ceil((s.off + ph) / (RH + GAP)))
		local rw = pw - S(14)
		for i = first, last do
			local v = s.rows[i]
			local ry = (i - 1) * (RH + GAP) - s.off
			box(S(8), 0, ry, rw, RH, i == hi and C.card2 or C.card)
			if i == hi then box(S(2), 0, ry + S(9), S(3), RH - S(18), C.red) end
			surface.SetFont('lg.B13')
			local tw = surface.GetTextSize(v.Time or '')
			draw.SimpleText(v.Time or '', 'lg.B13', S(16), ry + RH / 2, C.gold, 0, 1)
			local tx = S(16) + math.max(tw, S(64)) + S(18)
			if v.fitW ~= rw - tx then
				v.fitW = rw - tx
				v.fit = fit(tostring(v.Data or ''):gsub('[\r\n]+', ' '), 'lg.F15', rw - tx - S(14))
			end
			draw.SimpleText(v.fit, 'lg.F15', tx, ry + RH / 2, C.white, 0, 1)
		end
		if #s.rows == 0 then draw.SimpleText(search:GetValue() ~= '' and 'Ничего не найдено' or 'Записей пока нет', 'lg.F17', pw / 2, ph / 2, C.dim, 1, 1) end
		local m = maxOff()
		if m > 0 then
			local gh = math.max(S(40), ph * ph / (ph + m))
			box(S(3), pw - S(6), 0, S(6), ph, C.side)
			box(S(3), pw - S(6), (ph - gh) * s.off / m, S(6), gh, C.red)
		end
	end
	local function drag(s)
		local _, my = s:CursorPos()
		s.target = math.Clamp(my / s:GetTall(), 0, 1) * maxOff()
	end
	lst.OnCursorMoved = function(s) if s.dragging then drag(s) end end
	lst.OnMouseReleased = function(s) s.dragging = false s:MouseCapture(false) end
	lst.OnMousePressed = function(s)
		local mx = s:CursorPos()
		if mx > s:GetWide() - S(14) then
			s.dragging = true
			s:MouseCapture(true)
			return drag(s)
		end
		local v = rowAt(s)
		if not v then return end
		local m = ba.ui.DermaMenu()
		m:AddOption('Скопировать строку', function() SetClipboardText('[' .. tostring(v.Time) .. '] ' .. tostring(v.Data)) end)
		for k, val in SortedPairs(v.Copy or {}) do
			if val ~= nil then m:AddOption('Скопировать: ' .. k, function() SetClipboardText(tostring(val)) end) end
		end
		m:Open()
	end
	lst.Search = search
	return lst
end

local function window(W, H, title, sub, icon)
	local p = vgui.Create('EditablePanel')
	p:SetSize(W, H)
	p:Center()
	p:MakePopup()
	p:SetAlpha(0)
	p:AlphaTo(255, 0.15)
	p.Think = function(s) if input.IsKeyDown(KEY_ESCAPE) then s:Remove() gui.HideGameUI() end end
	p.Paint = function(_, w, h)
		box(S(18), 0, 0, w, h, C.bg)
		outl(S(18), 0, 0, w, h, C.line)
		box(S(10), S(28), S(24), S(46), S(46), C.red)
		ico(icon, S(39), S(35), S(24))
		draw.SimpleText(title, 'lg.B28', S(90), S(38), C.white, 0, 1)
		draw.SimpleText(isfunction(sub) and sub() or sub, 'lg.F15', S(90), S(64), C.dim, 0, 1)
	end
	local x = p:Add('DButton')
	x:SetText('')
	x:SetSize(S(42), S(42))
	x:SetPos(W - S(68), S(26))
	x.DoClick = function() p:Remove() end
	x.Paint = function(s, w, h)
		box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.card, C.red))
		draw.SimpleText('✕', 'lg.B17', w / 2, h / 2, C.white, 1, 1)
	end
	return p
end

-- отдельный список: события или наказания одного игрока
function ba.ui.OpenLogList(title, data)
	local W, H = math.min(S(1240), ScrW() - 20), math.min(S(760), ScrH() - 20)
	local p = window(W, H, title, 'Записей: ' .. #data, 'user')
	makeList(p, S(28), S(98), W - S(56), H - S(126), function() return data end):Refresh(true)
end

local function ask(title, command)
	local W, H = S(520), S(226)
	local p = window(W, H, title, 'Ник или SteamID игрока', 'search')
	local e = p:Add('DTextEntry')
	e:SetPos(S(28), S(96))
	e:SetSize(W - S(56), S(46))
	e:SetFont('lg.F17')
	e:RequestFocus()
	e.Paint = function(s, w, h)
		box(S(10), 0, 0, w, h, C.card)
		outl(S(10), 0, 0, w, h, C.red)
		s:DrawTextEntryText(C.white, C.red, C.white)
	end
	local function go()
		local v = string.Trim(e:GetValue())
		if v == '' then return end
		RunConsoleCommand('ba', command, v)
		p:Remove()
	end
	e.OnEnter = go
	local b = p:Add('DButton')
	b:SetText('')
	b:SetPos(S(28), S(156))
	b:SetSize(W - S(56), S(46))
	b.DoClick = go
	b.Paint = function(s, w, h)
		box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.red, C.redH))
		draw.SimpleText('Показать', 'lg.B17', w / 2, h / 2, C.white, 1, 1)
	end
end

local current
function ba.ui.OpenNewLogMenu()
	if IsValid(fr) then return end
	local W, H = math.min(S(1520), ScrW() - 20), math.min(S(860), ScrH() - 20)
	local SW = S(300)
	current = current and ba.logs.Data[current] and current or ba.logs.Maping[1]
	fr = window(W, H, 'Логи', function() return (current or '') .. ' · показано ' .. (IsValid(fr.List) and #fr.List.rows or 0) .. ' из ' .. #(ba.logs.Data[current] or {}) end, 'doc')

	local function sideButton(parent, icon, text, count, active, click)
		local b = parent:Add('DButton')
		b:SetText('')
		b:Dock(TOP)
		b:DockMargin(0, 0, S(8), S(6))
		b:SetTall(S(44))
		b.DoClick = click
		b.Paint = function(s, w, h)
			local on = active and active()
			box(S(10), 0, 0, w, h, on and C.red or mix(hv(s, s:IsHovered()), C.card, C.card2))
			ico(icon, S(12), h / 2 - S(9), S(18), on and C.white or C.dim)
			local n = count and tostring(count())
			draw.SimpleText(fit(text, 'lg.B15', w - S(100)), 'lg.B15', S(42), h / 2, C.white, 0, 1)
			if n then draw.SimpleText(n, 'lg.F13', w - S(12), h / 2, on and C.white or C.dim, 2, 1) end
		end
		return b
	end

	local tools = fr:Add('EditablePanel')
	tools:SetPos(S(28), H - S(28) - S(94))
	tools:SetSize(SW, S(94))
	sideButton(tools, 'user', 'Найти игрока', nil, nil, function() ask('Найти игрока', 'playerevents') end)
	sideButton(tools, 'gavel', 'История наказаний', nil, nil, function() ask('История наказаний', 'ph') end)

	local cats = fr:Add('DScrollPanel')
	cats:SetPos(S(28), S(98))
	cats:SetSize(SW, H - S(98) - S(28) - S(94) - S(14))
	local bar = cats:GetVBar()
	bar:SetWide(S(5))
	bar:SetHideButtons(true)
	bar.Paint = function() end
	bar.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, C.card2) end
	for _, name in SortedPairs(ba.logs.Maping) do
		sideButton(cats, iconFor(name), name, function() return #(ba.logs.Data[name] or {}) end, function() return current == name end, function()
			current = name
			fr.List.Search:SetValue('')
			fr.List:Refresh(true)
		end)
	end

	fr.List = makeList(fr, S(28) + SW + S(20), S(98), W - SW - S(76), H - S(126), function() return ba.logs.Data[current] or {} end)
	fr.List:Refresh(true)
end
