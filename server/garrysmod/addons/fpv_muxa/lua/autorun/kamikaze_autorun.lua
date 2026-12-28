--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/autorun/kamikaze_autorun.lua <
    > Callstack:  <
]]

AddCSLuaFile()

nw.Register'kamikaze_':Write(net.WriteEntity):Read(net.ReadEntity):SetPlayer()

hook.Add("Move", "kamikaze_move", function(ply, move)
	local drone = ply:GetNetVar("kamikaze_")
	if not drone then return end
	if not drone:IsValid() then return end
	
	if ply.drones_stopMoving then ply.drones_stopMoving = false return end
	move:SetOrigin(drone:GetPos() - Vector(0, 0, 65))
	
	return true
end)

hook.Add("KeyPress", "kamikaze_exit", function(ply, key)
	if CLIENT then return end

	local drone = ply:GetNetVar("kamikaze_")

	if drone and drone:IsValid() then
		if key == IN_USE then
			drone:SetDriver(NULL) 
		end


		if key == IN_ZOOM and CurTime() > drone.wait then
			--Now it is not nightvision
			--Just i am lazy to change name of this variable
			--drone:SetNWBool("nightvision", not drone:GetNWBool("nightvision")) --old
			local newState = not drone:GetNWBool("nightvision") --new
			drone:SetNWBool("nightvision", newState) --new
			drone.wait = CurTime() + 0.1
		
            if newState then
                drone:EmitSound("kamikaze/cod_mw_nvg_ons.wav", 75, 100, 1, CHAN_AUTO)
            else
                drone:EmitSound("kamikaze/cod_mw_nvg_offs.wav", 75, 100, 1, CHAN_AUTO)
            end
		end
	end
end)

if CLIENT then
	usermessage.Hook("upd_health_drone", function(data)
		local self = data:ReadEntity()
		local hp = data:ReadString()

		if not self:IsValid() then return end

		self.armor = hp
	end)


	
	local hud = {
		CHudHealth = true,
		CHudBattery = true,
		CHudCrosshair = true
	}
	hook.Add("HUDShouldDraw", "kamikaze_hud", function(name)
		if LocalPlayer():IsValid() and drone and LocalPlayer():GetNetVar("kamikaze_"):IsValid() then
			if LocalPlayer():GetNetVar("kamikaze_"):GetNWBool("thirdperson") and name == "CHudCrosshair" then return true end
			if hud[name] then return false end
		end
	end)


	hook.Add("RenderScreenspaceEffects", "kamikaze_eff", function()
		local ply = LocalPlayer()

		if drone and ply:GetNetVar("kamikaze_"):IsValid() and not ply:GetNetVar("kamikaze_"):GetNWBool("thirdperson") then
	


		end
	end)

	local corfov = 0
	hook.Add("CalcView", "kamikaze_view", function(ply, pos, ang, fov)
		local drone = ply:GetNetVar("kamikaze_")

		ply.ShouldDisableLegs = false
		if drone and drone:IsValid() then
			ply.ShouldDisableLegs = true --Fixes conflicts with Gmod Legs
			local view = {}

			--Set some constants
			local forward = drone.forward or 200
			local up = drone.up or 90
			local cam_up = drone.cam_up or 13

			view.origin = drone:GetPos() - drone:GetUp() * cam_up
			view.angles = drone:GetAngles() + ang

			corfov = ply:KeyDown(IN_RELOAD) and math.Approach(corfov, 40, 1) or math.Approach(corfov, fov, 1)
			fov = corfov
			view.fov = fov

			return view
		end
	end)

	hook.Add("PlayerBindPress", "kamikaze_keys", function(ply, bind, p)
		local drone = ply:GetNetVar("kamikaze_")

		if drone and  drone:IsValid() then		
			local tools = {
				"phys_swap",
				"slot",
				"invnext",
				"invprev",
				"lastinv",
				"gmod_tool",
				"gmod_toolmode"
			}
			
			for k, v in pairs(tools) do if bind:find(v) then return true end end
		end
	end)
end


