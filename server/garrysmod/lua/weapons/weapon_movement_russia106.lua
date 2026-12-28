if SERVER then
    AddCSLuaFile()
    util.AddNetworkString("MovR106::SetOpts")
end

SWEP.PrintName = "Movment russia106"
SWEP.Author = "JustRP"
SWEP.Category = "JustRP"
SWEP.Instructions = "Space: Bhop | Возле стен/граней: Pixel Surf & Edgebug | R: Меню и бинды"
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.UseHands = true
SWEP.HoldType = "normal"

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

local function GetOpts(ply)
    ply._movR106 = ply._movR106 or { bhop = true, pixelsurf = true, edgebug = true }
    return ply._movR106
end

function SWEP:Initialize()
    self:SetHoldType("normal")
end

function SWEP:PrimaryAttack() return false end
function SWEP:SecondaryAttack() return false end

if SERVER then
    net.Receive("MovR106::SetOpts", function(_, ply)
        if not IsValid(ply) then return end
        local o = GetOpts(ply)
        o.bhop = net.ReadBool()
        o.pixelsurf = net.ReadBool()
        o.edgebug = net.ReadBool()
    end)

    hook.Add("GetFallDamage", "MovR106::NoFall", function(ply)
        if not IsValid(ply) then return end
        local w = ply:GetActiveWeapon()
        if IsValid(w) and w:GetClass() == "weapon_movement_russia106" then
            local o = GetOpts(ply)
            if o.edgebug or o.pixelsurf then return 0 end
        end
    end)
