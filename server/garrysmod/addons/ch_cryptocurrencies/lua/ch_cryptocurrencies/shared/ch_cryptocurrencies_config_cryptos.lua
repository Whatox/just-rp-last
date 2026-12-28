CH_CryptoCurrencies.Config.Currencies = CH_CryptoCurrencies.Config.Currencies or {}

local function CH_CryptoCurrencies_AddCrypto( crypto_info )
	table.insert( CH_CryptoCurrencies.Config.Currencies, crypto_info )
end

CH_CryptoCurrencies_AddCrypto( {
	Currency = "RUSSIA106",
	Name = "Кобилджон Крипта",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/kobil.png",
	DefaultPrice = 10000,
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "TON",
	Name = "TON",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/sol.png",
	DefaultPrice = 350,
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "TRX",
	Name = "TRON",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/etc.png",
	DefaultPrice = 25,
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "GRAM",
	Name = "Gram",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/eos.png",
	DefaultPrice = 2,
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "HMSTR",
	Name = "Hamster Kombat",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/axs.png",
	DefaultPrice = 1,
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "TONCOIN",
	Name = "Toncoin",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/icp.png",
	DefaultPrice = 360,
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "BTC",
	Name = "Bitcoin",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/btc.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "ETH",
	Name = "Ethereum",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/eth.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "LTC",
	Name = "Litecoin",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/ltc.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "USDT",
	Name = "Tether",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/usdt.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "SOL",
	Name = "Solana",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/sol.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "ETH2",
	Name = "Ethereum 2",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/eth2.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "ETC",
	Name = "Ethereum Classic",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/etc.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "ICP",
	Name = "Internet Computer",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/icp.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "GALA",
	Name = "Gala",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/gala.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "EOS",
	Name = "EOS",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/eos.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "ENJ",
	Name = "Enjin Coin",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/enj.png",
} )

CH_CryptoCurrencies_AddCrypto( {
	Currency = "AXS",
	Name = "Axie Infinity",
	Icon = "materials/craphead_scripts/ch_cryptocurrencies/gui/cryptos/axs.png",
} )
