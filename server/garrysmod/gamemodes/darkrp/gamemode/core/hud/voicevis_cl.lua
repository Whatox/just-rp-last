-- "gamemodes\\darkrp\\gamemode\\core\\hud\\voicevis_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Войс-худ (перенесён из присланной сборки, тот, что на референсе):
-- тёмная плашка, слева портрет модели в сером квадрате, справа ник и профессия.
-- Плашка темнеет, когда игрок говорит громче. Фон — донатная картинка с imgur
-- (C-меню → Персонаж → Голосовой фон), видна сквозь затемнение.
PLAYER.GetJobColor = PLAYER.GetJobColor or function(self) return team.GetColor(self:Team()) end

rp.voicehud = rp.voicehud or {}
local VH = rp.voicehud

-- размеры оригинала (300x60 на 1080p), масштабируются под разрешение
local function s(y) return math.max(math.Round(y * ScrH() / 1080), 1) end
function VH.W() return s(300) end
function VH.H() return s(60) end

local function fonts()
    -- аналоги DarkRPHUD2 / DarkRPHUD1 из оригинала
    surface.CreateFont('rp.vh.name', {font = 'Roboto', size = s(23), weight = 400, shadow = true, extended = true})
    surface.CreateFont('rp.vh.job', {font = 'DejaVu Sans', size = s(20), weight = 600, shadow = true, extended = true})
end
fonts()

local bgColor = Color(30, 30, 30, 250)
local bgIcon = Color(50, 50, 50, 255)
local tColor = Color(200, 200, 200)
local matClr = Color(255, 255, 255, 220)
-- камера портрета из оригинала
local camPos = Vector(104.844879, -81.280373, 62.271942)
local camAng = Angle(4.057, 141.358, 0)

local PlayerVoicePanels = {}

local function displayName(pl)
    local radio = pl:GetNetVar('RC_RadioOnSpeak') and '[РАЦИЯ] ' or ''
    local jt = pl.GetJobTable and pl:GetJobTable()
    if jt and jt.reversed then return radio .. (pl:GetJobName() or pl:Nick()) end
    return radio .. pl:Name()
end

local function jobName(pl)
    return (pl.GetJobName and pl:GetJobName()) or team.GetName(pl:Team())
end

-- картинка «cover»: заполняет плашку с обрезкой по краям
local function drawCover(mat, x, y, w, h)
    local mw, mh = mat:Width(), mat:Height()
    if mw <= 0 or mh <= 0 then return end
    local u0, v0, u1, v1 = 0, 0, 1, 1
    local ar, mr = w / h, mw / mh
    if mr > ar then
        local k = ar / mr
        u0, u1 = 0.5 - k / 2, 0.5 + k / 2
    else
        local k = mr / ar
        v0, v1 = 0.5 - k / 2, 0.5 + k / 2
    end
    surface.SetMaterial(mat)
    surface.SetDrawColor(matClr)
    surface.DrawTexturedRectUV(x, y, w, h, u0, v0, u1, v1)
end

local function clipText(text, fnt, maxw)
    surface.SetFont(fnt)
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 and surface.GetTextSize(text .. '…') > maxw do
        text = text:gsub('[%z\1-\127\194-\244][\128-\191]*$', '')
    end
    return text .. '…'
end

local PANEL = {}

function PANEL:Init()
    self:SetSize(VH.W(), VH.H())
    self:DockMargin(0, s(5), 0, 0)

    self.Model = vgui.Create('DModelPanel', self)
    self.Model:SetMouseInputEnabled(false)
    self.Model:SetCamPos(camPos)
    self.Model:SetLookAng(camAng)
    self.Model:SetFOV(19.677134609016)
    self.Model.LayoutEntity = function(mp, ent)
        local pl = self.pl
        if IsValid(pl) then
            ent:SetSkin(pl:GetSkin())
            for i = 0, pl:GetNumBodyGroups() - 1 do ent:SetBodygroup(i, pl:GetBodygroup(i)) end
        end
    end
end

function PANEL:PerformLayout(w, h)
    self.Model:SetPos(s(5), s(5))
    self.Model:SetSize(s(55), s(50))
end

