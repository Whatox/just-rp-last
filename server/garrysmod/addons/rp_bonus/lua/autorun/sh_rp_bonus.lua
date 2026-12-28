--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/rp_bonus/lua/autorun/sh_rp_bonus.lua <
    > Callstack:  <
]]

-- Бонусы F4 (свой модуль JUST RP). Пока только ВК: игрок получает код, пишет его в сообщения группы,
-- VK-бот на VDS (/opt/vkbot) проверяет вступление и кладёт код в data/rp_bonus/vk_inbox.txt.
RP_BONUS = RP_BONUS or {}
RP_BONUS.cfg = {
    vk = {
        name = "Группа ВКонтакте",
        reward = 50,                                  -- донат-рубли (KylDonate), один раз на игрока и на аккаунт ВК
        group_url = "https://vk.com/muxosranskrp",
        write_url = "https://vk.com/im?sel=-228530058", -- диалог с сообществом
    },
    steam = {
        name = "Группа Steam",
        reward = 30,                                  -- донат-рубли, один раз на игрока
        group = "justgarrysmod",                      -- список участников читается открыто (memberslistxml), ключ API не нужен
        group_url = "https://steamcommunity.com/groups/justgarrysmod",
    },
    tg = {
        name = "Telegram",
        reward = 50,                                  -- донат-рубли, один раз на игрока и на аккаунт Telegram
        channel_url = "https://t.me/just_roleplay",
        bot_url = "https://t.me/justgaminggmbot?start=", -- + код; бот /opt/tgbonus проверяет подписку на канал
    },
    ds = {
        name = "Discord",
        reward = 50,                                  -- донат-рубли, один раз на игрока и на аккаунт Discord
        invite_url = "https://discord.gg/976dmGpwp9", -- игрок пишет /бонус КОД на сервере; бот /opt/dsbonus кладёт код в ds_inbox.txt
    },
}

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("rp_bonus/cl_rp_bonus.lua")
    include("rp_bonus/sv_rp_bonus.lua")
else
    include("rp_bonus/cl_rp_bonus.lua")
end

