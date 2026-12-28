-- "gamemodes\\darkrp\\gamemode\\modules\\rp_govrate\\govrate_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.govrate = rp.govrate or {}
local G = rp.govrate
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 18, 22, 28}) do
        surface.CreateFont('gr.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('gr.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'govrate.fonts', fonts)

local C = {bg = Color(24, 22, 23, 242), card = Color(34, 32, 33, 250), card2 = Color(44, 42, 43), line = Color(255, 255, 255, 22),
    white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), green = Color(80, 190, 110), gold = Color(245, 195, 70)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function outl(r, x, y, w, h, col) if RNDX then RNDX.DrawOutlined(r, x, y, w, h, col, 1) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or C.white) end
local function mmss(t) t = math.max(0, math.ceil(t)) return string.format('%d:%02d', t / 60, t % 60) end

local frame
function G.Open()
    if not G.CanRate(LocalPlayer()) then return end
    if IsValid(frame) then frame:Remove() end
    local f = vgui.Create('EditablePanel')
    frame = f
    local W, H = S(900), S(430)
    f:SetSize(W, H)
    f:Center()
    f:MakePopup()
    f.OnKeyCodePressed = function(self, k) if k == KEY_ESCAPE then self:Remove() end end
    f.Paint = function(_, w, h)
        if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h, nil, S(14), S(14), S(14), S(14)) end
        box(S(14), 0, 0, w, h, C.bg)
        outl(S(14), 0, 0, w, h, C.line)
        local tx = S(28)
        if ico('sheriff', S(24), S(22), S(32), C.gold) then tx = S(66) end
        draw.SimpleText('Оценка госорганов', 'gr.B22', tx, S(38), C.white, 0, 1)
        draw.SimpleText('5★ — зарплата ×2 на час · 4★ — премия 10 000 ₽ · 3★ — без изменений · 2★ — −10% · 1★ — −50% (на час)', 'gr.F14', S(28), S(72), C.dim, 0, 1)
        draw.SimpleText('Каждую службу можно оценить раз в 30 минут. Оценка видна всему городу.', 'gr.F14', S(28), H - S(24), C.dim, 0, 1)
    end
    local close = f:Add('DButton')
    close:SetSize(S(32), S(32))
    close:SetPos(W - S(52), S(22))
    close:SetText('')
    close.Paint = function(self, w, h)
        box(S(8), 0, 0, w, h, self:IsHovered() and C.red or C.card2)
        draw.SimpleText('✕', 'gr.F16', w / 2, h / 2, C.white, 1, 1)
    end
    close.DoClick = function() f:Remove() end

    local cw, gap = (W - S(56) - S(24)) / 3, S(12)
    for i, fac in ipairs(G.Factions) do
        local card = f:Add('Panel')
        card:SetPos(S(28) + (i - 1) * (cw + gap), S(96))
        card:SetSize(cw, S(280))
        local sel = 0
        card.Paint = function(_, w, h)
            box(S(12), 0, 0, w, h, C.card)
            ico(fac.icon, S(18), S(18), S(30), C.white)
            draw.SimpleText(fac.name, 'gr.B18', S(58), S(33), C.white, 0, 1)
            local stars, untilT, nextAt = G.State(i)
            local e = G.Effects[stars]
            local y = S(70)
            if stars > 0 and e then
                draw.SimpleText('Последняя оценка: ' .. string.rep('★', stars) .. string.rep('☆', 5 - stars), 'gr.F14', S(18), y, C.gold, 0, 1)
                y = y + S(22)
                local active = e.mult and CurTime() < untilT
                draw.SimpleText(active and (e.text:gsub(' на час', '') .. ' ещё ' .. mmss(untilT - CurTime())) or e.text, 'gr.F14', S(18), y, active and (e.mult > 1 and C.green or C.red) or C.dim, 0, 1)
            else
                draw.SimpleText('Ещё не оценивалась', 'gr.F14', S(18), y, C.dim, 0, 1)
            end
            local left = nextAt - CurTime()
            if left > 0 then draw.SimpleText('Следующая оценка через ' .. mmss(left), 'gr.F14', S(18), S(124), C.dim, 0, 1) end
            -- звёзды
            local ss, sg = S(38), S(8)
            local sx = w / 2 - (5 * ss + 4 * sg) / 2
            local hov = 0
            local cx, cy = card:CursorPos()
            for k = 1, 5 do
                local x = sx + (k - 1) * (ss + sg)
                if cx >= x and cx <= x + ss and cy >= S(150) and cy <= S(150) + ss then hov = k end
            end
            local show = hov > 0 and hov or sel
            for k = 1, 5 do
                local x = sx + (k - 1) * (ss + sg)
                if not ico('staricon', x, S(150), ss, k <= show and C.gold or C.card2) then
                    draw.SimpleText('★', 'gr.B28', x + ss / 2, S(150) + ss / 2, k <= show and C.gold or C.card2, 1, 1)
                end
            end
            if show > 0 then draw.SimpleText(G.Effects[show].text, 'gr.F14', w / 2, S(204), C.dim, 1, 1) end
            card.hovStar = hov
        end
        card.OnMousePressed = function(self, k)
            if k == MOUSE_LEFT and (self.hovStar or 0) > 0 then sel = self.hovStar surface.PlaySound('buttons/lightswitch2.wav') end
        end
        local b = card:Add('DButton')
        b:SetText('')
        b:SetPos(S(18), S(226))
        b:SetSize(cw - S(36), S(40))
        b.Paint = function(self, w, h)
            local _, _, nextAt = G.State(i)
            local dis = sel == 0 or CurTime() < nextAt
            box(S(8), 0, 0, w, h, dis and C.card2 or (self:IsHovered() and Color(205, 55, 54) or C.red))
            draw.SimpleText(CurTime() < nextAt and 'Пока нельзя' or (sel == 0 and 'Выберите оценку' or ('Оценить на ' .. sel .. '★')), 'gr.B16', w / 2, h / 2, dis and C.dim or C.white, 1, 1)
        end
        b.DoClick = function()
            local _, _, nextAt = G.State(i)
            if sel == 0 or CurTime() < nextAt then return end
            surface.PlaySound('ui/buttonclick.wav')
            net.Start('govrate.Rate') net.WriteUInt(i, 3) net.WriteUInt(sel, 3) net.SendToServer()
            sel = 0
        end
    end
end

concommand.Add('rp_govrate', function() G.Open() end)
