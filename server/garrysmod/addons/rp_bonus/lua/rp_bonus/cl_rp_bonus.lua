--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/rp_bonus/lua/rp_bonus/cl_rp_bonus.lua <
    > Callstack: addons/rp_bonus/lua/autorun/sh_rp_bonus.lua:35 <
]]

RP_BONUS.state = RP_BONUS.state or { vk = { enabled = false, done = false, reward = 0, code = "" } }
RP_BONUS.state.steam = RP_BONUS.state.steam or { done = false, reward = 0, opened = false }
RP_BONUS.state.tg = RP_BONUS.state.tg or { enabled = false, done = false, reward = 0, code = "" }
RP_BONUS.state.ds = RP_BONUS.state.ds or { enabled = false, done = false, reward = 0, code = "" }

net.Receive("rp_bonus", function()
    if net.ReadUInt(3) ~= 0 then return end
    local st = RP_BONUS.state.vk
    st.enabled = net.ReadBool()
    st.done = net.ReadBool()
    st.reward = net.ReadUInt(16)
    st.code = net.ReadString()
    local sst = RP_BONUS.state.steam
    sst.done = net.ReadBool()
    sst.reward = net.ReadUInt(16)
    local tst = RP_BONUS.state.tg
    tst.enabled = net.ReadBool()
    tst.done = net.ReadBool()
    tst.reward = net.ReadUInt(16)
    tst.code = net.ReadString()
    local dst = RP_BONUS.state.ds
    dst.enabled = net.ReadBool()
    dst.done = net.ReadBool()
    dst.reward = net.ReadUInt(16)
    dst.code = net.ReadString()

    -- игрок нажал «Выполнить» у Discord: копируем код и открываем приглашение на сервер
    if dst.code ~= "" and RP_BONUS.wantDS then
        RP_BONUS.wantDS = nil
        SetClipboardText(dst.code)
        chat.AddText(Color(88, 101, 242), "[Бонусы] ", color_white, "Зайдите на сервер Discord, наберите ",
            Color(255, 220, 80), "/бонус", color_white, ", выберите команду и вставьте код ", Color(255, 220, 80), dst.code,
            color_white, " (уже скопирован). Затем нажмите «Проверить».")
        gui.OpenURL(RP_BONUS.cfg.ds.invite_url)
    end

    -- игрок нажал «Выполнить» у Telegram: открываем бота, код подставится в /start сам
    if tst.code ~= "" and RP_BONUS.wantTG then
        RP_BONUS.wantTG = nil
        chat.AddText(Color(80, 160, 255), "[Бонусы] ", color_white, "В открывшемся боте нажмите «Старт» и подпишитесь на канал. Затем нажмите «Проверить».")
        gui.OpenURL(RP_BONUS.cfg.tg.bot_url .. tst.code)
    end

    -- игрок нажал «Выполнить»: копируем код и открываем диалог с группой
    if st.code ~= "" and RP_BONUS.wantCode then
        RP_BONUS.wantCode = nil
        SetClipboardText(st.code)
        chat.AddText(Color(80, 160, 255), "[Бонусы] ", color_white, "Отправьте код ", Color(255, 220, 80), st.code,
            color_white, " в сообщения группы ВК (код уже скопирован). Затем нажмите «Проверить».")
        gui.OpenURL(RP_BONUS.cfg.vk.write_url)
    end
end)

function RP_BONUS.Request(act)
    if act == 1 then RP_BONUS.wantCode = true end
    if act == 4 then RP_BONUS.wantTG = true end
    if act == 6 then RP_BONUS.wantDS = true end
    net.Start("rp_bonus")
        net.WriteUInt(act, 3)
    net.SendToServer()
end

hook.Add("InitPostEntity", "rp_bonus_state", function()
    timer.Simple(5, function() RP_BONUS.Request(0) end)
end)

