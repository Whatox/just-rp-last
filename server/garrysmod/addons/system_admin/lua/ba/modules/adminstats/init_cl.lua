--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_admin/lua/ba/modules/adminstats/init_cl.lua <
    > Callstack: addons/system_admin/lua/autorun/badmin_init.lua:39
addons/system_admin/lua/ba/core/module_loader.lua:67
addons/system_admin/lua/ba/core/module_loader.lua:83
addons/lib_plibv2/lua/plib/libraries/hook.lua:42 <
]]

-- /adminstats: таблица администраторов за выбранный период и подробности по дням.
local A = ba.adminstats
local RNDX = include('autorun/client/rndx.lua')
local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
	for _, n in ipairs({13, 15, 17, 20, 28}) do
		surface.CreateFont('as.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
		surface.CreateFont('as.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
	end
end
fonts()
hook.Add('OnScreenSizeChanged', 'ba.adminstats.fonts', fonts)

local C = {bg = Color(20, 19, 20, 250), side = Color(26, 24, 25), card = Color(34, 32, 33), card2 = Color(46, 43, 44), line = Color(255, 255, 255, 18),
	white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), green = Color(90, 200, 120), gold = Color(240, 190, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white) end
local function mix(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
local function hv(p, on) p.hvf = math.Approach(p.hvf or 0, on and 1 or 0, FrameTime() * 8) return p.hvf end
local function dur(s)
	s = math.floor(s or 0)
	local h, m = math.floor(s / 3600), math.floor(s % 3600 / 60)
	if h > 0 then return h .. ' ч ' .. m .. ' м' end
	return m .. ' м'
end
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
	local n = ulen(txt)
	while n > 1 do
		n = n - 1
		local t = usub(txt, 1, n)
		if surface.GetTextSize(t .. '…') <= w then return t .. '…' end
	end
	return txt
end

-- 'ГГГГ-ММ-ДД' сдвинуть на n дней (считаем от полудня, чтобы не мешал часовой пояс)
local function shift(day, n)
	local y, m, d = day:match('(%d+)-(%d+)-(%d+)')
	return os.date('%Y-%m-%d', os.time({year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12}) + n * 86400)
end
local function nice(day)
	local _, m, d = day:match('(%d+)-(%d+)-(%d+)')
	return d .. '.' .. m
end

local fr
local st = {data = {}, today = '', mode = 1, back = 0, sort = 4}
local MODES = {{'День', 1}, {'Неделя', 7}, {'Месяц', 30}}

local function sum(a)
	local t = {0, 0, 0, 0, 0, 0, 0}
	local len = MODES[st.mode][2]
	for i = 0, len - 1 do
		local d = a.d[shift(st.today, -(st.mode == 1 and st.back or 0) - i)]
		if d then for k = 1, 7 do t[k] = t[k] + (d[k] or 0) end end
	end
	return t
end
local function rateText(t) return t[7] > 0 and string.format('%.1f', t[6] / t[7]) or '—' end

local COLS -- {название, ширина, функция текста, ключ сортировки}
local function build()
	if not IsValid(fr) then return end
	local sc = fr.Scroll
	sc:Clear()
	local list = {}
	local q = string.Trim(IsValid(fr.Search) and fr.Search:GetValue() or '')
	for _, a in ipairs(st.data) do
		if q == '' or a.name:find(q, 1, true) or a.steam:find(q, 1, true) or a.sid:find(q, 1, true) then list[#list + 1] = {a = a, t = sum(a)} end
	end
	table.sort(list, function(x, y)
		local vx, vy = x.t[st.sort], y.t[st.sort]
		if st.sort == 6 then
			vx = x.t[7] > 0 and x.t[6] / x.t[7] or 0
			vy = y.t[7] > 0 and y.t[6] / y.t[7] or 0
		end
		if vx ~= vy then return vx > vy end
		if x.a.rank ~= y.a.rank then return x.a.rank > y.a.rank end
		return x.a.sid < y.a.sid
	end)
	fr.Tot = {0, 0, 0}
	for _, it in ipairs(list) do
		fr.Tot[1] = fr.Tot[1] + it.t[1]
		fr.Tot[2] = fr.Tot[2] + it.t[4]
		if it.t[1] > 0 then fr.Tot[3] = fr.Tot[3] + 1 end
		local a, t = it.a, it.t
		local row = sc:Add('DButton')
		row:SetText('')
		row:Dock(TOP)
		row:DockMargin(0, 0, S(12), S(8))
		row:SetTall(S(66))
		local av = row:Add('AvatarImage')
		av:SetSize(S(44), S(44))
		av:SetPos(S(12), S(11))
		av:SetSteamID(a.sid, 64)
		av:SetMouseInputEnabled(false)
		row.Paint = function(s, w, h)
			box(S(12), 0, 0, w, h, st.sel == a and C.card2 or mix(hv(s, s:IsHovered()), C.card, C.card2))
			if st.sel == a then box(S(3), 0, S(14), S(4), h - S(28), C.red) end
			draw.SimpleText(fit(a.name, 'as.B17', S(220)), 'as.B17', S(70), h / 2 - S(11), C.white, 0, 1)
			draw.SimpleText(a.steam, 'as.F13', S(70), h / 2 + S(12), C.dim, 0, 1)
			local x = S(300)
			for i, c in ipairs(COLS) do
				local col = C.white
				if i == 1 then col = C.gold elseif c[4] == 4 then col = C.green end
				draw.SimpleText(c[3](a, t), i == 1 and 'as.B15' or 'as.B17', x, h / 2, col, 0, 1)
				x = x + c[2]
			end
			if a.now then box(S(5), S(47), S(46), S(11), S(11), C.green) end
		end
		row.DoClick = function()
			st.sel = st.sel ~= a and a or nil
			fr.ShowSide()
		end
		row.DoRightClick = function()
			local m = ba.ui.DermaMenu()
			m:AddOption('Скопировать SteamID', function() SetClipboardText(a.steam) end)
			m:AddOption('Скопировать SteamID64', function() SetClipboardText(a.sid) end)
			m:AddOption('Скопировать строку', function()
				SetClipboardText(a.name .. ' | ' .. a.steam .. ' | ' .. (A.Ranks[a.rank] or '?') .. ' | в игре ' .. dur(t[1]) .. ' | дежурство ' .. dur(t[2]) .. ' | принял ' .. t[3] .. ' | разобрал ' .. t[4] .. ' | отклонил ' .. t[5] .. ' | оценка ' .. rateText(t))
			end)
			m:AddOption('Открыть профиль Steam', function() gui.OpenURL('https://steamcommunity.com/profiles/' .. a.sid) end)
			m:Open()
		end
	end
	fr.Empty = #list == 0
	fr.ShowSide()
end

local function open()
	if IsValid(fr) then fr:Remove() end
	st.sel = nil
	COLS = {
		{'Ранг', S(150), function(a) return A.Ranks[a.rank] or '?' end},
		{'В игре', S(115), function(_, t) return dur(t[1]) end, 1},
		{'Дежурство', S(115), function(_, t) return dur(t[2]) end, 2},
		{'Принял', S(90), function(_, t) return t[3] end, 3},
		{'Разобрал', S(100), function(_, t) return t[4] end, 4},
		{'Отклонил', S(100), function(_, t) return t[5] end, 5},
		{'Оценка', S(80), function(_, t) return rateText(t) end, 6},
	}
	fr = vgui.Create('EditablePanel')
	local W, H = math.min(S(1560), ScrW() - 20), math.min(S(860), ScrH() - 20)
	fr:SetSize(W, H)
	fr:Center()
	fr:MakePopup()
	fr:SetAlpha(0)
	fr:AlphaTo(255, 0.15)
	fr.Tot = {0, 0, 0}
	fr.Think = function(s) if input.IsKeyDown(KEY_ESCAPE) then s:Remove() gui.HideGameUI() end end
	fr.Paint = function(_, w, h)
		box(S(18), 0, 0, w, h, C.bg)
		outl(S(18), 0, 0, w, h, C.line)
		box(S(10), S(28), S(24), S(46), S(46), C.red)
		ico('chart', S(39), S(35), S(24))
		draw.SimpleText('Статистика администрации', 'as.B28', S(90), S(38), C.white, 0, 1)
		draw.SimpleText('Всего наиграно ' .. dur(fr.Tot[1]) .. '   ·   разобрано жалоб: ' .. fr.Tot[2] .. '   ·   были в игре: ' .. fr.Tot[3], 'as.F15', S(90), S(64), C.dim, 0, 1)
	end
	local x = fr:Add('DButton')
	x:SetText('')
	x:SetSize(S(42), S(42))
	x:SetPos(W - S(68), S(26))
	x.DoClick = function() fr:Remove() end
	x.Paint = function(s, w, h)
		box(S(10), 0, 0, w, h, mix(hv(s, s:IsHovered()), C.card, C.red))
		draw.SimpleText('✕', 'as.B17', w / 2, h / 2, C.white, 1, 1)
	end

	-- период
	local tx = S(28)
	for i, m in ipairs(MODES) do
		local b = fr:Add('DButton')
		b:SetText('')
		b:SetSize(S(110), S(40))
		b:SetPos(tx, S(96))
		tx = tx + S(120)
		b.DoClick = function() st.mode = i build() end
		b.Paint = function(s, w, h)
			box(S(10), 0, 0, w, h, st.mode == i and C.red or mix(hv(s, s:IsHovered()), C.card, C.card2))
			draw.SimpleText(m[1], 'as.B15', w / 2, h / 2, C.white, 1, 1)
		end
	end
	-- выбор дня (только в режиме «День»)
	local dp = fr:Add('EditablePanel')
	dp:SetPos(tx + S(10), S(96))
	dp:SetSize(S(250), S(40))
	dp.Paint = function(_, w, h)
		box(S(10), 0, 0, w, h, C.card)
		local day = shift(st.today, -st.back)
		local txt = nice(day)
		if st.mode == 1 then
			if st.back == 0 then txt = 'Сегодня, ' .. txt elseif st.back == 1 then txt = 'Вчера, ' .. txt end
		else
			txt = nice(shift(st.today, -MODES[st.mode][2] + 1)) .. ' — ' .. nice(st.today)
		end
		draw.SimpleText(txt, 'as.B15', w / 2, h / 2, C.white, 1, 1)
	end
	for i, sgn in ipairs({1, -1}) do
		local b = dp:Add('DButton')
		b:SetText('')
		b:SetSize(S(40), S(40))
		b:SetPos(i == 1 and 0 or S(210), 0)
		b.DoClick = function()
			st.back = math.Clamp(st.back + sgn, 0, A.Days - 1)
			build()
		end
		b.Think = function(s) s:SetVisible(st.mode == 1) end
		b.Paint = function(s, w, h)
			draw.SimpleText(i == 1 and '◀' or '▶', 'as.F15', w / 2, h / 2, s:IsHovered() and C.white or C.dim, 1, 1)
		end
	end
	dp.Think = function(s) for _, c in ipairs(s:GetChildren()) do c:SetVisible(st.mode == 1) end end

	local PW = S(400)
	local LW = W - PW - S(80)
	local e = fr:Add('DTextEntry')
	e:SetPos(S(28) + LW - S(260), S(96))
	e:SetSize(S(248), S(40))
	e:SetFont('as.F15')
	e:SetUpdateOnType(true)
	e.OnValueChange = function() build() end
	e.Paint = function(s, w, h)
		box(S(10), 0, 0, w, h, C.card)
		if s:GetValue() == '' and not s:HasFocus() then draw.SimpleText('Ник или SteamID', 'as.F15', S(12), h / 2, C.dim, 0, 1) end
		s:DrawTextEntryText(C.white, C.red, C.white)
	end
	fr.Search = e

	-- заголовки столбцов (нажатие — сортировка)
	local hd = fr:Add('EditablePanel')
	hd:SetPos(S(28), S(148))
	hd:SetSize(LW, S(30))
	hd.Paint = function(_, w, h) draw.SimpleText('Администратор', 'as.F13', S(70), h / 2, C.dim, 0, 1) end
	local cx = S(300)
	for _, c in ipairs(COLS) do
		local b = hd:Add('DButton')
		b:SetText('')
		b:SetPos(cx, 0)
		b:SetSize(c[2], S(30))
		cx = cx + c[2]
		b.Paint = function(s, w, h)
			local on = c[4] and st.sort == c[4]
			draw.SimpleText(c[1] .. (on and ' ▼' or ''), 'as.F13', 0, h / 2, (on or (c[4] and s:IsHovered())) and C.white or C.dim, 0, 1)
		end
		b.DoClick = function() if c[4] then st.sort = c[4] build() end end
	end

	local sc = fr:Add('DScrollPanel')
	sc:SetPos(S(28), S(182))
	sc:SetSize(LW, H - S(210))
	sc.PaintOver = function(_, w, h) if fr.Empty then draw.SimpleText('Никого не найдено', 'as.F20', w / 2, h / 2, C.dim, 1, 1) end end
	local bar = sc:GetVBar()
	bar:SetWide(S(6))
	bar:SetHideButtons(true)
	bar.Paint = function(_, w, h) box(S(3), 0, 0, w, h, C.side) end
	bar.btnGrip.Paint = function(_, w, h) box(S(3), 0, 0, w, h, C.red) end
	fr.Scroll = sc

	-- справа: подробности по дням
	local side = fr:Add('EditablePanel')
	side:SetPos(W - PW - S(28), S(96))
	side:SetSize(PW, H - S(124))
	side.Paint = function(_, w, h)
		box(S(16), 0, 0, w, h, C.side)
		local a = st.sel
		if not a then
			ico('users', w / 2 - S(28), h / 2 - S(70), S(56), Color(255, 255, 255, 30))
			draw.SimpleText('Выберите администратора', 'as.B17', w / 2, h / 2 + S(10), C.dim, 1, 1)
			draw.SimpleText('здесь появятся его дни', 'as.F13', w / 2, h / 2 + S(34), Color(255, 255, 255, 80), 1, 1)
			return
		end
		draw.SimpleText(fit(a.name, 'as.B20', w - S(44)), 'as.B20', S(22), S(30), C.white, 0, 1)
		draw.SimpleText((A.Ranks[a.rank] or '?') .. '   ·   ' .. a.steam, 'as.F13', S(22), S(54), C.dim, 0, 1)
		draw.SimpleText(a.now and 'Сейчас на сервере' or ('Был ' .. (a.last > 0 and os.date('%d.%m.%Y %H:%M', a.last) or 'давно')), 'as.F13', S(22), S(76), a.now and C.green or C.dim, 0, 1)
		draw.SimpleText('Всего на сервере за всё время: ' .. dur(a.total), 'as.F13', S(22), S(96), C.dim, 0, 1)
		box(0, S(22), S(116), w - S(44), 1, C.line)
	end
	local days = side:Add('DScrollPanel')
	days:SetPos(S(22), S(126))
	days:SetSize(PW - S(36), side:GetTall() - S(140))
	local b2 = days:GetVBar()
	b2:SetWide(S(5))
	b2:SetHideButtons(true)
	b2.Paint = function() end
	b2.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, C.card2) end
	fr.ShowSide = function()
		days:Clear()
		local a = st.sel
		if not a then return end
		local max = 3600
		for _, d in pairs(a.d) do max = math.max(max, d[1]) end
		for i = 0, A.Days - 1 do
			local key = shift(st.today, -i)
			local d = a.d[key] or {0, 0, 0, 0, 0, 0, 0}
			local p = days:Add('EditablePanel')
			p:Dock(TOP)
			p:DockMargin(0, 0, S(8), S(6))
			p:SetTall(S(58))
			p.Paint = function(_, w, h)
				box(S(10), 0, 0, w, h, C.card)
				local zero = d[1] == 0 and d[3] == 0 and d[4] == 0 and d[5] == 0
				draw.SimpleText(i == 0 and 'Сегодня' or nice(key), 'as.B15', S(12), S(18), zero and C.dim or C.white, 0, 1)
				draw.SimpleText(dur(d[1]), 'as.B15', w - S(12), S(18), zero and C.dim or C.white, 2, 1)
				draw.SimpleText('разобрал ' .. d[4] .. ' · принял ' .. d[3] .. ' · отклонил ' .. d[5] .. (d[7] > 0 and (' · ★ ' .. rateText(d)) or ''), 'as.F13', S(12), S(38), zero and Color(255, 255, 255, 60) or C.dim, 0, 1)
				box(S(2), S(12), h - S(7), w - S(24), S(3), C.card2)
				if d[1] > 0 then box(S(2), S(12), h - S(7), math.max(S(4), (w - S(24)) * d[1] / max), S(3), C.green) end
			end
		end
	end
	build()
end

net.Receive('ba.AdminStats', function()
	local n = net.ReadUInt(32)
	local json = util.Decompress(net.ReadData(n) or '')
	st.data = json and util.JSONToTable(json, false, true) or {}
	st.today = net.ReadString()
	for _, a in ipairs(st.data) do a.sid = tostring(a.sid) end
	open()
end)

