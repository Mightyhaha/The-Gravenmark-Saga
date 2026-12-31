local Player = FindMetaTable("Player")
local QuestKillLevelGap = 10

function Player:AddQuest(strQuest, tblInfo)
	if not IsValid(self) then return end
	local tblQuestTable = QuestTable(strQuest)
	if not self:GetQuest(strQuest) and tblQuestTable then
		self.Data.Quests[strQuest] = {}
		local tblNewQuestTable = {}
		tblNewQuestTable.Done = false
		for strNPC, intToKill in pairs(tblQuestTable.Kill or {}) do
			tblNewQuestTable.Kills = tblNewQuestTable.Kills or {}
			tblNewQuestTable.Kills[strNPC] = 0
		end
		if tblQuestTable.Route then tblNewQuestTable.Route = 0 end
		self:UpdateQuest(strQuest, tblInfo or tblNewQuestTable)
	end
end

function Player:QuestItem(strItem)
	local tblItemTable = ItemTable(strItem)
	if not tblItemTable.QuestItem or self:GetQuest(tblItemTable.QuestItem) then
		if not self:HasCompletedQuest(tblItemTable.QuestItem) then
			return true
		end
		return false
	end
	return false
end

function Player:HasCompletedQuest(strQuest)
	if self:GetQuest(strQuest) and self:GetQuest(strQuest).Done then
		return true
	end
	return false
end

function Player:GetQuest(strQuest)
	if not IsValid(self) then return end
	self.Data.Quests = self.Data.Quests or {}
	return self.Data.Quests[strQuest]
end

function Player:UpdateQuest(strQuest, tblInfo)
	if not IsValid(self) then return end
	if self:GetQuest(strQuest) then
		table.Merge(self.Data.Quests[strQuest], tblInfo or self.Data.Quests[strQuest] or {})
		if SERVER then
			SendNetworkMessage("UD_UpdateQuest", self, {strQuest, tblInfo or self.Data.Quests[strQuest]})
			self:SaveGame()
		end
		if CLIENT and IsValid(GAMEMODE.QuestMenu) then
			GAMEMODE.QuestMenu:LoadQuests()
		end
		if CLIENT and GAMEMODE.MainMenu and IsValid(GAMEMODE.MainMenu.QuestsTab) then
			GAMEMODE.MainMenu.QuestsTab:Refresh()
		end
		return true
	end
	self:AddQuest(strQuest, tblInfo)
end

function Player:AddQuestKill(strNPC, intNPCLevel)
	if not IsValid(self) then return end
	local tblGivePlayers = {self}
	if #(self.Squad or {}) > 1 then tblGivePlayers = self.Squad end
	for _, ply in pairs(tblGivePlayers) do
		if IsValid(ply) and ply.Data then
			for strQuest, tblInfo in pairs(ply.Data.Quests or {}) do
				local tblQuestTable = QuestTable(strQuest)
				local intNeeded = tblQuestTable and tblQuestTable.Kill and tblQuestTable.Kill[strNPC]
				if intNeeded and not tblInfo.Done and (not intNPCLevel or intNPCLevel >= (tblQuestTable.Level or 0) - QuestKillLevelGap) then
					tblInfo.Kills = tblInfo.Kills or {}
					local intHave = tonumber(tblInfo.Kills[strNPC]) or 0
					if intHave < intNeeded then
						tblInfo.Kills[strNPC] = intHave + 1
						ply:UpdateQuest(strQuest, tblInfo)
						if ply.CheckQuestReady then ply:CheckQuestReady(strQuest) end
					end
				end
			end
		end
	end
end

function Player:GetRouteStep(strQuest)
	local tblQuestTable = QuestTable(strQuest)
	local tblInfo = self:GetQuest(strQuest)
	if not tblQuestTable or not tblQuestTable.Route or not tblInfo or tblInfo.Done then return end
	local intNext = (tonumber(tblInfo.Route) or 0) + 1
	if tblQuestTable.Route[intNext] then return intNext, tblQuestTable.Route[intNext] end
end

function Player:CanAcceptQuest(strQuest)
	if not IsValid(self) then return false end
	local tblQuestTable = QuestTable(strQuest)
	if tblQuestTable and self:GetLevel() >= tblQuestTable.Level and not self:GetQuest(strQuest) then
		if tblQuestTable.QuestNeeded and not self:HasCompletedQuest(tblQuestTable.QuestNeeded) then return false end
		return true
	end
	return false
end

function Player:HasMetQuestObjectives(strQuest)
	if not IsValid(self) then return false end
	local tblQuestTable = QuestTable(strQuest)
	local tblInfo = self:GetQuest(strQuest)
	if not tblQuestTable or not tblInfo or tblInfo.Done then return false end
	local tblKills = tblInfo.Kills or {}
	for strNPC, intKillAmount in pairs(tblQuestTable.Kill or {}) do
		if (tonumber(tblKills[strNPC]) or 0) < intKillAmount then return false end
	end
	for strItem, intAmountNeeded in pairs(tblQuestTable.ObtainItems or {}) do
		if not self:HasItem(strItem, intAmountNeeded) then return false end
	end
	return not self:GetRouteStep(strQuest)
