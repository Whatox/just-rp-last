


plib.IncludeSH 'shared.lua'

local mat_overhead_icon = Material( 'jmaterials/logo_without_bg.png', 'noclamp smooth' )
local color_gray_trans = Color( 20, 20, 20, 235 )

function ENT:Draw()
	self:DrawModel()
	
	if LocalPlayer():GetPos():DistToSqr( self:GetPos() ) >= CH_CryptoCurrencies.Config.DistanceTo3D2D then
		return
	end
	
	local Ang = self:GetAngles()
	local AngEyes = LocalPlayer():EyeAngles()

	Ang:RotateAroundAxis( Ang:Forward(), 90 )
	Ang:RotateAroundAxis( Ang:Right(), -90 )
	
	cam.Start3D2D( self:GetPos() + self:GetUp() * 85, Angle( 0, AngEyes.y - 90, 90 ), 0.08 )
		draw.RoundedBox( 6, -225, 40, 450, 110, color_gray_trans )

		-- Wallet icon
		surface.SetDrawColor( color_white )
		surface.SetMaterial( mat_overhead_icon )
		surface.DrawTexturedRect( -200, 65, 60, 60 )

		draw.SimpleText( 'Оператор Депо', 'MSB_30', -120, 80, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
		draw.SimpleText( 'Нажми "E", чтобы взаимодействовать', 'MM_20', -120, 110, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
	cam.End3D2D()
end

local box = draw.RoundedBox
local text = draw.SimpleText
local setmat, setcolor, setsize = surface.SetMaterial, surface.SetDrawColor, surface.DrawTexturedRect

local function LerpColor( fr, cstart, cend )
    return Color( Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a, cend.a) )
end

local function ss( w )
    return w * ( ScrW() / 1920 )
end

local addl = ss(5)

local colors = {
    ['white_1'] = Color(255, 255, 255, 5),
    ['white_2'] = Color(255, 255, 255, 1),
    ['white_25'] = Color(255, 255, 255, 25),
    ['black_25'] = Color(0, 0, 0, 150),
    ['black_1'] = Color(0, 0, 0, 75),
    ['white_51'] = Color(255, 255, 255, 80),
    ['main'] = Color(255, 77, 119),
}

local fr
net.Receive('rp.TramMenu', function(_, ply)
    if IsValid(fr) then return end

    local spawned_tram = false
    for _, v in ents.Iterator() do
        if v:GetClass() == 'gmod_trams_tatra_t3' then spawned_tram = true end
    end

	fr = vgui.Create('EditablePanel')
    fr:SetSize(enc.w(550), enc.h(272))
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.2)
    function fr:Paint(w, h)
        box(16, 0, 0, w, h, enc.clrs.inbg)
        text('Заспавнить трамвай', 'MSB_30', ss(29), ss(45), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        box(0, ss(45), ss(90), w - ss(90), ss(1), colors['white_1'])
        text(spawned_tram and 'Вы хотите вернуть трамвай?' or 'Вы хотите заспавнить трамвай за 1500 рублей?', 'MSB_22', ss(29), ss(120), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    function fr:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            fr:AlphaTo(0, 0.2, 0,function()
                fr:Remove()
            end)
            gui.HideGameUI()
        end
    end

    local close = vgui.Create('EditablePanel', fr)
    close:SetSize( ss(90) + addl, ss(26) )
    close:SetPos( fr:GetWide() - ss(29) - ss(90), ss(35) )
    close:SetCursor'hand'
    close:SetZPos(30)

    local _w, rM = ss(38), ss(7)
    close.lerpHover = 0
    close.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime() * 3 or self.lerpHover - FrameTime() * 3, 0, 1)
        box(6,0,0,w,h, LerpColor(self.lerpHover,Color(255,255,255,0),color_white) )
        box(5,w-_w,0,_w,h,color_white)
        text('Выход', 'door::exit', addl, h * .5, LerpColor(self.lerpHover,color_white,color_black), 0, 1)
        text('Esc', 'door::exit', w-rM, h * .5, color_black, 2, 1)
    end
    close.OnMousePressed = function()
        fr:Remove()
    end

    local yees = vgui.Create('EditablePanel', fr)
    yees:SetSize( ss(180), ss(60) )
    yees:SetPos( fr:GetWide() * .5 - ss(90), fr:GetTall() - ss(90) )
    yees:SetCursor'hand'
    yees:SetZPos(30)
    local _w, rM = ss(38), ss(7)
    yees.lerpHover = 0
    yees.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime() * 3 or self.lerpHover - FrameTime() * 3, 0, 1)
        box(6,0,0,w,h, LerpColor(self.lerpHover, colors['white_2'], color_white) )
        text('Продолжить', 'MM_16', w * .5, h * .5, LerpColor(self.lerpHover,color_white,color_black), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    yees.OnMousePressed = function()
        net.Start('rp.SpawnTram')
        net.SendToServer()
    end
end)



