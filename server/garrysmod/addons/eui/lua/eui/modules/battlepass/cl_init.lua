


eui.battlepass = eui.battlepass or {}

local scrW, scrH = ScrW(), ScrH()

hook.Add('OnScreenSizeChanged', 'eui.battlepass:OnScreenSizeChanged', function(_, _, w, h)
    scrW, scrH = w, h
end)

local roundedBox = paint.roundedBoxes.roundedBox

local sw, sh = eui.ScaleWide, eui.ScaleTall

local function swicthPanel(oldPage, page, fromback)
    local panel1 = oldPage
    panel1:MoveTo(fromback and -panel1:GetWide() or panel1:GetWide(), panel1:GetY(), .6)

    local panel = page
    panel:SetX(fromback and panel1:GetWide() or -panel1:GetWide())
    panel:MoveTo(0, panel1:GetY(), .6)
end

function eui.battlepass.Menu(tbl)
    local frame = vgui.Create('eui.Frame')
    frame:SetSize(scrW, scrH)
    frame:MakePopup()
    frame:RunAnimation()
    frame:SetCloseButton(KEY_ESCAPE)
    function frame:Paint(w, h)
        local alpha = surface.GetAlphaMultiplier()
        local x, y = self:LocalToScreen(0, 0)

        roundedBox(0, x, y, w, h, eui.Color('222222', 99.9 * alpha))    
    end

    local header = frame:Add('eui.Header')
    header:Dock(TOP)
    header:Margin(sh(67), sh(40), sh(67))
    header:SetFrame(frame)

    local container = frame:Add('Panel')
    container:Dock(FILL)
    container:Margin(sh(67), 0, sh(67), sh(84))

    local buy = header:AddButton()
    buy:SetColor(eui.Color('1E1E1E'))
    buy:SetInfo('Купить опыт', eui.Font('20:SemiBold'))
    buy.noSelected = true
    function buy:Click()
        eui.battlepass.BuyPanel(frame)
    end

    local tasks = header:AddButton()
    tasks:SetColor(eui.Color('1E1E1E'))
    tasks:SetInfo('Задания', eui.Font('20:SemiBold'))
    function tasks:Click()
        if container.id == 2 then return end
        
        local old = container.id
        swicthPanel(container.page, eui.battlepass.tasksPage(container, tbl), old < container.id)
    end

    local main = header:AddButton()
    main:SetColor(eui.Color('1E1E1E'))
    main:SetInfo('Главная', eui.Font('20:SemiBold'))
    main:SetSelected(true)
    function main:Click()
        if container.id == 1 then return end
        
        local old = container.id
        swicthPanel(container.page, eui.battlepass.mainPage(container), old < container.id)
    end

    eui.battlepass.mainPage(container)
    
    return frame
end

-- if IsValid(DEBUG) then
--     DEBUG:Remove()
-- end

-- DEBUG = eui.battlepass.Menu()



