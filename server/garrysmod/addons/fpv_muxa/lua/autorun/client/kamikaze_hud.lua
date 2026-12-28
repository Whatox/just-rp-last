--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/autorun/client/kamikaze_hud.lua <
    > Callstack:  <
]]

AddCSLuaFile()

local crosshairMat = Material("vgui/drone_scoped2.vmt")

surface.CreateFont("DroneConsoleFont", {
    font = "Consolas",
    size = 40,
    weight = 800,
    antialias = true,
})

local hudAng = Angle(0, 0, 0)
local smoothing = 12

hook.Add("PostDrawTranslucentRenderables", "KamikazeDrone_HUD", function()
    local ply = LocalPlayer()
    local drone = ply:GetNetVar("kamikaze_")

    if not IsValid(drone) then return end
    if drone ~= ply:GetNetVar("kamikaze_") then return end

    local camPos = EyePos()
    local camAng = EyeAngles()

    local forward = camAng:Forward()
    local right = camAng:Right()
    local up = camAng:Up()

    local distance = 60
    local upOffset = 0
    local rightOffset = 0
    local pos = camPos + forward * distance
    local targetAng = camAng
    targetAng:RotateAroundAxis(targetAng:Right(), 90)
    targetAng:RotateAroundAxis(targetAng:Up(), 270)

    hudAng = LerpAngle(FrameTime() * smoothing, hudAng, targetAng)

    cam.Start3D2D(pos, hudAng, 0.1)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(crosshairMat)
        surface.DrawTexturedRect(-512, -512, 1024, 1024)

        local hintX = -500
        local hintY = 140
        local spacing = 20
        draw.SimpleText("R - ПОДРЫВ", "ChatFont", hintX, hintY + spacing * 1, Color(255, 0, 0, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("ЛКМ - БЫСТРЫЙ ПОДЪЕМ", "ChatFont", hintX, hintY + spacing * 2, Color(255, 0, 0, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("ПКМ - БЫСТРЫЙ СПУСК",   "ChatFont", hintX, hintY + spacing * 3, Color(255, 0, 0, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("WASD - УПРАВЛЕНИЕ",     "ChatFont", hintX, hintY + spacing * 4, Color(255, 0, 0, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
        draw.SimpleText("E - ВЫХОД",              "ChatFont", hintX, hintY + spacing * 5, Color(255, 0, 0, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
    cam.End3D2D()
end)

