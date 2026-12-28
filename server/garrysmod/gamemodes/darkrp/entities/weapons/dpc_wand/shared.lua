


SWEP.PrintName = "Жезл регулировщика"
SWEP.Spawnable = true

SWEP.ViewModel = Model( "models/gigaser/weapons/dpc_wand.mdl" )
SWEP.WorldModel = Model( "models/gigaser/weapons/dpc_wand.mdl" )

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Slot = 1
SWEP.SlotPos = 5
SWEP.Category = "GigaSer's weapons"

function SWEP:Initialize()
	self:SetHoldType("normal")
end





