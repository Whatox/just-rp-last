--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_vehsound_fix.lua <
    > Callstack:  <
]]

-- Машина исчезла (сдали, продали, удалили) — останавливаем все её звуки: сирену, сигнал, мотор.
local function stopAll(t, depth, seen)
    if depth > 3 or seen[t] then return end
    seen[t] = true
    for _, v in pairs(t) do
        local kind = type(v)
        if kind == 'CSoundPatch' then
            v:Stop()
        elseif kind == 'IGModAudioChannel' then
            if IsValid(v) then v:Stop() end
        elseif kind == 'table' then
            stopAll(v, depth + 1, seen)
        end
    end
end

hook.Add('EntityRemoved', 'rp.VehicleSoundFix', function(ent, fullUpdate)
    if fullUpdate or not ent:IsVehicle() then return end
    local t = ent:GetTable()
    if t then pcall(stopAll, t, 1, {}) end
end)

