--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_laws.lua <
    > Callstack:  <
]]

if IsValid(_G.LAWS_PANEL) then _G.LAWS_PANEL:Remove() end
if IsValid(_G.PROMO1_PANEL) then _G.PROMO1_PANEL:Remove() end
if IsValid(_G.PROMO2_PANEL) then _G.PROMO2_PANEL:Remove() end
_G.LAWS_PANEL = nil
_G.PROMO1_PANEL = nil
_G.PROMO2_PANEL = nil
hook.Remove('HUDPaint', 'laws_hud_bonus')
hook.Remove('InitPostEntity', 'drawlawshuds')
hook.Remove('Think', 'ManagePromoVisibility')
if net.Receivers and net.Receivers['addLaws'] then net.Receivers['addLaws'] = nil end
if net.Receivers and net.Receivers['eui.bonus:Time'] then net.Receivers['eui.bonus:Time'] = nil end
cvar.Register'enable_promos':SetDefault(true, false):AddMetadata('Catagory', 'Худ'):AddMetadata('Menu', 'Включить промо плашки')
local function ss(w)
    return w * (ScrW() / 1920)
end

local function a(b)
    local c, d = ScrW(), ScrH()
    return math.Round(b * math.min(c, d) / 1080)
end

local RNDX = (function()
    local ok, m = pcall(include, "autorun/client/rndx.lua")
    if ok then return m end
    return nil
end)()

surface.CreateFont("lFont3", {
    font = "Gilroy-Medium",
    size = a(14),
    antialias = true,
    extended = true,
    weight = 350
})

surface.CreateFont("lFont", {
    font = "Gilroy-Medium",
    size = a(22),
    antialias = true,
    extended = true,
    weight = 350
})

surface.CreateFont("lFont2", {
    font = "Gilroy-Medium",
    size = a(19),
    antialias = true,
    extended = true,
    weight = 350
})

-- шрифты худа (те же размеры, что в cl_hud_glorious — на случай другого порядка загрузки)
local function gk(v) return math.Round(v * math.Clamp(ScrH() / 1080, 0.6, 2)) end
if not (GloriousUI and GloriousUI.Fonts) then
    surface.CreateFont('glorioushud.font.top', {font = 'Montserrat Semibold', size = gk(23), weight = 600, extended = true})
    surface.CreateFont('glorioushud.font.mid', {font = 'Montserrat Medium', size = gk(18), weight = 500, extended = true})
end

surface.CreateFont("PromoButtonFont", {
    font = "Gilroy-Bold",
    size = a(16),
    weight = 600,
    antialias = true,
    extended = true
})

local mats = {
    laws_mat = Material('hud/laws_just.png', 'smooth mips'),
    rules = Material("hud/rules_cloud.png", "smooth mips"),
    gift = Material("hud/gift_cloud.png", "smooth mips"),
    promo1 = Material("cloud/hud/200k.png", "smooth mips"),
    promo2 = Material("cloud/hud/500niga.png", "smooth mips")
}

local cols = {
    w = Color(255, 255, 255),
    b = Color(30, 30, 30, 140),
    h = Color(30, 30, 30, 200),
}

local function drawMat(x, y, w, h, mat, col)
    if not mat then return end
    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x, y, w, h)
end

local rawLawsText = nw.GetGlobal and (nw.GetGlobal('TheLaws') or '') or ''
local playerTime, seconds = 0, 0
local function safeGetPlayer()
    local ok, ply = pcall(function() return LocalPlayer() end)
    if ok and IsValid(ply) then return ply end
    return nil
end

local function IsHovering(pnl)
    if not vgui.CursorVisible() then return false end
    local x, y = pnl:LocalToScreen(0, 0)
    local w, h = pnl:GetSize()
    local mx, my = gui.MousePos()
    return mx >= x and mx <= x + w and my >= y and my <= y + h
end

local function updateNumberedText(panel)
    if not panel or not IsValid(panel) or not panel.q or not IsValid(panel.q) then return end
    local lines = string.Explode("\n", rawLawsText or "")
    local numbered = {}
    for i, line in ipairs(lines) do
        if i == 1 and line == "" then
            table.insert(numbered, "")
        else
            table.insert(numbered, i .. ". " .. line)
        end
    end

    panel.q:SetText(table.concat(numbered, "\n"))
end

