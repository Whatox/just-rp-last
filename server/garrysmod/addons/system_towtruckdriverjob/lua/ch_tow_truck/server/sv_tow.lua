-- Server side of the tow-truck driver job (server half was missing from the client cache)
util.AddNetworkString("TowTruck_CreateTowTruck")
util.AddNetworkString("TOWTRUCK_RemoveTowTruck")
util.AddNetworkString("TOW_TowTruck_Menu")
util.AddNetworkString("TOW_WarnOwner")
util.AddNetworkString("TOW_SubmitWarning")
util.AddNetworkString("TOW_PayTheFine")
util.AddNetworkString("TOW_PayTowFine")
util.AddNetworkString("TOWCL_PlaceFine")

local CFG = (CH_TowTruck and CH_TowTruck.Config) or {}
local MAX_FINE = tonumber(CFG.MaxFine) or 50000

local trucks = {}   -- [ply] = entity
local towed = {}    -- vehicle -> true

local function Notify(ply, msg, ok)
    if not IsValid(ply) then return end
    ply:ChatPrint("[Эвакуатор] " .. msg)
end

local function IsTowJob(ply)
    if not IsValid(ply) then return false end
    if ply.IsRoot and ply:IsRoot() then return true end
    local job = (ply.getJobTable and ply:getJobTable()) or nil
    if job then
        local name = string.lower(job.name or "")
        local cmd = string.lower(job.command or "")
        if name:find("эваку") or cmd:find("tow") then return true end
    end
    local jn = string.lower((ply.GetJobName and ply:GetJobName()) or "")
    return jn:find("эваку") ~= nil or jn:find("tow") ~= nil
end

local function RemoveTruck(ply)
    local v = trucks[ply]
    if IsValid(v) then v:Remove() end
    trucks[ply] = nil
end

local function SpawnTruck(ply)
    if not IsValid(ply) then return end
    if not IsTowJob(ply) then
        Notify(ply, "Эта работа только для эвакуаторщиков.")
        return
    end
    RemoveTruck(ply)

    local pos = ply:GetPos() + ply:GetForward() * 220 + Vector(0, 0, 40)
    local tr = util.TraceHull({
        start = pos + Vector(0, 0, 40),
        endpos = pos - Vector(0, 0, 120),
        mins = Vector(-60, -60, -20),
        maxs = Vector(60, 60, 60),
        filter = ply,
        mask = MASK_SOLID,
    })
    pos = tr.HitPos + Vector(0, 0, 20)

    local veh = ents.Create("prop_vehicle_jeep")
    if not IsValid(veh) then
        Notify(ply, "Не удалось создать эвакуатор.")
        return
    end

    veh:SetModel(CFG.VehicleModel or "models/sickness/towtruckdr.mdl")
    veh:SetKeyValue("vehiclescript", "scripts/vehicles/jeep_test.txt")
    veh:SetPos(pos)
    veh:SetAngles(Angle(0, ply:EyeAngles().y, 0))
    veh:Spawn()
    veh:Activate()

    if IsValid(veh) then
        if veh.CPPISetOwner then pcall(function() veh:CPPISetOwner(ply) end) end
        trucks[ply] = veh
        ply:Give("tow_attach")
        Notify(ply, "Эвакуатор выдан. Не забудьте поставить его в гараж после работы.")
    end
end

net.Receive("TowTruck_CreateTowTruck", function(_, ply)
    SpawnTruck(ply)
end)

net.Receive("TOWTRUCK_RemoveTowTruck", function(_, ply)
    if not IsValid(ply) then return end
    RemoveTruck(ply)
    Notify(ply, "Эвакуатор убран.")
end)

net.Receive("TOW_SubmitWarning", function(_, ply)
    if not IsValid(ply) then return end
    local ownerSid = net.ReadString()
    local fine = math.Clamp(net.ReadDouble(), 0, MAX_FINE)
    local veh = net.ReadEntity()

    if not IsValid(veh) then return end
    if not IsTowJob(ply) then return end
    if not (veh.CPPIGetOwner and veh:CPPIGetOwner()) then
        Notify(ply, "У этого транспорта нет владельца.")
        return
    end

    veh.TheFine = fine
    veh.TowedBy = ply
    towed[veh] = true

    net.Start("TOWCL_PlaceFine")
    net.WriteEntity(veh)
    net.WriteString(ownerSid)
    net.WriteDouble(fine)
    net.Broadcast()

    local owner = nil
    for _, p in ipairs(player.GetAll()) do
        if p:SteamID() == ownerSid then owner = p break end
    end
    if IsValid(owner) then
        net.Start("TOW_PayTowFine")
        net.WriteDouble(fine)
        net.WriteEntity(veh)
        net.Send(owner)
        owner:ChatPrint("[Эвакуатор] Ваш транспорт эвакуирован. Выкуп: " .. DarkRP.formatMoney(fine))
    end
    Notify(ply, "Штраф выставлен: " .. DarkRP.formatMoney(fine))
end)

net.Receive("TOW_PayTheFine", function(_, ply)
    if not IsValid(ply) then return end
    local veh = net.ReadEntity()
    if not IsValid(veh) then return end
    local fine = tonumber(veh.TheFine) or 0

    if fine <= 0 then
        Notify(ply, "У этого транспорта нет штрафа.")
        return
    end
    local owner = veh.CPPIGetOwner and veh:CPPIGetOwner() or nil
    if owner ~= ply then
        Notify(ply, "Выкуп может оплатить только владелец транспорта.")
        return
    end
    if (ply:getDarkRPVar("money") or 0) < fine then
        Notify(ply, "Недостаточно денег для выкупа: нужно " .. DarkRP.formatMoney(fine))
        return
    end

    ply:addMoney(-fine)
    towed[veh] = nil
    veh.TheFine = nil
    veh.TowedBy = nil

    local ang = Angle(0, ply:EyeAngles().y, 0)
    local pos = ply:GetPos() + ply:GetForward() * 200 + Vector(0, 0, 40)
    veh:SetPos(pos)
    veh:SetAngles(ang)
    veh:SetVelocity(vector_origin)
    Notify(ply, "Транспорт выкуплен за " .. DarkRP.formatMoney(fine) .. ".")
end)

hook.Add("PlayerDisconnected", "TowTruck.Cleanup", function(ply)
    RemoveTruck(ply)
end)

hook.Add("PlayerDeath", "TowTruck.Death", function(ply)
    if trucks[ply] then
        timer.Simple(0.1, function() RemoveTruck(ply) end)
    end
end)
