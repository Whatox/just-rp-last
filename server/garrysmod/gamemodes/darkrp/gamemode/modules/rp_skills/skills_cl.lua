-- "gamemodes\\darkrp\\gamemode\\modules\\rp_skills\\skills_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Навыки персонажа (клиент): меню из C-меню
rp.skills = rp.skills or {}
local S = rp.skills

local function effect(v, lvl)
    if v.id == 'hp' then return '+' .. lvl * v.step .. ' HP' end
    if v.id == 'armor' then return '+' .. lvl * v.step .. ' брони' end
    return '+' .. string.format('%g', lvl * v.step * 100) .. '%'
end

function S.OpenMenu()
    local U = rp.cui
    local s, C = U.s, U.col
    local W = s(720)
    local rowH = s(104)
    local f = U.frame('Навыки', 'Улучшения действуют на всех профессиях и сохраняются навсегда', W, s(110) + #S.List * (rowH + s(10)) + s(18))
    local y = s(100)
    for _, v in ipairs(S.List) do
        local row = f:Add('DPanel')
        row:SetPos(s(28), y)
        row:SetSize(W - s(56), rowH)
        row.Paint = function(_, w, h)
            local lvl = S.Level(LocalPlayer(), v.id)
            U.RNDX.Draw(8, 0, 0, w, h, C.base)
            U.RNDX.Draw(2, 0, s(16), s(3), h - s(32), C.red)
            draw.SimpleText(v.name, 'MKfont.20', s(20), s(22), color_white, 0, 1)
            draw.SimpleText(v.desc, 'MKfont.15', s(20), s(46), C.dim, 0, 1)
            draw.SimpleText('Сейчас: ' .. effect(v, lvl), 'MKfont.15', s(20) + s(260), s(22), C.green, 0, 1)
            -- сегменты уровней
            local bw = w - s(40) - s(190)
            local seg = bw / v.max
            for i = 1, v.max do
                U.RNDX.Draw(3, s(20) + (i - 1) * seg, s(70), seg - s(3), s(12), i <= lvl and C.red or Color(255, 255, 255, 18))
            end
            draw.SimpleText(lvl .. ' / ' .. v.max, 'MKfont.16', s(20) + bw + s(10), s(76), C.dim, 0, 1)
        end
        local b = U.button(row, function()
            local lvl = S.Level(LocalPlayer(), v.id)
            return lvl >= v.max and 'Максимум' or U.money(v.price)
        end, function() return S.Level(LocalPlayer(), v.id) < v.max end, function()
            net.Start('rp.skills.Buy') net.WriteString(v.id) net.SendToServer()
        end, C.red)
        b:SetSize(s(170), s(44))
        b:SetPos(row:GetWide() - s(186), s(14))
        y = y + rowH + s(10)
    end
end
