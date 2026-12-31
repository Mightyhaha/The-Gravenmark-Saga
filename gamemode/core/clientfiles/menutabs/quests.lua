PANEL = {}
PANEL.ItemIconSize = 39

function PANEL:Init()
	self.QuestList = CreateGenericList(self, 2, false, true)
	self.QuestDescription = CreateGenericList(self, 5, false, true)
	self.QuestDescription:SetSpacing(1)
	self:Refresh()
end

function PANEL:PerformLayout()
	self.QuestList:SetPos(0, 0)
	self.QuestList:SetSize(math.floor(self:GetWide() * 0.4), self:GetTall())
	self.QuestDescription:SetPos(self.QuestList:GetWide() + 5, 0)
	self.QuestDescription:SetSize(self:GetWide() - self.QuestList:GetWide() - 5, self:GetTall())
end

local function SortQuests(strA, strB)
	local tblA, tblB = QuestTable(strA), QuestTable(strB)
	if (tblA.Level or 0) ~= (tblB.Level or 0) then return (tblA.Level or 0) < (tblB.Level or 0) end
	if (tblA.PrintName or strA) ~= (tblB.PrintName or strB) then return (tblA.PrintName or strA) < (tblB.PrintName or strB) end
	return strA < strB
end

function PANEL:AddQuestRow(strQuest, strDesc, intAlpha)
	local tblQuest = QuestTable(strQuest)
	local Row = vgui.Create("FListItem")
	Row:SetHeaderSize(20)
	Row:SetFont("UD_ThemeLabel")
	Row:SetNameText(tblQuest.PrintName or strQuest)
	Row:SetDescText(strDesc)
	if intAlpha then Row:SetAlpha(intAlpha) end
	Row.DoClick = function() self:SelectQuest(strQuest) end
	self.QuestList:AddItem(Row)
end

function PANEL:SelectQuest(strQuest)
	self.Selected = strQuest
	GAMEMODE:FillQuestDescription(self.QuestDescription, strQuest, self.ItemIconSize)
end

function PANEL:Refresh()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.Data or not GAMEMODE.FillQuestDescription then return end
	self.QuestList:Clear()
	local tblActive, tblDone = {}, {}
	for strQuest, Info in pairs(ply.Data.Quests or {}) do
		if QuestTable(strQuest) then
			table.insert(Info.Done and tblDone or tblActive, strQuest)
		end
	end
	table.sort(tblActive, SortQuests)
	table.sort(tblDone, SortQuests)
	self.QuestList:AddItem(CreateGenericLabel(nil, "UD_ThemeLabel", "Active quests (" .. #tblActive .. ")", Theme.Ink))
	if #tblActive == 0 then
		self.QuestList:AddItem(CreateGenericLabel(nil, nil, "No quests right now. Talk to the people of the realm to find work.", Theme.InkSoft))
	end
	for _, strQuest in ipairs(tblActive) do
		local tblQuest = QuestTable(strQuest)
		local strDesc = "Level " .. (tblQuest.Level or 1)
		if ply:HasMetQuestObjectives(strQuest) then
			strDesc = tblQuest.TurnInNPC and ("Speak to " .. GAMEMODE:GetQuestTurnInName(tblQuest)) or "Ready to turn in"
			if not ply:HasRoomForQuestReward(strQuest) then strDesc = strDesc .. " (pack full)" end
		end
		self:AddQuestRow(strQuest, strDesc)
	end
	if #tblDone > 0 then
		self.QuestList:AddItem(CreateGenericLabel(nil, "UD_ThemeLabel", "Completed (" .. #tblDone .. ")", Theme.Ink))
		for _, strQuest in ipairs(tblDone) do
			self:AddQuestRow(strQuest, "Completed", 150)
		end
	end
	local strShow = (self.Selected and ply:GetQuest(self.Selected)) and self.Selected or tblActive[1] or tblDone[1]
	if strShow then
		self:SelectQuest(strShow)
	else
		self.QuestDescription:Clear()
	end
end
vgui.Register("queststab", PANEL, "Panel")
