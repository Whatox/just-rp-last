--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/realistic_cardealer/lua/realistic_cardealer/client/cl_dealer.lua <
    > Callstack: addons/realistic_cardealer/lua/autorun/rcd_loader.lua:60 <
]]

local RNDX = RNDX or include("autorun/client/rndx.lua")

local surface = surface
local draw = draw
local Color = Color
local ScrW = ScrW
local ScrH = ScrH
local vgui = vgui
local math = math
local IsValid = IsValid
local net = net
local file = file
local Material = Material
local string = string
local table = table
local Lerp = Lerp
local drawbox = RNDX.Draw
local drawmaterial = RNDX.DrawMaterial
local drawoutline = RNDX.DrawOutlined
local drawdash = RNDX.DrawDashedOutline

surface.CreateFont("RCD.Title", {font = "Gilroy-Medium", size = 18, weight = 200, antialias = true, extended = true})
surface.CreateFont("RCD.SubTitle", {font = "Gilroy-Medium", size = 16, weight = 300, antialias = true, extended = true})
surface.CreateFont("RCD.CarName", {font = "Gilroy-Medium", size = 48, weight = 500, antialias = true, extended = true})
surface.CreateFont("RCD.Label", {font = "Gilroy-Medium", size = 18, weight = 500, antialias = true, extended = true})
surface.CreateFont("RCD.Value", {font = "Gilroy-Medium", size = 18, weight = 300, antialias = true, extended = true})
surface.CreateFont("RCD.Desc", {font = "Gilroy-Medium", size = 14, weight = 300, antialias = true, extended = true})
surface.CreateFont("RCD.BtnSmall", {font = "Gilroy-Medium", size = 15, weight = 500, antialias = true, extended = true})
surface.CreateFont("RCD.BtnLarge", {font = "Gilroy-Medium", size = 16, weight = 500, antialias = true, extended = true})

local C = {
    White = Color(255, 255, 255),
    Grey = Color(160, 160, 160),
    DarkGrey = Color(40, 40, 40, 150),
    Red = Color(215, 35, 35),
    DarkRed = Color(140, 25, 25),
    BgOverlay = Color(0, 0, 0, 180),
    CardBg = Color(30, 30, 30, 100),
    Outline = Color(255, 255, 255, 20)
}


local M = {
    Arrow = Material("cloud/carlicense/angle.png", "smooth mips"),
    Car = Material("cloud/dealer/car.png", "smooth mips"),
    Shield = Material("cloud/dealer/mor.png", "smooth mips"),
    Engine =  Material("cloud/dealer/engine.png", "smooth mips"),
    Speed =  Material("cloud/dealer/speed.png", "smooth mips"),
    Seat =  Material("cloud/dealer/user.png", "smooth mips"),
    Gradient = Material("gui/gradient_up"),
    ColorWheel = Material("cloud/dealer/color_wheel.png", "smooth mips")
}

local function formatMoney(n)
    local left, num, right = string.match(n, '^([^%d]*%d)(%d*)(.-)$')
    return left .. (num:reverse():gsub('(%d%d%d)', '%1.'):reverse()) .. right .. "Р"
end

RCD.ClientTable = RCD.ClientTable or {}
RCD.ClientTable["vehiclesBought"] = RCD.ClientTable["vehiclesBought"] or {}
RCD.ClientTable["vehicleSpawned"] = RCD.ClientTable["vehicleSpawned"] or {} 

local RCDMainFrame

local function GetVehicleStats(classData)
    if not classData or not classData.KeyValues or not classData.KeyValues.vehiclescript then
        return { speed = 0, hp = 0, mass = 0 }
    end

    local content = file.Read(classData.KeyValues.vehiclescript, "GAME")
    if not content then return { speed = 0, hp = 0, mass = 0 } end

    local kv = util.KeyValuesToTable(content)
    
    local data = kv.vehicle or kv
    
    return {
        speed = math.Round((tonumber(data.engine.maxspeed) or 0) * 1.6),
        hp = tonumber(data.engine.horsepower) or 0,
        mass = tonumber(data.body.massoverride) or 0,
        seatcount = 4
    }
end

