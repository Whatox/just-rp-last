--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/entities/dex_box/cl_init.lua <
    > Callstack:  <
]]

include("shared.lua")

local bgMaterial = Material("vgui/background.png", "noclamp smooth")

local DexBoxMovement = {}
DexBoxMovement.IsLocked = false

function DexBoxMovement.Lock()
    DexBoxMovement.IsLocked = true
end

function DexBoxMovement.Unlock()
    DexBoxMovement.IsLocked = false
end

function DexBoxMovement.IsPlayerLocked()
    return DexBoxMovement.IsLocked
end

hook.Add("CreateMove", "DexBox_BlockMovement", function(cmd)
    if not DexBoxMovement.IsLocked then return end
    
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    
    cmd:SetForwardMove(0)
    cmd:SetSideMove(0)
    cmd:SetUpMove(0)
end)

hook.Add("InputMouseApply", "DexBox_BlockMouse", function(cmd, x, y, angle)
    if not DexBoxMovement.IsLocked then return end
    
    cmd:SetMouseX(0)
    cmd:SetMouseY(0)
    
    return true
end)

hook.Add("PlayerBindPress", "DexBox_BlockBinds", function(ply, bind, pressed)
    if not DexBoxMovement.IsLocked then return end
    if ply ~= LocalPlayer() then return end
    
    local allowedBinds = {
        "+use",       
        "+reload",    
        "+moveleft",   
        "+moveright", 
    }
    
    for _, allowedBind in ipairs(allowedBinds) do
        if string.find(bind, allowedBind) then
            return false 
        end
    end
    
    return true
end)

local DexterMod = DexterMod or {}
DexterMod.MoveView = nil

function DexterMod.SetView(vPosition, aAngle, bPreventAnimation, bShouldUseLastView, eLinkedEntity, fTransitionTime)
    LocalPlayer():DrawViewModel(false)
    
    DexBoxMovement.Lock()
    
    LocalPlayer().IsFocused = true
    
    local oldView = DexterMod.MoveView or {
        position = LocalPlayer():EyePos(),
        angle = LocalPlayer():EyeAngles()
    }
    
    if DexterMod.PlayAmbiantSound then
        DexterMod.PlayAmbiantSound()
    end
    
    DexterMod.MoveView = {
        startTime = CurTime(),
        position = vPosition,
        angle = aAngle,
        shouldAnimate = not bPreventAnimation,
        shouldLastView = bShouldUseLastView and oldView,
        linkedEntity = eLinkedEntity,
        transitionTime = fTransitionTime or 2.0,
        startPosition = oldView.position,
        startAngle = oldView.angle
    }
    
    hook.Run("DexterMod:OnViewChanged")
end

function DexterMod.ClearView()
    DexterMod.MoveView = nil
    LocalPlayer():DrawViewModel(true)
    LocalPlayer().IsFocused = false
    
    DexBoxMovement.Unlock()
end

hook.Add("CalcView", "DexterMod_CameraView", function(ply, pos, angles, fov)
    if not DexterMod.MoveView then return end
    
    local view = DexterMod.MoveView
    local targetPos = view.position
    local targetAngle = view.angle
    
    if view.shouldAnimate then
        local animTime = math.min((CurTime() - view.startTime) / view.transitionTime, 1)
        local ease = math.sin(animTime * math.pi * 0.5)
        
        targetPos = LerpVector(ease, view.startPosition, view.position)
        targetAngle = LerpAngle(ease, view.startAngle, view.angle)
    end
    
    return {
        origin = targetPos,
        angles = targetAngle,
        fov = fov,
        drawviewer = true
    }
end)

local currentBox = nil
local currentGlassList = {}
local selectedIndex = 1
local isViewingBox = false
local cameraTransitionComplete = false
local cameraStartTime = 0

local glowObjects = {}

local color_main_bg = Color(20, 20, 25, 200)
local color_text_white = Color(255, 255, 255, 255)
local color_text_selected = Color(200, 60, 60, 255)
local color_shadow = Color(0, 0, 0, 150)
local color_glow = Color(171, 43, 42)
local COLOR_GREEN = Color(120, 255, 120)
local COLOR_RED = Color(255, 120, 120)
local COLOR_ORANGE = Color(200, 60, 60)
local color_glow_background = Color(200, 60, 60, 100)
local color_glow_outline = Color(255, 60, 60)
local color_glow_halo_secondary = Color(255, 255, 255, 200)

local function Scale(size)
    return math.ceil(size * (ScrH() / 1080))
end

local function CreateFonts()
    surface.CreateFont("dex_box_hud_title", {
        font = "Roboto",
        size = Scale(24),
        weight = 800,
        antialias = true,
        shadow = true
    })

    surface.CreateFont("dex_box_hud_item", {
        font = "Roboto",
        size = Scale(18),
        weight = 600,
        antialias = true,
        shadow = true
    })

    surface.CreateFont("dex_box_hud_controls", {
        font = "Roboto",
        size = Scale(16),
        weight = 500,
        antialias = true,
        shadow = true
    })
