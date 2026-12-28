--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/truefishing/lua/autorun/client/cl_fishing.lua <
    > Callstack:  <
]]




function TFScreenScale(num)
	if ScrW()/ScrH() > 3 then // trying to fix triple monitor resolution scaling
		return num * 3
	else
		return ScreenScale(num)
	end
end

local font = system.IsOSX() and "Trebuchet" or "Segoe UI"
surface.CreateFont("SegoeUI_NormalBold_60", {
	font 		= font,
	size 		= 60,
	weight 		= 650,
	blursize 	= 0,
	scanlines 	= 0,
	antialias 	= true
})
surface.CreateFont("SegoeUI_NormalBold_20", {
	font 		= font,
	size 		= 20,
	weight 		= 650,
	blursize 	= 0,
	scanlines 	= 0,
	antialias 	= true
})
surface.CreateFont("SegoeUI_NormalBoldScaled", {
	font 		= font,
	size 		= TFScreenScale(8.5),
	weight 		= 800,
	blursize 	= 0,
	scanlines 	= 0,
	antialias 	= true
})
surface.CreateFont("SegoeUI_Normal", {
	font 		= font,
	size 		= 26,
	weight 		= 400,
	blursize 	= 0,
	scanlines 	= 0,
	antialias 	= true
})
surface.CreateFont("SegoeUI_18", {
	font 		= font,
	size 		= 18,
	weight 		= 400,
	blursize 	= 0,
	scanlines 	= 0,
	antialias 	= true
})
surface.CreateFont("FishingS16", {
	font = font, 
	size = 16, 
	weight = 500,
	antialias = true
})
surface.CreateFont("FishingS20", {
	font = font, 
	size = 20, 
	weight = 600,
	antialias = true
})
surface.CreateFont("FishingS30", {
	font = font, 
	size = 30, 
	weight = 600,
	antialias = true,
})
surface.CreateFont("FishingS85", {
	font = font, 
	size = 85, 
	weight = 500,
	antialias = true
})
surface.CreateFont("FishingS55", {
	font = font, 
	size = 55, 
	weight = 500,
	antialias = true
})
surface.CreateFont("FishingSS6", {
	font = font, 
	size = TFScreenScale(8.5), 
	weight = 540,
	antialias = true
})
surface.CreateFont("FishingSS9", {
	font = font, 
	size = TFScreenScale(9), 
	weight = 600,
	antialias = true
})
surface.CreateFont("FishingSS9_NumberFix", {
	font = font, 
	size = TFScreenScale(9), 
	weight = 650,
	antialias = true
})

net.Receive("FishConfigUpdate", function()
	LocalPlayer().TrueFishSynced = true
	
	local num = net.ReadUInt(6)	
	for i=1, num do
		TrueFish[net.ReadString()] = net.ReadType()
	end
end)

hook.Add("Move", "TrueFishSync", function() // ayy this works pretty well
	if !LocalPlayer().TrueFishSynced then
		net.Start("FishAskConfig")
		net.SendToServer()

		hook.Remove("Move", "TrueFishSync")
	end
end)

