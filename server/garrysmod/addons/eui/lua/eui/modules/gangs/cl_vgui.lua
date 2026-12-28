-- "addons\\eui\\lua\\eui\\modules\\gangs\\cl_vgui.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local function boolToString(bool)
    return bool and "1" or "0"
end

local drawRoundedBox = draw.RoundedBox
local drawRoundedBoxEx = draw.RoundedBoxEx
local drawSimpleText = draw.SimpleText
local setMaterial, setDrawColor, drawTexturedRect = surface.SetMaterial, surface.SetDrawColor, surface.DrawTexturedRect

local matBg = Material('materials/orgs/tablet.png')

local mainFrame, frame

-- ответ сервера с рейтингом организаций (вкладка «Рейтинг»)
net.Receive('eui.gang:Rating', function()
    local list = {}
    for i = 1, net.ReadUInt(5) do
        list[i] = {id = net.ReadUInt(16), name = net.ReadString(), pts = net.ReadUInt(32), avatar = net.ReadString()}
    end
    eui.gang.rating = {list = list, myPlace = net.ReadUInt(16), myPts = net.ReadUInt(32), total = net.ReadUInt(16)}
end)

local function removeFrame()
    if not IsValid(frame) then return end
    frame:Removes()
    timer.Simple(.4, function()
        frame:Remove()
        mainFrame:Remove()
    end)
end

