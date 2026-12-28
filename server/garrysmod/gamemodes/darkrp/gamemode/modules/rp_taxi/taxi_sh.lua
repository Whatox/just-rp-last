-- "gamemodes\\darkrp\\gamemode\\modules\\rp_taxi\\taxi_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.taxi = rp.taxi or {}
local T = rp.taxi

T.MinRate = 100
T.MaxRate = 500
T.DefaultRate = 200
T.UnitsPerMeter = 40
T.PickupRadius = 320
T.GrindMinPay = 1500
T.GrindMaxPay = 5000
T.GrindBasePay = 1500
T.GrindPer100m = 350
T.OrderExpire = 45
