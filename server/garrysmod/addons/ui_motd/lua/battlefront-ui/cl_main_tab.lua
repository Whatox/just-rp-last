--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/ui_motd/lua/battlefront-ui/cl_main_tab.lua <
    > Callstack: addons/ui_motd/lua/autorun/battlefront-ui.lua:25
addons/ui_motd/lua/autorun/battlefront-ui.lua:37 <
]]

-- Вкладка «ГЛАВНАЯ»: размытая панель с вкладками «Обзор», «Онлайн», «Соц. сети», «Правила».
-- Ссылки и правила меняются здесь, в bfUI.mainInfo.
bfUI = bfUI or {}

bfUI.mainInfo = {
    welcome = 'Добро пожаловать в Мухосранск! Выберите профессию в F4, зарабатывайте, стройте бизнес и не нарушайте правила. Удачной игры!',

    -- пустой url — кнопка показывается как «Скоро»
    socials = {
        { name = 'Discord',   desc = 'Новости, жалобы, общение',      url = 'https://discord.gg/648ZUgd5BV', col = Color( 88, 101, 242 ) },
        { name = 'ВКонтакте', desc = 'Группа сервера',                url = 'https://vk.com/muxosranskrp',  col = Color( 0, 119, 255 ) },
        { name = 'Telegram',  desc = 'Канал сервера',                 url = 'https://t.me/just_roleplay', col = Color( 38, 165, 228 ) },
    },

    rules = {
        { 'Общие', {
            'Уважайте игроков и администрацию: оскорбления, угрозы и дискриминация запрещены.',
            'Запрещены читы, макросы, баги и любые сторонние программы, дающие преимущество.',
            'Запрещены реклама других проектов и обман игроков на реальные деньги.',
            'Решение администрации окончательно. Спорные ситуации — через жалобу в Discord.',
        } },
        { 'Ролевая игра', {
            'RDM — убийство без ролевой причины — запрещено.',
            'NLR — после смерти нельзя возвращаться на место гибели 3 минуты и мстить.',
            'Метагейминг (использование информации не из игры) запрещён.',
            'Играйте по своей профессии: госслужащие не помогают криминалу, криминал не работает на власть.',
            'Нельзя убегать от ролевой ситуации через выход с сервера, смену профессии или /kill.',
        } },
        { 'Криминал и ограбления', {
            'Ограбления — только по механикам сервера (ювелирный, банк, гос. склад) и при нужном составе.',
            'Заложников можно брать только во время ограбления. Убивать заложника без причины нельзя.',
            'Во время ограбления грабители и полиция действуют в пределах здания и подходов к нему.',
        } },
        { 'Строительство', {
            'Пропкил, проп-блок дорог и спавнов, ловушки и проп-спам запрещены.',
            'Базы должны иметь вход; запрещены «невидимые» и непроходимые конструкции.',
        } },
    },
}

local blurMat = Material( 'pp/blurscreen' )
local function drawBlur( pnl, w, h )
    local x, y = pnl:LocalToScreen( 0, 0 )
    surface.SetMaterial( blurMat )
    surface.SetDrawColor( 255, 255, 255, 255 )
    for i = 1, 3 do
        blurMat:SetFloat( '$blur', i * 2 )
        blurMat:Recompute()
        render.UpdateScreenEffectTexture()
        surface.DrawTexturedRect( -x, -y, ScrW(), ScrH() )
    end
    draw.RoundedBox( 0, 0, 0, w, h, Color( 10, 10, 10, 175 ) )
    surface.SetDrawColor( 255, 255, 255, 35 )
    surface.DrawOutlinedRect( 0, 0, w, h )
end

local function pCol() return bfUI.getClientData( 'main_color', color_white ) end
-- всё в белом, как кнопки сверху (ГЛАВНАЯ / НА СЕРВЕРЕ / КОНТЕНТ)
local function sCol() return Color( 255, 255, 255 ) end
local function idleCol() local c = pCol() return Color( math.max( c.r - 55, 0 ), math.max( c.g - 55, 0 ), math.max( c.b - 55, 0 ) ) end
local dim = Color( 255, 255, 255, 140 )

-- рамка 2px как у bfUIButton
local function frame( x, y, w, h, col )
    surface.SetDrawColor( col )
    surface.DrawRect( x, y, w, 2 )
    surface.DrawRect( x, y + h - 2, w, 2 )
    surface.DrawRect( x, y, 2, h )
    surface.DrawRect( x + w - 2, y, 2, h )
end

-- текст с размытым свечением, как у кнопок сверху
local function gtext( t, big, x, y, col, ax, ay )
    local f = big and 'bfUIMediumLarge-Secondary' or 'bfUIMedium-Secondary'
    local c = Color( col.r, col.g, col.b, 150 )
    draw.SimpleText( t, f, x, y, c, ax, ay )
    draw.SimpleText( t, f .. '-Blurred', x, y, c, ax, ay )
