


local db = ba.data.GetDB()

function ba.canAdmin(pl)
	return (isplayer(pl) and (pl:HasAccess('M') and pl:GetBVar('adminmode') or pl:Team() == TEAM_ADMIN) or not isplayer(pl))
end


function PLAYER:SetUserGroup() end

hook.Remove('PlayerInitialSpawn', 'PlayerAuthSpawn')

hook.Add('PlayerAuthed', 'ba.PlayerAuthed.PlayerData', function(pl)
	ba.data.LoadPlayer(pl)
end)

hook.Add('PlayerDisconnected', 'ba.PlayerDisconnected.PlayerData', function(pl) -- uh, we'll just plop this here for now
	ba.notify_staff(term.Get('PlayerDisconnect'), pl:NameID())
	ba.data.UpdatePlayTime(pl)
end)

timer.Create('ba.PlayerGroupExpireCheck', 120, 0, function()
	for _, pl in ipairs(player.GetAll()) do
		ba.data.UpdatePlayTime(pl)
		if pl:GetBVar('DataLoaded') and ((tonumber(pl:GetBVar('expire_time')) or 0) ~= 0) and ((tonumber(pl:GetBVar('expire_time')) or 0) < os.time()) then
			ba.data.SetRank(pl, pl:GetBVar('expire_rank'), pl:GetBVar('expire_rank'), 0, function()
				hook.Call('playerRankExpire', ba, pl, pl:GetBVar('expire_rank'))
				ba.notify_err(pl, term.Get('RankExpired'), pl:GetBVar('expire_rank'))
			end)
		end
	end
	db:query('SELECT * FROM ba_ranks WHERE (expire_time > 0) AND (expire_time <= ' .. os.time() .. ') AND (sv_id = "' .. ba.data.GetID() .. '");', function(data)
		for k, v in ipairs(data) do
			ba.data.SetRank(util.SteamIDFrom64(v.steamid), v.expire_rank, v.expire_rank, 0, function()
				if ba.ranks.Get(v.expire_rank) then
					hook.Call('playerRankExpire', ba, v.steamid, ba.ranks.Get(v.expire_rank):GetName())
				end
			end)
		end
	end)
end)





hook.Add('PlayerInitialSpawn', 'ba.FallbackLoadPlayer', function(pl)
    timer.Simple(2.5, function()
        if not IsValid(pl) or pl:IsBot() then return end
        if pl:GetBVar('DataLoaded') then return end
        local db = ba.data.GetDB()
        local sid = pl:SteamID64()
        if not db or not sid then return end
        local udata = db:query_sync('SELECT * FROM ba_users WHERE steamid=?', { sid }) or {}
        local d = udata[1] or {}
        pl:SetNetVar('PlayTime', tonumber(d.playtime) or 0)
        pl:SetNetVar('FirstJoined', CurTime())
        if #udata < 1 then
            db:query_ex('INSERT INTO ba_users(steamid, name, firstjoined, lastseen, playtime) VALUES(?, "?", ?, ?, 0)', { sid, pl:Name(), os.time(), os.time() })
        else
            db:query_ex('UPDATE ba_users SET name="?", lastseen=? WHERE steamid=?;', { pl:Name(), os.time(), sid })
        end
        local rdata = db:query_sync('SELECT * FROM ba_ranks WHERE steamid=? AND (sv_id="?" OR sv_id="ROOT_ID");', { sid, ba.data.GetID() }) or {}
        local _d = rdata[1] or {}
        local rank_id = (ba.ranks.Get(tonumber(_d.rank) or 1) or ba.ranks.Get(1)):GetID()
        if rank_id ~= 1 then pl:SetNetVar('UserGroup', rank_id) end
        pl:SetBVar('expire_rank', (ba.ranks.Get(tonumber(_d.expire_rank) or 1) or ba.ranks.Get(1)):GetName())
        pl:SetBVar('expire_time', tonumber(_d.expire_time) or 0)
        pl:SetBVar('DataLoaded', true)
        hook.Call('playerRankLoaded', ba, pl, _d)
    end)
end)
