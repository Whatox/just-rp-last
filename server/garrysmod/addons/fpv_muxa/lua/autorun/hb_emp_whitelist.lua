--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/fpv_muxa/lua/autorun/hb_emp_whitelist.lua <
    > Callstack:  <
]]


if SERVER then
	AddCSLuaFile();
emp_whitelist = {"gmod_wire_pod",
	"gmod_wire_expression2",
	"gmod_wire_gate",
	"gmod_wire_value",
	"gmod_wire_button",
	"gmod_wire_dynamic_button",
	"gmod_button",
	"gmod_hoverball",
	"radio_music",
	"airraid_siren",
	"general_siren",
	"missile_detector",
	"nuclear_siren",
	"sent_tardis",
	"npc_rollermine",
	"npc_manhack",
	"npc_cscanner",
	"npc_turret_floor",
	"npc_clawscanner",
	"npc_helicopter",
	"npc_combinegunship",
	"scifi_siren"}
end

