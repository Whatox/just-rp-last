


local scrW = ScrW()

hook.Add('OnScreenSizeChanged', 'eui.battlepass.mainPage:OnScreenSizeChanged', function(_, _, w)
    scrW = w
end)

local roundedBox = paint.roundedBoxes.roundedBox

local sw, sh = eui.ScaleWide, eui.ScaleTall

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

function eui.battlepass.tasksPage(container, tbl)
    local scroll = container:Add('eui.ScrollPanel')
    scroll:SetSize(scrW - sh(132), sh(800))
    scroll:SetPos(0, sh(62))
    function scroll:Paint()
        paint.startPanel(self, false, true)
    end
    function scroll:PaintOver()
        paint.endPanel(false, true)
    end

    container.page = scroll
    container.id = 2

    local layout = scroll:Add('DIconLayout')
    layout:Dock(FILL)
    layout:SetSpaceX(5)
    layout:SetSpaceY(5)

    for k, v in next, eui.battlepass.missions do
        if not tbl[k] then continue end

        local mission = layout:Add('eui.NewPanel')
        mission:SetSize(sh(440), sh(250))
        mission:SetColor(eui.Color('121514'))
        function mission:PerformLayout(w, h)
            local count = panelCount(layout)
            local size = 4 * sh(440) + 3 * sw(5)
            local dif = layout:GetWide() - size
            local wsize = dif / 4 - scroll:GetVBar():GetWide()

            self:SetWide(sh(440) + wsize)
        end

        local titlePanel = mission:Add('Panel')
        titlePanel:Dock(TOP)
        titlePanel:Margin(sh(20), sh(20), sh(20))
        
        local title = titlePanel:Add('eui.Label')
        title:Dock(LEFT)
        title:SetInfo(v.name, eui.Font('18:Bold'))

        local info = titlePanel:Add('eui.Label')
        info:Dock(RIGHT)
        info:SetInfo(' exp', eui.Font('16:Medium'))
        info:SetColor(eui.Color('7DD921'))
        
        local reward = titlePanel:Add('eui.Label')
        reward:Dock(RIGHT)
        reward:SetInfo(v.exp, eui.Font('16:Medium'))

        local descPanel = mission:Add('Panel')
        descPanel:Dock(FILL)
        descPanel:Margin(sh(20), sh(20), sh(20), sh(20))

        local txt = string.Wrap(eui.Font('16:Medium'), v.desc, mission:GetWide() - sh(40))

        for k, v in next, txt do
            local str = descPanel:Add('eui.Label')
            str:Dock(TOP)
            str:SetInfo(v, eui.Font('16:Medium'))
            str:SetColor(eui.Color('FFFFFF', 50))
        end

        local missions = LocalPlayer():GetBPMissions()
        local progress = istable(missions[k]) and missions[k].progress or missions[k] == true and true or 0
        local procent = isbool(progress) and 100 or progress / v.need * 100

        local progressPanel = mission:Add('Panel')
        progressPanel:Dock(BOTTOM)
        progressPanel:SetTall(sh(50))
        progressPanel:Margin(sh(20), 0, sh(20), sh(20))
        
        local titlePanel = progressPanel:Add('Panel')
        titlePanel:Dock(TOP)

        local title = titlePanel:Add('eui.NewPanel')
        title:Dock(LEFT)
        if not isbool(progress) then
            title:SetInfo('Прогресс: ', eui.Font('16:Medium'), eui.Color('FFFFFF', 50))
            title:SetInfo(progress .. ' ', eui.Font('16:Medium'))
            title:SetInfo('/ ' .. v.need, eui.Font('16:Medium'), eui.Color('FFFFFF', 50))
        else
            title:SetInfo('Выполнено', eui.Font('16:Medium'), eui.Color('FFFFFF', 50))
        end
        title:SetAlign(0)
        title:SizeToContent()
        title:SetColor(color_transparent)

        local info = titlePanel:Add('eui.Label')
        info:Dock(RIGHT)
        info:SetInfo(procent .. ' %', eui.Font('16:Medium'))

        local bar = progressPanel:Add('Panel')
        bar:Dock(BOTTOM)
        bar:SetTall(sh(4))
        function bar:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)

            roundedBox(6, x, y, w, h, eui.Color('303030'))
            roundedBox(6, x, y, w * procent / 100, h, eui.Color('FF4C78'))
        end
    end

    return scroll
end

-- if IsValid(DEBUG) then
--     DEBUG:Remove()
-- end

-- DEBUG = eui.battlepass.Menu()



