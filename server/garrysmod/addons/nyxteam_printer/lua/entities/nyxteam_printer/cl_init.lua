--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/nyxteam_printer/lua/entities/nyxteam_printer/cl_init.lua <
    > Callstack:  <
]]

include("shared.lua")

local CSND = ENT.SND or {}
local RNDX = RNDX or include("autorun/client/rndx.lua")

local MAT_MONEY = Material("icon16/money.png")
local MAT_STAR = Material("icon16/star.png")
local MAT_GRAD = Material("gui/gradient_down")

local COL = {
    white = Color(255, 255, 255),
    text_dim = Color(255, 255, 255, 100),
    accent = Color(65, 120, 255),
    red = Color(255, 80, 80),
    green = Color(80, 220, 120),
    mint = Color(130, 235, 160),
    orange = Color(255, 160, 60),
    purple = Color(160, 100, 255),
    dark_bg = Color(12, 12, 18, 250),
    glass_top = Color(255, 255, 255, 10)
}

local function DrawGrid(x, y, w, h, size, alpha)
    surface.SetDrawColor(255, 255, 255, alpha)
    for i = 0, w, size do surface.DrawLine(x + i, y, x + i, y + h) end
    for i = 0, h, size do surface.DrawLine(x, y + i, x + w, y + i) end
end

local function SpawnParticles(pos, type)
    local em = ParticleEmitter(pos)
    local mat = (type == 1) and MAT_MONEY or MAT_STAR
    local col = (type == 1) and Color(255,255,255) or Color(255,220,100)
    for i = 1, 15 do
        local p = em:Add(mat, pos + VectorRand() * 5)
        p:SetVelocity(VectorRand() * 40 + Vector(0,0,60))
        p:SetDieTime(math.Rand(1.5, 2.5))
        p:SetStartAlpha(255)
        p:SetEndAlpha(0)
        p:SetStartSize(12)
        p:SetEndSize(0)
        p:SetRoll(math.Rand(0, 360))
        p:SetGravity(Vector(0,0,-150))
        p:SetColor(col.r, col.g, col.b)
    end
    em:Finish()
end

local function CreateFonts()
    local sizes = {10, 12, 14, 16, 18, 20, 24, 32, 48, 54}
    for _, sz in ipairs(sizes) do
        surface.CreateFont("gSims.Manrope." .. sz, { font = "Gilroy-Medium", size = sz, weight = 600, extended = true, antialias = true })
    end
    surface.CreateFont("gSims.Manrope.Bold", { font = "Gilroy-Medium", size = 22, weight = 800, extended = true, antialias = true })
    surface.CreateFont("gSims.Manrope.Display", { font = "Gilroy-Medium", size = 54, weight = 800, extended = true, antialias = true })
end
CreateFonts()

local function SendAct(ent, act, arg)
    net.Start("gsims_printer_action")
    net.WriteEntity(ent)
    net.WriteString(act)
    net.WriteString(arg or "")
    net.SendToServer()
end

local function RegisterAnim(pnl, startTime, delay)
    local oldPaint = pnl.Paint
    pnl.Paint = function(s, w, h)
        local anim = math.ease.OutCubic(math.Clamp((SysTime() - startTime - delay) / 0.25, 0, 1))
        if anim <= 0 then return end
        s:SetAlpha(255 * anim)
        local m = Matrix()
        m:Translate(Vector(0, (1 - anim) * 15, 0))
        cam.PushModelMatrix(m)
        oldPaint(s, w, h)
        cam.PopModelMatrix()
    end
end

