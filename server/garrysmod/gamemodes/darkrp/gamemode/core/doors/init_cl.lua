-- "gamemodes\\darkrp\\gamemode\\core\\doors\\init_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local IsValid 		= IsValid
local ipairs 		= ipairs
local LocalPlayer 	= LocalPlayer
local Angle 		= Angle
local Vector 		= Vector

local ents_FindInSphere 		= ents.FindInSphere
local util_TraceLine 			= util.TraceLine
local draw_SimpleText 			= draw.SimpleText
local team_GetColor 			= team.GetColor
local team_GetName 				= team.GetName
local cam_Start3D2D 			= cam.Start3D2D
local cam_End3D2D 				= cam.End3D2D
local surface_SetDrawColor 		= surface.SetDrawColor
local surface_SetMaterial 		= surface.SetMaterial
local surface_DrawTexturedRect 	= surface.DrawTexturedRect

local color_white 	= ui.col.White:Copy()
local color_black 	= ui.col.Black:Copy()
local color_green 	= ui.col.Green:Copy()

local off_ang 		= Angle(0,90,90)

local doorcache 	= {}

net.Receive("rp.doors.Sync", function()
    local len = net.ReadUInt(32)
    local data = net.ReadData(len)
    local json = util.Decompress(data)
    local cfg = util.JSONToTable(json)
    
    if cfg then
        rp.cfg.Doors = cfg
        rp.doors.Map = {}
        for id, info in ipairs(rp.cfg.Doors) do
            info.ID = id
            info.SellPrice = math.floor(rp.cfg.DoorCostMin * (#info.MapIDs))
            info.DoorCount = #info.MapIDs
            if info.Teams and (#info.Teams > 0) then
                info.Color = team.GetColor(info.Teams[1])
            end
            
            for _, mapID in ipairs(info.MapIDs) do
                rp.doors.Map[mapID] = info
            end
        end
        rp.doors.HasSetup = true
    end
end)

local function ss( w )
	return w * ( ScrW() / 1920 )
end

surface.CreateFont("door::exit", {
	extended = true,
	font = "Inter Bold",
	size = ss(17),
	weight = 1,
})

surface.CreateFont("door::btn", {
	extended = true,
	font = "Montserrat Medium",
	size = ss(24),
	weight = 1,
})

timer.Create('rp.RefreshDoorCache', 0.5, 0, function()
	if IsValid(LocalPlayer()) and rp.doors.HasSetup then
		local count = 0
		doorcache 	= {}
		for k, ent in ipairs(ents_FindInSphere(LocalPlayer():GetPos(), 350)) do
			if IsValid(ent) and ent:IsDoor() then
				if ent:GetPropertyInfo() then
					ent.PressKeyText = 'Открыть/Закрыть'
					count = count + 1
					doorcache[count] = ent
				end
			end
		end
	end
end)

local h = 0
local a = 255
local function drawtext(text, color)
	color.a = a
	color_black.a = a
	local tw, th = draw_SimpleText(text, 'PlayerInfo_Second', 0, h, color, 1, TEXT_ALIGN_TOP)
	h = h + th
end

local function IsDoorHotel( door_ent )
	if not IsValid( door_ent ) or not door_ent:IsDoor() then return end
    local info = door_ent:GetPropertyInfo()
    if info and info.Hotel then return true end
	return false
end

local material_locked = Material('doors/locked.png')
local material_unlocked = Material('doors/unlocked.png')

local function drawLockedInfo(ent)
	local isLocked = ent:IsDoorLocked()

	draw.RoundedBox(20, -42, -89, 84, 84, isLocked and ui.col.DarkRed or ui.col.DarkGreen)
	surface.SetDrawColor(255, 255, 255)
	surface.SetMaterial(isLocked and material_locked or material_unlocked)
	surface_DrawTexturedRect(-32, -79, 64, 64)
end

local trace = {}
hook('PostDrawTranslucentRenderables', 'rp.doors.PostDrawTranslucentRenderables', function()
    if not rp.doors.HasSetup then return end
	for _, ent in ipairs(doorcache) do
		if IsValid(ent) and ent:InView() then
			h = 0
			local dist = ent:GetPos():DistToSqr(LocalPlayer():GetPos())
			a = (122500 - dist) / 350

			local lw, tr
			lw = ent:LocalToWorld(ent:OBBCenter())
			lw.z = lw.z + 17.5

			trace.start = LocalPlayer():GetPos() + LocalPlayer():OBBCenter()
			trace.endpos = lw
			trace.filter = LocalPlayer()
			tr = util_TraceLine(trace)
			
			if (tr.Entity == ent) and (lw:DistToSqr(tr.HitPos) < 65) then
				cam_Start3D2D(tr.HitPos + tr.HitNormal, tr.HitNormal:Angle() + off_ang, .03)
                    local info = ent:GetPropertyInfo()
					if (ent:GetPropertyName() ~= nil && ent:GetPropertyName() != '') then
						drawtext(ent:GetPropertyName(), ent:GetPropertyColor() or color_white) 
						drawLockedInfo(ent)
					end
                    if not IsDoorHotel(ent) then
                        if ent:DoorIsOwnable() then
                            drawLockedInfo(ent)
                            if info and (info.Ownable ~= false) then
                                local price = ent:GetPropertyPrice(LocalPlayer())
                                drawtext(rp.FormatMoney(price), color_green)
                                drawtext('Кнопка F2 Арендовать', color_white)
                            else
                                if info and info.Teams then
                                    drawtext("Гос. Собственность", color_white)
                                end
                            end
                        elseif (not ent:DoorIsOwnable()) then
                            if (ent:DoorGetGroup() ~= nil) then
                                drawtext(ent:DoorGetGroup(), rp.teamDoors[ent:DoorGetGroup()].Color)
                            end
                            if (ent:DoorGetTeam() ~= nil) then
                                drawtext(team_GetName(ent:DoorGetTeam()), team_GetColor(ent:DoorGetTeam()))
                            end
                            if (ent:DoorGetTitle()) then
                                drawtext(ent:DoorGetTitle(),color_white)	      
                            end
                            local owner = ent:DoorGetOwner()
                            if IsValid(owner) then
                                drawtext(owner:Name(), owner:GetJobColor())
                            end
                            if (ent:DoorGetCoOwners() ~= nil) then
                                for k, co in ipairs(ent:DoorGetCoOwners()) do
                                    if IsValid(co) then
                                        drawtext(co:Name(), co:GetJobColor())
                                    end
                                    if (k >= 4) then
                                        drawtext('еще ' .. (#ent:DoorGetCoOwners() - 4) .. ' совладельцев.', color_white)
                                        break
                                    end
                                end
                            end
                        end
                    else
                        drawtext("Жильцы:",color_white)
                        if (ent:DoorGetCoOwners() ~= nil) then
                            for k, co in ipairs(ent:DoorGetCoOwners()) do
                                if IsValid(co) then
                                    drawtext(co:Name(), co:GetJobColor())
                                end
                                if (k >= 4) then
                                    drawtext('еще ' .. (#ent:DoorGetCoOwners() - 4) .. ' жильцов.', color_white)
                                    break
                                end
                            end
                        end
                    end
				cam_End3D2D()
			end
		end
	end
end)