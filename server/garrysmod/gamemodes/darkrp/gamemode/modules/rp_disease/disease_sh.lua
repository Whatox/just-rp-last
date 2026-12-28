-- "gamemodes\\darkrp\\gamemode\\modules\\rp_disease\\disease_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.disease = rp.disease or {}
local D = rp.disease

D.Diseases = {
	cold = {
		id = "cold",
		name = "Простуда",
		danger = "Низкая",
		dangerCol = Color(134, 205, 72),
		duration = 720, -- 12 мин (проходит сама)
		selfHeal = true,
		spreadChance = 0.08,
		speedMult = 0.92,
		hpLoss = 0,
		cureItem = "pills",
		cureName = "Таблетки или врач",
		healCost = 3000,
		desc = "Кашель, чихание, лёгкое замедление. Проходит сама за 10–15 мин.",
	},
	flu = {
		id = "flu",
		name = "Грипп",
		danger = "Средняя",
		dangerCol = Color(255, 200, 80),
		duration = 1020, -- 17 мин
		selfHeal = true,
		spreadChance = 0.12,
		speedMult = 0.85,
		hpLoss = 0,
		shake = true,
		cureItem = "pills",
		cureName = "Таблетки (противовирусные) или врач",
		healCost = 5000,
		desc = "Слабость, замедление и лёгкая тряска экрана. Передаётся по воздуху.",
	},
	poison = {
		id = "poison",
		name = "Отравление",
		danger = "Средняя",
		dangerCol = Color(180, 215, 70),
		duration = 960,
		selfHeal = true,
		spreadChance = 0,
		speedMult = 0.90,
		hpLoss = 2,
		hpFloor = 25,
		cureItem = "antidote",
		cureName = "Антидот или промывание у врача",
		healCost = 5500,
		desc = "Тошнота и постепенная потеря здоровья. Возникает от испорченной еды.",
	},
	infection = {
		id = "infection",
		name = "Инфекция",
		danger = "Высокая",
		dangerCol = Color(235, 130, 45),
		duration = 1800,
		selfHeal = false,
		spreadChance = 0.10,
		speedMult = 0.82,
		hpLoss = 2,
		hpFloor = 15,
		cureItem = "antibiotics",
		cureName = "Антибиотики или врач",
		healCost = 8500,
		desc = "Потеря здоровья и сильное замедление. Требует лечения антибиотиками.",
	},
	plague = {
		id = "plague",
		name = "Чума",
		danger = "Очень высокая",
		dangerCol = Color(194, 56, 56),
		duration = 1800,
		selfHeal = false,
		spreadChance = 0.15,
		speedMult = 0.75,
		hpLoss = 3,
		hpFloor = 10,
		shake = true,
		cureItem = "antibiotics",
		cureName = "Дорогое лечение в больнице / Антибиотики",
		healCost = 15000,
		desc = "Тяжёлая слабость, кашель и потеря HP. Срочно обратитесь к врачу!",
	},
}

D.Items = {
	{ id = "medkit",      name = "Аптечка",               price = 1500, docPrice = 750,  icon = "heart",      desc = "Восстанавливает +35 HP при лёгких травмах." },
	{ id = "pills",       name = "Таблетки",              price = 2000, docPrice = 1000, icon = "plus",       desc = "Лечат Простуду и Грипп." },
	{ id = "antidote",    name = "Антидот",               price = 3500, docPrice = 1750, icon = "leaf",       desc = "Лечит Отравление." },
	{ id = "antibiotics", name = "Антибиотики",           price = 5000, docPrice = 2500, icon = "shield",     desc = "Лечат Инфекцию и ослабляют Чуму." },
	{ id = "mask",        name = "Медицинская маска",     price = 1200, docPrice = 600,  icon = "user",       desc = "Снижает шанс заражения на 70% (15 мин)." },
	{ id = "gloves",      name = "Медицинские перчатки",  price = 1000, docPrice = 500,  icon = "handfist",   desc = "Защищают врача от контактного заражения (15 мин)." },
	{ id = "diagkit",     name = "Диагностический набор", price = 2500, docPrice = 1000, icon = "search",     desc = "Показывает точную болезнь и стадию игрока перед вами." },
}

D.ItemById = {}
for _, it in ipairs(D.Items) do D.ItemById[it.id] = it end

D.StageNames = {
	[1] = "Стадия 1: Заражение",
	[2] = "Стадия 2: Симптомы",
	[3] = "Стадия 3: Тяжёлая форма",
}

function D.IsMedic(pl)
	if not IsValid(pl) then return false end
	local job = rp.teams and rp.teams[pl:Team()]
	return job and job.category == "Поликлиника" or false
end
