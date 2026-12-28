--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_towtruckdriverjob/lua/ch_tow_truck/client/tow_client.lua <
    > Callstack: addons/system_towtruckdriverjob/lua/autorun/towtruck_driver_initialize.lua:26 <
]]

surface.CreateFont("ArrestFont", {
	font = "Tahoma", 
	size = ScreenScale( 6.5 ), 
	weight = ScreenScale( 250 )
})

surface.CreateFont("Trebuchet20", {
	font = "Trebuchet MS", 
	size = ScreenScale( 7.3 ), 
	weight = ScreenScale( 300 )
})

surface.CreateFont("Trebuchet22", {
	font = "Trebuchet MS", 
	size = ScreenScale( 7.3 ), 
	weight = ScreenScale( 300 )
})

surface.CreateFont("CentralFontLarge", {
	font = "Tahoma", 
	size = ScreenScale( 10 ), 
	weight = ScreenScale( 200 )
})

net.Receive( "TOW_TowTruck_Menu", function()	
   	local function ss( w )
    	return w * ( ScrW() / 1920 )
	end

	local addl, marginBoth = ss(5), ss(37)

	local function LerpColor( fr, cstart, cend )
    	return Color( Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a, cend.a) )
	end     
        
    if IsValid(GUI_Truck_Frame) then return end 
    GUI_Truck_Frame = vgui.Create('EditablePanel')
	GUI_Truck_Frame:SetSize(ScreenScale( 300 ), ScreenScale( 100 ))
	GUI_Truck_Frame:Center()
	GUI_Truck_Frame:MakePopup()
    GUI_Truck_Frame:SetAlpha(0)
    GUI_Truck_Frame:AlphaTo(255,0.2)    
	function GUI_Truck_Frame:Paint(w,h)
		draw.RoundedBox(16,0,0,w,h,enc.clrs.inbg)
	end
	function GUI_Truck_Frame:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            GUI_Truck_Frame:Remove()
            gui.HideGameUI()
        end
    end

	do
    local GUI_Main_Exit = vgui.Create("EditablePanel", GUI_Truck_Frame)
    GUI_Main_Exit:SetSize( ss(90)+addl, ss(26) )
    GUI_Main_Exit:SetPos( GUI_Truck_Frame:GetWide()-ss(29)-ss(90), ss(35) )
    GUI_Main_Exit:SetCursor"hand"
    GUI_Main_Exit:SetZPos(30)

    local _w, rM = ss(38), ss(7)
    GUI_Main_Exit.lerpHover = 0

    GUI_Main_Exit.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)
        draw.RoundedBox(6,0,0,w,h, LerpColor(self.lerpHover,Color(255,255,255,0),color_white) )

        draw.RoundedBox(5,w-_w,0,_w,h,color_white)

        draw.SimpleText("Выход", "door::exit", addl, h*.5, LerpColor(self.lerpHover,color_white,color_black), 0, 1)
        draw.SimpleText("Esc", "door::exit", w-rM, h*.5, color_black, 2, 1)
    end
	GUI_Main_Exit.OnMousePressed = function()
		GUI_Truck_Frame:AlphaTo(0,0.2,0, function()
			GUI_Truck_Frame:Remove()
		end)  
	end
	end
        
    do
		local lbpanel = vgui.Create('Panel',GUI_Truck_Frame)
		lbpanel:Dock(TOP)
		lbpanel:DockMargin(enc.w(41),enc.h(20),0,0)
		lbpanel:SetTall(enc.h(38))

		local title = vgui.Create('DLabel', lbpanel)
		title:Dock(LEFT)
		title:DockMargin(0,0,0,0)
		title:SetText('Начальник сервиса')
		title:SetFont('ba_new_menu_font_title')
		title:SetTextColor(enc.clrs.white)
		title:SizeToContentsX()

		local stitle = vgui.Create('DLabel', GUI_Truck_Frame)
		stitle:Dock(TOP)
		stitle:DockMargin(enc.w(41),enc.h(0),0,0)
		stitle:SetText('Вызов служебной машины')
		stitle:SetFont('ba_new_menu_font_label')
		stitle:SetTextColor(enc.clrs.whitea)
		stitle:SizeToContentsY()
	end   
	
	local VehIcon = vgui.Create( "DModelPanel", GUI_Truck_Frame )
	VehIcon:SetPos( -130, ScreenScale( 30 ) )
	VehIcon:SetSize( ScreenScale( 200 ), ScreenScale( 65 ) )
	VehIcon:SetModel( CH_TowTruck.Config.VehicleModel )
	VehIcon:GetEntity():SetAngles( Angle( -10, -5, 16 ) )
	
	local mn, mx = VehIcon.Entity:GetRenderBounds()
	local size = 0
		
	size = math.max( size, math.abs( mn.x ) + math.abs( mx.x ) )
	size = math.max( size, math.abs( mn.y ) + math.abs( mx.y ) )
	size = math.max( size, math.abs( mn.z ) + math.abs( mx.z ) )
	VehIcon:SetFOV( 55 )
	VehIcon:SetCamPos( Vector( size, size, size ) )
	VehIcon:SetLookAt( (mn + mx) * 0.5 )
	function VehIcon:LayoutEntity( Entity ) return end
	
	
	local VehName = vgui.Create( "DLabel", GUI_Truck_Frame )
	VehName:SetPos( ScreenScale( 190 ), ScreenScale( 25 ) )
	VehName:SetFont( "ba_new_menu_font_title" )
	VehName:SetColor( Color( 255, 255, 255, 255 ) )
	VehName:SetText( "Эвакуатор" )
	VehName:SizeToContents()
			
	local VehDesc = vgui.Create( "DLabel", GUI_Truck_Frame )
	VehDesc:SetPos( ScreenScale( 132.5 ), ScreenScale( 38 ) )
	VehDesc:SetFont( "ba_new_menu_font_label" )
	VehDesc:SetColor( Color( 230, 230, 230, 230 ) )
	VehDesc:SetText( "Как водитель эвакуатора, вы можете вызвать эвакуатор здесь.\nВы можете припарковаться перед автомобилем и использовать\nбуксировочное приспособлениедля прикрепления транспортных\nсредств к крюку эвакуатора." )
	VehDesc:SizeToContents()
        
    local btn_theme = Color(26,26,26)
    local btn_stheme = Color(26,26,26)

    local themeHover = Color(255,255,255)
	local sThemeHover = Color(200,200,200)
	local textHover = Color(0,0,0)   
	
	local VehRetrieveTruck = vgui.Create( "DButton", GUI_Truck_Frame )
	VehRetrieveTruck:SetPos( ScreenScale( 130 ), ScreenScale( 70 ) )
	VehRetrieveTruck:SetSize( ScreenScale( 75 ), ScreenScale( 20 ) )
	VehRetrieveTruck:SetText("")
    VehRetrieveTruck.lerpHover = 0    
    VehRetrieveTruck.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

        draw.RoundedBox(8,0,0,w,h,LerpColor(self.lerpHover,btn_theme,themeHover))

        draw.SimpleText("Получить эвакуатор", "just::mayor::lockdown", 40, h*.5, LerpColor(self.lerpHover, color_white, color_black), 0, 1)
    end        
	VehRetrieveTruck.DoClick = function()
		net.Start("TowTruck_CreateTowTruck")
		net.SendToServer()
		
		GUI_Truck_Frame:Remove()
	end
	
	local VehRemoveTruck = vgui.Create( "DButton", GUI_Truck_Frame )
	VehRemoveTruck:SetPos( ScreenScale( 210 ), ScreenScale( 70 ) )
	VehRemoveTruck:SetSize( ScreenScale( 75 ), ScreenScale( 20 ) )
	VehRemoveTruck:SetText("")
    VehRemoveTruck.lerpHover = 0
    VehRemoveTruck.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

        draw.RoundedBox(8,0,0,w,h,LerpColor(self.lerpHover,btn_theme,themeHover))

        draw.SimpleText("Удалить эвакуатор", "just::mayor::lockdown", 47, h*.5, LerpColor(self.lerpHover, color_white, color_black), 0, 1)
    end    
        
	VehRemoveTruck.DoClick = function()
		net.Start("TOWTRUCK_RemoveTowTruck")
		net.SendToServer()
		
		GUI_Truck_Frame:Remove()
	end
