-- VCMod Main + ELS Multiplayer Vehicle System for JustRP
if SERVER then AddCSLuaFile() end

local EMERGENCY_PATTERNS = {
    "pol", "dps", "omon", "fsb", "rosgv", "ambu", "med", "fire", "mchs", "sheriff", "swat", "cop", "patrol", "gibdd", "mvd", "uaz31519_pol", "uaz452_ambu"
}

local function IsMainVehicle(ent)
    if not IsValid(ent) or not ent:IsVehicle() then return false end
    if ent:GetClass() == "prop_vehicle_prisoner_pod" and IsValid(ent:GetParent()) and ent:GetParent():IsVehicle() then
        return false
    end
    return ent:GetClass() == "prop_vehicle_jeep" or ent:GetClass() == "prop_vehicle_jeep_old" or ent:GetClass() == "prop_vehicle_airboat"
end

local function IsEmergencyVehicle(veh)
    if not IsValid(veh) then return false end
    local s = string.lower((veh:GetVehicleClass() or "") .. " " .. (veh:GetModel() or ""))
    if veh:GetSkin() and (string.find(s, "police") or string.find(s, "ford") or string.find(s, "vesta") or string.find(s, "camry") or string.find(s, "priora") or string.find(s, "uaz")) then
        -- Many Russian RP cars have police skins or police models
    end
    for _, pat in ipairs(EMERGENCY_PATTERNS) do
        if string.find(s, pat, 1, true) then return true end
    end
    local drv = veh:GetDriver()
    if IsValid(drv) and drv.IsCP and drv:IsCP() then return true end
    return false
end

