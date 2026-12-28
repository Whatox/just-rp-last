if SERVER then AddCSLuaFile() AddCSLuaFile("cloud_bp_cases/sh_rndx.lua") end
-- "addons\\cloud_bp_cases\\lua\\autorun\\sh_cloud_bp_cases.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
-- CloudRP Battle Pass & Cases integration for JustRP (gmodtest)
uprp = uprp or {}
uprp.donate = uprp.donate or {}
uprp.cases = uprp.cases or {}
upui = upui or {}
upui.f4 = upui.f4 or { buttons = {} }
pluv = pluv or {}

local PLAYER = FindMetaTable("Player")
if PLAYER then
	if not PLAYER.GetDonateBalance then
		function PLAYER:GetDonateBalance()
			return self:GetNWInt("kyl_balance", 0)
		end
	end
	if not PLAYER.addMoney then
		function PLAYER:addMoney(n) return self:AddMoney(n) end
	end
	if not PLAYER.canAfford then
		function PLAYER:canAfford(n) return self:CanAfford(n) end
	end
end

local BP_DONATE_ITEMS = {
	bp_premium   = { id = "bp_premium",   name = "Премиум пропуск", price = 1500, kind = "premium" },
	bp_exp_1100  = { id = "bp_exp_1100",  name = "+1100 опыта БП",  price = 210,  kind = "exp", exp = 1100 },
	bp_exp_5750  = { id = "bp_exp_5750",  name = "+5750 опыта БП",  price = 700,  kind = "exp", exp = 5750 },
	bp_exp_25000 = { id = "bp_exp_25000", name = "+25000 опыта БП", price = 1900, kind = "exp", exp = 25000 },
	bp_exp_90000 = { id = "bp_exp_90000", name = "+90000 опыта БП", price = 5000, kind = "exp", exp = 90000 },
}

for _, it in pairs(BP_DONATE_ITEMS) do
	function it:CanBuy(pl)
		if not IsValid(pl) then return false end
		if self.kind == "premium" and pl:GetNetVar("CloudPass::premium") then return false end
		return pl:GetDonateBalance() >= self.price
	end
end

function uprp.donate.GetItem(id)
	return BP_DONATE_ITEMS[id]
end

function uprp.donate.AddPlayerBalance(pl, amt)
	if SERVER and IsValid(pl) and KylDonate and KylDonate.AddDonateCoins then
		KylDonate.AddDonateCoins(pl:SteamID(), math.floor(amt or 0))
	end
end

if SERVER then
	util.AddNetworkString("uprp.donate.Purchase")
	net.Receive("uprp.donate.Purchase", function(_, pl)
		if not IsValid(pl) then return end
		local id = net.ReadString()
		local it = BP_DONATE_ITEMS[id]
		if not it then return end
		if not it:CanBuy(pl) then
			return rp.Notify(pl, NOTIFY_ERROR, "Недостаточно донат-рублей (нужно " .. it.price .. " ₽).")
		end
		if KylDonate and KylDonate.AddDonateCoins then
			KylDonate.AddDonateCoins(pl:SteamID(), -it.price)
		end
		if it.kind == "premium" then
			pl:SetNetVar("CloudPass::premium", true)
			if rp._Stats then
				rp._Stats:Query("UPDATE battlepass SET premium = 1 WHERE steamid = ?;", pl:SteamID64())
			end
			rp.Notify(pl, NOTIFY_SUCCESS, "Поздравляем! Вы активировали Премиум Боевой пропуск!")
		elseif it.kind == "exp" and pl.AddBPExp then
			pl:AddBPExp(it.exp)
			rp.Notify(pl, NOTIFY_SUCCESS, "Начислено +" .. it.exp .. " опыта Боевого пропуска!")
		end
	end)

	hook.Add("InitPostEntity", "CloudBPCases::CreateTables", function()
		if not rp._Stats then return end
		rp._Stats:Query([[
			CREATE TABLE IF NOT EXISTS battlepass (
				steamid VARCHAR(32) PRIMARY KEY,
				lvl INT NOT NULL DEFAULT 1,
				exp INT NOT NULL DEFAULT 0,
				premium TINYINT(1) NOT NULL DEFAULT 0
			)
		]])
		rp._Stats:Query([[
			CREATE TABLE IF NOT EXISTS cloud_cases_inventory (
				steamid64 VARCHAR(32) NOT NULL,
				case_id INT NOT NULL,
				amount INT NOT NULL DEFAULT 0,
				updated_at INT NOT NULL DEFAULT 0,
				PRIMARY KEY (steamid64, case_id)
			)
		]])
		rp._Stats:Query([[
			CREATE TABLE IF NOT EXISTS cloud_cases_history (
				id INT AUTO_INCREMENT PRIMARY KEY,
				steamid64 VARCHAR(32) NOT NULL,
				case_id INT NOT NULL,
				prize_id INT NOT NULL,
				rarity VARCHAR(32) NOT NULL DEFAULT '',
				created_at INT NOT NULL DEFAULT 0
			)
		]])
	end)
