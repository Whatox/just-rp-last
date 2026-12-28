-- "gamemodes\\darkrp\\gamemode\\modules\\rp_cuffdrag\\cuffdrag_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Наручники: подсказки для сотрудника (клиент)
rp.cuffdrag = rp.cuffdrag or {}
local CD = rp.cuffdrag

local function S(v) return math.Round(v * math.min(ScrW(), ScrH()) / 1080) end

local function hint(txt)
    local font = 'MKfont.16'
    surface.SetFont(font)
    local tw = surface.GetTextSize(txt)
    local w, h = tw + S(70), S(40)
    local x, y = (ScrW() - w) / 2, ScrH() * 0.66
    draw.RoundedBox(S(6), x, y, w, h, Color(14, 14, 14, 215))
    draw.RoundedBox(S(5), x + S(6), y + S(6), S(28), h - S(12), Color(171, 43, 42))
    draw.SimpleText('N', 'MKfont.16', x + S(20), y + h / 2, color_white, 1, 1)
    draw.SimpleText(txt, font, x + S(46), y + h / 2, color_white, 0, 1)
end

local function baseOf(e)
    if not IsValid(e) then return end
    local p = e:GetParent()
    if e:IsVehicle() then return (IsValid(p) and p:IsVehicle()) and p or e end
    if IsValid(p) and p:IsVehicle() then return baseOf(p) end
end

hook.Add('HUDPaint', 'rp.cuffdrag', function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    local by = CD.By and CD.By(lp)
    if by then hint(by:Name() .. ' ведёт вас') return end
    if not CD.CanDrag or not CD.CanDrag(lp) or lp:InVehicle() then return end

    local dragging
    for _, p in ipairs(player.GetAll()) do if CD.By(p) == lp then dragging = p break end end
    local tr = lp:GetEyeTrace()
    local e = tr.Entity
    local near = IsValid(e) and tr.HitPos:Distance(lp:EyePos()) < CD.CarDist

    if dragging then
        if near and baseOf(e) then hint('посадить ' .. dragging:Name() .. ' в машину') else hint('отпустить ' .. dragging:Name()) end
        return
    end
    if near and e:IsPlayer() and e:GetNWBool('isHandcuffed') and not e:InVehicle() and e:GetPos():Distance(lp:GetPos()) < CD.UseDist + 40 then
        hint('вести ' .. e:Name())
        return
    end
    local car = near and baseOf(e)
    if car then
        for _, p in ipairs(player.GetAll()) do
            if p:GetNWBool('isHandcuffed') and p:InVehicle() and baseOf(p:GetVehicle()) == car then hint('достать ' .. p:Name() .. ' из машины') return end
        end
    end
end)
