--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_hud/lua/autorun/client/cl_hud_target.lua <
    > Callstack:  <
]]

-- Подсказка при наведении на игрока: «E — Чтобы взаимодействовать» (стиль GloriousHUD)
local alpha, last = 0, nil

hook.Add('HUDPaint', 'GloriousUI.TargetHint', function()
    local G = GloriousUI
    local lp = LocalPlayer()
    if not G or not G.S or not IsValid(lp) or not lp:Alive() then return end

    local tr = lp:GetEyeTrace()
    local ent = tr.Entity
    local ok = IsValid(ent) and ent:IsPlayer() and ent:Alive() and ent ~= lp
        and tr.HitPos:DistToSqr(lp:EyePos()) < 130 * 130 and not vgui.CursorVisible()
    if ok then last = ent end
    alpha = math.Approach(alpha, ok and 1 or 0, FrameTime() * 8)
    if alpha <= 0 then return end

    local S = G.S
    local text = 'Чтобы взаимодействовать'
    local w = G.RowWidth(text)
    G.Row(ScrW() / 2 - w / 2, ScrH() / 2 + S(40), nil, text, nil, G.col.white, alpha, 'E')
end)

