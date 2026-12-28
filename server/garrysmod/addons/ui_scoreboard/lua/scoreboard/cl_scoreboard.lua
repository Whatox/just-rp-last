do
    local PM = FindMetaTable('Player')
    if PM and not PM.GetDisplayRank then
        function PM:GetDisplayRank()
            if self.GetMaskedRank and self:GetMaskedRank() and self.GetFakeRank then
                return self:GetFakeRank()
            end
            return (self.GetUserGroup and self:GetUserGroup()) or (self.GetRank and self:GetRank()) or 'user'
        end
    end
end
-- "addons\\ui_scoreboard\\lua\\scoreboard\\cl_scoreboard.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local box = draw.RoundedBox
local boxe = draw.RoundedBoxEx
local dtext = draw.SimpleText
local setmaterial = surface.SetMaterial
local setdrawcolor = surface.SetDrawColor
local settextured = surface.DrawTexturedRect

surface.CreateFont("font0", {
    font = "Montserrat SemiBold",
    size = 18,
    weight = 450,
    antialias = true,
    extended = true
})

surface.CreateFont("font1", {
    font = "Montserrat SemiBold",
    size = 54,
    weight = 450,
    antialias = true,
    extended = true
})

surface.CreateFont("font2", {
    font = "Montserrat SemiBold",
    size = 20,
    weight = 450,
    antialias = true,
    extended = true
})

surface.CreateFont("font3", {
    font = "Montserrat SemiBold",
    size = 14,
    weight = 450,
    antialias = true,
    extended = true
})

surface.CreateFont("font4", {
    font = "Montserrat SemiBold",
    size = 16,
    weight = 450,
    antialias = true,
    extended = true
})

surface.CreateFont("font5", {
    font = "Montserrat SemiBold",
    size = 16,
    weight = 450,
    antialias = true,
    extended = true
})

local RNDX = include("autorun/client/rndx.lua")
local logomat = Material('cloud/hud/logo_cloud.png', 'smooth mips')
local pingmat = Material('cloud/hud/ping.png', 'smooth mips')
local gradmat = Material('cloud/hud/blur2.png', 'smooth mips')

local cloud_icons = {
    ['root'] = Material('icon16/application_xp_terminal.png'),
    ['sudo-root'] = Material('icon16/tux.png'),
    ['globaladmin'] = Material('icon16/world.png'),
    ['gl-admin'] = Material('icon16/wand.png'),
    ['curator'] = Material('icon16/award_star_add.png'),
    ['zam-curator'] = Material('icon16/award_star_gold_3.png'),
    ['st-admin'] = Material('icon16/award_star_silver_2.png'),
    ['administrator'] = Material('icon16/award_star_bronze_1.png'),
    ['moderator'] = Material('icon16/brick_add.png'),
    ['helper'] = Material('icon16/book.png'),
    ['d-sponsor'] = Material('icon16/money_dollar.png'),
    ['d-owner'] = Material('icon16/ruby.png'),
    ['d-hadmin'] = Material('icon16/bell.png'),
    ['d-sadmin'] = Material('icon16/lightning.png'),
    ['d-padmin'] = Material('icon16/star.png'),
    ['d-admin'] = Material('icon16/flag_blue.png'),
    ['d-moderator'] = Material('icon16/shield.png'),
    ['vip'] = Material('icon16/heart.png'),
    ['user'] = Material('icon16/user.png'),
    ['manager'] = Material('icon16/briefcase.png'),
    ['dep-manager'] = Material('icon16/report_user.png'),
    ['vs-sostav'] = Material('icon16/group_gear.png'),
    ['ls-sostav'] = Material('icon16/group.png'),
    ['admin'] = Material('icon16/award_star_bronze_1.png'),
    ['sponsor'] = Material('icon16/money_dollar.png'),
}
local cloud_icon_default = Material('icon16/user_gray.png')
local function rankIcon(pl)
    local g = tostring(pl:GetDisplayRank() or 'user')
    return cloud_icons[g] or cloud_icons[string.lower(g)] or cloud_icon_default
end

