-- Custom price overrides + Coinbase API fetcher
local CUSTOM_PRICES_FILE = "craphead_scripts/ch_cryptocurrencies/custom_prices.json"

function CH_CryptoCurrencies.LoadCustomPrices()
    if not file.Exists(CUSTOM_PRICES_FILE, "DATA") then return {} end
    return util.JSONToTable(file.Read(CUSTOM_PRICES_FILE, "DATA") or "") or {}
end

function CH_CryptoCurrencies.SaveCustomPrices(tbl)
    file.Write(CUSTOM_PRICES_FILE, util.TableToJSON(tbl or {}, true))
end

function CH_CryptoCurrencies.ApplyCustomPrices()
    local overrides = CH_CryptoCurrencies.LoadCustomPrices()
    for index, crypto in ipairs(CH_CryptoCurrencies.Cryptos) do
        local ov = overrides[crypto.Currency]
        if ov ~= nil then
            CH_CryptoCurrencies.Cryptos[index].Price = tonumber(ov) or 0
        elseif crypto.DefaultPrice and (tonumber(crypto.Price) or 0) <= 0 then
            CH_CryptoCurrencies.Cryptos[index].Price = tonumber(crypto.DefaultPrice)
        end
    end
end

function CH_CryptoCurrencies.FetchCryptoCurrencies()
    local crypto_exchange_currency = CH_CryptoCurrencies.Config.ExchangeRateCurrency
    local overrides = CH_CryptoCurrencies.LoadCustomPrices()

    for index, crypto in ipairs(CH_CryptoCurrencies.Cryptos) do
        local crypto_prefix = crypto.Currency
        if overrides[crypto_prefix] ~= nil then
            CH_CryptoCurrencies.Cryptos[index].Price = tonumber(overrides[crypto_prefix]) or 0
            continue
        end
        if crypto_prefix == "RUSSIA106" or crypto_prefix == "HMSTR" or crypto_prefix == "GRAM" or crypto_prefix == "TONCOIN" then
            if (tonumber(CH_CryptoCurrencies.Cryptos[index].Price) or 0) <= 0 then
                CH_CryptoCurrencies.Cryptos[index].Price = tonumber(crypto.DefaultPrice) or 100
            end
            continue
        end

        http.Fetch("https://api.coinbase.com/v2/prices/" .. crypto_prefix .. "-" .. crypto_exchange_currency .. "/buy",
            function(body)
                local ov2 = CH_CryptoCurrencies.LoadCustomPrices()
                if ov2[crypto_prefix] ~= nil then
                    CH_CryptoCurrencies.Cryptos[index].Price = tonumber(ov2[crypto_prefix]) or 0
                    return
                end
                local returned_json = util.JSONToTable(body or "")
                if not returned_json or not returned_json["data"] then
                    if crypto.DefaultPrice then
                        CH_CryptoCurrencies.Cryptos[index].Price = tonumber(crypto.DefaultPrice)
                    else
                        CH_CryptoCurrencies.Cryptos[index].Price = 0
                    end
                    return
                end
                CH_CryptoCurrencies.Cryptos[index].Price = returned_json["data"].amount
            end,
            function()
                if crypto.DefaultPrice and (tonumber(CH_CryptoCurrencies.Cryptos[index].Price) or 0) <= 0 then
                    CH_CryptoCurrencies.Cryptos[index].Price = tonumber(crypto.DefaultPrice)
                end
            end
        )
    end
end

function CH_CryptoCurrencies.NetworkCryptoCurrencies(ply)
    CH_CryptoCurrencies.ApplyCustomPrices()
    local table_length = #CH_CryptoCurrencies.Cryptos
    net.Start("CH_CryptoCurrencies_Net_NetworkCurrencies")
        net.WriteUInt(table_length, 6)
        for index, crypto in ipairs(CH_CryptoCurrencies.Cryptos) do
            net.WriteUInt(index, 6)
            net.WriteDouble(tonumber(crypto.Price) or 0)
        end
    if IsValid(ply) then net.Send(ply) else net.Broadcast() end
end

concommand.Add("ch_crypto_setprice", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    local ticker = string.upper(tostring(args[1] or ""))
    local price = tonumber(args[2])
    if ticker == "" or not price or price < 0 then return end
    local overrides = CH_CryptoCurrencies.LoadCustomPrices()
    overrides[ticker] = price
    CH_CryptoCurrencies.SaveCustomPrices(overrides)
    CH_CryptoCurrencies.ApplyCustomPrices()
    CH_CryptoCurrencies.NetworkCryptoCurrencies()
    print("[Crypto] Set " .. ticker .. " = " .. price .. " RUB")
end)

concommand.Add("ch_crypto_resetprice", function(ply, cmd, args)
    if IsValid(ply) and not ply:IsAdmin() then return end
    local ticker = string.upper(tostring(args[1] or ""))
    if ticker == "" then return end
    local overrides = CH_CryptoCurrencies.LoadCustomPrices()
    overrides[ticker] = nil
    CH_CryptoCurrencies.SaveCustomPrices(overrides)
    CH_CryptoCurrencies.FetchCryptoCurrencies()
    timer.Simple(2, function() CH_CryptoCurrencies.NetworkCryptoCurrencies() end)
    print("[Crypto] Reset " .. ticker .. " to market price")
end)

function CH_CryptoCurrencies.NetworkCryptoToPlayer(ply)
    CH_CryptoCurrencies.NetworkCryptoCurrencies(ply)
end
