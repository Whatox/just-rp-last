-- "addons\\eui\\lua\\eui\\modules\\gangs\\cl_areas.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--[[

Author: tochnonement
Email: tochnonement@gmail.com

27/12/2023

--]]

local currentArea
local oldArea
local alpha = 0

local font0 = eui.Font('16:SemiBold')
local font1 = eui.Font('20:SemiBold')
local fontOwner = eui.Font('16:SemiBold')
local colorGray = Color(200, 200, 200)
-- local colorLabel = Color(41, 50, 60)
local colorLabel = Color(0, 0, 0)
local colorFree = Color(189, 189, 189)
local colorTaken = Color(255, 113, 113)
local colorOur = Color(90, 255, 93)
local colorWarActive = Color(255, 149, 0)
local colorWarPrepare = Color(255, 243, 77)
local nextHelp = 0

local function printHelp()
    if (nextHelp <= CurTime() and not nw.GetGlobal('GangCurrentWar')) then
        eui.gang.ChatMessage('Для начала ', colorTaken, 'захвата', color_white, ' территории, используйте кнопку в ', colorGray, 'Контекстном меню (C)', color_white, '.')
        nextHelp = CurTime() + 180
    end
end

local wasOutside = false
timer.Create('eui.gang.AreasController', 1 / 10, 0, function()
    local client = LocalPlayer()
    if (IsValid(client)) then

        currentArea = eui.gang.GetPlayerArea(client)
        if (currentArea) then
            if (not oldArea or currentArea.id ~= oldArea.id or wasOutside) then
                currentArea.hideTime = CurTime() + 3

                oldArea = currentArea

                local owner = eui.gang.GetAreaOwner(currentArea.id)
                if (client:GetGang() and owner >= 0 and owner ~= client:GetGang() and hook.Run('CanPlayerCaptureZone', client) ~= false) then
                    printHelp()
                end
            end
            wasOutside = false
        else
            wasOutside = true
        end
    end
end)

do
    local colorHightlightGray = Color(190, 190, 190)
    local colorHightlightRed = Color(255, 127, 127)
    local colorHightlightGreen = Color(127, 191, 255)
    local colorHightlightYellow = Color(242, 255, 127)
    net.Receive('eui.gang:AreaMessage', function()
        local msgID = net.ReadUInt(4)
        local message = eui.gang.message

        if (msgID == message.AREA_WAR_PREPARE) then
            local areaID = net.ReadUInt(32)
            local areaTable = eui.gang.GetArea(areaID)

            local initiator = net.ReadEntity()
            local initiatorName = IsValid(initiator) and initiator:Name() or '<disconnected>'
            local initiatorGang = IsValid(initiator) and eui.gang.list[ (initiator:GetGang() or 0) ]
            local initiatorGangName = initiatorGang and initiatorGang.name or '<unknown>'

            local owner = eui.gang.GetAreaOwner(areaID)

            if (owner > 0) then
                local ownerGangName = eui.gang.list[owner].name

                eui.gang.ChatMessage(colorHightlightRed, initiatorGangName, ' ', colorHightlightGray, '(' .. initiatorName .. ') ', color_white, ' бросил вызов ', colorHightlightGreen,  ownerGangName, color_white, ' за зону ', colorHightlightYellow, areaTable.name)
                eui.gang.ChatMessage('Битва начнется через ', colorHightlightYellow, eui.gang.cfg.capturePrepareTime .. ' секунд')
                eui.gang.ChatMessage('Принять участие может любая банда, но помните о преступном этикете.')
            end

        elseif (msgID == message.AREA_WAR_STARTED) then
            local areaID = net.ReadUInt(32)
            local areaTable = eui.gang.GetArea(areaID)

            eui.gang.ChatMessage('Началась битва за ', colorHightlightYellow, areaTable.name, color_white, ', она завершится через ', colorHightlightYellow, eui.gang.cfg.captureGameTime .. ' секунд')
            eui.gang.ChatMessage('Победит банда, число участников которой, будет находиться в наибольшем количестве на момент завершения битвы.')
        elseif (msgID == message.AREA_WAR_END) then
            local areaID = net.ReadUInt(32)
            local newOwnerID = net.ReadUInt(16)
            local areaTable = eui.gang.GetArea(areaID)

            if (newOwnerID == 0) then
                eui.gang.ChatMessage('Битва завершилась, ', colorHightlightYellow, areaTable.name, color_white, ' теперь принадлежит никому.')
            else
                local ownerGangName = eui.gang.list[newOwnerID].name

                eui.gang.ChatMessage('Битва завершилась, ', colorHightlightYellow, areaTable.name, color_white, ' теперь принадлежит ', colorHightlightGreen, ownerGangName, color_white, '.')
            end
        elseif (msgID == message.AREA_FREE_CLAIMED) then
            local areaID = net.ReadUInt(32)
            local areaTable = eui.gang.GetArea(areaID)

            local initiator = net.ReadEntity()
            local initiatorName = IsValid(initiator) and initiator:Name() or '<disconnected>'
            local initiatorGang = IsValid(initiator) and eui.gang.list[ (initiator:GetGang() or 0) ]
            local initiatorGangName = initiatorGang and initiatorGang.name or '<unknown>'

            eui.gang.ChatMessage(
                colorHightlightGreen, initiatorGangName,
                colorHightlightGray, ' (' .. initiatorName .. ') ',
                color_white, 'присвоили себе ничейную территорию ', colorHightlightYellow, areaTable.name
            )

        end
    end)
