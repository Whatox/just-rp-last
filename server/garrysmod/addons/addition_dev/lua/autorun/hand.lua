if SERVER then AddCSLuaFile() end
-- "addons\\addition_dev\\lua\\autorun\\hand.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher


local function GiveHandcuffWeaponsBack(pl)
	for i, v in ipairs(pl.HandcuffedWeapons) do
		if v[2] == true then pl:Give(v[1], true).donate=true else pl:Give(v[1], true) end
	end
end

local function GiveHandcuffWeaponAmmoBack(pl)
	for k, v in pairs(pl.HandcuffedWeaponAmmo) do
		pl:SetAmmo(v, k)
	end
end

function PLAYER:HandCuff()
	self:SetNWBool('isHandcuffed', true)
	hook.Call('PlayerCuf', GAMEMODE, self, actor)

	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_UpperArm'), Angle(20, 8.8, 0)) -- Left UpperArm
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Forearm'), Angle(15, 0, 0)) -- Left ForeArm
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Hand'), Angle(0, 0, 75)) -- Left Hand
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Forearm'), Angle(-15, 0, 0)) -- Right Forearm
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Hand'), Angle(0, 0, -75)) -- Right Hand
	self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_UpperArm'), Angle(-20, 16.6, 0)) -- Right Upperarm

	self:SetWalkSpeed(rp.cfg.WalkSpeed/2.5)
	self:SetRunSpeed(rp.cfg.RunSpeed/2.5)
     
	self.HandcuffedWeapons = {}
	self.HandcuffedWeaponAmmo = {}
	self.HandcuffedWeaponAmmoType = {}

	local weps = self:GetWeapons()
	

	for i, v in ipairs(weps) do
		print(v.DisableDrop)
		self.HandcuffedWeapons[i] = {v:GetClass(),v.DisableDrop}
		self.HandcuffedWeaponAmmo[v:GetPrimaryAmmoType()] = self:GetAmmoCount( v:GetPrimaryAmmoType() )
	end

	self:StripWeapons()
end 


function PLAYER:UnHandCuff()
	timer.Simple(0.1, function()
		self:SetNWBool('isHandcuffed', false)

		GiveHandcuffWeaponsBack(self)
		GiveHandcuffWeaponAmmoBack(self)

		self:SwitchToDefaultWeapon()
		self:SetWalkSpeed(rp.cfg.WalkSpeed)
		self:SetRunSpeed(rp.cfg.RunSpeed)
		self:SelectWeapon('keys')

		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_UpperArm'), Angle(0, 0, 0)) -- Left UpperArm
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Forearm'), Angle(0, 0, 0)) -- Left ForeArm
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_L_Hand'), Angle(0, 0, 0)) -- Left Hand
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Forearm'), Angle(0, 0, 0)) -- Right Forearm
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_Hand'), Angle(0, 0, 0)) -- Right Hand
		self:ManipulateBoneAngles(self:LookupBone('ValveBiped.Bip01_R_UpperArm'), Angle(0, 0, 0)) -- Right Upperarm
	end)
	
end
	
function PLAYER:Isnotuser()
	if self:IsAdmjob() or self:IsCP() then
		return true
	else
		return false
	end
end

function PLAYER:IsAdmjob()
	if (self:Team() == TEAM_ADMIN) or (self:Team() == TEAM_MOD) then
		return true
	else
		return false
	end
end	

local entity = FindMetaTable("Entity")

function entity:Setamount(count)
	self.CountFix = count
end

function entity:Getamount()
	return self.CountFix
end

--leak by matveicher
--vk group - https://vk.com/codespill
--steam - https://steamcommunity.com/profiles/76561198968457747/
--ds server - https://discord.gg/7XaRzQSZ45
--ds - matveicher



local PLAYER = FindMetaTable('Player')

nw.Register'hiderank':Write(net.WriteBool):Read(net.ReadBool):SetPlayer()
nw.Register'fakerank':Write(net.WriteString):Read(net.ReadString):SetPlayer()

function PLAYER:GetHideRank()
	return self:GetNetVar('hiderank') == true
end

function PLAYER:GetFakeRank()
	return self:GetNetVar('fakerank')
end

function PLAYER:GetMaskedRank()
	return self:GetFakeRank() ~= nil and self:GetHideRank()
end

function PLAYER:GetDisplayRank()
	if self:GetMaskedRank() then
		return self:GetFakeRank()
	end
	return self:GetUserGroup()
end