local function CreateGlassButton(parent, x, y, w, h, textArg, font, colArg, onClick, extraPaint)
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(x, y)
    btn:SetSize(w, h)
    btn:SetText("")
    local hov, ripple = 0, 0
    local rippleX, rippleY = 0, 0
    
    btn.Paint = function(s, bw, bh)
        hov = math.Approach(hov, s:IsHovered() and 1 or 0, FrameTime() * 10)
        local col, txt = (isfunction(colArg) and colArg() or colArg), (isfunction(textArg) and textArg() or textArg)
        
        RNDX().Liquid(0, 0, bw, bh)
            :Rad(12)
            :Tint(30, 30, 40)
            :TintStrength(0.6)
            :Saturation(1.06)
            :GlassBlur(0.1, 0)
            :EdgeSmooth(2)
            :Strength(0.019)
            :Speed(0.4)
            :Shimmer(25.7)
            :Grain(0.01)
            :Alpha(0.8 + (hov * 0.1))
            :Flags(RNDX.SHAPE_IOS)
            :Draw()

        RNDX().Rect(0, 0, bw, bh):Rad(12):Outline(1):Color(col.r, col.g, col.b, 40 + hov * 50):Flags(RNDX.SHAPE_IOS):Draw()

        if ripple > 0 then
            ripple = math.Approach(ripple, 0, FrameTime() * 1.5)
            local rw = bw * (1 - ripple) * 2.5
            local old = DisableClipping(false)
            surface.SetDrawColor(col.r, col.g, col.b, ripple * 150)
            draw.NoTexture()
            surface.DrawOutlinedRect(rippleX - rw/2, rippleY - rw/2, rw, rw, 2)
            DisableClipping(old)
        end

        if extraPaint then extraPaint(s, bw, bh, hov) else
            draw.SimpleText(txt, font, bw / 2, bh / 2, Color(255, 255, 255, 220 + hov * 35), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
    btn.DoClick = function(s) ripple = 1 rippleX, rippleY = s:CursorPos() if onClick then onClick() end end
    return btn
end

local function CreateBar(parent, x, y, w, h, label, color, getter, ent, actName)
    local pnl = vgui.Create("DPanel", parent)
    pnl:SetPos(x, y)
    pnl:SetSize(w, h)
    pnl.Paint = function(s, bw, bh)
        local val = getter()
        local pct = math.Clamp(val / 100, 0, 1)
        RNDX().Rect(0, 18, bw, bh - 18):Rad(6):Color(0, 0, 0, 60):Draw()
        if pct > 0 then RNDX().Rect(0, 18, bw * pct, bh - 18):Rad(6):Color(color):Draw() end
        draw.SimpleText(label, "gSims.Manrope.14", 0, 0, COL.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(math.floor(val) .. "%", "gSims.Manrope.14", bw, 0, COL.white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        if s:IsHovered() then RNDX().Rect(0, 18, bw, bh - 18):Rad(6):Outline(1):Color(255, 255, 255, 50):Draw() end
    end
    pnl.NextAct = 0
    pnl.Think = function(s)
        if s:IsHovered() and input.IsMouseDown(MOUSE_LEFT) and CurTime() > s.NextAct then
            SendAct(ent, actName) s.NextAct = CurTime() + 0.1
        end
    end
    return pnl
end

local function CreateSlotButton(parent, ent, slotId, x, y, size)
    local btn = vgui.Create("DButton", parent)
    btn:SetPos(x, y)
    btn:SetSize(size, size)
    btn:SetText("")

    btn.NextLab = {A="B", B="C", C="A"}

    btn.CurChar = "A"
    btn.OldChar = nil
    btn.Anim = 1

    local startVal = ent["GetSlot" .. slotId](ent)
    btn.CurChar = ent.SLOTS[startVal] or "A"

    btn.Think = function(s)
        local realVal = ent["GetSlot" .. slotId](ent)
        local realChar = ent.SLOTS[realVal] or "A"

        if s.CurChar ~= realChar then
            s.OldChar = s.CurChar
            s.CurChar = realChar
            s.Anim = 0
        end

        if s.Anim < 1 then
            s.Anim = math.Approach(s.Anim, 1, FrameTime() * 5)
        end
    end

    btn.Paint = function(s, w, h)
        if RNDX then
            RNDX().Liquid(0, 0, w, h)
                :Rad(w/2)
                :Tint(30, 30, 40)
                :TintStrength(0.6)
                :Saturation(1.06)
                :GlassBlur(0.1, 0)
                :EdgeSmooth(2)
                :Strength(0.019)
                :Speed(0.4)
                :Shimmer(25.7)
                :Grain(0.01)
                :Alpha(0.8)
                :Flags(RNDX.SHAPE_CIRCLE)
                :Draw()
        end

        local function DrawChar(char, alpha, yOffset)
            draw.SimpleText(char, "gSims.Manrope.32", w/2, h/2 + yOffset, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end

        if s.Anim < 1 and s.OldChar then
            local alphaOld = (1 - s.Anim) * 255
            local offsetOld = s.Anim * -15
            DrawChar(s.OldChar, alphaOld, offsetOld)
        end

        local progress = s.Anim 
        if math.ease then progress = math.ease.OutQuad(s.Anim) end 

        local alphaNew = progress * 255
        local offsetNew = (1 - progress) * 15
        
        DrawChar(s.CurChar, alphaNew, offsetNew)

        if s:IsHovered() and RNDX then 
            RNDX().Circle(w/2, h/2, w):Outline(2):Color(255, 255, 255, 100):Draw() 
        end
    end

    btn.DoClick = function(s)
        if CSND and CSND.Switch then surface.PlaySound(CSND.Switch) end
        
        local currentVal = ent["GetSlot" .. slotId](ent)
        local currentChar = ent.SLOTS[currentVal] or "A"
        local nextChar = s.NextLab[currentChar] or "B"
        
        SendAct(ent, "slot" .. slotId, nextChar)
    end
end

local Frame = nil
local function OpenPrinterMenu(ent)
    if IsValid(Frame) then Frame:Remove() end
    if CSND.OpenUI then surface.PlaySound(CSND.OpenUI) end
    local w, h = 420, 640
    local startTime = SysTime()
    
    Frame = vgui.Create("DFrame")
    Frame:SetSize(w, h)
    Frame:Center()
    Frame:MakePopup()
    Frame:SetTitle("")
    Frame:ShowCloseButton(false)

    Frame.Paint = function(s, sw, sh)
        RNDX.EnsureFB()
        local anim = math.ease.OutBack(math.Clamp((SysTime() - startTime) / 0.3, 0, 1))
        local m = Matrix()
        m:Translate(Vector(sw/2, sh/2)) m:Scale(Vector(anim, anim, 1)) m:Translate(-Vector(sw/2, sh/2))
        s:SetAlpha(255 * math.min(1, anim * 2))

        cam.PushModelMatrix(m)
        RNDX().Rect(0, 0, sw, sh):Rad(32):Color(COL.dark_bg):Flags(RNDX.SHAPE_IOS):Draw()
        
        RNDX().Liquid(0, 0, sw, sh)
            :Rad(32):Color(255, 255, 255, 255)
            :Tint(20, 20, 30):TintStrength(0.6)
            :Saturation(1.06):GlassBlur(0.1, 0)
            :EdgeSmooth(2):Strength(0.019):Speed(0.4)
            :Shimmer(25.7):Grain(0.01):Alpha(0.8)
            :Shadow(40, 56):Flags(RNDX.SHAPE_IOS):Draw()
            
        draw.NoTexture()
        DrawGrid(0, 0, sw, 80, 20, 5 * anim)
        draw.SimpleText("Принтер", "gSims.Manrope.Bold", 32, 28, COL.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("Панель управления", "gSims.Manrope.16", 32, 50, COL.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        cam.PopModelMatrix()
    end

    local btnClose = vgui.Create("DButton", Frame)
    btnClose:SetPos(w - 52, 28)
    btnClose:SetSize(24, 24)
    btnClose:SetText("")
    local closeHov = 0
    btnClose.Paint = function(s, bw, bh)
        closeHov = math.Approach(closeHov, s:IsHovered() and 1 or 0, FrameTime() * 10)
        draw.SimpleText("✕", "gSims.Manrope.20", bw/2, bh/2, Color(255, 255, 255, 150 + closeHov * 105), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnClose.DoClick = function() if CSND.CloseUI then surface.PlaySound(CSND.CloseUI) end Frame:Remove() end
    RegisterAnim(btnClose, startTime, 0.2)

    local btnProt = vgui.Create("DButton", Frame)
    btnProt:SetPos(w - 140, 30)
    btnProt:SetSize(80, 24)
    btnProt:SetText("")
    local protHov = 0
    btnProt.Paint = function(s, bw, bh)
        protHov = math.Approach(protHov, s:IsHovered() and 1 or 0, FrameTime() * 10)
        local isProt = ent:GetIsProtected()
        local col = isProt and COL.mint or COL.text_dim
        RNDX().Rect(0, 0, bw, bh):Rad(8):Color(col.r, col.g, col.b, 20 + protHov * 10):Draw()
        RNDX().Rect(0, 0, bw, bh):Rad(8):Outline(1):Color(col.r, col.g, col.b, 100):Draw()
        draw.SimpleText(isProt and "ЗАКРЫТО" or "ОТКРЫТО", "gSims.Manrope.12", bw/2, bh/2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
    btnProt.DoClick = function() SendAct(ent, "protect") end
    RegisterAnim(btnProt, startTime, 0.2)

    local InfoPanel = vgui.Create("DPanel", Frame)
    InfoPanel:SetPos(30, 90)
    InfoPanel:SetSize(w - 60, 160)
    InfoPanel.Paint = function(s, sw, sh)
        RNDX().Liquid(0, 0, sw, sh)
            :Rad(32)
            :Tint(200, 220, 255)
            :TintStrength(0.6)
            :Saturation(1.06)
            :GlassBlur(0.1, 0)
            :EdgeSmooth(2)
            :Strength(0.019)
            :Speed(0.4)
            :Shimmer(25.7)
            :Grain(0.01)
            :Alpha(0.8)
            :Flags(RNDX.SHAPE_IOS):Draw()
            
        local temp, money, integ = ent:GetTemperature(), ent:GetMoney(), ent:GetIntegrity()
        local hpPct = math.Clamp(integ / ent.CFG.integrity, 0, 1)
        
        draw.SimpleText("ТЕМП", "gSims.Manrope.12", 25, 24, COL.text_dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(temp .. "°C", "gSims.Manrope.32", 25, 42, temp > 80 and COL.red or COL.white, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText("БАЛАНС", "gSims.Manrope.12", sw/2, 24, COL.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText(string.Comma(money) .. "₽", "gSims.Manrope.48", sw/2, 34, COL.green, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("ЦЕЛОСТНОСТЬ", "gSims.Manrope.12", sw - 25, 24, COL.text_dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
        draw.SimpleText(math.ceil(hpPct * 100) .. "%", "gSims.Manrope.32", sw - 25, 42, COL.white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)

        local barW, barH, barY = 260, 10, 110
        local barX = (sw - barW) / 2
        local segs, gap = 20, 4
        local segW = (barW - (gap * (segs - 1))) / segs
        for i = 1, segs do
            local bx = barX + (i-1) * (segW + gap)
            draw.RoundedBox(2, bx, barY, segW, barH, Color(255, 255, 255, 10))
            if i <= math.floor(segs * hpPct) then draw.RoundedBox(2, bx, barY, segW, barH, COL.mint) end
        end
        if ent:GetMutatorID() > 0 then draw.SimpleText("МУТАТОР АКТИВЕН", "gSims.Manrope.12", sw/2, barY + 16, COL.purple, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP) end
    end
    RegisterAnim(InfoPanel, startTime, 0.25)

    local barY, barW = 265, (w - 70) / 2
    local b1 = CreateBar(Frame, 30, barY, barW, 26, "ЗАГРЯЗНЕНИЕ", COL.orange, function() return ent:GetPollution() end, ent, "hold_pol")
    local b2 = CreateBar(Frame, 30 + barW + 10, barY, barW, 26, "ЭНЕРГИЯ", COL.green, function() return ent:GetPowerRes() end, ent, "hold_pow")
    RegisterAnim(b1, startTime, 0.3) RegisterAnim(b2, startTime, 0.3)

    local upgY, upgW = 305, (w - 80) / 3
    local function CreateMiniUpgrade(x, lbl, type, act)
        local uBtn = vgui.Create("DButton", Frame)
        uBtn:SetPos(x, upgY) uBtn:SetSize(upgW, 35) uBtn:SetText("")
        local hov = 0
        uBtn.Paint = function(s, bw, bh)
            hov = math.Approach(hov, s:IsHovered() and 1 or 0, FrameTime() * 10)
            local lvl = ent["Get" .. (type == "eff" and "Eff" or (type == "cool" and "Cool" or "Luck")) .. "Level"](ent)
            
            RNDX().Liquid(0, 0, bw, bh):Rad(8)
                :Tint(30, 30, 40)
                :TintStrength(0.6)
                :Saturation(1.06)
                :GlassBlur(0.1, 0)
                :EdgeSmooth(2)
                :Strength(0.019)
                :Speed(0.4)
                :Shimmer(25.7)
                :Grain(0.01)
                :Alpha(0.8)
                :Flags(RNDX.SHAPE_IOS):Draw()
                
            RNDX().Rect(0, 0, bw, bh):Rad(8):Outline(1):Color(255, 255, 255, 30 + hov * 30):Flags(RNDX.SHAPE_IOS):Draw()
            local cost = ent:GetUpgradeCost(type, lvl)
            if hov > 0.5 and cost > 0 then draw.SimpleText(string.Comma(cost) .. "₽", "gSims.Manrope.Bold", bw/2, bh/2, COL.green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            else draw.SimpleText(cost == 0 and "МАКС" or (lbl .. " " .. lvl), "gSims.Manrope.12", bw/2, bh/2, COL.white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
        end
        uBtn.DoClick = function() SendAct(ent, act) end
        RegisterAnim(uBtn, startTime, 0.35)
    end
    CreateMiniUpgrade(30, "ЭФФ.", "eff", "upgrade_eff")
    CreateMiniUpgrade(30 + upgW + 10, "ОХЛ.", "cool", "upgrade_cool")
    CreateMiniUpgrade(30 + (upgW + 10) * 2, "АЛГ.", "luck", "upgrade_luck")

    local ySlot, slotSize, gap = 350, 64, 20
    local startX = (w - (slotSize * 3 + gap * 2)) / 2
    CreateSlotButton(Frame, ent, 1, startX, ySlot, slotSize)
    CreateSlotButton(Frame, ent, 2, startX + slotSize + gap, ySlot, slotSize)
    CreateSlotButton(Frame, ent, 3, startX + (slotSize + gap) * 2, ySlot, slotSize)
    for _, child in ipairs(Frame:GetChildren()) do if child:GetY() == ySlot then RegisterAnim(child, startTime, 0.4) end end

    local btnApply = CreateGlassButton(Frame, 30, 430, w - 60, 45, "", "gSims.Manrope.18", COL.accent, 
    function() SendAct(ent, "mods_apply") end,
    function(s, bw, bh, hov)
        local price = ent:GetApplyCost(ent:SortKey(ent.SLOTS[ent:GetSlot1()], ent.SLOTS[ent:GetSlot2()], ent.SLOTS[ent:GetSlot3()]))
        draw.SimpleText("Применить", "gSims.Manrope.18", bw / 2, bh / 2, Color(255, 255, 255, 255 * (1 - hov)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Цена: " .. string.Comma(price) .. "₽", "gSims.Manrope.Bold", bw / 2, bh / 2, Color(255, 255, 255, 255 * hov), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end)
    RegisterAnim(btnApply, startTime, 0.45)

    local gridY, btnW = 490, (w - 70) / 2
    local predPower = ent:GetPowered()
    local btnPower = CreateGlassButton(Frame, 30, gridY, btnW, 60, 
        function() return predPower and "СТОП" or "ПУСК" end, "gSims.Manrope.Bold", 
        function() return predPower and COL.red or COL.green end, 
        function() if CSND.Click then surface.PlaySound(CSND.Click) end predPower = not predPower SendAct(ent, "toggle") end
    )
    btnPower.Think = function(s) if ent:GetPowered() ~= predPower then predPower = ent:GetPowered() end end
    RegisterAnim(btnPower, startTime, 0.5)

    local btnVent = CreateGlassButton(Frame, 30 + btnW + 10, gridY, btnW, 60, 
        function() return not ent:GetPowered() and "НЕТ ПИТ." or "ВЕНТ." end, "gSims.Manrope.Bold", 
        function() return ent:GetPowered() and COL.white or COL.text_dim end, 
        function() if ent:GetPowered() then if CSND.Click then surface.PlaySound(CSND.Click) end SendAct(ent, "vent") end end
    )
    RegisterAnim(btnVent, startTime, 0.5)

    local btnCollect = CreateGlassButton(Frame, 30, gridY + 70, w - 60, 60, "СНЯТЬ", "gSims.Manrope.Bold", COL.green, function()
        if ent:GetMoney() > 0 and CSND.Cash then surface.PlaySound(CSND.Cash) end SendAct(ent, "collect")
    end)
    RegisterAnim(btnCollect, startTime, 0.55)
end

net.Receive("gsims_printer_open", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then OpenPrinterMenu(ent) end
end)

net.Receive("gsims_printer_combo_fx", function()
    local key = net.ReadString()
    local ent = LocalPlayer():GetEyeTrace().Entity
    if IsValid(ent) then ent._comboKey = key ent._comboTime = CurTime() SpawnParticles(ent:GetPos() + Vector(0,0,10), 2) end

    local rec = (IsValid(ent) and ent.GetRecipeByKey) and ent:GetRecipeByKey(key) or nil
    if not rec then return end
    
    local stats = {}
    if rec.payout_add then table.insert(stats, string.format("ДОХОД: %s₽", rec.payout_add > 0 and "+"..rec.payout_add or rec.payout_add)) end
    if rec.payout_mul then table.insert(stats, string.format("ДОХОД: %d%%", math.Round(rec.payout_mul * 100))) end
    if rec.heat_add then table.insert(stats, string.format("НАГРЕВ: %s/s", rec.heat_add > 0 and "+"..rec.heat_add or rec.heat_add)) end
    if rec.vent_bonus then table.insert(stats, string.format("ОХЛАЖДЕНИЕ: +%d", rec.vent_bonus)) end
    if rec.mute then table.insert(stats, "СТАТУС: ТИХИЙ") end
    if rec.collect_mul then table.insert(stats, string.format("ЩИТ: +%d%%", (rec.collect_mul - 1) * 100)) end
    if rec.passive_cool_add then table.insert(stats, string.format("ПАСС. ОХЛ: +%d", rec.passive_cool_add)) end
    if rec.fire_at_bonus then table.insert(stats, string.format("МАКС ТЕМП: +%d", rec.fire_at_bonus)) end

    local pnl = vgui.Create("DPanel")
    pnl:SetSize(ScrW(), ScrH()) pnl:MakePopup() pnl:SetMouseInputEnabled(true)
    pnl.OnMousePressed = function(s) s:Remove() end
    local start = CurTime()
    pnl.Paint = function(s, w, h)
        local delta = CurTime() - start
        if delta > 4.0 then s:Remove() return end
        local alpha = delta < 0.5 and (delta/0.5)*255 or (delta > 3.5 and ((4.0-delta)/0.5)*255 or 255)
        RNDX.DrawBlur(0, 0, w, h, RNDX.BLUR, 0, 0, 0, 0, 5)
        surface.SetDrawColor(0, 0, 0, math.min(252, alpha)) surface.DrawRect(0, 0, w, h)
        
        local textStr = utf8_sub(rec.name or "UNKNOWN", 1, math.min(utf8_len(rec.name or "UNKNOWN"), math.floor(delta * 20)))
        draw.SimpleText("РЕКОНФИГУРАЦИЯ СИСТЕМЫ", "gSims.Manrope.16", w/2, h/2 - 60, Color(100, 200, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(textStr, "gSims.Manrope.48", w/2, h/2, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        
        if delta > 0.5 then
            local statY = h/2 + 50
            for i, line in ipairs(stats) do
                if (delta - 0.5) > ((i - 1) * 0.2) then
                    draw.SimpleText("> " .. line, "gSims.Manrope.24", w/2, statY, Color(200, 255, 200, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
                    statY = statY + 30
                end
            end
        end
    end
end)

net.Receive("gsims_printer_fx_money", function()
    local ent = net.ReadEntity()
    if IsValid(ent) then SpawnParticles(ent:GetPos() + Vector(0,0,10), 1) end
end)

function ENT:OnRemove()
    if self.WorkSound then self.WorkSound:Stop() self.WorkSound = nil end
end

function ENT:Think()
    if not self.WorkSound and CSND.Work then self.WorkSound = CreateSound(self, CSND.Work) end
    if not self.WorkSound then return end
    local ct = CurTime()
    if self:GetPowered() then
        if not self._sndNextLoop or ct >= self._sndNextLoop then
            self.WorkSound:Stop() self.WorkSound:Play() self.WorkSound:ChangeVolume(0, 0)
            self._sndNextLoop = ct + 16
        end
        local vol = 0.6 - (self:GetEffLevel() * 0.08) - (self:GetCoolLevel() * 0.04)
        self.WorkSound:ChangeVolume(math.Clamp(vol, 0.1, 1.0), 0.5)
        self.WorkSound:ChangePitch(100, 0)
    else
        if self._sndNextLoop then self.WorkSound:FadeOut(1.0) self._sndNextLoop = nil end
    end
end

function ENT:Draw()
    RNDX.EnsureFB()
    self:DrawModel()
    local pos = self:GetPos()
    if pos:DistToSqr(LocalPlayer():GetPos()) > 600 * 600 then return end
    local offset = self:GetForward() * -6 + self:GetUp() * 3.1
    local rot = self:GetAngles()
    rot:RotateAroundAxis(rot:Up(), 90)

    self._lerpMoney = Lerp(FrameTime() * 5, self._lerpMoney or 0, self:GetMoney())
    self._lerpTemp = Lerp(FrameTime() * 3, self._lerpTemp or 20, self:GetTemperature())
    
    local tr = LocalPlayer():GetEyeTrace()
    self._hoverAlpha = math.Approach(self._hoverAlpha or 0, tr.Entity == self and 1 or 0, FrameTime() * 6)

    cam.Start3D2D(pos + offset, rot, 0.05)
        local w, h = 380, 220
        local x, y = -w/2, 0

        render.SetStencilEnable(true)
        render.SetStencilWriteMask(0xFF) render.SetStencilTestMask(0xFF)
        render.SetStencilReferenceValue(1) render.SetStencilCompareFunction(STENCIL_ALWAYS)
        render.SetStencilPassOperation(STENCIL_REPLACE) render.SetStencilFailOperation(STENCIL_KEEP) render.SetStencilZFailOperation(STENCIL_KEEP)
        RNDX().Rect(x, y, w, h):Rad(16):Draw()

        render.SetStencilCompareFunction(STENCIL_EQUAL) render.SetStencilPassOperation(STENCIL_KEEP)
        surface.SetDrawColor(COL.dark_bg) surface.DrawRect(x, y, w, h)
        draw.NoTexture() DrawGrid(x, y, w, h, 20, 5)
        surface.SetMaterial(MAT_GRAD) surface.SetDrawColor(COL.glass_top) surface.DrawTexturedRect(x, y, w, h/2)

        local shimmerPos = (CurTime() * 0.5) % 2.0
        if shimmerPos < 1.3 then
            surface.SetMaterial(MAT_GRAD) surface.SetDrawColor(255, 255, 255, 10)
            surface.DrawTexturedRectRotated(x + (w * shimmerPos) - 100, y + h/2, 100, h * 1.5, -20)
        end
        render.SetStencilEnable(false)

        RNDX().Liquid(x, y, w, h):Rad(16):Tint(COL.accent.r, COL.accent.g, COL.accent.b):TintStrength(0.02):Alpha(0.1):Draw()
        local outlineCol = Color(Lerp(self._hoverAlpha, COL.accent.r, COL.green.r), Lerp(self._hoverAlpha, COL.accent.g, COL.green.g), Lerp(self._hoverAlpha, COL.accent.b, COL.green.b), 50 + self._hoverAlpha * 150)
        RNDX().Rect(x, y, w, h):Rad(16):Outline(2 + self._hoverAlpha * 2):Color(outlineCol):Draw()

        local owner = self:GetOwner()
        local ownerName = "Неизвестно"

        if IsValid(owner) and owner:IsPlayer() then
            ownerName = owner:Nick()
        end

        draw.SimpleText("Принтер", "gSims.Manrope.24", 0, y + 20, COL.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Владелец: " .. ownerName, "gSims.Manrope.24", 0, y + 45, COL.text_dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        if self._comboKey then
            local anim = math.ease.OutBack(math.Clamp((CurTime() - (self._comboTime or CurTime())) / 0.5, 0, 1))
            if anim > 0 then
                local circleSize, gap = 42 * anim, 12
                local startX = -((circleSize * 3) + (gap * 2)) / 2 + circleSize / 2
                local circleY = y + 70
                for i = 1, 3 do
                    local char = self._comboKey:sub(i, i) or "?"
                    local cx = startX + (i-1) * (circleSize + gap)
                    RNDX().Liquid(cx - circleSize/2, circleY - circleSize/2, circleSize, circleSize):Rad(circleSize/2):Tint(255, 255, 255):TintStrength(0.1):GlassBlur(0.1, 1.5):Alpha(0.9):Flags(RNDX.SHAPE_CIRCLE):Draw()
                    draw.SimpleText(char, "gSims.Manrope.24", cx, circleY, Color(255, 255, 255, 255 * anim), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                end
            end
        end

        draw.SimpleText(string.Comma(math.floor(self._lerpMoney)) .. "₽", "gSims.Manrope.Display", 0, y + 130, COL.green, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        local tempPct = math.Clamp((self._lerpTemp - 20) / 100, 0, 1)
        draw.SimpleText(math.floor(self._lerpTemp) .. "°C", "gSims.Manrope.32", 0, y + h - 45, Color(255, 255 * (1 - tempPct), 255 * (1 - tempPct)), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    cam.End3D2D()
end
