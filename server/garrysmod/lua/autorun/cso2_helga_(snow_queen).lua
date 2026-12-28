


player_manager.AddValidModel( "Helga (Snow Queen)", "models/cso2/ct_helga01xmas/ct_helga01.mdl" )
player_manager.AddValidHands( "Helga (Snow Queen)", "models/weapons/cso2/arms/ct_helga01xmas.mdl", 0, "00000000" )

if not game.SinglePlayer() then
	if ( SERVER ) then
		resource.AddWorkshop( "" )
	end
end