end)

net.Receive( "TOW_WarnOwner", function()
	local VehicleOwnerName = net.ReadString()
	local VehicleOwner = net.ReadString()
	local TheVehicle = net.ReadEntity()
        
    local function ss( w )
    	return w * ( ScrW() / 1920 )
	end

	local addl, marginBoth = ss(5), ss(37)

	local function LerpColor( fr, cstart, cend )
    	return Color( Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a, cend.a) )
	end     
        
    if IsValid(GUI_TowWarn_Frame) then return end 
    GUI_TowWarn_Frame = vgui.Create('EditablePanel')
	GUI_TowWarn_Frame:SetSize(ScreenScale( 130 ), ScreenScale( 90 ))
	GUI_TowWarn_Frame:Center()
	GUI_TowWarn_Frame:MakePopup()
    GUI_TowWarn_Frame:SetAlpha(0)
    GUI_TowWarn_Frame:AlphaTo(255,0.2)    
	function GUI_TowWarn_Frame:Paint(w,h)
		draw.RoundedBox(16,0,0,w,h,enc.clrs.inbg)
	end
	function GUI_TowWarn_Frame:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            GUI_Truck_Frame:Remove()
            gui.HideGameUI()
        end
    end

	do
    local TOW_ExitMenu = vgui.Create("EditablePanel", GUI_TowWarn_Frame)
    TOW_ExitMenu:SetSize( ss(90)+addl, ss(26) )
    TOW_ExitMenu:SetPos( GUI_TowWarn_Frame:GetWide()-ss(29)-ss(90), ss(35) )
    TOW_ExitMenu:SetCursor"hand"
    TOW_ExitMenu:SetZPos(30)

    local _w, rM = ss(38), ss(7)
    TOW_ExitMenu.lerpHover = 0

    TOW_ExitMenu.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)
        draw.RoundedBox(6,0,0,w,h, LerpColor(self.lerpHover,Color(255,255,255,0),color_white) )

        draw.RoundedBox(5,w-_w,0,_w,h,color_white)

        draw.SimpleText("Выход", "door::exit", addl, h*.5, LerpColor(self.lerpHover,color_white,color_black), 0, 1)
        draw.SimpleText("Esc", "door::exit", w-rM, h*.5, color_black, 2, 1)
    end
	TOW_ExitMenu.OnMousePressed = function()
		GUI_TowWarn_Frame:AlphaTo(0,0.2,0, function()
			GUI_TowWarn_Frame:Remove()
		end)  
	end
	end    

	if TOW_ExitMenu then 
		if GUI_TowWarn_Frame:IsValid() then 
			return false 
		end 
	end
        
    do
		local lbpanel = vgui.Create('Panel',GUI_TowWarn_Frame)
		lbpanel:Dock(TOP)
		lbpanel:DockMargin(enc.w(41),enc.h(28),0,0)
		lbpanel:SetTall(enc.h(38))

		local title = vgui.Create('DLabel', lbpanel)
		title:Dock(LEFT)
		title:DockMargin(0,0,0,0)
		title:SetText('Конфискация Т/С')
		title:SetFont('ba_new_menu_font_title')
		title:SetTextColor(enc.clrs.white)
		title:SizeToContentsX()
	end       

	local TOW_VehicleOwner = vgui.Create( "DLabel", GUI_TowWarn_Frame )
	TOW_VehicleOwner:SetFont("ba_new_menu_font_title")
	TOW_VehicleOwner:SetText( "Владелец машины" )
	TOW_VehicleOwner:SetPos( ScreenScale( 28 ), ScreenScale( 25 ) )
	TOW_VehicleOwner:SizeToContents()
	
	local GUI_Sender_Entry = vgui.Create("DTextEntry", GUI_TowWarn_Frame)
	GUI_Sender_Entry:SetText(VehicleOwnerName)
	GUI_Sender_Entry:SetEditable(false)
	GUI_Sender_Entry:SetFont("ba_new_menu_font_label")
	GUI_Sender_Entry:SetSize( 200, 25 )
	GUI_Sender_Entry:SetPos( ScreenScale( 32.5 ), ScreenScale( 37 ) )
	
	local TOW_FineAmount = vgui.Create( "DLabel", GUI_TowWarn_Frame )
	TOW_FineAmount:SetFont("ba_new_menu_font_title")
	TOW_FineAmount:SetText( "Цена залога" )
	TOW_FineAmount:SetPos( ScreenScale( 42.5 ), ScreenScale( 45 ) )
	TOW_FineAmount:SizeToContents()

	local GUI_Fine_Entry = vgui.Create("DTextEntry", GUI_TowWarn_Frame)
	GUI_Fine_Entry:SetText("0")
	GUI_Fine_Entry:SetFont("ba_new_menu_font_label")
	GUI_Fine_Entry:SetNumeric( true )
	GUI_Fine_Entry:SetSize( 200, 25 )
	GUI_Fine_Entry:SetPos( ScreenScale( 32.5 ), ScreenScale( 57.5 ) )
        
    local btn_theme = Color(26,26,26)
    local btn_stheme = Color(26,26,26)

    local themeHover = Color(255,255,255)
	local sThemeHover = Color(200,200,200)
	local textHover = Color(0,0,0)       
        
    local GUI_ReplyButton = vgui.Create( "DButton", GUI_TowWarn_Frame )
	GUI_ReplyButton:SetPos( ScreenScale( 15 ), ScreenScale( 70 ) )
	GUI_ReplyButton:SetSize( ScreenScale( 100 ), ScreenScale( 15 ) )
	GUI_ReplyButton:SetText("")
    GUI_ReplyButton.lerpHover = 0
    GUI_ReplyButton.DoClick = function()
		if tonumber(GUI_Fine_Entry:GetValue()) < 0 then
			LocalPlayer():ChatPrint("Введите правильную сумму")
			return
		end
		
		if GUI_Fine_Entry:GetValue() == "" then
			LocalPlayer():ChatPrint("Введите цену")
			return
		end
	
		net.Start("TOW_SubmitWarning")
			net.WriteString( VehicleOwner )
			net.WriteDouble( math.Clamp( tonumber( GUI_Fine_Entry:GetValue() ), 0, CH_TowTruck.Config.MaxFine ) )
			net.WriteEntity( TheVehicle )
		net.SendToServer()

		GUI_TowWarn_Frame:Remove()
	end    
    GUI_ReplyButton.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

        draw.RoundedBox(8,0,0,w,h,LerpColor(self.lerpHover,btn_theme,themeHover))

        draw.SimpleText("Подтвердить", "just::mayor::lockdown", 100, h*.5, LerpColor(self.lerpHover, color_white, color_black), 0, 1)
    end
