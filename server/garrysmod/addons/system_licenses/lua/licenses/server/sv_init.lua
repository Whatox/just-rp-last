-- Server logic for the driving-school / license system (server half wasn't shipped in the client cache)
-- Exams, license storage and vehicle plate management.

util.AddNetworkString("licenses.plates_data")
util.AddNetworkString("licenses.numbers")
util.AddNetworkString("Exam_Toggle")
util.AddNetworkString("Exam_SelectCategory")
util.AddNetworkString("Exam_SendQuestion")
util.AddNetworkString("Exam_Answer")
util.AddNetworkString("RCD_Plates_SyncOffsets")
util.AddNetworkString("RCD_Plates_SaveOffsets")

local DIR = "licenses"
local FILE_STATE = DIR .. "/state.json"
local FILE_OFFSETS = DIR .. "/plate_offsets.json"

if not file.Exists(DIR, "DATA") then file.CreateDir(DIR) end

local Store, Offsets = {}, {}

local function Load()
    if file.Exists(FILE_STATE, "DATA") then
        Store = util.JSONToTable(file.Read(FILE_STATE, "DATA") or "") or {}
    end
    if file.Exists(FILE_OFFSETS, "DATA") then
        Offsets = util.JSONToTable(file.Read(FILE_OFFSETS, "DATA") or "") or {}
    end
end

local function Save()
    file.Write(FILE_STATE, util.TableToJSON(Store, true) or "{}")
end

local function SaveOffsets()
    file.Write(FILE_OFFSETS, util.TableToJSON(Offsets, true) or "{}")
end

Load()

local function Data(ply)
    local sid = ply:SteamID()
    Store[sid] = Store[sid] or { licenses = {}, plates = {} }
    Store[sid].licenses = Store[sid].licenses or {}
    Store[sid].plates = Store[sid].plates or {}
    return Store[sid]
end

local function Push(ply)
    if not IsValid(ply) then return end
    local d = Data(ply)
    if ply.SetNetVar then
        pcall(function()
            ply:SetNetVar("Licenses", d.licenses)
            ply:SetNetVar("VehiclePlates", d.plates)
        end)
    end
end

hook.Add("PlayerInitialSpawn", "Licenses.Load", function(ply)
    Data(ply)
    timer.Simple(2, function() Push(ply) end)
end)

hook.Add("PlayerDisconnected", "Licenses.Save", function()
    Save()
end)

-- ---------------------------------------------------------------- plates

local LETTERS = { "А", "В", "Е", "К", "М", "Н", "О", "Р", "С", "Т", "У", "Х" }
local function L() return LETTERS[math.random(#LETTERS)] end
local function D(n)
    local s = ""
    for i = 1, n do s = s .. math.random(0, 9) end
    return s
end

local function RandomPlate(ptype)
    if ptype == "kz" then
        return { D(3), L() .. L() .. L(), D(2), "" }
    elseif ptype == "by" then
        return { D(4), L() .. L(), D(1), "" }
    elseif ptype == "diplomat" then
        return { D(3), "D", D(3), "77" }
    end
    return { L() .. D(3) .. L() .. L(), "", D(2), "" }
end

local function PlateText(parts)
    local out = {}
    for i = 1, 4 do
        local v = tostring(parts[i] or "")
        v = string.Trim(v)
        if v ~= "" then out[#out + 1] = v end
    end
    return table.concat(out, " ")
end

local function Feedback(ply, ok, msg)
    net.Start("licenses.plates_data")
    net.WriteUInt(9, 4)
    net.WriteUInt(ok and 1 or 0, 2)
    net.WriteString(msg)
    net.Send(ply)
end

net.Receive("licenses.plates_data", function(_, ply)
    if not IsValid(ply) then return end
    local action = net.ReadUInt(4)
    local d = Data(ply)

    if action == 4 or action == 6 then
        local vid = net.ReadUInt(32)
        local ptype = net.ReadString()
        if action == 6 then
            local parts = RandomPlate(ptype)
            d.plates[vid] = { text = PlateText(parts), type = ptype, parts = parts }
            Save()
            Push(ply)
            Feedback(ply, true, "Номера выданы: " .. d.plates[vid].text)
        else
            d.plates[vid] = d.plates[vid] or { text = "", type = ptype }
            d.plates[vid].type = ptype
            Save()
            Feedback(ply, true, "Тип номеров выбран. Введите номер.")
        end

    elseif action == 5 then
        local vid = net.ReadUInt(32)
        d.plates[vid] = nil
        Save()
        Push(ply)
        Feedback(ply, true, "Номера сняты с автомобиля.")

    elseif action == 8 then
        local vid = net.ReadUInt(32)
        local ptype = net.ReadString()
        local parts = net.ReadTable()
        local donate = net.ReadBool()
        if donate then
            local coins = 0
            if KylDonate and KylDonate.GetDonateCoins then
                coins = KylDonate.GetDonateCoins(ply:SteamID()) or 0
            end
            if coins < 300 then
                Feedback(ply, false, "Недостаточно донат-рублей (нужно 300).")
                return
            end
            if KylDonate and KylDonate.AddDonateCoins then
                KylDonate.AddDonateCoins(ply:SteamID(), -300)
            end
        end
        d.plates[vid] = { text = PlateText(parts), type = ptype, parts = parts }
        Save()
        Push(ply)
        Feedback(ply, true, "Эксклюзивные номера установлены.")

    elseif action == 7 then
        -- preview request (client asks for current plate data)
        net.Start("licenses.plates_data")
        net.WriteUInt(7, 4)
        net.WriteUInt(0, 32)
        net.WriteTable(d.plates)
        net.Send(ply)
    end
end)

net.Receive("RCD_Plates_SaveOffsets", function(_, ply)
    if not IsValid(ply) then return end
    if not (ply.IsAdmin and ply:IsAdmin()) then return end
    local model = net.ReadString()
    local data = net.ReadTable()
    if not isstring(model) or not istable(data) then return end
    Offsets[model] = data
    SaveOffsets()
    net.Start("RCD_Plates_SyncOffsets")
    net.WriteTable(Offsets)
    net.Broadcast()
end)

-- sync offsets for late joiners
hook.Add("PlayerInitialSpawn", "Licenses.Offsets", function(ply)
    timer.Simple(4, function()
        if not IsValid(ply) then return end
        net.Start("RCD_Plates_SyncOffsets")
        net.WriteTable(Offsets)
        net.Send(ply)
    end)
end)

-- ---------------------------------------------------------------- license menu

concommand.Add("licenses", function(ply)
    if not IsValid(ply) then return end
    net.Start("licenses.numbers")
    net.Send(ply)
end)

hook.Add("PlayerSay", "Licenses.ChatCommand", function(ply, text)
    local t = string.lower(string.Trim(text or ""))
    if t == "/права" or t == "!права" or t == "/licenses" or t == "!licenses" or t == "/номера" then
        net.Start("licenses.numbers")
        net.Send(ply)
        return ""
    end
end)

-- ---------------------------------------------------------------- exams

local exams = {}

local function CloseExam(ply, ent)
    exams[ply] = nil
    if IsValid(ent) then
        if ent:GetUser() == ply then ent:SetUser(NULL) end
        net.Start("Exam_Toggle")
        net.WriteEntity(ent)
        net.WriteBool(false)
        net.Send(ply)
    end
end

local function SendQuestion(ply, st)
    local cat = licensecar and licensecar.Categories and licensecar.Categories[st.cat]
    local q = cat and cat.questions and cat.questions[st.idx]
    if not q then return end
    net.Start("Exam_SendQuestion")
    net.WriteString(q.q or "")
    net.WriteString(q.img or "")
    net.WriteTable(q.ans or {})
    net.WriteInt(st.idx, 8)
    net.WriteInt(#cat.questions, 8)
    net.Send(ply)
end

concommand.Add("licenses_exam", function(ply, cmd, args)
    if not IsValid(ply) then return end
    local ent = Entity(tonumber(args[1]) or 0)
    if not IsValid(ent) or ent:GetClass() ~= "exam_computer" then return end
    ent:Use(ply)
end)

function licenses_OpenExam(ply, ent) -- called from the entity init
    if not IsValid(ply) or not IsValid(ent) then return end
    local user = ent:GetUser()
    if IsValid(user) and user ~= ply then
        ply:ChatPrint("[Права] Компьютер занят другим игроком.")
        return
    end
    ent:SetUser(ply)
    exams[ply] = nil
    net.Start("Exam_Toggle")
    net.WriteEntity(ent)
    net.WriteBool(true)
    net.Send(ply)
end

net.Receive("Exam_Toggle", function(_, ply)
    local ent = net.ReadEntity()
    local state = net.ReadBool()
    if not IsValid(ply) then return end
    if not state then
        exams[ply] = nil
        if IsValid(ent) and ent:GetUser() == ply then ent:SetUser(NULL) end
    end
end)

net.Receive("Exam_SelectCategory", function(_, ply)
    if not IsValid(ply) then return end
    local catId = net.ReadInt(4)
    local cat = licensecar and licensecar.Categories and licensecar.Categories[catId]
    if not cat or not cat.questions or #cat.questions == 0 then
        ply:ChatPrint("[Права] Эта категория пока недоступна.")
        return
    end
    exams[ply] = { cat = catId, idx = 1, mistakes = 0 }
    SendQuestion(ply, exams[ply])
end)

net.Receive("Exam_Answer", function(_, ply)
    if not IsValid(ply) then return end
    local selected = net.ReadInt(4)
    local st = exams[ply]
    if not st then return end
    local cat = licensecar.Categories[st.cat]
    local q = cat.questions[st.idx]
    if not q then return end

    if selected ~= q.correct then st.mistakes = st.mistakes + 1 end

    st.idx = st.idx + 1
    if st.idx > #cat.questions then
        local allowed = cat.maxMistakes or 0
        if st.mistakes <= allowed then
            local d = Data(ply)
            d.licenses[cat.id] = true
            Save()
            Push(ply)
            ply:ChatPrint("[Права] Экзамен сдан! Категория «" .. cat.name .. "» получена.")
        else
            ply:ChatPrint("[Права] Экзамен не сдан. Ошибок: " .. st.mistakes .. " (допустимо " .. allowed .. ").")
        end
        local ent = nil
        for e in ents.Iterator() do
            if e:GetClass() == "exam_computer" and e:GetUser() == ply then ent = e break end
        end
        CloseExam(ply, ent)
    else
        SendQuestion(ply, st)
    end
end)

hook.Add("PlayerDisconnected", "Licenses.ExamCleanup", function(ply)
    exams[ply] = nil
end)
