--[[
    > File stolen by <
     __   ___      __  __                  ___ ___                ___  __   __   __               ___
    |__) |__  |\ |  / /  \ \ / |     |\/| |__   |  |__| \ / |    |__  /  ` / _` /  \ |\ | | |\ | |__
    |__) |___ | \| /_ \__/  |  |___  |  | |___  |  |  |  |  |___ |___ \__, \__> \__/ | \| | | \| |___

    > Server: ◀МУХОСРАНСК RP | РОССИЯ | КРИМИНАЛ▶ (194.34.244.10:27015) <
    > File: addons/realistic_cardealer/lua/weapons/gmod_tool/stools/rcd_npc_config.lua <
    > Callstack: gamemodes/darkrp/entities/weapons/gmod_tool/stool.lua:148
[C]:-1
gamemodes/darkrp/entities/weapons/gmod_tool/shared.lua:365
[C]:-1
gamemodes/darkrp/entities/weapons/gmod_tool/cl_init.lua:16 <
]]

AddCSLuaFile()

TOOL.Category = "Realistic Car Dealer"
TOOL.Name = "Setup NPC"
TOOL.Author = "Kobralost"

if SERVER then
    util.AddNetworkString("RCD:Tool:Action")
end

local function ClearClientPlatforms()
    if CLIENT then
        if istable(RCD["plateforms"]) then
            for k, v in ipairs(RCD["plateforms"]) do
                if IsValid(v) then v:Remove() end
            end
            RCD["plateforms"] = {}
        end
    end
end

if CLIENT then 
	TOOL.Information = {
		{ name = "left" },
		{ name = "right" },
		{ name = "reload" },
	}

	language.Add("tool.rcd_npc_config.name", RCD.GetSentence("toolName"))
	language.Add("tool.rcd_npc_config.desc", RCD.GetSentence("toolDesc"))
end

local function paintCPanel(CPanel)
	CPanel.Paint = function(self,w,h)
		draw.RoundedBox(4, 0, 0, w, h, color_black)
		surface.SetDrawColor(RCD.Colors["white"])
		surface.SetMaterial(RCD.Materials["background"])
		surface.DrawTexturedRect(0, 0, w, h)
		surface.SetDrawColor(RCD.Colors["white100"])
		surface.SetMaterial(RCD.Materials["logo"])
		surface.DrawTexturedRect(w/2-RCD.ScrH*0.1, h*0.1, RCD.ScrH*0.2, RCD.ScrH*0.2)
	end
	
	local mainPanel = vgui.Create("DPanel")
	mainPanel:SetSize(RCD.ScrW*0.3, RCD.ScrH*0.3)
	mainPanel:SetPos(0,0)
	mainPanel.Paint = function(self,w,h) end
	CPanel:AddPanel(mainPanel)

    local openMenu = vgui.Create("RCD:SlideButton", mainPanel)
    openMenu:SetText(RCD.GetSentence("openAdminConfiguration"))
    openMenu:SetFont("RCD:Font:12")
    openMenu:SetTextColor(RCD.Colors["white"])
    openMenu:InclineButton(0)
    openMenu.MinMaxLerp = {100, 200}
    openMenu:SetIconMaterial(nil)
    openMenu:SetButtonColor(RCD.Colors["purple"])
	openMenu.Think = function()
		openMenu:SetPos(0, RCD.ScrH*0.22)
		openMenu:SetSize(CPanel:GetWide(), RCD.ScrH*0.041)
	end
    openMenu.DoClick = function()
		RCD.Settings()
    end
end

function TOOL.BuildCPanel(CPanel)
	if CLIENT then
		CPanel:AddControl("Header", { Text = "#tool.rcd_npc_config.name", Description = "" })
		paintCPanel(CPanel)
	end
end

