-- JustRP Keybinds: L = Buy ammo for held weapon, F6 = Toggle thirdperson
if SERVER then
    AddCSLuaFile()
    return
end

hook.Add("PlayerButtonDown", "JustRP::Keybinds_L_F6", function(ply, btn)
    if ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
    if gui.IsGameUIVisible() or gui.IsConsoleVisible() or vgui.GetKeyboardFocus() then return end

    if btn == KEY_L then
        if (ply._nextLAmmo or 0) > CurTime() then return end
        ply._nextLAmmo = CurTime() + 0.4
        net.Start("eui.BuyAmmo")
        net.SendToServer()
    elseif btn == KEY_F6 then
        if (ply._nextF6TP or 0) > CurTime() then return end
        ply._nextF6TP = CurTime() + 0.25
        if cvar and cvar.GetValue and cvar.SetValue then
            cvar.SetValue("enable_thirdperson", not cvar.GetValue("enable_thirdperson"))
        end
    end
end)
