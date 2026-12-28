


util.AddNetworkString('eui.battlepass:Take')
util.AddNetworkString('eui.battlepass:RefreshActive')
net.Receive('eui.battlepass:Take', function(_, pl)
    local reward = net.ReadUInt(9)
    local prem = net.ReadString()

    if prem == 'Premium' and not pl:IsBPPremium() then rp.Notify(pl, 5, 'У вас нет премиума!') return end

    local notify = eui.battlepass.TakeReward(pl, reward, prem)

    rp.Notify(pl, 5, notify)
end)

util.AddNetworkString('eui.battlepass:Buy')
net.Receive('eui.battlepass:Buy', function(_, pl)
    local exp = net.ReadUInt(32)

    if not KylDonate.CanAfford(pl, exp * eui.battlepass.expPrice) then
        rp.Notify(pl, 5, 'У вас недостаточно средств!')
        return
    end

    pl:SetBPExp(exp)
    KylDonate.AddDonateCoins(pl:SteamID(), exp * eui.battlepass.expPrice * -1)
    -- pl:AddIGSFunds(exp * eui.battlepass.expPrice * -1, 'Покупка BP Exp')

    rp.Notify(pl, 5, 'Вы успешно купили EXP!')
end)

util.AddNetworkString('eui.battlepass:Open')

local function openMenu(pl)
    if not IsValid(pl) then return end
    if not pl:Alive() then return end

    net.Start('eui.battlepass:Open')
    net.WriteTable(eui.battlepass.curMissions)
    net.Send(pl)
end

hook.Add('PlayerSay', 'eui.battlepass:PlayerSay', function(pl, text)
    local cmd = string.match(string.lower(text), '^([!/~.])battlepass') // та норм вроде

    if cmd then
        openMenu(pl)

        return ''
    end
end)

concommand.Add('battlepass', openMenu)



