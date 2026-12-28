--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/weapons/dex_phone/cl_init.lua <
    > Callstack:  <
]]

include('shared.lua')

local panel = nil
local currentItemIndex = 1
local totalItems = 0
local items = {}
local materialCache = {}
local PlayerJobEntities = {}

local itemOffset = 0
local animationOffset = 0

local SCREEN_WIDTH = 355
local SCREEN_HEIGHT = 735
local ITEM_CARD_HEIGHT = 500
local ANIMATION_SPEED = 8

local COLOR_WARNING_TEXT = Color(200, 200, 200)
local COLOR_BUTTON_NORMAL = Color(60, 60, 65)
local COLOR_BUTTON_HOVER = Color(80, 80, 85)
local COLOR_CLOSE_NORMAL = Color(180, 50, 50)
local COLOR_CLOSE_HOVER = Color(220, 70, 70)
local COLOR_BG = Color(20, 20, 25)
local COLOR_CARD_BG = Color(40, 40, 45, 240)
local COLOR_CARD_BORDER = Color(70, 70, 75)
local COLOR_WHITE = Color(255, 255, 255)
local COLOR_GREEN = Color(120, 255, 120)
local COLOR_RED = Color(255, 120, 120)
local COLOR_GRAY = Color(180, 180, 180)
local COLOR_ORANGE = Color(200, 60, 60)
local backgroundMaterial = Material("vgui/backgroundr.png", "noclamp smooth")

local ghostModel = nil
local ghostOffset = 0
local selectedItem = nil
local ghostItem = nil
local lastGhostUpdate = 0
local ghostPulseTime = 0

local function createFonts()
    surface.CreateFont("Dex_Title", {
        font = "Gilroy-Medium", extended = true,
        size = 24,
        weight = 700,
        antialias = true
    })
    
    surface.CreateFont("Dex_ItemName", {
        font = "Gilroy-Medium", extended = true,
        size = 30,
        weight = 600,
        antialias = true
    })
    
    surface.CreateFont("Dex_Price", {
        font = "Gilroy-Medium", extended = true,
        size = 18,
        weight = 700,
        antialias = true
    })
    
    surface.CreateFont("Dex_Description", {
        font = "Gilroy-Medium", extended = true,
        size = 20,
        weight = 400,
        antialias = true
    })

    surface.CreateFont("Dex_Descriptions", {
        font = "Gilroy-Medium", extended = true,
        size = 22,
        weight = 400,
        antialias = true
    })
    
    surface.CreateFont("Dex_Counter", {
        font = "Gilroy-Medium", extended = true,
        size = 16,
        weight = 500,
        antialias = true
    })
        surface.CreateFont("Dex_WarningTitle", {
        font = "Gilroy-Medium", extended = true,
        size = 28,
        weight = 700,
        antialias = true
    })
    
    surface.CreateFont("Dex_WarningText", {
        font = "Gilroy-Medium", extended = true,
        size = 20,
        weight = 500,
        antialias = true
    })
    
    surface.CreateFont("Dex_CloseButton", {
        font = "Gilroy-Medium", extended = true,
        size = 24,
        weight = 700,
        antialias = true
    })
end