end)

net.Receive( "TOW_PayTowFine", function()
	local FinePrice = net.ReadDouble()
	local TheVehicle = net.ReadEntity()

	if GUI_TowFine_Frame then 
		if GUI_TowFine_Frame:IsValid() then 
			return false 
		end 
	end
        
    local function ss( w )
    	return w * ( ScrW() / 1920 )
	end

	local addl, marginBoth = ss(5), ss(37)

	local function LerpColor( fr, cstart, cend )
    	return Color( Lerp(fr, cstart.r, cend.r), Lerp(fr, cstart.g, cend.g), Lerp(fr, cstart.b, cend.b), Lerp(fr, cstart.a, cend.a) )
	end     
        
    if IsValid(GUI_TowFine_Frame) then return end 
    GUI_TowFine_Frame = vgui.Create('EditablePanel')
	GUI_TowFine_Frame:SetSize(ScreenScale( 170 ), ScreenScale( 70 ))
	GUI_TowFine_Frame:Center()
	GUI_TowFine_Frame:MakePopup()
    GUI_TowFine_Frame:SetAlpha(0)
    GUI_TowFine_Frame:AlphaTo(255,0.2)    
	function GUI_TowFine_Frame:Paint(w,h)
		draw.RoundedBox(16,0,0,w,h,enc.clrs.inbg)
	end
	function GUI_TowFine_Frame:Think()
        if input.IsKeyDown(KEY_ESCAPE) then
            GUI_TowFine_Frame:Remove()
            gui.HideGameUI()
        end
    end    
    
    do
    local TOW_ExitMenu = vgui.Create("EditablePanel", GUI_TowFine_Frame)
    TOW_ExitMenu:SetSize( ss(90)+addl, ss(26) )
    TOW_ExitMenu:SetPos( GUI_TowFine_Frame:GetWide()-ss(29)-ss(90), ss(35) )
    TOW_ExitMenu:SetCursor"hand"
    TOW_ExitMenu:SetZPos(30)

    local _w, rM = ss(38), ss(7)
    TOW_ExitMenu.lerpHover = 0

    TOW_ExitMenu.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)
        draw.RoundedBox(6,0,0,w,h, LerpColor(self.lerpHover,Color(255,255,255,0),color_white) )

        draw.RoundedBox(5,w-_w,0,_w,h,color_white)

        draw.SimpleText("Выход", "door::exit", addl, h*.5, LerpColor(self.lerpHover,color_white,color_black), 0, 1)
        draw.SimpleText("Esc", "door::exit", w-rM, h*.5, color_black, 2, 1)
    end
	TOW_ExitMenu.OnMousePressed = function()
		GUI_TowFine_Frame:AlphaTo(0,0.2,0, function()
			GUI_TowFine_Frame:Remove()
		end)  
	end
	end        
        
   	do
		local lbpanel = vgui.Create('Panel',GUI_TowFine_Frame)
		lbpanel:Dock(TOP)
		lbpanel:DockMargin(enc.w(41),enc.h(28),0,0)
		lbpanel:SetTall(enc.h(38))

		local title = vgui.Create('DLabel', lbpanel)
		title:Dock(LEFT)
		title:DockMargin(0,0,0,0)
		title:SetText('Конфискованное Т/С')
		title:SetFont('ba_new_menu_font_title')
		title:SetTextColor(enc.clrs.white)
		title:SizeToContentsX()
	end           
	
	local TOW_VehicleIsTowed = vgui.Create( "DLabel", GUI_TowFine_Frame )
	TOW_VehicleIsTowed:SetFont("ba_new_menu_font_title")
	TOW_VehicleIsTowed:SetText( "Ваш автомобиль был конфискован" )
	TOW_VehicleIsTowed:SetPos( ScreenScale( 15 ), ScreenScale( 22.5 ) )
	TOW_VehicleIsTowed:SizeToContents()
	
	local TOW_TowingPrice = vgui.Create( "DLabel", GUI_TowFine_Frame )
	TOW_TowingPrice:SetFont("ba_new_menu_font_title")
	TOW_TowingPrice:SetText( "Цена выкупа: ".. DarkRP.formatMoney( FinePrice ) )
	TOW_TowingPrice:SetPos( ScreenScale( 43 ), ScreenScale( 32.5 ) )
	TOW_TowingPrice:SizeToContents()
        
    local btn_theme = Color(26,26,26)
    local btn_stheme = Color(26,26,26)

    local themeHover = Color(255,255,255)
	local sThemeHover = Color(200,200,200)
	local textHover = Color(0,0,0)       
	        
    local AS_ArrestBail = vgui.Create( "DButton", GUI_TowFine_Frame )
	AS_ArrestBail:SetPos( ScreenScale( 35 ), ScreenScale( 45 ) )
	AS_ArrestBail:SetSize( ScreenScale( 100 ), ScreenScale( 15 ) )
	AS_ArrestBail:SetText("")
    AS_ArrestBail.lerpHover = 0
    AS_ArrestBail.DoClick = function()
		net.Start("TOW_PayTheFine")
			net.WriteEntity( TheVehicle )
		net.SendToServer()
		
		GUI_TowFine_Frame:Remove()
	end   
    AS_ArrestBail.Paint = function(self,w,h)
        self.lerpHover = math.Clamp(self:IsHovered() and self.lerpHover + FrameTime()*3 or self.lerpHover - FrameTime()*3, 0, 1)

        draw.RoundedBox(8,0,0,w,h,LerpColor(self.lerpHover,btn_theme,themeHover))

        draw.SimpleText("Заплатить ".. DarkRP.formatMoney( FinePrice ), "just::mayor::lockdown", 85, h*.5, LerpColor(self.lerpHover, color_white, color_black), 0, 1)
    end    