end

if CLIENT then
	local ASSET_BASE = "http://194.34.244.10:8080/"
	local webCache, webFetching, webTokens = {}, {}, {}

	function uprp.ResolveWebMat(m)
		if not m then return nil end
		if istable(m) and m.__webmat then
			local fileName = m.__webmat
			if webCache[fileName] then return webCache[fileName] end
			local lp = "just_cloud_assets/" .. fileName
			if file.Exists(lp, "DATA") then
				local mat = Material("data/" .. lp, "smooth mips")
				if not mat:IsError() then webCache[fileName] = mat return mat end
			end
			if not webFetching[fileName] then
				webFetching[fileName] = true
				file.CreateDir("just_cloud_assets")
				http.Fetch(ASSET_BASE .. fileName, function(body)
					if body and #body > 64 then
						file.Write(lp, body)
						local mat = Material("data/" .. lp, "smooth mips")
						if not mat:IsError() then webCache[fileName] = mat end
					else
						webFetching[fileName] = nil
					end
				end, function()
					webFetching[fileName] = nil
				end)
			end
			return nil
		end
		return m
	end

	function uprp.GetWebMat(fileName, fallbackMat)
		if not fileName or fileName == "" then return fallbackMat end
		local tok = webTokens[fileName]
		if not tok then
			tok = { __webmat = fileName }
			webTokens[fileName] = tok
		end
		uprp.ResolveWebMat(tok)
		return tok
	end

	timer.Simple(2, function()
		for _, fn in ipairs({
			"bp_bg.jpg", "bp_winter_logo.png", "bp_icon_money.png", "bp_icon_donate.png", "bp_icon_donate2.png", "bp_rub_game.png", "bp_rub_donate.png", "bp_cur_game.png", "bp_cur_donate.png", "bp_case1.png", "bp_case2.png", "bp_case3.png", "bp_case4.png", "bp_gem.png",
			"case_starter.png", "case_money.png", "case_secret.png", "case_guns.png",
			"case_5050.png", "case_halloween.png", "case_newyear.png", "case_skins.png",
			"case_dragon.png", "case_winter.png", "case_hell.png", "case_cars.png",
			"cloud_grad_green.png", "cloud_grad_blue.png", "cloud_grad_purple.png", "cloud_grad_red.png", "cloud_grad_orange.png", "cloud_grad_yellow.png",
			"cloud_ui_cross.png", "cloud_ui_plus.png", "cloud_ui_yes.png", "cloud_ui_no.png", "cloud_ui_back.png", "cloud_ui_quit.png",
			"cloud_ui_marker.png", "cloud_ui_ruble.png", "cloud_ui_refresh.png", "cloud_ui_exp.png", "cloud_ui_union.png", "cloud_ui_zz.png", "cloud_ui_search.png", "cloud_ui_case.png"
		}) do
			uprp.GetWebMat(fn)
		end
	end)
end

local function incSH(p) if SERVER then AddCSLuaFile(p) end include(p) end
local function incCL(p) if SERVER then AddCSLuaFile(p) else include(p) end end
local function incSV(p) if SERVER then include(p) end end

incSH("cloud_bp_cases/sh_rndx.lua")
incCL("cloud_bp_cases/pluv/cl_tween.lua")
incCL("cloud_bp_cases/pluv/cl_anim.lua")

incCL("cloud_bp_cases/upui/cl_color.lua")
incCL("cloud_bp_cases/upui/cl_colors.lua")
incCL("cloud_bp_cases/upui/cl_scale.lua")
incCL("cloud_bp_cases/upui/cl_fonts.lua")
incCL("cloud_bp_cases/upui/cl_draw.lua")
incCL("cloud_bp_cases/upui/cl_requests.lua")
for _, pnl in ipairs({"cl_button.lua", "cl_frame.lua", "cl_grid.lua", "cl_multiscroll.lua", "cl_textentry.lua"}) do
	incCL("cloud_bp_cases/upui/panels/" .. pnl)
