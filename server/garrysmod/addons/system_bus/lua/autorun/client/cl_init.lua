--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/system_bus/lua/autorun/client/cl_init.lua <
    > Callstack:  <
]]

local timerActive = false
local timerTime = 0
local rewardQueue = {}

net.Receive("bus_updatemarker",function()
    local bool = net.ReadBool()
    local pos = net.ReadVector()
    local name = net.ReadString()
    if bool then
        hook.Add("HUDPaint","BusStopMarker",function()
            local screen = pos:ToScreen()
            surface.SetDrawColor(255,255,255)
            surface.SetMaterial(Material("cloud/bus/metka.png", "mips"))
            surface.DrawTexturedRect(screen.x,screen.y - 30,32,32)
        end)
    else
        hook.Remove("HUDPaint","BusStopMarker")
    end
end)

net.Receive("bus_timerstart",function()
    timerTime=net.ReadInt(32)
    timerActive=true
end)

net.Receive("bus_reward",function()
    local reward=net.ReadInt(32)
    table.insert(rewardQueue,{text="+"..reward,time=CurTime()})
end)

hook.Add("HUDPaint","BusHUD",function()
    if timerActive then
        draw.SimpleText("Ожидание: "..math.ceil(timerTime).."s","MB_20",ScrW()/2,ScrH()*0.8,Color(255,255,0),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end

    for i,r in ipairs(rewardQueue) do
        local alpha=math.Clamp(255-(CurTime()-r.time)*100,0,255)
        draw.SimpleText(r.text,"MB_20",ScrW()/2,ScrH()*0.7-i*30,Color(0,255,0,alpha),TEXT_ALIGN_CENTER,TEXT_ALIGN_CENTER)
    end
end)

hook.Add("Think","BusTimerCountdown",function()
    if timerActive then
        timerTime=timerTime-FrameTime()
        if timerTime<=0 then timerActive=false end
    end
end)

