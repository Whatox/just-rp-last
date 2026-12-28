-- "gamemodes\\darkrp\\gamemode\\modules\\rp_npcgps\\npcgps_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- файлы модуля грузятся по алфавиту (cl раньше sh), таблицу создаём здесь
rp.npcgps = rp.npcgps or {}
local G = rp.npcgps
local RNDX = include('autorun/client/rndx.lua')

local function S(v) return math.ceil(v * math.min(ScrW() / 1920, ScrH() / 1080)) end
local function fonts()
    for _, n in ipairs({14, 16, 22}) do
        surface.CreateFont('gps.F' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 500, extended = true, antialias = true})
        surface.CreateFont('gps.B' .. n, {font = 'Gilroy-Medium', size = S(n), weight = 800, extended = true, antialias = true})
    end
end
fonts()
hook.Add('OnScreenSizeChanged', 'npcgps.fonts', fonts)

local K = {bg = Color(24, 22, 23, 242), card = Color(34, 32, 33, 250), card2 = Color(44, 42, 43), field = Color(30, 29, 30),
    line = Color(255, 255, 255, 22), white = Color(255, 255, 255), dim = Color(255, 255, 255, 130), red = Color(171, 43, 42), green = Color(80, 190, 110)}
local function box(r, x, y, w, h, col) if RNDX then RNDX.Draw(r, x, y, w, h, col) else draw.RoundedBox(r, x, y, w, h, col) end end
local function ico(name, x, y, s, col) return FlatIcons and FlatIcons.Draw(name, x, y, s, col or K.white) end

local frame, data = nil, nil

local function mark(v)
    local mat = FlatIcons and FlatIcons.Mat(v.icon)
    AddGPSPos(v.pos, 180, v.name, mat or 'icon16/flag_green.png')
    chat.AddText(Color(0, 255, 128), '[GPS] ', color_white, 'Метка поставлена: ' .. v.name .. ' (' .. math.floor(LocalPlayer():GetPos():Distance(v.pos) / 100) .. ' м)')
    surface.PlaySound('buttons/blip1.wav')
end

