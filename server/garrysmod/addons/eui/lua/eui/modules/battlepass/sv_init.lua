


function eui.battlepass.AddProgress(pl, missionId, progress)
    if not IsValid(pl) then return end
    if not missionId then return end
    if not eui.battlepass.curMissions[missionId] then return end

    progress = progress or 1

    local missionTbl = eui.battlepass.missions[missionId]
    
    local tbl = pl:GetBPMissions()
    if tbl[missionId] == true then return end

    tbl[missionId] = tbl[missionId] or {}
    tbl[missionId].progress = tbl[missionId].progress or 0

    local mission = tbl[missionId]
    mission.progress = mission.progress + 1

    if mission.progress == missionTbl.need then
        eui.battlepass.SetMission(pl, missionId)
    end

    pl:SetBPMissions(tbl)
end

function eui.battlepass.SetMission(pl, missionId)
    if not IsValid(pl) then return end
    if not eui.battlepass.curMissions[missionId] then return end

    local missionTbl = eui.battlepass.missions[missionId]
    pl:SetBPExp(missionTbl.exp)

    local tbl = pl:GetBPMissions()
    tbl[missionId] = true
    pl:SetBPMissions(tbl)
    
    pl:ChatPrint('Вы успешно выполнили задание ' .. missionTbl.name .. '!')
end

function eui.battlepass.TakeReward(pl, reward, prem)
    if not IsValid(pl) then return end

    if reward > pl:GetBPLvl() then 
        return 'У вас недостаточный уровень для этой награды!'
    end

    local tbl = pl:GetBPRewards()
    tbl[prem] = tbl[prem] or {}

    if tbl[prem][reward] then
        return 'Вы уже получили эту награду!'
    end

	local rewardTbl = eui.battlepass.rewards[prem][reward]
    
    tbl[prem][reward] = true 
    pl:SetBPRewards(tbl)

    rewardTbl.takeFunc(pl)

    return 'Вы успешно получили эту награду!'
end

eui.battlepass.missionsProgress = {}
function eui.battlepass.GenerateMissions()
    local tbl = eui.battlepass.missions

    eui.battlepass.curMissions = {}

    local used = {}
    for k, missions in next, tbl do
        if table.Count(eui.battlepass.curMissions) >= eui.battlepass.missionsOnDay then break end

        local res
        repeat
            res = math.random(#tbl)
        until not used[res]

        used[res] = true
        eui.battlepass.curMissions[res] = true
    end
end

hook.Add('eui.battlepass.MissionsLoaded', 'eui.battlepass.MissionsLoaded', eui.battlepass.GenerateMissions)