end

CreateFonts()

hook.Add("OnScreenSizeChanged", "dex_box_font_refresh", function()
    CreateFonts()
end)

local function DrawTextShadow(text, font, x, y, color, xAlign, yAlign, shadowOffset)
    shadowOffset = shadowOffset or 2
    
    draw.SimpleText(text, font, x + shadowOffset, y + shadowOffset, color_shadow, xAlign, yAlign)
    draw.SimpleText(text, font, x, y, color, xAlign, yAlign)
end

local function DrawGlassSelectionHUD()
    if not isViewingBox or not IsValid(currentBox) or not cameraTransitionComplete then return end
    if #currentGlassList == 0 then return end
    local U, C, S = DEX_UI, DEX_UI.Col, DEX_UI.S

    local maxVisibleItems = 7
    local rowH = S(36)
    local rows = math.min(#currentGlassList, maxVisibleItems)
    local panelW = S(380)
    local panelH = S(64) + rows * (rowH + S(6)) + S(12)
    local x, y = ScrW() - panelW - S(30), S(30)

    U.Panel(x, y, panelW, panelH, S(14))
    U.Box(S(4), x + S(20), y + S(20), S(4), S(24), C.Accent)
    draw.SimpleText(DEX_LANG.Get("box_hud_name"), "Dex.B20", x + S(34), y + S(32), C.White, 0, 1)
    draw.SimpleText(string.format("%d/%d", selectedIndex, #currentGlassList), "Dex.F16", x + panelW - S(20), y + S(32), C.Dim, 2, 1)

    local startIndex = math.max(1, selectedIndex - math.floor(maxVisibleItems / 2))
    local endIndex = math.min(#currentGlassList, startIndex + maxVisibleItems - 1)
    startIndex = math.max(1, endIndex - maxVisibleItems + 1)
    local ry = y + S(64)
    for i = startIndex, endIndex do
        local sel = i == selectedIndex
        U.Box(S(8), x + S(14), ry, panelW - S(28), rowH, sel and C.Accent or C.Bg2)
        draw.SimpleText(i .. ".", "Dex.B16", x + S(28), ry + rowH / 2, sel and C.White or C.Dim, 0, 1)
        draw.SimpleText(currentGlassList[i], "Dex.F16", x + S(56), ry + rowH / 2, C.White, 0, 1)
        ry = ry + rowH + S(6)
    end

    -- управление — внизу по центру, как подсказки HUD
    local hy = ScrH() - S(130)
    local spacing = S(42)
    U.KeyHint("A / D", DEX_LANG.Get("box_navigate"), ScrW() / 2, hy)
    U.KeyHint("E", DEX_LANG.Get("box_drop"), ScrW() / 2, hy + spacing)
    U.KeyHint("R", DEX_LANG.Get("box_exit"), ScrW() / 2, hy + spacing * 2, false)
end
local function CheckCameraTransition()
    if not isViewingBox or not DexterMod.MoveView then return end
    
    local view = DexterMod.MoveView
    if not view.shouldAnimate then 
        cameraTransitionComplete = true
        return 
    end
    
    local animTime = (CurTime() - view.startTime) / view.transitionTime
    if animTime >= 1.0 and not cameraTransitionComplete then
        cameraTransitionComplete = true
        
        net.Start("dex_box_camera_transition_complete")
            net.WriteEntity(currentBox)
        net.SendToServer()
        
        surface.PlaySound("ui/buttonclick.wav")
    end
end

hook.Add("PreDrawHalos", "dex_box_glass_glow", function()
    if not isViewingBox or not IsValid(currentBox) or not cameraTransitionComplete then 
        glowObjects = {}
        return 
    end
    
    glowObjects = {}
    
    local nearbyEnts = ents.FindInSphere(currentBox:GetPos(), 50)
    local glassVisuals = {}
    
    for _, ent in ipairs(nearbyEnts) do
        if IsValid(ent) and ent:GetClass() == "prop_dynamic" and 
           ent:GetModel() == "models/blood/glass.mdl" and 
           ent:GetParent() == currentBox then
            table.insert(glassVisuals, ent)
        end
    end
    
    table.sort(glassVisuals, function(a, b)
        local posA = currentBox:WorldToLocal(a:GetPos())
        local posB = currentBox:WorldToLocal(b:GetPos())
        return posA.x < posB.x
    end)
    
    if glassVisuals[selectedIndex] and IsValid(glassVisuals[selectedIndex]) then
        table.insert(glowObjects, glassVisuals[selectedIndex])
    end
        
    if #glowObjects == 0 then return end
    
    local pulse = (math.sin(CurTime() * 1.5) + 1) * 0.5
    pulse = math.pow(pulse, 0.5)
    local r = color_glow.r * (0.3 + pulse * 0.7)
    local g = color_glow.g * (0.3 + pulse * 0.7) 
    local b = color_glow.b * (0.3 + pulse * 0.7)
    
    halo.Add(glowObjects, Color(r, g, b, 255), 3, 3, 15, true, true)
    halo.Add(glowObjects, Color(r * 0.7, g * 0.7, b * 0.7, 200), 5, 5, 8, true, true)
end)

hook.Add("RenderScreenspaceEffects", "dex_box_glow_effect", function()
    if not isViewingBox or not glowObjects or #glowObjects == 0 or not cameraTransitionComplete then return end
    
    DrawBloom(
        0.8,
        1.2,
        2, 2,
        2,
        1,
        1, 0.3, 0.3
    )
end)

hook.Add("HUDPaint", "dex_box_camera_hud", function()
    DrawGlassSelectionHUD()
end)

hook.Add("Think", "dex_box_camera_transition", function()
    CheckCameraTransition()
end)

hook.Add("KeyPress", "dex_box_camera_controls", function(ply, key)
    if not isViewingBox or not IsValid(currentBox) or not cameraTransitionComplete then return end
    if ply ~= LocalPlayer() then return end

    if key == IN_MOVELEFT then
        net.Start("dex_box_select_glass")
            net.WriteEntity(currentBox)
            net.WriteInt(-1, 8)
        net.SendToServer()
        surface.PlaySound("ui/buttonrollover.wav")
        
    elseif key == IN_MOVERIGHT then
        net.Start("dex_box_select_glass")
            net.WriteEntity(currentBox)
            net.WriteInt(1, 8)
        net.SendToServer()
        surface.PlaySound("ui/buttonrollover.wav")
        
    elseif key == IN_RELOAD then
        net.Start("dex_box_close")
            net.WriteEntity(currentBox)
        net.SendToServer()
        surface.PlaySound("ui/buttonclick.wav")
    end
end)

hook.Add("KeyRelease", "dex_box_camera_use", function(ply, key)
    if not isViewingBox or not IsValid(currentBox) or not cameraTransitionComplete then return end
    if ply ~= LocalPlayer() then return end
    if key ~= IN_USE then return end
    
    net.Start("dex_box_drop")
        net.WriteEntity(currentBox)
    net.SendToServer()
    surface.PlaySound("ui/buttonclickrelease.wav")
end)

net.Receive("dex_box_camera_start", function()
    local box = net.ReadEntity()
    local glassCount = net.ReadUInt(8)
    local glasses = {}
    
    for i = 1, glassCount do
        table.insert(glasses, net.ReadString())
    end
    
    selectedIndex = net.ReadUInt(8)
    
    if not IsValid(box) then return end
    
    currentBox = box
    currentGlassList = glasses
    isViewingBox = true
    cameraTransitionComplete = false
    cameraStartTime = CurTime()
    
    local cameraPos = box:LocalToWorld(Vector(10, 10, 10))
    local cameraAngle = box:LocalToWorldAngles(Angle(20, 225, 0))
    
    DexterMod.SetView(cameraPos, cameraAngle, false, true, box, 2.5)
    
    surface.PlaySound("ui/buttonclick.wav")
end)

net.Receive("dex_box_camera_end", function()
    local box = net.ReadEntity()
    
    isViewingBox = false
    currentBox = nil
    currentGlassList = {}
    selectedIndex = 1
    glowObjects = {}
    cameraStartTime = 0
    cameraTransitionComplete = false
    
    DexterMod.ClearView()
    
    surface.PlaySound("ui/buttonclickrelease.wav")
end)

net.Receive("dex_box_select_glass", function()
    local box = net.ReadEntity()
    selectedIndex = net.ReadUInt(8)
    local glassName = net.ReadString()
    
    if not cameraTransitionComplete then return end
        
    surface.PlaySound("ui/buttonrollover.wav")
end)

net.Receive("dex_box_notify", function()
    local notifyType = net.ReadUInt(8)
    DEX_UI.Notify(notifyType, net.ReadString())
end)

function ENT:Draw()
    self:DrawModel()
end

hook.Add("Think", "dex_box_visual_update", function()
    if not isViewingBox or not IsValid(currentBox) then return end
    
    for i, visual in ipairs(currentBox.VisualGlass or {}) do
        if IsValid(visual) then
            if not visual.BaseOffset then
                visual.BaseOffset = Vector(-4.6 + (i-1) * 0.2, 0.5, 0.5)
            end
            if not visual.LiftHeight then
                visual.LiftHeight = 2
            end
            if not visual.GlassIndex then
                visual.GlassIndex = i
            end
        end
    end
end)