if CLIENT then
    net.Receive("RCD:Tool:Action", function()
        local action = net.ReadString()
        local pos = net.ReadVector()
        local ang = net.ReadAngle()

        if action == "PlacePlatform" then
            RCD.CreateRCDPlateform(pos, ang)

        elseif action == "RemovePlatform" then
            RCD["plateforms"] = RCD["plateforms"] or {}
            local ent = RCD["plateforms"][#RCD["plateforms"]]
            if IsValid(ent) then
                ent:Remove()
                table.remove(RCD["plateforms"], #RCD["plateforms"])
            end

        elseif action == "RequestSave" then
            if not istable(RCD["plateforms"]) or #RCD["plateforms"] == 0 then return end

            net.Start("RCD:Admin:Configuration")
                net.WriteUInt(8, 4)
                net.WriteUInt(#RCD["plateforms"], 8)
                for k, v in ipairs(RCD["plateforms"]) do
                    net.WriteVector(v:GetPos())
                    net.WriteAngle(v:GetAngles())
                end
            net.SendToServer()

            ClearClientPlatforms()
        end
    end)
end

function TOOL:LeftClick(trace)
	local ply = self:GetOwner()
	if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return false end

	if SERVER then
		local curTime = CurTime()
		ply.RCD = ply.RCD or {}
		ply.RCD["toolSpam"] = ply.RCD["toolSpam"] or 0
		if ply.RCD["toolSpam"] > curTime then return false end
		ply.RCD["toolSpam"] = curTime + 0.5

		local placePlateform = RCD.GetNWVariables("rcd_place_plateform", ply)

		if not placePlateform then
			local ent = trace.Entity
			local npcId
			if IsValid(ent) and ent:GetClass() == "rcd_cardealer" then
				npcId = ent.NPCId
			else
				npcId = RCD.CreateNPC(nil, "Default Name", "models/breen.mdl", trace.HitPos, Angle(0, ply:GetAimVector():Angle().Yaw - 180, 0), {}, {}, string.lower(game.GetMap()))
                for _, v in ipairs(ents.FindByClass("rcd_cardealer")) do
                    if v.NPCId == npcId then ent = v break end
                end
			end

			local npcInfo = RCD.GetNPCInfo(ent)
			if not istable(npcInfo) then return true end
			
			ply:RCDSendAllGroups()

			net.Start("RCD:Admin:Configuration")
				net.WriteUInt(8, 4)
				net.WriteUInt(npcId or 0, 32)
				net.WriteString(npcInfo["model"] or "models/breen.mdl")
				net.WriteString(npcInfo["name"] or "Default Name")
				net.WriteUInt(table.Count(npcInfo["groups"] or {}), 12)
				for k, v in pairs(npcInfo["groups"] or {}) do
					if not v then continue end
					net.WriteUInt(k, 32)
				end
				net.WriteUInt(#(npcInfo["plateforms"] or {}), 12)
				for k, v in pairs(npcInfo["plateforms"] or {}) do
					net.WriteVector(v.pos)
					net.WriteAngle(v.ang)
				end
			net.Send(ply)
		else
            net.Start("RCD:Tool:Action")
                net.WriteString("PlacePlatform")
                net.WriteVector(trace.HitPos)
                net.WriteAngle(Angle(0, ply:GetAimVector():Angle().Yaw - 90, 0))
            net.Send(ply)
		end
	end
    return true
end

function TOOL:RightClick(trace)
	local ply = self:GetOwner()
    if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return false end

	if SERVER then
		local curTime = CurTime()
		ply.RCD = ply.RCD or {}
		ply.RCD["toolSpam"] = ply.RCD["toolSpam"] or 0
		if ply.RCD["toolSpam"] > curTime then return false end
		ply.RCD["toolSpam"] = curTime + 0.5

		local placePlateform = RCD.GetNWVariables("rcd_place_plateform", ply)
		if placePlateform then 
            net.Start("RCD:Tool:Action")
                net.WriteString("RemovePlatform")
                net.WriteVector(vector_origin)
                net.WriteAngle(angle_zero)
            net.Send(ply)
        else
		    local ent = trace.Entity
		    if IsValid(ent) and ent:GetClass() == "rcd_cardealer" then
                RCD.RemoveNPC(ent.NPCId, true)
            end
        end
	end
    return true
end 

function TOOL:Reload()
    local ply = self:GetOwner()
    if not IsValid(ply) or not RCD.AdminRank[ply:GetUserGroup()] then return false end

    if SERVER then
        net.Start("RCD:Tool:Action")
            net.WriteString("RequestSave")
            net.WriteVector(vector_origin)
            net.WriteAngle(angle_zero)
        net.Send(ply)
    end
    
    return false
end

if CLIENT then
    function TOOL:CreateRCDEnt()
        if not IsValid(self.RCDEnt) then
            self.RCDEnt = ClientsideModel("models/breen.mdl", RENDERGROUP_OPAQUE)
            self.RCDEnt:SetRenderMode(RENDERMODE_TRANSALPHA)
            self.RCDEnt:SetColor(Color(255, 255, 255, 150))
        end
    end

    function RCD.CreateRCDPlateform(pos, angSet)
        RCD["plateforms"] = RCD["plateforms"] or {}
        local plat = ClientsideModel("models/dimitri/kobralost/spawn.mdl", RENDERGROUP_OPAQUE)
        if IsValid(plat) then
            plat:SetPos(pos)
            plat:SetAngles(angSet)
            plat:SetRenderMode(RENDERMODE_TRANSALPHA)
            plat:SetColor(Color(255, 255, 255, 200))
            table.insert(RCD["plateforms"], plat)
        end
    end
end

function TOOL:Think()
	if CLIENT then
		local ply = LocalPlayer()
        local trace = ply:GetEyeTrace()
		local ent = trace.Entity
		
		if IsValid(ent) and ent:GetClass() == "rcd_cardealer" then
			if IsValid(self.RCDEnt) then self.RCDEnt:Remove() end
		else
			if IsValid(self.RCDEnt) then
				self.RCDLerpPos = Lerp(RealFrameTime()*40, self.RCDLerpPos or trace.HitPos, trace.HitPos)
				local placePlateform = RCD.GetNWVariables("rcd_place_plateform", ply)
				local angSet = Angle(0, ply:GetAimVector():Angle().Yaw - (placePlateform and 90 or 180), 0)
				
				self.RCDEnt:SetPos(self.RCDLerpPos)
				self.RCDEnt:SetAngles(angSet)
				self.RCDEnt:SetModel(placePlateform and "models/dimitri/kobralost/spawn.mdl" or "models/breen.mdl")
			else 
				self:CreateRCDEnt() 
			end
		end

		local placePlateform = RCD.GetNWVariables("rcd_place_plateform", ply)
		language.Add("tool.rcd_npc_config.left", RCD.GetSentence((placePlateform and "toolLeft1" or "toolLeft2")))
		language.Add("tool.rcd_npc_config.right", RCD.GetSentence((placePlateform and "toolRight1" or "toolRight2")))
		language.Add("tool.rcd_npc_config.reload", RCD.GetSentence((placePlateform and "toolReload1" or "toolReload2")))
	end
end 

function TOOL:Holster()
	if CLIENT then
		if IsValid(self.RCDEnt) then self.RCDEnt:Remove() end
		ClearClientPlatforms()
	end
    if SERVER then
        local ply = self:GetOwner()
        if IsValid(ply) then
            RCD.SetNWVariable("rcd_place_plateform", false, ply, true, ply)
        end
    end
    return true
end

function TOOL:DrawToolScreen(w, h)
	surface.SetDrawColor(RCD.Colors["white"])
	surface.SetMaterial(RCD.Materials["toolgun"])
	surface.DrawTexturedRect(0, 0, w, h)
end

hook.Add("CanTool", "RCD:CanTool:PNJ", function(ply, tr, toolname)
	if toolname == "rcd_npc_config" then
        return IsValid(ply) and RCD.AdminRank[ply:GetUserGroup()]
    end
end)
