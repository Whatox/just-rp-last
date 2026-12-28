


util.AddNetworkString("FixLockdown_mayor")

net.Receive("FixLockdown_mayor", function(_, pl)
    if pl:GetNetVar('lockdown') ~= nw.GetGlobal('lockdown') then
        pl:SetNetVar("lockdown", nw.GetGlobal('lockdown'))
    end
    pl:SetNetVar('PM_Allow', true)  -- whoops sorry for this shit
end)

hook.Add( "LibFuse:PlayerFullyLoad", "MayorLockdown_fix", function( ply )
    if ply:IsBot() then return end
    ply:SetAfterJoin( CurTime() )
    timer.Simple(5, function()
        if not IsValid(ply) then return end
        ply:SendLua([[
        net.Start("FixLockdown_mayor")
        net.SendToServer()
        ]])
        local db = ba.data.GetDB()
        db:query('SELECT `firstjoined` FROM `ba_users` WHERE steamid = '..SQLStr(ply:SteamID64())..";", function(_data) 		
            if IsValid(ply) and _data and _data[1] then ply:SetNWString("firstjoined", os.date("%d.%m.%y" , tonumber(_data[1].firstjoined) or 0 ) or "0") end
        end)
    end)
end )





