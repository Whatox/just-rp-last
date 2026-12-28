-- "gamemodes\\darkrp\\gamemode\\modules\\rp_gunstall\\gunstall_cl.lua"
-- Retrieved by https://github.com/lewisclark/glua-steal
rp.gunstall = rp.gunstall or {}
local G = rp.gunstall

local RNDX = include("autorun/client/rndx.lua")

local function openPricePrompt(title, defaultVal, minP, maxP, onConfirm)
	local J = rp.justui
	if not J then return end
	local s, C = J.s, J.col
	minP = minP or G.HandMinPrice
	maxP = maxP or G.HandMaxPrice

	local p = vgui.Create("EditablePanel")
	p:SetSize(s(440), s(236))
	p:Center()
	p:MakePopup()
	p:SetAlpha(0)
	p:AlphaTo(255, 0.15)
	p.Paint = function(_, w, h)
		RNDX.DrawBlur(0, 0, w, h, nil, s(12), s(12), s(12), s(12))
		RNDX.Draw(12, 0, 0, w, h, C.bg)
		RNDX.DrawOutlined(12, 0, 0, w, h, C.line, 1)
		RNDX.Draw(8, s(20), s(18), s(38), s(38), ColorAlpha(C.red, 32))
		J.Icon("coins", s(29), s(27), s(20), C.red)
		draw.SimpleText(title, "rpJust.18", s(70), s(28), C.white, 0, 1)
		draw.SimpleText("Цена за 1 шт.: от " .. J.Money(minP) .. " до " .. J.Money(maxP), "rpJust.14", s(70), s(50), C.grey, 0, 1)
	end
	local ent = J.Entry(p, "Введите цену за 1 шт...", true)
	ent:SetPos(s(22), s(82))
	ent:SetSize(s(396), s(48))
	ent:SetValue(tostring(math.Clamp(defaultVal or minP, minP, maxP)))

	local ok = J.Button(p, "Подтвердить", "checkcircle", nil, function()
		local n = tonumber(ent:GetValue())
		if n then onConfirm(math.Clamp(math.floor(n), minP, maxP)) end
		if IsValid(p) then p:Remove() end
	end, C.green, "rpJust.16")
	ok:SetPos(s(22), s(152))
	ok:SetSize(s(192), s(46))

	local cancel = J.Button(p, "Отмена", "crosscircle", nil, function()
		if IsValid(p) then p:Remove() end
	end, C.red, "rpJust.16")
	cancel:SetPos(s(226), s(152))
	cancel:SetSize(s(192), s(46))
end