if SERVER then
	function PLAYER:HideRank(bool)
		self:SetNetVar('hiderank', bool == true)
	end

	function PLAYER:SetFakeRank(rank)
		self:SetNetVar('fakerank', rank)
	end

	util.AddNetworkString('Cloud::Zamask')
	util.AddNetworkString('Cloud::UnZamask')

	net.Receive('Cloud::Zamask', function(_, pl)
		if (pl._NextZamask or 0) > CurTime() then return end
		pl._NextZamask = CurTime() + 0.5
		if not pl:IsRoot() then return end

		local z = net.ReadString()
		if z == '' or #z > 64 then return end

		local rankTbl = ba.ranks.Get(z)
		if not rankTbl then return end

		pl:HideRank(true)
		pl:SetFakeRank(rankTbl:GetName())
		pl:SetPData('Cloud::FakeRank', rankTbl:GetName())
		pl:ChatPrint('CLOUD Вы успешно замаскировались под ' .. rankTbl:GetName())
	end)

	net.Receive('Cloud::UnZamask', function(_, pl)
		if (pl._NextZamask or 0) > CurTime() then return end
		pl._NextZamask = CurTime() + 0.5
		if not pl:IsRoot() then return end

		pl:HideRank(false)
		pl:SetFakeRank(nil)
		pl:RemovePData('Cloud::FakeRank')
		pl:ChatPrint('CLOUD Вы успешно сняли маскировку ранга')
	end)

	hook.Add('playerRankLoaded', 'Cloud::Zamask', function(pl)
		if not IsValid(pl) then return end
		local saved = pl:GetPData('Cloud::FakeRank')
		if not saved or saved == '' then return end
		if not pl:IsRoot() then
			pl:RemovePData('Cloud::FakeRank')
			return
		end
		local rankTbl = ba.ranks.Get(saved)
		if not rankTbl then
			pl:RemovePData('Cloud::FakeRank')
			return
		end
		pl:HideRank(true)
		pl:SetFakeRank(rankTbl:GetName())
	end)

	return
end

local RNDX = include('autorun/client/rndx.lua')
local drawbox = RNDX.Draw
local drawoutlined = RNDX.DrawOutlined
local drawmaterial = RNDX.DrawMaterial

local bgMat = Material('cloud/f4/bg.png', 'smooth mips')
local colFrame = Color(16, 16, 16)
local colBtn = Color(24, 24, 24)
local colHover = Color(180, 53, 52)
local colActiveOutline = Color(180, 20, 52)
local colSelectOutline = Color(255, 255, 255, 160)

local function sw(v)
	return math.Round(ScrW() * (v / 1920))
end

local function sh(v)
	return math.Round(ScrH() * (v / 1080))
end

surface.CreateFont('Cloud::HideMe', {
	font = 'Montserrat SemiBold',
	extended = true,
	size = math.max(12, sh(18)),
	weight = 500,
	antialias = true
})

surface.CreateFont('Cloud::HideMeSmall', {
	font = 'Montserrat SemiBold',
	extended = true,
	size = math.max(11, sh(14)),
	weight = 500,
	antialias = true
})

local activeFrame

