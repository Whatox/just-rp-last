


plib.IncludeCL 'cl_init.lua'
plib.IncludeSH 'shared.lua'

util.AddNetworkString('rp.TramMenu')
util.AddNetworkString('rp.SpawnTram')

function ENT:Initialize()
	self:SetModel('models/player/rashkinsk/sobyanin_npc.mdl')

	self:SetHullType(HULL_HUMAN)
	self:SetHullSizeNormal()
	self:SetNPCState(NPC_STATE_SCRIPT)
	self:SetSolid(SOLID_BBOX)
	self:CapabilitiesAdd(CAP_ANIMATEDFACE)
	self:SetUseType(SIMPLE_USE)
	self:DropToFloor()
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS_TRIGGER)
	self:SetMaxYawSpeed(90)

	self:SetTrigger(true)
end

function ENT:AcceptInput(input, activator, caller)
	if (input == 'Use') and activator:IsPlayer() and activator:Team() == TEAM_TRAMVAY then
		net.Start('rp.TramMenu')
		net.Send(activator)
	end
end

net.Receive('rp.SpawnTram', function(_, ply)
	if not IsValid(ply) then return end
	if ply:Team() != TEAM_TRAMVAY then ply:ChatPrint('Ты меня это . . . За дурака не держи! Я уже дурку вызвал, жди за тобой выехали.') ba.notify_staff("[Exploit Notify] Этот человек скорее всего использует посторонние DLL", ply) return end

	for _, v in ents.Iterator() do
		if v:GetClass() == 'gmod_trams_tatra_t3' then ply:ChatPrint('Трамвай возвращен!') v:Remove() return end
	end

	if not ply:canAfford(1500) then ply:ChatPrint('Недостаточно денег для этого действия!') return end
	ply:addMoney(-1500, 'Покупка трамвая')
	local ent = ents.Create('gmod_trams_tatra_t3')
	ent:SetPos(Vector(-541, -315, 45))
	ent:SetAngles(Angle(0, 90, 0.000000))
	ent:CPPISetOwner(ply)
	ent:Spawn()

	ply:ChatPrint('Трамвай успешно заспавнен!')

end)

hook.Add('PlayerChangedTeam', 'RemoveTram', function(ply, old_team )
	if old_team == TEAM_TRAMVAY then
		for _, v in ents.Iterator() do
			if v:GetClass() == 'gmod_trams_tatra_t3' and v:CPPIGetOwner(ply) then v:Remove() return end
		end
	end
end)
--[[
local ent = ents.Create('gmod_trams_tatra_t3')
ent:SetPos(Vector(-541, -315, 45))
ent:SetAngles(Angle(0, 90, 0.000000))
ent:Spawn()
]]



