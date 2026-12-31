local Player = FindMetaTable("Player")

GM.AchievementCategories = {"Combat", "Bosses", "Journey", "Exploration"}
GM.Achievements = {}
GM.AchievementIndex = {}

local function Achievement(tbl)
	table.insert(GM.Achievements, tbl)
	GM.AchievementIndex[tbl.Name] = tbl
end

local Morvaine = {Race = "combine"}
local Bandits = {Race = "bandit"}
local Undead = {Race = "undead"}
local Roamers = {NPCs = {"roamer_gravewight", "roamer_paleknight", "roamer_nightbeast"}}

Achievement({Name = "ach_firstblood", Category = "Combat", PrintName = "First Blood", Desc = "Defeat your first enemy.", Kills = {Any = true}, Count = 1})
Achievement({Name = "ach_kills_250", Category = "Combat", PrintName = "Blooded", Desc = "Defeat 250 enemies.", Kills = {Any = true}, Count = 250})
Achievement({Name = "ach_kills_2000", Category = "Combat", PrintName = "Veteran of the Gravenmark", Desc = "Defeat 2,000 enemies.", Kills = {Any = true}, Count = 2000, Title = "the Veteran"})
Achievement({Name = "ach_morvaine_100", Category = "Combat", PrintName = "Thorn in Morvaine's Side", Desc = "Defeat 100 Morvaine soldiers.", Kills = Morvaine, Count = 100, Title = "Bane of Morvaine"})
Achievement({Name = "ach_morvaine_1000", Category = "Combat", PrintName = "The Crown's Nightmare", Desc = "Defeat 1,000 Morvaine soldiers.", Kills = Morvaine, Count = 1000, Title = "Scourge of Morvaine"})
Achievement({Name = "ach_bandits_100", Category = "Combat", PrintName = "Rope for the Gallows", Desc = "Defeat 100 Gallows Company bandits.", Kills = Bandits, Count = 100, Title = "Gallowsbane"})
Achievement({Name = "ach_bandits_1000", Category = "Combat", PrintName = "The Company Disbanded", Desc = "Defeat 1,000 Gallows Company bandits.", Kills = Bandits, Count = 1000, Title = "the Hangman"})
Achievement({Name = "ach_undead_100", Category = "Combat", PrintName = "Back to the Earth", Desc = "Put 100 of the Barrow Dead to rest.", Kills = Undead, Count = 100, Title = "Gravekeeper"})
Achievement({Name = "ach_undead_1000", Category = "Combat", PrintName = "The Barrows Lie Quiet", Desc = "Put 1,000 of the Barrow Dead to rest.", Kills = Undead, Count = 1000, Title = "Bane of the Barrows"})
Achievement({Name = "ach_roamers_10", Category = "Combat", PrintName = "Things in the Dark", Desc = "Slay 10 night monsters.", Kills = Roamers, Count = 10, Title = "the Nightwatch"})

