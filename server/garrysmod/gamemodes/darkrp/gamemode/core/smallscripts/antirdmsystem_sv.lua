


hook.Add("PlayerDeath", "GlobalDeathMessage", function(vic, _, att)
    if att:IsPlayer() and att ~= vic then
        att.RDMCount = att.RDMCount or 0
        if att.RDMCount <= 3 then
            att.RDMCount = att.RDMCount + 1
            if att.RDMCount == 1 then
                att:SetNWInt("RDM_1", CurTime())
            elseif att.RDMCount == 3 then
                att:SetNWInt("RDM_3", CurTime())
                att.RDMCount = 0
                if (att:GetNWInt("RDM_3") - att:GetNWInt("RDM_1")) < 30 then
                    ba.notify_staff("Следите за игроком, возможно RDM - #!", att)
                end
                att:SetNWInt("RDM_1", 0)
                att:SetNWInt("RDM_3", 0)
            end
        end
    end
end)



