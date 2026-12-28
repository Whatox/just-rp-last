-- "addons\\ui_f4\\lua\\autorun\\client\\cl_f4menu.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher
local RNDX = include("autorun/client/rndx.lua")
local drawbox = RNDX.Draw
local drawmaterial = RNDX.DrawMaterial
local drawoutline = RNDX.DrawOutlined
local drawdash = RNDX.DrawDashedOutline

local newcols = {
    gr = Color(41,41,41),
    gr1 = Color(24,24,24),
    gr2 = Color(121,121,121),
    green = Color(0,130,30,240),
    red = Color(144,38,38),
}

local verhknop = Color(32,32,32)
local orgbutscolor = Color(20,20,20)

local function boolToString(bool)
    return bool and "1" or "0"
end

local function s(y)
    local scrW, scrH = ScrW(), ScrH()

    return math.Round(y * math.min(scrW, scrH) / 1080)
end

local function AddIcon(material, x, y, w, h, color)
    surface.SetDrawColor(color)
    surface.SetMaterial(material)
    surface.DrawTexturedRect(x, y, w, h)
end

local function NewClose(pnl)

    pnl:SetMouseInputEnabled(false)
    pnl:SetKeyboardInputEnabled(false)

    pnl:AlphaTo(0, 0.4, 0, function(data, panel)
        if IsValid(pnl) then
            pnl:Remove()
        end
    end)
end

function width( x )
    return x / 1920 * ScrW()
end

function height( y )
    return y / 1080 * ScrH()
end

function LerpColor( fr, cstart, cend )
    return Color( Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a, cend.a) )
end

local addl, marginBoth = s(5), s(37)

local function wordwrap(str, font, maxWidth)
    surface.SetFont(font)
    local words = string.Explode(" ", str)
    local lines = {""}
    local currentLine = 1

    for _, word in ipairs(words) do
        local width, _ = surface.GetTextSize(lines[currentLine] .. " " .. word)

        if width <= maxWidth then
            lines[currentLine] = lines[currentLine] .. " " .. word
        else
            currentLine = currentLine + 1
            lines[currentLine] = word
        end
    end

    return table.concat(lines, "\n")
end

local function FormatTime(seconds)
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = math.floor(seconds % 60)
    return string.format("%02d:%02d:%02d", h, m, s)
end

-- у тебя тут рп было

function GetJobModel(index)

	local job = rp.teams[index]



	if isstring(job.model) then

		return job.model

	end



	local index = cvar.GetValue('TeamModel' .. job.name)

	if isnumber(index) and util.IsValidModel(job.model[index]) then

		return job.model[index]

	end



	return job.model[1]

end


-- тут тоже был рп
function SetJobModel(index, modelIndex)

	local job = rp.teams[index]



	cvar.SetValue('TeamModel' .. job.name, modelIndex)

end

local backgr_main, backgr_jobs, backgr_right, backgr_items, listPnl, listPnl2, backgr_achievments, backgr_skills, backgr_rules, backgr_orgs, backgr_settings, fr_z, backgr_orgs, topp, bonusesfr
local function cleanPanels()
    if backgr_main ~= nil and backgr_main:IsValid() then
        backgr_main:Remove()
    end

    if backgr_cases ~= nil and backgr_cases:IsValid() then
        backgr_cases:Remove()
    end
    if IsValid(csBtnGlobal) then csBtnGlobal.active = false end

    if backgr_jobs ~= nil and backgr_jobs:IsValid() then
        backgr_jobs:Remove()
    end

    if topp ~= nil and topp:IsValid() then
        topp:Remove()
    end

    if backgr_items ~= nil and backgr_items:IsValid() then
        backgr_items:Remove()
    end

    if backgr_achievments ~= nil and backgr_achievments:IsValid() then
        backgr_achievments:Remove()
    end

    if backgr_skills ~= nil and backgr_skills:IsValid() then
        backgr_skills:Remove()
    end

    if backgr_rules ~= nil and backgr_rules:IsValid() then
        backgr_rules:Remove()
    end

    if backgr_settings ~= nil and backgr_settings:IsValid() then
        backgr_settings:Remove()
    end

    if backgr_orgs ~= nil and backgr_orgs:IsValid() then
        backgr_orgs:Remove()
    end

    if fr_z ~= nil and fr_z:IsValid() then
        fr_z:Remove()
    end

    if bonusesfr ~= nil and bonusesfr:IsValid() then
        bonusesfr:Remove()
    end
end




local navbar = {
    items = {
       	 --{
         --    name = 'Действия';
        --     icon = Material('f4/actions.png');
        -- };

        {
            name = 'Профессии';
            icon = Material('cloud/f4/briefcase.png', 'smooth mips');
        };

        {
            name = 'Магазин';
            icon = Material('cloud/f4/shop.png', 'smooth mips');
        };

        {
            name = 'Донат';
            icon = Material('cloud/f4/moneybag.png', 'smooth mips');
        };
        
        {
            name = 'Организация';
            icon = Material('cloud/f4/users.png', 'smooth mips');
        };

        /*{
            name = 'Боевой пропуск';
            icon = Material('cloud/f4/ticket.png', 'smooth mips');
        };*/

        {
            name = 'Модели';
            icon = Material('cloud/f4/shirt.png', 'smooth mips');
        };

        -- {
        --     name = 'Кейсы';
        --     icon = Material('f4/attache-case.png');
        -- };

        -- {
        --     name = 'Боевой пропуск';
        --     icon = Material('f4/id-card.png');
        -- };

        --{
        --    name = 'Достижения';
        --    icon = Material('f4/medal.png');
        --};

        -- {
        --     name = 'Скиллы';
        --     icon = Material('f4/crossfit.png');
        -- };

        -- {
        --     name = 'Бонусы';
        --     icon = Material('f4/gift.png');
        -- };

        -- {
        --     name = 'Квесты';
        --     icon = Material('f4/task.png');
        -- };
        {
            name = 'Карты';
            icon = Material('cloud/f4/cards.png', 'smooth mips');
        };
        {
            name = 'Бонусы';
            icon = Material('cloud/f4/gift.png', 'smooth mips');
        };
        {
            name = 'JUSTBET';
            icon = Material('cloud/f4/casino.png', 'smooth mips');
        };
        {
            name = 'Группа VK';
            icon = Material('cloud/f4/vk.png', 'smooth mips');
        };
        {
            name = 'Telegram канал';
            icon = Material('cloud/f4/telegram.png', 'smooth mips');
        };
        {
            name = 'Discord сервер';
            icon = Material('cloud/f4/discord.png', 'smooth mips');
        };
        /*{
            name = 'Контент';
            icon = Material('f4/task.png');
        };*/
        {
            name = 'Правила';
            icon = Material('cloud/f4/news.png', 'smooth mips');
        };
        {
            name = 'Настройки';
            icon = Material('cloud/f4/settings.png', 'smooth mips');
        };
        /*{
            name = 'Аукцион построек';
            icon = Material('f4/task.png');
        };*/


        -- {
        --     name = 'Наши группы';
        --     icon = Material('f4/link.png');
        -- };

        -- {
        --     name = 'Статистика';
        --     icon = Material('f4/statistics.png');
        -- };
    };
    items_sorted = {};
    buttons = {};
}

local mats = {
    deposit = Material('f4/plus.png');
    dmoney = Material('f4/coin.png', "smooth mips");
    -- search = Material('f4/poisk.png');
}

local orgbuts = {
    {
        name = 'Информация',
        icon = '',
        func = function()
            if IsValid(backgr_orgs.desc) then backgr_orgs.desc:Remove() end

            frdescpanel()
        end,
    },
    {
        name = 'Изменить цвет',
        icon = '',
        check = function()
            return LocalPlayer():GetOrgData().Perms.Owner
        end,
        func = function()
            if IsValid(backgr_orgs.desc) then backgr_orgs.desc:Remove() end

            frcolorpanel()
        end,
    }, 
    {
        name = 'Ранги',
        icon = '',
        check = function()
            return LocalPlayer():GetOrgData().Perms.Owner
        end,
        func = function()
            if IsValid(backgr_orgs.desc) then backgr_orgs.desc:Remove() end

            frorgspanel()
        end,
    }, 
    {
        name = 'Улучшения',
        icon = '',
        func = function()
            if IsValid(backgr_orgs.desc) then backgr_orgs.desc:Remove() end

            frupgradepanel()
        end,
    }, 
}
local col_b = Color(0,0,0,200)
local col_b2 = Color(0,0,0,100)
local col_kategory = Color(18,18,18)
local col_kategory2 = Color(16,16,16)
local col_rules = Color(22,22,22)
local col_frrules = Color(19,19,19)
local col_frsetting = Color(19,19,19,127)
local col_scroll = Color(26,27,27)
local col_scrollbtn = ui.col.SUP:Copy()
local color_disabled = ui.col.FlatBlack:Copy()
color_disabled.a = 255
local color_but = ui.col.DarkGreen:Copy()
color_but.a = 240

local color_canafford = ui.col.DarkGreen:Copy()
color_canafford.a = 100
local color_cannotafford = ui.col.Red:Copy()
color_cannotafford.a = 100
local color_maxed = ui.col.SUP:Copy()
color_maxed.a = 100

local col = {
    white = Color(255, 255, 255);
    white_hover = Color(255, 255, 255, 100);
    fon = Color(30, 30, 30, 230);
    vozlenika = Color(18,18,18);
    black = Color(12,12,12);
    black2 = Color(24,24,24);
    black3 = Color(30, 30, 30);
    black4 = Color(17, 17, 17, 200);
    gray = Color(167,49,49);
    rose = Color(128,41,41);
}

local categoriess = {
    ['Гражданские'] = true;
    ['Разное'] = true;
    ['Поликлиника'] = true;
    ['Военные'] = true;
    ['ФСИН'] = true;
    ['Криминал'] = true;
    ['Правительство'] = true;
    ['Полиция'] = true;
}

local categorySettings = {
    ['ГЛАВНОЕ'] = {'f4_set',{'Other','Другое','Третье лицо','Худ'}},
    ['ЗВУКИ'] = {'f4_set','Медиа Плеер'},
    ['ИГРОВОЙ ЧАТ'] = {'f4_set','Чат'},
    ['БИНД КЛАВИШ'] = {'f4_bind','bind'},
    ['ПРИЦЕЛ'] = {'f4_crosshair','crosshair'},
    ['ЦВЕТА'] = {'f4_colors','colors'}
}

local orderedCategoriesSettings = {
    'ГЛАВНОЕ',  
    'ЗВУКИ',
    'ИГРОВОЙ ЧАТ',
    'БИНД КЛАВИШ',
    'ПРИЦЕЛ',
    'ЦВЕТА',
}

local donatebuts = {
    {
        icon = 'cloud/f4/priveleges.png',
        name = 'Привилегии',
        open = '[1] Привилегии',
        id = 'groups',
    },
   /*
    {
        icon = 'cloud/f4/',
        name = 'Валюта',
        open = '[2] Деньги',
        id = 'money',
    },*/ 
    {
        icon = 'cloud/f4/guns.png',
        name = 'Оружие',
        open = '[4] Оружие навсегда',
        id = 'weapons',
    },
    {
        icon = 'cloud/f4/knives.png',
        name = 'Ножи',
        open = '[6] Ножи',
        id = 'knifes',
    },
    {
        icon = 'cloud/f4/briefcase.png',
        name = 'Профессии',
        open = '[7] Профессии',
        id = 'jobs',
    },
    {
        icon = 'cloud/f4/other.png',
        name = 'Остальное',
        open = '[5] Предметы',
        id = 'other',
    },
    {
        icon = 'cloud/f4/cars.png',
        name = 'Машины',
        open = '[6] Машины',
        id = 'cars',
    },
}

local function CButtonPaint(self, w, h, text, icon, fontscale)

    text = text or ""

    local fNum = tonumber(fontscale) or 18
    if fNum < 1 then fNum = 18 end

    local fSize = math.Round(fNum)
    local fontName = "MKfont." .. fSize

    surface.SetFont(fontName)
    local textWidth, textHeight = surface.GetTextSize(text)

    textWidth = textWidth or 0

    local iconSize = 12
    local spacing = 10
    local minPadding = 15

    local isValidIcon = false
    if icon then
        if isstring(icon) or type(icon) == "IMaterial" then
            isValidIcon = true
        end
    end

    if self.disabled then
        local totalWidth = isValidIcon and (iconSize + spacing + textWidth) or (spacing + textWidth)
        local padding = math.max(minPadding, (w - totalWidth) * 0.5)
        local textX = isValidIcon and (padding + iconSize + spacing) or (padding + spacing)

        drawbox(8, 0, 0, w, h, Color(24, 22, 23))

        draw.SimpleText(text, fontName, textX, h * .5, Color(255, 255, 255, 128), 0, 1)
        return
    end

    self.lerpHover = self.lerpHover or 0
    self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime() * 3 or self.lerpHover - FrameTime() * 3, 0, 1)

    drawbox(8, 0, 0, w, h, LerpColor(self.lerpHover, Color(24, 22, 23), Color(171, 43, 42)))

    local imageAlpha = Lerp(self.lerpHover, 0, 128)

    drawmaterial(0, 0, 0, w, h, Color(255, 255, 255, imageAlpha), Material("cloud/f4/button.png"))

    local totalWidth = isValidIcon and (iconSize + spacing + textWidth) or (spacing + textWidth)
    local padding = math.max(minPadding, (w - totalWidth) * 0.5)

    if isValidIcon then

        drawmaterial(0, padding, h * .5 - iconSize * .5, iconSize, iconSize, Color(255, 255, 255, Lerp(self.lerpHover, 128, 255)), icon)
    end

    local textX = isValidIcon and (padding + iconSize + spacing) or (padding + spacing)

    draw.SimpleText(text, fontName, textX, h * .5, LerpColor(self.lerpHover, Color(255, 255, 255, 128), color_white), 0, 1)

    local outlineAlpha = Lerp(self.lerpHover, 0, 50)
    drawoutline(8, 0, 0, w, h, Color(255, 255, 255, outlineAlpha), 1)
end

local function CLeftButtonPaint(self,w,h,text,icon)
    self.lerpHover = self.lerpHover or 0
    self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)
    drawbox(8,0,0,w,h,Color(217,217,217,7))
    if self.lerpHover > 0.01 then
        local hoverAlpha = 255 * self.lerpHover
        drawbox(8,0,0,w,h,Color(171,43,42, hoverAlpha))
    end
    local imageAlpha = Lerp(self.lerpHover, 0, 128)
    if imageAlpha > 1 then
        drawmaterial(0,0,0,w,h,Color(255,255,255,imageAlpha),Material("cloud/f4/button.png"))
    end
    surface.SetFont("MKfont.18")
    local textWidth = select(1, surface.GetTextSize(text))
    local iconSize = 22
    local iconPadding = 17
    local textSpacing = 13
    local iconX = iconPadding
    local iconY = h * 0.5 - iconSize * 0.5
    local textX = iconX + iconSize + textSpacing
    local textY = h * 0.5
    if icon then
        drawmaterial(0, iconX, iconY, iconSize, iconSize, Color(255,255,255,Lerp(self.lerpHover, 128, 255)), icon)
    end
    draw.SimpleText(text, "MKfont.18", textX, textY, LerpColor(self.lerpHover,Color(255,255,255,128),color_white), 0, 1)
    local outlineAlpha = Lerp(self.lerpHover, 0, 50)
    drawoutline(8,0,0,w,h,Color(255,255,255,outlineAlpha),1)
end

local function CCatButtonPaint(self, w, h, text, icon)
    self.lerpHover = self.lerpHover or 0
    local isTarget = self:IsHovered() or self.active
    self.lerpHover = math.Clamp(isTarget and self.lerpHover + FrameTime()*6 or self.lerpHover - FrameTime()*6, 0, 1)
    drawbox(8, 0, 0, w, h, Color(16,16,16,204))
    RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
    if self.lerpHover > 0.01 then
        local hoverAlpha = 255 * self.lerpHover
        drawbox(8, 0, 0, w, h, Color(171,43,42, hoverAlpha))
    end
    local imageAlpha = Lerp(self.lerpHover, 0, 128)
    if imageAlpha > 1 then
        drawmaterial(0,0,0,w,h,Color(255,255,255,imageAlpha),Material("cloud/f4/button.png"))
    end
    surface.SetFont("MKfont.18")
    local textColor = LerpColor(self.lerpHover, Color(255,255,255,128), color_white)
    if icon then
        local iconSize = 22
        local iconPadding = 15
        local textSpacing = 10
        local iconX = iconPadding
        local iconY = h * 0.5 - iconSize * 0.5
        local textX = iconX + iconSize + textSpacing
        drawmaterial(0, iconX, iconY, iconSize, iconSize, Color(255,255,255,Lerp(self.lerpHover, 128, 255)), icon)
        draw.SimpleText(text, "MKfont.18", textX, h * 0.5, textColor, 0, 1)
    else
        draw.SimpleText(text, "MKfont.18", w * 0.5, h * 0.5, textColor, 1, 1)
    end
    local outlineAlpha = Lerp(self.lerpHover, 0, 50)
    if outlineAlpha > 1 then
        drawoutline(8,0,0,w,h,Color(255,255,255,outlineAlpha),1)
    end
end

