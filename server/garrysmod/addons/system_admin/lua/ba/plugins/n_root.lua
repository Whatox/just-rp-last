


term.Add('AdminAddedYourMoney', '# начислил $# на ваш кошелёк.')
term.Add('AdminAddedMoney', 'Вы начислили $# на кошелёк #.')
term.Add('AdminAddedYourCredits', '# начислил # донат-рублей на ваш аккаунт.')
term.Add('AdminAddedCredits', 'Вы начислили на аккаунт # # донат-рублей.')

-------------------------------------------------
-- Reload
-------------------------------------------------
ba.cmd.Create('Reload', function(pl, args)
	RunConsoleCommand('changelevel', game.GetMap())
end)
:SetFlag('*')
:SetHelp('Перезагружает карту.')

-------------------------------------------------
-- Bots
-------------------------------------------------
ba.cmd.Create('Bots', function(pl, args)
	for i = 1, tonumber(args.number) do
		RunConsoleCommand('bot')
	end
end)
:SetFlag('*')
:AddParam('string', 'number')
:SetHelp('Создает бота.')

ba.cmd.Create('KickBots', function(pl)
	for k, v in ipairs(player.GetBots()) do
		v:Kick()
	end
end)
:SetFlag '*'
:SetHelp 'Кикнуть всех роботов'

-------------------------------------------------
-- Set Admin Room
-------------------------------------------------
ba.cmd.Create('SetAdminRoom', function(pl, args)
	ba.svar.Set('adminroom', pon.encode({pl:GetPos()}))
	ba.notify(pl, term.Get('AdminRoomSet'))
end)
:SetFlag('*')
:SetHelp('Создает точку телепортации для админ-базы.')

-------------------------------------------------
-- Setid
-------------------------------------------------
term.Add('SerevrIDSet', 'Server ID set to #')

ba.cmd.Create('SetID', function(pl, args)
    ba.svar.Set('sv_id', args.id)
    ba.notify(pl, term.Get('SerevrIDSet'), args.id)
end)
:AddParam('string', 'id')
:SetFlag('*')
:SetHelp('Sets the server ID | Don\'t fuck with this one.')


------------------------------------------------
-- Remove rating
------------------------------------------------
ba.cmd.Create('Remove Rating', function(pl, args)
	local targ = ba.InfoTo64(args.target)
	local db = ba.data.GetDB()
	if not tonumber(args.amount) then return end
	db:query([[UPDATE ba_rating SET rate = rate - ]] .. tonumber(args.amount) .. [[ WHERE steamid = ']] .. targ .. [[']])
end)
:AddParam('player_steamid', 'target')
:AddParam('string', 'amount')
:SetFlag('*')

ba.cmd.Create('Delete Rating', function(pl, args)
	local targ = ba.InfoTo64(args.target)
	local db = ba.data.GetDB()
	db:query([[DELETE FROM `ba_rating` WHERE `steamid` = ']] .. targ .. [[']])
end)
:AddParam('player_steamid', 'target')
:SetFlag('*')

-------------------------------------------------
-- PMDAUN
-------------------------------------------------
ba.cmd.Create('pmdaun', function(pl, args)

	if args.target:GetNetVar("PM_Allow") then
		args.target:SetNetVar('PM_Allow', false)
		ba.notify(pl, "Вы выключили личные сообщения в /pm для "..args.target:Name())
	else
		args.target:SetNetVar('PM_Allow', true)
		ba.notify(pl, "Вы включили личные сообщения в /pm для "..args.target:Name())
	end

end)
:AddParam('player_entity', 'target')
:SetFlag('*')
:SetHelp('Включает/Отключает лс в /pm ДРУГИМ ИГРОКАМ ДЛЯ РУТОВ. Пример: /pmdaun')

-----------------------------------------------
-- FakeSetGroup
-----------------------------------------------
ba.cmd.Create('fakesetgroup', function(pl, args)
	ba.notify_all(term.Get('SetRank'), pl, args.target, args.rank, args.exp_rank and 'expiring to ' .. args.exp_rank or '', args.exp_time and 'in ' .. args.raw.exp_time or '')
end)
:AddParam('player_steamid', 'target')
:AddParam('rank', 'rank')
:AddParam('time', 'exp_time', 'optional')
:AddParam('rank', 'exp_rank', 'optional')
:SetFlag('*')
:SetHelp('ФЕЙКОВО Изменяет ранг игрока. Пример: /fakesetgroup (ник) (ранг)')

