


util.AddNetworkString('eui.bonus:Time')

playerTime = playerTime or {}
timeWinner = timeWinner or {}

hook.Add('PlayerInitialSpawn', 'eui.bonus:PlayerInitialSpawn', function(pl)
    local sid = pl:SteamID64()

    if not timeWinner[sid] then
        playerTime[sid] = playerTime[sid] or 0

        net.Start('eui.bonus:Time')
        net.WriteUInt(playerTime[sid], 16)
        net.WriteUInt(CurTime(), 32)
        net.Send(pl)
    else
        pl:SetNetVar('eui.bonus:Win', true)
    end
end)

timer.Create('eui.bonus:Timer', 60, 0, function()
    for sid, v in next, playerTime do
        if timeWinner[sid] then continue end

        local pl = player.GetBySteamID64(sid)
        if not IsValid(pl) then continue end
        playerTime[sid] = playerTime[sid] + 60
        
        if playerTime[sid] < eui.bonus.time then print(playerTime[sid], eui.bonus.time) continue end
        
        playerTime[sid] = nil
        timeWinner[sid] = true

        eui.bonus.AddWin(pl)
        pl:SetNetVar('eui.bonus:Win', true)
    end
end)



