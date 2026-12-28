--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_licenses/lua/licenses/client/cl_init.lua <
    > Callstack: addons/system_licenses/lua/autorun/licenses.lua:70
addons/system_licenses/lua/autorun/licenses.lua:83
addons/system_licenses/lua/autorun/licenses.lua:88
addons/lib_plibv2/lua/plib/libraries/hook.lua:42 <
]]

local RNDX = RNDX or include("autorun/client/rndx.lua")
local drawbox = RNDX.Draw
local drawmaterial = RNDX.DrawMaterial
local drawoutline = RNDX.DrawOutlined
local scrW = ScrW()
local scrH = ScrH()

surface.CreateFont("RFont_48", {font = "Gilroy-Medium", size = 48, weight = 500, extended = true})
surface.CreateFont("RFont_30", {font = "Gilroy-Medium", size = 30, weight = 500, extended = true})
surface.CreateFont("RFont_24", {font = "Gilroy-Medium", size = 24, weight = 500, extended = true})
surface.CreateFont("RFont_18", {font = "Gilroy-Medium", size = 18, weight = 500, extended = true})
surface.CreateFont("RFont_16", {font = "Gilroy-Medium", size = 16, weight = 500, extended = true})
surface.CreateFont("RFont_22", {font = "Gilroy-Medium", size = 22, weight = 500, extended = true})
surface.CreateFont("RFont_22", {font = "Gilroy-Medium", size = 22, weight = 500, extended = true})
surface.CreateFont("RFont_180", {font = "Gilroy-Medium", size = 180, weight = 500, extended = true})
surface.CreateFont("RFont_200", {font = "Gilroy-Medium", size = 200, weight = 600, extended = true})
surface.CreateFont("Plate_Font_Large", {font = "Gilroy-Medium", size = 240, weight = 800, extended = true})
surface.CreateFont("Plate_Font_Medium", {font = "Gilroy-Medium", size = 200, weight = 800, extended = true})
surface.CreateFont("Plate_Font_Region", {font = "Gilroy-Medium", size = 150, weight = 800, extended = true})
surface.CreateFont("RFont_50", {font = "Gilroy-Medium", size = 50, weight = 800, extended = true})
surface.CreateFont("RFont_80", {font = "Gilroy-Medium", size = 80, weight = 800, extended = true})

local function utf8sub(str, start, _end)
    _end = _end or -1

    if utf8 and utf8.offset then
        local start_byte = utf8.offset(str, start)
        if not start_byte then return "" end
        
        if _end == -1 then
            return string.sub(str, start_byte)
        else
            local end_byte = utf8.offset(str, _end + 1)
            if end_byte then
                return string.sub(str, start_byte, end_byte - 1)
            else
                return string.sub(str, start_byte)
            end
        end
    end

    local pos = 1
    local len = string.len(str)
    local result = {}
    local current_char = 1

    local chars = {}
    local i = 1
    while i <= len do
        local c = string.byte(str, i)
        local char_len = 1
        if c >= 192 and c <= 223 then char_len = 2
        elseif c >= 224 and c <= 239 then char_len = 3
        elseif c >= 240 and c <= 244 then char_len = 4 end
        
        table.insert(chars, string.sub(str, i, i + char_len - 1))
        i = i + char_len
    end

    if _end < 0 then
        _end = #chars + _end + 1
    end

    for j = start, _end do
        if chars[j] then
            table.insert(result, chars[j])
        end
    end
    
    return table.concat(result)
end

utf8 = utf8 or {}
utf8.sub = utf8.sub or utf8sub

local function s(val)
    local baseHeight = 1080
    local scale = ScrH() / baseHeight
    
    scale = math.Clamp(scale, 0.75, 2.0) 
    
    return math.Round(val * scale)
end

local enc = {
    w = function(x) return s(x) end,
    h = function(y) return s(y) end
}

local addl, marginBoth = s(5), s(37)
local mat_bg = Material("cloud/carlicense/bg.png") 
local grad_r = Material("vgui/gradient-r")
local flags = {
    rus = Material("cloud/carlicense/ru.png", "mips smooth"),
    kz = Material("cloud/carlicense/kz.png", "mips smooth"),
    by = Material("cloud/carlicense/by.png", "mips smooth")
}

local matArrow = Material("cloud/carlicense/angle.png")

local col = {
    white = Color(255, 255, 255);
    vozlenika = Color(18,18,18);
    rose = Color(128,41,41);
    gray = Color(167,49,49);
    col_txt = Color(255, 255, 255);
}

local function CButtonPaint(self, w, h, text, icon, fontscale)
    text = text or ""
    local fNum = tonumber(fontscale) or 18
    if fNum < 1 then fNum = 18 end
    local fontName = "MKfont.18"
    
    surface.SetFont(fontName)
    local textWidth, textHeight = surface.GetTextSize(text)
    textWidth = textWidth or 0
    local iconSize = 12
    local spacing = 10
    local minPadding = 15
    local rounding = self.rounding or 8
    local baseColor = self.clr or Color(24, 22, 23)
    
    local isValidIcon = false
    if icon and (isstring(icon) or type(icon) == "IMaterial") then
        isValidIcon = true
    end

    if self.disabled then
        local totalWidth = isValidIcon and (iconSize + spacing + textWidth) or (spacing + textWidth)
        local padding = math.max(minPadding, (w - totalWidth) * 0.5)
        local textX = isValidIcon and (padding + iconSize + spacing) or (padding + spacing)
        
        drawbox(rounding, 0, 0, w, h, baseColor)
        draw.SimpleText(text, fontName, textX, h * .5, Color(255, 255, 255, 128), 0, 1)
        return
    end
    self.lerpHover = self.lerpHover or 0
    self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime() * 3 or self.lerpHover - FrameTime() * 3, 0, 1)

    drawbox(rounding, 0, 0, w, h, baseColor)
    if self.lerpHover > 0 then
        local hoverLayerColor = Color(171, 43, 42, 255 * self.lerpHover)
        drawbox(rounding, 0, 0, w, h, hoverLayerColor)
    end

    local imageAlpha = Lerp(self.lerpHover, 0, 128)
    drawmaterial(0, 0, 0, w, h, Color(255, 255, 255, imageAlpha), Material("cloud/f4/button.png"))
    local totalWidth = isValidIcon and (iconSize + spacing + textWidth) or (spacing + textWidth)
    local padding = math.max(minPadding, (w - totalWidth) * 0.5)
    
    if isValidIcon then
        drawmaterial(0, padding, h * .5 - iconSize * .5, iconSize, iconSize, Color(255, 255, 255, Lerp(self.lerpHover, 128, 255)), icon)
    end

    local textX = isValidIcon and (padding + iconSize + spacing) or (padding + spacing)
    draw.SimpleText(text, fontName, textX, h * .5, LerpColor(self.lerpHover, Color(255, 255, 255, 128), Color(255, 255, 255)), 0, 1)

    local outlineAlpha = Lerp(self.lerpHover, 0, 50)
    if outlineAlpha > 0 then
        drawoutline(rounding, 0, 0, w, h, Color(255, 255, 255, outlineAlpha), 1)
    end
