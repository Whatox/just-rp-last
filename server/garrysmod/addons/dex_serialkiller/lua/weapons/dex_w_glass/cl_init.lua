--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/weapons/dex_w_glass/cl_init.lua <
    > Callstack:  <
]]

include('shared.lua')

local DEX_PRIMARY_COLOR = Color(255, 70, 70, 255)
local DEX_SECONDARY_COLOR = Color(255, 120, 120, 200)
local DEX_BACKGROUND_COLOR = Color(20, 20, 20, 180)
local DEX_ACCENT_COLOR = Color(255, 255, 255, 220)
local DEX_SHADOW_COLOR = Color(0, 0, 0, 100)
local DEX_BORDER_COLOR = Color(255, 70, 70, 100)

local bgMaterial = Material("vgui/background.png", "noclamp smooth")

local hudAlpha = 0
local bloodCountAnim = 0
local selectorAnim = 0
local pulseAnim = 0
local lastSelected = 1
local lastStored = 0
-- ADICIONADO: Flag para controlar quando resetar a animação
local forceUpdateCount = false

local function Scale(size)
    return math.ceil(size * (ScrH() / 1080))
end

local function CreateDexFonts()
    surface.CreateFont("DexMainFont", {
        font = "Roboto",
        size = Scale(28),
        weight = 600,
        antialias = true,
        extended = true
    })
    
    surface.CreateFont("DexCounterFont", {
        font = "Roboto",
        size = Scale(24),
        weight = 500,
        antialias = true,
        extended = true
    })
    
    surface.CreateFont("DexSelectorFont", {
        font = "Roboto",
        size = Scale(20),
        weight = 400,
        antialias = true,
        extended = true
    })
    
    surface.CreateFont("DexIconFont", {
        font = "Marlett",
        size = Scale(32),
        weight = 400,
        antialias = true
    })
end

CreateDexFonts()

hook.Add("OnScreenSizeChanged", "DEX_RecreateFonts", CreateDexFonts)

local function DrawRoundedBox(x, y, w, h, radius, color)
    draw.RoundedBox(radius, x, y, w, h, color)
end

local function DrawMaterial(material, x, y, w, h, color)
    surface.SetDrawColor(color.r, color.g, color.b, color.a)
    surface.SetMaterial(material)
    surface.DrawTexturedRect(x, y, w, h)
end

net.Receive("dex_no_blood", function()
    DEX_UI.Notify(1, DEX_LANG.Get("no_blood"))
end)

net.Receive("dex_glass_update_names", function()
    local ply = LocalPlayer()
    local wep = ply:GetActiveWeapon()

    if not IsValid(wep) or wep:GetClass() ~= "dex_w_glass" then return end

    local newStored = net.ReadUInt(8)
    local newSelected = net.ReadUInt(8)
    local newName = net.ReadString()
    
    if GetConVar("developer"):GetInt() > 0 then
        print("DEX DEBUG: Received - Stored:", newStored, "Selected:", newSelected, "Name:", newName)
    end
    
    -- CORREÇÃO: Força atualização da animação quando os dados mudam
    if lastStored ~= newStored then
        forceUpdateCount = true
        if GetConVar("developer"):GetInt() > 0 then
            print("DEX DEBUG: Blood count changed from", lastStored, "to", newStored)
        end
    end
    
    wep.GlassData = {
        stored = newStored,
        selected = newSelected,
        currentName = newName,
    }
    
    lastSelected = newSelected
    lastStored = newStored
end)

function SWEP:DrawHUD()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) or wep:GetClass() ~= "dex_w_glass" then return end

    local data = wep.GlassData or {}
    local name = data.currentName or DEX_LANG.Get("nobody")
    local count = data.stored or 0
    local selectedIndex = data.selected or 1
    
    -- CORREÇÃO: Verifica mudanças e força atualização quando necessário
    if count ~= lastStored or selectedIndex ~= lastSelected or forceUpdateCount then
        if GetConVar("developer"):GetInt() > 0 then
            print("DEX DEBUG: HUD Update - Count:", count, "Selected:", selectedIndex, "Force Update:", forceUpdateCount)
        end
        
        -- Se houve mudança forçada, reseta a animação para o valor correto
        if forceUpdateCount then
            bloodCountAnim = count
            forceUpdateCount = false
        end
        
        lastStored = count
        lastSelected = selectedIndex
    end
    
    local frameTime = FrameTime()
    local targetAlpha = (count > 0) and 255 or 100
    hudAlpha = Lerp(frameTime * 5, hudAlpha, targetAlpha)
    
    -- CORREÇÃO: Lerp mais rápido e com verificação de proximidade
    local lerpSpeed = 12 -- Aumentado de 8 para 12
    bloodCountAnim = Lerp(frameTime * lerpSpeed, bloodCountAnim, count)
    
    -- Se a diferença for muito pequena, força o valor exato
    if math.abs(bloodCountAnim - count) < 0.1 then
        bloodCountAnim = count
    end
    
    selectorAnim = Lerp(frameTime * 6, selectorAnim, selectedIndex)
    pulseAnim = math.sin(CurTime() * 3) * 0.3 + 0.7

    local U, C, S = DEX_UI, DEX_UI.Col, DEX_UI.S
    local a = hudAlpha / 255
    local w = S(300)
    local h = count > 1 and S(132) or S(96)
    local x, y = S(30), ScrH() * 0.4
    surface.SetAlphaMultiplier(a)
    U.Panel(x, y, w, h, S(12))
    U.Box(S(4), x + S(18), y + S(18), S(4), S(22), C.Accent)
    draw.SimpleText(DEX_LANG.Get("glass_printname"), "Dex.F14", x + S(30), y + S(22), C.Dim, 0, 1)
    draw.SimpleText(name, "Dex.B20", x + S(30), y + S(42), C.White, 0, 1)

    local displayCount = (math.abs(bloodCountAnim - count) < 0.1) and count or math.ceil(bloodCountAnim)
    draw.SimpleText(DEX_LANG.Get("blood") .. displayCount, "Dex.F16", x + S(18), y + S(74), C.AccentHi, 0, 1)

    if count > 1 then
        local dx = x + S(18)
        for i = 1, count do
            local isSel = i == selectedIndex
            local dw = isSel and S(22) or S(8)
            U.Box(S(3), dx, y + S(94), dw, S(6), isSel and C.Accent or C.Dim2)
            dx = dx + dw + S(6)
        end
        draw.SimpleText(DEX_LANG.Get("instructglass"), "Dex.F14", x + S(18), y + S(116), C.Dim, 0, 1)
    end
    surface.SetAlphaMultiplier(1)
end
