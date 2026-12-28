


util.AddNetworkString('badmin.ToggleChat')
util.AddNetworkString('badmin.DeToggleChat')

net.Receive('badmin.ToggleChat', function(len, pl)
	pl:SetNetVar('IsTyping', not pl:GetNetVar('IsTyping'))
end)

net.Receive('badmin.DeToggleChat', function(len, pl)
	pl:SetNetVar('IsTyping', false)
end)

function PLAYER:ChatPrint(...)
	ba.notify(self, ...)
end