local function CPickJobButtonPaint(self, w, h, text)
    self.lerpHover = self.lerpHover or 0
    self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*6 or self.lerpHover - FrameTime()*6, 0, 1)

    drawbox(8, 0, 0, w, h, Color(16, 16, 16, 204))

    if self.lerpHover > 0.01 then
        local hoverAlpha = 255 * self.lerpHover
        drawbox(8, 0, 0, w, h, Color(171,43,42, hoverAlpha))
    end

    local imageAlpha = Lerp(self.lerpHover, 0, 128)
    if imageAlpha > 1 then
        drawmaterial(0, 0, 0, w, h, Color(255,255,255,imageAlpha), Material("cloud/f4/button.png"))
    end

    local txtCol = LerpColor(self.lerpHover, Color(255,255,255,128), color_white)
    draw.SimpleText(text, "MKfont.18", w * 0.5, h * 0.5, txtCol, 1, 1)

    local grayAlpha = Lerp(self.lerpHover, 25, 0)
    if grayAlpha > 1 then
        drawoutline(8, 0, 0, w, h, Color(255, 255, 255, grayAlpha), 2)
    end

    local outlineAlpha = Lerp(self.lerpHover, 0, 50)
    if outlineAlpha > 1 then
        drawoutline(8, 0, 0, w, h, Color(255,255,255,outlineAlpha), 1)
    end
end

