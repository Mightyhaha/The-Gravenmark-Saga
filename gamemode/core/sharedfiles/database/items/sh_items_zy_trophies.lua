
RegisterBuff({
	Name = "buff_butchers_hymn",
	PrintName = "Butcher's Hymn",
	Icon = "icon16/music.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return "Attacking " .. math.Round(Power * 5) .. "% faster" end,
	Hooks = {
		firerate_mod = function(ply, Power, FireRate)
			if FireRate then FireRate = FireRate * (1 + 0.05 * Power) end
			return FireRate
		end,
	},
})

RegisterBuff({
	Name = "buff_gravelight",
	PrintName = "Gravelight",
	Icon = "icon16/lightbulb.png",
	Category = "combat",
	Duration = 8,
	Desc = function() return "Your next ranged hit is a critical hit" end,
	Hooks = {
		crit_chance_mod = function(ply, Power, flChance, entVictim)
			if not ply:IsMelee() then flChance = 100 end
			return flChance, entVictim
		end,
	},
})

RegisterBuff({
	Name = "buff_kings_warrant",
	PrintName = "The King's Warrant",
	Icon = "icon16/script.png",
	Category = "combat",
	Duration = 6,
	Desc = function() return "Your next melee hit is a critical hit" end,
	Hooks = {
		crit_chance_mod = function(ply, Power, flChance, entVictim)
			if ply:IsMelee() then flChance = 100 end
			return flChance, entVictim
		end,
	},
})

local function BoneBurst(vecPos)
	local Effect = EffectData()
	Effect:SetOrigin(vecPos)
	Effect:SetScale(30)
	Effect:SetMagnitude(30)
	util.Effect("ThumperDust", Effect, true, true)
	sound.Play("physics/body/body_medium_break" .. math.random(2, 4) .. ".wav", vecPos, 80, math.random(85, 100), 1)
end

local function StrikeLater(ply, entTarget, flMultiplier, flDelay)
	timer.Simple(flDelay or 0, function()
		if IsValid(ply) and ply:Alive() and IsHostileSkillTarget(entTarget) then GAMEMODE:DealSkillDamage(ply, entTarget, flMultiplier) end
	end)
end

local function IsBoss(ent)
	local tblNPC = NPCTable(ent:GetNWString("npc"))
	return tblNPC ~= nil and tblNPC.Boss == true
end

