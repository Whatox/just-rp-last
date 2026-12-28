-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\panels\\cl_multiscroll.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local PANEL = {}

function PANEL:Init()
    self.Rows        = 2
    self.Items       = {}
    self.OffsetX     = 0
    self.TargetOffsetX = 0
    self.FrameTime   = 0
    self.GapX        = 8
    self.GapY        = 8

    self.pnlCanvas = vgui.Create("Panel", self)
    self.pnlCanvas:SetMouseInputEnabled(false)

    self.scrollTrack = vgui.Create("Panel", self)
    self.scrollTrack.Paint = function(s, w, h)
        RNDX.Draw(12, 0, 0, w, h, upui.HexColor('141414', .45))
    end

    self.scrollThumb = vgui.Create("DButton", self.scrollTrack)
    self.scrollThumb:SetText("")
    self.scrollThumb.Paint = function(s, w, h)
        RNDX.Draw(12, 0, 0, w, h, upui.HexColor('C23838'))
        RNDX.DrawOutlined(12, 0, 0, w, h, upui.HexColor('FFFFFF', .1))
    end
    self.scrollThumb.OnMousePressed = function(s, mc)
        if mc ~= MOUSE_LEFT then return end
        s.dragging    = true
        s.dragStartX  = gui.MouseX()
        s.dragStartOff = self.TargetOffsetX
    end
    self.scrollThumb.OnMouseReleased = function(s)
        s.dragging = false
    end
end

function PANEL:SetRows(n)   self.Rows = n end
function PANEL:SetGap(gx, gy) self.GapX = gx or 8 self.GapY = gy or 8 end

function PANEL:AddPanel(pnl)
    table.insert(self.Items, pnl)
    pnl:SetParent(self.pnlCanvas)
    self:InvalidateLayout(true)
end

function PANEL:Clear()
    self.pnlCanvas:Clear()
    self.Items = {}
end

function PANEL:OnMouseWheeled(dlta)
    local maxScroll = math.max(0, self.pnlCanvas:GetWide() - self:GetWide())
    self.TargetOffsetX = math.Clamp(self.TargetOffsetX + dlta * -100, 0, maxScroll)
    self:InvalidateLayout(true)
    return true
end

function PANEL:Think()
    local ft = VGUIFrameTime() - self.FrameTime
    self.FrameTime = VGUIFrameTime()

    if IsValid(self.scrollThumb) and self.scrollThumb.dragging then
        local dx        = gui.MouseX() - self.scrollThumb.dragStartX
        local trackW    = self.scrollTrack:GetWide()
        local thumbW    = self.scrollThumb:GetWide()
        local maxScroll = math.max(0, self.pnlCanvas:GetWide() - self:GetWide())
        self.TargetOffsetX = math.Clamp(
            self.scrollThumb.dragStartOff + (dx / math.max(1, trackW - thumbW)) * maxScroll,
            0, maxScroll
        )
        self:InvalidateLayout(true)
    end

    if math.abs(self.OffsetX - self.TargetOffsetX) > 0.5 then
        self.OffsetX = math.Approach(self.OffsetX, self.TargetOffsetX, 10 * math.abs(self.TargetOffsetX - self.OffsetX) * ft)
        self:InvalidateLayout(true)
    else
        self.OffsetX = self.TargetOffsetX
    end
end

function PANEL:PerformLayout()
    local w, h   = self:GetSize()
    local rows   = self.Rows
    local gx, gy = self.GapX, self.GapY
    local sbH    = 6
    local sbMarg = 6

    local contentH = h - sbH - sbMarg * 2
    local rowH     = (contentH - gy * (rows - 1)) / rows

    self.pnlCanvas:SetPos(0, 0)
    self.pnlCanvas:SetTall(contentH)

    local canvasW = 0
    for i, pnl in ipairs(self.Items) do
        if not IsValid(pnl) or not pnl:IsVisible() then continue end

    
        local col = math.floor((i - 1) / rows)
        local row = (i - 1) % rows

        local px = col * (pnl:GetWide() + gx)
        local py = row * (rowH + gy)

        pnl:SetPos(px, py)
        pnl:SetTall(rowH)

        canvasW = math.max(canvasW, px + pnl:GetWide())
    end

    self.pnlCanvas:SetWide(canvasW + gx)

    local maxScroll = math.max(0, self.pnlCanvas:GetWide() - w)
    self.TargetOffsetX = math.Clamp(self.TargetOffsetX, 0, maxScroll)
    self.OffsetX       = math.Clamp(self.OffsetX, 0, maxScroll)
    self.pnlCanvas.x   = -self.OffsetX


    self.scrollTrack:SetPos(0, h - sbH - sbMarg)
    self.scrollTrack:SetSize(w, sbH)

    if maxScroll > 0 then
        local thumbW = math.max(40, math.floor(w * (w / self.pnlCanvas:GetWide())))
        local thumbX = math.floor((self.OffsetX / maxScroll) * (w - thumbW))
        self.scrollThumb:SetPos(thumbX, 0)
        self.scrollThumb:SetSize(thumbW, sbH)
        self.scrollThumb:SetVisible(true)
        self.scrollTrack:SetVisible(true)
    else
        self.scrollThumb:SetVisible(false)
        self.scrollTrack:SetVisible(false)
    end
end

vgui.Register("upui.MultiScroll", PANEL, "EditablePanel")