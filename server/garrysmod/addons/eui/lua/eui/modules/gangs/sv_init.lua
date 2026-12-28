-- Server backend for eui.gang (MySQL eui_gangs + nw 'Gang' + full management)
if not SERVER then return end

for _, n in ipairs({
    "eui.gang:Create",
    "eui.gang:SyncInfo",
    "eui.gang:SyncDelete",
    "eui.gang:SyncData",
    "eui.gang.OnGangCreated",
    "eui.gang.OnGangDisbanded",
    "eui.gang:Invite",
    "eui.gang:AcceptInvite",
    "eui.gang:Kick",
    "eui.gang:KickMember",
    "eui.gang:Leave",
    "eui.gang:Disband",
    "eui.gang:SetRank",
    "eui.gang:Rating",
    "eui.gang:PurchaseUpgrade",
    "eui.gang:ChangeStyle",
    "eui.gang:AreaMessage",
    "eui.gang:SyncPublic",
    "eui.gang:Budget",
    "eui.gang:SetAvatar",
    "eui.gang:SetDesc",
    "eui.gang:SetColor",
}) do
    util.AddNetworkString(n)
end

eui.gang = eui.gang or {}
eui.gang.list = eui.gang.list or {}
local gang = eui.gang

local function SyncGangTo(id, target)
    local g = gang.list[id]
    if not g then return end
    net.Start("eui.gang:SyncInfo")
        net.WriteUInt(id, 16)
        net.WriteString(g.name or "")
        net.WriteString(g.owner or "")
    if IsValid(target) then net.Send(target) else net.Broadcast() end

    local encoded = pon.encode(g.data or {})
    net.Start("eui.gang:SyncData")
        net.WriteUInt(id, 16)
        net.WriteUInt(#encoded, 32)
        net.WriteData(encoded, #encoded)
    if IsValid(target) then net.Send(target) else net.Broadcast() end
end

local function SaveGang(id)
    local g = gang.list[id]
    if not g or not rp or not rp._Stats then return end
    local json = util.TableToJSON(g.data or {}) or "{}"
    rp._Stats:Query("REPLACE INTO eui_gangs (id, name, ownerID, data) VALUES (?, ?, ?, ?);", id, g.name, g.owner, json)
end

local function FindPlayerGang(sid64)
    for id, g in pairs(gang.list) do
        if g.owner == sid64 then return id end
        if g.data and g.data.members and g.data.members[sid64] ~= nil then return id end
    end
    return nil
end

hook.Add("InitPostEntity", "eui.gang.LoadDB", function()
    if not rp or not rp._Stats then return end
    rp._Stats:Query("SELECT * FROM eui_gangs;", function(rows)
        for _, r in ipairs(rows or {}) do
            local id = tonumber(r.id)
            if id then
                local d = util.JSONToTable(r.data or "") or {}
                d.members = d.members or {}
                d.budget = tonumber(d.budget) or tonumber(d.balance) or 0
                d.balance = nil
                local clean = {}
                for k, v in pairs(d.members) do
                    local ks = tostring(k)
                    if string.match(ks, "^7656%d+$") then
                        clean[ks] = istable(v) and (v.rank or eui.gang.rank.LEADER) or (tonumber(v) or 0)
                    end
                end
                d.members = clean
                if r.ownerID and d.members[r.ownerID] == nil then
                    d.members[r.ownerID] = eui.gang.rank.LEADER
                end
                gang.list[id] = { id = id, name = r.name, owner = r.ownerID, data = d }
            end
        end
    end)
end)

hook.Add("PlayerInitialSpawn", "eui.gang.SyncPlayer", function(ply)
    timer.Simple(3, function()
        if not IsValid(ply) or ply:IsBot() then return end
        for id, _ in pairs(gang.list) do
            SyncGangTo(id, ply)
        end
        local gid = FindPlayerGang(ply:SteamID64())
        if gid then ply:SetNetVar("Gang", gid) end
    end)
end)

net.Receive("eui.gang:Create", function(_, ply)
    if not IsValid(ply) then return end
    local name = string.Trim(net.ReadString() or "")
    local minLen = (gang.cfg and gang.cfg.minNameLength) or 3
    local maxLen = (gang.cfg and gang.cfg.maxNameLength) or 20
    if #name < minLen or #name > maxLen then
        if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Название должно быть от " .. minLen .. " до " .. maxLen .. " символов.") end
        return
    end
    if FindPlayerGang(ply:SteamID64()) then
        if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Вы уже состоите в организации!") end
        return
    end
    local cost = (gang.cfg and gang.cfg.creationPrice) or 50000
    if ply.CanAfford and not ply:CanAfford(cost) then
        if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Недостаточно средств (" .. rp.FormatMoney(cost) .. ").") end
        return
    end
    if ply.AddMoney then ply:AddMoney(-cost, "Создание организации") end

    local newId = 1
    while gang.list[newId] do newId = newId + 1 end
    local sid = ply:SteamID64()
    gang.list[newId] = {
        id = newId, name = name, owner = sid,
        data = { members = { [sid] = eui.gang.rank.LEADER }, pts = 0, budget = 0, upgrades = {}, styles = {} }
    }
    SaveGang(newId)
    SyncGangTo(newId)
    ply:SetNetVar("Gang", newId)
    net.Start("eui.gang.OnGangCreated") net.Send(ply)
    if rp and rp.Notify then rp.Notify(ply, NOTIFY_SUCCESS, "Организация «" .. name .. "» создана!") end
end)

net.Receive("eui.gang:Disband", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    if not gid or not gang.list[gid] or gang.list[gid].owner ~= ply:SteamID64() then return end
    gang.list[gid] = nil
    if rp and rp._Stats then rp._Stats:Query("DELETE FROM eui_gangs WHERE id = ?;", gid) end
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and p:GetNetVar("Gang") == gid then p:SetNetVar("Gang", nil) end
    end
    net.Start("eui.gang:SyncDelete") net.WriteUInt(gid, 16) net.Broadcast()
    net.Start("eui.gang.OnGangDisbanded") net.Send(ply)
end)

net.Receive("eui.gang:Leave", function(_, ply)
    if not IsValid(ply) then return end
    local sid = ply:SteamID64()
    local gid = FindPlayerGang(sid)
    local g = gid and gang.list[gid]
    if not g or g.owner == sid then return end
    g.data.members[sid] = nil
    ply:SetNetVar("Gang", nil)
    SaveGang(gid)
    SyncGangTo(gid)
end)

net.Receive("eui.gang:Rating", function(_, ply)
    if not IsValid(ply) then return end
    local rows = {}
    for id, g in pairs(gang.list) do
        rows[#rows + 1] = { id = id, name = g.name, pts = (g.data and g.data.pts) or 0, avatar = (g.data and g.data.avatar) or "" }
    end
    table.sort(rows, function(a, b) return a.pts > b.pts end)
    local myGid = FindPlayerGang(ply:SteamID64())
    local myPlace, myPts = 0, 0
    for idx, r in ipairs(rows) do
        if r.id == myGid then myPlace = idx myPts = r.pts break end
    end
    local sendCnt = math.min(#rows, 10)
    net.Start("eui.gang:Rating")
        net.WriteUInt(sendCnt, 5)
        for i = 1, sendCnt do
            net.WriteUInt(rows[i].id, 16)
            net.WriteString(rows[i].name or "")
            net.WriteUInt(rows[i].pts or 0, 32)
            net.WriteString(rows[i].avatar or "")
        end
        net.WriteUInt(myPlace, 16)
        net.WriteUInt(myPts, 32)
        net.WriteUInt(#rows, 16)
    net.Send(ply)
end)

net.Receive("eui.gang:PurchaseUpgrade", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g then return end
    local upgId = net.ReadString()
    local upg = gang.upgrades and gang.upgrades[upgId]
    if not upg then return end
    g.data.upgrades = g.data.upgrades or {}
    if g.data.upgrades[upgId] then return end
    local price = tonumber(upg.price) or 0
    if ply.CanAfford and not ply:CanAfford(price) then
        if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Недостаточно средств!") end
        return
    end
    if ply.AddMoney then ply:AddMoney(-price, "Улучшение банды") end
    g.data.upgrades[upgId] = true
    SaveGang(gid)
    SyncGangTo(gid)
    if rp and rp.Notify then rp.Notify(ply, NOTIFY_SUCCESS, "Улучшение «" .. tostring(upg.name or upgId) .. "» куплено!") end
end)

net.Receive("eui.gang:ChangeStyle", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g then return end
    local sid = net.ReadString()
    local st = gang.styles and gang.styles[sid]
    if not st then return end
    g.data.styles = g.data.styles or {}
    if not g.data.styles[sid] then
        local price = tonumber(st.price) or 0
        if ply.CanAfford and not ply:CanAfford(price) then
            if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Недостаточно средств!") end
            return
        end
        if ply.AddMoney then ply:AddMoney(-price, "Стиль банды") end
        g.data.styles[sid] = true
    end
    g.data.style = sid
    SaveGang(gid)
    SyncGangTo(gid)
    if rp and rp.Notify then rp.Notify(ply, NOTIFY_SUCCESS, "Стиль банды обновлён!") end
end)

net.Receive("eui.gang:KickMember", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g or g.owner ~= ply:SteamID64() then return end
    local targetSid = net.ReadString()
    if targetSid == g.owner then return end
    g.data.members[targetSid] = nil
    local tp = player.GetBySteamID64(targetSid)
    if IsValid(tp) then tp:SetNetVar("Gang", nil) end
    SaveGang(gid)
    SyncGangTo(gid)
end)

net.Receive("eui.gang:SetRank", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g or g.owner ~= ply:SteamID64() then return end
    local targetSid = net.ReadString()
    local newRank = net.ReadUInt(4)
    if targetSid == g.owner or not g.data.members[targetSid] then return end
    g.data.members[targetSid] = newRank
    SaveGang(gid)
    SyncGangTo(gid)
end)

net.Receive("eui.gang:Budget", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g then return end
    local act = net.ReadUInt(2)
    local amt = math.max(0, net.ReadUInt(32))
    if amt <= 0 then return end
    g.data.budget = g.data.budget or 0
    if act == 1 then
        if ply.CanAfford and not ply:CanAfford(amt) then return end
        if ply.AddMoney then ply:AddMoney(-amt, "Взнос в организацию") end
        g.data.budget = g.data.budget + amt
    elseif act == 2 then
        if g.owner ~= ply:SteamID64() or g.data.budget < amt then return end
        g.data.budget = g.data.budget - amt
        if ply.AddMoney then ply:AddMoney(amt, "Снятие из организации") end
    end
    SaveGang(gid)
    SyncGangTo(gid)
end)

net.Receive("eui.gang:SetAvatar", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g or g.owner ~= ply:SteamID64() then return end
    g.data.avatar = string.sub(net.ReadString() or "", 1, 256)
    SaveGang(gid)
    SyncGangTo(gid)
end)

net.Receive("eui.gang:SetDesc", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g or g.owner ~= ply:SteamID64() then return end
    g.data.desc = string.sub(net.ReadString() or "", 1, 512)
    SaveGang(gid)
    SyncGangTo(gid)
end)

net.Receive("eui.gang:SetColor", function(_, ply)
    if not IsValid(ply) then return end
    local gid = FindPlayerGang(ply:SteamID64())
    local g = gid and gang.list[gid]
    if not g or g.owner ~= ply:SteamID64() then return end
    g.data.color = Color(net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8))
    SaveGang(gid)
    SyncGangTo(gid)
end)

-- Capture areas loader & admin commands (gang_addarea / gang_delarea)
local function LoadAndSyncAreas()
    if not rp or not rp._Stats then return end
    rp._Stats:Query("SELECT * FROM eui_gang_areas;", function(rows)
        local areas = {}
        for _, r in ipairs(rows or {}) do
            local id = tonumber(r.id)
            if id then
                areas[id] = {
                    id = id,
                    name = r.name or ("Точка #" .. id),
                    owner = tonumber(r.owner) or 0,
                    xMin = tonumber(r.xMin) or 0,
                    yMin = tonumber(r.yMin) or 0,
                    zMin = tonumber(r.zMin) or 0,
                    xMax = tonumber(r.xMax) or 0,
                    yMax = tonumber(r.yMax) or 0,
                    zMax = tonumber(r.zMax) or 0,
                }
                SetGlobalInt("AreaOwner_" .. id, areas[id].owner)
            end
        end
        nw.SetGlobal("GangCaptureAreas", areas)
    end)
end

hook.Add("InitPostEntity", "eui.gang.LoadAreas", LoadAndSyncAreas)

concommand.Add("gang_addarea", function(ply, _, args)
    if IsValid(ply) and not (ply.IsAdmin and ply:IsAdmin()) then return end
    if not IsValid(ply) then return end
    local name = tostring(args[1] or "Точка захвата")
    local rad = math.Clamp(tonumber(args[2]) or 350, 100, 2000)
    local p = ply:GetPos()
    local areas = nw.GetGlobal("GangCaptureAreas") or {}
    local newId = 1
    while areas[newId] do newId = newId + 1 end
    local x1, y1, z1 = p.x - rad, p.y - rad, p.z - 20
    local x2, y2, z2 = p.x + rad, p.y + rad, p.z + 220
    if rp and rp._Stats then
        rp._Stats:Query("INSERT INTO eui_gang_areas (id, name, owner, xMin, yMin, zMin, xMax, yMax, zMax) VALUES (?, ?, 0, ?, ?, ?, ?, ?, ?);",
            newId, name, x1, y1, z1, x2, y2, z2)
    end
    areas[newId] = { id = newId, name = name, owner = 0, xMin = x1, yMin = y1, zMin = z1, xMax = x2, yMax = y2, zMax = z2 }
    SetGlobalInt("AreaOwner_" .. newId, 0)
    nw.SetGlobal("GangCaptureAreas", areas)
    ply:ChatPrint("[Банды] Точка «" .. name .. "» (ID " .. newId .. ", радиус " .. rad .. ") создана!")
end)

concommand.Add("gang_delarea", function(ply, _, args)
    if IsValid(ply) and not (ply.IsAdmin and ply:IsAdmin()) then return end
    local id = tonumber(args[1])
    if not id then return end
    local areas = nw.GetGlobal("GangCaptureAreas") or {}
    areas[id] = nil
    nw.SetGlobal("GangCaptureAreas", areas)
    if rp and rp._Stats then
        rp._Stats:Query("DELETE FROM eui_gang_areas WHERE id = ?;", id)
    end
    if IsValid(ply) then ply:ChatPrint("[Банды] Точка ID " .. id .. " удалена.") end
end)