end

if CLIENT and RNDX and RNDX.DrawMaterial and not RNDX._safeMatWrapped then
	RNDX._safeMatWrapped = true
	local origDrawMat = RNDX.DrawMaterial
	function RNDX.DrawMaterial(r, x, y, w, h, col, mat, ...)
		if istable(mat) and mat.__webmat then mat = uprp.ResolveWebMat(mat) end
		if not mat or (mat.IsError and mat:IsError()) then return end
		return origDrawMat(r, x, y, w, h, col, mat, ...)
	end
end

if SERVER then
	AddCSLuaFile("cloud_bp_cases/battlepass/sh_metadata.lua")
	AddCSLuaFile("cloud_bp_cases/battlepass/core/sh_battlepass.lua")
	AddCSLuaFile("cloud_bp_cases/battlepass/sh_battlepass.lua")
	AddCSLuaFile("cloud_bp_cases/cases/sh_init.lua")
	AddCSLuaFile("cloud_bp_cases/battlepass/ui/cl_scroll.lua")
	AddCSLuaFile("cloud_bp_cases/battlepass/ui/cl_battlepass.lua")
	AddCSLuaFile("cloud_bp_cases/cases/cl_casestab.lua")
end

local function loadGamemodeParts()
	include("cloud_bp_cases/battlepass/sh_metadata.lua")
	include("cloud_bp_cases/battlepass/core/sh_battlepass.lua")
	include("cloud_bp_cases/battlepass/sh_battlepass.lua")
	include("cloud_bp_cases/cases/sh_init.lua")
	if SERVER then
		include("cloud_bp_cases/battlepass/core/sv_battlepass.lua")
		include("cloud_bp_cases/cases/sv_init.lua")
	else
		include("cloud_bp_cases/battlepass/ui/cl_scroll.lua")
		include("cloud_bp_cases/battlepass/ui/cl_battlepass.lua")
		include("cloud_bp_cases/cases/cl_casestab.lua")
	end
end

if GAMEMODE then
	loadGamemodeParts()
else
	hook.Add("PostGamemodeLoaded", "CloudBPCases::Load", loadGamemodeParts)
end

if CLIENT then
	local casesWrapper
	function upui.f4.MountCases(parent)
		if not IsValid(parent) then return end
		f4menu = parent
		f4menu._embeddedInF4 = true
		if upui.f4.buttons[10] and upui.f4.buttons[10].func then
			upui.f4.buttons[10].func()
		end
	end

	function upui.f4.OpenCases()
		if IsValid(casesWrapper) then casesWrapper:Remove() end
		local fr = vgui.Create("EditablePanel")
		casesWrapper = fr
		f4menu = fr
		fr:SetSize(ScrW(), ScrH())
		fr:MakePopup()
		fr.Paint = function(_, w, h)
			if RNDX and RNDX.DrawBlur then RNDX.DrawBlur(0, 0, w, h) end
			surface.SetDrawColor(14, 15, 18, 240)
			surface.DrawRect(0, 0, w, h)
		end
		fr.OnKeyCodePressed = function(self, key)
			if key == KEY_ESCAPE or key == KEY_F4 then
				self:Remove()
				if key == KEY_ESCAPE then gui.HideGameUI() end
			end
		end

		local closeBtn = vgui.Create("DButton", fr)
		closeBtn:SetSize(upui.ScaleW(120), upui.ScaleH(44))
		closeBtn:SetPos(ScrW() - upui.ScaleW(160), upui.ScaleH(36))
		closeBtn:SetText("")
		closeBtn:SetZPos(100)
		closeBtn.Paint = function(self, w, h)
			local hov = self:IsHovered()
			RNDX.Draw(8, 0, 0, w, h, hov and Color(194, 56, 56) or Color(28, 29, 34, 240))
			RNDX.DrawOutlined(8, 0, 0, w, h, Color(255, 255, 255, 30), 1)
			draw.SimpleText("Выйти", "MKfont.18", w * 0.5, h * 0.5, color_white, 1, 1)
		end
		closeBtn.DoClick = function()
			surface.PlaySound("ui/buttonclickrelease.wav")
			if IsValid(fr) then fr:Remove() end
		end

		if upui.f4.buttons[10] and upui.f4.buttons[10].func then
			upui.f4.buttons[10].func()
		end
	end
	concommand.Add("cloudcases", upui.f4.OpenCases)
