


local db = rp._Stats
local meta = FindMetaTable('Player')
local newtimer = timer.Create

do
    util.AddNetworkString('enc.cards.take')
    util.AddNetworkString('enc.cards.gettable')
    util.AddNetworkString('enc.cards.takeprize')
    util.AddNetworkString('enc.cards.buy')
    util.AddNetworkString('enc.cards.analysis')
end

local function createdb()
    db:Query('CREATE TABLE IF NOT EXISTS `enc_cards` (steamid bigint(20), shop text, day int, takes int, frags int)')
end
hook.Add('OnGamemodeLoaded', 'enc.card.db', createdb)

function enc.CardsSetupPlayer(pl)
    local id = pl:SteamID64()

    db:Query('SELECT * FROM `enc_cards` WHERE `steamid` = ?', id, function(data)
        if !data or !data[1] then
            data = {
                steamid = id,
                shop = util.TableToJSON({}),
                day = os.time() + 86400,
                takes = 3,
                frags = 0,
            }

            db:Query(
                'INSERT INTO `enc_cards` VALUES(?,?,?,?,?)',
                data.steamid,
                data.shop,
                data.day,
                data.takes,
                data.frags
            )
            
        else
            data = data[1]
        end

        pl:SetNetVar('enc.cards', data)
    end)
end

newtimer('enc.cards.takeprizes', 120, 0, function()
    local players = player.GetAll()
    for i = 1, #players do
        local v = players[i]

        if os.time() > v:GetNetVar('enc.cards').day then
            v:SetCardsNewDay()
        end
    end  
end)

hook.Add('PlayerInitialSpawn','enc.cards.init', function(pl)
    enc.CardsSetupPlayer(pl)
end)

function meta:CardsGetTable()
    return self:GetNetVar('enc.cards')
end

function meta:SetRandomItem()
    local pl, items, totalchacne = self, enc.cardsmenu, 0
    
    for i = 1, #items do
        local v = items[i]
        totalchacne = totalchacne + v.chance
    end

    local randoms = math.random(1, totalchacne)
    local xz = 0

    for i = 1, #items do
        local v = items[i]
        xz = xz + v.chance

        if randoms <= xz then
            pl:AddToShopInventory(v)
            return v
        end
    end
end

function meta:AddToShopInventory(item)
    if not istable(item) then return end

    local pl, tbl = self, self:CardsGetTable()
    local shoptbl = util.JSONToTable(tbl.shop)
    local newcount = (shoptbl[item.name] and shoptbl[item.name].count or 0) + 1

    shoptbl[item.name] = { count = newcount }    
    tbl.shop = util.TableToJSON(shoptbl)

    db:Query('UPDATE `enc_cards` SET `shop` = ? WHERE `steamid` = ?', tbl.shop, pl:SteamID64(), function()
        pl:SetNetVar('enc.cards', tbl)
    end)
end

function meta:SetCardsNewDay()
    local pl, tbl = self, self:CardsGetTable()

    tbl.day = os.time() + 86400

    db:Query('UPDATE `enc_cards` SET `day` = ? WHERE `steamid` = ?', tbl.day, pl:SteamID64(), function()
        pl:GetCardSlots()
        pl:SetNetVar('enc.cards', tbl)
    end)
end

function meta:GetCardSlots()
    local pl, tbl = self, self:CardsGetTable()

    tbl.takes = 3

    db:Query('UPDATE `enc_cards` SET `takes` = ? WHERE `steamid` = ?', tbl.takes, pl:SteamID64(), function()
        pl:SetNetVar('enc.cards', tbl)
    end)
end

function meta:AddTakes(count)
    local pl, tbl = self, self:CardsGetTable()

    tbl.takes = pl:GetTakes() + count

    db:Query('UPDATE `enc_cards` SET `takes` = ? WHERE `steamid` = ?', tbl.takes, pl:SteamID64(), function()
        pl:SetNetVar('enc.cards', tbl)
    end)
end

function meta:AddCardFrags(count)
    local pl, tbl = self, self:CardsGetTable()

    tbl.frags = pl:GetFrags() + count

    db:Query('UPDATE `enc_cards` SET `frags` = ? WHERE `steamid` = ?', tbl.frags, pl:SteamID64(), function()
        pl:SetNetVar('enc.cards', tbl)
    end)
