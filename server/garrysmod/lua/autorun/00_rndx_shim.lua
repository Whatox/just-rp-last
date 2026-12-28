-- Compatibility shim for the RNDX glass UI library used by several ported addons.
-- The original library wasn't shipped in the client cache; this draws simple flat panels
-- with the same chainable API so menus open and work instead of throwing errors.

RNDX = RNDX or {}
if type(RNDX) ~= "table" then RNDX = {} end
RNDX.SHAPE_IOS = 1
RNDX.SHAPE_CIRCLE = 2

local B = {}
B.__index = B

local function new(shape, x, y, w, h)
    return setmetatable({
        shape = shape or RNDX.SHAPE_IOS,
        x = x or 0, y = y or 0, w = w or 0, h = h or 0,
        _rad = 0, _color = Color(30, 30, 40, 220),
        _outline = 0, _alpha = 1,
    }, B)
end

function B:Rad(v) self._rad = tonumber(v) or 0 return self end
function B:Color(r, g, b, a)
    if istable(r) then
        self._color = Color(r.r or 255, r.g or 255, r.b or 255, r.a or 255)
    else
        self._color = Color(r or 30, g or 30, b or 40, a or 255)
    end
    return self
end
function B:Tint() return self end
function B:TintStrength() return self end
function B:Saturation() return self end
function B:GlassBlur() return self end
function B:EdgeSmooth() return self end
function B:Strength() return self end
function B:Speed() return self end
function B:Shimmer() return self end
function B:Grain() return self end
function B:Shadow() return self end
function B:Flags() return self end
function B:Material() return self end
function B:Outline(v) self._outline = tonumber(v) or 0 return self end
function B:Alpha(v) self._alpha = tonumber(v) or 1 return self end

function B:Circle(cx, cy, size)
    size = size or 0
    self.shape = RNDX.SHAPE_CIRCLE
    self.x, self.y, self.w, self.h = cx - size / 2, cy - size / 2, size, size
    return self
end

function B:Draw()
    local c = self._color
    local a = math.Clamp((c.a or 255) * (self._alpha or 1), 0, 255)
    local col = Color(c.r, c.g, c.b, a)
    local rad = self._rad or 0
    if self.shape == RNDX.SHAPE_CIRCLE then
        draw.RoundedBox(math.max(rad, math.min(self.w, self.h) / 2), self.x, self.y, self.w, self.h, col)
    else
        draw.RoundedBox(rad, self.x, self.y, self.w, self.h, col)
    end
    if (self._outline or 0) > 0 then
        surface.SetDrawColor(c.r, c.g, c.b, math.min(255, a + 20))
        surface.DrawOutlinedRect(self.x, self.y, self.w, self.h, self._outline)
    end
end

function RNDX.Rect(x, y, w, h) return new(RNDX.SHAPE_IOS, x, y, w, h) end
function RNDX.Liquid(x, y, w, h) return new(RNDX.SHAPE_IOS, x, y, w, h) end
function RNDX.Circle(cx, cy, size) return new(RNDX.SHAPE_CIRCLE):Circle(cx, cy, size) end
function RNDX.EnsureFB() end
function RNDX.DrawBlur(x, y, w, h, mat, r, g, b, a, amount)
    surface.SetDrawColor(r or 0, g or 0, b or 0, a or 140)
    surface.DrawRect(x or 0, y or 0, w or ScrW(), h or ScrH())
end
function RNDX.DrawMaterial(x, y, w, h, col, mat)
    if not mat then return end
    surface.SetDrawColor(col or color_white)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x, y, w, h)
end
function RNDX.DrawOutlinedGradient() end

-- make RNDX() callable while still being a table
if not getmetatable(RNDX) or not getmetatable(RNDX).__call then
    setmetatable(RNDX, { __call = function(_, x, y, w, h) return new(RNDX.SHAPE_IOS, x, y, w, h) end })
end

-- small helper used by the printer UI
if not DrawGrid then
    function DrawGrid(x, y, w, h, step, alpha)
        step = math.max(tonumber(step) or 20, 4)
        alpha = math.Clamp(tonumber(alpha) or 10, 0, 255)
        surface.SetDrawColor(255, 255, 255, alpha)
        for i = 0, math.floor(w / step) do
            surface.DrawRect(x + i * step, y, 1, h)
        end
        for j = 0, math.floor(h / step) do
            surface.DrawRect(x, y + j * step, w, 1)
        end
    end
end
