local BLOCKED = {
    datacachesize = true, muzzleflash_light = true, mp_decals = true, mat_forceaniso = true,
    r_shadowrendertotexture = true, mat_hdr_level = true, r_teeth = true, r_decal_cullsize = true,
    r_propsmaxdist = true, cl_threaded_client_leaf_system = true, r_threaded_client_shadow_manager = true,
    r_threaded_renderables = true, mat_shadowstate = true, cl_forcepreload = true, snd_mix_async = true,
    cl_showhelp = true, r_maxdlights = true,
}

local function cc(...)
    local p = LocalPlayer()
    if not IsValid(p) then return end
    local args = { ... }
    if BLOCKED[string.lower(tostring(args[1]))] then return end
    local cmd = table.concat(args, " ")
    pcall(function() p:ConCommand(cmd) end)
end






timer.Simple( 25, function()
timer.Simple(0.5,function()
cc("gmod_mcore_test", 1) -- CUSTOM TIMER
-- cc("net_graph", 0)
cc("datacachesize", 512)
cc('r_fastzreject', -1)
end)
timer.Simple(1,function()
cc('cl_ejectbrass', 0)
cc('Muzzleflash_light', 0)
cc('in_usekeyboardsampletime', 0)
cc("rope_shake", 0)
end)
timer.Simple(1.5,function()
cc("rope_wind_dist", 0)
cc( "mat_disable_ps_patch", 1 )
cc( "mat_disable_fancy_blending", 1 )
end)
timer.Simple(2,function()
cc( "r_decal_cullsize", 0 )
cc( "r_decals", 2 ) -- 30
cc( "mp_decals", 2 ) -- 30
cc( "studio_queue_mode", 1 )
end)
timer.Simple(5,function()
cc( "r_shadows", 1 )  -- CUSTOM TIMER
end)
timer.Simple(2.5,function()
cc( "mp_decals", 30 )
cc( "mat_forceaniso", 0 )
cc( "cl_phys_props_enable", 0 )
cc( "mat_disable_bloom", 1 )
end)
timer.Simple(3,function()
cc( "cl_phys_props_max" , 0 )
cc( "props_break_max_pieces" , 0 )
cc( "r_propsmaxdist" , 0 )
end)
timer.Simple(3.5,function()
cc( "violence_agibs" , 0 )
cc( "violence_hgibs" , 0 )
cc("cl_threaded_client_leaf_system", 1)
end)
timer.Simple(4,function()
cc("r_threaded_client_shadow_manager", 1)
cc("r_threaded_particles", 1)
cc("r_threaded_renderables", 1)
cc("r_queued_ropes", 1)
end)
timer.Simple(4.5,function()
cc("joystick", 0)
cc("violence_ablood", 0) -- def 0
cc("violence_hblood", 1) -- def 0
cc( "cl_show_splashes", 0 )
end)
timer.Simple(5.5,function()
cc( "r_lod", 0 )
cc( "r_shadowrendertotexture", 0 )
cc( "r_shadowmaxrendered", 0 )
end)
timer.Simple(6,function()
cc( "mat_shadowstate", 0 )
cc("cl_threaded_bone_setup", 1)
cc("rope_smooth", 0)
cc("cl_detaildist", 0)
end)
timer.Simple(10,function()
if GetConVarNumber("3dskyoff") == 0 then
cc("r_3dsky", 0)  -- CUSTOM TIMER
end
end)
timer.Simple(6.5,function()
cc("mat_bloomscale", 0)
cc("mat_hdr_enabled")
cc("mat_hdr_level", 0)
end)
timer.Simple(7,function()
cc("mat_disable_lightwarp", 1)
cc("r_drawmodeldecals", 0)
cc("r_teeth", 0)
-- cc("fov_desired", 90)
end)
timer.Simple(15,function()
cc( "mat_queue_mode", -1 )  -- CUSTOM TIMER
end)
timer.Simple(7.5,function()
cc("cl_forcepreload", 1)
cc("cl_detail_avoid_radius", 0)
cc("net_compressvoice", 1)
end)
timer.Simple(12,function()
cc("r_maxmodeldecal", 0)
cc("r_drawdetailprops", 0)
cc("r_eyemove", 0)
cc("r_flex", 0)
end)
timer.Simple(8,function()
cc("snd_mix_async", 1)
cc("r_drawflecks", 0)
cc("cl_showhelp", 0)
cc("nb_shadow_dist", 0)
end)
timer.Simple(8.5,function()
cc("demo_avellimit", 0)
cc("r_maxdlights", 6)
cc("cl_detailfade", 1)
end)
end)
--cc( "r_dynamic", 0 ) -- svet rermove
-- cc("net_graph", 0)
--cc("sfxd") -- gm_lib
--cc("mat_antialias", 0)
--cc("net_maxfilesize", 64)
--cc( "cl_smooth", 0 )
--cc('cl_wpn_sway_interp', 0)
hook.Add('InitPostEntity', 'azd',function()
	LocalPlayer():ConCommand('snd_restart; cl_drawmonitors 0; cl_tree_sway_dir .5 .5;r_drawflecks 1')
    hook.Remove("StartChat", "StartChatIndicator")
    hook.Remove("FinishChat", "EndChatIndicator")
end)

hook.Add("PrePlayerDraw", "afk", function(pl)

end)



timer.Create( "lerp_timer1", 1, 0, function() 
    local ratio = 3
    local lerp = 120
    local online = #player.GetAll()
    if online > 75 then 
        lerp = math.Clamp( online*ratio, 60, 250 )
    end 
    cc( "cl_interp",lerp/1000 )
end )


hook.Add("Tick", "dynlerp", function()
end)