end

local function GetVehicleData(class)
    if not RCD.VehiclesList then RCD.VehiclesList = RCD.GetAllVehicles() or {} end
    return RCD.VehiclesList[class]
end

local function GetVehicleInfo(vehicleId)
    if not RCD.AdvancedConfiguration["vehiclesList"] then return nil end
    return RCD.AdvancedConfiguration["vehiclesList"][vehicleId]
end

local function GetPurchasedVehicles()
    local vehicles = {}
    local boughtVehicles = RCD.ClientTable["vehiclesBought"] or {}
    for vehicleId, data in pairs(boughtVehicles) do
        local vehicleInfo = GetVehicleInfo(vehicleId)
        if vehicleInfo then
            local classData = GetVehicleData(vehicleInfo.class)
            local modelPath = (classData and classData.Model) or "models/error.mdl"
            table.insert(vehicles, {
                id = vehicleId,
                name = vehicleInfo.name,
                class = vehicleInfo.class,
                Model = modelPath,
                price = vehicleInfo.price
            })
        end
    end
    return vehicles
end

local activeRegPanel = nil
local activeMainFrame = nil -- Глобальная ссылка на фрейм для уведомлений

net.Receive("licenses.plates_data", function()
    local action = net.ReadUInt(4)
    if action == 9 then
        local status = net.ReadUInt(2)
        local message = net.ReadString()

        print("Feedback: " .. message)
        
        -- Показываем уведомление, если меню открыто
        if IsValid(activeMainFrame) then
            activeMainFrame:ShowFeedback(message, status)
        end

    elseif action == 7 then
        local vehId = net.ReadUInt(32)
        local plateData = net.ReadTable()
        
        if IsValid(activeRegPanel) then
            activeRegPanel:ShowResult(plateData)
        end
    end
end)

local function AssignPlateToVehicle(vehicleId, type)
    net.Start("licenses.plates_data")
        net.WriteUInt(4, 4)
        net.WriteUInt(vehicleId, 32)
        net.WriteString(type)
    net.SendToServer()
end

local function RemovePlateFromVehicle(vehicleId)
    net.Start("licenses.plates_data")
        net.WriteUInt(5, 4)
        net.WriteUInt(vehicleId, 32)
    net.SendToServer()
end

local function GetRandomPreviewString(ptype)
    if ptype == "rus" then
        return "А", "777", "АА", "123"
    elseif ptype == "kz" then
        return "573", "ABX", "02", ""
    elseif ptype == "by" then
        return "1234", "AB", "7", ""
    elseif ptype == "diplomat" then
        return "143", "D", "001", "77"
    end
    return "A", "000", "AA", "00"
end

local function DrawTextStep(text, font, currentX, y, color, gap)
    surface.SetFont(font)
    local tw, th = surface.GetTextSize(text)
    draw.SimpleText(text, font, currentX, y, color, TEXT_ALIGN_LEFT, 1)
    return tw + (gap or 0)
end

local function DrawRUSPlate(x, y, h, p1, p2, p3, p4)
    local gap = s(15)
    local lineGap = s(40)
    local regionMinWidth = s(230) 
    
    surface.SetFont("Plate_Font_Medium")
    local w1 = surface.GetTextSize(p1)
    surface.SetFont("Plate_Font_Large")
    local w2 = surface.GetTextSize(p2)
    surface.SetFont("Plate_Font_Medium")
    local w3 = surface.GetTextSize(p3)

    local leftPartW = s(40) + w1 + gap + w2 + gap + w3 + lineGap 
    local totalW = leftPartW + regionMinWidth
    
    local drawX = x - totalW/2
    RNDX().Rect(drawX, y, totalW, h):Color(255,255,255):Rad(20):Draw()
    drawoutline(20, drawX-1, y-1, totalW+2, h+2, Color(0,0,0), 8)

    local curX = drawX + s(40)
    curX = curX + DrawTextStep(p1, "Plate_Font_Medium", curX, y + h*0.57, Color(0,0,0), gap)
    curX = curX + DrawTextStep(p2, "Plate_Font_Large", curX, y + h*0.535, Color(0,0,0), gap)
    curX = curX + DrawTextStep(p3, "Plate_Font_Medium", curX, y + h*0.57, Color(0,0,0), 0)

    local sepX = drawX + leftPartW
    drawbox(0, sepX, y, 6, h, Color(0,0,0))

    local regionZoneW = totalW - leftPartW
    draw.SimpleText(p4, "Plate_Font_Region", sepX + regionZoneW/2, y + h*0.37, Color(0,0,0), 1, 1)
    draw.SimpleText("RUS", "RFont_50", sepX + regionZoneW/3.4, y + h*0.78, Color(0,0,0), 1, 1)
    
    local fw, fh = s(73), s(39)
    local fx, fy = sepX + regionZoneW/2 + s(18), y + h*0.78 - fh/2
    surface.SetDrawColor(255,255,255); surface.DrawRect(fx, fy, fw, fh)
    surface.SetDrawColor(0, 57, 166); surface.DrawRect(fx, fy + fh/3, fw, fh/3)
    surface.SetDrawColor(213, 43, 30); surface.DrawRect(fx, fy + (fh/3)*2, fw, fh/3)
    drawoutline(4, fx, fy, fw, fh, Color(0,0,0), 2)
end

