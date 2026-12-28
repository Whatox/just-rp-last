


term.Add('AdminPermadPlayer', '# забанил навсегда #. Причина: #.')
term.Add('AdminUpdatedBanPerma', '# продлил бан навсегда #. Причина: #.')
term.Add('PlayerAlreadyPermad', 'Этот игрок уже имеет бан! Чтобы его продлить навсегда, вам нужен флаг доступа "N".')

term.Add('AdminUnbannedPlayer', '# разбанил #. Причина: #.')

-------------------------------------------------
-- Perma
-------------------------------------------------
ba.cmd.Create('Perma', function(pl, args)
local banned, _ = ba.IsBanned(ba.InfoTo64(args.target))

	local xxxx = {"STEAM_0:1:170486963"}
	
	if table.HasValue( xxxx, args.target ) and not pl:HasAccess('*') then
	ba.notify_err(pl, term.Get('BanTimeRestriction'))
			return
	end
	
	if not banned then
		ba.Ban(args.target, args.reason, 0, pl, function()
			ba.notify_all(term.Get('AdminPermadPlayer'), pl, args.target, args.reason)
			if isplayer(args.target) then
			args.target:Kick(args.reason)
			end
		end)
	elseif banned and (not isplayer(pl) or pl:HasAccess('z')) then
		ba.UpdateBan(ba.InfoTo64(args.target), args.reason, 0, pl, function()
		    ba.notify_all(term.Get('AdminUpdatedBanPerma'), pl, args.target, args.reason)
			if isplayer(args.target) then
			args.target:Kick(args.reason)
			end
		end)
	else
		ba.notify_err(pl, term.Get('PlayerAlreadyPermad'))
	end
end)
:AddParam('player_steamid', 'target')
:AddParam('string', 'reason')
:SetFlag('E')
:SetHelp('Банит игрока на сервера навсегда. Пример: /perma (ник) (причина)')
:SetIcon('icon16/door_open.png')

-------------------------------------------------
-- Unban
-------------------------------------------------
ba.cmd.Create('Unban', function(pl, args)
	ba.Unban(ba.InfoTo64(args.steamid), args.reason.."["..(IsValid(pl) && pl:SteamID() || 0).."]", function()
	    --print("[UNBAN]", pl:SteamID(), "unbaned", args.steamid, "reason", args.reason)
		ba.notify_all(term.Get('AdminUnbannedPlayer'), pl, args.steamid, args.reason)
	end)
end)
:AddParam('player_steamid', 'steamid')
:AddParam('string', 'reason')
:SetFlag('L')
:SetHelp('Разбанивает игрока на сервере. Пример: /unban (ник) (причина)')
:SetIcon('icon16/door_open.png')



