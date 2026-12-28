-- "addons\\ui_f4\\lua\\autorun\\client\\cl_f4_bodygroups.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Бодигруппы/скин модели профессии в F4 (панель поверх превью модели)
local RNDX = include('autorun/client/rndx.lua')
local drawbox, drawoutline = RNDX.Draw, RNDX.DrawOutlined

local function s(y) return math.Round(y * math.min(ScrW(), ScrH()) / 1080) end

local SAVE = 'rp_bodygroups.txt'
local saved = util.JSONToTable(file.Read(SAVE, 'DATA') or '') or {}
-- JSON превращает ключи "1" в числа — приводим обратно к строкам
for _, d in pairs(saved) do
    local bg = {}
    for k, v in pairs(d.bg or {}) do bg[tostring(k)] = tonumber(v) or 0 end
    d.bg = bg
    d.skin = tonumber(d.skin)
end

local function save()
    file.Write(SAVE, util.TableToJSON(saved))
end

local function sendToServer(mdl)
    local d = saved[mdl]
    if not d then return end
    net.Start('rp.Bodygroups')
        net.WriteString(mdl)
        net.WriteUInt(d.skin or 0, 8)
        local n = table.Count(d.bg or {})
        net.WriteUInt(n, 6)
        for id, val in pairs(d.bg or {}) do
            net.WriteUInt(tonumber(id), 6)
            net.WriteUInt(val, 6)
        end
    net.SendToServer()
end

-- при заходе отправляем все сохранённые настройки
hook.Add('InitPostEntity', 'rp.Bodygroups.Sync', function()
    timer.Simple(8, function()
        local i = 0
        for mdl in pairs(saved) do
            i = i + 1
            timer.Simple(i * 0.2, function() sendToServer(mdl) end)
        end
    end)
end)

F4Bodygroups = {}

-- для нового меню профессий (cl_f4_jobs2.lua): те же сохранённые настройки
function F4Bodygroups.Data(mdl)
    saved[mdl] = saved[mdl] or {bg = {}}
    saved[mdl].bg = saved[mdl].bg or {}
    return saved[mdl]
end
function F4Bodygroups.Apply(ent, mdl)
    local d = saved[mdl]
    if not d or not IsValid(ent) then return end
    if d.skin then ent:SetSkin(d.skin) end
    for id, val in pairs(d.bg or {}) do ent:SetBodygroup(tonumber(id), val) end
end
function F4Bodygroups.Changed(mdl)
    save()
    timer.Create('rp.Bodygroups.Send', 0.5, 1, function() sendToServer(mdl) end)
end

function F4Bodygroups.Attach(parent, modelPanel)
    local pnl = parent:Add('Panel')
    pnl:SetPos(0, s(10))
    pnl:SetWide(s(270))
    pnl:SetVisible(false)
    pnl.Paint = function(self, w, h)
        drawbox(8, 0, 0, w, h, Color(16, 16, 16, 204))
        drawoutline(8, 0, 0, w, h, Color(255, 255, 255, 25), 1)
        draw.SimpleText('Внешний вид', 'MKfont.18', s(14), s(20), color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local rows = {}

    local function apply(ent, mdl)
        local d = saved[mdl]
        if not d or not IsValid(ent) then return end
        if d.skin then ent:SetSkin(d.skin) end
        for id, val in pairs(d.bg or {}) do ent:SetBodygroup(tonumber(id), val) end
    end

    local function addRow(title, getVal, maxVal, setVal)
        local row = pnl:Add('Panel')
        row:Dock(TOP)
        row:DockMargin(s(10), 0, s(10), s(6))
        row:SetTall(s(30))

        local function btn(txt, dock, delta)
            local b = row:Add('DButton')
            b:Dock(dock)
            b:SetWide(s(30))
            b:SetText('')
            b.Paint = function(self, w, h)
                self.lerp = math.Clamp((self.lerp or 0) + (self:IsHovered() and FrameTime() * 6 or -FrameTime() * 6), 0, 1)
                drawbox(6, 0, 0, w, h, Color(24, 22, 23))
                if self.lerp > 0.01 then drawbox(6, 0, 0, w, h, Color(171, 43, 42, 255 * self.lerp)) end
                draw.SimpleText(txt, 'MKfont.18', w / 2, h / 2, color_white, 1, 1)
            end
            b.DoClick = function()
                local v = getVal() + delta
                if v < 0 then v = maxVal end
                if v > maxVal then v = 0 end
                setVal(v)
                surface.PlaySound('ui/buttonclickrelease.wav')
            end
        end
        btn('<', LEFT, -1)
        btn('>', RIGHT, 1)

        local lbl = row:Add('Panel')
        lbl:Dock(FILL)
        lbl:DockMargin(s(6), 0, s(6), 0)
        lbl.Paint = function(self, w, h)
            drawbox(6, 0, 0, w, h, Color(24, 22, 23))
            draw.SimpleText(title, 'MKfont.14', s(8), h / 2, Color(255, 255, 255, 128), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText((getVal() + 1) .. ' / ' .. (maxVal + 1), 'MKfont.15', w - s(8), h / 2, color_white, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
        rows[#rows + 1] = row
    end

    local function refresh()
        if not IsValid(pnl) or not IsValid(modelPanel) then return end
        for _, r in ipairs(rows) do if IsValid(r) then r:Remove() end end
        rows = {}
        local ent = modelPanel.Entity
        if not IsValid(ent) then pnl:SetVisible(false) return end
        local mdl = ent:GetModel()
        saved[mdl] = saved[mdl] or {bg = {}}
        local d = saved[mdl]
        d.bg = d.bg or {}
        apply(ent, mdl)

        local function changed()
            local cur = IsValid(modelPanel) and modelPanel.Entity
            if IsValid(cur) and cur:GetModel() == mdl then apply(cur, mdl) end
            save()
            if LocalPlayer():GetModel() == mdl then sendToServer(mdl) end
            timer.Create('rp.Bodygroups.Send', 0.5, 1, function() sendToServer(mdl) end)
        end

        local skins = ent:SkinCount() or 1
        if skins > 1 then
            addRow('Скин', function() return d.skin or 0 end, skins - 1, function(v) d.skin = v changed() end)
        end
        for _, bg in ipairs(ent:GetBodyGroups() or {}) do
            if bg.num and bg.num > 1 then
                local id = bg.id
                local name = (bg.name or ('Группа ' .. id)):gsub('_', ' ')
                addRow(name, function()
                    local v = d.bg[tostring(id)]
                    if v then return v end
                    local cur = IsValid(modelPanel) and modelPanel.Entity
                    return IsValid(cur) and cur:GetBodygroup(id) or 0
                end, bg.num - 1,
                    function(v) d.bg[tostring(id)] = v changed() end)
            end
        end

        pnl:SetVisible(#rows > 0)
        pnl:SetTall(s(40) + #rows * s(36) + s(4))
        pnl:DockPadding(0, s(40), 0, 0)
    end

    -- держим настройки на превью после смены модели
    local oldLayout = modelPanel.LayoutEntity
    modelPanel.LayoutEntity = function(self, ent)
        if oldLayout then oldLayout(self, ent) end
        if IsValid(ent) and self._bgEnt ~= ent then
            self._bgEnt = ent
            timer.Simple(0, refresh)
        end
    end

    return refresh
end
