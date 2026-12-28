


local enable = false
_G.printOldDa = print

concommand.Add("otec_debugprint", function(ply)
    if not ply:IsRoot() then return end
    print"Path debuger..."
    enable = not enable

    if enable then
        _G.print = function(...) printOldDa(string.format("[%s]", debug.getinfo(2).short_src), ...) end	
    else
        _G.print = _G.printOldDa
    end
end)



