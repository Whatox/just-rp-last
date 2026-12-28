--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_bus/lua/weapons/gmod_tool/stools/config_bus_metki.lua <
    > Callstack: gamemodes/darkrp/entities/weapons/gmod_tool/stool.lua:148
[C]:-1
gamemodes/darkrp/entities/weapons/gmod_tool/shared.lua:365
[C]:-1
gamemodes/darkrp/entities/weapons/gmod_tool/cl_init.lua:16 <
]]

TOOL.Category = "Just Gaming"
TOOL.Name = "#tool.config_bus_metki.name"

TOOL.Information = {
    { name = "left" },
    { name = "right" },
    { name = "reload" },
}

if SERVER then
    util.AddNetworkString("bus_refresh_client")
    util.AddNetworkString("bus_delete_stop")
    util.AddNetworkString("tp2station")
end

busstops = busstops or {}

local function GetFileName()
    return string.format("bus/stops_%s.json", game.GetMap())
end

local function LoadStops()
    local path = GetFileName()

    if not file.Exists(path, "DATA") then
        busstops = {}
        return
    end

    local data = file.Read(path, "DATA")
    busstops = util.JSONToTable(data) or {}

    for _, stop in ipairs(busstops) do
        if istable(stop.pos) then
            stop.pos = Vector(stop.pos.x, stop.pos.y, stop.pos.z)
        end
    end
end

local function SaveStops()
    if not file.Exists("bus", "DATA") then
        file.CreateDir("bus")
    end
    file.Write(GetFileName(), util.TableToJSON(busstops, true))

    if SERVER then

        local safe = {}
        for _, stop in ipairs(busstops) do
            table.insert(safe, {
                id = stop.id,
                name = stop.name,
                pos = { x = stop.pos.x, y = stop.pos.y, z = stop.pos.z }
            })
        end

        net.Start("bus_refresh_client")
        net.WriteTable(safe)
        net.Broadcast()
    end
end

if SERVER then LoadStops() end

function TOOL:LeftClick(trace)
    if CLIENT then return true end
    local ply = self:GetOwner()
    local pos = trace.HitPos
    local id = #busstops + 1

    table.insert(busstops, {
        id = id,
        pos = pos,
        name = "Остановка #" .. id
    })
    SaveStops()
    return true
end

function TOOL:Reload(trace)
    if CLIENT then return true end
    busstops = {}
    file.Delete(GetFileName())
    SaveStops()
    self:GetOwner():ChatPrint("Все метки удалены.")
    return true
end

function TOOL:Deploy()
    if SERVER then
        local safe = {}
        for _, stop in ipairs(busstops) do
            table.insert(safe, {
                id = stop.id,
                name = stop.name,
                pos = { x = stop.pos.x, y = stop.pos.y, z = stop.pos.z }
            })
        end
        net.Start("bus_refresh_client")
        net.WriteTable(safe)
        net.Send(self:GetOwner())
    end
end

if SERVER then
    net.Receive("bus_delete_stop", function(_, ply)
        local index = net.ReadInt(16)
        if busstops[index] then
            table.remove(busstops, index)
            SaveStops()
        end
    end)

    net.Receive("tp2station", function(_, ply)
        if not ply:IsRoot() then return end
        ply:SetPos(net.ReadVector())
    end)
end

if CLIENT then
    language.Add("Tool.config_bus_metki.name", "Bus Editor Tool")
    language.Add("Tool.config_bus_metki.desc", "Редактор автобусных остановок")
    language.Add("Tool.config_bus_metki.0", "ЛКМ: добавить метку, ПКМ: другое, R: очистить все")

    surface.CreateFont("BusStopFont", {
        font = "Arial",
        size = 22,
        weight = 600,
        antialias = true
    })

    hook.Add("HUDPaint", "BusStopsHUD_Debug", function()
        if not busstops or #busstops == 0 then return end

        local ply = LocalPlayer()
        local wep = ply:GetActiveWeapon()
        if not IsValid(wep) or wep:GetClass() ~= "gmod_tool" then return end
        if wep:GetMode() ~= "config_bus_metki" then return end

        for _, stop in ipairs(busstops) do
            if not stop.pos then continue end
            local screenPos = stop.pos:ToScreen()
            local x, y = screenPos.x, screenPos.y - 20

            draw.SimpleText("Остановка " .. _, "BusStopFont", x - 25, y - 25, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        end
    end)

    local selectedIndex = nil
    local currentPanel = nil

    local function RefreshList(list)
        if not IsValid(list) then return end
        list:Clear()
        for _, stop in ipairs(busstops or {}) do
            list:AddLine(stop.id, stop.name, string.format("%d %d %d", stop.pos.x, stop.pos.y, stop.pos.z))
        end
    end

    local function BuildCPanel(CPanel)
        CPanel:ClearControls()
        currentPanel = CPanel

        local list = vgui.Create("DListView", CPanel)
        list:SetTall(200)
        list:AddColumn("ID")
        list:AddColumn("Название")
        list:AddColumn("Координаты")
        RefreshList(list)

        list.OnRowSelected = function(_, id)
            selectedIndex = id
        end

        CPanel:AddItem(list)

        local btnTeleport = vgui.Create("DButton")
        btnTeleport:SetText("Телепортироваться к остановке")
        btnTeleport.DoClick = function()
            if not selectedIndex then
                chat.AddText(Color(255, 0, 0), "[BusEditor] Выберите остановку.")
                return
            end
            local stop = busstops[selectedIndex]
            if stop then
                net.Start("tp2station")
                net.WriteVector(stop.pos + Vector(0, 0, 10))
                net.SendToServer()
            end
        end
        CPanel:AddItem(btnTeleport)

        local btnDelete = vgui.Create("DButton")
        btnDelete:SetText("Удалить выбранную метку")
        btnDelete.DoClick = function()
            if not selectedIndex then
                chat.AddText(Color(255, 0, 0), "[BusEditor] Выберите метку для удаления.")
                return
            end
            net.Start("bus_delete_stop")
            net.WriteInt(selectedIndex, 16)
            net.SendToServer()
        end
        CPanel:AddItem(btnDelete)

        CPanel.BusList = list
    end

    function TOOL.BuildCPanel(panel)
        BuildCPanel(panel)
    end

    net.Receive("bus_refresh_client", function()
        local data = net.ReadTable() or {}

        busstops = {}
        for _, stop in ipairs(data) do
            table.insert(busstops, {
                id = stop.id,
                name = stop.name,
                pos = Vector(stop.pos.x, stop.pos.y, stop.pos.z)
            })
        end

        if currentPanel and IsValid(currentPanel.BusList) then
            RefreshList(currentPanel.BusList)
        end
    end)
end
