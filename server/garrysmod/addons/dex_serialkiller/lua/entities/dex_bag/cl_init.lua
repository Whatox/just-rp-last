--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/dex_serialkiller/lua/entities/dex_bag/cl_init.lua <
    > Callstack:  <
]]

include("shared.lua")

surface.CreateFont("dex_AssassinText", {
    font = "Impact",
    size = 32,
    weight = 500,
    antialias = true,
    additive = false
})

surface.CreateFont("dex_AssassinTimer", {
    font = "Impact",
    size = 64,
    weight = 500,
    antialias = true,
    additive = false
})

local colorDarkRed     = Color(40, 0, 0, 200)
local colorMidRed      = Color(80, 0, 0, 30)
local colorLightRed    = Color(120, 0, 0, 50)
local colorBrightRed   = Color(255, 50, 50)
local colorGrayText    = Color(200, 200, 200)

net.Receive("dex_bag_removetime", function()
    local ent = net.ReadEntity()
    local removetime = net.ReadFloat()

    if not IsValid(ent) then return end
    ent.RemoveTime = removetime
end)

function ENT:Draw()
    self:DrawModel()

    local removeTime = self.RemoveTime or 0
    if removeTime > 0 then
        local timeleft = math.max(0, removeTime - CurTime())
        local pos = self:GetPos() + Vector(10, 0, 20)
        local ang = EyeAngles()
        ang.p = 0
        ang.r = 0
        ang.y = ang.y - 90

        local scale = 1
        if timeleft < 5 then
            scale = 1 + (math.sin(CurTime() * 10) * 0.1)
        end

        local secondsText = DEX_LANG.Get("seconds") or "seconds"

        surface.SetFont("Dex.P20")
        local textW, textH = surface.GetTextSize(secondsText)

        local baseW = math.max(100, textW + 40)
        local baseH = 80

        cam.Start3D2D(pos, Angle(0, ang.y, 90), 0.15 * scale)
            local C = DEX_UI and DEX_UI.Col
            if C then
                draw.RoundedBox(14, -baseW / 2, -baseH / 2, baseW, baseH, C.Bg)
                draw.RoundedBox(3, -baseW / 2 + 14, -baseH / 2 + 16, 5, baseH - 32, C.Accent)
                draw.SimpleText(string.format("%.1f", timeleft), "Dex.P32", 6, -12, timeleft < 5 and C.AccentHi or C.White, 1, 1)
                draw.SimpleText(secondsText, "Dex.P18", 6, 22, C.Dim, 1, 1)
            end        cam.End3D2D()
    end
end

