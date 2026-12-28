


local VoteVGUI = {}
local QuestionVGUI = {}
local PanelNum = 0
local LetterWritePanel

local function s(y)
    local scrW, scrH = ScrW(), ScrH()

    return math.Round(y * math.min(scrW, scrH) / 1080)
end

-- local blur = Material("pp/blurscreen")
-- function draw.Blur(panel, amount)
-- 	local x, y = panel:LocalToScreen(0, 0)
-- 	local scrW, scrH = ScrW(), ScrH()
-- 	surface.SetDrawColor(255, 255, 255)
-- 	surface.SetMaterial(blur)

-- 	for i = 1, 3 do
-- 		blur:SetFloat("$blur", (i / 3) * (amount or 6))
-- 		blur:Recompute()
-- 		render.UpdateScreenEffectTexture()
-- 		surface.DrawTexturedRect(x * -1, y * -1, scrW, scrH)
-- 	end
-- end

local mat_l = Material( 'sincopa/jhud/coin.png', 'smooth mips' )
local mat_l2 = Material( 'sincopa/jhud/coin2.png', 'smooth mips' )

local col = {
	w = Color(255,255,255);
	
	b = Color(30, 30, 30, 200);
}

local function Image(x, y, w, h, mat, col)
	surface.SetDrawColor( col )
	surface.SetMaterial( mat )
	surface.DrawTexturedRect( x, y, w, h )
end

