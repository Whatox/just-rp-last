-- Server handlers for C-menu actions & L-key weapon ammo purchase
if not SERVER then return end

for _, n in ipairs({
    "kyl.GiveAllDonate",
        "eui.BuyAmmo",
    "rp.durka.AdminAct",
    "rp.govtablet.Open",
    "rp.milnpc",
    "mayor_system:startRebellion",
    "mayor_system:militaryLoyality",
    "PlayerUnDisguise",
}) do
    util.AddNetworkString(n)
end

-- Give donate to all online players (root only)
net.Receive("kyl.GiveAllDonate", function(_, ply)
    if not IsValid(ply) or not (ply.IsRoot and ply:IsRoot()) then return end
    local amt = math.Clamp(net.ReadUInt(16), 1, 10000)
    local cnt = 0
    for _, p in ipairs(player.GetAll()) do
        if IsValid(p) and not p:IsBot() and KylDonate and KylDonate.AddDonateCoins then
            KylDonate.AddDonateCoins(p:SteamID(), amt)
            p:ChatPrint("Администрация выдала всем +" .. amt .. " донат ₽!")
            cnt = cnt + 1
        end
    end
    ply:ChatPrint("Выдано +" .. amt .. " донат ₽ (" .. cnt .. " игрокам).")
end)


-- Buy ammo for currently held weapon (L key & C-menu)
net.Receive("eui.BuyAmmo", function(_, ply)
    if not IsValid(ply) or not ply:Alive() then return end
    if (ply._nextBuyAmmo or 0) > CurTime() then return end
    ply._nextBuyAmmo = CurTime() + 0.35

    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end
    local ammoType = wep:GetPrimaryAmmoType()
    if not ammoType or ammoType < 0 then
        if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Для этого оружия не нужны патроны.") end
        return
    end
    local ammoName = game.GetAmmoName(ammoType) or ""
    local amount = math.max(wep:GetMaxClip1() or 30, 30)
    local price = 250
    if rp and rp.ammoTypes then
        for _, v in pairs(rp.ammoTypes) do
            if string.lower(v.ammoType or "") == string.lower(ammoName) then
                amount = tonumber(v.amountGiven) or amount
                price = tonumber(v.price) or price
                break
            end
        end
    end
    if ply.CanAfford and not ply:CanAfford(price) then
        if rp and rp.Notify then rp.Notify(ply, NOTIFY_ERROR, "Недостаточно денег для покупки патронов (" .. (rp.FormatMoney and rp.FormatMoney(price) or price) .. ").") end
        return
    end
    if ply.AddMoney then ply:AddMoney(-price, "Патроны") end
    ply:GiveAmmo(amount, ammoType, true)
    if rp and rp.Notify then rp.Notify(ply, NOTIFY_SUCCESS, "Куплено " .. amount .. " патронов за " .. (rp.FormatMoney and rp.FormatMoney(price) or (price .. "₽"))) end
end)

-- Durka admin actions (root/admin)
net.Receive("rp.durka.AdminAct", function(_, ply)
    if not IsValid(ply) or not (ply.IsAdmin and ply:IsAdmin()) then return end
    local act = net.ReadString()
    ply:ChatPrint("[Дурка] Действие: " .. tostring(act))
end)
