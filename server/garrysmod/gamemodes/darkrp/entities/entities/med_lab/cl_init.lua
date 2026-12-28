-- "gamemodes\\darkrp\\entities\\entities\\med_lab\\cl_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
include('shared.lua')

local RNDX = include("autorun/client/rndx.lua")

if not RNDX then
    RNDX = {}
    RNDX.Draw = function(r,x,y,w,h,col) draw.RoundedBox(r,x,y,w,h,col) end
    RNDX.DrawMaterial = function(rot,x,y,w,h,col,mat) 
        surface.SetDrawColor(col) 
        surface.SetMaterial(mat) 
        surface.DrawTexturedRect(x,y,w,h) 
    end
end

local mat_logo = Material("hud/logo_cloud.png", "noclamp smooth")
local mat_grad = Material("vgui/gradient-l", "noclamp smooth")
local color_bg_overhead = Color(20, 20, 20, 230)
local color_line_overhead = Color(100, 100, 100, 150)
local color_grad_overhead = Color(216, 42, 3, 110)

function ENT:Draw()
    self:DrawModel()

    local dist = LocalPlayer():GetPos():DistToSqr(self:GetPos()) 
    if dist >= 250000 then return end
    
    local AngEyes = LocalPlayer():EyeAngles()
    local Pos = self:GetPos() + self:GetUp() * 60 

    cam.Start3D2D(Pos, Angle(0, AngEyes.y - 90, 90), 0.1)
        RNDX.Draw(8, -350, -100, 700, 120, color_bg_overhead)
        RNDX.DrawMaterial(8, -350, -100, 250, 120, color_grad_overhead, mat_grad)
        
        surface.SetDrawColor(color_bg_overhead)
        draw.NoTexture()
        local triangle = {
            { x = -15, y = 20 },
            { x = 15, y = 20 },
            { x = 0, y = 40 }
        }
        surface.DrawPoly(triangle)

        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat_logo)
        surface.DrawTexturedRect(-368, -73, 260, 65)
        
        surface.SetDrawColor(color_line_overhead)
        surface.DrawRect(-125, -70, 1, 60)

        local price = self.dt and self.dt.price or 0

        draw.SimpleText('Раздатчик ХП', 'MSB_36', -110, -75, color_white, TEXT_ALIGN_LEFT)
        draw.SimpleText('Цена: ' .. price .. ' ₽', 'MSB_28', -110, -35, Color(180, 180, 180), TEXT_ALIGN_LEFT)
    cam.End3D2D()
end