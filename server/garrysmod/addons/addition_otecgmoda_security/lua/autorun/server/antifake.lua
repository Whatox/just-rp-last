/*
    Leystryku pososal
*/

local loshpeds = {}
hook.Add("ClientSignOnStateChanged", "LibFuse:AntiPidor", function(u, o, n)
    local p = Player(u)
    if IsValid(p) and p:IsBot() then return end

    if n < o and n ~= 0 then
        print(u, "Не совпал стейт, очередь нарушена проследи", o , "-->", n)
    end

    if n == 2 then
        loshpeds[u] = CurTime()
    elseif n == 3 then
        loshpeds[u] = nil
    end
end)

timer.Create("FindLey", 5, 0, function()
    for ply, time in pairs(loshpeds) do
        local p = Player(ply)
        if IsValid(p) and p:IsBot() then
            loshpeds[ply] = nil
        elseif CurTime() - time > 15 then
            loshpeds[ply] = nil
            game.KickID(ply, "Ошибка авторизации, перезайди!")
        end
    end
end)
