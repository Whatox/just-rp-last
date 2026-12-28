if not SERVER then return end

util.AddNetworkString('CloudPass::ClaimReward')
util.AddNetworkString('CloudPass::RerollTask')
util.AddNetworkString('CloudPass::BackToF4')

local PLAYER = FindMetaTable('Player')

local function LoadPlayerBP(pl)
    if not IsValid(pl) then return end
    pl:SetNetVar('CloudPass::lvl', 1)
    pl:SetNetVar('CloudPass::exp', 0)
    pl:SetNetVar('CloudPass::premium', false)
    if not rp._Stats then return end
    local sid = pl:SteamID64()
    rp._Stats:Query('SELECT * FROM battlepass WHERE steamid = ? LIMIT 1;', sid, function(rows)
        if not IsValid(pl) then return end
        if rows and rows[1] then
            pl:SetNetVar('CloudPass::lvl', tonumber(rows[1].lvl) or 1)
            pl:SetNetVar('CloudPass::exp', tonumber(rows[1].exp) or 0)
            pl:SetNetVar('CloudPass::premium', (tonumber(rows[1].premium) or 0) == 1)
        else
            rp._Stats:Query('INSERT IGNORE INTO battlepass (steamid, lvl, exp, premium) VALUES (?, 1, 0, 0);', sid)
        end
    end)
end

hook.Add('PlayerInitialSpawn', 'CloudPass::InitPlayer', function(pl)
    timer.Simple(2, function() LoadPlayerBP(pl) end)
end)

function PLAYER:AddBPExp(amt)
    amt = math.max(0, math.floor(tonumber(amt) or 0))
    if amt <= 0 then return end
    local lvl = self:CloudPassLVL()
    local exp = self:CloudPassEXP() + amt
    local maxLvl = (CloudBP and CloudBP.Config and CloudBP.Config.Levels) or 100
    while exp >= 1000 and lvl < maxLvl do
        exp = exp - 1000
        lvl = lvl + 1
    end
    self:SetNetVar('CloudPass::lvl', lvl)
    self:SetNetVar('CloudPass::exp', exp)
    if rp._Stats then
        rp._Stats:Query('UPDATE battlepass SET lvl = ?, exp = ? WHERE steamid = ?;', lvl, exp, self:SteamID64())
    end
end

net.Receive('CloudPass::BackToF4', function(_, pl)
    if not IsValid(pl) then return end
    net.Start('F4Menu:VGUI')
    net.Send(pl)
end)

net.Receive('CloudPass::ClaimReward', function(_, pl)
    if not IsValid(pl) then return end
    local isPrem = net.ReadBool()
    local lvl = net.ReadUInt(8)
    if pl:CloudPassLVL() < lvl then return end
    if isPrem and not pl:CloudPassPrem() then return end
    local rewards = CloudBP and CloudBP.Config and CloudBP.Config.Rewards and (isPrem and CloudBP.Config.Rewards.Premium or CloudBP.Config.Rewards.Free)
    if not rewards then return end
    local item
    for _, r in pairs(rewards) do
        if r.lvl == lvl then item = r break end
    end
    if not item then return end
    local claimed = pl:GetNetVar('BP:Data') or {}
    local key = (isPrem and 'P_' or 'F_') .. tostring(lvl)
    if claimed[key] then return end
    claimed[key] = true
    pl:SetNetVar('BP:Data', claimed)
    if pl.SetMetadata then pl:SetMetadata('BPClaim_' .. key, true) end
    if item.func then pcall(item.func, pl) end
    if rp and rp.Notify then rp.Notify(pl, NOTIFY_SUCCESS, 'Получена награда БП: ' .. tostring(item.name or lvl)) end
end)

net.Receive('CloudPass::RerollTask', function(_, pl)
    if not IsValid(pl) then return end
    local _ = net.ReadUInt(8)
end)
