


AddCSLuaFile() // This will force all players to download this file


hook.Add("VC_canEditAdminSettings", "VC_canEditAdminSettings_RestrictToID", function(ply, default)
	return ply:IsRoot()
end)