local AdminFuncs = {
    {
        name = 'Скопировать SteamID',
        click = function(ply)
            if ply:GetNWBool('smileface') then
                SetClipboardText(ply:GetNWString('newsid'))
                LocalPlayer():ChatPrint('[!] Скопировано!')
            else
                SetClipboardText(ply:SteamID())
                LocalPlayer():ChatPrint('[!] Скопировано!')
            end
        end,
    },
    {
        name = function(ply) return 'Ранг: ' .. ply:GetDisplayRank() end,
        click = function(ply)
            SetClipboardText(ply:GetDisplayRank())
            LocalPlayer():ChatPrint('[!] Скопировано!')
        end,
    },
    {
        name = 'Просмотреть профиль',
        click = function(ply)
            if ply:GetNWBool('smileface') then
                gui.OpenURL(ply:GetNWString('newprofile'))
            else
                ply:ShowProfile()
            end
        end,
    },
    {
        name = 'Телепортироваться',
        admin = true,
        click = function(ply)
            RunConsoleCommand('ba', 'goto', ply:SteamID())
        end,
    },
    {
        name = 'Телепортировать',
        admin = true,
        click = function(ply)
            RunConsoleCommand('ba', 'tp', ply:SteamID())
        end,
    },
    {
        name = 'Вернуть',
        admin = true,
        click = function(ply)
            RunConsoleCommand('ba', 'return', ply:SteamID())
        end,
    },
}

local function DrawRoundedBox(cornerRadius, x, y, w, h, color)
    RNDX.Draw(cornerRadius, x, y, w, h, nil, RNDX.BLUR)
    RNDX.Draw(cornerRadius, x, y, w, h, eui.Color('000000', 55))
end

local function width(w)
    return ScrW() * (w / 1920)
end

local function height(h)
    return ScrH() * (h / 1080)
end

