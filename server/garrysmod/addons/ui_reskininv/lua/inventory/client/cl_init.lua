enc = enc or {}
enc.clrs = enc.clrs or {}
enc.clrs.inbg1 = enc.clrs.inbg1 or Color(22, 22, 22, 220)
enc.clrs.areaslot = enc.clrs.areaslot or Color(34, 34, 36, 210)
enc.clrs.outline = enc.clrs.outline or Color(255, 255, 255, 22)
enc.clrs.whiteaa = enc.clrs.whiteaa or Color(255, 255, 255, 35)
-- "addons\\ui_reskininv\\lua\\inventory\\client\\cl_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local RNDX = include("autorun/client/rndx.lua")

local surface = surface
local vgui = vgui
local draw = draw
local input = input
local enc = enc
local IsValid = IsValid
local Color = Color
local Material = Material
local gui = gui
local hook = hook
local net = net
local LocalPlayer = LocalPlayer
local ScrW = ScrW
local ipairs = ipairs
local Vector = Vector
local Angle = Angle
local ClientsideModel = ClientsideModel

local surface_SetDrawColor = surface.SetDrawColor
local surface_SetMaterial = surface.SetMaterial
local surface_DrawTexturedRect = surface.DrawTexturedRect
local surface_CreateFont = surface.CreateFont

local matCap = Material("cloud/cmenu/cap.png", 'smooth mips')
local matMask = Material("cloud/cmenu/mask.png", 'smooth mips')
local matBackpack = Material("cloud/cmenu/backpack.png", 'smooth mips')
local matWatch = Material("cloud/cmenu/watch.png", 'smooth mips')
local matList = Material("cloud/cmenu/list.png", "mips smooth")
local matClothes = Material("cloud/cmenu/clothes.png", "mips smooth")
local matChar = Material("cloud/cmenu/character.png", "mips smooth")

local clr_white = Color(255, 255, 255)
local angle_zero = Angle(0, 0, 0)
local angle_wheel = Angle(0, 180, 0)

surface_CreateFont('MB_12',{
    font = 'Montserrat Bold',
    weight = 500,
    size = enc.h(14),
    extended = true,
})

local function LerpColor( fr, cstart, cend )
    return Color( 
        cstart.r + (cend.r - cstart.r) * fr, 
        cstart.g + (cend.g - cstart.g) * fr, 
        cstart.b + (cend.b - cstart.b) * fr, 
        cstart.a + (cend.a - cstart.a) * fr 
    )
end

local fr, accspanel, invnewpanel
local inv = {}

local tblButs = {
    { title = 'Головной убор', mat = matCap, slot = 1, offset = enc.w(21) },
    { title = 'Маска', mat = matMask, slot = 2, offset = enc.w(339) },
    { title = 'Акссесуар', mat = matWatch, slot = 3, offset = enc.w(21) },
    { title = 'Сумка', mat = matBackpack, slot = 4, offset = enc.w(339) },
}

local function PaintInvPanel(s, w, h)
    RNDX.Draw(6, 0, 0, w, h, nil, RNDX.BLUR)
    RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
    RNDX.Draw(12, enc.w(49), enc.h(34), 1, 11, enc.clrs.whiteaa)
    surface_SetDrawColor(clr_white)
    surface_SetMaterial(matList) 
    surface_DrawTexturedRect(enc.w(23), enc.h(30), enc.w(19), enc.h(19))
end

local function PaintAccessoryInv(s, w, h)
    RNDX.Draw(6, 0, 0, w, h, nil, RNDX.BLUR) 
    RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
    RNDX.Draw(12, enc.w(49), enc.h(34), 1, 11, enc.clrs.whiteaa)
    surface_SetDrawColor(clr_white)
    surface_SetMaterial(matClothes) 
    surface_DrawTexturedRect(enc.w(23), enc.h(30), enc.w(19), enc.h(19))
end

local function PaintNavButton(s, w, h)
    RNDX.Draw(6, 0, 0, w, h, enc.clrs.areaslot)
    RNDX.DrawOutlined(6, 0, 0, w, h, enc.clrs.outline, 1)
end

local function PaintPlPanel(s, w, h)
    RNDX.Draw(6, 0, 0, w, h, nil, RNDX.BLUR)
    RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
    RNDX.Draw(12, enc.w(49), enc.h(34), 1, 11, enc.clrs.whiteaa)
    surface_SetDrawColor(clr_white)
    surface_SetMaterial(matChar) 
    surface_DrawTexturedRect(enc.w(23), enc.h(30), enc.w(19), enc.h(19))
