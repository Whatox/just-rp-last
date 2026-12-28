-- "gamemodes\\darkrp\\gamemode\\modules\\rp_tabbg\\tabbg_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Фон в TAB (клиент): рисование фона строки и меню из C-меню
rp.tabbg = rp.tabbg or {}           -- файл грузится раньше tabbg_sh
local T = rp.tabbg

-- картинки грузятся тем же загрузчиком, что и у голосового фона (кэш в data/rp_vbg)
function T.GetMaterial(url) return rp.voicebg and rp.voicebg.GetMaterial and rp.voicebg.GetMaterial(url) end

local gradR = Material('vgui/gradient-r')
-- нарисовать фон строки игрока: картинка «на всю ширину» с обрезкой по пропорциям + затемнение слева под ник
function T.DrawRow(pl, x, y, w, h, url)
    url = url or (IsValid(pl) and pl:GetNWString('rp_tabbg', '') or '')
    if url == '' then return false end
    local m = T.GetMaterial(url)
    if not m then return false end
    local iw, ih = m:Width(), m:Height()
    local u0, v0, u1, v1 = 0, 0, 1, 1
    if iw > 0 and ih > 0 then
        local want = w / h
        local have = iw / ih
        if have > want then local k = want / have u0, u1 = 0.5 - k / 2, 0.5 + k / 2
        else local k = have / want v0, v1 = 0.5 - k / 2, 0.5 + k / 2 end
    end
    surface.SetMaterial(m)
    -- картинка целиком, без затемняющих плашек поверх
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
    return true
end

function T.OpenMenu() net.Start('rp.tabbg.Act') net.WriteUInt(0, 3) net.SendToServer() end

net.Receive('rp.tabbg.Open', function()
    local paid = net.ReadBool()
    local url = net.ReadString()
    local funds = net.ReadUInt(32)
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(620)
    local f = U.frame('Фон в TAB', 'Картинка с imgur на фоне вашей строки в списке игроков (TAB)', W, s(paid and 470 or 420))

    -- превью строки TAB
    local prev = f:Add('DPanel')
    prev:SetPos(s(28), s(104))
    prev:SetSize(W - s(56), s(100))
    prev.Paint = function(_, w, h)
        U.RNDX.Draw(8, 0, 0, w, h, C.base)
        draw.SimpleText('Предпросмотр', 'MKfont.15', s(16), s(16), C.dim, 0, 1)
        local rx, ry, rw, rh = s(16), s(36), w - s(32), s(52)
        U.RNDX.Draw(8, rx, ry, rw, rh, Color(30, 30, 30))
        if not T.DrawRow(LocalPlayer(), rx, ry, rw, rh, url) and url ~= '' then
            draw.SimpleText('Загрузка картинки…', 'MKfont.14', rx + rw - s(12), ry + rh / 2, C.dim, 2, 1)
        end
        draw.SimpleText(LocalPlayer():Name(), 'MKfont.16', rx + s(60), ry + rh / 2, color_white, 0, 1)
        draw.SimpleText((LocalPlayer().GetJobName and LocalPlayer():GetJobName() or ''), 'MKfont.16', rx + rw * 0.5, ry + rh / 2, team.GetColor(LocalPlayer():Team()), 1, 1)
    end

    local y = s(216)
    if not paid then
        y = U.row(f, y, 'Цена разблокировки', T.Price .. ' донат-руб.', C.yellow)
        y = U.row(f, y, 'Ваш донат-баланс', funds .. ' руб.', funds >= T.Price and C.green or C.red)
        local b = U.button(f, 'Разблокировать за ' .. T.Price .. ' руб.', function() return funds >= T.Price end, function()
            net.Start('rp.tabbg.Act') net.WriteUInt(1, 3) net.SendToServer()
        end, C.red)
        b:SetPos(s(28), f:GetTall() - s(28) - s(50))
        b:SetSize(W - s(56), s(50))
        return
    end

    local e = U.entry(f, 'https://i.imgur.com/xxxxxxx.png')
    e:SetPos(s(28), y)
    e:SetSize(W - s(56), s(46))
    e:SetValue(url)
    f.PaintExtra = function()
        draw.SimpleText('Прямая ссылка на картинку (.png / .jpg). Лучше широкая — строка вытянута.', 'MKfont.14', s(28), y + s(62), C.dim, 0, 1)
    end
    local set = U.button(f, 'Сохранить фон', function() return rp.voicebg.Normalize(e:GetValue()) ~= nil end, function()
        net.Start('rp.tabbg.Act') net.WriteUInt(2, 3) net.WriteString(e:GetValue()) net.SendToServer()
    end, C.red)
    set:SetPos(s(28), f:GetTall() - s(28) - s(50) - s(60))
    set:SetSize(W - s(56), s(50))
    local clr = U.button(f, 'Убрать картинку', function() return url ~= '' end, function()
        net.Start('rp.tabbg.Act') net.WriteUInt(3, 3) net.SendToServer()
    end)
    clr:SetPos(s(28), f:GetTall() - s(28) - s(50))
    clr:SetSize(W - s(56), s(50))
    e.OnChange = function(self) url = rp.voicebg.Normalize(self:GetValue()) or '' end
end)