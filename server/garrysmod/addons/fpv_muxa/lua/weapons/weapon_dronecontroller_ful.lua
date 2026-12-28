--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/weapons/weapon_dronecontroller_ful.lua <
    > Callstack:  <
]]

AddCSLuaFile()

SWEP.PrintName = "БПЛА"
SWEP.ClassName = "weapon_dronecontroller_ful"
SWEP.Author = "Fulandre"
SWEP.Category = "Other"
SWEP.Spawnable = true
SWEP.AdminOnly = false
SWEP.BounceWeaponIcon   	= false		-- Should the weapon icon bounce?

SWEP.Base = "weapon_base"

SWEP.UseHands = true
SWEP.ViewModel = "models/weapons/tfa_cso/c_bunkerbuster3.mdl"
SWEP.WorldModel = "models/weapons/tfa_cso/w_bunkerbuster.mdl"
SWEP.ViewModelFlip = true
SWEP.ViewModelFOV = 80
SWEP.HoldType = "camera"

function SWEP:DrawWorldModel()
    local ply = self:GetOwner()

    if IsValid(ply) then
        local bone = ply:LookupBone("ValveBiped.Bip01_R_Hand")
        if not bone then return end

        local pos, ang = ply:GetBonePosition(bone)
        if not pos then return end

        -- 調整位置與角度偏移
        local offsetPos = Vector(5, 5, 2)
        --local offsetAng = Angle(190, -90, 0)
		local offsetAng = Angle(185, -85, -5)

        ang:RotateAroundAxis(ang:Right(), offsetAng.pitch)
        ang:RotateAroundAxis(ang:Up(), offsetAng.yaw)
        ang:RotateAroundAxis(ang:Forward(), offsetAng.roll)

        pos = pos + ang:Forward() * offsetPos.x
        pos = pos + ang:Right() * offsetPos.y
        pos = pos + ang:Up() * offsetPos.z

        self:SetModelScale(1.2, 0)
		self:SetRenderOrigin(pos)
        self:SetRenderAngles(ang)
        self:DrawModel()
    else
        self:SetModelScale(1, 0)
		self:DrawModel()
    end
end

--[[
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"
--]]
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 3
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "slam"

SWEP.Secondary.Automatic = false
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"

function SWEP:Initialize()
    self:SetHoldType(self.HoldType)
end


function SWEP:PrimaryAttack()
    if CLIENT then return end

    local owner = self.Owner
    if owner.NextDroneSpawn and CurTime() < owner.NextDroneSpawn then
        local timeLeft = math.ceil(owner.NextDroneSpawn - CurTime())
        owner:ChatPrint("Вы не можете заспавнить дрона еще "..timeLeft.." секунд.")
        owner:EmitSound("buttons/button10.wav")
        self:SetNextPrimaryFire(CurTime() + 0.5)
        return
    end

    if owner:GetAmmoCount("slam") <= 0 then
        owner:ChatPrint("No backup drone.")
        owner:EmitSound("buttons/button10.wav")
        self:SetNextPrimaryFire(CurTime() + 0.5)
        return
    end

    if IsValid(owner.OwnedDrone) then
        owner:ChatPrint("У вас уже есть дрон.")
        owner:EmitSound("buttons/button2.wav")
        return
    end

    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
    owner:SetAnimation(PLAYER_ATTACK1)
    owner:DoAnimationEvent(ACT_HL2MP_GESTURE_RANGE_ATTACK_GRENADE)
    self:SetNextPrimaryFire(CurTime() + 2)

    timer.Simple(0.6, function()
        if IsValid(self) then self:EmitSound("kamikaze/holster.wav") end
    end)
    timer.Simple(1.9, function()
        if IsValid(self) then self:EmitSound("kamikaze/draw.wav") end
    end)

    timer.Simple(1.23, function()
        if not IsValid(self) or not IsValid(owner) then return end

        local aimDir = owner:GetAimVector()
        local startPos = owner:GetShootPos()
        local spawnPos = startPos + aimDir * 100

        local tr = util.TraceHull({
            start = startPos,
            endpos = spawnPos,
            mins = Vector(-16, -16, -8),
            maxs = Vector(16, 16, 8),
            filter = owner
        })

        if tr.Hit then
            owner:ChatPrint("Нет места.")
            return
        end

        local drone = ents.Create("kamikaze")
        if not IsValid(drone) then return end

        drone:SetPos(spawnPos)
        drone:SetAngles(Angle(0, owner:EyeAngles().y, 0))
        drone:Spawn()
        drone:SetNWEntity("drone_owner", owner)
        owner.OwnedDrone = drone

        self:TakePrimaryAmmo(1)
        owner.NextDroneSpawn = CurTime() + 300
    end)
