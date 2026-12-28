-- "addons\\ui_hud\\lua\\autorun\\client\\cl_hud.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local ScrW = ScrW
local ScrH = ScrH
local mathRound = math.Round
local mathMin = math.min
local surfaceSetDrawColor = surface.SetDrawColor
local surfaceSetMaterial = surface.SetMaterial
local surfaceDrawTexturedRect = surface.DrawTexturedRect
local Color = Color
local Material = Material
local surfaceSetFont = surface.SetFont
local surfaceGetTextSize = surface.GetTextSize
local surfaceSetTextColor = surface.SetTextColor
local surfaceSetTextPos = surface.SetTextPos
local surfaceDrawText = surface.DrawText
local LocalPlayer = LocalPlayer
local Lerp = Lerp
local FrameTime = FrameTime
local drawSimpleText = draw.SimpleText
local playerGetCount = player.GetCount
local osTime = os.time
local osDate = os.date
local CurTime = CurTime
local stringFormattedTime = string.FormattedTime
local mathCeil = math.ceil
local table = table
local playerGetAll = player.GetAll
local ipairs = ipairs
local IsValid = IsValid
local cos = math.cos
local sin = math.sin
local min = math.min
local degToRad = math.rad
local surface_DrawPoly = surface.DrawPoly

local RNDX = include("autorun/client/rndx.lua")
local getavatar = include("autorun/client/avatarmat.lua")

local dMoney = 0
local tMoney = 0
local lMoney = 0

local function ScaleSize(size)
    local screenWidth, screenHeight = ScrW(), ScrH()
    return mathRound(size * mathMin(screenWidth, screenHeight) / 1080)
end

local function DrawTexture(x, y, width, height, material, color)
    surfaceSetDrawColor(color)
    surfaceSetMaterial(material)
    surfaceDrawTexturedRect(x, y, width, height)
end

local Colors = {
    white = Color(255, 255, 255),
    salary = Color(134, 205, 72),
    white_logo = Color(255, 255, 255, 100),
    back = Color(20, 20, 20, 153),
    back2 = Color(20, 20, 20, 200),
    back0 = Color(57, 57, 57, 100),
    jail = Color(255, 130, 39),
    logo = Color(255, 77, 119),
    red = Color(255, 97, 97, 255),
    outline = Color(69,69,69),
}

-- российский триколор
local Flag = {
    white = Color(240, 240, 240),
    blue = Color(30, 90, 210),
    red = Color(215, 45, 40),
}

local Materials = {
    wallet = Material("cloud/hud/wallet_cloud.png", "smooth mips"),
    license = Material("cloud/hud/license_cloud.png", "smooth mips"),
    wanted = Material("cloud/hud/wanted_cloud.png", "smooth mips"),
    logo = Material("cloud/hud/logo_cloud.png", "smooth mips"),
    rectpl = Material("cloud/hud/pl_rect.png", "smooth mips"),
    player = Material("cloud/hud/player_cloud.png", "smooth mips"),
    time = Material("cloud/hud/time_cloud.png", "smooth mips"),
    rectjob = Material("cloud/hud/rect_job.png", "smooth mips"),
    job = Material("cloud/hud/job_cloud.png", "smooth mips"),
    safe = Material("cloud/hud/safe_cloud.png", "smooth mips"),
    circle = Material("cloud/hud/_circle.png", "smooth mips"),
    outline = Material("cloud/hud/onyx_circle_outline_line_10.png", "smooth mips"),
    outline1 = Material("cloud/hud/onyx_circle_outline_line_6.png", "smooth mips"),
    hp = Material("cloud/hud/hp_cloud.png", "smooth mips"),
    armor = Material("cloud/hud/armor_cloud.png", "smooth mips"),
    food = Material("cloud/hud/food_cloud.png", "smooth mips"),
    rules = Material("cloud/hud/rules_cloud.png", "smooth mips"),
}

local function DrawRoundedBox(cornerRadius, x, y, w, h, color)
    RNDX.Draw(cornerRadius, x, y, w, h,  nil, RNDX.BLUR)
    RNDX.Draw(cornerRadius, x, y, w, h, eui.Color('000000', 55))
    --eui.DrawBlur(cornerRadius, x, y, w, h, nil, eui.Color('000000', 78))
end

local function DrawRoundedBoxO(cornerRadius, x, y, w, h, thickness)
    RNDX.DrawOutlined(cornerRadius, x, y, w, h, eui.Color('FFFFFF', 26), thickness)
end

local function uwalletanim()
    local player = LocalPlayer()
    if not IsValid(player) then return end

    local currentMoney = player:GetMoney()

    if currentMoney ~= lMoney then
        tMoney = currentMoney
        lMoney = currentMoney
    end

    local delta = math.abs(tMoney - dMoney)
    if delta > 0 then

        local speed = math.min(12, math.max(4, delta / 500))
        dMoney = Lerp(FrameTime() * speed, dMoney, tMoney)

        if delta < 1 then
            dMoney = tMoney
        end
    end
