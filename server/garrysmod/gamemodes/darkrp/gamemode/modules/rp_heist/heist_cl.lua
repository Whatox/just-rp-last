-- "gamemodes\\darkrp\\gamemode\\modules\\rp_heist\\heist_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ограбление банка и кража казны мэром (клиент)
rp.heist = rp.heist or {}
local H = rp.heist

net.Receive('rp.heist.Menu', function()
    local vault = net.ReadEntity()
    local d = net.ReadTable() or {}
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(600)

    local E = rp.economy
    local f = U.frame('Хранилище мэрии', 'Сейф с деньгами и городской казной', W, s(d.isMayor and 720 or 550))
    local y = s(100)
    y = U.row(f, y, 'Состояние', function()
        if H.Active() then return 'идёт ограбление — ' .. U.time(GetGlobalFloat('rp_heist_end', 0) - CurTime()) end
        local cd = H.CooldownLeft()
        return cd > 0 and ('восстанавливается — ' .. U.time(cd)) or 'закрыто'
    end, function() return H.Active() and C.red or (H.CooldownLeft() > 0 and C.yellow or C.green) end)
    y = U.row(f, y, 'Полиция онлайн', d.police .. ' / нужно ' .. H.PoliceMin, d.police >= H.PoliceMin and C.green or C.red)
    y = U.row(f, y, 'Казна города', U.money(d.kazna))
    y = U.row(f, y, 'Возможная добыча', U.money(math.min(H.BaseLoot + math.floor(d.kazna * H.TreasuryPct), H.MaxLoot)), C.green)
    y = U.row(f, y, 'Время взлома', H.Time .. ' сек., не отходите от сейфа')
    if E then
        y = U.row(f, y, 'Экономика города', function() return E.Level() .. '% — ' .. E.State() .. ', зарплаты ×' .. string.format('%.2f', E.SalaryMult()) end,
            function() return E.Level() >= 50 and C.green or (E.Level() >= 25 and C.yellow or C.red) end)
    end

    local by = f:GetTall() - s(28) - s(50)
    if d.isMayor then
        if E then
            local ask = U.button(f, function()
                local cd = E.CooldownLeft()
                return cd > 0 and ('Следующий вопрос через ' .. U.time(cd)) or ('Управлять экономикой (казна +' .. U.money(E.Reward()) .. ')')
            end, function() return E.CooldownLeft() <= 0 end, function()
                E.RequestQuestion()
                U.close()
            end, C.accent)
            ask:SetPos(s(28), by - s(100))
            ask:SetSize(W - s(56), s(50))
        end
        local steal = U.button(f, 'Украсть из казны (' .. math.floor(H.MayorPct * 100) .. '%' .. (H.MayorTime > 0 and (', ' .. H.MayorTime .. ' сек.') or '') .. ')',
            function() return d.kazna > 0 and not H.Active() end, function()
                net.Start('rp.heist.Act') net.WriteUInt(2, 3) net.SendToServer()
                U.close()
            end, C.red)
        steal:SetPos(s(28), by)
        steal:SetSize(W - s(56), s(50))
        f.PaintExtra = function(_, w)
            draw.SimpleText('Отвечайте на вопросы, чтобы пополнять казну. Без этого экономика падает.', 'MKfont.14', w / 2, by - s(116), C.dim, 1, 1)
            draw.SimpleText('Город узнает о краже через ' .. math.floor(H.MayorExpose / 60) .. ' мин., лояльность армии упадёт.', 'MKfont.14', w / 2, by - s(32), C.dim, 1, 1)
        end
        return
    end

    local rob = U.button(f, d.isGov and 'Госслужащие не могут грабить' or 'Начать ограбление', function()
        return not d.isGov and not H.Active() and H.CooldownLeft() <= 0 and d.police >= H.PoliceMin
    end, function()
        net.Start('rp.heist.Act') net.WriteUInt(1, 3) net.SendToServer()
        U.close()
    end, C.red)
    rob:SetPos(s(28), by)
    rob:SetSize(W - s(56), s(50))
end)

hook.Add('HUDPaint', 'rp.heist.Progress', function()
    local U = rp.cui
    if not U then return end
    local lp = LocalPlayer()

    local se = lp:GetNWFloat('rp_steal_end', 0)
    if se > CurTime() then
        U.progress('Кража из казны', 1 - (se - CurTime()) / H.MayorTime, U.time(se - CurTime()))
        return
    end

    if not H.Active() then return end
    local robber = GetGlobalEntity('rp_heist_robber')
    local left = GetGlobalFloat('rp_heist_end', 0) - CurTime()
    -- прогресс видит только сам грабитель; остальным плашка не показывается
    if robber == lp then
        U.progress('Взлом хранилища', 1 - left / H.Time, U.time(left))
    end
end)
