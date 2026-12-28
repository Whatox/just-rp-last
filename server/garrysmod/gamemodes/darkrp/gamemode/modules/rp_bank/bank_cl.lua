-- "gamemodes\\darkrp\\gamemode\\modules\\rp_bank\\bank_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Банкир: выдача кредитов из C-меню (без команды /credit), все условия расписаны в окне
rp.loans = rp.loans or {}
local B = rp.loans

function B.OpenBankerMenu()
    local U = rp.cui
    if not U or not B.cfg then return end
    local s, C = U.s, U.col
    local cfg = B.cfg
    local W = s(760)
    local listH = s(230)
    local H = s(100) + s(196) + s(14) + s(50) + s(40) + s(36) + listH + s(28)
    local f = U.frame('Выдача кредитов', 'Кредит выдаётся только лицом к лицу — подойдите к клиенту', W, H)
    local y = s(100)

    -- условия
    local rules = {
        {'Сумма кредита', U.money(cfg.Min) .. ' — ' .. U.money(cfg.Max)},
        {'Условие', 'на счету клиента не меньше ' .. math.floor(cfg.NeedPercent * 100) .. '% суммы'},
        {'Срок', 'от ' .. cfg.MinMinutes .. ' мин, +' .. cfg.MinutesPer10k .. ' мин за каждые ' .. U.money(10000)},
        {'Возврат', 'спишется сам по сроку; досрочно — у NPC «Кредитный отдел»'},
        {'Один кредит', 'пока клиент не погасил долг, новый не выдать'},
        {'Ваша награда', U.money(cfg.RewardMin) .. ' — ' .. U.money(cfg.RewardMax) .. ' за каждый кредит'},
        {'Сколько выдавать', cfg.Cooldown > 0 and ('пауза между выдачами ' .. math.ceil(cfg.Cooldown / 60) .. ' мин') or 'без ограничений, хоть подряд'},
    }
    local info = f:Add('DPanel')
    info:SetPos(s(28), y)
    info:SetSize(W - s(56), s(196))
    info.Paint = function(_, w, h)
        U.RNDX.Draw(10, 0, 0, w, h, C.base)
        U.RNDX.Draw(2, 0, s(16), s(3), h - s(32), C.red)
        for i, r in ipairs(rules) do
            local ry = s(14) + (i - 1) * s(25) + s(12)
            draw.SimpleText(r[1], 'MKfont.15', s(20), ry, C.dim, 0, 1)
            draw.SimpleText(r[2], 'MKfont.15', s(170), ry, color_white, 0, 1)
        end
    end
    y = y + s(196) + s(14)

    -- сумма
    local e = U.entry(f, 'Сумма кредита, например 100000', true)
    e:SetPos(s(28), y)
    e:SetSize(W - s(56), s(50))
    local function amount() return math.floor(tonumber(e:GetValue()) or 0) end
    local function amountOk() local a = amount() return a >= cfg.Min and a <= cfg.Max end
    local cy = y + s(50) + s(20)
    y = y + s(50) + s(40)

    local ty = y
    f.PaintExtra = function(_, w)
        local a = amount()
        local cd = LocalPlayer():GetNWFloat('rp_loan_cd', 0) - CurTime()
        local t
        if a <= 0 then t = 'Введите сумму, чтобы увидеть срок и условие'
        elseif not amountOk() then t = 'Сумма должна быть от ' .. U.money(cfg.Min) .. ' до ' .. U.money(cfg.Max)
        else t = 'Срок: ' .. B.FmtDuration(B.Minutes(a)) .. '   ·   у клиента на счету должно быть от ' .. U.money(math.ceil(a * cfg.NeedPercent)) end
        draw.SimpleText(t, 'MKfont.15', s(28), cy, amountOk() and C.green or C.dim, 0, 1)
        if cd > 0 then draw.SimpleText('Следующий кредит через ' .. U.time(cd), 'MKfont.15', w - s(28), cy, C.red, 2, 1) end
        draw.SimpleText('Игроки рядом', 'MKfont.20', s(28), ty + s(16), color_white, 0, 1)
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
        if p ~= lp and p:GetPos():DistToSqr(lp:GetPos()) <= (B.FaceDist * 4) ^ 2 then list[#list + 1] = p end
    end
    table.sort(list, function(a, b) return a:GetPos():DistToSqr(lp:GetPos()) < b:GetPos():DistToSqr(lp:GetPos()) end)
    if #list == 0 then
        local em = scroll:Add('DPanel')
        em:Dock(TOP)
        em:SetTall(s(64))
        em.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            draw.SimpleText('Рядом никого нет — клиент должен стоять перед вами', 'MKfont.16', w / 2, h / 2, C.dim, 1, 1)
        end
        return
    end

    for _, p in ipairs(list) do
        local row = scroll:Add('DPanel')
        row:Dock(TOP)
        row:DockMargin(0, 0, s(6), s(8))
        row:SetTall(s(60))
        local function near() return IsValid(p) and lp:GetPos():DistToSqr(p:GetPos()) <= B.FaceDist ^ 2 end
        row.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            if not IsValid(p) then return end
            draw.SimpleText(p:Name(), 'MKfont.18', s(16), h / 2 - s(10), color_white, 0, 1)
            local ok = near()
            draw.SimpleText(ok and 'рядом — можно предложить' or 'подойдите ближе', 'MKfont.14', s(16), h / 2 + s(12), ok and C.green or C.red, 0, 1)
        end
        local b = U.button(row, 'Предложить кредит', function()
            return near() and amountOk() and LocalPlayer():GetNWFloat('rp_loan_cd', 0) <= CurTime()
        end, function()
            net.Start('rp.loans.Offer') net.WriteEntity(p) net.WriteUInt(amount(), 32) net.SendToServer()
        end, C.red, 'MKfont.16')
        b:SetSize(s(200), s(40))
        b:SetPos(W - s(56) - s(6) - s(16) - s(200), s(10))
    end
end
