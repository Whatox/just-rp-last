-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\cases\\sh_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
uprp.cases = uprp.cases or {}

local cases = uprp.cases

cases.rarity = cases.rarity or {}
cases.winEffect = cases.winEffect or {
    path = 'cloudrp/ui/f4/cases/win/win_effect_',
    frames = 0,
    fps = 60,
    speed = 1.7,
    fade = .3,
    lift = 92,
    loop = false
}
cases.rarity.common = cases.rarity.common or {
    name = 'Обычное',
    chance = 64,
    clrHex = '86CD48',
    matPath = 'cloud_grad_blue.png'
}

cases.rarity.uncommon = cases.rarity.uncommon or {
    name = 'Редкое',
    chance = 25,
    clrHex = '51A2FF',
    matPath = 'cloud_grad_green.png'
}

cases.rarity.rare = cases.rarity.rare or {
    name = 'Очень редкое',
    chance = 8.5,
    clrHex = '7B67DA',
    matPath = 'cloud_grad_purple.png'
}

cases.rarity.epic = cases.rarity.epic or {
    name = 'Мифическое',
    chance = 2.1,
    clrHex = 'C23838',
    matPath = 'cloud_grad_red.png'
}

cases.rarity.legendary = cases.rarity.legendary or {
    name = 'Легендарное',
    chance = 0.4,
    clrHex = 'FFC851',
    matPath = 'cloud_grad_yellow.png'
}

cases.rarity[1] = cases.rarity[1] or cases.rarity.common
cases.rarity[2] = cases.rarity[2] or cases.rarity.uncommon
cases.rarity[3] = cases.rarity[3] or cases.rarity.rare
cases.rarity[4] = cases.rarity[4] or cases.rarity.epic
cases.rarity[5] = cases.rarity[5] or cases.rarity.legendary

cases.rarityChance = cases.rarityChance or {
    [1] = cases.rarity[1].chance,
    [2] = cases.rarity[2].chance,
    [3] = cases.rarity[3].chance,
    [4] = cases.rarity[4].chance,
    [5] = cases.rarity[5].chance,
    common = cases.rarity.common.chance,
    uncommon = cases.rarity.uncommon.chance,
    rare = cases.rarity.rare.chance,
    epic = cases.rarity.epic.chance,
    legendary = cases.rarity.legendary.chance
}

cases.rarityName = cases.rarityName or {
    [1] = cases.rarity[1].name,
    [2] = cases.rarity[2].name,
    [3] = cases.rarity[3].name,
    [4] = cases.rarity[4].name,
    [5] = cases.rarity[5].name,
    common = cases.rarity.common.name,
    uncommon = cases.rarity.uncommon.name,
    rare = cases.rarity.rare.name,
    epic = cases.rarity.epic.name,
    legendary = cases.rarity.legendary.name
}

function cases.GetCase(id)
    return cases.list and cases.list[id]
end

function cases.GetPrize(cs, id)
    return cs and cs.prize and cs.prize[id]
end

function cases.GetRarityChance(rarity)
    local data = cases.rarity and cases.rarity[rarity]

    if istable(data) and data.chance then
        return tonumber(data.chance) or 0
    end

    return tonumber(cases.rarityChance[rarity]) or 1
end

function cases.GetLimitEnds(cs)
    if not cs then return 0 end

    if istable(cs.limit) then
        return tonumber(cs.limit.ends or cs.limit.finish or cs.limit.expires) or 0
    end

    return 0
end

function cases.GetLimitStarts(cs)
    if not cs then return 0 end

    if istable(cs.limit) then
        return tonumber(cs.limit.starts or cs.limit.start) or 0
    end

    return 0
end

function cases.IsLimited(cs)
    return istable(cs and cs.limit)
end

function cases.IsCaseAvailable(cs, now)
    if not cases.IsLimited(cs) then return true end

    now = now or os.time()

    local starts = cases.GetLimitStarts(cs)
    local ends = cases.GetLimitEnds(cs)

    if starts > 0 and now < starts then return false end
    if ends > 0 and now > ends then return false end

    return true
end

