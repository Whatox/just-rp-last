-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\cases\\cl_casestab.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local icon = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_case.png') or Material('icon16/box.png'))
local statfont, smallinfo = upui.Font('Gilroy-Medium@32'), upui.Font('Gilroy-Medium@14')
local basicfont = upui.Font('Gilroy SemiBold@19')
local limitfont = upui.Font('Gilroy SemiBold@14')
local titlefont = upui.Font('Gilroy SemiBold@26')
local opencase, buycase = upui.Font('Gilroy SemiBold@18'), upui.Font('Gilroy-Medium@18')
local boxtitlefont = upui.Font('Gilroy SemiBold@18')
local boxdescfont = upui.Font('Gilroy-Medium@15')
local ownedfont = upui.Font('Gilroy SemiBold@15')

local bgcolor = upui.HexColor('141414', .45)
local outlinecolor = upui.HexColor('FFFFFF', .1)
local softwhite = upui.HexColor('FFFFFF', .5)
local weakwhite = upui.HexColor('FFFFFF', .03)
local accentcolor = upui.HexColor('C23838')
local colCardHover = upui.HexColor('202020', .7)
local colBtnHover = upui.HexColor('E04040')

local govnocolor = softwhite
local rub = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_ruble.png') or Material('icon16/box.png'))
local backicon = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_back.png') or Material('icon16/box.png'))
local marker = (CLIENT and uprp.GetWebMat and uprp.GetWebMat('cloud_ui_marker.png') or Material('icon16/box.png'))
local scrollsound = 'ui/buttonrollover.wav'
local PANEL = {}

function PANEL:Init()
    self.Min = 1
    self.Max = 99
    self.Value = 1
    self.smoothFrac = 0
    self.Drag = false
    self:SetMouseInputEnabled(true)
end

function PANEL:SetMinMax(min, max)
    self.Min = min or 1
    self.Max = max or 99
    self:SetValue(self.Value)
end

function PANEL:SetValue(value)
    local old = self.Value
    self.Value = math.Clamp(math.Round(tonumber(value) or self.Min), self.Min, self.Max)

    if old ~= self.Value and self.OnValueChanged then
        self:OnValueChanged(self.Value)
    end
end

function PANEL:GetValue()
    return self.Value
end

function PANEL:UpdateValue(x)
    self:SetValue(self.Min + (self.Max - self.Min) * math.Clamp(x / self:GetWide(), 0, 1))
end

function PANEL:OnMousePressed()
    self.Drag = true
    self:MouseCapture(true)

    local x = self:LocalCursorPos()
    self:UpdateValue(x)
end

function PANEL:OnMouseReleased()
    self.Drag = false
    self:MouseCapture(false)
end

function PANEL:OnCursorMoved(x)
    if self.Drag then
        self:UpdateValue(x)
    end
end

function PANEL:Think()
    self.smoothFrac = Lerp(FrameTime() * 18, self.smoothFrac, self.Max == self.Min and 0 or (self.Value - self.Min) / (self.Max - self.Min))
end

function PANEL:Paint(w, h)
    DisableClipping(true)

    RNDX.Draw(3, 0, (h - upui.ScaleH(6)) * 0.5, w, upui.ScaleH(6), weakwhite)

    if self.smoothFrac > 0 then
        RNDX.Draw(3, 0, (h - upui.ScaleH(6)) * 0.5, math.floor(w * self.smoothFrac), upui.ScaleH(6), accentcolor)
    end

    RNDX.DrawCircle(math.floor(w * self.smoothFrac), h * 0.5, upui.ScaleH(8), color_white)

    DisableClipping(false)
end

vgui.Register('upui.CaseSlider', PANEL, 'DPanel')

uprp.cases.ownedCache = uprp.cases.ownedCache or {}

function uprp.cases.GetOwned(id)
    return uprp.cases.ownedCache[id] or 0
end

for _, rar in pairs(uprp.cases.rarity) do
    if not rar.clr then
        rar.clr = upui.HexColor(rar.clrHex)
    end

    if not rar.mat then
        rar.mat = uprp.GetWebMat(rar.matPath)
    end
end

uprp.cases.effectCache = uprp.cases.effectCache or {}

function uprp.cases.PrewarmWinEffect(effect)
    effect = effect or uprp.cases.GetWinEffect()
    local path = effect.path
    local mats = effect.mats
    for i = 1, effect.frames do
        if not mats[i] then
            mats[i] = Material(path .. string.format('%04d', i) .. '.png', 'smooth mips')
        end
    end
end

function uprp.cases.GetWinEffect()
    local data = uprp.cases.winEffect
    local effect = uprp.cases.effectCache[data.path]

    if not effect then
        effect = {
            path = data.path,
            frames = data.frames,
            fps = data.fps,
            loop = data.loop,
            mats = {}
        }

        uprp.cases.effectCache[data.path] = effect
        uprp.cases.PrewarmWinEffect(effect)
    end

    return effect
end

timer.Simple(1, function()
    uprp.cases.GetWinEffect()
end)

net.Receive('CloudCases::Sync', function()
    uprp.cases.ownedCache = {}

    for i = 1, net.ReadUInt(16) do
        uprp.cases.ownedCache[net.ReadUInt(16)] = net.ReadUInt(16)
    end
end)