Achievement({Name = "ach_boss_jory", Category = "Bosses", PrintName = "Black Jory's Last Toll", Desc = "Defeat Black Jory.", Kills = {NPCs = {"bandit_jory"}}, Count = 1})
Achievement({Name = "ach_boss_redhal", Category = "Bosses", PrintName = "Red Hal Runs No More", Desc = "Hunt down Red Hal.", Kills = {NPCs = {"bandit_redhal"}}, Count = 1, Title = "the Tracker"})
Achievement({Name = "ach_boss_thorne", Category = "Bosses", PrintName = "Unhorsed", Desc = "Defeat Sir Gaspard Thorne, the Robber Knight.", Kills = {NPCs = {"bandit_raubritter"}}, Count = 1, Title = "Knightbreaker"})
Achievement({Name = "ach_boss_vane", Category = "Bosses", PrintName = "The Crossing Is Ours", Desc = "Defeat Marshal Vane.", Kills = {NPCs = {"morvaine_marshal"}}, Count = 1, Title = "Marshal's Bane"})
Achievement({Name = "ach_boss_gallowsmaster", Category = "Bosses", PrintName = "Cut Down", Desc = "Defeat Jasper Crane, the Gallowsmaster.", Kills = {NPCs = {"bandit_gallowsmaster"}}, Count = 1, Title = "the Ropecutter"})
Achievement({Name = "ach_boss_hillking", Category = "Bosses", PrintName = "Back Under the Hill", Desc = "Put Hrothmund the Hill-King back in his mound.", Kills = {NPCs = {"undead_gravelord"}}, Count = 1, Title = "the Gravewarden"})
Achievement({Name = "ach_boss_hand", Category = "Bosses", PrintName = "Struck from the Record", Desc = "Defeat Ser Roderick Quaile, the Hand of the King.", Kills = {NPCs = {"hand_quaile"}}, Count = 1, Title = "the Unwritten"})
Achievement({Name = "ach_boss_castellan", Category = "Bosses", PrintName = "The Wall Remembers", Desc = "Defeat Gerold Voss, Castellan of Gravenmark Keep.", Kills = {NPCs = {"keep_castellan"}}, Count = 1, Title = "the Wallbreaker"})
Achievement({Name = "ach_boss_corvin", Category = "Bosses", PrintName = "His First Defeat", Desc = "Make Corvin Valcrest, the Prince Who Never Lost, yield to you.", Kills = {NPCs = {"valcrest_corvin"}}, Count = 1, Title = "the Prince's Equal"})
Achievement({Name = "ach_boss_barrowlord", Category = "Bosses", PrintName = "The Lord Beneath", Desc = "Defeat the Barrow Lord.", Kills = {NPCs = {"undead_bonelord"}}, Count = 1})
Achievement({Name = "ach_boss_necromancer", Category = "Bosses", PrintName = "The Dead Stay Down", Desc = "Defeat the Necromancer.", Kills = {NPCs = {"undead_necromancer"}}, Count = 1, Title = "Deathbreaker"})

Achievement({Name = "ach_level_10", Category = "Journey", PrintName = "Levy No Longer", Desc = "Reach level 10.", Level = 10})
Achievement({Name = "ach_level_25", Category = "Journey", PrintName = "Sworn Sword", Desc = "Reach level 25.", Level = 25})
Achievement({Name = "ach_level_50", Category = "Journey", PrintName = "Seasoned", Desc = "Reach level 50.", Level = 50, Title = "the Seasoned"})
Achievement({Name = "ach_level_100", Category = "Journey", PrintName = "Champion of Dunmarrow", Desc = "Reach level 100.", Level = 100, Title = "Champion of Dunmarrow"})
Achievement({Name = "ach_level_150", Category = "Journey", PrintName = "A Living Legend", Desc = "Reach level 150.", Level = 150, Title = "the Living Legend"})
Achievement({Name = "ach_quests_10", Category = "Journey", PrintName = "Someone Has to Do It", Desc = "Complete 10 quests.", Quests = 10})
Achievement({Name = "ach_quests_30", Category = "Journey", PrintName = "Dependable", Desc = "Complete 30 quests.", Quests = 30, Title = "the Dependable"})
Achievement({Name = "ach_quest_council", Category = "Journey", PrintName = "Three Seats, No Throne", Desc = "Complete \"The Threefold Council\".", Quest = "quest_trifecta_council", Title = "Councilsworn"})
Achievement({Name = "ach_quest_writ", Category = "Journey", PrintName = "The First Sitting", Desc = "Carry Ulric's writ to the Council.", Quest = "quest_ulric_writ", Title = "Voice of Dunmarrow"})
Achievement({Name = "ach_quest_barrows", Category = "Journey", PrintName = "Mother Edda's Ledger", Desc = "Complete \"Who Wakes the Barrows\".", Quest = "quest_barrow_necromancer", Title = "Lightbringer"})
Achievement({Name = "ach_quest_rebellion", Category = "Journey", PrintName = "Rebellion", Desc = "Awaken the sword to its final form.", Quest = "quest_rebellion_6", Title = "the Rebellion's Blade"})

Achievement({Name = "ach_zones_5", Category = "Exploration", PrintName = "Off the Road", Desc = "Discover 5 places.", Zones = 5})
Achievement({Name = "ach_zones_all", Category = "Exploration", PrintName = "Every Corner of the Gravenmark", Desc = "Discover every place on the map.", Zones = "all", Title = "the Wayfarer"})