local function paintAnimBtn(self, w, h, label)
	self.fillAnim = Lerp(FrameTime() * 7, self.fillAnim, self:IsHovered() and 1 or 0)
	drawbox(6, 0, 0, w, h, colBtn)
	if self.fillAnim > 0.001 then
		drawbox(6, 0, h * (1 - self.fillAnim), w, h * self.fillAnim, colHover)
	end
	draw.SimpleText(label, 'Cloud::HideMe', w * 0.5, h * 0.5, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function hidemenu()
	if IsValid(activeFrame) then
		activeFrame:Remove()
	end

	local sorted, exists = {}, {}
	for _, v in pairs(ba.ranks.GetTable()) do
		if not exists[v.ID] then
			exists[v.ID] = true
			sorted[#sorted + 1] = {
				id = v.ID,
				name = v.Name
			}
		end
	end

	table.sort(sorted, function(a, b)
		return a.id > b.id
	end)

	local fr = ui.Create('ui_frame')
	activeFrame = fr

	local selected = LocalPlayer():GetMaskedRank() and LocalPlayer():GetFakeRank() or nil
	fr:SetSize(sw(700), sh(500))
	fr:MakePopup()
	fr:Center()
	fr:SetTitle('')

	fr.Paint = function(self, w, h)
		drawbox(6, 0, 0, w, h, colFrame)
		if not bgMat:IsError() then
			drawmaterial(6, 0, 0, w, h, color_white, bgMat)
		end
	end

	local rightX = sw(310)
	local rightW = sw(360)
	local y = sh(36)

	for _, v in ipairs(string.Wrap('Cloud::HideMeSmall', 'Выберите группу слева, а после нажмите кнопку ниже, чтобы замаскироваться под другой ранг.', rightW)) do
		local lbl = ui.Create('DLabel', fr)
		lbl:SetText(v)
		lbl:SetFont('Cloud::HideMeSmall')
		lbl:SetTextColor(color_white)
		lbl:SizeToContents()
		lbl:SetPos(rightX, y)
		y = y + lbl:GetTall() + sh(4)
	end

	local zamask = ui.Create('ui_button', fr)
	zamask:SetSize(rightW, sh(90))
	zamask:SetPos(rightX, sh(120))
	zamask.fillAnim = 0
	zamask:SetText('')
	zamask.Paint = function(self, w, h)
		paintAnimBtn(self, w, h, 'ЗАМАСКИРОВАТЬСЯ')
	end
	zamask.DoClick = function()
		if not selected then
			chat.AddText('CLOUD Вы не выбрали привилегию, под которую хотите замаскироваться')
			return
		end
		net.Start('Cloud::Zamask')
			net.WriteString(selected)
		net.SendToServer()
	end

	local unmask = ui.Create('ui_button', fr)
	unmask:SetSize(rightW, sh(90))
	unmask:SetPos(rightX, sh(230))
	unmask.fillAnim = 0
	unmask:SetText('')
	unmask.Paint = function(self, w, h)
		paintAnimBtn(self, w, h, 'СНЯТЬ МАСКИРОВКУ')
	end
	unmask.DoClick = function()
		if not LocalPlayer():GetMaskedRank() then
			chat.AddText('CLOUD Вы и так не замаскированы')
			return
		end
		net.Start('Cloud::UnZamask')
		net.SendToServer()
	end

	local closeBtn = ui.Create('ui_button', fr)
	closeBtn:SetSize(rightW, sh(60))
	closeBtn:SetPos(rightX, sh(340))
	closeBtn.fillAnim = 0
	closeBtn:SetText('')
	closeBtn.Paint = function(self, w, h)
		paintAnimBtn(self, w, h, 'ЗАКРЫТЬ МЕНЮ')
	end
	closeBtn.DoClick = function()
		fr:Close()
	end

	local frpnl = ui.Create('DPanel', fr)
	frpnl:SetPos(0, sh(30))
	frpnl:SetSize(sw(290), sh(470))
	frpnl.Paint = nil

	local scroll = ui.Create('DScrollPanel', frpnl)
	scroll:Dock(FILL)
	scroll:GetCanvas():DockPadding(0, sh(10), 0, sh(10))
	scroll.Paint = nil
	scroll:GetCanvas().Paint = nil

	local bar = scroll:GetVBar()
	bar.Paint = nil
	bar.btnUp.Paint = nil
	bar.btnDown.Paint = nil
	bar.btnGrip.Paint = nil

	for _, v in ipairs(sorted) do
		local btn = ui.Create('ui_button', scroll)
		btn:SetTall(sh(40))
		btn:Dock(TOP)
		btn:DockMargin(sw(10), 0, sw(20), sh(10))
		btn:SetText('')
		btn.fillAnim = 0

		btn.Paint = function(self, w, h)
			self.fillAnim = Lerp(FrameTime() * 7, self.fillAnim, self:IsHovered() and 1 or 0)
			drawbox(6, 0, 0, w, h, colBtn)
			if self.fillAnim > 0.001 then
				drawbox(6, 0, h * (1 - self.fillAnim), w, h * self.fillAnim, colHover)
			end
			draw.SimpleText(v.name, 'Cloud::HideMe', sw(14), h * 0.5, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if LocalPlayer():GetMaskedRank() and v.name == LocalPlayer():GetFakeRank() then
				drawoutlined(6, 0, 0, w, h, colActiveOutline, 2)
			elseif v.name == selected then
				drawoutlined(6, 0, 0, w, h, colSelectOutline, 2)
			end
		end

		btn.DoClick = function()
			selected = v.name
		end

		scroll:AddItem(btn)
	end
end

concommand.Add('hideme', function(pl)
	if not IsValid(pl) or not pl:IsRoot() then return end
	hidemenu()
end)

