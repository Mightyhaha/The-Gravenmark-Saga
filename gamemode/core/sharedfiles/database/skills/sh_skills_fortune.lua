local Branch = "fortune"

local function ScaleChance(tblInfo, flPercent)
	tblInfo = table.Copy(tblInfo)
	tblInfo.Chance = math.min((tblInfo.Chance or 0) * (1 + flPercent / 100), 100)
	return tblInfo
end

local Skill = CreateSkill("skill_for_resolve", "Rebel's Resolve", Branch, 1, 3, "icon16/flag_blue.png", "Ulric asks for no oath. Only that you keep standing.")
AddSkillStatDesc(Skill, "stat_luck", "Luck", {1, 2, 3})
RegisterSkill(Skill)

local QuickStudy = {3, 6, 9}
local Skill = CreateSkill("skill_for_quickstudy", "Quick Study", Branch, 2, 3, "icons/item_book1", "Aldric struggled with letters and read every book on war anyway. So can you.", "skill_for_resolve")
SetSkillDesc(Skill, function(Rank) return "Gain " .. QuickStudy[Rank] .. "% more experience" end)
Skill.Hooks.exp_mod = function(ply, Rank, Amount)
	return Amount * (1 + SkillRankValue(QuickStudy, Rank) / 100)
end
RegisterSkill(Skill)

local LightFingers = {10, 20, 30}
local Skill = CreateSkill("skill_for_lightfingers", "Light Fingers", Branch, 3, 3, "icon16/coins.png", "The dead do not need their coin. The rebellion does.", "skill_for_quickstudy")
SetSkillDesc(Skill, function(Rank) return "Enemies drop " .. LightFingers[Rank] .. "% more denars" end)
Skill.Hooks.drop_mod = function(ply, Rank, strItem, tblInfo)
	if strItem == "money" and tblInfo then
		tblInfo = table.Copy(tblInfo)
		local Multiplier = 1 + SkillRankValue(LightFingers, Rank) / 100
		tblInfo.Min = math.Round((tblInfo.Min or 1) * Multiplier)
		tblInfo.Max = math.Round((tblInfo.Max or tblInfo.Min) * Multiplier)
	end
	return strItem, tblInfo
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_for_fortune", "Fortune's Favor", Branch, 4, 3, "icon16/ruby.png", "The odds have been against the Trifecta for years. Lately they seem to be turning.", "skill_for_lightfingers")
AddSkillStatDesc(Skill, "stat_luck", "Luck", {2, 4, 6})
RegisterSkill(Skill)

local Haggle = {3, 6, 9, 12}
local Skill = CreateSkill("skill_for_haggle", "Smuggler's Haggle", Branch, 5, 4, "icons/item_cash", "Every merchant has a price, and it is never the first one.", "skill_for_fortune")
SetSkillDesc(Skill, function(Rank) return "Shop prices are " .. Haggle[Rank] .. "% lower" end)
Skill.Hooks.price_mod = function(ply, Rank, Price)
	return Price * (1 - SkillRankValue(Haggle, Rank) / 100)
end
RegisterSkill(Skill)

local Spoils = {5, 10, 15}
local Skill = CreateSkill("skill_for_spoils", "Spoils of War", Branch, 6, 3, "icon16/briefcase.png", "Morvaine's supply wagons are well stocked. Were.", {"skill_for_haggle", "skill_way_angler"})
SetSkillDesc(Skill, function(Rank) return "All item drops are " .. Spoils[Rank] .. "% more likely" end)
Skill.Hooks.drop_mod = function(ply, Rank, strItem, tblInfo)
	if tblInfo then tblInfo = ScaleChance(tblInfo, SkillRankValue(Spoils, Rank)) end
	return strItem, tblInfo
end
RegisterSkill(Skill)

local LuckyStrike = {2, 4, 6}
local Skill = CreateSkill("skill_for_luckystrike", "Lucky Strike", Branch, 7, 3, "icon16/coins_add.png", "Sometimes the blade finds the gap all by itself.", {"skill_for_spoils", "skill_dex_huntersfocus"})
SetSkillDesc(Skill, function(Rank) return "+" .. LuckyStrike[Rank] .. "% critical hit chance with every weapon" end)
Skill.Hooks.crit_chance_mod = function(ply, Rank, flChance, entVictim)
	return flChance + SkillRankValue(LuckyStrike, Rank), entVictim
end
RegisterSkill(Skill)

local Council = {2, 4, 6}
local Skill = CreateSkill("skill_for_council", "Voice of the Council", Branch, 8, 3, "icon16/comments.png", "Ulric's Threefold Council needs men who can talk as well as fight.", "skill_for_luckystrike")
SetSkillDesc(Skill, function(Rank) return "Shop prices are " .. Council[Rank] .. "% lower and you gain " .. Council[Rank] .. "% more experience" end)
Skill.Hooks.price_mod = function(ply, Rank, Price)
	return Price * (1 - SkillRankValue(Council, Rank) / 100)
end
Skill.Hooks.exp_mod = function(ply, Rank, Amount)
	return Amount * (1 + SkillRankValue(Council, Rank) / 100)
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_for_luckofthree", "Luck of the Three Crowns", Branch, 9, 4, "icon16/award_star_bronze_1.png", "Three brothers, three crowns, one stubborn streak of luck.", {"skill_for_council", "skill_dex_deadeye"})
AddSkillStatDesc(Skill, "stat_luck", "Luck", {3, 6, 9, 12})
RegisterSkill(Skill)

local WarBanner = {5, 10, 15}
local Skill = CreateSkill("skill_for_warbanner", "War Banner", Branch, 10, 3, "icon16/transmit.png", "Raise the banner over the fallen and let the others see it.", "skill_for_luckofthree")
SetSkillDesc(Skill, function(Rank) return "Your kills give you and squadmates within 800 units " .. WarBanner[Rank] .. "% more damage for 6 seconds" end)
Skill.Hooks.on_kill = function(ply, Rank, entNPC)
	if SERVER then
		local intPower = SkillRankValue(WarBanner, Rank)
		for _, plyAlly in ipairs(ply:GetSquadInRange(800)) do
			if plyAlly:GetBuffPower("buff_warbanner") <= intPower then plyAlly:AddBuff("buff_warbanner", 6, intPower) end
		end
	end
	return entNPC
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_for_rally", "Rally the Banner", Branch, 11, 1, "icons/npc_quest", "Chosen men of Dunmarrow, Kaelmoor and Vestergrim, answering one call. You made that possible.", "skill_for_warbanner")
AddSkillStat(Skill, "stat_luck", {5})
SetSkillDesc(Skill, function() return "+5 Luck and 10% more experience" end)
Skill.Hooks.exp_mod = function(ply, Rank, Amount)
	return Amount * 1.1
end
MakeCapstone(Skill, 90, function(ply)
	ply:EmitSound("ambient/levels/citadel/strange_talk3.wav", 80, 90)
	for _, plyAlly in ipairs(ply:GetSquadInRange(800)) do
		plyAlly:HealPercent(35)
		plyAlly:AddBuff("buff_bannerrally", 10, 20)
		if plyAlly ~= ply then plyAlly:CreateNotification(ply:Nick() .. " rallies the banner!") end
	end
	return true
end, "You and squadmates within 800 units heal 35% of max health and deal 20% more damage for 10 seconds.")
RegisterSkill(Skill)
