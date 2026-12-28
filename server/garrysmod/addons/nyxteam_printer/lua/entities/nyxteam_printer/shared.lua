--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/nyxteam_printer/lua/entities/nyxteam_printer/shared.lua <
    > Callstack: addons/nyxteam_printer/lua/entities/nyxteam_printer/cl_init.lua:1 <
]]

ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.PrintName = "gSims Printer"
ENT.Author = "Nyx Team"
ENT.Category = "Nyx Team"
ENT.Spawnable = true
ENT.RenderGroup = RENDERGROUP_BOTH

ENT.CFG = {
    payout = 2,
    payout_mul = 25, -- база ~600 руб./мин (~36 тыс./час): принтер за 15 000 окупается примерно за 25 минут
    interval = 5,
    heat_gain = 2,
    cool_rate = 1.0,
    fire_temp = 90,
    explode_temp = 110,
    integrity = 175,
    apply_cost = 2500,
    prot_cost = 7500,
    pol_work_decay = 2.0,
    pow_work_decay = 2.0,
    pol_rest_gain = 6.0,
    pow_rest_gain = 6.0,
    pol_hold_gain = 8.0,
    pow_hold_gain = 8.0,
    hold_timeout = 0.45
}

ENT.SND = {
    Work = "nyxteam/nyxteam_printer_working.mp3",
    Cash = "nyxteam/nyxteam_printer_cashout.mp3",
    Combo = "nyxteam/nyxteam_printer_combo.mp3",
    Alarm = "nyxteam/nyxteam_printer_alarm.mp3",
    Switch = "nyxteam/nyxteam_printer_switch.mp3",
    Vent = "nyxteam/nyxteam_printer_vent.mp3",
    Click = "nyxteam/nyxteam_printer_click.mp3",
    Ignite = "ambient/fire/ignite.wav",
    Upg = "buttons/button3.wav",
    Lock = "buttons/combine_button_locked.wav",
    OpenUI = "nyxteam/nyxteam_printer_open.mp3",
    CloseUI = "nyxteam/nyxteam_printer_lock.mp3",
    MutatorBad = "buttons/button8.wav",
    MutatorGood = "buttons/bell1.wav"
}

ENT.RECIPES = {
    ["AAA"] = { id = 1, name = "Разгон", payout_add = 1, heat_add = 1 },
    ["AAB"] = { id = 2, name = "Эко-Буст", payout_add = 1, heat_add = 0, vent_bonus = 1 },
    ["ABB"] = { id = 3, name = "Холодный Фокус", heat_add = -1, vent_bonus = 2 },
    ["ABC"] = { id = 4, name = "Стелс", payout_mul = 0.9, heat_add = -1, mute = true },
    ["BBB"] = { id = 5, name = "Крио-Цикл", payout_add = -1, heat_add = -2, vent_bonus = 1 },
    ["BBC"] = { id = 6, name = "Радиатор", fire_at_bonus = 10, heat_add = -1 },
    ["BCC"] = { id = 7, name = "Аккумулятор", payout_add = 1, passive_cool_add = 1 },
    ["CCC"] = { id = 8, name = "Налоговый Щит", collect_mul = 1.25 },
    ["ACC"] = { id = 9, name = "Риск-Профит", payout_add = 2, heat_add = 2 },
}

ENT.UPGRADES = {
    eff = { max = 3, base = 5000, step = 5000 },
    cool = { max = 3, base = 4000, step = 4000 },
    luck = { max = 3, base = 8000, step = 8000 }
}

ENT.LUCK = {
    [1] = { multiplier = 1.2, chance = 25 },
    [2] = { multiplier = 1.5, chance = 40 },
    [3] = { multiplier = 2.0, chance = 60 }
}

ENT.SLOTS = { [0] = "A", [1] = "B", [2] = "C" }
ENT.L2I = { A = 0, B = 1, C = 2 }

function ENT:SetupDataTables()
    self:NetworkVar("Int", 0, "Temperature")
    self:NetworkVar("Int", 1, "Money")
    self:NetworkVar("Bool", 0, "Powered")
    self:NetworkVar("Int", 2, "Integrity")
    self:NetworkVar("Bool", 1, "OnFireState")
    self:NetworkVar("Int", 3, "EffLevel")
    self:NetworkVar("Int", 4, "CoolLevel")
    self:NetworkVar("Int", 5, "VentCombo")
    self:NetworkVar("Int", 6, "VentFlow")
    self:NetworkVar("Int", 7, "Slot1")
    self:NetworkVar("Int", 8, "Slot2")
    self:NetworkVar("Int", 9, "Slot3")
    self:NetworkVar("Int", 10, "ActiveRecipeId")
    self:NetworkVar("Int", 11, "VentState")
    self:NetworkVar("Int", 12, "Pollution")
    self:NetworkVar("Int", 13, "PowerRes")
    self:NetworkVar("Bool", 2, "IsProtected")
    self:NetworkVar("Int", 14, "LuckLevel")
    self:NetworkVar("Int", 15, "MutatorID")
    self:NetworkVar("Int", 16, "MutatorCharges")
end

function ENT:GetRecipeByKey(key)
    return self.RECIPES[key]
end

function ENT:SortKey(a, b, c)
    local t = { a, b, c }
    table.sort(t)
    return table.concat(t)
end

function ENT:GetApplyCost(key)
    local base = self.CFG.apply_cost
    local uniq = {}
    for i = 1, #key do uniq[key:sub(i, i)] = true end
    local u = 0
    for _ in pairs(uniq) do u = u + 1 end
    local mult = 1.5
    if u == 1 then mult = 1.0 elseif u == 2 then mult = 1.2 end
    return math.floor(base * mult)
end

function ENT:GetUpgradeCost(type, curLvl)
    local data = self.UPGRADES[type]
    if not data or curLvl >= data.max then return 0 end
    return data.base + (data.step * curLvl)
end
