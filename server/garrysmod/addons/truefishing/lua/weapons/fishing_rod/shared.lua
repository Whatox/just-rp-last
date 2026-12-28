--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/truefishing/lua/weapons/fishing_rod/shared.lua <
    > Callstack:  <
]]

if SERVER then
	AddCSLuaFile("shared.lua")
	util.AddNetworkString("rod_Fishing")
	util.AddNetworkString("rod_Pull")
	util.AddNetworkString("rod_End")
end

if CLIENT then
	SWEP.PrintName = "Удочка"
	SWEP.Slot = 3
	SWEP.SlotPos = 3
	SWEP.DrawAmmo = false
	SWEP.DrawCrosshair = false
end

SWEP.Author = "Tomasas"
SWEP.Instructions = "Left click to cast a line.\nRight click to try and catch a fish."
SWEP.Contact = ""
SWEP.Purpose = ""

SWEP.WorldModel = "models/props_junk/harpoon002a.mdl"
SWEP.ViewModel = "models/weapons/v_hands.mdl"

SWEP.Spawnable = false
SWEP.AdminSpawnable = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 0
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = ""
SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 0
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = ""

function SWEP:Initialize()
	self:SetWeaponHoldType("revolver")
end

function SWEP:DrawWorldModel()
	if !self.WeaponModel then self:Deploy(true) end
	local pos, ang = self.Owner:GetBonePosition(self.Owner:LookupBone("ValveBiped.Bip01_R_Hand", false))
	
	ang:RotateAroundAxis(ang:Right(), -55)
	pos = pos - ang:Forward()*6.5 + ang:Up()*1.8 + ang:Right()*1

	self.WeaponModel:SetPos(pos)
	self.WeaponModel:SetAngles(ang)
	self.WeaponModel:DrawModel()
	return true
end

function SWEP:Deploy(fromNotEngine)
	if CLIENT then
		self.WeaponModel = ClientsideModel("models/fishing/pole.mdl", RENDERGROUP_OPAQUE)
		self.WeaponModel:DrawShadow(false)
		self.WeaponModel:SetNoDraw(true)
		return true
	end
end

if CLIENT then 
surface.CreateFont("fish::name", {
	extended = true,
	font = 'Kanyon',
	size = TFScreenScale(6.8),
	weight = 1
})
end

function SWEP:Holster()
	if CLIENT and LocalPlayer() == self.Owner then
		self.DrawFishing = nil
		if IsValid(self.WeaponModel) then
			self.WeaponModel:Remove()
			self.WeaponModel = nil
			self.Owner.ThirdView = nil
		end
	end
	if SERVER then
		if IsValid(self.Ball) then
			self.Ball:Remove()
			self.Ball = nil
		end
		self.Owner:SetMoveType(MOVETYPE_WALK)
		self.Owner.IsFishing = nil
	end
	return true
end

