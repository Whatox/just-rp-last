--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_licenses/lua/licenses/client/cl_view.lua <
    > Callstack: addons/system_licenses/lua/autorun/licenses.lua:70
addons/system_licenses/lua/autorun/licenses.lua:83
addons/system_licenses/lua/autorun/licenses.lua:88
addons/lib_plibv2/lua/plib/libraries/hook.lua:42 <
]]

local PLATE_SCALE = 0.069 -- ~520 мм у реальных машин (~22 мм на юнит)
local PLATE_H = 70 
local RENDER_DIST_SQR = 1500000

local PLATE_CACHE = {}
local OFFSETS_DATA = {}

surface.CreateFont("Plate_Main", { font = "Gilroy-Medium", size = 68, weight = 1000, antialias = true, extended = true})
surface.CreateFont("Plate_Main_Small", { font = "Gilroy-Medium", size = 48, weight = 1000, antialias = true, extended = true})
surface.CreateFont("Plate_Region", { font = "Gilroy-Medium", size = 32, weight = 800, antialias = true, extended = true })
surface.CreateFont("Plate_Region_Big", { font = "Gilroy-Medium", size = 44, weight = 1000, antialias = true, extended = true })
surface.CreateFont("Plate_Small", { font = "Gilroy-Medium", size = 20, weight = 800, antialias = true, extended = true })

local COLOR_BG = Color(255, 255, 255)
local COLOR_BORDER = Color(0, 0, 0)
local COLOR_TEXT = Color(25, 25, 25)
local COLOR_SEP = Color(0, 0, 0)
local COLOR_RED = Color(200, 0, 0)
local COLOR_BLUE = Color(0, 50, 150)
local COLOR_KZ_BLUE = Color(0, 180, 220)
local COLOR_KZ_SUN = Color(255, 215, 0)
local COLOR_BY_RED = Color(220, 0, 0)
local COLOR_BY_GREEN = Color(0, 160, 0)
local COLOR_DIP_BG = Color(170, 0, 0)
local COLOR_DIP_TEXT = Color(255, 255, 255)
local RCD_PLATE_TEST_ENABLED = false

local function GetTextSize(font, text)
    surface.SetFont(font)
    return surface.GetTextSize(text)
end

local function CalcPlateWidth(type, data)
    local padding = 15 
    local gap = 8
    local region_w = 95 
    local left_w = 0
    local total_w = 0
    local parts = {}

    if type == "RU" then
        parts = {
            utf8.sub(data.text or "", 1, 1),
            utf8.sub(data.text or "", 2, 4),
            utf8.sub(data.text or "", 5, 6)
        }
        local w1 = GetTextSize("Plate_Main_Small", parts[1])
        local w2 = GetTextSize("Plate_Main", parts[2])
        local w3 = GetTextSize("Plate_Main_Small", parts[3])
        
        left_w = padding + w1 + gap + w2 + gap + w3 + padding
        total_w = left_w + region_w
    elseif type == "DIPLOMAT" then
        parts = {
            utf8.sub(data.text or "", 1, 3),
            utf8.sub(data.text or "", 4, 4),
            utf8.sub(data.text or "", 5, 7) 
        }
        local w1 = GetTextSize("Plate_Main", parts[1])
        local w2 = GetTextSize("Plate_Main_Small", parts[2])
        local w3 = GetTextSize("Plate_Main_Small", parts[3])

        left_w = padding + w1 + gap + w2 + gap + w3 + padding
        total_w = left_w + region_w
    elseif type == "KZ" then
        parts = { 
            string.sub(data.text or "", 1, 3), 
            string.sub(data.text or "", 4, 6)
        }
        local flag_area = 55
        local w1 = GetTextSize("Plate_Main", parts[1])
        local w2 = GetTextSize("Plate_Main", parts[2])

        left_w = flag_area + w1 + gap + w2 + padding
        total_w = left_w + region_w

    elseif type == "TEST" then
        left_w = padding + GetTextSize("Plate_Main", data.text or "TEST") + padding + 20
        total_w = left_w + region_w
    elseif type == "BY" then
        local tp = string.Explode(" ", data.text or "")
        local p1 = tp[1] or ""
        local p2 = tp[2] or ""
        local flag_area = 50
        
        local w1 = GetTextSize("Plate_Main", p1)
        local w2 = GetTextSize("Plate_Main", p2)
        
        total_w = flag_area + w1 + gap + w2 + padding
        left_w = total_w 
    end

    return total_w, left_w
