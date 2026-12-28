


hook.Add('PlayerNoClip', 'ba.PlayerNoClip', function(pl)
    if pl:Team() == TEAM_ADMIN or pl:GetBVar('adminmode') == true then
        return true
    else
        return false
    end
end)




