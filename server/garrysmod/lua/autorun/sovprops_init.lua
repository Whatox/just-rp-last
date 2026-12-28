--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: lua/autorun/sovprops_init.lua <
    > Callstack:  <
]]

local cvar = CreateConVar("sovprops_hide", -1, {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Show Soviet Furniture Props in the spawnmenu")

if SERVER then

	if (cvar:GetInt() == -1) then -- Default convars don't seem to be sent to clients
		cvar:SetInt(0)
	end

else

	local models = {
		["Items"] = {
			"models/props_se/cheekee_breekee_1.mdl",
			"models/props_se/cheekee_breekee_2.mdl",
			"models/props_se/propper/garage/oil_lamp.mdl",
			"models/prop_food_kitchen_dining/stakan.mdl",
			"models/prop_food_kitchen_dining/stakan_holder.mdl",
			"models/props_se/globe.mdl",
			"models/props_se/filebox_1980.mdl",
			"models/props_se/filebox_1980_closed.mdl",
			"models/props_se/filebox_lid_1980.mdl",
			"models/props_se/junk_desk_deco_casket1.mdl",
			"models/props_se/junk_desk_deco_casket2.mdl",
			"models/props_se/junk_desk_deco_hourglass.mdl",
			"models/props_se/kitchen_knife.mdl",
			"models/props_se/kitchen_sovok_knife_board_1.mdl",
			"models/props_se/kitchen_sovok_knife_board_2.mdl",
			"models/props_se/kitchen_sovok_knife_board_3.mdl",
			"models/props_se/kitchen_sovok_spoon_1.mdl",
			"models/props_se/kitchen_sovok_spoon_2.mdl",
			"models/props_se/kitchen_sovok_spoon_3.mdl",
			"models/props_se/kitchen_sovok_spoon_4.mdl",
			"models/props_se/mbs9.mdl",
			"models/props_se/metal_paintcan001a.mdl",
			"models/props_se/metaldish.mdl",
			"models/props_se/metalpot001a.mdl",
			"models/props_se/moonshine_pack_yeast.mdl",
			"models/props_se/office_foldier.mdl",
			"models/props_se/office_foldier_big_a.mdl",
			"models/props_se/office_foldier_big_b.mdl",
			"models/props_se/plasticbottle01.mdl",
			"models/props_se/plasticbottle02.mdl",
			"models/props_se/plasticbottle03.mdl",
			"models/props_se/plasticbottle04.mdl",
			"models/props_se/toy_doll_sovok.mdl",
			"models/props_se/toy_truck.mdl",
			"models/props_se/junk/coffepot.mdl",
			"models/props_se/junk/iron.mdl",
			"models/props_se/lab/mbs9.mdl",
			"models/props_se/storage/book_1.mdl",
			"models/props_se/storage/book_2.mdl",
			"models/props_se/storage/cardboard_box01.mdl",
			"models/props_se/storage/cardboard_box02.mdl",
			"models/props_se/storage/cardboard_box03.mdl",
			"models/props_se/storage/doc_box.mdl",
			"models/props_se/storage/dock_folder.mdl",
			"models/props_se/storage/jar01a.mdl",
			"models/props_se/storage/jar01b.mdl",
			"models/props_se/storage/jar02a.mdl",
			"models/props_se/storage/jar02b.mdl",
			"models/props_se/storage/junk_box_1_static.mdl",
			"models/props_se/storage/paintbucket01.mdl",
			"models/props_se/workshop/calipers.mdl",
			"models/props_se/workshop/ducttape01.mdl",
			"models/props_se/workshop/file.mdl",
			"models/props_se/workshop/hammer01.mdl",
			"models/props_se/workshop/hardwarebina.mdl",
			"models/props_se/workshop/hardwarebinb.mdl",
			"models/props_se/workshop/monkeywrench01.mdl",
			"models/props_se/workshop/nipper01.mdl",
			"models/props_se/workshop/saw_metal.mdl",
			"models/props_se/workshop/saw_wood.mdl",
			"models/props_se/workshop/screwdriver01.mdl",
			"models/props_se/workshop/vise.mdl",
			"models/props_se/workshop/wrenchcrescent01.mdl",
			"models/props_se/workshop/wrenchgripper01.mdl",
			"models/props_power_comp_electro/vhs_box_1.mdl",
			"models/props_power_comp_electro/vhs_box_2.mdl",
			"models/props_power_comp_electro/vhs_box_3.mdl",
			"models/props_power_comp_electro/vhs_single.mdl",
			"models/props_power_comp_electro/vinyl_disc.mdl",
			"models/props_power_comp_electro/vinyl_disc_cover.mdl",
			"models/props_se/book_set_01.mdl",
			"models/props_se/book_set_02.mdl",
			"models/props_se/book_set_03.mdl",
			"models/props_se/junk_storage_sovok_servant_1.mdl",
			"models/props_se/junk_storage_sovok_servant_2.mdl",
			"models/props_se/junk_storage_sovok_servant_3.mdl",
			"models/props_se/junk_storage_sovok_servant_4.mdl",
			"models/props_se/junk_storage_sovok_servant_5.mdl",
			"models/props_se/junk_storage_sovok_servant_6.mdl",
			"models/props_se/junk_storage_sovok_servant_7.mdl",
			"models/props_se/tea_bowl_cup.mdl",
			"models/props_se/citizen_tech/cup.mdl",
			"models/props_se/citizen_tech/dish.mdl",
			"models/props_se/junk/bottle_1.mdl",
			"models/props_se/junk/bottle_2.mdl",
			"models/props_se/junk/bottle_3.mdl",
			"models/props_se/junk/bottle_4.mdl",
			"models/props_se/junk/metal_case_static.mdl",
			"models/props_se/junk/paint_roll.mdl",
			"models/props_se/propper/metal_cup_mug.mdl",
			"models/props_se/storage/junk_electro_8.mdl",
			"models/props_se/storage/junk_electro_2.mdl",
			},
		["Cabinets & Shelfs"] = {
			"models/props_se/propper/sovok_lockers_base.mdl",
			"models/props_se/propper/sovok_lockers_door_l.mdl",
			"models/props_se/propper/sovok_lockers_door_r.mdl",
			"models/props_se/propper/sovok_lockers_set_1.mdl",
			"models/props_se/propper/sovok_lockers_set_2.mdl",
			"models/props_se/propper/sovok_lockers_set_3.mdl",
			"models/props_se/propper/sovok_lockers_set_4.mdl",
			"models/props_se/propper/sovok_lockers_set_5.mdl",
			"models/props_se/cabinet/case.mdl",
			"models/props_se/cabinet/case_prop.mdl",
			"models/props_se/cabinet/parts_bin_cabinet_tool_case_1.mdl",
			"models/props_se/cabinet/parts_bin_cabinet_tool_case_2.mdl",
			"models/props_se/cabinet/parts_bin_cabinet_tool_case_3.mdl",
			"models/props_se/cabinet/parts_bin_cabinet_tool_case_4.mdl",
			"models/props_se/cabinet/shelf_base.mdl",
			"models/props_se/cabinet/shelf_door_l.mdl",
			"models/props_se/cabinet/shelf_door_r.mdl",
			"models/props_se/propper/hospital_lab_shelf_base.mdl",
			"models/props_se/propper/hospital_lab_shelf_door.mdl",
			"models/props_power_comp_electro/vinyl_disc_shelf.mdl",
			"models/props_power_comp_electro/vinyl_disc_shelf_2.mdl",
			"models/props_se/de_train_doorhandle_01.mdl",
			"models/props_se/sets/set03.mdl",
			"models/props_se/sets/set04.mdl",
			"models/props_se/sets/set05.mdl",
			"models/props_se/new_mailbox_3.mdl",
			"models/props_se/new_mailbox_2.mdl",
			"models/props_se/new_mailbox_1.mdl",
			},
		["Living Room"] = {
			"models/props_se/propper/roof_mus_paint_1a.mdl",
			"models/props_se/propper/roof_mus_paint_2a.mdl",
			"models/props_se/propper/roof_mus_paint_3a.mdl",
			"models/props_se/sovok_carpet_hallway.mdl",
			"models/props_se/propper/radiator_heater.mdl",
			"models/props_se/propper/sovok_desk_table.mdl",
			"models/props_se/propper/sovok_desk_table_crate.mdl",
			"models/props_se/propper/sovok_furniture_1.mdl",
			"models/props_se/propper/sovok_furniture_2_servant.mdl",
			"models/props_se/propper/sovok_furniture_komod.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v1.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2_door_a.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2_door_b.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2_door_c.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2_door_d.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2_door_e.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v2_door_f.mdl",
			"models/props_se/propper/sovok_furniture_shelf_v3.mdl",
			"models/props_se/kitchen_sovok_wall_clock_1.mdl",
			"models/props_se/kitchen_sovok_wall_clock_2.mdl",
			"models/props_a72/small_hooks.mdl",
			},
		["Lamps"] = {
			"models/props_se/sovok_ceil_lamp_lignt_1.mdl",
			"models/props_se/sovok_ceil_lamp_lignt_2.mdl",
			"models/props_se/sovok_ceil_lamp_lignt_3.mdl",
			"models/props_se/sovok_ceil_lamp_lignt_4.mdl",
			"models/props_se/office_lamp_1970.mdl",
			"models/props_se/p2_floorlamp_lobby.mdl",
			"models/props_se/tablet_lamp_1.mdl",
			"models/props_se/tablet_lamp_4.mdl",
			"models/props_a72/soviet_desk_lamp_03.mdl",
			},
		["Kitchen"] = {
			"models/props_se/propper/sovok_furniture_table_kitchen.mdl",
			"models/props_se/propper/kitchen_desk.mdl",
			"models/props_se/propper/kitchen_sovok_shelf_door_left.mdl",
			"models/props_se/propper/kitchen_sovok_shelf_door_right.mdl",
			"models/props_se/propper/kitchen_sovok_shelf_door_top.mdl",
			"models/props_se/propper/metaldesk.mdl",
			"models/props_se/propper/old_stove.mdl",
			"models/props_se/propper/plitka.mdl",
			"models/props_se/propper/sovok_stove_oven_kitchen.mdl",
			"models/props_se/kitchen_sovok_hookarray.mdl",
			"models/props_a72/samovar.mdl",
			"models/props_se/junk/kitchen_container_1_static.mdl",
			"models/props_se/junk/kitchen_container_2_static.mdl",
			},
		["Chairs"] = {
			"models/props_se/propper/sovok_chair_static.mdl",
			"models/props_se/propper/sovok_chair_v2_static.mdl",
			"models/props_se/propper/sovok_chair_v3_static.mdl",
			"models/props_se/stool_static.mdl",
			"models/props_se/propper/sovok_sofa_1.mdl",
			},
		["Crates"] = {
			"models/citizen_tech/item_item_crate_battery.mdl",
			"models/props_se/propper/wood_crate_1.mdl",
			"models/props_se/propper/small_crate_static.mdl",
			"models/props_se/propper/framed_crate_static.mdl",
			},
		["Bathroom"] = {
			"models/props_se/propper/sovok_washing.mdl",
			"models/props_se/propper/toilet01.mdl",
			"models/props_se/propper/toilet02.mdl",
			"models/props_se/propper/toilet03.mdl",
			"models/props_se/propper/toilet04.mdl",
			"models/props_se/propper/toilet05.mdl",
			"models/props_se/propper/toilet06.mdl",
			"models/props_se/citizen_tech/cloth.mdl",
			"models/props_se/shit_toilet_cleaner_base.mdl",
			"models/props_se/shit_toilet_cleaner_tool.mdl",
			"models/props_se/squat_toilet.mdl",
			"models/props_se/toilet_plunger.mdl",
			},
		["Electronics"] = {
		    "models/props_se/tv_01.mdl",
			"models/props_se/tv_01_empty.mdl",
			"models/props_se/tv_02.mdl",
			"models/props_se/tv_02_empty.mdl",
			"models/props_se/citizen_tech/radio_devises_1.mdl",
			"models/props_se/citizen_tech/radio_devises_2.mdl",
			"models/props_se/citizen_tech/radio_devises_3.mdl",
			"models/props_se/citizen_tech/radio_devises_5.mdl",
			"models/props_se/propper/power_monitor_6_static.mdl",
			"models/props_se/propper/power_monitor_6a_static.mdl",
			"models/props_se/propper/power_monitor_6b_static.mdl",
			"models/props_power_comp_electro/vega_108_stereo.mdl",
			"models/props_power_comp_electro/vega_108_stereo_top.mdl",
			"models/props_se/junk_ussr_sovok_phone.mdl",
			"models/props_se/power_player_proton401.mdl",
			"models/props_se/power_player_proton401_empty.mdl",
			"models/props_se/propper/keyboard_cat.mdl",
			"models/props_se/propper/radio_vega_static.mdl",
		    },
		["Other"] = {
			"models/props_se/propper/sovok_vending_water_machine.mdl",
			"models/props_se/propper/sovok_vending_water_machine_clear.mdl",
			"models/props_se/propper/trash_cont_su.mdl",
			"models/props_se/propper/trash_cont_su2.mdl",
			"models/props_se/propper/trash_cont_su3.mdl",
			"models/props_se/propper/trashcan_1.mdl",
			"models/props_se/propper/washing_cart.mdl",
			"models/props_se/hospital_bed_odeyalo_1.mdl",
			"models/prop_food_kitchen_dining/market_potatosocket_1.mdl",
			"models/props_se/extra_world_barrier.mdl",
			"models/props_se/kitchen_gas_pipe_meter.mdl",
			"models/props_se/moonshine_samogon_device.mdl",
			"models/props_se/moonshine_socket_sugar.mdl",
			"models/props_se/tribuna.mdl",
			"models/props_se/vimpel_sign.mdl",
			"models/props_se/citizen_tech/fireground_prop_1.mdl",
			"models/props_se/citizen_tech/fireground_prop_2.mdl",
			"models/props_se/citizen_tech/fireground_prop_3.mdl",
			"models/props_se/junk/ashtray.mdl",
			"models/props_se/junk/mobile_generator.mdl",
			"models/props_se/propper/newsboard.mdl",
			"models/props_se/propper/stora_1_static.mdl",
			"models/props_se/propper/trashcan_2.mdl",
			"models/prop_medic_aid_hospital/modular_shirm.mdl",
			"models/props_se/doily1.mdl",
			"models/props_se/doily2.mdl",
			"models/props_se/doily3.mdl",
			"models/props_se/domino.mdl",
			"models/props_se/junk_desk_deco_clock1.mdl",
			"models/props_se/ohp10.mdl",
			"models/props_se/weight.mdl",
			"models/props_se/weight_new.mdl",
			"models/props_se/propper/garage/rolling_stone_engine_tool.mdl",
			"models/props_se/propper/garage/weld_canister_cart_static.mdl",
			"models/props_se/propper/garage/weld_canister_static.mdl",
			"models/props_se/propper/garage/weld_tool.mdl",
			}
	}


	hook.Add("PopulateContent", "SovFurProps", function(pnlContent, tree)
	
		local cvar = GetConVar("sovprops_hide")
		if cvar and (cvar:GetInt() == 1) then return end -- The server doesn't want it in the client spawn menu

		local RootNode = tree:AddNode("Soviet Furniture", "icon16/sovprops.png")

		local ViewPanel = vgui.Create("ContentContainer", pnlContent)
		ViewPanel:SetVisible(false)
		
		RootNode.DoClick = function()
		
			ViewPanel:Clear(true)
			
			for name, tbl in SortedPairs(models) do
			
				local label = vgui.Create("ContentHeader", container)
				label:SetText(name)

				ViewPanel:Add(label)
			
				for _, v in ipairs(tbl) do
				
					local mdlicon = spawnmenu.GetContentType("model")
					if mdlicon then
						mdlicon(ViewPanel, {model = v})
					end

				end
				
			end
			
			pnlContent:SwitchPanel(ViewPanel)
			
		end

	end)
	
end

