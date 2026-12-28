


local meta = FindMetaTable( "Player" )

util.AddNetworkString("GmodEats.NotifyPlayer")

function meta:UE_Notif( msg, time )
	
	local ply = self
	
	if not IsValid( ply ) or not ply:IsPlayer() then return end
	
	msg = msg or ""
	time = time or 5
	
	net.Start("GmodEats.NotifyPlayer")
		net.WriteString( msg )
		net.WriteInt( time, 32 )
	net.Send( ply )
end