end

if SERVER then
	local function addTaskProg(pl, uid, amt)
		if not IsValid(pl) or not pl.GetMetadata or not pl.SetMetadata then return end
		local cur = tonumber(pl:GetMetadata("BP:" .. uid, 0)) or 0
		pl:SetMetadata("BP:" .. uid, cur + (amt or 1))
		if uprp.CheckDailyTasks then uprp.CheckDailyTasks(pl) end
	end

	timer.Create("CloudBP::PlayTimeTasks", 60, 0, function()
		for _, pl in ipairs(player.GetAll()) do
			if IsValid(pl) then
				addTaskProg(pl, "PlayTime1", 1)
				addTaskProg(pl, "PlayTime5", 1)
			end
		end
	end)

	hook.Add("PlayerSay", "CloudBP::ChatTask", function(pl, txt)
		if IsValid(pl) and txt and txt ~= "" and txt[1] ~= "/" then
			addTaskProg(pl, "ChatMsgs", 1)
		end
	end)

	hook.Add("PlayerDeath", "CloudBP::KillTask", function(victim, _, attacker)
		if IsValid(attacker) and attacker:IsPlayer() and attacker ~= victim then
			local job = rp.teams and rp.teams[attacker:Team()]
			if job and (job.category == "Криминал" or string.find(string.lower(job.name or ""), "убийц", 1, true)) then
				addTaskProg(attacker, "HitmanKills", 1)
			end
		end
	end)

	timer.Simple(6, function()
		local meta = FindMetaTable("Player")
		if meta and meta.AddMoney and not meta._cloudBPWrapped then
			meta._cloudBPWrapped = true
			local orig = meta.AddMoney
			function meta:AddMoney(amt, reason, ...)
				if isnumber(amt) and amt > 0 and IsValid(self) then
					if uprp.BPProgress then
						uprp.BPProgress(self, "earn", math.floor(amt))
						local r = tostring(reason or "")
						if string.find(r, "патрул", 1, true) then uprp.BPProgress(self, "patrol", 1) end
						if string.find(r, "Такси", 1, true) or string.find(r, "таксист", 1, true) then uprp.BPProgress(self, "taxi", 1) end
						if string.find(r, "Ограбление", 1, true) then uprp.BPProgress(self, "robbery", 1) end
						if string.find(r, "лавке", 1, true) then uprp.BPProgress(self, "gunstall", 1) end
						if string.find(r, "Поцелуй", 1, true) then uprp.BPProgress(self, "kiss", 1) end
						if string.find(r, "Лечение", 1, true) then uprp.BPProgress(self, "medic", 1) end
						if self:Team() == TEAM_ZAVOD or self:Team() == TEAM_GRUZCHIK then uprp.BPProgress(self, "zavod", 1) end
					end
				end
				return orig(self, amt, reason, ...)
			end
		end
	end)
end


