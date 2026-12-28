--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/weapons/abayunda.lua <
    > Callstack:  <
]]

SWEP.Base = "weapon_base"

SWEP.PrintName = "Абаюнда"
SWEP.Author = "12 gauge eater"
SWEP.Instructions = "ЛКМ для анимации Abayunda"

SWEP.Category = "Абаюнда SWEP"
SWEP.Slot = 1
SWEP.SlotPos = 2

SWEP.UseHands = true
SWEP.Spawnable = true
SWEP.AdminOnly = false

SWEP.ViewModel = "models/abayunda/abayunda.mdl"

SWEP.ViewModelFov = 75
SWEP.WorldModel = ""
SWEP.HoldType = 'slam'

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.NextAnimTime = 0
SWEP.AnimCooldown = 3

function SWEP:Initialize()
    self:SetHoldType("slam")
end

function SWEP:PrimaryAttack()
    if CurTime() < self.NextAnimTime then return end
    self.NextAnimTime = CurTime() + self.AnimCooldown

    local soundPosition = self:GetPos() 

    timer.Simple(1.5, function()
    self:EmitSound("abayunda.wav", 75, 100, 1, CHAN_WEAPON)
    end)
    self:GetOwner():GetViewModel():SetPlaybackRate(1)
    self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
end

function SWEP:GetViewModelPosition(pos, ang)
    local viewModelPos = pos
    local viewModelAng = ang

    viewModelPos = viewModelPos + ang:Forward() * 3.5 + ang:Up() * -5 + ang:Right() * 4
    viewModelAng = viewModelAng + Angle(0, 15, 0)

    return viewModelPos, viewModelAng
end

function SWEP:Deploy()
    -- Устанавливаем скорость воспроизведения анимации на 0
    self:GetOwner():GetViewModel():SetPlaybackRate(0)
    self:SetHoldType("slam")
    return true -- Указываем, что оружие успешно развернуто
end
