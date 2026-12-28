-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\cl_color.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local ColorMeta = FindMetaTable "Color" or {}
local Color = Color
local tonumber = tonumber
local Lerp = Lerp
local engine_TickInterval = engine.TickInterval
local math_min = math.min
local math_max = math.max
local math_floor = math.floor
local setmetatable = setmetatable

function ColorMeta:Offset(t)
    return Color(self.r + t, self.g + t, self.b + t, self.a)
end

local ImmutableColorMeta = {
    __metatable = ColorMeta,
}

local blockedMutations = {
    SetUnpacked = true,
    SetHex = true,
    SetEncodedRGB = true,
    SetEncodedRGBA = true,
    SetHue = true,
}

local function ReadOnlyMutationError()
    error("Attempted to modify immutable cached Color object", 2)
end

ImmutableColorMeta.__index = function(self, key)
    if blockedMutations[key] then
        return ReadOnlyMutationError
    end
    return ColorMeta[key]
end

ImmutableColorMeta.__newindex = function(self, key, val)
    error("Attempted to modify immutable cached Color field '" .. tostring(key) .. "'", 2)
end

function ImmutableColorMeta:Lerp(target_clr, frac)
    return Color(
        Lerp(frac, self.r, target_clr.r),
        Lerp(frac, self.g, target_clr.g),
        Lerp(frac, self.b, target_clr.b),
        Lerp(frac, self.a, target_clr.a)
    )
end

function ImmutableColorMeta:Copy()
    return Color(self.r, self.g, self.b, self.a)
end

local raw_table_Copy = table.Copy
function table.Copy(t, lookup_table)
    if t == nil then return nil end
    if debug.getmetatable(t) == ImmutableColorMeta then
        return Color(t.r, t.g, t.b, t.a)
    end
    return raw_table_Copy(t, lookup_table)
end

local immutableRegistry = setmetatable({}, { __mode = "k" })

local hexCache = {}
local hexAlphaCache = {}

local function CreateProtectedColor(r, g, b, a)
    local col = {
        r = r,
        g = g,
        b = b,
        a = a,
    }
    setmetatable(col, ImmutableColorMeta)
    immutableRegistry[col] = true
    return col
end

local function HexToColor(hex, alpha)
    if not hex then return Color(255, 255, 255, 255) end

    if alpha ~= nil then
        alpha = math_floor(alpha * 255 + 0.5) / 255
    end

    local hasAlpha = (alpha ~= nil and alpha ~= 1)
    if not hasAlpha then
        local cached = hexCache[hex]
        if cached then return cached end
    else
        local sub = hexAlphaCache[hex]
        if sub then
            local cached = sub[alpha]
            if cached then return cached end
        end
    end

    local clean = (hex:byte(1) == 35) and hex:sub(2) or hex
    local len = #clean

    local r, g, b
    if len == 3 then
        local rH = clean:sub(1, 1)
        local gH = clean:sub(2, 2)
        local bH = clean:sub(3, 3)
        r = tonumber(rH .. rH, 16) or 255
        g = tonumber(gH .. gH, 16) or 255
        b = tonumber(bH .. bH, 16) or 255
    else
        r = tonumber(clean:sub(1, 2), 16) or 255
        g = tonumber(clean:sub(3, 4), 16) or 255
        b = tonumber(clean:sub(5, 6), 16) or 255
    end

    local a = hasAlpha and math_min(255, math_max(0, math_floor(alpha * 255 + 0.5))) or 255
    local col = CreateProtectedColor(r, g, b, a)

    if not hasAlpha then
        hexCache[hex] = col
        hexCache[clean] = col
    else
        local sub = hexAlphaCache[hex]
        if not sub then
            sub = {}
            hexAlphaCache[hex] = sub
        end
        sub[alpha] = col

        if clean ~= hex then
            local cleanSub = hexAlphaCache[clean]
            if not cleanSub then
                cleanSub = {}
                hexAlphaCache[clean] = cleanSub
            end
            cleanSub[alpha] = col
        end
    end

    return col
end

local function LerpColor(a, b, c, d)
    local from, to, frac, target
    if type(a) == "number" then
        frac = a
        from = b
        to = c
        target = d
    else
        from = a
        to = b
        frac = c or engine_TickInterval()
        target = d
    end

    if not from or not to then return from or to end

    local fa = from.a or 255
    local ta = to.a or 255

    local r = Lerp(frac, from.r, to.r)
    local g = Lerp(frac, from.g, to.g)
    local b = Lerp(frac, from.b, to.b)
    local a = Lerp(frac, fa, ta)

    if target and not immutableRegistry[target] then
        target.r = r
        target.g = g
        target.b = b
        target.a = a
        return target
    end

    return Color(r, g, b, a)
end

local function OffsetColor(incolor, offset)
    if not incolor then return end
    return Color(incolor.r + offset, incolor.g + offset, incolor.b + offset, incolor.a or 255)
end

local function ToSRGB(incolor, alpha)
    if not incolor then return end
    return Color(incolor.r, incolor.g, incolor.b, 255 * (alpha or 1))
end

upui.HexColor = HexToColor
upui.LerpColor = LerpColor
upui.OffsetColor = OffsetColor
upui.ColorSRGB = ToSRGB