net.Receive("rp.gunstall.Open", function()
	local ent = net.ReadEntity()
	local isOwner = net.ReadBool()
	local ownerName = net.ReadString()
	local len = net.ReadUInt(32)
	local raw = util.Decompress(net.ReadData(len)) or "[]"
	local stock = util.JSONToTable(raw) or {}

	local J = rp.justui
	if not J then return end
	local s, C = J.s, J.col
	local W, H = s(840), s(620)
	local f = J.Frame("Оружейная лавка", "Владелец: " .. ownerName .. " · Цены указаны за 1 единицу", W, H)

	local tab = 1
	local body = f:Add("DPanel")
	body:SetPos(s(28), s(isOwner and 158 or 104))
	body:SetSize(W - s(56), H - s(isOwner and 186 or 132))
	body.Paint = function() end

	local function buildContent()
		body:Clear()
		local scroll = body:Add("DScrollPanel")
		scroll:Dock(FILL)
		J.StyleScroll(scroll)

		local listW = body:GetWide() - s(16)

		if not isOwner or tab == 1 then
			if #stock == 0 then
				local empty = scroll:Add("DPanel")
				empty:SetSize(listW, s(220))
				empty.Paint = function(_, w, h)
					RNDX.Draw(12, 0, 0, w, h, C.card)
					RNDX.DrawOutlined(12, 0, 0, w, h, C.line, 1)
					J.Icon("boxopen", w / 2 - s(26), h / 2 - s(46), s(52), C.dim)
					draw.SimpleText("На витрине пока нет оружия", "rpJust.20", w / 2, h / 2 + s(24), C.grey, 1, 1)
					if isOwner then
						draw.SimpleText("Перейдите во вкладку «Выставить товар», чтобы пополнить лавку", "rpJust.14", w / 2, h / 2 + s(50), C.dim, 1, 1)
					end
				end
				return
			end

			for idx, it in ipairs(stock) do
				local row = scroll:Add("DPanel")
				row:Dock(TOP)
				row:DockMargin(0, 0, s(8), s(10))
				row:SetTall(s(86))
				row.Paint = function(_, w, h)
					RNDX.Draw(10, 0, 0, w, h, C.card)
					RNDX.DrawOutlined(10, 0, 0, w, h, C.line, 1)
					RNDX.Draw(8, s(12), s(11), s(64), s(64), Color(16, 16, 18, 220))
					RNDX.DrawOutlined(8, s(12), s(11), s(64), s(64), C.line, 1)

					J.Icon("gun", s(90), s(20), s(18), C.red)
					draw.SimpleText(it.name or it.class, "rpJust.18", s(116), s(29), C.white, 0, 1)

					J.Icon("boxopen", s(90), s(50), s(15), C.grey)
					draw.SimpleText("В наличии: " .. (it.count or 1) .. " шт.", "rpJust.14", s(112), s(57), C.grey, 0, 1)

					local px = w - s(isOwner and 262 or 168)
					draw.SimpleText(J.Money(it.price), "rpJust.20", px, s(32), C.green, 2, 1)
					draw.SimpleText("за 1 шт.", "rpJust.12", px, s(56), C.dim, 2, 1)
				end

				local icon = row:Add("SpawnIcon")
				icon:SetPos(s(12), s(11))
				icon:SetSize(s(64), s(64))
				icon:SetModel(it.model or "models/weapons/w_rif_ak47.mdl")
				icon:SetMouseInputEnabled(false)

				if isOwner then
					local minP, maxP = G.GetPriceBounds(it.class)
					local editBtn = J.Button(row, "Цена", "pen", nil, function()
						openPricePrompt("Цена: " .. it.name, it.price, minP, maxP, function(newP)
							net.Start("rp.gunstall.SetPrice")
								net.WriteEntity(ent)
								net.WriteUInt(idx, 8)
								net.WriteUInt(newP, 32)
							net.SendToServer()
						end)
					end, C.red, "rpJust.16")
					editBtn:SetSize(s(110), s(44))
					editBtn:SetPos(listW - s(248), s(21))

					local remBtn = J.Button(row, "Забрать", "boxopen", nil, function()
						net.Start("rp.gunstall.RemoveItem")
							net.WriteEntity(ent)
							net.WriteUInt(idx, 8)
						net.SendToServer()
					end, C.card2, "rpJust.16")
					remBtn:SetSize(s(122), s(44))
					remBtn:SetPos(listW - s(130), s(21))
				else
					local buyBtn = J.Button(row, "Купить", "wallet", function()
						return LocalPlayer():CanAfford(it.price)
					end, function()
						net.Start("rp.gunstall.Buy")
							net.WriteEntity(ent)
							net.WriteUInt(idx, 8)
						net.SendToServer()
					end, C.green, "rpJust.16")
					buyBtn:SetSize(s(140), s(46))
					buyBtn:SetPos(listW - s(152), s(20))
				end
			end
		else
			local handBtn = J.Button(scroll, "Выставить оружие из рук (1 шт.)", "plus", nil, function()
				local wep = LocalPlayer():GetActiveWeapon()
				local cls = IsValid(wep) and wep:GetClass() or nil
				local minP, maxP = G.GetPriceBounds(cls)
				openPricePrompt("Оружие из рук", minP, minP, maxP, function(pr)
					net.Start("rp.gunstall.StockHand")
						net.WriteEntity(ent)
						net.WriteUInt(pr, 32)
					net.SendToServer()
				end)
			end, C.red, "rpJust.18")
			handBtn:Dock(TOP)
			handBtn:DockMargin(0, 0, s(8), s(14))
			handBtn:SetTall(s(50))

			for _, item in ipairs(G.GetCatalog()) do
				local row = scroll:Add("DPanel")
				row:Dock(TOP)
				row:DockMargin(0, 0, s(8), s(10))
				row:SetTall(s(84))
				row.Paint = function(_, w, h)
					RNDX.Draw(10, 0, 0, w, h, C.card)
					RNDX.DrawOutlined(10, 0, 0, w, h, C.line, 1)
					RNDX.Draw(8, s(12), s(10), s(64), s(64), Color(16, 16, 18, 220))
					RNDX.DrawOutlined(8, s(12), s(10), s(64), s(64), C.line, 1)

					J.Icon("gun", s(90), s(18), s(18), C.red)
					draw.SimpleText(item.name, "rpJust.18", s(116), s(27), C.white, 0, 1)

					J.Icon("coins", s(90), s(48), s(15), C.yellow)
					draw.SimpleText("Закуп за 1 шт.: " .. J.Money(item.wholesale), "rpJust.14", s(112), s(56), C.yellow, 0, 1)
				end

				local icon = row:Add("SpawnIcon")
				icon:SetPos(s(12), s(10))
				icon:SetSize(s(64), s(64))
				icon:SetModel(item.model)
				icon:SetMouseInputEnabled(false)

				local addBtn = J.Button(row, "Закупить и выставить", "plus", function()
					return LocalPlayer():CanAfford(item.wholesale)
				end, function()
					openPricePrompt(item.name, item.recSell, item.minSell, item.maxSell, function(pr)
						net.Start("rp.gunstall.StockCatalog")
							net.WriteEntity(ent)
							net.WriteString(item.class)
							net.WriteUInt(pr, 32)
						net.SendToServer()
					end)
				end, C.green, "rpJust.16")
				addBtn:SetSize(s(226), s(44))
				addBtn:SetPos(listW - s(238), s(20))
			end
		end
	end

	if isOwner then
		local t1 = J.Button(f, "Витрина (" .. #stock .. ")", "gun", nil, function() tab = 1 buildContent() end, C.red, "rpJust.16")
		t1:SetPos(s(28), s(98))
		t1:SetSize(s(190), s(44))

		local t2 = J.Button(f, "Выставить товар", "plus", nil, function() tab = 2 buildContent() end, C.green, "rpJust.16")
		t2:SetPos(s(228), s(98))
		t2:SetSize(s(220), s(44))
	end

	buildContent()
end)
