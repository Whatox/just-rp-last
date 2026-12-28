


local frame 
net.Receive('eui.battlepass:Open', function()
    local tbl = net.ReadTable()

    if IsValid(frame) then return end
    frame = eui.battlepass.Menu(tbl)
end)