end

function draw.Circle(x, y, radius, seg)
    local cir = {}
    for i = 0, seg do
        local a = math.rad((i / seg) * -360)
        table.insert(cir, {x = x + math.sin(a) * radius, y = y + math.cos(a) * radius})
    end
    surface.DrawPoly(cir)
end

function draw.CircleArcRounded(x, y, radius, startAng, endAng, thickness)
    local step = 14
    local inner = radius - thickness / 2
    local outer = radius + thickness / 2

    draw.NoTexture()
    local poly = {} 

    for a = startAng, endAng, step do
        local a2 = min(a + step, endAng)

        local rad1, rad2 = degToRad(a), degToRad(a2)
        local cos1, sin1 = cos(rad1), sin(rad1)
        local cos2, sin2 = cos(rad2), sin(rad2)

        poly[1] = {x = x + cos1 * outer, y = y + sin1 * outer}
        poly[2] = {x = x + cos2 * outer, y = y + sin2 * outer}
        poly[3] = {x = x + cos2 * inner, y = y + sin2 * inner}
        poly[4] = {x = x + cos1 * inner, y = y + sin1 * inner}

        surface_DrawPoly(poly)
    end
end


local healthLerp = 100
local armorLerp = 100
local hungerLerp = 100

local function DrawCircularBar(x, y, value, maxValue, iconMat, iconColor, barColor)
    local radius = ScaleSize(30)
    local thickness = 5
    local frac = math.Clamp(value / maxValue, 0, 1)

    DrawTexture(x, y, ScaleSize(60), ScaleSize(60), Materials.circle, Colors.back2)
    DrawRoundedBox(ScaleSize(30), x + ScaleSize(1), y + ScaleSize(1), ScaleSize(58), ScaleSize(58), Colors.back2)

    surface.SetDrawColor(barColor)
    draw.CircleArcRounded(x + ScaleSize(30), y + ScaleSize(30), radius - thickness / 2, -90, -90 + (360 * frac), thickness)

    DrawTexture(x + ScaleSize(4), y + ScaleSize(4), ScaleSize(52), ScaleSize(52), Materials.circle, Colors.back0)
    DrawTexture(x + ScaleSize(4), y + ScaleSize(4), ScaleSize(52), ScaleSize(52), Materials.outline, Colors.outline)
    DrawTexture(x - ScaleSize(1), y - ScaleSize(1), ScaleSize(62), ScaleSize(62), Materials.outline1, Colors.outline)
    DrawTexture(x, y, ScaleSize(60), ScaleSize(60), iconMat, iconColor)
end

-- ===================== GloriousHUD (порт под наш режим) =====================
-- K — множитель размера карточки игрока и блока патронов
-- масштаб по высоте экрана (1080p = 1.1), чтобы худ одинаково выглядел на любом разрешении
local K = 1.1
local function P(v) return math.Round(v * K) end
local function hudFonts()
    K = math.Clamp(ScrH() / 1080, 0.6, 2) * 1.1
    surface.CreateFont('glorioushud.font.hud', {font = "Montserrat Medium", size = P(20), weight = 500, extended = true})
    surface.CreateFont('glorioushud.font.ammo', {font = "Montserrat Semibold", size = P(30), weight = 600, extended = true})
    surface.CreateFont('glorioushud.font.bar', {font = "Montserrat Semibold", size = P(15), weight = 600, extended = true})
end
hudFonts()
hook.Add('OnScreenSizeChanged', 'GloriousHUD.Fonts', hudFonts)

