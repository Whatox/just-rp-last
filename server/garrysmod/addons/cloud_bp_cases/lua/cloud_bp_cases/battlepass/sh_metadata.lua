-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\battlepass\\sh_metadata.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local IsValid = IsValid
local tonumber = tonumber
local tostring = tostring
local tobool = tobool
local pairs = pairs
local unpack = unpack
local string_Split = string.Split
local table_Count = table.Count
local util_TableToJSON = util.TableToJSON
local util_JSONToTable = util.JSONToTable
local sql_Query = sql.Query
local sql_SQLStr = sql.SQLStr
local net_Start = net.Start
local net_WriteString = net.WriteString
local net_WriteBool = net.WriteBool
local net_WriteType = net.WriteType
local net_WriteUInt = net.WriteUInt
local net_Send = net.Send
local net_Broadcast = net.Broadcast
local net_ReadString = net.ReadString
local net_ReadBool = net.ReadBool
local net_ReadType = net.ReadType
local net_ReadUInt = net.ReadUInt
local player_GetBySteamID64 = player.GetBySteamID64
local player_Iterator = player.Iterator
local hook_Add = hook.Add
local hook_Remove = hook.Remove
local typeid = TypeID
local format = string.format

metadata = metadata or { stored = {} }

nw.Register('BP:Data'):Write(net.WriteTable):Read(net.ReadTable):SetLocalPlayer()
nw.Register('BP:AccessData'):Write(net.WriteTable):Read(net.ReadTable):SetLocalPlayer()
nw.Register('BP:Access'):Write(net.WriteBool):Read(net.ReadBool):SetLocalPlayer()
nw.Register('BP:Task'):Write(net.WriteTable):Read(net.ReadTable):SetLocalPlayer()

local stored = metadata.stored
local pcache = {}

local safety_types = {
    [1]   = { e = tostring, d = tobool },
    [3]   = { e = tostring, d = tonumber },
    [5]   = { e = util_TableToJSON, d = util_JSONToTable },
    [11]  = { e = tostring, d = function(ang) return Angle(unpack(string_Split(ang, " "))) end },
    [10]  = { e = tostring, d = function(vec) return Vector(unpack(string_Split(vec, " "))) end },
    [255] = { e = tostring, d = function(rgb) return Color(unpack(string_Split(rgb, " "))) end }
}

local function EncodeData(value, val_type)
    local encoder = safety_types[val_type]
    return encoder and encoder.e(value) or value
end

local function DecodeData(value, val_type)
    local decoder = safety_types[val_type]
    return decoder and decoder.d(value) or value
end

local function GetCachedPlayer(sid64)
    local ply = pcache[sid64]
    if IsValid(ply) then return ply end
    ply = player_GetBySteamID64(sid64)
    pcache[sid64] = ply
    return ply
end

local PLAYER = FindMetaTable("Player")

function metadata.Get(sid64, key, def)
    local p_stored = stored[sid64]
    if p_stored and p_stored[key] ~= nil then
        return p_stored[key]
    end
    return def
end

function PLAYER:GetMetadata(key, def)
    return metadata.Get(self:SteamID64(), key, def)
end

function metadata.Wait(ply, cback)
    if ply.IsFullyMetadataLoaded then 
        cback(ply)
        return 
    end
    ply.MetadataWait = ply.MetadataWait or {}
    ply.MetadataWait[#ply.MetadataWait + 1] = cback
end

if SERVER then
    util.AddNetworkString("Metadata::Sync")

    sql_Query([[CREATE TABLE IF NOT EXISTS `metadata`(
        `sid64` CHAR(17) NOT NULL,
        `key` TINYTEXT,
        `value` BIGTEXT,
        `type` TINYINT
    )]])

    local function Sync(ply, key, recipients)
        local sid64 = ply:SteamID64()
        local p_stored = stored[sid64] or {}
        
        net_Start("Metadata::Sync")
        net_WriteString(sid64)
        net_WriteBool(key ~= nil)
        
        if key then
            net_WriteString(key)
            net_WriteType(p_stored[key])
        else
            net_WriteUInt(table_Count(p_stored), 10)
            for k, v in pairs(p_stored) do
                net_WriteString(k)
                net_WriteType(v)
            end
        end

        if recipients then
            net_Send(recipients)
        else
            net_Broadcast()
        end
    end

    PLAYER.SyncMetadata = Sync

    local sql_update = "UPDATE `metadata` SET `value` = %s, `type` = %s WHERE `sid64` = %s AND `key` = %s"
    local sql_insert = "INSERT INTO `metadata` VALUES(%s, %s, %s, %s)"

    function metadata.Set(sid64, key, value, recipients, nosave)
        local ply = GetCachedPlayer(sid64)
        
        if IsValid(ply) then
            stored[sid64] = stored[sid64] or {}
            stored[sid64][key] = value
            Sync(ply, key, recipients)
        end

        if nosave then return end

        local safe_sid64 = sql_SQLStr(sid64)
        local safe_key = sql_SQLStr(key)

        if value == nil then
            sql_Query("DELETE FROM `metadata` WHERE `sid64` = " .. safe_sid64 .. " AND `key` = " .. safe_key)
        else
            local val_type = typeid(value)
            local encoded_val = sql_SQLStr(EncodeData(value, val_type))
            
            local exists = sql_Query("SELECT 1 FROM `metadata` WHERE `sid64` = " .. safe_sid64 .. " AND `key` = " .. safe_key)
            
            if exists then
                sql_Query(format(sql_update, encoded_val, val_type, safe_sid64, safe_key))
            else
                sql_Query(format(sql_insert, safe_sid64, safe_key, encoded_val, val_type))
            end
        end
    end

    function PLAYER:SetMetadata(key, value, recipients, nosave)
        metadata.Set(self:SteamID64(), key, value, recipients, nosave)
    end

    hook_Add("PlayerInitialSpawn", "Metadata::Sync", function(ply)
        local sid64 = ply:SteamID64()
        local safe_sid64 = sql_SQLStr(sid64)
        local data = sql_Query("SELECT `key`, `value`, `type` FROM `metadata` WHERE `sid64` = " .. safe_sid64)
        
        local nstored = {}
        if data then
            for _, v in pairs(data) do
                nstored[v.key] = DecodeData(v.value, tonumber(v.type))
            end
        end

        stored[sid64] = nstored
        ply.IsFullyMetadataLoaded = true

        for _, other_ply in player_Iterator() do
            if other_ply ~= ply then
                Sync(other_ply, nil, ply)
            end
        end

        Sync(ply, nil)

        local mdwait = ply.MetadataWait
        if mdwait then
            for i = 1, #mdwait do
                mdwait[i](ply)
            end
            ply.MetadataWait = nil
        end
    end)

    hook_Add("PlayerDisconnected", "Metadata::Clear", function(ply)
        if ply.IsFullyMetadataLoaded then
            local sid64 = ply:SteamID64()
            pcache[sid64] = nil
            stored[sid64] = nil
        end
    end)

else

    net.Receive("Metadata::Sync", function()
        local sid64 = net_ReadString()
        stored[sid64] = stored[sid64] or {}
        
        if net_ReadBool() then
            stored[sid64][net_ReadString()] = net_ReadType()
        else
            local p_stored = stored[sid64]
            local count = net_ReadUInt(10)
            for i = 1, count do
                p_stored[net_ReadString()] = net_ReadType()
            end
        end
    end)

end