-----------------------------------------------
-- Add Play Time
-----------------------------------------------


local function addTime(pl, amount, cback)
local db = rp._Stats
	db:Query('SELECT * FROM `ba_users` WHERE steamid="'..pl:SteamID64()..'";', function(_data)
		local data = _data[1] or {}
		local total = amount * 60 + data.playtime
		db:Query("UPDATE `ba_users` SET `playtime`="..total.." WHERE steamid="..pl:SteamID64()..";")
		pl:SetNetVar('PlayTime', total)	
	end)
end

ba.cmd.Create('Add PlayTimes', function(pl, args)
	addTime(args.target, tonumber(args.amount))
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag('*')
:SetHelp('Добавляет время в Минутах')

concommand.Add("addplaytime", function(pl, args)
	if pl:GetUserGroup() == "root" then
		addTime(pl, tonumber(args[1]))
	end
end)

-----------------------------------------------
-- Add Money
-----------------------------------------------

ba.cmd.Create('Add Money', function(pl, args)
	args.target:AddMoney(tonumber(args.amount), 'Администратор ' .. pl:SteamID64() .. ' выдал деньги')
	ba.notify(args.target, term.Get('AdminAddedYourMoney'), pl, args.amount)
	ba.notify(pl, term.Get('AdminAddedMoney'), args.amount, args.target)
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag '*'
:SetHelp 'Выдать деньги'

ba.cmd.Create('Set Money', function(pl, args)
	rp.data.SetMoney(args.target, tonumber(args.amount))
	args.target:SetNetVar('Money', tonumber(args.amount))
end)
:AddParam('player_entity', 'target')
:AddParam('string', 'amount')
:SetFlag '*'
:SetHelp 'Установить деньги'

ba.cmd.Create('speed', function(pl, args)
	args.speed = tonumber(args.speed)
	if not args.speed or args.speed < 100 or args.speed > 1000 then
		return ba.notify(pl, "Максимальная скорость: 1000\nМинимальная скорость: 100\nСтандартная: 280")
	end
	pl:SetRunSpeed(args.speed)
	-- pl:SetWalkSpeed(args.speed)
end)
:AddParam('string', 'speed')
:SetFlag '*'
:SetHelp 'Устанавливает скорость бега'
-- 280	Run speed
-- 180 walk






--[[
// fly speed in beta test



ba.cmd.Create('flyspeed', function(pl, args)
	if not fly_speed_players then fly_speed_players = {} end
	args.speed = tonumber(args.speed)
	if args.speed < 0 or args.speed > 100000000 then
		return ba.notify(pl, "Максимальная скорость: 1000\nМинимальная скорость: 100\nСтандартная: 280")
	end
	if args.speed == 0 then fly_speed_players[pl] = false end
	fly_speed_players[pl] = args.speed
end)
:AddParam('string', 'speed')
:SetFlag '*'
:SetHelp 'Устанавливает скорость ноклипа'

-- if k:GetMoveType() ~= MOVETYPE_NOCLIP then return end
if SERVER then
	hook.Add( "Move", "NoclipOtec", function( ply, mv )
		if ply:GetMoveType() ~= MOVETYPE_NOCLIP then return end
		if fly_speed_players[ply] ~= true then return end
		if not mv:KeyDown(IN_SPEED) then return end
		local speed = fly_speed_players[ply] / 1500000
		local ang = mv:GetMoveAngles()
		local pos = mv:GetOrigin()
		local vel = mv:GetVelocity()

		vel = vel + ang:Forward() * mv:GetForwardSpeed() * speed

		pos = pos + vel / 50
		print(pos , vel)
		mv:SetVelocity( vel )
		mv:SetOrigin( pos )
	end)

	hook.Add("Move", "CustomNoclipSpeed", function(ply, moveData)
		if ply:GetMoveType() == MOVETYPE_NOCLIP then
			-- Adjust the speed here (default is 1)
			local speedMultiplier = 20000
			moveData:SetMaxSpeed(moveData:GetMaxSpeed() * speedMultiplier)
			moveData:SetMaxClientSpeed(moveData:GetMaxClientSpeed() * speedMultiplier)
		end
	end)
end
]]