end)

net.Receive( "TOWCL_PlaceFine", function()
	TheVehicle = net.ReadEntity()
	TheVehicle.TheOwner = net.ReadString()
	TheVehicle.TheFine = net.ReadDouble()
end)

local vehtowed_text = "Конфискованное Т/С"
local col_just = Color( 255, 77, 119 )
local col_green = Color( 0, 200, 0, 200 )
local col_white = Color( 255, 255, 255, 200 )

function TOW_DisplayTowedVehicle()
	for _, veh in pairs( ents.FindByClass( "prop_vehicle_jeep" ) ) do
		if veh.TheOwner and veh.TheOwner == LocalPlayer():SteamID() then	
			local pos = veh:GetPos():ToScreen()
			local dis_to_car = "Дистанция: ".. math.Round( veh:GetPos():Distance( LocalPlayer():GetPos() ) )
			local car_fine = DarkRP.formatMoney( veh.TheFine )
				
			surface.SetFont( "Trebuchet24" )
			local x,y = surface.GetTextSize( vehtowed_text )
					
			surface.SetTextPos( pos.x - x / 2, pos.y - 40 )
			surface.SetTextColor( col_just )
			surface.DrawText( vehtowed_text )
					
			surface.SetFont( "ba_new_menu_font_title" )
			local x,y = surface.GetTextSize( "Цена выкупа: ".. car_fine )
					
			surface.SetTextPos( pos.x - x / 2, pos.y - 10 )
			surface.SetTextColor( col_green )
			surface.DrawText( "Цена выкупа: ".. car_fine )
					
			local x,y = surface.GetTextSize( dis_to_car )
					
			surface.SetTextPos( pos.x - x / 2, pos.y )
			surface.SetTextColor( col_white )
			surface.DrawText( dis_to_car )
		end
	end
end
hook.Add("HUDDrawTargetID", "TOW_DisplayTowedVehicle", TOW_DisplayTowedVehicle)
