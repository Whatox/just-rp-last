-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\pluv\\cl_anim.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local convarSmooth = CreateClientConVar("cl_pluv_smooth", "1", true, false, "Should we use smooth animations")

pluv.anim = pluv.anim or {}
pluv.anim.storage = pluv.anim.storage or {}

local anim = pluv.anim

local function Process(animation, panel)
    local isCompleted = animation:update(FrameTime())

    local think = animation.think
    local onComplete = animation.onComplete

    if think then
        think(animation, panel)
    end

    if isCompleted then
        if onComplete then
            onComplete(animation, panel)
        end

        return true
    end

    return false
end





function anim.Create(panel, length, data)
    anim.storage[panel] = anim.storage[panel] or {}

    assert(panel, "Argument #1 cannot be empty")
    assert(length, "Argument #2 cannot be empty")
    assert(data, "Argument #3 cannot be empty")
    assert(type(panel) == "Panel", "Argument #1 must be a panel, panel is used as storage, to work with table use \"subject\" field in data")
    assert(isnumber(length), "Argument #2 must be a number")
    assert(istable(data), "Argument #3 must be a table")

    local index = data.index or (table.Count(anim.storage[panel]) + 1)
    local subject = data.subject or panel
    local target = data.target or {}
    local easing = data.easing or "linear"

    local animation = pluv.tween.new(length, subject, target, easing)

    animation.index = index
    animation.think = data.think
    animation.onComplete = data.onComplete

    if (convarSmooth:GetBool()) then
        animation:set(0)
    else
        animation:set(length)
    end

    anim.storage[panel][index] = animation
end








function anim.Simple(panel, length, subject, target, index, easing)
    pluv.anim.Create(panel, length, {
        index = index,
        subject = subject,
        target = target,
        easing = easing
    })
end





function anim.Get(panel, index)
    local animations = anim.storage[panel] or {}

    return animations[index]
end

function anim.Skip(panel, index)
    local animations = anim.storage[panel] or {}
    local animation = animations[index]

    if (animation) then
        animation:set(animation.duration)
    end
end




function anim.Kill(panel, index)
    local animations = anim.storage[panel] or {}

    if index then
        animations[index] = nil
    else
        anim.storage[panel] = {}
    end
end


function anim.Controller()
    for panel, animations in pairs(anim.storage) do
        if IsValid(panel) then
            for index, animation in pairs(animations) do
                local isCompleted = Process(animation, panel)
                if isCompleted then
                    animations[index] = nil
                end
            end
        else
            anim.storage[panel] = nil
        end
    end
end


function anim.Init()
    hook.Add("Think", "pluv.anim.Controller", anim.Controller)
end

-- ANCHOR Test

-- local frame = vgui.Create("DFrame")
-- frame:SetSize(200, 200)
-- frame:Center()
-- frame.temp = {}
-- frame.temp.w = frame:GetWide()
-- frame.temp.h = frame:GetTall()

-- pluv.anim.Create(frame, 1, {
--     easing = "linear",
--     subject = frame.temp,
--     target = {
--         aw = 400,
--         ah = 400
--     },
--     think = function(self, panel)
--         panel:SetSize(self.subject.w, self.subject.h)
--     end,
--     onComplete = function(self, panel)
--         panel.temp = nil
--     end
-- })

-- anim.Init()

anim.Init()

local TOGGLER = {}
function TOGGLER:Init()
    self.Value = false
    self.Frac = 0
    self.ActiveColor = Color(194, 56, 56)
    self.InactiveColor = Color(48, 50, 58, 220)
    self.CircleColor = color_white
    self:SetText("")
    self:SetCursor("hand")
end
function TOGGLER:SetActiveColor(col) self.ActiveColor = col or Color(194, 56, 56) end
function TOGGLER:SetCircleColor(col) self.CircleColor = col or color_white end
function TOGGLER:SetValueNoAnim(val)
    self.Value = tobool(val)
    self.Frac = self.Value and 1 or 0
end
function TOGGLER:SetValue(val)
    self.Value = tobool(val)
    if self.OnChange then self:OnChange(self.Value) end
end
function TOGGLER:GetValue() return tobool(self.Value) end
function TOGGLER:DoClick()
    surface.PlaySound("ui/buttonclickrelease.wav")
    self:SetValue(not self.Value)
end
function TOGGLER:Paint(w, h)
    self.Frac = math.Approach(self.Frac or 0, self.Value and 1 or 0, FrameTime() * 8)
    local bg = Color(
        Lerp(self.Frac, self.InactiveColor.r, self.ActiveColor.r),
        Lerp(self.Frac, self.InactiveColor.g, self.ActiveColor.g),
        Lerp(self.Frac, self.InactiveColor.b, self.ActiveColor.b),
        245
    )
    local rad = math.floor(h * 0.5)
    if RNDX and RNDX.Draw then
        RNDX.Draw(rad, 0, 0, w, h, bg)
        RNDX.DrawOutlined(rad, 0, 0, w, h, Color(255, 255, 255, 35), 1)
        local pad = 3
        local d = h - pad * 2
        local cx = pad + d * 0.5 + (w - d - pad * 2) * self.Frac
        RNDX.DrawCircle(cx, h * 0.5, d, self.CircleColor)
    else
        draw.RoundedBox(rad, 0, 0, w, h, bg)
    end
end
vgui.Register("pluv.Toggler", TOGGLER, "DButton")