local function CButtonPaint(self, w, h, text, icon, isActive)
    if self.disabled then
        local textWidth = select(1, surface.GetTextSize(text))
        local iconSize = 12
        local spacing = 10
        local minPadding = 15
        local totalWidth = iconSize + spacing + textWidth
        local padding = math.max(minPadding, (w - totalWidth) * 0.5)
        local textX = padding + iconSize + spacing
        drawbox(8, 0, 0, w, h, Color(24, 22, 23))
        draw.SimpleText(text, "MKfont.18", textX, h * .5, Color(255, 255, 255, 128), 0, 1)
        return
    end

    self.lerpHover = self.lerpHover or 0
    self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime() * 5 or self.lerpHover - FrameTime() * 5, 0, 1)

    local bgColor, txtColor, iconAlpha
    
    if isActive then
        bgColor = Color(171, 43, 42)
        txtColor = color_white
        iconAlpha = 255
    else
        bgColor = LerpColor(self.lerpHover, Color(24, 22, 23), Color(171, 43, 42))
        txtColor = LerpColor(self.lerpHover, Color(255, 255, 255, 128), color_white)
        iconAlpha = Lerp(self.lerpHover, 128, 255)
    end

    drawbox(8, 0, 0, w, h, bgColor)

    local imageAlpha = Lerp(self.lerpHover, 0, 128)
    if isActive then imageAlpha = 128 end
    drawmaterial(0, 0, 0, w, h, Color(255, 255, 255, imageAlpha), Material("cloud/f4/button.png"))

    surface.SetFont("MKfont.18")
    local textWidth = select(1, surface.GetTextSize(text))
    local iconSize = 12
    local spacing = 10
    local minPadding = 15
    local totalWidth = icon and iconSize + spacing + textWidth or spacing + textWidth
    local padding = math.max(minPadding, (w - totalWidth) * 0.5)

    if icon then
        drawmaterial(0, padding, h * .5 - iconSize * .5, iconSize, iconSize, Color(255, 255, 255, iconAlpha), icon)
    end

    local textX = icon and padding + iconSize + spacing or padding + spacing
    draw.SimpleText(text, "MKfont.18", textX, h * .5, txtColor, 0, 1)

    local outlineAlpha = Lerp(self.lerpHover, 0, 50)
    if isActive then outlineAlpha = 50 end
    drawoutline(8, 0, 0, w, h, Color(255, 255, 255, outlineAlpha), 1)
end


local function DrawStatLine(x, y, w, icon, label, value)
    surface.SetDrawColor(C.White)
    surface.SetMaterial(icon)
    surface.DrawTexturedRect(x, y-2, 20, 20)

    draw.SimpleText(label, "RCD.Label", x + 30, y, C.White, TEXT_ALIGN_LEFT)
    draw.SimpleText(value, "RCD.Value", x + w, y, C.Grey, TEXT_ALIGN_RIGHT)
end

local function DrawProgressBar(x, y, w, fraction)
    RNDX().Rect(x, y, w, 2):Color(C.Line):Draw()
    RNDX().Rect(x, y - 1, w * math.Clamp(fraction, 0, 1), 4):Color(C.White):Draw()
end

local function GetVehicleData(class)
    if not RCD.VehiclesList then RCD.VehiclesList = RCD.GetAllVehicles() or {} end
    return RCD.VehiclesList[class]
end

local function IsVehicleSpawned(id)
    return RCD.ClientTable["vehicleSpawned"] and RCD.ClientTable["vehicleSpawned"][id]
end

local function SetVehicleSelected(id)
    if not RCD.ClientTable["vehiclesTable"] then return end
    local vehData = nil

    for k, v in pairs(RCD.ClientTable["vehiclesTable"]) do
         if v.id == id then vehData = v break end
    end

    if not vehData then return end

    RCD.ClientTable["vehicleId"] = vehData.id
    RCD.ClientTable["vehicleSelected"] = vehData

    if IsValid(RCDMainFrame) then
        RCDMainFrame:UpdateData(vehData)
    end
end

local ModelLoadQueue = {}
local function RequestModelLoad(panel)
    if not panel.QueuedForLoad then
        table.insert(ModelLoadQueue, panel)
        panel.QueuedForLoad = true
    end
end

local function ProcessModelQueue()
    if #ModelLoadQueue == 0 then return end
    
    local panel = ModelLoadQueue[1]
    
    if IsValid(panel) and panel.LoadModelFunc then
        panel:LoadModelFunc()
    end
    
    table.remove(ModelLoadQueue, 1)
end

