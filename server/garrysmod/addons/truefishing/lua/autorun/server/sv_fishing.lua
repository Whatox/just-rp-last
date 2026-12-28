-- Server half for TrueFishing config sync
util.AddNetworkString("FishAskConfig")
util.AddNetworkString("FishConfigUpdate")

local function BuildConfig()
    local out = {}
    local tf = TrueFish or {}
    for k, v in pairs(tf) do
        local t = type(v)
        if t == "boolean" or t == "number" or t == "string" then
            out[#out + 1] = { k, v }
        end
    end
    table.sort(out, function(a, b) return a[1] < b[1] end)
    return out
end

net.Receive("FishAskConfig", function(_, ply)
    if not IsValid(ply) then return end
    local cfg = BuildConfig()
    net.Start("FishConfigUpdate")
    net.WriteUInt(math.min(#cfg, 63), 6)
    for i = 1, math.min(#cfg, 63) do
        net.WriteString(cfg[i][1])
        net.WriteType(cfg[i][2])
    end
    net.Send(ply)
end)
