


util.AddNetworkString('donate.geturl')
net.Receive('donate.geturl', function(_, ply)
	local sum = net.ReadInt(32)
	IGS.GetPaymentURL(function(url)
		net.Start('donate.geturl')
		net.WriteString(url)
		net.Send(ply)
	end, ply:SteamID64(), sum)
end)

hook.Add("IGS.IncomingMessage", "deposit", function(data, method)
	if data.method == "pay" then
		local sum = data.orderSum 
		local steamid64 = data.SteamID64
		local steamid = util.SteamIDFrom64(steamid64)
		
		print("пополняжка с гмд", sum, steamid, steamid64)
		print('Обрабатываю в KylDonate')
		KylDonate.AddDonateCoins(steamid, sum)
		print('обработал начислил')
	end
end)



