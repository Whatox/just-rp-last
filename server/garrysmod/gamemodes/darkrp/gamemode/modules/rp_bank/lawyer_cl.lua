-- "gamemodes\\darkrp\\gamemode\\modules\\rp_bank\\lawyer_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Адвокат: меню в C-меню — уровень, статистика, таблица уровней и освобождение заключённых из КПЗ
rp.kpz = rp.kpz or {}
local K = rp.kpz

local function freed() return LocalPlayer():GetNetVar('LawyerFreed') or 0 end

function K.OpenMenu()
    local U = rp.cui
    if not U or not K.Levels then return end
    local s, C = U.s, U.col
    local L = K.Levels
    local W = s(760)
    local listH = s(250)
    local H = s(100) + s(118) + s(14) + s(2 * 46 + 8) + s(14) + s(36) + listH + s(28)
    local f = U.frame('Адвокат', 'Уровень, статистика и освобождение заключённых из КПЗ', W, H)
    local y = s(100)

    -- шапка: уровень и прогресс
    local head = f:Add('DPanel')
    head:SetPos(s(28), y)
    head:SetSize(W - s(56), s(118))
    head.Paint = function(_, w, h)
        local n = freed()
        local lvl = K.LevelFor(n)
        local cur, nxt = L[lvl], L[lvl + 1]
        U.RNDX.Draw(10, 0, 0, w, h, C.base)
        U.RNDX.Draw(2, 0, s(16), s(3), h - s(32), C.red)
        draw.SimpleText('Уровень ' .. lvl .. ' / ' .. #L, 'MKfont.26', s(20), s(28), color_white, 0, 1)
        draw.SimpleText('Освобождено: ' .. n .. ' чел.   ·   Шанс успеха: ' .. cur.chance .. '%   ·   Лимит услуги: ' .. U.money(cur.limit), 'MKfont.16', s(20), s(60), C.dim, 0, 1)
        local bx, bw, by = s(20), w - s(40), s(84)
        U.RNDX.Draw(4, bx, by, bw, s(10), Color(255, 255, 255, 18))
        if nxt then
            local frac = (n - cur.need) / math.max(nxt.need - cur.need, 1)
            U.RNDX.Draw(4, bx, by, bw * math.Clamp(frac, 0, 1), s(10), C.red)
            draw.SimpleText('До ' .. (lvl + 1) .. ' уровня: ещё ' .. (nxt.need - n) .. ' чел. (шанс станет ' .. nxt.chance .. '%, лимит ' .. U.money(nxt.limit) .. ')', 'MKfont.14', bx, by + s(22), C.dim, 0, 1)
        else
            U.RNDX.Draw(4, bx, by, bw, s(10), C.green)
            draw.SimpleText('Максимальный уровень', 'MKfont.14', bx, by + s(22), C.green, 0, 1)
        end
    end
    y = y + s(118) + s(14)

    -- таблица уровней 5×2
    local cols, gap = 5, s(8)
    local cw = (W - s(56) - gap * (cols - 1)) / cols
    for i, l in ipairs(L) do
        local c = f:Add('DPanel')
        c:SetPos(s(28) + ((i - 1) % cols) * (cw + gap), y + math.floor((i - 1) / cols) * s(54))
        c:SetSize(cw, s(46))
        c.Paint = function(_, w, h)
            local lvl = K.LevelFor(freed())
            local me = i == lvl
            U.RNDX.Draw(8, 0, 0, w, h, me and Color(46, 20, 20, 230) or C.base)
            if me then U.RNDX.DrawOutlined(8, 0, 0, w, h, C.red, 1) end
            draw.SimpleText('Ур. ' .. i .. ' · от ' .. l.need .. ' чел.', 'MKfont.14', w / 2, s(14), i <= lvl and color_white or C.dim, 1, 1)
            draw.SimpleText(l.chance .. '% · ' .. U.money(l.limit), 'MKfont.14', w / 2, s(32), i <= lvl and C.green or C.dim, 1, 1)
        end
    end
    y = y + s(2 * 46 + 8) + s(14)

    local ty = y
    f.PaintExtra = function(_, w)
        draw.SimpleText('Заключённые в КПЗ', 'MKfont.20', s(28), ty + s(16), color_white, 0, 1)
        draw.SimpleText('Подойдите к камере лицом к лицу и предложите цену', 'MKfont.14', w - s(28), ty + s(16), C.dim, 2, 1)
    end
    y = y + s(36)

    local scroll = f:Add('DScrollPanel')
    scroll:SetPos(s(28), y)
    scroll:SetSize(W - s(56), listH)
    local vb = scroll:GetVBar()
    vb:SetWide(s(4))
    vb.Paint = function() end
    vb.btnUp.Paint = function() end
    vb.btnDown.Paint = function() end
    vb.btnGrip.Paint = function(_, pw, ph) U.RNDX.Draw(2, 0, 0, pw, ph, Color(255, 255, 255, 40)) end

    local lp = LocalPlayer()
    local list = {}
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and p:GetNetVar('InKPZ') then list[#list + 1] = p end
    end
    if #list == 0 then
        local e = scroll:Add('DPanel')
        e:Dock(TOP)
        e:SetTall(s(64))
        e.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            draw.SimpleText('Сейчас в КПЗ никого нет', 'MKfont.16', w / 2, h / 2, C.dim, 1, 1)
        end
        return
    end

    for _, p in ipairs(list) do
        local row = scroll:Add('DPanel')
        row:Dock(TOP)
        row:DockMargin(0, 0, s(6), s(8))
        row:SetTall(s(60))
        local function near() return IsValid(p) and lp:GetPos():DistToSqr(p:GetPos()) <= K.FaceDist ^ 2 end
        row.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            if not IsValid(p) then return end
            draw.SimpleText(p:Name(), 'MKfont.18', s(16), h / 2 - s(10), color_white, 0, 1)
            local ok = near()
            local status = not p:GetNetVar('InKPZ') and 'уже не в КПЗ' or (ok and 'рядом — можно предложить' or ('далеко: ' .. math.floor(lp:GetPos():Distance(p:GetPos()) / 52.5) .. ' м, подойдите к камере'))
            draw.SimpleText(status, 'MKfont.14', s(16), h / 2 + s(12), ok and C.green or C.red, 0, 1)
        end
        local lvlLimit = L[K.LevelFor(freed())].limit
        local e = U.entry(row, 'Цена до ' .. U.money(lvlLimit), true)
        e:SetSize(s(170), s(40))
        e:SetPos(W - s(56) - s(6) - s(16) - s(160) - s(10) - s(170), s(10))
        local b = U.button(row, 'Предложить', function() return IsValid(p) and near() and p:GetNetVar('InKPZ') end, function()
            local price = math.floor(tonumber(e:GetValue()) or 0)
            if price < 1 then return notification.AddLegacy('Укажите цену услуги', 1, 4) end
            net.Start('rp.lawyer.Offer') net.WriteEntity(p) net.WriteUInt(math.min(price, 4294967295), 32) net.SendToServer()
        end, C.red, 'MKfont.16')
        b:SetSize(s(160), s(40))
        b:SetPos(W - s(56) - s(6) - s(16) - s(160), s(10))
    end
end
