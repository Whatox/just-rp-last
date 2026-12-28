-- "gamemodes\\darkrp\\gamemode\\modules\\rp_carjack\\carjack_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.carjack = rp.carjack or {}
local J = rp.carjack
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 22, 28}) do
        surface.CreateFont('cj.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('cj.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'carjack.fonts', fonts)

local C = {bg = Color(24, 22, 23, 242), card = Color(34, 32, 33, 250), card2 = Color(44, 42, 43), line = Color(255, 255, 255, 22),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), green = Color(80, 190, 110), gold = Color(240, 190, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white) end
local function money(n) return rp.FormatMoney and rp.FormatMoney(n) or (n .. '₽') end

-- ===== мини-игра: бегунок ходит по шкале, нужно поймать его в зелёной зоне (ЛКМ / пробел) =====
local game
local function finish(ok)
    if not game then return end
    net.Start('carjack.Done') net.WriteEntity(game.veh) net.WriteBool(ok) net.SendToServer()
    surface.PlaySound(ok and 'doors/door_latch3.wav' or 'physics/metal/metal_box_break1.wav')
    if IsValid(game.panel) then game.panel:Remove() end
    game = nil
end

local function newZone(g)
    local size = math.max(0.08, 0.2 - (g.pin - 1) * 0.028)
    g.zone0 = math.Rand(0.08, 0.92 - size)
    g.zone1 = g.zone0 + size
    g.speed = 0.9 + (g.pin - 1) * 0.25
end

net.Receive('carjack.Start', function()
    local veh = net.ReadEntity()
    if game and IsValid(game.panel) then game.panel:Remove() end
    game = {veh = veh, pin = 1, miss = 0, start = RealTime(), phase = math.Rand(0, 6)}
    newZone(game)
    local p = vgui.Create('EditablePanel')
    game.panel = p
    local W, H = S(620), S(250)
    p:SetSize(W, H)
    p:Center()
    p:MakePopup()
    p:SetKeyboardInputEnabled(true)
    local function press()
        local g = game
        if not g then return end
        local pos = (math.sin(g.phase) + 1) / 2
        if pos >= g.zone0 and pos <= g.zone1 then
            surface.PlaySound('buttons/lever7.wav')
            g.pin = g.pin + 1
            if g.pin > J.Pins then return finish(true) end
            newZone(g)
        else
            surface.PlaySound('buttons/button10.wav')
            g.miss = g.miss + 1
            g.flash = RealTime()
            if g.miss >= J.Mistakes then return finish(false) end
        end
    end
    p.OnMousePressed = function(_, k) if k == MOUSE_LEFT then press() end end
    p.OnKeyCodePressed = function(_, k)
        if k == KEY_SPACE then press() elseif k == KEY_ESCAPE then finish(false) end
    end
    p.Think = function()
        local g = game
        if not g then return end
        g.phase = g.phase + FrameTime() * g.speed * 3
        if RealTime() - g.start > J.MaxTime or not IsValid(g.veh) or LocalPlayer():GetPos():DistToSqr(g.veh:GetPos()) > 240 ^ 2 or not LocalPlayer():Alive() then finish(false) end
    end
    p.Paint = function(_, w, h)
        local g = game
        if not g then return end
        if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h, nil, S(14), S(14), S(14), S(14)) end
        box(S(14), 0, 0, w, h, C.bg)
        outl(S(14), 0, 0, w, h, (g.flash and RealTime() - g.flash < 0.25) and C.red or C.line)
        local tx = S(28)
        if ico('carkey', S(24), S(22), S(30), C.gold) then tx = S(64) end
        draw.SimpleText('Взлом замка автомобиля', 'cj.B22', tx, S(37), C.white, 0, 1)
        local left = math.max(0, J.MaxTime - (RealTime() - g.start))
        draw.SimpleText(string.format('%d сек.', left), 'cj.F16', w - S(28), S(37), left < 8 and C.red or C.dim, 2, 1)
        -- штифты
        local pw, gap = S(40), S(12)
        local px = w / 2 - (J.Pins * pw + (J.Pins - 1) * gap) / 2
        for i = 1, J.Pins do
            local done = i < g.pin
            box(S(6), px + (i - 1) * (pw + gap), S(70), pw, S(46), done and C.green or (i == g.pin and C.gold or C.card2))
            if done then ico('lockopen', px + (i - 1) * (pw + gap) + S(10), S(83), S(20), C.white) end
        end
        -- шкала
        local bx, by, bw, bh = S(40), S(140), w - S(80), S(26)
        box(S(8), bx, by, bw, bh, C.card2)
        box(S(8), bx + bw * g.zone0, by, bw * (g.zone1 - g.zone0), bh, C.green)
        local pos = (math.sin(g.phase) + 1) / 2
        box(S(3), bx + bw * pos - S(3), by - S(8), S(6), bh + S(16), C.white)
        draw.SimpleText('ЛКМ или ПРОБЕЛ — когда бегунок в зелёной зоне   ·   промахов: ' .. g.miss .. ' / ' .. J.Mistakes, 'cj.F14', w / 2, S(200), C.dim, 1, 1)
        draw.SimpleText('Esc — бросить', 'cj.F14', w / 2, S(224), Color(255, 255, 255, 70), 1, 1)
    end
