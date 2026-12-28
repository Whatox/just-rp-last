


util.AddNetworkString("badmin.chat.SetTag")
util.AddNetworkString("badmin.chat.ClearTag")

net.Receive("badmin.chat.SetTag", function(_,ply)
	ply:SetNetVar("ChatTag",net.ReadString())
end)

net.Receive("badmin.chat.ClearTag", function(_,ply)
	ply:SetNetVar("ChatTag",nil)
end)



