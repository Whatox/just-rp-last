-- "gamemodes\\darkrp\\gamemode\\modules\\rp_cuffdrag\\cuffdrag_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Наручники: сотрудник ведёт задержанного на N, сажает его в машину и достаёт оттуда.
--   N, глядя на игрока в наручниках        — взять и вести (он идёт за вами)
--   N ещё раз                              — отпустить
--   N, ведя задержанного и глядя на машину — посадить на свободное пассажирское место
--   N, глядя на машину с задержанным       — достать его и сразу вести
-- Сам задержанный в машину не садится и выйти из неё не может.
rp.cuffdrag = rp.cuffdrag or {}
local CD = rp.cuffdrag

CD.Key      = KEY_N
CD.UseDist  = 110   -- дотянуться до задержанного
CD.CarDist  = 220   -- дотянуться до машины
CD.Follow   = 55    -- на каком расстоянии идёт задержанный
CD.Break    = 350   -- дальше — поводок рвётся

function CD.By(pl) local e = pl:GetNWEntity('rp_dragby') return IsValid(e) and e or nil end
function CD.CanDrag(pl) return IsValid(pl) and pl:Alive() and (pl:IsCP() or (pl.IsAdmjob and pl:IsAdmjob())) end

-- задержанный идёт за сотрудником (общая для сервера и клиента — без дёрганья предсказания)
hook.Add('SetupMove', 'rp.cuffdrag', function(pl, mv)
    local by = CD.By(pl)
    if not by or pl:InVehicle() then return end
    local fwd = by:GetAimVector() fwd.z = 0 fwd:Normalize()
    local want = by:GetPos() + fwd * CD.Follow
    local d = want - pl:GetPos()
    d.z = 0
    local dist = d:Length()
    -- «нажимаем» за задержанного вперёд/вбок в сторону сотрудника: обычное движение само обойдёт
    -- ступеньки и стены, а скорость не упирается в замедление наручников
    local spd = dist < 10 and 0 or math.min(dist * 6, by:IsSprinting() and 340 or 260)
    local a = mv:GetMoveAngles() a.p, a.r = 0, 0
    local dir = dist > 0 and d / dist or Vector()
    mv:SetForwardSpeed(dir:Dot(a:Forward()) * spd)
    mv:SetSideSpeed(dir:Dot(a:Right()) * spd)
    mv:SetUpSpeed(0)
    mv:SetMaxSpeed(math.max(spd, 1))
    mv:SetMaxClientSpeed(math.max(spd, 1))
    mv:SetButtons(bit.band(mv:GetButtons(), bit.bnot(bit.bor(IN_JUMP, IN_DUCK, IN_SPEED))))
end)