function RCD.MainMenu(customize, noAnim)
    if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
    RCD.ClientTable["customize"] = customize

    local activeTab = 1

    ModelLoadQueue = {}

    if not RCD.VehiclesList then
        RCD.VehiclesList = RCD.GetAllVehicles() or {}
    end

    local scrW, scrH = ScrW(), ScrH()

    RCDMainFrame = vgui.Create("DFrame")
    RCDMainFrame:SetSize(scrW, scrH)
    RCDMainFrame:MakePopup()
    RCDMainFrame:SetTitle("")
    RCDMainFrame:ShowCloseButton(false)
    RCDMainFrame:SetDraggable(false)
    RCDMainFrame:DockPadding(0, 0, 0, 0) 
    RCDMainFrame.StartTime = SysTime()
    --local selectedColor = Color(255, 255, 255)

    RCDMainFrame.NextLoad = 0
    function RCDMainFrame:Think()
        if SysTime() > self.NextLoad then
            ProcessModelQueue()
            self.NextLoad = SysTime() + 0.05 
        end
    end

    function RCDMainFrame:Paint(w, h)
        drawbox(0,0,0,w,h,Color(16,16,16))
        drawmaterial(0,0,0,w,h,Color(255,255,255,120), Material("cloud/dealer/bg.png"))

        drawbox(6,enc.w(35),enc.h(50),enc.w(47),enc.h(47), Color(20,20,20,153))
        drawoutline(6,enc.w(35),enc.h(50),enc.w(47),enc.h(47), Color(255,255,255,26), 1)
        drawmaterial(0,enc.w(48),enc.h(62),enc.w(22),enc.h(22),Color(255,255,255), Material("cloud/dealer/car.png", "smooth mips"))

        draw.SimpleText('Автосалон "JUSTCARS"', "RCD.Title", enc.w(92), enc.h(65), C.White,TEXT_ALIGN_LEFT,TEXT_ALIGN_CENTER)
        draw.SimpleText("Эконом класс", "RCD.SubTitle", enc.w(92), enc.h(76), C.Grey)
    end

    local allVehicles = {}
    for k, v in pairs(RCD.ClientTable["vehiclesTable"] or {}) do
        table.insert(allVehicles, v)
    end
    table.SortByMember(allVehicles, "price", true)

    local topPanel = vgui.Create("Panel", RCDMainFrame)
    topPanel:Dock(TOP)
    topPanel:SetTall(enc.h(104))
    
    local RebuildCards = nil 

    local tabsContainer = vgui.Create("Panel", topPanel)
    tabsContainer:SetSize(enc.w(551), enc.h(71))
    tabsContainer:SetPos(scrW/2 - enc.w(276), enc.h(33))
    tabsContainer.Paint = function(s,w,h)
        drawbox(6,0,0,w,h, nil, RNDX.BLUR)  
        drawbox(6,0,0,w,h,Color(20,20,20,153))  
        drawoutline(6,0,0,w,h,Color(255,255,255,12.75),1)
    end
    
    local tabs = {
        { id = 1, name = "Все" },
        { id = 2, name = "Купленные" },
        { id = 3, name = "Доступные" }
    }
    local paddingSide = 13
    local spacingBtn = 15 
    local totalPadding = (paddingSide * 2) + (spacingBtn * (#tabs - 1))
    local tabW = (tabsContainer:GetWide() - totalPadding) / #tabs

    for i, tab in ipairs(tabs) do
        local tBtn = vgui.Create("DButton", tabsContainer)
        tBtn:SetSize(tabW, enc.h(38))
        local xPos = paddingSide + (i - 1) * (tabW + spacingBtn)
        tBtn:SetPos(xPos, (tabsContainer:GetTall() - tBtn:GetTall()) / 2)
        tBtn:SetText("")
        
        tBtn.LerpAlpha = 0

        function tBtn:Paint(w, h)
            local isActive = (activeTab == tab.id)
            CButtonPaint(self, w, h, tab.name, nil, isActive) 
        end

        function tBtn:DoClick()
            if activeTab != tab.id then
                activeTab = tab.id
                if RebuildCards then RebuildCards() end 
            end
        end
    end

    local closeBtn = topPanel:Add("DButton")
    closeBtn:SetSize(enc.w(126), enc.h(54))
    closeBtn:SetPos(scrW - enc.w(208), enc.h(46))
    closeBtn:SetText("")
    function closeBtn:Paint(w, h)
        RNDX().Rect(0, 0, w, h):Color(Color(217, 217, 217, 15.3)):Rad(8):Draw()
        drawmaterial(0,enc.w(30),h/2 - 5.5,11,11,C.Grey,Material("cloud/f4/close.png", "smooth mips"))
        draw.SimpleText("Выйти", "RCD.BtnSmall", enc.w(54), h/2, C.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    function closeBtn:DoClick()
        if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
    end

    local modelPanel = vgui.Create("DModelPanel", RCDMainFrame)
    modelPanel:SetFOV(45)
    modelPanel.TargetAngle = 45
    modelPanel.CurrentAngle = 45
    modelPanel.IsDragging = false
    modelPanel.LastMouseX = 0

    function modelPanel:LayoutEntity(ent)
        self.CurrentAngle = Lerp(FrameTime() * 10, self.CurrentAngle, self.TargetAngle)
        ent:SetAngles(Angle(0, self.CurrentAngle, 0))
    end

    function modelPanel:OnMousePressed(code)
        if code == MOUSE_LEFT then
            self.IsDragging = true
            self.LastMouseX = gui.MouseX()
            self:SetCursor("sizewe")
        end
    end

    function modelPanel:OnMouseReleased()
        self.IsDragging = false
        self:SetCursor("arrow")
    end

    function modelPanel:OnCursorMoved(x, y)
        if self.IsDragging then
            local mx = gui.MouseX()
            local diff = mx - self.LastMouseX
            self.TargetAngle = self.TargetAngle + diff * 0.5
            self.LastMouseX = mx
        end
    end
    
    /*modelPanel.PreDrawModel = function(self, ent)
        if selectedColor then
            render.SetColorModulation(
                selectedColor.r / 255,
                selectedColor.g / 255,
                selectedColor.b / 255
            )
        end
    end*/

    modelPanel.PostDrawModel = function(self, ent)
        render.SetColorModulation(1, 1, 1)
    end

    local leftPanel = vgui.Create("Panel", RCDMainFrame)
    leftPanel:SetSize(enc.w(800), enc.h(560)) -- блок поднят: не перекрывает поиск и сортировку
    leftPanel:SetPos(enc.w(40), enc.h(150))

    function leftPanel:Paint(w, h)
        local veh = RCD.ClientTable["vehicleSelected"]
        if not veh then return end

        draw.SimpleText(veh.name or "2015 Ford F-150", "RCD.CarName", enc.w(6), enc.h(350), C.White)
        
      --  local desc = "Вы можете подобрать свой желаемый цвет для этой\nмашины"
      --  draw.DrawText(desc, "RCD.Desc", 0, enc.h(65), C.Grey, TEXT_ALIGN_LEFT)

       -- draw.SimpleText("Цвет:", "RCD.Desc", 0, enc.h(140), C.White)

       -- drawbox(6, 0, enc.h(165), enc.w(207), enc.h(138), Color(20, 20, 20, 200))
       -- drawoutline(6, 0, enc.h(165), enc.w(207), enc.h(138), C.Outline, 1)

      --  draw.SimpleText("Тюнинг:", "RCD.Desc", 0, enc.h(290), C.White)
    end

    /*local colorPicker = vgui.Create("DColorMixer", leftPanel)
    colorPicker:SetPos(enc.w(14), enc.h(178))
    colorPicker:SetSize(enc.w(178), enc.h(112))
    colorPicker:SetPalette(false)
    colorPicker:SetAlphaBar(false)
    colorPicker:SetWangs(false)
    colorPicker:SetColor(selectedColor)

    function colorPicker:ValueChanged(col)
        selectedColor = col
    end*/


   /*
    local tuningDrop = vgui.Create("DComboBox", leftPanel)
    tuningDrop:SetSize(enc.w(280), enc.h(45))
    tuningDrop:SetPos(0, enc.h(315))
    tuningDrop:SetValue("Эм пакет бмв")
    tuningDrop:SetFont("RCD.BtnSmall")
    tuningDrop:SetTextColor(C.White)
    tuningDrop:AddChoice("Стандартный")
    tuningDrop:AddChoice("Спортивный пакет")
    tuningDrop:AddChoice("Эм пакет бмв")
    local skins = tuningDrop:GetSkin()
    function skins:PaintComboDownArrow() end
    function tuningDrop:Paint(w, h)
        drawbox(6, 0, 0, w, h, Color(20, 20, 20, 150))
        drawoutline(6, 0, 0, w, h, C.Outline, 1)
        drawmaterial(0, w - 25, h / 2 - 6, 12, 12, C.Grey, M.Arrow)
    end

    function tuningDrop:OnSelect(index, value, data)
        local veh = RCD.ClientTable["vehicleSelected"]
        if not veh then return end
        print("Selected tuning: " .. value)
    end*/

    local buyBtn = vgui.Create("DButton", leftPanel)
    buyBtn:SetSize(enc.w(280), enc.h(55))
    buyBtn:SetPos(0, enc.h(480))
    buyBtn:SetText("")

    function buyBtn:Paint(w, h)
        local veh = RCD.ClientTable["vehicleSelected"]
        if not veh then return end
        
        local id = veh.id
        local bought = RCD.ClientTable["vehiclesBought"] and RCD.ClientTable["vehiclesBought"][id]
        local spawned = RCD.ClientTable["vehicleSpawned"] and RCD.ClientTable["vehicleSpawned"][id]
        local text = "Купить за " .. formatMoney(veh.price)

        if spawned then
            text = "Вернуть"
        elseif bought then
            text = "Заспавнить"
        end

        CButtonPaint(self, w, h, text)
    end

    function buyBtn:DoClick()
        local veh = RCD.ClientTable["vehicleSelected"]
        if not veh then return end

        local id = veh.id
        local bought = RCD.ClientTable["vehiclesBought"] and RCD.ClientTable["vehiclesBought"][id]
        local spawned = RCD.ClientTable["vehicleSpawned"] and RCD.ClientTable["vehicleSpawned"][id]

        if spawned then
            net.Start("RCD:Main:Client")
                net.WriteUInt(4, 4)
                net.WriteUInt(id, 32)
            net.SendToServer()
        elseif bought then
            net.Start("RCD:Main:Client")
                net.WriteUInt(2, 4)
                net.WriteUInt(id, 32)
               -- net.WriteColor(selectedColor)
            net.SendToServer()
            if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
        else
            net.Start("RCD:Main:Client")
                net.WriteUInt(1, 4)
                net.WriteBool(false)
                net.WriteUInt(id, 32)
               -- net.WriteBool(hasColor)
               -- net.WriteColor(vehicleColor)
            net.SendToServer()
        end
    end

    local testBtn = vgui.Create("DButton", leftPanel)
    testBtn:SetSize(enc.w(280), enc.h(50))
    testBtn:SetPos(0, enc.h(420))
    testBtn:SetText("")

    function testBtn:Paint(w, h)
        local veh = RCD.ClientTable["vehicleSelected"]
        if not veh then return end

        local bought = RCD.ClientTable["vehiclesBought"] and RCD.ClientTable["vehiclesBought"][veh.id]

        if bought then
            CButtonPaint(self, w, h, "Продать за " .. formatMoney(veh.price/2))
        else
            CButtonPaint(self, w, h, "Тест-Драйв")
        end
    end

    function testBtn:DoClick()
        local veh = RCD.ClientTable["vehicleSelected"]
        if not veh then return end

        local bought = RCD.ClientTable["vehiclesBought"] and RCD.ClientTable["vehiclesBought"][veh.id]

        if bought then
            net.Start("RCD:Main:Client")
                net.WriteUInt(1, 4)
                net.WriteBool(true)
                net.WriteUInt(veh.id, 32)
            net.SendToServer()
        else
            net.Start("RCD:Main:Client")
                net.WriteUInt(3, 4)
                net.WriteUInt(veh.id, 32)
            net.SendToServer()
            if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end
        end
    end

    function RCDMainFrame:UpdateData(veh)
        local classData = GetVehicleData(veh.class)
        local stats = GetVehicleStats(classData)
        local mdl = classData and classData.Model or "models/error.mdl"

        if modelPanel:GetModel() ~= mdl then
            modelPanel:SetModel(mdl)
            local mn, mx = modelPanel.Entity:GetRenderBounds()
            local size = math.max(math.abs(mn.x) + math.abs(mx.x), math.abs(mn.y) + math.abs(mx.y), math.abs(mn.z) + math.abs(mx.z))
            modelPanel:SetCamPos(Vector(size, size, size * 0.5))
            modelPanel:SetLookAt((mn + mx) * 0.5 - Vector(0, 0, 0))
        end
        --rightPanel.VehicleName = veh.name
       -- rightPanel.VehicleClass = (classData and classData.Category) or "Unknown"
        --rightPanel.VehicleSpeed = stats.speed
       -- rightPanel.VehicleSeats = stats.seatcount
        --rightPanel.VehicleEngine = "Benzin"

        surface.SetFont("RCD.CarName")
        local nameW, nameH = surface.GetTextSize(veh.name)
        
        local minWidth = 400 
        local padding = 40
        local rightMargin = 50
        local newWidth = math.max(minWidth, nameW + padding)

        --rightPanel:SetWide(newWidth)
       -- rightPanel:SetPos(ScrW() - newWidth - rightMargin, 150)

        local availableWidth = ScrW() - newWidth - (rightMargin * 2)
        
        modelPanel:SetWide(availableWidth)
        modelPanel:SetTall(ScrH() * 0.7)
        modelPanel:SetPos(scrW - availableWidth - enc.w(120), enc.h(105)) 

       -- rightPanel:InvalidateLayout()
    end

    local scrollMask = vgui.Create("DPanel", RCDMainFrame)
    scrollMask:SetSize(scrW, enc.h(188))
    scrollMask:SetPos(0, scrH - enc.h(250))
    scrollMask.Paint = function() end

    local scrollCanvas = vgui.Create("DPanel", scrollMask)
    scrollCanvas:SetPos(0, 0)
    scrollCanvas.Paint = function() end

    -- ===== поиск и сортировка над карточками =====
    local searchText = ""
    local sortModes = {
        { name = "Цена: сначала дешёвые", fn = function(a, b) return (a.price or 0) < (b.price or 0) end },
        { name = "Цена: сначала дорогие", fn = function(a, b) return (a.price or 0) > (b.price or 0) end },
        { name = "По названию",           fn = function(a, b) return string.lower(a.name or "") < string.lower(b.name or "") end },
    }
    local sortMode = 1

    local toolBar = vgui.Create("Panel", RCDMainFrame)
    toolBar:SetSize(enc.w(700), enc.h(44))
    toolBar:SetPos(enc.w(35), scrH - enc.h(250) - enc.h(56))

    local search = vgui.Create("DTextEntry", toolBar)
    search:SetPos(0, 0)
    search:SetSize(enc.w(380), enc.h(44))
    search:SetFont("RCD.Desc")
    search:SetPlaceholderText("Поиск машины по названию...")
    search:SetUpdateOnType(true)
    search:SetDrawLanguageID(false)
    search.Paint = function(s, w, h)
        drawbox(6, 0, 0, w, h, Color(20, 20, 20, 200))
        drawoutline(6, 0, 0, w, h, s:HasFocus() and Color(131, 255, 101, 120) or Color(255, 255, 255, 26), 1)
        if s:GetText() == "" and not s:HasFocus() then
            draw.SimpleText("Поиск машины по названию...", "RCD.Desc", enc.w(14), h / 2, C.Grey, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
        s:DrawTextEntryText(C.White, Color(131, 255, 101, 120), C.White)
    end
    search:SetTextInset(enc.w(14), 0)
    search.OnValueChange = function(s, val)
        searchText = string.lower(string.Trim(val or ""))
        if RebuildCards then RebuildCards() end
    end

    local sortBtn = vgui.Create("DButton", toolBar)
    sortBtn:SetPos(enc.w(395), 0)
    sortBtn:SetSize(enc.w(300), enc.h(44))
    sortBtn:SetText("")
    sortBtn.Paint = function(s, w, h)
        CButtonPaint(s, w, h, "Сортировка: " .. sortModes[sortMode].name, nil, false)
    end
    sortBtn.DoClick = function()
        sortMode = sortMode % #sortModes + 1
        if RebuildCards then RebuildCards() end
    end

    RebuildCards = function()
    scrollCanvas:Clear()

    local filteredVehicles = {}

    for k, v in ipairs(allVehicles) do
        local isOwned = RCD.ClientTable["vehiclesBought"] and RCD.ClientTable["vehiclesBought"][v.id]

        if searchText ~= "" and not string.find(string.lower(v.name or ""), searchText, 1, true) then
            -- не подходит под поиск
        elseif activeTab == 1 then
            table.insert(filteredVehicles, v)
        elseif activeTab == 2 then 
            if isOwned then
                table.insert(filteredVehicles, v)
            end
        elseif activeTab == 3 then
            if not isOwned then
                table.insert(filteredVehicles, v)
            end
        end
    end
    table.sort(filteredVehicles, sortModes[sortMode].fn)

        
    local cardW, cardH = enc.w(317), enc.h(188)
    local spacing = enc.w(20)
    local totalWidth = #filteredVehicles * (cardW + spacing) + enc.h(150)
    scrollCanvas:SetSize(totalWidth, enc.h(221))

    scrollMask.ScrollTarget = 0
    scrollMask.CurrentScroll = 0

    function scrollMask:OnMouseWheeled(dlta)
        local maxScroll = -(totalWidth - self:GetWide())
        if maxScroll > 0 then maxScroll = 0 end

        self.ScrollTarget = math.Clamp(self.ScrollTarget + dlta * 120, maxScroll, 0)
    end

    function scrollCanvas:Think()
        local parent = self:GetParent()
        parent.CurrentScroll = Lerp(FrameTime() * 8, parent.CurrentScroll, parent.ScrollTarget)
        self:SetPos(parent.CurrentScroll, 0)
    end

        for i, v in ipairs(filteredVehicles) do
            local card = vgui.Create("DPanel", scrollCanvas)
            card:SetSize(cardW, cardH)
            card:SetPos(enc.w(35) + (i-1) * (cardW + spacing), 0)
            card.ID = v.id
            card.QueuedForLoad = false

            local classInfo = GetVehicleData(v.class)
            local modelPath = classInfo and classInfo.Model or "models/error.mdl"

            card.ModelPanel = nil
            card.ModelPath = modelPath
            card.IsLoaded = false

            card.LoadModelFunc = function(self)
                if not IsValid(self) or self.IsLoaded then return end

                local cardMdl = vgui.Create("DModelPanel", self)
                cardMdl:SetSize(cardW, cardH)
                cardMdl:SetPos(0, 0)
                cardMdl:SetModel(self.ModelPath)
                cardMdl:SetFOV(45)
                cardMdl:SetMouseInputEnabled(false)
                cardMdl:MoveToBack() 

                local ent = cardMdl.Entity
                if IsValid(ent) then
                    local mn, mx = ent:GetRenderBounds()
                    local size = math.max(math.abs(mn.x) + math.abs(mx.x), math.abs(mn.y) + math.abs(mx.y), math.abs(mn.z) + math.abs(mx.z))
                    cardMdl:SetCamPos(Vector(size*0.8, size*1.2, size*0.4))
                    local center = (mn + mx) * 0.5
                    cardMdl:SetLookAt(center + Vector(0, 0, 10))
                end

                function cardMdl:LayoutEntity(ent)
                    ent:SetAngles(Angle(0, 25, 0)) 
                end

                self.ModelPanel = cardMdl
                self.IsLoaded = true
                self.QueuedForLoad = false 
            end

            function card:Paint(w, h)
                local isSelected = RCD.ClientTable["vehicleId"] == v.id
                drawbox(12,0,0,w,h,C.CardBg)
                if isSelected then
                    drawmaterial(6,0,0,w,h,Color(78,109,39), Material("cloud/dealer/fade.png"))
                    drawmaterial(6,cardW - enc.w(35),enc.h(15),enc.w(20),enc.h(20),Color(131,255,101), Material("cloud/dealer/check.png", "mips smooth"))
                end
                draw.SimpleText(v.name, "RCD.Label", enc.w(16), enc.h(21), C.White)
                draw.SimpleText(formatMoney(v.price or 0), "RCD.Desc", enc.w(16), enc.h(42), C.Grey) -- цена своей карточки, а не выбранной машины

                local curScrW = ScrW()
                local myX, myY = self:LocalToScreen(0, 0)
                local buffer = 300 
                
                local isVisible = (myX + w > -buffer) and (myX < curScrW + buffer)

                if isVisible then
                    if not self.IsLoaded then
                        RequestModelLoad(self)
                    end
                else
                    if self.IsLoaded then
                        if IsValid(self.ModelPanel) then 
                            self.ModelPanel:Remove() 
                        end
                        self.ModelPanel = nil
                        self.IsLoaded = false
                        self.QueuedForLoad = false
                    end
                end
            end
            function card:OnMousePressed(mouseCode)
                if mouseCode == MOUSE_LEFT then
                    SetVehicleSelected(self.ID)
                end
            end
            function card:PaintOver(w,h)
                drawoutline(12,0,0,w,h,Color(255,255,255,25,5),1)
            end
        end
    end

    RebuildCards()

    if allVehicles[1] then
        SetVehicleSelected(allVehicles[1].id)
    end
end

net.Receive("RCD:Main:Client", function()
    local type = net.ReadUInt(4)

    if type == 2 then

        local count = net.ReadUInt(12)
        local allowed = {}
        for i=1, count do allowed[net.ReadUInt(32)] = true end

        -- эти машины продаются только в донате: в салоне видны лишь тем, у кого уже есть
        local donateOnly = {[269] = true, [278] = true, [280] = true, [281] = true, [282] = true,
            -- убраны из салона: Ford Focus SVT/RS/RS'16, F100, Transit, Mustang GT/GT'18/RTR'18, Deluxe Coupe
            [196] = true, [207] = true, [218] = true, [224] = true, [225] = true, [227] = true, [228] = true, [234] = true, [238] = true}
        local bought = RCD.ClientTable["vehiclesBought"] or {}
        RCD.ClientTable["vehiclesTable"] = {}
        if RCD.AdvancedConfiguration and RCD.AdvancedConfiguration["vehiclesList"] then
            for k,v in pairs(RCD.AdvancedConfiguration["vehiclesList"]) do
                if allowed[v.groupId] and (not donateOnly[k] or bought[k]) then
                    v.id = k
                    RCD.ClientTable["vehiclesTable"][k] = v
                end
            end
        end
        RCD.MainMenu(false)

    elseif type == 3 then

        local vehicleId = net.ReadUInt(32)
        local groupId = net.ReadUInt(32)
        local discount = net.ReadUInt(32)
        local playerId = net.ReadString()

        local vehicleSkin = net.ReadUInt(8)
        local vehicleNitro = net.ReadUInt(2)
        local hasColor = net.ReadBool()
        local vehicleColor = net.ReadColor()
        local hasUnderglow = net.ReadBool()
        local vehicleUnderglow = net.ReadColor()
        local bodygroupCount = net.ReadUInt(8)

        local vehicleBodygroups = {}
        for i=1, bodygroupCount do
            local k = net.ReadUInt(8)
            local v = net.ReadUInt(8)
            vehicleBodygroups[k] = v
        end

        local customization = {
            ["vehicleSkin"] = vehicleSkin,
            ["vehicleNitro"] = vehicleNitro,
            ["vehicleColor"] = (hasColor and vehicleColor or nil),
            ["vehicleUnderglow"] = (hasUnderglow and vehicleUnderglow or nil),
            ["vehicleBodygroups"] = vehicleBodygroups,
        }

        local tableToAdd = {
            ["customization"] = customization,
            ["groupId"] = groupId,
            ["discount"] = discount,
            ["vehicleId"] = vehicleId,
            ["playerId"] = playerId,
        }

        RCD.ClientTable["vehiclesBought"][vehicleId] = tableToAdd

        if IsValid(RCDMainFrame) and RCD.ClientTable["vehicleId"] == vehicleId then

        end

    elseif type == 4 then

        local vehicleId = net.ReadUInt(32)
        if vehicleId then
            RCD.ClientTable["vehiclesBought"][vehicleId] = nil
        end

    elseif type == 5 then

        if IsValid(RCDMainFrame) then RCDMainFrame:Remove() end

    elseif type == 8 then

        local vehicleSpawned = {}
        local vehicleSpawnedCount = net.ReadUInt(8)
        for i=1, vehicleSpawnedCount do
            local vehicleId = net.ReadUInt(32)
            if not isnumber(vehicleId) then continue end
            vehicleSpawned[vehicleId] = true
        end
        RCD.ClientTable["vehicleSpawned"] = vehicleSpawned

    elseif type == 10 then

        local bytesAmount = net.ReadUInt(32)
        local unCompressTable = util.Decompress(net.ReadData(bytesAmount)) or ""
        local vehiclesTable = util.JSONToTable(unCompressTable)

        RCD.ClientTable["vehiclesBought"] = vehiclesTable
    end
end)