end)

-- ===== меню скупщика авто =====
local frame
net.Receive('carjack.Menu', function()
    local npc, hasCar, sum, cd = net.ReadEntity(), net.ReadBool(), net.ReadUInt(32), net.ReadFloat()
    if IsValid(frame) then frame:Remove() end
    local f = vgui.Create('EditablePanel')
    frame = f
    local W, H = S(560), S(330)
    f:SetSize(W, H)
    f:Center()
    f:MakePopup()
    local crim = J.IsCrim(LocalPlayer())
    local hasPick = LocalPlayer():HasWeapon('weapon_carpick')
    local cdEnd = CurTime() + cd
    f.Think = function(self)
        if not IsValid(npc) or LocalPlayer():GetPos():DistToSqr(npc:GetPos()) > 260 ^ 2 then self:Remove() end
    end
    f.OnKeyCodePressed = function(self, k) if k == KEY_ESCAPE then self:Remove() end end
    f.Paint = function(_, w, h)
        if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h, nil, S(14), S(14), S(14), S(14)) end
        box(S(14), 0, 0, w, h, C.bg)
        outl(S(14), 0, 0, w, h, C.line)
        local tx = S(28)
        if ico('carkey', S(24), S(22), S(30), C.gold) then tx = S(64) end
        draw.SimpleText('Скупщик авто', 'cj.B22', tx, S(37), C.white, 0, 1)
        local y = S(84)
        local function line(icon, text, col)
            ico(icon, S(28), y - S(9), S(18), col or C.dim)
            draw.SimpleText(text, 'cj.F16', S(56), y, col or C.dim, 0, 1)
            y = y + S(30)
        end
        if not crim then line('lock', 'Работаю только с криминалом.', C.red) end
        line('carkey', 'Автоотмычка: ' .. (hasPick and 'есть' or 'нет — ' .. money(J.PickPrice)), hasPick and C.green or C.dim)
        if hasCar then line('steering', 'Угнанная машина рядом — дам за неё ' .. money(sum), C.green)
        else line('steering', 'Пригони угнанную машину ко мне. Свою не приму.') end
        local left = cdEnd - CurTime()
        if left > 0 then line('clock', string.format('Следующую машину приму через %d:%02d', left / 60, left % 60), C.gold) end
    end
    local function btn(text, x, wdt, col, act, dis)
        local b = f:Add('DButton')
        b:SetText('')
        b:SetPos(x, H - S(76))
        b:SetSize(wdt, S(50))
        b.Paint = function(self, w, h)
            self.lh = Lerp(FrameTime() * 10, self.lh or 0, (self:IsHovered() and not dis) and 1 or 0)
            box(S(8), 0, 0, w, h, dis and C.card2 or Color(math.min(255, col.r + 30 * self.lh), col.g + 12 * self.lh, col.b + 12 * self.lh))
            draw.SimpleText(text, 'cj.B16', w / 2, h / 2, dis and C.dim or C.white, 1, 1)
        end
        b.DoClick = function()
            if dis then return end
            surface.PlaySound('ui/buttonclick.wav')
            net.Start('carjack.Act') net.WriteUInt(act, 2) net.SendToServer()
            f:Remove()
        end
    end
    local x = f:Add('DButton')
    x:SetSize(S(32), S(32))
    x:SetPos(W - S(52), S(21))
    x:SetText('')
    x.Paint = function(self, w, h)
        box(S(8), 0, 0, w, h, self:IsHovered() and C.red or C.card2)
        draw.SimpleText('✕', 'cj.F16', w / 2, h / 2, C.white, 1, 1)
    end
    x.DoClick = function() surface.PlaySound('ui/buttonclickrelease.wav') f:Remove() end

    local half = (W - S(56) - S(12)) / 2
    btn(hasPick and 'Отмычка уже есть' or ('Купить отмычку — ' .. money(J.PickPrice)), S(28), half, C.card2, 1, not crim or hasPick)
    btn(hasCar and ('Сдать машину — ' .. money(sum)) or 'Нет машины', S(28) + half + S(12), half, C.red, 2, not crim or not hasCar or not hasPick or cd > 0)
end)
