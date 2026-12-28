--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/autorun/client/dex_ragdoll_drag_client.lua <
    > Callstack:  <
]]

local playerRagdolls = {}

local function Scale(size)
    return math.ceil(size * (ScrH() / 1080))
end

local drag_color_main = Color(180, 0, 0, 255)

local function CreateDragFonts()
    surface.CreateFont("dex_DragMain", {
        font = "Arial",
        size = Scale(32),
        weight = 700,
        antialias = true,
        shadow = true
    })
end

CreateDragFonts()

local lastScrH = ScrH()
local function CheckResolutionChange()
    if ScrH() ~= lastScrH then
        lastScrH = ScrH()
        CreateDragFonts()
    end
end

net.Receive("dex_RagdollDragSync", function()
    playerRagdolls = {}

    local count = net.ReadUInt(12)
    for i = 1, count do
        local ragdollIndex = net.ReadUInt(16)
        local ownerIndex   = net.ReadUInt(16)
        local ownerName    = net.ReadString()

        playerRagdolls[ragdollIndex] = {
            owner = ownerIndex,
            ownerName = ownerName
        }
    end
end)

local function IsPlayerRagdoll(ent)
    if not IsValid(ent) or ent:GetClass() ~= "prop_ragdoll" then
        return false, nil
    end
    
    local ragdollInfo = playerRagdolls[ent:EntIndex()]
    if ragdollInfo then
        local owner = Entity(ragdollInfo.owner)
        return true, owner
    end
    
    return false, nil
end

hook.Add("HUDPaint", "dex_RagdollDragHUD", function()
    CheckResolutionChange()
    
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local tr = ply:GetEyeTrace()
    local ent = tr.Entity

    if not tr.Hit or not IsValid(ent) or ent:GetClass() ~= "prop_ragdoll" then return end
    if ply:GetPos():DistToSqr(ent:GetPos()) > 150 * 150 then return end

    local isPlayerRagdoll, owner = IsPlayerRagdoll(ent)
    if not isPlayerRagdoll then return end

    if not DEX_UI then return end
    DEX_UI.KeyHint("E", DEX_LANG.Get("drag_body"), ScrW() / 2, ScrH() * 0.8)
end)
