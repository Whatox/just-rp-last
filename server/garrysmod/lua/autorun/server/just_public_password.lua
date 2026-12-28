-- Password required only for connections coming through the public Moscow proxy (10.10.0.1)
if not SERVER then return end

local PUBLIC_PASSWORD = "CHANGE_ME_JOIN_PASSWORD"

hook.Add("CheckPassword", "Just_PublicIPPassword", function(steamID64, ipAddress, svPassword, clPassword, name)
    local ip = tostring(ipAddress or "")
    if string.StartWith(ip, "10.10.0.1:") or ip == "10.10.0.1" then
        if clPassword ~= PUBLIC_PASSWORD then
            return false, "Доступ по публичному IP защищён паролем. Введите в консоль: password <пароль>"
        end
    end
end)
