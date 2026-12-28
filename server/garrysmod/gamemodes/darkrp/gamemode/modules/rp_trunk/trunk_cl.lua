-- "gamemodes\\darkrp\\gamemode\\modules\\rp_trunk\\trunk_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Багажник (клиент): слева «Предметы» игрока, справа багажник машины — в стиле инвентаря (C-меню).
rp.trunk = rp.trunk or {}
local T = rp.trunk

local RNDX = include('autorun/client/rndx.lua')
local matList = Material('cloud/cmenu/list.png', 'mips smooth')
local white = Color(255, 255, 255)

local fr
local function closeTrunk(silent)
    if IsValid(fr) then fr:Remove() end
    fr = nil
    if not silent then net.Start('rp.trunk.Close') net.SendToServer() end
end

local function panelPaint(iconFn)
    return function(s, w, h)
        RNDX.Draw(6, 0, 0, w, h, nil, RNDX.BLUR)
        RNDX.Draw(6, 0, 0, w, h, enc.clrs.inbg1)
        RNDX.Draw(12, enc.w(49), enc.h(34), 1, 11, enc.clrs.whiteaa)
        iconFn(enc.w(23), enc.h(30), enc.w(19))
    end
end

local function column(parent, title, iconFn)
    local p = vgui.Create('Panel', parent)
    p:Dock(LEFT)
    p:SetWide(enc.w(392))
    p.Paint = panelPaint(iconFn)
    local t = vgui.Create('DLabel', p)
    t:Dock(TOP)
    t:DockMargin(enc.w(59), enc.h(29), 0, 0)
    t:SetText(title)
    t:SetFont('MB_20')
    t:SetTextColor(enc.clrs.white)
    t:SizeToContentsY()
    return p
end

net.Receive('rp.trunk.Open', function()
    local id, car, name = net.ReadUInt(32), net.ReadEntity(), net.ReadString()
    if not enc or not enc.w then return end
    closeTrunk(true)

    fr = vgui.Create('EditablePanel')
    fr:SetSize(enc.w(392) * 2 + enc.w(10), enc.h(757))
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.15)
    fr.opened = RealTime()
    fr.Think = function(self)
        if input.IsKeyDown(KEY_ESCAPE) then closeTrunk() gui.HideGameUI() return end
        -- I ещё раз — закрыть (сервер уже сбросил доступ сам)
        if RealTime() - self.opened > 0.4 and input.IsKeyDown(T.Key) and not (vgui.GetKeyboardFocus() and vgui.GetKeyboardFocus():GetClassName() == 'TextEntry') then
            closeTrunk() return
        end
        local lp = LocalPlayer()
        if not IsValid(car) or not lp:Alive() or (not lp:InVehicle() and lp:GetPos():Distance(car:GetPos()) > T.Dist + 100) then closeTrunk() end
    end

    local left = column(fr, 'Предметы', function(x, y, sz)
        surface.SetDrawColor(white)
        surface.SetMaterial(matList)
        surface.DrawTexturedRect(x, y, sz, sz)
    end)
    local inv = vgui.Create('ItemStoreContainer', left)
    inv:Dock(TOP)
    inv:DockMargin(enc.w(23), enc.h(32), 0, 0)
    inv:SetContainerID(LocalPlayer().InventoryID)

    local right = column(fr, 'Багажник', function(x, y, sz)
        if not (FlatIcons and FlatIcons.Draw('carside', x, y, sz, white)) then
            surface.SetDrawColor(white) surface.SetMaterial(matList) surface.DrawTexturedRect(x, y, sz, sz)
        end
    end)
    right:DockMargin(enc.w(10), 0, 0, 0)
    local sub = vgui.Create('DLabel', right)
    sub:Dock(TOP)
    sub:DockMargin(enc.w(59), enc.h(2), 0, 0)
    sub:SetText(name .. '  ·  перетаскивайте предметы мышкой, I — закрыть')
    sub:SetFont('MKfont.14')
    sub:SetTextColor(Color(255, 255, 255, 130))
    sub:SizeToContentsY()
    local trunk = vgui.Create('ItemStoreContainer', right)
    trunk:Dock(TOP)
    trunk:DockMargin(enc.w(23), enc.h(14), 0, 0)
    trunk:SetContainerID(id)
end)
