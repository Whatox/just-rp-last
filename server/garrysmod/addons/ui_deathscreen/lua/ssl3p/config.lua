--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_deathscreen/lua/ssl3p/config.lua <
    > Callstack: addons/ui_deathscreen/lua/autorun/ssl3p_death_autorun.lua:6
addons/ui_deathscreen/lua/autorun/ssl3p_death_autorun.lua:8 <
]]

SSL3P = SSL3P or {}
SSL3P.Config = SSL3P.Config or {}

SSL3P.Config.Timer = "20" -- Durée du compte à rebours (en secondes)

SSL3P.Config.Title = "Ты без"
SSL3P.Config.Highlight = "сознания"
SSL3P.Config.Subtitle = "Если считаешь, что это убийство было нарушением, подай жалобу"

SSL3P.Config.SkullPath = "sleep_librairies/skull.png" -- Image death screen
SSL3P.Config.TicketCommand = "@ FreeKill" -- Commande pour le bouton ticket
SSL3P.Config.EnableBlur = true -- Effet de flou

