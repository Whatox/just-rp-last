-- "gamemodes\\darkrp\\gamemode\\modules\\rp_jewelry\\jewelry_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Ограбление ювелирного (клиент): меню скупщика и HUD добычи
rp.jewelry = rp.jewelry or {}
local J = rp.jewelry

net.Receive('rp.jewelry.Fence', function()
    local counts = net.ReadTable() or {}
    local hasHammer = net.ReadBool()
    local hasBag = net.ReadBool()
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(600)

    local total, n = 0, 0
    for id, c in pairs(counts) do
        local it = J.Items[id]
        if it then total = total + it.price * c n = n + c end
    end

    local f = U.frame('Скупщик краденого', 'Покупает украшения, продаёт инструмент. С властями не работает.', W, s(200) + #J.Items * s(82) + s(190))
    local y = s(100)
    for id, it in ipairs(J.Items) do
        local row = f:Add('DPanel')
        row:SetPos(s(28), y)
        row:SetSize(W - s(56), s(72))
        row.Paint = function(_, w, h)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            U.RNDX.Draw(6, s(8), s(6), s(64), h - s(12), C.dark)
            draw.SimpleText(it.name, 'MKfont.18', s(86), h / 2 - s(11), color_white, 0, 1)
            draw.SimpleText('Цена: ' .. U.money(it.price), 'MKfont.15', s(86), h / 2 + s(11), C.dim, 0, 1)
            local c = counts[id] or 0
            draw.SimpleText(c > 0 and ('× ' .. c) or 'нет', 'MKfont.20', w - s(18), h / 2, c > 0 and C.green or C.dim, 2, 1)
        end
        local mp = vgui.Create('DModelPanel', row)
        mp:SetPos(s(8), s(6))
        mp:SetSize(s(64), s(60))
        mp:SetMouseInputEnabled(false)
        mp:SetModel(it.model)
        if IsValid(mp.Entity) then
            local mn, mx = mp.Entity:GetRenderBounds()
            local size = math.max(mn:Distance(mx), 1)
            mp:SetFOV(40)
            mp:SetCamPos(Vector(size * 0.9, size * 0.9, size * 0.6))
            mp:SetLookAt((mn + mx) / 2)
        end
        mp.LayoutEntity = function(_, e) e:SetAngles(Angle(0, (RealTime() * 45) % 360, 0)) end
        y = y + s(82)
    end
    y = U.row(f, y + s(4), 'В рюкзаке', hasBag and (n .. ' / ' .. J.Capacity .. ' — ' .. U.money(total)) or 'нет рюкзака', hasBag and (total > 0 and C.green or nil) or C.red)
    local sell = U.button(f, 'Продать всё за ' .. U.money(total), function() return n > 0 end, function()
        net.Start('rp.jewelry.Act') net.WriteUInt(1, 3) net.SendToServer()
        U.close()
    end, C.red)
    sell:SetPos(s(28), f:GetTall() - s(28) - s(50) - s(120))
    sell:SetSize(W - s(56), s(50))

    local half = (W - s(56) - s(10)) / 2
    local crim = J.IsCrim(LocalPlayer())
    local bag = U.button(f, not crim and 'Рюкзак — только криминалу' or (hasBag and 'Рюкзак уже есть' or ('Рюкзак — ' .. U.money(J.BagPrice))), function() return crim and not hasBag end, function()
        net.Start('rp.jewelry.Act') net.WriteUInt(3, 3) net.SendToServer()
        U.close()
    end)
    bag:SetPos(s(28), f:GetTall() - s(28) - s(50) - s(60))
    bag:SetSize(half, s(50))

    local buy = U.button(f, not crim and 'Молоток — только криминалу' or (hasHammer and 'Молоток уже есть' or ('Молоток — ' .. U.money(J.HammerPrice))), function() return crim and not hasHammer end, function()
        net.Start('rp.jewelry.Act') net.WriteUInt(2, 3) net.SendToServer()
        U.close()
    end)
    buy:SetPos(s(28) + half + s(10), f:GetTall() - s(28) - s(50) - s(60))
    buy:SetSize(half, s(50))

    f.PaintExtra = function(_, w, h)
        draw.SimpleText('Без рюкзака украшения не взять. Рюкзак пропадает при продаже и при смерти.', 'MKfont.14', w / 2, h - s(28) - s(25), C.dim, 1, 1)
    end
end)

-- рюкзак на спине у игроков, которые его купили
local bags = {}
hook.Add('PostPlayerDraw', 'rp.jewelry.Backpack', function(pl)
    if not J.HasBag(pl) or not pl:Alive() then
        if IsValid(bags[pl]) then bags[pl]:Remove() bags[pl] = nil end
        return
    end
    local m = bags[pl]
    if not IsValid(m) then
        m = ClientsideModel(J.BagModel, RENDERGROUP_OPAQUE)
        if not IsValid(m) then return end
        m:SetNoDraw(true)
        bags[pl] = m
    end
    local bone = pl:LookupBone('ValveBiped.Bip01_Neck1')
    if not bone then return end
    local bp, ba = pl:GetBonePosition(bone)
    if not bp then return end
    local pos, ang = LocalToWorld(Vector(-10.5, 0, 0), Angle(0, 120, 90), bp, ba)
    m:SetPos(pos)
    m:SetAngles(ang)
    m:SetupBones()
    m:DrawModel()
end)
timer.Create('rp.jewelry.BackpackGC', 5, 0, function()
    for pl, m in pairs(bags) do
        if not IsValid(pl) or not J.HasBag(pl) then
            if IsValid(m) then m:Remove() end
            bags[pl] = nil
        end
    end
end)

hook.Add('HUDPaint', 'rp.jewelry.Bag', function()
    local U = rp.cui
    if not U then return end
    local lp = LocalPlayer()
    local n = lp:GetNWInt('rp_jewels', 0)
    if n <= 0 then return end
    local s = U.s

    do
        local t = 'Украшения: ' .. n .. '/' .. J.Capacity .. '  ·  ' .. U.money(lp:GetNWInt('rp_jewels_val', 0))
        surface.SetFont('MKfont.18')
        local w = surface.GetTextSize(t) + s(32)
        local x, y = ScrW() / 2 - w / 2, ScrH() * 0.72 - s(52)
        U.RNDX.Draw(8, x, y, w, s(40), Color(16, 16, 16, 215))
        U.RNDX.Draw(2, x, y + s(10), s(3), s(20), U.col.red)
        draw.SimpleText(t, 'MKfont.18', ScrW() / 2, y + s(20), color_white, 1, 1)
    end
end)
