local Branch = "strength"

local Skill = CreateSkill("skill_str_discipline", "Steel Discipline", Branch, 1, 5, "icons/weapon_cleaver", "Every rebel of Dunmarrow starts the same way: a blade, a post, and a thousand cuts.")
AddSkillStatDesc(Skill, "stat_strength", "Strength", {1, 2, 3, 4, 5})
RegisterSkill(Skill)

local HeavyHand = {3, 6, 9, 12}
local Skill = CreateSkill("skill_str_heavyhand", "Heavy Hand", Branch, 2, 4, "icons/weapon_pipe", "Put your shoulder behind every cut.", "skill_str_discipline")
SetSkillDesc(Skill, function(Rank) return "Melee attacks deal " .. HeavyHand[Rank] .. "% more damage" end)
Skill.Hooks.damage_mod = function(ply, Rank, Damage)
	if ply:IsMelee() then Damage = Damage * (1 + SkillRankValue(HeavyHand, Rank) / 100) end
	return Damage
end
RegisterSkill(Skill)

local Parry = {4, 7, 10}
local Skill = CreateSkill("skill_str_parry", "Parry", Branch, 3, 3, "icon16/cut.png", "Aldric's second lesson: the blade that turns a blow is worth two that strike.", "skill_str_heavyhand")
SetSkillDesc(Skill, function(Rank) return Parry[Rank] .. "% chance to parry an enemy hit while holding a sword, spear, greatsword or halberd" end)
Skill.Hooks.parry_chance_mod = function(ply, Rank, flChance)
	return flChance + SkillRankValue(Parry, Rank)
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_str_irongrip", "Iron Grip", Branch, 4, 5, "icons/tool_wrench", "Years of drills harden the hands until the hilt feels like part of the arm.", {"skill_str_parry", "skill_vit_hardy"})
AddSkillStatDesc(Skill, "stat_strength", "Strength", {3, 6, 9, 12, 15})
RegisterSkill(Skill)

local Overpower = {15, 30, 45}
local Skill = CreateSkill("skill_str_overpower", "Overpower", Branch, 5, 3, "icon16/lightning.png", "Their swing went wide. Yours will not.", {"skill_str_irongrip", "skill_vit_armordrill", "skill_agi_evasion"})
SetSkillDesc(Skill, function(Rank) return "After you block, parry or dodge, your next melee hit within 5 seconds is a critical hit and deals " .. Overpower[Rank] .. "% more damage" end)
Skill.Hooks.on_avoid = function(ply, Rank, strKind, entAttacker)
	if SERVER then ply:AddBuff("buff_overpower", 5, SkillRankValue(Overpower, Rank)) end
	return strKind, entAttacker
end
RegisterSkill(Skill)

local Bloodrush = {8, 12, 16}
local Skill = CreateSkill("skill_str_bloodrush", "Bloodrush", Branch, 6, 3, "icon16/fire.png", "One falls, and the next one looks a lot easier.", "skill_str_overpower")
SetSkillDesc(Skill, function(Rank) return "Melee kills grant Bloodrush: " .. Bloodrush[Rank] .. "% more melee damage for 8 seconds" end)
Skill.Hooks.on_kill = function(ply, Rank, entNPC)
	if SERVER and ply:IsMelee() then ply:AddBuff("buff_bloodrush", 8, SkillRankValue(Bloodrush, Rank)) end
	return entNPC
end
RegisterSkill(Skill)

local Executioner = {20, 35, 50}
local Skill = CreateSkill("skill_str_executioner", "Executioner", Branch, 7, 3, "icons/weapon_axe", "Finish what you start.", {"skill_str_bloodrush", "skill_agi_skirmisher"})
SetSkillDesc(Skill, function(Rank) return "Melee hits on enemies below 30% health deal " .. Executioner[Rank] .. "% more damage" end)
function Skill:BulletCallBack(ply, Rank, Trace, DamageInfo)
	if not SERVER or not ply:IsMelee() or not IsHostileSkillTarget(Trace.Entity) then return end
	if EntityHealthFraction(Trace.Entity) < 0.3 then
		DamageInfo:ScaleDamage(1 + SkillRankValue(Executioner, Rank) / 100)
	end
