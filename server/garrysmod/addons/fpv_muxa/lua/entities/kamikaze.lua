--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/entities/kamikaze.lua <
    > Callstack:  <
]]

AddCSLuaFile()

DEFINE_BASECLASS( "hb_base_advanced" )
game.AddParticles( "particles/kamik_bomb.pcf")
ENT.Base = "drone_kamikaze_entity"
ENT.PrintName		= "FPV infantry"
ENT.Category        = "[FPV Drones]Kamikaze"
ENT.Spawnable		= true

ENT.armor = 50
ENT.forward = 50
ENT.up = 0
ENT.cam_up = -6.3
ENT.Target = NULL
ENT.PropellersPitch = 170
ENT.SoundVolume = 5
ENT.ExplosionSound          =    "kamikaze/kamikbomb.wav"
ENT.Shocktime                        =  0
ENT.HBOWNER                          =  nil     
function ENT:Initialize()
	if CLIENT then
		self:SetElements({
			["m+++"] = { type = "Model", model = "models/kamik/ardrone.mdl", bone = "", rel = "", pos = Vector(-1.1, 0.2, 0), angle = Angle(0, 4, 0), size = Vector(0.8, 0.8, 0.8), color = Color(255, 255, 255, 255), surpresslightning = false, material = "", skin = 0, bodygroup = {} },

			["m6"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(3.3, -4.8, 3.2), angle = Angle(0, 0, 0), size = Vector(0.1, 0.1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m7"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(4, 4.5, 3.2), angle = Angle(0, 0, 0), size = Vector(0.1, 0.1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m8"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(-6.1, -4.1, 3.2), angle = Angle(0, 0, 0), size = Vector(0.1, 0.1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} },
			["m9"] = { type = "Model", model = "models/hunter/plates/plate1x1.mdl", bone = "", rel = "", pos = Vector(-5.4, 5.2, 3.2), angle = Angle(0, 0, 0), size = Vector(0.1, 0.1, 0.1), color = Color(255, 255, 255, 255), surpresslightning = false, material = "models/airboat/airboat_blur02", skin = 0, bodygroup = {} }
		})
	
		return
	end

	self:_Initialize("models/kamik/ardrone.mdl", 30)
end

function ENT:TriggerDroneExplosion(user)
	if not IsValid(user) then return end

	-- 給玩家短暫爆炸免疫
	if user:IsPlayer() then
		GiveExplosionImmunity(user, 2.5) -- 爆炸發生後 2.5 秒內無敵
	end

	-- 粒子特效
	local ParticleExplode = ents.Create("info_particle_system")
	ParticleExplode:SetPos(self:GetPos())
	ParticleExplode:SetKeyValue("effect_name", "kam_explo")
	ParticleExplode:SetKeyValue("start_active", "1")
	ParticleExplode:Spawn()
	ParticleExplode:Activate()
	ParticleExplode:Fire("kill", "", 20)

	util.ScreenShake(self:GetPos(), 15, 15, 0.5, 2000)

	-- 中心點
	local pos = self:LocalToWorld(self:OBBCenter())

	-- 聲波特效
	local ent = ents.Create("hb_shockwave_sound_lowsh")
	ent:SetPos(pos)
	ent:Spawn()
	ent:Activate()
	ent:SetVar("HBOWNER", self.HBOWNER)
	ent:SetVar("MAX_RANGE", 50000)
	ent:SetVar("SHOCKWAVE_INCREMENT", 125)
	ent:SetVar("DELAY", 0.01)
	ent:SetVar("SOUND", self.ExplosionSound)
	ent:SetVar("Shocktime", self.Shocktime)

	-- 傷害：半徑840，傷害250
	util.BlastDamage(self, self, self:GetPos(), 250, 840)

	-- 額外爆炸視覺用 entity
	--local ParticleExplode2 = ents.Create("drone")
	local ParticleExplode2 = ents.Create("drone_shrapnel_burst")
	ParticleExplode2:SetPos(self:GetPos())
	ParticleExplode2:SetKeyValue("start_active", "1")
	ParticleExplode2:Spawn()
	ParticleExplode2:Activate()
	ParticleExplode2:Fire("kill", "", 20)

	util.ScreenShake(self:GetPos(), 15, 15, 0.5, 2000)

	-- 移除無人機
	self:Remove()
end

function ENT:ExitDriver()
    if not IsValid(self.Driver) then return end

    local ply = self.Driver
    ply:SetMoveType(MOVETYPE_WALK)
    ply:SetNetVar("kamikaze_", nil)
    ply:DrawViewModel(true)
    ply:SetNoDraw(false)

    self.Driver = nil
    self:SetNWEntity("driver", nil)
end

function ENT:OnRemove()
    -- 停止螺旋槳音效（looping engine sound）
    if self.Sound then
        self.Sound:Stop()
        self.Sound = nil
    end

    -- 移除駕駛者控制權（如果存在）
    if self.ExitDriver then
        self:ExitDriver()
    elseif self.Driver then
        local ply = self.Driver
        if IsValid(ply) then
            ply:SetMoveType(MOVETYPE_WALK)
            ply:SetNoDraw(false)
            ply:DrawViewModel(true)
            ply:SetNetVar("kamikaze_", nil)
        end
        self.Driver = nil
    end

    -- 移除殘留粒子效果（如果有用）
    if IsValid(self.Particle) then
        self.Particle:Remove()
    end
end

function ENT:Think()
	self:_Think()

	if CLIENT then
		self.WElements["m6"].angle = Angle(0, CurTime() * 1500, 0)
		self.WElements["m7"].angle = Angle(0, CurTime() * 1500, 0)
		self.WElements["m8"].angle = Angle(0, CurTime() * 1500, 0)
		self.WElements["m9"].angle = Angle(0, CurTime() * 1500, 0)

		return 
	end
	
	--Minigun and savers
	local user = self:GetDriver()
	if user:IsValid() then
		user:DrawWorldModel(false)
		user:DrawViewModel(false)
		user:SetNoDraw(true)
		
		local weapon = user:GetActiveWeapon()
		
		if weapon:IsValid() then
			weapon:SetNextPrimaryFire(CurTime() + 2)
			weapon:SetNextSecondaryFire(CurTime() + 2)
		end

		if user:KeyDown(IN_ATTACK) and CurTime() > self.nextshoot then
			local tr = util.TraceLine {
				start = self:GetPos(),
				endpos = self:GetPos() + self:GetForward() * 300,
				filter = { self, user }
			}

			local ent = tr.Entity
			if not ent:IsValid() then return end

			--ht == drone entity that we put by drone_remote wep
			if ent:GetClass() == "hacktool_drone" and ent.ht and ent.ht:IsValid() and ent.ht.AllowControl and CurTime() > ent.nextkick then
				ent.ht:SetDriver(NULL)
				ent:AddText("Owner kicked")
				ent.nextkick = CurTime() + 8
			end

			if string.sub(ent:GetClass(), 1, 6) != "drone_" then return end

			if ent.AllowControl then user:ChatPrint("This drone is already hacked. You may drive it") return end

			user:ChatPrint("Hacking... it takes some time")

			self.Target = ent
			timer.Create("hack_ent" .. self:EntIndex(), 10, 1, function()
				if self:IsValid() and self.Target:IsValid() then
					self.Target.AllowControl = true
					if user:IsValid() then user:ChatPrint("Hacked successfully!") end
					self.Target = NULL
				end
			end)

			self.nextshoot = CurTime() + 1
		end
	end

	self:NextThink(CurTime())
	return true
end

function ENT:PhysicsSimulate(phys, delta)
	--Fly physics
	if CLIENT then return end
	if not self.Enabled then return end

	local ang = phys:GetAngles()
	local avel = phys:GetAngleVelocity()
	local vel = phys:GetVelocity()

	local vecf = Vector(0, 0, 0)
	local angf = Vector(0, 0, 0)

	vecf = vecf + self:GetUp() * (573 + math.sin(CurTime() * 2) * 3)
	--local vec = VectorRand()
	--vec.z = 0
	--vecf = vecf + vec * math.sin(CurTime()) * 20
	--angf = angf + vec * math.sin(CurTime()) * 20
 
	local angp = math.NormalizeAngle(ang.p)
	local angr = math.NormalizeAngle(ang.r)

	local user = self:GetDriver()
	local speedx, speedx2
	
	if user:IsValid() then
		if self.Target:IsValid() then
			if user:KeyDown(IN_MOVELEFT) or
				user:KeyDown(IN_MOVERIGHT) or
				user:KeyDown(IN_JUMP) or
				user:KeyDown(IN_DUCK) or
				user:KeyDown(IN_FORWARD) or
				user:KeyDown(IN_RELOAD) then

				self.Target = NULL
				timer.Destroy("hack_ent" .. self:EntIndex())
				user:ChatPrint("Hacking was stoped!")
			end
		end

		local speed = user:KeyDown(IN_SPEED) and 5 or 1
		if user:KeyDown(IN_SPEED) then 
			speedx = speed - 3
			speedx2 = speed * 4.8
		else 
			speedx = 1 
			speedx2 = 1
		end

		if user:KeyDown(IN_MOVELEFT) then angf = angf + Vector(-100, 0, 150) * speedx end
		if user:KeyDown(IN_MOVERIGHT) then angf = angf + Vector(100, 0, -150) * speedx end

		if user:KeyDown(IN_JUMP) then vecf = vecf + vector_up * 400 * speed end
		if user:KeyDown(IN_ATTACK) then vecf = vecf + vector_up * 600 * speed end
		if user:KeyDown(IN_DUCK) then vecf = vecf - vector_up * 400 * speed end
		if user:KeyDown(IN_ATTACK2) then vecf = vecf - vector_up * 600 * speed end


	if user:KeyDown(IN_RELOAD) then
	    self:TriggerDroneExplosion(user)
	end


		if user:KeyDown(IN_FORWARD) then
			vecf = vecf + self:GetForward() * 1000 * speed + self:GetUp() * 26 * speedx2
			angf = angf + Vector(0, 10 * speed, 0)
		end


		if user:KeyDown(IN_BACK) then
			vecf = vecf - self:GetForward() * 1000 * speed + self:GetUp() * 26 * speedx2
			angf = angf - Vector(0, 10 * speed, 0)
		end
	end

	angf = angf - Vector(angr, angp, 0) * 7

	angf = angf - avel * delta * 100
	vecf = vecf - vel * delta * 200

	return angf, vecf, SIM_GLOBAL_ACCELERATION
end

