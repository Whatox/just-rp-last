-- Server half for just_daynight: drives the shared JDN clock globals and lightstyle
if not SERVER then return end

util.AddNetworkString("jdn.relight")

local DIR = "jdn"
local FILE = DIR .. "/state.json"
local savedHour = 12
local lastSave = 0

local function LoadState()
    if file.Exists(FILE, "DATA") then
        local t = util.JSONToTable(file.Read(FILE, "DATA") or "") or {}
        savedHour = tonumber(t.hour) or 12
    end
end

local function SaveState()
    if not file.Exists(DIR, "DATA") then file.CreateDir(DIR) end
    file.Write(FILE, util.TableToJSON({ hour = JDN.Hour() }, true) or "{}")
end

local function LightFor(h)
    if h >= 6 and h < 18 then return "m" end
    if h >= 18 and h < 21 then return "c" end
    if h >= 4 and h < 6 then return "c" end
    return "f"
end

local function Refresh(forceReset)
    local on = GetConVar("jdn_enabled"):GetBool()
    SetGlobalBool("jdn_on", on)
    SetGlobalFloat("jdn_len", math.max(GetConVar("jdn_daylength"):GetFloat(), 1))

    if forceReset or GetGlobalFloat("jdn_t0", 0) == 0 then
        SetGlobalFloat("jdn_t0", CurTime())
        SetGlobalFloat("jdn_h0", savedHour)
    end

    engine.LightStyle(0, LightFor(JDN.Hour()))
end

hook.Add("InitPostEntity", "JDN.Init", function()
    LoadState()
    Refresh(true)
end)

timer.Create("JDN.Tick", 30, 0, function()
    if not JDN.Enabled() then return end
    local h = JDN.Hour()
    SetGlobalFloat("jdn_t0", CurTime())
    SetGlobalFloat("jdn_h0", h)
    engine.LightStyle(0, LightFor(h))
    if CurTime() - lastSave > 120 then
        lastSave = CurTime()
        SaveState()
    end
end)

cvars.AddChangeCallback("jdn_enabled", function() Refresh(true) end, "JDN.Enabled")
cvars.AddChangeCallback("jdn_daylength", function() Refresh(true) end, "JDN.Length")

concommand.Add("jdn_settime", function(ply, cmd, args)
    if IsValid(ply) and not (ply.IsSuperAdmin and ply:IsSuperAdmin()) then return end
    local h = tonumber(args[1])
    if not h then return end
    SetGlobalFloat("jdn_h0", h % 24)
    SetGlobalFloat("jdn_t0", CurTime())
    engine.LightStyle(0, LightFor(JDN.Hour()))
end)

hook.Add("ShutDown", "JDN.Save", SaveState)
