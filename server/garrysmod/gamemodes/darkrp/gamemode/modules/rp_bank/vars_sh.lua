-- "gamemodes\\darkrp\\gamemode\\modules\\rp_bank\\vars_sh.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- сетевые переменные банка/адвоката (регистрируются и на сервере, и на клиенте)
nw.Register'InKPZ':Write(net.WriteBool):Read(net.ReadBool):SetPlayer()
nw.Register'LawyerFreed':Write(function(v) net.WriteUInt(v, 16) end):Read(function() return net.ReadUInt(16) end):SetLocalPlayer()