-- иконки GloriousHUD (если у клиента нет icons/*.png — берём наши cloud/hud)
local function ghMat(path, fallback)
    local m = Material(path, 'smooth')
    if m:IsError() then return fallback end
    return m
end
local GH = {
    case = ghMat('icons/briefcase.png', Materials.job),
    money = ghMat('icons/dollar-sign.png', Materials.wallet),
    license = ghMat('icons/file-text.png', Materials.license),
    heart = ghMat('icons/heart.png', Materials.hp),
    shield = ghMat('icons/shield.png', Materials.armor),
    food = ghMat('icons/humburger.png', Materials.food),
    gun = ghMat('icons/gun.png', Materials.job),
    bullet = ghMat('icons/bullet.png', Materials.job),
}

-- триколор сверху вниз: белая (голод) / синяя (броня) / красная (здоровье)
-- иконки окрашены в цвет своей полосы
local GHC = {
    background = Color(40, 40, 40, 170),
    shapes = Color(40, 40, 40, 255),
    food = Color(255, 255, 255, 230), foodbg = Color(255, 255, 255, 60),
    armor = Color(0, 57, 230, 230), armorbg = Color(0, 57, 230, 70),
    hp = Color(215, 20, 20, 230), hpbg = Color(215, 20, 20, 70),
    foodIcon = Color(255, 255, 255),
    armorIcon = Color(60, 120, 255),
    hpIcon = Color(235, 40, 40),
    icons = Color(255, 255, 255),
    text = Color(255, 255, 255),
    dim = Color(255, 255, 255, 140),
    nolicense = Color(60, 60, 60),
}

local ghHp, ghArmor, ghFood = 0, 0, 0
local ghAvatar

-- «след» урона: светлая часть полосы, которая догоняет значение с задержкой
local trail = {hp = {v = 0, hold = 0}, armor = {v = 0, hold = 0}}
local function trailStep(t, value)
    if value >= t.v then t.v = value t.hold = CurTime() + 0.45 return t.v end
    if CurTime() > t.hold then t.v = math.Approach(t.v, value, FrameTime() * math.max(40, (t.v - value) * 3)) end
    return t.v
end

-- плавное и одинаковое на любом FPS приближение к значению
local function smooth(cur, target)
    return math.Approach(cur, target, FrameTime() * math.max(60, math.abs(target - cur) * 6))
end

-- длинный текст обрезается многоточием, чтобы не вылезать за плашку
local function fitText(text, font, maxw)
    text = tostring(text or '')
    surface.SetFont(font)
    if surface.GetTextSize(text) <= maxw then return text end
    while #text > 1 and surface.GetTextSize(text .. '…') > maxw do
        text = text:gsub('[%z\1-\127\194-\244][\128-\191]*$', '')
    end
    return text .. '…'
end

local function ghIcon(mat, x, y, col)
    -- иконка может быть нарисованной функцией (например, еда — чтобы была чисто белой)
    if isfunction(mat) then return mat(x, y, P(24), col or GHC.icons) end
    surface.SetDrawColor(col or GHC.icons)
    surface.SetMaterial(mat)
    surface.DrawTexturedRect(x, y, P(24), P(24))
end

-- белая иконка еды (бургер): картинка из контента цветная и не перекрашивается
local function iconFood(x, y, sz, col)
    local function r(a, b, c, d, rad) draw.RoundedBox(math.max(math.Round(sz * rad), 0), x + a * sz, y + b * sz, c * sz, d * sz, col) end
    r(0.12, 0.16, 0.76, 0.26, 0.13) -- верхняя булка
    r(0.06, 0.46, 0.88, 0.10, 0.04) -- салат
    r(0.10, 0.60, 0.80, 0.12, 0.04) -- котлета
    r(0.14, 0.76, 0.72, 0.10, 0.05) -- нижняя булка
end
GH.food = iconFood

-- здоровье и броня — такие же плоские нарисованные иконки, в цвет своей полосы
local function polyCircle(cx, cy, r, seg)
    local t = {}
    for i = 0, seg - 1 do
        local a = i / seg * math.pi * 2
        t[#t + 1] = {x = cx + math.cos(a) * r, y = cy + math.sin(a) * r}
    end
    return t
end

local function iconHeart(x, y, sz, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    local r = sz * 0.235
    surface.DrawPoly(polyCircle(x + sz * 0.29, y + sz * 0.37, r, 20))
    surface.DrawPoly(polyCircle(x + sz * 0.71, y + sz * 0.37, r, 20))
    surface.DrawPoly({
        {x = x + sz * 0.06, y = y + sz * 0.44},
        {x = x + sz * 0.94, y = y + sz * 0.44},
        {x = x + sz * 0.50, y = y + sz * 0.92},
    })
end

local function iconShield(x, y, sz, col)
    draw.NoTexture()
    surface.SetDrawColor(col)
    surface.DrawPoly({
        {x = x + sz * 0.50, y = y + sz * 0.04},
        {x = x + sz * 0.90, y = y + sz * 0.18},
        {x = x + sz * 0.86, y = y + sz * 0.56},
        {x = x + sz * 0.50, y = y + sz * 0.96},
        {x = x + sz * 0.14, y = y + sz * 0.56},
        {x = x + sz * 0.10, y = y + sz * 0.18},
    })
    -- светлая левая половина — объём, как у иконки еды
    surface.SetDrawColor(255, 255, 255, 60 * (col.a / 255))
    surface.DrawPoly({
        {x = x + sz * 0.50, y = y + sz * 0.14},
        {x = x + sz * 0.50, y = y + sz * 0.84},
        {x = x + sz * 0.22, y = y + sz * 0.53},
        {x = x + sz * 0.19, y = y + sz * 0.25},
    })
end
GH.heart = iconHeart
GH.shield = iconShield

-- иконки Flaticon (aab_flaticons.lua); если набора нет — старая иконка
local function fi(name, fallback)
    return function(x, y, sz, col)
        if FlatIcons and FlatIcons.Draw(name, x, y, sz, col) then return end
        if isfunction(fallback) then return fallback(x, y, sz, col) end
        if fallback then
            surface.SetDrawColor(col or color_white)
            surface.SetMaterial(fallback)
            surface.DrawTexturedRect(x, y, sz, sz)
        end
    end
end
HUD_FlatIcon = fi
GH.case = fi('briefcase', GH.case)
GH.money = fi('wallet', GH.money)
GH.license = fi('idbadge', GH.license)
GH.heart = fi('heart', GH.heart)
GH.shield = fi('shield', GH.shield)
GH.food = fi('burger', GH.food)
-- у каждой иконки свой цвет
GHC.jobIcon = Color(255, 170, 60)
GHC.moneyIcon = Color(110, 220, 90)
GHC.licenseIcon = Color(255, 215, 90)
GHC.foodIcon = Color(255, 150, 70)
GHC.gunIcon = Color(185, 160, 255)
GHC.ammoIcon = Color(255, 200, 80)
GHC.toolsIcon = Color(190, 135, 70)

-- empty: подпись, когда значение на нуле (вся строка становится полупрозрачной)
local barShadow = Color(0, 0, 0, 170)
local trailCol = Color(255, 255, 255, 110)
-- counter: число поверх полосы (здоровье/броня); trailv: где сейчас «след» урона; pulse: мигание при низком значении
local function ghBar(x, y, value, maxv, col, bgcol, icon, iconcol, empty, counter, trailv, pulse)
    local a = value <= 0 and 0.3 or 1
    local function A(c) return a < 1 and ColorAlpha(c, c.a * a) or c end
    local bw = P(345)
    maxv = math.max(maxv, 1)
    draw.RoundedBox(0, x + P(5), y, P(30), P(30), A(GHC.shapes))
    draw.RoundedBox(0, x + P(40), y, P(355), P(30), A(GHC.shapes))
    local bg = bgcol
    if pulse then bg = ColorAlpha(bgcol, bgcol.a + 60 * (0.5 + 0.5 * math.sin(RealTime() * 7))) end
    draw.RoundedBox(P(5), x + P(45), y + P(5), bw, P(20), A(bg))
    local w = bw / maxv * math.Clamp(value, 0, maxv)
    if trailv and trailv > value then
        local tw = bw / maxv * math.Clamp(trailv, 0, maxv)
        if tw >= 1 then draw.RoundedBox(P(5), x + P(45), y + P(5), tw, P(20), trailCol) end
    end
    if w >= 1 then draw.RoundedBox(P(5), x + P(45), y + P(5), w, P(20), col) end
    local ic = iconcol or GHC.icons
    if pulse then ic = ColorAlpha(ic, 255 * (0.55 + 0.45 * math.sin(RealTime() * 7))) end
    ghIcon(icon, x + P(8), y + P(3), A(ic))
    local cx, cy = x + P(45) + bw / 2, y + P(15)
    if value <= 0 and empty then
        draw.SimpleText(empty, 'glorioushud.font.hud', cx, cy, Color(255, 255, 255, 130), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    elseif counter then
        draw.SimpleText(counter, 'glorioushud.font.bar', cx + 1, cy + 1, barShadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(counter, 'glorioushud.font.bar', cx, cy, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end
end

-- всплывающее «+5 000 ₽ / −1 200 ₽» при изменении денег
local moneyPop = {last = nil, delta = 0, until_ = 0}
local colPlus, colMinus = Color(110, 220, 90), Color(255, 95, 80)

function GloriousPlayerHUD(lp)
    local x, y = P(10), ScrH() - P(10) - P(180)

    local food = math.ceil(lp.HFMGetVar and lp:HFMGetVar('HFM_Hunger') or 100)
    local hp, ar = math.max(lp:Health(), 0), math.max(lp:Armor(), 0)
    local maxHp, maxAr = math.max(lp:GetMaxHealth(), 1), math.max(lp:GetMaxArmor(), 1)
    ghHp = smooth(ghHp, hp)
    ghArmor = smooth(ghArmor, ar)
    ghFood = smooth(ghFood, food)
    local hpTrail = trailStep(trail.hp, ghHp)
    local arTrail = trailStep(trail.armor, ghArmor)

    draw.RoundedBox(0, x, y, P(400), P(180), GHC.background)

    ghBar(x, y + P(75), ghFood, 100, GHC.food, GHC.foodbg, GH.food, GHC.foodIcon, 'Вы голодны', nil, nil, food > 0 and food <= 15)
    ghBar(x, y + P(110), ghArmor, maxAr, GHC.armor, GHC.armorbg, GH.shield, GHC.armorIcon, 'Нет брони', ar .. ' / ' .. maxAr, arTrail)
    ghBar(x, y + P(145), ghHp, maxHp, GHC.hp, GHC.hpbg, GH.heart, GHC.hpIcon, nil, hp .. ' / ' .. maxHp, hpTrail, hp > 0 and hp / maxHp <= 0.25)

    -- аватар
    draw.RoundedBox(0, x + P(5), y + P(5), P(65), P(65), GHC.shapes)
    if not IsValid(ghAvatar) then
        ghAvatar = vgui.Create('AvatarImage')
        ghAvatar:SetPlayer(lp, 128)
        ghAvatar:SetPaintedManually(true)
    end
    ghAvatar:SetSize(P(55), P(55))
    ghAvatar:SetPos(x + P(10), y + P(10))
    ghAvatar:PaintManual()

    -- профессия + лицензия
    draw.RoundedBox(0, x + P(75), y + P(5), P(30), P(30), GHC.shapes)
    draw.RoundedBox(0, x + P(110), y + P(5), P(285), P(30), GHC.shapes)
    local lic = lp:HasLicense()
    local jobW = P(285) - P(20) - (lic and P(30) or 0)
    draw.SimpleText(fitText(lp:GetJobName() or team.GetName(lp:Team()), 'glorioushud.font.hud', jobW), 'glorioushud.font.hud', x + P(120), y + P(20), GHC.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    ghIcon(GH.case, x + P(78), y + P(8), GHC.jobIcon)
    if lic then ghIcon(GH.license, x + P(370), y + P(8), GHC.licenseIcon) end

    -- деньги + зарплата (сумма плавно «досчитывается», изменение всплывает справа)
    draw.RoundedBox(0, x + P(75), y + P(40), P(30), P(30), GHC.shapes)
    draw.RoundedBox(0, x + P(110), y + P(40), P(285), P(30), GHC.shapes)
    local cur = math.floor(lp:GetMoney() or 0)
    if moneyPop.last and cur ~= moneyPop.last then
        moneyPop.delta = (moneyPop.until_ > CurTime() and moneyPop.delta or 0) + (cur - moneyPop.last)
        moneyPop.until_ = CurTime() + 2.5
    end
    moneyPop.last = cur
    local shown = math.abs(dMoney - cur) < 1 and cur or math.floor(dMoney)
    local money = rp.FormatMoney(shown) .. ' + ' .. rp.FormatMoney(lp:GetSalary() or 0)
    draw.SimpleText(fitText(money, 'glorioushud.font.hud', P(285) - P(20)), 'glorioushud.font.hud', x + P(120), y + P(55), GHC.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    ghIcon(GH.money, x + P(78), y + P(43), GHC.moneyIcon)
    local left = moneyPop.until_ - CurTime()
    if left > 0 and moneyPop.delta ~= 0 then
        local pa = math.Clamp(left / 0.6, 0, 1)
        local d = moneyPop.delta
        draw.SimpleText((d > 0 and '+' or '−') .. rp.FormatMoney(math.abs(d)), 'glorioushud.font.bar', x + P(388), y + P(55) - (1 - pa) * P(6),
            ColorAlpha(d > 0 and colPlus or colMinus, 255 * pa), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    return x + P(400), y, P(180)
end

-- нарисованные иконки (в контенте сервера нет png оружия/патронов)
local function poly(pts, x, y, sz)
    local t = {}
    for i, p in ipairs(pts) do t[i] = {x = x + p[1] * sz, y = y + p[2] * sz} end
    draw.NoTexture()
    surface.DrawPoly(t)
end

local function iconGun(x, y, sz, col)
    surface.SetDrawColor(col or color_white)
    poly({{0.06, 0.26}, {0.94, 0.26}, {0.94, 0.48}, {0.06, 0.48}}, x, y, sz)          -- затвор
    poly({{0.02, 0.31}, {0.06, 0.31}, {0.06, 0.43}, {0.02, 0.43}}, x, y, sz)          -- ствол
    poly({{0.58, 0.48}, {0.86, 0.48}, {0.94, 0.88}, {0.66, 0.88}}, x, y, sz)          -- рукоять
    poly({{0.44, 0.48}, {0.58, 0.48}, {0.58, 0.54}, {0.44, 0.62}}, x, y, sz)          -- скоба
end

local function iconAmmo(x, y, sz, col)
    surface.SetDrawColor(col or color_white)
    for _, ox in ipairs({0.14, 0.40, 0.66}) do
        poly({{ox, 0.42}, {ox + 0.10, 0.12}, {ox + 0.20, 0.42}}, x, y, sz)            -- пуля
        poly({{ox, 0.46}, {ox + 0.20, 0.46}, {ox + 0.20, 0.88}, {ox, 0.88}}, x, y, sz) -- гильза
    end
end

-- инструменты (молоток + ключ) для строки пропов
local function iconTools(x, y, sz, col)
    draw.NoTexture()
    surface.SetDrawColor(col or color_white)
    surface.DrawTexturedRectRotated(x + sz * 0.5, y + sz * 0.5, sz * 0.14, sz * 0.92, 45)   -- ручка ключа
    surface.DrawTexturedRectRotated(x + sz * 0.5, y + sz * 0.5, sz * 0.14, sz * 0.92, -45)  -- ручка молотка
    surface.DrawTexturedRectRotated(x + sz * 0.22, y + sz * 0.22, sz * 0.30, sz * 0.22, 45)  -- головка молотка
    draw.RoundedBox(math.Round(sz * 0.12), x + sz * 0.66, y + sz * 0.04, sz * 0.30, sz * 0.30, col or color_white) -- головка ключа
end

iconGun = fi('gun', iconGun)
iconAmmo = fi('bullet', iconAmmo)
iconTools = fi('tools', iconTools)

local propBarCol = Color(190, 135, 70, 230)
local propBarBg = Color(190, 135, 70, 60)
local PROP_TOOLS = {weapon_physgun = true, gmod_tool = true}

-- физган / тулган: вместо патронов — сколько пропов ещё можно поставить
local function propToolHUD(lp, weapon)
    local bw, bh = P(250), P(75)
    local wx, wy = ScrW() - P(10) - bw, ScrH() - P(10) - bh
    draw.RoundedBox(0, wx, wy, bw, bh, GHC.background)

    draw.RoundedBox(0, wx + P(5), wy + P(5), P(30), P(30), GHC.shapes)
    draw.RoundedBox(0, wx + P(40), wy + P(5), bw - P(45), P(30), GHC.shapes)
    draw.SimpleText(fitText(string.upper(weapon:GetPrintName()), 'glorioushud.font.hud', bw - P(45) - P(16)), 'glorioushud.font.hud', wx + P(48), wy + P(20), GHC.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    iconGun(wx + P(8), wy + P(8), P(24), GHC.gunIcon)

    draw.RoundedBox(0, wx + P(5), wy + P(40), P(30), P(30), GHC.shapes)
    draw.RoundedBox(0, wx + P(40), wy + P(40), bw - P(45), P(30), GHC.shapes)
    iconTools(wx + P(8), wy + P(43), P(24), GHC.toolsIcon)

    local used = lp:GetNWInt('rp_props_used', 0)
    local limit = math.max(lp:GetNWInt('rp_props_limit', 0), 0)
    local left = math.max(limit - used, 0)
    local bx, by, bbw, bbh = wx + P(45), wy + P(45), bw - P(55), P(20)
    draw.RoundedBox(P(5), bx, by, bbw, bbh, propBarBg)
    local frac = limit > 0 and left / limit or 0
    if frac > 0 then draw.RoundedBox(P(5), bx, by, math.max(bbw * frac, P(10)), bbh, left <= limit * 0.1 and Color(215, 45, 40, 230) or propBarCol) end
    local t = 'Пропы: ' .. used .. '/' .. limit
    draw.SimpleText(t, 'glorioushud.font.bar', bx + P(10) + 1, by + bbh / 2 + 1, barShadow, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText(t, 'glorioushud.font.bar', bx + P(10), by + bbh / 2, GHC.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    GloriousUI = GloriousUI or {}
    GloriousUI.WeaponTop = wy
end

-- худ транспорта (спидометр) — в cl_hud_vehicle.lua (GloriousVehicleHUD)

-- блок оружия + крупный счётчик патронов
function GloriousWeaponHUD(lp)
    if lp:InVehicle() then return end
    local weapon = lp:GetActiveWeapon()
    if IsValid(weapon) and PROP_TOOLS[weapon:GetClass()] then return propToolHUD(lp, weapon) end
    if not IsValid(weapon) or weapon:Clip1() < 0 then return end

    local bw, bh = P(250), P(75)
    local wx, wy = ScrW() - P(10) - bw, ScrH() - P(10) - bh
    draw.RoundedBox(0, wx, wy, bw, bh, GHC.background)

    draw.RoundedBox(0, wx + P(5), wy + P(5), P(30), P(30), GHC.shapes)
    draw.RoundedBox(0, wx + P(40), wy + P(5), bw - P(45), P(30), GHC.shapes)
    draw.SimpleText(fitText(weapon:GetPrintName(), 'glorioushud.font.hud', bw - P(45) - P(16)), 'glorioushud.font.hud', wx + P(48), wy + P(20), GHC.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    iconGun(wx + P(8), wy + P(8), P(24), GHC.gunIcon)

    draw.RoundedBox(0, wx + P(5), wy + P(40), P(30), P(30), GHC.shapes)
    draw.RoundedBox(0, wx + P(40), wy + P(40), bw - P(45), P(30), GHC.shapes)
    iconAmmo(wx + P(8), wy + P(43), P(24), GHC.ammoIcon)

    local clip = tostring(weapon:Clip1())
    surface.SetFont('glorioushud.font.ammo')
    local cw = surface.GetTextSize(clip)
    local cy = wy + P(55)
    local lowAmmo = weapon:GetMaxClip1() > 0 and weapon:Clip1() <= weapon:GetMaxClip1() * 0.25
    draw.SimpleText(clip, 'glorioushud.font.ammo', wx + P(48), cy, lowAmmo and Color(255, 84, 54) or GHC.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText('/ ' .. lp:GetAmmoCount(weapon:GetPrimaryAmmoType()), 'glorioushud.font.hud', wx + P(48) + cw + P(6), cy + P(2), GHC.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local sec = lp:GetAmmoCount(weapon:GetSecondaryAmmoType())
    local reserve = lp:GetAmmoCount(weapon:GetPrimaryAmmoType())
    if weapon:Clip1() == 0 then
        -- подсказка вместо пустого места: перезарядиться или патроны кончились
        local hint = reserve > 0 and '[R]' or 'пусто'
        local ha = 140 + 115 * (0.5 + 0.5 * math.sin(RealTime() * 6))
        draw.SimpleText(hint, 'glorioushud.font.bar', wx + bw - P(13), cy, Color(255, 84, 54, ha), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    elseif sec ~= 0 then
        draw.SimpleText(sec, 'glorioushud.font.hud', wx + bw - P(13), cy, GHC.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end
    GloriousUI = GloriousUI or {}
    GloriousUI.WeaponTop = wy
end
-- ============================================================================

local avatar, downloaded = ( Material("vgui/avatar_default") )

if cvar and cvar.Register then
    cvar.Register('hud_newyear_snow'):SetDefault(true, false):AddMetadata('Catagory', 'Худ'):AddMetadata('Menu', 'Новогодний снег на HUD')
end

local hudSnowFlakes = {}
for i = 1, 22 do
    hudSnowFlakes[i] = {
        rx = math.Rand(0.02, 0.98),
        y = math.Rand(-32, 18),
        r = math.Rand(1.4, 2.8),
        spd = math.Rand(14, 30),
        drift = math.Rand(-0.025, 0.025),
        a = math.Rand(130, 235),
    }
end

local function DrawNewYearHudSnow(hx, hy, hw, S)
    if cvar and cvar.GetValue and cvar.GetValue('hud_newyear_snow') == false then return end
    -- Мягкий снежный сугроб прямо поверх рамки HUD (HP / Броня / Еда / Профессия)
    local capH = math.max(S(6), 4)
    draw.RoundedBoxEx(math.max(S(5), 3), hx - 1, hy - capH + 2, hw + 2, capH + 2, Color(236, 246, 255, 240), true, true, false, false)
    -- Пушистые бугорки снега вдоль верхнего края
    local bumps = {0.06, 0.17, 0.30, 0.44, 0.58, 0.72, 0.84, 0.93}
    local sizes = {11, 14, 10, 15, 11, 14, 12, 9}
    for i, frac in ipairs(bumps) do
        local r = S(sizes[i])
        local bx = hx + hw * frac - r * 0.5
        local by = hy - capH - r * 0.28 + 3
        draw.RoundedBox(math.floor(r * 0.5), bx, by, r, math.max(S(8), 6), Color(245, 251, 255, 245))
    end
    -- Небольшие сосульки под сугробом
    local icicles = {0.11, 0.27, 0.49, 0.68, 0.87}
    for idx, frac in ipairs(icicles) do
        local ix = hx + hw * frac
        local ih = S(idx % 2 == 0 and 9 or 6)
        surface.SetDrawColor(210, 236, 255, 195)
        draw.NoTexture()
        surface.DrawPoly({
            { x = ix - S(3), y = hy + 1 },
            { x = ix + S(3), y = hy + 1 },
            { x = ix,        y = hy + ih },
        })
    end
    -- Лёгкие падающие снежинки над HUD
    local ft = FrameTime()
    for _, fl in ipairs(hudSnowFlakes) do
        fl.y = fl.y + fl.spd * ft
        fl.rx = fl.rx + fl.drift * ft
        if fl.y > S(24) then
            fl.y = -S(36)
            fl.rx = math.Rand(0.02, 0.98)
        end
        if fl.rx < 0.01 then fl.rx = 0.99 elseif fl.rx > 0.99 then fl.rx = 0.01 end
        local fx = hx + hw * fl.rx
        local fy = hy + fl.y
        draw.RoundedBox(fl.r, fx, fy, fl.r * 2, fl.r * 2, Color(240, 248, 255, fl.a))
    end
end

hook.Add("HUDPaint", "JustRP.HUD", function()
    local playerCount = #player.GetAll()
    local player = LocalPlayer()
    local screenWidth, screenHeight = ScrW(), ScrH()
    local baseX, baseY = ScaleSize(27), screenHeight - ScaleSize(87)
    if not player:Alive() then return end
    if IsValid(accs) then return end

    if not downloaded then
		downloaded = true
		getavatar(player:SteamID64(), function(mat)
			avatar = mat
		end)
	end

    local maxHealth = math.max(player:GetMaxHealth(), 1)
    local maxArmor = math.max(player:GetMaxArmor(), 1)
    local maxHunger = 100

    healthLerp = Lerp(FrameTime() * 5, healthLerp, math.Clamp(player:Health(), 0, maxHealth))
    armorLerp = Lerp(FrameTime() * 5, armorLerp, math.Clamp(player:Armor(), 0, maxArmor))
    hungerLerp = Lerp(FrameTime() * 5, hungerLerp, math.Clamp(player.HFMGetVar and player:HFMGetVar('HFM_Hunger') or 100, 0, maxHunger))

    uwalletanim()
    local G = GloriousUI
    if not G then GloriousWeaponHUD(player) return end

    local S = G.S
    local SL, IC, pad = S(42), S(34), S(5) -- слот, иконка, отступ

    -- ===== карточка игрока =====
    local ghRight, ghTop, ghH = GloriousPlayerHUD(player)
    G._hudBounds = { x = S(10), y = ghTop, w = ghRight - S(10), h = ghH }
    DrawNewYearHudSnow(S(10), ghTop, ghRight - S(10), S)
    local nextelement = ghRight + S(10)

    if player:IsWanted() then
        G.Row(nextelement, ghTop + ghH - S(40), (FlatIcons and FlatIcons.Mat('police')) or Materials.wanted, "В розыске!", G.col.red, G.col.red)
    end

    -- ===== безопасная зона (как было) =====
    if player:InSpawn() then
        DrawRoundedBox(ScaleSize(6), ScaleSize(27), ScaleSize(41), ScaleSize(200), ScaleSize(60), Colors.back2)
        drawSimpleText("Безопасная зона", "hFontSal", ScaleSize(83), ScaleSize(71), Colors.white, 0, 1)
        DrawTexture(ScaleSize(30), ScaleSize(44), ScaleSize(52), ScaleSize(52), Materials.safe, Colors.white)
    end

    -- ===== комендантский час / мятеж (сверху по центру, крупно) =====
    local topY = S(10)
    local function alert(title, sub, mat)
        surface.SetFont(G.fontTop)
        local w1 = surface.GetTextSize(title)
        surface.SetFont(G.fontMid)
        local w2 = surface.GetTextSize(sub)
        local rowH = S(34)
        local w = math.max(SL + pad * 3 + w1 + S(24), w2 + S(36), S(340))
        local x = screenWidth / 2 - w / 2
        local h = pad + SL + pad + rowH + pad
        G.Box(x, topY, w, h)
        G.BigSlot(x + pad, topY + pad, SL, IC, mat, G.col.red, '!')
        G.Shape(x + pad * 2 + SL, topY + pad, w - SL - pad * 3, SL)
        draw.SimpleText(title, G.fontTop, x + pad * 2 + SL + S(12), topY + pad + SL / 2, G.col.red, 0, 1)
        G.Shape(x + pad, topY + pad * 2 + SL, w - pad * 2, rowH)
        draw.SimpleText(sub, G.fontMid, x + pad + S(12), topY + pad * 2 + SL + rowH / 2, G.col.text, 0, 1)
        -- красная полоса снизу
        draw.RoundedBox(0, x, topY + h - S(3), w, math.max(S(3), 2), G.col.red)
        topY = topY + h + S(10)
    end

    if nw.GetGlobal('lockdown') then
        alert("Комендантский час", "Причина: " .. tostring(nw.GetGlobal('lockdown_reason') or '-'), Materials.rules)
    end
    if nw.GetGlobal("rebellion") then
        alert("Идёт мятеж", "Военные недовольны властью", Materials.wanted)
    end
    G.TopOffset = topY + S(5)

    GloriousWeaponHUD(player)
    if GloriousVehicleHUD then GloriousVehicleHUD(player) end
end)

local HiddenHUDElements = {
    ["CHudAmmo"] = true,
    ["CHudHealth"] = true,
    ["CHudBattery"] = true,
    ["CHudSuitPower"] = true,
    ["CHudSecondaryAmmo"] = true
}

hook.Add("HUDShouldDraw", "JustRP.HUD-Hide", function(elementName)
    if HiddenHUDElements[elementName] then return false end
end)

hook.Add("HUDDrawTargetID", "JustRP.HUD-TID", function() return false end)