local function drawAutoResizeText(text, font, x, y, color, alignX, alignY, maxWidth, minFont, testOnly)
    if not text or text == "" then return end
    
    minFont = minFont or "DermaDefault"
    testOnly = testOnly or false
    
    local fontSizes = {
        {name = "Dex_Selected_Large", size = 20},
        {name = "Dex_Selected_Medium", size = 18}, 
        {name = "Dex_Selected_Small", size = 16},
        {name = "Dex_Selected_Mini", size = 14}
    }
    
    if font and font:find("^Dex%.P") then
        local base = tonumber(font:match("(%d+)$")) or 24
        fontSizes = {}
        for _, sz in ipairs({32, 28, 24, 22, 20, 18, 16}) do if sz <= base then fontSizes[#fontSizes + 1] = {name = "Dex.P" .. sz, size = sz, ready = true} end end
    end

    for _, fontData in ipairs(fontSizes) do
        if not fontData.ready and not _G["FONT_CREATED_" .. fontData.name] then
            surface.CreateFont(fontData.name, {
                font = "Gilroy-Medium", extended = true,
                size = fontData.size,
                weight = 600,
                antialias = true
            })
            _G["FONT_CREATED_" .. fontData.name] = true
        end
    end
    
    for i, fontData in ipairs(fontSizes) do
        surface.SetFont(fontData.name)
        local textW, textH = surface.GetTextSize(text)
        
        if textW <= maxWidth or i == #fontSizes then
            if not testOnly then
                draw.SimpleText(text, fontData.name, x, y, color, alignX, alignY)
            end
            return textW, textH, fontData.name
        end
    end
end

local function getMaterial(imagePath)
    if not imagePath then return nil end
    
    if materialCache[imagePath] then
        return materialCache[imagePath]
    end
        
    local material = Material(imagePath, "noclamp smooth")
        
    materialCache[imagePath] = material
    return material
end

local function drawItem(x, y, w, h, item, alpha)
    alpha = alpha or 255
    if x + w < 0 or x > SCREEN_WIDTH then return end
    local U = DEX_UI
    local C = U.Col

    local isSel = selectedItem and item and selectedItem.name == item.name
    draw.RoundedBox(18, x, y, w, h, ColorAlpha(C.Card, alpha * 0.96))
    if isSel then
        local glow = math.sin(RealTime() * 3) * 60 + 150
        U.Outline(18, x, y, w, h, ColorAlpha(C.Accent, glow * alpha / 255), 3, true)
    else
        U.Outline(18, x, y, w, h, ColorAlpha(C.Outline2, alpha), 2, true)
    end
    if not item then return end

    local cx = x + w / 2
    -- картинка предмета
    local pY, pH = y + 20, h - 200
    draw.RoundedBox(14, x + 18, pY, w - 36, pH, Color(20, 19, 20, alpha * 0.9))
    if item.image then
        local mat = getMaterial(item.image)
        if mat then
            local sz = math.min(w - 56, pH - 20)
            surface.SetDrawColor(255, 255, 255, alpha)
            surface.SetMaterial(mat)
            surface.DrawTexturedRect(cx - sz / 2, pY + (pH - sz) / 2, sz, sz)
        end
    end

    -- название и цена
    local ny = pY + pH + 34
    local _, _, nf = drawAutoResizeText(item.name or DEX_LANG.Get("unknown"), "Dex.P32", 0, 0, C.White, 1, 1, w - 30, nil, true)
    draw.SimpleText(item.name or DEX_LANG.Get("unknown"), nf or "Dex.P28", cx, ny, ColorAlpha(C.White, alpha), 1, 1)
    local pw = 150
    draw.RoundedBox(12, cx - pw / 2, ny + 30, pw, 40, ColorAlpha(C.Accent, alpha))
    draw.SimpleText(DEX_UI.Money(item.price or 0), "Dex.P24", cx, ny + 50, ColorAlpha(C.White, alpha), 1, 1)

    local tag = isSel and (item.isSWEP and DEX_LANG.Get("selectedweapon") or DEX_LANG.Get("selected")) or nil
    if tag then
        local _, _, tf = drawAutoResizeText(tag, "Dex.P18", 0, 0, C.White, 1, 1, w - 24, nil, true)
        draw.SimpleText(tag, tf or "Dex.P16", cx, y + h - 26, ColorAlpha(C.AccentHi, alpha), 1, 1)
    end
end

local function drawPageIndicators(x, y, w)
    if totalItems <= 1 then return end
    local C = DEX_UI.Col
    local gap, dot, act = 10, 8, 26
    local total = (totalItems - 1) * (dot + gap) + act
    local px = x + w / 2 - total / 2
    for i = 1, totalItems do
        local isA = i == currentItemIndex
        local dw = isA and act or dot
        draw.RoundedBox(4, px, y, dw, dot, isA and C.Accent or C.Dim2)
        px = px + dw + gap
    end
end
function SwipeLeft()
    if currentItemIndex < totalItems then
        currentItemIndex = currentItemIndex + 1
        itemOffset = -150
        surface.PlaySound("ui/buttonrollover.wav")
                
        selectedItem = nil
        if IsValid(ghostModel) then
            ghostModel:Remove()
            ghostModel = nil
            ghostItem = nil
        end
        
        net.Start("Dex_BuySWEP_Clear")
        net.SendToServer()
    end
end

function SwipeRight()
    if currentItemIndex > 1 then
        currentItemIndex = currentItemIndex - 1
        itemOffset = 150
        surface.PlaySound("ui/buttonrollover.wav")
                
        selectedItem = nil
        if IsValid(ghostModel) then
            ghostModel:Remove()
            ghostModel = nil
            ghostItem = nil
        end
        
        net.Start("Dex_BuySWEP_Clear")
        net.SendToServer()
    end
end

local function DrawShadow(x, y, w, h, blur)
    surface.SetDrawColor(0, 0, 0, 100)
    for i = 1, blur do
        surface.DrawOutlinedRect(x - i, y - i, w + i*2, h + i*2)
    end
end

local function DrawBlur(panel, amount)
    surface.SetDrawColor(0, 0, 0, 20)
    surface.DrawRect(0, 0, panel:GetWide(), panel:GetTall())
end

local function DrawBackground(x, y, w, h, alpha)
    surface.SetDrawColor(0, 0, 0, alpha)
    surface.DrawRect(x, y, w, h)
end

local function Scale(value)
    return value * (ScrH() / 1080)
end

function SelectCurrentItem()
    if totalItems > 0 and items[currentItemIndex] then
        surface.PlaySound("ui/buttonclick.wav")
        
        local item = items[currentItemIndex]
        
        selectedItem = table.Copy(item)
        selectedItem.index = currentItemIndex

        net.Start("Dex_SelectedBuyItem")
            net.WriteUInt(currentItemIndex, 8)
        net.SendToServer()

        if item.entidade == "dex_bed" then
            local U, C = DEX_UI, DEX_UI.Col
            local S = U.S
            local warningFrame = vgui.Create("DFrame")
            warningFrame:SetSize(S(520), S(250))
            warningFrame:Center()
            warningFrame:SetTitle("")
            warningFrame:MakePopup()
            warningFrame:ShowCloseButton(false)
            warningFrame:SetDraggable(false)
            warningFrame:SetAlpha(0)
            warningFrame:AlphaTo(255, 0.15)
            warningFrame.Paint = function(self, w, h)
                U.Panel(0, 0, w, h, S(14))
                U.Box(S(4), S(24), S(26), S(4), S(28), C.Accent)
                draw.SimpleText(DEX_LANG.Get("warning_title"), "Dex.B24", S(40), S(40), C.White, 0, 1)
                draw.SimpleText(DEX_LANG.Get("warning_line1"), "Dex.F18", S(24), S(96), C.White, 0, 1)
                draw.SimpleText(DEX_LANG.Get("warning_line2"), "Dex.F16", S(24), S(126), C.Dim, 0, 1)
            end

            local warningCloseButton = vgui.Create("DButton", warningFrame)
            warningCloseButton:SetSize(S(32), S(32))
            warningCloseButton:SetPos(warningFrame:GetWide() - S(48), S(24))
            warningCloseButton:SetText("")
            warningCloseButton.Paint = function(self, w, h)
                U.Box(S(8), 0, 0, w, h, self:IsHovered() and C.Accent or C.Bg2)
                draw.SimpleText("✕", "Dex.F16", w / 2, h / 2, self:IsHovered() and C.White or C.Dim, 1, 1)
            end
            warningCloseButton.DoClick = function()
                warningFrame:Close()
                surface.PlaySound("ui/buttonclickrelease.wav")
            end

            local confirmButton = vgui.Create("DButton", warningFrame)
            confirmButton:SetSize(warningFrame:GetWide() - S(48), S(48))
            confirmButton:SetPos(S(24), warningFrame:GetTall() - S(72))
            confirmButton:SetText("")
            confirmButton.Paint = function(self, w, h)
                self.lh = Lerp(FrameTime() * 10, self.lh or 0, self:IsHovered() and 1 or 0)
                U.Box(S(10), 0, 0, w, h, Color(171 + 30 * self.lh, 43, 42))
                draw.SimpleText(DEX_LANG.Get("understood_button"), "Dex.B18", w / 2, h / 2, C.White, 1, 1)
            end
            confirmButton.DoClick = function()
                warningFrame:Close()
                surface.PlaySound("ui/buttonclickrelease.wav")

                net.Start("Dex_SpawnGhost")
                    net.WriteString(item.model or "")
                    net.WriteInt(item.offset or 0, 8)
                net.SendToServer()
            end        else
            if not item.isSWEP then
                net.Start("Dex_SpawnGhost")
                    net.WriteString(item.model or "")
                    net.WriteInt(item.offset or 0, 8)
                net.SendToServer()
            end
        end
    end
end

net.Receive("Dex_SwipeLeft", function()
    SwipeLeft()
end)

net.Receive("Dex_SwipeRight", function()
    SwipeRight()
end)

net.Receive("Dex_SelectItem", function()
    SelectCurrentItem()
end)

function createScreen()
    if not IsValid(panel) then
        panel = vgui.Create("DFrame")
        panel:SetTitle("")
        panel:SetSize(SCREEN_WIDTH, SCREEN_HEIGHT)
        panel:SetPos(0, 0)
        panel:ShowCloseButton(false)
        panel:SetDraggable(false)
        panel:SetSizable(false)
        panel:SetVisible(false)
        panel:SetMouseInputEnabled(false)

        local swep = LocalPlayer():GetActiveWeapon()
        if IsValid(swep) and swep.ItemsToBuy then
            items = swep.ItemsToBuy
            totalItems = #items
            currentItemIndex = math.max(1, math.min(currentItemIndex, totalItems))
        end

        panel.Paint = function(self, w, h)
            local U, C = DEX_UI, DEX_UI.Col
            draw.RoundedBox(42, 0, 0, w, h, Color(16, 15, 16, 255))
            draw.RoundedBox(42, 4, 4, w - 8, h - 8, Color(24, 22, 23, 255))

            -- шапка
            draw.SimpleText(DEX_LANG.Get("buy_menu_title"), "Dex.P24", w / 2, 44, C.White, 1, 1)
            draw.RoundedBox(2, w / 2 - 26, 62, 52, 3, C.Accent)

            if totalItems == 0 then
                draw.SimpleText(DEX_LANG.Get("no_items"), "Dex.P20", w / 2, h / 2, C.Dim, 1, 1)
                return
            end
            draw.SimpleText(currentItemIndex .. " / " .. totalItems, "Dex.P18", w / 2, 84, C.Dim, 1, 1)

            animationOffset = Lerp(FrameTime() * ANIMATION_SPEED, animationOffset, 0)
            itemOffset = Lerp(FrameTime() * ANIMATION_SPEED, itemOffset, 0)
            local totalOffset = animationOffset + itemOffset

            local cardY, cardMargin = 104, 20
            local cardWidth = w - cardMargin * 2
            local cardHeight = ITEM_CARD_HEIGHT
            local currentX = cardMargin + math.max(-cardWidth / 2, math.min(cardWidth / 2, totalOffset))

            if items[currentItemIndex] then
                drawItem(currentX, cardY, cardWidth, cardHeight, items[currentItemIndex], math.max(200, 255 - math.abs(totalOffset) * 0.5))
            end
            if currentItemIndex > 1 and totalOffset > 20 then
                local prevX = currentX - cardWidth - 10
                if prevX + cardWidth > 0 then drawItem(prevX, cardY, cardWidth, cardHeight, items[currentItemIndex - 1], math.max(0, math.min(150, totalOffset * 2))) end
            end
            if currentItemIndex < totalItems and totalOffset < -20 then
                local nextX = currentX + cardWidth + 10
                if nextX < w then drawItem(nextX, cardY, cardWidth, cardHeight, items[currentItemIndex + 1], math.max(0, math.min(150, -totalOffset * 2))) end
            end

            drawPageIndicators(0, cardY + cardHeight + 18, w)

            -- подсказки управления
            local line1 = DEX_LANG.Get("instructions1")
            local line2 = selectedItem and DEX_LANG.Get("instructions2") or DEX_LANG.Get("instructions3")
            local _, _, f1 = drawAutoResizeText(line1, "Dex.P18", 0, 0, C.Dim, 1, 1, w - 40, nil, true)
            draw.RoundedBox(12, 20, h - 92, w - 40, 64, Color(32, 30, 31, 255))
            draw.SimpleText(line1, f1 or "Dex.P16", w / 2, h - 74, C.Dim, 1, 1)
            draw.SimpleText(line2, f1 or "Dex.P16", w / 2, h - 46, selectedItem and C.AccentHi or C.White, 1, 1)
        end
        createFonts()
    end
end

function destroyScreen()
    if IsValid(panel) then
        panel:Remove()
        panel = nil
    end
    
    if IsValid(ghostModel) then
        ghostModel:Remove()
        ghostModel = nil
        ghostItem = nil
    end
end

hook.Add("PlayerSwitchWeapon", "CleanupScreen", function(ply, oldWep, newWep)
    if ply == LocalPlayer() and IsValid(oldWep) and oldWep:GetClass() == "dex_phone" then
        destroyScreen()
    end
end)

hook.Add("ShutDown", "CleanupScreenOnShutdown", function()
    destroyScreen()
end)

function SWEP:PostDrawViewModel(vm)
    if self.Owner ~= LocalPlayer() then return end

    local ang = vm:GetAngles()
    local realAng = Angle(ang)

    ang:RotateAroundAxis(ang:Right(), 90)
    ang:RotateAroundAxis(ang:Up(), -90)

    local pos = vm:GetPos() +
        realAng:Up() * 3.16 + realAng:Right() * 2.9 + realAng:Forward() * 18.8

    local size = 0.0107

    createScreen()
    panel:SetVisible(true)
    panel:SetPaintedManually(true)
    cam.Start3D2D(pos, ang, size)
        panel:PaintManual()
    cam.End3D2D()
end

net.Receive("Dex_SpawnGhost", function()
    if IsValid(ghostModel) then
        ghostModel:Remove()
    end
    
    local modelPath = net.ReadString()
    ghostOffset = net.ReadInt(8)

    ghostModel = ClientsideModel(modelPath, RENDERGROUP_TRANSLUCENT)
    if IsValid(ghostModel) then
        ghostModel:SetNoDraw(true)
        ghostModel:SetMaterial("models/debug/debugwhite")
        
        if items[currentItemIndex] then
            ghostItem = table.Copy(items[currentItemIndex])
        end
        
        ghostPulseTime = RealTime()
    end
end)

net.Receive("Dex_BuySWEP_ClearGhost", function()
    selectedItem = nil
    if IsValid(ghostModel) then
        ghostModel:Remove()
        ghostModel = nil
        ghostItem = nil
    end
end)

net.Receive("Dex_BuySWEP_Notify", function()
    local notifyType = net.ReadUInt(8)
    DEX_UI.Notify(notifyType, net.ReadString())
end)

hook.Add("PostDrawTranslucentRenderables", "Dex_DrawGhost", function()
    if not IsValid(ghostModel) or not ghostItem then return end
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "dex_phone" then return end

    local tr = ply:GetEyeTrace()
    if not tr.Hit then return end

    local ang = Angle(0, ply:EyeAngles().y + 90, 0)
    local pos = tr.HitPos + ply:EyeAngles():Right() * ghostOffset

    if ghostItem.isSWEP then
        pos = pos + Vector(0, 0, 20)
    end

    ghostModel:SetPos(pos)
    ghostModel:SetAngles(ang)
    
    local pulseAlpha = math.sin((RealTime() - ghostPulseTime) * 2) * 30 + 120
    local pulseScale = math.sin((RealTime() - ghostPulseTime) * 1.5) * 0.05 + 1
    
    local ghostColor = ghostItem.isSWEP and 
        Color(171, 43, 42, pulseAlpha) or
        Color(255, 255, 255, pulseAlpha)
    
    ghostModel:SetRenderMode(RENDERMODE_TRANSCOLOR)
    ghostModel:SetColor(ghostColor)
    
    local matrix = Matrix()
    matrix:Scale(Vector(pulseScale, pulseScale, pulseScale))
    ghostModel:EnableMatrix("RenderMultiply", matrix)
    
    ghostModel:DrawModel()
    
    ghostModel:DisableMatrix("RenderMultiply")
    
    local screenPos = pos:ToScreen()
    if screenPos.visible then
        cam.Start2D()
        local U, C, S = DEX_UI, DEX_UI.Col, DEX_UI.S
        local name = ghostItem.name or DEX_LANG.Get("unknown")
        surface.SetFont("Dex.B18")
        local tw = select(1, surface.GetTextSize(name))
        local w, h = math.max(tw + S(40), S(200)), S(74)
        local x, y = screenPos.x - w / 2, screenPos.y - S(110)
        U.Panel(x, y, w, h, S(10))
        draw.SimpleText(name, "Dex.B18", x + w / 2, y + S(20), C.White, 1, 1)
        draw.SimpleText(U.Money(ghostItem.price or 0), "Dex.F16", x + w / 2, y + S(40), C.AccentHi, 1, 1)
        draw.SimpleText(DEX_LANG.Get("placer_instructions"), "Dex.F14", x + w / 2, y + S(58), C.Dim, 1, 1)
        cam.End2D()
    end
end)
