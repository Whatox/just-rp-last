


local db = rp._Stats

db:Query('CREATE TABLE IF NOT EXISTS `eui_battlepass` (sid BIGINT(20), lvl INTEGER NOT NULL, exp INTEGER NOT NULL, reward TEXT NOT NULL, buy BOOL NOT NULL)')

local plMeta = FindMetaTable('Player')

function plMeta:SetBPLvl(lvl)
    db:Query('UPDATE `eui_battlepass` SET lvl = ? WHERE sid = ?', lvl, self:SteamID64(), function()
        self:SetNetVar('eui.BpLvl', lvl)
    end)
end

function plMeta:SetBPExp(exp)
    local new = self:GetBPExp() + exp
    local lvl = 0

    while new >= eui.battlepass.exp do
        lvl = lvl + 1
        new = new - eui.battlepass.exp
    end

    if lvl > 0 then
        self:SetBPLvl(self:GetBPLvl() + lvl)
    end

    db:Query('UPDATE `eui_battlepass` SET exp = ? WHERE sid = ?', new, self:SteamID64(), function()
        self:SetNetVar('eui.BpExp', new)
    end)
end

function plMeta:SetBPMissions(tbl)
    eui.battlepass.missionsProgress[self:SteamID()] = tbl
    self:SetNetVar('eui.BpMissions', tbl)
end

function plMeta:SetBPRewards(tbl)
    db:Query('UPDATE `eui_battlepass` SET reward = ? WHERE sid = ?', pon.encode(tbl), self:SteamID64(), function()
        self:SetNetVar('eui.BpTakes', tbl)
    end)
end

function plMeta:SetBPPremium()
    db:Query('UPDATE `eui_battlepass` SET buy = ? WHERE sid = ?', 1, self:SteamID64(), function()
        self:SetNetVar('eui.BpIsPremium', true)
    end)
end

function eui.battlepass.GetBPDatabase(pl, func)
    db:Query('SELECT * FROM `eui_battlepass` WHERE sid = ?', pl:SteamID64(), function(data)
        func(data and data[1])
    end)
end

hook.Add('PlayerInitialSpawn', 'eui.battlepass:PlayerInitialSpawn', function(pl)
    eui.battlepass.GetBPDatabase(pl, function(data)
        if not IsValid(pl) or not pl:IsPlayer() then return end
        
        eui.battlepass.missionsProgress[pl:SteamID()] = eui.battlepass.missionsProgress[pl:SteamID()] or {}
        if data then 
            pl:SetNetVar('eui.BpLvl', data.lvl)
            pl:SetNetVar('eui.BpExp', data.exp)
            pl:SetNetVar('eui.BpMissions', eui.battlepass.missionsProgress[pl:SteamID()])
            pl:SetNetVar('eui.BpTakes', pon.decode(data.reward))
            pl:SetNetVar('eui.BpIsPremium', tobool(data.buy))

            return 
        end
  
        db:Query('INSERT INTO `eui_battlepass` VALUES (?, ?, ?, ?, ?)',
            pl:SteamID64(),
            0,
            0,
            pon.encode({}),
            0,
            function()
                pl:SetNetVar('eui.BpLvl', 0)
                pl:SetNetVar('eui.BpExp', 0)
                pl:SetNetVar('eui.BpMissions', eui.battlepass.missionsProgress[pl:SteamID()])
                pl:SetNetVar('eui.BpTakes', {})
                pl:SetNetVar('eui.BpIsPremium', false)
            end
        )
    end)
end)



