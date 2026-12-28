-- Server half for the death screen UI (was absent from the client cache)
util.AddNetworkString("open_ds")
util.AddNetworkString("close_ds")
util.AddNetworkString("action_ds")

local function Duration()
    return math.max(1, tonumber(SSL3P and SSL3P.Config and SSL3P.Config.Timer) or 20)
end

hook.Add("PlayerDeath", "SSL3P.Open", function(ply)
    if not IsValid(ply) then return end
    ply.SSL3P_DiedAt = CurTime()
    timer.Simple(0.35, function()
        if not IsValid(ply) then return end
        net.Start("open_ds")
        net.WriteUInt(math.min(Duration(), 65535), 16)
        net.Send(ply)
    end)
end)

hook.Add("PlayerSpawn", "SSL3P.Close", function(ply)
    if not IsValid(ply) then return end
    net.Start("close_ds")
    net.Send(ply)
end)

local function Respawn(ply)
    if not IsValid(ply) or not ply:IsPlayer() then return end
    if ply:Alive() then return end
    ply:Spawn()
end

net.Receive("action_ds", function(_, ply)
    local act = net.ReadString()
    if act == "respawn" then
        local died = ply.SSL3P_DiedAt or 0
        if CurTime() - died >= Duration() then
            Respawn(ply)
        end
    elseif act == "timeout" then
        -- countdown finished on the client: allow the respawn button
        ply.SSL3P_Timeout = true
    end
end)