function GM:GetAchievement(strName) return self.AchievementIndex[strName] end

local function KillMatches(tblKills, strNPC)
	if tblKills.Any then return true end
	if tblKills.NPCs and table.HasValue(tblKills.NPCs, strNPC) then return true end
	if tblKills.Race then
		local tblNPC = NPCTable(strNPC)
		return tblNPC and tblNPC.Race == tblKills.Race or false
	end
	return false
end

local function CompletedQuestCount(ply)
	local intCount = 0
	for _, tblInfo in pairs(ply.Data and ply.Data.Quests or {}) do
		if tblInfo.Done then intCount = intCount + 1 end
	end
	return intCount
end

function Player:GetAchievementProgress(Ach)
	if Ach.Kills then
		local intKills = 0
		for strNPC, intCount in pairs(self.Data and self.Data.KillCounts or {}) do
			if KillMatches(Ach.Kills, strNPC) then intKills = intKills + intCount end
		end
		return intKills, Ach.Count or 1
	elseif Ach.Level then
		return self:GetLevel(), Ach.Level
	elseif Ach.Quest then
		return self:HasCompletedQuest(Ach.Quest) and 1 or 0, 1
	elseif Ach.Quests then
		return CompletedQuestCount(self), Ach.Quests
	elseif Ach.Zones then
		local intNeeded = Ach.Zones == "all" and #GAMEMODE.MapEntities.Zones or Ach.Zones
		return self:GetDiscoveredZoneCount(), intNeeded
	end
	return 0, 1
end

function Player:HasAchievement(strName)
	return self.Data and self.Data.Achievements and self.Data.Achievements[strName] ~= nil or false
end

function Player:GetTitleText()
	return self:GetNWString("UD_Title", "")
end

