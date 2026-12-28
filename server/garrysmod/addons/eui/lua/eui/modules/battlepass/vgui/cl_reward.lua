


local simpleText = draw.SimpleText
local roundedBox = paint.roundedBoxes.roundedBox
local drawCircle = paint.circles.drawCircle

local sh = eui.ScaleTall

local PANEL = {}

eui.Accessor(PANEL, 'Active')
eui.Accessor(PANEL, 'Taked')
eui.Accessor(PANEL, 'Premium')

function PANEL:Init()
    self.rotate = 0
    self.effect = nil
end

function PANEL:SetName(name)
    self.name = self:Add('eui.Label')
    self.name:Dock(BOTTOM)
    self.name:Margin(0, 0, 0, sh(10))
    self.name:SetInfo(name, eui.Font('16:SemiBold'))
    self.name:SetContentAlignment(5)
end

function PANEL:SetIcon(icon, model)
    self.icon = icon

    if not model then return end

    self.model = self:Add('DModelPanel')
    self.model:Dock(FILL)
    self.model:SetModel(icon)
    self.model:SetFOV(75)
    local mn, mx = self.model.Entity:GetRenderBounds()
    local size = 12
    size = math.max(size, math.abs(mn.x) + math.abs(mx.x))
    size = math.max(size, math.abs(mn.y) + math.abs(mx.y))
    size = math.max(size, math.abs(mn.z) + math.abs(mx.z))
    self.model:SetCamPos(Vector(size, size, size))
    self.model:SetLookAt((mn + mx) * 0.5)
    self.model:SetMouseInputEnabled(false)
    function self.model:LayoutEntity(ent)
        return false
    end
end

function PANEL:SetColor(color)
    self.color = color
    self.clr = ColorAlpha(color, 20)
    self.clr1 = ColorAlpha(color, 0)
end

local function wrapText(text, n)
    local result = ''
    local currentLine = ''
    local words = string.Explode(' ', text)

    for _, word in next, words do
        if #currentLine + #word + 1 > n then
            result = result .. currentLine .. '\n'
            currentLine = word
        else
            if currentLine == '' then currentLine = word continue end

            currentLine = currentLine .. ' ' .. word
        end
    end

    if currentLine ~= '' then
        result = result .. currentLine
    end

    return result
end

function PANEL:SetDesc(desc)
    self.desc = desc

    self.wrap = string.Wrap(eui.Font('16:Medium'), desc, self:GetWide() - 12)
end

function PANEL:Paint2D(w, h)
    local x, y = self:LocalToScreen(0, 0)

    roundedBox(10, x, y, w, h, self.color)

    local y = 0
    for k, v in next, self.wrap do
        local _, newY = simpleText(v, eui.Font('16:Medium'), w / 2, y, color_white, 1)
    
        y = y + newY
    end
end

local drawOutline = paint.outlines.drawOutline
function PANEL:Paint(w, h)
    local x, y = self:LocalToScreen(0, 0)

    paint.startPanel(self, false, true)
        eui.Mask(function()
            roundedBox(10, x, y, w, h, eui.Color('121514'))
        end, function()
            drawCircle(x, y, w / 2.5, h / 2.5, {self.clr, self.clr1})
        end)

        if self:GetTaked() and LocalPlayer():GetBPRewards()[self:GetPremium()] and LocalPlayer():GetBPRewards()[self:GetPremium()][self:GetTaked()] or false then
            drawOutline(10, x + 1, y + 1, w - 2, h - 2, eui.Color('43AC41'), nil, 1)
        end
        
        roundedBox(6, x + 10, y + 10, sh(25), sh(6), self.color)

        if not self:GetActive() then
            roundedBox(10, x, y, w, h, eui.Color('FFFFFF', 1))
        end

        if self.icon and not self.model then
            eui.DrawMaterial(self.icon, w / 2 - h / 4, h / 4, h / 2, h / 2)
        end
    paint.endPanel(false, true)

    self.angles = { // бля кароче тут не перф апдате но мне похуй, или я это исправил 😁┻━┻ ︵ ＼( °□° )／ ︵ ┻━┻
        {
            old = 125, hover = 0, func = 'Right',
            center = Vector(x, y + h / 2),
            x = x - h + sh(15), y = y + w - sh(15)
        },
        {
            old = -125, hover = 0, func = 'Right',
            center = Vector(x + w, y + h / 2),
            x = x + sh(45), y = y - sh(15)
        },
        {
            old = 95, hover = 0, func = 'Forward',
            center = Vector(x + w / 2, y),
            x = x - sh(95), y = y, y1 = -h, h = h
        },
        {
            old = -95, hover = 0, func = 'Forward',
            center = Vector(x + w / 2, y + h),
            x = x - sh(95), y = y + w - sh(30), y1 = 0, h = h
        }
    }

    local angl = self.angles[self.effect]
    if not angl then return end

    local m = Matrix()
    local angle = Angle(0, 90, 90)

    self.rotate = eui.Lerp(self.rotate, self:IsHovered() and angl.hover or angl.old)
    angle:RotateAroundAxis(angle[angl.func](angle), self.rotate)

    cam.Start3D(Vector(angl.x, angl.y), Angle(0, 0, 180), 62, x, y + (angl.y1 or 0), w, h + (angl.h or 0), 0.001, 10000)
        m:Translate(angl.center)
        m:SetAngles(angle)
        m:Translate(-angl.center)
        cam.PushModelMatrix(m)
            self:Paint2D(w, h)
        cam.PopModelMatrix()
    cam.End3D()
end


function PANEL:OnCursorEntered()
    self:SetCursor('hand')
    chat.PlaySound()

    local w, h = self:GetSize()
    local x, y = self:CursorPos()
    local previousEffect = self.effect

    if x <= 10 then
        self.effect = 1
    end

    if x >= w - 10 then
        self.effect = 2
    end
    
    if y <= 10 then
        self.effect = 3
    end
    
    if y >= h - 10 then
        self.effect = 4
    end


    if self.effect and self.effect ~= previousEffect then
        local angl = self.angles[self.effect]
        if not angl then return end

        self.rotate = angl.old
    end

    if not IsValid(self.model) then return end
    self.model:Hide()
end

function PANEL:OnCursorExited()
    local w, h = self:GetSize()
    local x, y = self:CursorPos()
    local previousEffect = self.effect

    if x <= 10 then
        self.effect = 1
    end

    if x >= w - 10 then
        self.effect = 2
    end
    
    if y <= 10 then
        self.effect = 3
    end
    
    if y >= h - 10 then
        self.effect = 4
    end

    if not IsValid(self.model) then return end
    self.model:Show()
end

vgui.Register('eui.battlepass.Reward', PANEL, 'eui.Button')

-- if IsValid(DEBUG) then
    -- DEBUG:Remove()
-- end

-- DEBUG = eui.battlepass.Menu()