function cases.GetLimitSecondsLeft(cs, now)
    local ends = cases.GetLimitEnds(cs)

    if ends <= 0 then return 0 end

    return math.max(ends - (now or os.time()), 0)
end

function cases.GetLimitDaysLeft(cs, now)
    local left = cases.GetLimitSecondsLeft(cs, now)

    if left <= 0 then return 0 end

    return math.ceil(left / 86400)
end

function cases.RollPrize(id)
    local cs = cases.GetCase(id)
    if not cs or not cs.prize or #cs.prize < 1 then return end

    local rarities = {}
    local total = 0

    for _, prize in ipairs(cs.prize) do
        if not rarities[prize.rarity] then
            local chance = cases.GetRarityChance(prize.rarity)

            if chance > 0 then
                rarities[prize.rarity] = chance
                total = total + chance
            end
        end
    end

    if total <= 0 then return end

    local roll = math.Rand(0, total)
    local current = 0
    local rarity

    for k, chance in pairs(rarities) do
        current = current + chance

        if roll <= current then
            rarity = k
            break
        end
    end

    local pool = {}

    for k, prize in ipairs(cs.prize) do
        if prize.rarity == rarity then
            pool[#pool + 1] = k
        end
    end

    if #pool < 1 then return end

    local prizeId = pool[math.random(1, #pool)]
    return cs.prize[prizeId], prizeId, cs
end



local function caseIcon(fn)
	return CLIENT and uprp and uprp.GetWebMat and uprp.GetWebMat(fn) or Material('icon16/box.png')
end

function cases.GetLimitDaysLeft(cs)
	if not istable(cs) or not cs.limit then return 0 end
	local diff = (tonumber(cs.limit) or 0) - os.time()
	if diff <= 0 then return 0 end
	return math.ceil(diff / 86400)
end

local OTH_ICONS = {
	govorilka = 'donate/govorilka.png', sumkammo = 'donate/patroni.png',
	props_25 = 'donate/dpp.png', props_50 = 'donate/pp.png',
	props_100 = 'donate/stop.png', props_250 = 'donate/dvep.png',
}

local function P_MONEY(amt, rar)
	return { name = string.Comma(amt) .. ' ₽', rarity = rar, icon = caseIcon('bp_cur_game.png'), give = function(p) p:AddMoney(amt, 'Кейс') end }
end
local function P_DON(amt, rar)
	return { name = amt .. ' донат ₽', rarity = rar, icon = caseIcon('bp_cur_donate.png'), give = function(p) uprp.donate.AddPlayerBalance(p, amt) end }
end
local function P_WEP(name, id, wep, price, rar)
	return { name = name, rarity = rar, weaponclass = wep, icon = caseIcon('case_guns.png'), give = function(p) if SERVER and uprp.GrantKylItem then uprp.GrantKylItem(p, name, id, 'weapons', wep, price) end end }
end
local function P_MDL(name, id, mdl, cost, rar)
	return { name = name, rarity = rar, model = mdl, isPlayer = true, icon = caseIcon('case_skins.png'), give = function(p) if SERVER and uprp.GrantModel then uprp.GrantModel(p, id, cost) end end }
end
local function P_ACC(uid, name, mdl, price, rar)
	return { name = name, rarity = rar, model = mdl, icon = caseIcon('case_skins.png'), give = function(p) if SERVER and uprp.GrantAAS then uprp.GrantAAS(p, uid, mdl, price, name) end end }
end
local function P_OTH(name, id, cost, rar)
	local lp = OTH_ICONS[id]
	local ic = lp and (CLIENT and Material(lp, 'smooth mips') or Material('icon16/box.png')) or caseIcon('case_secret.png')
	return { name = name, rarity = rar, icon = ic, give = function(p) if SERVER and uprp.GrantKylItem then uprp.GrantKylItem(p, name, id, 'other', nil, cost) end end }
end
local function P_JOB(name, id, mdl, cost, rar)
	return { name = name, rarity = rar, model = mdl, isPlayer = true, icon = caseIcon('case_skins.png'), give = function(p) if SERVER and uprp.GrantKylItem then uprp.GrantKylItem(p, name, id, 'other', nil, cost) end end }
end
local function P_CAR(name, id, rcd, mdl, civPrice, rar)
	return { name = name, rarity = rar, model = mdl, icon = caseIcon('case_cars.png'), give = function(p) if SERVER and uprp.GrantCar then uprp.GrantCar(p, name, id, rcd, civPrice) end end }
end
local function P_VIP(name, rar)
	return { name = name, rarity = rar, icon = (CLIENT and Material('donate/vip.png', 'smooth mips') or Material('icon16/box.png')), give = function(p) if SERVER and uprp.GrantKylItem then uprp.GrantKylItem(p, 'VIP', 'vip', 'usergroups', nil, 890) end end }
end

-- All case prices increased by +15%
cases.list = {
	[1] = {
		name = 'Кейс «Новичок»', description = 'Идеальный старт: деньги, уникальные аксессуары, пистолеты, HQD, модели и VIP.', cost = 115, icon = caseIcon('case_starter.png'),
		prize = {
			P_MONEY(35000, 'common'),
			P_MONEY(60000, 'common'),
			P_DON(20, 'common'),
			P_ACC(1, 'Смешная обезьяна', 'models/roblox/funny_monkey.mdl', 366000, 'common'),
			P_ACC(2, 'Адора шляпа', 'models/roblox/adorabat.mdl', 385000, 'common'),
			P_OTH('Говорилка', 'govorilka', 50, 'common'),
			P_OTH('Сумка с патронами', 'sumkammo', 70, 'uncommon'),
			P_OTH('+25 пропов', 'props_25', 75, 'uncommon'),
			P_WEP('Отмычка', 'otmichka', 'lockpick', 120, 'uncommon'),
			P_WEP('HQD Энергетик', 'hqdenergy', 'weapon_vape_energydrink', 150, 'uncommon'),
			P_WEP('ПМ (навсегда)', 'pm', 'rwp_tfa_pist_pm', 350, 'rare'),
			P_WEP('TT-33 (навсегда)', 'tt33', 'rwp_tfa_pist_tt33', 370, 'rare'),
			P_ACC(3, 'Паук', 'models/roblox/spider_cap.mdl', 375000, 'rare'),
			P_DON(100, 'rare'),
			P_MDL('Барни пивозавр', 'barneypivozavr', 'models/addons/barney_pivozavr_pm.mdl', 425, 'epic'),
			P_VIP('VIP (навсегда)', 'legendary'),
		}
	},
	[2] = {
		name = 'Кейс «Банкир»', description = 'Чистые деньги: только игровая валюта и донат-рубли до 500 ₽ и 2 500 000 ₽!', cost = 170, icon = caseIcon('case_money.png'),
		prize = {
			P_MONEY(50000, 'common'),
			P_MONEY(85000, 'common'),
			P_MONEY(120000, 'common'),
			P_DON(25, 'common'),
			P_DON(40, 'common'),
			P_MONEY(200000, 'uncommon'),
			P_MONEY(300000, 'uncommon'),
			P_DON(75, 'uncommon'),
			P_DON(110, 'uncommon'),
			P_MONEY(500000, 'rare'),
			P_DON(180, 'rare'),
			P_MONEY(1000000, 'epic'),
			P_DON(320, 'epic'),
			P_MONEY(2500000, 'legendary'),
			P_DON(550, 'legendary'),
		}
	},
	[3] = {
		name = 'Секретный кейс', description = 'Микс наград: донат-оружие, щит, редкие аксессуары, модели, авто и платные профессии!', cost = 230, icon = caseIcon('case_secret.png'),
		prize = {
			P_MONEY(100000, 'common'),
			P_DON(40, 'common'),
			P_ACC(4, 'АФРО', 'models/captainbigbutt/skeyler/hats/afro.mdl', 365000, 'common'),
			P_ACC(5, 'Мишка', 'models/captainbigbutt/skeyler/hats/bear_hat.mdl', 453500, 'common'),
			P_WEP('Взломщик кейпада', 'keypadcrak', 'keypad_cracker', 120, 'uncommon'),
			P_WEP('HQD Черника', 'hqdblub', 'weapon_vape_blueberry', 150, 'uncommon'),
			P_WEP('Щит', 'balishield', 'heavy_shield', 300, 'uncommon'),
			P_OTH('+100 пропов', 'props_100', 120, 'uncommon'),
			P_ACC(6, 'Ковбойская шляпа', 'models/captainbigbutt/skeyler/hats/cowboyhat.mdl', 245000, 'rare'),
			P_WEP('AKS-74U', 'aks74u', 'rwp_tfa_smg_aks74u', 610, 'rare'),
			P_WEP('SR-3M Вихрь', 'vikhr', 'rwp_tfa_assault_vikhr', 560, 'rare'),
			P_MDL('Тайлер Дерден', 'tyler', 'models/player/tyler.mdl', 590, 'epic'),
			P_JOB('Профессия «Оперативник»', 'job_helga', 'models/cso2/player/ct_helga_player.mdl', 1000, 'epic'),
			P_JOB('Профессия «ОПГ»', 'job_shapoklyak', 'models/zhmurki/serega.mdl', 1000, 'epic'),
			P_CAR('GAZ-66', 'dcar_gaz66', 282, 'models/silyrunningdigital/gaz_66.mdl', 3000, 'legendary'),
			P_JOB('Профессия «Вова Адидас»', 'job_vova_adidas', 'models/player/zubenko.mdl', 2000, 'legendary'),
		}
	},
	[4] = {
		name = 'Кейс «Арсенал»', description = 'Полный боевой арсенал RWP навсегда: от ПМ и АК до ППШ-41, Сайги-20К, ПКП и ПТРС-41!', cost = 285, icon = caseIcon('case_guns.png'),
		prize = {
			P_WEP('Пистолет Макарова', 'pm', 'rwp_tfa_pist_pm', 350, 'common'),
			P_WEP('TT-33', 'tt33', 'rwp_tfa_pist_tt33', 370, 'common'),
			P_WEP('PB', 'pb', 'rwp_tfa_pist_pb', 400, 'common'),
			P_WEP('OtS-33', 'ot33', 'rwp_tfa_pist_ot33', 410, 'common'),
			P_WEP('MP-443', 'mp443', 'rwp_tfa_pist_mp443', 415, 'common'),
			P_WEP('GSH-18', 'gsh18', 'rwp_tfa_pist_gsh18', 430, 'common'),
			P_WEP('PP2000', 'pp2000', 'rwp_tfa_smg_pp2000', 610, 'uncommon'),
			P_WEP('AKS-74U', 'aks74u', 'rwp_tfa_smg_aks74u', 610, 'uncommon'),
			P_WEP('PP19-01 Витязь', 'pp1901', 'rwp_tfa_smg_pp1901', 650, 'uncommon'),
			P_WEP('SKS', 'sks', 'rwp_tfa_assault_sks', 670, 'uncommon'),
			P_WEP('SR-3M Вихрь', 'vikhr', 'rwp_tfa_assault_vikhr', 560, 'uncommon'),
			P_WEP('OC-14 Гроза', 'groza', 'rwp_tfa_assault_groza', 730, 'rare'),
			P_WEP('AS VAL', 'val', 'rwp_tfa_assault_val', 750, 'rare'),
			P_WEP('AK-74', 'ak74', 'rwp_tfa_assault_ak74', 760, 'rare'),
			P_WEP('AK-12', 'ak12', 'rwp_tfa_assault_ak12', 770, 'rare'),
			P_WEP('AEK-971', 'aek971', 'rwp_tfa_assault_aek971', 795, 'rare'),
			P_WEP('PPSH-41', 'ppsh41', 'rwp_tfa_smg_ppsh41', 860, 'epic'),
			P_WEP('VSS Vintorez', 'snipervss', 'rwp_tfa_sniper_vss', 850, 'epic'),
			P_WEP('SVD', 'svd', 'rwp_tfa_sniper_svd', 920, 'epic'),
			P_WEP('Becas 12M', 'becas12m', 'rwp_tfa_shotgun_becas12m', 950, 'epic'),
			P_WEP('KS-23', 'ks23', 'rwp_tfa_shotgun_ks23', 970, 'epic'),
			P_WEP('PKM', 'pkm', 'rwp_tfa_heavy_pkm', 1050, 'epic'),
			P_WEP('PTRS-41', 'ptrs41', 'rwp_tfa_sniper_ptrs41', 1300, 'legendary'),
			P_WEP('PKP Pecheneg', 'pkp', 'rwp_tfa_heavy_pkp', 1350, 'legendary'),
			P_WEP('Saiga 20K', 'saiga20k', 'rwp_tfa_shotgun_saiga20k', 1450, 'legendary'),
		}
	},
	[5] = {
		name = 'Кейс «50/50 Казино»', description = 'Риск и азарт: крупный выигрыш в игровой и донат-валюте, ножи и VIP!', cost = 285, icon = caseIcon('case_5050.png'),
		prize = {
			P_MONEY(50000, 'common'),
			P_MONEY(80000, 'common'),
			P_DON(25, 'common'),
			P_DON(50, 'common'),
			P_ACC(7, 'Шапка Федора', 'models/captainbigbutt/skeyler/hats/fedora.mdl', 265000, 'common'),
			P_MONEY(300000, 'uncommon'),
			P_DON(120, 'uncommon'),
			P_WEP('HQD Ананас', 'hqdananas', 'weapon_vape', 150, 'uncommon'),
			P_WEP('Керамбит | Градиент', 'karambit_fade', 'csgo_karambit_fade', 350, 'rare'),
			P_MONEY(600000, 'rare'),
			P_DON(250, 'rare'),
			P_MONEY(1200000, 'epic'),
			P_DON(450, 'epic'),
			P_VIP('VIP (навсегда)', 'epic'),
			P_DON(900, 'legendary'),
			P_MONEY(2500000, 'legendary'),
		}
	},
	[6] = {
		name = 'Хэллоуин кейс', description = 'Тёмные аксессуары, ножи, модели, автоматы и редкий донат.', cost = 320, icon = caseIcon('case_halloween.png'),
		prize = {
			P_MONEY(110000, 'common'),
			P_DON(45, 'common'),
			P_ACC(8, 'Лягушка', 'models/captainbigbutt/skeyler/hats/frog_hat.mdl', 457500, 'common'),
			P_ACC(9, 'Новогодняя шапка', 'models/captainbigbutt/skeyler/hats/santa.mdl', 1000, 'common'),
			P_ACC(10, 'Соломенная шляпа', 'models/captainbigbutt/skeyler/hats/strawhat.mdl', 242500, 'uncommon'),
			P_ACC(11, 'Сомбреро', 'models/gmod_tower/sombrero.mdl', 357500, 'uncommon'),
			P_WEP('Нож-бабочка | Кровавая паутина', 'butterfly_crimson', 'csgo_butterfly_crimsonwebs', 350, 'uncommon'),
			P_WEP('Штык-нож М9 | Кровавая паутина', 'm9bayonet_crimson', 'csgo_m9_crimsonwebs', 350, 'uncommon'),
			P_ACC(12, 'Цилиндр', 'models/gmod_tower/tophat.mdl', 160000, 'rare'),
			P_WEP('OC-14 Гроза', 'groza', 'rwp_tfa_assault_groza', 730, 'rare'),
			P_MDL('Панк Эви', 'punkevi', 'models/sienna/sienna_playermodel/sienna_pm.mdl', 550, 'rare'),
			P_MDL('Человек Камень', 'stone_man', 'models/dawson/stoned_men/stone_man/stone_man.mdl', 550, 'epic'),
			P_MDL('Комбайн', 'combine', 'models/adidas_combine/playermodel/adidas_combine.mdl', 550, 'epic'),
			P_WEP('AS VAL', 'val', 'rwp_tfa_assault_val', 750, 'epic'),
			P_MDL('Иностранный агент', 'ingoagent', 'models/player/sunsh1ne/morgenstern.mdl', 550, 'legendary'),
		}
	},
	[7] = {
		name = 'Новогодний кейс', description = 'Праздничные модели Деда Мороза и Снегурочки, зимние аксессуары, донат и авто!', cost = 345, icon = caseIcon('case_newyear.png'),
		prize = {
			P_MONEY(150000, 'common'),
			P_DON(60, 'common'),
			P_ACC(13, 'Курица', 'models/lordvipes/billyhatcherhat/billyhatcherhat.mdl', 150000, 'common'),
			P_ACC(14, 'Генеральская фуражка', 'models/lordvipes/generalpepperhat/generalpepperhat.mdl', 200000, 'common'),
			P_ACC(15, 'Кепка Трампа', 'models/data_expunged/politics/maga_hat_01/maga_hat_01.mdl', 475000, 'uncommon'),
			P_WEP('HQD Яблоко', 'hqdapple', 'weapon_vape_apple', 150, 'uncommon'),
			P_OTH('+100 пропов', 'props_100', 120, 'uncommon'),
			P_MDL('BBT', 'bbt', 'models/player/big_baby_tape.mdl', 550, 'rare'),
			P_MDL('Альтушка', 'altushka', 'models/gruchk/oc/female_02.mdl', 550, 'rare'),
			P_DON(200, 'rare'),
			P_MDL('Дед Мороз', 'dedmoroz', 'models/player/christmas/santa.mdl', 500, 'epic'),
			P_MDL('Снегурочка', 'snegurochka', 'models/cso2/ct_helga01xmas/ct_helga01.mdl', 650, 'epic'),
			P_VIP('VIP (навсегда)', 'epic'),
			P_CAR('Dodge Charger SRT Hellcat', nil, 241, 'models/crsk_autos/dodge/charger_srt_hellcat_2015.mdl', 8750000, 'legendary'),
			P_CAR('Lamborghini Huracan', 'dcar_huracan', 269, 'models/LoneWolfie/lam_huracan.mdl', 4000, 'legendary'),
		}
	},
	[8] = {
		name = 'Кейс «Скины»', description = 'Все уникальные модели персонажей из F4 → Модели в одном кейсе!', cost = 345, icon = caseIcon('case_skins.png'),
		prize = {
			P_MDL('Барни пивозавр', 'barneypivozavr', 'models/addons/barney_pivozavr_pm.mdl', 425, 'common'),
			P_MDL('ВДВшник', 'vdvshnik', 'models/ded_vdv/ded_vdv.mdl', 500, 'common'),
			P_MDL('Рикардо Милос', 'ricardo_milos', 'models/player/ricardo.mdl', 500, 'common'),
			P_MDL('Дед Мороз', 'dedmoroz', 'models/player/christmas/santa.mdl', 500, 'uncommon'),
			P_MDL('Леон', 'leon', 'models/1000shells/professional/professional.mdl', 520, 'uncommon'),
			P_MDL('Человек Камень', 'stone_man', 'models/dawson/stoned_men/stone_man/stone_man.mdl', 550, 'uncommon'),
			P_MDL('Комбайн', 'combine', 'models/adidas_combine/playermodel/adidas_combine.mdl', 550, 'rare'),
			P_MDL('BBT', 'bbt', 'models/player/big_baby_tape.mdl', 550, 'rare'),
			P_MDL('Панк Эви', 'punkevi', 'models/sienna/sienna_playermodel/sienna_pm.mdl', 550, 'rare'),
			P_MDL('Альтушка', 'altushka', 'models/gruchk/oc/female_02.mdl', 550, 'epic'),
			P_MDL('Иностранный агент', 'ingoagent', 'models/player/sunsh1ne/morgenstern.mdl', 550, 'epic'),
			P_MDL('Тайлер Дерден', 'tyler', 'models/player/tyler.mdl', 590, 'legendary'),
			P_MDL('Снегурочка', 'snegurochka', 'models/cso2/ct_helga01xmas/ct_helga01.mdl', 650, 'legendary'),
		}
	},
	[9] = {
		name = 'Кейс «Дракон»', description = 'Элитные винтовки, ножи, аксессуары, модели и спорткары!', cost = 400, icon = caseIcon('case_dragon.png'),
		prize = {
			P_MONEY(180000, 'common'),
			P_DON(70, 'common'),
			P_ACC(16, 'Кепка', 'models/gmod_tower/baseballcap.mdl', 125000, 'common'),
			P_WEP('PP19-01 Витязь', 'pp1901', 'rwp_tfa_smg_pp1901', 650, 'common'),
			P_WEP('SKS', 'sks', 'rwp_tfa_assault_sks', 670, 'uncommon'),
			P_WEP('Штык-нож | Зуб тигра', 'bayonet_tiger', 'csgo_bayonet_tiger', 350, 'uncommon'),
			P_OTH('+250 пропов', 'props_250', 170, 'uncommon'),
			P_WEP('OC-14 Гроза', 'groza', 'rwp_tfa_assault_groza', 730, 'rare'),
			P_WEP('AKM', 'akm', 'rwp_tfa_assault_akm', 780, 'rare'),
			P_ACC(18, 'Ведро KFC', 'models/gmod_tower/kfcbucket.mdl', 325000, 'rare'),
			P_WEP('SV-98', 'sv98', 'rwp_tfa_sniper_sv98', 970, 'epic'),
			P_WEP('PPSH-41', 'ppsh41', 'rwp_tfa_smg_ppsh41', 860, 'epic'),
			P_MDL('Иностранный агент', 'ingoagent', 'models/player/sunsh1ne/morgenstern.mdl', 550, 'epic'),
			P_WEP('Saiga 20K', 'saiga20k', 'rwp_tfa_shotgun_saiga20k', 1450, 'legendary'),
			P_CAR('Lamborghini Huracan', 'dcar_huracan', 269, 'models/LoneWolfie/lam_huracan.mdl', 4000, 'legendary'),
		}
	},
	[10] = {
		name = 'Зимний кейс «Снегурочка»', description = 'Зимняя коллекция: главная награда — Снегурочка, а также Дед Мороз, аксессуары, оружие и VIP!', cost = 400, icon = caseIcon('case_winter.png'),
		prize = {
			P_MONEY(160000, 'common'),
			P_DON(75, 'common'),
			P_ACC(19, 'HeadCrab', 'models/gmod_tower/headcrabhat.mdl', 451611, 'common'),
			P_ACC(20, 'Американская шляпа', 'models/americahat/americahat.mdl', 230000, 'common'),
			P_ACC(21, 'Пивная шляпа', 'models/beerhat/beerhat.mdl', 235000, 'uncommon'),
			P_ACC(22, 'Офицерская фуражка', 'models/captainshat/captainshat.mdl', 340000, 'uncommon'),
			P_WEP('AKS-74U', 'aks74u', 'rwp_tfa_smg_aks74u', 610, 'uncommon'),
			P_WEP('Керамбит | Зуб тигра', 'karambit_tiger', 'csgo_karambit_tiger', 350, 'uncommon'),
			P_DON(180, 'rare'),
			P_MDL('Альтушка', 'altushka', 'models/gruchk/oc/female_02.mdl', 550, 'rare'),
			P_MDL('Дед Мороз', 'dedmoroz', 'models/player/christmas/santa.mdl', 500, 'rare'),
			P_WEP('AS VAL', 'val', 'rwp_tfa_assault_val', 750, 'epic'),
			P_WEP('AK-101 (Прицел)', 'ak101', 'rwp_tfa_assault_ak101', 895, 'epic'),
			P_VIP('VIP (навсегда)', 'epic'),
			P_MDL('Снегурочка', 'snegurochka', 'models/cso2/ct_helga01xmas/ct_helga01.mdl', 650, 'legendary'),
		}
	},
	[11] = {
		name = 'Адский кейс «666»', description = 'Высокие ставки: коллекция аксессуаров, крупные суммы рублей, донат, стволы и гиперкары!', cost = 460, icon = caseIcon('case_hell.png'),
		prize = {
			P_MONEY(200000, 'common'),
			P_MONEY(350000, 'common'),
			P_DON(90, 'common'),
			P_DON(140, 'common'),
			P_ACC(23, 'Уши кролика', 'models/bunnyears/bunnyears.mdl', 341000, 'common'),
			P_ACC(24, 'Тыква', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/pumpkin_head.mdl', 339000, 'common'),
			P_ACC(25, 'Белая акула', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/great_white_shark.mdl', 1025000, 'uncommon'),
			P_ACC(26, 'Tako Luka', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/tako_luka.mdl', 475000, 'uncommon'),
			P_ACC(27, 'Шапочка Медсестры', 'models/b_cansin/hatsune miku project diva future tone/player_models/accessory/hats/general/nurses_cap.mdl', 353500, 'uncommon'),
			P_MONEY(600000, 'uncommon'),
			P_DON(220, 'uncommon'),
			P_WEP('OC-14 Гроза', 'groza', 'rwp_tfa_assault_groza', 730, 'rare'),
			P_WEP('AS VAL', 'val', 'rwp_tfa_assault_val', 750, 'rare'),
			P_MONEY(1200000, 'rare'),
			P_DON(380, 'rare'),
			P_JOB('Профессия «Вова Адидас»', 'job_vova_adidas', 'models/player/zubenko.mdl', 2000, 'epic'),
			P_WEP('PTRS-41', 'ptrs41', 'rwp_tfa_sniper_ptrs41', 1300, 'epic'),
			P_CAR('Lamborghini Huracan', 'dcar_huracan', 269, 'models/LoneWolfie/lam_huracan.mdl', 4000, 'legendary'),
			P_CAR('2017 Bugatti Chiron', 'dcar_chiron', 278, 'models/skyautomotive/bugatti_chiron.mdl', 5000, 'legendary'),
		}
	},
	[12] = {
		name = 'Авто-кейс «Мажор»', description = 'ТОЛЬКО АВТОМОБИЛИ! От классики до Lamborghini Huracan и 2017 Bugatti Chiron!', cost = 575, icon = caseIcon('case_cars.png'),
		prize = {
			P_CAR('ZAZ-968M', nil, 146, 'models/crsk_autos/zaz/968m.mdl', 200000, 'common'),
			P_CAR('VAZ 2101 Low', nil, 153, 'models/crsk_autos/avtovaz/2101.mdl', 230000, 'common'),
			P_CAR('VAZ 2109', nil, 158, 'models/crsk_autos/avtovaz/2109.mdl', 250000, 'common'),
			P_CAR('VAZ-2113 10', nil, 161, 'models/crsk_autos/avtovaz/2113.mdl', 320000, 'common'),
			P_CAR('GAZ-24 Volga Low', nil, 175, 'models/crsk_autos/gaz/24_volga.mdl', 550000, 'common'),
			P_CAR('Saab 900 Turbo 1989', nil, 189, 'models/crsk_autos/saab/900turbo_1989.mdl', 750000, 'uncommon'),
			P_CAR('Chevrolet Caprice 1993', nil, 197, 'models/crsk_autos/chevrolet/caprice_1993.mdl', 1000000, 'uncommon'),
			P_CAR('Honda Accord 2008', nil, 201, 'models/crsk_autos/honda/accord_2008.mdl', 1100000, 'uncommon'),
			P_CAR('Toyota Chaser Tourer V X100 1998', nil, 205, 'models/crsk_autos/toyota/chaservtourerx100_1998.mdl', 1900000, 'uncommon'),
			P_CAR('Toyota Camry XV50 16', nil, 209, 'models/crsk_autos/toyota/camry_xv50_2016.mdl', 2500000, 'rare'),
			P_CAR('BMW 750li F02 2009', nil, 214, 'models/crsk_autos/bmw/750li_f02_2009.mdl', 3100000, 'rare'),
			P_CAR('Audi A4 Quattro 2016', nil, 219, 'models/crsk_autos/audi/a4_quattro_2016.mdl', 3500000, 'rare'),
			P_CAR('Mercedes-Benz C250 W205 2014', nil, 223, 'models/crsk_autos/mercedes-benz/cklasse_w205_2014.mdl', 3750000, 'epic'),
			P_CAR('Kia Stinger GT 2018', nil, 231, 'models/crsk_autos/kia/stinger_gt_2018.mdl', 5600000, 'epic'),
			P_CAR('Lamborghini Huracan', 'dcar_huracan', 269, 'models/LoneWolfie/lam_huracan.mdl', 4000, 'legendary'),
			P_CAR('2017 Bugatti Chiron', 'dcar_chiron', 278, 'models/skyautomotive/bugatti_chiron.mdl', 5000, 'legendary'),
		}
	},
}
