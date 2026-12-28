-- Test Bots manager for Web Panel (:2828)
if not SERVER then return end

local function SyncOnlineList()
    local list = {}
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) then
            list[#list + 1] = {
                userid = p:UserID(),
                name = p:Nick(),
                steamid = (p._CustomTestSID and p._CustomTestSID ~= "" and p._CustomTestSID) or p:SteamID(),
                steamid64 = p:SteamID64(),
                is_bot = p:IsBot()
            }
        end
    end
    file.Write("online_players.txt", util.TableToJSON(list))
end

timer.Create("JustTestBots::SyncOnline", 2, 0, SyncOnlineList)
hook.Add("PlayerInitialSpawn", "JustTestBots::Join", function() timer.Simple(0.2, SyncOnlineList) end)
hook.Add("PlayerDisconnected", "JustTestBots::Leave", function() timer.Simple(0.2, SyncOnlineList) end)

concommand.Add("just_bot_add", function(ply, _, args)
    if IsValid(ply) and not (ply.IsAdmin and ply:IsAdmin()) then return end
    local name = tostring(args[1] or "TestBot")
    local sid = tostring(args[2] or "")
    local bot = player.CreateNextBot(name)
    if IsValid(bot) then
        if sid ~= "" then
            bot._CustomTestSID = sid
            bot:SetNWString("TestSteamID", sid)
        end
        timer.Simple(0.2, SyncOnlineList)
        print("[TestBots] Spawned bot: " .. name .. (sid ~= "" and (" (" .. sid .. ")") or ""))
    end
end)

concommand.Add("just_bot_kick", function(ply, _, args)
    if IsValid(ply) and not (ply.IsAdmin and ply:IsAdmin()) then return end
    local uid = tonumber(args[1])
    if not uid then return end
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and p:UserID() == uid then
            p:Kick("Удалён из панели")
            break
        end
    end
    timer.Simple(0.2, SyncOnlineList)
end)

concommand.Add("just_bot_kickall", function(ply)
    if IsValid(ply) and not (ply.IsAdmin and ply:IsAdmin()) then return end
    for _, p in ipairs(player.GetBots()) do
        if IsValid(p) then p:Kick("Все тестовые боты удалены") end
    end
    timer.Simple(0.2, SyncOnlineList)
end)

SyncOnlineList()
