-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\battlepass\\sh_battlepass.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
CloudBP = CloudBP or {}

local function mkImg(png, grad)
	return {
		icon = CLIENT and uprp and uprp.GetWebMat and uprp.GetWebMat(png) or Material('icon16/box.png'),
		gradient = CLIENT and uprp and uprp.GetWebMat and uprp.GetWebMat('cloud_grad_' .. (grad or 'blue.png')) or Material('icon16/box.png')
	}
end

local function mkLocalImg(matPath, grad)
	return {
		icon = CLIENT and Material(matPath, 'smooth mips') or Material('icon16/box.png'),
		gradient = CLIENT and uprp and uprp.GetWebMat and uprp.GetWebMat('cloud_grad_' .. (grad or 'blue.png')) or Material('icon16/box.png')
	}
end

local function R_MONEY(lvl, pref, amt, rar, grad)
	return { name = string.Comma(amt) .. ' ₽', uid = pref .. lvl, lvl = lvl, rarity = rar or 1, img = mkImg('bp_cur_game.png', grad or 'blue.png'), func = function(a) a:AddMoney(amt, 'Боевой пропуск') end }
end
local function R_DON(lvl, pref, amt, rar, grad)
	return { name = amt .. ' донат ₽', uid = pref .. lvl, lvl = lvl, rarity = rar or 2, img = mkImg('bp_cur_donate.png', grad or 'purple.png'), func = function(a) uprp.donate.AddPlayerBalance(a, amt) end }
end
local function R_CASE(lvl, pref, cname, cid, amt, png, rar, grad)
	local label = amt > 1 and (cname .. ' x' .. amt) or cname
	return { name = label, uid = pref .. lvl, lvl = lvl, rarity = rar or 2, img = mkImg(png, grad or 'purple.png'), func = function(a) if SERVER and uprp.cases and uprp.cases.AddOwned then uprp.cases.AddOwned(a, cid, amt or 1) end end }
end
local function R_WEP(lvl, pref, name, id, wep, price, rar, grad)
	return { name = name, uid = pref .. lvl, lvl = lvl, rarity = rar or 2, weaponclass = wep, img = mkImg('case_guns.png', grad or 'purple.png'), func = function(a) if SERVER and uprp.GrantKylItem then uprp.GrantKylItem(a, name, id, 'weapons', wep, price) end end }
end
local function R_ACC(lvl, pref, uid, name, mdl, price, rar, grad)
	return { name = name, uid = pref .. lvl, lvl = lvl, rarity = rar or 2, model = mdl, img = mkImg('case_skins.png', grad or 'green.png'), func = function(a) if SERVER and uprp.GrantAAS then uprp.GrantAAS(a, uid, mdl, price, name) end end }
end
local function R_MDL(lvl, pref, name, id, mdl, cost, rar, grad)
	return { name = name, uid = pref .. lvl, lvl = lvl, rarity = rar or 3, model = mdl, isPlayer = true, img = mkImg('case_skins.png', grad or 'purple.png'), func = function(a) if SERVER and uprp.GrantModel then uprp.GrantModel(a, id, cost) end end }
end
local function R_OTH(lvl, pref, name, id, cost, rar, grad, matPath, mdl)
	return { name = name, uid = pref .. lvl, lvl = lvl, rarity = rar or 2, model = mdl, isPlayer = mdl and true or nil, img = mkLocalImg(matPath or 'donate/dpp.png', grad or 'blue.png'), func = function(a) if SERVER and uprp.GrantKylItem then uprp.GrantKylItem(a, name, id, 'other', nil, cost) end end }
end
local function R_CAR(lvl, pref, name, id, rcd, mdl, civPrice, rar, grad)
	return { name = name, uid = pref .. lvl, lvl = lvl, rarity = rar or 4, model = mdl, img = mkImg('case_cars.png', grad or 'yellow.png'), func = function(a) if SERVER and uprp.GrantCar then uprp.GrantCar(a, name, id, rcd, civPrice) end end }
end

