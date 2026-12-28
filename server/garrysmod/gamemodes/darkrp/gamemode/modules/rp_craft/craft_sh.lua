-- "gamemodes\\darkrp\\gamemode\\modules\\rp_craft\\craft_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.craft = rp.craft or {}
local C = rp.craft

C.UseDist = 200
C.CrateAmount = 50

C.Categories = {
	"Все",
	"Пистолеты",
	"ПП",
	"Дробовики",
	"Автоматы",
	"Снайперские",
	"Тяжёлое",
}

C.Recipes = {
	-- Пистолеты (10 — 75 мат.)
	{ class = "rwp_tfa_pist_pm",         name = "Пистолет Макарова (ПМ)",  cat = "Пистолеты",   mats = 10,   time = 3,  model = "models/weapons/w_murd_makarov.mdl" },
	{ class = "rwp_tfa_pist_pb",         name = "Пистолет ПБ",             cat = "Пистолеты",   mats = 20,   time = 3,  model = "models/weapons/w_makarov_pb.mdl" },
	{ class = "rwp_tfa_pist_tt33",       name = "Пистолет ТТ-33",          cat = "Пистолеты",   mats = 30,   time = 3,  model = "models/weapons/w_pist_tt38.mdl" },
	{ class = "rwp_tfa_pist_mp443",      name = "MP-443 «Грач»",           cat = "Пистолеты",   mats = 40,   time = 4,  model = "models/weapons/rinfect/battlefield_3/pistols/pist_mp443.mdl" },
	{ class = "rwp_tfa_pist_gsh18",      name = "ГШ-18",                   cat = "Пистолеты",   mats = 50,   time = 4,  model = "models/weapons/tfa_w_gsh18.mdl" },
	{ class = "rwp_tfa_pist_ot33",       name = "ОЦ-33 «Пернач»",          cat = "Пистолеты",   mats = 65,   time = 4,  model = "models/weapons/w_pist_ot33pemac.mdl" },
	{ class = "rwp_tfa_pist_mp416rex",   name = "MP-412 REX",              cat = "Пистолеты",   mats = 75,   time = 4,  model = "models/weapons/w_bf3_mp412rex.mdl" },

	-- Пистолеты-пулемёты (100 — 220 мат.)
	{ class = "rwp_tfa_smg_pp2000",      name = "ПП-2000",                 cat = "ПП",          mats = 100,  time = 5,  model = "models/weapons/w_bf4_pp2000.mdl" },
	{ class = "rwp_tfa_smg_ppsh41",      name = "ППШ-41",                  cat = "ПП",          mats = 130,  time = 5,  model = "models/weapons/w_smg_ppv.mdl" },
	{ class = "rwp_tfa_smg_pp1901",      name = "ПП-19-01 «Витязь»",       cat = "ПП",          mats = 160,  time = 5,  model = "models/weapons/w_smg_ppv.mdl" },
	{ class = "rwp_tfa_smg_aks74u",      name = "АКС-74У",                 cat = "ПП",          mats = 190,  time = 5,  model = "models/weapons/w_rif_ak74u.mdl" },
	{ class = "rwp_tfa_smg_9a91",        name = "9А-91",                   cat = "ПП",          mats = 220,  time = 6,  model = "models/weapons/w_dmg_vikhr.mdl" },

	-- Дробовики (140 — 320 мат.)
	{ class = "rwp_tfa_shotgun_becas12m",name = "Бекас-12М",               cat = "Дробовики",   mats = 140,  time = 5,  model = "models/weapons/w_remmy_fix.mdl" },
	{ class = "rwp_tfa_shotgun_mp153",   name = "МР-153",                  cat = "Дробовики",   mats = 180,  time = 5,  model = "models/weapons/w_remmy_fix.mdl" },
	{ class = "rwp_tfa_shotgun_ks23",    name = "КС-23",                   cat = "Дробовики",   mats = 250,  time = 6,  model = "models/weapons/w_bo_ks23.mdl" },
	{ class = "rwp_tfa_shotgun_saiga20k",name = "Сайга-20К",               cat = "Дробовики",   mats = 320,  time = 6,  model = "models/weapons/w_rif_az47.mdl" },

	-- Автоматы и карабины (260 — 600 мат.)
	{ class = "rwp_tfa_assault_sks",     name = "СКС",                     cat = "Автоматы",    mats = 260,  time = 6,  model = "models/weapons/sks.mdl" },
	{ class = "rwp_tfa_assault_mosin9130",name = "Винтовка Мосина 91/30",  cat = "Автоматы",    mats = 280,  time = 6,  model = "models/red orchestra 2/russians/weapons/mn9130.mdl" },
	{ class = "rwp_tfa_assault_vepr",    name = "Вепрь",                   cat = "Автоматы",    mats = 320,  time = 6,  model = "models/weapons/w_nao_ak74.mdl" },
	{ class = "rwp_tfa_assault_ak74",    name = "АК-74",                   cat = "Автоматы",    mats = 380,  time = 7,  model = "models/weapons/w_nao_ak74.mdl" },
	{ class = "rwp_tfa_assault_akm",     name = "АКМ",                     cat = "Автоматы",    mats = 410,  time = 7,  model = "models/weapons/w_rif_ark7.mdl" },
	{ class = "rwp_tfa_assault_ak101",   name = "АК-101",                  cat = "Автоматы",    mats = 440,  time = 7,  model = "models/weapons/w_ak107.mdl" },
	{ class = "rwp_tfa_assault_ak12",    name = "АК-12",                   cat = "Автоматы",    mats = 480,  time = 7,  model = "models/weapons/w_rif_ak12.mdl" },
	{ class = "rwp_tfa_assault_aek971",  name = "АЕК-971",                 cat = "Автоматы",    mats = 520,  time = 7,  model = "models/weapons/w_rif_aek97.mdl" },
	{ class = "rwp_tfa_assault_vikhr",   name = "СР-3М «Вихрь»",           cat = "Автоматы",    mats = 540,  time = 7,  model = "models/weapons/w_dmg_vikhr.mdl" },
	{ class = "rwp_tfa_assault_groza",   name = "ОЦ-14 «Гроза»",           cat = "Автоматы",    mats = 570,  time = 8,  model = "models/weapons/w_rif_groza.mdl" },
	{ class = "rwp_tfa_assault_val",     name = "АС «Вал»",                cat = "Автоматы",    mats = 600,  time = 8,  model = "models/weapons/w_dmg_vally.mdl" },

	-- Снайперские винтовки (550 — 950 мат.)
	{ class = "rwp_tfa_sniper_svt40",    name = "СВТ-40",                  cat = "Снайперские", mats = 550,  time = 8,  model = "models/weapons/w_svt_40.mdl" },
	{ class = "rwp_tfa_sniper_vss",      name = "ВСС «Винторез»",          cat = "Снайперские", mats = 680,  time = 8,  model = "models/weapons/w_p4f_vss.mdl" },
	{ class = "rwp_tfa_sniper_svu",      name = "СВУ",                     cat = "Снайперские", mats = 740,  time = 9,  model = "models/weapons/w_dragunov_svu.mdl" },
	{ class = "rwp_tfa_sniper_svd",      name = "СВД Драгунова",           cat = "Снайперские", mats = 800,  time = 9,  model = "models/weapons/w_svd_dragunov.mdl" },
	{ class = "rwp_tfa_sniper_sv98",     name = "СВ-98",                   cat = "Снайперские", mats = 860,  time = 9,  model = "models/weapons/w_snip_bf3_sv98.mdl" },
	{ class = "rwp_tfa_sniper_vssk",     name = "ВССК «Выхлоп»",           cat = "Снайперские", mats = 920,  time = 10, model = "models/weapons/w_gho_vks.mdl" },
	{ class = "rwp_tfa_sniper_ptrs41",   name = "ПТРС-41",                 cat = "Снайперские", mats = 950,  time = 10, model = "models/weapons/w_svd_dragunov.mdl" },

	-- Тяжёлое оружие (750 — 1000 мат.)
	{ class = "rwp_tfa_heavy_rpk74",     name = "РПК-74",                  cat = "Тяжёлое",     mats = 750,  time = 9,  model = "models/weapons/w_rif_ak47.mdl" },
	{ class = "rwp_tfa_heavy_pkm",       name = "ПКМ",                     cat = "Тяжёлое",     mats = 900,  time = 10, model = "models/weapons/w_mach_russ_pkm.mdl" },
	{ class = "rwp_tfa_heavy_pkp",       name = "ПКП «Печенег»",           cat = "Тяжёлое",     mats = 1000, time = 10, model = "models/weapons/w_mach_pecheneg.mdl" },
}

C.RecipeByClass = {}
for i, r in ipairs(C.Recipes) do
	r.id = i
	C.RecipeByClass[r.class] = r
end