end

local function FrameThink(s)
    if input.IsKeyDown(KEY_ESCAPE) then
        if IsValid(invnewpanel) then invnewpanel:Remove() end
        s:Remove()
        gui.HideGameUI()
    end
end

function enc.inventory(x,y)
    if IsValid(fr) then fr:Remove() end

    fr = vgui.Create('EditablePanel')
    fr:SetSize(enc.w(1300),enc.h(757))
    fr:SetZPos(1000)
    fr:MakePopup()
    fr.page = 1
    fr.Think = FrameThink

    if x then fr:SetX(x) else fr:Center() end
    if y then fr:SetY(y) end

    accspanel = vgui.Create('Panel', fr)
    accspanel:Dock(LEFT)
    accspanel:SetWide(enc.w(850))
    enc.inventoryrefresh()

    local invpanel = vgui.Create('Panel', fr)
    invpanel:Dock(LEFT)
    invpanel:DockMargin(enc.w(10),0,0,0)
    invpanel:SetWide(enc.w(392))
    invpanel.Paint = PaintInvPanel

    local title = vgui.Create('DLabel', invpanel)
    title:Dock(TOP)
    title:DockMargin(enc.w(59),enc.h(29),0,0)
    title:SetText('Предметы')
    title:SetFont('MB_20')
    title:SetTextColor(enc.clrs.white)
    title:SizeToContentsY()

    local slot = vgui.Create('ItemStoreContainer', invpanel)
    slot:Dock(TOP)
    slot:DockMargin(enc.w(23),enc.h(32),0,0)
    slot:SetContainerID( LocalPlayer().InventoryID )
end