local fr, beauty
net.Receive('F4Menu:VGUI', function()
    if IsValid(fr) then
        fr:Remove()
    end
    local p = LocalPlayer()
    navbar.buttons = {}
    
    local categories = {}
    local ammos = table.Copy(rp.ammoTypes)
    table.SortByMember(ammos, 'price', true)
    for i, data in pairs(ammos) do
        local tc = data.category or "Патроны"
        categories[tc] = categories[tc] or {}
        categories[tc][i] = data
    end

    local shipments = table.Copy(rp.shipments)
    table.SortByMember(shipments, 'price', true)
    for i, data in pairs(shipments) do
        local tc = data.category or "Оружия"
        if (data.allowed[p:Team()] == true) and ((not data.customCheck) or data.customCheck(p)) then
            categories[tc] = categories[tc] or {}
            categories[tc][i] = data
        end
    end

    local entsSorted = table.Copy(rp.entities)
    table.SortByMember(entsSorted, 'price', true)
    for i, data in pairs(entsSorted) do
        if (data.allowed[p:Team()] == true) and ((not data.customCheck) or data.customCheck(p)) then
            categories[data.catagory] = categories[data.catagory] or {}
            table.insert(categories[data.catagory], data)
        end
    end

    local count = 1
    local scount = 1

    local dmoney = LocalPlayer():GetNWInt("kyl_balance", tonumber(balance))
    local scrw, scrh = ScrW(), ScrH()

    fr = vgui.Create('EditablePanel')
    fr:SetSize(scrw, scrh)
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.4)
    fr:MakePopup()

    fr.OnKeyCodeReleased = function(self, key)
        if key == KEY_F4 then
            NewClose(fr)
        elseif key == KEY_ESCAPE then
            NewClose(fr)
            gui.HideGameUI()
        end
    end

    fr.Paint = function(self, w, h)
        RNDX.DrawBlur(0, 0, w, h)
        drawbox(0, 0, 0, w, h, Color(14, 15, 18, 224))
    end

    local left = fr:Add('Panel')
    left:Dock(LEFT)
    left:DockMargin(s(50),s(41),s(0),s(37))
    left:SetWide(s(300))

    left.Paint = function(self, w, h)
        drawbox(12, 0, 0, w, h, Color(16, 17, 20, 225))
        drawoutline(12, 0, 0, w, h, Color(255, 255, 255, 24), 1)
    end

    local logo_panel = left:Add('DPanel')
    logo_panel:Dock(TOP)
    logo_panel:SetTall(s(134))

    logo_panel.Paint = function(self, w, h)
        drawmaterial(0, w / 2 - s(229) / 2, s(44), s(229), s(57), Color(255, 255, 255), Material("cloud/f4/logo.png", "smooth mips"))
        drawbox(0, s(21), h - s(8), w - s(42), 1, Color(255, 255, 255, 16))
    end

    --- 
    local top = fr:Add('Panel')
    top:Dock(TOP)
    top:SetTall(s(93))

    local info = fr:Add('Panel')
    info:Dock(TOP)
    info:SetTall(s(100))

    local textGroup = info:Add("Panel")
    textGroup:Dock(LEFT)
    textGroup:SetWide(s(400))
    textGroup:DockMargin(s(31), s(4), 0, 0)

    local tName = textGroup:Add('DLabel')
    tName:Dock(TOP)
    tName:SetFont('MKfont.36')
    tName:SetTextColor( col.white )
    tName:SetText('')
    tName:SizeToContents()

    local tDesc = textGroup:Add('DLabel')
    tDesc:Dock(TOP)
    tDesc:DockMargin(s(2), s(4), 0, 0)
    tDesc:SetFont('MKfont.16')
    tDesc:SetTextColor( ColorAlpha(col.white,123) )
    tDesc:SetText('')
    tDesc:SetWrap(true)
    tDesc:SetAutoStretchVertical(true)
    
    local close = top:Add("EditablePanel", fr)
    close:Dock(RIGHT)
    close:DockMargin(0, s(40), s(40), s(0))
    close:SetSize( s(126)+addl, s(54) )
    close:SetPos( fr:GetWide()-s(29)-s(90), s(35) )
    close:SetCursor"hand"

    local _w, rM = s(38), s(7)
    close.lerpHover = 0

    close.Paint = function(self,w,h)
        CButtonPaint(self,w,h,"Выйти",Material("cloud/f4/close.png"))
    end
    close.OnMousePressed = function()
        NewClose(fr)
    end

        
    local separator = top:Add("Panel")
    separator:Dock(RIGHT)
    separator:SetWide(1)
    separator:DockMargin(s(20), s(53), s(20), s(13)) 

    separator.Paint = function(s,w,h)
        surface.SetDrawColor(217,217,217,7)
        surface.DrawRect(0,0,w,h)
    end

    local code = top:Add('DButton')
    code:Dock(RIGHT)
    code:DockMargin(0, s(40), 0, 0) 
    code:SetWide(s(204))
    code:SetText('')
    code.Paint = function(self, w, h)
        CButtonPaint(self,w,h,"Ввести промокод",Material("cloud/f4/plus.png"))
    end
    code.OnMousePressed = function()
        RunConsoleCommand('promo')
    end
    
    local deposit = top:Add('DButton')
    deposit:Dock(RIGHT)
    deposit:DockMargin(0, s(40), s(20), 0)
    deposit:SetWide(s(161))
    deposit:SetText('')
    deposit.Paint = function(self, w, h)
        CButtonPaint(self,w,h,"Пополнить",Material("cloud/f4/plus.png"))
    end
    deposit.DoClick = function()
        fr:Remove()
        RunConsoleCommand('pop')
    end
    
    top.Paint = function(self, w, h)
            --DrawRoundedBox(0, 0, 0, w, h, col.black2)
        surface.SetFont('MKfont.20')
        local tw, _ = surface.GetTextSize("dmoney")
        draw.SimpleText(dmoney, 'MKfont.20',  w - deposit:GetWide() - close:GetWide() - code:GetWide() - s(166), h * 0.69, col.white, 2, 1)
        drawmaterial(0,w - deposit:GetWide() - close:GetWide() - code:GetWide() - separator:GetWide() - s(155), h * 0.55,s(28), s(28), col.white, Material("cloud/f4/rubles.png", "mips smooth"))
    end

    -- кнопки ужимаются, чтобы все поместились в колонку
    local navCount = 0
    for _, v in ipairs(navbar.items) do
        if not v.check or v.check() then navCount = navCount + 1 end
    end
    navCount = navCount + 2 -- BATTLEPASS_SNOW_BTN + CASES_F4_BTN
    local navStep = math.min(s(66), math.floor((scrh - s(41) - s(37) - s(134) - s(8)) / math.max(navCount, 1)))
    local navGap = math.min(s(12), math.floor(navStep * 0.18))

    local donateNavIdx = nil
    for i = 1, #navbar.items do
        local v = navbar.items[i]
        if v.check and not v.check() then continue end
        if v.name == 'Донат' then donateNavIdx = i continue end 

        local item = left:Add('DButton')
        item:Dock(TOP)
        item:SetTall(navStep - navGap)
        item:DockMargin( s(21), 0, s(21), navGap)
        item:SetText('')
        item.num = i

        item.Paint = function(self, w, h)
            --AddIcon(v.icon, s(30), h * 0.5 - 20 * 0.5, 21, 20, self.active and col.rose or self.Hovered and col.black or col.gray)
            --draw.SimpleText(v.name, 'MKfont.20', s(80), h * 0.5, self.active and col.rose or self.Hovered and col.black or col.gray, 0, 1)
            CLeftButtonPaint(self,w,h,v.name,v.icon)
            --draw.SimpleText(self.active and '<' or '>', 'MKfont.20', w - s(22), h * 0.5, self.active and col.rose or self.Hovered and col.black or col.gray, 2, 1)
            if item.num == #navbar.items then return end
        end

        if i == 1 then
            item.active = false
        end
        
        navbar.buttons[i] = item
    end

    -- Вкладка «Кейсы» (CASES_F4_BTN — встроена в F4 рядом с разделами слева)
    do
        local csBtn = left:Add('DButton')
        csBtnGlobal = csBtn
        csBtn:Dock(TOP)
        csBtn:SetTall(navStep - navGap)
        csBtn:DockMargin(s(21), 0, s(21), navGap)
        csBtn:SetText('')
        local caseTabIcon = Material('cloud/f4/gift.png', 'smooth mips')
        csBtn.Paint = function(self, w, h)
            CLeftButtonPaint(self, w, h, 'Кейсы', caseTabIcon)
        end
        csBtn.DoClick = function()
            surface.PlaySound('ui/buttonclickrelease.wav')
            for i = 1, #navbar.buttons do
                if IsValid(navbar.buttons[i]) then navbar.buttons[i].active = false end
            end
            cleanPanels()
            csBtn.active = true
            tName:SetText('КЕЙСЫ')
            tName:SizeToContentsX()
            tDesc:SetText('Открывайте кейсы за донат-рубли и выбивайте редкие награды')
            tDesc:SizeToContentsX()
            backgr_cases = fr:Add('Panel')
            backgr_cases:Dock(FILL)
            backgr_cases:DockMargin(s(31), s(10), s(40), s(37))
            if upui and upui.f4 and upui.f4.MountCases then
                upui.f4.MountCases(backgr_cases)
            end
        end
    end

    -- Выделенная вкладка BATTLEPASS (синее свечение + анимация снежинок при наведении)
    do
        local bpBtn = left:Add('DButton')
        bpBtn:Dock(TOP)
        bpBtn:SetTall(navStep - navGap)
        bpBtn:DockMargin(s(21), s(4), s(21), navGap)
        bpBtn:SetText('')
        local flakes = {}
        for k = 1, 14 do
            flakes[k] = { x = math.Rand(4, 240), y = math.Rand(0, 54), r = math.Rand(1.2, 2.6), spd = math.Rand(18, 42), drift = math.Rand(-10, 10) }
        end
        bpBtn.Paint = function(self, w, h)
            self._h = math.Approach(self._h or 0, self:IsHovered() and 1 or 0, FrameTime() * 6)
            local bgCol = Color(
                Lerp(self._h, 24, 42),
                Lerp(self._h, 68, 138),
                Lerp(self._h, 130, 235),
                240
            )
            drawbox(8, 0, 0, w, h, bgCol)
            drawoutline(8, 0, 0, w, h, Color(115, 200, 255, math.floor(Lerp(self._h, 110, 240))), 1)

            local ft = FrameTime()
            local alphaBoost = Lerp(self._h, 85, 235)
            for _, fl in ipairs(flakes) do
                fl.y = fl.y + fl.spd * (1 + self._h * 1.4) * ft
                fl.x = fl.x + fl.drift * ft
                if fl.y > h + 4 then fl.y = -4 fl.x = math.Rand(6, w - 6) end
                if fl.x < 0 then fl.x = w elseif fl.x > w then fl.x = 0 end
                drawbox(fl.r, fl.x, fl.y, fl.r * 2, fl.r * 2, Color(230, 245, 255, alphaBoost))
            end

            if FlatIcons then
                FlatIcons.Draw('snow', s(24), math.Round(h * 0.5 - s(10)), s(20), Color(220, 245, 255))
            end
            draw.SimpleText('BATTLEPASS', 'MKfont.20', s(56), h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        bpBtn.DoClick = function()
            surface.PlaySound('ui/buttonclickrelease.wav')
            NewClose(fr)
            RunConsoleCommand('cloudpass')
        end
    end

    -- Выделенная вкладка ДОНАТ (после BATTLEPASS: золотое свечение + летающие золотые частицы и ₽)
    if donateNavIdx then
        local dv = navbar.items[donateNavIdx]
        local donBtn = left:Add('DButton')
        donBtn:Dock(TOP)
        donBtn:SetTall(navStep - navGap)
        donBtn:DockMargin(s(21), s(4), s(21), navGap)
        donBtn:SetText('')
        donBtn.num = donateNavIdx
        local coins = {}
        for k = 1, 14 do
            coins[k] = {
                x = math.Rand(10, 240),
                y = math.Rand(4, 52),
                sz = math.Rand(1.6, 3.0),
                spd = math.Rand(14, 32),
                drift = math.Rand(-9, 9),
                isRub = (k % 3 == 0),
            }
        end
        donBtn.Paint = function(self, w, h)
            local target = (self.active or self:IsHovered()) and 1 or 0
            self._h = math.Approach(self._h or 0, target, FrameTime() * 6)
            local bgCol = Color(
                Lerp(self._h, 148, 220),
                Lerp(self._h, 102, 162),
                Lerp(self._h, 18, 30),
                242
            )
            drawbox(8, 0, 0, w, h, bgCol)
            drawoutline(8, 0, 0, w, h, Color(255, 224, 115, math.floor(Lerp(self._h, 135, 250))), 1)

            local ft = FrameTime()
            local alphaBoost = Lerp(self._h, 95, 235)
            for _, c in ipairs(coins) do
                c.y = c.y - c.spd * (1 + self._h * 1.2) * ft
                c.x = c.x + c.drift * ft
                if c.y < -6 then c.y = h + 6 c.x = math.Rand(8, w - 8) end
                if c.x < 0 then c.x = w elseif c.x > w then c.x = 0 end
                if c.isRub then
                    draw.SimpleText('₽', 'MKfont.12', c.x, c.y, Color(255, 242, 175, alphaBoost), 1, 1)
                else
                    drawbox(c.sz, c.x, c.y, c.sz * 2, c.sz * 2, Color(255, 232, 140, alphaBoost))
                end
            end

            if dv.icon and not dv.icon:IsError() then
                drawmaterial(0, s(24), math.Round(h * 0.5 - s(10)), s(20), s(20), Color(255, 248, 210), dv.icon)
            end
            draw.SimpleText('Донат', 'MKfont.20', s(56), h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        navbar.buttons[donateNavIdx] = donBtn
    end

    local function drawRingGauge(cx, cy, r, th, frac, col)
        local seg = 48
        draw.NoTexture()
        surface.SetDrawColor(Color(255, 255, 255, 22))
        local ri = r - th
        for i = 0, seg - 1 do
            local a1, a2 = math.rad(-90 + i / seg * 360), math.rad(-90 + (i + 1) / seg * 360)
            surface.DrawPoly({
                {x = cx + math.cos(a1) * r, y = cy + math.sin(a1) * r},
                {x = cx + math.cos(a2) * r, y = cy + math.sin(a2) * r},
                {x = cx + math.cos(a2) * ri, y = cy + math.sin(a2) * ri},
                {x = cx + math.cos(a1) * ri, y = cy + math.sin(a1) * ri},
            })
        end
        local n = math.floor(seg * math.Clamp(frac, 0, 1) + 0.5)
        if n <= 0 then return end
        surface.SetDrawColor(col)
        for i = 0, n - 1 do
            local a1, a2 = math.rad(-90 + i / seg * 360), math.rad(-90 + (i + 1) / seg * 360)
            surface.DrawPoly({
                {x = cx + math.cos(a1) * r, y = cy + math.sin(a1) * r},
                {x = cx + math.cos(a2) * r, y = cy + math.sin(a2) * r},
                {x = cx + math.cos(a2) * ri, y = cy + math.sin(a2) * ri},
                {x = cx + math.cos(a1) * ri, y = cy + math.sin(a1) * ri},
            })
        end
    end

    local function drawMain()
        local modeActions = false
        tName:SetText('Статистика Персонажа')
        tName:SizeToContentsX()
        tDesc:SetText('Вся ваша игровая статистика на одной странице')
        tDesc:SizeToContentsX()

        backgr_main = fr:Add('Panel')
        backgr_main:Dock(FILL)
        backgr_main:DockMargin(s(31), 0, s(40), s(37))

        local renderHome
        local switchBtn = backgr_main:Add('DButton')
        switchBtn:SetText('')
        switchBtn:SetSize(s(190), s(38))
        switchBtn:SetPos(0, s(6))
        switchBtn.Paint = function(self, w, h)
            self.lh = Lerp(FrameTime() * 10, self.lh or 0, self:IsHovered() and 1 or 0)
            drawbox(8, 0, 0, w, h, Color(22, 23, 27, 220))
            drawbox(8, 0, 0, w, h, Color(171, 43, 42, 180 * self.lh))
            drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 28 + 30 * self.lh), 1)
            draw.SimpleText(modeActions and "← Назад к статистике" or "Быстрые действия →", "MKfont.14", w * 0.5, h * 0.5, color_white, 1, 1)
        end
        switchBtn.DoClick = function()
            surface.PlaySound("ui/buttonclickrelease.wav")
            modeActions = not modeActions
            if modeActions then
                tName:SetText('Быстрые действия')
                tDesc:SetText('Основные ролевые команды и операции')
            else
                tName:SetText('Статистика Персонажа')
                tDesc:SetText('Вся ваша игровая статистика на одной странице')
            end
            tName:SizeToContentsX()
            tDesc:SizeToContentsX()
            renderHome()
        end

        local body = backgr_main:Add('Panel')
        body:SetPos(0, s(54))
        body:SetSize(scrw - s(50) - s(300) - s(31) - s(40), scrh - s(93) - s(100) - s(37) - s(54))

        renderHome = function()
            body:Clear()
            local bw, bh = body:GetWide(), body:GetTall()

            if modeActions then
                local scroll = body:Add('DScrollPanel')
                scroll:Dock(FILL)
                local bar = scroll:GetVBar()
                bar:SetWide(s(4))
                bar:SetHideButtons(true)
                bar.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(255, 255, 255, 10)) end
                bar.btnGrip.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(171, 43, 42)) end

                for _, v in ipairs(F4Menu.Commands) do
                    local cat = scroll:Add('DCollapsibleCategory')
                    cat:Dock(TOP)
                    cat:SetLabel('')
                    cat.Header:SetTall(s(44))
                    cat.Header:DockMargin(0, s(4), s(8), s(4))
                    cat.Paint = nil
                    cat.Header.Paint = function(_, w, h)
                        drawbox(8, 0, 0, w, h, Color(20, 21, 25, 220))
                        drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 20), 1)
                        draw.SimpleText(v.category, 'MKfont.18', s(16), h * 0.5, color_white, 0, 1)
                    end

                    local List = vgui.Create('DIconLayout', cat)
                    List:Dock(TOP)
                    List:SetSpaceY(s(8))
                    List:SetSpaceX(s(8))
                    List:DockMargin(0, s(4), 0, s(8))

                    local itemW = math.floor((bw - s(24)) / 3)
                    for _, vv in ipairs(v.content) do
                        local item = List:Add('DButton')
                        item:SetText('')
                        item:SetSize(itemW, s(48))
                        item.Paint = function(self, w, h)
                            self.lh = Lerp(FrameTime() * 12, self.lh or 0, self:IsHovered() and 1 or 0)
                            drawbox(8, 0, 0, w, h, Color(16, 17, 20, 215))
                            drawbox(8, 0, 0, w, h, Color(171, 43, 42, 220 * self.lh))
                            drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 22 + 35 * self.lh), 1)
                            draw.SimpleText(vv.name, 'MKfont.16', w * 0.5, h * 0.5, color_white, 1, 1)
                        end
                        item.DoClick = function()
                            surface.PlaySound("ui/buttonclickrelease.wav")
                            vv.click(p)
                        end
                    end
                end
                return
            end

            -- Верхняя часть: 3D модель персонажа и 4 кольцевых индикатора
            local topH = math.max(s(220), math.floor(bh * 0.50))
            local hero = body:Add('Panel')
            hero:SetPos(0, 0)
            hero:SetSize(bw, topH)

            local mdl = hero:Add('DModelPanel')
            mdl:SetSize(math.floor(bw * 0.48), topH)
            mdl:SetPos(math.floor(bw * 0.26), 0)
            mdl:SetModel(p:GetModel() or "models/player/Group01/male_07.mdl")
            mdl:SetFOV(32)
            mdl:SetCamPos(Vector(72, 20, 52))
            mdl:SetLookAt(Vector(0, 0, 44))
            local yaw = 14
            mdl.LayoutEntity = function(self, ent)
                if self.Dragging then
                    local mx = gui.MousePos()
                    yaw = yaw + (mx - (self.LastMX or mx)) * 0.5
                    self.LastMX = mx
                end
                ent:SetAngles(Angle(0, yaw, 0))
            end
            mdl.OnMousePressed = function(self) self.Dragging = true self.LastMX = gui.MousePos() self:MouseCapture(true) end
            mdl.OnMouseReleased = function(self) self.Dragging = false self:MouseCapture(false) end

            local gauges = hero:Add('Panel')
            gauges:SetPos(0, topH - s(108))
            gauges:SetSize(s(320), s(100))
            gauges.Paint = function(_, w, h)
                draw.SimpleText(p:Nick(), "MKfont.20", 0, s(14), color_white, 0, 1)
                local hp = math.Clamp(p:Health() / math.max(1, p:GetMaxHealth()), 0, 1)
                local arm = math.Clamp(p:Armor() / 100, 0, 1)
                local hung = math.Clamp((p.GetHunger and p:GetHunger() or 100) / 100, 0, 1)
                local items = {
                    { ic = "heart", frac = hp, col = Color(220, 65, 65) },
                    { ic = "shield", frac = arm, col = Color(65, 140, 235) },
                    { ic = "burger", frac = hung, col = Color(235, 165, 45) },
                    { ic = "wallet", frac = 1, col = Color(75, 175, 245) },
                }
                local r = s(22)
                for idx, g in ipairs(items) do
                    local cx = r + (idx - 1) * (r * 2 + s(12))
                    local cy = s(64)
                    drawbox(r, cx - r, cy - r, r * 2, r * 2, Color(18, 19, 22, 220))
                    drawRingGauge(cx, cy, r, s(3), g.frac, g.col)
                    if FlatIcons then
                        FlatIcons.Draw(g.ic, math.Round(cx - s(10)), math.Round(cy - s(10)), s(20), g.col)
                    end
                end
            end

            -- Нижняя часть: сетка 4x2 карточек статистики
            local gridY = topH + s(6)
            local gridH = bh - gridY - s(10)
            local cols, rows = 4, 2
            local gap = s(12)
            local cw = math.floor((bw - gap * (cols - 1)) / cols)
            local ch = math.floor((gridH - gap) / rows)

            local salary = (rp.teams and rp.teams[p:Team()] and rp.teams[p:Team()].salary) or 0
            local cards = {
                { title = "Профессия", val = team.GetName(p:Team()) or "Гражданин", sub = "Зарплата: " .. rp.FormatMoney(salary), ic = "briefcase" },
                { title = "Уровень / Опыт", val = tostring(p.GetLevel and p:GetLevel() or 1), sub = "Текущий статус игрока", ic = "trophy" },
                { title = "Игроков онлайн", val = #player.GetAll() .. " / " .. game.MaxPlayers(), sub = "Текущий онлайн сервера", ic = "users" },
                { title = "Привилегия", val = p:GetUserGroup() or "user", sub = "Группа доступа", ic = "crown" },
                { title = "Кошелёк", val = rp.FormatMoney(p:GetMoney()), sub = "Наличные средства", ic = "wallet" },
                { title = "Убийства", val = tostring(p:Frags()), sub = "Смерти: " .. tostring(p:Deaths()), ic = "skull" },
                { title = "Донат-баланс", val = tostring(dmoney) .. " ₽", sub = "Пополнить: кнопка сверху", ic = "coins" },
                { title = "Быстрые действия", val = "Открыть меню", sub = "Выбросить деньги, имя и др.", ic = "settings", click = function() switchBtn:DoClick() end },
            }

            for idx, c in ipairs(cards) do
                local colI = (idx - 1) % cols
                local rowI = math.floor((idx - 1) / cols)
                local card = body:Add(c.click and 'DButton' or 'DPanel')
                if c.click then card:SetText('') card.DoClick = c.click end
                card:SetPos(colI * (cw + gap), gridY + rowI * (ch + gap))
                card:SetSize(cw, ch)
                card.Paint = function(self, w, h)
                    local hov = c.click and self:IsHovered()
                    drawbox(8, 0, 0, w, h, hov and Color(32, 22, 24, 230) or Color(18, 19, 22, 218))
                    drawoutline(8, 0, 0, w, h, hov and Color(171, 43, 42) or Color(255, 255, 255, 20), 1)
                    draw.SimpleText(c.title, "MKfont.14", s(18), s(22), Color(255, 255, 255, 140), 0, 1)
                    draw.SimpleText(c.val, "MKfont.24", s(18), math.Round(h * 0.54), color_white, 0, 1)
                    draw.SimpleText(c.sub, "MKfont.12", s(18), h - s(18), Color(255, 255, 255, 100), 0, 1)
                    if FlatIcons then
                        FlatIcons.Draw(c.ic, w - s(50), math.Round(h * 0.5 - s(16)), s(32), Color(255, 255, 255, 45))
                    end
                end
            end

            -- Нижняя красная полоса-акцент как на скриншоте
            local line = body:Add('DPanel')
            line:SetPos(0, bh - s(4))
            line:SetSize(bw, s(3))
            line.Paint = function(_, w, h)
                drawbox(2, 0, 0, w, h, Color(255, 255, 255, 14))
                drawbox(2, 0, 0, math.floor(w * 0.72), h, Color(195, 50, 50, 220))
            end
        end

        renderHome()
    end

    local c_bg_card = Color(16, 16, 16, 204)
    local c_bg_hover = Color(45, 45, 45, 0)
    local c_accent_red = Color(195, 45, 45)
    local c_tag_green = Color(100, 140, 40)
    local c_tag_grey = Color(60, 60, 60)
    local c_text_grey = Color(180, 180, 180)

    navbar.buttons[count].DoClick = function()
        -- «Профессии» → сразу меню выбора профессий с WW2RP (cl_f4_jobsx_cloud.lua); откат — F4JobsCloudEnabled = false
        if F4JobsCloud and F4JobsCloud.TryOpen and F4JobsCloud.TryOpen() then
            NewClose(fr)
            return
        end
        -- новое меню профессий на весь экран (cl_f4_jobs2.lua); откат — F4JobsNew = false
        if F4JobsNew and F4OpenJobs then
            NewClose(fr)
            F4OpenJobs()
            return
        end
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then navbar.buttons[i].active = false end
        end
        navbar.buttons[scount].active = true
        cleanPanels()

        tName:SetText('Профессии')
        tName:SizeToContentsX()
        tDesc:SetText('Здесь можно выбрать профессии')
        tDesc:SizeToContentsX()
        backgr_jobs = fr:Add('Panel')
        backgr_jobs:Dock(FILL)

        local cats = backgr_jobs:Add("DHorizontalScroller")
        cats:Dock(TOP)
        cats:SetTall(s(54))
        cats:DockMargin(0, s(31), 0, 0)
        function cats.btnLeft:Paint()
        end
        function cats.btnRight:Paint()
        end

        local right_pnl = backgr_jobs:Add('Panel')
        right_pnl:Dock(RIGHT)
        right_pnl:SetWide(fr:GetWide() * 0.4) 
        right_pnl:DockMargin(0,0,s(72),0)

        local previewModel = right_pnl:Add("DModelPanel")
        right_pnl.ModelPanel = previewModel 
        previewModel:SetFOV(10)

        -- просмотр модели: ЛКМ — вращать, ПКМ — сдвигать вверх/вниз, колесо — приблизить, двойной клик — сброс
        local view = {yaw = 0, pitch = 0, zoom = 1, panZ = 0}
        previewModel.ResetView = function() view.yaw, view.pitch, view.zoom, view.panZ = 0, 0, 1, 0 end
        previewModel:SetCursor('sizeall')
        previewModel.LayoutEntity = function(self, ent)
            if self.dragBtn then
                local mx, my = gui.MousePos()
                local dx, dy = mx - (self.lastX or mx), my - (self.lastY or my)
                self.lastX, self.lastY = mx, my
                if self.dragBtn == MOUSE_LEFT then
                    view.yaw = view.yaw + dx * 0.6
                    view.pitch = math.Clamp(view.pitch + dy * 0.25, -20, 35)
                else
                    local size = self.baseSize or 72
                    view.panZ = math.Clamp(view.panZ + dy * 0.12 * view.zoom, -size * 0.7, size * 0.3)
                end
            end
            ent:SetAngles(Angle(0, view.yaw, 0))
            if self.baseLook then
                local look = self.baseLook + Vector(0, 0, view.panZ)
                local size = self.baseSize or 72
                self:SetLookAt(look)
                self:SetCamPos(look + (self.baseCam - self.baseLook) + Vector(0, 0, view.pitch * size * 0.04))
                self:SetFOV(10 * view.zoom)
            end
        end
        previewModel.OnMousePressed = function(self, code)
            if code ~= MOUSE_LEFT and code ~= MOUSE_RIGHT then return end
            if code == MOUSE_LEFT then
                if RealTime() - (self.lastClick or 0) < 0.3 then previewModel.ResetView() end
                self.lastClick = RealTime()
            end
            self.dragBtn = code
            self.lastX, self.lastY = gui.MousePos()
            self:MouseCapture(true)
        end
        previewModel.OnMouseReleased = function(self)
            self.dragBtn = nil
            self:MouseCapture(false)
        end
        previewModel.OnMouseWheeled = function(self, delta)
            view.zoom = math.Clamp(view.zoom - delta * 0.08, 0.3, 1.4)
            return true
        end
        local oldPaintOver = previewModel.PaintOver
        previewModel.PaintOver = function(self, w, h)
            if oldPaintOver then oldPaintOver(self, w, h) end
            draw.SimpleText('ЛКМ — вращать  ·  ПКМ — сдвинуть  ·  колесо — приблизить  ·  2×ЛКМ — сброс', 'MKfont.14', w / 2, s(12), Color(255, 255, 255, 90), 1, 0)
        end

        local info_container = right_pnl:Add("Panel")
        info_container:SetSize(s(719), s(300))
        right_pnl.PerformLayout = function(self, w, h)
            if self.ModelPanel and IsValid(self.ModelPanel) then
                self.ModelPanel:SetSize(w, h)
            end

            if IsValid(info_container) then
                local pnl_w, pnl_h = info_container:GetSize()
                info_container:SetPos(
                    w - pnl_w,
                    h - pnl_h - s(15)
                )
            end
        end

        local btn_join = info_container:Add("DButton")
        btn_join:Dock(BOTTOM)
        btn_join:SetTall(s(54))
        btn_join:SetText("")
        btn_join:SetCursor("hand")
        btn_join.Paint = function(self, w, h)
            local jobData = right_pnl.jdata 

            local buttonText = "Взять профессию"
            local canAccess = true

            if jobData and jobData.playtime then
                local myTime = LocalPlayer():GetPlayTime()
                if myTime < jobData.playtime then
                    local timeLeft = jobData.playtime - myTime
                    buttonText = FormatTime(timeLeft)
                    canAccess = false
                end
            end

            CPickJobButtonPaint(self, w, h, buttonText)
        end

        local model_selector = info_container:Add("Panel")
        model_selector:Dock(BOTTOM)
        model_selector:SetTall(s(34))
        model_selector:DockMargin(0,0,0,s(9))

        local ms_left = model_selector:Add("DButton")
        ms_left:Dock(LEFT)
        ms_left:SetWide(s(54))
        ms_left:SetText("<")
        ms_left:SetFont("MKfont.20")
        ms_left:SetTextColor(col.white)
        ms_left.Paint = function(s,w,h)
            drawbox(6, 0, 0, w, h, Color(16, 16, 16, 204))
            drawoutline(6, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        end

        local ms_right = model_selector:Add("DButton")
        ms_right:Dock(RIGHT)
        ms_right:SetWide(s(54))
        ms_right:SetText(">")
        ms_right:SetFont("MKfont.20")
        ms_right:SetTextColor(col.white)
        ms_right.Paint = function(s,w,h)
            drawbox(6, 0, 0, w, h, Color(16, 16, 16, 204))
            drawoutline(6, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        end

        local ms_label = model_selector:Add("DLabel")
        ms_label:Dock(FILL)
        ms_label:SetWide(s(587))
        ms_label:SetContentAlignment(5)
        ms_label:DockMargin(s(12), 0, s(12), 0)
        ms_label:SetFont("MKfont.18")
        ms_label:SetText("Модель #1")
        ms_label.Paint = function(s,w,h)
            drawbox(6, 0, 0, w, h, Color(16, 16, 16, 204))
            drawoutline(6, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        end

        local desc_scroll = info_container:Add("DScrollPanel")
        desc_scroll:Dock(BOTTOM) 
        desc_scroll:SetTall(s(75)) 
        desc_scroll:DockMargin(0,0,0,s(9))
        desc_scroll.Paint = function(self, w, h)
           drawbox(6, 0, 0, w, h, Color(16, 16, 16, 204))
           drawoutline(6, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        end

        local sbar = desc_scroll:GetVBar()
        sbar:SetWide(0)

        local desc_lbl = desc_scroll:Add("DLabel")
        desc_lbl:Dock(TOP)
        desc_lbl:SetWrap(true)
        desc_lbl:SetFont("BKfont.18")
        desc_lbl:SetTextColor(c_text_grey) 
        desc_lbl:SetAutoStretchVertical(true)
        desc_lbl:DockMargin(s(16), s(14), s(16), s(14))

        local header_row = info_container:Add("Panel")
        header_row:Dock(BOTTOM) 
        header_row:SetTall(s(30)) 
        header_row:DockMargin(s(2), 0, s(20), s(5)) 

        local title_lbl = header_row:Add("DLabel")
        title_lbl:Dock(LEFT) 
        title_lbl:SetFont("MKfont.20")
        title_lbl:SetTextColor(col.white) 
        title_lbl:SetText("Название профессии")

        local vip_pan = header_row:Add("Panel")
        vip_pan:Dock(LEFT)
        vip_pan:SetSize(s(36), s(22))
        vip_pan:DockMargin(s(10), s(4), 0, 0) 
        vip_pan.isVip = false 
        vip_pan.Paint = function(self, w, h)
            if vip_pan.isVip then
                drawbox(19, 0, 0, w, h, Color(186, 145, 53)) 
                drawmaterial(0, 0, 0, w, h, col.white, Material("cloud/f4/vip_btn.png"))
                draw.SimpleText("VIP", "MKfont.14", w/2, h/2, Color(255,255,255), 1, 1)
            end
        end

        local selected_team = nil
        local current_skin = 1

        -- бодигруппы/скин (панель в левом верхнем углу превью модели)
        if F4Bodygroups then F4Bodygroups.Attach(right_pnl, previewModel) end

        local function UpdatePreview(t_index)
            local job = rp.teams[t_index]
            if not job then return end
            selected_team = t_index
            current_skin = 1

            local mdl = istable(job.model) and job.model[1] or job.model
            previewModel:SetModel(mdl)

            if IsValid(previewModel.Entity) then
                local mn, mx = previewModel.Entity:GetRenderBounds()
                local size = 0
                size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
                size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
                size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )

                previewModel:SetLookAt(Vector(0, 0, size * 0.73))

                previewModel:SetCamPos(Vector(size * 2.2, size * 0.8, size * 0.8))
                previewModel.baseLook = Vector(0, 0, size * 0.73)
                previewModel.baseCam = Vector(size * 2.2, size * 0.8, size * 0.8)
                previewModel.baseSize = size
                previewModel.ResetView()
            end

            title_lbl:SetText(job.name)
            title_lbl:SizeToContents()
            vip_pan.isVip = job.vip
            vip_pan:SetVisible(job.vip)
            desc_lbl:SetText(job.description or "Нет описания.")
            desc_lbl:SizeToContentsY()
            desc_scroll:InvalidateLayout(true)
            ms_label:SetText("Модель #1")

            btn_join.Paint = function(self, w, h)
                local text = "Взять профессию"
                local jobtable = rp.teams[selected_team]

                if jobtable.unlockTime and jobtable.unlockTime > LocalPlayer():GetPlayTime() and (not LocalPlayer().HasUnlockedJob or not LocalPlayer():HasUnlockedJob(selected_team)) then
                    text = "Отыграйте ещё ".. math.ceil((jobtable.unlockTime - LocalPlayer():GetPlayTime()) / 60) .. " мин."
                elseif jobtable.unlockCost and (not LocalPlayer().HasUnlockedJob or not LocalPlayer():HasUnlockedJob(selected_team)) then
                    text = "Купить профессию за ".. rp.FormatMoney(jobtable.unlockCost)
                elseif jobtable.donateItem and not LocalPlayer():KylDonate_HasItem(jobtable.donateItem) then
                    text = "Купить за ".. rp.FormatMoney(jobtable.donateCost or 0) .. ": Донат → Профессии"
                end

                CPickJobButtonPaint(self, w, h, text)
            end

            btn_join.DoClick = function()
                local jobtable = rp.teams[selected_team]

                if jobtable.unlockCost and (not LocalPlayer().HasUnlockedJob or not LocalPlayer():HasUnlockedJob(selected_team)) then
                    if not LocalPlayer():CanAfford(jobtable.unlockCost) then 
                        return
                    end

                    if jobtable.unlockTime and jobtable.unlockTime > LocalPlayer():GetPlayTime() then
                        return
                    end

                    net.Start("job_unlock::Unlock")
                        net.WriteUInt(selected_team, 16)
                    net.SendToServer()
                    return
                end

                if job.donateItem and not LocalPlayer():KylDonate_HasItem(job.donateItem) then
                    notification.AddLegacy('Купите эту профессию: F4 → Донат → Профессии', 1, 6)
                    NewClose(fr)
                    RunConsoleCommand("say", "/donate")
                    return
                end

                if job.vip and (not p:IsVIP()) then
                    ui.BoolRequest('VIP', 'Это вип работа! Не желаете приобрести VIP?', function(ans)
                        if ans == true then
                            NewClose(fr)
                            RunConsoleCommand("say", "/donate")
                        end
                    end)
                    return
                end
                
                if job.vote then
                    cmd.Run('vote' .. job.command)
                else
                    cmd.Run('model', previewModel.Entity:GetModel())
                    cmd.Run(job.command)
                end
                NewClose(fr)
            end

            ms_left.DoClick = function()
                if istable(job.model) and current_skin > 1 then
                    current_skin = current_skin - 1
                    previewModel:SetModel(job.model[current_skin])
                    ms_label:SetText("Модель #"..current_skin)
                end
            end
            ms_right.DoClick = function()
                if istable(job.model) and current_skin < #job.model then
                    current_skin = current_skin + 1
                    previewModel:SetModel(job.model[current_skin])
                    ms_label:SetText("Модель #"..current_skin)
                end
            end

            local multi = istable(job.model) and #job.model > 1
            model_selector:SetVisible(multi)

            info_container:InvalidateLayout(true)
        end
        local left_pnl = backgr_jobs:Add('Panel')
        left_pnl:Dock(FILL)
        left_pnl:DockMargin(s(20), s(10), s(10), s(20))


        local grid_scroll = left_pnl:Add("DScrollPanel")
        grid_scroll:Dock(FILL)
        local sbar = grid_scroll:GetVBar()
        sbar:SetWide(s(5)) 
        sbar:SetHideButtons(true)
        sbar:DockMargin(0,0,s(0),0)
        sbar.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 50)) 
        end
        sbar.btnGrip.Paint = function(self, w, h)
            local down = self.Depressed or self.Dragging or (self:IsHovered() and input.IsMouseDown(MOUSE_LEFT))
            local col = down and Color(171, 43, 42) or (self.Hovered and Color(120, 120, 125) or Color(70, 72, 78))
            drawbox(2, 0, 0, w, h, col)
        end
        sbar.btnUp.Paint = function() end
        sbar.btnDown.Paint = function() end

        local job_layout = grid_scroll:Add("DIconLayout")
        job_layout:Dock(TOP) 
        job_layout:DockMargin(s(10), 0, s(5), 0)
        
        local space_x = s(12)
        local space_y = s(12)
        
        job_layout:SetSpaceX(space_x)
        job_layout:SetSpaceY(space_y)

        local active_cat_btn = nil
        local function LoadCategory(catName)
            job_layout:Clear()

            left_pnl:InvalidateParent(true)
            grid_scroll:InvalidateParent(true)

            for k, v in ipairs(rp.teams) do
                if v.category == catName then
                    local card = job_layout:Add("DButton")
                    card:SetSize(s(212), s(298))
                    card:SetText("")
                    
                    local j_mdl = istable(v.model) and v.model[1] or v.model
                    local icon = card:Add("DModelPanel")
                    icon:Dock(FILL)
                    icon:DockMargin(0, s(20), 0, 0)
                    icon:SetModel(j_mdl)
                    icon:SetMouseInputEnabled(false)
                    icon.LayoutEntity = function() end
                    local head = icon.Entity:GetBonePosition(icon.Entity:LookupBone("ValveBiped.Bip01_Head1") or 0)
                    icon:SetLookAt(head - Vector(0,0,11))
                    icon:SetCamPos(head + Vector(35, -18, -3))
                    icon:SetFOV(50)

                    local title = card:Add("Panel")
                    title:SetSize(card:GetWide(), s(22))
                    title:SetPos(0, s(18))
                    title:MoveToFront()
                    title.Paint = function(self,w,h)
                        local font = "MKfont.16"
                        local vip_gap = s(6)
                        local vip_w = s(36)
                        local vip_h = s(22)
                        surface.SetFont(font)
                        local text_w, text_h = surface.GetTextSize(v.name)

                        if not v.vip then
                            draw.SimpleText(v.name, font, w/2, h/2, color_white, 1, 1)
                        else
                            local total_w = text_w + vip_gap + vip_w

                            local start_x = (w - total_w) / 2
                            local center_y = h / 2

                            draw.SimpleText(v.name, font, start_x, center_y, color_white, 0, 1)

                            local box_x = start_x + text_w + vip_gap
                            local box_y = center_y - (vip_h / 2)

                            drawbox(19, box_x, box_y, vip_w, vip_h, Color(186, 145, 53))
                            drawmaterial(0, box_x, box_y, vip_w, vip_h, col.white, Material("cloud/f4/vip_btn.png"))
                            draw.SimpleText("VIP", "MKfont.14", box_x + vip_w/2, box_y + vip_h/2, Color(255,255,255), 1, 1)
                        end

                    end

                    local inf = card:Add("Panel")
                    inf:SetSize(card:GetWide(), s(22))
                    inf:SetPos(0, card:GetTall()-s(28))
                    inf:MoveToFront()
                    inf.Paint = function(self,w,h)
                        local countPlayers = #team.GetPlayers(k)
                        local limitText = countPlayers .. "/" .. (v.max == 0 and "∞" or v.max)
                        local lp = LocalPlayer()
                        local unlocked = lp.HasUnlockedJob and lp:HasUnlockedJob(k)
                        local txt, bgCol = limitText, Color(46, 46, 46)

                        -- пока профессия закрыта, вместо мест показываем, чего не хватает
                        if v.unlockTime and not unlocked and lp:GetPlayTime() < v.unlockTime then
                            txt, bgCol = FormatTime(v.unlockTime - lp:GetPlayTime()), Color(82, 82, 82)
                        elseif v.unlockCost and not unlocked then
                            txt, bgCol = rp.FormatMoney(v.unlockCost), Color(42, 60, 24)
                        elseif v.donateItem and not lp:KylDonate_HasItem(v.donateItem) then
                            txt, bgCol = "Донат " .. rp.FormatMoney(v.donateCost or 0), Color(96, 72, 20)
                        end

                        surface.SetFont("MKfont.16")
                        local lw = surface.GetTextSize(txt) + s(30)
                        drawbox(30, w/2-lw/2, 0, lw, s(22), bgCol)
                        drawmaterial(0, w/2-lw/2, 0, lw, s(22), col.white, Material("cloud/f4/jobcard.png"))
                        draw.SimpleText(txt, "MKfont.16", w/2, h/2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                    end

                    card.Paint = function(self, w, h)
                        local isSelected = (selected_team == k)
                        self.alpha = math.Approach(self.alpha or 255, self.Hovered and 0 or 255, FrameTime() * 600)
                        local bg = ColorAlpha(c_bg_card, self.alpha)

                        if v.vip then 
                            drawmaterial(6,0,0,w,h,Color(255,255,255), Material("cloud/f4/vip_job.png"))
                        else
                            drawmaterial(6,0,0,w,h,Color(255,255,255), Material("cloud/f4/regular_job.png"))
                        end

                        if isSelected then
                            drawdash(6, 0, 0, w, h, Color(255,255,255,15), 2, 4, 4)
                        else
                            drawbox(6, 0, 0, w, h, bg)
                            --drawoutline(6,0,0,w,h,Color(255,255,255,26),1)
                            RNDX.DrawOutlinedGradient(6, 0, 0, w, h, Color(255, 255, 255, 26), 1)
                        --drawdash(6, 0, 0, w, h, Color(255,255,255,26), 1, 4, 4)
                        end
                    end

                    card.DoClick = function()
                        right_pnl.jdata = v
                        UpdatePreview(k)
                    end
                end
            end
        end

        local first_cat = nil

        local cat_buttons = {} 

        local first_flag = true 
        for cat, _ in pairs(categoriess) do
            if not first_cat then first_cat = cat end

            local btn = cats:Add("DButton")
            btn:SetText("") 
            btn:SetWide(s(212))
            btn:Dock(LEFT)
            btn:DockMargin(first_flag and s(30) or 0, 0, s(12), 0)
            cats:AddPanel(btn)

            first_flag = false
            btn.active = false

            table.insert(cat_buttons, btn)

            btn.Paint = function(self, w, h)
                CCatButtonPaint(self, w, h, cat, nil) 
            end

            btn.DoClick = function(self)

                for _, b in ipairs(cat_buttons) do
                    b.active = false
                end

                self.active = true

                LoadCategory(cat)
            end

            if cat == first_cat then
                btn.active = true
            end
        end
        local spacer = vgui.Create("Panel")
        spacer:SetWide(s(135))
        spacer.Paint = nil 
        cats:AddPanel(spacer) 

        if first_cat then
            LoadCategory(first_cat)

            for k,v in ipairs(rp.teams) do
                if v.category == first_cat then
                    right_pnl.jdata = v
                    UpdatePreview(k)
                    break
                end
            end
        end
    end
    count = count + 1
    local mycount = count

    navbar.buttons[count].DoClick = function()
        yes = true

        for i = 1, count do
            if IsValid(navbar.buttons[i]) then
                navbar.buttons[i].active = false
            end
        end
        navbar.buttons[mycount].active = true

        cleanPanels() 

        tName:SetText('Магазин')
        tName:SizeToContentsX()
        tDesc:SetText('Just Gaming 2026')
        tDesc:SizeToContentsX()
        backgr_items = fr:Add('Panel')
        backgr_items:Dock(FILL)
        backgr_items:DockMargin(0, s(10), 0, 0)

        local RightPanel = backgr_items:Add('Panel')
        RightPanel:Dock(RIGHT)
        RightPanel:SetWide(fr:GetWide() * 0.4) 
        RightPanel:DockMargin(0, 0, s(68), 0)

        local LeftPanel = backgr_items:Add('Panel')
        LeftPanel:Dock(LEFT) 
        LeftPanel:SetWide(s(710)) 

        local function CenterModelCamera(panel)
            local ent = panel.Entity
            if not IsValid(ent) then return end
            local mn, mx = ent:GetRenderBounds()
            local size = mn:Distance(mx)
            local center = (mn + mx) * 0.5
            local shift_up = size * 0.2 
            local zoom = 1.2
            local view_angle = Vector(1, 0.8, 0.4) 
            local target_pos = center - Vector(0, 0, shift_up)
            panel:SetLookAt(target_pos)
            panel:SetCamPos(target_pos + (view_angle * size * zoom))
            panel:SetFOV(45)
        end

        local SelectedItemData = nil 

        local PreviewModel = RightPanel:Add('DModelPanel')
        RightPanel.ModelPanel = PreviewModel 
        PreviewModel:SetFOV(45)
        PreviewModel.LayoutEntity = function() end 

        local info_container = RightPanel:Add("Panel")
        info_container:SetSize(s(719), s(300))
        RightPanel.PerformLayout = function(self, w, h)
            if self.ModelPanel and IsValid(self.ModelPanel) then
                self.ModelPanel:SetSize(w, h)
            end

            if IsValid(info_container) then
                local pnl_w, pnl_h = info_container:GetSize()
                info_container:SetPos(
                    w - pnl_w,
                    h - pnl_h - s(27)
                )
            end
        end

        local btn_join = info_container:Add("DButton")
        btn_join:Dock(BOTTOM)
        btn_join:SetTall(s(54))
        btn_join:SetText("")
        btn_join:SetCursor("hand")
        btn_join.Paint = function(self, w, h)
            local txt = "Приобрести"
            if SelectedItemData then
                local tax = mayor_system:calculate_tax(1, SelectedItemData.price)
                txt = "Приобрести за " .. rp.FormatMoney(SelectedItemData.price + tax)
            end
            CPickJobButtonPaint(self, w, h, txt)
        end
        btn_join.DoClick = function()
            if not SelectedItemData then return end
            local ent = SelectedItemData
            if ent.ammoType then
                cmd.Run('buyammo', ent.ammoType)
            elseif ent.shipmodel then
                cmd.Run('buyshipment', ent.name)
            else
                cmd.Run(ent.cmd:sub(2))
            end
        end

        local desc_scroll = info_container:Add("DScrollPanel")
        desc_scroll:Dock(BOTTOM) 
        desc_scroll:SetTall(s(75)) 
        desc_scroll:DockMargin(0,0,0,s(9))
        desc_scroll.Paint = function(self, w, h)
           drawbox(6, 0, 0, w, h, Color(16, 16, 16, 204))
           drawoutline(6, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        end

        local sbar = desc_scroll:GetVBar()
        sbar:SetWide(0)

        local desc_lbl = desc_scroll:Add("DLabel")
        desc_lbl:Dock(TOP)
        desc_lbl:SetWrap(true)
        desc_lbl:SetFont("BKfont.18")
        desc_lbl:SetTextColor(c_text_grey) 
        desc_lbl:SetAutoStretchVertical(true)
        desc_lbl:DockMargin(s(16), s(14), s(16), s(14))

        local header_row = info_container:Add("Panel")
        header_row:Dock(BOTTOM) 
        header_row:SetTall(s(30)) 
        header_row:DockMargin(s(2), 0, s(20), s(5)) 

        local title_lbl = header_row:Add("DLabel")
        title_lbl:Dock(LEFT) 
        title_lbl:SetFont("MKfont.20")
        title_lbl:SetTextColor(col.white) 
        title_lbl:SetText("Nigger")

        local vip_pan = header_row:Add("Panel")
        vip_pan:Dock(LEFT)
        vip_pan:SetSize(s(36), s(22))
        vip_pan:DockMargin(s(10), s(4), 0, 0) 
        vip_pan.isVip = false 
        vip_pan.Paint = function(self, w, h)
            if vip_pan.isVip then
                drawbox(19, 0, 0, w, h, Color(186, 145, 53)) 
                drawmaterial(0, 0, 0, w, h, col.white, Material("cloud/f4/vip_btn.png"))
                draw.SimpleText("VIP", "MKfont.14", w/2, h/2, Color(255,255,255), 1, 1)
            end
        end

        local function UpdatePreview(ent)
            SelectedItemData = ent

            title_lbl:SetText(ent.name)
            title_lbl:SizeToContents()
            vip_pan.isVip = ent.vip
            vip_pan:SetVisible(ent.vip)
            desc_lbl:SetText(ent.description or "Нет описания.")
            desc_lbl:SizeToContentsY()
            desc_scroll:InvalidateLayout(true)

            local mdl = ent.model or "models/error.mdl"
            PreviewModel:SetModel(mdl)

            CenterModelCamera(PreviewModel)
        end

        local scroll = LeftPanel:Add('DScrollPanel')
        scroll:Dock(FILL)
        scroll:DockMargin(s(30), 0, 0, s(12))
        scroll.Paint = nil

        local sbar = scroll:GetVBar()
        sbar:SetWide(s(5)) 
        sbar:SetHideButtons(true)
        sbar.Paint = function(self, w, h)
            draw.RoundedBox(0, 0, 0, w, h, Color(0, 0, 0, 50)) 
        end
        sbar.btnGrip.Paint = function(self, w, h)
            local down = self.Depressed or self.Dragging or (self:IsHovered() and input.IsMouseDown(MOUSE_LEFT))
            local col = down and Color(171, 43, 42) or (self.Hovered and Color(120, 120, 125) or Color(70, 72, 78))
            drawbox(2, 0, 0, w, h, col)
        end
        sbar.btnUp.Paint = function() end
        sbar.btnDown.Paint = function() end

        local firstItem = true 

        for k, v in pairs(categories) do

            local headerContainer = scroll:Add("Panel")
            headerContainer:Dock(TOP)
            headerContainer:SetTall(s(54))
            headerContainer:DockMargin(0, s(12), 0, s(12))

            local catHeader = headerContainer:Add('DPanel')
            catHeader:SetSize(s(660), s(54))
            catHeader.Paint = function(self, w, h)
                drawbox(8, 0, 0, w, h, Color(16,16,16,204))
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
                draw.SimpleText(k, "MKfont.18", w * 0.5, h * 0.5, Color(255,255,255), 1, 1)
            end

            local listPnl = vgui.Create('DIconLayout', scroll)
            listPnl:Dock(TOP)
            listPnl:SetSpaceY(s(12))
            listPnl:SetSpaceX(s(12))

            listPnl:DockMargin(0, 0, 0, 0)

            for _, ent in pairs(v) do

                if firstItem then
                    UpdatePreview(ent)
                    firstItem = false
                end

                local item = listPnl:Add('DButton') 
                item:SetSize( s(214), s(214) ) 
                item:SetText('')

                local iconMdl = item:Add("DModelPanel")
                iconMdl:Dock(FILL)
                iconMdl:DockMargin(0, s(20), 0, s(30)) 
                iconMdl:SetModel(ent.model)
                iconMdl:SetMouseInputEnabled(false)
                iconMdl.LayoutEntity = function(self, ent) 
                end
                local mn, mx = iconMdl.Entity:GetRenderBounds()
                local size = math.max( math.abs(mn.x)+math.abs(mx.x), math.abs(mn.y)+math.abs(mx.y), math.abs(mn.z)+math.abs(mx.z))
                iconMdl:SetCamPos(Vector(size*1.2, size*1.2, size*0.8))
                iconMdl:SetLookAt((mn + mx) * 0.5)

                local title = item:Add("Panel")
                title:SetSize(item:GetWide(), s(22))
                title:SetPos(0, s(18))
                title:MoveToFront()
                title.Paint = function(self,w,h)
                    local font = "MKfont.16"
                    local vip_gap = s(6)
                    local vip_w = s(36)
                    local vip_h = s(22)
                    surface.SetFont(font)
                    local text_w, text_h = surface.GetTextSize(ent.name)

                    if not ent.vip then
                        draw.SimpleText(ent.name, font, w/2, h/2, color_white, 1, 1)
                    else
                        local total_w = text_w + vip_gap + vip_w

                        local start_x = (w - total_w) / 2
                        local center_y = h / 2

                        draw.SimpleText(ent.name, font, start_x, center_y, color_white, 0, 1)

                        local box_x = start_x + text_w + vip_gap
                        local box_y = center_y - (vip_h / 2)

                        drawbox(19, box_x, box_y, vip_w, vip_h, Color(186, 145, 53))
                        drawmaterial(0, box_x, box_y, vip_w, vip_h, col.white, Material("cloud/f4/vip_btn.png"))
                        draw.SimpleText("VIP", "MKfont.14", box_x + vip_w/2, box_y + vip_h/2, Color(255,255,255), 1, 1)
                    end

                end

                local inf = item:Add("Panel")
                inf:SetSize(item:GetWide(), s(22))
                inf:SetPos(0, item:GetTall()-s(28))
                inf:MoveToFront()
                inf.Paint = function(self,w,h)
                    local tax = mayor_system:calculate_tax(1, ent.price)
                    local priceTxt = rp.FormatMoney(ent.price + tax)
                    surface.SetFont("MKfont.14")
                    local lw = surface.GetTextSize(priceTxt)

                    drawbox(30,w/2-(lw+s(20))/2,0,lw+s(20),s(22), Color(46,46,46))
                    drawmaterial(0,w/2-(lw+s(20))/2,0,lw+s(20),s(22), col.white, Material("cloud/f4/jobcard.png"))
                    draw.SimpleText(priceTxt, "MKfont.14", w/2,h/2,Color(255,255,255),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
                end

                item.Paint = function(self, w, h)
                    local isSelected = (SelectedItemData == ent)

                    self.alpha = math.Approach(self.alpha or 255, self:IsHovered() and 0 or 255, FrameTime() * 600)
                    local bg = ColorAlpha(c_bg_card, self.alpha)

                    if ent.vip then 
                        drawmaterial(6,0,0,w,h,Color(255,255,255), Material("cloud/f4/vip_job.png"))
                    else
                        drawmaterial(6,0,0,w,h,Color(255,255,255), Material("cloud/f4/regular_job.png"))
                    end

                    if isSelected then
                        drawdash(6, 0, 0, w, h, Color(255,255,255,15), 2, 4, 4)
                    else
                        drawbox(6, 0, 0, w, h, bg)
                        --drawoutline(6,0,0,w,h,Color(255,255,255,26),1)
                        RNDX.DrawOutlinedGradient(6, 0, 0, w, h, Color(255, 255, 255, 26), 1)
                    --drawdash(6, 0, 0, w, h, Color(255,255,255,26), 1, 4, 4)
                    end
                   /*
                    draw.RoundedBox(4, 0, 0, w, h, Color(30, 30, 30, 200))

                    if ent.vip or isSelected then 

                        surface.SetDrawColor(isSelected and Color(255, 255, 255, 50) or Color(255, 200, 0, 20))
                        surface.DrawOutlinedRect(0, 0, w, h, 1)
                    end

                    if isHovered then
                        draw.RoundedBox(4, 0, 0, w, h, Color(255, 255, 255, 10))
                    end

                    draw.SimpleText(ent.name, 'MKfont.16', w/2, s(10), col.white, 1, 1)

                    if ent.vip then
                        draw.RoundedBox(4, w - s(30), s(5), s(25), s(15), Color(255, 200, 0))
                        draw.SimpleText("VIP", 'MKfont.14', w - s(17.5), s(12.5), col.black, 1, 1)
                    end

                    local tax = mayor_system:calculate_tax(1, ent.price)
                    local priceTxt = rp.FormatMoney(ent.price + tax)

                    draw.RoundedBox(8, s(20), h - s(25), w - s(40), s(20), Color(50, 50, 50))
                    draw.SimpleText(priceTxt, 'MKfont.14', w/2, h - s(15), Color(200, 200, 200), 1, 1)*/ 
                end

                item.DoClick = function()
                    UpdatePreview(ent)
                end
            end

            listPnl.OnChildAdded = function()

            end
        end
    end

    count = count + 1
    local mycount = count
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        if IsValid(fr) then 
            fr:Remove() 
        end

        local frame = vgui.Create("Panel")
        frame:SetSize(ScrW(), ScrH())
        frame:Center()
        frame:MakePopup()
        frame.Paint = function(me, w, h)
            drawbox(0, 0, 0, w, h, Color(15,15,15))
            drawmaterial(0,0,0,w,h, Color(255,255,255), Material("cloud/f4/donate_bg.png"))
        end
        ActiveDonateFrame = frame
        ActiveDonateFrame.DisplayMoney = dmoney

        frame.OnKeyCodeReleased = function(self, key)
            if key == KEY_F4 then
                NewClose(frame)
            elseif key == KEY_ESCAPE then
                NewClose(frame)
                gui.HideGameUI()
            end
        end

        local topPanel = frame:Add("Panel")
        topPanel:Dock(TOP)
        topPanel:SetTall(s(85))
        topPanel:DockMargin(s(34), s(34), s(34), s(20))

        local balancePanel = topPanel:Add("Panel")
        balancePanel:Dock(LEFT)
        balancePanel:SetWide(s(289))
        balancePanel.Paint = function(me, w, h)
            drawbox(12, 0, 0, w, h, Color(24,24,24))
            drawmaterial(12,0,0,w,h,Color(255,255,255),Material("cloud/f4/balance-b.png"))
            local moneyt = string.Comma(ActiveDonateFrame.DisplayMoney):gsub(",", ".")
            surface.SetFont("MKfont.24")
            local ldmoney = surface.GetTextSize(moneyt)
            draw.SimpleText(moneyt, "MKfont.24", s(32), h/2, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("₽", "MKfont.20", ldmoney + s(37), h/2 + s(1), Color(137,255,101), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        local addMoneyBtn = balancePanel:Add("DButton")
        addMoneyBtn:Dock(RIGHT)
        addMoneyBtn:DockMargin(s(5), s(17), s(17), s(17))
        addMoneyBtn:SetWide(s(121))
        addMoneyBtn:SetText("")
        addMoneyBtn.Paint = function(self, w, h)
            self.lerpHover = self.lerpHover or 0
            self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)
            
            drawbox(6, 0, 0, w, h, LerpColor(self.lerpHover,Color(44,44,44),Color(212,181,80)))
            draw.SimpleText("Пополнить", "MKfont.19", w/2, h/2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        addMoneyBtn.DoClick = function()
            RunConsoleCommand('pop')
        end

        local closepanel = topPanel:Add("Panel")
        closepanel:Dock(RIGHT)
        closepanel:SetWide(s(207))
        closepanel.Paint = function(me, w, h)
            drawbox(12, 0, 0, w, h, Color(24,24,24))
        end
        
        local closeBtn = closepanel:Add("DButton")
        closeBtn:Dock(RIGHT)
        closeBtn:SetWide(s(51))
        closeBtn:DockMargin(0, s(17), s(17), s(17))
        closeBtn:SetText("")
        closeBtn.Paint = function(self, w, h)
            self.lerpHover = self.lerpHover or 0
            self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

            drawbox(4, 0, 0, w, h, LerpColor(self.lerpHover,Color(44,44,44),Color(244,60,60)))
            drawmaterial(0,w/2-s(5),h/2-s(5),s(10),s(10), Color(255,255,255), Material("cloud/f4/esc.png"))
        end
        closeBtn.DoClick = function() frame:Remove() end

        local invBtn = closepanel:Add("DButton")
        invBtn:Dock(RIGHT)
        invBtn:SetWide(s(116))
        invBtn:SetText("")
        invBtn:DockMargin(s(17), s(17), s(6), s(17))
        invBtn.Paint = function(self, w, h)
            self.lerpHover = self.lerpHover or 0
            self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

            drawbox(6, 0, 0, w, h, LerpColor(self.lerpHover,Color(44,44,44),Color(194,56,56)))
            draw.SimpleText("Инвентарь", "MKfont.19", w/2, h/2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local spacer = topPanel:Add("Panel")
        spacer:Dock(RIGHT)
        spacer:SetWide(s(523))
        spacer:DockMargin(0,0,s(68),0)
        spacer.Paint = nil

        local iconSize = s(20)
        local padLeft = s(20)
        local padGap = s(10)
        local padRight = s(20)

        local navScroll = topPanel:Add("DHorizontalScroller")
        navScroll:Dock(LEFT)
        navScroll:DockMargin(s(8), 0, s(8), 0)
        function navScroll.btnLeft:Paint()
        end
        function navScroll.btnRight:Paint()
        end
        navScroll.Paint = function(self, w, h)
            drawbox(12, 0, 0, w, h, Color(24,24,24))
        end
        
        local contentArea = frame:Add("Panel")
        contentArea:Dock(FILL)
        contentArea:DockMargin(s(34), 0, s(34), s(34))

        local name, cost, desc, id, color, icon
        local detailsPanel = contentArea:Add("Panel")
        detailsPanel:Dock(RIGHT)
        detailsPanel:SetWide(s(499))
        detailsPanel.Paint = function(me, w, h)
            drawbox(18, 0, 0, w, h-s(112), Color(24,24,24))
            if color then
                drawmaterial(18,0,0,w,h-s(112), ColorAlpha(color, 140), Material("cloud/f4/details.png"))
            end
            if icon then
                drawmaterial(18,w/2-s(150),h/2-s(206),s(300),s(300), Color(255,255,255), icon)
            end
            draw.SimpleText(name, "MKfont.23", s(33), s(28), color_white,TEXT_ALIGN_LEFT,TEXT_ALIGN_TOP)
            draw.SimpleText(cost, "MKfont.23", w - s(54), s(28), color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            draw.SimpleText("₽", "MKfont.20", w - s(37), s(31), Color(137,255,101), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        end
        
        local detModel = detailsPanel:Add("DModelPanel")
        detModel:Dock(FILL)
        detModel:SetTall(s(350))
        detModel:SetModel("models/weapons/w_physics.mdl")
        detModel:SetFOV(40)
        function detModel:LayoutEntity(ent) end

        local buyBtn = detailsPanel:Add("DButton")
        buyBtn:Dock(BOTTOM)
        buyBtn:SetTall(s(100))
        buyBtn:SetText("")
        buyBtn.Paint = function(self, w, h)
            self.lerpHover = self.lerpHover or 0
            self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)
            local bought = LocalPlayer():KylDonate_HasItem(id)

			if not bought then
                drawbox(12, 0, 0, w, h, LerpColor(self.lerpHover,Color(24,24,24),Color(194,56,56)))
                draw.SimpleText("Купить", "MKfont.28", w/2, h/2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else
                drawbox(12, 0, 0, w, h, Color(24,24,24))
                draw.SimpleText("Куплено", "MKfont.28", w/2, h/2, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)    
            end
        end


        local descPanel = detailsPanel:Add("DPanel")
        descPanel:Dock(BOTTOM)
        descPanel:SetTall(s(80))

        descPanel.Think = function(me)
            if me.lastDesc ~= desc or me.lastWidth ~= me:GetWide() then
                me.lastDesc = desc
                me.lastWidth = me:GetWide()
                
                local current_w = (me:GetWide() > 10) and me:GetWide() or s(499)
                local wrap_width = current_w - s(30)
                local font = "MKfont.18"

                surface.SetFont(font)
                local text = desc or ""
                local lines_table = {}
                local current_line = ""

                for _, block in ipairs(string.Explode("\n", text)) do
                    for _, word in ipairs(string.Explode(" ", block)) do
                        if surface.GetTextSize(word) > wrap_width then
                            for i = 1, #word do
                                local char = string.sub(word, i, i)
                                if surface.GetTextSize(current_line .. char) > wrap_width then
                                    table.insert(lines_table, current_line)
                                    current_line = char
                                else
                                    current_line = current_line .. char
                                end
                            end
                            current_line = current_line .. " "
                        else
                            local test_line = current_line .. word .. " "
                            if surface.GetTextSize(test_line) > wrap_width then
                                table.insert(lines_table, current_line)
                                current_line = word .. " "
                            else
                                current_line = test_line
                            end
                        end
                    end
                    table.insert(lines_table, current_line)
                    current_line = ""
                end
                
                local wrapped = table.concat(lines_table, "\n")
                me.cachedText = wrapped
                me.linesCount = #lines_table

                if me.linesCount <= 2 then
                    if me:GetTall() ~= s(80) then me:SetTall(s(80)) end
                elseif me.linesCount <= 6 then
                    if me:GetTall() ~= s(137) then me:SetTall(s(137)) end
                else
                    if me:GetTall() ~= s(155) then me:SetTall(s(155)) end
                end
            end
        end

        descPanel.Paint = function(me, w, h)
            local text = me.cachedText or ""
            local font = "MKfont.18"
            local lines = me.linesCount or 1
            
            surface.SetFont(font)
            local _, line_h = surface.GetTextSize("W")
            local total_text_h = lines * line_h
            
            local y_pos = s(5)
            if lines <= 2 then
                y_pos = (h / 2) - (total_text_h / 2)
            end

            draw.DrawText(text, font, w/2, y_pos, Color(255,255,255,75), TEXT_ALIGN_CENTER)
        end

        local function UpdateDetails(itemData)
            name = itemData.name
            cost = itemData.cost.def or itemData.cost.defperma
            desc = itemData.description or "Описание отсутствует."
            id = itemData.id
            color = itemData.color
            icon = itemData.icon or nil
           -- detTitle:SetText(itemData.name or "Unknown")
           -- detPrice:SetText((itemData.price or 0) .. " P")
            --descPanel:SetText(itemData.desc or "Описание отсутствует.")
            
            if itemData.model then
                detModel:SetModel(itemData.model)
                local mn, mx = detModel.Entity:GetRenderBounds()
                local size = 0
                size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
                size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
                size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )
                detModel:SetFOV( 45 )
                detModel:SetCamPos( Vector( size, size, size ) )
                detModel:SetLookAt( (mn + mx) * 0.5 )
            elseif itemData.weaponclass then
                local weaponModel
                if weapons.Get(itemData.weaponclass) then
                    weaponModel = weapons.Get(itemData.weaponclass).WorldModel or "models/error.mdl"
                else
                    weaponModel = "models/error.mdl"
                end
                detModel:SetModel(weaponModel)
                local mn, mx = detModel.Entity:GetRenderBounds()
                local size = 0
                size = math.max( size, math.abs(mn.x) + math.abs(mx.x) )
                size = math.max( size, math.abs(mn.y) + math.abs(mx.y) )
                size = math.max( size, math.abs(mn.z) + math.abs(mx.z) )
                detModel:SetFOV( 45 )
                detModel:SetCamPos( Vector( size, size, size ) )
                detModel:SetLookAt( (mn + mx) * 0.5 )  
            else
                detModel:SetModel("")
            end
            
            buyBtn.DoClick = function()
                net.Start('KylDonate')
                    net.WriteString(itemData.id)
                    net.WriteBool(false)
                net.SendToServer()
            end
        end
        net.Receive("KylDonate_UpdateClient", function()
            local newBalance = net.ReadInt(32)
            if IsValid(ActiveDonateFrame) then
                ActiveDonateFrame.DisplayMoney = newBalance
            end
        end)
        local itemsScroll = contentArea:Add("DScrollPanel")
        itemsScroll:Dock(FILL)
        itemsScroll:DockMargin(0, 0, s(20), 0)
        
        local sbar = itemsScroll:GetVBar()
        sbar:SetWide(0)

        local itemsGrid = itemsScroll:Add("DIconLayout")
        itemsGrid:Dock(TOP)
        itemsGrid:SetSpaceX(s(12))
        itemsGrid:SetSpaceY(s(12))

        local function PopulateInventory()
            itemsGrid:Clear()
            for k, v in pairs(KylDonate.Items) do
                if not LocalPlayer():KylDonate_HasItem(v.id) then continue end

            local card = itemsGrid:Add("DButton")
            local cardW, cardH = s(359), s(323) 

            card:SetSize(cardW, cardH)
            card:SetText("")

            local contentPanel = vgui.Create("DPanel", card)
            contentPanel:Dock(FILL)
            contentPanel:SetMouseInputEnabled(false)
            contentPanel.Paint = function() end

            local bool = not v.weaponclass or LocalPlayer():GetNWBool(v.weaponclass, 'nil')
            if v and bool ~= 'nil' and not IsValid(op) and (v.category == 'weapons' or v.category == 'knifes') then 
                local checkbox = vgui.Create("eui.CheckBox", card)
                local checkW, checkH = s(70), s(45) 
                local padding = s(20) 

                checkbox:SetSize(checkW, checkH)
                checkbox:SetPos(cardW - checkW - padding, cardH - checkH - padding)
                checkbox:SetChecked(bool)
                checkbox.OnChange = function(selff, val) net.Start("LibFuse:ToggleWeapon") net.WriteString(v.weaponclass) net.WriteBool(val) net.SendToServer() end
            end

                local targetFOV = 50
                local currentFOV = 50
                local baseCamPos = Vector(0, 0, 0)
                local targetCamPos = Vector(0, 0, 0)

                if v.type == "weapons" and v.weaponclass then
                    local weaponModel = (weapons.Get(v.weaponclass) and weapons.Get(v.weaponclass).WorldModel) or "models/error.mdl"
                    
                    local mdl = vgui.Create("DModelPanel", contentPanel)
                    mdl:Dock(FILL)
                    mdl:SetModel(weaponModel)
                    mdl:SetMouseInputEnabled(false)
                    mdl.LayoutEntity = function() end
                    local mn, mx = mdl.Entity:GetRenderBounds()
                    local size = 0
                    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                    
                    baseCamPos = Vector(size, size, size)
                    targetCamPos = Vector(size * 0.8, size * 0.8, size * 0.8)
                    
                    mdl.Think = function(me)
                        local isHovered = card.Hovered or card:IsChildHovered()
                        targetFOV = isHovered and 45 or 50
                        currentFOV = Lerp(FrameTime() * 8, currentFOV, targetFOV)
                        me:SetFOV(currentFOV)
                        local targetPos = isHovered and targetCamPos or baseCamPos
                        me:SetCamPos(LerpVector(FrameTime() * 8, me:GetCamPos(), targetPos))
                        me:SetLookAt((mn + mx) * 0.5)
                    end
                elseif v.icon then
                    contentPanel.Paint = function(me, w, h)
                        if v.icon and type(v.icon) == "IMaterial" then
                            surface.SetMaterial(v.icon)
                            surface.SetDrawColor(255, 255, 255, 255)
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                    end
                else
                    local mdl = vgui.Create("DModelPanel", contentPanel)
                    mdl:Dock(FILL)
                    mdl:SetModel(v.model or "models/error.mdl")
                    mdl:SetMouseInputEnabled(false)
                    mdl.LayoutEntity = function() end
                    local mn, mx = mdl.Entity:GetRenderBounds()
                    local size = 0
                    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                    
                    baseCamPos = Vector(size, size, size)
                    targetCamPos = Vector(size * 0.8, size * 0.8, size * 0.8)
                    
                    mdl.Think = function(me)
                        local isHovered = card.Hovered or card:IsChildHovered()
                        targetFOV = isHovered and 45 or 50
                        currentFOV = Lerp(FrameTime() * 8, currentFOV, targetFOV)
                        me:SetFOV(currentFOV)
                        local targetPos = isHovered and targetCamPos or baseCamPos
                        me:SetCamPos(LerpVector(FrameTime() * 8, me:GetCamPos(), targetPos))
                        me:SetLookAt((mn + mx) * 0.5)
                    end
                end

                card.Paint = function(me, w, h)
                    drawbox(14, 0, 0, w, h, Color(24,24,24))
                    me.alpha = me.alpha or 160
                    local targetAlpha = me.Hovered and 240 or 160
                    me.alpha = math.Approach(me.alpha, targetAlpha, FrameTime() * 500)

                    if v.color then 
                        local hoverColor = ColorAlpha(v.color, me.alpha)
                        drawmaterial(14, 0, 0, w, h, hoverColor, Material("cloud/f4/card.png"))
                    end
                end

                card.PaintOver = function(self, w, h)
                    draw.SimpleText(v.name, "MKfont.24", s(28), s(35), Color(255,255,255), 0, 0)
                end
            end
        end
        
        local function PopulateCategory(catID)
            itemsGrid:Clear()
            if IsValid(detailsPanel) then detailsPanel:SetVisible(true) end
            if IsValid(itemsScroll) then itemsScroll:DockMargin(0, 0, s(20), 0) end
            itemsGrid:SetSpaceX(s(12))
            itemsGrid:SetSpaceY(s(12))


            for k, v in pairs(KylDonate.Items) do
                if v.category ~= catID and catID ~= "all" then continue end 
                if v.hide then continue end

                local card = itemsGrid:Add("DButton")
                card:SetSize(s(323), s(290))
                card:SetText("")

                local contentPanel = vgui.Create("DPanel", card)
                contentPanel:Dock(FILL)
                contentPanel:SetMouseInputEnabled(false)
                contentPanel.Paint = function() end

                local targetFOV = 50
                local currentFOV = 50
                local baseCamPos = Vector(0, 0, 0)
                local targetCamPos = Vector(0, 0, 0)

                if v.type == "weapons" and v.weaponclass then
                    local weaponModel
                    if weapons.Get(v.weaponclass) then
                        weaponModel = weapons.Get(v.weaponclass).WorldModel or "models/error.mdl"
                    else
                        weaponModel = "models/error.mdl"
                    end
                    
                    local mdl = vgui.Create("DModelPanel", contentPanel)
                    mdl:Dock(FILL)
                    mdl:SetModel(weaponModel)
                    mdl:SetMouseInputEnabled(false)
                    mdl.LayoutEntity = function() end
                    local mn, mx = mdl.Entity:GetRenderBounds()
                    local size = 0
                    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                    
                    baseCamPos = Vector(size, size, size)
                    targetCamPos = Vector(size * 0.8, size * 0.8, size * 0.8)
                    
                    mdl.Think = function(me)
                        local isHovered = card.Hovered or card:IsChildHovered()
                        targetFOV = isHovered and 45 or 50
                        currentFOV = Lerp(FrameTime() * 8, currentFOV, targetFOV)
                        me:SetFOV(currentFOV)
                        
                        local targetPos = isHovered and targetCamPos or baseCamPos
                        me:SetCamPos(LerpVector(FrameTime() * 8, me:GetCamPos(), targetPos))
                        me:SetLookAt((mn + mx) * 0.5)
                    end
                    
                elseif v.icon then
                    contentPanel.Paint = function(me, w, h)
                        if v.icon and type(v.icon) == "IMaterial" then
                            surface.SetMaterial(v.icon)
                            surface.SetDrawColor(255, 255, 255, 255)
                            surface.DrawTexturedRect(0, 0, w, h)
                        end
                    end
                elseif v.model then
                    local mdl = vgui.Create("DModelPanel", contentPanel)
                    mdl:Dock(FILL)
                    mdl:SetModel(v.model)
                    mdl:SetMouseInputEnabled(false)
                    mdl.LayoutEntity = function() end
                    local mn, mx = mdl.Entity:GetRenderBounds()
                    local size = 0
                    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                    
                    baseCamPos = Vector(size, size, size)
                    targetCamPos = Vector(size * 0.8, size * 0.8, size * 0.8)
                    
                    mdl.Think = function(me)
                        local isHovered = card.Hovered or card:IsChildHovered()
                        targetFOV = isHovered and 45 or 50
                        currentFOV = Lerp(FrameTime() * 8, currentFOV, targetFOV)
                        me:SetFOV(currentFOV)
                        
                        local targetPos = isHovered and targetCamPos or baseCamPos
                        me:SetCamPos(LerpVector(FrameTime() * 8, me:GetCamPos(), targetPos))
                        me:SetLookAt((mn + mx) * 0.5)
                    end
                else
                    local mdl = vgui.Create("DModelPanel", contentPanel)
                    mdl:Dock(FILL)
                    mdl:SetModel("models/error.mdl")
                    mdl:SetMouseInputEnabled(false)
                    local mn, mx = mdl.Entity:GetRenderBounds()
                    local size = 0
                    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
                    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
                    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
                    
                    baseCamPos = Vector(size, size, size)
                    targetCamPos = Vector(size * 0.8, size * 0.8, size * 0.8)
                    
                    mdl.Think = function(me)
                        local isHovered = card.Hovered or card:IsChildHovered()
                        targetFOV = isHovered and 45 or 50
                        currentFOV = Lerp(FrameTime() * 8, currentFOV, targetFOV)
                        me:SetFOV(currentFOV)
                        
                        local targetPos = isHovered and targetCamPos or baseCamPos
                        me:SetCamPos(LerpVector(FrameTime() * 8, me:GetCamPos(), targetPos))
                        me:SetLookAt((mn + mx) * 0.5)
                    end
                end

                card.Paint = function(me, w, h)
                    drawbox(14, 0, 0, w, h, Color(24,24,24))
                    
                    me.alpha = me.alpha or 160
                    local targetAlpha = me.Hovered and 240 or 160
                    me.alpha = math.Approach(me.alpha, targetAlpha, FrameTime() * 500)

                    if not v.color then return end
                    local hoverColor = ColorAlpha(v.color, me.alpha)
                    drawmaterial(14, 0, 0, w, h, hoverColor, Material("cloud/f4/card.png"))
                end

                card.PaintOver = function(self, w, h)
                    local moneyt = string.Comma(v.cost.def or v.cost.defperma):gsub(",", ".")
                    surface.SetFont("MKfont.24")
                    local ldmoney = surface.GetTextSize(moneyt)

                    draw.SimpleText(moneyt, "MKfont.24", w - s(38), s(22), Color(255,255,255), 2, 0)
                    draw.SimpleText("₽", "MKfont.20", w - s(21), s(25), Color(137,255,101), 2, 0)

                    draw.SimpleText(v.name, "MKfont.24", s(28), h - s(50), Color(255,255,255), 0, 0)
                end

                card.DoClick = function()
                    UpdateDetails(v)
                end
            end
        end

        local activeCatBtn = nil
        invBtn.DoClick = function()
            activeCatBtn = nil 
            if IsValid(detailsPanel) then detailsPanel:SetVisible(false) end
            if IsValid(itemsScroll) then itemsScroll:DockMargin(0, 0, 0, 0) end
            itemsGrid:SetSpaceX(s(14))
            itemsGrid:SetSpaceY(s(14))

            PopulateInventory()
        end

        local totalNavWidth = 0

        for k, v in ipairs(donatebuts) do
            local btn = vgui.Create("DButton", navScroll)
            
            surface.SetFont("MKfont.19")
            local textW, textH = surface.GetTextSize(v.name)
            
            local iconSize = s(20)
            local padLeft = s(20)
            local padGap = s(10)
            local padRight = s(20)
            
            surface.SetFont("MKfont.19")
            local textW, textH = surface.GetTextSize(v.name)
            local totalW = padLeft + iconSize + padGap + textW + padRight
            
            btn:SetWide(totalW)
            btn:SetText("")
            btn:Dock(LEFT)
            local marginLeft = (k == 1) and s(17) or 0
            local marginRight = s(6)
            btn:DockMargin(marginLeft, s(17), marginRight, s(17))

            totalNavWidth = totalNavWidth + totalW + marginLeft + marginRight
            
            navScroll:AddPanel(btn)
            
            btn.Paint = function(self, w, h)
                local isSelected = (activeCatBtn == self)
                self.lerpHover = self.lerpHover or 0
                self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

                drawbox(6, 0, 0, w, h, isSelected and Color(194,56,56) or LerpColor(self.lerpHover,Color(44,44,44),Color(194,56,56)))

                if v.icon then
                    surface.SetDrawColor(255, 255, 255)
                    surface.SetMaterial(Material(v.icon, "smooth mips"))
                    surface.DrawTexturedRect(padLeft, (h - iconSize) / 2, iconSize, iconSize)
                end
            
                local textX = padLeft + iconSize + padGap
                draw.SimpleText(v.name, "MKfont.19", textX, h/2, Color(255,255,255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            end

            btn.DoClick = function(me)
                activeCatBtn = me
                PopulateCategory(v.id)
            end

            if k == 1 then 
                activeCatBtn = btn 
                PopulateCategory(v.id) 
                for _, item in pairs(KylDonate.Items) do
                    if item.category == v.id then
                        UpdateDetails(item)
                        break
                    end
                end
            end
            
            navScroll:AddPanel(btn)
        end
        navScroll:SetWide(totalNavWidth)
    end

    local function battle_pass_menu(pnl)
        fr_t = pnl:Add("Panel")
        fr_t:Dock(FILL)
        fr_t.Paint = function(self,w,h)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material("kasanov/f4/battle_pass/background.png"))
            surface.DrawTexturedRect(0, 0, w, h)
            DrawRoundedBox(0,0,0,w,h,Color(19,19,19,180))

            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material("kasanov/f4/battle_pass/car.png"))
            surface.DrawTexturedRect(s(1060), s(67), s(548), s(253))

            draw.SimpleText("Летний", "letnuu", s(106), s(9), Color(255,158,45), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            draw.SimpleText("пропуск", "nonyck", s(141), s(88), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end

        desc_pnl = fr_t:Add("DLabel")
        desc_pnl:SetPos(s(40),s(220))
        desc_pnl:SetSize(s(613),s(54))
        desc_pnl:SetFont("MKfont.15")
        desc_pnl:SetTextColor(Color(255,255,255))
        desc_pnl:SetText("Встречайте летний боевой пропуск 2024 года! Выполняйте задания и получайте\nэксклюзивные награды. Вы можете приобрести премиум пропуск, а также\nбонус к уровням, чтобы получать еще больше наград!")

        surface.SetFont("MKfont.15")
        local text = surface.GetTextSize("500/520" .. "12 уровень")
        exp_pnl = fr_t:Add("Panel")
        exp_pnl:SetSize(s(75)+text, s(53))
        exp_pnl:SetPos(s(39), s(299))
        exp_pnl.Paint = function(self,w,h)
            DrawRoundedBox(12,0,0,w,h,Color(17,17,17))
            x = draw.SimpleText("500", "MKfont.15", s(25), h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            x1 = draw.SimpleText("/520", "MKfont.15", x+s(25), h/2, Color(113,113,113), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material("kasanov/f4/battle_pass/exp.png"))
            surface.DrawTexturedRect(x+s(25)+x1+s(4), s(18), s(10.5), s(17))
            
            x2 = draw.SimpleText("12", "MKfont.15", x+s(25) + x1 + s(25), h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(" уровень", "MKfont.15", x+s(25) + x1 + s(25) + x2, h/2, Color(113,113,113), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        
        local text = surface.GetTextSize("Событие завершится через: 89 дней")
        end_time_pnl = fr_t:Add("Panel")
        end_time_pnl:SetSize(s(50)+text,s(53))
        end_time_pnl:SetPos(s(39),s(362))
        end_time_pnl.Paint = function(self,w,h)
            DrawRoundedBox(12,0,0,w,h,Color(17,17,17))
            x = draw.SimpleText("Событие завершится через: ", "MKfont.15", s(25), h/2, Color(113,113,113), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("89 дней", "MKfont.15", s(25) + x, h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local text1 = surface.GetTextSize("300".."Через: ".."21м.")
        another_end_time_idk_pnl = fr_t:Add("Panel")
        another_end_time_idk_pnl:SetPos(s(99)+text,s(362))
        another_end_time_idk_pnl:SetSize(s(137)+text1,s(53))
        another_end_time_idk_pnl.Paint = function(self,w,h)
            DrawRoundedBox(12,0,0,w,h,Color(17,17,17))
            x = draw.SimpleText("300", "MKfont.15", s(55), h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material("kasanov/f4/battle_pass/exp.png"))
            surface.DrawTexturedRect(s(62)+x, s(18), s(10.5), s(17))
            x1 = draw.SimpleText("Через: ", "MKfont.13", s(82)+x, h/2, Color(113,113,113), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("21м.", "MKfont.13", s(82)+x+x1, h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local base_pass_v = fr_t:Add("Panel")
        base_pass_v:SetPos(s(40),s(435))
        base_pass_v:SetSize(s(53), s(200))
        base_pass_v.Paint = function(self,w,h)
            DrawRoundedBox(12,0,0,w,h,Color(19,17,17))
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material("kasanov/f4/battle_pass/check_1.png"))
            surface.DrawTexturedRect(s(17), s(18), s(20), s(20))
            surface.SetMaterial(Material("kasanov/f4/battle_pass/base_pass.png"))
            surface.DrawTexturedRect(s(20), s(110), s(13), s(72))
        end
        local premium_pass_v = fr_t:Add("Panel")
        premium_pass_v:SetPos(s(40),s(666))
        premium_pass_v:SetSize(s(53), s(200))
        premium_pass_v.Paint = function(self,w,h)
            DrawRoundedBox(12,0,0,w,h,enc.clrs.rose)
            surface.SetDrawColor(255, 255, 255)
            surface.SetMaterial(Material("kasanov/f4/battle_pass/check.png"))
            surface.DrawTexturedRect(s(17), s(18), s(20), s(20))
            surface.SetMaterial(Material("kasanov/f4/battle_pass/premium_pass.png"))
            surface.DrawTexturedRect(s(20), s(110), s(13), s(72))
        end

        local scroll = fr_t:Add("DHorizontalScroller")
        scroll:SetPos(s(114),s(435))
        scroll:SetSize(s(1506), s(442))
        scroll:SetOverlap(s(-10))
        scroll.Paint = function(self,w,h)
            DrawRoundedBox(0,0,0,w,h,color_white)
        end
        local dfgsdfgsdfg = false
        local xx, yy = s(0), s(0), s(34)
        for k, v in pairs(BattlePass.Rewards) do
            if v.premium then
                local fix = scroll:Add("Panel")
                if v.premium.multi then
                    local reward = fix:Add("DButton")
                    reward:SetSize(s(265), s(210))
                    reward:SetPos((k-1)*s(265)+(k-1)*s(10),0)
                    reward:SetText("")
                    reward.Paint = function(self,w,h)
                        for kk, vv in pairs(v.premium.icon) do
                            dfgsdfgsdfg = not dfgsdfgsdfg
                            if kk == 2 or kk == 4 then
                                xx = s(137)
                            else
                                xx = s(0)
                            end
                            if kk == 3 or kk == 4 then
                                yy = s(110)
                            else
                                yy = s(0)
                            end
                            DrawRoundedBox(12,xx,yy,s(128),s(100),Color(17,17,17))
                            AddIcon(Material(vv), xx+s(34), yy+s(20), s(60), s(60), color_white)
                            AddIcon(dfgsdfgsdfg and Material("kasanov/f4/battle_pass/claimed.png") or Material("kasanov/f4/battle_pass/unclaimed.png"), xx+s(13), yy+s(79), s(10), s(10), color_white)
                        end
                    end
                    reward.DoClick = function(self)
                        print("u buy "..v.premium.name)
                    end
                    scroll:AddPanel(reward)
                else
                    local reward = fix:Add("DButton")
                    reward:SetSize(s(265), s(210))
                    reward:SetPos((k-1)*s(265)+(k-1)*s(10),0)
                    reward:SetText("")
                    reward.Paint = function(self,w,h)
                        dfgsdfgsdfg = not dfgsdfgsdfg
                        DrawRoundedBox(12,0,0,s(265),s(210),Color(17,17,17))
                        AddIcon(Material(v.premium.icon), s(66), s(27), s(130), s(130), color_white)
                        AddIcon(dfgsdfgsdfg and Material("kasanov/f4/battle_pass/claimed.png") or Material("kasanov/f4/battle_pass/unclaimed.png"), s(13), s(189), s(10), s(10), color_white)
                        draw.SimpleText(v.premium.name, "MKfont.15", w/2, s(177), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    end
                    reward.DoClick = function(self)
                        print("u buy "..v.premium.name)
                    end
                    scroll:AddPanel(reward)
                end
            else
                local fix = scroll:Add("Panel")
                if v.basic.multi then
                    local reward = fix:Add("Panel")
                    reward:SetSize(s(265), s(210))
                    reward:SetPos((k-1)*s(265)+(k-1)*s(10),s(231))
                    reward.Paint = function(self,w,h)
                        for kk, vv in pairs(v.basic.icon) do
                            dfgsdfgsdfg = not dfgsdfgsdfg
                            if kk == 2 or kk == 4 then
                                xx = s(137)
                            else
                                xx = s(0)
                            end
                            if kk == 3 or kk == 4 then
                                yy = s(110)
                            else
                                yy = s(0)
                            end
                            DrawRoundedBox(12,xx,yy,s(128),s(100),Color(17,17,17))
                            AddIcon(Material(vv), xx+s(34), yy+s(20), s(60), s(60), color_white)
                            AddIcon(dfgsdfgsdfg and Material("kasanov/f4/battle_pass/claimed.png") or Material("kasanov/f4/battle_pass/unclaimed.png"), xx+s(13), yy+s(79), s(10), s(10), color_white)
                        end
                    end
                    reward.DoClick = function(self)
                        print("u buy "..v.basic.name)
                    end
                    scroll:AddPanel(reward)
                else
                    local reward = fix:Add("Panel")
                    reward:SetSize(s(265), s(210))
                    reward:SetPos((k-1)*s(265)+(k-1)*s(10),s(231))
                    reward.Paint = function(self,w,h)
                        dfgsdfgsdfg = not dfgsdfgsdfg
                        DrawRoundedBox(12,0,0,s(265),s(210),Color(17,17,17))
                        AddIcon(Material(v.basic.icon), s(66), s(27), s(130), s(130), color_white)
                        AddIcon(dfgsdfgsdfg and Material("kasanov/f4/battle_pass/claimed.png") or Material("kasanov/f4/battle_pass/unclaimed.png"), s(13), s(189), s(10), s(10), color_white)
                        draw.SimpleText(v.basic.name, "MKfont.15", w/2, s(177), color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    end
                    reward.DoClick = function(self)
                        print("u buy "..v.basic.name)
                    end
                    scroll:AddPanel(reward)
                end
            end
        end
    end
        
    count = count + 1
    local mycount = count

    if LocalPlayer():GetGang() then
        navbar.buttons[mycount].DoClick = function()
            yes = true
            for i = 1, count do
                if navbar.buttons[i] then
                    navbar.buttons[i].active = false
                end
            end

            navbar.buttons[4].active = true
            cleanPanels()

            if (LocalPlayer():GetGang() == nil) then
                ui.StringRequest('Создать Организацию', 'Хотите создать Организацию, стоимость: ' .. rp.FormatMoney(rp.cfg.OrgCost) .. '?\n Напишите название вашей Организации.', '', function(resp)
                    net.Start('eui.gang:Create')
                    net.WriteString(resp)
                    net.SendToServer()
                end)
                fr:Remove()
                return
            end

            openOrg()
            fr:Remove()
        end
    end    

    /*count = count + 1
    local mycount = count
    
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Battlepass')
        tName:SizeToContentsX()

        RunConsoleCommand('battlepass')
        fr:Remove()
    end*/
    -- navbar.buttons[5].DoClick = function()
    --     yes = true
    --     for i = 1, 7 do
    --         navbar.buttons[i].active = false
    --     end

    --     navbar.buttons[5].active = true
    --     cleanPanels()

    --     tName:SetText("Боевой пропуск")

    --     LocalPlayer().Dolbaeb = true

    --     fr_z = fr:Add('Panel')
    --     fr_z:SetSize(s(1620), scrh)
    --     fr_z:SetPos(s(300), s(0))

    --     fr_t = fr_z:Add("Panel")
    --     fr_t:SetSize(s(1620), s(998))
    --     fr_t:SetPos(s(0), s(82))

    --     if LocalPlayer().Dolbaeb then
    --         std = fr_t:Add("Panel")
    --         std:SetPos(width(204), height(365))
    --         std:SetSize(width(390), height(430))
    --         std.Paint = function(self,w,h)
    --             DrawRoundedBox(10, 0, 0, w, h, Color(17,17,17))
    --             draw.SimpleText("Стартовый пропуск", "MKfont.20", width(39), height(34), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    --         end
    --         std_label = std:Add("DLabel")
    --         std_label:SetPos(width(40), height(44))
    --         std_label:SetSize(width(296), height(63+18+80+93))
    --         std_label:SetFont("MKfont.13")
    --         std_label:SetTextColor(Color(169,169,169))
    --         std_label:SetText("Вы получите доступ к обычным наградам до\n150 уровня. Доступ к премиум наградам\nможно открыть позже\n\nВНИМАНИЕ: Чтобы получить награды, вам\nнеобходимо получать очки опыта, выполняя\nежедневные задания или приобретая из в\nмагазине")
    --         std_start = std:Add("DButton")
    --         std_start:SetSize(s(310), s(50))
    --         std_start:SetPos(s(40), s(333))
    --         std_start:SetText("")
    --         std_start.Paint = function(self,w,h)
    --             DrawRoundedBox(5,0,0,w,h,self:IsHovered() and Color(255,76,119) or newcols.gr)
    --             draw.SimpleText("Начать бесплатно", "MKfont.13", w/2,h/2,color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    --         end
    --         std_start.DoClick = function(self)
    --             LocalPlayer().Dolbaeb = false
    --             print"STD"
    --             battle_pass_menu(fr_t)
    --         end

    --         premium = fr_t:Add("Panel")
    --         premium:SetPos(width(615), height(365))
    --         premium:SetSize(width(390), height(430))
    --         premium.Paint = function(self,w,h)
    --             DrawRoundedBox(10, 0, 0, w, h, Color(17,17,17))
    --             draw.SimpleText("Премиум пропуск", "MKfont.20", width(39), height(34), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    --         end
    --         premium_label = premium:Add("DLabel")
    --         premium_label:SetPos(width(40), height(44))
    --         premium_label:SetSize(width(296), height(63+18+80+93))
    --         premium_label:SetFont("MKfont.13")
    --         premium_label:SetTextColor(Color(169,169,169))
    --         premium_label:SetText("Вы получите доступ к обычным и премиум\nнаградам до максимального 150 уровня.\n\n\nВНИМАНИЕ: Чтобы получить награды, вам\nнеобходимо получать очки опыта, выполняя\nежедневные задания или приобретая из в\nмагазине")
    --         premium_start = premium:Add("DButton")
    --         premium_start:SetSize(s(310), s(50))
    --         premium_start:SetPos(s(40), s(333))
    --         premium_start:SetText("")
    --         premium_start.Paint = function(self,w,h)
    --             DrawRoundedBox(5,0,0,w,h,self:IsHovered() and Color(255,76,119) or newcols.gr)
    --             draw.SimpleText("Приобрести за", "MKfont.13", w/2,h/2,color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    --             surface.SetDrawColor(255, 255, 255)
    --             surface.SetMaterial(mats.dmoney)
    --             surface.DrawTexturedRect(s(155), s(17), s(17), s(17))
    --             draw.SimpleText("2 000", "MKfont.13", s(178), h/2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    --             draw.SimpleText("6 000", "MKfont.13", s(220), h/2, Color(169,169,169), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    --             surface.SetDrawColor(169, 169, 169)
    --             surface.DrawRect(s(219), s(25), s(36), s(1))
    --         end
    --         premium_start.DoClick = function(self)
    --             LocalPlayer().Dolbaeb = false
    --             print"PREMIUM"
    --             battle_pass_menu(fr_t)
    --         end

    --         king = fr_t:Add("Panel")
    --         king:SetPos(width(1025), height(365))
    --         king:SetSize(width(390), height(430))
    --         king.Paint = function(self,w,h)
    --             DrawRoundedBox(10, 0, 0, w, h, Color(17,17,17))
    --             draw.SimpleText("Королевский старт", "MKfont.20", width(39), height(34), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    --         end
    --         king_label = king:Add("DLabel")
    --         king_label:SetPos(width(40), height(44))
    --         king_label:SetSize(width(296), height(63+18+80+93))
    --         king_label:SetFont("MKfont.13")
    --         king_label:SetTextColor(Color(169,169,169))
    --         king_label:SetText("Вы получите доступ к обычным наградам до\n150 уровня, + 100 000 опыта\n\n\nВНИМАНИЕ: Чтобы получить награды, вам\nнеобходимо получать очки опыта, выполняя\nежедневные задания или приобретая из в\nмагазине")
    --         king_start = king:Add("DButton")
    --         king_start:SetSize(s(310), s(50))
    --         king_start:SetPos(s(40), s(333))
    --         king_start:SetText("")
    --         king_start.Paint = function(self,w,h)
    --             DrawRoundedBox(5,0,0,w,h,self:IsHovered() and Color(255,76,119) or newcols.gr)
    --             draw.SimpleText("Приобрести за", "MKfont.13", w/2,h/2,color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    --             surface.SetDrawColor(255, 255, 255)
    --             surface.SetMaterial(mats.dmoney)
    --             surface.DrawTexturedRect(s(155), s(17), s(17), s(17))
    --             draw.SimpleText("4 000", "MKfont.13", s(178), h/2, color_white, text, TEXT_ALIGN_CENTER)
    --             draw.SimpleText("10 000", "MKfont.13", s(220), h/2, Color(169,169,169), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    --             surface.SetDrawColor(169, 169, 169)
    --             surface.DrawRect(s(219), s(25), s(42), s(1))
    --         end
    --         king_start.DoClick = function(self)
    --             LocalPlayer().Dolbaeb = false
    --             print"KING"
    --             battle_pass_menu(fr_t)
    --         end
    --     else
    --         battle_pass_menu(fr_t)
    --     end
    -- end

    count = count + 1
    local mycount = count
    
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Модели')
        tName:SizeToContentsX()

        RunConsoleCommand('justmodels')
        fr:Remove()
    end
    
    count = count + 1
    local mycount = count
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Карты')
        tName:SizeToContentsX()

        RunConsoleCommand("say","/luck")
        fr:Remove()
    end


    count = count + 1
    local mycount = count
    local activeButtons = {}

    net.Receive("sR:RewardCheckResult", function()
        local id = net.ReadUInt(4)
        local success = net.ReadBool()
        
        if activeButtons[id] and IsValid(activeButtons[id]) then
            if success then
                activeButtons[id].state = 2
            else
                chat.AddText(Color(255, 60, 60), "Вы еще не выполнили условие!")
            end
        end
    end)

    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Награды')
        tName:SizeToContentsX()
        if RP_BONUS and RP_BONUS.Request then RP_BONUS.Request(0) end -- обновить состояние бонусов

        bonusesfr = fr:Add('Panel')
        bonusesfr:Dock(FILL)
        bonusesfr:SetWide(s(1200))

        local scroll = bonusesfr:Add("DScrollPanel")
        scroll:Dock(FILL)

        local layout = scroll:Add("DIconLayout")
        layout:Dock(FILL)
        layout:DockMargin(s(30), 0, 0, 0)
        layout:SetSpaceY(s(27))
        layout:SetSpaceX(s(27))

        local sbar = scroll:GetVBar()
        sbar:SetWide(s(5))

        table.Empty(activeButtons)

        for k, v in ipairs(sReward.config["rewards"]) do
            if v.funcname == "VerifySteamGroup" or v.funcname == "VerifyTG" or v.funcname == "VerifyDiscordJoin" then continue end -- заменены своими карточками (rp_bonus)
            local panelb = layout:Add("Panel")
            panelb:SetSize(s(486), s(270))
            panelb.Paint = function(me, w, h)
                drawbox(8, 0, 0, w, h, Color(16, 16, 16, 217))
                drawbox(8, w / 2 - s(220), s(23), s(440), s(150), Color(217, 217, 217, 8))

                drawbox(8, w - s(115), s(121), s(64), s(29), Color(217, 217, 217, 8))
                draw.SimpleText(v.reward["donate_kyl"], "MKfont.16", w - s(85) - surface.GetTextSize(v.reward["donate_kyl"]), s(134), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                drawmaterial(0, w - s(78), s(124), s(21), s(21), Color(255, 255, 255), Material("cloud/f4/rubles.png", "smooth"))

                drawmaterial(0, s(36), s(48), s(104), s(104), Color(255, 255, 255), v.mat)
                draw.SimpleText(v.name, "MKfont.26", s(161), s(72), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                draw.SimpleText(v.instruction, "MKfont.16", s(163), s(95), Color(255, 255, 255, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
            end

            local btnb = panelb:Add("DButton")
            btnb:SetText("")
            btnb:SetSize(s(440), s(62))
            btnb:SetPos(panelb:GetWide() / 2 - s(220), panelb:GetTall() - s(85))
            
            activeButtons[k] = btnb

            local buttonStates = {
                [0] = {
                    text = "Выполнить",
                    onClick = function(btn)
                        v.instructionFunc()
                        btn.state = 1
                    end
                },
                [1] = {
                    text = "Проверить",
                    onClick = function(btn)
                        net.Start("sR:NetworkingHandeler")
                        net.WriteUInt(1, 3)
                        net.WriteUInt(k, 4)
                        net.SendToServer()
                    end,
                },
                [2] = {
                    text = "Получено",
                    onClick = function(btn)
                    end,
                    disabled = true
                }
            }

            btnb.state = 0
            if v.maxuse and v.maxuse > 0 and (sReward.data["rewards"][k] and sReward.data["rewards"][k].used or 0) >= v.maxuse then
                btnb.state = 2
            end
            btnb.Paint = function(s, w, h)
                local currentStateData = buttonStates[s.state] or buttonStates[0]
                s.disabled = currentStateData.disabled or false
                CButtonPaint(s, w, h, currentStateData.text, 20)
            end

            btnb.DoClick = function(s)
                local currentStateData = buttonStates[s.state]

                if currentStateData and currentStateData.onClick then
                    currentStateData.onClick(s)
                end
            end
        end

        -- бонус за группу Steam (свой модуль rp_bonus)
        local stst = RP_BONUS and RP_BONUS.state and RP_BONUS.state.steam
        if stst and RP_BONUS.cfg.steam then
            local stcfg = RP_BONUS.cfg.steam
            local stMat = Material('cloud/f4/steam.png', 'mips smooth')
            local panels = layout:Add("Panel")
            panels:SetSize(s(486), s(270))
            panels.Paint = function(me, w, h)
                local reward = tostring(stst.reward > 0 and stst.reward or stcfg.reward)
                drawbox(8, 0, 0, w, h, Color(16, 16, 16, 217))
                drawbox(8, w / 2 - s(220), s(23), s(440), s(150), Color(217, 217, 217, 8))
                drawbox(8, w - s(115), s(121), s(64), s(29), Color(217, 217, 217, 8))
                surface.SetFont("MKfont.16")
                draw.SimpleText(reward, "MKfont.16", w - s(85) - surface.GetTextSize(reward), s(134), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                drawmaterial(0, w - s(78), s(124), s(21), s(21), Color(255, 255, 255), Material("cloud/f4/rubles.png", "smooth"))
                drawmaterial(0, s(36), s(48), s(104), s(104), Color(255, 255, 255), stMat)
                draw.SimpleText(stcfg.name, "MKfont.26", s(161), s(72), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local hint = stst.done and "Бонус получен, спасибо!" or "Вступи в нашу группу Steam!"
                draw.SimpleText(hint, "MKfont.16", s(163), s(95), Color(255, 255, 255, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
            end

            local btns = panels:Add("DButton")
            btns:SetText("")
            btns:SetSize(s(440), s(62))
            btns:SetPos(panels:GetWide() / 2 - s(220), panels:GetTall() - s(85))
            btns.Paint = function(me, w, h)
                local text = stst.done and "Получено" or (stst.opened and "Проверить" or "Выполнить")
                me.disabled = stst.done
                CButtonPaint(me, w, h, text, 20)
            end
            btns.DoClick = function()
                if stst.done then return end
                if not stst.opened then
                    stst.opened = true
                    gui.OpenURL(stcfg.group_url)
                else
                    RP_BONUS.Request(3)
                end
            end
            btns.DoRightClick = function()
                if not stst.done then gui.OpenURL(stcfg.group_url) end
            end
        end

        -- бонус за подписку на Telegram-канал (свой модуль rp_bonus)
        local tgst = RP_BONUS and RP_BONUS.state and RP_BONUS.state.tg
        if tgst and tgst.enabled and RP_BONUS.cfg.tg then
            local tgcfg = RP_BONUS.cfg.tg
            local tgMat = Material('cloud/f4/tg.png', 'mips smooth')
            local panelt = layout:Add("Panel")
            panelt:SetSize(s(486), s(270))
            panelt.Paint = function(me, w, h)
                local reward = tostring(tgst.reward)
                drawbox(8, 0, 0, w, h, Color(16, 16, 16, 217))
                drawbox(8, w / 2 - s(220), s(23), s(440), s(150), Color(217, 217, 217, 8))
                drawbox(8, w - s(115), s(121), s(64), s(29), Color(217, 217, 217, 8))
                surface.SetFont("MKfont.16")
                draw.SimpleText(reward, "MKfont.16", w - s(85) - surface.GetTextSize(reward), s(134), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                drawmaterial(0, w - s(78), s(124), s(21), s(21), Color(255, 255, 255), Material("cloud/f4/rubles.png", "smooth"))
                drawmaterial(0, s(36), s(48), s(104), s(104), Color(255, 255, 255), tgMat)
                draw.SimpleText(tgcfg.name, "MKfont.26", s(161), s(72), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local hint = tgst.done and "Бонус получен, спасибо!" or "Подпишись на наш канал в Telegram!"
                draw.SimpleText(hint, "MKfont.16", s(163), s(95), Color(255, 255, 255, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
            end

            local btnt = panelt:Add("DButton")
            btnt:SetText("")
            btnt:SetSize(s(440), s(62))
            btnt:SetPos(panelt:GetWide() / 2 - s(220), panelt:GetTall() - s(85))
            btnt.Paint = function(me, w, h)
                local text = tgst.done and "Получено" or (tgst.code ~= "" and "Проверить" or "Выполнить")
                me.disabled = tgst.done
                CButtonPaint(me, w, h, text, 20)
            end
            btnt.DoClick = function()
                if tgst.done then return end
                if tgst.code == "" then
                    RP_BONUS.Request(4)
                else
                    RP_BONUS.Request(5)
                end
            end
            btnt.DoRightClick = function()
                if tgst.code ~= "" and not tgst.done then RP_BONUS.Request(4) end -- снова открыть бота
            end
        end

        -- бонус за вступление на сервер Discord (свой модуль rp_bonus)
        local dsst = RP_BONUS and RP_BONUS.state and RP_BONUS.state.ds
        if dsst and dsst.enabled and RP_BONUS.cfg.ds then
            local dscfg = RP_BONUS.cfg.ds
            local dsMat = Material('cloud/f4/discord.png', 'mips smooth')
            local paneld = layout:Add("Panel")
            paneld:SetSize(s(486), s(270))
            paneld.Paint = function(me, w, h)
                local reward = tostring(dsst.reward)
                drawbox(8, 0, 0, w, h, Color(16, 16, 16, 217))
                drawbox(8, w / 2 - s(220), s(23), s(440), s(150), Color(217, 217, 217, 8))
                drawbox(8, w - s(115), s(121), s(64), s(29), Color(217, 217, 217, 8))
                surface.SetFont("MKfont.16")
                draw.SimpleText(reward, "MKfont.16", w - s(85) - surface.GetTextSize(reward), s(134), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                drawmaterial(0, w - s(78), s(124), s(21), s(21), Color(255, 255, 255), Material("cloud/f4/rubles.png", "smooth"))
                drawmaterial(0, s(36), s(48), s(104), s(104), Color(255, 255, 255), dsMat)
                draw.SimpleText(dscfg.name, "MKfont.26", s(161), s(72), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local hint = dsst.done and "Бонус получен, спасибо!"
                    or (dsst.code ~= "" and ("Напиши в Discord: /бонус " .. dsst.code))
                    or "Зайди на наш сервер Discord!"
                draw.SimpleText(hint, "MKfont.16", s(163), s(95), Color(255, 255, 255, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
            end

            local btnd = paneld:Add("DButton")
            btnd:SetText("")
            btnd:SetSize(s(440), s(62))
            btnd:SetPos(paneld:GetWide() / 2 - s(220), paneld:GetTall() - s(85))
            btnd.Paint = function(me, w, h)
                local text = dsst.done and "Получено" or (dsst.code ~= "" and "Проверить" or "Выполнить")
                me.disabled = dsst.done
                CButtonPaint(me, w, h, text, 20)
            end
            btnd.DoClick = function()
                if dsst.done then return end
                if dsst.code == "" then
                    RP_BONUS.Request(6)
                else
                    RP_BONUS.Request(7)
                end
            end
            btnd.DoRightClick = function()
                if dsst.code ~= "" and not dsst.done then RP_BONUS.Request(6) end -- снова скопировать код и открыть Discord
            end
        end

        -- бонус за группу ВК (свой модуль rp_bonus)
        local vkst = RP_BONUS and RP_BONUS.state and RP_BONUS.state.vk
        if vkst and vkst.enabled then
            local vkcfg = RP_BONUS.cfg.vk
            local vkMat = Material('cloud/f4/vk.png', 'smooth mips')
            local panelv = layout:Add("Panel")
            panelv:SetSize(s(486), s(270))
            panelv.Paint = function(me, w, h)
                local reward = tostring(vkst.reward)
                drawbox(8, 0, 0, w, h, Color(16, 16, 16, 217))
                drawbox(8, w / 2 - s(220), s(23), s(440), s(150), Color(217, 217, 217, 8))
                drawbox(8, w - s(115), s(121), s(64), s(29), Color(217, 217, 217, 8))
                surface.SetFont("MKfont.16")
                draw.SimpleText(reward, "MKfont.16", w - s(85) - surface.GetTextSize(reward), s(134), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                drawmaterial(0, w - s(78), s(124), s(21), s(21), Color(255, 255, 255), Material("cloud/f4/rubles.png", "smooth"))
                drawmaterial(0, s(36), s(48), s(104), s(104), Color(255, 255, 255), vkMat)
                draw.SimpleText(vkcfg.name, "MKfont.26", s(161), s(72), Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                local hint = vkst.done and "Бонус получен, спасибо!"
                    or (vkst.code ~= "" and ("Отправь код " .. vkst.code .. " в сообщения группы"))
                    or "Вступи в группу и отправь ей код"
                draw.SimpleText(hint, "MKfont.16", s(163), s(95), Color(255, 255, 255, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
            end

            local btnv = panelv:Add("DButton")
            btnv:SetText("")
            btnv:SetSize(s(440), s(62))
            btnv:SetPos(panelv:GetWide() / 2 - s(220), panelv:GetTall() - s(85))
            btnv.Paint = function(me, w, h)
                local text = vkst.done and "Получено" or (vkst.code ~= "" and "Проверить" or "Выполнить")
                me.disabled = vkst.done
                CButtonPaint(me, w, h, text, 20)
            end
            btnv.DoClick = function()
                if vkst.done then return end
                if vkst.code == "" then
                    RP_BONUS.Request(1)
                else
                    RP_BONUS.Request(2)
                end
            end
            btnv.DoRightClick = function()
                if vkst.code ~= "" and not vkst.done then RP_BONUS.Request(1) end -- повторно скопировать код и открыть диалог
            end
        end
    end
	
	hook.Add("500rgoida", "OpenRewardsTab_FromPromoPanel", function()
        if navbar and navbar.buttons and navbar.buttons[mycount] then
            navbar.buttons[mycount].DoClick()
        end
    end)
	
    -- вкладка «Билеты» убрана из F4
    count = count + 1
    local mycount = count
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('JUSTBET')
        tName:SizeToContentsX()

        RunConsoleCommand("justbet")
        fr:Remove()
    end

    count = count + 1
    local mycount = count

    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Группа VK')
        tName:SizeToContentsX()

        gui.OpenURL('https://vk.com/muxosranskrp')
        fr:Remove()
    end

    count = count + 1
    local mycount = count
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Tg')
        tName:SizeToContentsX()

        gui.OpenURL('https://t.me/just_roleplay')
        fr:Remove()
    end

    count = count + 1
    local mycount = count
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Discord')
        tName:SizeToContentsX()

        gui.OpenURL('https://discord.gg/648ZUgd5BV')
        fr:Remove()
    end
    /*navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Аукцион построек')
        tName:SizeToContentsX()

        RunConsoleCommand("say","/shopad")
        fr:Remove()
    end    */
        
    count = count + 1
    local mycount = count

    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('ПРАВИЛА')
        tName:SizeToContentsX()

        gui.OpenURL('https://docs.google.com/document/d/1zDDD-w3ozBEUfo7XUpUtqJXG2NboFGAE-0kN963LkUg/edit?tab=t.0')
        fr:Remove()
    end


    count = count + 1
    local mycount = count

    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('НАСТРОЙКИ')
        tName:SizeToContentsX()

        backgr_settings = fr:Add('Panel')
        backgr_settings:Dock(FILL)
 
        local backgr_cat = backgr_settings:Add('Panel') 
        backgr_cat:Dock(LEFT)
        backgr_cat:SetWide(s(610))

        backgr_cat:DockMargin(s(31), s(10), s(16), s(37))
        backgr_cat:SetWide(s(360))

        local desc_cats = backgr_cat:Add('Panel')
        desc_cats:Dock(TOP)
        desc_cats:SetTall(s(50))
        desc_cats:DockMargin(0, 0, 0, s(12))
        desc_cats.Paint = function(_, w, h)
            drawbox(8, 0, 0, w, h, Color(16, 17, 20, 220))
            drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 24), 1)
            draw.SimpleText('Категории настроек', 'MKfont.18', s(18), h / 2, color_white, 0, 1)
        end

        local categories = backgr_cat:Add('Panel')
        categories:Dock(FILL)

        local selected = orderedCategoriesSettings[1]
        for cat, catname in pairs(orderedCategoriesSettings) do
            local catbuts = categories:Add('DButton')
            catbuts:Dock(TOP)
            catbuts:DockMargin(0, 0, 0, s(8))
            catbuts:SetTall(s(50))
            catbuts:SetText('')
            catbuts.Paint = function(me, w, h)
                me.active = (selected == catname)
                CCatButtonPaint(me, w, h, catname)
            end
            catbuts.DoClick = function()
                surface.PlaySound('ui/buttonclickrelease.wav')
                selected = catname
                refresh_page(catname, categorySettings[catname])
            end
        end

        local backgr_setting
        function refresh_page(cat, catname)
            if IsValid(backgr_setting) then backgr_setting:Remove() end

            backgr_setting = backgr_settings:Add('Panel')
            backgr_setting:Dock(FILL)
            backgr_setting:DockMargin(0, s(10), s(40), s(37))

            local desc_setting = backgr_setting:Add('Panel')
            desc_setting:Dock(TOP)
            desc_setting:SetTall(s(50))
            desc_setting:DockMargin(0, 0, 0, s(12))
            desc_setting.Paint = function(_, w, h)
                drawbox(8, 0, 0, w, h, Color(16, 17, 20, 220))
                drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 24), 1)
                draw.SimpleText(cat, 'MKfont.18', s(18), h / 2, color_white, 0, 1)
            end

            local fr_setting = backgr_setting:Add('Panel')
            fr_setting:Dock(FILL)
            fr_setting.Paint = function(_, w, h)
                drawbox(8, 0, 0, w, h, Color(16, 17, 20, 215))
                drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 24), 1)
            end

            local setting = fr_setting:Add(catname[1])
            setting:Dock(FILL)
            if cat ~= 'БИНД КЛАВИШ' and cat ~= 'ПРИЦЕЛ' and cat ~= 'ЦВЕТА' then
                setting:SetSetting(catname[2])
            end
            setting:DockMargin(s(24), s(18), s(24), s(18))

            timer.Simple(0, function()
                if not IsValid(setting) then return end
                local function styleChildScrolls(pnl)
                    for _, ch in ipairs(pnl:GetChildren()) do
                        if ch.GetVBar then
                            local vb = ch:GetVBar()
                            if IsValid(vb) then
                                vb:SetWide(s(4))
                                vb:SetHideButtons(true)
                                vb.Paint = function(_, w, h) drawbox(2, 0, 0, w, h, Color(255, 255, 255, 10)) end
                                vb.btnGrip.Paint = function(g, w, h)
                                    local down = g.Depressed or g.Dragging or (g:IsHovered() and input.IsMouseDown(MOUSE_LEFT))
                                    drawbox(2, 0, 0, w, h, down and Color(171, 43, 42) or (g:IsHovered() and Color(120, 120, 125) or Color(70, 72, 78)))
                                end
                            end
                        end
                        styleChildScrolls(ch)
                    end
                end
                styleChildScrolls(setting)
            end)
        end
        refresh_page('ГЛАВНОЕ',{'f4_set',{'Other','Другое','Третье лицо','Худ'}})
    end

    -- при новом меню профессий F4 открывается на «Магазине», иначе сразу перекидывало бы в профессии
    if ((F4JobsCloudEnabled and F4JobsCloud) or (F4JobsNew and F4OpenJobs)) and navbar.buttons[2] then
        navbar.buttons[2].DoClick()
    elseif navbar.buttons[1] then
        navbar.buttons[1].DoClick()
    end
   /*
    count = count + 1
    local mycount = count
    navbar.buttons[count].DoClick = function()
        yes = true
        for i = 1, count do
            if navbar.buttons[i] then
                navbar.buttons[i].active = false
            end
        end

        navbar.buttons[mycount].active = true
        cleanPanels()

        tName:SetText('Контент')
        tName:SizeToContentsX()

        gui.OpenURL('https://steamcommunity.com/sharedfiles/filedetails/?id=3083270510')
        fr:Remove()
    end*/
end)
