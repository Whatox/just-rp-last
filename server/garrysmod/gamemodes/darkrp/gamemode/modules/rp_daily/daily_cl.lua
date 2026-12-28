-- "gamemodes\\darkrp\\gamemode\\modules\\rp_daily\\daily_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ежедневные бонусы (клиент)
rp.daily = rp.daily or {}
local D = rp.daily

function D.OpenMenu()
    net.Start('rp.daily.Open') net.SendToServer()
end

net.Receive('rp.daily.Open', function()
    local streak = net.ReadUInt(4)
    local can = net.ReadBool()
    local left = net.ReadUInt(17)
    local opened = RealTime()
    local U = rp.cui
    local s, C = U.s, U.col
    local n = #D.Rewards
    local tile, gap = s(112), s(10)
    local W = s(56) + tile * n + gap * (n - 1)

    local f = U.frame('Ежедневный бонус', 'Заходите каждый день: пропуск дня сбрасывает серию', W, s(400))
    for i, sum in ipairs(D.Rewards) do
        local p = f:Add('DPanel')
        p:SetPos(s(28) + (i - 1) * (tile + gap), s(108))
        p:SetSize(tile, s(150))
        local got = i <= streak
        local now = can and i == streak + 1
        p.Paint = function(_, w, h)
            U.RNDX.Draw(10, 0, 0, w, h, now and Color(46, 20, 20, 230) or C.base)
            U.RNDX.DrawOutlined(10, 0, 0, w, h, now and C.red or Color(255, 255, 255, got and 40 or 18), now and 2 or 1)
            draw.SimpleText('День ' .. i, 'MKfont.16', w / 2, s(24), C.dim, 1, 1)
            draw.SimpleText(U.money(sum), i == n and 'MKfont.20' or 'MKfont.18', w / 2, h / 2 + s(2), got and C.green or color_white, 1, 1)
            local st = got and 'получено' or (now and 'сегодня' or '—')
            draw.SimpleText(st, 'MKfont.15', w / 2, h - s(24), got and C.green or (now and C.red or C.dim), 1, 1)
        end
    end

    f.PaintExtra = function(_, w, h)
        local t = can and ('Сегодня: день ' .. (streak + 1)) or ('Следующий бонус через ' .. U.time(left - (RealTime() - opened)))
        draw.SimpleText(t, 'MKfont.18', w / 2, s(290), color_white, 1, 1)
    end

    local b = U.button(f, can and ('Забрать ' .. U.money(D.Rewards[streak + 1])) or 'Уже получено сегодня', function() return can end, function()
        net.Start('rp.daily.Claim') net.SendToServer()
    end, C.red)
    b:SetPos(s(28), f:GetTall() - s(28) - s(50))
    b:SetSize(W - s(56), s(50))
end)
