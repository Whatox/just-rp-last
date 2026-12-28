


local scrW, scrH = ScrW(), ScrH()

hook.Add('OnScreenSizeChanged', 'eui.battlepass.BuyPanel:OnScreenSizeChanged', function(_, _, w, h)
    scrW, scrH = w, h
end)

local frame

local sw, sh = eui.ScaleWide, eui.ScaleTall

local roundedBox = paint.roundedBoxes.roundedBox
local simpleText = draw.SimpleText

local blur = Material('pp/blurscreen')
local function drawBlur(panel, amount)
    local x, y = panel:LocalToScreen(0, 0)

    surface.SetDrawColor(255, 255, 255)
    surface.SetMaterial(blur)

    for i = 1, 3 do
        blur:SetFloat('$blur', (i / 3) * (amount or 6))
        blur:Recompute()
        
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
    end
end

local tbl = {'1', '2', '3', '4', '5', '6', '7', '8', '9', '0'}
local function checkLetter(str)
    local accept = false 

    for k, v in next, tbl do 
        if v ~= string.upper(str) then continue end

        accept = true 
    end 

    return accept 
end

local function changeText(panel, text)
    panel:SetInfo(text, eui.Font('18:SemiBold'))

    timer.Simple(1, function()
        if not IsValid(panel) then return end

        panel:SetInfo('ПОСТАВИТЬ СТАВКУ', eui.Font('18:SemiBold'))
    end)
end

function eui.battlepass.BuyPanel(mainFrame)
    if IsValid(frame) then return end

    local price = eui.battlepass.minPrice

    local panels = {}
    local tbl = {
        {
            lbl = 'Очки',
            desc = 'Сколько хотите купить очков',
            panel = 'eui.TextEntry',
            func = function(panel)
                function panel.textEntry:AllowInput(str)
                    return not checkLetter(str)
                end
                function panel.textEntry:OnChange()
                    price = self:GetValue()
                    price = tonumber(price)

                    if not isnumber(price) then
                        price = eui.battlepass.minPrice 
                        self:SetText(price)
                        self:SetCaretPos(string.len(price))
                    end

                    panels[2]:SetInfo(price * 2, eui.Font('20:Medium'), sh(24))
                end
                function panel.textEntry:OnLoseFocus()
                    if tonumber(self:GetValue()) < eui.battlepass.minPrice or not isnumber(price) then
                        price = eui.battlepass.minPrice 
                        self:SetText(price)
                        self:SetCaretPos(string.len(price))
                        panels[2]:SetInfo(price * 2, eui.Font('20:Medium'), sh(24))
                    end
                end

                panel:SetInfo(eui.battlepass.minPrice, eui.Font('20:Medium'), sh(24))
            end
        },
        {
            lbl = 'Сумма',
            desc = 'Сумма за очки',
            panel = 'eui.TextEntry',
            func = function(panel)
                function panel.textEntry:AllowInput(str)
                    return not checkLetter(str)
                end
                function panel.textEntry:OnChange()
                    price = self:GetValue()
                    price = tonumber(price)

                    if not isnumber(price) then 
                        price = eui.battlepass.minPrice * eui.battlepass.expPrice 
                        self:SetText(price)
                        self:SetCaretPos(string.len(price))
                    end

                    panels[1]:SetInfo(math.Round(price / eui.battlepass.expPrice), eui.Font('20:Medium'), sh(24))
                end
                function panel.textEntry:OnLoseFocus()
                    if tonumber(self:GetValue()) < eui.battlepass.minPrice * eui.battlepass.expPrice or not isnumber(price) then
                        price = eui.battlepass.minPrice
                        self:SetText(price * eui.battlepass.expPrice)
                        self:SetCaretPos(string.len(price * eui.battlepass.expPrice))
                        panels[1]:SetInfo(price , eui.Font('20:Medium'), sh(24))
                    end
                end

                panel:SetInfo(eui.battlepass.minPrice * 2, eui.Font('20:Medium'), sh(24))
            end
        },
    }
    
    frame = vgui.Create('eui.Frame')
    frame:SetSize(scrW, scrH)
    frame:RunAnimation()
    frame:MakePopup()
    frame:SetCloseButton(KEY_ESCAPE)
    function frame:Paint(w, h)
        local x, y = self:LocalToScreen(0, 0)

        drawBlur(self, 10)
        roundedBox(0, x, y, w, h, eui.Color('0F0F0F', 60))
    end

    local main = frame:Add('eui.Panel')
    main:SetSize(sh(726), sh(497))
    main:Center()
    main:SetColor(eui.Color('1E1E1E'))

    local container = main:Add('Panel')
    container:Dock(FILL)
    container:Margin(sh(42), sh(42), sh(42), sh(42))

    for k, v in next, tbl do
        local panel = container:Add('Panel')
        panel:Dock(TOP)
        panel:Margin(0, 0, 0, sh(34))
        panel:SetTall(sh(133))

        local title = panel:Add('eui.Label')
        title:Dock(TOP)
        title:SetInfo(v.lbl, eui.Font('24:SemiBold'))

        local info = panel:Add(v.panel)
        info:Dock(TOP)
        info:Margin(0, sh(13))
        info:SetTall(sh(61))
        info:SetColor(eui.Color('141414'))
        panels[#panels + 1] = info
        v.func(info)

        local desc = panel:Add('eui.Label')
        desc:Dock(BOTTOM)
        desc:SetInfo(v.desc, eui.Font('18:Medium'))
        desc:SetColor(eui.Color('B3B3B3'))
    end

    local placeBet = container:Add('eui.Button')
    placeBet:Dock(BOTTOM)
    placeBet:SetTall(sh(61))
    placeBet:SetInfo('КУПИТЬ', eui.Font('18:SemiBold'))
    placeBet:SetColor(placeBet.lerpColor)
    placeBet:SetHover(100, 50)
    function placeBet:DoClick()
        if not price then
            changeText(self, 'ВЫ НЕ ВВЕЛИ СУММУ')
            return
        end

        price = tonumber(price)

        if price < eui.battlepass.minPrice then
            changeText(self, 'СУММА СЛИШКОМ МАЛЕНЬКАЯ')
            return
        end

        net.Start('eui.battlepass:Buy')
        net.WriteUInt(price, 32)
        net.SendToServer()

        frame:Close()
        mainFrame:Close()
    end

    local close = main:Add('eui.Close')
    close:SetSize(sh(42), sh(42))
    close:SetPos(main:GetWide() - close:GetWide() - sh(20), sh(20))
    close:SetFrame(frame)
    function close:Paint(w, h)
        simpleText('✕', eui.Font('14:SemiBold'), w / 2, h / 2, color_white, 1, 1)
    end

    return frame
end

-- eui.battlepass.BuyPanel()



