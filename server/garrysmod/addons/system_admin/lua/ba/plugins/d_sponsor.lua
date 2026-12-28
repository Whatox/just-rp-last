


term.Add('AdminExt', '# потушил #.')

term.Add('EnteredAdminmode', '# включил админ-мод.')
term.Add('ExitedAdminmode', '# выключил админ-мод.')

term.Add('AdminFrozePlayersProps', '# заморозил пропы #')
term.Add('AdminFrozeAllProps', '# заморозил все пропы.')

term.Add('CannotUnown', 'Вы не можете использовать команду unown на эту дверь.')
term.Add('AdminUnownedYourDoor', '# отнял владение у вашей двери.')
term.Add('AdminUnownedPlayerDoor', '# отнял владение двери у #.')

----------------------------
-- Ext
----------------------------

ba.cmd.Create('ext', function(pl, args)
	pl.DelayExtung = pl.DelayExtung or 0

	if CurTime() < pl.DelayExtung then 
		ba.notify(pl, "Подождите прежде чем потушить игрока еще раз. (КД: 15 секунд)")
		return 
	end
	args.target:Extinguish()
	ba.notify_staff(term.Get('AdminExt'), pl, args.target)
    pl.DelayExtung = CurTime() + 15
end)
:AddParam('player_entity', 'target')
:SetFlag('S')
:SetHelp('Тушит игрока Пример: /ext (ник)')

-------------------------------------------------
-- Adminmode
-------------------------------------------------

ba.cmd.Create('AdminMode', function(pl, args)
	pl:SetNWBool('ba_adminmode', not pl:GetNWBool('ba_adminmode'))
	pl:SetBVar('adminmode', not pl:GetBVar('adminmode'))
	ba.notify_staff(pl:GetBVar('adminmode') and term.Get('EnteredAdminmode') or term.Get('ExitedAdminmode'), pl)
end)
:SetFlag('M'):SetHelp('Включает возможность летать и двигать предметы.')
:AddAlias("am")
-------------------------------------------------
-- Adminmode
-------------------------------------------------

ba.cmd.Create('Freeze Props', function(pl, args)
	if IsValid(args.target) then
		ba.notify_staff(term.Get('AdminFrozePlayersProps'), pl, args.target)
		for k, v in ipairs(ents.GetAll()) do
	        if IsValid(v) and v:IsProp() and (v:CPPIGetOwner() == args.target) then
	            local phys = v:GetPhysicsObject()
	            if IsValid(phys) then
	                phys:EnableMotion(false)
	            end
	            constraint.RemoveAll(v)
	        end
	    end
	else
		ba.notify_staff(term.Get('AdminFrozeAllProps'), pl)
		for k, v in ipairs(ents.GetAll()) do
	        if IsValid(v) and v:IsProp() then
	            local phys = v:GetPhysicsObject()
	            if IsValid(phys) then
	                phys:EnableMotion(false)
	            end
	            constraint.RemoveAll(v)
	        end
	    end
	end
end)
:AddParam('player_entity', 'target', 'optional')
:SetFlag 'E'
:SetHelp 'Заморозить все пропы'

-------------------------------------------------
-- Unown
-------------------------------------------------

ba.cmd.Create('Unown', function(pl, args)
	local ent = pl:GetEyeTrace().Entity
	if IsValid(ent) and ent:IsDoor() then
		ba.notify(ent:DoorGetOwner(), term.Get('AdminUnownedYourDoor'), pl)
		ba.notify_staff(term.Get('AdminUnownedPlayerDoor'), pl, ent:DoorGetOwner())
		ent:DoorUnOwn()
	else
		ba.notify_err(pl, term.Get('CannotUnown'))
	end
end)
:SetFlag 'E'
:SetHelp 'Убрать владельца двери'

----------------------------
-- GeoIP
----------------------------

ba.cmd.Create('geoip', function(pl, args)
	local badcountry = http.Fetch(string.format("http://ip-api.com/json/%s", string.Split(args.target:IPAddress(), ":")[1]), function(body)
		local bad = util.JSONToTable(body)['country']
		ba.notify(pl, 'Игрок '..args.target:Name().." играет из: "..bad)
	end)
end)
:AddParam('player_entity', 'target')
:SetFlag('M')
:SetHelp('Страна из которой играет игрок. Пример: /geoip (ник)')

----------------------------
-- Strip Weapons
----------------------------

ba.cmd.Create('Strip Weapons', function(pl, args)
	args.target:StripWeapons()
	ba.notify(args.target, "# забрал у вас всё оружие.", pl)
	ba.notify_staff("# забрал у # всё оружие.", pl, args.target)
end)
:AddParam('player_entity', 'target')
:SetFlag('L')
:SetHelp('Забирает все оружие у игрока')



