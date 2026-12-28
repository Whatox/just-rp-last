


local function AddPlayerModel( name, model )

	list.Set( "PlayerOptionsModel", name, model )
	player_manager.AddValidModel( name, model )
	
end

AddPlayerModel( "Оперативник ФСБ", 			         "models/Knyaje Pack/FSB_Oper/FSB_Oper.mdl" )



