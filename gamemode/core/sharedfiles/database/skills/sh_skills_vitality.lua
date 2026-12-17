local Branch = "vitality"

local Skill = CreateSkill("skill_vit_thickskin", "Thick Skin", Branch, 1, 5, "icons/item_healthkit", "Bruises heal. Rebels learn to stop counting them.")
AddSkillStatDesc(Skill, "stat_maxhealth", "Max Health", {10, 20, 30, 40, 50})
RegisterSkill(Skill)

local ShieldTraining = {3, 6, 9}
local Skill = CreateSkill("skill_vit_shieldtraining", "Shield Training", Branch, 2, 3, "icons/armor_carbonsheild", "Kaelmoor's shieldwall drills, passed on in secret.", "skill_vit_thickskin")
SetSkillDesc(Skill, function(Rank) return "+" .. ShieldTraining[Rank] .. "% chance to block with a shield" end)
Skill.Hooks.block_chance_mod = function(ply, Rank, flChance)
	return flChance + SkillRankValue(ShieldTraining, Rank)
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_vit_hardy", "Hardy", Branch, 3, 4, "icon16/heart.png", "Cold nights in the Bremergard woods make for hard men and harder women.", "skill_vit_shieldtraining")
AddSkillStatDesc(Skill, "stat_maxhealth", "Max Health", {15, 30, 45, 60})
RegisterSkill(Skill)

local ArmorDrill = {5, 10, 15}
local Skill = CreateSkill("skill_vit_armordrill", "Armor Drill", Branch, 4, 3, "icon16/shield.png", "Straps tight, plates overlapped, nothing left loose for a blade to find.", {"skill_vit_hardy", "skill_str_parry"})
SetSkillDesc(Skill, function(Rank) return "Armor from your gear counts " .. ArmorDrill[Rank] .. "% more" end)
Skill.Hooks.armor_mod = function(ply, Rank, Armor)
	return Armor * (1 + SkillRankValue(ArmorDrill, Rank) / 100)
end
RegisterSkill(Skill)

local BashTime = {1, 1.5, 2}
local Skill = CreateSkill("skill_vit_shieldbash", "Shield Bash", Branch, 5, 3, "icon16/shield_go.png", "A shield is a wall, and a wall can be swung.", "skill_vit_armordrill")
SetSkillDesc(Skill, function(Rank) return "Blocking a hit staggers the attacker for " .. BashTime[Rank] .. " seconds" end)
Skill.Hooks.on_avoid = function(ply, Rank, strKind, entAttacker)
	if SERVER and strKind == "block" and IsHostileSkillTarget(entAttacker) then entAttacker:Stun(SkillRankValue(BashTime, Rank), 0.1) end
	return strKind, entAttacker
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_vit_stalwart", "Stalwart", Branch, 6, 5, "icon16/shield_add.png", "You stand where others break.", {"skill_vit_shieldbash", "skill_str_overpower"})
AddSkillStatDesc(Skill, "stat_maxhealth", "Max Health", {25, 50, 75, 100, 125})
RegisterSkill(Skill)

local Unbroken = {1, 2, 3}
local Skill = CreateSkill("skill_vit_unbroken", "Unbroken", Branch, 7, 3, "icon16/brick.png", "Every blow that misses is a breath you get to keep.", "skill_vit_stalwart")
SetSkillDesc(Skill, function(Rank) return "Blocking, parrying or dodging a hit heals " .. Unbroken[Rank] .. "% of your max health" end)
Skill.Hooks.on_avoid = function(ply, Rank, strKind, entAttacker)
	if SERVER then ply:HealPercent(SkillRankValue(Unbroken, Rank)) end
	return strKind, entAttacker
end
RegisterSkill(Skill)

local SecondWind = {15, 20, 25}
local Skill = CreateSkill("skill_vit_secondwind", "Second Wind", Branch, 8, 3, "icon16/heart_add.png", "When the end feels near, something in you refuses.", {"skill_vit_unbroken", "skill_str_executioner"})
SetSkillDesc(Skill, function(Rank) return "Dropping below 30% health heals " .. SecondWind[Rank] .. "% of your max health at once (once a minute)" end)
Skill.Hooks.damage_taken_mod = function(ply, Rank, Damage, entAttacker)
	if SERVER and Damage and Damage > 0 and Damage < ply:Health() and (ply.UD_SecondWindReady or 0) <= CurTime() then
		if (ply:Health() - Damage) < ply:GetMaximumHealth() * 0.3 then
			ply.UD_SecondWindReady = CurTime() + 60
			local flHeal = SkillRankValue(SecondWind, Rank)
			timer.Simple(0, function()
				if IsValid(ply) and ply:Alive() then
					ply:HealPercent(flHeal)
					ply:CreateNotification("Second Wind!")
				end
			end)
		end
	end
	return Damage, entAttacker
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_vit_vanguard", "Vanguard", Branch, 9, 5, "icon16/bricks.png", "First into the breach, last out of it.", "skill_vit_secondwind")
AddSkillStatDesc(Skill, "stat_maxhealth", "Max Health", {40, 80, 120, 160, 200})
RegisterSkill(Skill)

local LastStandCooldown = {180, 150, 120}
local Skill = CreateSkill("skill_vit_laststand", "Last Stand", Branch, 10, 3, "icon16/exclamation.png", "Not today.", {"skill_vit_vanguard", "skill_str_weaponmaster"})
SetSkillDesc(Skill, function(Rank) return "A killing blow leaves you at 1 health and halves the damage you take for 5 seconds (every " .. LastStandCooldown[Rank] .. " seconds)" end)
Skill.Hooks.damage_taken_mod = function(ply, Rank, Damage, entAttacker)
	if SERVER and Damage and Damage >= ply:Health() and ply:Health() > 1 and (ply.UD_LastStandReady or 0) <= CurTime() then
		ply.UD_LastStandReady = CurTime() + SkillRankValue(LastStandCooldown, Rank)
		Damage = ply:Health() - 1
		ply:AddBuff("buff_laststand", 5, 1)
		ply:CreateNotification("Last Stand!")
	end
	return Damage, entAttacker
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_vit_wall", "The Gravenmark Wall", Branch, 11, 1, "icon16/building.png", "They built a wall to keep the world out. You have become the wall.", "skill_vit_laststand")
AddSkillStat(Skill, "stat_maxhealth", {100})
SetSkillDesc(Skill, function() return "+100 Max Health" end)
MakeCapstone(Skill, 60, function(ply)
	ply:AddBuff("buff_gravenwall", 8, 60)
	ply:EmitSound("physics/concrete/boulder_impact_hard1.wav", 85, 80)
	local Effect = EffectData()
	Effect:SetOrigin(ply:GetPos())
	Effect:SetScale(60)
	Effect:SetMagnitude(60)
	util.Effect("ThumperDust", Effect, true, true)
	for _, entNPC in ipairs(GAMEMODE:GetSkillTargets(ply, ply:GetPos(), 600)) do
		entNPC:AddEntityRelationship(ply, D_HT, 99)
		entNPC:SetEnemy(ply)
		entNPC:UpdateEnemyMemory(ply, ply:GetPos())
	end
	return true
end, "For 8 seconds take 60% less damage, and every block, parry or dodge heals 5% of your max health. Enemies within 600 units turn on you.")
RegisterSkill(Skill)
