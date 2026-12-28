--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_admin/lua/ba/modules/adminstats/init_sh.lua <
    > Callstack: addons/system_admin/lua/autorun/badmin_init.lua:41
addons/system_admin/lua/ba/core/module_loader.lua:67
addons/system_admin/lua/ba/core/module_loader.lua:83
addons/lib_plibv2/lua/plib/libraries/hook.lua:42 <
]]

ba.adminstats = ba.adminstats or {}

-- доступ — только администрация (флаг M есть у модератора и выше; у спонсора и VIP его нет)
ba.cmd.Create('AdminStats', function(pl)
	ba.adminstats.Send(pl)
end)
:SetFlag('M')
:SetHelp('Статистика администрации: время в игре, жалобы, оценки')

-- номера рангов администрации -> название (номера — из ba/core/ranks/setup_sh.lua)
ba.adminstats.Ranks = {
	[30] = 'Бог сервера',
	[16] = 'Куратор',
	[15] = 'Менеджер',
	[14] = 'Зам менеджера',
	[13] = 'Высший состав',
	[12] = 'Личный состав',
	[11] = 'Администратор',
	[10] = 'Модератор',
}

ba.adminstats.Days = 31 -- сколько дней хранить в меню

-- день по московскому времени: сервер живёт по UTC, иначе сутки менялись бы в 3 часа ночи
function ba.adminstats.Day(time)
	return os.date('!%Y-%m-%d', (time or os.time()) + 3 * 3600)
end

