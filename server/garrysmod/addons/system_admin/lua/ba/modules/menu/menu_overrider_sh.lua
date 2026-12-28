


--[[ if ba.cmd.Exists('menu') then
	ba.cmd.Stored[menu] = nil
end--]] 

ba.cmd.Create('menu')
	:RunOnClient(function() ba.ui.OpenNewMenu() end)
	:SetHelp('Открывает меню с командами')
	:SetFlag('M')



