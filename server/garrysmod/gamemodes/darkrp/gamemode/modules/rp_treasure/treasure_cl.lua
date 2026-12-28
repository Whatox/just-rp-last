-- "gamemodes\\darkrp\\gamemode\\modules\\rp_treasure\\treasure_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Металлоискатель: клиент (находки, анимация копания)
rp.treasure = rp.treasure or {}
local T = rp.treasure
T.MyFinds = T.MyFinds or {}

net.Receive('rp.treasure.Finds', function()
    T.MyFinds = net.ReadTable() or {}
end)

net.Receive('rp.treasure.Anim', function()
    local pl = net.ReadEntity()
    if IsValid(pl) and pl:IsPlayer() then
        pl:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_PLACE, true)
    end
end)

function T.FindsCount()
    local n = 0
    for _, c in pairs(T.MyFinds) do n = n + c end
    return n
end
