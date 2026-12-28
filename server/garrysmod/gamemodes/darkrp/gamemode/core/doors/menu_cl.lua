-- "gamemodes\\darkrp\\gamemode\\core\\doors\\menu_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local adminMenu
local ent

oldMaterial = oldMaterial or Material
local function Material(path, ...)
    return oldMaterial(path, "smooth", "noclamp", ...)
end

local doorOptions = {
    {
        text = 'Продать', icon = 'handusd',
        func = function()
            cmd.Run('selldoor')
        end,
        material = Material("ping_system/sell_item.png"),
    },
    {
        text = 'Дать ключи', icon = 'key',
        access = function() return true end,
        func = function()
            ui.PlayerRequest(player.GetAll(), function(pl)
                cmd.Run("addcoowner",pl:SteamID())
            end)
        end,
        material = Material("ping_system/give_permison_door.png"),
    },
    {
        text = 'Название', icon = 'pen',
        func = function()
            ui.StringRequest("Название двери", "Введите название", "", function(a) 
                RunConsoleCommand("settitle", a)
            end)
        end,
        material = Material("ping_system/give_permison_door.png"),
    },
    {
        text = 'Забрать ключи', icon = 'userminus',
        access = function() return (ent:DoorGetCoOwners() ~= nil) and (#ent:DoorGetCoOwners() > 0) end,
        func = function()
            ui.PlayerRequest(ent:DoorGetCoOwners(), function(pl)
                cmd.Run("removecoowner",pl:SteamID())
            end)
        end,
        material = Material("ping_system/give_permison_door.png"),
    },
}

local unowned_menu = {
    {
        text = 'Арендовать', icon = 'housekey',
        access = function() return ent:IsPropertyOwnable() end,
        material = Material("ping_system/give_money.png"),
        func = function()
            cmd.Run('buydoor')
        end
    },
    {
        text = "Постучать", icon = 'handfist',
        material = Material("ping_system/punch_door.png"),
        func = function()
            net.Start("DoorsKnock")
            net.SendToServer()
        end
    },
    {
        text = "Взломать", icon = 'unlock',
        material = Material("ping_system/lock_picking_door.png"),
        func = function(ply, pnl)
            local swep = LocalPlayer():GetWeapon("lockpick")
            if not IsValid(swep) then return end
            input.SelectWeapon(swep)
            timer.Simple(0.15, function()
                if LocalPlayer():GetActiveWeapon():GetClass() ~= "lockpick" then return end
                net.Start("DoPrimaryAttack")
                net.SendToServer()
                LocalPlayer():GetActiveWeapon():PrimaryAttack()
            end)
        end,
        access = function()
            return IsValid( LocalPlayer():GetWeapon("lockpick") )
        end
    },
}

local owned_someone_else = {
    {
        text = "Постучать", icon = 'handfist',
        material = Material("ping_system/punch_door.png"),
        func = function()
            net.Start("DoorsKnock")
            net.SendToServer()
        end
    },
    {
        text = "Взломать", icon = 'unlock',
        material = Material("ping_system/lock_picking_door.png"),
        func = function(ply, pnl)
            local swep = LocalPlayer():GetWeapon("lockpick")
            if not IsValid(swep) then return end
            input.SelectWeapon(swep)
            timer.Simple(0.15, function()
                if LocalPlayer():GetActiveWeapon():GetClass() ~= "lockpick" then return end
                net.Start("DoPrimaryAttack")
                net.SendToServer()
                LocalPlayer():GetActiveWeapon():PrimaryAttack()
            end)
        end,
        access = function()
            return IsValid( LocalPlayer():GetWeapon("lockpick") )
        end
    },
}

local function OpenTeamSelector(propertyIndex, currentTeams)
    if not propertyIndex then return end

    local frame = vgui.Create("DFrame")
    frame:SetSize(400, 600)
    frame:Center()
    frame:MakePopup()
    frame:SetTitle("Настройка доступа (Кто может открывать)")
    
    local scroll = vgui.Create("DScrollPanel", frame)
    scroll:Dock(FILL)
    
    local selectedTeams = {}
    
    if currentTeams then
        for _, t in pairs(currentTeams) do
            selectedTeams[t] = true
        end
    end
    
    for index, job in ipairs(RPExtraTeams) do
        local pnl = scroll:Add("DPanel")
        pnl:SetTall(30)
        pnl:Dock(TOP)
        pnl:DockMargin(0, 0, 0, 5)
        
        local checkbox = vgui.Create("DCheckBox", pnl)
        checkbox:SetPos(5, 7)
        checkbox:SetValue(selectedTeams[index] or false)
        
        checkbox.OnChange = function(self, val)
            if val then
                selectedTeams[index] = true
            else
                selectedTeams[index] = nil
            end
        end
        
        local lbl = vgui.Create("DLabel", pnl)
        lbl:SetPos(30, 0)
        lbl:SetSize(300, 30)
        lbl:SetText(job.name)
        if job.color then
            lbl:SetTextColor(job.color)
        else
            lbl:SetTextColor(color_white)
        end
        lbl:SetFont("DermaDefaultBold")
    end
    
    local saveBtn = vgui.Create("DButton", frame)
    saveBtn:Dock(BOTTOM)
    saveBtn:SetTall(40)
    saveBtn:SetText("Сохранить список")
    saveBtn:DockMargin(0, 5, 0, 0)
    saveBtn.DoClick = function()
        local teamsToSend = {}
        for tID, _ in pairs(selectedTeams) do
            table.insert(teamsToSend, tID)
        end
        
        if not propertyIndex then return end

        net.Start("rp.doors.AdminCmd")
        net.WriteString("update_teams")
        net.WriteUInt(propertyIndex, 16)
        net.WriteUInt(#teamsToSend, 16)
        for _, tID in ipairs(teamsToSend) do
            net.WriteUInt(tID, 16)
        end
        net.SendToServer()
        
        frame:Close()
    end
end

local function OpenAdminEditMenu(doorID, propertyData, propertyIndex)
    if not propertyIndex then return end 

    local m = DermaMenu()
    
    m:AddOption("Изменить название", function()
        ui.StringRequest("Админ: Название", "Новое название группы:", propertyData.Name or "", function(s)
            net.Start("rp.doors.AdminCmd")
            net.WriteString("update")
            net.WriteUInt(propertyIndex, 16)
            net.WriteString("Name")
            net.WriteString(s)
            net.SendToServer()
        end)
    end):SetIcon("icon16/textfield_rename.png")

    m:AddOption("Настроить доступ фракций", function()
        OpenTeamSelector(propertyIndex, propertyData.Teams)
    end):SetIcon("icon16/group_key.png")

    m:AddOption(propertyData.Ownable == false and "Разрешить покупку" or "Запретить покупку", function()
         net.Start("rp.doors.AdminCmd")
            net.WriteString("update")
            net.WriteUInt(propertyIndex, 16)
            net.WriteString("Ownable")
            net.WriteBool(not propertyData.Ownable)
            net.SendToServer()
    end):SetIcon("icon16/money.png")
    
    m:AddSpacer()
    
    m:AddOption("Удалить ЭТУ дверь из группы", function()
         net.Start("rp.doors.AdminCmd")
            net.WriteString("remove_door")
            net.WriteUInt(doorID, 32)
            net.SendToServer()
    end):SetIcon("icon16/delete.png")
    
    m:AddOption("Удалить ВСЮ группу", function()
         net.Start("rp.doors.AdminCmd")
            net.WriteString("remove_group")
            net.WriteUInt(propertyIndex, 16)
            net.SendToServer()
    end):SetIcon("icon16/cross.png")
    
    m:Open()
end

local function OpenAdminAddMenu(doorID)
    local m = DermaMenu()
    
    m:AddOption("Создать новую группу", function()
        ui.StringRequest("Новая дверь", "Название группы:", "Дом", function(s)
            net.Start("rp.doors.AdminCmd")
            net.WriteString("create")
            net.WriteString(s)
            net.WriteUInt(doorID, 32)
            print(doorID)
            net.SendToServer()
        end)
    end):SetIcon("icon16/add.png")
    
    local nearby = {}
    for k, v in pairs(ents.FindInSphere(LocalPlayer():GetEyeTrace().HitPos, 1000)) do
        if v:IsDoor() and v:GetPropertyInfo() then
            local info = v:GetPropertyInfo()
            local idx = info.ID
            if not idx then
                 for id, data in ipairs(rp.cfg.Doors) do
                    if data == info then idx = id break end
                end
            end
            
            if idx and not nearby[idx] then
                nearby[idx] = info.Name
            end
        end
    end
    
    if table.Count(nearby) > 0 then
        local sub, opt = m:AddSubMenu("Добавить к существующей...")
        opt:SetIcon("icon16/arrow_join.png")
        for idx, name in pairs(nearby) do
            sub:AddOption(name .. " (ID: "..idx..")", function()
                net.Start("rp.doors.AdminCmd")
                net.WriteString("add_child")
                net.WriteUInt(idx, 16)
                net.WriteUInt(doorID, 32)
                net.SendToServer()
            end)
        end
    end
    
    m:Open()
end

local frame
local function keysMenu(bool, bool2)
    if IsValid(frame) then frame:Remove() end
    local LocalPlayer = LocalPlayer()

    ent = LocalPlayer:GetEyeTrace().Entity
    local self_pos = LocalPlayer:GetPos()
    
    if not IsValid(ent) or not ent:IsDoor() or ent:GetPos():DistToSqr(self_pos) > 13225 then return end

    local interactcircle_content = {}
    
    local propertyData = ent:GetPropertyInfo()
    local isConfigured = propertyData ~= nil
    local propertyIndex = nil

    if isConfigured then
        propertyIndex = propertyData.ID
        
        if not propertyIndex then
            for k, v in ipairs(rp.cfg.Doors) do
                if v == propertyData then
                    propertyIndex = k
                    propertyData.ID = k 
                    break
                end
            end
        end
    end
    
    local safeDoorID = ent:MapCreationID() 

    if isConfigured then
        if ent:DoorOwnedBy(LocalPlayer) then
            interactcircle_content = table.Copy(doorOptions)
        elseif ent:DoorIsOwnable() then
            interactcircle_content = table.Copy(unowned_menu)
        else
            interactcircle_content = table.Copy(owned_someone_else)
        end
    end
    
    if LocalPlayer:IsSuperAdmin() then
        if isConfigured then
            table.insert(interactcircle_content, {
                text = "Настройки Админа", icon = 'settings',
                material = Material("ping_system/cfgorg.png"),
                func = function()
                    OpenAdminEditMenu(safeDoorID, propertyData, propertyIndex)
                end
            })
        else
            interactcircle_content = {
                {
                    text = "Создать дверь (Админ)", icon = 'add',
                    material = Material("ping_system/addorg.png"),
                    func = function()
                        OpenAdminAddMenu(safeDoorID)
                    end
                }
            }
        end
    end

    if #interactcircle_content < 1 then return end

    -- иконки Flaticon (белая заливка, aab_flaticons.lua) вместо отсутствующих ping_system/*.png
    for _, v in ipairs(interactcircle_content) do
        local m = v.icon and FlatIcons and FlatIcons.Mat(v.icon)
        if m then v.material = m end
    end

    frame = _NexusPanelsFramework:Call("Create", "PIS.Radial")
    if IsValid(frame) then
        frame:SetSize(ScrW(), ScrH())
        frame:SetPos(0, 0)
        frame.SelectedPlayer = ent
        frame.KeyCode = bool2 and KEY_R or (bool and KEY_E or KEY_F2)
        frame:SetCustomContents(interactcircle_content)
    end
end

net.Receive('rp.keysMenu', function()
    keysMenu(true, true)
end)
GM.ShowTeam = function() end

local processing, processingTime, disableprocessing
hook.Add("CreateMove", "rp.Doors::CreateMove.KeyHandler", function(cmd)
    if IsValid(frame) then cmd:ClearButtons(IN_USE) return end

    if input.WasKeyPressed(KEY_F2) then keysMenu(); end

    if input.IsKeyDown(KEY_E) then
        if IsValid(LocalPlayer():GetActiveWeapon()) and LocalPlayer():GetActiveWeapon():GetClass() == "weapon_physgun" and input.IsMouseDown(MOUSE_LEFT) then return end
        local ent = LocalPlayer():GetEyeTrace().Entity
        if not IsValid(ent) or not ent:IsDoor() then return end

        if disableprocessing then return end

        if processing then cmd:ClearButtons(IN_USE) return end
        processing = true
        processingTime = CurTime() + 0.25
        cmd:ClearButtons(IN_USE)

        hook.Add("CreateMove", "rp.Doors.Use", function(cmd2)
            if input.IsKeyDown(KEY_E) then
                if CurTime() >= processingTime then
                    keysMenu(true)
                    hook.Remove("CreateMove", "rp.Doors.Use")
                    processing, processingTime = nil, nil
                    cmd2:ClearButtons(IN_USE)
                else
                    cmd2:ClearButtons(IN_USE)
                end
            else
                hook.Remove("CreateMove", "rp.Doors.Use")
                disableprocessing = true

                if CurTime() < processingTime then
                    hook.Add("StartCommand", "SimulateIN_USE", function(ply, ucmd)
                        ucmd:SetButtons(IN_USE)
                    end)
                    timer.Simple(0, function()
                        hook.Remove("StartCommand", "SimulateIN_USE")
                    end)
                end

                timer.Simple(0.1, function()
                    processing, processingTime, disableprocessing = nil, nil, nil
                end)
            end
        end)
    else
    end
end)