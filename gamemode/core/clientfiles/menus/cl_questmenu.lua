GM.QuestMenu = nil
PANEL = {}
PANEL.Frame = nil
PANEL.QuestList = nil
PANEL.QuestDescription = nil
PANEL.ItemIconSize = 39

function PANEL:Init()
	self.Frame = CreateGenericFrame("Quest Menu", false, true)
	self.Frame.InternalClose = self.Frame.Close
	self.Frame.Close = function()
		self.Frame:InternalClose()
		if GAMEMODE.QuestMenu == self then GAMEMODE.QuestMenu = nil end
		self:Remove()
	end
	self.Frame:MakePopup()

	self.QuestList = CreateGenericList(self.Frame, 2, false, true)
	self.QuestDescription = CreateGenericList(self.Frame, 5, false, true)
	self.QuestDescription:SetSpacing(1)

	self:PerformLayout()
end

local function ObjectiveLabel(Text)
	return CreateGenericLabel(nil, "UD_ThemeLabel", Text, string.EndsWith(Text, "(Done)") and Theme.InkGreen or Theme.InkSoft)
end

local function TurnInName(QuestTable)
	local NPCTable = QuestTable.TurnInNPC and NPCTable(QuestTable.TurnInNPC)
	return NPCTable and NPCTable.PrintName or QuestTable.TurnInNPC
end

function GM:GetQuestTurnInName(QuestTable)
	return TurnInName(QuestTable)
end

local function QuestRank(strQuest, strNPC)
	local ply = LocalPlayer()
	local tblQuest = QuestTable(strQuest)
	local Info = ply:GetQuest(strQuest)
	if Info and Info.Done then return 5 end
	if Info then
		if (not tblQuest.TurnInNPC or tblQuest.TurnInNPC == strNPC) and ply:HasMetQuestObjectives(strQuest) then return 1 end
		return 3
	end
	if ply:CanAcceptQuest(strQuest) then return 2 end
	return 4
end

