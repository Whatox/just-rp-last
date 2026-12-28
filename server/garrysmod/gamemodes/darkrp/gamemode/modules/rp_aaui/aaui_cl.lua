-- "gamemodes\\darkrp\\gamemode\\modules\\rp_aaui\\aaui_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Общие элементы интерфейса в стиле сервера (F4 / Озон): окна, кнопки, строки, поля, прогресс
rp.cui = rp.cui or {}
local U = rp.cui

local RNDX = include('autorun/client/rndx.lua')
U.RNDX = RNDX
local drawbox, drawoutline = RNDX.Draw, RNDX.DrawOutlined

function U.s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end
local s = U.s
function U.LerpCol(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a, b.a)) end
function U.money(n) return rp.FormatMoney(math.floor(n or 0)) end
function U.time(sec)
    sec = math.max(0, math.floor(sec or 0))
    if sec >= 3600 then return string.format('%d:%02d:%02d', math.floor(sec / 3600), math.floor(sec % 3600 / 60), sec % 60) end
    return string.format('%02d:%02d', math.floor(sec / 60), sec % 60)
end

U.col = {
    accent = Color(171, 43, 42),
    red = Color(215, 45, 40),
    base = Color(16, 16, 16, 204),
    dark = Color(24, 22, 23),
    dim = Color(255, 255, 255, 128),
    green = Color(134, 205, 72),
    yellow = Color(255, 200, 80),
    white = Color(255, 255, 255),
}
local C = U.col

function U.button(parent, text, enabled, onClick, col, font)
    enabled = enabled or function() return true end
    local b = parent:Add('DButton')
    b:SetText('')
    b.Paint = function(self, w, h)
        local on = enabled()
        local t = isfunction(text) and text() or text
        self.lerp = math.Clamp((self.lerp or 0) + ((self:IsHovered() and on) and FrameTime() * 6 or -FrameTime() * 6), 0, 1)
        drawbox(8, 0, 0, w, h, on and C.base or Color(16, 16, 16, 100))
        RNDX.DrawOutlinedGradient(8, 0, 0, w, h, Color(255, 255, 255, 26), 1)
        if self.lerp > 0.01 then
            drawbox(8, 0, 0, w, h, ColorAlpha(col or C.accent, 255 * self.lerp))
            drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 50 * self.lerp), 1)
        end
        draw.SimpleText(t, font or 'MKfont.18', w / 2, h / 2, on and U.LerpCol(self.lerp, C.dim, color_white) or Color(255, 255, 255, 50), 1, 1)
    end
    b.DoClick = function()
        if not enabled() then return end
        surface.PlaySound('ui/buttonclickrelease.wav')
        onClick()
    end
    return b
end