else
    local function SyncToServer(o)
        net.Start("MovR106::SetOpts")
            net.WriteBool(o.bhop)
            net.WriteBool(o.pixelsurf)
            net.WriteBool(o.edgebug)
        net.SendToServer()
    end

    local binds = {
        bhop = cookie.GetNumber("movr106_bind_bhop", 0),
        pixelsurf = cookie.GetNumber("movr106_bind_ps", 0),
        edgebug = cookie.GetNumber("movr106_bind_eb", 0),
    }

    local menuFrame
    local function OpenMovMenu()
        if IsValid(menuFrame) then menuFrame:Remove() return end
        local o = GetOpts(LocalPlayer())

        local fr = vgui.Create("DFrame")
        menuFrame = fr
        fr:SetSize(370, 260)
        fr:Center()
        fr:SetTitle("Movment russia106 — Настройки и бинды")
        fr:MakePopup()
        fr.Paint = function(_, w, h)
            draw.RoundedBox(8, 0, 0, w, h, Color(20, 21, 26, 245))
            draw.RoundedBox(8, 0, 0, w, 28, Color(171, 43, 42, 230))
        end

        local function AddRow(y, label, key, cookieKey)
            local cb = vgui.Create("DCheckBoxLabel", fr)
            cb:SetPos(18, y + 4)
            cb:SetText(label)
            cb:SetFont("DermaDefaultBold")
            cb:SetTextColor(Color(255, 255, 255))
            cb:SetValue(o[key] and 1 or 0)
            cb:SizeToContents()
            cb.OnChange = function(_, val)
                o[key] = val
                SyncToServer(o)
            end

            local binder = vgui.Create("DBinder", fr)
            binder:SetPos(265, y)
            binder:SetSize(88, 24)
            binder:SetValue(binds[key] or 0)
            binder.OnChange = function(_, num)
                binds[key] = num or 0
                cookie.Set(cookieKey, tostring(num or 0))
            end
        end

        AddRow(50,  "Auto-Bhop",          "bhop",      "movr106_bind_bhop")
        AddRow(95,  "PS - Pixel Surf",    "pixelsurf", "movr106_bind_ps")
        AddRow(140, "EB - Edgebug",       "edgebug",   "movr106_bind_eb")

        local hint = vgui.Create("DLabel", fr)
        hint:SetPos(18, 190)
        hint:SetSize(335, 50)
        hint:SetWrap(true)
        hint:SetText("Нажмите на кнопку справа чтобы назначить клавишу. R — открыть/закрыть это меню.")
        hint:SetTextColor(Color(185, 185, 195))
    end

    function SWEP:Reload()
        if (self._nextMenu or 0) > CurTime() then return end
        self._nextMenu = CurTime() + 0.35
        OpenMovMenu()
    end

    -- Keybind toggle handler
    hook.Add("PlayerButtonDown", "MovR106::Binds", function(ply, btn)
        if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
        if gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.GetKeyboardFocus() then return end
        local w = ply:GetActiveWeapon()
        if not IsValid(w) or w:GetClass() ~= "weapon_movement_russia106" then return end

        local o = GetOpts(ply)
        local changed = false
        if binds.bhop ~= 0 and btn == binds.bhop then o.bhop = not o.bhop changed = true end
        if binds.pixelsurf ~= 0 and btn == binds.pixelsurf then o.pixelsurf = not o.pixelsurf changed = true end
        if binds.edgebug ~= 0 and btn == binds.edgebug then o.edgebug = not o.edgebug changed = true end
        if changed then
            surface.PlaySound("buttons/lightswitch2.wav")
            SyncToServer(o)
        end
    end)

    -- Right-side HUD showing active modes (PS - Pixel Surf, EB - Edgebug, BHOP)
    hook.Add("HUDPaint", "MovR106::RightHUD", function()
        local lp = LocalPlayer()
        if not IsValid(lp) or not lp:Alive() then return end
        local w = lp:GetActiveWeapon()
        if not IsValid(w) or w:GetClass() ~= "weapon_movement_russia106" then return end

        local o = GetOpts(lp)
        local items = {
            { code = "BHOP", desc = "Auto-Bhop",  on = o.bhop },
            { code = "PS",   desc = "Pixel Surf", on = o.pixelsurf },
            { code = "EB",   desc = "Edgebug",    on = o.edgebug },
        }

        local bw, bh = 178, 30
        local x = ScrW() - bw - 18
        local y = ScrH() * 0.44
        for _, it in ipairs(items) do
            draw.RoundedBox(6, x, y, bw, bh, Color(18, 19, 24, 215))
            draw.RoundedBox(4, x + 6, y + 6, 4, bh - 12, it.on and Color(80, 220, 120) or Color(220, 70, 70))
            draw.SimpleText(it.code .. " - " .. it.desc, "DermaDefaultBold", x + 16, y + bh / 2, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw.SimpleText(it.on and "ON" or "OFF", "DermaDefaultBold", x + bw - 10, y + bh / 2, it.on and Color(80, 220, 120) or Color(220, 70, 70), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
            y = y + bh + 6
        end
    end)
end

-- Movement physics (shared prediction)
hook.Add("SetupMove", "MovR106::Physics", function(ply, mv, cmd)
    if not IsValid(ply) or not ply:Alive() or ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP then return end
    local w = ply:GetActiveWeapon()
    if not IsValid(w) or w:GetClass() ~= "weapon_movement_russia106" then return end

    local o = GetOpts(ply)
    local vel = mv:GetVelocity()
    local pos = mv:GetOrigin()

    if o.bhop then
        if ply:OnGround() and mv:KeyDown(IN_JUMP) then
            mv:SetButtons(bit.bor(mv:GetButtons(), IN_JUMP))
            local fwd = mv:GetMoveAngles():Forward()
            fwd.z = 0
            fwd:Normalize()
            if vel:Length2D() < 520 then
                vel = vel + fwd * 35
                mv:SetVelocity(vel)
            end
        elseif not ply:OnGround() and mv:KeyDown(IN_JUMP) then
            mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(IN_JUMP)))
        end
    end

    if o.pixelsurf and not ply:OnGround() and vel.z < 40 then
        local dirs = { Vector(1,0,0), Vector(-1,0,0), Vector(0,1,0), Vector(0,-1,0) }
        for _, d in ipairs(dirs) do
            local tr = util.TraceHull({
                start = pos,
                endpos = pos + d * 6,
                mins = ply:OBBMins() * 0.9,
                maxs = ply:OBBMaxs() * 0.9,
                filter = ply
            })
            if tr.Hit and math.abs(tr.HitNormal.z) < 0.7 then
                vel.z = math.max(vel.z, -5)
                local into = vel:Dot(tr.HitNormal)
                if into < 0 then vel = vel - tr.HitNormal * into end
                if vel:Length2D() < 450 then vel = vel + mv:GetMoveAngles():Forward() * 8 end
                mv:SetVelocity(vel)
                break
            end
        end
    end

    if o.edgebug and not ply:OnGround() and vel.z < -180 then
        local tr = util.TraceHull({
            start = pos,
            endpos = pos + Vector(0, 0, vel.z * FrameTime() * 2.2 - 4),
            mins = ply:OBBMins(),
            maxs = ply:OBBMaxs(),
            filter = ply
        })
        if tr.Hit then
            vel.z = 260
            local fwd = Vector(vel.x, vel.y, 0)
            if fwd:Length2D() < 320 then
                local dir = mv:GetMoveAngles():Forward()
                dir.z = 0
                dir:Normalize()
                vel = vel + dir * 120
            end
            mv:SetVelocity(vel)
            if CLIENT and IsFirstTimePredicted() then
                surface.PlaySound("buttons/blip1.wav")
            end
        end
    end
end)