if CLIENT then
	function uprp.ResolveModelPath(mdl, wepClass)
		if mdl and mdl ~= "" then return mdl end
		if wepClass and wepClass ~= "" then
			local sw = weapons.GetStored(wepClass)
			if sw and sw.WorldModel and sw.WorldModel ~= "" then return sw.WorldModel end
		end
		return nil
	end

	function uprp.AttachRewardModel(parent, mdlPath, wepClass, x, y, w, h, isPlayerMdl)
		if not IsValid(parent) then return nil end
		local resolved = uprp.ResolveModelPath(mdlPath, wepClass)
		if not resolved then return nil end
		local dp = vgui.Create("DModelPanel", parent)
		dp:SetPos(x, y)
		dp:SetSize(w, h)
		dp:SetMouseInputEnabled(false)
		dp:SetModel(resolved)
		dp:SetAmbientLight(Color(255, 255, 255))
		dp:SetDirectionalLight(BOX_TOP, Color(255, 255, 255))
		dp:SetDirectionalLight(BOX_FRONT, Color(245, 248, 255))
		local ent = dp.Entity
		if IsValid(ent) then
			local mn, mx = ent:GetModelBounds()
			if not mn or not mx or (mx - mn):LengthSqr() < 0.5 then mn, mx = ent:GetRenderBounds() end
			local diff = mx - mn
			local radius = math.max(diff:Length() * 0.5, 4)
			local center = (mn + mx) * 0.5
			if isPlayerMdl then
				-- Frame upper body & head centered
				center = Vector(center.x, center.y, mn.z + diff.z * 0.60)
				dp:SetFOV(32)
				local dist = math.max(diff.z * 0.85, 36)
				dp:SetLookAt(Vector(0, 0, 0))
				dp:SetCamPos(Vector(dist, dist * 0.25, dist * 0.08))
			elseif radius > 60 then
				-- Cars / vehicles
				dp:SetFOV(38)
				local dist = radius * 2.15
				dp:SetLookAt(Vector(0, 0, 0))
				dp:SetCamPos(Vector(dist * 0.82, dist * 0.58, dist * 0.30))
			else
				-- Weapons & accessories (always mathematically centered at origin!)
				dp:SetFOV(34)
				local dist = radius * 2.35
				dp:SetLookAt(Vector(0, 0, 0))
				dp:SetCamPos(Vector(dist * 0.78, dist * 0.62, dist * 0.24))
			end
			dp.LayoutEntity = function(self, e)
				if not IsValid(e) then return end
				local ang = Angle(0, (RealTime() * 28) % 360, 0)
				e:SetAngles(ang)
				local c = Vector(center.x, center.y, center.z)
				c:Rotate(ang)
				e:SetPos(-c)
			end
			local origPaint = dp.Paint
			dp.Paint = function(self, pw, ph)
				local sx, sy = self:LocalToScreen(0, 0)
				if sx + pw < -20 or sx > ScrW() + 20 or sy + ph < -20 or sy > ScrH() + 20 then return end
				return origPaint(self, pw, ph)
			end
		end
		return dp
	end
end


if SERVER then
	local function bpProg(pl, cat, amt)
		if not IsValid(pl) or not pl.GetMetadata or not BPSetTask then return end
		local active = pl:GetMetadata("BP:ActiveTasks", {})
		if not istable(active) or not CloudBP or not CloudBP.Config or not CloudBP.Config.Tasks then return end
		local delta = math.max(tonumber(amt) or 1, 1)
		for rawId in pairs(active) do
			local id = tonumber(rawId)
			local t = id and CloudBP.Config.Tasks[id]
			if t and t.cat == cat then
				BPSetTask(t.uid, pl, id, delta)
			end
		end
	end
	uprp.BPProgress = bpProg

	hook.Add("PlayerSpawnedProp", "CloudBP::PropTask", function(pl) bpProg(pl, "props", 1) end)
	hook.Add("PlayerEnteredVehicle", "CloudBP::VehTask", function(pl) bpProg(pl, "vehicle", 1) end)
	hook.Add("OnPlayerChangedTeam", "CloudBP::JobTask", function(pl, oldT, newT)
		bpProg(pl, "changejob", 1)
		local job = rp.teams and rp.teams[newT]
		if job then
			local c = job.category or ""
			if c == "Полиция" or c == "ФСИН" or c == "Военные" or c == "Правительство" then bpProg(pl, "job_gov", 1) end
			if c == "Криминал" then bpProg(pl, "job_crime", 1) end
			if c == "Поликлиника" then bpProg(pl, "job_med", 1) end
		end
	end)
	hook.Add("PlayerSay", "CloudBP::SayExtraTasks", function(pl, txt)
		if not IsValid(pl) or not txt then return end
		if (pl._bpSayTick or 0) == engine.TickCount() then return end
		pl._bpSayTick = engine.TickCount()
		local low = string.lower(txt)
		if string.StartWith(low, "/give ") then
			local amt = tonumber(string.match(txt, "%d+")) or 0
			if amt > 0 then bpProg(pl, "transfer", amt) end
		elseif string.StartWith(low, "/ad ") or string.StartWith(low, "/advert ") then
			bpProg(pl, "advert", 1)
		elseif txt[1] ~= "/" then
			bpProg(pl, "chat", 1)
		end
	end)
	timer.Create("CloudBP::PlayTime100", 60, 0, function()
		for _, pl in ipairs(player.GetAll()) do
			if IsValid(pl) then bpProg(pl, "playtime", 1) end
		end
	end)
	hook.Add("PlayerDeath", "CloudBP::Kill100", function(victim, _, attacker)
		if IsValid(attacker) and attacker:IsPlayer() and attacker ~= victim then
			bpProg(attacker, "kills", 1)
		end
	end)
