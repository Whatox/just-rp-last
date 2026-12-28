-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\cl_fonts.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local string_format = string.format
local upui = upui
local math_Round = math.Round
local surface_CreateFont = surface.CreateFont

local tonumber = tonumber
local ScrH = ScrH
local hook_Add = hook.Add

upui.font = upui.font or {}
upui.font.storage = upui.font.storage or {}
upui.font.patterns = upui.font.patterns or {}
upui.font.fontNameTemplate = 'upui.%s.%i'

local patternCache = {}
local fonts = upui.font.patterns

function upui.font.Create(pattern, parameters, noScaling)
    if not pattern then return end

    local cacheKey
    if parameters or noScaling then
        cacheKey = pattern .. "\x01" .. (parameters or "") .. "\x01" .. (noScaling and "1" or "0")
    else
        cacheKey = pattern
    end

    local cachedName = patternCache[cacheKey]
    if cachedName and upui.font.storage[cachedName] then
        return cachedName
    end

    local atIdx = pattern:find('@', 1, true)
    if not atIdx then return end

    local family = pattern:sub(1, atIdx - 1)
    local rest = pattern:sub(atIdx + 1)
    local nextAt = rest:find('@', 1, true)
    local sizeStr = nextAt and rest:sub(1, nextAt - 1) or rest
    local size = tonumber(sizeStr)

    if not family or #family == 0 or not size then return end

    if family == "Gilroy Bold" then
        family = "Gilroy-Bold"
    elseif family == "Noto Sans Medium" or family == "Noto Sans" then
        family = "Gilroy-Medium"
    elseif family == "Prototype" then
        family = "Prototype [RUS by Daymarius]"
    end

    local name = string_format(upui.font.fontNameTemplate, family, size)

    if not fonts[name] then
        fonts[name] = {pattern = pattern, parameters = parameters, noScaling = noScaling}
    end

    if upui.font.storage[name] then
        patternCache[cacheKey] = name
        return name
    end

    if not noScaling then
        size = math_Round(size / 900 * ScrH())
    end

    local data = {
        font = family,
        size = size,
        extended = true,
        antialias  = true
    }

    if parameters then
        for str in parameters:gmatch('[^;]+') do
            local colIdx = str:find(':', 1, true)
            if colIdx then
                local key = str:sub(1, colIdx - 1)
                local val = str:sub(colIdx + 1)
                if val == 'true' then
                    data[key] = true
                elseif val == 'false' then
                    data[key] = false
                else
                    data[key] = tonumber(val) or val
                end
            end
        end
    end

    surface_CreateFont(name, data)
    upui.font.storage[name] = true
    patternCache[cacheKey] = name

    return name
end

function upui.font.CreateSimple(pattern, size)
    return upui.font.Create(pattern, size, true)
end

function upui.font.Get(name)
    return upui.font.storage[name]
end

upui.Font = upui.font.Create
upui.FontSimple = upui.font.CreateSimple

function upui.font.Reset(w, h)
    if h == ScrH() then return end
    upui.font.storage = {}
    patternCache = {}
    for name, font in pairs(fonts) do
        if font.noScaling then upui.font.storage[name] = true end
        upui.font.Create(font.pattern, font.parameters, font.noScaling)
    end
    hook.Run('UPUI::FontsUpdated')
end

hook_Add('OnScreenSizeChanged', 'upui.font.Reset', upui.font.Reset)
