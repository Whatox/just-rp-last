-- "gamemodes\\darkrp\\gamemode\\modules\\rp_voicebg\\voicebg_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Голосовой фон (клиент): загрузка картинок imgur и меню из C-меню
rp.voicebg = rp.voicebg or {}
local V = rp.voicebg

-- кэш материалов: url -> {mat = IMaterial|nil, state = 'load'|'ok'|'fail'}
local cache = {}
file.CreateDir('rp_vbg')

function V.GetMaterial(url)
    if not url or url == '' then return nil end
    local c = cache[url]
    if c then return c.mat end
    c = {state = 'load'}
    cache[url] = c
    local ext = string.match(url, '%.(%a+)$') or 'png'
    local fn = 'rp_vbg/' .. util.CRC(url) .. '.' .. ext
    if file.Exists(fn, 'DATA') then
        c.mat = Material('data/' .. fn, 'smooth noclamp')
        c.state = c.mat:IsError() and 'fail' or 'ok'
        if c.state == 'fail' then c.mat = nil end
        return c.mat
    end
    http.Fetch(url, function(body, size, _, code)
        if code ~= 200 or not body or #body < 32 or #body > 6 * 1024 * 1024 then c.state = 'fail' return end
        file.Write(fn, body)
        local m = Material('data/' .. fn, 'smooth noclamp')
        if m:IsError() then c.state = 'fail' return end
        c.mat, c.state = m, 'ok'
    end, function() c.state = 'fail' end)
end

function V.OpenMenu()
    net.Start('rp.vbg.Act') net.WriteUInt(0, 3) net.SendToServer()
end

net.Receive('rp.vbg.Open', function()
    local paid = net.ReadBool()
    local url = net.ReadString()
    local funds = net.ReadUInt(32)
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(620)

    local f = U.frame('Голосовой фон', 'Картинка с imgur на фоне вашей плашки, когда вы говорите в войс', W, s(paid and 520 or 470)) -- 470: две строки (266..366) + кнопка, без наложения

    -- превью плашки
    local prev = f:Add('DPanel')
    prev:SetPos(s(28), s(104))
    prev:SetSize(W - s(56), s(150))
    prev.Paint = function(_, w, h)
        U.RNDX.Draw(8, 0, 0, w, h, C.base)
        draw.SimpleText('Предпросмотр', 'MKfont.15', s(16), s(18), C.dim, 0, 1)
        if url ~= '' and V.GetMaterial(url) == nil then
            draw.SimpleText('Загрузка картинки…', 'MKfont.14', w - s(16), s(18), C.dim, 2, 1)
        end
    end
    if rp.voicehud and rp.voicehud.CreatePreview then
        local pv = rp.voicehud.CreatePreview(prev, function() return url end)
        pv:SetPos(prev:GetWide() / 2 - rp.voicehud.W() / 2, s(150) / 2 - rp.voicehud.H() / 2 + s(10))
    end

    local y = s(266)
    if not paid then
        y = U.row(f, y, 'Цена разблокировки', V.Price .. ' донат-руб.', C.yellow)
        y = U.row(f, y, 'Ваш донат-баланс', funds .. ' руб.', funds >= V.Price and C.green or C.red)
        local b = U.button(f, 'Разблокировать за ' .. V.Price .. ' руб.', function() return funds >= V.Price end, function()
            net.Start('rp.vbg.Act') net.WriteUInt(1, 3) net.SendToServer()
        end, C.red)
        b:SetPos(s(28), f:GetTall() - s(28) - s(50))
        b:SetSize(W - s(56), s(50))
        return
    end

    local e = U.entry(f, 'https://i.imgur.com/xxxxxxx.png')
    e:SetPos(s(28), y)
    e:SetSize(W - s(56), s(46))
    e:SetValue(url)
    y = y + s(54)
    f.PaintExtra = function(_, w)
        draw.SimpleText('Прямая ссылка на картинку (.png / .jpg). Лучше широкая, 3:1.', 'MKfont.14', s(28), y + s(8), C.dim, 0, 1)
    end

    local set = U.button(f, 'Сохранить фон', function() return V.Normalize(e:GetValue()) ~= nil end, function()
        net.Start('rp.vbg.Act') net.WriteUInt(2, 3) net.WriteString(e:GetValue()) net.SendToServer()
    end, C.red)
    set:SetPos(s(28), f:GetTall() - s(28) - s(50) - s(60))
    set:SetSize(W - s(56), s(50))

    local clr = U.button(f, 'Убрать картинку', function() return url ~= '' end, function()
        net.Start('rp.vbg.Act') net.WriteUInt(3, 3) net.SendToServer()
    end)
    clr:SetPos(s(28), f:GetTall() - s(28) - s(50))
    clr:SetSize(W - s(56), s(50))

    -- предпросмотр меняется по мере ввода
    e.OnChange = function(self) url = V.Normalize(self:GetValue()) or '' end
end)
