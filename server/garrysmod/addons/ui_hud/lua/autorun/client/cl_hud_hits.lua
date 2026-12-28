--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_hud_hits.lua <
    > Callstack:  <
]]

-- Наёмник: активные заказы в углу экрана — «Ник  ·  сумма  ·  расстояние»
local K = 1
local function P(v) return math.Round(v * K) end
local function fonts()
    K = math.Clamp(ScrH() / 1080, 0.6, 2) * 1.1
    surface.CreateFont('rp.hits.title', {font = 'Montserrat Semibold', size = P(15), weight = 600, extended = true})
    surface.CreateFont('rp.hits.row', {font = 'Montserrat Medium', size = P(15), weight = 500, extended = true})
end
fonts()
hook.Add('OnScreenSizeChanged', 'rp.hits.fonts', fonts)

local colBg, colRow = Color(40, 40, 40, 170), Color(40, 40, 40, 255)
local colRed, colMoney, colDim = Color(215, 20, 20), Color(110, 220, 90), Color(255, 255, 255, 170)
local UNIT_TO_M = 0.01905

hook.Add('HUDPaint', 'rp.hits', function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() or not lp.IsHitman or not lp:IsHitman() then return end

    local list = {}
    for _, p in ipairs(player.GetAll()) do
        if p ~= lp and p.HasHit and p:HasHit() then
            list[#list + 1] = {pl = p, price = p:GetHitPrice() or 0, dist = math.floor(lp:GetPos():Distance(p:GetPos()) * UNIT_TO_M)}
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)

    local rowH, gap, pad = P(30), P(4), P(5)
    local n = math.max(#list, 1)
    local w = P(330)
    local h = P(26) + n * rowH + (n - 1) * gap + pad * 2
    local x, y = ScrW() - P(10) - w, ScrH() * 0.28

    draw.RoundedBox(0, x, y, w, h, colBg)
    draw.RoundedBox(0, x, y, P(3), P(26), colRed)
    draw.SimpleText('ЗАКАЗЫ  ·  ' .. #list, 'rp.hits.title', x + P(12), y + P(13), color_white, 0, 1)

    local ry = y + P(26) + pad
    if #list == 0 then
        draw.RoundedBox(0, x + pad, ry, w - pad * 2, rowH, colRow)
        draw.SimpleText('Заказов нет', 'rp.hits.row', x + w / 2, ry + rowH / 2, colDim, 1, 1)
        return
    end
    for _, e in ipairs(list) do
        if IsValid(e.pl) then
            draw.RoundedBox(0, x + pad, ry, w - pad * 2, rowH, colRow)
            local name = e.pl:Name()
            local chars = {}
            for c in name:gmatch('[%z\1-\127\194-\244][\128-\191]*') do chars[#chars + 1] = c end
            if #chars > 18 then name = table.concat(chars, '', 1, 18) .. '…' end
            draw.SimpleText(name, 'rp.hits.row', x + pad + P(10), ry + rowH / 2, color_white, 0, 1)
            draw.SimpleText(rp.FormatMoney(e.price), 'rp.hits.row', x + w * 0.62, ry + rowH / 2, colMoney, 1, 1)
            draw.SimpleText(e.dist .. ' м', 'rp.hits.row', x + w - pad - P(10), ry + rowH / 2, colDim, 2, 1)
        end
        ry = ry + rowH + gap
    end
end)

