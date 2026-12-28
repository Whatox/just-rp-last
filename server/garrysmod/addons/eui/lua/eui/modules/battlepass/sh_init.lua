


eui.battlepass = eui.battlepass or {}

local plMeta = FindMetaTable('Player')

function plMeta:GetBPLvl()
    return self:GetNetVar('eui.BpLvl', 0)
end

function plMeta:GetBPExp()
    return self:GetNetVar('eui.BpExp', 0)
end

function plMeta:GetBPMissions()
    return self:GetNetVar('eui.BpMissions')
end

function plMeta:GetBPRewards()
    return self:GetNetVar('eui.BpTakes')
end

function plMeta:IsBPPremium()
    return self:GetNetVar('eui.BpIsPremium')
end

nw.Register('eui.BpLvl')
:Write(net.WriteUInt, 8)
:Read(net.ReadUInt, 8)
:SetLocalPlayer()

nw.Register('eui.BpExp')
:Write(net.WriteUInt, 17)
:Read(net.ReadUInt, 17)
:SetLocalPlayer()

nw.Register('eui.BpMissions')
:Write(net.WriteTable)
:Read(net.ReadTable)
:SetLocalPlayer()

nw.Register('eui.BpTakes')
:Write(net.WriteTable)
:Read(net.ReadTable)
:SetLocalPlayer()

nw.Register('eui.BpIsPremium')
:Write(net.WriteBool)
:Read(net.ReadBool)
:SetLocalPlayer()