end
RegisterSkill(Skill)

local Riposte = {40, 70, 100}
local Skill = CreateSkill("skill_str_riposte", "Riposte", Branch, 8, 3, "icon16/arrow_undo.png", "Their blow opens their guard. Make them pay for it.", "skill_str_executioner")
SetSkillDesc(Skill, function(Rank) return "Parrying a hit strikes the attacker back for " .. Riposte[Rank] .. "% of your weapon damage (needs Parry)" end)
Skill.Hooks.on_avoid = function(ply, Rank, strKind, entAttacker)
	if SERVER and strKind == "parry" then
		local flMultiplier = SkillRankValue(Riposte, Rank) / 100
		timer.Simple(0, function()
			if IsValid(ply) and ply:Alive() and IsValid(entAttacker) then GAMEMODE:DealSkillDamage(ply, entAttacker, flMultiplier) end
		end)
	end
	return strKind, entAttacker
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_str_weaponmaster", "Weapon Master", Branch, 9, 5, "icon16/medal_gold_1.png", "Sword, axe or hammer, it is all the same to you now.", {"skill_str_riposte", "skill_vit_secondwind"})
AddSkillStatDesc(Skill, "stat_strength", "Strength", {5, 10, 15, 20, 25})
RegisterSkill(Skill)

local Crushing = {0.25, 0.5, 0.75}
local Skill = CreateSkill("skill_str_crushing", "Crushing Blows", Branch, 10, 3, "icon16/bomb.png", "Armor dents. Bones do not get a second chance.", {"skill_str_weaponmaster", "skill_agi_bladedancer"})
SetSkillDesc(Skill, function(Rank) return "Melee critical hits deal x" .. (2 + Crushing[Rank]) .. " damage instead of x2" end)
Skill.Hooks.crit_damage_mod = function(ply, Rank, flMultiplier, entVictim)
	if ply:IsMelee() then flMultiplier = flMultiplier + SkillRankValue(Crushing, Rank) end
	return flMultiplier, entVictim
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_str_earthbreaker", "Earthbreaker", Branch, 11, 1, "icon16/world.png", "Corvin once split a gatehouse floor with one blow. Now you know how.", "skill_str_crushing")
AddSkillStat(Skill, "stat_strength", {10})
SetSkillDesc(Skill, function() return "+10 Strength" end)
MakeCapstone(Skill, 40, function(ply)
	if not ply:IsMelee() then return false, "Earthbreaker needs a melee weapon" end
	local vecPos = ply:GetPos()
	local tblWeapon = ItemTable(ply:GetSlot("slot_primaryweapon"))
	ply:DoAnimationEvent(tblWeapon and tblWeapon.HoldType == "melee2" and ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2 or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE)
	sound.Play("physics/concrete/boulder_impact_hard" .. math.random(1, 4) .. ".wav", vecPos, 90, 80, 1)
	util.ScreenShake(vecPos, 8, 40, 0.8, 600)
	local Effect = EffectData()
	Effect:SetOrigin(vecPos)
	Effect:SetScale(80)
	Effect:SetMagnitude(80)
	util.Effect("ThumperDust", Effect, true, true)
	for _, entNPC in ipairs(GAMEMODE:GetSkillTargets(ply, vecPos, 250)) do
		GAMEMODE:DealSkillDamage(ply, entNPC, 3)
		if IsValid(entNPC) and entNPC:Health() > 0 then entNPC:Stun(2, 0.1) end
	end
	return true
end, "Smash the ground, dealing 300% weapon damage to every enemy within 250 units and staggering them for 2 seconds. Needs a melee weapon.")
RegisterSkill(Skill)