if SERVER then
    util.AddNetworkString("VC_VehAction")

    local SIREN_SOUNDS = {
        [1] = "ambient/alarms/apc_alarm_loop1.wav",
        [2] = "ambient/alarms/city_firebell_loop1.wav",
        [3] = "ambient/alarms/combine_bank_alarm_loop4.wav",
    }

    local function StopSiren(veh)
        if veh._vcSirenPatch then
            veh._vcSirenPatch:Stop()
            veh._vcSirenPatch = nil
        end
        veh:SetNWInt("VC_SirenMode", 0)
    end

    local function SetSiren(veh, mode)
        StopSiren(veh)
        if mode and mode > 0 and SIREN_SOUNDS[mode] then
            local snd = CreateSound(veh, SIREN_SOUNDS[mode])
            snd:SetSoundLevel(85)
            snd:PlayEx(0.75, mode == 2 and 120 or 100)
            veh._vcSirenPatch = snd
            veh:SetNWInt("VC_SirenMode", mode)
        end
    end

    local function SetupPassengerSeats(veh)
        if veh._vcSeatsCreated then return end
        veh._vcSeatsCreated = true
        veh._vcSeats = {}

        local mins, maxs = veh:OBBMins(), veh:OBBMaxs()
        local w = (maxs.y - mins.y)
        -- Standard 3 passenger offsets (front-right, rear-left, rear-right) in source vehicle local space (X=right, Y=forward, Z=up)
        local offsets = {
            Vector(math.Clamp(w * 0.22, 16, 26), 4, mins.z + 18),
            Vector(-math.Clamp(w * 0.22, 16, 26), -32, mins.z + 18),
            Vector(math.Clamp(w * 0.22, 16, 26), -32, mins.z + 18),
        }

        -- Check if vehicle script defines VC_ExtraSeats
        local vlist = list.Get("Vehicles")
        local vdata = vlist and veh.GetVehicleClass and vlist[veh:GetVehicleClass()]
        if vdata and istable(vdata.VC_ExtraSeats) and #vdata.VC_ExtraSeats > 0 then
            offsets = {}
            for _, sd in ipairs(vdata.VC_ExtraSeats) do
                if isvector(sd.Pos) then
                    offsets[#offsets + 1] = { pos = sd.Pos, ang = sd.Ang or Angle(0, 0, 0) }
                end
            end
        end

        for i, off in ipairs(offsets) do
            if i > 4 then break end
            local pod = ents.Create("prop_vehicle_prisoner_pod")
            if not IsValid(pod) then continue end
            pod:SetModel("models/nova/airboat_seat.mdl")
            local lpos = istable(off) and off.pos or off
            local lang = istable(off) and (Angle(0, 0, 0) + off.ang) or Angle(0, 0, 0)
            pod:SetPos(veh:LocalToWorld(lpos))
            pod:SetAngles(veh:LocalToWorldAngles(lang))
            pod:SetKeyValue("vehiclescript", "scripts/vehicles/prisoner_pod.txt")
            pod:SetKeyValue("limitview", "0")
            pod:Spawn()
            pod:Activate()
            pod:SetParent(veh)
            pod:SetNoDraw(true)
            pod:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
            pod:SetSolid(SOLID_NONE)
            pod.VC_ExtraSeat = true
            pod.VC_ParentVehicle = veh
            if pod.CPPISetOwner and veh.CPPIGetOwner and IsValid(veh:CPPIGetOwner()) then
                pod:CPPISetOwner(veh:CPPIGetOwner())
            end
            veh:DeleteOnRemove(pod)
            veh._vcSeats[#veh._vcSeats + 1] = pod
        end
    end

    hook.Add("OnEntityCreated", "VC_SetupVehicle", function(ent)
        timer.Simple(0.25, function()
            if not IsMainVehicle(ent) then return end
            ent:SetNWInt("VC_Lights", 0)      -- 0=off, 1=low, 2=high
            ent:SetNWInt("VC_Blinker", 0)     -- 0=off, 1=left, 2=right, 3=hazards
            ent:SetNWBool("VC_ELS", false)
            ent:SetNWInt("VC_SirenMode", 0)
            ent:SetNWFloat("VC_Health", 1000)
            ent:SetNWFloat("VC_MaxHealth", 1000)
            ent:SetNWFloat("VC_Fuel", 100)
            ent._vcEngineOn = true
            SetupPassengerSeats(ent)
        end)
    end)

    hook.Add("EntityRemoved", "VC_CleanupSiren", function(ent)
        if ent._vcSirenPatch then
            ent._vcSirenPatch:Stop()
            ent._vcSirenPatch = nil
        end
    end)

    -- Enter passenger seat when pressing E on a vehicle that already has a driver
    hook.Add("PlayerUse", "VC_PassengerEnter", function(ply, ent)
        if not IsValid(ply) or ply:InVehicle() or not IsMainVehicle(ent) then return end
        if (ply._vcNextEnter or 0) > CurTime() then return end
        if ent.keysLocked or ent:GetNWBool("Locked", false) then return end
        if IsValid(ent:GetDriver()) and ent._vcSeats then
            for _, pod in ipairs(ent._vcSeats) do
                if IsValid(pod) and not IsValid(pod:GetDriver()) then
                    ply._vcNextEnter = CurTime() + 0.6
                    ply:EnterVehicle(pod)
                    return false
                end
            end
        end
    end)

    -- Vehicle damage & smoke
    hook.Add("EntityTakeDamage", "VC_VehicleDamage", function(ent, dmg)
        if not IsMainVehicle(ent) then return end
        local cur = ent:GetNWFloat("VC_Health", 1000)
        local newHp = math.max(0, cur - dmg:GetDamage() * 2.5)
        ent:SetNWFloat("VC_Health", newHp)
        if newHp <= 50 and ent.Fire then
            ent:Fire("TurnOff", "", 0)
        end
    end)

    -- Brake & Reverse state tracking
    timer.Create("VC_VehicleStatesTick", 0.15, 0, function()
        for _, ent in ipairs(ents.FindByClass("prop_vehicle_jeep*")) do
            if not IsValid(ent) then continue end
            local drv = ent:GetDriver()
            if IsValid(drv) then
                local vel = ent:WorldToLocal(ent:GetPos() + ent:GetVelocity())
                local forwardSpeed = vel.y
                local braking = drv:KeyDown(IN_JUMP) or (drv:KeyDown(IN_BACK) and forwardSpeed > 30)
                local reversing = drv:KeyDown(IN_BACK) and forwardSpeed <= 10
                if ent:GetNWBool("VC_Braking", false) ~= braking then ent:SetNWBool("VC_Braking", braking) end
                if ent:GetNWBool("VC_Reversing", false) ~= reversing then ent:SetNWBool("VC_Reversing", reversing) end
            else
                if ent:GetNWBool("VC_Braking", false) then ent:SetNWBool("VC_Braking", false) end
                if ent:GetNWBool("VC_Reversing", false) then ent:SetNWBool("VC_Reversing", false) end
                if ent:GetNWInt("VC_SirenMode", 0) > 0 then StopSiren(ent) end
            end
        end
    end)

    net.Receive("VC_VehAction", function(_, ply)
        if not IsValid(ply) or not ply:InVehicle() then return end
        if (ply._vcNextAct or 0) > CurTime() then return end
        ply._vcNextAct = CurTime() + 0.12

        local veh = ply:GetVehicle()
        local mainVeh = veh.VC_ParentVehicle or veh
        local act = net.ReadString()
        local arg = net.ReadUInt(4)

        -- Seat switching (1 = driver, 2..4 = passengers) works for anyone inside mainVeh
        if act == "seat" and IsMainVehicle(mainVeh) then
            if arg == 1 then
                if mainVeh ~= veh and not IsValid(mainVeh:GetDriver()) then
                    ply:ExitVehicle()
                    timer.Simple(0, function() if IsValid(ply) and IsValid(mainVeh) then ply:EnterVehicle(mainVeh) end end)
                end
            elseif mainVeh._vcSeats and mainVeh._vcSeats[arg - 1] then
                local pod = mainVeh._vcSeats[arg - 1]
                if IsValid(pod) and pod ~= veh and not IsValid(pod:GetDriver()) then
                    ply:ExitVehicle()
                    timer.Simple(0, function() if IsValid(ply) and IsValid(pod) then ply:EnterVehicle(pod) end end)
                end
            end
            return
        end

        -- Driver-only controls
        if veh ~= mainVeh or not IsMainVehicle(veh) then return end

        if act == "lights" then
            local nxt = (veh:GetNWInt("VC_Lights", 0) + 1) % 3
            veh:SetNWInt("VC_Lights", nxt)
            veh:EmitSound("buttons/lightswitch2.wav", 60, 100 + nxt * 10, 0.5)
        elseif act == "blinker" then
            local cur = veh:GetNWInt("VC_Blinker", 0)
            veh:SetNWInt("VC_Blinker", cur == arg and 0 or arg)
            veh:EmitSound("buttons/button15.wav", 55, 110, 0.4)
        elseif act == "els" then
            if not IsEmergencyVehicle(veh) then return end
            local on = not veh:GetNWBool("VC_ELS", false)
            veh:SetNWBool("VC_ELS", on)
            if not on then StopSiren(veh) end
            veh:EmitSound("buttons/button14.wav", 60, 115, 0.5)
        elseif act == "siren" then
            if not IsEmergencyVehicle(veh) then return end
            if not veh:GetNWBool("VC_ELS", false) then veh:SetNWBool("VC_ELS", true) end
            local nxt = (veh:GetNWInt("VC_SirenMode", 0) + 1) % 4
            SetSiren(veh, nxt)
        elseif act == "horn" then
            local snd = IsEmergencyVehicle(veh) and "ambient/alarms/klaxon1.wav" or "ambient/machines/train_horn_2.wav"
            veh:EmitSound(snd, 80, IsEmergencyVehicle(veh) and 130 or 145, 0.7)
        elseif act == "engine" then
            if veh:GetNWFloat("VC_Health", 1000) <= 50 then return end
            veh._vcEngineOn = not (veh._vcEngineOn ~= false)
            veh:Fire(veh._vcEngineOn and "TurnOn" or "TurnOff", "", 0)
            veh:EmitSound("buttons/lever7.wav", 65, 100, 0.6)
        end
    end)
else
    -- CLIENT: Controls + Projected Headlights + Light/ELS Sprites
    local spriteMat = Material("sprites/light_glow02_add")
    local projLights = {}

    local function SendAct(act, arg)
        net.Start("VC_VehAction")
        net.WriteString(act)
        net.WriteUInt(arg or 0, 4)
        net.SendToServer()
    end

    hook.Add("PlayerButtonDown", "VC_ClientControls", function(ply, btn)
        if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
        if gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.GetKeyboardFocus() then return end
        if not ply:InVehicle() then return end

        if btn == KEY_F then SendAct("lights", 0)
        elseif btn == KEY_COMMA or btn == KEY_LEFT then SendAct("blinker", 1)
        elseif btn == KEY_PERIOD or btn == KEY_RIGHT then SendAct("blinker", 2)
        elseif btn == KEY_B or btn == MOUSE_MIDDLE then SendAct("blinker", 3)
        elseif btn == KEY_R then SendAct("els", 0)
        elseif btn == KEY_G then SendAct("siren", 0)
        elseif btn == KEY_H then SendAct("horn", 0)
        elseif btn == KEY_I then SendAct("engine", 0)
        elseif btn == KEY_1 then SendAct("seat", 1)
        elseif btn == KEY_2 then SendAct("seat", 2)
        elseif btn == KEY_3 then SendAct("seat", 3)
        elseif btn == KEY_4 then SendAct("seat", 4)
        end
    end)

    hook.Add("Think", "VC_ClientProjectedHeadlights", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local myPos = lp:GetPos()
        local active = {}

        for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep*")) do
            if not IsValid(veh) then continue end
            local mode = veh:GetNWInt("VC_Lights", 0)
            if mode > 0 and veh:GetPos():DistToSqr(myPos) < 6400000 then
                local idx = veh:EntIndex()
                active[idx] = true
                local pt = projLights[idx]
                if not IsValid(pt) then
                    pt = ProjectedTexture()
                    pt:SetTexture("effects/flashlight001")
                    pt:SetEnableShadows(false)
                    projLights[idx] = pt
                end
                local mins, maxs = veh:OBBMins(), veh:OBBMaxs()
                local frontPos = veh:LocalToWorld(Vector(0, maxs.y + 4, mins.z + (maxs.z - mins.z) * 0.45))
                local fwdAng = veh:LocalToWorldAngles(Angle(mode == 2 and 2 or 8, 90, 0))
                pt:SetPos(frontPos)
                pt:SetAngles(fwdAng)
                pt:SetFOV(mode == 2 and 75 or 62)
                pt:SetFarZ(mode == 2 and 1900 or 1150)
                pt:SetBrightness(mode == 2 and 3.2 or 1.8)
                pt:SetColor(Color(235, 242, 255))
                pt:Update()
            end

            -- ELS Dynamic police wall reflection light
            if veh:GetNWBool("VC_ELS", false) and veh:GetPos():DistToSqr(myPos) < 3600000 then
                local phase = math.floor(CurTime() * 11) % 2 == 0
                local dl = DynamicLight(veh:EntIndex() + 4000)
                if dl then
                    local maxs = veh:OBBMaxs()
                    dl.pos = veh:LocalToWorld(Vector(phase and -18 or 18, 0, maxs.z + 10))
                    dl.r = phase and 255 or 30
                    dl.g = phase and 25 or 90
                    dl.b = phase and 25 or 255
                    dl.brightness = 3
                    dl.Decay = 1200
                    dl.Size = 360
                    dl.DieTime = CurTime() + 0.1
                end
            end
        end

        for idx, pt in pairs(projLights) do
            if not active[idx] then
                if IsValid(pt) then pt:Remove() end
                projLights[idx] = nil
            end
        end
    end)

    hook.Add("PostDrawTranslucentRenderables", "VC_ClientVehicleSprites", function(bDepth, bSkybox)
        if bSkybox then return end
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local myPos = lp:GetPos()
        render.SetMaterial(spriteMat)
        local blinkOn = (math.floor(CurTime() * 2.8) % 2) == 0

        for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep*")) do
            if not IsValid(veh) or veh:GetPos():DistToSqr(myPos) > 6400000 then continue end
            local mins, maxs = veh:OBBMins(), veh:OBBMaxs()
            local hw = (maxs.x - mins.x) * 0.36
            local hz = mins.z + (maxs.z - mins.z) * 0.42
            local fy = maxs.y - 4
            local by = mins.y + 4

            local lights = veh:GetNWInt("VC_Lights", 0)
            local blinker = veh:GetNWInt("VC_Blinker", 0)
            local braking = veh:GetNWBool("VC_Braking", false)
            local reversing = veh:GetNWBool("VC_Reversing", false)
            local els = veh:GetNWBool("VC_ELS", false)

            if lights > 0 then
                local sz = lights == 2 and 54 or 36
                local col = Color(235, 245, 255, 230)
                render.DrawSprite(veh:LocalToWorld(Vector(-hw, fy, hz)), sz, sz, col)
                render.DrawSprite(veh:LocalToWorld(Vector(hw, fy, hz)), sz, sz, col)
                render.DrawSprite(veh:LocalToWorld(Vector(-hw, by, hz)), 26, 26, Color(200, 25, 25, 190))
                render.DrawSprite(veh:LocalToWorld(Vector(hw, by, hz)), 26, 26, Color(200, 25, 25, 190))
            end

            if braking then
                local bcol = Color(255, 20, 20, 250)
                render.DrawSprite(veh:LocalToWorld(Vector(-hw, by, hz)), 42, 42, bcol)
                render.DrawSprite(veh:LocalToWorld(Vector(hw, by, hz)), 42, 42, bcol)
            end

            if reversing then
                local rcol = Color(245, 245, 255, 220)
                render.DrawSprite(veh:LocalToWorld(Vector(-hw * 0.7, by, hz - 2)), 26, 26, rcol)
                render.DrawSprite(veh:LocalToWorld(Vector(hw * 0.7, by, hz - 2)), 26, 26, rcol)
            end

            if blinker > 0 and blinkOn then
                local acol = Color(255, 165, 0, 245)
                if blinker == 1 or blinker == 3 then
                    render.DrawSprite(veh:LocalToWorld(Vector(-hw * 1.06, fy, hz)), 32, 32, acol)
                    render.DrawSprite(veh:LocalToWorld(Vector(-hw * 1.06, by, hz)), 32, 32, acol)
                end
                if blinker == 2 or blinker == 3 then
                    render.DrawSprite(veh:LocalToWorld(Vector(hw * 1.06, fy, hz)), 32, 32, acol)
                    render.DrawSprite(veh:LocalToWorld(Vector(hw * 1.06, by, hz)), 32, 32, acol)
                end
            end

            if els then
                local phase = math.floor(CurTime() * 11) % 2 == 0
                local rz = maxs.z + 2
                render.DrawSprite(veh:LocalToWorld(Vector(-16, -4, rz)), phase and 64 or 22, phase and 64 or 22, Color(255, 30, 30, phase and 255 or 90))
                render.DrawSprite(veh:LocalToWorld(Vector(16, -4, rz)), (not phase) and 64 or 22, (not phase) and 64 or 22, Color(35, 110, 255, (not phase) and 255 or 90))
            end
        end
    end)
end
