local Branch = "agility"

local Skill = CreateSkill("skill_agi_footwork", "Footwork", Branch, 2, 3, "icons/junk_shoe", "Aldric's first lesson to Corvin: the feet win the fight before the blade does.", {"skill_str_discipline", "skill_dex_steadyaim"})
AddSkillStatDesc(Skill, "stat_agility", "Agility", {1, 2, 3})
RegisterSkill(Skill)

local QuickHands = {3, 6, 9}
local Skill = CreateSkill("skill_agi_quickhands", "Quick Hands", Branch, 3, 3, "icon16/hourglass.png", "Strike, recover, strike again before they blink.", "skill_agi_footwork")
SetSkillDesc(Skill, function(Rank) return "All attacks are " .. QuickHands[Rank] .. "% faster" end)
Skill.Hooks.firerate_mod = function(ply, Rank, FireRate)
	if FireRate then FireRate = FireRate * (1 + SkillRankValue(QuickHands, Rank) / 100) end
	return FireRate
end
RegisterSkill(Skill)

local Evasion = {3, 6, 9}
local Skill = CreateSkill("skill_agi_evasion", "Evasion", Branch, 4, 3, "icon16/arrow_switch.png", "The best armor is not being there.", {"skill_agi_quickhands", "skill_str_parry", "skill_dex_quickdraw"})
SetSkillDesc(Skill, function(Rank) return "+" .. Evasion[Rank] .. "% chance to dodge an enemy hit" end)
Skill.Hooks.dodge_chance_mod = function(ply, Rank, flChance)
	return flChance + SkillRankValue(Evasion, Rank)
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_agi_fleetfooted", "Fleet-Footed", Branch, 5, 3, "icon16/world_go.png", "Every deer trail from Bremergard to the Dunmarrow hills, learned by heart.", "skill_agi_evasion")
AddSkillStatDesc(Skill, "stat_movespeed", "movement speed", {10, 20, 30})
RegisterSkill(Skill)

local Skirmisher = {20, 35, 50}
local Skill = CreateSkill("skill_agi_skirmisher", "Skirmisher", Branch, 6, 3, "icon16/weather_lightning.png", "Strike, move, and never be where they expect.", {"skill_agi_fleetfooted", "skill_str_overpower", "skill_dex_pinningshot"})
SetSkillDesc(Skill, function(Rank) return "Kills grant +" .. Skirmisher[Rank] .. " movement speed for 4 seconds" end)
Skill.Hooks.on_kill = function(ply, Rank, entNPC)
	if SERVER then ply:AddBuff("buff_skirmisher", 4, SkillRankValue(Skirmisher, Rank)) end
	return entNPC
end
RegisterSkill(Skill)

local FeintChance, FeintTime = {4, 7, 10}, {1.5, 2, 2.5}
local Skill = CreateSkill("skill_agi_feint", "Feint", Branch, 7, 3, "icon16/contrast.png", "Show them the high line, take the low one.", "skill_agi_skirmisher")
SetSkillDesc(Skill, function(Rank) return FeintChance[Rank] .. "% chance on any hit to stagger the enemy for " .. FeintTime[Rank] .. " seconds" end)
function Skill:BulletCallBack(ply, Rank, Trace, DamageInfo)
	if not SERVER or not IsHostileSkillTarget(Trace.Entity) then return end
	if math.Rand(0, 100) < SkillRankValue(FeintChance, Rank) then
		Trace.Entity:Stun(SkillRankValue(FeintTime, Rank), 0.1)
	end
end
RegisterSkill(Skill)

local Acrobat = {2, 4, 6}
local Skill = CreateSkill("skill_agi_acrobat", "Acrobat", Branch, 8, 3, "icon16/arrow_rotate_anticlockwise.png", "A roll, a leap, and the blade cuts only air.", {"skill_agi_feint", "skill_str_executioner", "skill_dex_calledshot"})
AddSkillStat(Skill, "stat_agility", Acrobat)
SetSkillDesc(Skill, function(Rank) return "+" .. Acrobat[Rank] .. "% dodge chance and +" .. Acrobat[Rank] .. " Agility" end)
Skill.Hooks.dodge_chance_mod = function(ply, Rank, flChance)
	return flChance + SkillRankValue(Acrobat, Rank)
end
RegisterSkill(Skill)

local BladeDancer = {15, 25, 35}
local Skill = CreateSkill("skill_agi_bladedancer", "Blade Dancer", Branch, 9, 3, "icon16/arrow_rotate_clockwise.png", "Every miss they make sets the rhythm for your next three strikes.", "skill_agi_acrobat")
SetSkillDesc(Skill, function(Rank) return "After you dodge or parry, attack " .. BladeDancer[Rank] .. "% faster for 4 seconds" end)
Skill.Hooks.on_avoid = function(ply, Rank, strKind, entAttacker)
	if SERVER and (strKind == "dodge" or strKind == "parry") then ply:AddBuff("buff_bladedancer", 4, SkillRankValue(BladeDancer, Rank)) end
	return strKind, entAttacker
end
RegisterSkill(Skill)

local Skill = CreateSkill("skill_agi_untouchable", "Untouchable", Branch, 10, 5, "icon16/user_go.png", "Soldiers of Morvaine tell stories about a rebel no one can hit.", {"skill_agi_bladedancer", "skill_str_weaponmaster", "skill_dex_marksman"})
AddSkillStatDesc(Skill, "stat_agility", "Agility", {3, 6, 9, 12, 15})
RegisterSkill(Skill)

local Skill = CreateSkill("skill_agi_windstep", "Wind Step", Branch, 11, 1, "icon16/weather_clouds.png", "Here, then gone, like wind through the Bremergard pines.", "skill_agi_untouchable")
AddSkillStat(Skill, "stat_agility", {10})
SetSkillDesc(Skill, function() return "+10 Agility" end)
MakeCapstone(Skill, 45, function(ply)
	local vecDir = ply:GetAimVector()
	vecDir.z = 0
	vecDir:Normalize()
	ply:SetVelocity(vecDir * 900 + Vector(0, 0, 160))
	ply:EmitSound("ambient/wind/wind_hit2.wav", 75, 120)
	ply:AddBuff("buff_windstep", 6, 40)
	return true
end, "Dash forward, then for 6 seconds gain +40% dodge chance and attack 40% faster.")
RegisterSkill(Skill)