if CLIENT then
	local tracedata = {mask = CONTENTS_SOLID + 268435488 + CONTENTS_OPAQUE}
	local function SWEPCalcView(ply, pos, ang, fov)
		if ply.ThirdView then
			ang.p = 35
			tracedata.start = pos
			tracedata.endpos = pos-ang:Forward()*150
			local trace = util.TraceLine(tracedata)
			return {origin = trace.HitWorld and trace.HitPos+ply:GetForward()*3 or tracedata.endpos, angles = ang, fov = fov, drawviewer = true}
		end
	end
	hook.Add("CalcView", "Fishing Rod", SWEPCalcView)

	SWEP.PreDrawViewModel = SWEP.DrawWorldModel
	
	function SWEP:DrawHUD()
		if !self.Owner.ThirdView or !self.DrawFishing then return end

		local left = (self.StartedFishing+self.DrawFishing-CurTime())/self.DrawFishing
		if left < 0 then return end
		
		local x, y = math.floor(TFScreenScale(81)), math.floor(TFScreenScale(7))

		surface.SetDrawColor(0, 0, 0, 135)
		surface.DrawRect(ScrW()*0.5-x*0.5, ScrH()*0.8, x, y)

		draw.RoundedBox(0, ScrW()*0.5-x*0.5, ScrH()*0.8, Lerp( left, 0, x ), y, Color(120,200,120) )
		draw.SimpleText("Ловим рыбу..", "fish::name", ScrW()*0.5, ScrH()*0.8+y*.5, color_white, 1, 1)
	end

	net.Receive("rod_Fishing", function()
		local owner = LocalPlayer()
		if !owner or !owner:IsValid() then return end
		local wep = owner:GetActiveWeapon()
		if !wep or !wep:IsValid() or wep:GetClass() != "fishing_rod" then return end
		
		local wait = net.ReadUInt(12)
		if wait != 0 then
			owner.ThirdView = true
			wep.DrawFishing = wait
			wep.StartedFishing = CurTime()-owner:Ping()*0.001
		end
	end)

	net.Receive("rod_Pull", function()
		local ent = net.ReadEntity()
		ent.Slashing = true		
	end)

	net.Receive("rod_End", function()
		local owner = LocalPlayer()
		if !owner or !owner:IsValid() then return end
		owner.ThirdView = false
	end)
end

local emptyf = function() end
SWEP.PrimaryAttack = emptyf
SWEP.SecondaryAttack = emptyf
if CLIENT then return end

function SWEP:OnRemove()
	if IsValid(self.Ball) then
		self.Ball:Remove()
	end
end

function SWEP:Think()
	if self.Owner.IsFishing then
		local ctime = CurTime()
		if self.FishingEndTime <= ctime then
			self:NoCatch()
		elseif self.FishingTimeWindow <= ctime then
			net.Start("rod_Pull")
			net.WriteEntity(self.Ball)
			net.SendPVS(self.Ball:GetPos())
			self.Owner.IsFishing = 1
			self.FishingTimeWindow = self.FishingEndTime
		end
	end
end

function SWEP:PrimaryAttack()
	if self.Owner.IsFishing or !self.Owner:OnGround() or self.Owner:GetVelocity() != Vector(0,0,0) then return end

	if !self.Owner.FishBait or self.Owner.FishBait == 0 then
		if rp and rp.Notify then
			rp.Notify(self.Owner, 1, 'У вас нет наживки для рыбы')
		end
		return false
	end
	
	local ang = self.Owner:GetAngles()
	ang.r = 0
	ang.p = 0
	local tracedata = {start = self.Owner:GetPos()+ang:Forward()*(350+math.random(-100, 100))+ang:Right()*math.random(-120, 120)}
	tracedata.start.z = tracedata.start.z + 50
	tracedata.endpos = Vector(tracedata.start.x, tracedata.start.y, tracedata.start.z-80)
	local trace = util.TraceLine(tracedata)
	tracedata.start.z = tracedata.start.z + 50
	tracedata.endpos.z = tracedata.endpos.z - 130
	tracedata.mask = CONTENTS_SOLID + 268435488 + CONTENTS_OPAQUE
	local trace2 = util.TraceLine(tracedata)
	if !trace.Hit and trace2.HitWorld then
		self.Owner.FishBait = self.Owner.FishBait - 1
	
		tracedata.start = trace2.HitPos
		tracedata.endpos.z = tracedata.endpos.z - FISH_MAX_DEPTH
		tracedata.mask = MASK_OPAQUE
		trace = util.TraceLine(tracedata)
		self.Depth = !trace.Hit and FISH_MAX_DEPTH or math.Clamp(math.abs(trace.HitPos.z - tracedata.start.z), 15, FISH_MAX_DEPTH)

		local owner = self.Owner
		owner:SetMoveType(MOVETYPE_NONE)
		owner.IsFishing = true

		self.Ball = ents.Create("fishing_rod_buoy")
		self.Ball:Spawn()
		self.Ball:SetDTEntity(0, owner)
		self.Ball:SetPos(trace2.HitPos)
		
		local fish = TrueFishCalculateFish(self.Depth)
		local waitTime = TrueFish.ROD_SEPERATE_CATCH_TIME_ENABLED and TrueFish.ROD_SEPERATE_CATCH_TIME or !TrueFish.FISH_CATCH_TIME[fish] and TrueFish.ROD_SEPERATE_CATCH_TIME or math.random(TrueFish.FISH_CATCH_TIME[fish][1], TrueFish.FISH_CATCH_TIME[fish][2])
		net.Start("rod_Fishing")
		net.WriteUInt(waitTime, 12)
		net.Send(owner)
		self.FishingEndTime = CurTime() + waitTime
		self.FishingTimeWindow = self.FishingEndTime - waitTime*TrueFish.ROD_CATCH_WINDOW
	end
