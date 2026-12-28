


nw.Register 'eventInfo'
	:Write(net.WriteTable)
	:Read(net.ReadTable)
	:SetGlobal()

timer.Simple(10,function()
	ba.cmd.Create('event', function(pl, args)
		net.Start("eventMenu")
		net.Send(pl)
	end)
	:SetFlag('i')
	:SetHelp('Открыть ивент меню')
end)