local ACC_POOL = {
	{1, 'Смешная обезьяна', 'models/roblox/funny_monkey.mdl', 366000},
	{2, 'Адора шляпа', 'models/roblox/adorabat.mdl', 385000},
	{3, 'Паук', 'models/roblox/spider_cap.mdl', 375000},
	{4, 'АФРО', 'models/captainbigbutt/skeyler/hats/afro.mdl', 365000},
	{5, 'Мишка', 'models/captainbigbutt/skeyler/hats/bear_hat.mdl', 453500},
	{6, 'Ковбойская шляпа', 'models/captainbigbutt/skeyler/hats/cowboyhat.mdl', 245000},
	{7, 'Шапка Федора', 'models/captainbigbutt/skeyler/hats/fedora.mdl', 265000},
	{8, 'Лягушка', 'models/captainbigbutt/skeyler/hats/frog_hat.mdl', 457500},
	{9, 'Новогодняя шапка', 'models/captainbigbutt/skeyler/hats/santa.mdl', 1000},
	{10, 'Соломенная шляпа', 'models/captainbigbutt/skeyler/hats/strawhat.mdl', 242500},
	{11, 'Сомбреро', 'models/gmod_tower/sombrero.mdl', 357500},
	{12, 'Цилиндр', 'models/gmod_tower/tophat.mdl', 160000},
	{13, 'Курица', 'models/lordvipes/billyhatcherhat/billyhatcherhat.mdl', 150000},
	{14, 'Генеральская фуражка', 'models/lordvipes/generalpepperhat/generalpepperhat.mdl', 200000},
	{15, 'Кепка Трампа', 'models/data_expunged/politics/maga_hat_01/maga_hat_01.mdl', 475000},
	{16, 'Кепка', 'models/gmod_tower/baseballcap.mdl', 125000},
	{18, 'Ведро KFC', 'models/gmod_tower/kfcbucket.mdl', 325000},
	{19, 'HeadCrab', 'models/gmod_tower/headcrabhat.mdl', 451611},
	{20, 'Американская шляпа', 'models/americahat/americahat.mdl', 230000},
	{21, 'Пивная шляпа', 'models/beerhat/beerhat.mdl', 235000},
	{22, 'Офицерская фуражка', 'models/captainshat/captainshat.mdl', 340000},
	{23, 'Уши кролика', 'models/bunnyears/bunnyears.mdl', 341000},
	{24, 'Тыква', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/pumpkin_head.mdl', 339000},
	{25, 'Белая акула', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/great_white_shark.mdl', 1025000},
	{26, 'Tako Luka', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/tako_luka.mdl', 475000},
	{27, 'Шапочка Медсестры', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/nurses_cap.mdl', 353500},
	{28, 'Ореол', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/halo.mdl', 377777},
	{29, 'Mini-Mikudayo', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/mini_mikudayo.mdl', 850000},
	{30, 'Праздничный конус', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/party_hat.mdl', 127500},
	{31, 'Золотая корона', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/golden_crown.mdl', 2500000},
	{32, 'Платиновая корона', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/platinum_crown.mdl', 3000000},
	{33, 'Бараньи рога', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/ram_horns.mdl', 243500},
	{34, 'Шляпа Марио', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/red_puyo_cap.mdl', 600000},
	{35, 'Собачьи ушки', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/dog_ears.mdl', 149900},
	{36, 'Дьявольские Рога', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/devil_horns.mdl', 666666},
	{37, 'Курицы', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/chicks.mdl', 322222},
	{38, 'Шапка Шефа', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/chefs_hat.mdl', 275000},
	{39, 'Уши кота', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/cat_ears.mdl', 385500},
	{40, 'Гнездо птицы', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/birds_nest.mdl', 285500},
	{41, 'Высокая шапка', 'models/highhat/highhat.mdl', 482000},
	{42, 'Грибная шапка', 'models/mushroom/mushroom.mdl', 300000},
	{43, 'Полицейская фуражка', 'models/policehat/policehat.mdl', 395000},
	{44, 'Свирепый Кадьяк', 'models/sal/bear.mdl', 400000},
	{45, 'Кот Котенок', 'models/sal/cat.mdl', 400000},
	{46, 'Хитрый Лис', 'models/sal/fox.mdl', 400000},
	{47, 'Пряничный Человечек', 'models/sal/gingerbread.mdl', 1500001},
	{48, 'Свободный Орел', 'models/sal/hawk_1.mdl', 400000},
	{49, 'Темный Орел', 'models/sal/hawk_2.mdl', 400000},
	{50, 'Мистер Сова', 'models/sal/owl.mdl', 400000},
	{51, 'Интелегентный пингвин', 'models/sal/penguin.mdl', 99999999},
	{52, 'Поросенок', 'models/sal/pig.mdl', 400000},
	{54, 'Злой Волк', 'models/sal/wolf.mdl', 500000},
	{55, 'Он был #1!', 'models/sal/acc/fix/beerhat.mdl', 200000},
	{61, 'Синие Лицо Милосердия', 'models/sal/acc/fix/mask_2.mdl', 500000},
	{76, 'Лицо Гибели', 'models/sal/acc/fix/mask_4.mdl', 600000},
	{85, 'Птица с короной', 'models/roblox_assets/dominowl_crown.mdl', 500000},
	{86, 'Кот', 'models/roblox/business_cat.mdl', 400000},
	{87, 'Кот с фуражкой', 'models/roblox_assets/captain_kitty.mdl', 350000},
	{88, 'Акула-кот', 'models/roblox/shoulder_shark_cat.mdl', 600000},
	{89, 'Лама', 'models/roblox/from_the_vault__alpaca_plushie.mdl', 900000},
	{90, 'Голубь с биноклем', 'models/roblox_assets/spy_bird.mdl', 1000000},
	{91, 'Крокодил', 'models/roblox/chillin__gator.mdl', 2500000},
	{92, 'Белый Шарф', 'models/sal/acc/fix/scarf01.mdl', 100000},
	{99, 'Пакет Up-n-Atom', 'models/sal/halloween/bag.mdl', 250000},
	{125, 'Бежевый клюв', 'models/sal/halloween/doctor.mdl', 1500000},
	{128, 'Полицейская лента', 'models/sal/halloween/headwrap1.mdl', 7500000},
	{132, 'Серая лента', 'models/sal/halloween/headwrap2.mdl', 7500000},
	{136, 'Маска обезьяны коричневая', 'models/sal/halloween/monkey.mdl', 400000},
	{140, 'Черная плотная лента', 'models/sal/halloween/ninja.mdl', 7500000},
	{151, 'Серый череп', 'models/sal/halloween/skull.mdl', 300000},
	{155, 'Маска монстра', 'models/sal/halloween/zombie.mdl', 400000},
	{157, 'Бандана', 'models/modified/bandana.mdl', 12500000},
	{158, 'Темные очки', 'models/modified/glasses01.mdl', 150000},
	{164, 'Светло-коричневые очки 2', 'models/modified/glasses02.mdl', 150000},
	{169, 'Серая шляпа', 'models/modified/hat01_fix.mdl', 200000},
	{177, 'Красная полосатая шапка', 'models/modified/hat03.mdl', 200000},
	{182, 'Черная шапка', 'models/modified/hat04.mdl', 200000},
	{187, 'Розовая бейсболка', 'models/modified/hat05.mdl', 7500000},
	{188, 'Бейсболка Таксиста', 'models/modified/hat06.mdl', 7500000},
	{189, 'Черно-зеленая бейсболка', 'models/modified/hat07.mdl', 7500000},
	{200, 'Оранжевая кепка', 'models/modified/hat08.mdl', 2500000},
	{212, 'Красные наушники', 'models/modified/headphones.mdl', 200000},
	{216, 'Маска Убийц', 'models/modified/mask5.mdl', 32500000},
	{217, 'Маска теней', 'models/modified/mask6.mdl', 400000},
	{221, 'Маска Majoras', 'models/gmod_tower/majorasmask.mdl', 5000000},
	{222, 'Маска Джейсона', 'models/gmod_tower/halloween_jasonmask.mdl', 4500000},
	{223, 'Я бэтмэн', 'models/gmod_tower/batmanmask.mdl', 6000000},
	{224, 'Ведьма', 'models/gmod_tower/witchhat.mdl', 700000},
	{225, 'Персиковый король', 'models/lordvipes/peachcrown/peachcrown.mdl', 45000000},
	{226, 'Кубик-рубик', 'models/gmod_tower/rubikscube.mdl', 25000000},
	{227, 'Lego Head', 'models/gmod_tower/legohead.mdl', 50000000},
	{228, 'Корона рубин', 'models/gmod_tower/king_boos_crown.mdl', 15000000},
	{229, 'DeadMau5', 'models/captainbigbutt/skeyler/hats/deadmau5.mdl', 15000000},
	{230, 'toeto', 'models/gmod_tower/toetohat.mdl', 15000000},
	{231, 'Котик', 'models/captainbigbutt/skeyler/hats/cat_hat.mdl', 500000},
}

local WEP_POOL = {
	{'Отмычка', 'otmichka', 'lockpick', 120},
	{'Взломщик кейпада', 'keypadcrak', 'keypad_cracker', 120},
	{'HQD яблоко', 'hqdapple', 'weapon_vape_apple', 150},
	{'HQD черника', 'hqdblub', 'weapon_vape_blueberry', 150},
	{'HQD энергетик', 'hqdenergy', 'weapon_vape_energydrink', 150},
	{'HQD ананас', 'hqdananas', 'weapon_vape', 150},
	{'Щит', 'balishield', 'heavy_shield', 300},
	{'Пистолет Макарова', 'pm', 'rwp_tfa_pist_pm', 350},
	{'Штык-нож | Зуб тигра', 'bayonet_tiger', 'csgo_bayonet_tiger', 350},
	{'Нож-бабочка | Кровавая паутина', 'butterfly_crimson', 'csgo_butterfly_crimsonwebs', 350},
	{'Нож-бабочка | Дамская сталь', 'butterfly_damascus', 'csgo_butterfly_damascus', 350},
	{'Нож-бабочка | Зуб тигра', 'butterfly_tiger', 'csgo_butterfly_tiger', 350},
	{'Охотничий нож | Дамская сталь', 'hunstman_damscus', 'csgo_huntsman_damascus', 350},
	{'Охотничий нож | Убийство', 'hunstman_ubistvo', 'csgo_huntsman_slaughter', 350},
	{'Охотничий нож | Зуб тигра', 'hunstman_tiger', 'csgo_huntsman_tiger', 350},
	{'Керамбит | Кровавая паутина', 'karambit_crimson', 'csgo_karambit_crimsonwebs', 350},
	{'Керамбит | Градиент', 'karambit_fade', 'csgo_karambit_fade', 350},
	{'Керамбит | Зуб тигра', 'karambit_tiger', 'csgo_karambit_tiger', 350},
	{'Штык-нож М9 | Кровавая паутина', 'm9bayonet_crimson', 'csgo_m9_crimsonwebs', 350},
	{'Штык-нож М9 | Дамская сталь', 'm9bayonet_damascus', 'csgo_m9_damascus', 350},
	{'Штык-нож М9 | Градиент', 'm9bayonet_fade', 'csgo_m9_fade', 350},
	{'Штык-нож М9 | Обычный', 'm9bayonet_default', 'csgo_m9', 350},
	{'TT-33', 'tt33', 'rwp_tfa_pist_tt33', 370},
	{'PB', 'pb', 'rwp_tfa_pist_pb', 400},
	{'OtS-33', 'ot33', 'rwp_tfa_pist_ot33', 410},
	{'MP-443', 'mp443', 'rwp_tfa_pist_mp443', 415},
	{'MP416', 'mp416rex', 'rwp_tfa_pist_mp416rex', 420},
	{'GSH18', 'gsh18', 'rwp_tfa_pist_gsh18', 430},
	{'SR-3M Vikhr', 'vikhr', 'rwp_tfa_assault_vikhr', 560},
	{'AKS-74U', 'aks74u', 'rwp_tfa_smg_aks74u', 610},
	{'PP2000', 'pp2000', 'rwp_tfa_smg_pp2000', 610},
	{'PP19-01 Vityaz', 'pp1901', 'rwp_tfa_smg_pp1901', 650},
	{'SKS', 'sks', 'rwp_tfa_assault_sks', 670},
	{'OC-14 Groza', 'groza', 'rwp_tfa_assault_groza', 730},
	{'Vepr', 'vepr', 'rwp_tfa_assault_vepr', 740},
	{'AS VAL', 'val', 'rwp_tfa_assault_val', 750},
	{'AK-74', 'ak74', 'rwp_tfa_assault_ak74', 760},
	{'AK-12', 'ak12', 'rwp_tfa_assault_ak12', 770},
	{'AKM', 'akm', 'rwp_tfa_assault_akm', 780},
	{'AEK971', 'aek971', 'rwp_tfa_assault_aek971', 795},
	{'RPK74', 'rpk74', 'rwp_tfa_heavy_rpk74', 810},
	{'VSS Vintorez (Прицел)', 'snipervss', 'rwp_tfa_sniper_vss', 850},
	{'PPSH-41', 'ppsh41', 'rwp_tfa_smg_ppsh41', 860},
	{'VSSK Vikhlop (Прицел)', 'vssk', 'rwp_tfa_sniper_vssk', 865},
	{'AK-101 (Прицел)', 'ak101', 'rwp_tfa_assault_ak101', 895},
	{'SVT-40', 'svt40', 'rwp_tfa_sniper_svt40', 900},
	{'SVD', 'svd', 'rwp_tfa_sniper_svd', 920},
	{'Becas 12M', 'becas12m', 'rwp_tfa_shotgun_becas12m', 950},
	{'SV-98', 'sv98', 'rwp_tfa_sniper_sv98', 970},
	{'KS-23', 'ks23', 'rwp_tfa_shotgun_ks23', 970},
	{'PKM', 'pkm', 'rwp_tfa_heavy_pkm', 1050},
	{'PTRS-41', 'ptrs41', 'rwp_tfa_sniper_ptrs41', 1300},
	{'PKP Pecheneg', 'pkp', 'rwp_tfa_heavy_pkp', 1350},
	{'Saiga20k', 'saiga20k', 'rwp_tfa_shotgun_saiga20k', 1450},
}

local MDL_POOL = {
	{'Барни пивозавр', 'barneypivozavr', 'models/addons/barney_pivozavr_pm.mdl', 425},
	{'Дед Мороз', 'dedmoroz', 'models/player/christmas/santa.mdl', 500},
	{'Тайлер Дерден', 'tyler', 'models/player/tyler.mdl', 590},
	{'Леон', 'leon', 'models/1000shells/professional/professional.mdl', 520},
	{'ВДВшник', 'vdvshnik', 'models/ded_vdv/ded_vdv.mdl', 500},
	{'Рикардо Милос', 'ricardo_milos', 'models/player/ricardo.mdl', 500},
	{'Человек Камень', 'stone_man', 'models/dawson/stoned_men/stone_man/stone_man.mdl', 550},
	{'Комбайн', 'combine', 'models/adidas_combine/playermodel/adidas_combine.mdl', 550},
	{'BBT', 'bbt', 'models/player/big_baby_tape.mdl', 550},
	{'Иностранный агент', 'ingoagent', 'models/player/sunsh1ne/morgenstern.mdl', 550},
	{'Панк Эви', 'punkevi', 'models/sienna/sienna_playermodel/sienna_pm.mdl', 550},
	{'Альтушка', 'altushka', 'models/gruchk/oc/female_02.mdl', 550},
}

local CIV_CARS = {
	{'ZAZ-968M', 146, 'models/crsk_autos/zaz/968m.mdl', 200000},
	{'VAZ 2101 Low', 153, 'models/crsk_autos/avtovaz/2101.mdl', 230000},
	{'VAZ 2109', 158, 'models/crsk_autos/avtovaz/2109.mdl', 250000},
	{'VAZ-2113 10', 161, 'models/crsk_autos/avtovaz/2113.mdl', 320000},
	{'GAZ-24 Volga Low', 175, 'models/crsk_autos/gaz/24_volga.mdl', 550000},
	{'Saab 900 Turbo 1989', 189, 'models/crsk_autos/saab/900turbo_1989.mdl', 750000},
	{'Chevrolet Caprice 1993', 197, 'models/crsk_autos/chevrolet/caprice_1993.mdl', 1000000},
	{'Honda Accord 2008', 201, 'models/crsk_autos/honda/accord_2008.mdl', 1100000},
	{'Toyota Chaser Tourer V X100 1998', 205, 'models/crsk_autos/toyota/chaservtourerx100_1998.mdl', 1900000},
	{'Toyota Camry XV50 16', 209, 'models/crsk_autos/toyota/camry_xv50_2016.mdl', 2500000},
	{'BMW 750li F02 2009', 214, 'models/crsk_autos/bmw/750li_f02_2009.mdl', 3100000},
	{'Audi A4 Quattro 2016', 219, 'models/crsk_autos/audi/a4_quattro_2016.mdl', 3500000},
	{'Mercedes-Benz C250 W205 2014', 223, 'models/crsk_autos/mercedes-benz/cklasse_w205_2014.mdl', 3750000},
	{'Kia Stinger GT 2018', 231, 'models/crsk_autos/kia/stinger_gt_2018.mdl', 5600000},
	{'Jeep Grand Cherokee SRT 2014', 236, 'models/crsk_autos/jeep/grandcherokee_srt_2014.mdl', 6250000},
	{'Volvo XC90 T8 2018', 244, 'models/crsk_autos/volvo/xc90_t8_2015.mdl', 8750000},
}

local CASE_POOL = {
	{'Кейс «Новичок»', 1, 'case_starter.png'},
	{'Кейс «Банкир»', 2, 'case_money.png'},
	{'Секретный кейс', 3, 'case_secret.png'},
	{'Кейс «Арсенал»', 4, 'case_guns.png'},
	{'Кейс «50/50»', 5, 'case_5050.png'},
	{'Хэллоуин кейс', 6, 'case_halloween.png'},
	{'Новогодний кейс', 7, 'case_newyear.png'},
	{'Кейс «Скины»', 8, 'case_skins.png'},
	{'Кейс «Дракон»', 9, 'case_dragon.png'},
	{'Зимний кейс', 10, 'case_winter.png'},
	{'Адский кейс', 11, 'case_hell.png'},
	{'Авто-кейс', 12, 'case_cars.png'},
}

local OTH_POOL = {
	{'Говорилка', 'govorilka', 50, 'donate/govorilka.png', nil},
	{'Сумка с патронами', 'sumkammo', 70, 'donate/patroni.png', nil},
	{'+25 пропов', 'props_25', 75, 'donate/dpp.png', nil},
	{'+50 пропов', 'props_50', 100, 'donate/pp.png', nil},
	{'+100 пропов', 'props_100', 120, 'donate/stop.png', nil},
	{'+250 пропов', 'props_250', 170, 'donate/dvep.png', nil},
}

local accIdx, wepIdx, mdlIdx, caseIdx, othIdx = 0, 0, 0, 0, 0
local function nextAcc() accIdx = (accIdx % #ACC_POOL) + 1 return ACC_POOL[accIdx] end
local function nextWep() wepIdx = (wepIdx % #WEP_POOL) + 1 return WEP_POOL[wepIdx] end
local function nextMdl() mdlIdx = (mdlIdx % #MDL_POOL) + 1 return MDL_POOL[mdlIdx] end
local function nextCase() caseIdx = (caseIdx % #CASE_POOL) + 1 return CASE_POOL[caseIdx] end
local function nextOth() othIdx = (othIdx % #OTH_POOL) + 1 return OTH_POOL[othIdx] end

local FREE, PREM = {}, {}
local freeCarLvls = { [20] = 2, [40] = 4, [60] = 6, [80] = 9, [100] = 12 }
local premCarLvls = { [15] = 3, [25] = 5, [35] = 7, [45] = 8, [55] = 10, [65] = 11, [75] = 13, [85] = 14, [90] = 15, [95] = 16 }

-- EXACTLY 4 weapons in Free track (widely spaced: 18, 38, 62, 88)
local freeWepLvls = {
	[18] = {'Пистолет Макарова', 'pm', 'rwp_tfa_pist_pm', 350, 2, 'blue.png'},
	[38] = {'PP19-01 Витязь', 'pp1901', 'rwp_tfa_smg_pp1901', 650, 2, 'blue.png'},
	[62] = {'AK-74', 'ak74', 'rwp_tfa_assault_ak74', 760, 3, 'purple.png'},
	[88] = {'Becas 12M', 'becas12m', 'rwp_tfa_shotgun_becas12m', 950, 3, 'purple.png'},
}

-- EXACTLY 5 weapons in Premium track (widely spaced: 14, 32, 54, 72, 92)
local premWepLvls = {
	[14] = {'Щит', 'balishield', 'heavy_shield', 300, 2, 'purple.png'},
	[32] = {'OC-14 Гроза', 'groza', 'rwp_tfa_assault_groza', 730, 3, 'purple.png'},
	[54] = {'AS VAL', 'val', 'rwp_tfa_assault_val', 750, 3, 'red.png'},
	[72] = {'SVD', 'svd', 'rwp_tfa_sniper_svd', 920, 3, 'red.png'},
	[92] = {'Saiga 20K', 'saiga20k', 'rwp_tfa_shotgun_saiga20k', 1450, 4, 'yellow.png'},
}

for lvl = 1, 100 do
	-- FREE TRACK
	if freeWepLvls[lvl] then
		local w = freeWepLvls[lvl]
		FREE[lvl] = R_WEP(lvl, 'f', w[1], w[2], w[3], w[4], w[5], w[6])
	elseif freeCarLvls[lvl] and CIV_CARS[freeCarLvls[lvl]] then
		local c = CIV_CARS[freeCarLvls[lvl]]
		FREE[lvl] = R_CAR(lvl, 'f', c[1], nil, c[2], c[3], c[4], lvl >= 80 and 4 or 3, lvl >= 80 and 'yellow.png' or 'purple.png')
	elseif lvl == 30 or lvl == 50 or lvl == 70 or lvl == 90 then
		local m = nextMdl()
		FREE[lvl] = R_MDL(lvl, 'f', m[1], m[2], m[3], m[4], 3, 'purple.png')
	elseif lvl % 10 == 0 or lvl % 10 == 4 then
		local c = nextCase()
		FREE[lvl] = R_CASE(lvl, 'f', c[1], c[2], 1, c[3], lvl % 10 == 0 and 3 or 2, lvl % 10 == 0 and 'purple.png' or 'blue.png')
	elseif lvl % 5 == 0 then
		local d = math.Clamp(15 + math.floor(lvl * 0.7), 15, 85)
		FREE[lvl] = R_DON(lvl, 'f', d, 2, 'purple.png')
	elseif lvl % 10 == 6 then
		local o = nextOth()
		FREE[lvl] = R_OTH(lvl, 'f', o[1], o[2], o[3], 2, 'blue.png', o[4], o[5])
	elseif lvl % 10 == 2 or lvl % 10 == 3 or lvl % 10 == 7 or lvl % 10 == 8 then
		local a = nextAcc()
		FREE[lvl] = R_ACC(lvl, 'f', a[1], a[2], a[3], a[4], 2, 'green.png')
	else
		FREE[lvl] = R_MONEY(lvl, 'f', 25000 + lvl * 5000, lvl > 60 and 2 or 1, lvl > 60 and 'green.png' or 'blue.png')
	end

	-- PREMIUM TRACK
	if lvl == 100 then
		PREM[lvl] = R_CAR(lvl, 'p', '2017 Bugatti Chiron', 'dcar_chiron', 278, 'models/skyautomotive/bugatti_chiron.mdl', 5000, 4, 'yellow.png')
	elseif lvl == 98 then
		PREM[lvl] = R_CAR(lvl, 'p', 'Lamborghini Huracan', 'dcar_huracan', 269, 'models/LoneWolfie/lam_huracan.mdl', 4000, 4, 'yellow.png')
	elseif premWepLvls[lvl] then
		local w = premWepLvls[lvl]
		PREM[lvl] = R_WEP(lvl, 'p', w[1], w[2], w[3], w[4], w[5], w[6])
	elseif premCarLvls[lvl] and CIV_CARS[premCarLvls[lvl]] then
		local c = CIV_CARS[premCarLvls[lvl]]
		PREM[lvl] = R_CAR(lvl, 'p', c[1], nil, c[2], c[3], c[4], 4, lvl >= 65 and 'red.png' or 'orange.png')
	elseif lvl == 80 then
		PREM[lvl] = R_OTH(lvl, 'p', 'Профессия «Вова Адидас»', 'job_vova_adidas', 2000, 4, 'red.png', 'donate/vip.png', 'models/player/zubenko.mdl')
	elseif lvl == 50 then
		PREM[lvl] = R_OTH(lvl, 'p', 'Профессия «ОПГ»', 'job_shapoklyak', 1000, 4, 'red.png', 'donate/vip.png', 'models/zhmurki/serega.mdl')
	elseif lvl == 30 then
		PREM[lvl] = R_OTH(lvl, 'p', 'Профессия «Оперативник»', 'job_helga', 1000, 3, 'purple.png', 'donate/vip.png', 'models/cso2/player/ct_helga_player.mdl')
	elseif lvl % 10 == 9 then
		local m = nextMdl()
		PREM[lvl] = R_MDL(lvl, 'p', m[1], m[2], m[3], m[4], 3, 'purple.png')
	elseif lvl % 10 == 6 or lvl % 10 == 1 then
		local c = nextCase()
		PREM[lvl] = R_CASE(lvl, 'p', c[1], c[2], lvl >= 60 and 2 or 1, c[3], 3, 'red.png')
	elseif lvl % 10 == 2 or lvl % 10 == 4 or lvl % 10 == 8 then
		local a = nextAcc()
		PREM[lvl] = R_ACC(lvl, 'p', a[1], a[2], a[3], a[4], 2, 'green.png')
	elseif lvl % 10 == 3 then
		local d = math.Clamp(25 + math.floor(lvl * 1.25), 25, 150)
		PREM[lvl] = R_DON(lvl, 'p', d, 3, 'purple.png')
	elseif lvl % 10 == 7 then
		local o = nextOth()
		PREM[lvl] = R_OTH(lvl, 'p', o[1], o[2], o[3], 2, 'blue.png', o[4], o[5])
	else
		PREM[lvl] = R_MONEY(lvl, 'p', 50000 + lvl * 10000, lvl > 50 and 3 or 2, lvl > 50 and 'purple.png' or 'green.png')
	end
end

-- 100 varied tasks (NO /dropmoney, live session playtime from 0 after join/assign!)
local TASKS = {}
local function addT(title, desc, uid, cat, need, exp)
	TASKS[#TASKS + 1] = {
		title = title, desc = desc, uid = uid, cat = cat, exp = exp,
		check = function(a) return tonumber(a:GetMetadata('BP:' .. uid, 0)) or 0, need end
	}
end

for i, m in ipairs({20, 40, 60, 90, 120, 180}) do
	addT('Онлайн ' .. m .. ' мин.', 'Проведите на сервере ' .. m .. ' мин. после захода (часы в TAB не учитываются).', 'PT_' .. i, 'playtime', m, 250 + i * 75)
end
for i, n in ipairs({10, 20, 35, 50, 75, 100, 125, 150, 200, 250}) do
	addT('Строитель: ' .. n .. ' пропов', 'Поставьте ' .. n .. ' пропов на карте.', 'PR_' .. i, 'props', n, 200 + i * 50)
end
for i, n in ipairs({2500, 5000, 10000, 15000, 25000, 40000, 50000, 75000, 100000, 150000}) do
	addT('Щедрая душа: ' .. string.Comma(n) .. ' ₽', 'Передайте игрокам ' .. string.Comma(n) .. ' ₽ командой /give.', 'TR_' .. i, 'transfer', n, 200 + i * 55)
end
for i, n in ipairs({1, 2, 3, 5, 7, 10, 12, 15, 20, 25}) do
	addT('Автолюбитель x' .. n, 'Сядьте за руль автомобиля ' .. n .. ' раз.', 'VH_' .. i, 'vehicle', n, 180 + i * 40)
end
for i, n in ipairs({10, 15, 25, 35, 50, 65, 80, 100, 125, 150}) do
	addT('Общение: ' .. n .. ' сообщ.', 'Напишите ' .. n .. ' сообщений в игровой чат.', 'CH_' .. i, 'chat', n, 150 + i * 35)
end
for i, n in ipairs({1, 2, 3, 5, 7, 10, 12, 15}) do
	addT('Рекламщик x' .. n, 'Подайте ' .. n .. ' объявлений через /ad.', 'AD_' .. i, 'advert', n, 200 + i * 45)
end
for i, n in ipairs({25000, 50000, 100000, 150000, 250000, 350000, 500000, 750000, 1000000, 1500000}) do
	addT('Заработок ' .. string.Comma(n) .. ' ₽', 'Заработайте ' .. string.Comma(n) .. ' ₽ на любых работах.', 'EM_' .. i, 'earn', n, 220 + i * 60)
end
for i, n in ipairs({1, 2, 3, 5, 7, 10, 12, 15}) do
	addT('Устранение x' .. n, 'Совершите ' .. n .. ' убийств в перестрелках или заказах.', 'KL_' .. i, 'kills', n, 240 + i * 60)
end
for i, n in ipairs({2, 4, 6, 10}) do
	addT('Смена роли x' .. n, 'Попробуйте разные профессии (' .. n .. ' смен).', 'CJ_' .. i, 'changejob', n, 200 + i * 50)
end
for i, n in ipairs({1, 2, 3}) do
	addT('Госслужба x' .. n, 'Заступите на службу в Гос. структуры ' .. n .. ' раз.', 'JG_' .. i, 'job_gov', n, 240 + i * 60)
end
for i, n in ipairs({1, 2, 3}) do
	addT('Тёмная сторона x' .. n, 'Вступите в Криминал ' .. n .. ' раз.', 'JC_' .. i, 'job_crime', n, 240 + i * 60)
end
for i, n in ipairs({1, 2}) do
	addT('Смена в Поликлинике x' .. n, 'Устройтесь врачом Поликлиники ' .. n .. ' раз.', 'JM_' .. i, 'job_med', n, 260 + i * 65)
end
addT('Патрульный I', 'Завершите 1 патрулирование за полицию.', 'PAT_1', 'patrol', 1, 350)
addT('Патрульный II', 'Завершите 3 патрулирования за полицию.', 'PAT_2', 'patrol', 3, 650)
addT('Патрульный III', 'Завершите 5 патрулирований за полицию.', 'PAT_3', 'patrol', 5, 950)
addT('Таксист I', 'Выполните 3 рейса за Таксиста.', 'TAX_1', 'taxi', 3, 300)
addT('Таксист II', 'Выполните 8 рейсов за Таксиста.', 'TAX_2', 'taxi', 8, 550)
addT('Таксист III', 'Выполните 15 рейсов за Таксиста.', 'TAX_3', 'taxi', 15, 850)
addT('Налётчик I', 'Заберите добычу в 1 ограблении.', 'ROB_1', 'robbery', 1, 450)
addT('Налётчик II', 'Заберите добычу в 3 ограблениях.', 'ROB_2', 'robbery', 3, 850)
addT('Ударник завода I', 'Сделайте 20 партий на заводе.', 'ZAV_1', 'zavod', 20, 380)
addT('Ударник завода II', 'Сделайте 50 партий на заводе.', 'ZAV_2', 'zavod', 50, 750)
addT('Доктор I', 'Вылечите 2 пациентов за врача.', 'MED_1', 'medic', 2, 380)
addT('Доктор II', 'Вылечите 6 пациентов за врача.', 'MED_2', 'medic', 6, 700)
addT('Торговец оружием I', 'Совершите 2 сделки в Оружейной лавке.', 'GUN_1', 'gunstall', 2, 400)
addT('Торговец оружием II', 'Совершите 5 сделок в Оружейной лавке.', 'GUN_2', 'gunstall', 5, 700)
addT('Поцелуй на удачу I', 'Используйте «Поцелуй на удачу» 3 раза.', 'KIS_1', 'kiss', 3, 350)
addT('Поцелуй на удачу II', 'Используйте «Поцелуй на удачу» 8 раз.', 'KIS_2', 'kiss', 8, 650)

CloudBP.Config = {
	Levels = 100,
	Rewards = {
		Free = FREE,
		Premium = PREM,
	},
	Tasks = TASKS,
}