end

function SWEP:PlayerGetSpace()
	local space = 0
	for i=1, FISH_HIGHNUMBER do
		if self.Owner.Fishes[i] then
			space = space + self.Owner.Fishes[i]
		end
	end
	return space
end

function SWEP:NoCatch()
	self.Owner:SetMoveType(MOVETYPE_WALK)
	net.Start("rod_End")
	net.Send(self.Owner)
	self.Owner.IsFishing = false
	if rp and rp.Notify then
		rp.Notify(self.Owner, 1, 'Вы ничего не поймали')
	end
	self.Ball:Remove()
end

function SWEP:SecondaryAttack()
	if self.Owner.IsFishing == true then
		self:NoCatch()
		return
	end
	if self.Owner.IsFishing == 1 then
		self.Owner:SetMoveType(MOVETYPE_WALK)
		net.Start("rod_End")
		net.Send(self.Owner)
		self.Owner.IsFishing = false
		self.Ball:Remove()
		
		local fish = TrueFishCalculateFish(self.Depth)
		
		if math.random(1,2) == 1 || !fish then
			if rp and rp.Notify then
				rp.Notify(self.Owner, 1, 'Вы ничего не поймали')
			end
			return
		end
		
		local success = false
		local inv = nil
		local ply = self.Owner
		
		if ply.Inventory and ply.Inventory.AddItem then
			inv = ply.Inventory
		elseif not inv and ply.InventoryID and itemstore.containers and itemstore.containers.Get then
			inv = itemstore.containers.Get(ply.InventoryID)
		elseif not inv and itemstore.GetInventory then
			inv = itemstore.GetInventory(ply)
		end

		if inv then
			local fishID = tonumber(fish)
			local addedToStack = false

			-- Попытка найти существующий стак и добавить в него
			for slot, invItem in pairs(inv:GetItems()) do
				if invItem and invItem:GetClass() == "fish" and tonumber(invItem:GetData("FishID")) == fishID then
					local currentAmount = invItem:GetData("Amount") or 1
					if currentAmount < 64 then
						invItem:SetData("Amount", currentAmount + 1)
						inv:SetItem(slot, invItem)
						addedToStack = true
						success = true
						break
					end
				end
			end

			-- Если стак не найден или полон, ищем новый слот
			if not addedToStack then
				local item = itemstore.Item("fish") 
				if item then
					item:SetData("FishID", fishID) 
					item:SetData("Amount", 1)
					
					local slot = inv.FirstEmptySlot and inv:FirstEmptySlot()
					if slot then
						inv:SetItem(slot, item)
						success = true
					end
				end
			end
			
			if success then
				if rp and rp.Notify then
					rp.Notify(self.Owner, 0, 'Вы поймали рыбу!')
				end
			else
				if rp and rp.Notify then
					rp.Notify(self.Owner, 1, 'Ваш инвентарь полон!')
				end
			end
		else
			if rp and rp.Notify then
				rp.Notify(self.Owner, 1, 'Ошибка: Инвентарь недоступен.')
			end
		end

		if success and rp and rp.quests then
			rp.quests.Add( self.Owner, 'fish', 1 )
		end
	end
end
