--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_licenses/lua/entities/exam_computer/cl_init.lua <
    > Callstack:  <
]]

include("shared.lua")
local RNDX = RNDX or include("autorun/client/rndx.lua")

local surface = surface
local draw = draw
local math = math
local cam = cam
local net = net
local input = input
local Color = Color
local Material = Material
local IsValid = IsValid
local CurTime = CurTime
local FrameTime = FrameTime
local LocalPlayer = LocalPlayer
local pairs = pairs
local ipairs = ipairs

surface.CreateFont("Exam.Title", { font = "Gilroy-Medium", size = 22, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Header", { font = "Gilroy-Medium", size = 26, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Subtitle", { font = "Gilroy-Medium", size = 26, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Question", { font = "Gilroy-Medium", size = 18, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Answer", { font = "Gilroy-Medium", size = 20, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Letter", { font = "Gilroy-Medium", size = 22, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Button", { font = "Gilroy-Medium", size = 18, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Exit", { font = "Gilroy-Medium", size = 16, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.CardTitle", { font = "Gilroy-Medium", size = 20, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.CardDesc", { font = "Gilroy-Medium", size = 16, weight = 1, extended = true, antialias = true })
surface.CreateFont("Exam.Price", { font = "Gilroy-Medium", size = 18, weight = 1, extended = true, antialias = true })

local MatA1 = Material("cloud/carlicense/a1.png", "noclamp smooth")
local MatA2 = Material("cloud/carlicense/a2.png", "noclamp smooth")
local MatBg = Material("cloud/carlicense/testbg.png", "noclamp smooth")
local MatLogo = Material("cloud/hud/logo_cloud.png", "noclamp smooth")
local MatDefault = Material("cloud/carlicense/car_icon.png", "noclamp smooth") 

local C = {
    Bg = Color(18, 18, 18),
    Card = Color(25, 25, 25),
    Text = Color(255, 255, 255),
    TextDim = Color(150, 150, 150),
    Red = Color(173, 43, 42),
    RedHover = Color(230, 60, 60),
    Green = Color(46, 125, 50),
    InputBg = Color(217, 217, 217, 8),
    InputHoverOverlay = Color(45, 45, 45),
    ExitBtn = Color(30, 30, 30),
    Shadow = Color(0, 0, 0, 150),
    MenuCard = Color(16,16,16,182),
    MenuCardHover = Color(16, 16, 16, 217)
}

local TempColor = Color(255, 255, 255)
local TempColorWhite = Color(255, 255, 255)
local TempOutline = Color(255, 255, 255)

local ActiveExamEnt = nil
local CamPos = Vector(0,0,0)
local CamAng = Angle(0,0,0)
local NextClickTime = 0
local CurrentState = "MENU" 

local CurrentData = {
    QuestionText = "",
    QuestionLines = {},
    Answers = {},
    ImgMat = nil,
    Progress = 1,
    Max = 4,
    Selected = nil,
    animNext = 0 
}

local CategoryIcons = {}

local Layout = {
    CardX = 0, CardY = 0, CardW = 450, CardH = 0, ImgH = 220, FooterH = 60, QuestionH = 0
}

local function WrapText(text, font, maxWidth)
    surface.SetFont(font)
    local words = string.Explode(" ", text)
    local lines = {}
    local line = ""
    for _, word in ipairs(words) do
        local testLine = line == "" and word or line .. " " .. word
        local w, _ = surface.GetTextSize(testLine)
        if w > maxWidth then
            table.insert(lines, line)
            line = word
        else
            line = testLine
        end
    end
    table.insert(lines, line)
    return lines
end

local function RecalculateLayout()
    Layout.QuestionH = #CurrentData.QuestionLines * 18
    local currentImgH = CurrentData.ImgMat and Layout.ImgH or 0
    local answersTotalH = 0
    for _, ans in ipairs(CurrentData.Answers) do
        answersTotalH = answersTotalH + ans.height + 10
    end
    local contentH = 15 + Layout.QuestionH
    if currentImgH > 0 then contentH = contentH + 15 + currentImgH end
    contentH = contentH + 20 + answersTotalH + Layout.FooterH
    Layout.CardH = contentH
    Layout.CardX = 922/2 - Layout.CardW/2
    
    local centerY = 700 / 2
    local startY = centerY - (Layout.CardH / 2)
    if startY < 100 then startY = 100 end
    Layout.CardY = startY
end

local function IsHovered(mouseX, mouseY, x, y, w, h)
    if not mouseX or not mouseY then return false end
    return mouseX >= x and mouseX <= (x + w) and mouseY >= y and mouseY <= (y + h)
end

local function CheckClick()
    if input.IsMouseDown(MOUSE_LEFT) and CurTime() > NextClickTime then
        NextClickTime = CurTime() + 0.3
        return true
    end
    return false
end

local function SetTempColor(refColor, alpha)
    TempColor.r = refColor.r; TempColor.g = refColor.g; TempColor.b = refColor.b; TempColor.a = alpha or refColor.a
    return TempColor
end

local function GetCategoryIcon(path)
    if not path then return MatDefault end
    if not CategoryIcons[path] then
        CategoryIcons[path] = Material(path, "noclamp smooth")
    end
    if CategoryIcons[path]:IsError() then return MatDefault end
    return CategoryIcons[path]
end

local function DrawSelectionScreen(mouseX, mouseY, isClick)
    draw.SimpleText("Выберите лицензию, которую хотите получить", "Exam.Header", 922/2 - 12, 142, C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local cardW, cardH = 260, 340
    local spacing = 40
    local categories = licensecar.Categories or {}
    local count = #categories

    local totalW = (count * cardW) + (math.max(0, count - 1) * spacing)
    local startX = (922 - totalW) / 2
    local startY = (700 - cardH) / 2 + 20

    for i, data in ipairs(categories) do
        local x = startX + (i-1) * (cardW + spacing)
        local y = startY

        local hovered = IsHovered(mouseX, mouseY, x, y, cardW, cardH)
        local have = LocalPlayer():Cloud_HasLicense(data.id)
        
        local targetHover = hovered and 1 or 0
        data.animHover = math.Approach(data.animHover or 0, targetHover, FrameTime() * 10)

        local bgCol = Color(
            Lerp(data.animHover, C.MenuCard.r, C.MenuCardHover.r),
            Lerp(data.animHover, C.MenuCard.g, C.MenuCardHover.g),
            Lerp(data.animHover, C.MenuCard.b, C.MenuCardHover.b),
            255
        )

        RNDX().Rect(x, y, cardW, cardH):Rad(8):Color(bgCol):Draw()
        RNDX.DrawOutlinedGradient(8, x, y, cardW, cardH, Color(255,255,255, 10 + data.animHover * 15), 1)

        local iconSize = 144
        local iconY = y + 20
        surface.SetDrawColor(Color(255,255,255))
        surface.SetMaterial(GetCategoryIcon(data.icon))
        surface.DrawTexturedRect(x + cardW/2 - iconSize/2, iconY, iconSize, iconSize)

        draw.SimpleText(data.name, "Exam.CardTitle", x + cardW/2, iconY + iconSize + 12, C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        if data.desc then
            local descLines = string.Explode("\n", data.desc)
            for li, line in ipairs(descLines) do
                draw.SimpleText(line, "Exam.CardDesc", x + cardW/2, iconY + iconSize + 34 + (li-1)*18, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
            end
        end

        local btnW, btnH = 180, 42
        local btnX = x + (cardW - btnW)/2
        local btnY = y + cardH - btnH - 30
        
        local btnHover = IsHovered(mouseX, mouseY, btnX, btnY, btnW, btnH)

        if have then
            RNDX().Rect(btnX, btnY, btnW, btnH):Rad(6):Color(C.InputBg):Draw()
            draw.SimpleText("Получено", "Exam.Price", btnX + btnW/2, btnY + btnH/2, C.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        else
            local targetBtn = btnHover and 1 or 0
            data.btnAnim = math.Approach(data.btnAnim or 0, targetBtn, FrameTime() * 8)
            
            local baseColor = C.Red 
            if data.btnAnim < 1 then
                baseColor = Color(C.Red.r, C.Red.g, C.Red.b, 200) 
            end
            RNDX().Rect(btnX, btnY, btnW, btnH):Rad(6):Color(baseColor):Draw()

            local animAlpha = data.btnAnim * 255
            if animAlpha > 1 then
                local matColor = Color(255, 255, 255, animAlpha)
                RNDX().Rect(btnX, btnY, btnW, btnH)
                    :Rad(6)
                    :Color(matColor)
                    :Material(MatA1)
                    :Draw()
            end

            local outlineAlpha = data.btnAnim * 50 
            if outlineAlpha > 1 then
                RNDX.DrawOutlinedGradient(6, btnX, btnY, btnW, btnH, Color(255, 255, 255, outlineAlpha), 1)
            end

            local priceStr = DarkRP and DarkRP.formatMoney(data.price) or (data.price .. "₽")
            local textCol = Color(255, 255, 255, 200 + data.btnAnim * 55)
            draw.SimpleText(priceStr, "Exam.Price", btnX + btnW/2, btnY + btnH/2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if btnHover and isClick then
                net.Start("Exam_SelectCategory")
                net.WriteInt(i, 4)
                net.SendToServer()
            end
        end
    end
end

net.Receive("Exam_Toggle", function()
    local ent = net.ReadEntity()
    local state = net.ReadBool()
    if state then
        ActiveExamEnt = ent
        CamPos = LocalPlayer():EyePos()
        CamAng = LocalPlayer():EyeAngles()
        gui.EnableScreenClicker(true)
        CurrentData.Selected = nil
        CurrentState = "MENU"
    else
        ActiveExamEnt = nil
        gui.EnableScreenClicker(false)
        CurrentData.ImgMat = nil
    end
end)

net.Receive("Exam_SendQuestion", function()
    CurrentState = "EXAM"
    CurrentData.QuestionText = net.ReadString()
    local imgPath = net.ReadString()
    local rawAnswers = net.ReadTable()
    CurrentData.Progress = net.ReadInt(8)
    CurrentData.Max = net.ReadInt(8)
    CurrentData.Selected = nil
    CurrentData.animNext = 0 

    if imgPath and imgPath ~= "" then
        CurrentData.ImgMat = Material(imgPath)
        if CurrentData.ImgMat:IsError() then CurrentData.ImgMat = nil end
    else
        CurrentData.ImgMat = nil
    end

    CurrentData.QuestionLines = WrapText(CurrentData.QuestionText, "Exam.Question", Layout.CardW)
    CurrentData.Answers = {}
    for k, v in ipairs(rawAnswers) do
        local ansLines = WrapText(v, "Exam.Answer", Layout.CardW - 65)
        local lineCount = #ansLines
        local h = math.max(45, lineCount * 22 + 16)
        table.insert(CurrentData.Answers, {
            textRaw = v, lines = ansLines, height = h, animHover = 0, animSelect = 0
        })
    end
    RecalculateLayout()
end)

function ENT:Draw()
    self:DrawModel()
    
    local ply = LocalPlayer()
    local myPos = self:GetPos()
    local eyePos = ply:EyePos()

    local distSqr = myPos:DistToSqr(eyePos)
    if distSqr > 250000 then return end 

    local pos = myPos + self:GetForward() * 0.345 - self:GetRight() * -10.885 + self:GetUp() * 24.55
    local ang = self:GetAngles()
    ang:RotateAroundAxis(ang:Up(), 90)
    ang:RotateAroundAxis(ang:Forward(), 90)
    local scale = 0.0225

    local mouseX, mouseY = nil, nil
    if self == ActiveExamEnt and self:GetUser() == ply and distSqr < 17000 then 
        local cursorX, cursorY = input.GetCursorPos()
        local aimVec = gui.ScreenToVector(cursorX, cursorY)
        local hitPos = util.IntersectRayWithPlane(CamPos, aimVec, pos, ang:Up())
        if hitPos then
            local localPos = WorldToLocal(hitPos, Angle(0,0,0), pos, ang)
            mouseX = localPos.x / scale
            mouseY = -localPos.y / scale
        end
    end

    cam.Start3D2D(pos, ang, scale)
        RNDX.DrawMaterial(0,0,0,922,700,color_white,MatBg)

        if self:GetUser() == ply then
            local isClick = CheckClick()
            local frameTime = FrameTime() 

            local exitX, exitY, exitW, exitH = 800, 25, 80, 30
            local exitHover = IsHovered(mouseX, mouseY, exitX, exitY, exitW, exitH)

            RNDX().Rect(exitX, exitY, exitW, exitH):Rad(4):Color(exitHover and C.InputHoverOverlay or C.ExitBtn):Draw()
            draw.SimpleText("✕", "Exam.Exit", exitX + 8, exitY + exitH/2 + 1, C.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText("Выйти", "Exam.Exit", exitX + exitW/2 + 8, exitY + exitH/2, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            if exitHover and isClick then
                net.Start("Exam_Toggle"); net.WriteEntity(self); net.WriteBool(false); net.SendToServer()
                
                ActiveExamEnt = nil
                gui.EnableScreenClicker(false)
                gui.HideGameUI()
                
                self.IsExiting = true 
            end

            if CurrentState == "MENU" then
                DrawSelectionScreen(mouseX, mouseY, isClick)
            else
                draw.SimpleText("Экзамен на знание ПДД", "Exam.Title", 40, 40, C.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

                RNDX.Draw(8, Layout.CardX - 20, Layout.CardY - 20, Layout.CardW + 40, Layout.CardH + 40, Color(16,16,16,217))
                RNDX.DrawOutlinedGradient(8, Layout.CardX - 20, Layout.CardY - 20, Layout.CardW + 40, Layout.CardH + 40, Color(255, 255, 255, 26), 2)

                local curY = Layout.CardY
                for i, line in ipairs(CurrentData.QuestionLines) do
                    draw.SimpleText(line, "Exam.Question", Layout.CardX, curY, C.TextDim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    curY = curY + 14
                end
                curY = curY + 15

                if CurrentData.ImgMat then
                    RNDX().Rect(Layout.CardX, curY, Layout.CardW, Layout.ImgH):Rad(8):Material(CurrentData.ImgMat):Draw()
                    curY = curY + Layout.ImgH + 10
                end

                local letters = {"A", "B", "C", "D"}
                for k, ansData in ipairs(CurrentData.Answers) do
                    local btnH = ansData.height
                    local isHover = IsHovered(mouseX, mouseY, Layout.CardX, curY, Layout.CardW, btnH)
                    local isSelected = (CurrentData.Selected == k)

                    local targetHover = (isHover and not isSelected) and 1 or 0
                    ansData.animHover = math.Approach(ansData.animHover or 0, targetHover, frameTime * 10)

                    local targetSelect = isSelected and 1 or 0
                    ansData.animSelect = math.Approach(ansData.animSelect or 0, targetSelect, frameTime * 8)

                    local letterBoxSize = btnH
                    local letterBoxX = Layout.CardX
                    local letterBoxY = curY + (btnH - letterBoxSize)/2
                    local textBoxX = Layout.CardX + btnH + 6
                    local textBoxW = Layout.CardW - btnH - 6

                    RNDX().Rect(letterBoxX, letterBoxY, letterBoxSize, letterBoxSize):Rad(6):Color(C.InputBg):Draw()
                    RNDX().Rect(textBoxX, curY, textBoxW, btnH):Rad(6):Color(C.InputBg):Draw()

                    if ansData.animHover > 0.01 then
                        local hoverAlpha = ansData.animHover * 255
                        local hoverColor = SetTempColor(C.InputHoverOverlay, hoverAlpha)
                        RNDX().Rect(letterBoxX, letterBoxY, letterBoxSize, letterBoxSize):Rad(6):Color(hoverColor):Draw()
                        RNDX().Rect(textBoxX, curY, textBoxW, btnH):Rad(6):Color(hoverColor):Draw()
                    end

                    if ansData.animSelect > 0.01 then
                        local selAlpha = ansData.animSelect * 255
                        SetTempColor(C.Red, selAlpha)
                        RNDX().Rect(letterBoxX, letterBoxY, letterBoxSize, letterBoxSize):Rad(6):Color(TempColor):Draw()
                        RNDX().Rect(textBoxX, curY, textBoxW, btnH):Rad(6):Color(TempColor):Draw()
                        TempColorWhite.a = selAlpha 
                        RNDX().Rect(letterBoxX, letterBoxY, letterBoxSize, letterBoxSize):Rad(6):Color(TempColorWhite):Material(MatA2):Draw()
                        RNDX().Rect(textBoxX, curY, textBoxW, btnH):Rad(6):Color(TempColorWhite):Material(MatA1):Draw()
                        local outlineAlpha = ansData.animSelect * 50
                        TempOutline.a = outlineAlpha 
                        RNDX.DrawOutlinedGradient(6, letterBoxX, letterBoxY, letterBoxSize, letterBoxSize, TempOutline, 1)
                        RNDX.DrawOutlinedGradient(6, textBoxX, curY, textBoxW, btnH, TempOutline, 1)
                    end

                    local textCol = (ansData.animSelect > 0.5) and C.Text or (isHover and C.Text or C.TextDim)
                    draw.SimpleText(letters[k] or k, "Exam.Letter", letterBoxX + letterBoxSize/2 - 2, letterBoxY + letterBoxSize/2 - 1, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                    local textStartY = curY + (btnH - (#ansData.lines * 18)) / 2 
                    for li, line in ipairs(ansData.lines) do
                        draw.SimpleText(line, "Exam.Answer", textBoxX + 15, textStartY + (li-1)*22 - 2, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
                    end

                    if isHover and isClick then
                        CurrentData.Selected = k
                        surface.PlaySound("ui/buttonclick.wav")
                    end
                    curY = curY + btnH + 10 
                end

                local footerY = Layout.CardY + Layout.CardH - 40
                local backW = 80
                local backHover = IsHovered(mouseX, mouseY, Layout.CardX, footerY, backW, 40)
                RNDX().Rect(Layout.CardX, footerY, backW, 40):Rad(6):Color(backHover and C.InputHoverOverlay or C.InputBg):Draw()
                draw.SimpleText("Назад", "Exam.Button", Layout.CardX + backW/2, footerY + 20, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                if backHover and isClick then
                   --
                end

                draw.SimpleText("Вопрос " .. CurrentData.Progress .. "/" .. CurrentData.Max, "Exam.Button", Layout.CardX + Layout.CardW/2 - 80, footerY + 20, C.TextDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                local nextW = 160
                local nextX = Layout.CardX + Layout.CardW - nextW
                local nextHover = IsHovered(mouseX, mouseY, nextX, footerY, nextW, 40)
                local isNextActive = (CurrentData.Selected ~= nil) 
                local targetNext = (isNextActive and nextHover) and 1 or 0
                CurrentData.animNext = math.Approach(CurrentData.animNext or 0, targetNext, frameTime * 10)
                local nextBaseColor = isNextActive and C.Red or Color(60, 30, 30)
                RNDX().Rect(nextX, footerY, nextW, 40):Rad(6):Color(nextBaseColor):Draw()

                if CurrentData.animNext > 0.01 then
                    local animAlpha = CurrentData.animNext * 255
                    local matColor = SetTempColor(Color(255,255,255), animAlpha) 
                    RNDX().Rect(nextX, footerY, nextW, 40):Rad(6):Color(matColor):Material(MatA1):Draw()
                    local outlineAlpha = CurrentData.animNext * 50
                    TempOutline.r = 255; TempOutline.g = 255; TempOutline.b = 255; TempOutline.a = outlineAlpha
                    RNDX.DrawOutlinedGradient(6, nextX, footerY, nextW, 40, TempOutline, 1)
                end

                local nextTextCol = isNextActive and C.Text or Color(100,100,100)
                draw.SimpleText("Далее", "Exam.Button", nextX + nextW/2, footerY + 20, nextTextCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                if nextHover and isClick and isNextActive then
                    net.Start("Exam_Answer"); net.WriteInt(CurrentData.Selected, 4); net.SendToServer()
                end
            end
        else
            surface.SetDrawColor(C.Bg)
            surface.DrawRect(0, 0, 922, 700)
            RNDX.DrawMaterial(0,922/2 - 478/2,700/2 - 120/2,478,120,color_white,MatLogo)
        end
    cam.End3D2D()
end

function ENT:Think()
    local ply = LocalPlayer()
    if self.IsExiting then
        if self:GetUser() ~= ply then
            self.IsExiting = false
        end
        return
    end

    if self:GetUser() == ply then
        if ActiveExamEnt ~= self then
            ActiveExamEnt = self
            CamPos = ply:EyePos()
            CamAng = ply:EyeAngles()
            gui.EnableScreenClicker(true)
        end
    elseif ActiveExamEnt == self then
        ActiveExamEnt = nil
        gui.EnableScreenClicker(false)
    end
end

hook.Add("CalcView", "ExamComputer_CalcView", function(ply, pos, angles, fov)
    if IsValid(ActiveExamEnt) then
        local targetPos = ActiveExamEnt:GetPos() + ActiveExamEnt:GetForward() * 20 + ActiveExamEnt:GetUp() * 16
        local lookPos = ActiveExamEnt:GetPos() + ActiveExamEnt:GetForward() * 8 + ActiveExamEnt:GetUp() * 16
        local targetAng = (lookPos - targetPos):Angle()
        CamPos = LerpVector(FrameTime() * 10, CamPos, targetPos)
        CamAng = LerpAngle(FrameTime() * 10, CamAng, targetAng)
        return { origin = CamPos, angles = CamAng, fov = 80, drawviewer = false }
    end
end)

hook.Add("StartCommand", "ExamComputer_InputLock", function(ply, cmd)
    if IsValid(ActiveExamEnt) then
        cmd:ClearMovement()
        cmd:RemoveKey(IN_ATTACK); cmd:RemoveKey(IN_ATTACK2); cmd:RemoveKey(IN_USE); cmd:RemoveKey(IN_JUMP); cmd:RemoveKey(IN_DUCK)
    end
end)
