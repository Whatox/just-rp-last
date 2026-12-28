


local allowed = {
 --    ["STEAM_0:1:59499199"] = true, -- Kuchiki тупой даун
}

local tempallowed = {}

-- for i, v in player.Iterator() do
-- 	if not allowed[v:SteamID()] then
-- 		RunConsoleCommand('disconnect')
-- 	end
-- end

local whitelist = false
local message = [[

Технические Работы!

-------------------------------------
Время входа: %s
SteamID: %s
-------------------------------------

]]

concommand.Add("whitelist_tempadd", function(ply, cmd, args)
	if IsValid(ply) then
		if ply:IsRoot() then
			--local _, endpos, sid = args:find("^(STEAM_%d:%d:%d+) (%d+)")
			local steamid = args[1]
			if !steamid and steamid == '' then
				ply:SendLua([[
					chat.AddText(Color(255, 140, 0), "[JUSTRP] ", color_white, "Формат должен быть whitelist_tempadd STEAM_0:1:2345678!")
				]])
				return
			end

			allowed[steamid] = true
			tempallowed[steamid] = true
			ply:SendLua([[
				chat.AddText(Color(255, 140, 0), "[JUSTRP] ", color_white, "Успешно!")
			]])
		end
	end
end)

concommand.Add("whitelist_start", function(pl, cmd, args)
	if ply:IsRoot() then
		if !whitelist then
			whitelist = true
			-- chat.AddText
		else
			if IsValid(ply) then
				ply:SendLua([[
					chat.AddText(Color(255, 140, 0), "[JUSTRP] ", color_white, "WhiteList уже включен!")
				]])
			end
		end
	end
end)

hook.Add("CheckPassword", "Just_WhiteList", function(steamid)
	if whitelist then
		if not allowed[util.SteamIDFrom64(steamid)] then
			local time = os.date('%d/%m/%y - %H:%M', os.time())
			return false, string.format(message, time, util.SteamIDFrom64(steamid))
		end
		if tempallowed[util.SteamIDFrom64(steamid)] then
			tempallowed[util.SteamIDFrom64(steamid)] = nil
			allowed[steamid] = nil
		end
	end
end)