function enc.inventoryrefresh()
    if not IsValid(accspanel) then return end
    accspanel:Clear()

    local accessoryinv = vgui.Create('Panel', accspanel)
    accessoryinv:Dock(LEFT)
    accessoryinv:SetWide(enc.w(392))
    accessoryinv.Paint = PaintAccessoryInv

    local title = vgui.Create('DLabel', accessoryinv)
    title:Dock(TOP)
    title:DockMargin(enc.w(59),enc.h(29),0,0)
    title:SetText('Одежда')
    title:SetFont('MB_20')
    title:SetTextColor(enc.clrs.white)
    title:SizeToContentsY()

    local pages = vgui.Create('Panel', accessoryinv)
    local page = fr.page
    pages:Dock(BOTTOM)
    pages:DockMargin(enc.w(23), 0, 0, enc.h(16))
    pages:SetTall(enc.h(32))

    local list 
    local mypageacs 

    local function refreshinvpanel()
        if not IsValid(list) then return end
        list:Clear()

        local startIndex = (page - 1) * 28 + 1 
        local limit = startIndex + 27
        for slotID = startIndex, limit do
            if slotID > 112 then break end
            inv[slotID] = vgui.Create("enc.inv.slot", list)
            inv[slotID]:SetSize(enc.w(80), enc.h(80))
            inv[slotID]:SetSlot(slotID)
        end
    end

    local backPage = vgui.Create('DButton', pages)
    backPage:Dock(LEFT)
    backPage:SetWide(enc.w(32))
    backPage:SetText('<')
    backPage:SetTextColor(enc.clrs.white)
    backPage.Paint = PaintNavButton
    backPage.DoClick = function()
        if page == 1 then return end
        page = page - 1
        refreshinvpanel()
        fr.page = page
        if IsValid(mypageacs) then
            mypageacs:SetText('Страница ' .. page)
            mypageacs:SizeToContents()
        end
    end

    local nextPage = vgui.Create('DButton', pages)
    nextPage:Dock(LEFT)
    nextPage:DockMargin(enc.w(5),0,0,0)
    nextPage:SetWide(enc.w(32))
    nextPage:SetText('>')
    nextPage:SetTextColor(enc.clrs.white)
    nextPage.Paint = PaintNavButton
    nextPage.DoClick = function()
        if page == 4 then return end
        page = page + 1
        refreshinvpanel()
        fr.page = page
        if IsValid(mypageacs) then
            mypageacs:SetText('Страница ' .. page)
            mypageacs:SizeToContents()
        end
    end

    mypageacs = vgui.Create('DLabel', pages)
    mypageacs:Dock(LEFT)
    mypageacs:DockMargin(enc.w(10),0,0,0)
    mypageacs:SetText('Страница ' .. page)
    mypageacs:SetFont('MKfont.16')
    mypageacs:SetTextColor(enc.clrs.white)
    mypageacs:SizeToContents()

    list = vgui.Create('DIconLayout', accessoryinv)
    list:Dock(FILL)
    list:DockMargin(enc.w(23),enc.h(32),enc.w(10),enc.h(60))
    list:SetSpaceX(enc.w(9))
    list:SetSpaceY(enc.h(9))

    refreshinvpanel()

    local plpanel = vgui.Create('Panel', accspanel)
    plpanel:Dock(LEFT)
    plpanel:DockMargin(enc.w(15),0,0,0)
    plpanel:SetWide(enc.w(439))
    plpanel.Paint = PaintPlPanel

    local pltitle = vgui.Create('DLabel', plpanel)
    pltitle:Dock(TOP)
    pltitle:DockMargin(enc.w(59),enc.h(29),0,0)
    pltitle:SetText("Персонаж")
    pltitle:SetFont('MB_20')
    pltitle:SetTextColor(enc.clrs.white)
    pltitle:SizeToContentsY()

    local acsmodelpanel = vgui.Create('AAS:DModel', plpanel)
    acsmodelpanel:Dock(FILL)
    acsmodelpanel:SetFOV(16)
    acsmodelpanel:SetCamPos(Vector(175, -10, 20))
    acsmodelpanel:SetLookAt(Vector(0, 0, 35))
    acsmodelpanel:SetAnimated(true)
    acsmodelpanel.Angles = Angle(0,0,0)

    function acsmodelpanel:LayoutEntity( Entity )
        if not IsValid(Entity) then return end
        if self.bAnimated then self:RunAnimation() end

        if self.Pressed then
            local mx = gui.MouseX()
            self.Angles.y = self.Angles.y - ( self.PressX or mx ) + mx
            self.PressX, self.PressY = gui.MousePos()
        end
        Entity:SetAngles( self.Angles )
    end

    function acsmodelpanel:DragMousePress()
        self.PressX, self.PressY = gui.MousePos()
        self.Pressed = true
    end

    function acsmodelpanel:DragMouseRelease()
        self.Pressed = false
    end

    acsmodelpanel.PostDrawModel = function(s, ent)
        if not s.car or not IsValid(ent) then return end

        if not ent.dop then
            ent.dop = true
            
            if ent.wheels then
                for i=1, #ent.wheels do
                    local w = ent.wheels[i]
                    if IsValid(w) then w:Remove() end
                end
            end
            ent.wheels = {}

            local tbl, Model = GetWheels(s.car)
            if not tbl then return end
            
            local wheelsAngle = s.vehicleData["Members"].CustomWheelAngleOffset or angle_zero
            local spawnOffset = s.vehicleData.SpawnAngleOffset or 0
            local offsetAng = Angle(0, spawnOffset, 0)

            for z = 1, #tbl do
                local wheel = ClientsideModel(Model)
                if not IsValid(wheel) then continue end

                wheel:SetNoDraw(true)
                wheel:SetParent(ent)            
                wheel:SetPos(ent:LocalToWorld(tbl[z]))

                local finalAng = ent:LocalToWorldAngles(wheelsAngle) + (z%2 == 0 and angle_wheel or angle_zero)
                wheel:SetAngles(finalAng + offsetAng)

                ent.wheels[z] = wheel
            end
        end

        if ent.wheels then
            for z = 1, #ent.wheels do
                local wheel = ent.wheels[z]
                if IsValid(wheel) then wheel:DrawModel() end
            end
        end
    end

    local y = enc.h(125)
    local h_offset = enc.h(373)
    for i = 1, #tblButs do
        local v = tblButs[i]
        local acs = vgui.Create('enc.inv.accessory', plpanel)
        acs:SetSize(enc.w(80), enc.h(80))
        acs:SetPos(v.offset ,y)
        acs:SetBackroung(v.mat) 
        acs:SetSlot(v.slot)
        if v.slot % 2 == 0 then y = y + h_offset end
    end
end

function enc.inventoryremove()
    if IsValid(fr) then fr:Remove() end
end

net.Receive('enc.inv.refresh', enc.inventoryrefresh)

local t = false
local function ThinkInvOpen()
    if input.IsKeyDown( KEY_C ) then
        if not t then 
            if not IsValid(fr) and IsValid(enccmenumfr) then
                enc.inventory(enc.w(644), enc.h(140))
            end
            t = true
        end
    else
        if t then
            if IsValid(fr) then fr:Remove() end
            if IsValid(invnewpanel) then invnewpanel:Remove() end
            t = false
        end
    end
end
hook.Add('Think','enc.inv.open', ThinkInvOpen)