


enc = enc or {}
if CLIENT then
    if not enc.w then enc.w = function(px) return math.Round(px * ScrW() / 1920) end end
    if not enc.h then enc.h = function(px) return math.Round(px * ScrH() / 1080) end end
    enc.icons = enc.icons or {}
    enc.clrs = enc.clrs or {
        white=Color(255,255,255), whitea=Color(255,255,255,127),
        bg=Color(26,26,26), inbg=Color(22,22,22,190), line=Color(40,40,40),
        search=Color(24,24,24), scroll=Color(255,77,119), scrollbg=Color(24,24,24),
        black=Color(0,0,0), nill=Color(0,0,0,0),
        inbg1=Color(22,22,22,220), inbg2=Color(32,32,32,220), rose=Color(180,53,52),
        areaslot=Color(34,34,36,210), outline=Color(255,255,255,22), whiteaa=Color(255,255,255,35),
    }
end

local function IncludeDir(path)
    local f,d = file.Find(path..'/*','LUA')

    for k, v in ipairs(f) do 
        local a = path..'/'..v

        local pref = v:sub(1,3)
        if pref == 'cl_' then 
            if CLIENT then 
                include(a)
            else 
                AddCSLuaFile(a)
            end
        elseif pref == 'sv_' then
            include(a)
        else 
            AddCSLuaFile(a)
            include(a)
        end
    end

    for k,v in ipairs(d) do 
        IncludeDir(path..'/'..v)
    end
end
IncludeDir('scoreboard')

if SERVER then
    resource.AddWorkshop("3114346762") -- just_misc
resource.AddWorkshop("3114345982") -- just_ui
end