local function MsgDoVote(msg)
	if LocalPlayer():IsBanned() then return end
	local chatx, chaty = chat.GetChatBoxPos()
	local chatw, chath = chat.GetChatBoxSize()
	local x = chatx + chatw + 5
	local question = net.ReadString() or 'sosal'
	local voteid = net.ReadShort() or 'sosal'
	local timeleft = net.ReadFloat() or 20
	local steamid = net.ReadString() or Entity(1):SteamID()

	if timeleft == 0 then
		timeleft = 100
	end

	local OldTime = CurTime()
	if not IsValid(LocalPlayer()) then return end -- Sent right before player initialisation
	LocalPlayer():EmitSound("Town.d1_town_02_elevbell1", 100, 100)

	local scrw = ScrW()

	local panel = vgui.Create("EditablePanel")
	panel:SetSize( s(400), s(200) )
	panel:SetPos( scrw + panel:GetWide(), s(400) )
	panel:MoveTo( scrw - panel:GetWide() - s(10), s(400) + PanelNum, 0.4, 0, 1 )

	function panel:Close()
		PanelNum = PanelNum - s(200)
		VoteVGUI[voteid .. "vote"] = nil
		local num = 5

		for k, v in SortedPairs(VoteVGUI) do
			v:SetPos(num, ScrH() - 145)
			num = num + s(200)
		end

		for k, v in SortedPairs(QuestionVGUI) do
			v:SetPos(num, ScrH() - 145)
			num = num + 302.5
		end

		self:Remove()
	end

	function panel:Think()
		if timeleft - (CurTime() - OldTime) <= 0 then
			panel:Close()
		end
	end

	panel.Paint = function(self, w, h)
		-- draw.Blur(self, 5)
		DrawRoundedBox( s(15), s(40), s(20), w - s(20) - s(40), h - s(20), col.b )
		
		draw.SimpleText( 'Голосование!', 'hFont6', w*0.5, s(30), col.w, 1, 3 )
	end

	panel:SetKeyboardInputEnabled(false)
	panel:SetMouseInputEnabled(true)
	panel:SetVisible(true)

	for i = 20, string.len(question), 39 do
		if not string.find(string.sub(question, i - 20, i), "\n", 1, true) then
			question = string.sub(question, 1, i) .. "\n" .. string.sub(question, i + 1, string.len(question))
		end
	end

	local label = ui.Create("DLabel", panel)

	label:SetText(question)
	label:SetFont('hFont4')
	label:SizeToContents()
	label:SetPos( s(75), s(70) )
	local nextHeight = label:GetTall() > 78 and label:GetTall() - 78 or 0 -- make panel taller for divider and buttons
	panel:SetTall(panel:GetTall() + nextHeight)

	local ybutton = vgui.Create("DButton", panel)
	ybutton:SetSize(panel:GetWide() * 0.5 - s(1) - s(40), s(60))
	ybutton:SetPos( s(40), panel:GetTall() - ybutton:GetTall() )
	-- ybutton:SetCommand("!")
	ybutton:SetText("")

	ybutton.DoClick = function()
		LocalPlayer():ConCommand("vote " .. voteid .. " yea\n")
		panel:Close()
	end

	ybutton.Paint = function( self, w, h)
		DrawRoundedBoxEx( s(12), 0, 0, w, h, col.b, false, false, true, false )
		draw.SimpleText( 'Принять', 'hFont', w*0.5, h*0.5, col.w, 1, 1 )
	end

	local nbutton = vgui.Create("ui_button", panel)
	nbutton:SetSize(panel:GetWide() * 0.5 - s(20), s(60))
	nbutton:SetPos( panel:GetWide() * 0.5 + s(1), panel:GetTall() - nbutton:GetTall() )
	-- nbutton:SetCommand("!")
	nbutton:SetText("")

	nbutton.DoClick = function()
		LocalPlayer():ConCommand("vote " .. voteid .. " nay\n")
		panel:Close()
	end

	nbutton.Paint = function( self, w, h)
		DrawRoundedBoxEx( s(12), 0, 0, w, h, col.b, false, false, false, true )
		draw.SimpleText( 'Закрыть', 'hFont', w*0.5, h*0.5, col.w, 1, 1 )
	end

	-- if LocalPlayer():IsAdmin() then
	-- 	local nbutton = ui.Create("ui_button", panel)
	-- 	nbutton:SetSize(panel:GetWide() / 2 - 15, 28)
	-- 	nbutton:SetPos(panel:GetWide() - nbutton:GetWide(), 0)
	-- 	nbutton:SetCommand("!")
	-- 	nbutton:SetText("Отмена")

	-- 	nbutton.DoClick = function()
	-- 		RunConsoleCommand('ba', 'denyvote', steamid)
	-- 		panel:Close()
	-- 	end

	-- 	nbutton.Paint = function(self, w, h)
	-- 		draw.RoundedBox(5, 0, 0, w, h, (self.Hovered and ui.col.CloseHovered or ui.col.CloseBackground))
	-- 	end

	-- 	nbutton:SetTextColor(ui.col.Close)
	-- end

	PanelNum = PanelNum + s(200)
	VoteVGUI[voteid .. "vote"] = panel
end
net.Receive("DoVote", MsgDoVote)

-- umsg.Start("DoVote", Entity( 1 ) ) umsg.String('The mayor has started a lottery for citizen participation: 1.000.000$') umsg.Short(1) umsg.Float(20) umsg.String(Entity( 2 ):SteamID()) umsg.End()

local function KillVoteVGUI(msg)
	local id = net.ReadShort()

	if VoteVGUI[id .. "vote"] and VoteVGUI[id .. "vote"]:IsValid() then
		VoteVGUI[id .. "vote"]:Close()
	end
end

net.Receive("KillVoteVGUI", KillVoteVGUI)