local function CreatePlayerPanel(c, parentScroll)
    local mainPanel = vgui.Create('DPanel', parentScroll)
    mainPanel:SetTall(height(65))
    mainPanel:Dock(TOP)
    mainPanel:DockMargin(0, 0, 0, height(5))
    mainPanel:SetZPos(2)
    local isExpanded, targetHeight, animTime, animSpeed = false, height(65), 2, 2
    local headh = height(65) - height(4)

    mainPanel.Paint = function(self, w, h)
        if not IsValid(c) then self:Remove() return end
        boxe(8, 0, 0, w, h, Color(46, 46, 46, 190), true, true, true, true)
        RNDX.DrawOutlined(8, 0, 0, w, h, Color(255, 255, 255, 15), 2)
        -- фон строки, купленный игроком (C-меню -> «Фон в TAB»); если есть — вместо градиента профессии
        local hasBg = rp.tabbg and rp.tabbg.DrawRow and rp.tabbg.DrawRow(c, 2, 2, w - 4, headh - 2)
        if not hasBg then
        setmaterial(gradmat)
        setdrawcolor(ColorAlpha(team.GetColor(c:Team()), 100))
        settextured(0, 0, w, h)
        end
        setmaterial(rankIcon(c))
        setdrawcolor(255, 255, 255)
        settextured(width(64), headh / 2 - height(6), width(15), height(15))
        dtext(c:Name(), "font2", width(88), headh / 2, color_white, 0, 1)
        dtext(c:GetJobName() or team.GetName(c:Team()), "font2", width(373), headh / 2, team.GetColor(c:Team()), 1, 1)
        dtext((eui and eui.gang and eui.gang.list and c.GetGang and eui.gang.list[c:GetGang()] and eui.gang.list[c:GetGang()].name) or 'Отсутствует', "font2", width(677), headh / 2, color_white, 1, 1)
        dtext(ba.str.FormatTime(c:GetPlayTime()), "font2", width(947), headh / 2, color_white, 1, 1)
        dtext(c:Ping() .. 'ms', "font2", w - width(20), headh / 2, color_white, 2, 1)
        setmaterial(pingmat)
        setdrawcolor(255, 255, 255)
        settextured(w - surface.GetTextSize(c:Ping() .. 'ms') - width(40), headh / 2 - height(7), width(15), height(19))
    end

    local avatar = vgui.Create('RoundedAvatarImage', mainPanel)
    avatar:SetZPos(4)
    avatar:SetPlayer(c, 64)
    avatar:SetPos(width(11), height(11))
    avatar:SetSize(width(43), height(43))

    local buttonPanel = vgui.Create('DPanel', mainPanel)
    buttonPanel:SetPos(width(10), height(65))
    buttonPanel:SetSize(parentScroll:GetWide() - width(50), height(45))
    buttonPanel:SetVisible(false)
    buttonPanel.Paint = nil

    local Grid = vgui.Create('DIconLayout', buttonPanel)
    Grid:Dock(FILL)
    Grid:SetSpaceY(height(5))
    Grid:SetSpaceX(width(5))
    Grid:SetBorder(width(5))

    for _, t in ipairs(AdminFuncs) do
        if t.admin and not LocalPlayer():IsAdmin() then continue end

        local buttonText = isfunction(t.name) and t.name(c) or t.name

        local PanelCmd = vgui.Create('DButton', Grid)
        PanelCmd:SetZPos(6)
        PanelCmd:SetSize(width(163), height(33))
        PanelCmd:SetText('')
        
        PanelCmd.Paint = function(self, w, h)
            local boxcolor, txtcolor = Color(46, 46, 46, 190), Color(255, 255, 255, 25)
            if self:IsHovered() then
                boxcolor, txtcolor = Color(46, 46, 46, 220), Color(255, 255, 255, 80)
            end
            RNDX.Draw(8, 0, 0, w, h, boxcolor)
            RNDX.DrawOutlined(8, 0, 0, w, h, Color(255, 255, 255, 15), 2)

            draw.SimpleText(buttonText, "font4", w / 2, h / 2, txtcolor, 1, 1)
        end

        PanelCmd.DoClick = function() 
            t.click(c)
        end
    end

    mainPanel.OnMousePressed = function(self)
        isExpanded = not isExpanded
        targetHeight = isExpanded and height(110) or height(65)
        buttonPanel:SetVisible(isExpanded)
        animTime = 0
        timer.Simple(0.1, function()
            if IsValid(parentScroll) then parentScroll:InvalidateLayout() end
        end)
    end

    mainPanel.Think = function(self)
        if not IsValid(c) then self:Remove() return end
        if self:GetTall() ~= targetHeight then
            animTime = math.min(animTime + FrameTime() * animSpeed, 1)
            local newHeight = Lerp(animTime, self:GetTall(), targetHeight)
            self:SetTall(newHeight)
            if math.abs(self:GetTall() - targetHeight) < 1 then
                self:SetTall(targetHeight)
            end
            self:InvalidateLayout()
            if IsValid(parentScroll) then parentScroll:InvalidateLayout() end
        end
    end

    mainPanel.OnSizeChanged = function(self, w, h)
        if IsValid(buttonPanel) then
            buttonPanel:SetSize(w - width(20), height(45))
        end
    end

    return mainPanel
end

