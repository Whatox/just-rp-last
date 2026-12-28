-- Server half for RP_BONUS (VK/Steam/Telegram/Discord rewards)
-- Client was shipped from the live server without its server file; this is a compatible reimplementation.

util.AddNetworkString("rp_bonus")

local DIR = "rp_bonus"
local FILE = DIR .. "/state.json"

if not file.Exists(DIR, "DATA") then file.CreateDir(DIR) end

local states = {}

local function LoadAll()
    if file.Exists(FILE, "DATA") then
        states = util.JSONToTable(file.Read(FILE, "DATA") or "") or {}
    end
end

local function SaveAll()
    file.Write(FILE, util.TableToJSON(states, true) or "{}")
end

local function GetState(sid)
    states[sid] = states[sid] or {}
    local s = states[sid]
    s.vk = s.vk or { enabled = false, done = false, reward = 0, code = "" }
    s.steam = s.steam or { done = false, reward = 0 }
    s.tg = s.tg or { enabled = false, done = false, reward = 0, code = "" }
    s.ds = s.ds or { enabled = false, done = false, reward = 0, code = "" }
    return s
end

local function GenCode(sid)
    local alphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
    local code = ""
    for i = 1, 6 do
        local n = math.random(#alphabet)
        code = code .. alphabet:sub(n, n)
    end
    return code
end

local function SendState(ply)
    local st = GetState(ply:SteamID())
    net.Start("rp_bonus")
    net.WriteUInt(0, 3)
    net.WriteBool(st.vk.enabled)
    net.WriteBool(st.vk.done)
    net.WriteUInt(math.min(st.vk.reward, 65535), 16)
    net.WriteString(st.vk.code)
    net.WriteBool(st.steam.done)
    net.WriteUInt(math.min(st.steam.reward, 65535), 16)
    net.WriteBool(st.tg.enabled)
    net.WriteBool(st.tg.done)
    net.WriteUInt(math.min(st.tg.reward, 65535), 16)
    net.WriteString(st.tg.code)
    net.WriteBool(st.ds.enabled)
    net.WriteBool(st.ds.done)
    net.WriteUInt(math.min(st.ds.reward, 65535), 16)
    net.WriteString(st.ds.code)
    net.Send(ply)
end

local function Grant(ply, reward, label)
    if not IsValid(ply) or reward <= 0 then return end
    if KylDonate and KylDonate.AddDonateCoins then
        KylDonate.AddDonateCoins(ply:SteamID(), reward)
    elseif ply.addMoney then
        ply:addMoney(reward)
    end
    ply:ChatPrint("[Бонусы] Награда за " .. label .. ": +" .. reward .. " донат-рублей.")
end

local function InboxHasCode(name, code)
    if not file.Exists(DIR .. "/" .. name, "DATA") then return false end
    local t = file.Read(DIR .. "/" .. name, "DATA") or ""
    for line in string.gmatch(t, "[^\r\n]+") do
        if line:upper():find(code:upper(), 1, true) then return true end
    end
    return false
end

LoadAll()

hook.Add("PlayerInitialSpawn", "RP_BONUS.Load", function(ply)
    GetState(ply:SteamID())
end)

net.Receive("rp_bonus", function(_, ply)
    local act = net.ReadUInt(3)
    if not IsValid(ply) then return end

    local cfg = RP_BONUS and RP_BONUS.cfg or {}
    local st = GetState(ply:SteamID())

    if act == 0 then
        SendState(ply)

    elseif act == 1 then -- VK: получить код
        if not st.vk.enabled then
            st.vk.enabled = true
            st.vk.code = GenCode(ply:SteamID())
            st.vk.reward = (cfg.vk and cfg.vk.reward) or 50
            SaveAll()
        end
        SendState(ply)

    elseif act == 2 then -- VK: проверить
        if st.vk.done then ply:ChatPrint("[Бонусы] ВК уже получен.") return end
        if InboxHasCode("vk_inbox.txt", st.vk.code) then
            st.vk.done = true
            SaveAll()
            Grant(ply, st.vk.reward, "ВКонтакте")
        else
            ply:ChatPrint("[Бонусы] Код пока не найден. Отправьте его в сообщения группы и попробуйте снова.")
        end
        SendState(ply)

    elseif act == 4 then -- TG: получить код
        if not st.tg.enabled then
            st.tg.enabled = true
            st.tg.code = GenCode(ply:SteamID())
            st.tg.reward = (cfg.tg and cfg.tg.reward) or 50
            SaveAll()
        end
        SendState(ply)

    elseif act == 5 then -- TG: проверить
        if st.tg.done then ply:ChatPrint("[Бонусы] Telegram уже получен.") return end
        if InboxHasCode("tg_inbox.txt", st.tg.code) then
            st.tg.done = true
            SaveAll()
            Grant(ply, st.tg.reward, "Telegram")
        else
            ply:ChatPrint("[Бонусы] Подписка не найдена. Нажмите «Старт» в боте и попробуйте снова.")
        end
        SendState(ply)

    elseif act == 6 then -- Discord: получить код
        if not st.ds.enabled then
            st.ds.enabled = true
            st.ds.code = GenCode(ply:SteamID())
            st.ds.reward = (cfg.ds and cfg.ds.reward) or 50
            SaveAll()
        end
        SendState(ply)

    elseif act == 7 then -- Discord: проверить
        if st.ds.done then ply:ChatPrint("[Бонусы] Discord уже получен.") return end
        if InboxHasCode("ds_inbox.txt", st.ds.code) then
            st.ds.done = true
            SaveAll()
            Grant(ply, st.ds.reward, "Discord")
        else
            ply:ChatPrint("[Бонусы] Код не найден. Напишите /бонус " .. st.ds.code .. " на сервере Discord и повторите.")
        end
        SendState(ply)

    elseif act == 3 or act == 8 then -- Steam: награда за вступление (проверка вручную админом/ботом)
        if st.steam.done then return end
        ply:ChatPrint("[Бонусы] Для награды за Steam напишите администратору: проверка вступления выполняется вручную.")
    end
end)

concommand.Add("rp_bonus_grant", function(admin, cmd, args)
    if not IsValid(admin) or not (admin.IsRoot and admin:IsRoot()) then return end
    local target = player.GetByID(tonumber(args[1]) or 0)
    local type_ = args[2] or "vk"
    if not IsValid(target) then return end
    local st = GetState(target:SteamID())
    if st[type_] then
        st[type_].done = true
        SaveAll()
        Grant(target, st[type_].reward or 50, type_)
        SendState(target)
    end
end)