end

-- ===== плашка захвата: сколько осталось и кто побеждает =====
-- 07.12: редизайн — тёмная панель с цветной полосой состояния, иконки Flaticon (FlatIcons из ui_hud),
-- таймер с полосой оставшегося времени (последние 10 с мигает красным), строки банд с полосами численности.
local fontWarCap  = eui.Font('14:SemiBold')
local fontWarArea = eui.Font('22:Bold')
local fontWarTime = eui.Font('26:Bold')
local fontWarS    = eui.Font('16:SemiBold')
local colWarBg    = Color(14, 16, 21, 228)
local colWarRow   = Color(255, 255, 255, 10)
local colWarTrack = Color(255, 255, 255, 18)
local colWarDim   = Color(150, 156, 166)
local colWarRed   = Color(255, 82, 82)
local function gangName(id)
    local g = eui.gang.list and eui.gang.list[id]
    return g and g.name or ('Организация #' .. tostring(id))
end
local function icon(name, x, y, size, col)
    if FlatIcons and FlatIcons.Draw and FlatIcons.Draw(name, x, y, size, col) then return end
    draw.RoundedBox(size * .5, x + size * .2, y + size * .2, size * .6, size * .6, col) -- запасной кружок
end
local function fitText(text, font, maxW)
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxW then return text end
    while #text > 1 and surface.GetTextSize(text .. '…') > maxW do
        local last = utf8.offset(text, -1)
        if not last or last <= 1 then break end
        text = string.sub(text, 1, last - 1)
    end
    return text .. '…'
end