end

local function DrawPlateBase(w, h, owner, customColor)
    draw.RoundedBox(4, 0, 0, w, h, (IsValid(owner) and isfunction(owner.IsRoot) and owner:IsRoot()) and Color(255,255,255) or COLOR_BORDER)
    draw.RoundedBox(2, 2, 2, w - 4, h - 4, customColor or COLOR_BG)
end

local flags = {
    rus = Material("flags16/ru.png"),
    kz = Material("cloud/carlicense/kz.png", "mips smooth"),
    by = Material("cloud/carlicense/by.png", "mips smooth")
}

local RenderStyles = {
    ["RU"] = function(data, w, left_w)
        local parts = {
            utf8.sub(data.text or "", 1, 1),
            utf8.sub(data.text or "", 2, 4),
            utf8.sub(data.text or "", 5, 6),
            data.region or "00"
        }

        local w1 = GetTextSize("Plate_Main_Small", parts[1])
        local w2 = GetTextSize("Plate_Main", parts[2])
        local gap = 8
        local padding = 15
        
        local x = padding
        draw.SimpleText(parts[1], "Plate_Main_Small", x, 22, COLOR_TEXT, 0, 0)
        x = x + w1 + gap
        draw.SimpleText(parts[2], "Plate_Main", x, 5, COLOR_TEXT, 0, 0)
        x = x + w2 + gap
        draw.SimpleText(parts[3], "Plate_Main_Small", x, 22, COLOR_TEXT, 0, 0)

        surface.SetDrawColor(COLOR_SEP) 
        surface.DrawRect(left_w, 0, 3, 70)

        local regCenter = left_w + (w - left_w) / 2
        draw.SimpleText(parts[4], "Plate_Region_Big", regCenter - 6, 22, COLOR_TEXT, 1, 1)
        draw.SimpleText("RUS", "Plate_Small", regCenter - 17, 50, COLOR_TEXT, 1, 1)

        local fx, fy = regCenter + 10, 44
        surface.SetDrawColor(200, 200, 200) surface.DrawRect(fx, fy, 16, 5)
        surface.SetDrawColor(COLOR_BLUE)    surface.DrawRect(fx, fy + 5, 16, 5)
        surface.SetDrawColor(COLOR_RED)     surface.DrawRect(fx, fy + 10, 16, 5)
        surface.SetDrawColor(0, 0, 0, 50)   surface.DrawOutlinedRect(fx, fy, 16, 12)
    end,
    ["TEST"] = function(data, w, left_w)
        draw.SimpleText(data.text or "TEST", "Plate_Main", left_w / 2, 37, COLOR_TEXT, 1, 1)

        surface.SetDrawColor(COLOR_SEP)
        surface.DrawRect(left_w, 0, 3, 70)

        local regCenter = left_w + (w - left_w) / 2
        draw.SimpleText(data.region or "00", "Plate_Region_Big", regCenter, 22, COLOR_TEXT, 1, 1)
        draw.SimpleText("RUS", "Plate_Small", regCenter - 11, 50, COLOR_TEXT, 1, 1)

        local fx, fy = regCenter + 14, 44
        surface.SetDrawColor(200, 200, 200) surface.DrawRect(fx, fy, 16, 5)
        surface.SetDrawColor(COLOR_BLUE)    surface.DrawRect(fx, fy + 5, 16, 5)
        surface.SetDrawColor(COLOR_RED)     surface.DrawRect(fx, fy + 10, 16, 5)
        surface.SetDrawColor(0, 0, 0, 50)   surface.DrawOutlinedRect(fx, fy, 16, 15)
    end,
["DIPLOMAT"] = function(data, w, left_w)
        local parts = {
            utf8.sub(data.text or "", 1, 3),
            utf8.sub(data.text or "", 4, 4),
            utf8.sub(data.text or "", 5, 7),
            data.region or "00" 
        }

        local w1 = GetTextSize("Plate_Main", parts[1])
        local w2 = GetTextSize("Plate_Main_Small", parts[2])
        local gap = 8
        local padding = 15
        
        local x = padding
        

        draw.SimpleText(parts[1], "Plate_Main", x, 5, COLOR_DIP_TEXT, 0, 0)
        x = x + w1 + gap

        draw.SimpleText(parts[2], "Plate_Main_Small", x, 22, COLOR_DIP_TEXT, 0, 0)
        x = x + w2 + gap
        
        draw.SimpleText(parts[3], "Plate_Main_Small", x, 22, COLOR_DIP_TEXT, 0, 0)

        surface.SetDrawColor(COLOR_DIP_TEXT) 
        surface.DrawRect(left_w, 0, 3, 70)

        local regCenter = left_w + (w - left_w) / 2

        draw.SimpleText(parts[4], "Plate_Region_Big", regCenter - 2, 22, COLOR_DIP_TEXT, 1, 1)
        draw.SimpleText("RUS", "Plate_Small", regCenter - 2, 50, COLOR_DIP_TEXT, 1, 1)
    end,
    ["KZ"] = function(data, w, left_w)
        local parts = { 
            string.sub(data.text or "", 1, 3), 
            string.sub(data.text or "", 4, 6), 
            data.region or "00"
        }

        surface.SetDrawColor(255,255,255)
        surface.SetMaterial(flags.kz)
        surface.DrawTexturedRect(10,5,32,32)

        draw.SimpleText("KZ", "Plate_Region", 25, 45, COLOR_TEXT, 1, 1)

        surface.SetDrawColor(COLOR_SEP)
        surface.DrawRect(left_w, 1, 3, 69)

        local startText = 55 
        local w1 = GetTextSize("Plate_Main", parts[1])
        local gap = 8

        draw.SimpleText(parts[1], "Plate_Main", startText, 35, COLOR_TEXT, 0, 1)
        draw.SimpleText(parts[2], "Plate_Main", startText + w1 + gap, 35, COLOR_TEXT, 0, 1)

        local regCenter = left_w + (w - left_w) / 2
        draw.SimpleText(parts[3], "Plate_Region_Big", regCenter, 35, COLOR_TEXT, 1, 1)
    end,

    ["BY"] = function(data, w, left_w)
        local tp = string.Explode(" ", data.text or "")
        local nums = tp[1] or ""
        local rest = tp[2] or ""
        local region_num = string.match(rest, "%-(%d+)") or ""
        local letters = string.Split(rest, "-")[1] or ""
        
        local parts = { nums, letters, region_num }

        local fx, fy = 10, 10
        local fw, fh = 30, 20
        surface.SetDrawColor(255,255,255)
        surface.SetMaterial(flags.by)
        surface.DrawTexturedRect(10,5,32,32)
        draw.SimpleText("BY", "Plate_Region", 25, 50, COLOR_TEXT, 1, 1)

        local startText = 50
        local w1 = GetTextSize("Plate_Main", parts[1])
        local w2 = GetTextSize("Plate_Main", parts[2])
        local gap = 8

        draw.SimpleText(parts[1], "Plate_Main", startText, 35, COLOR_TEXT, 0, 1)
        draw.SimpleText(parts[2], "Plate_Main", startText + w1 + gap, 35, COLOR_TEXT, 0, 1)
        if parts[3] ~= "" then
            draw.SimpleText("-" .. parts[3], "Plate_Main", startText + w1 + gap + w2, 35, COLOR_TEXT, 0, 1)
        end
    end
}

