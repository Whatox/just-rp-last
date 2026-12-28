-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\battlepass\\core\\sh_battlepass.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
nw.Register('CloudPass::lvl'):Write(net.WriteUInt, 16):Read(net.ReadUInt, 16):SetPlayer()
nw.Register('CloudPass::exp'):Write(net.WriteUInt, 32):Read(net.ReadUInt, 32):SetPlayer()
nw.Register('CloudPass::premium'):Write(net.WriteBool):Read(net.ReadBool):SetPlayer()

local PLAYER = FindMetaTable('Player')

function PLAYER:CloudPassPrem()
    return self:GetNetVar('CloudPass::premium', false)  
end

function PLAYER:CloudPassLVL()
    return self:GetNetVar('CloudPass::lvl', 1)  
end

function PLAYER:CloudPassEXP()
    return self:GetNetVar('CloudPass::exp', 0)  
end