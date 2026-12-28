


local scrW, scrH = ScrW(), ScrH()

hook.Add('OnScreenSizeChanged', 'eui.container.Main:OnScreenSizeChanged', function(_, _, w, h)
    scrW, scrH = w, h
end)

local roundedBox = paint.roundedBoxes.roundedBox
local simpleText = draw.SimpleText
local drawOutline = paint.outlines.drawOutline

local sw, sh = eui.ScaleWide, eui.ScaleTall

local function getTime(id)
    local tbl = eui.container.containers[id]

    local hours, minutes = string.match(tbl.time, '(.*):(.*)')

    local curTime = os.date("*t")
    curTime.hour = hours
    curTime.min = minutes
    curTime.sec = 0
    
    local time = os.time(curTime)
    
    return time - os.time()
end

local function convertTime(time)
    local h = math.floor(time / 3600)
    local m = math.floor((time % 3600) / 60)

    return h .. 'ч. ' .. m .. 'м.'
end

local function panelCount(layout)
    local children = layout:GetChildren()
    local count = 0

    for _, panel in ipairs(children) do
        if not IsValid(panel) then continue end

        local x, y = panel:GetPos()

        if count == 0 or x > children[count]:GetPos() then
            count = count + 1
        end
    end

    return count
end

local function swicthPanel(oldPage, page)
    local panel1 = oldPage
    panel1:MoveTo(panel1:GetX(), -scrH, .6)

    local panel = page
    panel:SetY(panel1:GetTall() + panel1:GetY())
    panel:MoveTo(panel1:GetX(), panel1:GetY(), .6)
end

