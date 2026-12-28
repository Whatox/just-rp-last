-- "gamemodes\\darkrp\\gamemode\\modules\\rp_npcanim\\npcanim_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- см. npcanim_sv.lua: ставим NPC анимацию по названию, а не по номеру с сервера
local GOOD = {'idle_all_01', 'idle_subtle', 'LineIdle01', 'idle01', 'idle'}
local list, cache = {}, {}

-- порядок поиска: присланная сервером, обычные стойки, любая стойка модели
local function find(e, name)
    local i = e:LookupSequence(name)
    if i and i > 0 then return i end
    for _, s in ipairs(GOOD) do
        i = e:LookupSequence(s)
        if i and i > 0 then return i end
    end
    for _, a in ipairs({ACT_IDLE, ACT_HL2MP_IDLE}) do
        i = e:SelectWeightedSequence(a)
        if i and i > 0 then return i end
    end
    return -1
end

timer.Create('rp.npcanim', 1, 0, function()
    list = {}
    for _, e in ipairs(ents.GetAll()) do
        if not e:IsDormant() and not e:IsPlayer() and e:GetNW2String('npcanim', '') ~= '' then list[#list + 1] = e end
    end
    cache = {}      -- модель могла догрузиться, ищем заново
end)

hook.Add('PreRender', 'rp.npcanim', function()
    for _, e in ipairs(list) do
        if IsValid(e) and not e:IsDormant() then
            local name = e:GetNW2String('npcanim', '')
            local k = (e:GetModel() or '') .. '|' .. name
            local i = cache[k]
            if not i then i = find(e, name) cache[k] = i end
            if i > 0 and e:GetSequence() ~= i then e:SetSequence(i) end
        end
    end
end)