net.Receive("RCD_Plates_SyncOffsets", function()
    OFFSETS_DATA = net.ReadTable() or {}
    PLATE_CACHE = {}
end)

local function GetVehicleForward(ent)
    local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
    if (maxs.x - mins.x) > (maxs.y - mins.y) then 
        return ent:GetForward(), true 
    else 
        return ent:GetRight(), false 
    end
end

local function GetVehiclePlatesData(ply)
    if not IsValid(ply) then return nil end
    if isfunction(ply.GetNetVar) then return ply:GetNetVar("VehiclePlates") end
    if isfunction(ply.GetNWVar) then return ply:GetNWVar("VehiclePlates") end
    if isfunction(ply.GetNW2Var) then return ply:GetNW2Var("VehiclePlates") end
    local str = ply:GetNWString("VehiclePlates","")
    if str~="" then return util.JSONToTable(str) end
    return nil
end


local function FindPlatePos(ent, isBack)
    if not IsValid(ent) then return end
    local model = ent:GetModel()
    local custom = OFFSETS_DATA[model] and (isBack and OFFSETS_DATA[model].b or OFFSETS_DATA[model].f) or {d=0, h=0, s=0}

    local mins, maxs = ent:OBBMins(), ent:OBBMaxs()
    local center = ent:OBBCenter()

    local isXForward = (maxs.x - mins.x) > (maxs.y - mins.y)
    
    local localPos = Vector(0, 0, 0)
    local localAng = Angle(0, 0, 0)

    if isXForward then
        localPos.x = isBack and mins.x or maxs.x
        localPos.x = localPos.x + (isBack and -custom.d or custom.d)
        localPos.y = center.y - custom.s 
        localPos.z = mins.z + (maxs.z - mins.z) * 0.3 + custom.h


        if isBack then
            localAng = Angle(0, -90, 90)
        else
            localAng = Angle(0, 90, 90)
        end
    else
        localPos.y = isBack and mins.y or maxs.y
        localPos.y = localPos.y + (isBack and -custom.d or custom.d)
        localPos.x = center.x + custom.s
        localPos.z = mins.z + (maxs.z - mins.z) * 0.3 + custom.h

        if isBack then
            localAng = Angle(0, 0, 90)
        else
            localAng = Angle(0, 180, 90)
        end
    end

    local push = isBack and -0.3 or 0.3
    if isXForward then localPos.x = localPos.x + push else localPos.y = localPos.y + push end

    -- наклон номера по кузову: p > 0 — верх номера заваливается внутрь машины
    local p = tonumber(custom.p)
    if p and p ~= 0 then localAng:RotateAroundAxis(localAng:Forward(), -p) end

    return { p = localPos, a = localAng }
