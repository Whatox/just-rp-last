-- "gamemodes\\darkrp\\gamemode\\core\\interact\\ping_system_load.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
PIS = {}

local loader = Nexus:Loader()
loader:SetName("Ping system")
loader:SetColor(Color(48, 100, 255))
loader:SetAcronym("PIS")
loader:RegisterAcronym()
loader:SetLoadDirectory("darkrp/gamemode/core/interact/ping_system")
loader:Load("core", "SHARED", true)
loader:Load("config", "SHARED", true)
plib.IncludeSH("ping_system/config/config.lua")
plib.IncludeSH("ping_system/misc/api.lua")
loader:Load("vgui", "CLIENT", true)
plib.IncludeCL("ping_system/vgui/circle_menu_cl.lua")
loader:Load("ping_rendering", "CLIENT", true)
loader:Load("misc", "SHARED", true)
loader:Load("networking", "CLIENT", true, {
	["server_sv.lua"] = true
})
loader:Load("networking", "SERVER", true, {
	["client_cl.lua"] = true
})
loader:Load("gamemodes", "SHARED", true)

for i, v in pairs(PIS.Gamemodes) do
	if (v:GetDetectionCondition()()) then
		PIS.Gamemode = v
	end
end

if (!PIS.Gamemode) then
	for i, v in pairs(PIS.Gamemodes) do
		if (v:GetID() == "backup") then
			PIS.Gamemode = v
			break
		end
	end
end

loader:GetLoadMessage("SHARED", PIS.Gamemode:GetName())
loader:Register()

if (Nexus) then
	hook.Add("Nexus.PostLoaded", "PingSystem", Load)
end