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

function PANEL:LoadQuests(Quests, NPCName)
	Quests = self.QuestTable or Quests
	self.QuestTable = Quests
	self.NPCName = self.NPCName or NPCName
	self.QuestList:Clear()
	for _, quest in pairs(Quests) do
		local QuestTable = QuestTable(quest)
		if not QuestTable.QuestNeeded or (QuestTable.QuestNeeded and LocalPlayer():HasCompletedQuest(QuestTable.QuestNeeded)) then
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
end

function PANEL:SellectQuest(Quest)
	self.QuestDescription:Clear()
	local quest = QuestTable(Quest)
	local PlayerQuestTable = LocalPlayer():GetQuest(Quest) or {}
	if not quest or not PlayerQuestTable then return end
	self.QuestDescription:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", quest.PrintName, Theme.Ink))
	self.QuestDescription:AddItem(CreateGenericLabel(nil, "UD_ThemeBody", quest.Story, Theme.Ink))
	if PlayerQuestTable.Done and quest.TurnInStory then
		self.QuestDescription:AddItem(CreateGenericLabel(nil, "UD_ThemeBody", quest.TurnInStory, Theme.Ink))
	end
	for NPC, Amount in pairs(quest.Kill or {}) do
		local NPCTable = NPCTable(NPC)
		local KillTable = PlayerQuestTable.Kills or {}
		local KillsGot = KillTable[NPC] or 0
		local Text = "Kill " .. math.Clamp(KillsGot, 0, Amount) .. "/" .. Amount .. " " .. NPCTable.PrintName
		if PlayerQuestTable.Done or KillsGot >= Amount then Text = Text .. " (Done)" end
		self.QuestDescription:AddItem(ObjectiveLabel(Text))
	end
	for Item, Amount in pairs(quest.ObtainItems or {}) do
		local ItemTable = ItemTable(Item)
		local ItemsGot = LocalPlayer():GetItem(Item) or 0
		local Text = "Get " .. math.Clamp(ItemsGot, 0, Amount) .. "/" .. Amount .. " " .. ItemTable.PrintName
		if PlayerQuestTable.Done or ItemsGot >= Amount then Text = Text .. " (Done)" end
		self.QuestDescription:AddItem(ObjectiveLabel(Text))
	end
	for intStep, Step in ipairs(quest.Route or {}) do
		local Text = Step.Text
		if PlayerQuestTable.Done or intStep <= (tonumber(PlayerQuestTable.Route) or 0) then Text = Text .. " (Done)" end
		self.QuestDescription:AddItem(ObjectiveLabel(Text))
	end
	if quest.TurnInNPC then
		local Text = "Speak to " .. TurnInName(quest)
		if PlayerQuestTable.Done then Text = Text .. " (Done)" end
		self.QuestDescription:AddItem(ObjectiveLabel(Text))
	end
	self.QuestDescription:AddItem(CreateGenericLabel(nil, "UD_ThemeLabel", "Rewards:", Theme.Ink))
	if (quest.GainedExp or 0) > 0 then
		self.QuestDescription:AddItem(CreateGenericLabel(nil, nil, quest.GainedExp .. " Exp", Theme.InkSoft))
	end
	for Master, Amount in SortedPairs(quest.GainedMasters or {}) do
		local MasterTable = MasterTable(Master)
		self.QuestDescription:AddItem(CreateGenericLabel(nil, nil, Amount .. " " .. (MasterTable and MasterTable.PrintName or Master) .. " exp", Theme.InkSoft))
	end
	local ItemReward = nil
	for Item, Amount in pairs(quest.GainedItems or {}) do
		if not ItemReward then
			ItemReward = CreateGenericList(nil, 1, true, false)
			ItemReward:SetTall(self.ItemIconSize + 2)
			ItemReward.Paint = function() end
			self.QuestDescription:AddItem(ItemReward)
		end
		local ItemTable = ItemTable(Item)
		local Item = vgui.Create("FIconItem")
		Item:SetSize(self.ItemIconSize, self.ItemIconSize)
		Item:SetItem(ItemTable, Amount, "")
		Item:SetDragable(false)
		ItemReward:AddItem(Item)
	end

	self.QuestDescription:InvalidateLayout()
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