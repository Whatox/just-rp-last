


CH_CryptoCurrencies.Currencies[ "darkrp" ] = {
	Name = "DarkRP Money",

	AddMoney = function( ply, amount )
		ply:AddMoney( amount, 'Получение денег с Крипты' )
	end,
	
	TakeMoney = function( ply, amount )
		ply:AddMoney( amount * -1, 'Перевел деньги в Крипту' )
		eui.battlepass.AddProgress(ply, 22)
		eui.battlepass.AddProgress(ply, 37)
	end,
	
	GetMoney = function( ply )
		return ply:GetMoney()
	end,
	
	CanAfford = function( ply, amount )
		return ply:CanAfford( amount )
	end,
	
	FormatMoney = function( amount )
		return rp.FormatMoney( amount )
	end,
	
	CurrencyAbbreviation = function()
		return CH_CryptoCurrencies.Config.ExchangeRateCurrency
	end,
}



