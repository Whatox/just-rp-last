if not SERVER then return end

util.AddNetworkString('CloudCases::Sync')
util.AddNetworkString('CloudCases::Notify')
util.AddNetworkString('CloudCases::OpenResult')
util.AddNetworkString('CloudCases::Buy')
util.AddNetworkString('CloudCases::Open')

uprp = uprp or {}
uprp.cases = uprp.cases or {}
local cases = uprp.cases
cases._owned = cases._owned or {}

local function NotifyCase(pl, msg)
    if not IsValid(pl) then return end
    net.Start('CloudCases::Notify')
    net.WriteString(tostring(msg or ''))
    net.Send(pl)
end

local function SyncCases(pl)
    if not IsValid(pl) then return end
    local sid = pl:SteamID64()
    local inv = cases._owned[sid] or {}
    local list = {}
    for cid, amt in pairs(inv) do
        if amt and amt > 0 then list[#list + 1] = { cid, amt } end
    end
    net.Start('CloudCases::Sync')
    net.WriteUInt(#list, 16)
    for _, pair in ipairs(list) do
        net.WriteUInt(pair[1], 16)
        net.WriteUInt(pair[2], 16)
    end
    net.Send(pl)
end

function cases.AddOwned(pl, cid, delta)
    if not IsValid(pl) then return end
    local sid = pl:SteamID64()
    cases._owned[sid] = cases._owned[sid] or {}
    local cur = math.max(0, (cases._owned[sid][cid] or 0) + (tonumber(delta) or 0))
    cases._owned[sid][cid] = cur
    if rp._Stats then
        rp._Stats:Query('REPLACE INTO cloud_cases_inventory (steamid64, case_id, amount, updated_at) VALUES (?, ?, ?, ?);', sid, cid, cur, os.time())
    end
    SyncCases(pl)
end

hook.Add('PlayerInitialSpawn', 'CloudCases::LoadPlayer', function(pl)
    timer.Simple(3, function()
        if not IsValid(pl) then return end
        local sid = pl:SteamID64()
        cases._owned[sid] = cases._owned[sid] or {}
        if rp._Stats then
            rp._Stats:Query('SELECT case_id, amount FROM cloud_cases_inventory WHERE steamid64 = ?;', sid, function(rows)
                if not IsValid(pl) then return end
                cases._owned[sid] = {}
                for _, r in ipairs(rows or {}) do
                    cases._owned[sid][tonumber(r.case_id) or 0] = tonumber(r.amount) or 0
                end
                SyncCases(pl)
            end)
        else
            SyncCases(pl)
        end
    end)
end)

net.Receive('CloudCases::Buy', function(_, pl)
    if not IsValid(pl) then return end
    local cid = net.ReadUInt(16)
    local amt = math.Clamp(net.ReadUInt(8), 1, 99)
    local cs = cases.GetCase and cases.GetCase(cid)
    if not cs then return NotifyCase(pl, 'Кейс не найден.') end
    local unitCost = tonumber(cs.cost or cs.price) or 100
    local total = unitCost * amt
    if cs.gameMoney or cs.currency == 'money' then
        if not pl:CanAfford(total) then return NotifyCase(pl, 'Недостаточно игровой валюты!') end
        pl:AddMoney(-total, 'Покупка кейса')
    else
        local bal = pl.GetDonateBalance and pl:GetDonateBalance() or pl:GetNWInt('kyl_balance', 0)
        if bal < total then return NotifyCase(pl, 'Недостаточно донат-валюты (' .. total .. ' ₽)!') end
        if uprp.donate and uprp.donate.AddPlayerBalance then
            uprp.donate.AddPlayerBalance(pl, -total)
        end
    end
    cases.AddOwned(pl, cid, amt)
    NotifyCase(pl, 'Куплено: ' .. tostring(cs.name) .. ' x' .. amt)
end)

net.Receive('CloudCases::Open', function(_, pl)
    if not IsValid(pl) then return end
    local cid = net.ReadUInt(16)
    local sid = pl:SteamID64()
    local cur = (cases._owned[sid] and cases._owned[sid][cid]) or 0
    if cur < 1 then return NotifyCase(pl, 'У вас нет этого кейса!') end
    local prize, prizeId, cs = cases.RollPrize(cid)
    if not prize or not prizeId then return NotifyCase(pl, 'Ошибка открытия кейса.') end
    cases.AddOwned(pl, cid, -1)
    net.Start('CloudCases::OpenResult')
    net.WriteUInt(cid, 16)
    net.WriteUInt(prizeId, 16)
    net.Send(pl)
    timer.Simple(5.2, function()
        if not IsValid(pl) then return end
        if prize.give then pcall(prize.give, pl) elseif prize.func then pcall(prize.func, pl) end
        pl:SetNWString('CloudCases::WinCase', tostring(cs and cs.name or 'Кейс'))
        pl:SetNWString('CloudCases::WinPrize', tostring(prize.name or 'Приз'))
        pl:SetNWFloat('CloudCases::WinUntil', CurTime() + 5)
    end)
end)