local fr
function U.close() if IsValid(fr) then fr:Remove() end end
function U.frame(title, sub, w, h)
    if IsValid(fr) then fr:Remove() end
    fr = vgui.Create('EditablePanel')
    fr:SetSize(w, h)
    fr:Center()
    fr:MakePopup()
    fr:SetAlpha(0)
    fr:AlphaTo(255, 0.2)
    fr.Paint = function(self, pw, ph)
        RNDX.DrawBlur(0, 0, pw, ph, nil, s(12), s(12), s(12), s(12))
        drawbox(12, 0, 0, pw, ph, Color(16, 16, 16, 235))
        drawoutline(12, 0, 0, pw, ph, Color(255, 255, 255, 50), 1)
        drawbox(4, s(28), s(22), s(6), s(30), C.red)
        draw.SimpleText(title, 'MKfont.26', s(44), s(36), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        drawbox(0, s(28), s(62), pw - s(56), 1, Color(217, 217, 217, 12))
        if sub then draw.SimpleText(isfunction(sub) and sub() or sub, 'MKfont.14', s(28), s(80), C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
        if self.PaintExtra then self:PaintExtra(pw, ph) end
    end
    fr.OnKeyCodePressed = function(self, key)
        if key == KEY_ESCAPE then self:Remove() gui.HideGameUI() end
    end
    local close = U.button(fr, 'Закрыть', nil, function() fr:Remove() end)
    close:SetSize(s(110), s(36))
    close:SetPos(w - s(28) - s(110), s(18))
    fr.CloseBtn = close
    return fr
end

function U.row(parent, y, label, value, col)
    local p = parent:Add('DPanel')
    p:SetPos(s(28), y)
    p:SetSize(parent:GetWide() - s(56), s(44))
    p.Paint = function(_, w, h)
        drawbox(8, 0, 0, w, h, C.base)
        draw.SimpleText(label, 'MKfont.16', s(16), h / 2, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        local v = isfunction(value) and value() or value
        local c = isfunction(col) and col() or col
        draw.SimpleText(v, 'MKfont.18', w - s(16), h / 2, c or color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    return y + s(50)
end

function U.entry(parent, placeholder, numeric)
    local e = parent:Add('DTextEntry')
    e:SetFont('MKfont.18')
    e:SetNumeric(numeric and true or false)
    e:SetTextInset(s(14), 0)
    e.Paint = function(self, w, h)
        drawbox(8, 0, 0, w, h, C.dark)
        drawoutline(8, 0, 0, w, h, self:HasFocus() and C.red or Color(255, 255, 255, 30), 1)
        if self:GetValue() == '' then draw.SimpleText(placeholder or '', 'MKfont.16', s(14), h / 2, C.dim, 0, 1) end
        self:DrawTextEntryText(color_white, C.red, color_white)
    end
    return e
end

-- полоса прогресса по центру экрана (взлом, кража и т.п.)
function U.progress(title, frac, sub)
    local w, h = s(420), s(64)
    local x, y = ScrW() / 2 - w / 2, ScrH() * 0.72
    drawbox(10, x, y, w, h, Color(16, 16, 16, 215))
    drawoutline(10, x, y, w, h, Color(255, 255, 255, 40), 1)
    draw.SimpleText(title, 'MKfont.18', x + s(16), y + s(18), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    if sub then draw.SimpleText(sub, 'MKfont.16', x + w - s(16), y + s(18), C.dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER) end
    drawbox(4, x + s(16), y + s(38), w - s(32), s(10), Color(255, 255, 255, 18))
    drawbox(4, x + s(16), y + s(38), (w - s(32)) * math.Clamp(frac, 0, 1), s(10), C.red)
end

-- табличка над энтити (как у NPC сервера)
local mat_logo = Material('cloud/hud/logo_cloud.png', 'noclamp smooth')
local mat_head = Material('cloud/other/over.png', 'noclamp smooth')
local color_line = Color(100, 100, 100, 150)
-- ширина плашки подстраивается под текст (раньше была картинкой фиксированной ширины и текст вылезал за рамку)
local plateBg, plateLine = Color(22, 22, 24, 220), Color(255, 255, 255, 28)
function U.overhead(ent, height, title, sub)
    local lp = LocalPlayer()
    if lp:GetPos():DistToSqr(ent:GetPos()) >= 250000 then return end
    return U.overheadPos(ent:GetPos() + Vector(0, 0, height), title, sub)
end

-- то же, но по точке в мире (для NPC, которые сами считают позицию)
function U.overheadPos(pos, title, sub, subCol)
    local lp = LocalPlayer()
    sub = sub or 'Нажми "E", чтобы взаимодействовать'
    surface.SetFont('MSB_36')
    local tw1 = surface.GetTextSize(title or '')
    surface.SetFont('MSB_28')
    local tw2 = surface.GetTextSize(sub)
    local pad, logoW, logoH = 26, 232, 58
    local W = pad + logoW + 18 + 2 + 20 + math.max(tw1, tw2) + pad + 6
    local H = 112
    local x0, y0 = -W / 2, -78
    cam.Start3D2D(pos, Angle(0, lp:EyeAngles().y - 90, 90), 0.1)
        RNDX.Draw(12, x0, y0, W, H, plateBg)
        RNDX.DrawOutlined(12, x0, y0, W, H, plateLine, 2)
        -- уголок-указатель снизу по центру
        draw.NoTexture()
        surface.SetDrawColor(plateBg)
        surface.DrawPoly({{x = -16, y = y0 + H}, {x = 16, y = y0 + H}, {x = 0, y = y0 + H + 16}})
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mat_logo)
        surface.DrawTexturedRect(x0 + pad, y0 + (H - logoH) / 2, logoW, logoH)
        local lx = x0 + pad + logoW + 18
        surface.SetDrawColor(color_line)
        surface.DrawRect(lx, y0 + H / 2 - 10, 2, 20)
        draw.SimpleText(title or '', 'MSB_36', lx + 20, y0 + 16, color_white, TEXT_ALIGN_LEFT)
        draw.SimpleText(sub, 'MSB_28', lx + 20, y0 + 56, subCol or Color(180, 180, 180), TEXT_ALIGN_LEFT)
    cam.End3D2D()
end
-- уведомление + GPS-метка (оповещения полиции и т.п.)
net.Receive('rp.cui.Alert', function()
    local text = net.ReadString()
    local has = net.ReadBool()
    local pos = has and net.ReadVector()
    local label = has and net.ReadString()
    if net.ReadBool() then chat.AddText(C.red, '[Тревога] ', color_white, text) end
    notification.AddLegacy(text, 1, 8)
    surface.PlaySound('buttons/button17.wav')
    if pos and AddGPSPos then AddGPSPos(pos, 120, label) end
end)