function PANEL:LoadQuests(Quests, NPCName)
	Quests = self.QuestTable or Quests
	self.QuestTable = Quests
	self.NPCName = self.NPCName or NPCName
	self.QuestList:Clear()
	local Ordered = {}
	for _, quest in pairs(Quests) do
		local QuestTable = QuestTable(quest)
		if QuestTable and (not QuestTable.QuestNeeded or LocalPlayer():HasCompletedQuest(QuestTable.QuestNeeded)) then
			table.insert(Ordered, {Quest = quest, Rank = QuestRank(quest, self.NPCName), Index = #Ordered + 1})
		end
	end
	table.sort(Ordered, function(a, b)
		if a.Rank ~= b.Rank then return a.Rank < b.Rank end
		return a.Index < b.Index
	end)
	for _, Entry in ipairs(Ordered) do
		local quest = Entry.Quest
		local QuestTable = QuestTable(quest)
		do
			local questbutton = vgui.Create("FListItem")
			questbutton:SetHeaderSize(20)
			questbutton:SetFont("UD_ThemeLabel")
			questbutton:SetNameText(QuestTable.PrintName)
			questbutton:SetDescText("Level " .. QuestTable.Level .. "+")
			questbutton.DoClick = function() self:SellectQuest(quest) end
			if LocalPlayer():CanAcceptQuest(quest) then
				questbutton:AddButton("gui/accept", "Accept Quest", function() RunConsoleCommand("UD_AcceptQuest", quest) end)
			else
				if LocalPlayer():GetQuest(quest) then
					if LocalPlayer():GetQuest(quest).Done then
						questbutton:SetDescText("Completed")
					elseif QuestTable.TurnInNPC and QuestTable.TurnInNPC ~= self.NPCName then
						local TurnInButton = questbutton:AddButton("gui/arrow_in", "Turn in to " .. TurnInName(QuestTable), function() end)
						TurnInButton:SetAlpha(100)
					else
						if LocalPlayer():CanTurnInQuest(quest) then
							questbutton:AddButton("gui/arrow_in", "Turn in quest", function()
								RunConsoleCommand("UD_TurnInQuest", quest)
								self:SellectQuest(quest)
							end)
						elseif LocalPlayer():HasMetQuestObjectives(quest) then
							local TurnInButton = questbutton:AddButton("gui/arrow_in", "Pack too full: free up " .. LocalPlayer():QuestRewardOverweight(quest) .. " weight", function()
								RunConsoleCommand("UD_TurnInQuest", quest)
								self:SellectQuest(quest)
							end)
							TurnInButton:SetAlpha(100)
						else
							local TurnInButton = questbutton:AddButton("gui/arrow_in", "Complete the quest first!", function() end)
							TurnInButton:SetAlpha(100)
						end
					end
				else
					questbutton:SetAlpha(100)
				end
			end
			self.QuestList:AddItem(questbutton)
		end
	end
	local strShow = self.SelectedQuest or (Ordered[1] and Ordered[1].Quest)
	if strShow then self:SellectQuest(strShow) end
end

function PANEL:SellectQuest(Quest)
	self.SelectedQuest = Quest
	GAMEMODE:FillQuestDescription(self.QuestDescription, Quest, self.ItemIconSize)
end

function GM:FillQuestDescription(pnlList, Quest, intIconSize)
	pnlList:Clear()
	local quest = QuestTable(Quest)
	local PlayerQuestTable = LocalPlayer():GetQuest(Quest) or {}
	if not quest or not PlayerQuestTable then return end
	pnlList:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", quest.PrintName, Theme.Ink))
	pnlList:AddItem(CreateGenericLabel(nil, "UD_ThemeBody", quest.Story, Theme.Ink))
	if PlayerQuestTable.Done and quest.TurnInStory then
		pnlList:AddItem(CreateGenericLabel(nil, "UD_ThemeBody", quest.TurnInStory, Theme.Ink))
	end
	for NPC, Amount in pairs(quest.Kill or {}) do
		local NPCTable = NPCTable(NPC)
		local KillTable = PlayerQuestTable.Kills or {}
		local KillsGot = KillTable[NPC] or 0
		local Text = "Kill " .. math.Clamp(KillsGot, 0, Amount) .. "/" .. Amount .. " " .. (NPCTable and NPCTable.PrintName or NPC)
		if PlayerQuestTable.Done or KillsGot >= Amount then Text = Text .. " (Done)" end
		pnlList:AddItem(ObjectiveLabel(Text))
	end
	for Item, Amount in pairs(quest.ObtainItems or {}) do
		local ItemTable = ItemTable(Item)
		local ItemsGot = LocalPlayer():GetItem(Item) or 0
		local Text = "Get " .. math.Clamp(ItemsGot, 0, Amount) .. "/" .. Amount .. " " .. (ItemTable and ItemTable.PrintName or Item)
		if PlayerQuestTable.Done or ItemsGot >= Amount then Text = Text .. " (Done)" end
		pnlList:AddItem(ObjectiveLabel(Text))
	end
	for intStep, Step in ipairs(quest.Route or {}) do
		local Text = Step.Text
		if PlayerQuestTable.Done or intStep <= (tonumber(PlayerQuestTable.Route) or 0) then Text = Text .. " (Done)" end
		pnlList:AddItem(ObjectiveLabel(Text))
	end
	if quest.TurnInNPC then
		local Text = "Speak to " .. TurnInName(quest)
		if PlayerQuestTable.Done then Text = Text .. " (Done)" end
		pnlList:AddItem(ObjectiveLabel(Text))
	end
	if LocalPlayer():HasMetQuestObjectives(Quest) and not LocalPlayer():HasRoomForQuestReward(Quest) then
		pnlList:AddItem(CreateGenericLabel(nil, "UD_ThemeLabel", "Your pack is too full for the reward. Free up " .. LocalPlayer():QuestRewardOverweight(Quest) .. " weight first.", Theme.InkRed))
	end
	pnlList:AddItem(CreateGenericLabel(nil, "UD_ThemeLabel", "Rewards:", Theme.Ink))
	if (quest.GainedExp or 0) > 0 then
		pnlList:AddItem(CreateGenericLabel(nil, nil, quest.GainedExp .. " Exp", Theme.InkSoft))
	end
	for Master, Amount in SortedPairs(quest.GainedMasters or {}) do
		local MasterTable = MasterTable(Master)
		pnlList:AddItem(CreateGenericLabel(nil, nil, Amount .. " " .. (MasterTable and MasterTable.PrintName or Master) .. " exp", Theme.InkSoft))
	end
	local ItemReward = nil
	for Item, Amount in pairs(quest.GainedItems or {}) do
		if not ItemReward then
			ItemReward = CreateGenericList(nil, 1, true, false)
			ItemReward:SetTall(intIconSize + 2)
			ItemReward.Paint = function() end
			pnlList:AddItem(ItemReward)
		end
		local ItemTable = ItemTable(Item)
		local Item = vgui.Create("FIconItem")
		Item:SetSize(intIconSize, intIconSize)
		Item:SetItem(ItemTable, Amount, "none")
		Item:SetDragable(false)
		ItemReward:AddItem(Item)
	end

	pnlList:InvalidateLayout()
end

function PANEL:AddShopButton(strShop)
	self.ShopButton = CreateGenericButton(self.Frame, "Browse wares")
	self.ShopButton.DoClick = function()
		self.Frame:Close()
		RunConsoleCommand("UD_OpenShopMenu", strShop)
	end
	self:InvalidateLayout(true)
end

function PANEL:PerformLayout()
	self.Frame:SetPos(self:GetPos())
	self.Frame:SetSize(self:GetSize())

	local intButton = IsValid(self.ShopButton) and 28 or 0
	self.QuestList:SetPos(5, 25)
	self.QuestList:SetSize(self.Frame:GetWide() * 0.4, self.Frame:GetTall() - 30 - intButton)
	if IsValid(self.ShopButton) then
		self.ShopButton:SetPos(5, self.Frame:GetTall() - 27)
		self.ShopButton:SetSize(self.QuestList:GetWide(), 22)
	end
	self.QuestDescription:SetPos(self.QuestList:GetWide() + 10, 25)
	self.QuestDescription:SetSize(self.Frame:GetWide() - self.QuestList:GetWide() - 15, self.Frame:GetTall() - 30)
end
vgui.Register("questmenu", PANEL, "Panel")

concommand.Add("UD_OpenQuestMenu", function(ply, command, args)
	local npctab = NPCTable(args[1])
	if not npctab or not npctab.Quest then return end
	local Quests = table.Copy(npctab.Quest)
	for Quest, Info in pairs(LocalPlayer().Data and LocalPlayer().Data.Quests or {}) do
		local QuestTable = QuestTable(Quest)
		if QuestTable and QuestTable.TurnInNPC == args[1] and not Info.Done and not table.HasValue(Quests, Quest) then
			table.insert(Quests, 1, Quest)
		end
	end
	if IsValid(GAMEMODE.QuestMenu) then GAMEMODE.QuestMenu.Frame:Close() end
	GAMEMODE.QuestMenu = vgui.Create("questmenu")
	GAMEMODE.QuestMenu:SetSize(525, 320)
	GAMEMODE.QuestMenu:Center()
	GAMEMODE.QuestMenu:LoadQuests(Quests, args[1])
	if npctab.Shop then GAMEMODE.QuestMenu:AddShopButton(npctab.Shop) end
	Theme.PlaySound("page")
end)