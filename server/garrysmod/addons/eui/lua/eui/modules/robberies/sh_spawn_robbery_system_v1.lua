


--[[

Author: Niwaka
Email: cniwwaka@gmail.com

02/01/2025

--]]

spawns = spawns or {}

function spawns.HasAccess(ply)
    if ply:GetUserGroup() == 'root' then 
        return true 
    end

    return false
end