hook.Add('HUDPaint', 'eui.gang.WarHUD', function()
    local war = nw.GetGlobal('GangCurrentWar')
    if not war or not war.areaID or not (war.active or war.prepare) then return end
    local myGang = LocalPlayer():GetGang()
    if not myGang then return end
    local ownerGang = war.defender or eui.gang.GetAreaOwner(war.areaID)
    if myGang ~= war.attacker and myGang ~= ownerGang then return end
    local area = eui.gang.GetArea(war.areaID)
    if not area then return end

    local S = eui.ScaleTall
    local leftF = math.max(0, (war.endsAt or 0) - CurTime())
    local left = math.ceil(leftF)
    local timeStr = string.format('%d:%02d', math.floor(left / 60), left % 60)
    local total = war.active and (eui.gang.cfg.captureGameTime or 1) or (eui.gang.cfg.capturePrepareTime or 1)
    local frac = math.Clamp(leftF / math.max(total, 1), 0, 1)
    local stateCol = war.active and colorWarActive or colorWarPrepare
    local urgent = left <= 10
    local timeCol = urgent and ((math.floor(CurTime() * 4) % 2 == 0) and colWarRed or color_white) or color_white

    -- счёт: по убыванию, при равенстве — у владельца зоны (так решает сервер)
    local owner = eui.gang.GetAreaOwner(war.areaID)
    local list, maxN = {}, 1
    for id, n in pairs(war.counts or {}) do
        list[#list + 1] = {id = tonumber(id), n = n}
        maxN = math.max(maxN, n)
    end
    table.sort(list, function(a, b)
        if a.n ~= b.n then return a.n > b.n end
        if a.id == owner then return true end
        if b.id == owner then return false end
        return a.id < b.id
    end)

    local my = LocalPlayer():GetGang()
    local scrw = ScrW()
    local pad = S(14)
    local w = math.max(scrw * .22, S(380))
    local headH = S(64)
    local rows = war.active and math.min(#list, 3) or 0
    local rowH = S(30)
    local bodyH = war.active and (math.max(rows, 1) * (rowH + S(6)) + S(8)) or S(34)
    local h = headH + S(6) + bodyH
    local x, y = math.floor(scrw * .5 - w * .5), math.floor(ScrH() * .13)

    -- панель и полоса состояния слева
    draw.RoundedBox(10, x, y, w, h, colWarBg)
    draw.RoundedBoxEx(10, x, y, S(5), h, stateCol, true, false, true, false)

    -- шапка: иконка в круге, подпись, название зоны
    local ic = S(40)
    local icx, icy = x + pad + S(4), y + (headH - ic) * .5
    draw.RoundedBox(ic * .5, icx, icy, ic, ic, ColorAlpha(stateCol, 40))
    icon(war.active and 'flag' or 'clock', icx + ic * .2, icy + ic * .2, ic * .6, stateCol)

    local tx = icx + ic + S(12)
    draw.SimpleText(war.active and 'ИДЁТ ЗАХВАТ' or 'ПОДГОТОВКА К ЗАХВАТУ', fontWarCap, tx, y + S(14), stateCol, 0, 0)

    -- таймер справа
    surface.SetFont(fontWarTime)
    local tw = surface.GetTextSize(timeStr)
    local tix = x + w - pad - tw
    draw.SimpleText(timeStr, fontWarTime, tix, y + headH * .5, timeCol, 0, 1)
    icon('clock', tix - S(26), y + headH * .5 - S(10), S(20), urgent and timeCol or colWarDim)

    local areaName = fitText(area.name or '?', fontWarArea, (tix - S(34)) - tx)
    draw.SimpleText(areaName, fontWarArea, tx, y + S(30), color_white, 0, 0)

    -- полоса оставшегося времени
    local bx, by, bw, bh = x + pad + S(4), y + headH, w - pad * 2 - S(4), S(4)
    draw.RoundedBox(2, bx, by, bw, bh, colWarTrack)
    if frac > 0 then draw.RoundedBox(2, bx, by, math.max(bh, bw * frac), bh, urgent and colWarRed or stateCol) end

    local yy = by + bh + S(10)
    if not war.active then
        icon('users', bx, yy + S(2), S(16), colWarDim)
        draw.SimpleText('Банды собираются у зоны — битва скоро начнётся', fontWarS, bx + S(24), yy + S(10), colWarDim, 0, 1)
        return
    end

    if #list == 0 then
        icon('users', bx, yy + (rowH - S(16)) * .5, S(16), colWarDim)
        draw.SimpleText('В зоне пока никого нет', fontWarS, bx + S(24), yy + rowH * .5, colWarDim, 0, 1)
        return
    end

    for i = 1, rows do
        local e = list[i]
        local mine = (e.id == my)
        local col = mine and colorOur or (i == 1 and colorTaken or colorGray)
        draw.RoundedBox(6, bx, yy, bw, rowH, mine and ColorAlpha(colorOur, 22) or colWarRow)
        -- полоса численности
        draw.RoundedBox(6, bx, yy, math.max(S(12), bw * (e.n / maxN)), rowH, ColorAlpha(col, 30))

        local ix = bx + S(8)
        if i == 1 then
            icon('crown', ix, yy + (rowH - S(18)) * .5, S(18), Color(255, 205, 64))
        else
            draw.SimpleText(tostring(i), fontWarS, ix + S(9), yy + rowH * .5, colWarDim, 1, 1)
        end

        local cnt = tostring(e.n)
        surface.SetFont(fontWarS)
        local cw = surface.GetTextSize(cnt)
        local cx = bx + bw - S(10) - cw
        draw.SimpleText(cnt, fontWarS, cx, yy + rowH * .5, color_white, 0, 1)
        icon('users', cx - S(22), yy + (rowH - S(16)) * .5, S(16), colWarDim)

        local nx = ix + S(26)
        local label = fitText(gangName(e.id) .. (mine and '  (вы)' or ''), fontWarS, (cx - S(30)) - nx)
        draw.SimpleText(label, fontWarS, nx, yy + rowH * .5, col, 0, 1)
        yy = yy + rowH + S(6)
    end
end)

hook.Add('HUDPaint', 'eui.gang.Areas', function()
    alpha = math.Approach(alpha, (currentArea and currentArea.hideTime > CurTime()) and 1 or 0, FrameTime() * 3)
    if (alpha <= 0) then return end
    if (hook.Run('CanPlayerCaptureZone', LocalPlayer()) == false) then return end

    local scrw, scrh = ScrW(), ScrH()

    local x0 = scrw * .5
    local y0 = scrh * .1

    local w = scrw * .14
    local h = scrh * .085

    local x = x0 - w * .5
    local y = y0 - h * .5

    local padding = eui.ScaleTall(10)
    local textH = eui.ScaleTall(40)

    local areaData = currentArea or oldArea
    local text1 = 'Принадлежит: '
    local text2 = 'Свободно'
    local color = colorFree
    local owner = eui.gang.GetAreaOwner(areaData.id)
    local clientGangID = LocalPlayer():GetGang() or 0

    if (owner > 0) then
        local gangData = eui.gang.list[owner]
        if (gangData and gangData.name) then
            text2 = gangData.name
            color = (owner == clientGangID and colorOur or colorTaken)
        end
    elseif (eui.gang.IsAreaBeingCaptured(areaData.id)) then
        text1 = ''
        text2 = 'Война'
        color = colorWarActive
    elseif (eui.gang.IsAreaPreparing(areaData.id)) then
        text1 = ''
        text2 = 'Подготовка к войне'
        color = colorWarPrepare
    else
        text1 = ''
    end

    surface.SetFont(fontOwner)
    local text1Width = surface.GetTextSize(text1)
    local text2Width = surface.GetTextSize(text2)
    local textTotalWidth = text1Width + text2Width

    surface.SetAlphaMultiplier(alpha)
        draw.RoundedBox(8, x, y, w, h, colorLabel)
        draw.SimpleText('ЗОНА', font0, x0, y + padding, colorGray, 1)
        draw.SimpleText(areaData.name, font1, x0, y0, color_white, 1, 1)

        draw.SimpleText(text1, fontOwner, x0 - textTotalWidth * .5, y + h - padding, colorGray, 0, 4)
        draw.SimpleText(text2, fontOwner, x0 - textTotalWidth * .5 + text1Width, y + h - padding, color, 0, 4)
    surface.SetAlphaMultiplier(1)
end)