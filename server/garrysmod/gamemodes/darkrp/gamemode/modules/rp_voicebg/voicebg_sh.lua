-- "gamemodes\\darkrp\\gamemode\\modules\\rp_voicebg\\voicebg_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- Голосовой фон: картинка с imgur на фоне плашки войс-чата (покупается за донат-валюту)
rp.voicebg = rp.voicebg or {}
local V = rp.voicebg

V.Price = 150 -- цена разблокировки в донат-валюте (IGS); смена ссылки потом бесплатна

-- приводит ссылку imgur к прямой ссылке на картинку или возвращает nil
function V.Normalize(url)
    url = string.Trim(tostring(url or ''))
    local id, ext = string.match(url, '^https?://i%.imgur%.com/(%w+)%.(%a+)$')
    if id then
        ext = string.lower(ext)
        if ext == 'jpeg' then ext = 'jpg' end
        if ext ~= 'png' and ext ~= 'jpg' then return nil end
        if #id < 5 or #id > 12 then return nil end
        return 'https://i.imgur.com/' .. id .. '.' .. ext
    end
    id = string.match(url, '^https?://imgur%.com/(%w+)$')
    if id and #id >= 5 and #id <= 12 then return 'https://i.imgur.com/' .. id .. '.png' end
    return nil
end
