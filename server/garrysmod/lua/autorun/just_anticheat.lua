-- JustRP Anti-Cheat + Auto & Manual Screengrab -> Web Panel :2828
if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("JustAC::ClientDetect")
    util.AddNetworkString("JustAC::RequestScreen")
    util.AddNetworkString("JustAC::UploadScreen")

    JustAC_Cfg = JustAC_Cfg or {
        enabled = true,
        antiaim = true,
        aimbot = true,
        spinbot = true,
        bhop = true,
        speedhack = true,
        cslua = true,
    }
    local function LoadACConfig()
        if file.Exists("ac_config.txt", "DATA") then
            local t = util.JSONToTable(file.Read("ac_config.txt", "DATA") or "")
            if istable(t) then
                for k, v in pairs(t) do JustAC_Cfg[k] = (v == true) end
            end
        end
    end
    LoadACConfig()
    concommand.Add("justac_reloadcfg", function(adm)
        if IsValid(adm) and not (adm.IsAdmin and adm:IsAdmin()) then return end
        LoadACConfig()
        print("[JustAC] Config reloaded. enabled=" .. tostring(JustAC_Cfg.enabled))
    end)

    file.CreateDir("ac_screens")
    local function SaveDetectionLocal(tbl)
        local list = {}
        if file.Exists("ac_detections.txt", "DATA") then
            list = util.JSONToTable(file.Read("ac_detections.txt", "DATA") or "") or {}
        end
        list[#list + 1] = tbl
        if #list > 200 then table.remove(list, 1) end
        file.Write("ac_detections.txt", util.TableToJSON(list))
    end

    local AC_URL = "http://127.0.0.1:2828/api/detect"
    local SG_URL = "http://127.0.0.1:2828/api/screengrab"
    local lastAlert = {}
    local sgBuffers = {}

    function JustAC_RequestScreen(ply, reason, detId)
        if not IsValid(ply) or ply:IsBot() then return end
        detId = detId or ("manual_" .. ply:SteamID64() .. "_" .. tostring(math.floor(SysTime() * 100)))
        if reason then
            local detTbl = {
                id = detId,
                name = ply:Nick(),
                steamid = ply:SteamID(),
                steamid64 = ply:SteamID64(),
                type = reason,
                details = "Запрошен с сайта (:2828)",
                time = os.date("%Y-%m-%d %H:%M:%S")
            }
            SaveDetectionLocal(detTbl)
            HTTP({
                url = AC_URL,
                method = "POST",
                type = "application/json",
                body = util.TableToJSON({
                    id = detId,
                    name = ply:Nick(),
                    steamid = ply:SteamID(),
                    steamid64 = ply:SteamID64(),
                    type = reason,
                    details = "Запрошен с сайта (:2828)",
                    time = os.date("%Y-%m-%d %H:%M:%S")
                }),
                success = function() end,
                failed = function() end
            })
        end
        net.Start("JustAC::RequestScreen")
            net.WriteString(detId)
        net.Send(ply)
    end

    concommand.Add("justac_screengrab", function(adm, _, args)
        if IsValid(adm) and not (adm.IsAdmin and adm:IsAdmin()) then return end
        local target = tostring(args[1] or "")
        for _, p in ipairs(player.GetAll()) do
            if IsValid(p) and (p:SteamID64() == target or p:SteamID() == target) then
                JustAC_RequestScreen(p, "Manual Screengrab")
                print("[JustAC] Requested screengrab from " .. p:Nick())
                return
            end
        end
    end)

    local function ReportCheat(ply, cheatType, details)
        if not JustAC_Cfg.enabled then return end
        if not IsValid(ply) or ply:IsBot() then return end
        local key = ply:SteamID64() .. ":" .. cheatType
        if (lastAlert[key] or 0) > CurTime() then return end
        lastAlert[key] = CurTime() + 6

        local detId = ply:SteamID64() .. "_" .. tostring(math.floor(SysTime() * 100))
        local detTbl = {
            id = detId,
            name = ply:Nick(),
            steamid = ply:SteamID(),
            steamid64 = ply:SteamID64(),
            type = cheatType,
            details = tostring(details or ""),
            time = os.date("%Y-%m-%d %H:%M:%S")
        }
        SaveDetectionLocal(detTbl)
        local payload = util.TableToJSON(detTbl)

        HTTP({
            url = AC_URL,
            method = "POST",
            type = "application/json",
            body = payload,
            success = function() end,
            failed = function() end
        })

        JustAC_RequestScreen(ply, nil, detId)

        for _, adm in ipairs(player.GetAll()) do
            if IsValid(adm) and adm.IsAdmin and adm:IsAdmin() then
                adm:ChatPrint("[AntiCheat] " .. ply:Nick() .. " (" .. ply:SteamID() .. ") -> " .. cheatType .. ": " .. tostring(details or ""))
            end
        end
    end

    net.Receive("JustAC::ClientDetect", function(_, ply)
        if not JustAC_Cfg.enabled or not JustAC_Cfg.cslua then return end
        if not IsValid(ply) then return end
        ReportCheat(ply, net.ReadString(), net.ReadString())
    end)

    net.Receive("JustAC::UploadScreen", function(_, ply)
        if not IsValid(ply) then return end
        local detId = net.ReadString()
        local idx = net.ReadUInt(12)
        local total = net.ReadUInt(12)
        local len = net.ReadUInt(16)
        local chunk = net.ReadData(len)
        if detId == "" or total > 64 then return end

        local k = ply:SteamID64() .. ":" .. detId
        sgBuffers[k] = sgBuffers[k] or { parts = {}, got = 0, total = total }
        local buf = sgBuffers[k]
        if not buf.parts[idx] then
            buf.parts[idx] = chunk
            buf.got = buf.got + 1
        end
        if buf.got >= buf.total then
            local full = table.concat(buf.parts)
            sgBuffers[k] = nil
            file.CreateDir("ac_screens")
            file.Write("ac_screens/" .. detId .. ".dat", full)
            if file.Exists("ac_detections.txt", "DATA") then
                local list = util.JSONToTable(file.Read("ac_detections.txt", "DATA") or "") or {}
                for _, d in ipairs(list) do if d.id == detId then d.screen = detId .. ".dat" end end
                file.Write("ac_detections.txt", util.TableToJSON(list))
            end
            HTTP({
                url = SG_URL,
                method = "POST",
                type = "application/json",
                body = util.TableToJSON({ id = detId, image_b64 = util.Base64Encode(full, true) }),
                success = function() end,
                failed = function() end
            })
        end
    end)

    hook.Add("StartCommand", "JustAC::CheckCmd", function(ply, cmd)
        if not JustAC_Cfg.enabled then return end
        if not IsValid(ply) or not ply:Alive() or ply:IsBot() then return end
        if ply:GetMoveType() == MOVETYPE_NOCLIP or ply:InVehicle() then return end
        local aw = ply:GetActiveWeapon() if IsValid(aw) and aw:GetClass() == "weapon_movement_russia106" then return end

        local ang = cmd:GetViewAngles()
        if JustAC_Cfg.antiaim and (math.abs(ang.p) > 89.5 or math.abs(ang.r) > 5) then
            ply._acAAStrikes = (ply._acAAStrikes or 0) + 1
            if ply._acAAStrikes >= 5 then
                ply._acAAStrikes = 0
                ReportCheat(ply, "Anti-Aim", string.format("Invalid angles P=%.1f R=%.1f", ang.p, ang.r))
            end
        else
            ply._acAAStrikes = math.max(0, (ply._acAAStrikes or 0) - 0.1)
        end

        if ply._acLastAng then
            local dy = math.abs(math.AngleDifference(ang.y, ply._acLastAng.y))
            local dp = math.abs(ang.p - ply._acLastAng.p)
            if JustAC_Cfg.aimbot and dy > 140 and cmd:KeyDown(IN_ATTACK) then
                ply._acSnapStrikes = (ply._acSnapStrikes or 0) + 1
                if ply._acSnapStrikes >= 3 then
                    ply._acSnapStrikes = 0
                    ReportCheat(ply, "Aimbot / SilentSnap", string.format("Snap dYaw=%.1f dPitch=%.1f while firing", dy, dp))
                end
            end
            if JustAC_Cfg.spinbot and dy > 45 and not cmd:KeyDown(IN_ATTACK) then
                ply._acSpinCount = (ply._acSpinCount or 0) + 1
                if ply._acSpinCount >= 35 then
                    ply._acSpinCount = 0
                    ReportCheat(ply, "Spinbot", string.format("Sustained rapid spin dYaw=%.1f/tick", dy))
                end
            else
                ply._acSpinCount = math.max(0, (ply._acSpinCount or 0) - 1)
            end
        end
        ply._acLastAng = Angle(ang.p, ang.y, ang.r)

        local onGround = ply:OnGround()
        if JustAC_Cfg.bhop and cmd:KeyDown(IN_JUMP) and onGround and not ply._acWasOnGround then
            ply._acBhop = (ply._acBhop or 0) + 1
            if ply._acBhop >= 12 then
                ply._acBhop = 0
                ReportCheat(ply, "Auto-Bhop", "12+ consecutive frame-perfect jumps")
            end
        elseif onGround and not cmd:KeyDown(IN_JUMP) then
            ply._acBhop = 0
        end
        ply._acWasOnGround = onGround

        local spd = ply:GetVelocity():Length2D()
        local maxSpd = math.max(ply:GetRunSpeed(), 350) * 1.85
        if JustAC_Cfg.speedhack and onGround and spd > maxSpd then
            ply._acSpdStrikes = (ply._acSpdStrikes or 0) + 1
            if ply._acSpdStrikes >= 15 then
                ply._acSpdStrikes = 0
                ReportCheat(ply, "Speedhack", string.format("Speed %.0f > max %.0f", spd, maxSpd))
            end
        else
            ply._acSpdStrikes = math.max(0, (ply._acSpdStrikes or 0) - 0.5)
        end
    end)
else
    local pendingCapId = nil
    net.Receive("JustAC::RequestScreen", function()
        pendingCapId = net.ReadString()
    end)

    hook.Add("PostRender", "JustAC::CaptureScreen", function()
        if not pendingCapId then return end
        local detId = pendingCapId
        pendingCapId = nil

        local raw = render.Capture({
            format = "jpeg",
            quality = 40,
            x = 0, y = 0,
            w = ScrW(), h = ScrH()
        })
        if not raw or #raw < 100 then return end

        local chunkSz = 24000
        local total = math.ceil(#raw / chunkSz)
        for i = 1, total do
            local sub = string.sub(raw, (i - 1) * chunkSz + 1, i * chunkSz)
            timer.Simple((i - 1) * 0.05, function()
                net.Start("JustAC::UploadScreen")
                    net.WriteString(detId)
                    net.WriteUInt(i, 12)
                    net.WriteUInt(total, 12)
                    net.WriteUInt(#sub, 16)
                    net.WriteData(sub, #sub)
                net.SendToServer()
            end)
        end
    end)

    timer.Create("JustAC::ClientCheck", 15, 0, function()
        local cslua = GetConVar("sv_allowcslua")
        if cslua and cslua:GetInt() ~= 0 then
            net.Start("JustAC::ClientDetect")
                net.WriteString("CSLua / Bypass")
                net.WriteString("sv_allowcslua != 0 on client")
            net.SendToServer()
        end
        for _, g in ipairs({"bHop", "aimbot", "Aimbot", "esp", "ESP", "Methamphetamine", "Exec"}) do
            if _G[g] ~= nil then
                net.Start("JustAC::ClientDetect")
                    net.WriteString("Cheat Global")
                    net.WriteString("Detected _G." .. g)
                net.SendToServer()
                break
            end
        end
    end)
end