end


function SWEP:SecondaryAttack()
    if CLIENT then return end

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    -- ① 優先檢查準星前的無人機 舊
	--[[
    local tr = util.TraceLine({
        start = owner:GetShootPos(),
        endpos = owner:GetShootPos() + owner:GetAimVector() * 2048,
        filter = owner
    })
	--]]
    local tr = util.TraceHull({
        start = owner:GetShootPos(),
        --endpos = owner:GetShootPos() + owner:GetAimVector() * 2048,
		endpos = owner:GetShootPos() + owner:GetAimVector() * 1900,
        mins = Vector(-15, -15, -15),
        maxs = Vector(15, 15, 15),
        filter = owner
    })

    local ent = tr.Entity
    if IsValid(ent) and ent:GetClass() == "kamikaze" then
        if ent.Driver and IsValid(ent.Driver) then
            owner:ChatPrint("Дрон сейчас используется.")
			owner:EmitSound("buttons/button2.wav") -- 錯誤音效
            return
        end

        if ent.SetDriver then
            ent:SetDriver(owner)
            owner:ChatPrint("Вы управляете дроном")
        else
            owner:ChatPrint("Этим дроном нельзя управлять")
			owner:EmitSound("buttons/button2.wav") -- 錯誤音效
        end
        return
    end

    -- ② 沒有瞄準有效 drone，搜尋自己生產的無人機
    for _, drone in ipairs(ents.FindByClass("kamikaze")) do
        if IsValid(drone:GetNWEntity("drone_owner")) and drone:GetNWEntity("drone_owner") == owner then
            if drone.Driver and IsValid(drone.Driver) then
                owner:ChatPrint("Дрон уже используетсяю")
				owner:EmitSound("buttons/button2.wav") -- 錯誤音效
                return
            end

            if drone.SetDriver then
                drone:SetDriver(owner)
                owner:ChatPrint("Вы подключились к дрону.")
                return
            end
        end
    end

    owner:ChatPrint("Нет доступных дронов.")
	owner:EmitSound("buttons/button2.wav") -- 錯誤音效
end

--new
if CLIENT then
    SWEP.GKeyPressedLast = false

    function SWEP:Think()
        local ply = self:GetOwner()
        if not IsValid(ply) then return end

        if input.IsKeyDown(KEY_G) and not self.GKeyPressedLast then
            self.GKeyPressedLast = true
            self:SearchAndHighlightDrone()
        elseif not input.IsKeyDown(KEY_G) then
            self.GKeyPressedLast = false
        end
    end

    function SWEP:SearchAndHighlightDrone()
        local ply = LocalPlayer()
        local drones = ents.FindByClass("kamikaze")
        local closestDrone = nil
        --local closestDistSqr = 2000 ^ 2
		local closestDistSqr = 1900 ^ 2

        for _, drone in ipairs(drones) do
            local distSqr = ply:GetPos():DistToSqr(drone:GetPos())
            if distSqr < closestDistSqr then
                closestDrone = drone
                closestDistSqr = distSqr
            end
        end

        if IsValid(closestDrone) then
            self.HighlightTarget = closestDrone
            self.HighlightExpireTime = CurTime() + 2
            surface.PlaySound("kamikaze/cod_mw_blip1.wav")
			self.Owner:ChatPrint("You have detected a drone.")
            --print("[HALO DEBUG] Applying halo to", closestDrone)
        else
            --print("[DEBUG] No drone found nearby.")
			self.HighlightTarget = nil
        end
    end
end
