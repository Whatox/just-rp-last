-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\battlepass\\ui\\cl_battlepass.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local IsValid = IsValid
local LocalPlayer = LocalPlayer
local tonumber = tonumber
local tobool = tobool
local SortedPairsByMemberValue = SortedPairsByMemberValue
local ScrW = ScrW
local ScrH = ScrH
local Vector = Vector
local Angle = Angle
local Matrix = Matrix
local cam = cam
local surface = surface
local math_max = math.max
local math_Round = math.Round
local math_Clamp = math.Clamp
local table_insert = table.insert
local table_remove = table.remove

local background = uprp.GetWebMat('bp_bg.jpg')
local winterLogo = uprp.GetWebMat('bp_winter_logo.png')
local cross = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_cross.png') or Material('icon16/box.png'))
local back = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_quit.png') or Material('icon16/box.png'))
local plus = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_plus.png') or Material('icon16/box.png'))
local rub = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_ruble.png') or Material('icon16/box.png'))
local buyshit = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_union.png') or Material('icon16/box.png'))
local refreshicon = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_refresh.png') or Material('icon16/box.png'))
local cool = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_zz.png') or Material('icon16/box.png'))
local yes = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_yes.png') or Material('icon16/box.png'))
local no = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_no.png') or Material('icon16/box.png'))

local btnfont = upui.Font('Gilroy-Medium@15')
local balancefont = upui.Font('Gilroy-Medium@16')
local buymeprada = upui.Font('Gilroy-Medium@14')
local minifont = upui.Font('Gilroy-Medium@13')
local taskname = upui.Font('Gilroy-Medium@20')
local costofnt = upui.Font('Gilroy-Bold@30')
local heroTitleFont = upui.Font('Gilroy-Bold@54')
local heroSubFont = upui.Font('Gilroy-Medium@16')

local col_circle_bg = Color(20, 20, 20, 153)
local col_circle_outline = upui.HexColor('FFFFFF', .2)
local semicol = upui.HexColor('FFFFFF', .5)
local purple = upui.HexColor('7B67DA')
local purple64 = upui.HexColor('7B67DA', 0.64)
local purple74 = upui.HexColor('7B67DA', 0.74)
local wash = Color(255, 255, 255, 0)
local red = upui.HexColor('C23838')
local pay = upui.HexColor('C43838')
local stroke = upui.HexColor('FFFFFF', .1)
local dark45 = upui.HexColor('141414', .45)
local white05 = upui.HexColor('FFFFFF', .05)
local shade = upui.HexColor('000000', 0.45)
local whitemul = Color(255, 255, 255, 255)
local clear = Color(255, 255, 255, 0)
local halfwhite = Color(255, 255, 255, 127)
local purplemul = Color(123, 103, 218, 255)
local expParts = {
    { text = '0 / ', font = btnfont, color = color_white },
    { text = '100', font = btnfont, color = semicol },
}
local expmat = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_exp.png') or Material('icon16/box.png'))

local rarities = {
    [1] = upui.HexColor('51A2FF'),
    [2] = purple,
    [3] = upui.HexColor('FFAE51'),
}


local premId = 'bp_premium'

local expsell = {
    [1] = {
        exp = 1100,
        bonus = 10,
        cost = 210,
        donate = 'bp_exp_1100',
        img = uprp.GetWebMat('bp_case3.png')
    },
    [2] = {
        exp = 5750,
        bonus = 15,
        cost = 700,
        donate = 'bp_exp_5750',
        img = uprp.GetWebMat('bp_case1.png')
    },
    [3] = {
        exp = 25000,
        bonus = 25,
        cost = 1900,
        donate = 'bp_exp_25000',
        img = uprp.GetWebMat('bp_case4.png')
    },
    [4] = {
        exp = 90000,
        bonus = 50,
        cost = 5000,
        donate = 'bp_exp_90000',
        img = uprp.GetWebMat('bp_case2.png')
    }
}

local vkladki = {
    [1] = {
        name = 'Награды',
        callback = function(fr)
            if fr.ActiveTab == 1 then return end
        end,
    },
    [2] = {
        name = 'Опыт',
        callback = function(fr)
            if fr.ActiveTab == 2 then return end
            fr.showexp()
        end,
    },
    [3] = {
        name = 'Задания',
        callback = function(fr) 
            if fr.ActiveTab == 3 then return end
            fr.showtasks()
        end,
    }
}

local fr

local function glass(rad, x, y, w, h)
    if IsValid(fr) and fr.IsClosing then return end
    RNDX.Draw(rad, x, y, w, h, nil, RNDX.BLUR)
end

function uprp.GetDailyTasks()
    local pl = LocalPlayer()
    if not IsValid(pl) then return {} end

    local active = pl:GetMetadata('BP:ActiveTasks', {})
    local completed_tasks = pl:GetMetadata('BP:Task', {})
    local result = {}

    for id, _ in pairs(active) do
        local numeric_id = tonumber(id) or id
        local tbl = CloudBP.Config.Tasks[numeric_id]
        
        if tbl then
            local completed = tobool(completed_tasks[tbl.uid])
            local current, need = tbl.check(pl)
            
            current = current or 0
            if completed then
                current = need
            end

            table_insert(result, {
                id = numeric_id,
                uid = tbl.uid,
                title = tbl.title,
                desc = tbl.desc or '',
                exp = tbl.exp,
                current = current,
                need = need,
                completed = completed
            })
        end
    end

    return result
end

function uprp.GetSecondsUntilBPReset(pl)
    if not IsValid(pl) then return 43200 end
    local last = tonumber(pl:GetMetadata('BP:LastTaskReset', 0)) or 0
    if last <= 0 then return 43200 end
    local left = 43200 - (os.time() - last)
    return math.max(0, left)
end

local function burmaldabox(pnl, x, y, w, h, rad)
    rad = rad or 6

    if not pnl.burmalda_color then
        pnl.burmalda_color = { r = 20, g = 20, b = 20, a = 115 }
    end

    local hovered = pnl:IsHovered()
    if pnl.burmalda_hovered ~= hovered then
        pnl.burmalda_hovered = hovered

        local targetR = hovered and 194 or 20
        local targetG = hovered and 56 or 20
        local targetB = hovered and 56 or 20
        local targetA = hovered and 255 or 115

        pluv.anim.Create(pnl, 0.3, { 
            index = 'burmalda_hover_anim',
            subject = pnl.burmalda_color,
            target = { r = targetR, g = targetG, b = targetB, a = targetA }, 
            easing = 'outQuad'
        })
    end

    glass(rad, x, y, w, h)
    RNDX.Draw(rad, x, y, w, h, pnl.burmalda_color)
    RNDX.DrawOutlined(rad, x, y, w, h, stroke, 1)
end

local function PassPay(itemId)
    local item = uprp.donate.GetItem(itemId)
    if not item or not item:CanBuy(LocalPlayer()) then
        RunConsoleCommand('pop')
        return
    end
    net.Start('uprp.donate.Purchase')
    net.WriteString(item.id)
    net.SendToServer()
end

local function DrawPrice(w, y, text, font)
    local tw = upui.GetTextWide(font, text)
    local qw = upui.GetTextWide(font, '?')
    local x = w / 2 - (tw + upui.ScaleW(8) + upui.ScaleH(28) + upui.ScaleW(8) + qw) / 2
    upui.simpleText(text, font, x, y, color_white, 0, 1)
    local cx = x + tw + upui.ScaleW(8) + upui.ScaleH(14)
    RNDX.DrawCircle(cx, y, upui.ScaleH(28), red)
    RNDX.DrawMaterial(0, cx - upui.ScaleW(6), y - upui.ScaleH(7), upui.ScaleW(12), upui.ScaleH(14), color_white, rub)
    upui.simpleText('?', font, cx + upui.ScaleH(14) + upui.ScaleW(8), y, color_white, 0, 1)
end

local function AskBuy(title, confirmText, onYes)
    if not IsValid(fr) then return end

    local blocker = upui.Create('DPanel', fr)
    blocker:SetSize(fr:GetWide(), fr:GetTall())
    blocker:SetPos(0, 0)
    blocker.animData = { progress = 0 }

    local box = upui.Create('DPanel', blocker)
    box:SetSize(upui.ScaleW(390), upui.ScaleH(110))

    local cancel = upui.Create('DButton', blocker)
    cancel:SetSize((upui.ScaleW(390) - upui.ScaleW(10)) / 2, upui.ScaleH(42))
    cancel:SetText('')

    local ok = upui.Create('DButton', blocker)
    ok:SetSize((upui.ScaleW(390) - upui.ScaleW(10)) / 2, upui.ScaleH(42))
    ok:SetText('')

    local y = (fr:GetTall() - upui.ScaleH(110)) / 2
    local by = fr:GetTall() / 2 + upui.ScaleH(110) / 2 + upui.ScaleH(15)

    local function UpdatePositions()
        local slide = upui.ScaleH(20) * (1 - blocker.animData.progress)
        box:SetPos((fr:GetWide() - upui.ScaleW(390)) / 2, y + slide)
        cancel:SetPos(fr:GetWide() / 2 - (upui.ScaleW(390) - upui.ScaleW(10)) / 2 - upui.ScaleW(5), by + slide)
        ok:SetPos(fr:GetWide() / 2 + upui.ScaleW(5), by + slide)
    end

    UpdatePositions()

    pluv.anim.Create(blocker, 0.25, {
        index = 'bp_pay_modal',
        easing = 'outCubic',
        subject = blocker.animData,
        target = { progress = 1 },
        think = function()
            if IsValid(blocker) then UpdatePositions() end
        end
    })

    local isClosing = false
    local function CloseModal(callback)
        if isClosing then return end
        isClosing = true
        pluv.anim.Create(blocker, 0.18, {
            index = 'bp_pay_modal',
            easing = 'outQuad',
            subject = blocker.animData,
            target = { progress = 0 },
            think = function()
                if IsValid(blocker) then UpdatePositions() end
            end,
            onComplete = function()
                if IsValid(blocker) then blocker:Remove() end
                if callback then callback() end
            end
        })
    end

    blocker.Paint = function(self, w, h)
        local oldMul = surface.GetAlphaMultiplier()
        surface.SetAlphaMultiplier(oldMul * self.animData.progress)
        RNDX.Draw(0, 0, 0, w, h, upui.HexColor('0A0505', .9))
        DrawPrice(w, h / 2 - upui.ScaleH(90) + upui.ScaleH(20) * (1 - self.animData.progress), title, taskname)
        surface.SetAlphaMultiplier(oldMul)
    end

    box.Paint = function(self, w, h)
        local oldMul = surface.GetAlphaMultiplier()
        surface.SetAlphaMultiplier(oldMul * blocker.animData.progress)
        glass(6, 0, 0, w, h)
        RNDX.Draw(6, 0, 0, w, h, dark45)
        RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)
        upui.simpleText('Списание с донат-баланса', taskname, upui.ScaleW(20), upui.ScaleH(28), color_white, 0, 0)
        upui.simpleText('Подтвердите покупку, чтобы продолжить.', minifont, upui.ScaleW(20), upui.ScaleH(62), semicol, 0, 0)
        surface.SetAlphaMultiplier(oldMul)
    end

    cancel.hov = { a = 0 }
    cancel.hovcol = Color(255, 255, 255, 0)
    cancel.Paint = function(self, w, h)
        local oldMul = surface.GetAlphaMultiplier()
        surface.SetAlphaMultiplier(oldMul * blocker.animData.progress)
        local hovered = self:IsHovered()
        if self.hot ~= hovered then
            self.hot = hovered
            pluv.anim.Create(self, 0.3, {
                index = 'bp_pay_cancel',
                subject = self.hov,
                target = { a = hovered and 0.05 or 0 },
                easing = 'outQuad'
            })
        end
        glass(6, 0, 0, w, h)
        RNDX.Draw(6, 0, 0, w, h, dark45)
        if self.hov.a > 0 then
            self.hovcol.a = 255 * self.hov.a
            RNDX.Draw(6, 0, 0, w, h, self.hovcol)
        end
        RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)
        upui.simpleText('Отмена', minifont, w / 2, h / 2, color_white, 1, 1)
        surface.SetAlphaMultiplier(oldMul)
    end
    cancel.DoClick = function()
        CloseModal()
    end

    ok.Paint = function(self, w, h)
        local oldMul = surface.GetAlphaMultiplier()
        surface.SetAlphaMultiplier(oldMul * blocker.animData.progress)
        burmaldabox(self, 0, 0, w, h, 6)
        upui.simpleText(confirmText, minifont, w / 2, h / 2, self:IsHovered() and color_white or semicol, 1, 1)
        surface.SetAlphaMultiplier(oldMul)
    end
    ok.DoClick = function()
        CloseModal(onYes)
    end
end

local function drawProgressArc(x, y, size, fraction, color)
    RNDX().Circle(x, y, size)
        :Color(color)
        :Outline(upui.ScaleH(4))
        :EndAngle(360 * fraction)
        :Rotation(100)
        :Draw()
end

local lvlMatrix = Matrix()
local lvlPivot = Vector(0, 0, 0)
local lvlScale = Vector(1, 1, 1)
local lvlBack = Vector(0, 0, 0)

local function drawStackedLevel(level, x, y, max_w)
    local num_str = tostring(level)
    surface.SetFont(balancefont)
    local tw = surface.GetTextSize(num_str)
    local scale = tw > max_w and (max_w / tw) or 1

    local num_y = y - upui.ScaleH(8)
    if scale < 1 then
        lvlPivot.x, lvlPivot.y = x, num_y
        lvlScale.x, lvlScale.y = scale, scale
        lvlBack.x, lvlBack.y = -x, -num_y
        lvlMatrix:Identity()
        lvlMatrix:Translate(lvlPivot)
        lvlMatrix:Scale(lvlScale)
        lvlMatrix:Translate(lvlBack)

        cam.PushModelMatrix(lvlMatrix)
            draw.SimpleText(num_str, balancefont, x, num_y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        cam.PopModelMatrix()
    else
        draw.SimpleText(num_str, balancefont, x, num_y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    draw.SimpleText('lvl', minifont, x - upui.ScaleW(2), y + upui.ScaleH(10), semicol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local textMatrix = Matrix()
local rotAngle = Angle(0, -90, 0)
local pivot = Vector(0, 0, 0)
local negPivot = Vector(0, 0, 0)
local function ArmHover(pnl, time, ease)
    pnl.hover = 0
    pnl.OnCursorEntered = function(self)
        pluv.anim.Create(self, time, { index = 'bp_hov', subject = self, target = { hover = 1 }, easing = ease })
    end
    pnl.OnCursorExited = function(self)
        pluv.anim.Create(self, time, { index = 'bp_hov', subject = self, target = { hover = 0 }, easing = ease })
    end
end

local function DrawVerticalText(panel, text, font, localX, localY, color)
    surface.SetFont(font)
    surface.SetTextColor(color)
    
    local tw, th = surface.GetTextSize(text)
    local screenX, screenY = panel:LocalToScreen(localX, localY)
    
    pivot.x, pivot.y = screenX, screenY
    negPivot.x, negPivot.y = -screenX, -screenY

    textMatrix:Identity()
    textMatrix:Translate(pivot)
    textMatrix:Rotate(rotAngle)
    textMatrix:Translate(negPivot)
    
    local oldClip = DisableClipping(true)
    cam.PushModelMatrix(textMatrix)
        surface.SetTextPos(localX - (tw / 2), localY - (th / 2))
        surface.DrawText(text)
    cam.PopModelMatrix()
    DisableClipping(oldClip)
end

local function IsRewardClaimed(is_premium, lvl)
    local key = is_premium and 'BP:ClaimedPremium' or 'BP:ClaimedFree'
    local claimed = LocalPlayer():GetMetadata(key, {})
    if not istable(claimed) then return false end
    return claimed[tostring(lvl)] == true or claimed[lvl] == true
end

local function NotifyPlayer(msg, nType)
    notification.AddLegacy(msg, nType or NOTIFY_ERROR, 3)
end



local function RebuildFreeRewards()
    local savedScroll = IsValid(fr.listprize) and (fr.listprize.TargetOffsetX or fr.listprize.OffsetX) or 0
    if IsValid(fr.listprize) then fr.listprize:Remove() end

    fr.listprize = upui.Create('bp.scroll', fr.stage)
    fr.listprize:SetSize(ScrW() - upui.ScaleW(100), upui.ScaleH(210))
    fr:Pin(fr.listprize, upui.ScaleW(100), ScrH() - upui.ScaleH(530), 1)
    fr.listprize:SetOverlap(-upui.ScaleW(20))

    for k, v in SortedPairsByMemberValue(CloudBP.Config.Rewards.Free, 'lvl') do
        local freeprize = fr.listprize:Add('DButton')
        freeprize:SetWide(upui.ScaleW(265))
        freeprize:Dock(LEFT)
        freeprize:DockMargin(0, 0, upui.ScaleW(15), 0)
        freeprize:SetText('')
        ArmHover(freeprize, 0.7, 'outQuint')
        freeprize.pulse = Color(purple.r, purple.g, purple.b, 0)
        freeprize.pulseEdge = Color(purple.r, purple.g, purple.b, 0)

        local taked = IsRewardClaimed(false, v.lvl)
        local unlocked = LocalPlayer():CloudPassLVL() >= v.lvl
        local prizeicon = v.img.icon or Material('icon16/error.png')
        local gradik = v.img.gradient or (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_grad_green.png') or Material('icon16/box.png'))

        freeprize.Paint = function(self, w, h)
            local pnl = fr.listprize
            if not IsValid(pnl) then return end
            local px, py = pnl:LocalToScreen(0, 0)
            local pw, ph = pnl:GetSize()
            local sx, sy = self:LocalToScreen(0, 0)

            if sx + w + 20 < px or sx - 20 > px + pw then return end

            render.SetScissorRect(px, py, px + pw, py + ph, true)

            RNDX.DrawMaterial(0, 0, 0, w, h, color_white, gradik)
            glass(0, 0, 0, w, h)
            RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))

            if taked then
                RNDX.DrawMaterial(0, upui.ScaleW(10), h - upui.ScaleH(20), upui.ScaleW(14), upui.ScaleH(11), purple, yes)
                RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
            elseif unlocked then
                local pad = upui.ScaleH(48)
                render.SetScissorRect(px - pad, py - pad, px + pw + pad, py + ph + pad, true)
                RNDX.Rect(0, 0, w, h)
                    :Rad(6)
                    :Shadow(upui.ScaleH(20.4), 0, 0, 0)
                    :Color(purple74)
                    :Draw()
                render.SetScissorRect(px, py, px + pw, py + ph, true)
                RNDX.DrawMaterial(0, 0, 0, w, h, color_white, gradik)
                RNDX.Draw(6, 0, 0, w, h, dark45)
                RNDX.DrawOutlined(6, 0, 0, w, h, purple, 2)
            else
                RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
            end

            RNDX.Draw(upui.ScaleH(40), upui.ScaleW(10), upui.ScaleH(10), upui.ScaleW(24), upui.ScaleH(6), rarities[v.rarity])
            if not IsValid(self._mdl3d) then RNDX.DrawMaterial(0, upui.ScaleW(50), upui.ScaleH(10) - upui.ScaleH(8) * (self.hover or 0), upui.ScaleW(166), upui.ScaleH(154), color_white, prizeicon) end
            upui.simpleText(v.name, btnfont, w / 2, h - upui.ScaleH(30) - upui.ScaleH(8) * (self.hover or 0), color_white, 1, 1)

            if self.claimPulse and self.claimPulse > 0 then
                RNDX.Draw(6, 0, 0, w, h, self.pulse)
                local wasClipping = DisableClipping(true)
                RNDX.DrawOutlined(6, -2, -2, w + 4, h + 4, self.pulseEdge, 3)
                DisableClipping(wasClipping)
            end

            render.SetScissorRect(0, 0, 0, 0, false)
        end

        freeprize.DoClick = function(self)
            if taked then
                NotifyPlayer('Вы уже забрали эту награду!')
                return
            end

            if not unlocked then
                NotifyPlayer('Вам не хватает уровня для этой награды!')
                return
            end

            if self.isClaiming then return end
            self.isClaiming = true

            surface.PlaySound('garrysmod/save_load1.wav')

            self.animData = { pulse = 1 }
            self.claimPulse = 1
            self.pulse.a = 46
            self.pulseEdge.a = 153
            pluv.anim.Create(self, 0.4, {
                index = 'free_claim_anim',
                easing = 'outQuad',
                subject = self.animData,
                target = { pulse = 0 },
                think = function()
                    if IsValid(self) then
                        self.claimPulse = self.animData.pulse
                        self.pulse.a = 46 * self.claimPulse
                        self.pulseEdge.a = 153 * self.claimPulse
                    end
                end
            })

            net.Start('CloudPass::ClaimReward')
            net.WriteBool(false)
            net.WriteUInt(v.lvl, 8)
            net.SendToServer()

            timer.Simple(0.4, function()
                if IsValid(fr) and fr:IsVisible() then
                    RebuildFreeRewards()
                end
            end)
        end

        if (v.model or v.weaponclass) and uprp.AttachRewardModel then freeprize._mdl3d = uprp.AttachRewardModel(freeprize, v.model, v.weaponclass, upui.ScaleW(38), upui.ScaleH(8), upui.ScaleW(190), upui.ScaleH(155), v.isPlayer) end
        fr.listprize:AddPanel(freeprize)
    end

    if savedScroll > 0 then
        fr.listprize:SetScroll(savedScroll)
        fr.listprize.OffsetX = savedScroll
    end
end

local function RebuildPremiumRewards()
    local savedScroll = IsValid(fr.listprizeprem) and (fr.listprizeprem.TargetOffsetX or fr.listprizeprem.OffsetX) or 0
    if IsValid(fr.listprizeprem) then fr.listprizeprem:Remove() end

    local haveprem = LocalPlayer():CloudPassPrem()

    fr.listprizeprem = upui.Create('bp.scroll', fr.stage)
    fr.listprizeprem:SetSize(ScrW() - upui.ScaleW(100), upui.ScaleH(260))
    fr:Pin(fr.listprizeprem, upui.ScaleW(100), ScrH() - upui.ScaleH(290), 1)
    fr.listprizeprem:SetOverlap(-upui.ScaleW(20))

    for k, v in SortedPairsByMemberValue(CloudBP.Config.Rewards.Premium, 'lvl') do
        local premprizes = fr.listprizeprem:Add('DButton')
        premprizes:SetWide(upui.ScaleW(265))
        premprizes:Dock(LEFT)
        premprizes:DockMargin(0, 0, upui.ScaleW(15), 0)
        premprizes:SetText('')
        ArmHover(premprizes, 0.7, 'outQuint')
        premprizes.pulse = Color(purple.r, purple.g, purple.b, 0)
        premprizes.pulseEdge = Color(purple.r, purple.g, purple.b, 0)

        local taked = IsRewardClaimed(true, v.lvl)
        local unlocked = LocalPlayer():CloudPassLVL() >= v.lvl and haveprem
        local prizeicon = v.img.icon or Material('icon16/error.png')
        local gradik = v.img.gradient or (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_grad_green.png') or Material('icon16/box.png'))

        premprizes.Paint = function(self, w, h)
            local pnl = fr.listprizeprem
            if not IsValid(pnl) then return end
            local px, py = pnl:LocalToScreen(0, 0)
            local pw, ph = pnl:GetSize()
            local sx, sy = self:LocalToScreen(0, 0)

            if sx + w + 20 < px or sx - 20 > px + pw then return end

            render.SetScissorRect(px, py, px + pw, py + ph, true)

            if haveprem then
                RNDX.DrawMaterial(0, 0, 0, w, (h - upui.ScaleH(50)), color_white, gradik)
            end
            glass(0, 0, 0, w, h - upui.ScaleH(50))
            RNDX.Draw(6, 0, 0, w, (h - upui.ScaleH(50)), haveprem and upui.HexColor('141414', .45) or upui.HexColor('141414', .20))

            if taked or haveprem then
                RNDX.DrawOutlined(6, 0, 0, w, (h - upui.ScaleH(50)), upui.HexColor('FFFFFF', .1), 1)
            end

            if taked then
                RNDX.DrawMaterial(0, upui.ScaleW(10), (h - upui.ScaleH(50)) - upui.ScaleH(20), upui.ScaleW(14), upui.ScaleH(11), purple, yes)
            elseif unlocked then
                local pad = upui.ScaleH(48)
                render.SetScissorRect(px - pad, py - pad, px + pw + pad, py + ph + pad, true)
                RNDX.Rect(0, 0, w, (h - upui.ScaleH(50)))
                    :Rad(6)
                    :Shadow(upui.ScaleH(20.4), 0, 0, 0)
                    :Color(purple74)
                    :Draw()
                render.SetScissorRect(px, py, px + pw, py + ph, true)
                if haveprem then
                    RNDX.DrawMaterial(0, 0, 0, w, (h - upui.ScaleH(50)), color_white, gradik)
                end
                RNDX.Draw(6, 0, 0, w, (h - upui.ScaleH(50)), dark45)
                RNDX.DrawOutlined(6, 0, 0, w, (h - upui.ScaleH(50)), purple, 2)
            else
                RNDX.DrawOutlined(6, 0, 0, w, (h - upui.ScaleH(50)), upui.HexColor('FFFFFF', .05), 1)
            end

            if not IsValid(self._mdl3d) then RNDX.DrawMaterial(0, upui.ScaleW(50), upui.ScaleH(10) - upui.ScaleH(8) * (self.hover or 0), upui.ScaleW(166), upui.ScaleH(154), haveprem and color_white or upui.HexColor('FFFFFF', .20), prizeicon) end
            upui.simpleText(v.name, btnfont, w / 2, (h - upui.ScaleH(50)) - upui.ScaleH(30) - upui.ScaleH(8) * (self.hover or 0), haveprem and color_white or upui.HexColor('FFFFFF', .20), 1, 1)

            if self.claimPulse and self.claimPulse > 0 then
                RNDX.Draw(6, 0, 0, w, (h - upui.ScaleH(50)), self.pulse)
                local wasClipping = DisableClipping(true)
                RNDX.DrawOutlined(6, -2, -2, w + 4, (h - upui.ScaleH(50)) + 4, self.pulseEdge, 3)
                DisableClipping(wasClipping)
            end

            local ply_lvl = LocalPlayer():CloudPassLVL()
            local is_reached = ply_lvl >= v.lvl
            
            local lineCol = is_reached and purple or upui.HexColor('141414', .6)
            local nodeCol = is_reached and purple or upui.HexColor('141414', .8)
            local textCol = is_reached and color_white or halfwhite
            local oldClip = DisableClipping(true)

            RNDX.Draw(35, upui.ScaleW(2), h - upui.ScaleH(27), upui.ScaleW(221), upui.ScaleH(4), lineCol)
            RNDX.DrawOutlined(35, upui.ScaleW(2), h - upui.ScaleH(27), upui.ScaleW(221), upui.ScaleH(4), stroke, 1)
            RNDX.Draw(6, upui.ScaleW(233), h - upui.ScaleH(39), upui.ScaleW(37), upui.ScaleH(28), nodeCol)
            RNDX.DrawOutlined(6, upui.ScaleW(233), h - upui.ScaleH(39), upui.ScaleW(37), upui.ScaleH(28), stroke, 1)
            upui.simpleText(v.lvl, minifont, upui.ScaleW(233) + upui.ScaleW(18), h - upui.ScaleH(25), textCol, 1, 1)

            DisableClipping(oldClip)

            render.SetScissorRect(0, 0, 0, 0, false)
        end

        premprizes.DoClick = function(self)
            if taked then
                NotifyPlayer('Вы уже забрали эту награду!')
                return
            end

            if not haveprem then
                NotifyPlayer('У вас нет Премиум-пропуска для этой награды!')
                return
            end

            if LocalPlayer():CloudPassLVL() < v.lvl then
                NotifyPlayer('Вам не хватает уровня для этой награды!')
                return
            end

            if self.isClaiming then return end
            self.isClaiming = true

            surface.PlaySound('garrysmod/save_load1.wav')

            self.animData = { pulse = 1 }
            self.claimPulse = 1
            self.pulse.a = 46
            self.pulseEdge.a = 153
            pluv.anim.Create(self, 0.4, {
                index = 'prem_claim_anim',
                easing = 'outQuad',
                subject = self.animData,
                target = { pulse = 0 },
                think = function()
                    if IsValid(self) then
                        self.claimPulse = self.animData.pulse
                        self.pulse.a = 46 * self.claimPulse
                        self.pulseEdge.a = 153 * self.claimPulse
                    end
                end
            })

            net.Start('CloudPass::ClaimReward')
            net.WriteBool(true)
            net.WriteUInt(v.lvl, 8)
            net.SendToServer()

            timer.Simple(0.4, function()
                if IsValid(fr) and fr:IsVisible() then
                    RebuildPremiumRewards()
                end
            end)
        end

        if (v.model or v.weaponclass) and uprp.AttachRewardModel then premprizes._mdl3d = uprp.AttachRewardModel(premprizes, v.model, v.weaponclass, upui.ScaleW(38), upui.ScaleH(8), upui.ScaleW(190), upui.ScaleH(155), v.isPlayer) end
        fr.listprizeprem:AddPanel(premprizes)
    end

    if savedScroll > 0 then
        fr.listprizeprem:SetScroll(savedScroll)
        fr.listprizeprem.OffsetX = savedScroll
    end
end

local function CloudPass()
    if IsValid(fr) then fr:Remove() end
    local x = upui.ScaleW(395)
    fr = upui.Create('DFrame')
    fr:SetSize(ScrW(), ScrH())
    fr:ShowCloseButton(false)
    fr:SetTitle('')
    fr:SetAlpha(0)
    fr.ActiveTab = 1
    fr.animData = {
        alpha = 0
    }
    pluv.anim.Create(fr, .3, {
        index = 'battlepassopen',
        easing = 'outQuad',
        subject = fr.animData,
        target = {
            alpha = 255
        },
        think = function(animCtx, panel) panel:SetAlpha(animCtx.subject.alpha) end
    })
    fr:MakePopup()
    fr:SetDraggable(false)
    fr.pageShift = 0
    fr.pageTarget = 0
    fr.paged = {}
    fr.stageY = ScrH() - upui.ScaleH(640)
    fr.stage = upui.Create('DPanel', fr)
    fr.stage:SetPos(0, fr.stageY)
    fr.stage:SetSize(ScrW(), ScrH() - fr.stageY)
    fr.stage.Paint = function() end
    function fr:Pin(pnl, sx, sy, page)
        pnl:SetParent(self.stage)
        pnl.homeX = sx
        pnl.homeY = sy - self.stageY
        pnl.page = page
        self.paged[#self.paged + 1] = pnl
        pnl:SetPos(pnl.homeX + (page - 1) * ScrW() - self.pageShift, pnl.homeY)
    end
    function fr:PlacePages()
        local shift = self.pageShift
        local scrW = ScrW()
        for i = 1, #self.paged do
            local pnl = self.paged[i]
            if IsValid(pnl) then
                pnl:SetPos(pnl.homeX + (pnl.page - 1) * scrW - shift, pnl.homeY)
            end
        end
    end
    fr.OnKeyCodePressed = function(self, key)
        if key ~= KEY_ESCAPE then return end
        gui.HideGameUI()
        self:CloseWithAnim()
    end
    fr.Think = function(self)
        if input.IsKeyDown(KEY_ESCAPE) then
            gui.HideGameUI()
            self:CloseWithAnim()
        end
        if self.pageShift == self.pageTarget then return end
        local step = 10 * math.abs(self.pageTarget - self.pageShift) * FrameTime()
        self.pageShift = math.Approach(self.pageShift, self.pageTarget, step)
        if math.abs(self.pageShift - self.pageTarget) < 0.5 then
            self.pageShift = self.pageTarget
        end
        self:PlacePages()
    end
    fr.Paint = function(self,w,h)
        whitemul.a = self:GetAlpha()
        RNDX.DrawMaterial(0, 0, 0, w, h, whitemul, background)
        RNDX.Draw(13, ScrW()-upui.ScaleW(189), upui.ScaleH(49), upui.ScaleW(2), upui.ScaleH(28) ,upui.HexColor('D9D9D9', .15))
        RNDX.DrawCircle(ScrW() - upui.ScaleW(780), upui.ScaleH(64), upui.ScaleH(28), red)
        RNDX.DrawMaterial(0, ScrW() - upui.ScaleW(785), upui.ScaleH(58), upui.ScaleW(10), upui.ScaleH(12), color_white, rub)
        upui.simpleText(string.Comma(LocalPlayer():GetDonateBalance()):Replace(',', '.'), balancefont, ScrW() - upui.ScaleW(808), upui.ScaleH(55), color_white, 2, 0)
        RNDX.DrawMaterial(0, upui.ScaleW(90), upui.ScaleH(42), upui.ScaleW(430), upui.ScaleH(240), whitemul, winterLogo)
        upui.simpleText('пропуск', heroTitleFont, upui.ScaleW(205), upui.ScaleH(175), color_white, 0, 0)
        upui.simpleText('Встречайте зимний боевой пропуск 2026 года! Выполняйте задания и', heroSubFont, upui.ScaleW(102), upui.ScaleH(252), Color(235, 242, 255, self:GetAlpha()), 0, 0)
        upui.simpleText('получайте награды. Вы можете приобрести премиум пропуск, а также бонус', heroSubFont, upui.ScaleW(102), upui.ScaleH(274), Color(235, 242, 255, self:GetAlpha()), 0, 0)
        upui.simpleText('к уровням, чтобы получить ещё больше наград!', heroSubFont, upui.ScaleW(102), upui.ScaleH(296), Color(235, 242, 255, self:GetAlpha()), 0, 0)
    end

    local btnquit = upui.Create('DButton', fr)
    btnquit:SetSize(upui.ScaleW(125), upui.ScaleH(55))
    btnquit:SetPos(ScrW() - upui.ScaleW(170), upui.ScaleH(40))
    btnquit:SetText('')
    btnquit.Paint = function(self,w,h)
        burmaldabox(self, 0, 0, w, h, 6)
        upui.simpleText('Выйти', btnfont, w/2 + upui.ScaleW(5), h/2, semicol, 1, 1)
        RNDX.DrawMaterial(0, upui.ScaleW(30), upui.ScaleH(21), upui.ScaleW(12), upui.ScaleH(12), color_white, cross)
    end
    btnquit.DoClick = function()
        if fr.CloseWithAnim then fr:CloseWithAnim() end
    end

    local btnback = upui.Create('DButton', fr)
    btnback:SetSize(upui.ScaleW(125), upui.ScaleH(55))
    btnback:SetPos(ScrW() - upui.ScaleW(340), upui.ScaleH(40))
    btnback:SetText('')
    btnback.Paint = function(self,w,h)
        burmaldabox(self, 0, 0, w, h, 6)
        upui.simpleText('Назад', btnfont, w/2 + upui.ScaleW(5), h/2, semicol, 1, 1)
        RNDX.DrawMaterial(0, upui.ScaleW(32), upui.ScaleH(20), upui.ScaleW(7), upui.ScaleH(14), color_white, back)
    end
    btnback.DoClick = function()
        if fr.CloseWithAnim then fr:CloseWithAnim() end
        timer.Simple(0.15, function()
            net.Start('CloudPass::BackToF4')
            net.SendToServer()
        end)
    end

    local btnpromo = upui.Create('DButton', fr)
    btnpromo:SetSize(upui.ScaleW(205), upui.ScaleH(55))
    btnpromo:SetPos(ScrW() - upui.ScaleW(570), upui.ScaleH(40))
    btnpromo:SetText('')
    btnpromo.Paint = function(self,w,h)
        burmaldabox(self, 0, 0, w, h, 6)
        upui.simpleText('Ввести промокод', btnfont, w/2 + upui.ScaleW(5), h/2, semicol, 1, 1)
        RNDX.DrawMaterial(0, upui.ScaleW(25), upui.ScaleH(21), upui.ScaleW(13), upui.ScaleH(13), color_white, plus)
    end

    local btndonate = upui.Create('DButton', fr)
    btndonate:SetSize(upui.ScaleW(160), upui.ScaleH(55))
    btndonate:SetPos(ScrW() - upui.ScaleW(750), upui.ScaleH(40))
    btndonate:SetText('')
    btndonate.Paint = function(self,w,h)
        burmaldabox(self, 0, 0, w, h, 6)
        upui.simpleText('Пополнить', btnfont, w/2 + upui.ScaleW(5), h/2, semicol, 1, 1)
        RNDX.DrawMaterial(0, upui.ScaleW(25), upui.ScaleH(21), upui.ScaleW(13), upui.ScaleH(13), color_white, plus)
    end
    btndonate.DoClick = function()
            fr:CloseWithAnim(function()
                RunConsoleCommand('donate')
            end)
    end

    local lvlpanel = upui.Create('DPanel', fr)
    lvlpanel:SetSize(upui.ScaleW(235), upui.ScaleH(85))
    lvlpanel:SetPos(ScrW() - upui.ScaleW(278), upui.ScaleH(120))
    lvlpanel.Paint = function(self, w, h)
        glass(9, 0, 0, w, h)
        RNDX.Draw(9, 0, 0, w, h, upui.HexColor('141414', .45))
        RNDX.DrawOutlined(9, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1.5)

        local cx = upui.ScaleW(40)
        local cy = h / 2
        local rad_c = upui.ScaleH(50)

        if not fr.IsClosing then
            RNDX.DrawCircle(cx, cy, rad_c, color_white, RNDX.BLUR)
        end
        RNDX.DrawCircle(cx, cy, rad_c, clear)
        RNDX.DrawCircleOutlined(cx, cy, rad_c, col_circle_outline, upui.ScaleH(4))

        local lvl = LocalPlayer():CloudPassLVL()
        local nextlvl = lvl + 1
        local exp = LocalPlayer():CloudPassEXP()
        local needexp = 1000
        drawProgressArc(cx, cy, rad_c, math_Clamp(exp / needexp, 0, 1), purple)

        expParts[1].text = exp .. ' / '
        expParts[2].text = needexp

        drawStackedLevel(tostring(lvl), cx, cy, upui.ScaleW(70))
        upui.simpleText('Опыта до уровня ' .. nextlvl .. ':', btnfont, upui.ScaleW(150), h/2.8, color_white, 1, 1)
        upui.DrawMultiColorText(upui.ScaleW(175), h/2 + upui.ScaleH(10), 1, 1, unpack(expParts))
        RNDX.DrawMaterial(0, upui.ScaleW(205), upui.ScaleH(46), upui.ScaleW(14), upui.ScaleH(12), color_white, expmat)
    end

    fr.basicprize = upui.Create('DPanel', fr.stage)
    fr.basicprize:SetSize(upui.ScaleW(55), upui.ScaleH(210))
    fr:Pin(fr.basicprize, upui.ScaleW(40), upui.ScaleH(550), 1)
    fr.basicprize.Paint = function(self,w,h)
        glass(6, 0, 0, w, h)
        RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
        RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
        RNDX.DrawCircle(upui.ScaleW(26), upui.ScaleH(30), upui.ScaleH(22), purple)
        RNDX.DrawMaterial(0, upui.ScaleW(20), upui.ScaleH(25), upui.ScaleW(12), upui.ScaleH(10), color_white, yes)
        DrawVerticalText(self, 'Обычный', btnfont, w / 2, h / 2 + upui.ScaleH(50), semicol)
    end

    local haveprem = LocalPlayer():CloudPassPrem()
    fr.premprize = upui.Create('DPanel', fr.stage)
    fr.premprize:SetSize(upui.ScaleW(55), upui.ScaleH(210))
    fr:Pin(fr.premprize, upui.ScaleW(40), upui.ScaleH(790), 1) 
    fr.premprize.Paint = function(self, w, h)
        glass(6, 0, 0, w, h)
        RNDX.Draw(6, 0, 0, w, h, haveprem and purple or dark45)
        RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)
        if haveprem then
            RNDX.DrawCircle(upui.ScaleW(26), upui.ScaleH(30), upui.ScaleH(22), color_white)
            RNDX.DrawMaterial(0, upui.ScaleW(20), upui.ScaleH(25), upui.ScaleW(12), upui.ScaleH(10), purple, yes)
        else
            RNDX.DrawCircle(upui.ScaleW(26), upui.ScaleH(30), upui.ScaleH(22), stroke)
            RNDX.DrawMaterial(0, upui.ScaleW(21), upui.ScaleH(25), upui.ScaleW(10), upui.ScaleH(10), color_white, no)
        end
        DrawVerticalText(self, 'Премиум', btnfont, w / 2, h / 2 + upui.ScaleH(50), semicol)
    end

    local dokonca = {
        {
            text = 'Событие завершится через: ',
            font = btnfont,
            color = semicol
        },
        {
            text = (function() local now = os.time() local dt = os.date('*t', now) local yr = (dt.month > 2 or (dt.month == 2 and dt.day >= 28)) and (dt.year + 1) or dt.year local target = os.time({year = yr, month = 2, day = 28, hour = 23, min = 59, sec = 59}) local days = math.max(0, math.ceil((target - now) / 86400)) return days .. ' ' .. upui.Pluralize(days, 'день', 'дня', 'дней') end)(),
            font = btnfont,
            color = color_white
        },
    }

    local paneltime = upui.Create('DPanel', fr)
    paneltime:SetSize(upui.ScaleW(340), upui.ScaleH(50))
    paneltime:SetPos(upui.ScaleW(40), upui.ScaleH(470)) 
    paneltime.Paint = function(self,w,h)
        glass(6, 0, 0, w, h)
        RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
        RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
        upui.DrawMultiColorText(w/2, h/2, 1, 1, unpack(dokonca))
    end

    for k,v in pairs(vkladki) do
        local vkladka = upui.Create('DButton', fr)
        local vw = upui.GetTextWide(btnfont, v.name)
        vkladka:SetSize(vw + upui.ScaleW(60), upui.ScaleH(50))
        vkladka:SetPos(x, upui.ScaleH(470))
        vkladka:SetText('')
        vkladka.blend = { f = k == 1 and 1 or 0 }
        vkladka.hotf = { a = 0 }
        vkladka.DoClick = function()
            if fr.ActiveTab == k then return end
            v.callback(fr)
            fr.ActiveTab = k
            fr.pageTarget = (k - 1) * ScrW()
        end
        vkladka.Paint = function(self,w,h)
            local is_active = (fr.ActiveTab == k)
            if self.on ~= is_active then
                self.on = is_active
                pluv.anim.Create(self, 0.28, {
                    index = 'bp_tab',
                    easing = 'outCubic',
                    subject = self.blend,
                    target = { f = is_active and 1 or 0 },
                })
            end
            local hovered = self:IsHovered() and not is_active
            if self.hot ~= hovered then
                self.hot = hovered
                pluv.anim.Create(self, 0.25, {
                    index = 'bp_tab_hov',
                    easing = 'outCubic',
                    subject = self.hotf,
                    target = { a = hovered and 1 or 0 },
                })
            end
            local f = self.blend.f
            glass(6, 0, 0, w, h)
            RNDX.Draw(6, 0, 0, w, h, dark45)
            if self.hotf.a > 0 then
                wash.a = 28 * self.hotf.a
                RNDX.Draw(6, 0, 0, w, h, wash)
            end
            if f > 0 then
                purplemul.a = 255 * f
                RNDX.Draw(6, 0, 0, w, h, purplemul)
            end
            RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)
            upui.simpleText(v.name, btnfont, w/2, h/2, (f > 0.5 or self.hotf.a > 0.5) and color_white or semicol, 1, 1)
        end
        x = x + vw + upui.ScaleW(80)
    end

    RebuildFreeRewards()
    RebuildPremiumRewards()

    fr.showexp = function()
        if IsValid(fr.pnlexp) then fr.pnlexp:Remove() end

        fr.pnlexp = upui.Create('DPanel', fr.stage)
        fr.pnlexp:SetSize(ScrW() - upui.ScaleW(200), upui.ScaleH(440))
        fr:Pin(fr.pnlexp, upui.ScaleW(40), ScrH() - upui.ScaleH(540), 2)
        fr.pnlexp.Paint = function(self,w,h) end

        fr.pnlexp.buy = upui.Create('DPanel', fr.pnlexp)
        fr.pnlexp.buy:SetWide(upui.ScaleW(320))
        fr.pnlexp.buy:Dock(LEFT)
        fr.pnlexp.buy.Paint = function(self,w,h)
            glass(6, 0, 0, w, h)
            RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
            RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
            upui.simpleText('Подробнее', btnfont, w/2, upui.ScaleH(35), semicol, 1,1 )
            RNDX.DrawMaterial(0, w/2 + upui.ScaleW(45), upui.ScaleH(29), upui.ScaleW(14), upui.ScaleH(14), semicol, cool)

            glass(6, w/2-upui.ScaleW(100), upui.ScaleH(125), upui.ScaleW(190), upui.ScaleH(50))
            RNDX.Draw(6, w/2-upui.ScaleW(100), upui.ScaleH(125), upui.ScaleW(190), upui.ScaleH(50), upui.HexColor('141414', .45))
            RNDX.DrawOutlined(6, w/2-upui.ScaleW(100), upui.ScaleH(125), upui.ScaleW(190), upui.ScaleH(50), upui.HexColor('FFFFFF', .1), 1)
            upui.simpleText('Обычный пропуск', btnfont, w/2 - upui.ScaleW(20), upui.ScaleH(150), semicol, 1,1 )
            RNDX.DrawCircle(w - upui.ScaleW(90) ,upui.ScaleH(150),upui.ScaleH(22), purple)
            RNDX.DrawMaterial(0, w - upui.ScaleW(96) ,upui.ScaleH(145), upui.ScaleW(12), upui.ScaleH(10), color_white, yes)

            RNDX.Draw(6, w/2-upui.ScaleW(100), upui.ScaleH(195), upui.ScaleW(190), upui.ScaleH(50), purple)
            RNDX.DrawOutlined(6, w/2-upui.ScaleW(100), upui.ScaleH(195), upui.ScaleW(190), upui.ScaleH(50), stroke, 1)
            upui.simpleText('Премиум пропуск', btnfont, w/2 - upui.ScaleW(20), upui.ScaleH(220), color_white, 1,1 )
            RNDX.DrawCircle(w - upui.ScaleW(90) ,upui.ScaleH(220),upui.ScaleH(22), color_white)
            RNDX.DrawMaterial(0, w - upui.ScaleW(96) ,upui.ScaleH(215), upui.ScaleW(12), upui.ScaleH(10), purple, yes)
        end

        fr.pnlexp.buy.btn = upui.Create('DButton', fr.pnlexp.buy)
        fr.pnlexp.buy.btn:SetSize(upui.ScaleW(260), upui.ScaleH(55))
        fr.pnlexp.buy.btn:SetPos(upui.ScaleW(30), upui.ScaleH(350))
        fr.pnlexp.buy.btn:SetText('')
        fr.pnlexp.buy.btn:SetZPos(5)
        ArmHover(fr.pnlexp.buy.btn, 0.25, 'outCubic')
        fr.pnlexp.buy.btn.Paint = function(self,w,h)
            local t = self.hover or 0
            RNDX.Draw(6, 0, 0, w, h, purple)
            wash.a = 90 * t
            RNDX.Draw(6, 0, 0, w, h, wash)
            RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)
            upui.simpleText('Приобрести за 1500', btnfont, w/2 - upui.ScaleW(10), h/2, color_white, 1, 1)
            RNDX.DrawCircle(w/2 + upui.ScaleW(80), h/2, upui.ScaleH(22), pay)
            RNDX.DrawMaterial(0, w/2 + upui.ScaleW(76), h/2 - upui.ScaleH(5), upui.ScaleW(8), upui.ScaleH(10), color_white, rub)
        end
        fr.pnlexp.buy.btn.DoClick = function()
            AskBuy('Приобрести премиум пропуск за 1500', 'Приобрести', function()
                PassPay(premId)
            end)
        end

        for k,v in ipairs(expsell) do
            fr.pnlexp.exptosell = upui.Create('DPanel', fr.pnlexp)
            fr.pnlexp.exptosell:Dock(LEFT)
            fr.pnlexp.exptosell:DockMargin(upui.ScaleW(27), 0, 0, 0)
            fr.pnlexp.exptosell:SetWide(upui.ScaleW(325))
        
            fr.pnlexp.exptosell.Paint = function(self,w,h)
                glass(6, 0, 0, w, h)
                RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
                RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
                upui.simpleText('Вы получите выгоду в размере:', btnfont, w/2, upui.ScaleH(35), semicol, 1, 1)

                RNDX.Rect(w/2 - upui.ScaleW(60), upui.ScaleH(60), upui.ScaleW(125), upui.ScaleH(35))
                    :Rad(upui.ScaleH(6))
                    :Shadow(upui.ScaleH(20.4), 0, 0, 0)
                    :Color(purple74)
                    :Draw()

                RNDX.Draw(upui.ScaleH(6), w/2-upui.ScaleW(60), upui.ScaleH(60), upui.ScaleW(125), upui.ScaleH(35), purple)
                RNDX.DrawOutlined(upui.ScaleH(6), w/2-upui.ScaleW(60), upui.ScaleH(60), upui.ScaleW(125), upui.ScaleH(35), stroke, 1)
                upui.simpleText('БОНУС +' .. v.bonus .. '%', btnfont, w/2, upui.ScaleH(78), color_white, 1, 1)
                RNDX.DrawMaterial(0, w/2 - upui.ScaleW(90), upui.ScaleH(120), upui.ScaleW(190), upui.ScaleH(190), color_white, v.img)
                upui.simpleText(v.exp, costofnt, w/2 - upui.ScaleW(10), upui.ScaleH(325), color_white, 1, 1)
                RNDX.DrawMaterial(0, w/2 - upui.ScaleW(10) + self.tw/2 + upui.ScaleW(5), upui.ScaleH(312), upui.ScaleW(26), upui.ScaleH(23), color_white, expmat)
            end

            fr.pnlexp.exptosell.buybtn = upui.Create('DButton', fr.pnlexp.exptosell)
            fr.pnlexp.exptosell.buybtn:SetSize(upui.ScaleW(260), upui.ScaleH(55))
            fr.pnlexp.exptosell.buybtn:SetPos(upui.ScaleW(35), upui.ScaleH(360))
            fr.pnlexp.exptosell.buybtn:SetText('')
            fr.pnlexp.exptosell.buybtn:SetZPos(5)
            fr.pnlexp.exptosell.buybtn.cap = 'Приобрести за ' .. v.cost
            fr.pnlexp.exptosell.buybtn.tw = upui.GetTextWide(btnfont, fr.pnlexp.exptosell.buybtn.cap)
            fr.pnlexp.exptosell.tw = upui.GetTextWide(costofnt, v.exp)
            ArmHover(fr.pnlexp.exptosell.buybtn, 0.25, 'outCubic')
            fr.pnlexp.exptosell.buybtn.Paint = function(self,w,h)
                local t = self.hover or 0
                RNDX.Draw(6, 0, 0, w, h, purple)
                wash.a = 90 * t
                RNDX.Draw(6, 0, 0, w, h, wash)
                RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)
                upui.simpleText(self.cap, btnfont, w/2 - upui.ScaleW(10), h/2, color_white, 1, 1)
                RNDX.DrawCircle(w/2 + upui.ScaleW(5) + self.tw/2, h/2, upui.ScaleH(22), pay)
                RNDX.DrawMaterial(0, w/2 + upui.ScaleW(1) + self.tw/2, h/2 - upui.ScaleH(5), upui.ScaleW(8), upui.ScaleH(10), color_white, rub)
            end
            local pack = v
            fr.pnlexp.exptosell.buybtn.DoClick = function()
                AskBuy('Приобрести ' .. pack.exp .. ' опыта за ' .. pack.cost, 'Приобрести', function()
                    PassPay(pack.donate)
                end)
            end
        end
    end

    fr.showtasks = function()
        if IsValid(fr.pnltasks) then
            fr.pnltasks:Remove()
        end
        if IsValid(fr.tasktime) then
            fr.tasktime:Remove()
        end
        if IsValid(fr.taskbar) then
            fr.taskbar:Remove()
        end

        fr.pnltasks = upui.Create('bp.scroll', fr.stage)
        fr.pnltasks:SetSize(ScrW() - upui.ScaleW(80), upui.ScaleH(450))
        fr:Pin(fr.pnltasks, upui.ScaleW(40), ScrH() - upui.ScaleH(530), 3)
        fr.pnltasks:SetOverlap(-upui.ScaleW(20))
        fr.tasktime = upui.Create('DPanel', fr.stage)
        fr.tasktime:SetSize(upui.ScaleW(275), upui.ScaleH(50))
        fr:Pin(fr.tasktime, ScrW() - upui.ScaleW(315), ScrH() - upui.ScaleH(600), 3)
        fr.taskbar = upui.Create('DPanel', fr.stage)
        fr.taskbar:SetSize(upui.ScaleW(1840), upui.ScaleH(6))
        fr:Pin(fr.taskbar, upui.ScaleW(40), ScrH() - upui.ScaleH(28), 3)
        fr.taskbar.Paint = function(self, w, h)
            RNDX.Draw(35, 0, 0, w, h, dark45)
            RNDX.DrawOutlined(35, 0, 0, w, h, stroke, 1)
            local sc = fr.pnltasks
            if not IsValid(sc) or not IsValid(sc.pnlCanvas) then return end
            local maxScroll = math.max(0, sc.pnlCanvas:GetWide() - sc:GetWide())
            local frac = 0
            if maxScroll > 0 then
                frac = sc.OffsetX / maxScroll
            end
            RNDX.Draw(35, (w - math.min(w, upui.ScaleW(1364))) * frac, 0, math.min(w, upui.ScaleW(1364)), h, purple)
            RNDX.DrawOutlined(35, (w - math.min(w, upui.ScaleW(1364))) * frac, 0, math.min(w, upui.ScaleW(1364)), h, stroke, 1)
        end
        fr.tasktime.clock = {
            { text = 'Задания обновятся через: ', font = btnfont, color = semicol },
            { text = '00:00', font = btnfont, color = color_white },
        }
        fr.tasktime.Paint = function(self,w,h)
            glass(6, 0, 0, w, h)
            RNDX.Draw(6, 0, 0, w, h, dark45)
            RNDX.DrawOutlined(6, 0, 0, w, h, stroke, 1)

            local remaining = uprp.GetSecondsUntilBPReset(LocalPlayer())
            local hours = math.floor(remaining / 3600)
            local mins = math.floor((remaining / 60) % 60)
            self.clock[2].text = string.format('%02d:%02d', hours, mins)
            upui.DrawMultiColorText(w / 2, h / 2, 1, 1, unpack(self.clock))
        end
        
        local tasks = uprp.GetDailyTasks()
        local num_tasks = #tasks

        local function ShowRerollConfirmation(task)
            local blocker = upui.Create('DPanel', fr)
            blocker:SetSize(fr:GetWide(), fr:GetTall())
            blocker:SetPos(0, 0)
            blocker.animData = {
                progress = 0
            }

            local w = upui.ScaleW(390)
            local lines = string.Wrap(minifont, task.desc, w - upui.ScaleW(40))
            local th = draw.GetFontHeight(minifont)
            local h = upui.ScaleH(50) + #lines * th + upui.ScaleH(50)

            local card = upui.Create('DPanel', blocker)
            card:SetSize(w, h)

            local no = upui.Create('DButton', blocker)
            no:SetSize((w - upui.ScaleW(10)) / 2, upui.ScaleH(42))
            no:SetText('')

            local yes = upui.Create('DButton', blocker)
            yes:SetSize((w - upui.ScaleW(10)) / 2, upui.ScaleH(42))
            yes:SetText('')

            local y = (fr:GetTall() - h) / 2
            local by = fr:GetTall() / 2 + h / 2 + upui.ScaleH(15)

            local function UpdatePositions()
                local p = blocker.animData.progress
                local slide = upui.ScaleH(20) * (1 - p)
                card:SetPos((fr:GetWide() - w) / 2, y + slide)
                no:SetPos(fr:GetWide() / 2 - (w + upui.ScaleW(10)) / 2, by + slide)
                yes:SetPos(fr:GetWide() / 2 + upui.ScaleW(5), by + slide)
            end

            UpdatePositions()

            pluv.anim.Create(blocker, 0.25, {
                index = 'reroll_modal_anim',
                easing = 'outCubic',
                subject = blocker.animData,
                target = {
                    progress = 1
                },
                think = function()
                    if not IsValid(blocker) then return end
                    UpdatePositions()
                end
            })

            local isClosing = false
            local function CloseModal(callback)
                if isClosing then return end
                isClosing = true
                pluv.anim.Create(blocker, 0.18, {
                    index = 'reroll_modal_anim',
                    easing = 'outQuad',
                    subject = blocker.animData,
                    target = {
                        progress = 0
                    },
                    think = function()
                        if not IsValid(blocker) then return end
                        UpdatePositions()
                    end,
                    onComplete = function()
                        if IsValid(blocker) then blocker:Remove() end
                        if callback then callback() end
                    end
                })
            end

            blocker.Paint = function(self, w, h)
                local p = self.animData.progress
                local oldMul = surface.GetAlphaMultiplier()
                surface.SetAlphaMultiplier(oldMul * p)

                RNDX.Draw(0, 0, 0, w, h, upui.HexColor('0A0505', .9))
                
                DrawPrice(w, h / 2 - upui.ScaleH(90) + upui.ScaleH(20) * (1 - p), 'Сменить это задание за 50', taskname)

                surface.SetAlphaMultiplier(oldMul)
            end

            card.Paint = function(self, w, h)
                local oldMul = surface.GetAlphaMultiplier()
                surface.SetAlphaMultiplier(oldMul * blocker.animData.progress)

                glass(6, 0, 0, w, h)
                RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
                RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)

                upui.simpleText(task.title, taskname, upui.ScaleW(20), upui.ScaleH(20), color_white, 0, 0)

                for idx, line in ipairs(lines) do
                    upui.simpleText(line, minifont, upui.ScaleW(20), upui.ScaleH(50) + (idx - 1) * th, semicol, 0, 0)
                end

                local ratio = math.Clamp(task.current / task.need, 0, 1)
                RNDX.Draw(4, upui.ScaleW(20), h - upui.ScaleH(30), w - upui.ScaleW(90), upui.ScaleH(6), upui.HexColor('FFFFFF', .05))
                if ratio > 0 then
                    local bar_color = purple
                    RNDX.Draw(4, upui.ScaleW(20), h - upui.ScaleH(30), (w - upui.ScaleW(90)) * ratio, upui.ScaleH(6), bar_color)
                    RNDX.DrawOutlined(4, upui.ScaleW(20), h - upui.ScaleH(30), (w - upui.ScaleW(90)) * ratio, upui.ScaleH(6), upui.HexColor('FFFFFF', .1), 1)
                end

                upui.DrawMultiColorText(w - upui.ScaleW(60), h - upui.ScaleH(36), 0, 0,
                    { text = tostring(task.current), font = minifont, color = color_white },
                    { text = ' / ' .. task.need, font = minifont, color = upui.HexColor('FFFFFF', .5) }
                )

                surface.SetAlphaMultiplier(oldMul)
            end

            no.Paint = function(self, w, h)
                local oldMul = surface.GetAlphaMultiplier()
                surface.SetAlphaMultiplier(oldMul * blocker.animData.progress)

                if not self.hover_overlay then
                    self.hover_overlay = { a = 0 }
                    self.hovcol = Color(255, 255, 255, 0)
                end

                local hovered = self:IsHovered()
                if self.last_hovered ~= hovered then
                    self.last_hovered = hovered

                    pluv.anim.Create(self, 0.3, { 
                        index = 'btn_cancel_hover',
                        subject = self.hover_overlay,
                        target = { a = hovered and 0.05 or 0 }, 
                        easing = 'outQuad'
                    })
                end

                glass(6, 0, 0, w, h)
                RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))

                if self.hover_overlay.a > 0 then
                    self.hovcol.a = 255 * self.hover_overlay.a
                    RNDX.Draw(6, 0, 0, w, h, self.hovcol)
                end

                RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
                upui.simpleText('Отмена', minifont, w / 2, h / 2, color_white, 1, 1)

                surface.SetAlphaMultiplier(oldMul)
            end
            no.DoClick = function()
                CloseModal()
            end

            yes.Paint = function(self, w, h)
                local oldMul = surface.GetAlphaMultiplier()
                surface.SetAlphaMultiplier(oldMul * blocker.animData.progress)

                burmaldabox(self, 0, 0, w, h, 6)
                upui.simpleText('Сменить задание', minifont, w / 2, h / 2, self:IsHovered() and color_white or upui.HexColor('FFFFFF', .5), 1, 1)

                surface.SetAlphaMultiplier(oldMul)
            end
            yes.DoClick = function()
                net.Start('CloudPass::RerollTask')
                net.WriteUInt(task.id, 8)
                net.SendToServer()

                CloseModal(function()
                    timer.Simple(0.2, function()
                        if IsValid(fr) and fr:IsVisible() then
                            fr.showtasks()
                        end
                    end)
                end)
            end
        end
    
        for i = 1, num_tasks, 2 do
            local col = upui.Create('DPanel', fr.pnltasks)
            col:SetSize(upui.ScaleW(390), upui.ScaleH(450))
            col.Paint = nil 
            
            fr.pnltasks:AddPanel(col)

            local t1 = tasks[i]
            local task1 = upui.Create('DPanel', col)
            task1:SetSize(upui.ScaleW(390), upui.ScaleH(210))
            task1:SetPos(0, 0)
            task1.Paint = function(self, w, h)
                glass(6, 0, 0, w, h)
                RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
                RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
                upui.simpleText(t1.title, taskname, upui.ScaleW(20), upui.ScaleH(20), color_white, 0, 0)

                if not self.lines then
                    self.lines = string.Wrap(minifont, t1.desc, w - upui.ScaleW(40))
                    self.th = draw.GetFontHeight(minifont)
                    self.rows = {
                        { text = 'Прогресс: ', font = minifont, color = semicol },
                        { text = '', font = minifont, color = color_white },
                        { text = '', font = minifont, color = semicol },
                    }
                end
                for idx, line in ipairs(self.lines) do
                    upui.simpleText(line, minifont, upui.ScaleW(20), upui.ScaleH(50) + (idx - 1) * self.th, semicol, 0, 0)
                end

                local ratio = math_Clamp(t1.current / t1.need, 0, 1)
                RNDX.Draw(4, upui.ScaleW(20), h - upui.ScaleH(30), w - upui.ScaleW(90), upui.ScaleH(6), white05)
                if ratio > 0 then
                    RNDX.Draw(4, upui.ScaleW(20), h - upui.ScaleH(30), (w - upui.ScaleW(90)) * ratio, upui.ScaleH(6), purple)
                    RNDX.DrawOutlined(4, upui.ScaleW(20), h - upui.ScaleH(30), (w - upui.ScaleW(90)) * ratio, upui.ScaleH(6), stroke, 1)
                end

                self.rows[2].text = tostring(t1.current)
                self.rows[3].text = ' / ' .. t1.need
                upui.DrawMultiColorText(upui.ScaleW(20), h - upui.ScaleH(50), 0, 0, unpack(self.rows))
            end

            local btn1 = upui.Create('DButton', task1)
            btn1:SetSize(upui.ScaleW(40), upui.ScaleH(40))
            btn1:SetPos(task1:GetWide() - upui.ScaleW(60), task1:GetTall() - upui.ScaleH(50))
            btn1:SetText('')
            btn1.hover = 0
            btn1.spin = 0
            btn1.tint = Color(semicol.r, semicol.g, semicol.b, 255)
            btn1.OnCursorEntered = function(self)
                pluv.anim.Create(self, 0.25, { index = 'bp_hov', easing = 'outCubic', subject = self, target = { hover = 1 } })
                pluv.anim.Create(self, 0.8, { index = 'bp_spin', easing = 'outCubic', subject = self, target = { spin = self.spin + 360 } })
            end
            btn1.OnCursorExited = function(self)
                pluv.anim.Create(self, 0.3, { index = 'bp_hov', easing = 'outCubic', subject = self, target = { hover = 0 } })
            end
            btn1.Paint = function(self, w, h)
                local t = self.hover or 0
                wash.a = 13 + 40 * t
                RNDX.Draw(6, 0, 0, w, h, wash)
                self.tint.r = Lerp(t, semicol.r, 255)
                self.tint.g = Lerp(t, semicol.g, 255)
                self.tint.b = Lerp(t, semicol.b, 255)
                RNDX.Rect((w - upui.ScaleW(16)) * 0.5, (h - upui.ScaleH(16)) * 0.5, upui.ScaleW(16), upui.ScaleH(16))
                    :Rotation(self.spin or 0)
                    :Material(refreshicon)
                    :Color(self.tint)
                    :Draw()
            end
            btn1.DoClick = function()
                ShowRerollConfirmation(t1)
            end

            local t2 = tasks[i + 1]
            if t2 then
                local task2 = upui.Create('DPanel', col)
                task2:SetSize(upui.ScaleW(390), upui.ScaleH(210))
                task2:SetPos(0, upui.ScaleH(240)) 
                task2.Paint = function(self, w, h)
                    glass(6, 0, 0, w, h)
                    RNDX.Draw(6, 0, 0, w, h, upui.HexColor('141414', .45))
                    RNDX.DrawOutlined(6, 0, 0, w, h, upui.HexColor('FFFFFF', .1), 1)
                    upui.simpleText(t2.title, taskname, upui.ScaleW(20), upui.ScaleH(20), color_white, 0, 0)

                    if not self.lines then
                        self.lines = string.Wrap(minifont, t2.desc, w - upui.ScaleW(40))
                        self.th = draw.GetFontHeight(minifont)
                        self.rows = {
                            { text = 'Прогресс: ', font = minifont, color = semicol },
                            { text = '', font = minifont, color = color_white },
                            { text = '', font = minifont, color = semicol },
                        }
                    end
                    for idx, line in ipairs(self.lines) do
                        upui.simpleText(line, minifont, upui.ScaleW(20), upui.ScaleH(50) + (idx - 1) * self.th, semicol, 0, 0)
                    end

                    local ratio = math_Clamp(t2.current / t2.need, 0, 1)
                    RNDX.Draw(4, upui.ScaleW(20), h - upui.ScaleH(30), w - upui.ScaleW(100), upui.ScaleH(6), white05)
                    if ratio > 0 then
                        RNDX.Draw(4, upui.ScaleW(20), h - upui.ScaleH(30), (w - upui.ScaleW(100)) * ratio, upui.ScaleH(6), purple)
                        RNDX.DrawOutlined(4, upui.ScaleW(20), h - upui.ScaleH(30), (w - upui.ScaleW(100)) * ratio, upui.ScaleH(6), stroke, 1)
                    end

                    self.rows[2].text = tostring(t2.current)
                    self.rows[3].text = ' / ' .. t2.need
                    upui.DrawMultiColorText(upui.ScaleW(20), h - upui.ScaleH(50), 0, 0, unpack(self.rows))
                end

                local btn2 = upui.Create('DButton', task2)
                btn2:SetSize(upui.ScaleW(40), upui.ScaleH(40))
                btn2:SetPos(task2:GetWide() - upui.ScaleW(60), task2:GetTall() - upui.ScaleH(60))
                btn2:SetText('')
                btn2.hover = 0
                btn2.spin = 0
                btn2.tint = Color(semicol.r, semicol.g, semicol.b, 255)
                btn2.OnCursorEntered = function(self)
                    pluv.anim.Create(self, 0.25, { index = 'bp_hov', easing = 'outCubic', subject = self, target = { hover = 1 } })
                    pluv.anim.Create(self, 0.8, { index = 'bp_spin', easing = 'outCubic', subject = self, target = { spin = self.spin + 360 } })
                end
                btn2.OnCursorExited = function(self)
                    pluv.anim.Create(self, 0.3, { index = 'bp_hov', easing = 'outCubic', subject = self, target = { hover = 0 } })
                end
                btn2.Paint = function(self, w, h)
                    local t = self.hover or 0
                    wash.a = 13 + 40 * t
                    RNDX.Draw(6, 0, 0, w, h, wash)
                    self.tint.r = Lerp(t, semicol.r, 255)
                    self.tint.g = Lerp(t, semicol.g, 255)
                    self.tint.b = Lerp(t, semicol.b, 255)
                    RNDX.Rect((w - upui.ScaleW(16)) * 0.5, (h - upui.ScaleH(16)) * 0.5, upui.ScaleW(16), upui.ScaleH(16))
                        :Rotation(self.spin or 0)
                        :Material(refreshicon)
                        :Color(self.tint)
                        :Draw()
                end
                btn2.DoClick = function()
                    ShowRerollConfirmation(t2)
                end
            end
        end
    end

    fr.CloseWithAnim = function(self)
        if self.IsClosing then return end
        self.IsClosing = true
        self:SetMouseInputEnabled(false)
        self:SetKeyboardInputEnabled(false)
        pluv.anim.Create(self, 0.4, {
            index = 'battlepassclose',
            easing = 'outSine',
            subject = self.animData,
            target = {
                alpha = 0
            },
            think = function(animCtx, panel) panel:SetAlpha(animCtx.subject.alpha) end,
            onComplete = function(animCtx, panel) if IsValid(panel) then panel:Remove() end end
        })
    end
end

concommand.Add('cloudpass', CloudPass)