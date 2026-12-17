local Branch = "dexterity"

local Skill = CreateSkill("skill_dex_steadyaim", "Steady Aim", Branch, 1, 5, "icons/weapon_sniper1", "Breathe out, then loose.")
AddSkillStatDesc(Skill, "stat_dexterity", "Dexterity", {1, 2, 3, 4, 5})
RegisterSkill(Skill)

local KeenEye = {3, 6, 9, 12}
local Skill = CreateSkill("skill_dex_keeneye", "Keen Eye", Branch, 2, 4, "icon16/eye.png", "Gaps in armor, seams in mail. You see them all.", "skill_dex_steadyaim")
SetSkillDesc(Skill, function(Rank) return "Ranged attacks deal " .. KeenEye[Rank] .. "% more damage" end)
Skill.Hooks.damage_mod = function(ply, Rank, Damage)
	if not ply:IsMelee() then Damage = Damage * (1 + SkillRankValue(KeenEye, Rank) / 100) end
	return Damage
end
RegisterSkill(Skill)

local QuickDraw = {4, 8, 12}
local Skill = CreateSkill("skill_dex_quickdraw", "Quick Draw", Branch, 3, 3, "icons/weapon_pistol", "The second shot matters as much as the first.", "skill_dex_keeneye")
SetSkillDesc(Skill, function(Rank) return "Ranged attacks are " .. QuickDraw[Rank] .. "% faster" end)
Skill.Hooks.firerate_mod = function(ply, Rank, FireRate)
	if FireRate and not ply:IsMelee() then FireRate = FireRate * (1 + SkillRankValue(QuickDraw, Rank) / 100) end
	return FireRate
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_dex_fletcher", "Fletcher's Patience", Branch, 4, 5, "icons/item_wood", "A hunter who makes his own shafts knows exactly how they fly.", {"skill_dex_quickdraw", "skill_agi_quickhands"})
AddSkillStatDesc(Skill, "stat_dexterity", "Dexterity", {3, 6, 9, 12, 15})
RegisterSkill(Skill)

local PinChance, PinTime = {4, 7, 10}, {1.5, 2, 2.5}
local Skill = CreateSkill("skill_dex_pinningshot", "Pinning Shot", Branch, 5, 3, "icon16/anchor.png", "A shot to the leg ends a charge.", {"skill_dex_fletcher", "skill_agi_evasion", "skill_for_fortune"})
SetSkillDesc(Skill, function(Rank) return PinChance[Rank] .. "% chance on a ranged hit to slow the enemy for " .. PinTime[Rank] .. " seconds" end)
function Skill:BulletCallBack(ply, Rank, Trace, DamageInfo)
	if not SERVER or ply:IsMelee() or not IsHostileSkillTarget(Trace.Entity) then return end
	if math.Rand(0, 100) < SkillRankValue(PinChance, Rank) then
		Trace.Entity:Stun(SkillRankValue(PinTime, Rank), 0.1)
	end
end
RegisterSkill(Skill)

local Focus = {8, 12, 16}
local Skill = CreateSkill("skill_dex_huntersfocus", "Hunter's Focus", Branch, 6, 3, "icon16/star.png", "The forest goes quiet. Only the next target remains.", "skill_dex_pinningshot")
SetSkillDesc(Skill, function(Rank) return "Ranged kills grant Hunter's Focus: " .. Focus[Rank] .. "% more ranged damage for 8 seconds" end)
Skill.Hooks.on_kill = function(ply, Rank, entNPC)
	if SERVER and not ply:IsMelee() then ply:AddBuff("buff_huntersfocus", 8, SkillRankValue(Focus, Rank)) end
	return entNPC
end
RegisterSkill(Skill)

local CalledShot = {20, 35, 50}
local Skill = CreateSkill("skill_dex_calledshot", "Called Shot", Branch, 7, 3, "icon16/flag_red.png", "The first arrow should end the fight before it starts.", {"skill_dex_huntersfocus", "skill_agi_skirmisher", "skill_for_spoils"})
SetSkillDesc(Skill, function(Rank) return "Ranged hits on enemies above 75% health deal " .. CalledShot[Rank] .. "% more damage" end)
function Skill:BulletCallBack(ply, Rank, Trace, DamageInfo)
	if not SERVER or ply:IsMelee() or not IsHostileSkillTarget(Trace.Entity) then return end
	if EntityHealthFraction(Trace.Entity) > 0.75 then
		DamageInfo:ScaleDamage(1 + SkillRankValue(CalledShot, Rank) / 100)
	end
end
RegisterSkill(Skill)

local Deadeye = {3, 6, 9}
local Skill = CreateSkill("skill_dex_deadeye", "Deadeye", Branch, 8, 3, "icon16/rosette.png", "Wind, distance, the turn of a head. You account for all of it without thinking.", "skill_dex_calledshot")
SetSkillDesc(Skill, function(Rank) return "+" .. Deadeye[Rank] .. "% critical hit chance with ranged weapons" end)
Skill.Hooks.crit_chance_mod = function(ply, Rank, flChance, entVictim)
	if not ply:IsMelee() then flChance = flChance + SkillRankValue(Deadeye, Rank) end
	return flChance, entVictim
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_dex_marksman", "Marksman", Branch, 9, 5, "icons/weapon_sniper1", "The hunters of the Dunmarrow woods would have called you one of their own.", {"skill_dex_deadeye", "skill_agi_acrobat", "skill_for_council"})
AddSkillStatDesc(Skill, "stat_dexterity", "Dexterity", {5, 10, 15, 20, 25})
RegisterSkill(Skill)

local Piercing = {0.25, 0.5, 0.75}
local Skill = CreateSkill("skill_dex_piercing", "Piercing Shot", Branch, 10, 3, "icon16/bullet_go.png", "Mail is just a lot of small holes.", "skill_dex_marksman")
SetSkillDesc(Skill, function(Rank) return "Ranged critical hits deal x" .. (2 + Piercing[Rank]) .. " damage instead of x2" end)
Skill.Hooks.crit_damage_mod = function(ply, Rank, flMultiplier, entVictim)
	if not ply:IsMelee() then flMultiplier = flMultiplier + SkillRankValue(Piercing, Rank) end
	return flMultiplier, entVictim
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_dex_eye", "Eye of the Gravenmark", Branch, 11, 1, "icon16/award_star_gold_1.png", "From the top of the great wall, the sentries could see a man coming for miles. You see further.", "skill_dex_piercing")
AddSkillStat(Skill, "stat_dexterity", {10})
SetSkillDesc(Skill, function() return "+10 Dexterity" end)
MakeCapstone(Skill, 60, function(ply)
	local tblWeapon = ItemTable(ply:GetSlot("slot_primaryweapon"))
	if not tblWeapon or tblWeapon.Melee then return false, "Eye of the Gravenmark needs a bow or crossbow" end
	ply:EmitSound("ambient/levels/citadel/strange_talk3.wav", 70, 130)
	ply:AddBuff("buff_gravenmarkeye", 8, 30)
	return true
end, "For 8 seconds every ranged hit is a critical hit and ranged attacks are 30% faster. Needs a bow or crossbow.")
RegisterSkill(Skill)