net.Receive('CloudCases::Notify', function()
    local text = net.ReadString()
    local detail = f4menu and f4menu.caseDetail

    if IsValid(detail) then
        detail.WaitingOpen = false
        detail:AbortOpen()
    end
        notification.AddLegacy(text, NOTIFY_GENERIC, 4)
end)

net.Receive('CloudCases::OpenResult', function()
    local id = net.ReadUInt(16)
    local prizeId = net.ReadUInt(16)
    local detail = f4menu and f4menu.caseDetail

    if IsValid(detail) and detail.CaseId == id then
        detail.WaitingOpen = false
        detail:StartOpen(prizeId)
    end
end)

upui.f4.buttons[10] = {name = "Кейсы", icon = icon, func = function()
    if IsValid(f4menu.base) then f4menu.base:Remove() end

    f4menu.base = vgui.Create("DPanel", f4menu)
    f4menu.base:Dock(FILL)
    f4menu.base:SetAlpha(0)
    f4menu.base:AlphaTo(255, 0.4)
    f4menu.base.Paint = function(self, w, h) end
    f4menu.base.PaintOver = function(self, w, h)
        if f4menu._embeddedInF4 then return end
        upui.simpleText('Кейсы', statfont, upui.ScaleW(20), upui.ScaleH(50), color_white, 0, 3)
        upui.simpleText('Открывай кейсы и получай редкие предметы.', smallinfo, upui.ScaleW(23), upui.ScaleH(90), govnocolor, 0, 3)
        upui.simpleText('Каждый кейс - шанс выбить что-то ценное', smallinfo, upui.ScaleW(23), upui.ScaleH(105), govnocolor, 0, 3)
    end

    local view = upui.Create('DPanel', f4menu.base)
    view:Dock(FILL)
    view:DockMargin(f4menu._embeddedInF4 and 0 or 20, f4menu._embeddedInF4 and 6 or 140, f4menu._embeddedInF4 and 0 or 20, f4menu._embeddedInF4 and 0 or 20)
    view.Paint = function() end
    f4menu.caseView = view

    local list, detail
    local ShowDetail

    local function PaintPrize(p, w, h, sw, sh, font, inset, hoverFrac, hideIcon)
        RNDX.Draw(14, 0, 0, w, h, (hoverFrac or 0) > 0.01 and upui.LerpColor(hoverFrac, bgcolor, colCardHover) or bgcolor)
        RNDX.DrawOutlined(14, 0, 0, w, h, outlinecolor, 1)
        RNDX.DrawMaterial(0, 0, 0, w, h, color_white, uprp.cases.rarity[p.rarity].mat)

        RNDX.Draw(30, upui.ScaleW(20), upui.ScaleH(20), upui.ScaleW(30), upui.ScaleH(9), uprp.cases.rarity[p.rarity].clr)
        if not hideIcon then RNDX.DrawMaterial(0, (w - (sw + upui.ScaleH(6) * (hoverFrac or 0))) * 0.5, (h - (sh + upui.ScaleH(6) * (hoverFrac or 0))) * 0.5 - upui.ScaleH(8), sw + upui.ScaleH(6) * (hoverFrac or 0), sh + upui.ScaleH(6) * (hoverFrac or 0), color_white, p.icon) end
        upui.simpleText(p.name, font, inset, h - upui.ScaleH(35), color_white, 0, 1)
    end

    local function RollEase(t, b, c, d)
        local p = math.Clamp(t / d, 0, 1)
        return b + c * (1 - math.pow(1 - p, 4.2))
    end

    local function FastRollEase(t, b, c, d)
        local p = math.Clamp(t / d, 0, 1) - 1
        return b + c * (p * p * p * p * p + 1)
    end

    local function ShowList()
        if IsValid(detail) then
            pluv.anim.Create(detail, 0.2, {
                index = 'case_view',
                target = { animAlpha = 0 },
                easing = 'outCubic',
                think = function(anim, pnl)
                    if not IsValid(pnl) then return end
                    pnl:SetAlpha(math.floor(255 * pnl.animAlpha))
                end,
                onComplete = function(anim, pnl)
                    if IsValid(pnl) then pnl:Remove() end
                end
            })
        end

        if IsValid(list) then
            list:SetVisible(true)
            list.animAlpha = 0
            list:SetAlpha(0)
            pluv.anim.Create(list, 0.25, {
                index = 'case_view',
                target = { animAlpha = 1 },
                easing = 'outCubic',
                think = function(anim, pnl)
                    if not IsValid(pnl) then return end
                    pnl:SetAlpha(math.floor(255 * pnl.animAlpha))
                end
            })
            return
        end

        list = upui.Create('upui.List', view)
        list:Dock(FILL)
        list.animAlpha = 1

        for k, v in ipairs(uprp.cases.list) do
            local case = upui.Create('DButton', list)
            case:SetText('')
            local cw = f4menu._embeddedInF4 and 268 or 286
            local cg = f4menu._embeddedInF4 and 14 or 16
            case:SetSize(upui.ScaleW(cw), upui.ScaleH(cw))
            case:SetPos(upui.ScaleW((k - 1) % 5 * (cw + cg)), upui.ScaleH(math.floor((k - 1) / 5) * (cw + cg)))

            case.hoverProgress = 0
            case.OnCursorEntered = function(s)
                pluv.anim.Create(s, 0.25, {
                    target = { hoverProgress = 1 },
                    easing = 'outCubic'
                })
            end
            case.OnCursorExited = function(s)
                pluv.anim.Create(s, 0.25, {
                    target = { hoverProgress = 0 },
                    easing = 'outCubic'
                })
            end
            case.Paint = function(s, w, h)
                RNDX.Draw(14, 0, 0, w, h, s.hoverProgress > 0.01 and upui.LerpColor(s.hoverProgress, bgcolor, colCardHover) or bgcolor)
                RNDX.DrawOutlined(14, 0, 0, w, h, outlinecolor, 1)
                RNDX.DrawCircle(w - upui.ScaleW(30), upui.ScaleH(30), upui.ScaleH(22), accentcolor)
                RNDX.DrawMaterial(0, w - upui.ScaleW(34), upui.ScaleH(24), upui.ScaleW(8), upui.ScaleH(10), color_white, rub)
                upui.simpleText(v.cost, basicfont, w - upui.ScaleW(24) - upui.ScaleH(22), 30, color_white, 2, 1)

                RNDX.DrawMaterial(0, (w - (upui.ScaleW(214) + upui.ScaleH(10) * s.hoverProgress)) * 0.5, (h - (upui.ScaleW(214) + upui.ScaleH(10) * s.hoverProgress)) * 0.5, upui.ScaleW(214) + upui.ScaleH(10) * s.hoverProgress, upui.ScaleW(214) + upui.ScaleH(10) * s.hoverProgress, color_white, v.icon)
                upui.simpleText(v.name, basicfont, 22, h - 40, color_white)

                local days = uprp.cases.GetLimitDaysLeft(v)

                if days >= 1 then
                    RNDX.Draw(4, upui.ScaleW(16), upui.ScaleH(16), upui.GetTextWide(smallinfo, upui.Pluralize(days, 'Остался: ', 'Осталось: ', 'Осталось: ')) + upui.GetTextWide(limitfont, days .. ' ') + upui.GetTextWide(smallinfo, upui.Pluralize(days, 'день', 'дня', 'дней')) + upui.ScaleW(24), upui.ScaleH(28), weakwhite)
                    upui.simpleText(upui.Pluralize(days, 'Остался: ', 'Осталось: ', 'Осталось: '), smallinfo, upui.ScaleW(28), upui.ScaleH(30), softwhite, 0, 1)
                    upui.simpleText(days, limitfont, upui.ScaleW(28) + upui.GetTextWide(smallinfo, upui.Pluralize(days, 'Остался: ', 'Осталось: ', 'Осталось: ')), upui.ScaleH(30), color_white, 0, 1)
                    upui.simpleText(upui.Pluralize(days, 'день', 'дня', 'дней'), smallinfo, upui.ScaleW(28) + upui.GetTextWide(smallinfo, upui.Pluralize(days, 'Остался: ', 'Осталось: ', 'Осталось: ')) + upui.GetTextWide(limitfont, days .. ' '), upui.ScaleH(30), softwhite, 0, 1)
                end
            end

            case.DoClick = function()
                ShowDetail(k, v)
            end
        end
    end

    ShowDetail = function(id, cs)
        if IsValid(list) then
            pluv.anim.Create(list, 0.2, {
                index = 'case_view',
                target = { animAlpha = 0 },
                easing = 'outCubic',
                think = function(anim, pnl)
                    if not IsValid(pnl) then return end
                    pnl:SetAlpha(math.floor(255 * pnl.animAlpha))
                end,
                onComplete = function(anim, pnl)
                    if IsValid(pnl) then pnl:SetVisible(false) end
                end
            })
        end

        if IsValid(detail) then detail:Remove() end

        detail = upui.Create('DPanel', view)
        detail:Dock(FILL)
        detail:SetAlpha(0)
        detail.animAlpha = 0
        detail.Opening = false
        detail.Rolling = false
        detail.Finished = false
        detail.WaitingOpen = false
        detail.DonePrize = nil
        detail.CaseId = id
        f4menu.caseDetail = detail
        detail.EffectStart = 0
        detail.Effect = uprp.cases.GetWinEffect()
        pluv.anim.Create(detail, 0.25, {
            index = 'case_view',
            target = { animAlpha = 1 },
            easing = 'outCubic',
            think = function(anim, pnl)
                if not IsValid(pnl) then return end
                pnl:SetAlpha(math.floor(255 * pnl.animAlpha))
            end
        })
        detail.OnRemove = function(self)
            if self.ScrollSound then
                self.ScrollSound:Stop()
                self.ScrollSound = nil
            end
        end
        detail.Paint = function(self, w, h)
            if self.Opening then
                if self.Finished then
                    upui.simpleText('Поздравляем!', titlefont, w * 0.5, upui.ScaleH(128), color_white, 1, 1)
                end

                upui.simpleText('Содержимое кейса', opencase, w * 0.5, upui.ScaleH(495), color_white, 1, 0)
                return
            end

            upui.simpleText('Содержимое кейса', opencase, w * 0.5, upui.ScaleH(450), color_white, 1, 0)
            RNDX.DrawMaterial(0, (w - upui.ScaleW(336)) * 0.5, 0, upui.ScaleW(336), upui.ScaleH(336), color_white, cs.icon)
        end

        local back = upui.Create('DButton', detail)
        back:SetText('')
        back:SetPos(0, 0)
        back:SetSize(upui.ScaleW(186), upui.ScaleH(50))
        back.hoverFrac = 0
        back.OnCursorEntered = function(s)
            pluv.anim.Create(s, 0.2, {
                target = { hoverFrac = 1 },
                easing = 'outCubic'
            })
        end
        back.OnCursorExited = function(s)
            pluv.anim.Create(s, 0.2, {
                target = { hoverFrac = 0 },
                easing = 'outCubic'
            })
        end
        back.Paint = function(s, w, h)
            RNDX.Draw(6, 0, 0, w, h, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, bgcolor, colCardHover) or bgcolor)
            RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
            RNDX.DrawMaterial(0, upui.ScaleW(25) - s.hoverFrac * upui.ScaleW(3), (h - upui.ScaleH(14)) * 0.5, upui.ScaleW(7), upui.ScaleH(14), color_white, backicon)
            upui.simpleText('Вернуться назад', smallinfo, w * 0.5 + upui.ScaleW(5), h * 0.5, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, govnocolor, color_white) or govnocolor, 1, 1)
        end
        back.DoClick = function()
            ShowList()
        end

        local info = upui.Create('DPanel', detail)
        info:SetPos(upui.ScaleW(10), upui.ScaleH(492))
        info:SetSize(math.max(upui.ScaleW(1380), detail:GetWide() - upui.ScaleW(20)), math.max(upui.ScaleH(260), detail:GetTall() - upui.ScaleH(498)))
        info.Paint = function(self, w, h) end
        detail.PerformLayout = function(s, dw, dh)
            if IsValid(info) then
                info:SetSize(math.max(upui.ScaleW(800), dw - upui.ScaleW(20)), math.max(upui.ScaleH(240), dh - upui.ScaleH(498)))
            end
        end

        local prizes = upui.Create('upui.List', info)
        prizes:Dock(FILL)
        local prizesVBar = prizes:GetVBar()
        if IsValid(prizesVBar) then
            prizesVBar:SetWide(upui.ScaleW(6))
            prizesVBar:SetVisible(true)
            prizesVBar.Paint = function(s, w, h) RNDX.Draw(3, 0, 0, w, h, Color(255, 255, 255, 14)) end
            if IsValid(prizesVBar.btnUp) then prizesVBar.btnUp:SetTall(0) prizesVBar.btnUp.Paint = function() end end
            if IsValid(prizesVBar.btnDown) then prizesVBar.btnDown:SetTall(0) prizesVBar.btnDown.Paint = function() end end
            if IsValid(prizesVBar.btnGrip) then prizesVBar.btnGrip.Paint = function(s, w, h) RNDX.Draw(3, 0, 0, w, h, Color(194, 56, 56, 200)) end end
        end

        for k, p in ipairs(cs.prize) do
            local slot = upui.Create('DPanel', prizes)
            slot:SetSize(upui.ScaleW(199), upui.ScaleH(199))
            slot:SetPos(upui.ScaleW((k - 1) % 7 * (199 + 16)), upui.ScaleH(math.floor((k - 1) / 7) * (199 + 16)))
            slot.hoverFrac = 0
            slot.OnCursorEntered = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 1 },
                    easing = 'outCubic'
                })
            end
            slot.OnCursorExited = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 0 },
                    easing = 'outCubic'
                })
            end
            if (p.model or p.weaponclass) and uprp.AttachRewardModel then
                slot._mdl3d = uprp.AttachRewardModel(slot, p.model, p.weaponclass, upui.ScaleW(14), upui.ScaleH(14), slot:GetWide() - upui.ScaleW(28), slot:GetTall() - upui.ScaleH(54), p.isPlayer)
            end
            slot.Paint = function(s, w, h)
                PaintPrize(p, w, h, upui.ScaleW(124), upui.ScaleH(113), boxtitlefont, upui.ScaleW(22), s.hoverFrac, IsValid(s._mdl3d))
            end
        end
        do
            local totalRows = math.ceil(#cs.prize / 7)
            local spacer = upui.Create('DPanel', prizes)
            spacer:SetSize(upui.ScaleW(10), upui.ScaleH(50))
            spacer:SetPos(0, upui.ScaleH(totalRows * (199 + 16) + 12))
            spacer.Paint = function() end
        end

        local lines = string.Wrap(boxdescfont, cs.description or "Стандартный кейс с базовыми предметами. Внутри лежат самые распространённые предметы, которые помогут начать путь, но редко содержат что-то действительно редкое.", 380)
        local h = upui.ScaleH(20)

        local description = upui.Create('DPanel', detail)
        description:SetSize(upui.ScaleW(420), math.min(upui.ScaleH(45) + #lines * h + upui.ScaleH(15), upui.ScaleH(190)))
        description:SetPos(upui.ScaleW(60), upui.ScaleH(120))
        description.Paint = function(self, w, h)
            RNDX.Draw(6, 0, 0, w, h, bgcolor)
            RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
            upui.simpleText(cs.name, boxtitlefont, upui.ScaleW(20), upui.ScaleH(24), color_white, 0, 1)
        end

        local scroll = upui.Create('upui.List', description)
        scroll:SetPos(upui.ScaleW(20), upui.ScaleH(45))
        scroll:SetSize(upui.ScaleW(380), math.min(upui.ScaleH(45) + #lines * h + upui.ScaleH(15), upui.ScaleH(190)) - upui.ScaleH(60))

        local txt = upui.Create('DPanel', scroll)
        txt:Dock(TOP)
        txt:SetTall(#lines * h)
        txt.Paint = function(self, w)
            for i, line in ipairs(lines) do
                upui.simpleText(line, boxdescfont, 0, (i - 1) * h, govnocolor, 0, 0)
            end
        end

        local buy = upui.Create('DButton', detail)
        buy:SetText('')
        buy:SetPos(upui.ScaleW(450), upui.ScaleH(340))
        buy:SetSize(upui.ScaleW(222), upui.ScaleH(53))
        buy.hoverFrac = 0
        buy.OnCursorEntered = function(s)
            pluv.anim.Create(s, 0.2, {
                target = { hoverFrac = 1 },
                easing = 'outCubic'
            })
        end
        buy.OnCursorExited = function(s)
            pluv.anim.Create(s, 0.2, {
                target = { hoverFrac = 0 },
                easing = 'outCubic'
            })
        end
        buy.Paint = function(s, w, h)
            RNDX.Draw(6, 0, 0, w, h, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, accentcolor, colBtnHover) or accentcolor)
            RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
            upui.simpleText('Открыть кейс', opencase, w * 0.5, h * 0.5, color_white, 1, 1)
        end

        local fast = upui.Create('DPanel', detail)
        fast:SetPos(upui.ScaleW(710), upui.ScaleH(343))
        fast:SetSize(upui.ScaleW(246), upui.ScaleH(43))
        fast.Paint = function(self, w, h)
            RNDX.Draw(6, 0, 0, w, h, bgcolor)
            RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
            upui.simpleText('Быстрое открытие', opencase, upui.ScaleW(16), h / 2, color_white, 0, 1)
        end

        local toggler = fast:Add('pluv.Toggler')
        toggler:SetSize(upui.ScaleW(41), upui.ScaleH(23))
        toggler:SetPos(upui.ScaleW(191), upui.ScaleH(10))
        toggler:SetActiveColor(accentcolor)
        toggler:SetCircleColor(color_white)
        toggler:SetValueNoAnim(false)

        local buyAmount = 1
        local changing = false
        local lastText = '1'

        local purchase = upui.Create('DPanel', detail)
        purchase:SetPos(upui.ScaleW(980), upui.ScaleH(120))
        purchase:SetSize(upui.ScaleW(300), upui.ScaleH(275))
        purchase.Paint = function(self, w, h)
            upui.simpleText('Приобрести кейсы', opencase, 0, 0, color_white, 0, 0)
            upui.simpleText('Купите сейчас, а откройте потом', boxdescfont, 0, upui.ScaleH(23), govnocolor, 0, 0)
        end

        local amountBox = upui.Create('DPanel', purchase)
        amountBox:SetPos(0, upui.ScaleH(48))
        amountBox:SetSize(upui.ScaleW(271), upui.ScaleH(45))
        amountBox.Paint = function(self, w, h)
            RNDX.Draw(6, 0, 0, w, h, bgcolor)
            RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
            RNDX.DrawCircle(w - upui.ScaleW(26), h / 2, upui.ScaleH(18), accentcolor)
            RNDX.DrawMaterial(0, w - upui.ScaleW(30), h / 2 - upui.ScaleH(5), upui.ScaleW(8), upui.ScaleH(10), color_white, rub)
            upui.simpleText(buyAmount * cs.cost, opencase, w - upui.ScaleW(43), h / 2, color_white, 2, 1)
        end

        local entry = upui.Create('DTextEntry', amountBox)
        entry:SetPos(upui.ScaleW(16), 0)
        entry:SetSize(upui.ScaleW(95), upui.ScaleH(48))
        entry:SetText(buyAmount)
        entry:SetFont(opencase)
        entry:SetNumeric(true)
        entry:SetUpdateOnType(true)
        entry:SetTextColor(color_white)
        entry:SetPaintBackground(false)
        entry:SetDrawLanguageID(false)
        entry.Paint = function(self, w, h)
            self:DrawTextEntryText(color_white, accentcolor, color_white)
        end

        local amountSlider = upui.Create('upui.CaseSlider', purchase)
        amountSlider:SetPos(0, upui.ScaleH(100))
        amountSlider:SetSize(upui.ScaleW(271), upui.ScaleH(12))
        amountSlider:SetMinMax(1, 99)
        amountSlider:SetValue(buyAmount)

        local buyCases = upui.Create('DButton', purchase)
        buyCases:SetText('')
        buyCases:SetPos(0, upui.ScaleH(125))
        buyCases:SetSize(upui.ScaleW(271), upui.ScaleH(53))
        buyCases.hoverFrac = 0
        buyCases.OnCursorEntered = function(s)
            pluv.anim.Create(s, 0.2, {
                target = { hoverFrac = 1 },
                easing = 'outCubic'
            })
        end
        buyCases.OnCursorExited = function(s)
            pluv.anim.Create(s, 0.2, {
                target = { hoverFrac = 0 },
                easing = 'outCubic'
            })
        end
        buyCases.Paint = function(s, w, h)
            RNDX.Draw(6, 0, 0, w, h, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, bgcolor, colCardHover) or bgcolor)
            RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
            upui.simpleText('Купить кейсы', buycase, w * 0.5, h * 0.5, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, govnocolor, color_white) or govnocolor, 1, 1)
        end
        buyCases.DoClick = function()
            net.Start('CloudCases::Buy')
            net.WriteUInt(id, 16)
            net.WriteUInt(buyAmount, 8)
            net.SendToServer()
        end

        local ownedText = upui.Create('DPanel', purchase)
        ownedText:SetPos(0, upui.ScaleH(180))
        ownedText:SetSize(upui.ScaleW(271), upui.ScaleH(25))
        ownedText.Paint = function(self, w, h)
            upui.simpleText('У вас: ', boxdescfont, 0, h / 2, govnocolor, 0, 1)
            upui.simpleText(uprp.cases.GetOwned(id) .. ' ', ownedfont, upui.GetTextWide(boxdescfont, 'У вас: '), h / 2, color_white, 0, 1)
            upui.simpleText(upui.Pluralize(uprp.cases.GetOwned(id), 'кейс', 'кейса', 'кейсов'), boxdescfont, upui.GetTextWide(boxdescfont, 'У вас: ') + upui.GetTextWide(ownedfont, uprp.cases.GetOwned(id) .. ' '), h / 2, govnocolor, 0, 1)
        end

        local rollState = {x = 0, glow = 0, dim = 0, tick = 0}
        local rollPanel
        local skip
        local result
        local target
        local step
        local centerX

        local hidden = {
            back,
            description,
            buy,
            fast,
            purchase
        }

        local function SetDetailOpening(state)
            detail.Opening = state

            for _, pnl in ipairs(hidden) do
                if IsValid(pnl) then
                    pnl:SetMouseInputEnabled(not state)
                    pnl:AlphaTo(state and 0 or 255, 0.16)
                end
            end

            if IsValid(info) then
                info:MoveTo(upui.ScaleW(20), state and upui.ScaleH(560) or upui.ScaleH(500), 0.18)
            end
        end

        detail.AbortOpen = function(self)
            self.Opening = false
            self.Rolling = false
            self.Finished = false
            self.WaitingOpen = false
            SetDetailOpening(false)
        end

        local function StopRollSound()
            if detail.ScrollSound then
                detail.ScrollSound:Stop()
                detail.ScrollSound = nil
            end
        end

        local function EnsureScrollSound()
            if detail.ScrollSound then return detail.ScrollSound end

            local ply = LocalPlayer()
            if not IsValid(ply) then return end

            detail.ScrollSound = CreateSound(ply, scrollsound)
            return detail.ScrollSound
        end

        local function PlayScrollTick()
            local snd = EnsureScrollSound()

            if not snd then
                surface.PlaySound(scrollsound)
                return
            end

            snd:Stop()
            snd:PlayEx(detail.ScrollVolume or .6, detail.ScrollPitch or 100)
        end

        local function PreparePendingOpen()
            detail.Opening = true
            detail.Rolling = false
            detail.Finished = false
            detail.WaitingOpen = true
            detail.DonePrize = nil
            detail.EffectStart = 0
            rollState.glow = 0
            rollState.dim = 0
            rollState.tick = 0

            if IsValid(skip) then skip:Remove() end
            if IsValid(result) then result:Remove() end
            if IsValid(rollPanel) then
                rollPanel:Remove()
            end

            StopRollSound()
            SetDetailOpening(true)
        end

        local function UpdateRollTick()
            if not detail.Rolling or not step or not centerX then return end

            local passed = math.max(math.floor((centerX - upui.ScaleW(199) / 2 - rollState.x) / step), 0)

            if passed > rollState.tick then
                for i = rollState.tick + 1, passed do
                    PlayScrollTick()
                end

                rollState.tick = passed
            end
        end

        local function FinishOpen()
            if not IsValid(detail) then return end

            detail.Opening = true
            detail.Rolling = false
            detail.Finished = true
            detail.WaitingOpen = false
            detail.EffectStart = CurTime()
            rollState.glow = 1
            rollState.dim = 0
            StopRollSound()

            pluv.anim.Kill(detail, 'case_dim')
            pluv.anim.Create(detail, .28, {
                index = 'case_dim',
                subject = rollState,
                target = {dim = 1},
                easing = 'outQuad'
            })

            if IsValid(skip) then
                skip:AlphaTo(0, 0.15, 0, function()
                    if IsValid(skip) then skip:Remove() end
                end)
            end

            if IsValid(result) then result:Remove() end

            result = upui.Create('DPanel', detail)
            result:SetSize(upui.ScaleW(494), upui.ScaleH(56))
            result:SetPos(detail:GetWide() / 2 - upui.ScaleW(247), upui.ScaleH(390))
            result:SetAlpha(0)
            result:AlphaTo(255, 0.24, 0.12)
            result.Paint = function() end

            local backResult = upui.Create('DButton', result)
            backResult:SetText('')
            backResult:SetPos(0, 0)
            backResult:SetSize(upui.ScaleW(234), upui.ScaleH(56))
            backResult.hoverFrac = 0
            backResult.OnCursorEntered = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 1 },
                    easing = 'outCubic'
                })
            end
            backResult.OnCursorExited = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 0 },
                    easing = 'outCubic'
                })
            end
            backResult.Paint = function(s, w, h)
                RNDX.Draw(6, 0, 0, w, h, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, bgcolor, colCardHover) or bgcolor)
                RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
                upui.simpleText('Назад', opencase, w * 0.5, h * 0.5, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, govnocolor, color_white) or govnocolor, 1, 1)
            end
            backResult.DoClick = function()
                if IsValid(rollPanel) then rollPanel:Remove() end
                if IsValid(result) then result:Remove() end

                detail.Finished = false
                detail.Rolling = false
                rollState.glow = 0
                SetDetailOpening(false)
            end

            local again = upui.Create('DButton', result)
            again:SetText('')
            again:SetPos(upui.ScaleW(260), 0)
            again:SetSize(upui.ScaleW(234), upui.ScaleH(56))
            again.hoverFrac = 0
            again.OnCursorEntered = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 1 },
                    easing = 'outCubic'
                })
            end
            again.OnCursorExited = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 0 },
                    easing = 'outCubic'
                })
            end
            again.Paint = function(s, w, h)
                RNDX.Draw(6, 0, 0, w, h, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, accentcolor, colBtnHover) or accentcolor)
                RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
                upui.simpleText('Открыть ещё', opencase, w * 0.5, h * 0.5, color_white, 1, 1)
            end
            again.DoClick = function()
                if detail.Rolling or detail.WaitingOpen then return end

                if uprp.cases.GetOwned(id) < 1 then
                        notification.AddLegacy("У вас нет этого кейса!", NOTIFY_ERROR, 4)
                    return
                end

                PreparePendingOpen()
                net.Start('CloudCases::Open')
                net.WriteUInt(id, 16)
                net.SendToServer()
            end
        end

        detail.StartOpen = function(self, prizeId)
            if detail.Rolling or #cs.prize < 1 then return end

            SetDetailOpening(true)

            if IsValid(rollPanel) then rollPanel:Remove() end
            if IsValid(skip) then skip:Remove() end
            if IsValid(result) then result:Remove() end

            local fastOpen = toggler:GetValue()
            local count = fastOpen and 30 or 68
            local targetIndex = count - 8
            local items = {}
            local reward = cs.prize[prizeId] or cs.prize[math.random(1, #cs.prize)]

            for i = 1, count do
                items[i] = cs.prize[math.random(1, #cs.prize)]
            end

            items[targetIndex] = reward
            detail.DonePrize = reward
            detail.Rolling = true
            detail.Finished = false
            detail.WaitingOpen = false
            detail.EffectStart = 0
            rollState.x = 0
            rollState.glow = 0
            rollState.dim = 0
            rollState.tick = 0
            detail.EffectSpeed = detail.Effect and detail.Effect.speed or 1.18
            detail.EffectFade = detail.Effect and detail.Effect.fade or .2
            detail.EffectLift = detail.Effect and detail.Effect.lift or 92
            detail.ScrollVolume = fastOpen and .5 or .7
            detail.ScrollPitch = fastOpen and 104 or 100

            rollPanel = upui.Create('DPanel', detail)
            rollPanel:SetPos(upui.ScaleW(0), upui.ScaleH(150))
            rollPanel:SetSize(detail:GetWide(), upui.ScaleH(210))
            rollPanel:SetAlpha(0)
            rollPanel:AlphaTo(255, 0.16)
            rollPanel.Paint = function() end
            rollPanel.PaintOver = function(self, w, h)
                RNDX.DrawMaterial(0, w / 2 - upui.ScaleW(26) / 2, upui.ScaleH(0), upui.ScaleW(26), upui.ScaleH(26), color_white, marker)
            end

            rollPanel.PerformLayout = function(self, w, h)
                for i, card in ipairs(self.Cards) do
                    card:SetPos(rollState.x + (i - 1) * (upui.ScaleW(199) + upui.ScaleW(16)), h / 2 - upui.ScaleH(199) / 2)
                    card:SetSize(upui.ScaleW(199), upui.ScaleH(199))
                end
            end
            rollPanel.Cards = {}

            for i, p in ipairs(items) do
                local card = upui.Create('DPanel', rollPanel)
                card.Win = i == targetIndex
                if (p.model or p.weaponclass) and uprp.AttachRewardModel then
                    card._mdl3d = uprp.AttachRewardModel(card, p.model, p.weaponclass, upui.ScaleW(14), upui.ScaleH(14), upui.ScaleW(171), upui.ScaleH(148), p.isPlayer)
                end
                card.Paint = function(self, w, h)
                    if rollState.glow > 0 and not self.Win then
                        surface.SetAlphaMultiplier(1 - .66 * rollState.dim)
                    end

                    PaintPrize(p, w, h, upui.ScaleW(124), upui.ScaleH(113), boxtitlefont, upui.ScaleW(22), 0, IsValid(self._mdl3d))

                    if rollState.glow > 0 and self.Win then
                        local exactFrame = (CurTime() - detail.EffectStart) * detail.Effect.fps + 1

                        if detail.Effect.loop then
                            exactFrame = ((exactFrame - 1) % detail.Effect.frames) + 1
                        end

                        if exactFrame <= detail.Effect.frames then
                            DisableClipping(true)
                            surface.SetAlphaMultiplier(.92 * (1 - (exactFrame - math.floor(exactFrame))))
                            RNDX.DrawMaterial(0, -upui.ScaleH(12), -upui.ScaleH(62), w + upui.ScaleH(24), h + upui.ScaleH(74), color_white, detail.Effect.mats[math.floor(exactFrame)])
                            surface.SetAlphaMultiplier(.92 * (exactFrame - math.floor(exactFrame)))
                            RNDX.DrawMaterial(0, -upui.ScaleH(12), -upui.ScaleH(62), w + upui.ScaleH(24), h + upui.ScaleH(74), color_white, detail.Effect.mats[detail.Effect.loop and math.floor(exactFrame) == detail.Effect.frames and 1 or math.min(math.floor(exactFrame) + 1, detail.Effect.frames)])
                            surface.SetAlphaMultiplier(1)
                            DisableClipping(false)
                        end
                    end

                    if rollState.glow > 0 and not self.Win then
                        surface.SetAlphaMultiplier(1)
                    end
                end
                rollPanel.Cards[i] = card
            end
            rollPanel:InvalidateLayout(true)

            skip = upui.Create('DButton', detail)
            skip:SetText('')
            skip:SetSize(upui.ScaleW(222), upui.ScaleH(54))
            skip:SetPos(detail:GetWide() / 2 - upui.ScaleW(111), upui.ScaleH(395))
            skip:SetAlpha(0)
            skip:AlphaTo(255, 0.18, fastOpen and 0.05 or 0.35)
            skip.hoverFrac = 0
            skip.OnCursorEntered = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 1 },
                    easing = 'outCubic'
                })
            end
            skip.OnCursorExited = function(s)
                pluv.anim.Create(s, 0.2, {
                    target = { hoverFrac = 0 },
                    easing = 'outCubic'
                })
            end
            skip.Paint = function(s, w, h)
                RNDX.Draw(6, 0, 0, w, h, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, bgcolor, colCardHover) or bgcolor)
                RNDX.DrawOutlined(6, 0, 0, w, h, outlinecolor, 1)
                upui.simpleText('Пропустить', opencase, w * 0.5, h * 0.5, s.hoverFrac > 0.01 and upui.LerpColor(s.hoverFrac, govnocolor, color_white) or govnocolor, 1, 1)
            end
            skip.DoClick = function()
                if not detail.Rolling or not target or not step then return end

                local before = target + step * 4

                if rollState.x > before then
                    rollState.x = before
                end

                pluv.anim.Kill(detail, 'case_roll')
                pluv.anim.Create(detail, .95, {
                    index = 'case_roll',
                    subject = rollState,
                    target = {x = target},
                    easing = FastRollEase,
                    think = function()
                        if IsValid(rollPanel) then
                            rollPanel:InvalidateLayout(true)
                        end
                        UpdateRollTick()
                    end,
                    onComplete = function()
                        FinishOpen()
                    end
                })
            end

            centerX = detail:GetWide() / 2
            step = upui.ScaleW(199) + upui.ScaleW(16)
            target = centerX - upui.ScaleW(199) / 2 - (targetIndex - 1) * step

            pluv.anim.Kill(detail, 'case_roll')
            pluv.anim.Create(detail, fastOpen and 1.45 or 7.1, {
                index = 'case_roll',
                subject = rollState,
                target = {x = target},
                easing = fastOpen and FastRollEase or RollEase,
                think = function()
                    if IsValid(rollPanel) then
                        rollPanel:InvalidateLayout(true)
                    end
                    UpdateRollTick()
                end,
                onComplete = function()
                    FinishOpen()
                end
            })
        end

        buy.DoClick = function()
            if detail.Rolling or detail.WaitingOpen then return end

            if uprp.cases.GetOwned(id) < 1 then
                    notification.AddLegacy("У вас нет этого кейса!", NOTIFY_ERROR, 4)
                return
            end

            PreparePendingOpen()
            net.Start('CloudCases::Open')
            net.WriteUInt(id, 16)
            net.SendToServer()
        end

        local function SetAmount(value, fromEntry)
            buyAmount = math.Clamp(math.Round(tonumber(value) or 1), 1, 99)

            if IsValid(amountSlider) and amountSlider:GetValue() ~= buyAmount then
                amountSlider:SetValue(buyAmount)
            end

            if not fromEntry and IsValid(entry) then
                changing = true
                lastText = tostring(buyAmount)
                entry:SetText(lastText)
                entry:SetCaretPos(#lastText)
                changing = false
            end
        end

        entry.OnValueChange = function(self, value)
            if changing then return end

            local clean = string.gsub(value or '', '%D', '')

            if clean == '' then
                changing = true
                lastText = '1'
                self:SetText(lastText)
                self:SetCaretPos(#lastText)
                changing = false

                SetAmount(1, true)
                return
            end

            local num = tonumber(clean) or 1

            if num < 1 then
                num = 1
            end

            if num > 99 then
                changing = true
                self:SetText(lastText)
                self:SetCaretPos(#lastText)
                changing = false
                return
            end

            local str = tostring(num)

            if str ~= value then
                changing = true
                self:SetText(str)
                self:SetCaretPos(#str)
                changing = false
            end

            lastText = str
            SetAmount(num, true)
        end

        entry.OnEnter = function(self)
            self:SetText(tostring(buyAmount))
            self:SetCaretPos(#self:GetText())
        end

        entry.OnLoseFocus = function(self)
            self:SetText(tostring(buyAmount))
            self:SetCaretPos(#self:GetText())
        end

        amountSlider.OnValueChanged = function(self, value)
            SetAmount(value)
        end
    end

    ShowList()
end}
