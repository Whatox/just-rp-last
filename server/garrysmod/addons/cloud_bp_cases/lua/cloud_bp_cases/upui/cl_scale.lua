-- "addons\\cloud_bp_cases\\lua\\cloud_bp_cases\\upui\\cl_scale.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
local ratio, ratio2, mathRound = ScrW() / 1920, ScrH() / 1080, math.Round

hook.Add("OnScreenSizeChanged", "UPUI::ScreenScale", function() ratio, ratio2 = ScrW() / 1920, ScrH() / 1080 end)

function upui.ScaleW(px)
    return mathRound(px * ratio)
end

function upui.ScaleH(px)
    return mathRound(px * ratio2)
end

local SetFont, GetTextSize, Explode, scaleW = surface.SetFont, surface.GetTextSize, string.Explode, upui.ScaleW

local function WrapText(font, text, width)
	SetFont(font)

	local maxw = scaleW(width)
	local sw   = GetTextSize(' ')
	local ret, w, s = {}, 0, ''

	local lines = Explode('\n', text)
	for i = 1, #lines do
		local words = Explode(' ', lines[i], false)
		for i2 = 1, #words do
			local word = words[i2]
			if word ~= '' then
				local ww = GetTextSize(word)
				if w + ww >= maxw then
					ret[#ret + 1] = s
					w, s = ww + sw, word .. ' '
				else
					w = w + ww + sw
					s = s .. word .. ' '
				end
			end
		end
		ret[#ret + 1] = s
		w, s = 0, ''
	end

	if s ~= '' then ret[#ret + 1] = s end

	return ret
end

-- string.Wrap preserved from lib_plibv2 (do not overwrite chatbox wrap!)