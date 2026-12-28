-- "gamemodes\\darkrp\\gamemode\\modules\\rp_armory\\armory_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Склад гос. вооружения (клиент): GPS-метка к ближайшему складу после спавна госслужащего.
-- Метка сама пропадает, когда игрок подходит к складу (так работает GPS сервера).
rp.armory = rp.armory or {}

net.Receive('rp.armory.GPS', function()
    local pos = net.ReadVector()
    if AddGPSPos then AddGPSPos(pos, 300, 'Склад гос. вооружения', 'icon16/gun.png') end
    notification.AddLegacy('Получите оружие на складе гос. вооружения — метка на карте', 0, 6)
end)

-- плашка украденных материалов (как у украшений) + таймер ограбления
hook.Add('HUDPaint', 'rp.armory.Loot', function()
    local U, A = rp.cui, rp.armory
    if not U or not A or not A.RobMax then return end
    local lp = LocalPlayer()
    local n = lp:GetNWInt('rp_armory_loot', 0)
    local robbing = A.RobActive() and A.IsCrim(lp)
    if n <= 0 and not robbing then return end
    local s = U.s
    local t = 'Материалы склада: ' .. n .. '/' .. A.RobMax .. '  ·  ' .. U.money(A.LootPrice(n))
    if robbing then
        local left = math.max(0, GetGlobalFloat('rp_armory_rob_end', 0) - CurTime())
        t = t .. '  ·  ограбление ' .. string.format('%d:%02d', math.floor(left / 60), math.floor(left % 60))
    end
    surface.SetFont('MKfont.18')
    local w = surface.GetTextSize(t) + s(32)
    local x, y = ScrW() / 2 - w / 2, ScrH() * 0.72 - s(100)
    U.RNDX.Draw(8, x, y, w, s(40), Color(16, 16, 16, 215))
    U.RNDX.Draw(2, x, y + s(10), s(3), s(20), U.col.red)
    draw.SimpleText(t, 'MKfont.18', ScrW() / 2, y + s(20), color_white, 1, 1)
end)

-- меню скупщика материалов с гос. склада
net.Receive('rp.armory.Fence', function()
    local loot = net.ReadUInt(12)
    local A = rp.armory
    local val = A.LootPrice(loot)
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(560)
    local per = A.WeaponPer or 100
    local guns = math.floor(loot / per)
    local rest = loot - guns * per
    local f = U.frame('Скупщик материалов', loot > 0 and 'Выберите: деньги или случайное оружие (' .. per .. ' мат. = 1 ствол).' or 'Покупает материалы, вынесенные с гос. склада.', W, s(100) + s(150) + s(90))
    local y = s(100)
    y = U.row(f, y, 'Материалы при себе', loot > 0 and (loot .. ' шт.') or 'нет', loot > 0 and C.green or nil)
    y = U.row(f, y, 'Деньгами', U.money(val), val > 0 and C.green or nil)
    y = U.row(f, y, 'Оружием', guns > 0 and (guns .. ' шт.' .. (rest > 0 and (' + ' .. U.money(A.LootPrice(rest)) .. ' за остаток') or '')) or ('нужно от ' .. per .. ' мат.'), guns > 0 and C.green or nil)
    local function pick(choice)
        net.Start('rp.armory.FenceSell') net.WriteUInt(choice, 2) net.SendToServer()
        U.close()
    end
    if loot <= 0 then
        local b = U.button(f, 'Нечего продавать', function() return false end, function() end)
        b:SetPos(s(28), f:GetTall() - s(28) - s(50))
        b:SetSize(W - s(56), s(50))
        return
    end
    -- выбор обязателен: закрыть окно без выбора нельзя
    if IsValid(f.CloseBtn) then f.CloseBtn:Remove() end
    f.OnKeyCodePressed = function() end
    local half = (W - s(56) - s(10)) / 2
    local money = U.button(f, 'Взять деньги', nil, function() pick(1) end, C.red)
    money:SetPos(s(28), f:GetTall() - s(28) - s(50))
    money:SetSize(half, s(50))
    local gun = U.button(f, 'Случайное оружие', function() return guns > 0 end, function() pick(2) end, C.red)
    gun:SetPos(s(28) + half + s(10), f:GetTall() - s(28) - s(50))
    gun:SetSize(half, s(50))
end)