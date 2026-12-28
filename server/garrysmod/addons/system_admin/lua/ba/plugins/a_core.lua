


-------------------------------------------------
-- Help
-------------------------------------------------
-- ba.cmd.Create('Help'):RunOnClient(function()
--     -- ehhhhh
--     local fr = ui.Create('ui_frame', function(self)
--         self:SetSize(600, ScrH() * 0.5)
--         self:SetTitle('Помощь по командам.')
--         self:Center()
--         self:MakePopup()
--     end)

--     local cont = ui.Create('ui_scrollpanel', function(self, p)
--         self:SetPos(5, 32)
--         self:SetSize(p:GetWide() - 10, p:GetTall() - 37)
--         self:SetPadding(-1)
--         self:SetScrollSize(4)
--     end, fr)

--     for k, v in pairs(ba.cmd.GetTable()) do
--         if LocalPlayer():HasFlag(v:GetFlag()) then
--             local p = ui.Create('ui_panel')

--             local l = ba.ui.Label(v:GetNiceName() .. ':', p, {
--                 font = 'ui.22',
--                 color = ui.col.Close
--             })

--             l:SizeToContents()
--             l:SetPos(26, 5)
--             local h = l:GetTall()

--             l = ba.ui.Label('Help: ' .. v:GetHelp(), p, {
--                 font = 'ui.22',
--                 color = ui.col.Close
--             })

--             l:SizeToContents()
--             l:SetPos(50, 25)
--             h = h + l:GetTall()
--             local a = ''

--             for k, arg in ipairs(v:GetArgs()) do
--                 a = a .. arg.Key .. (k == #v:GetArgs() and '' or ', ')
--             end

--             if #v:GetArgs() < 1 then
--                 a = 'No Args'
--             else
--                 a = 'Args: ' .. a
--             end

--             l = ba.ui.Label(a, p, {
--                 font = 'ui.22',
--                 color = ui.col.Close
--             })

--             l:SizeToContents()
--             l:SetPos(50, 50)
--             h = h + l:GetTall() + 10
--             p:SetTall(h)

--             local i = ui.Create('DImage', function(self)
--                 self:SetPos(5, 5)
--                 self:SetImage(v:GetIcon())
--                 self:SetSize(16, 16)
--             end, p)

--             cont:AddItem(p)
--         end
--     end
-- end):SetHelp('Помощь по командам')

-------------------------------------------------
-- Rules
-------------------------------------------------
-- ba.cmd.Create("rules"):RunOnClient(function(args)
--     local w, h = ScrW() * .65, ScrH() * .8

--     local fr = ui.Create('ui_frame', function(self)
--         self:SetTitle('Правила')
--         self:SetSize(w, h)
--         self:MakePopup()
--         self:Center()
--     end)

--     ui.Create('HTML', function(self, p)
--         self:SetPos(1, 31)
--         self:SetSize(w - 1, h - 31)
--         self:OpenURL('https://docs.google.com/document/d/1MX14aATrl-sQ3aGnTYIqy2juUgMBznU1EcsKNTJgQjk/edit?usp=sharing')

--         self.Paint = function(self, w, h)
--             draw.RoundedBox(0, 0, 0, w, h, Color(255, 255, 255))
--         end
--     end, fr)
-- end):SetHelp('Открыть правила сервера'):AddAlias('rules')


-------------------------------------------------
-- Player physgun
-------------------------------------------------
if (SERVER) then
    hook('PhysgunPickup', 'ba.PhysgunPickup.PlayerPhysgun', function(pl, ent)
        if ((isplayer(ent) and pl:HasAccess('M') and ba.ranks.CanTarget(pl, ent) and ba.canAdmin(pl)) or false) then
            ent:SetMoveType(MOVETYPE_NOCLIP)
            
            ent:SetBVar('PrePhysFrozen', ent:IsFrozen())
            ent:Freeze(true)
            
            pl:SetBVar('HoldingPlayer', ent)
            return true
        end
    end)

    hook.Add('PhysgunDrop', 'ba.PhysgunDrop.PlayerPhysgun', function(pl, ent)
        if isplayer(ent) then
            ent:Freeze(ent:GetBVar('PrePhysFrozen'))
            ent:GetBVar('PrePhysFrozen', nil)
            ent:SetMoveType(MOVETYPE_WALK) 
            
            timer.Simple(0.2, function()
                if (!pl:IsValid()) then return end
                
                pl:SetBVar('HoldingPlayer', nil)
            end)
        end
    end)

    hook.Add('KeyRelease', 'ba.KeyRelease.PlayerPhysgun', function(pl, key)
        if IsValid(pl:GetBVar('HoldingPlayer')) and (key == IN_ATTACK2) then
            pl:ConCommand('ba freeze ' ..  pl:GetBVar('HoldingPlayer'):SteamID())
        end
    end)
end

-------------------------------------------------
-- Noclip
-------------------------------------------------
hook.Add('PlayerNoClip', 'ba.PlayerNoClip', function(pl)
    if (SERVER) and pl:HasAccess('M') or pl:Team() == TEAM_ADMIN then
        return pl:GetBVar('adminmode') or pl:Team() == TEAM_ADMIN
    elseif (CLIENT) then
        return false
    end
end)

-------------------------------------------------
-- CID
-------------------------------------------------

ba.cmd.Create('cid')
:RunOnClient(function(args)
local ent = LocalPlayer():GetEyeTrace().Entity
    if ent:IsPlayer() then 
    LocalPlayer():ChatPrint('SteamID скопирован — '..ent:Nick()..' ('..ent:SteamID()..')')
    SetClipboardText(ent:SteamID())
elseif !ent:IsPlayer() then
    LocalPlayer():ChatPrint('Вы должны смотреть на игрока!')
    end
end)
:SetFlag('u')
:SetHelp('copy steamid')

-------------------------------------------------
-- Go
-------------------------------------------------

ba.cmd.Create('Go', function(pl, args)
    local ent = pl:GetEyeTrace().Entity
    local owner = ent:CPPIGetOwner() or ent.ItemOwner
    if IsValid(ent) and IsValid(owner) then
        ba.notify(pl, term.Get('EntityOwnedBy'), pl:IsAdmin() and owner or owner:NameID())
    else
        ba.notify_err(pl, term.Get('EntityNoOwner'))
    end
end)
:SetHelp 'Узнать владельца пропа'

-------------------------------------------------
-- Lookup
-------------------------------------------------
if (SERVER) then
    util.AddNetworkString('ba.Lookup')
end

local fr
local ranks = {
    ['root'] = 'icon16/application_xp_terminal.png',
    ['curator'] = 'icon16/world.png',
    ['manager'] = 'icon16/wand.png',
    ['dep-manager'] = 'icon16/award_star_add.png',
    ['vs-sostav'] = 'icon16/award_star_gold_3.png',
    ['ls-sostav'] = 'icon16/award_star_silver_2.png',
    ['admininistrator'] = 'icon16/award_star_bronze_1.png',
    ['moderator'] = 'icon16/brick_add.png',
    ['vip'] = 'icon16/heart.png',
    ['user'] = 'icon16/user.png',
}

ba.cmd.Create('lookup', function(pl, args)
    local tbl = {
        name = args.target:Name(),
        stm = args.target:SteamID(),
        group = args.target:GetRank(),
        time = ba.str.FormatTime(args.target:GetPlayTime())
    }
    
    local data = util.TableToJSON(tbl)
    local size = #data
    net.Start('ba.Lookup')
        net.WriteUInt(size, 16)
        net.WriteString(data)
    net.Send(pl)
end)
:AddParam('player_entity', 'target')
:SetFlag('u')
:SetHelp('Показывает информацию об игроке\n/lookup <Ник/SteamID>')
:AddAlias('U')

:RunOnClient(function(args)
    net.Receive('ba.Lookup', function(len)
        local size = net.ReadUInt(16)
        local columns = util.JSONToTable(net.ReadString())
        if (IsValid(fr)) then fr:Remove() end

        fr = ui.Create('ui_frame', function(self)
            self:SetSize(427.5, 208)
            self:SetTitle("Информация об игроке")
            self:Center()
            self:SetDraggable(true)
            self:MakePopup()
        end)

        local info = ui.Create('ui_scrollpanel', function(self, p)
            self:Dock(FILL)
            self:SetSize(610, 120)
        end, fr)

        local player = ui.Create('ui_panel')
        player:SetSkin('SUP')
        player:SetSize(fr:GetWide(), fr:GetTall() - 35)

        local line = {columns.name .. ' (' .. columns.stm .. ')'}
     
        local time = os.time() + 10800
        local date = os.date("!%H:%M:%S - %d/%m/%Y", time)

        local j = ui.Label('Ник: ' .. columns.name, 'ui.22', 25, 5,  player)
        local h = ui.Label('SteamID: ' .. columns.stm, 'ui.22', 25, 27,  player)
        local f = ui.Label('Привилегия: ' .. columns.group, 'ui.22', 25, 48,  player)
        local a = ui.Label('Наигранное время: ' .. columns.time, 'ui.22', 25, 69,  player)
        local dat = ui.Label('[MSK] Дата: ' .. date, 'ui.22', 25, 91,  player)
        local x = ui.Create('DImage', function(self)
            self:SetPos(5, 8)
            self:SetImage('icon16/user_red.png')
            self:SetSize(16, 16)
        end, player)
        local w = ui.Create('DImage', function(self)
            self:SetPos(5, 73.5)
            self:SetImage('icon16/application_form.png')
            self:SetSize(16, 16)
        end, player)
            local i = ui.Create('DImage', function(self)
            self:SetPos(5, 51)
            self:SetImage((ranks[columns.group] or 'icon16/user.png'))
            self:SetSize(16, 16)
        end, player)
            local q = ui.Create('DImage', function(self)
            self:SetPos(5, 30.5)
            self:SetImage('icon16/user_edit.png')
            self:SetSize(16, 16)
        end, player)
            local da = ui.Create('DImage', function(self)
            self:SetPos(5, 95.5)
            self:SetImage('icon16/clock.png')
            self:SetSize(16, 16)
        end, player)
            local b = ui.Create('DButton', function(self)
            self:SetSize(168, 27)
            self:SetPos(0, 115)
            self:SetText('Скопировать SteamID')
            self.DoClick = function()
                SetClipboardText(columns.stm)
                LocalPlayer():ChatPrint('Скопирован STEAMID — ' .. unpack(line))
            end
        end, player)
            local ws = ui.Create('DButton', function(self)
            self:SetSize(246, 27)
            self:SetPos(171, 115)
            self:SetText('Скопировать ссылку на профиль')
            self.DoClick = function()
                SetClipboardText('https://steamcommunity.com/profiles/' .. util.SteamIDTo64(columns.stm))
                LocalPlayer():ChatPrint('Скопирована ссылка на профиль Steam.')
            end
        end, player)
            local gs = ui.Create('DButton', function(self)
            self:SetSize(417, 27)
            self:SetPos(0, 146)
            self:SetText('Скопировать Ник и SteamID')
            self.DoClick = function()
                SetClipboardText(columns.name .. '(' .. columns.stm .. ')')
                LocalPlayer():ChatPrint('Строка скопирована — ' .. unpack(line))
            end
        end, player)
        info:AddItem(player)
    end)
end)
-------------------------------------------------
-- Who
-------------------------------------------------
local white = Color(200,200,200)
ba.cmd.Create('Who', function(pl, args)
    ba.notify(pl, term.Get('SeeConsole'))
end)
:RunOnClient(function(args)
    MsgC(white, '--------------------------------------------------------\n')
    MsgC(white, '          SteamID      |      Name      |      Rank\n')
    MsgC(white, '--------------------------------------------------------\n')

    for k, v in ipairs(player.GetAll()) do
        local id    = v:SteamID()
        local nick  = v:Name()
        local text  = string.format("%s%s %s%s ", id, string.rep(" ", 2 - id:len()), nick, string.rep(" ", 20 - nick:len()))
        text        = text .. v:GetRank()
        MsgC(white, text .. '\n')
    end
end)
:SetHelp('Показывает информацию о всех игроках.')