net("DoQuestion", function()
	local chatx, chaty = chat.GetChatBoxPos()
	local chatw, chath = chat.GetChatBoxSize()
	local x = chatx + chatw + 5
	local question = net.ReadString()
	local quesid = net.ReadString()
	local timeleft = net.ReadFloat()

	if timeleft == 0 then
		timeleft = 100
	end

	local OldTime = CurTime()
	LocalPlayer():EmitSound("Town.d1_town_02_elevbell1", 100, 100)
	local panel = ui.Create("ui_frame")
	panel:SetPos(0, ScrH() - 145)
	panel:MoveTo(x + PanelNum, ScrH() - 145, 0.15, 0, 1)
	panel:SetSize(300, 140)
	panel:SetSizable(false)
	panel:SetKeyboardInputEnabled(false)
	panel:SetMouseInputEnabled(true)
	panel:SetVisible(true)
	panel:ShowCloseButton(false)

	function panel:Close()
		PanelNum = PanelNum - 302.5
		QuestionVGUI[quesid .. "ques"] = nil
		local num = 5

		for k, v in SortedPairs(VoteVGUI) do
			v:SetPos(num, ScrH() - 145)
			num = num + 142.5
		end

		for k, v in SortedPairs(QuestionVGUI) do
			v:SetPos(num, ScrH() - 145)
			num = num + 302.5
		end

		self:Remove()
	end
	local q = ui.col.SUP:Copy()
	q.a = 25
	function panel:Think()
		self:SetTitle("Время: " .. tostring(math.Clamp(math.ceil(timeleft - (CurTime() - OldTime)), 0, 9999)))

		if timeleft - (CurTime() - OldTime) <= 0 then
			panel:Close()
		end
	end


	local label = ui.Create("DLabel")
	label:SetParent(panel)
	label:SetPos(5, 35)
	label:SetText(question)
	label:SetFont('ui.18')
	label:SizeToContents()

	local ybutton = ui.Create("ui_button")
	ybutton:SetParent(panel)
	ybutton:SetPos(5, panel:GetTall() - 30)
	ybutton:SetSize(panel:GetWide() / 2 - 7.5, 25)
	ybutton:SetText("Да(F1)")
	ybutton:SetVisible(true)

	ybutton.DoClick = function()
		LocalPlayer():ConCommand("ans " .. quesid .. " 1\n")
		panel:Close()
	end
	ybutton.Think = function()
		if input.IsKeyDown(KEY_F1) then
		LocalPlayer():ConCommand("ans " .. quesid .. " 1\n")
		panel:Close()
		end
	end
	local nbutton = ui.Create("ui_button")
	nbutton:SetParent(panel)
	nbutton:SetPos(panel:GetWide() / 2 + 2.5, panel:GetTall() - 30)
	nbutton:SetSize(panel:GetWide() / 2 - 7.5, 25)
	nbutton:SetText("Нет(F2)")
	nbutton:SetVisible(true)

	nbutton.DoClick = function()
		LocalPlayer():ConCommand("ans " .. quesid .. " 2\n")
		panel:Close()
	end
	nbutton.Think = function()
		if input.IsKeyDown(KEY_F2) then
		LocalPlayer():ConCommand("ans " .. quesid .. " 2\n")
		panel:Close()
		end
	end
	PanelNum = PanelNum + 302.5
	QuestionVGUI[quesid .. "ques"] = panel
end)

net("KillQuestionVGUI", function()
	local id = net.ReadString()

	if QuestionVGUI[id .. "ques"] and QuestionVGUI[id .. "ques"]:IsValid() then
		QuestionVGUI[id .. "ques"]:Close()
	end
end)

local function DoVoteAnswerQuestion(ply, cmd, args)
	if not args[1] then return end
	local vote = 0

	if tonumber(args[1]) == 1 or string.lower(args[1]) == "yes" or string.lower(args[1]) == "true" then
		vote = 1
	end

	for k, v in pairs(VoteVGUI) do
		if Valiui_panel(v) then
			local ID = string.sub(k, 1, -5)
			VoteVGUI[k]:Close()
			RunConsoleCommand("vote", ID, vote)

			return
		end
	end

	for k, v in pairs(QuestionVGUI) do
		if Valiui_panel(v) then
			local ID = string.sub(k, 1, -5)
			QuestionVGUI[k]:Close()
			RunConsoleCommand("ans", ID, vote)

			return
		end
	end
end

concommand.Add("rp_vote", DoVoteAnswerQuestion)