end

local function RenderPlatesForVehicle(veh)
    -- владелец может прийти не сущностью (эвакуатор пишет номер игрока числом) — проверяем тип
    local function ply(v) return (isentity(v) and IsValid(v) and v:IsPlayer()) and v or nil end
    local owner = ply(veh:GetNWEntity("RCD_Owner"))
    if not owner and isfunction(veh.CPPIGetOwner) then owner = ply(veh:CPPIGetOwner()) end
    if not owner then owner = ply(veh:GetNWEntity("owner")) end

    local data
    if IsValid(owner) then
        local plates = GetVehiclePlatesData(owner)
        local rcdID = veh:GetNWInt("RCDVehicleId", -1)
        data = plates and plates[rcdID]
    end
    -- тестовый режим: на всех машинах без номера (в т.ч. заспавненных из Q-меню) — номер TEST
    if not data and (RCD_PLATE_TEST_ENABLED or GetGlobalBool("rcd_plate_test", false)) then
        data = { type = "TEST", text = "TEST", region = "00" }
    end

    if not data then return end
    
    local pType = string.upper(data.type or "RU")
    local width, left_w = CalcPlateWidth(pType, data)
    local real_w = width * PLATE_SCALE
    local real_h = PLATE_H * PLATE_SCALE
    local bgColor = (pType == "DIPLOMAT") and COLOR_DIP_BG or COLOR_BG

    local eIdx = veh:EntIndex()
    if not PLATE_CACHE[eIdx] then
        PLATE_CACHE[eIdx] = { f = FindPlatePos(veh, false), b = FindPlatePos(veh, true) }
    end
    
    local c = PLATE_CACHE[eIdx]
    local spots = { c.f, c.b }
    
    for _, cfg in ipairs(spots) do
        if not cfg or not cfg.p then continue end

        local pos = veh:LocalToWorld(cfg.p)
        local ang = veh:LocalToWorldAngles(cfg.a)
        
        local drawPos = pos - ang:Forward() * (real_w / 2) - ang:Right() * (real_h / 2)
        
        cam.Start3D2D(drawPos, ang, PLATE_SCALE)
            DrawPlateBase(width, PLATE_H, owner, bgColor)
            if RenderStyles[pType] then
                RenderStyles[pType](data, width, left_w)
            else
                RenderStyles["RU"](data, width, left_w)
            end
        cam.End3D2D()
    end
