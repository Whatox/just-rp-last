-- "gamemodes\\darkrp\\gamemode\\modules\\rp_economy\\economy_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Экономика города (клиент): окно вопроса мэру
rp.economy = rp.economy or {}
local E = rp.economy

function E.RequestQuestion()
    net.Start('rp.heist.Act') net.WriteUInt(3, 3) net.SendToServer()
end

local function wrap(text, font, maxw)
    surface.SetFont(font)
    local lines, line = {}, ''
    for word in string.gmatch(text, '%S+') do
        local t = line == '' and word or (line .. ' ' .. word)
        if surface.GetTextSize(t) > maxw and line ~= '' then
            lines[#lines + 1] = line
            line = word
        else
            line = t
        end
    end
    if line ~= '' then lines[#lines + 1] = line end
    return lines
end

net.Receive('rp.econ.Question', function()
    local id = net.ReadUInt(8)
    local time = net.ReadUInt(8)
    local Q = E.Questions[id]
    if not Q then return end
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(620)
    local ends = RealTime() + time
    local lines = wrap(Q.q, 'MKfont.20', W - s(56) - s(32))
    local qh = s(30) + #lines * s(28)
    local f = U.frame('Экономика города', function()
        return 'Ответьте верно: казна +' .. U.money(E.Reward()) .. ', экономика +' .. E.Right .. '%. Ошибка: экономика −' .. E.Wrong .. '%'
    end, W, s(100) + qh + s(20) + #Q.a * s(60) + s(70))

    local qp = f:Add('DPanel')
    qp:SetPos(s(28), s(100))
    qp:SetSize(W - s(56), qh)
    qp.Paint = function(_, w, h)
        U.RNDX.Draw(8, 0, 0, w, h, C.base)
        U.RNDX.Draw(2, 0, s(12), s(3), h - s(24), C.red)
        for i, l in ipairs(lines) do
            draw.SimpleText(l, 'MKfont.20', s(16), s(15) + (i - 1) * s(28) + s(14), color_white, 0, 1)
        end
    end

    -- варианты в случайном порядке
    local order = {}
    for i = 1, #Q.a do order[i] = i end
    for i = #order, 2, -1 do local j = math.random(i) order[i], order[j] = order[j], order[i] end

    local done = false
    local y = s(100) + qh + s(20)
    for n, i in ipairs(order) do
        local b = U.button(f, n .. '.  ' .. Q.a[i], function() return not done and RealTime() < ends end, function()
            done = true
            net.Start('rp.econ.Answer') net.WriteUInt(id, 8) net.WriteUInt(i, 3) net.SendToServer()
            U.close()
        end, C.red)
        b:SetPos(s(28), y)
        b:SetSize(W - s(56), s(50))
        y = y + s(60)
    end

    f.PaintExtra = function(_, w, h)
        local left = ends - RealTime()
        local bw = w - s(56)
        U.RNDX.Draw(4, s(28), h - s(40), bw, s(8), Color(255, 255, 255, 18))
        U.RNDX.Draw(4, s(28), h - s(40), bw * math.Clamp(left / time, 0, 1), s(8), left < 10 and C.red or C.green)
        draw.SimpleText(left > 0 and ('Осталось ' .. math.ceil(left) .. ' сек.') or 'Время вышло', 'MKfont.14', w / 2, h - s(18), C.dim, 1, 1)
        if left <= 0 and not done then
            done = true
            net.Start('rp.econ.Answer') net.WriteUInt(id, 8) net.WriteUInt(0, 3) net.SendToServer()
        end
    end
end)

-- окно экономики для мэра (C-меню → «Управление городом» → «Экономика города»)
function E.OpenMenu()
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(560)
    local f = U.frame('Экономика города', 'От уровня экономики зависят зарплаты всех игроков.', W, s(100) + s(200) + s(90))
    local y = s(100)
    local function row(label, fn, colfn)
        local r = f:Add('DPanel')
        r:SetPos(s(28), y)
        r:SetSize(W - s(56), s(44))
        r.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            draw.SimpleText(label, 'MKfont.16', s(16), h / 2, C.dim, 0, 1)
            draw.SimpleText(fn(), 'MKfont.18', w - s(16), h / 2, colfn and colfn() or color_white, 2, 1)
        end
        y = y + s(50)
    end
    row('Экономика', function() return E.Level() .. '%  ·  ' .. E.State() end, function()
        local l = E.Level() return l >= 60 and C.green or (l < 40 and C.red or color_white)
    end)
    row('Зарплаты', function() return '×' .. string.format('%.2f', E.SalaryMult()) end)
    row('В казну за верный ответ', function() return U.money(E.Reward()) end, function() return C.green end)
    row('Следующий вопрос', function()
        local cd = E.CooldownLeft()
        return cd > 0 and (math.ceil(cd) .. ' сек.') or 'доступен'
    end, function() return E.CooldownLeft() > 0 and C.dim or C.green end)
    local b = U.button(f, 'Ответить на вопрос', function() return LocalPlayer():IsMayor() and E.CooldownLeft() <= 0 end, function()
        net.Start('rp.econ.Ask') net.SendToServer()
    end, C.red)
    b:SetPos(s(28), f:GetTall() - s(28) - s(50))
    b:SetSize(W - s(56), s(50))
end