end

function meta:UpdateCardInventory(tbl)
    local pl = self

    db:Query('UPDATE `enc_cards` SET `shop` = ? WHERE `steamid` = ?', tbl.shop, pl:SteamID64(), function()
        pl:SetNetVar('enc.cards', tbl)
        pl:updateInventory()
    end)
end

function meta:updateInventory()
    local pl = self
    
    if not IsValid(pl) then return end

    db:Query('SELECT * FROM `enc_cards` WHERE `steamid` = ?', pl:SteamID64(), function(data)
        data = data[1] or {}
        
        data = util.TableToJSON(data)
        data = util.Compress(data)

        net.Start('enc.cards.gettable')
        net.WriteUInt(#data, 16)
        net.WriteData(data, #data)
        net.Send(pl)
    end)
end

net.Receive('enc.cards.take', function(_, pl)
    if pl:GetTakes() < 1 then 
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы. КОД 003\n')
        return 
    end

    local int = net.ReadUInt(4)
    if int > 9 then     
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы. КОД 004\n')
        return 
    end

    local tbl = pl:SetRandomItem()
    local newtbl = {
        name = tbl.name,
        model = tbl.model,
        rarity = tbl.rarity
    }

    pl:AddTakes(-1)
    eui.battlepass.AddProgress(pl, 32)

    net.Start('enc.cards.take')
    net.WriteUInt(int, 4)
    net.WriteTable(newtbl)
    net.Send(pl)
end)

net.Receive('enc.cards.gettable', function(_, pl)
    pl:updateInventory()
end)

net.Receive('enc.cards.takeprize', function(_, pl)
    local name = net.ReadString()

    if not name then        
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы. КОД 005\n')
        return 
    end
    local tbl = pl:CardsGetTable()
    local itemtbl = util.JSONToTable(tbl.shop)

    if not itemtbl[name] then
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы')
        return 
    end

    local count = itemtbl[name].count
    local card = GetCardByName(name)
    local max = card.max
    if max > count then return end

    tbl.shop = util.JSONToTable(tbl.shop)
    tbl.shop[name].count = tbl.shop[name].count - max
    if tbl.shop[name].count == 0 then
        tbl.shop[name] = nil
    end
    tbl.shop = util.TableToJSON(tbl.shop)

    pl:UpdateCardInventory(tbl)

    rp.Notify(pl, 3, 'Вы получили приз: ' .. name)
    card.prize(pl)
end)

net.Receive('enc.cards.analysis', function(_, pl)
    local name = net.ReadString()
    
    if not name then
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы. КОД 006\n')
        return 
    end

    local tbl = pl:CardsGetTable()
    local itemtbl = util.JSONToTable(tbl.shop)
    local card = GetCardByName(name)

    if not itemtbl[name] then
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы. КОД 002\n')
        return 
    end

    tbl.shop = util.JSONToTable(tbl.shop)
    if tbl.shop[name].count < 1 then
        tbl.shop = util.TableToJSON(tbl.shop)
        return   
    end
    tbl.shop[name].count = tbl.shop[name].count - 1
    if tbl.shop[name].count == 0 then tbl.shop[name] = nil end
    tbl.shop = util.TableToJSON(tbl.shop)
    

    pl:UpdateCardInventory(tbl)
    pl:AddCardFrags(card.analysis)
    rp.Notify(pl, 3, 'Вы успешно разорвали карту на фрагменты!')
end)

net.Receive('enc.cards.buy', function(_, pl)
    local name = net.ReadString()
    
    if not name then return end

    local tbl = GetCardByName(name)
    if not tbl.cost then return end

    if pl:GetFrags() < tbl.cost then
        MsgC(Color(0, 0, 255), '[ENC CARDS]', Color(255, 255, 255), 'пидорас на ' .. pl:Name() .. '(' .. pl:SteamID() .. ') использует читы. КОД 007\n')
        return
    end

    pl:AddCardFrags(tbl.cost * -1)
    rp.Notify(pl, 3, 'Вы купили приз: ' .. name)
    tbl.prize(pl)
end)



