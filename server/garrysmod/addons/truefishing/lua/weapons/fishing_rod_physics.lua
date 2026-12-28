-- auto-generated flat loader for folder SWEP "fishing_rod_physics"
local dir = "weapons/fishing_rod_physics"
SWEP = SWEP or {}
if not SWEP.Primary then SWEP.Primary = {} end
if not SWEP.Secondary then SWEP.Secondary = {} end
if SERVER then
    if file.Exists(dir .. "/shared.lua", "LUA") then AddCSLuaFile(dir .. "/shared.lua") end
    if file.Exists(dir .. "/cl_init.lua", "LUA") then AddCSLuaFile(dir .. "/cl_init.lua") end
end
if file.Exists(dir .. "/shared.lua", "LUA") then include(dir .. "/shared.lua") end
if SERVER and file.Exists(dir .. "/init.lua", "LUA") then include(dir .. "/init.lua") end