surface.CreateFont('IM_15', {
    font = 'Inter Medium',
    size = 17,
    extended = true
})
function openOrg()
    if IsValid(mainFrame) then
        removeFrame()
        return
    end
    local pl = LocalPlayer()

    local orgdata = eui.gang.list[ (pl:GetGang() or 0) ]
    if not orgdata or not orgdata.data then return end
    local name = orgdata.name or '<unknown>'
	local m = orgdata.data.members and orgdata.data.members[pl:SteamID64()]
	local rank = istable(m) and m.rank or tonumber(m) or 0
	local perms = (eui.gang.ranks[rank] or eui.gang.ranks[0]).permissions
    local innerData = orgdata.data

    local orgbuts = {
        {
            name = 'Главное',
            icon = 'home',
            func = function()
                if IsValid(orgsDesc) then orgsDesc:Remove() end

                frmainpanel()
            end,
        },
        {
            name = 'Участники',
            icon = 'users',
            func = function()
                if IsValid(orgsDesc) then orgsDesc:Remove() end
    
                frplayerspanel()
            end,
        },
        {
            name = 'Улучшения',
            icon = 'rocket',
            func = function()
                if IsValid(orgsDesc) then orgsDesc:Remove() end
    
                frupgradepanel()
            end,
        },
        {
            name = 'Территории',
            icon = 'flag',
            func = function()
                if IsValid(orgsDesc) then orgsDesc:Remove() end

                frterritorypanel()
            end,
        },
        {
            name = 'Рейтинг',
            icon = 'ranking',
            func = function()
                if IsValid(orgsDesc) then orgsDesc:Remove() end

                frratingpanel()
            end,
        },
        {
            name = 'Внешний вид',
            icon = 'palette',
            check = function()
                return rank == eui.gang.rank.LEADER
            end,
            func = function()
                if IsValid(orgsDesc) then orgsDesc:Remove() end
    
                frvvpanel()
            end,
        },  
    }
    -- local orgdata = pl:GetOrgData()
    -- local rank = orgdata.Rank
    -- local motd = orgdata.MoTD
    -- local perms = orgdata.Perms
    -- local orgmembers = {}
    -- local orgranks = {}
    -- local orgrankref = {}
    -- local flag_ico = 'https://i.imgur.com/' .. orgdata.Flag .. '.png'

    -- for i = 1, net.ReadUInt(4) do
    --     local rankname = net.ReadString()
    --     local weight = net.ReadUInt(7)
    --     local invite = net.ReadBool()
    --     local kick = net.ReadBool()
    --     local rank = net.ReadBool()
    --     local motd = net.ReadBool()
    --     local deposit = net.ReadBool()
    --     local withdraw = net.ReadBool()

    --     orgranks[#orgranks + 1] = {
    --         Name = rankname,
    --         Weight = weight,
    --         Invite = invite,
    --         Kick = kick,
    --         Rank = rank,
    --         MoTD = motd,
    --         deposit = deposit,
    --         withdraw = withdraw
    --     }

    --     orgrankref[rankname] = orgranks[#orgranks]
    -- end

    -- table.SortByMember(orgranks, 'Weight')

    -- for i = 1, net.ReadUInt(8) do
    --     local steamid = net.ReadString()
    --     local name = net.ReadString()
    --     local rank = net.ReadString()

    --     if not orgrankref[rank] then
    --         print("Glitched member: " .. steamid .. " rank " .. rank .. " doesnt exist! Assuming lowest")
    --         rank = orgranks[#orgranks].Name
    --     end

    --     local weight = orgrankref[rank].Weight

    --     orgmembers[#orgmembers + 1] = {
    --         SteamID = steamid,
    --         Name = name,
    --         Rank = rank,
    --         Weight = weight
    --     }
    -- end

    mainFrame = vgui.Create('EditablePanel')
    mainFrame:Dock(FILL)
    function mainFrame:Paint(w, h)
        drawSimpleText('Нажмите в пустую область или ESC, чтобы закрыть меню', 'IB_25', w/2, h-eui.ScaleTall(34), enc.clrs.white, 1, 4)
    end
    function mainFrame:OnMousePressed()
        if not IsValid(self) then return end
        removeFrame()
    end

    frame = vgui.Create('enc.frame')
    frame:Center()
    frame:SetSizes(1200, 930)
    frame:AddAnimations(1200, 930)
    frame:MakePopup()
    function frame:Paint(w, h)
        setMaterial(matBg)
        setDrawColor(255, 255, 255)
        drawTexturedRect(0, 0, w, h)
    end
    function frame:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            removeFrame()
            if self:IsVisible() then
                gui.HideGameUI() 
            end
        end
    end

    local fill = vgui.Create('Panel', frame)
    fill:Dock(FILL)
    fill:DockMargin(eui.ScaleWide(41), eui.ScaleTall(46), eui.ScaleWide(43), eui.ScaleTall(46))

    local infoOrg = vgui.Create('Panel', fill)
    infoOrg:Dock(TOP)
    infoOrg:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), eui.ScaleWide(20), 0)
    infoOrg:SetTall(eui.ScaleTall(40))

    -- шапка: аватарка, название цветом организации и PTS
    net.Start('eui.gang:Rating') net.SendToServer()
    local nameLabel = vgui.Create('Panel', infoOrg)
    nameLabel:Dock(LEFT)
    function infoOrg:PerformLayout(w)
        local used = 0
        for _, c in ipairs(self:GetChildren()) do if c ~= nameLabel then used = used + c:GetWide() + eui.ScaleWide(5) end end
        local nw = math.max(eui.ScaleWide(200), w - used - eui.ScaleWide(10))
        if nameLabel:GetWide() ~= nw then nameLabel:SetWide(nw) end
    end
    function nameLabel:Paint(w, h)
        drawRoundedBox(6, 0, 0, w, h, eui.Color('0A0A0A'))
        local id = pl:GetGang()
        local av = h - eui.ScaleTall(8)
        drawRoundedBox(4, eui.ScaleTall(4), eui.ScaleTall(4), av, av, eui.Color('2A2A2A'))
        local m = eui.gang.GetAvatar and eui.gang.GetAvatar(id)
        if m then setDrawColor(255, 255, 255) setMaterial(m) drawTexturedRect(eui.ScaleTall(4), eui.ScaleTall(4), av, av) end
        local x = av + eui.ScaleWide(16)
        drawSimpleText('ОРГАНИЗАЦИЯ', 'IM_15', x, h / 2, Color(255, 255, 255, 110), 0, 1)
        surface.SetFont('IM_15')
        x = x + surface.GetTextSize('ОРГАНИЗАЦИЯ') + eui.ScaleWide(10)
        drawSimpleText(name, 'IB_15', x, h / 2, eui.gang.GetColor and eui.gang.GetColor(id) or color_white, 0, 1)
        local R = eui.gang.rating
        if R and R.myPlace > 0 then
            local t = string.Comma(R.myPts) .. ' PTS  ·  ' .. R.myPlace .. ' место'
            surface.SetFont('IM_15')
            local tw = surface.GetTextSize(t)
            local bx = w - tw - eui.ScaleWide(52)
            drawRoundedBox(4, bx, eui.ScaleTall(6), tw + eui.ScaleWide(44), h - eui.ScaleTall(12), Color(245, 195, 70, 35))
            if FlatIcons then FlatIcons.Draw('ranking', bx + eui.ScaleWide(8), h / 2 - eui.ScaleTall(9), eui.ScaleTall(18), Color(245, 195, 70)) end
            drawSimpleText(t, 'IM_15', bx + eui.ScaleWide(34), h / 2, Color(245, 195, 70), 0, 1)
        end
    end

    if perms.canInvite then
        local invait = vgui.Create('DButton', infoOrg)
        invait:Dock(RIGHT)
        invait:DockMargin(eui.ScaleWide(5), 0, 0, 0)
        invait:SetWide(eui.ScaleWide(140))
        invait:SetText('')
        function invait:Paint(w,h)
            local hover = self:IsHovered()
            local clr = hover and enc.clrs.white or enc.clrs.line
            local clr1 = hover and enc.clrs.black or enc.clrs.white

            draw.RoundedBox(6, 0, 0, w, h, clr)
            if FlatIcons then FlatIcons.Draw('add', eui.ScaleWide(12), h / 2 - eui.ScaleTall(8), eui.ScaleTall(16), clr1) end
            draw.SimpleText('Пригласить', 'IM_15', w / 2 + eui.ScaleWide(10), h / 2, clr1, 1, 1)
        end 
        function invait:DoClick()
            ui.PlayerRequest(player.GetAll(), function(pl)
                net.Start('eui.gang:Invite')
                net.WriteEntity(pl)
                net.SendToServer()
            end)
        end
    end

    local quit = vgui.Create('DButton', infoOrg)
    quit:Dock(RIGHT)
    quit:SetWide(eui.ScaleWide(150))
    quit:SetText('')
    function quit:Paint(w,h)
        local hover = self:IsHovered()
        local clr = hover and enc.clrs.white or enc.clrs.line
        local clr1 = hover and enc.clrs.black or enc.clrs.white

        draw.RoundedBox(6, 0, 0, w, h, clr)
        if FlatIcons then FlatIcons.Draw('exit', eui.ScaleWide(14), h / 2 - eui.ScaleTall(8), eui.ScaleTall(16), clr1) end
        draw.SimpleText(rank == 2 and 'Распустить' or 'Выйти', 'IM_15', w / 2 + eui.ScaleWide(10), h / 2, clr1, 1, 1)
    end
    quit.DoClick = function(s)
        local str = rank == 2 and 'Распустить организацию?' or 'Выйти из организации?'
        local str2 = rank == 2 and 'Вы уверены, что хотите распустить ' .. name .. '? Напишите YES в поле ниже.' or 'Вы уверены, что хотите выйти ' .. name .. '? Напишите YES в поле ниже.'
        
        ui.StringRequest(str, str2, '', function(resp)
            local ismatch = resp:lower() == 'yes'

            if (ismatch) then
                removeFrame()
                net.Start(rank == 2 and 'eui.gang:Disband' or 'eui.gang:Leave')
                net.SendToServer()
            end
        end)
    end

    local buts = vgui.Create('Panel', fill)
    buts:Dock(TOP)
    buts:DockMargin(eui.ScaleWide(20), eui.ScaleTall(5), eui.ScaleWide(20), 0)
    buts:SetTall(eui.ScaleTall(40))

    -- вкладки: все помещаются в ряд (ширина делится поровну), у каждой иконка Flaticon;
    -- если экран слишком узкий — ряд прокручивается колесом мыши
    local scroll = vgui.Create('Panel', buts)
    scroll:Dock(FILL)
    local tabs = {}
    local offset = 0
    local minW = eui.ScaleWide(150)
    function scroll:PerformLayout(w, h)
        local gap = eui.ScaleWide(6)
        local bw = math.max(minW, math.floor((w - gap * (#tabs - 1)) / math.max(#tabs, 1)))
        local total = bw * #tabs + gap * (#tabs - 1)
        offset = math.Clamp(offset, 0, math.max(0, total - w))
        for i, b in ipairs(tabs) do
            b:SetPos((i - 1) * (bw + gap) - offset, 0)
            b:SetSize(bw, h)
        end
        self.total = total
    end
    function scroll:OnMouseWheeled(d)
        offset = offset - d * eui.ScaleWide(80)
        self:InvalidateLayout(true)
        return true
    end

    local selected = 1
    for k, v in ipairs(orgbuts) do
        if v.check and not v.check() then continue end

        local but = vgui.Create('DButton', scroll)
        but:SetText('')
        tabs[#tabs + 1] = but
        function but:Paint(w, h)
            local hover = self:IsHovered()
            local sel = selected == k
            self.lh = Lerp(FrameTime() * 12, self.lh or 0, (hover or sel) and 1 or 0)
            draw.RoundedBox(6, 0, 0, w, h, sel and enc.clrs.rose or (hover and eui.Color('2A2A2A') or enc.clrs.line))
            surface.SetFont('IM_15')
            local tw = surface.GetTextSize(v.name)
            local is = math.floor(h * 0.5)
            local hasIcon = v.icon ~= '' and FlatIcons and FlatIcons.Mat(v.icon)
            local x = w / 2 - (tw + (hasIcon and is + eui.ScaleWide(8) or 0)) / 2
            if hasIcon then
                FlatIcons.Draw(v.icon, x, (h - is) / 2, is, sel and color_white or Color(255, 255, 255, 170 + 85 * self.lh))
                x = x + is + eui.ScaleWide(8)
            end
            draw.SimpleText(v.name, 'IM_15', x, h / 2, color_white, 0, 1)
        end
        function but:OnMouseWheeled(d) return scroll:OnMouseWheeled(d) end
        function but:DoClick()
            surface.PlaySound('ui/buttonclickrelease.wav')
            selected = k
            v.func()
        end
    end
    
    function frplayerspanel()
        if IsValid(orgsDesc) then orgsDesc:Remove() end
        selected = 2
        
        orgsDesc = vgui.Create('Panel', fill)
        orgsDesc:Dock(FILL)
        orgsDesc:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), eui.ScaleWide(20), eui.ScaleTall(20))

        local playersPanel = vgui.Create('eui.ScrollPanel', orgsDesc)
        playersPanel:Dock(FILL)
        function playersPanel:Paint(w, h)
            drawRoundedBox(4, 0, 0, w, h, eui.Color('0A0A0A'))
        end

        local lblMem = vgui.Create('DLabel', playersPanel)
        lblMem:Dock(TOP)
        lblMem:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), 0, 0)
        lblMem:SetTextColor(enc.clrs.white)
        lblMem:SetFont('IM_15')
        lblMem:SizeToContents()

        orgdata = eui.gang.list[ (pl:GetGang() or 0) ]
        name = orgdata and orgdata.name or '<unknown>'
        rank = orgdata.data.members[pl:SteamID64()]
        perms = eui.gang.ranks[rank].permissions
        innerData = orgdata.data
        local sortedMembers = {}
        local onlineMembers = 0
        for steamid64, rank in pairs(innerData.members) do
            local ply = player.GetBySteamID64(steamid64)
            table.insert(sortedMembers, {
                steamid64 = steamid64,
                rank = rank,
                player = ply,
                online = IsValid(ply)
            })

            if (IsValid(ply)) then
                onlineMembers = onlineMembers + 1
            end
        end

        table.sort(sortedMembers, function(a, b)
            if (a.online == b.online) then
                return a.rank > b.rank
            end
            
            return a.online and not b.online
        end)

        local amount = #sortedMembers
        local max = eui.gang.GetLimit(orgdata)
        lblMem:SetText('Участников: ' .. amount .. ' / ' .. max)
        local _cm = innerData.members[LocalPlayer():SteamID64()]
        local clientRank = istable(_cm) and _cm.rank or tonumber(_cm) or 0
        local clientRankData = eui.gang.ranks[clientRank] or eui.gang.ranks[0]

        for _, member in ipairs(sortedMembers) do
            local steamid64 = member.steamid64
            local rank = istable(member.rank) and member.rank.rank or tonumber(member.rank) or 0
            local rankData = eui.gang.ranks[rank] or eui.gang.ranks[0]
            local rankName = rankData.name
            local rankColor = rankData.color
            local ply = member.player
            local online = member.online

            local panel = playersPanel:Add('DButton')
            panel:Dock(TOP)
            panel:SetTall(eui.ScaleTall(50))
            panel:SetText('')
            panel:DockPadding(5, 5, 5, 5)
            panel:DockMargin(0, 0, 0, eui.ScaleTall(5))
            panel.Paint = function(self, w, h)
                local hover = self:IsHovered()
                local clrAlpha = hover and 127 or 255
                local clr = selected == k and enc.clrs.rose or eui.Color('1E1E1E')

                clr = ColorAlpha(clr, clrAlpha)
                drawRoundedBox(4, 0, 0, w, h, clr)
            end
            panel.DoClick = function(panel, w, h)
                if (steamid64 == LocalPlayer():SteamID64()) then return end
                if (rank >= clientRank) then return end

                local dmenu = DermaMenu()
                local options = 0

                if (clientRankData.permissions.canKick) then
                    options = options + 1
                    dmenu:AddOption('Исключить', function()
                        net.Start('eui.gang:KickMember')
                            net.WriteString(steamid64)
                        net.SendToServer()
                    end)
                end

                if (clientRankData.permissions.canSetRank) then
                    options = options + 1
                    local submenu = dmenu:AddSubMenu('Установить ранг')
                    for index, data in pairs(eui.gang.ranks) do
                        if (data.max == 1) then continue end
                        if (rank == index) then continue end

                        submenu:AddOption(data.name, function()
                            net.Start('eui.gang:SetRank')
                                net.WriteString(steamid64)
                                net.WriteUInt(index, 3)
                            net.SendToServer()
                        end)
                    end
                end

                if (options > 0) then
                    dmenu:Open()
                else
                    dmenu:Remove()
                end
            end

            local avatar = panel:Add('AvatarImage')
            avatar:Dock(LEFT)
            avatar:SetWide(panel:GetTall() - 5 * 2)
            avatar:SetSteamID(steamid64, 64)

            local lblName = panel:Add('DLabel')
            lblName:Dock(TOP)
            lblName:Margin(5)
            lblName:SetFont(eui.Font('16:SemiBold'))
            lblName:SetTextColor(color_white)
            if (IsValid(ply)) then
                lblName:SetText(ply:Name())
            else
                lblName:SetText(steamid64)
                steamworks.RequestPlayerInfo(steamid64, function(name)
                    lblName:SetText(name)
                end)
            end

            local lblRank = panel:Add('DLabel')
            lblRank:Dock(TOP)
            lblRank:Margin(5)
            lblRank:SetText(rankName)
            lblRank:SetFont(eui.Font('16:Medium'))
            lblRank:SetTextColor(rankColor)
        end
    end
    -- «Главное» (cl_main.lua): аватарка, описание, цвет, бюджет, история
    function frmainpanel()
        if IsValid(orgsDesc) then orgsDesc:Remove() end
        selected = 1
        orgsDesc = eui.gang.BuildMain(fill)
        orgsDesc:Dock(FILL)
        orgsDesc:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), eui.ScaleWide(20), eui.ScaleTall(20))
    end
    frmainpanel()

    -- обновление данных: «Главное» обновляет только бюджет/историю (ввод не сбрасывается), «Участники» перерисовываются
    hook.Add('OnGangDataUpdate', scroll, function()
        if not IsValid(orgsDesc) then return end
        if orgsDesc.OnGangUpdate then return orgsDesc:OnGangUpdate() end
        if selected == 2 then frplayerspanel() end
    end)

    function frupgradepanel()
        orgsDesc = vgui.Create('eui.gang.Upgrades', fill)
        orgsDesc:Dock(FILL)
        orgsDesc:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), eui.ScaleWide(20), eui.ScaleTall(20))
        function orgsDesc:Paint(w, h)
            drawRoundedBox(4, 0, 0, w, h, eui.Color('0A0A0A'))
        end
    end
    
    -- все территории + территории своей организации
    function frterritorypanel()
        orgsDesc = vgui.Create('eui.ScrollPanel', fill)
        orgsDesc:Dock(FILL)
        orgsDesc:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), eui.ScaleWide(20), eui.ScaleTall(20))
        function orgsDesc:Paint(w, h)
            drawRoundedBox(4, 0, 0, w, h, eui.Color('0A0A0A'))
        end

        local cfg = eui.gang.cfg
        local bonus = DarkRP.formatMoney(cfg.ownageIncome) .. ' каждому + ' .. (cfg.ownagePts or 1) .. ' PTS / ' .. math.floor(cfg.ownageIncomeInterval / 60) .. ' мин'
        local myGang = pl:GetGang()
        local colFree, colMine, colGray = Color(150, 150, 150), Color(173, 255, 171), Color(200, 200, 200)

        local function header(text)
            local lbl = orgsDesc:Add('DLabel')
            lbl:Dock(TOP)
            lbl:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), 0, eui.ScaleTall(8))
            lbl:SetFont(eui.Font('20:Bold'))
            lbl:SetTextColor(enc.clrs.white)
            lbl:SetText(text)
            lbl:SizeToContents()
        end

        local function columns()
            local p = orgsDesc:Add('Panel')
            p:Dock(TOP)
            p:DockMargin(eui.ScaleWide(10), 0, eui.ScaleWide(10), eui.ScaleTall(4))
            p:SetTall(eui.ScaleTall(22))
            p.Paint = function(_, w, h)
                drawSimpleText('Территория', 'IM_15', eui.ScaleWide(16), h / 2, colGray, 0, 1)
                drawSimpleText('Владелец', 'IM_15', w * .42, h / 2, colGray, 0, 1)
                drawSimpleText('Бонус', 'IM_15', w - eui.ScaleWide(16), h / 2, colGray, 2, 1)
            end
        end

        local function row(area)
            local owner = eui.gang.GetAreaOwner(area.id) or 0
            local gang = owner ~= 0 and eui.gang.list[owner]
            local mine = myGang and owner == myGang
            local status = eui.gang.IsAreaBeingCaptured(area.id) and 'идёт захват' or eui.gang.IsAreaPreparing(area.id) and 'подготовка к захвату' or nil

            local p = orgsDesc:Add('Panel')
            p:Dock(TOP)
            p:DockMargin(eui.ScaleWide(10), 0, eui.ScaleWide(10), eui.ScaleTall(5))
            p:SetTall(eui.ScaleTall(50))
            p.Paint = function(_, w, h)
                drawRoundedBox(4, 0, 0, w, h, mine and ColorAlpha(enc.clrs.rose, 60) or eui.Color('1E1E1E'))
                drawSimpleText(area.name or ('#' .. area.id), eui.Font('16:SemiBold'), eui.ScaleWide(16), h / 2, color_white, 0, 1)
                drawSimpleText(gang and gang.name or 'Свободна', eui.Font('16:SemiBold'), w * .42, status and h * .35 or h / 2, mine and colMine or gang and color_white or colFree, 0, 1)
                if status then drawSimpleText(status, 'IM_15', w * .42, h * .7, Color(255, 120, 120), 0, 1) end
                drawSimpleText(gang and bonus or '—', eui.Font('16:Medium'), w - eui.ScaleWide(16), h / 2, gang and Color(91, 227, 87) or colFree, 2, 1)
            end
        end

        local function empty(text)
            local lbl = orgsDesc:Add('DLabel')
            lbl:Dock(TOP)
            lbl:DockMargin(eui.ScaleWide(20), 0, 0, eui.ScaleTall(5))
            lbl:SetFont('IM_15')
            lbl:SetTextColor(colFree)
            lbl:SetText(text)
            lbl:SizeToContents()
        end

        local areas = eui.gang.GetAreas()
        local list, mineList = {}, {}
        for _, area in pairs(areas) do
            list[#list + 1] = area
            if myGang and eui.gang.GetAreaOwner(area.id) == myGang then mineList[#mineList + 1] = area end
        end
        table.sort(list, function(a, b) return (a.id or 0) < (b.id or 0) end)
        table.sort(mineList, function(a, b) return (a.id or 0) < (b.id or 0) end)

        header('Все территории (' .. #list .. ')')
        columns()
        if #list == 0 then empty('Территорий пока нет.') end
        for _, area in ipairs(list) do row(area) end

        local R = eui.gang.rating
        header('Ваши территории (' .. #mineList .. ')' .. ((R and R.myPlace > 0) and ('  ·  ' .. string.Comma(R.myPts) .. ' PTS, ' .. R.myPlace .. ' место в рейтинге') or ''))
        columns()
        if #mineList == 0 then empty('У вашей организации нет территорий. Захватите их через C-меню → «Захват территории».') end
        for _, area in ipairs(mineList) do row(area) end
    end

    -- ===== рейтинг организаций по PTS: подиум (1–3) и список (4–10) =====
    function frratingpanel()
        local SW, ST = eui.ScaleWide, eui.ScaleTall
        orgsDesc = vgui.Create('Panel', fill)
        orgsDesc:Dock(FILL)
        orgsDesc:DockMargin(SW(20), ST(20), SW(20), ST(20))
        eui.gang.rating = nil
        net.Start('eui.gang:Rating') net.SendToServer()

        local MEDAL = {Color(245, 195, 70), Color(200, 205, 215), Color(205, 130, 70)}
        local cDim, cRow, cPts = Color(255, 255, 255, 120), eui.Color('1E1E1E'), Color(91, 227, 87)

        local function avatar(e, x, y, s, r)
            drawRoundedBox(r, x, y, s, s, eui.Color('2A2A2A'))
            local url = e.avatar ~= '' and e.avatar or eui.gang.GetAvatarURL(e.id)
            local m = url and rp.voicebg and rp.voicebg.GetMaterial and rp.voicebg.GetMaterial(url)
            if m then
                setDrawColor(255, 255, 255)
                setMaterial(m)
                drawTexturedRect(x, y, s, s)
            else
                drawSimpleText(utf8.sub and utf8.sub(e.name, 1, 1) or string.sub(e.name, 1, 1), eui.Font('20:Bold'), x + s / 2, y + s / 2, cDim, 1, 1)
            end
        end
        local function fit(text, font, maxw)
            surface.SetFont(font)
            if surface.GetTextSize(text) <= maxw then return text end
            while #text > 1 and surface.GetTextSize(text .. '…') > maxw do text = text:gsub('[%z\1-\127\194-\244][\128-\191]*$', '') end
            return text .. '…'
        end
        local function ptsText(n) return string.Comma(n) .. ' PTS' end

        function orgsDesc:Paint(w, h)
            drawRoundedBox(4, 0, 0, w, h, eui.Color('0A0A0A'))
            local tx = SW(24)
            if FlatIcons and FlatIcons.Draw('ranking', SW(22), ST(18), ST(30), MEDAL[1]) then tx = SW(62) end
            drawSimpleText('Рейтинг организаций', eui.Font('20:Bold'), tx, ST(33), enc.clrs.white, 0, 1)
            local cfg = eui.gang.cfg
            drawSimpleText('+' .. (cfg.ownagePts or 1) ..  ' PTS за каждую территорию каждые ' .. math.floor(cfg.ownageIncomeInterval / 60) .. ' мин — вместе с бонусом',
                'IM_15', w - SW(24), ST(33), cDim, 2, 1)

            local R = eui.gang.rating
            if not R then drawSimpleText('Загрузка…', 'IM_15', w / 2, h / 2, cDim, 1, 1) return end
            if #R.list == 0 then drawSimpleText('Организаций пока нет.', 'IM_15', w / 2, h / 2, cDim, 1, 1) return end

            -- подиум: 2 — слева, 1 — в центре, 3 — справа
            local cw, gap = SW(250), SW(24)
            local baseY = ST(360)
            local slots = {{place = 2, x = w / 2 - cw * 1.5 - gap, ph = ST(85)}, {place = 1, x = w / 2 - cw / 2, ph = ST(120)}, {place = 3, x = w / 2 + cw / 2 + gap, ph = ST(60)}}
            for _, s in ipairs(slots) do
                local e = R.list[s.place]
                local col = MEDAL[s.place]
                local py = baseY - s.ph
                drawRoundedBoxEx(8, s.x, py, cw, s.ph, ColorAlpha(col, 200), true, true, false, false)
                drawSimpleText(tostring(s.place), eui.Font('20:Bold'), s.x + cw / 2, py + s.ph / 2 + ST(4), Color(20, 16, 10), 1, 1)
                if e then
                    local av = s.place == 1 and ST(90) or ST(76)
                    local ay = py - ST(62) - av
                    if s.place == 1 and FlatIcons then FlatIcons.Draw('crown', s.x + cw / 2 - ST(16), ay - ST(36), ST(32), col) end
                    avatar(e, s.x + (cw - av) / 2, ay, av, 10)
                    drawSimpleText(fit(e.name, eui.Font('16:SemiBold'), cw - SW(10)), eui.Font('16:SemiBold'), s.x + cw / 2, py - ST(50), eui.gang.GetColor(e.id), 1, 1)
                    drawSimpleText(ptsText(e.pts), eui.Font('16:Medium'), s.x + cw / 2, py - ST(24), col, 1, 1)
                else
                    drawSimpleText('—', eui.Font('16:SemiBold'), s.x + cw / 2, py - ST(30), cDim, 1, 1)
                end
            end
            surface.SetDrawColor(255, 255, 255, 20)
            surface.DrawRect(SW(20), baseY, w - SW(40), 1)

            -- места 4–10
            local y, rh = baseY + ST(14), ST(38)
            for i = 4, #R.list do
                local e = R.list[i]
                local mine = e.id == LocalPlayer():GetGang()
                drawRoundedBox(6, SW(20), y, w - SW(40), rh - ST(6), mine and ColorAlpha(enc.clrs.rose, 60) or cRow)
                drawSimpleText(i .. '.', eui.Font('16:SemiBold'), SW(44), y + (rh - ST(6)) / 2, cDim, 1, 1)
                avatar(e, SW(68), y + ST(5), rh - ST(16), 6)
                drawSimpleText(fit(e.name, eui.Font('16:SemiBold'), w * 0.55), eui.Font('16:SemiBold'), SW(68) + rh, y + (rh - ST(6)) / 2, eui.gang.GetColor(e.id), 0, 1)
                drawSimpleText(ptsText(e.pts), eui.Font('16:Medium'), w - SW(40), y + (rh - ST(6)) / 2, cPts, 2, 1)
                y = y + rh
            end

            -- своя организация
            if R.myPlace > 0 then
                drawSimpleText('Ваша организация: ' .. R.myPlace .. ' место из ' .. R.total .. ' · ' .. ptsText(R.myPts), 'IM_15', w / 2, h - ST(16), enc.clrs.white, 1, 1)
            end
        end
    end

    function frvvpanel()
        orgsDesc = vgui.Create('eui.gang.Appearance', fill)
        orgsDesc:InitGang(eui.gang.list[ (pl:GetGang() or 0) ])
        orgsDesc:Dock(FILL)
        orgsDesc:DockMargin(eui.ScaleWide(20), eui.ScaleTall(20), eui.ScaleWide(20), eui.ScaleTall(20))
        function orgsDesc:Paint(w, h)
            drawRoundedBox(4, 0, 0, w, h, eui.Color('0A0A0A'))
        end
    end
end

do
    local PANEL = {}

    function PANEL:Init()
        self.list = self:Add('eui.ScrollPanel')
        self.list:Dock(FILL)
        
        self:LoadUpgrades()
        self:Update()

        hook.Add('OnGangDataUpdate', self, function(panel)
            panel:Update()
        end)
    end
    
    function PANEL:InitGang()
        
    end

    function PANEL:Update()
        local data = eui.gang.list[ LocalPlayer():GetGang() ].data
        local upgradesPanels = self.upgrades
        local upgradesTable = data.upgrades or {}

        for id, upgrade in pairs(upgradesPanels) do
            local btnPurchase = upgrade.btnPurchase
            local lblPrice = upgrade.lblPrice

            local isUnlocked = upgradesTable[id]
            local isLocked = upgrade.requires and not upgradesTable[upgrade.requires]

            upgrade.locked = isLocked

            if (isUnlocked) then
                btnPurchase:Hide()

                lblPrice:SetText('Приобретено')
                lblPrice:SetTextColor(Color(173, 255, 171))
            elseif (isLocked) then
                btnPurchase:Hide()

                local requiresData = eui.gang.upgrades[ upgrade.requires ]
                lblPrice:SetText('Необходимо приобрести: ' .. requiresData.name)
                lblPrice:SetTextColor(Color(186, 60, 60))
            else
                btnPurchase:Show()

                lblPrice:SetText('Стоимость: ' .. DarkRP.formatMoney(upgrade.price))
                lblPrice:SetTextColor(Color(65, 186, 60))
            end
        end
    end

    function PANEL:LoadUpgrades()
        local upgrades = eui.gang.upgrades
        local padding = eui.ScaleTall(5)

        self.upgrades = {}

        local sorted = {}
        for id, upgrade in pairs(upgrades) do
            table.insert(sorted, upgrade)
        end

        table.sort(sorted, function(a, b)
            return a.name < b.name
        end)

        for _, upgrade in ipairs(sorted) do
            local material = upgrade.icon
            local requiresID = upgrade.requires
            local requiresData = upgrades[requiresID]
            
            local panel = self.list:Add('Panel')
            panel:Dock(TOP)
            panel:SetTall(eui.ScaleTall(100))
            panel:DockMargin(0, 0, 0, eui.ScaleTall(5))
            panel:DockPadding(padding, padding, padding, padding)
            panel.locked = false
            panel.requires = upgrade.requires
            panel.price = upgrade.price
            panel.Paint = function(panel, w, h)
                draw.RoundedBox(8, 0, 0, w, h, panel.locked and ColorAlpha(enc.clrs.line, 127) or enc.clrs.line)
            end

            self.upgrades[upgrade.id] = panel

            local item = panel

            local icon = panel:Add('Panel')
            icon:Dock(LEFT)
            icon:SetWide(panel:GetTall() - padding * 2)
            icon:DockMargin(0, 0, eui.ScaleWide(15), 0)
            local clr = Color(255, 255, 255, 5)
            icon.Paint = function(panel, w, h)
                local size = h * .75
                local locked = item.locked

                draw.RoundedBox(8, 0, 0, w, h, clr)
                
                eui.DrawMaterial(material, h * .5 - size * .5, h * .5 - size * .5, size, size, locked and Color(112, 112, 112) or color_white)
            end

            local lblTitle = panel:Add('DLabel')
            lblTitle:Dock(TOP)
            lblTitle:SetText(upgrade.name)
            lblTitle:SetFont(eui.Font('20:Bold'))
            lblTitle:SetTextColor(color_white)

            local lblPrice = panel:Add('DLabel')
            lblPrice:Dock(TOP)
            lblPrice:SetFont(eui.Font('16:Medium'))
            panel.lblPrice = lblPrice

            local lblDesc = panel:Add('DLabel')
            lblDesc:Dock(TOP)
            lblDesc:SetText(upgrade.desc)
            lblDesc:SetFont(eui.Font('16:Medium'))
            lblDesc:SetTextColor(Color(200, 200, 200))

            local container = panel:Add('Panel')
            container:Dock(BOTTOM)
            container:SetTall(eui.ScaleTall(35))
            container.PerformLayout = function(panel, w, h)
                local child = panel:GetChild(0)
                if (IsValid(child)) then
                    child:SetSize(eui.ScaleWide(130), h)
                    child:AlignBottom()
                    child:AlignRight()
                end
            end

            local btnPurchase = container:Add('eui.Button')
            btnPurchase:SetInfo('Приобрести', eui.Font('14:SemiBold'))
            btnPurchase:SetVisible(not item.locked)
            panel.btnPurchase = btnPurchase
            btnPurchase.DoClick = function(panel)
                ui.BoolRequest('ПРИОБРЕТЕНИЕ УЛУЧШЕНИЯ', 'Вы уверены что хотите приобрести за ' .. DarkRP.formatMoney(upgrade.price), function(bool)
                    if not bool then return end

                    net.Start('eui.gang:PurchaseUpgrade')
                        net.WriteString(upgrade.id)
                    net.SendToServer()
                end)
            end
        end
    end
    
    vgui.Register('eui.gang.Upgrades', PANEL)
end

do
    local PANEL = {}

    local colorGray = Color(200, 200, 200)
    local colorLocked = Color(94, 94, 94)
    function PANEL:Init()
        self.container = self:Add('Panel')
        self.container:Dock(FILL)

        self.btnNext = self.container:Add('DButton')
        self.btnNext:SetText('')
        self.btnNext:Dock(RIGHT)
        self.btnNext:DockMargin(eui.ScaleWide(10), 0, 0, 0)
        self.btnNext.DoClick = function()
            self:ScrollToNext(true)
        end
        self.btnNext.Paint = function(panel, w, h)
            drawSimpleText('>', eui.Font('24:Bold'), w / 2, h / 2, color_white, 1, 1)
        end

        self.btnPrev = self.container:Add('DButton')
        self.btnPrev:SetText('')
        self.btnPrev:Dock(LEFT)
        self.btnPrev:DockMargin(0, 0, eui.ScaleWide(10), 0)
        self.btnPrev.DoClick = function()
            self:ScrollToNext(false)
        end
        self.btnPrev.Paint = function(panel, w, h)
            drawSimpleText('<', eui.Font('24:Bold'), w / 2, h / 2, color_white, 1, 1)
        end

        self.canvas = self.container:Add('Panel')
        self.canvas:Dock(FILL)

        self.content = self.canvas:Add('Panel')
        self.content:SetWide(0)
        self.content.canvas = self.canvas
        self.content.Invalidate = function(panel)
            local children = panel:GetChildren()
            local wide = 0            

            for _, child in ipairs(children) do
                wide = wide + child:GetWide()
                wide = wide + select(3, child:GetDockMargin())
            end

            panel:SetWide(wide)
        end

        self.content.Inject = function(panel, child)
            local parent = panel.canvas

            local _Paint = child.Paint
            child.Paint = function(panel, w, h)
                local x1, y1 = parent:LocalToScreen(0, 0)
                local width, height = parent:GetSize()
                local x2, y2 = x1 + width, y1 + height

                render.SetScissorRect(x1, y1, x2, y2, true)
                    _Paint(panel, w, h)
                render.SetScissorRect(0, 0, 0, 0, false)
            end
        end

        self:LoadStyles()

        hook.Add('OnGangDataUpdate', self, function(panel)
            panel:Update()
        end)
    end

    function PANEL:ScrollToNext(bNext)
        local content = self.content
        local width = content:GetWide()
        local child = content:GetChild(0)
        local childWidth = child:GetWide() + select(3, child:GetDockMargin())

        local x = content:GetPos()

        local newX = bNext and (x - childWidth) or (x + childWidth)

        if (newX > 0) then
            return
        end

        if (newX < -(width - childWidth * 2)) then
            return
        end

        if (content.blocked) then
            return
        end

        content.blocked = true
        content:MoveTo(newX, 0, .2, nil, nil, function(_, panel)
            panel.blocked = false
        end)
    end

    function PANEL:CanScrollToPrevious()
        local content = self.content
        local x = content:GetPos()
        return x < 0
    end

    function PANEL:CanScrollToNext()
        local content = self.content
        local width = content:GetWide()
        local child = content:GetChild(0)
        local childWidth = child:GetWide() + select(3, child:GetDockMargin())

        local x = content:GetPos()

        return x > -(width - childWidth * 2)
    end

    function PANEL:PerformLayout(w, h)

        local space = eui.ScaleWide(20)
        local wide = (self.canvas:GetWide() - space) / 2

        self.content:SetTall(h)

        for _, panel in ipairs(self.content:GetChildren()) do
            panel:SetWide(wide)
            panel:Dock(LEFT)
            panel:DockMargin(0, 0, space, 0)
        end

        self.content:Invalidate()
    end

    function PANEL:InitGang(gangData)
        self.gangID = gangData.id
        self.gangData = gangData
        self:Update()
    end

    function PANEL:Update()
        local activeStyleID = self.gangData.data.style or ''
        local owned = self.gangData.data.ownedStyles or {}
        for id, panel in pairs(self.styles) do
            if (activeStyleID == id) then
                panel.btnPurchase:Hide()
            else
                panel.btnPurchase:Show()
            end
            panel.active = activeStyleID == id
            panel.owned = owned[id] or activeStyleID == id
            panel.btnPurchase:SetInfo(panel.owned and 'Выбрать' or 'Купить', eui.Font('14:SemiBold'))
        end
    end

    function PANEL:LoadStyles()
        self.styles = {}
        for id, style in pairs(eui.gang.styles) do

            self:AddStyle(style) 
        end
    end

    local font0 = eui.Font('32:Bold')
    local font1 = eui.Font('20:SemiBold')
    local colorPrice = Color(91, 227, 87)
    local colorActive = Color(87, 187, 227)
    function PANEL:AddStyle(style)
        local title = style.name
        local subtitle = DarkRP.formatMoney(style.price)

        local panel = self.content:Add('Panel')
        panel.active = false
        panel.style = style
        panel.Paint = function(panel, w, h)
            local x, y = panel:LocalToScreen(0, 0)

            draw.RoundedBox(8, 0, 0, w, h, enc.clrs.line)

            draw.SimpleTextOutlined(title, font0, w * .5, h * .1, color_white, 1, 4, 1, color_black)
            if (not panel.active) then
                draw.SimpleText(panel.owned and 'Куплено' or subtitle, font1, w * .5, h * .1, panel.owned and colorActive or colorPrice, 1, 0)
            else
                draw.SimpleText('Активно', font1, w * .5, h * .1, colorActive, 1, 0)
            end
        end

        self.styles[style.id] = panel

        local btnPurchase = panel:Add('eui.Button')
        btnPurchase:SetInfo('Сменить', eui.Font('14:SemiBold'))
        panel.btnPurchase = btnPurchase
        btnPurchase.DoClick = function(btn)
            local owned = self.styles[style.id] and self.styles[style.id].owned
            if owned then
                net.Start('eui.gang:ChangeStyle')
                    net.WriteString(style.id)
                net.SendToServer()
                return
            end
            ui.BoolRequest('ПРИОБРЕТЕНИЕ УЛУЧШЕНИЯ', 'Купить стиль за ' .. subtitle .. '? Купленный стиль остаётся у банды, переключаться можно бесплатно.', function(bool)
                if not bool then return end

                net.Start('eui.gang:ChangeStyle')
                    net.WriteString(style.id)
                net.SendToServer()
            end)
            -- jct.SimpleQuery('ПОДТВЕРЖДЕНИЕ', 'Вы уверены что хотите сменить стиль за ' .. subtitle, false, function()
            --     net.Start('eui.gang:ChangeStyle')
            --         net.WriteString(style.id)
            --     net.SendToServer()
            --     return true
            -- end).focus = true
        end

        panel.PerformLayout = function(panel, w, h)
            local child = panel:GetChild(0)
            if (IsValid(child)) then
                child:SetWide(w * .5)
                child:SetTall(eui.ScaleTall(30))
                child:SetPos(0, h * .2 - child:GetTall() * .5)
                child:CenterHorizontal()
            end
        end

        self.content:Inject(panel)

        local dmodel = panel:Add('Panel')
        dmodel:Dock(FILL)
        dmodel.entities = {}
        dmodel:SetMouseInputEnabled(false)
        dmodel.AddEntity = function(panel, model, pos, sequence, skin, bodygroups)
            local ent = ClientsideModel(model)
            if ( not IsValid( ent ) ) then return end

            ent:SetNoDraw(true)
            ent:SetPos(pos)
            ent:SetSkin(skin or 0)
            
            for id, value in pairs(bodygroups or {}) do
                ent:SetBodygroup(id, value)
            end

            local iSeq = ent:LookupSequence( sequence or "walk_all" )
            if ( iSeq <= 0 ) then iSeq = ent:LookupSequence( "WalkUnarmed_all" ) end
            if ( iSeq <= 0 ) then iSeq = ent:LookupSequence( "walk_all_moderate" ) end

            if ( iSeq > 0 ) then ent:ResetSequence( iSeq ) end
            
            table.insert(panel.entities, {
                ent = ent,
                skin = skin,
                bodygroups = bodygroups
            })
        end
        dmodel.OnRemove = function(panel)
            for _, ent in pairs(panel.entities) do
                if (IsValid(ent)) then
                    ent:Remove()
                end
            end
        end

        dmodel.vCamPos = Vector(75, 0, 50)
        dmodel.vLookatPos = Vector(0, 0, 50)
        dmodel.fFOV = 45
        dmodel.FarZ = 1000
        dmodel.colAmbientLight = Color(100, 100, 100)
        dmodel.colColor = color_white
        dmodel.DirectionalLight = {
            [0] = color_white,
            [1] = color_white,
            [2] = color_white,
            [3] = color_white,
            [4] = color_white,
            [5] = color_white,
            [6] = color_white
        }

        dmodel.Paint = function(self, w, h)
            local x, y = self:LocalToScreen( 0, 0 )

            local ang = self.aLookAngle
            if ( !ang ) then
                ang = ( self.vLookatPos - self.vCamPos ):Angle()
            end

            cam.Start3D( self.vCamPos, ang, self.fFOV, x, y, w, h, 5, self.FarZ )
        
            render.SuppressEngineLighting( true )
            render.SetLightingOrigin( Vector(0, 0, 0) )
            render.ResetModelLighting( self.colAmbientLight.r / 255, self.colAmbientLight.g / 255, self.colAmbientLight.b / 255 )
            render.SetColorModulation( self.colColor.r / 255, self.colColor.g / 255, self.colColor.b / 255 )
            render.SetBlend( ( self:GetAlpha() / 255 ) * ( self.colColor.a / 255 ) ) -- * surface.GetAlphaMultiplier()

            for i = 0, 6 do
                local col = self.DirectionalLight[ i ]
                if ( col ) then
                    render.SetModelLighting( i, col.r / 255, col.g / 255, col.b / 255 )
                end
            end

            local curparent = self
            local leftx, topy = self:LocalToScreen( 0, 0 )
            local rightx, bottomy = self:LocalToScreen( self:GetWide(), self:GetTall() )
            while ( curparent:GetParent() != nil ) do
                curparent = curparent:GetParent()
        
                local x1, y1 = curparent:LocalToScreen( 0, 0 )
                local x2, y2 = curparent:LocalToScreen( curparent:GetWide(), curparent:GetTall() )
        
                leftx = math.max( leftx, x1 )
                topy = math.max( topy, y1 )
                rightx = math.min( rightx, x2 )
                bottomy = math.min( bottomy, y2 )
                previous = curparent
            end
        
            -- Causes issues with stencils, but only for some people?
            -- render.ClearDepth()
        
            render.SetScissorRect( leftx, topy, rightx, bottomy, true )

            for _, ent in pairs(self.entities) do
                ent.ent:DrawModel()
            end

            render.SetScissorRect( 0, 0, 0, 0, false )

            render.SuppressEngineLighting( false )
            render.SetColorModulation(1, 1, 1)
            cam.End3D()
        end

        local function addModel(modelData, pos, anim)
            dmodel:AddEntity(modelData.model, pos, anim, modelData.skin, modelData.bodygroups)
        end

        local pos = {
            Vector(0, 0, 0),
            Vector(-30, -30, 0),
            Vector(-30, 30, 0)
        }

        local stand = {
            'pose_standing_01',
            nil,
            'pose_standing_02'
        }
        for i = 1, 3 do
            addModel(style.models, pos[i], stand[i])
        end
    end

    vgui.Register('eui.gang.Appearance', PANEL)
end