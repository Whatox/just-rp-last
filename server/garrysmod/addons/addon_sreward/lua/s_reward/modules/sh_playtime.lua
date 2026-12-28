


sReward.CheckAllPlaytimes = function(ply, sec)
    if ply.GetUTimeTotalTime and ply:GetUTimeTotalTime() >= sec then return true end

    return false
end



