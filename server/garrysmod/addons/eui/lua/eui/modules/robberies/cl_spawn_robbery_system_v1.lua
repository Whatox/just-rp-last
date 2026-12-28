


--[[

Author: Niwaka
Email: cniwwaka@gmail.com

02/01/2025

--]]

spawns = spawns or {}
spawns.list = spawns.list or {}

net.Receive('spawns:SyncPoints', function(len, ply)
    local unprocessedData = net.ReadTable()
    spawns.list = unprocessedData

    PrintTable(spawns.list)

    print('Synchronized spawns.')
end)



