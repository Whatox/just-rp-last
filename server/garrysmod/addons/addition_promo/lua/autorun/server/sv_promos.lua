


local string_lower = string.lower

sql.Query("CREATE TABLE IF NOT EXISTS KylPromos_Players (sid TEXT, promo TEXT)")

KylPromos = KylPromos or {}
KylPromos.List = {}


KylPromos.CreatePromo = function(self, name, data)
    if not name or not data.callback then return print("Вы забыли указать необходимые параметры") end

    data.name = string_lower(name)
    table.insert(KylPromos.List, data)
end

-- Ну если я не проебался нигде то оно получает все данные от промика по его названию
KylPromos.GetPromoData = function(promo)
    for k, v in ipairs(KylPromos.List) do
        if string_lower(v.name) == string_lower(promo) then return v end
    end
end

-- Активирует промо ну блять если это не ясно иди нахуй
KylPromos.UsePromo = function(ply, promo)
    local promo = string_lower(promo)
    local optimizonGet = KylPromos.GetPromoData(promo)
    if optimizonGet then
        if optimizonGet.customcheck(ply, promo) and not KylPromos.HasActive(ply:SteamID(), promo) then
            sql.Query(string.format("INSERT INTO KylPromos_Players (sid, promo) VALUES (%s, %s)", sql.SQLStr(ply:SteamID()), sql.SQLStr(promo)))
            optimizonGet.callback(ply, promo)
        else
            if KylPromos.HasActive(ply:SteamID(), promo) then return ply:ChatPrint("Вы уже активировали этот промокод.") end
            optimizonGet.fallback(ply)
        end
    end
end

KylPromos.GetActiveCount = function(promo)
    local promo = string_lower(promo)
    local count = sql.Query(string.format("SELECT COUNT(promo) as count FROM KylPromos_Players WHERE promo = %s", sql.SQLStr(promo)))
    return tonumber((count and count[1] and count[1].count) or 0)
end

KylPromos.HasActive = function(sid, promo)
    local promoa = string_lower(promo)
    local active = sql.Query(string.format("SELECT promo FROM KylPromos_Players WHERE sid = %s AND promo = %s", sql.SQLStr(sid), sql.SQLStr(promoa)))
    if not active then
        return false
    end
    return true
end



local UseKD = 1
concommand.Add("kyl_usepromo", function(ply, _, _, promo)
    promo = string.gsub(promo, '"', '')
    if ply.PromoUseKD and CurTime() < ply.PromoUseKD + UseKD then return end
    KylPromos.UsePromo(ply, promo)
    ply.PromoUseKD = CurTime() + UseKD
end)




-- Dynamic promocodes created from Admin Web Panel (port 2828)
function KylPromos.ReloadWebPromos()
    if not file.Exists("web_promos.txt", "DATA") then return end
    local tbl = util.JSONToTable(file.Read("web_promos.txt", "DATA") or "")
    if not istable(tbl) then return end
    for code, info in pairs(tbl) do
        local cname = string.lower(tostring(code))
        local exists = false
        for _, v in ipairs(KylPromos.List) do
            if string.lower(v.name) == cname then exists = true break end
        end
        if not exists then
            local don = tonumber(info.donate) or 0
            local mon = tonumber(info.money) or 0
            local maxu = tonumber(info.max_uses) or 100
            KylPromos:CreatePromo(cname, {
                customcheck = function(ply, p) return IsValid(ply) and ply:IsPlayer() and KylPromos.GetActiveCount(p) < maxu end,
                callback = function(ply)
                    if don > 0 and KylDonate and KylDonate.AddDonateCoins then KylDonate.AddDonateCoins(ply:SteamID(), don) end
                    if mon > 0 and ply.AddMoney then ply:AddMoney(mon, "Промокод " .. cname) end
                    ply:ChatPrint("Промокод " .. string.upper(cname) .. " активирован!")
                end,
                fallback = function(ply) ply:ChatPrint("Лимит активаций промокода исчерпан.") end
            })
        end
    end
end
hook.Add("InitPostEntity", "KylPromos_LoadWeb", KylPromos.ReloadWebPromos)
timer.Create("KylPromos_SyncWeb", 10, 0, KylPromos.ReloadWebPromos)
