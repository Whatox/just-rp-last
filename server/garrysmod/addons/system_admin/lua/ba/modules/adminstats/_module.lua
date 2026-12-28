--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_admin/lua/ba/modules/adminstats/_module.lua <
    > Callstack: addons/system_admin/lua/ba/core/module_loader.lua:77
[C]:-1
addons/system_admin/lua/ba/core/core_init.lua:45
[C]:-1
addons/system_admin/lua/autorun/badmin_init.lua:63 <
]]

-- Статистика администрации (/adminstats): время в игре, жалобы и оценки по дням.
ba.Module 'Admin Stats'
	:Author 'JustRP'
	:Include {
		'init_sh.lua',
		'init_sv.lua',
		'init_cl.lua'
	}