function PANEL:Setup(pl, urlFn)
    self.pl = pl
    self.urlFn = urlFn
    self.mdl = nil
    self:InvalidateLayout()
end

function PANEL:Think()
    local pl = self.pl
    if not IsValid(pl) then
        if not self.preview then self:Remove() end
        return
    end
    local m = pl:GetModel()
    if m ~= self.mdl then
        self.mdl = m
        self.Model:SetModel(m)
    end
    if self.fadeAnim then self.fadeAnim:Run() end
end

function PANEL:Paint(w, h)
    local pl = self.pl
    if not IsValid(pl) then return end
    local url = self.urlFn and self.urlFn() or pl:GetNWString('rp_vbg', '')
    local mat = rp.voicebg and rp.voicebg.GetMaterial(url)

    local vol = self.preview and (0.35 + math.sin(RealTime() * 6) * 0.25) or pl:VoiceVolume()
    local a = 255 * math.Clamp(vol + 0.6, 0.1, 1)
    if mat then
        drawCover(mat, 0, 0, w, h)
        a = a * 0.6 -- сквозь затемнение видно картинку
    end
    bgColor.a = a

    draw.RoundedBox(1, 0, 0, w, h, bgColor)
    draw.RoundedBox(1, s(2), s(2), h - s(4), h - s(4), bgIcon)

    local tx = s(65)
    draw.SimpleText(clipText(displayName(pl), 'rp.vh.name', w - tx - s(6)), 'rp.vh.name', tx, s(5), tColor, 0, 3)
    draw.SimpleText(clipText(jobName(pl) or '???', 'rp.vh.job', w - tx - s(6)), 'rp.vh.job', tx, s(35), tColor, 0, 3)
end

function PANEL:FadeOut(anim, delta)
    if anim.Finished then
        if IsValid(PlayerVoicePanels[self.pl]) then
            PlayerVoicePanels[self.pl]:Remove()
            PlayerVoicePanels[self.pl] = nil
        end
        return
    end
    self:SetAlpha(255 - 255 * delta)
end

derma.DefineControl('rpVoicePlate', '', PANEL, 'DPanel')

-- предпросмотр для меню голосового фона
function VH.CreatePreview(parent, urlFn)
    local p = vgui.Create('rpVoicePlate', parent)
    p.preview = true
    p:Setup(LocalPlayer(), urlFn)
    return p
end

hook.Add('InitPostEntity', 'ba.vv_new.InitPostEntity', function() timer.Simple(10, function()
    function GAMEMODE:PlayerStartVoice(pl)
        if not IsValid(g_VoicePanelList) or not IsValid(pl) then return end

        if IsValid(PlayerVoicePanels[pl]) then
            if PlayerVoicePanels[pl].fadeAnim then
                PlayerVoicePanels[pl].fadeAnim:Stop()
                PlayerVoicePanels[pl].fadeAnim = nil
            end
            PlayerVoicePanels[pl]:SetAlpha(255)
            return
        end

        local pnl = g_VoicePanelList:Add('rpVoicePlate')
        pnl:Dock(BOTTOM)
        pnl:Setup(pl)
        PlayerVoicePanels[pl] = pnl
    end

    function GAMEMODE:PlayerEndVoice(pl)
        local p = PlayerVoicePanels[pl]
        if IsValid(p) and not p.fadeAnim then
            p.fadeAnim = Derma_Anim('FadeOut', p, p.FadeOut)
            p.fadeAnim:Start(0.25)
        end
    end

    -- справа внизу, новые плашки растут вверх (как в оригинале)
    local function build()
        fonts()
        if IsValid(g_VoicePanelList) then g_VoicePanelList:Remove() end
        g_VoicePanelList = vgui.Create('DPanel')
        g_VoicePanelList:ParentToHUD()
        g_VoicePanelList:SetSize(VH.W(), ScrH() - s(100) - s(70))
        g_VoicePanelList:SetPos(ScrW() - VH.W() - s(5), s(70))
        g_VoicePanelList.Paint = function() end
        PlayerVoicePanels = {}
    end
    timer.Simple(0, build)
    hook.Add('OnScreenSizeChanged', 'rp.voicehud', function() timer.Simple(0, build) end)
end) end)