local function DrawKZPlate(x, y, h, p1, p2, p3)
    local gap = s(25)
    local leftIconArea = s(120)
    local regionArea = s(200)
    
    surface.SetFont("Plate_Font_Large")
    local w1, _ = surface.GetTextSize(p1)
    surface.SetFont("Plate_Font_Region")
    local w2, _ = surface.GetTextSize(p2)
    
    local totalW = leftIconArea + w1 + gap + w2 + regionArea + s(40)
    local drawX = x - totalW/2

    RNDX().Rect(drawX, y, totalW, h):Color(255,255,255):Rad(20):Draw()
    drawoutline(20, drawX-1, y-1, totalW+2, h+2, Color(0,0,0), 8)

    local fx, fy = drawX + s(40), y + h*0.4
    drawmaterial(0, fx-s(20), fy-s(65), s(99), s(99), Color(255,255,255), flags.kz)
    draw.SimpleText("KZ", "RFont_80", fx + s(20), fy + s(74), Color(0,0,0), 1, 1)

    local curX = drawX + leftIconArea
    curX = curX + DrawTextStep(p1, "Plate_Font_Large", curX, y + h*0.54, Color(0,0,0), gap)
    curX = curX + DrawTextStep(p2, "Plate_Font_Region", curX, y + h*0.64, Color(0,0,0), 0)

    local sepX = drawX + totalW - regionArea
    drawbox(0, sepX, y, 6, h, Color(0,0,0))
    draw.SimpleText(p3, "RFont_180", sepX + regionArea/2, y + h*0.5, Color(0,0,0), 1, 1)
end

local function DrawBYPlate(x, y, h, p1, p2, p3)
    local gap = s(25)
    surface.SetFont("RFont_200")
    local w1 = surface.GetTextSize(p1)
    local w2 = surface.GetTextSize(p2)
    local w3 = surface.GetTextSize("-"..p3)
    
    local totalW = w1 + w2 + w3 + (gap * 2) + s(140)
    local drawX = x - totalW/2

    RNDX().Rect(drawX, y, totalW, h):Color(255,255,255):Rad(20):Draw()
    drawoutline(20, drawX-1, y-1, totalW+2, h+2, Color(0,0,0), 8)

    local curX = drawX + s(100)
    curX = curX + DrawTextStep(p1, "RFont_200", curX, y + h*0.535, Color(0,0,0), gap)
    curX = curX + DrawTextStep(p2, "RFont_200", curX, y + h*0.535, Color(0,0,0), gap)
    curX = curX + DrawTextStep("-"..p3, "RFont_200", curX, y + h*0.535, Color(0,0,0), 0)

    drawmaterial(0, drawX + s(18), y + s(30), s(77), s(77), Color(255,255,255), flags.by)
    draw.SimpleText("BY", "RFont_80", drawX + s(62), y + h - s(58), Color(0,0,0), 1, 1)
end

local function DrawDiplomatPlate(x, y, h, p1, p2, p3, p4)
    local gap = s(15)
    local lineGap = s(40)
    local regionMinWidth = s(230) 
    
    local color_bg = Color(170, 0, 0)
    local color_txt = Color(255, 255, 255)

    surface.SetFont("Plate_Font_Large") 
    local w1 = surface.GetTextSize(p1)
    surface.SetFont("Plate_Font_Region")
    local w2 = surface.GetTextSize(p2)
    surface.SetFont("Plate_Font_Region")
    local w3 = surface.GetTextSize(p3)

    local leftPartW = s(40) + w1 + gap + w2 + gap + w3 + lineGap 
    local totalW = leftPartW + regionMinWidth
    
    local drawX = x - totalW/2
    
    RNDX().Rect(drawX, y, totalW, h):Color(color_bg):Rad(20):Draw()
    drawoutline(20, drawX-1, y-1, totalW+2, h+2, Color(255,255,255), 8)

    local curX = drawX + s(40)
    curX = curX + DrawTextStep(p1, "Plate_Font_Large", curX, y + h*0.57, color_txt, gap)
    draw.SimpleText(p2, "Plate_Font_Region", curX, y + h*0.62, color_txt, TEXT_ALIGN_LEFT, 1)
    curX = curX + surface.GetTextSize(p2) + gap
    curX = curX + DrawTextStep(p3, "Plate_Font_Region", curX, y + h*0.62, color_txt, 0)

    local sepX = drawX + leftPartW
    drawbox(0, sepX, y, 6, h, color_txt)

    local regionZoneW = totalW - leftPartW
    draw.SimpleText(p4, "Plate_Font_Region", sepX + regionZoneW/2, y + h*0.37, color_txt, 1, 1)
    draw.SimpleText("RUS", "RFont_50", sepX + regionZoneW/2, y + h*0.78, color_txt, 1, 1)
end

