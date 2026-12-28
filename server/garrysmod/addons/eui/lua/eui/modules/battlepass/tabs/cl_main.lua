


local scrW = ScrW()

hook.Add('OnScreenSizeChanged', 'eui.battlepass.mainPage:OnScreenSizeChanged', function(_, _, w, _)
    scrW = w
end)

local roundedBox = paint.roundedBoxes.roundedBox
local simpleText = draw.SimpleText

local sw, sh = eui.ScaleWide, eui.ScaleTall

local function drawScroll(parent, text, premium, lvl, container)
    local scroll = parent:Add('eui.battlepass.Scroll')
    container.scrollBar = scroll.Scrollbar
    scroll.Scrollbar:SetTall(0)
    function scroll:Paint()
        paint.startPanel(self, false, true)
    end
    function scroll:PaintOver()
        paint.endPanel(false, true)
    end

    local info = parent:Add('Panel')
    info:Dock(LEFT)
    info:Margin(0, 0, sh(15))
    info:SetWide(sh(50))
    function info:Paint(w, h)
        local x, y = self:LocalToScreen(0, 0)
        roundedBox(10, x, y, w, h, eui.Color('121514'))

        local old = DisableClipping(true)
        local center = Vector(x + w / 2, y + h / 2)
        local matrix = Matrix()
        matrix:Translate(center)
        matrix:Rotate(Angle(0, -90, 0))
        matrix:Translate(-center)
    
        cam.PushModelMatrix(matrix, true)
            simpleText(text, eui.Font('14:Medium'), -w, h / 2, color_white, 1, 1)
        cam.PopModelMatrix()
   
        DisableClipping(old)
    end

    scroll.tbl = {}
    for k, v in next, eui.battlepass.rewards[premium] do
        // похуй мне
        local active
        if premium == 'Premium' and not LocalPlayer():IsBPPremium() then
            active = false
        elseif lvl >= k then
            active = true
        end

        local item = scroll:Add('eui.battlepass.Reward')
        item:Dock(LEFT)
        item:Margin(0, 0, sh(10))
        item:SetWide(sh(280))
        item:SetColor(v.color)
        item:SetName(v.name)
        item:SetIcon(v.icon[1], v.icon[2])
        item:SetTaked(k)
        item:SetActive(active)
        item:SetDesc(v.desc)
        item:SetPremium(premium)
        function item:DoClick()
            container.scrollPos = scroll.Scrollbar:GetScroll() 
            net.Start('eui.battlepass:Take')
            net.WriteUInt(k, 9)
            net.WriteString(premium)
            net.SendToServer()
        end
        scroll.tbl[#scroll.tbl + 1] = item
    end

    return scroll
end

function eui.battlepass.mainPage(container)
    local scroll = container:Add('Panel')
    scroll:SetSize(scrW - sh(132), sh(800))
    scroll:SetPos(0, sh(62))
    function scroll:Paint()
        paint.startPanel(self, false, true)
    end
    function scroll:PaintOver()
        paint.endPanel(false, true)
    end

    container.page = scroll
    container.id = 1

    local info = scroll:Add('Panel')
    info:Dock(TOP)
    info:SetTall(sh(120))

    local name = info:Add('eui.Label')
    name:Dock(LEFT)
    name:SetInfo('JUST', eui.Font('24:Bold'))
        
    local desc = info:Add('eui.Panel')
    desc:Dock(LEFT)
    desc:Margin(sh(12), sh(35), 0, sh(35))
    desc:SetInfo('PASS', eui.Font('20:SemiBold'), FILL, 5)

    local completion = info:Add('eui.NewPanel')
    completion:Dock(RIGHT)
    completion:SetWide(300)
    completion:Margin(sh(12), sh(35), 0, sh(35))
    completion:SetInfo('Событие завершится через: ', eui.Font('16:Medium'), eui.Color('FFFFFF', 50))
    completion:SetInfo('10 дней', eui.Font('16:Bold'))
    completion:SetColor(eui.Color('121514'))

    local lvl = LocalPlayer():GetBPLvl()

    local scrollPanel = scroll:Add('Panel')
    scrollPanel:Dock(TOP)
    scrollPanel:Margin(0, sh(20))
    scrollPanel:SetTall(eui.ScaleTall(250))

    local defaultScroll = drawScroll(scrollPanel, 'Обычный', 'Default', lvl, container)
    defaultScroll:Dock(FILL)

    local scrollPanel = scroll:Add('Panel')
    scrollPanel:Dock(TOP)
    scrollPanel:Margin(0, sh(20))
    scrollPanel:SetTall(eui.ScaleTall(250))

    local primeScroll = drawScroll(scrollPanel, 'Премиум', 'Premium', lvl, container)
    primeScroll:Dock(FILL)

    local lvlPanel = scroll:Add('eui.battlepass.Scroll')
    lvlPanel:Dock(TOP)
    lvlPanel:Margin(sh(65), sh(10))
    lvlPanel:SetTall(sh(30))
    lvlPanel.Scrollbar:SetTall(0)
    function lvlPanel:Paint()
        paint.startPanel(self, false, true)
    end
    function lvlPanel:PaintOver()
        paint.endPanel(false, true)
    end
    function primeScroll.Think(s)
		defaultScroll.Scrollbar:SetScroll(s.Scrollbar.Scroll)
		lvlPanel.Scrollbar:SetScroll(s.Scrollbar.Scroll)
	end
    function defaultScroll:OnMouseWheeled(delta)
        delta = delta * -2
        local scr = primeScroll.Scrollbar
        local scr2 = lvlPanel.Scrollbar
        delta = delta * 25 * scr.ScrollSpeed

        scr:SetScroll(scr:GetScroll() + delta)
        scr2:SetScroll(scr2:GetScroll() + delta)
    end

    local exp = LocalPlayer():GetBPExp()
    local bars = {}
    for i = 1, #eui.battlepass.rewards['Premium'] do
        local index = math.min(i + 1, #eui.battlepass.rewards)

        local count = lvlPanel:Add('eui.NewPanel')
        count:Dock(LEFT)
        count:Margin(0, 0, sh(250))
        count:SetWide(sh(40))
        count:SetColor(eui.Color('121514'))
        count:SetInfo(i, eui.Font('14:Medium'))
        count:SetAlign(1)

        local bar = lvlPanel:Add('Panel')
        bars[#bars + 1] = {bar = bar, count = count}
        function bar:Paint(w, h)
            local x, y = self:LocalToScreen(0, 0)

            roundedBox(10, x, y, w, h, eui.Color('121514'))

            if lvl > i then
                roundedBox(10, x, y, w, h, eui.Color('FF4C78'))
            end
    
            if lvl == i then
                local progress = exp / eui.battlepass.exp
                roundedBox(10, x, y, w * progress, h, eui.Color('FF4C78'))
            end
        end
    end

    function scroll:PerformLayout()
        for k, v in next, bars do
            local index = math.min(k + 1, #eui.battlepass.rewards['Premium'])
            local newLvl = bars[index].count
            local lvl = v.count

            v.bar:SetPos(lvl:GetX() + lvl:GetWide() + sh(8), sh(11))
            v.bar:SetSize(newLvl:GetX() - v.bar:GetX() - sh(8), sh(4))
        end
    end

    local info = scroll:Add('Panel')
    info:Dock(TOP)
    info:SetTall(sh(50))
    info:Margin(0, sh(10))
    
    local myLvl = info:Add('eui.Button')
    myLvl:Dock(RIGHT)
    myLvl:SetWide(sh(150))
    myLvl:SetInfo('Мой уровень', eui.Font('16:Medium'))
    function myLvl:DoClick()
        if not defaultScroll.tbl[lvl] then return end
        
        local bar = primeScroll.Scrollbar

        local anim = bar:NewAnimation(0.5, 0, 1)
        anim.StartPos = bar:GetScroll()
        anim.TargetPos = defaultScroll.tbl[lvl]:GetX()
        anim.Think = function(anim, pnl, fraction)
            pnl:SetScroll(Lerp(fraction, anim.StartPos, anim.TargetPos))
        end
    end
    
    local tbl = {
        {
            name = '>',
            func = function()
                local bar = primeScroll.Scrollbar

                local anim = bar:NewAnimation(0.5, 0, 1)
                anim.StartPos = bar:GetScroll()
                anim.TargetPos = bar:GetScroll() + 300
                anim.Think = function(anim, pnl, fraction)
                    pnl:SetScroll(Lerp(fraction, anim.StartPos, anim.TargetPos))
                end
            end
        },
        {
            name = '<',
            func = function()
                local bar = primeScroll.Scrollbar

                local anim = bar:NewAnimation(0.5, 0, 1)
                anim.StartPos = bar:GetScroll()
                anim.TargetPos = bar:GetScroll() - 300
                anim.Think = function(anim, pnl, fraction)
                    pnl:SetScroll(Lerp(fraction, anim.StartPos, anim.TargetPos))
                end
            end
        }
    }

    for k, v in next, tbl do
        local button = info:Add('eui.Button')
        button:Dock(RIGHT)
        button:Margin(0, 0, sh(10))
        button:SetInfo(v.name, eui.Font('20:Bold'))
        function button:PerformLayout(w, h)
            self:SetWide(h)
        end
        button.DoClick = v.func
    end

    return scroll
end

-- if IsValid(DEBUG) then
--     DEBUG:Remove()
-- end

-- DEBUG = eui.battlepass.Menu()