end

hook.Add("PostDrawTranslucentRenderables","RCD_Plates_Draw",function()
    local lp = LocalPlayer()
    local lpPos = lp:GetPos()
    for _,veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
        if veh:GetPos():DistToSqr(lpPos) > RENDER_DIST_SQR then continue end
        RenderPlatesForVehicle(veh)
    end
end)

hook.Add("EntityRemoved","RCD_Plates_GC",function(ent)
    if IsValid(ent) then PLATE_CACHE[ent:EntIndex()]=nil end
end)

concommand.Add("plate_edit", function()
    if not LocalPlayer():IsAdmin() then return end
    local veh = LocalPlayer():GetEyeTrace().Entity
    if not IsValid(veh) or not veh:IsVehicle() then
        chat.AddText(Color(255, 50, 50), "[RCD] Наведи прицел на машину!")
        return
    end
    local model = veh:GetModel()
    OFFSETS_DATA[model] = OFFSETS_DATA[model] or { f = { d = 0, h = 0, s = 0 }, b = { d = 0, h = 0, s = 0 } }

    local frame = vgui.Create("DFrame")
    frame:SetSize(600, 500) 
    frame:SetTitle("Редактор: " .. string.GetFileFromFilename(model))
    frame:Center()
    frame:MakePopup()
    frame:SetKeyboardInputEnabled(false)
    frame:SetMouseInputEnabled(true)

    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    scroll:DockMargin(5, 4, 5, 5)

    local function AddGroup(title, data)
        local lbl = scroll:Add("DLabel")
        lbl:SetText(title)
        lbl:SetFont("DermaDefaultBold")
        lbl:Dock(TOP)
        lbl:SetTextColor(Color(255, 200, 0))
        lbl:DockMargin(10, 12, 10, 6)

        local function AddSlider(text, key, min, max)
            local s = scroll:Add("DNumSlider")
            s:Dock(TOP)
            s:SetText(text)
            s:SetMinMax(min, max)
            s:SetDecimals(1)
            s:SetValue(data[key] or 0)
            s:DockMargin(5, 0, 5, 0)
            

            s:SetTall(35) 
            s.Label:SetWide(100)

            s.OnValueChanged = function(_, val)
                data[key] = val
                PLATE_CACHE[veh:EntIndex()] = nil
            end
        end

        AddSlider("Глубина", "d", -100, 100)
        AddSlider("Высота", "h", -100, 100)
        AddSlider("Смещение", "s", -100, 100)
    end

    AddGroup("— ПЕРЕДНИЙ НОМЕР —", OFFSETS_DATA[model].f)
    local sep = scroll:Add("DPanel")
    sep:SetTall(1)
    sep:Dock(TOP)
    sep:DockMargin(10, 10, 10, 10)
    sep.Paint = function(self, w, h)
        surface.SetDrawColor(90, 90, 90)
        surface.DrawRect(0, 0, w, h)
    end
    AddGroup("— ЗАДНИЙ НОМЕР —", OFFSETS_DATA[model].b)

    local save = vgui.Create("DButton", frame)
    save:Dock(BOTTOM)
    save:SetTall(42)
    save:SetText("СОХРАНИТЬ")
    save.DoClick = function()
        net.Start("RCD_Plates_SaveOffsets")
        net.WriteString(model)
        net.WriteTable(OFFSETS_DATA[model])
        net.SendToServer()
        frame:Close()
        chat.AddText(Color(50, 255, 50), "[RCD] Сохранено")
    end
end)

concommand.Add("plate_testmode", function(ply)
    if not IsValid(ply) or not isfunction(ply.IsRoot) or not ply:IsRoot() then 
        return 
    end

    RCD_PLATE_TEST_ENABLED = not RCD_PLATE_TEST_ENABLED
end)