local function build()
    if not IsValid(frame) or not data then return end
    local body = frame.body
    body:Clear()
    local q = string.lower(string.Trim(frame.search:GetValue() or ''))
    local cat = frame.cat
    local me = LocalPlayer():GetPos()
    local rows = {}
    for _, v in ipairs(data) do
        if (cat == 'Все' or v.cat == cat) and (q == '' or string.find(string.lower(v.name), q, 1, true)) then rows[#rows + 1] = v end
    end
    table.sort(rows, function(a, b) return me:DistToSqr(a.pos) < me:DistToSqr(b.pos) end)
    if #rows == 0 then
        local l = body:Add('DLabel') l:Dock(TOP) l:SetFont('gps.F16') l:SetTextColor(K.dim) l:SetText('Ничего не найдено.') l:SizeToContents()
        return
    end
    for _, v in ipairs(rows) do
        local b = body:Add('DButton')
        b:Dock(TOP) b:DockMargin(0, 0, S(8), S(6)) b:SetTall(S(50)) b:SetText('')
        b.Paint = function(s, w, h)
            s.lh = Lerp(FrameTime() * 12, s.lh or 0, s:IsHovered() and 1 or 0)
            box(S(8), 0, 0, w, h, Color(Lerp(s.lh, K.card.r, K.red.r), Lerp(s.lh, K.card.g, K.red.g), Lerp(s.lh, K.card.b, K.red.b)))
            if not ico(v.icon, S(14), h / 2 - S(11), S(22)) then ico('mappin', S(14), h / 2 - S(11), S(22)) end
            draw.SimpleText(v.name, 'gps.B16', S(50), h / 2 - S(8), K.white, 0, 1)
            draw.SimpleText(v.cat, 'gps.F14', S(50), h / 2 + S(10), K.dim, 0, 1)
            draw.SimpleText(math.floor(LocalPlayer():GetPos():Distance(v.pos) / 100) .. ' м', 'gps.B16', w - S(16), h / 2, K.white, 2, 1)
        end
        b.DoClick = function() mark(v) frame:Remove() end
    end
end

net.Receive('rp.npcgps', function()
    data = {}
    for _, p in ipairs(G.Places) do data[#data + 1] = {name = p[1], icon = 'mappin', cat = 'Места', pos = p[2]} end
    for i = 1, net.ReadUInt(8) do
        data[#data + 1] = {name = net.ReadString(), icon = net.ReadString(), cat = net.ReadString(), pos = net.ReadVector()}
    end
    build()
end)

function G.Open()
    if IsValid(frame) then frame:Remove() end
    local W, H = S(620), S(720)
    local f = vgui.Create('EditablePanel')
    frame = f
    f:SetSize(W, H) f:Center() f:MakePopup()
    f.cat = 'Все'
    f.OnKeyCodePressed = function(s, k) if k == KEY_ESCAPE then s:Remove() end end
    f.Paint = function(_, w, h)
        box(S(14), 0, 0, w, h, K.bg)
        local tx = S(24)
        if ico('mappin', S(22), S(22), S(30), K.red) then tx = S(62) end
        draw.SimpleText('GPS', 'gps.B22', tx, S(37), K.white, 0, 1)
        draw.SimpleText('Нажмите на место — на экране появится метка с расстоянием', 'gps.F14', tx + S(56), S(38), K.dim, 0, 1)
    end
    local x = f:Add('DButton')
    x:SetSize(S(32), S(32)) x:SetPos(W - S(52), S(21)) x:SetText('')
    x.Paint = function(s, w, h) box(S(8), 0, 0, w, h, s:IsHovered() and K.red or K.card2) draw.SimpleText('✕', 'gps.F16', w / 2, h / 2, K.white, 1, 1) end
    x.DoClick = function() f:Remove() end

    local se = f:Add('DTextEntry')
    f.search = se
    se:SetPos(S(24), S(72)) se:SetSize(W - S(48) - S(150), S(36)) se:SetFont('gps.F16') se:SetPlaceholderText('Поиск…')
    se:SetDrawLanguageID(false) se:SetUpdateOnType(true)
    se.Paint = function(s, w, h) box(S(8), 0, 0, w, h, K.field) s:DrawTextEntryText(K.white, K.red, K.white) if s:GetValue() == '' then draw.SimpleText('Поиск…', 'gps.F16', S(6), h / 2, K.dim, 0, 1) end end
    se.OnValueChange = function() build() end

    local clr = f:Add('DButton')
    clr:SetPos(W - S(24) - S(140), S(72)) clr:SetSize(S(140), S(36)) clr:SetText('')
    clr.Paint = function(s, w, h) box(S(8), 0, 0, w, h, s:IsHovered() and K.red or K.card2) draw.SimpleText('Убрать метки', 'gps.B14', w / 2, h / 2, K.white, 1, 1) end
    clr.DoClick = function() if ClearGPSPos then ClearGPSPos() end surface.PlaySound('buttons/button15.wav') end

    local cats = f:Add('DHorizontalScroller')
    cats:SetPos(S(24), S(118)) cats:SetSize(W - S(48), S(32)) cats:SetOverlap(-S(6))
    for _, c in ipairs({'Все', unpack(G.Order)}) do
        local b = vgui.Create('DButton', cats)
        surface.SetFont('gps.B14')
        b:SetSize(surface.GetTextSize(c) + S(28), S(32)) b:SetText('')
        b.Paint = function(s, w, h) box(S(8), 0, 0, w, h, f.cat == c and K.red or (s:IsHovered() and K.card2 or K.card)) draw.SimpleText(c, 'gps.B14', w / 2, h / 2, K.white, 1, 1) end
        b.DoClick = function() f.cat = c build() end
        cats:AddPanel(b)
    end

    local body = f:Add('DScrollPanel')
    f.body = body
    body:SetPos(S(24), S(162)) body:SetSize(W - S(40), H - S(180))
    local sb = body:GetVBar() sb:SetWide(S(4)) sb:SetHideButtons(true) sb.Paint = nil
    sb.btnGrip.Paint = function(_, w, h) box(S(2), 0, 0, w, h, K.dim) end
    local l = body:Add('DLabel') l:Dock(TOP) l:SetFont('gps.F16') l:SetTextColor(K.dim) l:SetText('Загрузка…') l:SizeToContents()

    net.Start('rp.npcgps') net.SendToServer()
    if data then build() end
end