local function createScoreBoard()
    if IsValid(mainfr) then return end
    local widthh, heighth = width(1314), height(939)

    mainfr = vgui.Create('DFrame')
    mainfr:SetSize(widthh, heighth)
    mainfr:Center()
    mainfr:SetAlpha(0)
    mainfr:AlphaTo(255, 0.3)
    mainfr:MakePopup()
    mainfr:SetTitle('')
    mainfr:ShowCloseButton(false)
    mainfr:SetDraggable(false)
    mainfr:SetKeyboardInputEnabled(false)
    mainfr.Paint = function(self, w, h) 
        DrawRoundedBox(10, 0, 0, w, h) 
    end

    local header = vgui.Create('DPanel', mainfr)
    header:SetSize(width(1290), height(69))
    header:SetPos(width(25), height(24))
    header.Paint = function(self, w, h)
        setmaterial(logomat)
        setdrawcolor(255, 255, 255)
        local lw, lh = w * 0.178, h * 0.75 -- чуть меньше, чтобы не казался растянутым
        settextured(w * 0.49 - lw / 2, -h * 0.02, lw, lh)
        dtext('Общий онлайн: ' .. player.GetCount(), "font4", w * 0.45, h * 0.88, color_white, 0, 1)
    end

    local ppanel = vgui.Create('DPanel', mainfr)
    ppanel:SetSize(width(1246), height(895))
    ppanel:SetPos(width(27), height(114))
    ppanel.Paint = function(self, w, h)
        local pad = width(107)
        dtext('Никнейм', "font3", pad - 7, height(27), color_white)
        pad = pad + width(250)
        dtext('Профессия', "font3", pad, height(27), color_white)
        pad = pad + width(300)
        dtext('Организация', "font3", pad, height(27), color_white)
        pad = pad + width(280)
        dtext('Время', "font3", pad, height(27), color_white)
        pad = pad + width(300)
        dtext('Пинг', "font3", pad - width(43), height(27), color_white)
    end

    local playersPanel = vgui.Create('DPanel', ppanel)
    playersPanel:SetSize(width(1246), height(860))
    playersPanel:SetPos(width(5), -height(5))
    playersPanel.Paint = nil

    local Scroll = vgui.Create("DScrollPanel", playersPanel)
    Scroll:Dock(FILL)
    Scroll:DockMargin(width(5), height(55), width(5), height(50))
    Scroll:DockPadding(0, 0, width(35), 0)
    Scroll.Paint = nil
    local bar = Scroll.VBar
    bar:SetWide(width(3))
    bar:SetHideButtons(true)
    bar.Paint = function(_, w, h) end
    bar.btnGrip.Paint = function(_, w, h) end

    -- игроки сгруппированы по категориям профессий (порядок — как в списке профессий)
    local teams = rp and rp.teams or {}
    local catOrder, catIdx = {}, {}
    for t = 1, table.maxn(teams) do
        local job = teams[t]
        local cat = job and job.category or 'Разное'
        if job and not catIdx[cat] then
            catOrder[#catOrder + 1] = cat
            catIdx[cat] = #catOrder
        end
    end
    local function catOf(pl)
        local job = teams[pl:Team()]
        return job and job.category or 'Разное'
    end
    local function idx(cat) return catIdx[cat] or 999 end

    local players = player.GetAll()
    table.sort(players, function(a, b)
        local ca, cb = idx(catOf(a)), idx(catOf(b))
        if ca ~= cb then return ca < cb end
        if a:Team() ~= b:Team() then return a:Team() < b:Team() end
        return a:Name() < b:Name()
    end)

    -- явный порядок докинга: заголовок категории всегда над её игроками
    local z = 10
    local lastCat
    for _, c in ipairs(players) do
        local cat = catOf(c)
        if cat ~= lastCat then
            lastCat = cat
            local n = 0
            for _, p in ipairs(players) do if catOf(p) == cat then n = n + 1 end end
            local head = vgui.Create('DPanel', Scroll)
            head:Dock(TOP)
            z = z + 1
            head:SetZPos(z)
            head:SetTall(height(34))
            head:DockMargin(0, height(4), 0, height(5))
            local col = team.GetColor(c:Team())
            head.Paint = function(_, w, h)
                RNDX.Draw(6, 0, 0, w, h, Color(30, 30, 30, 200))
                RNDX.Draw(2, 0, height(7), width(4), h - height(14), col)
                dtext(cat .. '  ·  ' .. n, "font3", width(16), h / 2, color_white, 0, 1)
            end
        end
        z = z + 1
        local row = CreatePlayerPanel(c, Scroll)
        if IsValid(row) then row:SetZPos(z) end
    end
end

hook.Add('ScoreboardShow', 'SC.Create', function()
    createScoreBoard()
    return false
end)

hook.Add('ScoreboardHide', 'SC.Hide', function()
    if IsValid(mainfr) then
        mainfr:AlphaTo(0, 0.2, 0, function() mainfr:Remove() end)
    end
end)

hook.Add("OnContextMenuClose", "CloseScoreboard", function()
    if IsValid(mainfr) then mainfr:Close() end
end)
