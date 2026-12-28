-- "addons\\eui\\lua\\eui\\modules\\gangs\\cl_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--[[

Author: tochnonement
Email: tochnonement@gmail.com

26/12/2023

--]]

eui.gang = eui.gang or {}
eui.gang.list = eui.gang.list or {}

local gang = eui.gang

function gang.ChatMessage(...)
    chat.AddText(Color(255, 162, 69), '[Банда] ', color_white, ...)
end

net.Receive('eui.gang:SyncInfo', function()
    local id = net.ReadUInt(16)
    local name = net.ReadString()
    local owner = net.ReadString()

    if (not gang.list[id]) then
        gang.list[id] = {
            data = {}
        }
    end

    local gangData = gang.list[id]

    gangData.id = id
    gangData.name = name
    gangData.owner = owner
end)

net.Receive('eui.gang:SyncDelete', function()
    eui.gang.list[net.ReadUInt(16)] = nil
end)

net.Receive('eui.gang:SyncData', function()
    local id = net.ReadUInt(16)
    local length = net.ReadUInt(32)
    local data = net.ReadData(length)

    if (not gang.list[id]) then
        gang.list[id] = {}
    end

    gang.list[id].data = pon.decode(data)

    if (IsValid(eui_GANG_DASHBOARD)) then
        eui_GANG_DASHBOARD:InitGang(eui.gang.list[id])
    end

    hook.Call('OnGangDataUpdate', nil, id, data)
end)

net.Receive('eui.gang.OnGangCreated', function()
    if (IsValid(eui_F4)) then
        eui_F4:Remove()
    end
end)

net.Receive('eui.gang.OnGangDisbanded', function()
    if (IsValid(eui_F4)) then
        eui_F4:Remove()
    end
end)

-- PrintTable(gang.list)