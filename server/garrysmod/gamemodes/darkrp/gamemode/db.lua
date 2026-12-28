



local ip = '127.0.0.1'
local user = 'justrp_db'
local pass = 'CHANGE_ME_DB_PASSWORD'
local tabl = 'justrp_db'

aashatss = mysql(ip, user, pass, tabl, 3306)
bonuses = mysql("127.0.0.1", "justrp_db", "CHANGE_ME_DB_PASSWORD", "justrp_db", 3306)
rp._Stats = mysql(ip, user, pass, tabl, 3306)
rp._Credits = mysql(ip, user, pass, tabl, 3306)



