


eui.bonus = eui.bonus or {}

eui.bonus.time = 3600 * 10 // сколько секунд нужно отыграть чтобы получить приз

function eui.bonus.AddWin(pl)
    KylDonate.AddDonateCoins(pl:SteamID(), 100)
    pl:ChatPrint('Вы получили награду за отыгрыш 10 часов!')
end

nw.Register('eui.bonus:Time')
:Write(net.WriteUInt, 32)
:Read(net.ReadUInt, 32)
:SetLocalPlayer()

nw.Register('eui.bonus:Win')
:Write(net.WriteBool)
:Read(net.ReadBool)
:SetLocalPlayer()