end

function Player:HasRoomForQuestReward(strQuest)
	local tblQuestTable = QuestTable(strQuest)
	if not tblQuestTable then return false end
	local flFreed = self:TotalWeightOf(tblQuestTable.ObtainItems) - (self.Weight or 0)
	return self:HasRoomFor(tblQuestTable.GainedItems, -flFreed) == true
end

function Player:QuestRewardOverweight(strQuest)
	local tblQuestTable = QuestTable(strQuest)
	if not tblQuestTable then return 0 end
	local flFreed = self:TotalWeightOf(tblQuestTable.ObtainItems) - (self.Weight or 0)
	local flOver = self:TotalWeightOf(tblQuestTable.GainedItems) - flFreed - self:GetMaxWeight()
	return math.max(math.ceil(flOver * 10 - 0.001) / 10, 0)
end

function Player:CanTurnInQuest(strQuest)
	if not IsValid(self) then return false end
	return self:HasMetQuestObjectives(strQuest) and self:HasRoomForQuestReward(strQuest)
end

if SERVER then
	function KillNPC(npcTarget, plyKiller, weapon)
		if not (IsValid(plyKiller) and plyKiller:IsPlayer()) and IsValid(npcTarget.LastPlayerAttacker) then plyKiller = npcTarget.LastPlayerAttacker end
		if npcTarget:GetNWInt("level") > 0 and IsValid(plyKiller) and plyKiller:IsPlayer() then
			local tblNPCTable = NPCTable(npcTarget:GetNWString("npc"))
			if not tblNPCTable then return end
			plyKiller:AddQuestKill(npcTarget:GetNWString("npc"), npcTarget:GetNWInt("level"))
		end
	end
	hook.Add("OnNPCKilled", "KillNPC", KillNPC)

	local function NPCHandlesQuest(entNPC, strQuest, boolTurnIn)
		local strNPC = entNPC:GetNWString("npc")
		local tblNPC, tblQuest = NPCTable(strNPC), QuestTable(strQuest)
		if not tblNPC or not tblQuest then return false end
		if boolTurnIn and tblQuest.TurnInNPC then return tblQuest.TurnInNPC == strNPC end
		return istable(tblNPC.Quest) and table.HasValue(tblNPC.Quest, strQuest)
	end

	function Player:CheckQuestReady(strQuest)
		local tblInfo = self:GetQuest(strQuest)
		self.UD_QuestReadyShown = self.UD_QuestReadyShown or {}
		if not tblInfo or tblInfo.Done or not self:HasMetQuestObjectives(strQuest) then
			self.UD_QuestReadyShown[strQuest] = nil
			return
		end
		if self.UD_QuestReadyShown[strQuest] then return end
		self.UD_QuestReadyShown[strQuest] = true
		local tblQuest = QuestTable(strQuest)
		local strNPC = tblQuest.TurnInNPC
		if not strNPC then
			for strName, tblNPC in pairs(GAMEMODE.DataBase.NPCs) do
				if istable(tblNPC.Quest) and table.HasValue(tblNPC.Quest, strQuest) then
					strNPC = strName
					break
				end
			end
		end
		local tblNPC = strNPC and NPCTable(strNPC)
		local strText = (tblQuest.PrintName or strQuest) .. " is complete. Speak to " .. (tblNPC and tblNPC.PrintName or "the quest giver") .. "."
		if not self:HasRoomForQuestReward(strQuest) then
			strText = strText .. " Your pack is too full for the reward, so free up " .. self:QuestRewardOverweight(strQuest) .. " weight first."
		end
		self:CreateNotification(strText)
	end

	function Player:TurnInQuest(strQuest)
		if not IsValid(self) then return end
		if not IsValid(self.UseTarget) or not self.UseTarget.Quest or self.UseTarget:GetPos():Distance(self:GetPos()) > 100 then return end
		local tblQuestTable = QuestTable(strQuest)
		if not tblQuestTable then return end
		if not NPCHandlesQuest(self.UseTarget, strQuest, true) then return end
		if self:HasMetQuestObjectives(strQuest) and not self:HasRoomForQuestReward(strQuest) then
			self:CreateNotification("Your pack is too full for the reward. Free up " .. self:QuestRewardOverweight(strQuest) .. " weight first.")
			return
		end
		if self:CanTurnInQuest(strQuest) then
			self:TakeItems(tblQuestTable.ObtainItems)
			self:GiveItems(tblQuestTable.GainedItems)
			if tblQuestTable.GainedExp and tblQuestTable.GainedExp > 0 then
				self:GiveExp(tblQuestTable.GainedExp, true)
			end
			for strMaster, intExp in pairs(tblQuestTable.GainedMasters or {}) do
				if MasterTable(strMaster) then self:AddMaster(strMaster, intExp, true) end
			end
			self.Data.Quests[strQuest].Done = true
			self:UpdateQuest(strQuest)
			hook.Run("UD_Hook_QuestCompleted", self, strQuest)
			GAMEMODE:PlayNPCVoice(self.UseTarget, "objectivemet", self, true)
		end
	end
	concommand.Add("UD_TurnInQuest", function(ply, command, args) ply:TurnInQuest(args[1]) end)

	function Player:AcceptQuest(strQuest)
		if not IsValid(self) then return end
		if not IsValid(self.UseTarget) or not self.UseTarget.Quest or self.UseTarget:GetPos():Distance(self:GetPos()) > 100 then return end
		if not NPCHandlesQuest(self.UseTarget, strQuest) then return end
		if self:CanAcceptQuest(strQuest) then
			local tblStartingItems = QuestTable(strQuest).StartingItems
			if tblStartingItems and not self:HasRoomFor(tblStartingItems) then
				self:CreateNotification("Your pack is too full to take what this quest gives you.")
				return
			end
			if tblStartingItems then self:GiveItems(tblStartingItems) end
			self:AddQuest(strQuest)
			GAMEMODE:PlayNPCVoice(self.UseTarget, "objectivenew", self, true)
		end
	end
	concommand.Add("UD_AcceptQuest", function(ply, command, args) ply:AcceptQuest(args[1]) end)

	local function RouteReached(ply, tblRoute, intFrom)
		local vecPosition = ply:GetPos()
		for intStep = #tblRoute, intFrom, -1 do
			local Step = tblRoute[intStep]
			if vecPosition:DistToSqr(Step.Position) <= (Step.Radius or 250) ^ 2 then return intStep end
		end
	end

	timer.Create("UD_QuestRoute", 0.25, 0, function()
		for _, ply in ipairs(player.GetAll()) do
			if ply.Loaded and ply.Data and ply:Alive() then
				for strQuest, tblInfo in pairs(ply.Data.Quests or {}) do
					local intNext = ply:GetRouteStep(strQuest)
					local intReached = intNext and RouteReached(ply, QuestTable(strQuest).Route, intNext)
					if intReached then
						local tblQuestTable = QuestTable(strQuest)
						tblInfo.Route = intReached
						ply:UpdateQuest(strQuest, tblInfo)
						local NextStep = tblQuestTable.Route[intReached + 1]
						if NextStep then
							ply:CreateNotification("Next: " .. NextStep.Text)
						else
							ply:CheckQuestReady(strQuest)
						end
					end
				end
			end
		end
	end)

	local SearchReachSqr = 150 ^ 2

	local function IsSearchableProp(entTarget)
		local strModel = string.lower(entTarget:GetModel() or "")
		for _, tblSearchable in ipairs(GAMEMODE.SearchableProps or {}) do
			if string.lower(tblSearchable.Model) == strModel then return true end
		end
		return false
	end

	local function NextSearchQuestItem(ply)
		for strQuest, tblInfo in pairs(ply.Data.Quests or {}) do
			local tblQuestTable = QuestTable(strQuest)
			if tblQuestTable and not tblInfo.Done then
				for strItem, intNeeded in pairs(tblQuestTable.ObtainItems or {}) do
					local tblItemTable = ItemTable(strItem)
					if tblItemTable and tblItemTable.FoundBySearching and ply:GetItem(strItem) < intNeeded then
						return strItem
					end
				end
			end
		end
	end

	hook.Add("KeyPress", "UD_QuestChestSearch", function(ply, intKey)
		if intKey ~= IN_USE or not ply.Data or not ply:Alive() then return end
		local entTarget = ply:GetEyeTrace().Entity
		if not IsValid(entTarget) or entTarget.IsBeingSearched or not IsSearchableProp(entTarget) then return end
		if entTarget:GetPos():DistToSqr(ply:GetPos()) > SearchReachSqr then return end
		local strItem = NextSearchQuestItem(ply)
		if not strItem then return end
		ply.UD_QuestSearched = ply.UD_QuestSearched or {}
		local strKey = strItem .. ":" .. entTarget:EntIndex()
		if ply.UD_QuestSearched[strKey] then return end
		ply.UD_QuestSearched[strKey] = true
		timer.Simple(3, function()
			if not IsValid(ply) then return end
			if not ply:QuestItem(strItem) or not ply:AddItem(strItem, 1) then
				ply.UD_QuestSearched[strKey] = nil
				return
			end
			ply:CreateNotification("Found " .. ItemTable(strItem).PrintName)
		end)
	end)
end

if CLIENT then
	net.Receive("UD_UpdateQuest", function()
		local strQuest = net.ReadString()
		local strIncomingInfo = net.ReadString()
		--print(string.len(strQuest .. strIncomingInfo))
		--print(strQuest .. strIncomingInfo)
		local tblBefore = LocalPlayer():GetQuest(strQuest)
		local boolWasDone = tblBefore and tblBefore.Done
		LocalPlayer():UpdateQuest(strQuest, util.JSONToTable(strIncomingInfo))
		if Theme and IsValid(GAMEMODE.QuestMenu) then
			local tblAfter = LocalPlayer():GetQuest(strQuest)
			if tblAfter and not tblBefore then
				Theme.PlaySound("quill")
			elseif tblAfter and tblAfter.Done and not boolWasDone then
				Theme.PlaySound("seal")
			end
		end
	end)
end
