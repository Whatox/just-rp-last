local hook_Add, net_Send, net_Start, util_AddNetworkString = hook.Add, net.Send, net.Start, util.AddNetworkString

AddCSLuaFile("autorun/sh_rules.lua")
for _, f in ipairs(file.Find("autorun/client/*.lua", "LUA")) do
    if string.StartWith(f, "cl_f4") or f == "cl_crosshair.lua" or f == "cl_donatevgui.lua" or f == "cl_popolnenie.lua" or f == "cl_promocode.lua" or f == "cl_settingsvgui.lua" then
        AddCSLuaFile("autorun/client/" .. f)
    end
end

util_AddNetworkString('F4Menu:VGUI')
util_AddNetworkString('rp.Bodygroups')

hook_Add('ShowSpare2', 'F4Menu:Open', function(p)
    if not IsValid(p) then return end
    net_Start('F4Menu:VGUI')
    net_Send(p)
end)

concommand.Add('f4menu_open', function(p)
    if not IsValid(p) then return end
    net_Start('F4Menu:VGUI')
    net_Send(p)
end)

-- Save & apply player bodygroups/skin selected in F4
net.Receive('rp.Bodygroups', function(_, ply)
    if not IsValid(ply) then return end
    local mdl = net.ReadString()
    local skin = net.ReadUInt(8)
    local count = net.ReadUInt(6)
    local bgs = {}
    for i = 1, count do
        local id = net.ReadUInt(6)
        local val = net.ReadUInt(6)
        bgs[id] = val
    end
    ply._SavedF4Bodygroups = ply._SavedF4Bodygroups or {}
    ply._SavedF4Bodygroups[string.lower(mdl or '')] = { skin = skin, bg = bgs }
    if string.lower(ply:GetModel() or '') == string.lower(mdl or '') then
        ply:SetSkin(skin)
        for id, val in pairs(bgs) do
            ply:SetBodygroup(id, val)
        end
    end
end)

hook_Add('PlayerLoadout', 'F4Menu:ApplySavedBodygroups', function(ply)
    timer.Simple(0.2, function()
        if not IsValid(ply) or not ply._SavedF4Bodygroups then return end
        local d = ply._SavedF4Bodygroups[string.lower(ply:GetModel() or '')]
        if not d then return end
        if d.skin then ply:SetSkin(d.skin) end
        for id, val in pairs(d.bg or {}) do
            ply:SetBodygroup(id, val)
        end
    end)
end)

function resource.AddFolder(dir, recurse, pattern)
    local files, folders = file.Find(dir .. (pattern and ("/" .. pattern) or "/*"), "GAME")
    for i, fname in ipairs(files) do
        resource.AddSingleFile(dir .. "/" .. fname)
    end
    if recurse then
        for i, subdir in ipairs(folders) do
            resource.AddFolder(dir .. "/" .. subdir, recurse, pattern)
        end
    end
end

resource.AddFolder('materials/sincopa/f4menu', false)
resource.AddFolder('resource/fonts', false, '*.ttf')
