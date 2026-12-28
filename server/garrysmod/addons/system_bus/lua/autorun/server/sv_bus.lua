-- Server half for the bus stop HUD (client cache only contained the client file)
util.AddNetworkString("bus_updatemarker")
util.AddNetworkString("bus_timerstart")
util.AddNetworkString("bus_reward")

local function FileName()
    return string.format("bus/stops_%s.json", game.GetMap())
end

local function LoadStops()
    if not file.Exists(FileName(), "DATA") then return {} end
    local data = file.Read(FileName(), "DATA")
    local stops = util.JSONToTable(data) or {}
    for _, s in ipairs(stops) do
        if istable(s.pos) then s.pos = Vector(s.pos.x, s.pos.y, s.pos.z) end
    end
    return stops
end

local stops = LoadStops()

local function IsBus(ent)
    if not IsValid(ent) or not ent:IsVehicle() then return false end
    local model = string.lower(ent:GetModel() or "")
    local cls = string.lower(ent:GetClass() or "")
    return model:find("bus", 1, true) ~= nil or cls:find("bus", 1, true) ~= nil
end

local state = {}

hook.Add("PlayerTick", "JustRP.BusStops", function(ply)
    if not IsValid(ply) then return end
    local veh = ply:GetVehicle()
    local inBus = IsBus(veh)

    local st = state[ply]
    if not st then
        st = { next = 1, lastUpdate = 0, timerEnd = 0, lastStop = nil }
        state[ply] = st
    end

    if not inBus or #stops == 0 then
        if st.active then
            st.active = false
            net.Start("bus_updatemarker")
            net.WriteBool(false)
            net.WriteVector(Vector(0, 0, 0))
            net.WriteString("")
            net.Send(ply)
        end
        return
    end

    local stop = stops[st.next]
    if not stop then st.next = 1 stop = stops[1] end
    if not stop or not stop.pos then return end

    if CurTime() >= (st.lastUpdate or 0) then
        st.lastUpdate = CurTime() + 1
        st.active = true
        net.Start("bus_updatemarker")
        net.WriteBool(true)
        net.WriteVector(stop.pos)
        net.WriteString(stop.name or ("Остановка " .. st.next))
        net.Send(ply)
    end

    -- arrival
    if st.pos and st.pos:Distance(stop.pos) < 220 then
        if st.lastStop ~= st.next then
            st.lastStop = st.next
            net.Start("bus_reward")
            net.WriteInt(150, 32)
            net.Send(ply)
            if ply.addMoney then ply:addMoney(150) end
            st.next = st.next + 1
            if st.next > #stops then st.next = 1 end
            st.timerEnd = CurTime() + 20
            net.Start("bus_timerstart")
            net.WriteInt(20, 32)
            net.Send(ply)
        end
    end
    st.pos = veh:GetPos()
end)

hook.Add("PlayerDisconnected", "JustRP.BusStops", function(ply)
    state[ply] = nil
end)

concommand.Add("justrp_bus_reload", function(ply)
    if IsValid(ply) and not (ply.IsRoot and ply:IsRoot()) then return end
    stops = LoadStops()
    for _, p in ipairs(player.GetAll()) do
        net.Start("bus_reward")
        net.WriteInt(0, 32)
        net.Send(p)
    end
end)
