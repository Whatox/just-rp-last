if SERVER then
    AddCSLuaFile()
    return
end

local function ApplyKobilIcon()
    local mat = Material("data/kobil_icon.png", "noclamp smooth")
    if not mat or mat:IsError() then return end
    if CH_CryptoCurrencies and CH_CryptoCurrencies.CryptosCL then
        for _, cr in ipairs(CH_CryptoCurrencies.CryptosCL) do
            if cr.Currency == "RUSSIA106" then cr.Icon = mat end
        end
    end
    if CH_CryptoCurrencies and CH_CryptoCurrencies.CryptoIconsCL and CH_CryptoCurrencies.CryptoIconsCL["RUSSIA106"] then
        CH_CryptoCurrencies.CryptoIconsCL["RUSSIA106"].Icon = mat
    end
end

hook.Add("InitPostEntity", "CH_Crypto_FetchKobil", function()
    if file.Exists("kobil_icon.png", "DATA") then
        ApplyKobilIcon()
        return
    end
    http.Fetch("http://127.0.0.1:2828/kobil.png", function(body)
        if body and #body > 100 then
            file.Write("kobil_icon.png", body)
            ApplyKobilIcon()
        end
    end)
end)

timer.Create("CH_Crypto_ApplyKobil", 3, 0, ApplyKobilIcon)
