-- "addons\\eui\\lua\\eui\\modules\\gangs\\sh_init.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
---copyright @tochnoment

eui.gang = eui.gang or {}
eui.gang.upgrades = eui.gang.upgrades or {}
eui.gang.styles = {}
eui.gang.cfg = {
    minNameLength = 3,
    maxNameLength = 20,
    creationPrice = ( 500000 ),
    extraSlotPrice = ( 50000 ),
    extraSlotPriceMul = 0.45,
    jobs = {
        'TEAM_GANGSTER',
        'TEAM_PROGANGSTER',
        'TEAM_GANGBOSS',
    },
    capturePrepareTime = 60,
    captureGameTime = 120,
    defaultMemberLimit = 6,
    ownageIncomeInterval = 15 * 60, -- интервал
    ownageIncome = 3000, -- доход за владение территорией, получает каждый участник банды
    ownagePts = 1, -- PTS организации за каждую территорию вместе с бонусом (рейтинг в F4 → Организация → Рейтинг)
    warGeneralCooldown = 300, -- как часто на карте могут происходить войны за точки
    warGangCooldown = 900 -- как часто банда может объявлять захват точек
}

eui.gang.rank = {
    MEMBER = 0,
    ADMIN = 1,
    LEADER = 2
}

eui.gang.message = {
    AREA_WAR_PREPARE = 0,
    AREA_WAR_STARTED = 1,
    AREA_WAR_END = 2,
    AREA_FREE_CLAIMED = 3
}

eui.gang.ranks = {
    [eui.gang.rank.MEMBER] = {
        name = 'Участник',
        color = Color(255, 255, 255),
        permissions = {}
    },
    [eui.gang.rank.ADMIN] = {
        name = 'Модератор',
        max = 4,
        color = Color(80, 112, 192),
        permissions = {
            canKick = true,
            canInvite = true
        }
    },
    [eui.gang.rank.LEADER] = {
        name = 'Лидер',
        max = 1,
        color = Color(192, 80, 80),
        permissions = {
            canKick = true,
            canSetRank = true,
            canInvite = true,
            canDisband = true
        }
    },
}

nw.Register('Gang')
    :Write(net.WriteUInt, 16)
    :Read(net.ReadUInt, 16)
    :SetPlayer()

nw.Register('GangCaptureAreas')
    :Write(net.WriteTable)
    :Read(net.ReadTable)
    :SetGlobal()

nw.Register('GangCurrentWar')
    :Write(net.WriteTable)
    :Read(net.ReadTable)
    :SetGlobal()

function eui.gang.GetAreas()
    return (nw.GetGlobal('GangCaptureAreas') or {})
end

function eui.gang.GetLimit(gangData)
    local data = gangData.data or {}
    local upgrades = data.upgrades or {}
    local limit = eui.gang.cfg.defaultMemberLimit

    if (upgrades['limit3']) then
        limit = 30
    elseif (upgrades['limit2']) then
        limit = 20
    elseif (upgrades['limit1']) then
        limit = 12
    end
    
    limit = limit + ( data.extraSlots or 0 )
    
    return limit
end

function eui.gang.GetAreaOwner(id)
    return GetGlobalInt('AreaOwner_' .. id)
end

function eui.gang.IsAreaBeingCaptured(id)
    local warTable = nw.GetGlobal('GangCurrentWar')
    if (warTable) then
        return (warTable.areaID == id and warTable.active)
    end
end

function eui.gang.IsAreaPreparing(id)
    local warTable = nw.GetGlobal('GangCurrentWar')
    if (warTable) then
        return (warTable.areaID == id and warTable.prepare)
    end
end

function eui.gang.GetPlayerArea(ply)
    local areas = eui.gang.GetAreas()
    local pos = ply:GetPos() + ply:OBBCenter()

    for index, area in ipairs(areas) do
        if (pos:WithinAABox(area.min, area.max)) then
            return area
        end
    end
end

function eui.gang.GetArea(id)
    for _, area in ipairs(eui.gang.GetAreas()) do
        if (area.id == id) then
            return area
        end
    end
end

function eui.gang.GetMembers(id)
    local result = {}
    for _, ply in ipairs(player.GetAll()) do
        local gangID = ply:GetGang()
        if (gangID and gangID == id) then
            table.insert(result, ply)
        end
    end
    return result
end

function eui.gang.IsCriminalTeam(team)
    for _, key in pairs(eui.gang.cfg.jobs) do
        local index = _G[key]
        if (team == index) then
            return true
        end
    end
    return false
end

function eui.gang.RegisterUpgrade(id, data)
    data.id = id
    eui.gang.upgrades[id] = data
end

function eui.gang.RegisterStyle(id, data)
    data.id = id
    eui.gang.styles[id] = data

    util.PrecacheModel(data.models.model)
end

