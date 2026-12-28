-- "addons\\system_admin\\lua\\ba\\modules\\menu\\main_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher

local ceil = math.ceil
local function ss(x, y)
	return ceil((x or 0)*ScrW()/1920), ceil((y or 0)*ScrH()/1080)
end

ba.ui.NewMenuScreenScale = ss

-- ===== оформление админ-меню в стиле сервера (только внешний вид, логика не тронута) =====
ba.ui.AM = ba.ui.AM or {}
local AM = ba.ui.AM
AM.RNDX = include('autorun/client/rndx.lua')
AM.bg      = Color(20, 19, 20, 245)
AM.side    = Color(26, 25, 26, 255)
AM.card    = Color(33, 31, 32, 255)
AM.card2   = Color(42, 40, 41, 255)
AM.line    = Color(255, 255, 255, 16)
AM.accent  = Color(171, 43, 42)
AM.accentH = Color(205, 58, 56)
AM.dim     = Color(255, 255, 255, 120)
AM.white   = Color(255, 255, 255)
-- иконки команд (Flaticon, aab_flaticons.lua): {подстрока имени команды, иконка, цвет}; первое совпадение
local CMD_ICONS = {
	{'unban', 'key', Color(120, 210, 120)}, {'perma', 'gavel', Color(235, 70, 60)}, {'ban', 'gavel', Color(235, 70, 60)},
	{'kickbots', 'robot', Color(150, 170, 190)}, {'bots', 'robot', Color(150, 170, 190)}, {'kick', 'exit', Color(240, 130, 60)},
	{'unarrest', 'handcuffs', Color(90, 160, 255)}, {'arrest', 'handcuffs', Color(90, 160, 255)}, {'unwant', 'police', Color(90, 160, 255)},
	{'freeze', 'snow', Color(120, 210, 255)},
	{'mute', 'micslash', Color(240, 130, 60)}, {'pmtoggle', 'comment', Color(200, 200, 210)}, {'pmdaun', 'comment', Color(200, 200, 210)},
	{'health', 'heart', Color(235, 60, 70)}, {'heal', 'heart', Color(235, 60, 70)}, {'addhp', 'heart', Color(235, 60, 70)},
	{'armor', 'shield', Color(70, 130, 255)}, {'arm', 'shield', Color(70, 130, 255)},
	{'food', 'burger', Color(255, 150, 70)}, {'feed', 'burger', Color(255, 150, 70)},
	{'money', 'money', Color(110, 220, 90)}, {'balance', 'wallet', Color(110, 220, 90)},
	{'kill', 'skull', Color(220, 220, 220)}, {'burn', 'flame', Color(255, 120, 40)},
	{'strip', 'gun', Color(185, 160, 255)},
	{'spectate', 'eye', Color(255, 215, 90)}, {'vanish', 'eyecrossed', Color(170, 170, 190)}, {'invsee', 'eye', Color(255, 215, 90)},
	{'lookup', 'search', Color(255, 215, 90)}, {'who', 'search', Color(255, 215, 90)}, {'seen', 'search', Color(255, 215, 90)},
	{'near', 'marker', Color(255, 215, 90)}, {'cid', 'idbadge', Color(255, 215, 90)}, {'geoip', 'marker', Color(255, 215, 90)},
	{'setadminroom', 'city', Color(90, 190, 255)}, {'tele', 'marker', Color(80, 200, 220)}, {'goto', 'marker', Color(80, 200, 220)},
	{'return', 'refresh', Color(80, 200, 220)}, {'sit', 'marker', Color(80, 200, 220)}, {'spawn', 'refresh', Color(80, 200, 220)},
	{'go', 'marker', Color(80, 200, 220)}, {'speed', 'bolt', Color(255, 210, 60)},
	{'logs', 'list', Color(170, 180, 200)}, {'group', 'crown', Color(255, 190, 60)}, {'setid', 'idbadge', Color(255, 190, 60)}, {'staff', 'usergear', Color(255, 190, 60)},
	{'adminmode', 'usergear', Color(255, 190, 60)}, {'sg', 'crown', Color(255, 190, 60)},
	{'setjob', 'briefcase', Color(255, 170, 60)}, {'setmodel', 'user', Color(130, 220, 120)}, {'unown', 'key', Color(190, 135, 70)},
	{'log', 'list', Color(170, 180, 200)}, {'event', 'list', Color(170, 180, 200)}, {'punish', 'gavel', Color(235, 70, 60)},
	{'rating', 'star', Color(255, 200, 60)}, {'playtime', 'star', Color(255, 200, 60)},
	{'tellall', 'megaphone', Color(240, 120, 90)}, {'motd', 'newspaper', Color(90, 200, 255)},
	{'report', 'comment', Color(240, 120, 90)}, {'req', 'comment', Color(240, 120, 90)},
	{'deny', 'exit', Color(235, 70, 60)}, {'reload', 'refresh', Color(150, 170, 190)}, {'po', 'eye', Color(255, 215, 90)},
	{'ext', 'tools', Color(190, 135, 70)}, {'fs', 'bolt', Color(255, 210, 60)}, {'menu', 'list', Color(170, 180, 200)},
}
local iconCache = {}
function ba.ui.CommandIcon(name)
	local key = string.lower(tostring(name or '')):gsub('[%s_]', '')
	if iconCache[key] then return iconCache[key] end
	local res = {'terminal', Color(171, 43, 42)}
	for _, v in ipairs(CMD_ICONS) do
		if key:find(v[1], 1, true) then res = {v[2], v[3]} break end
	end
	iconCache[key] = res
	return res