net.Receive('licenses.numbers', function()
    local ply = LocalPlayer()
    local f = vgui.Create("DFrame")
    activeMainFrame = f
    
    local vehicles = GetPurchasedVehicles()
    table.SortByMember(vehicles, "price", true)
    
    local selectedIndex = 1
    
    f:SetSize(ScrW(), ScrH())
    f:MakePopup()
    f:SetTitle("")
    f:ShowCloseButton(false)
    f.Paint = function(s, w, h)
        RNDX().Rect(0, 0, w, h):Color(255,255,255):Material(mat_bg):Draw()
    end

    function f:ShowFeedback(text, status)
        if IsValid(self.notifyPnl) then self.notifyPnl:Remove() end

        local pnl = vgui.Create("DPanel", self)
        pnl:SetSize(s(400), s(55))
        pnl:SetPos(self:GetWide()/2 - s(200), s(110)) 
        pnl:SetAlpha(0)
        pnl:AlphaTo(255, 0.3)
        self.notifyPnl = pnl

        local isSuccess = (status == 1) 
        
        local bgCol = isSuccess and Color(20, 40, 20, 240) or Color(40, 10, 10, 240)
        local txtCol = isSuccess and Color(100, 200, 100) or Color(255, 80, 80)
        
        pnl.Paint = function(me, w, h)
            drawbox(8, 0, 0, w, h, bgCol)
            draw.SimpleText(text, "RFont_18", w/2, h/2, txtCol, 1, 1)
        end

        pnl:NewAnimation(3, 0, -1, function()
            if IsValid(pnl) then
                pnl:AlphaTo(0, 0.5, 0, function()
                    if IsValid(pnl) then pnl:Remove() end
                end)
            end
        end)
    end


    local mainPreview = f:Add("DPanel")
    mainPreview:SetSize(ScrW(), ScrH() * 0.6)
    mainPreview:SetPos(0, s(93))
    mainPreview.VehicleName = ""
    mainPreview.PlateData = nil
    
    local mainMdl = vgui.Create("DModelPanel", mainPreview)
    mainMdl:SetSize(ScrW(), ScrH() * 0.6)
    mainMdl:SetPos(0, s(-20))
    mainMdl:SetFOV(45)
    mainMdl.Angles = Angle(0, 255, 0)
    
    function mainMdl:LayoutEntity(ent)
        ent:SetAngles(self.Angles)
        self:RunAnimation()
    end
    

    function mainPreview:Paint(w, h)
        draw.SimpleText(self.VehicleName, "RFont_48", s(68), s(20), Color(255,255,255), 0, 0)
        
        if not self.PlateData then return end
        local bx, by = s(68), s(72)
        local bw, bh = s(55), s(55)
        local gap = s(10)
        
        local parts = {}
        local pd = self.PlateData
        local pType = pd.type or "RU"
        local pText = pd.text or ""
        local pRegion = pd.region or ""

        if pType == "RU" then
            parts[1] = utf8.sub(pText, 1, 1) or ""
            parts[2] = utf8.sub(pText, 2, 4) or ""
            parts[3] = utf8.sub(pText, 5, 6) or ""
            parts[4] = pRegion
        elseif pType == "KZ" then
            parts[1] = string.sub(pText, 1, 3) or ""
            parts[2] = string.sub(pText, 4, 6) or ""
            parts[3] = pRegion
        elseif pType == "DIPLOMAT" then
            parts[1] = utf8.sub(pText, 1, 3) or ""
            parts[2] = utf8.sub(pText, 4, 4) or ""
            parts[3] = utf8.sub(pText, 5, 7) or ""
            parts[4] = pRegion
        elseif pType == "BY" then
            local textParts = string.Explode(" ", pText)
            local nums = textParts[1] or "" 
            local rest = textParts[2] or "" 
            
            parts[1] = nums
            parts[2] = utf8.sub(rest, 1, 2) 
            parts[3] = "-" 
            parts[4] = string.match(rest, "%-(%d+)") or ""
        end
        
        for i, txt in ipairs(parts) do
            local currentX = bx + (i-1)*(bw+gap)

            local boxCol = (pType == "DIPLOMAT") and Color(170,0,0,200) or Color(20,20,20,200)
            RNDX().Rect(currentX, by, bw, bh):Color(boxCol):Rad(8):Draw()

            local font = (string.len(txt) > 2) and "RFont_18" or "RFont_24"

            local textY = by + bh/2
            if txt == "-" then textY = textY - s(2) end 

            draw.SimpleText(txt, font, currentX + bw/2, textY, Color(255,255,255), 1, 1)
            RNDX.DrawOutlinedGradient(8, currentX, by, bw, bh, Color(255, 255, 255, 26), 1)
        end
    end

    local function UpdatePreview(idx)
        local v = vehicles[idx]
        if not v then return end
        
        mainPreview.VehicleName = v.name
        mainMdl:SetModel(v.Model)
        
        if IsValid(mainMdl.Entity) then
            local mn, mx = mainMdl.Entity:GetRenderBounds()
            local size = 0
            size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
            size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
            size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
            mainMdl:SetCamPos(Vector(size*1.8, size*1.2, size*0.5))
            mainMdl:SetLookAt((mn + mx) * 0.5)
        end
        
        local allPlates = ply:GetNetVar("VehiclePlates") or {}
        local plateData = allPlates[v.id]

        if plateData and (not plateData.text or plateData.text == "") then
            plateData = nil
        end

        mainPreview.PlateData = plateData
    end
    
    local top = f:Add('Panel')
    top:Dock(TOP)
    top:SetTall(s(93))
    
    local close = top:Add("EditablePanel")
    close:Dock(RIGHT)
    close:DockMargin(0, s(40), s(40), s(0))
    close:SetSize( s(126)+addl, s(54) )
    close:SetCursor"hand"
    close.Paint = function(self,w,h) CButtonPaint(self,w,h,"Выйти",Material("cloud/f4/close.png")) end
    close.OnMousePressed = function() f:Close() activeMainFrame = nil end
    
    local separator = top:Add("Panel")
    separator:Dock(RIGHT)
    separator:SetWide(1)
    separator:DockMargin(s(20), s(53), s(20), s(13)) 
    separator.Paint = function(s,w,h) surface.SetDrawColor(217,217,217,7) surface.DrawRect(0,0,w,h) end
    
    local code = top:Add('DButton')
    code:Dock(RIGHT)
    code:DockMargin(0, s(40), 0, 0) 
    code:SetWide(s(204))
    code:SetText('')
    code.Paint = function(self, w, h) CButtonPaint(self,w,h,rp.FormatMoney(ply:GetMoney())) self.disabled = true end
    
    local deposit = top:Add('DButton')
    deposit:Dock(RIGHT)
    deposit:DockMargin(0, s(40), s(20), 0)
    deposit:SetWide(s(161))
    deposit:SetText('')
    deposit.Paint = function(self, w, h) CButtonPaint(self,w,h,"Пополнить",Material("cloud/f4/plus.png")) end
    deposit.DoClick = function() f:Remove() activeMainFrame = nil RunConsoleCommand('pop') end
    
    top.Paint = function(self, w, h)
        local dmoney = LocalPlayer():GetNWInt("kyl_balance", 0)
        draw.SimpleText(dmoney, 'MKfont.20',  w - deposit:GetWide() - close:GetWide() - code:GetWide() - s(166), h * 0.69, col.col_txt, 2, 1)
        drawmaterial(0,w - deposit:GetWide() - close:GetWide() - code:GetWide() - separator:GetWide() - s(155), h * 0.55,s(28), s(28), col.col_txt, Material("cloud/f4/rubles.png"))
    end
    
    local scrollMask = vgui.Create("DPanel", f)
    scrollMask:SetSize(scrW, s(263))
    scrollMask:SetPos(0, scrH - s(300))
    scrollMask.Paint = function() end
    
    function scrollMask:PaintOver(w, h)
        surface.SetMaterial(grad_r)
        surface.SetDrawColor(16, 16, 16, 172)
        surface.DrawTexturedRect(w - s(122), 0, s(122), h)
    end
    
    local scrollCanvas = vgui.Create("DPanel", scrollMask)
    scrollCanvas:SetPos(0, 0)
    scrollCanvas.Paint = function() end

    local function ForceUpper(str)
        local upperMap = {
            ["а"]="А", ["б"]="Б", ["в"]="В", ["г"]="Г", ["д"]="Д", ["е"]="Е", ["ё"]="Ё", ["ж"]="Ж", ["з"]="З", ["и"]="И", ["й"]="Й",
            ["к"]="К", ["л"]="Л", ["м"]="М", ["н"]="Н", ["о"]="О", ["п"]="П", ["р"]="Р", ["с"]="С", ["т"]="Т", ["у"]="У", ["ф"]="Ф",
            ["х"]="Х", ["ц"]="Ц", ["ч"]="Ч", ["ш"]="Ш", ["щ"]="Щ", ["ъ"]="Ъ", ["ы"]="Ы", ["ь"]="Ь", ["э"]="Э", ["ю"]="Ю", ["я"]="Я"
        }
        
        local res = ""
        for char in string.gmatch(str, "[%z\1-\127\194-\244][\128-\191]*") do
            res = res .. (upperMap[char] or string.upper(char))
        end
        return res
    end

    local presets_ = {
        rus = {
            { ph = "A",   max = 1, type = "alpha" },
            { ph = "777", max = 3, type = "numeric" },
            { ph = "AA",  max = 2, type = "alpha" }, 
            { ph = "777", max = 3, type = "numeric" },
        },
        kz = {
            { ph = "000", max = 3, type = "numeric" },
            { ph = "AAA", max = 3, type = "alpha" },
            { ph = "00",  max = 2, type = "numeric" },
        },
        default = {
            { ph = "0000", max = 4, type = "numeric" },
            { ph = "AA",   max = 2, type = "alpha" },
            { ph = "0",    max = 1, type = "numeric" },
        }
    }

    local function OpenExclusiveEditor(vehicleId, ptype)
        mainPreview:SetVisible(false)
        scrollMask:SetVisible(false)

        local editorPnl = vgui.Create("DPanel", f)
        editorPnl:SetSize(f:GetWide(), f:GetTall())
        editorPnl.Paint = function(self, w, h)
            RNDX.Draw(0, 0, 0, w, h, Color(17,17,17,212))
            RNDX.Draw(0, 0, 0, w, h, nil, RNDX.BLUR)
        end

        local backBtn = vgui.Create("DButton", editorPnl)
        backBtn:SetPos(s(40), s(40))
        backBtn:SetSize(s(150), s(40))
        backBtn:SetText("")
        backBtn.Paint = function(self, w, h)
            local hover = self:IsHovered() and 255 or 150
            draw.SimpleText("Вернуться назад", "RFont_18", 0, h/2, Color(255, 255, 255, hover), 0, 1)
        end
        backBtn.DoClick = function() editorPnl:Remove() end

        local title = editorPnl:Add("DLabel")
        title:SetText("Создайте свой уникальный номер")
        title:SetFont("RFont_24")
        title:SizeToContents()
        title:SetPos(editorPnl:GetWide()/2 - title:GetWide()/2, editorPnl:GetTall()*0.42)

        local inputContainer = vgui.Create("DPanel", editorPnl)
        inputContainer:SetTall(s(70))
        inputContainer.Paint = nil

        local inputs = {}
        local currentPreset = presets_[ptype] or presets_.default
        local curX = 0
        local gap = s(10)

        for i, data in ipairs(currentPreset) do
            surface.SetFont("RFont_24")
            local tw = surface.GetTextSize(data.ph)
            local w = math.max(s(60), tw + s(30))
            
            local entry = vgui.Create("DTextEntry", inputContainer)
            entry:SetSize(w, s(60))
            entry:SetPos(curX, 0)
            entry:SetFont("RFont_24")
            
            entry:SetTextColor(Color(0,0,0,0))
            entry:SetCursorColor(Color(0,0,0,0))
            entry:SetPaintBackground(false)

            entry.OnChange = function(self)
                local txt = self:GetText()
                txt = ForceUpper(txt)
                
                local processed = ""
                local count = 0
                
                for char in string.gmatch(txt, "[%z\1-\127\194-\244][\128-\191]*") do
                    if count >= data.max then break end
                    
                    local isValid = false
                    
                    if data.type == "numeric" then
                        if char:match("%d") then isValid = true end
                    elseif data.type == "alpha" then
                        if not char:match("[%d%p%s]") then isValid = true end
                    else
                        isValid = true
                    end
                    
                    if isValid then
                        processed = processed .. char
                        count = count + 1
                    end
                end

                if self:GetText() ~= processed then
                    self:SetText(processed)
                    self:SetCaretPos(#processed)
                end

                if count == data.max and inputs[i+1] and self:GetText() ~= "" then
                    inputs[i+1]:RequestFocus()
                end
            end

            entry.Paint = function(self, w, h)
                drawbox(8, 0, 0, w, h, Color(30, 30, 30, 200))
                
                local borderColor = self:HasFocus() and Color(255, 255, 255, 100) or Color(255, 255, 255, 20)
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, borderColor, self:HasFocus() and 2 or 1)
                
                local txt = self:GetText()
                
                if txt == "" and not self:HasFocus() then
                    draw.SimpleText(data.ph, "RFont_24", w/2, h/2, Color(255, 255, 255, 30), 1, 1)
                else
                    draw.SimpleText(txt, "RFont_24", w/2, h/2, Color(255, 255, 255), 1, 1)
                    
                    if self:HasFocus() and (CurTime() % 1 < 0.5) then
                        surface.SetFont("RFont_24")
                        local tw, th = surface.GetTextSize(txt)
                        surface.SetDrawColor(255, 255, 255, 200)
                        surface.DrawRect(w/2 + tw/2 + 2, h/2 - th/2, 2, th)
                    end
                end
            end

            inputs[i] = entry
            curX = curX + w + gap
        end

        inputContainer:SetWide(curX - gap)
        inputContainer:SetPos(editorPnl:GetWide()/2 - inputContainer:GetWide()/2, editorPnl:GetTall()*0.47)

        local footer = vgui.Create("DPanel", editorPnl)
        footer:SetSize(s(600), s(80))
        footer:SetPos(editorPnl:GetWide()/2 - s(300), editorPnl:GetTall() - s(120))
        footer.Paint = nil

        local buyDonate = vgui.Create("DButton", footer)
        buyDonate:SetPos(s(168), 0)
        buyDonate:SetSize(s(280), s(55))
        buyDonate:SetText("")
        buyDonate.Paint = function(self, w, h)
            CButtonPaint(self, w, h, "Купить за 300")
            drawmaterial(0, w - s(75), h/2 - s(12), s(24), s(24), Color(255,255,255), Material("cloud/f4/rubles.png", "smooth mips"))
        end
        buyDonate.DoClick = function()
            local resultTable = {}
            for _, v in ipairs(inputs) do table.insert(resultTable, v:GetText()) end

            net.Start("licenses.plates_data")
                net.WriteUInt(8, 4)
                net.WriteUInt(vehicleId, 32)
                net.WriteString(ptype)
                net.WriteTable(resultTable)
                net.WriteBool(true)
            net.SendToServer()
        end
    end

    local function OpenRegistration(vehicleId)
        mainPreview:SetVisible(false)
        scrollMask:SetVisible(false)

        local pnl = vgui.Create("DPanel", f)
        pnl:SetSize(f:GetWide(), f:GetTall() - s(120))
        pnl:SetPos(0, s(120))
        pnl.Paint = function()end
        activeRegPanel = pnl

        local currentFlag = "rus"
        local previewP1, previewP2, previewP3, previewP4 = GetRandomPreviewString(currentFlag)
        local isResultMode = false

        local p1, p2, p3, p4 = GetRandomPreviewString(currentFlag)
        
        function pnl:ShowResult(data)
            isResultMode = true
            if data.type == "RU" then
                p1, p2, p3, p4 = utf8.sub(data.text, 1, 1), utf8.sub(data.text, 2, 4), utf8.sub(data.text, 5, 6), data.region
            elseif data.type == "KZ" then
                p1, p2, p3 = string.sub(data.text, 1, 3), string.sub(data.text, 4, 6), data.region
                p4 = ""
            elseif data.type == "DIPLOMAT" then
                currentFlag = "diplomat" 
                p1 = utf8.sub(data.text, 1, 3)
                p2 = utf8.sub(data.text, 4, 4)
                p3 = utf8.sub(data.text, 5, 7)
                p4 = data.region
                
            elseif data.type == "BY" then
                local tp = string.Explode(" ", data.text)
                p1, p2 = tp[1], utf8.sub(tp[2] or "", 1, 2)
                p3 = string.match(tp[2] or "", "%-(%d+)") or ""
                p4 = ""
            end
            if IsValid(self.regionBox) then self.regionBox:SetVisible(false) end
            if IsValid(self.btmPnl) then self.btmPnl:UpdateButtons() end
        end

        local regTitle = pnl:Add("DPanel")
        regTitle:SetSize(pnl:GetWide(), s(150))
        regTitle:SetPos(0, s(60))
        regTitle.Paint = function(self, w, h)
            local title = isResultMode and "ПОЗДРАВЛЯЕМ!" or "РЕГИСТРАЦИЯ"
            local sub = isResultMode and "ВАШ НОВЫЙ НОМЕР" or "АВТОМОБИЛЬНЫХ НОМЕРОВ"
            
            draw.SimpleText(title, "RFont_24", w/2, s(30), Color(255,255,255,100), 1, 1)
            draw.SimpleText(sub, "RFont_48", w/2, s(80), Color(255,255,255), 1, 1)
        end

        local platePnl = pnl:Add("DPanel")
        platePnl:SetSize(pnl:GetWide(), s(200))
        platePnl:SetPos(0, pnl:GetTall()/2 - s(200))
        platePnl.Paint = function(self, w, h)
            if currentFlag == "rus" then
                DrawRUSPlate(w/2, 0, h, p1, p2, p3, p4)
            elseif currentFlag == "kz" then
                DrawKZPlate(w/2, 0, h, p1, p2, p3)
            elseif currentFlag == "by" then
                DrawBYPlate(w/2, 0, h, p1, p2, p3)
            elseif currentFlag == "diplomat" then
                DrawDiplomatPlate(w/2, 0, h, p1, p2, p3, p4)
            end
        end

        local regionBox = pnl:Add("DPanel")
        regionBox:SetSize(s(316), s(62))
        regionBox:SetPos(pnl:GetWide()/2 - s(158), pnl:GetTall()/2 + s(20))
        regionBox.Paint = function(self, w, h)
            drawbox(8,0,0,w-s(107),h,Color(16,16,16,217))
            RNDX.DrawOutlinedGradient(8,0,0,w-s(107),h,Color(255,255,255,32),1)
            draw.SimpleText("Регион номеров", "RFont_22", s(31), h/2, Color(255,255,255,100), 0, 1)
        end

        currentFlag = "rus"
        local isOpen = false
        local animHeight = 0

        local flagBtn = regionBox:Add("DButton")
        flagBtn:SetSize(s(97), s(62))
        flagBtn:Dock(RIGHT)
        flagBtn:SetText("")
        flagBtn.Paint = function(self, w, h)
            RNDX().Rect(0, 0, w, h):Color(16, 16, 16, 217):Rad(8):Draw()
            RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 32), 1)

            if currentFlag == "diplomat" then
                 surface.SetDrawColor(170, 0, 0)
                 surface.DrawRect(w/2 - s(23), h/2 - s(15), s(30), s(30))
                 draw.SimpleText("D", "RFont_22", w/2 - s(8), h/2, Color(255,255,255), 1, 1)
            elseif flags[currentFlag] then
                surface.SetMaterial(flags[currentFlag])
                surface.SetDrawColor(255, 255, 255)
                surface.DrawTexturedRect(w/2 - s(23), h/2 - s(15), s(30), s(30))
            end

            self.currentAngle = self.currentAngle or 0
            local targetAngle = isOpen and 0 or -90
            self.currentAngle = Lerp(FrameTime() * 8, self.currentAngle, targetAngle)

            surface.SetMaterial(matArrow)
            surface.SetDrawColor(255, 255, 255, 150)
            
            local iconSize = s(20)
            surface.DrawTexturedRectRotated(w - s(24), h/2, iconSize, iconSize, self.currentAngle)
        end

        flagBtn.DoClick = function() 
            isOpen = not isOpen 
        end

        local flagDropdown = pnl:Add("DPanel")
        flagDropdown:SetSize(s(72), 0)
        flagDropdown:SetPos(pnl:GetWide()/2 + s(86), pnl:GetTall()/2 + s(92))

        flagDropdown.Paint = function(self, w, h)
            local alpha = (h / s(124)) * 255
            if alpha < 5 then return end

            RNDX().Rect(0, 0, w, h):Color(16, 16, 16, 240):Rad(8):Draw()
            RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 32), 1)
        end

        flagDropdown.Think = function(self)
            local targetH = isOpen and s(124) or 0
            animHeight = Lerp(FrameTime() * 10, animHeight, targetH)
            
            self:SetTall(animHeight)
            
            if isOpen and animHeight > 1 then
                self:MoveToFront()
            end
        end

        local flagOptionButtons = {}

        local function updateFlagVisibility()
            for code, btn in pairs(flagOptionButtons) do
                btn:SetVisible(code ~= currentFlag)
            end
            flagDropdown:InvalidateLayout(true) 
        end

        local function addFlagOpt(code)
            local btn = flagDropdown:Add("DButton")
            btn:Dock(TOP)
            btn:SetTall(s(35))
            btn:SetText("")
            btn:DockMargin(s(10), s(10), s(10), 0)
            
            btn.Paint = function(self, w, h)
                local parentH = flagDropdown:GetTall()
                if parentH < s(20) then return end
                
                local alpha = math.Clamp((parentH / flagDropdown.targetHeight) * 255, 0, 255)
                
                local hover = self:IsHovered() and 10 or 0
                RNDX().Rect(0, 0, w, h):Color(30 + hover, 30 + hover, 30 + hover, alpha):Rad(6):Draw()
                
                if code == "diplomat" then
                    surface.SetDrawColor(170, 0, 0, alpha)
                    surface.DrawRect(w/2 - s(15), h/2 - s(15), s(30), s(30))
                    draw.SimpleText("D", "RFont_22", w/2, h/2, Color(255,255,255, alpha), 1, 1)
                elseif flags[code] then
                    surface.SetMaterial(flags[code])
                    surface.SetDrawColor(255, 255, 255, alpha)
                    surface.DrawTexturedRect(w/2 - s(15), h/2 - s(15), s(30), s(30))
                end
            end
            
            btn.DoClick = function() 
                currentFlag = code 
                isOpen = false 
                p1, p2, p3, p4 = GetRandomPreviewString(code)
                if code == "diplomat" then
                     p1, p2, p3, p4 = "143", "D", "001", "77"
                end
                updateFlagVisibility()
            end

            flagOptionButtons[code] = btn
        end

        flagDropdown.Think = function(self)
            local visibleChildren = 0
            for _, child in ipairs(self:GetChildren()) do
                if child:IsVisible() then
                    visibleChildren = visibleChildren + 1
                end
            end

            local targetH = isOpen and (visibleChildren * s(46) + s(10)) or 0
            self.targetHeight = targetH 

            animHeight = Lerp(FrameTime() * 10, animHeight, targetH)
            
            self:SetTall(animHeight)
            
            if isOpen and animHeight > 1 then
                self:MoveToFront()
            end
        end

        addFlagOpt("rus")
        addFlagOpt("kz")
        addFlagOpt("by")
        if LocalPlayer().IsRoot and LocalPlayer():IsRoot() then
            addFlagOpt("diplomat")
        end
        updateFlagVisibility()

        local btmPnl = pnl:Add("DPanel")
        btmPnl:Dock(BOTTOM)
        btmPnl:SetTall(s(150))
        btmPnl:DockMargin(s(100), 0, s(100), s(20))
        
        local btnW, btnH = s(280), s(55)
        local gap = s(40)
        local totalW = btnW * 2 + gap

        btmPnl.Paint = function(self, w, h)
            local startX = w/2 - totalW/2
            draw.SimpleText("Цена:", "RFont_16", startX, s(40), Color(255,255,255,100), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("10.000P", "RFont_16", startX + btnW, s(40), Color(255,255,255), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            draw.SimpleText("или", "RFont_16", w/2, s(60) + btnH/2, Color(255,255,255,150), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        local randBtn = btmPnl:Add("DButton")
        randBtn:SetSize(btnW, btnH)
        randBtn:SetPos(f:GetWide()/2 - totalW/2 - s(100), s(60))
        randBtn:SetText("")
        randBtn.clr = Color(20, 20, 20, 150)
        randBtn.rounding = 8
        randBtn.Paint = function(self, w, h)
            CButtonPaint(self, w, h, "Выдать рандомные номера")
        end
        randBtn.DoClick = function() 
            net.Start("licenses.plates_data")
                net.WriteUInt(6, 4)
                net.WriteUInt(vehicleId, 32)
                net.WriteString(currentFlag)
            net.SendToServer()
        end

        local exclBtn = btmPnl:Add("DButton")
        exclBtn:SetSize(btnW, btnH)
        exclBtn:SetPos(f:GetWide()/2 - s(100) + gap/2, s(60)) 
        exclBtn:SetText("")
        exclBtn.clr = Color(167, 49, 49)
        exclBtn.rounding = 8
        exclBtn.Paint = function(self, w, h)
            CButtonPaint(self, w, h, "Оформить эксклюзивные")
        end
        exclBtn.DoClick = function()
            OpenExclusiveEditor(vehicleId, currentFlag)
        end
    end
    
    local cardW, cardH = enc.w(473), enc.h(263)
    local spacing = s(35)
    local startOffset = s(68)
    local totalWidth = startOffset + #vehicles * (cardW + spacing)
    scrollCanvas:SetSize(totalWidth, s(263))
    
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
    
    for i, v in ipairs(vehicles) do
        local card = vgui.Create("DButton", scrollCanvas)
        card:SetSize(cardW, cardH)
        card:SetPos(startOffset + (i-1) * (cardW + spacing), 0)
        card:SetText("")
        
        card.DoClick = function()
            selectedIndex = i
            UpdatePreview(i)
        end

        local mdl = vgui.Create("DModelPanel", card)
        mdl:SetSize(cardW, cardH)
        mdl:SetPos(0, enc.h(10)) 
        mdl:SetModel(v.Model or "models/error.mdl")
        mdl:SetMouseInputEnabled(false)
        mdl:SetDirectionalLight(BOX_TOP, Color(255, 255, 255))
        mdl:SetAmbientLight(Color(40, 40, 40))
        
        local modelCenter = Vector(0,0,0)
        local modelSize = 100
        if IsValid(mdl.Entity) then
            local mn, mx = mdl.Entity:GetRenderBounds()
            modelSize = math.max(math.abs(mn.x) + math.abs(mx.x), math.abs(mn.y) + math.abs(mx.y), math.abs(mn.z) + math.abs(mx.z))
            modelCenter = (mn + mx) * 0.2
            mdl:SetLookAt(modelCenter)
        end
        
        function mdl:LayoutEntity(ent) ent:SetAngles(Angle(0, 220, 0)) end
        
        function mdl:Paint(w, h)
            if not IsValid(self.Entity) then return end
            
            local x, y = self:LocalToScreen(0, 0)
            local distFromCenter = math.abs((ScrW()/2) - (x+w/2)) / (ScrW()/2)
            local scale = Lerp(math.Clamp(distFromCenter, 0, 1), 0.8, 0.4)
            local alphaMult = Lerp(math.Clamp(distFromCenter, 0, 1), 255, 100)
            
            if selectedIndex == i then
                scale = 0.8
                alphaMult = 255
            end
            
            local w_draw, h_draw = w, h
            if x < 0 then w_draw = w_draw + x; x = 0 end
            if y < 0 then h_draw = h_draw + y; y = 0 end
            if x + w_draw > ScrW() then w_draw = ScrW() - x end
            if y + h_draw > ScrH() then h_draw = ScrH() - y end
            if w_draw <= 0 or h_draw <= 0 then return end
            
            self:LayoutEntity(self.Entity)
            
            local camDist = (modelSize * 0.9) / scale
            local camPos = modelCenter + Vector(camDist, camDist, modelSize * 0.4)
            local ang = (self:GetLookAt() - camPos):Angle()
            
            cam.Start3D(camPos, ang, 45, x, y, w_draw, h_draw, 5, 4096)
                render.SuppressEngineLighting(true)
                render.SetColorModulation(alphaMult/255, alphaMult/255, alphaMult/255)
                self.Entity:DrawModel()
                render.SuppressEngineLighting(false)
            cam.End3D()
        end
        
        function card:Paint(w, h)
            local x, _ = self:LocalToScreen(0, 0)
            local dist = math.abs((ScrW()/2) - (x + w/2)) / (ScrW()/2)
            local alpha = Lerp(math.Clamp(dist, 0, 1), 217, 190)
            
            if selectedIndex == i then
                alpha = 255
            end
            
            RNDX().Rect(0,0,w,h):Color(16,16,16,alpha):Rad(8):Draw()
            
            if selectedIndex == i then
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 55), 1)
            else
                RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
            end
            
            draw.SimpleText(v.name, "RCD.Label", enc.w(28), enc.h(28), Color(255,255,255, alpha))
        end
        
        function card:PaintOver(w,h)
            local plates = ply:GetNetVar("VehiclePlates") or {}
            local data = plates[v.id]
            
            local wt, ht = surface.GetTextSize( "Гос. номера:" )
            RNDX().Rect(s(20),h - s(68),s(203),s(48)):Color(217,217,217,7):Rad(6):Draw()
            draw.SimpleText("Гос. номера:", "RCD.Label", s(121), h - ht - s(27), Color(255,255,255,128),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)

            if data then
                local flagKey = string.lower(data.type or "")
                if flagKey == "ru" then flagKey = "rus" end

                if flagKey == "diplomat" then
                    local iconSize = s(22)
                    local padRight = s(18)
                    local dx, dy = w - iconSize - padRight, s(18)
                    
                    drawbox(4, dx, dy, iconSize, iconSize, Color(170, 0, 0))
                    draw.SimpleText("D", "RFont_16", dx + iconSize/2, dy + iconSize/2, col.white, 1, 1)
                
                elseif flags[flagKey] then
                    drawmaterial(0, w-s(40), s(18), s(22), s(22), Color(255,255,255), flags[flagKey])
                end
            end
        end

        local plateBtn = vgui.Create("DButton", card)
        plateBtn:SetSize(s(223), s(48))
        plateBtn:SetPos(s(230), card:GetTall() - s(68))
        plateBtn:SetText("")
        
        plateBtn.lerpHover = 0
        plateBtn.confirmActive = false

        function plateBtn:Paint(w, h)
            local plates = ply:GetNetVar("VehiclePlates") or {}
            local data = plates[v.id]
            local hasPlate = data and data.text and data.text ~= ""
            local target = (self:IsHovered() and hasPlate) and 1 or 0
            self.lerpHover = Lerp(FrameTime() * 10, self.lerpHover, target)

            if not hasPlate then
                self.clr = Color(24, 22, 23, 200)
                CButtonPaint(self, w, h, "Поставить номер")
                self.confirmActive = false 
                return
            end

            if self.lerpHover < 0.99 then
                local alphaMult = (1 - self.lerpHover)
                local parts = {}
                if data.type == "RU" then
                    parts = {utf8.sub(data.text, 1, 1), utf8.sub(data.text, 2, 4), utf8.sub(data.text, 5, 6), data.region}
                elseif data.type == "KZ" then
                    parts = {string.sub(data.text, 1, 3), string.sub(data.text, 4, 6), data.region}
                elseif data.type == "DIPLOMAT" then
                    parts = {string.sub(data.text, 1, 3), string.sub(data.text, 4, 4), string.sub(data.text, 5, 7), data.region}
                elseif data.type == "BY" then
                    local tp = string.Explode(" ", data.text)
                    parts = {tp[1] or "", utf8.sub(tp[2] or "", 1, 2), string.match(tp[2] or "", "%-(%d+)") or ""}
                end

                local currentX = 0
                local gap = s(8)
                for _, txt in ipairs(parts) do
                    surface.SetFont("RFont_18")
                    local tw, _ = surface.GetTextSize(txt)
                    local bw = math.max(s(45), tw + s(15))
                    
                    drawbox(8, currentX, 0, bw, h, Color(217, 217, 217, 7 * alphaMult))
                    draw.SimpleText(txt, "RFont_18", currentX + bw/2, h/2, Color(255, 255, 255, 220 * alphaMult), 1, 1)
                    currentX = currentX + bw + gap
                end
            end

            if self.lerpHover > 0.01 then
                local x, y = self:LocalToScreen(0, 0)
                local curW = w * self.lerpHover
                
                render.SetScissorRect(x, y, x + curW, y + h, true)
                
                local btnText = self.confirmActive and "Точно снять?" or "Снять номера"
                local baseCol = self.confirmActive and Color(200, 40, 40) or Color(167, 49, 49)
                
                self.clr = Color(baseCol.r, baseCol.g, baseCol.b, 255)
                CButtonPaint(self, w, h, btnText, Material("cloud/f4/close.png"))
                
                render.SetScissorRect(0, 0, 0, 0, false)
            end
            
            if not self:IsHovered() and self.confirmActive then
                self.confirmActive = false
            end
        end

        function plateBtn:DoClick()
            local plates = ply:GetNetVar("VehiclePlates") or {}
            local data = plates[v.id]
            
            if data and data.text and data.text ~= "" then
                if not self.confirmActive then
                    self.confirmActive = true
                else
                    RemovePlateFromVehicle(v.id)
                    self.confirmActive = false
                end
            else
                OpenRegistration(v.id)
            end
        end
    end
    
    UpdatePreview(selectedIndex)
end)