end

if SERVER then
	util.AddNetworkString("CloudPass::BackToF4")
	net.Receive("CloudPass::BackToF4", function(_, pl)
		if not IsValid(pl) then return end
		net.Start("F4Menu:VGUI")
		net.Send(pl)
	end)

	-- Auto-refresh Battle Pass tasks every 12 hours for online players too
	timer.Create("CloudBP::AutoReset12h", 60, 0, function()
		if not uprp or not uprp.CheckDailyTasks then return end
		for _, pl in ipairs(player.GetAll()) do
			if IsValid(pl) then uprp.CheckDailyTasks(pl) end
		end
	end)

	-- 1) Grant KylDonate weapon / shield / hqd / other / job (exact donates_sv.lua behavior + duplicate compensation!)
	function uprp.GrantKylItem(pl, name, id, dtype, weaponclass, fallbackDonCost)
		if not IsValid(pl) then return end
		local item = KylDonate and KylDonate.GetItemByID and KylDonate.GetItemByID(id)
		local wc = weaponclass or (item and item.weaponclass)
		local realType = dtype or (item and item.type) or "other"
		local realName = (item and item.name) or name or id
		local compDon = tonumber((item and item.cost and (item.cost.def or item.cost.defperma)) or fallbackDonCost) or 150
		local isMulti = item and item.multibuy

		local function doCompensate()
			if not IsValid(pl) then return end
			if KylDonate and KylDonate.AddDonateCoins then
				KylDonate.AddDonateCoins(pl:SteamID(), compDon)
			end
			rp.Notify(pl, NOTIFY_GENERIC, "У вас уже есть «" .. realName .. "» — компенсация: +" .. compDon .. " донат ₽!")
		end

		local function doGrant()
			if not IsValid(pl) then return end
			if realType == "weapons" and wc and wc ~= "" then
				pl.KylDonateWeap = pl.KylDonateWeap or {}
				pl.KylDonateWeap[wc] = true
				pl:SetNWBool(wc, true)
				if pl:Alive() then pl:Give(wc) end
				if KylDonate and KylDonate.BuyItem2DBWeapon then
					KylDonate.BuyItem2DBWeapon(pl:SteamID(), wc)
				end
			elseif realType == "usergroups" and item and item.usergroup then
				if KylDonate and KylDonate.Settings and KylDonate.Settings["Ranks"] then
					local curR = KylDonate.Settings["Ranks"][pl:GetUserGroup()] or 0
					local newR = KylDonate.Settings["Ranks"][item.usergroup] or 0
					if newR <= curR then
						return doCompensate()
					end
				end
				game.ConsoleCommand(string.format("ba setgroup %s %s\n", pl:SteamID(), item.usergroup))
			end

			if item and item.on_buy then
				pcall(item.on_buy, pl, item)
			end
			if KylDonate and KylDonate.AddBuyLog then
				KylDonate.AddBuyLog(pl:SteamID(), realName, id, realType)
			end
			-- Sync PurchasedItems netvar immediately (same as donates_sv.lua:169-171)
			local bought = table.Copy(pl:GetNetVar("KylDonate.PurchasedItems") or {})
			table.insert(bought, 1, { name = realName, id = id, type = realType, time = tostring(os.time()) })
			pl:SetNetVar("KylDonate.PurchasedItems", bought)
			rp.Notify(pl, NOTIFY_SUCCESS, "Получена награда: «" .. realName .. "»!")
		end

		-- Fast RAM check first
		if not isMulti then
			if (wc and pl.KylDonateWeap and pl.KylDonateWeap[wc]) or (pl.KylDonate_HasItem and pl:KylDonate_HasItem(id)) then
				return doCompensate()
			end
		end

		-- Real DB ownership verification before granting (prevents reconnect dupes!)
		if not isMulti and KylDonate and KylDonate.HasItem then
			KylDonate.HasItem(pl, id, function(alreadyHas)
				if not IsValid(pl) then return end
				if alreadyHas then
					doCompensate()
				else
					doGrant()
				end
			end)
		else
			doGrant()
		end
	end

	-- 2) Grant Accessory into BOTH DarkRP inventory (AddItem) AND /aas (AAS.GiveItem) + duplicate compensation in game RUB!
	function uprp.GrantAAS(pl, uid, mdl, fallbackPrice, accName)
		if not IsValid(pl) then return end
		local targetId = nil
		local itemTbl = nil
		if AAS and AAS.BaseItems and AAS.BaseItems['3236957794'] then
			-- 1st priority: exact name match in live AAS.BaseItems (uniqueId is 0-based because of a[#a+1]={uniqueId=#a}!)
			if accName and accName ~= "" then
				for _, it in pairs(AAS.BaseItems['3236957794']) do
					if it and it.name == accName then itemTbl = it targetId = tonumber(it.uniqueId) break end
				end
			end
			-- 2nd priority: exact model match
			if not itemTbl and mdl and mdl ~= "" then
				for _, it in pairs(AAS.BaseItems['3236957794']) do
					if it and it.model == mdl then itemTbl = it targetId = tonumber(it.uniqueId) break end
				end
			end
			-- 3rd priority: uid fallback
			if not itemTbl and tonumber(uid) then
				local u0 = tonumber(uid) - 1
				for _, it in pairs(AAS.BaseItems['3236957794']) do
					if it and tonumber(it.uniqueId) == u0 then itemTbl = it targetId = u0 break end
				end
			end
		end

		local compMoney = tonumber((itemTbl and itemTbl.price) or fallbackPrice) or 150000
		if targetId ~= nil and AAS and AAS.GiveItem then
			if pl.AASIsBought and pl:AASIsBought(targetId) then
				pl:AddMoney(compMoney, "Компенсация дубликата аксессуара")
				rp.Notify(pl, NOTIFY_GENERIC, "У вас уже есть аксессуар «" .. ((itemTbl and itemTbl.name) or accName or "Аксессуар") .. "» — компенсация: +" .. rp.FormatMoney(compMoney) .. "!")
				return
			end
			if pl.AddItem then
				pcall(pl.AddItem, pl, "_acc_" .. targetId)
			end
			AAS.GiveItem(pl:SteamID64(), targetId, 0)
			rp.Notify(pl, NOTIFY_SUCCESS, "Аксессуар «" .. ((itemTbl and itemTbl.name) or accName or "Аксессуар") .. "» добавлен в ваш инвентарь и /aas!")
			return
		end
		pl:AddMoney(compMoney, "Награда (аксессуар)")
	end

	-- 3) Grant Car into RCD garage (with D.Marker = 100 anti-sell!) + duplicate compensation (donate RUB for donate cars, game RUB for civilian cars!)
	function uprp.GrantCar(pl, name, donateId, rcdId, civPrice)
		if not IsValid(pl) then return end
		local idNum = tonumber(rcdId)
		local dItem = donateId and donateId ~= "" and KylDonate and KylDonate.GetItemByID and KylDonate.GetItemByID(donateId) or nil
		local alreadyOwned = (idNum and pl.RCDCheckVehicleBuyed and pl:RCDCheckVehicleBuyed(idNum)) or (donateId and donateId ~= "" and pl.KylDonate_HasItem and pl:KylDonate_HasItem(donateId))

		if alreadyOwned then
			if dItem and dItem.cost and (dItem.cost.def or dItem.cost.defperma) then
				local compDon = tonumber(dItem.cost.def or dItem.cost.defperma) or 1000
				if KylDonate and KylDonate.AddDonateCoins then KylDonate.AddDonateCoins(pl:SteamID(), compDon) end
				rp.Notify(pl, NOTIFY_GENERIC, "У вас уже есть авто «" .. name .. "» — компенсация: +" .. compDon .. " донат ₽!")
			else
				local compMoney = tonumber(civPrice) or 500000
				pl:AddMoney(compMoney, "Компенсация дубликата автомобиля")
				rp.Notify(pl, NOTIFY_GENERIC, "У вас уже есть авто «" .. name .. "» — компенсация: +" .. rp.FormatMoney(compMoney) .. "!")
			end
			return
		end

		if idNum and rp.donatecars and rp.donatecars.Give then
			rp.donatecars.Give(pl, idNum)
		end
		if donateId and donateId ~= "" and KylDonate and KylDonate.AddBuyLog then
			KylDonate.AddBuyLog(pl:SteamID(), name, donateId, "cars")
			local bought = table.Copy(pl:GetNetVar("KylDonate.PurchasedItems") or {})
			table.insert(bought, 1, { name = name, id = donateId, type = "cars", time = tostring(os.time()) })
			pl:SetNetVar("KylDonate.PurchasedItems", bought)
		end
		rp.Notify(pl, NOTIFY_SUCCESS, "Автомобиль «" .. name .. "» добавлен в ваш гараж!")
	end

	-- 4) Grant F4 Model (system_models) + real DB duplicate compensation in donate RUB!
	function uprp.GrantModel(pl, modelId, fallbackDonCost)
		if not IsValid(pl) then return end
		local mTbl = just_models and just_models.selling and just_models.selling[modelId]
		local mName = (mTbl and mTbl.name) or modelId
		local compDon = tonumber((mTbl and mTbl.cost) or fallbackDonCost) or 450

		if rp._Stats then
			rp._Stats:Query("SELECT models FROM `just_models` WHERE steamid = ? LIMIT 1", pl:SteamID64(), function(rows)
				if not IsValid(pl) then return end
				local owned = false
				if rows and rows[1] and rows[1].models then
					local list = util.JSONToTable(rows[1].models) or {}
					if table.HasValue(list, modelId) then owned = true end
				end
				if owned then
					if KylDonate and KylDonate.AddDonateCoins then KylDonate.AddDonateCoins(pl:SteamID(), compDon) end
					rp.Notify(pl, NOTIFY_GENERIC, "У вас уже есть модель «" .. mName .. "» — компенсация: +" .. compDon .. " донат ₽!")
				else
					if pl.AddModelAdmin then
						pl:AddModelAdmin(modelId)
					end
					rp.Notify(pl, NOTIFY_SUCCESS, "Модель «" .. mName .. "» добавлена в F4 → Модели!")
				end
			end)
		elseif pl.AddModelAdmin then
			pl:AddModelAdmin(modelId)
		end
	end