function eui.container.placeBid(frame, tbl, num, time)
    local main = frame:Add('Panel')
    frame.scroll = main
    main:SetSize(scrW - sh(83), sh(776))
    main:SetPos(sw(50), sh(239))
    function main:Think()
        if time[num] then return end
        if self.anim then return end
        
        swicthPanel(self, eui.container.mainPage(frame))
        self.anim = true
        frame.scroll = nil
    end

    local left = main:Add('Panel')
    left:Dock(LEFT)
    left:SetWide(sw(612))

    local name = left:Add('Panel')
    name:Dock(TOP)
    name:SetTall(sh(74))
    name:Margin(0, 0, sw(612) - eui.GetTextSize('Контейнер №' .. num .. ' (' .. tbl.rarity .. ')', eui.Font('20:SemiBold')) - sw(49))
    function name:Paint(w, h)
        local x, y = self:LocalToScreen(0, 0)

        roundedBox(10, x, y, w, h, eui.Color('D9D9D9', 10))
    end

    local desc = name:Add('eui.Label')
    desc:Dock(TOP)
    desc:Margin(sw(27), sh(14))
    desc:SetInfo('Название', eui.Font('16:Medium'))
    desc:SetColor(eui.Color('FFFFFFF', 50))
    
    local info = name:Add('eui.NewPanel')
    info:Dock(BOTTOM)
    info:Margin(sw(27), 0, 0, sh(14))
    info:SetInfo('Контейнер №' .. num .. ' ', eui.Font('20:SemiBold'))
    info:SetInfo('(' .. tbl.rarity .. ')', eui.Font('20:SemiBold'), eui.container.rarity[tbl.rarity][1])
    info:SetAlign(0)

    local icon = left:Add('Panel')
    icon:Dock(TOP)
    icon:Margin(0, sh(18), sw(55))
    icon:SetTall(sh(321))
    function icon:Paint(w, h)
        eui.DrawMaterial(eui.Material('containers', 'container'), w / 2 - sh(240), h / 2 - sh(150), sh(480), sh(300))
    end

    do
        local bet = left:Add('Panel')
        bet:Dock(TOP)
        bet:SetTall(sh(218))
        
        local info = bet:Add('eui.Label')
        info:Dock(TOP)
        info:SetInfo('Поставить ставку', eui.Font('26:SemiBold'))

        local entryPanel = bet:Add('Panel')
        entryPanel:Dock(TOP)
        entryPanel:Margin(0, sh(18))
        entryPanel:SetTall(sh(64))

        local entry = entryPanel:Add('eui.TextEntry')
        entry:Dock(LEFT)
        entry:SetWide(sw(386))
        entry:SetInfo(tbl.min, eui.Font('22:SemiBold'), sw(21))
        entry:SetColor(eui.Color('D9D9D9'))
        entry:SetHover(10, 100)
        entry:SetRounded(10)

        local icon = entry:Add('Panel')
        icon:Dock(RIGHT)
        icon:Margin(0, sh(16), sh(16), sh(16))
        icon:SetWide(sh(33))
        icon:SetMouseInputEnabled(false)
        function icon:Paint(w, h)
            eui.DrawMaterial(eui.Material('containers', 'auction 1'), 0, 0, w, h)
        end

        local line = entry:Add('Panel')
        line:Dock(RIGHT)
        line:Margin(sh(20), sh(16), sh(20), sh(16))
        line:SetWide(1)
        line:SetMouseInputEnabled(false)
        function line:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)

            roundedBox(0, x, y, w, h, eui.Color('FFFFFF', 50))
        end

        local endCont = entryPanel:Add('eui.NewPanel')
        endCont:Dock(FILL)
        endCont:Margin(sw(17))
        endCont:SetInfo(time[num] .. ' ', eui.Font('22:SemiBold'), color_white, sw(20))
        endCont:SetColor(eui.Color('D9D9D9', 10))
        endCont:SetRounded(10)
        local line = endCont:AddElement('Panel', sw(20))
        line:SetSize(1, sh(34))
        function line:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)

            roundedBox(0, x, y, w, h, eui.Color('FFFFFF', 50))
        end
        endCont:SetMaterial(eui.Material('containers', 'auction'), sh(33))

        local place = bet:Add('eui.Button')
        place:Dock(TOP)
        place:Margin(0, sh(18))
        place:SetTall(sh(64))
        place:SetInfo('Поставить ставку', eui.Font('20:SemiBold'))
        place:SetColor(eui.Color('D9D9D9'))
        place:SetHover(10, 100)
        place:SetRounded(10)
        function place:DoClick()
            local val = entry:GetValue()
            val = tonumber(val)

            net.Start('eui.container:PlaceBet')
                net.WriteUInt(num, 7)
                net.WriteUInt(val, 30)
            net.SendToServer()
        end

        local desc = bet:Add('eui.Label')
        desc:Dock(BOTTOM)
        desc:SetInfo('Начальная ставка ' .. string.Comma(tbl.min, ' ') .. '₽', eui.Font('20:Medium'))
        desc:SetColor(eui.Color('FFFFFF', 50))
    end
    
    local leaderPanel = left:Add('Panel')
    leaderPanel:Dock(FILL)
    leaderPanel:Margin(0, sh(39))

    local info = leaderPanel:Add('eui.Label')
    info:Dock(TOP)
    info:SetInfo('Лидирует', eui.Font('26:SemiBold'))

    local leader
    local function setLeader(tbl)
        if IsValid(leader) then leader:Remove() end

        leader = leaderPanel:Add('eui.NewPanel')
        leader:Dock(LEFT)
        leader:Margin(0, sh(18))
        leader:SetColor(eui.Color('D9D9D9', 10))
        leader:SetInfo(tbl.name, eui.Font('22:SemiBold'), color_white, sw(20))
        local line = leader:AddElement('Panel', sw(20))
        line:SetSize(1, sh(34))
        function line:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)

            roundedBox(0, x, y, w, h, eui.Color('FFFFFF', 50))
        end
        leader:SetInfo(string.Comma(tbl.money, ' ') .. '₽', eui.Font('22:SemiBold'), eui.Color('FFFFFF', 50))
        leader:SetOffset(sw(42))
        leader:SizeToContent()
        leader:SetRounded(10)
    end

    setLeader({name = 'Никто', money = '0'})
    
    net.Start('eui.container:UpdateLeader')
        net.WriteUInt(num, 7)
    net.SendToServer()

    net.Receive('eui.container:UpdateLeader', function()
        if not IsValid(leader) then return end

        local tbl = net.ReadTable()

        local pl = player.GetBySteamID64(tbl.name)
        if IsValid(pl) then tbl.name = pl:Name() else tbl.name = 'Неизвестно' end

        setLeader(tbl)
    end)

    local scroll = main:Add('eui.ScrollPanel')
    scroll:Dock(FILL)
    scroll:Margin(sw(96))

    local title = scroll:Add('eui.Label')
    title:Dock(TOP)
    title:SetInfo('Возможные награды:', eui.Font('20:Medium'))

    local layout = scroll:Add('DIconLayout')
    layout:Dock(FILL)
    layout:Margin(0, sh(15))
    layout:SetSpaceX(sw(16))
    layout:SetSpaceY(sh(28))

    for k, v in next, eui.container.items[num] do
        local item = layout:Add('eui.container:Item')
        item:SetSize(348, 227)
        item:SetRarity(v.rarity)
        item:SetName(v.name)
        item:SetIcon(v.icon, v.isModel)
        function item:PerformLayout(w, h)
            local count = panelCount(layout)
            local size = 3 * sh(348) + 4 * sw(16)
            local dif = layout:GetWide() - size
            local wsize = dif / 5 - scroll:GetVBar():GetWide()

            local size = sh(348) + wsize
            self:SetSize(size, size * 0.7)
        end
        function item:DoClick()
        end
    end

    return main
end

-- if IsValid(DEBUG) then 
--     DEBUG:Remove()
-- end

-- DEBUG = eui.container.Menu()