local function createLawsInternal()
    local ply = safeGetPlayer()
    if not ply then return end
    if IsValid(_G.LAWS_PANEL) then
        _G.LAWS_PANEL:Remove()
        _G.LAWS_PANEL = nil
    end

    local panel = vgui.Create('Panel')
    if not IsValid(panel) then return end
    _G.LAWS_PANEL = panel
    -- стиль GloriousHUD: справа сверху (верхней плашки с логотипом больше нет)
    local function layout()
        local TW = (GloriousUI and GloriousUI.TopWidth) or gk(440)
        panel:SetWide(TW)
        panel:SetPos(ScrW() - gk(10) - TW, gk(10))
        panel:DockPadding(gk(16), gk(58), gk(16), gk(12))
    end
    layout()
    panel.Layout = layout
    panel:ParentToHUD()
    local lawsIcon = Material('cloud/hud/rules_cloud.png', 'smooth mips')
    panel.Paint = function(self, w, h)
        local ply2 = safeGetPlayer()
        if not ply2 or not ply2:Alive() or ply2:IsBanned() or ply2:IsJailed() or IsValid(accs) then return end
        local G = GloriousUI
        if not G then return end
        local S = G.S
        G.Box(0, 0, w, h)
        G.BigSlot(S(5), S(5), S(42), S(30), (FlatIcons and FlatIcons.Mat('gavel')) or lawsIcon, Color(255, 200, 80), '§')
        G.Shape(S(52), S(5), w - S(57), S(42))
        draw.SimpleText('Законы города', G.fontTop, S(64), S(26), G.col.text, 0, 1)
        G.Shape(S(5), S(52), w - S(10), h - S(57))
    end

    local q = panel:Add('DTextEntry')
    q:Dock(FILL)
    q:SetMultiline(true)
    q:SetTextColor(cols.w)
    q:SetFont('glorioushud.font.mid')
    q:SetDrawLanguageID(false)
    q:SetEditable(false)
    panel.q = q
    rawLawsText = nw.GetGlobal and (nw.GetGlobal('TheLaws') or '') or rawLawsText
    updateNumberedText(panel)
    q.Paint = function(self, w, h)
        local ply2 = safeGetPlayer()
        if not ply2 or not ply2:Alive() or ply2:IsBanned() or ply2:IsJailed() or IsValid(accs) then return end
        self:DrawTextEntryText(cols.w, Color(30, 130, 255), cols.w)
    end

    panel.Think = function(self)
        local current = nw.GetGlobal and (nw.GetGlobal('TheLaws') or '') or rawLawsText
        if current ~= rawLawsText then
            rawLawsText = current
            updateNumberedText(self)
        end

        -- законы видны только при зажатом ALT (cl_hud_alt.lua)
        self:SetAlpha(255 * ((GloriousUI and GloriousUI.AltAlpha) or 0))
        if self.lastH ~= ScrH() then
            self.lastH = ScrH()
            layout()
            q:SetFont('glorioushud.font.mid')
        end
        surface.SetFont('glorioushud.font.mid')
        local txt = q:GetText()
        local _, th = surface.GetTextSize(txt ~= '' and txt or ' ')
        self:SetTall((th or 0) + gk(58) + gk(22))
    end
end

