


nw.Register('enc.cards')
    :Write(net.WriteTable)
    :Read(net.ReadTable)
    :SetLocalPlayer()

do
    local meta = FindMetaTable('Player')

    function meta:GetMyDay()
        return self:GetNetVar('enc.cards').day
    end

    function meta:GetTakes()
        return self:GetNetVar('enc.cards').takes
    end

    function meta:GetPrizesCount()
        return util.JSONToTable(self:GetNetVar('enc.cards').shop)
    end

    function meta:GetFrags()
        return self:GetNetVar('enc.cards').frags
    end
end

function GetCardByName(name)
    for k, v in ipairs(enc.cardsmenu) do
        if v.name == name then
            return v
        end
    end
    return false
end

do
    local cmd = ba.cmd.Create('luck')
    cmd:RunOnClient(function(args)
        enc.CardsOpenMenu()
    end)
    cmd:SetHelp('Открыть Cards меню')
end