end

local function fmtTime( pl )
    if ba and ba.str and ba.str.FormatTime and pl.GetPlayTime then
        local ok, t = pcall( function() return ba.str.FormatTime( pl:GetPlayTime() ) end )
        if ok and t then return t end
    end
    return string.NiceTime( math.floor( CurTime() ) )
end

local function jobOf( pl )
    local name = pl.GetJobName and pl:GetJobName() or nil
    return ( name and name ~= '' ) and name or team.GetName( pl:Team() )
end

-- ===== вкладки =====
local tabs = {}

tabs[ #tabs + 1 ] = { name = 'ОБЗОР', build = function( p )
    local cards = p:Add( 'Panel' )
    cards:Dock( TOP )
    cards:SetTall( 120 )
    cards.Paint = function( _, w, h )
        local list = {
            { 'ОНЛАЙН',  player.GetCount() .. ' / ' .. game.MaxPlayers() },
            { 'КАРТА',   game.GetMap() },
            { 'ВЫ ИГРАЕТЕ', fmtTime( LocalPlayer() ) },
        }
        local gap = 12
        local cw = ( w - gap * ( #list - 1 ) ) / #list
        for i, c in ipairs( list ) do
            local x = ( i - 1 ) * ( cw + gap )
            draw.RoundedBox( 0, x, 0, cw, h, Color( 255, 255, 255, 8 ) )
            frame( x, 0, cw, h, idleCol() )
            gtext( c[ 1 ], false, x + 20, 30, idleCol(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            gtext( c[ 2 ], true, x + 20, 76, pCol(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
        end
    end

    local name = p:Add( 'DLabel' )
    name:Dock( TOP )
    name:DockMargin( 0, 24, 0, 0 )
    name:SetFont( 'bfUILarge-Secondary' )
    name:SetText( GetHostName() )
    name:SetTextColor( pCol() )
    name:SizeToContents()

    local txt = p:Add( 'DLabel' )
    txt:Dock( TOP )
    txt:DockMargin( 0, 10, 0, 0 )
    txt:SetFont( 'bfUIMedium-Secondary' )
    txt:SetTextColor( dim )
    txt:SetWrap( true )
    txt:SetAutoStretchVertical( true )
    txt:SetText( bfUI.mainInfo.welcome )

    local hint = p:Add( 'DLabel' )
    hint:Dock( TOP )
    hint:DockMargin( 0, 18, 0, 0 )
    hint:SetFont( 'bfUISmall-Secondary' )
    hint:SetTextColor( dim )
    hint:SetWrap( true )
    hint:SetAutoStretchVertical( true )
    hint:SetText( 'F1 — это меню   ·   F4 — профессии и магазин   ·   C — меню действий   ·   ALT — информация о городе   ·   TAB — список игроков' )
end }

tabs[ #tabs + 1 ] = { name = 'ОНЛАЙН', build = function( p )
    local head = p:Add( 'DLabel' )
    head:Dock( TOP )
    head:SetFont( 'bfUILarge-Secondary' )
    head:SetTextColor( pCol() )
    head:SetText( 'Игроков на сервере: ' .. player.GetCount() .. ' / ' .. game.MaxPlayers() )
    head:SizeToContents()

    local scroll = p:Add( 'DScrollPanel' )
    scroll:Dock( FILL )
    scroll:DockMargin( 0, 12, 0, 0 )
    scroll:GetVBar():SetWide( 4 )
    scroll:GetVBar().Paint = function() end
    scroll:GetVBar().btnUp.Paint = function() end
    scroll:GetVBar().btnDown.Paint = function() end
    scroll:GetVBar().btnGrip.Paint = function( _, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color( 255, 255, 255, 60 ) ) end

    local players = player.GetAll()
    table.sort( players, function( a, b )
        if a:Team() ~= b:Team() then return a:Team() < b:Team() end
        return a:Nick() < b:Nick()
    end )
    for _, pl in ipairs( players ) do
        local row = scroll:Add( 'Panel' )
        row:Dock( TOP )
        row:DockMargin( 0, 0, 8, 4 )
        row:SetTall( 44 )
        row.Paint = function( _, w, h )
            if not IsValid( pl ) then return end
            draw.RoundedBox( 0, 0, 0, w, h, Color( 255, 255, 255, 10 ) )
            surface.SetDrawColor( team.GetColor( pl:Team() ) )
            surface.DrawRect( 0, 0, 3, h )
            draw.SimpleText( pl:Nick(), 'bfUIMedium-Secondary', 60, h / 2, pCol(), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText( jobOf( pl ), 'bfUIMedium-Secondary', w * 0.55, h / 2, team.GetColor( pl:Team() ), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText( pl:Ping() .. ' ms', 'bfUISmall-Secondary', w - 14, h / 2, dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        end
        local av = row:Add( 'AvatarImage' )
        av:SetPos( 14, 6 )
        av:SetSize( 32, 32 )
        av:SetPlayer( pl, 32 )
    end
end }

tabs[ #tabs + 1 ] = { name = 'СОЦ. СЕТИ', build = function( p )
    local head = p:Add( 'DLabel' )
    head:Dock( TOP )
    head:SetFont( 'bfUILarge-Secondary' )
    head:SetTextColor( pCol() )
    head:SetText( 'Мы в социальных сетях' )
    head:SizeToContents()

    for _, s in ipairs( bfUI.mainInfo.socials ) do
        local has = s.url and s.url ~= ''
        local b = p:Add( 'DButton' )
        b:Dock( TOP )
        b:DockMargin( 0, 12, 0, 0 )
        b:SetTall( 72 )
        b:SetText( '' )
        b.Paint = function( self, w, h )
            local hov = has and self:IsHovered()
            local col = hov and Color( 255, 255, 255 ) or idleCol()
            draw.RoundedBox( 0, 0, 0, w, h, Color( 255, 255, 255, hov and 16 or 8 ) )
            frame( 0, 0, w, h, col )
            gtext( s.name, true, 24, h / 2 - 12, has and col or dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            draw.SimpleText( has and ( s.desc .. '  ·  ' .. s.url ) or ( s.desc .. '  ·  скоро' ), 'bfUISmall-Secondary', 24, h / 2 + 16, dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER )
            gtext( has and 'ОТКРЫТЬ' or 'СКОРО', false, w - 24, h / 2, has and col or dim, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER )
        end
        b.DoClick = function()
            if not has then return end
            SetClipboardText( s.url )
            gui.OpenURL( s.url )
            surface.PlaySound( 'ui/buttonclickrelease.wav' )
        end
    end
end }

tabs[ #tabs + 1 ] = { name = 'ПРАВИЛА', build = function( p )
    local scroll = p:Add( 'DScrollPanel' )
    scroll:Dock( FILL )
    scroll:GetVBar():SetWide( 4 )
    scroll:GetVBar().Paint = function() end
    scroll:GetVBar().btnUp.Paint = function() end
    scroll:GetVBar().btnDown.Paint = function() end
    scroll:GetVBar().btnGrip.Paint = function( _, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color( 255, 255, 255, 60 ) ) end

    for _, sec in ipairs( bfUI.mainInfo.rules ) do
        local h = scroll:Add( 'DLabel' )
        h:Dock( TOP )
        h:DockMargin( 0, 8, 8, 6 )
        h:SetFont( 'bfUILarge-Secondary' )
        h:SetTextColor( sCol() )
        h:SetText( sec[ 1 ] )
        h:SizeToContents()
        for i, line in ipairs( sec[ 2 ] ) do
            local l = scroll:Add( 'DLabel' )
            l:Dock( TOP )
            l:DockMargin( 12, 0, 8, 6 )
            l:SetFont( 'bfUIMedium-Secondary' )
            l:SetTextColor( pCol() )
            l:SetWrap( true )
            l:SetAutoStretchVertical( true )
            l:SetText( i .. '. ' .. line )
        end
    end
end }

-- ===== сборка вкладки =====
function bfUI.buildMain( panel )
    local root = panel:Add( 'Panel' )
    root:Dock( FILL )
    root:DockMargin( 4, 0, 0, 0 )
    root.Paint = drawBlur

    local side = root:Add( 'Panel' )
    side:Dock( LEFT )
    side:SetWide( 220 )
    side:DockPadding( 12, 16, 12, 16 )
    side.Paint = function( _, w, h )
        surface.SetDrawColor( 255, 255, 255, 25 )
        surface.DrawRect( w - 1, 12, 1, h - 24 )
    end

    local content = root:Add( 'Panel' )
    content:Dock( FILL )
    content:DockPadding( 28, 24, 28, 24 )

    local buttons = {}
    local function open( i )
        content:Clear()
        for j, b in ipairs( buttons ) do b.active = ( j == i ) end
        tabs[ i ].build( content )
        content:SetAlpha( 0 )
        content:AlphaTo( 255, 0.2, 0 )
    end

    for i, t in ipairs( tabs ) do
        local b = side:Add( 'DButton' )
        b:Dock( TOP )
        b:DockMargin( 0, 0, 0, 6 )
        b:SetTall( 44 )
        b:SetText( '' )
        b.Paint = function( self, w, h )
            local col = self.active and pCol() or ( self:IsHovered() and Color( 255, 255, 255 ) or idleCol() )
            frame( 0, 0, w, h, col )
            gtext( t.name, false, w / 2, h / 2, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER )
        end
        b.DoClick = function()
            if b.active then return end
            surface.PlaySound( 'ui/buttonclickrelease.wav' )
            open( i )
        end
        buttons[ i ] = b
    end

    open( 1 )
end

