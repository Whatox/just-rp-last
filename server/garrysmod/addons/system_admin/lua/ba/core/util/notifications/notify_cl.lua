


local notify_types = {
	[0] = ui.col.SUP,
	[1] = ui.col.SUP,
	[2] = ui.col.SUP,
}

net.Receive('ba.NotifyString', function(len)
	if (not IsValid(LocalPlayer())) then return end
	chat.AddText(notify_types[net.ReadInt(8)], ' JUST ', unpack(ba.ReadMsg()))
end)

net.Receive('ba.NotifyTerm', function(len)
	if (not IsValid(LocalPlayer())) then return end
	chat.AddText(notify_types[net.ReadInt(8)], ' JUST ', unpack(ba.ReadTerm()))
end)