end

function AM.Lerp(f, a, b) return Color(Lerp(f, a.r, b.r), Lerp(f, a.g, b.g), Lerp(f, a.b, b.b), Lerp(f, a.a or 255, b.a or 255)) end
function AM.Box(r, x, y, w, h, c) if AM.RNDX then AM.RNDX.Draw(r, x, y, w, h, c) else draw.RoundedBox(r, x, y, w, h, c) end end
function AM.Outline(r, x, y, w, h, c, t) if AM.RNDX then AM.RNDX.DrawOutlined(r, x, y, w, h, c, t or 1) end end
function AM.Hover(pnl, on, speed)
    pnl.amH = math.Clamp((pnl.amH or 0) + (on and 1 or -1) * FrameTime() * (speed or 8), 0, 1)
    return pnl.amH
end
local function createFonts()
	surface.CreateFont('ba_new_menu_font_title', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 31)),
		extended = true,
		weight = 700,
	})

	surface.CreateFont('ba_new_menu_font_label', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 18)),
		extended = true,
		weight = 400,
	})

	surface.CreateFont('ba_new_menu_font_player', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 16)),
		extended = true,
		weight = 600,
	})

	surface.CreateFont('ba_new_menu_font_combobox', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 20)),
		extended = true,
		weight = 500,
	})

	surface.CreateFont('ba_new_menu_font_desc', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 14)),
		extended = true,
		weight = 400,
	})

	surface.CreateFont('ba_new_menu_font_textinput', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 16)),
		extended = true,
		weight = 500,
	})

	surface.CreateFont('ba_new_menu_font_exec', {
		font = 'Gilroy-Medium',
		size = select(2, ss(nil, 18)),
		extended = true,
		weight = 500,
	})

    surface.CreateFont('ba_new_menu_font_exit', {
        font = 'Gilroy-Medium',
        size = select(2, ss(nil, 14)),
        extended = true,
        weight = 100,
    })
end

createFonts() 

local function changeSize(pnl)
	createFonts()

	local width, height = ss(1380, 867)
	pnl:SetSize(width, height)
	pnl:Center()
end

function ba.ui.OpenNewMenu()
    local panel = vgui.Create('ba_new_menu')
    changeSize(panel)

    panel.OnScreenSizeChanged = changeSize

    local lPly = LocalPlayer()

    panel.OnKeyCodeReleased = function(pnl, keyCode)
        if keyCode == KEY_ESCAPE then
            pnl:Remove()
            gui.HideGameUI()
            return true
        end 
    end

    panel:MakePopup()
end

--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher
