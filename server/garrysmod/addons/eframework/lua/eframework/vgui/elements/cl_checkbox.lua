-- "addons\\eframework\\lua\\eframework\\vgui\\elements\\cl_checkbox.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local PANEL = {}
local RNDX = include("autorun/client/rndx.lua")

local c1 = Color(44, 44, 44)   
local c2 = Color(194, 56, 56)  
local c_white = Color(255, 255, 255) 

local function LerpColor(t, from, to)
	return Color(
		Lerp(t, from.r, to.r),
		Lerp(t, from.g, to.g),
		Lerp(t, from.b, to.b),
		255
	)
end

function PANEL:Init()
	self.anim = 0
end

function PANEL:Paint(w, h)

	local target = self:GetChecked() and 1 or 0
	self.anim = Lerp(FrameTime() * 10, self.anim, target)

	local currentClr = LerpColor(self.anim, c1, c2)

	RNDX.Draw(h/2, 0, 0, w, h, currentClr)

	local radius = h * 0.5 
	local padding = h * 0.04

	local startX = radius + padding
	local endX = w - radius - padding

	local circleX = Lerp(self.anim, startX, endX)
	local circleY = h / 2 

	RNDX.DrawCircle(circleX, circleY, radius, c_white)
end

function PANEL:OnChange(val)
	if self.OnChangeCustom then 
		self:OnChangeCustom(val) 
	end
end

function PANEL:OnChangeCustom(val) end

vgui.Register('eui.CheckBox', PANEL, 'DCheckBox')

-- Шрифты создаем сразу при загрузке скрипта
surface.CreateFont("SanyaNativeFont", {
    font = "Roboto", -- Стандартный шрифт GMod
    size = 120,
    weight = 1000,
    outline = true,
    antialias = true
})

-- Переменные для хранения состояния вечеринки
local PartyData = {
    Active = false,
    Target = nil,
    CenterPos = Vector(0,0,0),
    Models = {},   -- Тут будем хранить созданные клиентские модели
    Music = nil,   -- Тут будем хранить объект звука
    StartTime = 0
}

-- Список моделей для танцев (Стандартные из HL2)
local DanceModels = {
    "models/kleiner.mdl",
    "models/gman.mdl",
    "models/alyx.mdl",
    "models/barney.mdl",
    "models/monk.mdl",
    "models/breen.mdl",
    "models/combine_soldier.mdl"
}

-- Функция остановки
local function StopParty()
    PartyData.Active = false
    
    -- Удаляем хуки и таймеры
    hook.Remove("PostDrawTranslucentRenderables", "SanyaPartyRender")
    hook.Remove("Think", "SanyaPartyLogic")
    
    -- Удаляем модели
    for _, mdl in pairs(PartyData.Models) do
        if IsValid(mdl) then mdl:Remove() end
    end
    PartyData.Models = {}

    -- Останавливаем музыку
    if PartyData.Music then
        PartyData.Music:Stop()
        PartyData.Music = nil
    end

    print("[SANYA PARTY] Вечеринка окончена.")
end

concommand.Add("sanya_stop", StopParty)

-- Функция запуска
concommand.Add("sanya_go", function()
    StopParty() -- Очистка перед запуском

    local ply = LocalPlayer()
    local trace = ply:GetEyeTrace()
    local targetEnt = trace.Entity
    
    -- Определяем цель и позицию
    PartyData.CenterPos = trace.HitPos
    local nameText = "САНЯ"

    if IsValid(targetEnt) and targetEnt:IsPlayer() then
        PartyData.Target = targetEnt
        PartyData.CenterPos = targetEnt:GetPos()
        nameText = string.upper(targetEnt:Nick())
    else
        -- Если смотрим не на игрока, просто поднимаем центр от пола
        PartyData.CenterPos = PartyData.CenterPos + Vector(0,0,10)
    end
    
    PartyData.Active = true
    PartyData.StartTime = CurTime()
    
    print("[SANYA PARTY] Запускаем Native Party для: " .. nameText)

    -- 1. МУЗЫКА (Используем CreateSound для возможности остановки)
    -- music/hl2_song29.mp3 - это "Vortal Combat", эпичный трек
    PartyData.Music = CreateSound(ply, "music/hl2_song29.mp3")
    PartyData.Music:SetSoundLevel(0) -- Чтобы играло прямо в уши (0 = везде слышно одинаково клиенту)
    PartyData.Music:Play()
    PartyData.Music:ChangeVolume(1, 0)

    -- 2. СОЗДАЕМ МОДЕЛИ ВОКРУГ
    local radius = 200
    local count = 8
    
    for i = 1, count do
        local angleRad = math.rad((i / count) * 360)
        local modelName = DanceModels[math.random(#DanceModels)]
        
        local cModel = ClientsideModel(modelName)
        if IsValid(cModel) then
            -- Ставим позицию
            local offset = Vector(math.cos(angleRad) * radius, math.sin(angleRad) * radius, 0)
            cModel:SetPos(PartyData.CenterPos + offset)
            
            -- Поворачиваем лицом к центру
            local ang = (PartyData.CenterPos - cModel:GetPos()):Angle()
            ang.p = 0
            ang.r = 0
            cModel:SetAngles(ang)
            
            -- Сохраняем начальные данные для анимации
            cModel.BasePos = offset
            cModel.OffsetAngle = (i / count) * 360
            
            table.insert(PartyData.Models, cModel)
        end
    end

    -- 3. ЛОГИКА (Взрывы, движения) - выполняется каждый кадр
    hook.Add("Think", "SanyaPartyLogic", function()
        if not PartyData.Active then return end
        
        local ct = CurTime()
        local center = PartyData.CenterPos
        
        -- Если цель - игрок, обновляем центр
        if IsValid(PartyData.Target) then
            center = PartyData.Target:GetPos()
        end

        -- Двигаем модели (танцы)
        for _, mdl in pairs(PartyData.Models) do
            if IsValid(mdl) then
                -- Вращение вокруг центра
                mdl.OffsetAngle = mdl.OffsetAngle + 2 -- Скорость вращения круга
                local rad = math.rad(mdl.OffsetAngle)
                
                local x = math.cos(rad) * radius
                local y = math.sin(rad) * radius
                -- Прыжки вверх-вниз (синусоида)
                local z = math.abs(math.sin(ct * 15)) * 30 
                
                mdl:SetPos(center + Vector(x, y, z))
                
                -- Вращение самой модели (вокруг своей оси)
                local ang = mdl:GetAngles()
                ang:RotateAroundAxis(Vector(0,0,1), 5)
                mdl:SetAngles(ang)
            end
        end

        -- Эффекты (Взрывы) - каждые 0.5 - 1 сек
        -- Используем math.fmod для тайминга без создания лишних таймеров
        if math.random() < 0.05 then -- 5% шанс каждый кадр (примерно несколько раз в секунду)
            local effectdata = EffectData()
            -- Случайная точка вокруг
            local rndPos = center + Vector(math.random(-300,300), math.random(-300,300), math.random(50, 400))
            effectdata:SetOrigin(rndPos)
            effectdata:SetScale(1)
            util.Effect("Explosion", effectdata) -- Стандартный взрыв HL2
            
            -- Тряска экрана
            util.ScreenShake(center, 5, 5, 0.5, 1000)
        end
        
        -- Искры из центра
        if math.random() < 0.1 then
            local ed = EffectData()
            ed:SetOrigin(center + Vector(0,0,100))
            ed:SetMagnitude(5)
            ed:SetScale(2)
            util.Effect("Sparks", ed)
        end
    end)

    -- 4. ОТРИСОВКА ТЕКСТА
    hook.Add("PostDrawTranslucentRenderables", "SanyaPartyRender", function()
        if not PartyData.Active then return end
        
        local center = PartyData.CenterPos
        if IsValid(PartyData.Target) then center = PartyData.Target:GetPos() end

        local textPos = center + Vector(0, 0, 130 + math.sin(CurTime() * 3) * 20)
        local angle = Angle(0, CurTime() * 100, 90) -- Быстрое вращение
        local scale = 0.15
        
        -- Генерируем цвет радуги
        local col = HSVToColor((CurTime() * 100) % 360, 1, 1)

        -- Рисуем с двух сторон
        for i = 0, 1 do
            if i == 1 then angle:RotateAroundAxis(angle:Right(), 180) end
            
            cam.Start3D2D(textPos, angle, scale)
                draw.SimpleText("С ДНЕМ", "SanyaNativeFont", 0, -100, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText("РОЖДЕНИЯ", "SanyaNativeFont", 0, 0, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
                draw.SimpleText(nameText .. "!", "SanyaNativeFont", 0, 100, Color(255,255,255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            cam.End3D2D()
        end
    end)

end)