if SERVER then
	util.AddNetworkString("UD_AchievementState")
	util.AddNetworkString("UD_AchievementEarned")

	local function SendState(ply)
		net.Start("UD_AchievementState")
		net.WriteString(util.TableToJSON({Achievements = ply.Data.Achievements or {}, KillCounts = ply.Data.KillCounts or {}, Title = ply.Data.Title}))
		net.Send(ply)
	end

	local function ApplyTitle(ply)
		local Ach = ply.Data.Title and GAMEMODE:GetAchievement(ply.Data.Title)
		if not Ach or not Ach.Title or not ply:HasAchievement(Ach.Name) then
			ply.Data.Title = nil
			ply:SetNWString("UD_Title", "")
			return
		end
		ply:SetNWString("UD_Title", Ach.Title)
	end

	function GM:AwardAchievement(ply, Ach, boolQuiet)
		if ply:HasAchievement(Ach.Name) then return end
		ply.Data.Achievements = ply.Data.Achievements or {}
		ply.Data.Achievements[Ach.Name] = os.time()
		ply:SaveGame()
		if not boolQuiet then
			for _, Other in ipairs(player.GetAll()) do
				Other:ChatPrint(ply:Nick() .. " earned the achievement \"" .. Ach.PrintName .. "\"" .. (Ach.Title and (" and the title \"" .. Ach.Title .. "\"") or "") .. "!")
			end
			net.Start("UD_AchievementEarned")
			net.WriteString(Ach.Name)
			net.Send(ply)
		end
		hook.Run("UD_Hook_AchievementEarned", ply, Ach.Name)
	end

	function GM:CheckAchievements(ply, strKind, boolQuiet)
		if not IsValid(ply) or not ply.Loaded or not ply.Data then return end
		local boolAny = false
		for _, Ach in ipairs(self.Achievements) do
			if (not strKind or Ach[strKind] ~= nil or (strKind == "Quest" and Ach.Quests)) and not ply:HasAchievement(Ach.Name) then
				local intHave, intNeeded = ply:GetAchievementProgress(Ach)
				if intNeeded > 0 and intHave >= intNeeded then
					self:AwardAchievement(ply, Ach, boolQuiet)
					boolAny = true
				end
			end
		end
		if boolAny then SendState(ply) end
	end

	hook.Add("UD_Hook_LoadSaveData", "UD_LoadAchievements", function(ply, tblSave)
		ply.Data.Achievements = {}
		for strName, intTime in pairs(istable(tblSave.Achievements) and tblSave.Achievements or {}) do
			if GAMEMODE:GetAchievement(strName) then ply.Data.Achievements[strName] = tonumber(intTime) or os.time() end
		end
		ply.Data.KillCounts = {}
		for strNPC, intCount in pairs(istable(tblSave.KillCounts) and tblSave.KillCounts or {}) do
			ply.Data.KillCounts[strNPC] = math.max(math.floor(tonumber(intCount) or 0), 0)
		end
		ply.Data.Title = isstring(tblSave.Title) and tblSave.Title or nil
	end)

	hook.Add("UD_Hook_PlayerLoad", "UD_Achievements", function(ply)
		ply.Data.Achievements = ply.Data.Achievements or {}
		ply.Data.KillCounts = ply.Data.KillCounts or {}
		ApplyTitle(ply)
		GAMEMODE:CheckAchievements(ply, nil, true)
		SendState(ply)
	end)

	hook.Add("OnNPCKilled", "UD_AchievementKills", function(entNPC, entKiller)
		if IsValid(entNPC) and not (IsValid(entKiller) and entKiller:IsPlayer()) and IsValid(entNPC.LastPlayerAttacker) then entKiller = entNPC.LastPlayerAttacker end
		if not IsValid(entNPC) or not IsValid(entKiller) or not entKiller:IsPlayer() or not entKiller.Data then return end
		if entNPC:GetNWInt("level") <= 0 then return end
		local strNPC = entNPC:GetNWString("npc")
		if strNPC == "" or not NPCTable(strNPC) or NPCTable(strNPC).Race == "human" then return end
		entKiller.Data.KillCounts = entKiller.Data.KillCounts or {}
		entKiller.Data.KillCounts[strNPC] = (entKiller.Data.KillCounts[strNPC] or 0) + 1
		entKiller:SaveGame()
		GAMEMODE:CheckAchievements(entKiller, "Kills")
	end)

	hook.Add("UD_Hook_PlayerLevelUp", "UD_AchievementLevels", function(ply) GAMEMODE:CheckAchievements(ply, "Level") end)
	hook.Add("UD_Hook_QuestCompleted", "UD_AchievementQuests", function(ply) GAMEMODE:CheckAchievements(ply, "Quest") end)
	hook.Add("UD_Hook_ZoneDiscovered", "UD_AchievementZones", function(ply) GAMEMODE:CheckAchievements(ply, "Zones") end)

	concommand.Add("UD_SetTitle", function(ply, command, args)
		if not IsValid(ply) or not ply.Data then return end
		local Ach = GAMEMODE:GetAchievement(args[1] or "")
		if Ach and Ach.Title and ply:HasAchievement(Ach.Name) then
			ply.Data.Title = Ach.Name
		else
			ply.Data.Title = nil
		end
		ApplyTitle(ply)
		ply:SaveGame()
		SendState(ply)
	end)

	concommand.Add("UD_RequestAchievements", function(ply)
		if not IsValid(ply) or not ply.Data then return end
		if (ply.UD_NextAchievementRequest or 0) > CurTime() then return end
		ply.UD_NextAchievementRequest = CurTime() + 2
		SendState(ply)
	end)
end

if CLIENT then
	net.Receive("UD_AchievementState", function()
		local tblState = util.JSONToTable(net.ReadString() or "") or {}
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		ply.Data = ply.Data or {}
		ply.Data.Achievements = tblState.Achievements or {}
		ply.Data.KillCounts = tblState.KillCounts or {}
		ply.Data.Title = tblState.Title
		hook.Run("UD_AchievementsChanged")
	end)

	net.Receive("UD_AchievementEarned", function()
		local Ach = GAMEMODE:GetAchievement(net.ReadString())
		if Ach then hook.Run("UD_AchievementEarned", Ach) end
	end)
end