GM:MakeUniqueItem("weapon_melee_steel_longsword", "unique_ossuary_blade", "Ossuary Blade", {
	Desc = "A longsword from the Barrow Lord's own tomb. The skull on the pommel belonged to the last man who tried to take it.",
	Lore = "The barrow keeps its dead. This blade keeps a few of its own.",
	Model = {
		{Model = "models/items/weapons/sword_long/sword_long.mdl", Position = Vector(1, -0.76, -0.2), Angle = Angle(-90, 10, 0), Color = Color(170, 172, 168, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(8.64, 0, 0), Angle = Angle(0.01, 180, 0), Scale = Vector(0.6, 0.6, 0.6), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(5.15, 7.75, -0.59), Angle = Angle(-79.16, 0.01, -87.05), Scale = Vector(0.7, 0.7, 0.7), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(5.15, 7.75, 0.59), Angle = Angle(79.14, -0.02, 87.01), Scale = Vector(0.7, 0.7, 0.7), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "smoke", Color = Color(90, 105, 90), Size = 0.5, Amount = 0.3, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_maxhealth = 0.4},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() and IsValid(entNPC) and not ply.UD_OssuaryBurst then
			local vecPos = entNPC:WorldSpaceCenter()
			timer.Simple(0, function()
				if not IsValid(ply) or not ply:Alive() then return end
				BoneBurst(vecPos)
				ply.UD_OssuaryBurst = true
				for _, entTarget in ipairs(GAMEMODE:GetSkillTargets(ply, vecPos, 160)) do
					GAMEMODE:DealSkillDamage(ply, entTarget, 0.4)
				end
				ply.UD_OssuaryBurst = nil
			end)
		end
		return entNPC
	end},
	PowerDesc = "Kills burst into bone shards that hit every enemy within 160 units for 40% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_melee_steel_maul", "unique_skullbreaker", "Skullbreaker", {
	Desc = "A maul crowned with two barrow guards' skulls and horned with grave-claws.",
	Lore = "Bones remember being broken. These ones remember it twice.",
	Model = {
		{Model = "models/nayrbarr/hammer/hammer.mdl", Position = Vector(-10, 0, -0.32), Angle = Angle(88.2, 180, 180), Scale = Vector(2, 2, 2), Color = Color(105, 105, 112, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(8.5, 0, 10.11), Angle = Angle(0, 90, -90), Scale = Vector(0.75, 0.75, 0.75), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(8.5, 0, 10.11), Angle = Angle(0, -90, 90), Scale = Vector(0.75, 0.75, 0.75), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(17.7, -0.09, -3.69), Angle = Angle(-1.01, 139.63, 90), Scale = Vector(0.76, 0.76, 0.76), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(17.7, -0.09, -3.69), Angle = Angle(1.01, -139.63, -90), Scale = Vector(0.76, 0.76, 0.76), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(15.06, -0.03, -3.64), Angle = Angle(15.49, 178.95, 179.72), Scale = Vector(0.81, 0.81, 0.81), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "embers", Color = Color(255, 120, 50), Size = 0.7, Amount = 0.4, Pulse = 1}},
	Stats = {stat_strength = 0.8, stat_maxhealth = 0.2},
	Hooks = {on_hit = function(ply, Rank, entVictim, intDamage)
		if SERVER and not ply.UD_AbilityHit and math.random() < 0.12 and IsHostileSkillTarget(entVictim) and entVictim:Health() > (intDamage or 0) then
			entVictim:Stun(IsBoss(entVictim) and 0.75 or 1.5, 0.1)
			entVictim:EmitSound("physics/body/body_medium_break" .. math.random(2, 4) .. ".wav", 75, math.random(80, 95))
		end
		return entVictim, intDamage
	end},
	PowerDesc = "Hits have a 12% chance to stagger the target for 1.5 seconds (0.75 seconds on bosses).",
})

GM:MakeUniqueItem("weapon_melee_gravensteel_longsword", "unique_barrow_king", "Barrow King's Blade", {
	Desc = "The Necromancer took it from the first king ever laid in the barrows. The king still wants it back.",
	Lore = "Crowns rot. Blades wait.",
	Model = {
		{Model = "models/items/weapons/sword_silver/sword_silver.mdl", Position = Vector(0, -0.76, -0.2), Angle = Angle(-90, 10, 0), Color = Color(150, 162, 150, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(2.55, 0, 4.48), Angle = Angle(0, 90, 89.99), Scale = Vector(0.5, 0.5, 0.5), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(2.55, 0, 4.48), Angle = Angle(0, -90, -89.99), Scale = Vector(0.5, 0.5, 0.5), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_scapula.mdl", Position = Vector(-1.82, -5.29, -7), Angle = Angle(5.98, 100.96, -95.56), Scale = Vector(0.88, 0.88, 0.88), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_scapula.mdl", Position = Vector(1.82, -5.29, -7), Angle = Angle(5.97, -79.04, 84.45), Scale = Vector(0.88, 0.88, 0.88), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_spine.mdl", Position = Vector(-0.02, -1.86, 8.49), Angle = Angle(0, -90, 76.66), Scale = Vector(0.47, 0.47, 0.47), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(2.65, 12.01, -0.73), Angle = Angle(-85.94, 0.05, -87.08), Scale = Vector(0.41, 0.41, 0.41), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(2.65, 12.01, 0.73), Angle = Angle(85.93, -0.05, 86.98), Scale = Vector(0.41, 0.41, 0.41), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(3.11, 18.49, -1.07), Angle = Angle(-85.94, 0.05, -87.08), Scale = Vector(0.41, 0.41, 0.41), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(3.11, 18.49, 1.07), Angle = Angle(85.93, -0.05, 86.98), Scale = Vector(0.41, 0.41, 0.41), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(3.57, 24.96, -1.41), Angle = Angle(-85.94, 0.05, -87.08), Scale = Vector(0.41, 0.41, 0.41), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(3.57, 24.96, 1.41), Angle = Angle(85.93, -0.05, 86.98), Scale = Vector(0.41, 0.41, 0.41), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "glow", Color = Color(60, 200, 90), Size = 0.5, Amount = 1, Pulse = 0.4}, {Type = "smoke", Color = Color(40, 70, 45), Size = 0.6, Amount = 0.4, Pulse = 1}},
	Stats = {stat_strength = 0.5, stat_maxhealth = 0.5},
	Hooks = {on_avoid = function(ply, Rank, strKind, entAttacker)
		if SERVER then
			ply:HealPercent(2)
			if IsHostileSkillTarget(entAttacker) then StrikeLater(ply, entAttacker, 0.5) end
		end
		return strKind, entAttacker
	end},
	PowerDesc = "Blocking, parrying or dodging a hit heals 2% of your max health and strikes the attacker for 50% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_ranged_gravensteel_recurve", "unique_gravelight_bow", "Gravelight Bow", {
	Desc = "A bow backed with ribs, with two skulls staring down the arrow. It glows faintly when something is about to die.",
	Lore = "The Necromancer's watchmen lit the way for the dead with it. Now it lights the way for you.",
	Model = {
		{Model = "models/nayrbarr/bow/bow.mdl", Position = Vector(5.76, 0.22, -27.95), Angle = Angle(0, 171.5, 2.4), Color = Color(205, 195, 175, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(50.13, 32.77, -1.88), Angle = Angle(-57.71, 0, 92.97), Scale = Vector(0.65, 0.65, 0.65), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(28.36, 35.02, -2.11), Angle = Angle(-29.23, 180, 92.97), Scale = Vector(1.08, 1.08, 1.08), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(12.36, 0, 41.5), Angle = Angle(0, 180, 0), Scale = Vector(0.4, 0.4, 0.4), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(0.93, 1.72, -0.26), Angle = Angle(57.71, 0, -87.03), Scale = Vector(0.65, 0.65, 0.65), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs_rib.mdl", Position = Vector(-0.06, -15.7, 0.52), Angle = Angle(29.23, 180, -87.03), Scale = Vector(1.08, 1.08, 1.08), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(12.36, 0, 16.5), Angle = Angle(0, 180, 0), Scale = Vector(0.4, 0.4, 0.4), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "sparkle", Color = Color(150, 255, 170), Size = 0.6, Amount = 0.4, Pulse = 1}},
	Stats = {stat_dexterity = 0.7, stat_luck = 0.3},
	Hooks = {
		on_kill = function(ply, Rank, entNPC)
			if SERVER and IsValid(ply) and ply:Alive() and not ply:IsMelee() then ply:AddBuff("buff_gravelight", 8, 1) end
			return entNPC
		end,
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and not ply.UD_AbilityHit and not ply:IsMelee() and ply:HasBuff("buff_gravelight") then ply:RemoveBuff("buff_gravelight") end
			return entVictim, intDamage
		end,
	},
	PowerDesc = "Ranged kills make your next ranged hit within 8 seconds a critical hit.",
})

GM:MakeUniqueItem("weapon_melee_waraxe", "unique_gravemaw", "Gravemaw", {
	Desc = "Red Hal's axe. Claws line the beard, and two skulls are lashed to the head.",
	Lore = "Hal named it for what it does. The Company named him for what it leaves.",
	Model = {
		{Model = "models/items/weapons/axes/axe.mdl", Position = Vector(0, -0.76, -0.2), Angle = Angle(-90, 10, 0), Color = Color(150, 150, 158, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(2.98, -22.5, -2.11), Angle = Angle(0, 90, 0.01), Scale = Vector(0.45, 0.45, 0.45), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(2.98, 22.5, -2.11), Angle = Angle(0, -90, -0.01), Scale = Vector(0.45, 0.45, 0.45), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(31.97, -0.33, -8.33), Angle = Angle(15.49, -1.05, 179.72), Scale = Vector(0.8, 0.8, 0.8), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(11.19, -0.05, -2.77), Angle = Angle(-15.49, -178.96, -0.28), Scale = Vector(0.5, 0.5, 0.5), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(9.25, -0.04, 18.33), Angle = Angle(88.89, 114.66, 114.67), Scale = Vector(0.44, 0.44, 0.44), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(13.86, -0.12, 19.54), Angle = Angle(81.25, 6.65, 6.58), Scale = Vector(0.42, 0.42, 0.42), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(18.77, -0.21, 19.66), Angle = Angle(70.41, 3.01, 2.84), Scale = Vector(0.42, 0.42, 0.42), Color = Color(225, 215, 190, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(23.3, -0.28, 19.1), Angle = Angle(59.83, 2.01, 1.74), Scale = Vector(0.43, 0.43, 0.43), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "smoke", Color = Color(60, 50, 45), Size = 0.6, Amount = 0.4, Pulse = 1}},
	Stats = {stat_strength = 0.5, stat_luck = 0.5},
	Hooks = {
		crit_chance_mod = function(ply, Rank, flChance, entVictim)
			return flChance + 5, entVictim
		end,
		crit_damage_mod = function(ply, Rank, flMultiplier, entVictim)
			return flMultiplier + 0.5, entVictim
		end,
	},
	PowerDesc = "+5% critical hit chance, and critical hits deal x2.5 damage instead of x2.",
})

GM:MakeUniqueItem("weapon_melee_steel_beardedaxe", "unique_butchers_hymn", "Butcher's Hymn", {
	Desc = "A cleaver of an axe with a meathook on its back. Thorne's camp butcher sang while he worked.",
	Lore = "Every verse ends the same way.",
	Model = {
		{Model = "models/nayrbarr/axe/axe.mdl", Position = Vector(-0.13, -11.81, -3.39), Angle = Angle(0, 73.7, -90), Color = Color(150, 118, 100, 255)},
		{Model = "models/props_junk/meathook001a.mdl", Position = Vector(-2.35, -6.61, -4.88), Angle = Angle(89.19, -6.11, 0), Scale = Vector(0.24, 0.24, 0.24), Color = Color(120, 110, 105, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(4.58, -3.4, 4.81), Angle = Angle(-90, 90, 0), Scale = Vector(0.36, 0.36, 0.36), Color = Color(190, 120, 110, 255), Material = "models/flesh"},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(0.02, 3.4, 4.81), Angle = Angle(90, -90, 0), Scale = Vector(0.36, 0.36, 0.36), Color = Color(190, 120, 110, 255), Material = "models/flesh"},
	},
	Effects = {{Type = "smoke", Color = Color(90, 30, 25), Size = 0.5, Amount = 0.35, Pulse = 1}},
	Stats = {stat_strength = 0.7, stat_maxhealth = 0.3},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() then
			ply:AddBuff("buff_butchers_hymn", 8, math.min(ply:GetBuffPower("buff_butchers_hymn") + 1, 3))
		end
		return entNPC
	end},
	PowerDesc = "Each kill adds a verse to the Hymn: attack 5% faster for 8 seconds, up to 3 verses.",
})

GM:MakeUniqueItem("weapon_melee_silver_beardedaxe", "unique_long_drop", "The Long Drop", {
	Desc = "Jasper Crane's axe, black from the haft to the edge. He used it on the men the rope didn't finish.",
	Lore = "The Gallows Company had one rule. Somebody always falls.",
	Model = {
		{Model = "models/items/weapons/axes/axe.mdl", Position = Vector(0, -0.76, -0.2), Angle = Angle(-90, 10, 0), Color = Color(85, 80, 82, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(2.98, -22.5, -2.11), Angle = Angle(0, 90, 0.01), Scale = Vector(0.45, 0.45, 0.45), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "smoke", Color = Color(40, 35, 35), Size = 0.6, Amount = 0.4, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_luck = 0.4},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and IsValid(entNPC) then
			local vecPos = entNPC:GetPos()
			local entNext, flBest
			for _, ent in ipairs(ents.FindInSphere(vecPos, 320)) do
				if ent ~= entNPC and IsHostileSkillTarget(ent) then
					local flDist = ent:GetPos():DistToSqr(vecPos)
					if not flBest or flDist < flBest then entNext, flBest = ent, flDist end
				end
			end
			if entNext then
				entNext:EmitSound("physics/wood/wood_box_impact_hard" .. math.random(1, 3) .. ".wav", 75, math.random(80, 95))
				StrikeLater(ply, entNext, 0.8, 0.3)
			end
		end
		return entNPC
	end},
	PowerDesc = "Each kill springs the trap on the nearest enemy within 320 units, hitting it for 80% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_melee_glass_maul", "unique_hill_kings_maul", "Hill-King's Maul", {
	Desc = "Hrothmund's second weapon, buried at his feet in case the first one failed him. Nobody had to lift it until he woke without his sword.",
	Lore = "The barrow kings went into the ground armed twice. They had enemies on both sides of death.",
	Model = {
		{Model = "models/nayrbarr/hammer/hammer.mdl", Position = Vector(-10, 0, -0.32), Angle = Angle(88.2, 180, 180), Scale = Vector(2, 2, 2), Color = Color(200, 180, 120, 255)},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(8.5, 0, 10.11), Angle = Angle(0, 90, -90), Scale = Vector(0.75, 0.75, 0.75), Color = Color(225, 215, 190, 255)},
	},
	Effects = {{Type = "sparkle", Color = Color(230, 200, 120), Size = 0.6, Amount = 0.35, Pulse = 1}},
	Stats = {stat_strength = 0.7, stat_maxhealth = 0.3},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if IsValid(entVictim) and entVictim:IsCreature() and EntityHealthFraction(entVictim) >= 0.9 then flChance = flChance + 30 end
		return flChance, entVictim
	end},
	PowerDesc = "Hits on an enemy above 90% health have +30% critical hit chance.",
})

GM:MakeUniqueItem("weapon_melee_gravensteel_mace", "unique_kings_warrant", "The King's Warrant", {
	Desc = "Ser Roderick Quaile's mace, black iron banded with gold. The Hand of the King never needed a writ to open a door. He carried this instead.",
	Lore = "Every blow it lands is entered in the record. Every blow it turns aside is answered.",
	Model = {
		{Model = "models/nayrbarr/hammer/hammer.mdl", Position = Vector(-5, 0, -0.16), Angle = Angle(88.2, 180, 180), Scale = Vector(1.15, 1.15, 1.15), Color = Color(62, 60, 70, 255)},
	},
	Effects = {{Type = "glow", Color = Color(230, 190, 90), Size = 0.4, Amount = 1, Pulse = 0.6}, {Type = "sparkle", Color = Color(235, 210, 140), Size = 0.4, Amount = 0.25, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_maxhealth = 0.4},
	Hooks = {
		on_avoid = function(ply, Rank, strKind, entAttacker)
			if SERVER and IsValid(ply) and ply:Alive() then ply:AddBuff("buff_kings_warrant", 6, 1) end
			return strKind, entAttacker
		end,
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and not ply.UD_AbilityHit and ply:IsMelee() and ply:HasBuff("buff_kings_warrant") then ply:RemoveBuff("buff_kings_warrant") end
			return entVictim, intDamage
		end,
	},
	PowerDesc = "Blocking, parrying or dodging a hit makes your next melee hit within 6 seconds a critical hit.",
})

GM:MakeUniqueItem("weapon_melee_daedric_longsword", "unique_the_other_hand", "The Other Hand", {
	Desc = "Corvin Valcrest's sword, pale steel with a gilded hilt, balanced to the ounce for either hand. He never lost a duel with it, until he did.",
	Lore = "Everyone watches the right hand.",
	Model = {
		{Model = "models/nayrbarr/sword/sword.mdl", Position = Vector(-16.4, -0.3, 0), Angle = Angle(98.3, 0, 0), Color = Color(232, 222, 190, 255)},
	},
	Effects = {{Type = "glow", Color = Color(240, 225, 170), Size = 0.35, Amount = 1, Pulse = 0.8}, {Type = "sparkle", Color = Color(245, 235, 200), Size = 0.4, Amount = 0.3, Pulse = 1}},
	Stats = {stat_strength = 0.5, stat_agility = 0.5},
	Hooks = {on_hit = function(ply, Rank, entVictim, intDamage)
		if SERVER and not ply.UD_AbilityHit and ply:IsMelee() and IsHostileSkillTarget(entVictim) then
			if ply.UD_OtherHandTarget ~= entVictim or CurTime() - (ply.UD_OtherHandLast or 0) > 3 then
				ply.UD_OtherHandTarget = entVictim
				ply.UD_OtherHandCount = 0
			end
			ply.UD_OtherHandLast = CurTime()
			ply.UD_OtherHandCount = (ply.UD_OtherHandCount or 0) + 1
			if ply.UD_OtherHandCount >= 3 then
				ply.UD_OtherHandCount = 0
				entVictim:EmitSound("physics/metal/metal_solid_impact_bullet" .. math.random(1, 4) .. ".wav", 70, math.random(120, 135))
				StrikeLater(ply, entVictim, 0.7, 0.15)
			end
		end
		return entVictim, intDamage
	end},
	PowerDesc = "Every third melee hit in a row on the same enemy is followed by a strike from the other hand for 70% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_melee_dreadforged_spear", "unique_wyrmfang", "Wyrmfang Partisan", {
	Desc = "A spear lashed with fangs from something that should never have grown that large.",
	Lore = "It strikes twice, because the thing it came from always did.",
	Model = {
		{Model = "models/nayrbarr/spear/spear.mdl", Position = Vector(-19.99, -0.89, -0.08), Angle = Angle(83.4, 175.2, 180), Color = Color(160, 140, 120, 255)},
		{Model = "models/gibs/antlion_gib_medium_3a.mdl", Position = Vector(0.84, 24.83, 7.27), Angle = Angle(85.55, -167.22, 90), Scale = Vector(0.69, 0.69, 0.69)},
		{Model = "models/gibs/antlion_gib_medium_3a.mdl", Position = Vector(3.16, 24.74, 6.88), Angle = Angle(-85.55, 167.22, -90), Scale = Vector(0.69, 0.69, 0.69)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-6.68, -0.4, 11.32), Angle = Angle(-28.52, 34.86, -54.53), Scale = Vector(0.57, 0.57, 0.57)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-6.84, 1.25, 11.11), Angle = Angle(-30.15, -33.51, 53.87), Scale = Vector(0.57, 0.57, 0.57)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-7.99, 0.98, 9.93), Angle = Angle(28.52, -34.86, 125.47), Scale = Vector(0.57, 0.57, 0.57)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-7.82, -0.66, 10.13), Angle = Angle(30.15, 33.51, -126.13), Scale = Vector(0.57, 0.57, 0.57)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(43.89, -0.81, -13.01), Angle = Angle(15.49, -1.05, 179.72), Scale = Vector(0.55, 0.55, 0.55)},
	},
	Effects = {{Type = "sparkle", Color = Color(200, 220, 120), Size = 0.5, Amount = 0.3, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_agility = 0.4},
	Hooks = {on_hit = function(ply, Rank, entVictim, intDamage)
		if SERVER and not ply.UD_AbilityHit and math.random() < 0.15 and IsHostileSkillTarget(entVictim) then
			entVictim:EmitSound("npc/antlion/attack_single" .. math.random(1, 3) .. ".wav", 70, math.random(110, 125))
			StrikeLater(ply, entVictim, 0.6, 0.15)
		end
		return entVictim, intDamage
	end},
	PowerDesc = "Hits have a 15% chance to strike again for 60% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_melee_dreadforged_oathblade", "unique_sawtooth", "Sawtooth", {
	Desc = "A sword studded with claws pulled from the Night Beast's hide. Every one of them points back at you.",
	Lore = "It does not cut. It catches.",
	Model = {
		{Model = "models/nayrbarr/sword/sword.mdl", Position = Vector(-16.4, -0.3, 0), Angle = Angle(98.3, 0, 0), Color = Color(175, 170, 160, 255)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(6.47, 0.03, -3.49), Angle = Angle(1.01, 47.25, -90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(6.47, 0.03, -3.49), Angle = Angle(-1.01, -47.25, 90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(2.05, 0.11, 1.28), Angle = Angle(1.01, 47.25, -90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(2.05, 0.11, 1.28), Angle = Angle(-1.01, -47.25, 90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-2.36, 0.18, 6.05), Angle = Angle(1.01, 47.25, -90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-2.36, 0.18, 6.05), Angle = Angle(-1.01, -47.25, 90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-6.77, 0.26, 10.83), Angle = Angle(1.01, 47.25, -90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(-6.77, 0.26, 10.83), Angle = Angle(-1.01, -47.25, 90), Scale = Vector(0.49, 0.49, 0.49)},
		{Model = "models/gibs/antlion_gib_medium_3a.mdl", Position = Vector(-0.27, -3.91, -8.32), Angle = Angle(-85.55, 147.1, -90), Scale = Vector(0.32, 0.32, 0.32)},
		{Model = "models/gibs/antlion_gib_medium_3a.mdl", Position = Vector(-0.27, -3.91, -8.32), Angle = Angle(85.55, -147.1, 90), Scale = Vector(0.32, 0.32, 0.32)},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(22.66, -0.25, -5.94), Angle = Angle(-1.01, -15.49, 90), Scale = Vector(0.52, 0.52, 0.52)},
	},
	Stats = {stat_strength = 0.6, stat_luck = 0.4},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if IsValid(entVictim) and entVictim:IsCreature() and EntityHealthFraction(entVictim) < 0.3 then flChance = 100 end
		return flChance, entVictim
	end},
	PowerDesc = "Hits on enemies below 30% health are always critical hits.",
})
