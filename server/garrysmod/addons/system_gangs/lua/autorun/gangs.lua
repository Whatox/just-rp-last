-- "addons\\system_gangs\\lua\\autorun\\gangs.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
enc = enc or {}
enc.gangsmenu = enc.gangsmenu or {}

if SERVER then
    resource.AddWorkshop('3114345982')
end

local function IncludeDir(path)
    local files, folders = file.Find(path .. "/*", "LUA")
    
    for _, fileName in ipairs(files) do
        local filePath = path .. "/" .. fileName
        local prefix = fileName:sub(1, 3)
        
        if prefix == "cl_" then
            if CLIENT then
                include(filePath)
            end
            AddCSLuaFile(filePath)
        elseif prefix == "sv_" then
            if SERVER then
                include(filePath)
            end
        elseif prefix == "sh_" then
            AddCSLuaFile(filePath)
            include(filePath)
        else
            AddCSLuaFile(filePath)
            include(filePath)
        end
    end
    
    for _, folderName in ipairs(folders) do
        IncludeDir(path .. "/" .. folderName)
    end
end

hook.Add("Initialize", "enc.gangs.init", function()
    IncludeDir("gangs")
end)
