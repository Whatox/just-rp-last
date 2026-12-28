


util.AddNetworkString('just_models.OpenMenu')
util.AddNetworkString('just_models_equip')
util.AddNetworkString('just_models_buy')

local db = rp._Stats
-- db:Query('CREATE TABLE IF NOT EXISTS `just_models` (steamid TEXT, models TEXT, toggle TEXT) ')



hook.Add('PlayerInitialSpawn', 'just_rp_register_player', function(ply)
    if IsValid(ply) and ply:IsPlayer() then
        local sid = ply:SteamID64()
        db:Query('SELECT * FROM `just_models` WHERE steamid = ?', sid, function(data)
            if not IsValid(ply) then return end
            if data and data[1] then
                return
            end

            db:Query('INSERT INTO `just_models` VALUES(?, ?, ?)', sid, util.TableToJSON({}), nil)
        end)
    end
end)

local PLAYER = FindMetaTable('Player')

function PLAYER:AddModelAdmin(mdl_id)

    if just_models.selling[mdl_id] == nil then self:ChatPrint('Произошла ошибка [Не найден ID]') return end

    db:Query('SELECT * FROM `just_models` WHERE steamid = ?', self:SteamID64(), function(data)
        local tbl = data[1].models
        tbl = util.JSONToTable(tbl)
        tbl[#tbl + 1] = mdl_id
        db:Query('UPDATE `just_models` SET models = ? WHERE steamid = ?', util.TableToJSON(tbl), self:SteamID64())
    end)
end

function PLAYER:AddModel(mdl_id, money)

    if just_models.selling[mdl_id] == nil then self:ChatPrint('Произошла ошибка [Не найден ID]') return end

    db:Query('SELECT * FROM `just_models` WHERE steamid = ?', self:SteamID64(), function(data)
        local tbl = data[1].models
        tbl = util.JSONToTable(tbl)
        tbl[#tbl + 1] = mdl_id
        KylDonate.SetDonateCoins(self:SteamID(), self:GetNWInt('kyl_balance') - money)
        db:Query('UPDATE `just_models` SET models = ? WHERE steamid = ?', util.TableToJSON(tbl), self:SteamID64())
    end)
end

function meta:ToggleModel(mdl_id, bool)

    if self:IsArrested() then self:ChatPrint('Вы не можете взаимодействовать с моделью в данный момент') return end
    -- print(IsValid(just_mdeols.selling['aboba']))
    -- if not IsValid(just_models.selling[mdl_id]) then self:ChatPrint('Произошла ошибка [Не найден ID]') return end
    db:Query('SELECT * FROM `just_models` WHERE steamid = ?', self:SteamID64(), function(data)


        local tbl = data[1].models
        tbl = util.JSONToTable(tbl)

        if not table.HasValue(tbl, mdl_id) then self:ChatPrint('У вас не приобретена данная модель!') return end

        if bool == false then
            db:Query('UPDATE `just_models` SET toggle = ? WHERE steamid = ?', nil, self:SteamID64())
            self:ChatPrint('Вы сняли экипированную модель')
            self:SetModel(team.GetModel(self:GetJob() or 1))
        else
            db:Query('UPDATE `just_models` SET toggle = ? WHERE steamid = ?', mdl_id, self:SteamID64())
            self:SetModel(just_models.selling[mdl_id].model)
            self:ChatPrint('Вы экипировали модель ' .. just_models.selling[mdl_id].name)
        end
    end)
end

net.Receive('just_models_equip', function(_, ply)
    if not IsValid(ply) then return end
    local mdl_id = net.ReadString()
    local bool = net.ReadBool()

    ply:ToggleModel(mdl_id, bool)
end)

do
    local function models_open(ply)
        if not IsValid(ply) then return end
        local sid = ply:SteamID64()
        db:Query('SELECT * FROM `just_models` WHERE steamid = ?', sid, function(data)
            if not IsValid(ply) then return end
            local row = (data and data[1]) or {}
            net.Start('just_models.OpenMenu')
                net.WriteTable(util.JSONToTable(row.models or '') or {})
                net.WriteString(row.toggle or 'nil')
            net.Send(ply)
        end)
    end

    concommand.Add('justmodels', models_open)
end

net.Receive('just_models_buy', function(_, ply)
    if not IsValid(ply) then return end
    local mdl_id = net.ReadString()

    -- if not ply:IsRoot() then ply:ChatPrint('Покупка моделей временно приостоновлена') return end

    db:Query('SELECT * FROM `just_models` WHERE steamid = ?', sid, function(data)

        local tbl = data[1].models
        tbl = util.JSONToTable(tbl)

        -- if not IsValid(just_models.selling[data[1].toggle]) then ply:ChatPrint('Произошла ошибка [Не найден ID]') return end

        if table.HasValue(tbl, mdl_id) then ply:ChatPrint('У вас уже приобретена данная модель!') return end
        

        if not KylDonate.CanAfford(ply, just_models.selling[mdl_id].cost) then ply:ChatPrint('Недостаточно донат монет!') return end
        ply:AddModel(mdl_id, just_models.selling[mdl_id].cost)


        ply:ChatPrint('Успешная покупка ' .. just_models.selling[mdl_id].name )
     end)
end)

local arrest_models = {
    'models/gulag/male_011.mdl',
    'models/gulag/male_012.mdl',
    'models/gulag/male_013.mdl',
    'models/gulag/male_014.mdl',
    'models/gulag/male_015.mdl'
}

hook.Add('PlayerSetModel', 'Change_PM', function(ply)
    if IsValid(ply) and ply:IsPlayer() then
        if ply:IsArrested() then
            ply:SetModel(arrest_models[math.random(#arrest_models)])
            return false
        end
        db:Query('SELECT * FROM `just_models` WHERE steamid = ?', sid, function(data)
            if data[1] and data[1].toggle != nil then
                if just_models.selling[data[1].toggle] == nil then ply:ChatPrint('Произошла ошибка [Не найден ID]') return end
                ply:SetModel(just_models.selling[data[1].toggle].model)
            end
        end)
    end
end)

hook.Add('PlayerInitialSpawn', 'JM_SpawnModel', function(ply)
    if IsValid(ply) and ply:IsPlayer() then
        db:Query('SELECT * FROM `just_models` WHERE steamid = ?', sid, function(data)
            if data[1] and data[1].toggle != nil then
                if just_models.selling[data[1].toggle] == nil then ply:ChatPrint('Произошла ошибка [Не найден ID]') return end
                ply:SetModel(just_models.selling[data[1].toggle].model)
            end
        end)
    end
end)



