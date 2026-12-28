


do 
    local hook_Add = hook.Add
    local math_Round = math.Round
    local scrw, scrh = ScrW()/1920, ScrH()/1080
    hook_Add('OnScreenSizeChanged','ENC:ScScreenScale',function()
        scrw, scrh = ScrW()/1920, ScrH()/1080
    end)

    function enc.h(px)
        return math_Round(px*scrh)
    end

    function enc.w(px)
        return math_Round(px*scrw)
    end
end

local box = draw.RoundedBox
local text = draw.SimpleText
local font = surface.CreateFont
local ui = vgui.Create
local setfont = surface.SetFont
local getsize = surface.GetTextSize

do
    font("enc.Title", {
        font = "Roboto Bold",
        size = enc.h(200),
        weight = 500,
        antialias = true,
        extended = true,
    })

    font("enc.MainText", {
        font = "Roboto Bold",
        size = enc.h(32),
        weight = 500,
        antialias = true,
        extended = true,
    })

    font("enc.MainInfo", {
        font = "Roboto Bold",
        size = enc.h(22),
        weight = 500,
        antialias = true,
        extended = true,
    })

    font("enc.But", {
        font = "Roboto Bold",
        size = enc.h(50),
        weight = 500,
        antialias = true,
        extended = true,
    })

    font("enc.Buts", {
        font = "Roboto Bold",
        size = enc.h(22),
        weight = 500,
        antialias = true,
        extended = true,
    })
end

local site = Material( "jaban/first.png", "smooth mips" )
local discord = Material( "jaban/second.png", "smooth mips" )
local vk = Material( "jaban/three.png", "smooth mips" )

local links = {
    {
        link = 'https://clck.ru/3F5cC8',
        material = site,
    },
    {
        link = 'https://discord.gg/2f55t2mRFE',
        material = discord,
    },
    {
        link = 'vk.com/gmjustrp',
        material = vk,
    },
}

local textovik = {
    ["jail"] = {
        ["sidit"] = "Вы были посажены в Jail!",
        ["name"] = "JAIL"
    },

    ["ban"] = {
        ["sidit"] = "Вы были забанены!",
        ["name"] = "BAN"
    }
}

local mainFrame
function enc.unbans()
    if IsValid(mainFrame) then mainFrame:Remove() end
    hook.Run("justrp_hud_init")
end

function enc.bans(jorb, pl, banner, bannersid, timeBan, reason)
    if IsValid(mainFrame) then mainFrame:Remove() end
    mainFrame = ui('EditablePanel')
    mainFrame:SetSize(enc.w(680),enc.h(800))
    mainFrame:Center()
    mainFrame:MakePopup()
    function mainFrame:Paint(w,h)
        box(0,0,0,w,h,enc.Colors.bg)
        text(textovik[jorb]["name"],'enc.Title',w/2,enc.h(321)/2,enc.Colors.w,1,1)
    end 

    do
        local mainText = ui('Panel',mainFrame)
        mainText:Dock(TOP)
        mainText:DockMargin(0,enc.h(321),0,0)
        mainText:SetTall(enc.h(70))
        function mainText:Paint(w,h)
            box(0,0,0,w,h,enc.Colors.fg)
            text(textovik[jorb]["sidit"],'enc.MainText',w/2,h/2,enc.Colors.w,1,1)
        end
    end

    -- мне похуй, Label для мудаков
    setfont('enc.MainInfo')
    do
        local mainInfo = ui('Panel',mainFrame)
        mainInfo:Dock(FILL)
        mainInfo:DockMargin(enc.w(20),enc.h(20),enc.w(20),0)
        mainInfo:SetTall(enc.h(156))
        function mainInfo:Paint(w,h)
            local namex = getsize(pl:Name())
            local adminx = getsize(banner)
            local timex = getsize(timeBan)

            text('Ник:','enc.MainInfo',0,0,enc.Colors.wa)
            local x = surface.GetTextSize('Ник:')
            text(pl:Name(),'enc.MainInfo',x+enc.w(6),0)

            text('SteamID:','enc.MainInfo',namex+enc.w(42),0,enc.Colors.wa)
            local x = surface.GetTextSize('SteamID:')
            text(pl:SteamID(),'enc.MainInfo',namex+enc.w(42)+x+enc.w(6),0)

            text('Администратор:','enc.MainInfo',0,enc.h(38),enc.Colors.wa)
            local x = surface.GetTextSize('Администратор:')
            text(banner,'enc.MainInfo',x+enc.w(6),enc.h(38))

            text('SteamID:','enc.MainInfo',adminx+x+enc.w(42),enc.h(38),enc.Colors.wa)
            local x1 = surface.GetTextSize('SteamID:')
            text(bannersid,'enc.MainInfo',adminx+enc.w(42)+x1+x+enc.w(6),enc.h(38))

            text('Причина:','enc.MainInfo',0,enc.h(76),enc.Colors.wa)
            local x = surface.GetTextSize('Причина:')
            text(reason,'enc.MainInfo',x+enc.w(6),enc.h(76))

            text('Вы будете освобождены:','enc.MainInfo',0,enc.h(114),enc.Colors.wa)
            local x = surface.GetTextSize('Вы будете освобождены:')
            text(timeBan,'enc.MainInfo',x+enc.w(6),enc.h(114))
        end
    end

    setfont('enc.Buts')
    do
        local frameButs = ui('Panel', mainFrame)
        frameButs:Dock(BOTTOM)
        frameButs:DockMargin(enc.w(21),0,enc.w(21),enc.h(113))
        frameButs:SetTall(enc.h(24))

        for k,v in ipairs(links) do
            local x = getsize(v.link)

            local buts = ui('Panel', frameButs)
            buts:Dock(LEFT)
            buts:DockMargin(0,0,enc.w(53),0)
            buts:SetWide(enc.w(30)+x)
            function buts:Paint(w,h)
                surface.SetMaterial( v.material )
                surface.SetDrawColor( 255, 255, 255 )
                surface.DrawTexturedRect( 0, 0, enc.w(25), enc.h(25) )

                text(v.link,'enc.Buts',enc.w(31),h/2,enc.Colors.w,0,1)
            end
        end

        local ban = ui('Panel',mainFrame)
        ban:SetSize(enc.w(680),enc.h(100))
        ban:SetPos(0,enc.h(700))
        function ban:Paint(w,h)
            box(0,0,0,w,h,enc.Colors.but)
            text('Блокировка','enc.But',w/2,h/2,enc.Colors.w,1,1)
        end
    end
end
    --local timedd = LocalPlayer():GetNetVar('jtime') - os.time()
net.Receive("OtecAndEncBans", function()
    local stat = net.ReadString()
    if stat == "ban" then
        timer.Simple(1, function() enc.bans(stat, LocalPlayer(), LocalPlayer():GetNetVar("BanAdmin"), LocalPlayer():GetNetVar("BanAdminSteamID"), os.date( "%d/%m/%Y | %H:%M", LocalPlayer():GetNWInt("BannedTime")), LocalPlayer():GetNetVar("BanReason")) end)
    elseif stat == "jail" then
        timer.Simple(1, function() enc.bans(stat, LocalPlayer(), LocalPlayer():GetNetVar("JailAdmin"), LocalPlayer():GetNetVar("JailAdminSteamID"), os.date('%M:%S', LocalPlayer():GetNetVar('jtime') - os.time()), LocalPlayer():GetNetVar("JailReason")) end)   
    elseif stat == "unban" then
        timer.Simple(1, enc.unbans)
    end
end)


-- enc.bans("ban", LocalPlayer(),'pidorsName',LocalPlayer():SteamID(),123,'reason')



