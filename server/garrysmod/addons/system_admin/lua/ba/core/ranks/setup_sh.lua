


------------------------------------------
-- НАБОРНЫЕ
--[[
Флаги:
u - user
v - vip
m - moderator
a - administrator
l - ls-sostav
s - vs-sostav
d - dep-manager
e - manager
c - curator
]]--
------------------------------------------
ba.ranks.Create('root', 30)
	:SetImmunity(20000)
	:SetRoot(true)

ba.ranks.Create('curator', 16)
	:SetImmunity(12)
	:SetFlags('uvmalsdec')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)
	:SetSuperAdmin(true)

ba.ranks.Create('manager', 15)
	:SetImmunity(11)
	:SetFlags('uvmalsde')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)
	:SetSuperAdmin(true)

ba.ranks.Create('dep-manager', 14)
	:SetImmunity(10)
	:SetFlags('uvmalsd')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('vs-sostav', 13)
	:SetImmunity(9)
	:SetFlags('uvmals')
	:SetMaxBan( 7 * 86400, "7d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('ls-sostav', 12)
	:SetImmunity(8)
	:SetFlags('uvmal')
	:SetMaxBan( 7 * 86400, "7d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('administrator', 11)
	:SetImmunity(7)
	:SetFlags('uvma')
	:SetMaxBan( 7 * 86400, "7d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('moderator', 10)
	:SetImmunity(6)
	:SetFlags('uvm')
	:SetMaxBan( 3 * 86400, "3d" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('sponsor', 4)
	:SetImmunity(5)
	:SetFlags('uv')

--[[ Старые
ba.ranks.Create('gl-admin', 19)
	:SetImmunity(3000)
	:SetFlags('uvmaszowpdntcg')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('curator', 18)
	:SetImmunity(2000)
	:SetFlags('uvmaszowpntc')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('zam-curator', 17)
	:SetImmunity(1000)
	:SetFlags('uvmaszowpnt')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('st-admin', 16)
	:SetImmunity(900)
	:SetFlags('uvmaszowpnt')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('admin', 15)
	:SetImmunity(650)
	:SetFlags('uvmaszpn')
	:SetMaxBan( 500 * 86400, "500d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)

ba.ranks.Create('moderator', 14)
	:SetImmunity(550)
	:SetFlags('uvmas')
	:SetMaxBan( 30 * 86400, "30d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)
	
ba.ranks.Create('helper', 13)
	:SetImmunity(450)
	:SetFlags('uvmas')
	:SetMaxBan( 7 * 86400, "7d" )
	:SetMaxJail( 60 * 60, "60mi" )
	:SetMaxHPAR( "100" )
	:SetAdmin(true)	

--]]
------------------------------------------
-- ИВЕНТОЛОГ
------------------------------------------

------------------------------------------
-- ДОНАТ
------------------------------------------

-- ba.ranks.Create('d-moderator', 3)
-- 	:SetImmunity(100)
-- 	:SetFlags('uvm')
-- 	:SetMaxJail( 45 * 60, "45mi" )
-- 	:SetAdmin(true)

ba.ranks.Create('VIP', 2)
	:SetImmunity(1)
	:SetFlags('uv')
	:SetVIP(true)

ba.ranks.Create('User', 1)
	:SetImmunity(0)
	:SetFlags('u')



