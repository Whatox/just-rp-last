


SWEP.PrintName = "Радар Скорости";
SWEP.Author = "Frost";
SWEP.Category = "RP";
SWEP.Spawnable= true;
SWEP.AdminOnly = false;
SWEP.Base = "weapon_base";
SWEP.Primary.ClipSize           = -1;
SWEP.Primary.DefaultClip        = -1;
SWEP.Primary.Automatic          = false;
SWEP.Primary.Ammo               = "none";
SWEP.Secondary.ClipSize         = -1;
SWEP.Secondary.DefaultClip      = -1;
SWEP.Secondary.Automatic        = false;
SWEP.Secondary.Ammo             = "none";
SWEP.Slot = 2
SWEP.SlotPos = 1
SWEP.DrawCrosshair = true;
SWEP.Weight = 5;
SWEP.AutoSwitchTo = false;
SWEP.AutoSwitchFrom = false;
SWEP.ViewModelFlip = false;
SWEP.ViewModelFOV = 55;
SWEP.ViewModel = "models/frost/c_lidar.mdl";
SWEP.WorldModel	= "models/frost/c_lidar.mdl";
SWEP.UseHands = true;
SWEP.Zoomed = false;

if SERVER then
    resource.AddWorkshop('2691681813')
end

function SWEP:Initialize()
    self:SetWeaponHoldType("pistol");
    if (CLIENT) then
        self.RadarLCD = vgui.Create("DFrame");
        self.RadarLCD:SetSize(110,65);
        self.RadarLCD:SetTitle("");
        self.RadarLCD:ShowCloseButton(false);
        self.RadarLCD:SetDraggable(false);
        self.RadarLCD:SetPaintedManually(true);
        self.RadarLCD.TargetSpeed = 0;
        self.RadarLCD.Paint = function(self,w,h)
            draw.RoundedBox(0,0,0,w,h,Color(139,44,0,255));
            draw.DrawText("Скорость\n"..self.TargetSpeed.." КМ/Ч","TargetID",8,8,Color(0,0,0,255));
        end;
    end;
end;

function SWEP:PostDrawViewModel(vm,weapon,ply)
	if (IsValid(vm)) then
		local bonepos,boneang = vm:GetBonePosition(vm:LookupBone("ValveBiped.Bip01_R_Hand"));
		RadarLCD3DPos = bonepos+boneang:Forward()*1.34+boneang:Right()*2.34+boneang:Up()*-4.85;
		RadarLCD3DAngle = boneang;
		RadarLCD3DAngle:RotateAroundAxis(RadarLCD3DAngle:Up(),89);
		RadarLCD3DAngle:RotateAroundAxis(RadarLCD3DAngle:Forward(),-92);
		RadarLCD3DAngle:RotateAroundAxis(RadarLCD3DAngle:Right(),0);
		cam.Start3D2D(RadarLCD3DPos,RadarLCD3DAngle,0.016);
			self.RadarLCD:PaintManual();
		cam.End3D2D();
    end;
end;

function SWEP:DrawHUD()
    if (self.Zoomed) then
        draw.SimpleText(self.RadarLCD.TargetSpeed,"DermaLarge",ScrW()/2-8,ScrH()/2+25,Color(255,0,0,255),TEXT_ALIGN_CENTER);
    end;
end;

SWEP.NextPrimary = 0;

function SWEP:PrimaryAttack()
    if (self.NextPrimary>CurTime()) then return end;
    self.NextPrimary = CurTime()+0.2;
    local TargetEnt = self.Owner:GetEyeTraceNoCursor().Entity;
    if (IsValid(TargetEnt) && TargetEnt:IsVehicle()) then        
        self:EmitSound("buttons/button14.wav");
        if (CLIENT) then
            self:UpdateSpeed(TargetEnt);
        end;
    end;
end;

function SWEP:SecondaryAttack()
    if !(self.Zoomed) then    
        self.Owner:SetFOV(25,0);
        self.Zoomed = true;
    else
        self.Owner:SetFOV(0,0);
        self.Zoomed = false;
    end;
end;

SWEP.NextReload = 0;

function SWEP:Reload()
    if (self.NextReload>CurTime()) then return end;
    self.NextReload = CurTime()+0.5;
    if (CLIENT) then
        if (self.Primary.Automatic) then
            self.Primary.Automatic = false;
            self.Owner:PrintMessage(HUD_PRINTTALK,"На радаре установлен полуавтоматический режим");
        else
            self.Primary.Automatic = true;
            self.Owner:PrintMessage(HUD_PRINTTALK,"На радаре установлен автоматический режим");
        end;
    end;
end;

if (CLIENT) then
    function SWEP:UpdateSpeed(veh)
        self.RadarLCD.TargetSpeed = math.Round( (veh:GetVelocity():Length()/17.6)*1.6 );
    end;
end;

function SWEP:Holster()
    self.Zoomed = false;
    return true;
end;