local function CreatePromoPanels()
    if IsValid(_G.PROMO1_PANEL) then _G.PROMO1_PANEL:Remove() end
    if IsValid(_G.PROMO2_PANEL) then _G.PROMO2_PANEL:Remove() end
    -- плашки «РОЗЫГРЫШ 200.000₽» (promo1) и «Получи 500₽» (promo2) убраны
    do return end

    local p2 = vgui.Create("DPanel")
    _G.PROMO2_PANEL = p2
    p2:SetSize(a(315), a(105))
    p2:ParentToHUD()
    p2.Think = function(self)
        if IsValid(_G.LAWS_PANEL) then
            local lx, ly = _G.LAWS_PANEL:GetPos()
            local lw, lh = _G.LAWS_PANEL:GetSize()
            -- под плашкой бонуса (бонус: lh + 15, высота 80)
            self:SetPos(lx + lw - self:GetWide() + a(8), ly + lh + a(105))
        end
    end

    p2.Paint = function(self, w, h)
        surface.SetDrawColor(255, 255, 255, 255)
        surface.SetMaterial(mats.promo2)
        surface.DrawTexturedRect(0, 0, w, h)
    end

    local btn2 = vgui.Create("DButton", p2)
    btn2:SetSize(a(140), a(28))
    btn2:SetPos(a(155), a(60))
    btn2:SetText("")
    btn2:SetCursor("hand")
    btn2.Paint = function(self, w, h)
        local col = IsHovering(self) and Color(230, 230, 230) or color_white
        local radius = math.Round(a(7))
        draw.RoundedBox(radius, 0, 0, w, h, col)
        draw.SimpleText("Перейти", "PromoButtonFont", w / 2, h / 2, Color(255, 40, 40), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    btn2.DoClick = function()
        RunConsoleCommand("gm_showspare2")
        timer.Simple(0.1, function() hook.Run("500rgoida") end)
    end

    btn2.Think = function(self)
        if IsHovering(self) and input.IsMouseDown(MOUSE_LEFT) then
            if not self.IsClicked then
                self.IsClicked = true
                self:DoClick()
            end
        elseif not input.IsMouseDown(MOUSE_LEFT) then
            self.IsClicked = false
        end
    end
end

hook.Add("Think", "ManagePromoVisibility", function()
    local enabled = cvar.GetValue('enable_promos')
    local laws_visible = IsValid(_G.LAWS_PANEL) and _G.LAWS_PANEL:IsVisible()
    local should_show = enabled and laws_visible
    if IsValid(_G.PROMO1_PANEL) and _G.PROMO1_PANEL:IsVisible() ~= should_show then _G.PROMO1_PANEL:SetVisible(should_show) end
    if IsValid(_G.PROMO2_PANEL) and _G.PROMO2_PANEL:IsVisible() ~= should_show then _G.PROMO2_PANEL:SetVisible(should_show) end
end)

net.Receive('addLaws', function()
    rawLawsText = nw.GetGlobal and (nw.GetGlobal('TheLaws') or '') or rawLawsText
    if IsValid(_G.LAWS_PANEL) then
        updateNumberedText(_G.LAWS_PANEL)
        surface.SetFont('glorioushud.font.mid')
        local txt = _G.LAWS_PANEL.q and _G.LAWS_PANEL.q:GetText() or ""
        local _, t = surface.GetTextSize(txt ~= '' and txt or ' ')
        _G.LAWS_PANEL:SetTall((t or 0) + gk(58) + gk(22))
    end
end)

hook.Add('InitPostEntity', 'drawlawshuds', function()
    timer.Simple(1, function()
        createLawsInternal()
        CreatePromoPanels()
    end)
end)

concommand.Add("laws_reload", function()
    createLawsInternal()
    CreatePromoPanels()
end)

hook.Add("HUDPaint", "laws_hud_bonus", function()
    local P = safeGetPlayer()
    if not P or not P:Alive() or IsValid(accs) then return end
    if not IsValid(_G.LAWS_PANEL) then
        createLawsInternal()
        return
    end

    if not _G.LAWS_PANEL:IsVisible() then return end
    do return end -- плашка «Отыграй 10 часов» убрана
    local bonusTime = (eui and eui.bonus and eui.bonus.time) and eui.bonus.time or 0
    local after = (seconds + bonusTime) - CurTime() - playerTime
    if after < 0 then after = 0 end
    local hours = math.floor(after / 3600)
    local minutes = math.floor((after % 3600) / 60)
    local lx, ly = _G.LAWS_PANEL:GetPos()
    local lw, lh = _G.LAWS_PANEL:GetSize()
    -- плашка бонуса — как было (размер 330, выравнивание по правому краю законов)
    local paddingY = a(15)
    local by = ly + lh + paddingY
    lx = lx + lw - a(330)
    lw = a(330)
    if RNDX and RNDX.Draw then
        RNDX.Draw(6, lx, by, a(330), a(80), nil, RNDX.BLUR)
        if eui and eui.Color then RNDX.Draw(6, lx, by, a(330), a(80), eui.Color('000000', 55)) end
    else
        surface.SetDrawColor(0, 0, 0, 120)
        surface.DrawRect(lx, by, a(330), a(80))
    end

    draw.SimpleText("Отыграй 10 часов и получи 100 руб.", "lFont3", lx + a(14), by + a(28), color_white, 0, 1)
    draw.SimpleText("Осталось " .. hours .. ":" .. string.format("%02d", minutes), "lFont3", lx + lw - a(116), by + a(45), ColorAlpha(color_white, 80), 2, 1)
    drawMat(lx + lw - a(112), by - a(24), a(116), a(116), mats.gift, Color(255, 255, 255))
end)

net.Receive('eui.bonus:Time', function()
    playerTime = net.ReadUInt(16)
    seconds = net.ReadUInt(32)
end)

hook.Run('eui.Loaded')