do
    eui.gang.RegisterStyle('slavik', {
        name = 'Славик Отец',
        price = 25000000,
        models = {
            model = 'models/majka/half-life_2/slavic_father_pm.mdl',
            skin = 0,
            bodygroups = {}
        }
    })

    eui.gang.RegisterStyle('jumbo', {
        name = 'Джамбо',
        price = 50000000,
        models = {
            model = 'models/byrauch/personal/wagner_volk.mdl',
            skin = 0,
            bodygroups = {}
        }
    })

    eui.gang.RegisterStyle('emma', {
        name = 'Emma',
        price = 30000000,
        models = {
            model = 'models/player/tfa_cso2/ct_emma.mdl',
            skin = 0,
            bodygroups = {}
        }
    })

    -- terror_leet.mdl — модель NPC без анимаций игрока (была бы Т-поза), поэтому её версия для игроков
    eui.gang.RegisterStyle('leet', {
        name = 'Leet',
        price = 15000000,
        models = {
            model = 'models/adidas/terror_leet_player.mdl',
            skin = 0,
            bodygroups = {}
        }
    })

    eui.gang.RegisterStyle('robber', {
        name = 'Грабитель',
        price = 25000000,
        models = {
            model = 'models/code_gs/player/robber.mdl',
            skin = 0,
            bodygroups = {}
        }
    })
end
-- eui.gang.RegisterUpgrade('radar', {
--     name = 'Радар',
--     desc = 'Отображает участников на карте',
--     icon = 'mayor_upgrades/radar',
--     price = ( 100000 )
-- })

local bronka	= Material("orgs/armor.png", "smooth mips")
local zdorovo	= Material("orgs/hp.png", "smooth mips")
local maks 		= Material("orgs/add.png", "smooth mips")
local manik	 	= Material("orgs/printer.png", "smooth mips")
local hunger 	= Material("orgs/hunger.png", "smooth mips")
local drobash 	= Material("orgs/shotgun.png", "smooth mips")
local rifle 	= Material("orgs/rifle.png", "smooth mips")
local otkid 	= Material("orgs/prison.png", "smooth mips")
local shet 		= Material("orgs/shield.png", "smooth mips")
local glushak 	= Material("orgs/silence.png", "smooth mips")
local pistolet 	= Material("orgs/pistol.png", "smooth mips")
local rifle2 	= Material("orgs/rifle2.png", "smooth mips")

eui.gang.RegisterUpgrade('limit1', {
    name = 'Лимит I',
    desc = 'Увеличивает лимит участников до 12',
    icon = maks,
    price = ( 150000 )
})

eui.gang.RegisterUpgrade('limit2', {
    name = 'Лимит II',
    desc = 'Увеличивает лимит участников до 20',
    icon = maks,
    requires = 'limit1',
    price = ( 200000 )
})

eui.gang.RegisterUpgrade('limit3', {
    name = 'Лимит III',
    desc = 'Увеличивает лимит участников до 30',
    icon = maks,
    requires = 'limit2',
    price = ( 250000 )
})

eui.gang.RegisterUpgrade('armor', {
    name = '+25 брони',
    desc = 'Максимальное количество армора будет 125, вместо 100. И еще будет даваться +25 армора при спавне.',
    icon = bronka,
    price = 13000000,
    hook = {"PlayerSpawn", function(ply)
		timer.Simple(1, function()
			ply:SetMaxArmor(ply:GetMaxArmor() + 25)
			ply:SetArmor(ply:Armor() + 25)
		end)
	end}
})

eui.gang.RegisterUpgrade('health', {
    name = '+25 здоровья',
    desc = 'Максимальное количество хп будет 125, вместо 100. И еще будет даваться +25 хп при спавне.',
    icon = zdorovo,
    price = 10000000,
    hook = {"PlayerSpawn", function(ply)
		timer.Simple(1, function()
			ply:SetMaxHealth(ply:GetMaxHealth() + 25)
			ply:SetHealth(ply:Health() + 25)
		end)
	end}
})

eui.gang.RegisterUpgrade('prisor', {
    name = 'Сокращение срока в тюрьме на 3 минуты',
    desc = 'С этим улучшением вы будете сидеть в тюрьме 3 минтуы, вместо 5-ти минут.',
    icon = otkid,
    price = 10000000,
    hook = {"PlayerArrested", function(ply)
		-- local arrestInfo = ply:GetNetVar("ArrestedInfo")
		-- arrestInfo.Release = arrestInfo.Release - 120
		-- ply:SetNetVar("ArrestedInfo", arrestInfo)
		-- -- Костыли от спов или фалько 🥳🥳🥳
		-- timer.Create("Arrested" .. ply:SteamID64(), arrestInfo.Release, 1, function()
		-- 	if ply then
		-- 		ply:UnArrest()
		-- 	end
		-- end)
	end}
})

eui.gang.RegisterUpgrade('ak74', {
    name = 'Выдача AK-74 при спавне',
    desc = 'С этим улучшением вам будет выдаваться оружие AK-74 при спавне.',
    icon = rifle2,
    price = 16000000,
    weapon = "rwp_tfa_assault_ak74"
})

eui.gang.RegisterUpgrade('shield', {
    name = 'Выдача щита при спавне',
    desc = 'С этим улучшением вам будет выдаваться щит при спавне.',
    icon = shet,
    price = 20000000,
    weapon = "heavy_shield"
})

eui.gang.RegisterUpgrade('food', {
    name = 'Замедление процесса голодания',
    desc = 'Голод будет тратиться в 2 раза дольше.',
    icon = hunger,
    price = 17000000,
    weapon = "heavy_shield"
})

local PLAYER = FindMetaTable('Player')

function PLAYER:IsCriminal()
    return eui.gang.IsCriminalTeam(self:Team())
end

function PLAYER:GetGang()
    return self:GetNetVar('Gang')
end