end


if CLIENT then
	-- RGB overhead badge on case win (5 seconds above nickname)
	local RNDX_OV = include("autorun/client/rndx.lua")
	hook.Add("HUDPaint", "CloudCases::OverheadWin", function()
		local lp = LocalPlayer()
		if not IsValid(lp) then return end
		local myPos = lp:GetPos()
		local now = CurTime()
		for _, pl in ipairs(player.GetAll()) do
			if not IsValid(pl) or not pl:Alive() then continue end
			if pl == lp and not lp:ShouldDrawLocalPlayer() then continue end
			local untilT = pl:GetNWFloat("CloudCases::WinUntil", 0)
			if untilT <= now then continue end
			local pos = pl:GetPos()
			if pos:DistToSqr(myPos) > 490000 then continue end
			local cName = pl:GetNWString("CloudCases::WinCase", "")
			local pName = pl:GetNWString("CloudCases::WinPrize", "")
			if cName == "" or pName == "" then continue end

			local head = pl:LookupBone("ValveBiped.Bip01_Head1")
			local wpos = (head and pl:GetBonePosition(head) or (pos + Vector(0, 0, 72))) + Vector(0, 0, 26)
			local sp = wpos:ToScreen()
			if not sp.visible then continue end

			local alpha = math.Clamp((untilT - now) * 2, 0, 1) * math.Clamp(1 - (pos:Distance(myPos) - 450) / 250, 0, 1)
			if alpha <= 0.02 then continue end

			local txt = cName .. " • Получил: " .. pName
			surface.SetFont("MKfont.16")
			local tw, th = surface.GetTextSize(txt)
			local bw, bh = tw + 24, th + 12
			local bx, by = math.floor(sp.x - bw * 0.5), math.floor(sp.y - bh * 0.5)

			local hue = (now * 160) % 360
			local rgb = HSVToColor(hue, 0.85, 1)
			local rgbCol = Color(rgb.r, rgb.g, rgb.b, math.floor(255 * alpha))

			if RNDX_OV then
				RNDX_OV.Draw(8, bx, by, bw, bh, Color(14, 15, 19, math.floor(225 * alpha)))
				RNDX_OV.DrawOutlined(8, bx, by, bw, bh, rgbCol, 2)
			else
				draw.RoundedBox(8, bx, by, bw, bh, Color(14, 15, 19, math.floor(225 * alpha)))
			end
			draw.SimpleText(txt, "MKfont.16", sp.x, sp.y, rgbCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end)
end
