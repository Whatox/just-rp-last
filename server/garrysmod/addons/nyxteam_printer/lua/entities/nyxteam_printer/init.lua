-- Server logic for gSims Printer (server half was missing from the client cache)
AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

util.AddNetworkString("gsims_printer_open")
util.AddNetworkString("gsims_printer_combo_fx")
util.AddNetworkString("gsims_printer_fx_money")

function ENT:Initialize()
    self:SetModel("models/props_lab/reciever01b.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetUseType(SIMPLE_USE)

    local phys = self:GetPhysicsObject()
    if IsValid(phys) then phys:Wake() end

    self:SetTemperature(20)
    self:SetMoney(0)
    self:SetPowered(false)
    self:SetIntegrity(self.CFG.integrity)
    self:SetOnFireState(false)
    self:SetEffLevel(0)
    self:SetCoolLevel(0)
    self:SetLuckLevel(0)
    self:SetSlot1(0)
    self:SetSlot2(0)
    self:SetSlot3(0)
    self:SetActiveRecipeId(0)
    self:SetPollution(0)
    self:SetPowerRes(100)
    self:SetVentCombo(0)
    self:SetVentFlow(0)
    self:SetVentState(0)
    self:SetIsProtected(false)
    self:SetMutatorID(0)
    self:SetMutatorCharges(0)

    self._lastHold = {}
    self._nextWork = CurTime() + self.CFG.interval
    self._owner = self:GetOwner()
end

function ENT:GetOwnerSafe()
    if IsValid(self._owner) then return self._owner end
    if IsValid(self:GetOwner()) then self._owner = self:GetOwner() return self._owner end
    return nil
end

function ENT:CanUse(ply)
    local owner = self:GetOwnerSafe()
    if not IsValid(ply) then return false end
    if not self:GetIsProtected() then return true end
    if owner == ply then return true end
    if ply.IsRoot and ply:IsRoot() then return true end
    if ply.IsSuperAdmin and ply:IsSuperAdmin() then return true end
    return false
end

function ENT:Use(ply)
    if not IsValid(ply) then return end
    if not self:CanUse(ply) then
        ply:ChatPrint("[Принтер] Принтер закрыт владельцем.")
        return
    end
    net.Start("gsims_printer_open")
    net.WriteEntity(self)
    net.Send(ply)
end

function ENT:ApplyRecipe(ply)
    local key = self:SortKey(self.SLOTS[self:GetSlot1()], self.SLOTS[self:GetSlot2()], self.SLOTS[self:GetSlot3()])
    local cost = self:GetApplyCost(key)
    if (ply:getDarkRPVar("money") or 0) < cost then
        ply:ChatPrint("[Принтер] Недостаточно денег: нужно " .. cost .. "₽")
        return
    end
    ply:addMoney(-cost)

    local rec = self:GetRecipeByKey(key)
    self:SetActiveRecipeId(rec and rec.id or 0)
    self:SetVentCombo(0)
    self:SetVentFlow(0)

    if rec then
        net.Start("gsims_printer_combo_fx")
        net.WriteString(key)
        net.Send(ply)
    end
end

function ENT:Upgrade(ply, kind)
    local data = self.UPGRADES[kind]
    if not data then return end
    local cur
    if kind == "eff" then cur = self:GetEffLevel()
    elseif kind == "cool" then cur = self:GetCoolLevel()
    else cur = self:GetLuckLevel() end
    if cur >= data.max then return end
    local cost = self:GetUpgradeCost(kind, cur)
    if (ply:getDarkRPVar("money") or 0) < cost then
        ply:ChatPrint("[Принтер] Недостаточно денег: нужно " .. cost .. "₽")
        return
    end
    ply:addMoney(-cost)
    if kind == "eff" then self:SetEffLevel(cur + 1)
    elseif kind == "cool" then self:SetCoolLevel(cur + 1)
    else self:SetLuckLevel(cur + 1) end
end

function ENT:Collect(ply)
    local amount = self:GetMoney()
    if amount <= 0 then return end
    self:SetMoney(0)
    ply:addMoney(amount)
    ply:ChatPrint("[Принтер] Получено " .. amount .. "₽")
    net.Start("gsims_printer_fx_money")
    net.WriteEntity(self)
    net.WriteUInt(math.min(amount, 65535), 16)
    net.Send(ply)
end

function ENT:Explode()
    local pos = self:GetPos()
    local owner = self:GetOwnerSafe()
    local dmg = 120
    util.BlastDamage(self, IsValid(owner) and owner or self, pos, 300, dmg)
    local eff = EffectData()
    eff:SetOrigin(pos)
    eff:SetScale(2)
    util.Effect("HelicopterMegaBomb", eff)
    self:Remove()
end

function ENT:Think()
    if self:GetOnFireState() then
        local eff = EffectData()
        eff:SetOrigin(self:GetPos() + Vector(0, 0, 8))
        eff:SetScale(1)
        util.Effect("env_fire_small", eff)
        self:SetIntegrity(math.max(0, self:GetIntegrity() - 2))
        if self:GetIntegrity() <= 0 then self:Explode() return false end
    end

    local temp = self:GetTemperature()
    local coolBonus = self:GetCoolLevel()

    if self:GetPowered() then
        if CurTime() >= self._nextWork then
            self._nextWork = CurTime() + self.CFG.interval

            local recId = self:GetActiveRecipeId()
            local rec
            for _, r in pairs(self.RECIPES) do
                if r.id == recId then rec = r break end
            end

            local payout = self.CFG.payout + (self.CFG.payout_mul or 1) * self:GetEffLevel()
            local heat = self.CFG.heat_gain
            if rec then
                payout = payout + (rec.payout_add or 0)
                heat = heat + (rec.heat_add or 0)
                if rec.payout_mul then payout = payout * rec.payout_mul end
            end

            if self:GetPollution() >= 100 then heat = heat + 2 end
            if self:GetPowerRes() <= 0 then heat = heat + 2 end

            temp = math.Clamp(temp + heat - (self.CFG.cool_rate + coolBonus), 0, 130)
            self:SetTemperature(temp)
            self:SetMoney(self:GetMoney() + math.max(0, math.floor(payout)))

            if temp >= (self.CFG.explode_temp + ((rec and rec.fire_at_bonus) or 0)) then
                self:Explode()
                return false
            elseif temp >= (self.CFG.fire_temp + ((rec and rec.fire_at_bonus) or 0)) then
                if not self:GetOnFireState() then
                    self:SetOnFireState(true)
                    self:EmitSound(self.SND.Ignite)
                    self:SetPowered(false)
                end
            end
        end
    else
        if temp > 0 then
            self:SetTemperature(math.max(0, temp - (self.CFG.cool_rate + coolBonus)))
        end
        if self:GetOnFireState() and self:GetTemperature() < 40 then
            self:SetOnFireState(false)
            self:SetIntegrity(math.min(self.CFG.integrity, self:GetIntegrity() + 10))
        end
    end

    -- passive resource regeneration
    if self:GetPollution() > 0 then self:SetPollution(math.max(0, self:GetPollution() - 0.3)) end
    if self:GetPowerRes() < 100 then self:SetPowerRes(math.min(100, self:GetPowerRes() + 0.5)) end

    self:NextThink(CurTime() + 1)
    return true
end

function ENT:OnRemove()
    local owner = self:GetOwnerSafe()
    if IsValid(owner) and self:GetMoney() > 0 then
        owner:addMoney(self:GetMoney())
    end
end

net.Receive("gsims_printer_action", function(len, ply)
    local ent = net.ReadEntity()
    local act = net.ReadString()
    local arg = net.ReadString()

    if not IsValid(ent) or not ent.CFG or not ent:CanUse(ply) then return end
    if ent:GetPos():Distance(ply:GetPos()) > 250 then return end

    if act == "toggle" then
        if ent:GetOwnerSafe() ~= ply and not (ply.IsRoot and ply:IsRoot()) then return end
        ent:SetPowered(not ent:GetPowered())
        ent:EmitSound(ent.SND.Click)
    elseif act == "vent" then
        if not ent:GetPowered() then return end
        ent:SetTemperature(math.max(0, ent:GetTemperature() - (15 + ent:GetVentCombo())))
        ent:SetPollution(math.max(0, ent:GetPollution() - 10))
        ent:SetVentCombo(math.min(5, ent:GetVentCombo() + 1))
    elseif act == "collect" then
        if ent:GetOwnerSafe() ~= ply and not (ply.IsRoot and ply:IsRoot()) then return end
        ent:Collect(ply)
    elseif act == "protect" then
        if ent:GetOwnerSafe() ~= ply and not (ply.IsRoot and ply:IsRoot()) then return end
        ent:SetIsProtected(not ent:GetIsProtected())
        ent:EmitSound(ent:GetIsProtected() and ent.SND.Lock or ent.SND.Switch)
    elseif act == "mods_apply" then
        ent:ApplyRecipe(ply)
    elseif act == "upgrade_eff" then
        ent:Upgrade(ply, "eff")
    elseif act == "upgrade_cool" then
        ent:Upgrade(ply, "cool")
    elseif act == "upgrade_luck" then
        ent:Upgrade(ply, "luck")
    elseif act == "hold_pol" then
        if ent._lastHold.pol and CurTime() - ent._lastHold.pol > ent.CFG.hold_timeout then
            ent:SetPollution(math.min(100, ent:GetPollution() + ent.CFG.pol_hold_gain))
        end
        ent._lastHold.pol = CurTime()
    elseif act == "hold_pow" then
        if ent._lastHold.pow and CurTime() - ent._lastHold.pow > ent.CFG.hold_timeout then
            ent:SetPowerRes(math.min(100, ent:GetPowerRes() + ent.CFG.pow_hold_gain))
        end
        ent._lastHold.pow = CurTime()
    elseif act == "slot1" or act == "slot2" or act == "slot3" then
        local v = ent.L2I[arg] or 0
        if act == "slot1" then ent:SetSlot1(v)
        elseif act == "slot2" then ent:SetSlot2(v)
        else ent:SetSlot3(v) end
        ent:EmitSound(ent.SND.Switch)
    end
end)
