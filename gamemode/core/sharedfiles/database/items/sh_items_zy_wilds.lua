RegisterBuff({
	Name = "buff_tawnyclaw_pounce",
	PrintName = "Pounce",
	Icon = "icon16/lightning.png",
	Category = "combat",
	Duration = 5,
	Desc = function() return "Your next hit is a critical hit" end,
	Hooks = {
		crit_chance_mod = function(ply, Power, flChance, entVictim)
			return 100, entVictim
		end,
	},
})

RegisterBuff({
	Name = "buff_black_pelt",
	PrintName = "Black Pelt",
	Icon = "icon16/shield.png",
	Category = "combat",
	Duration = 6,
	Desc = function() return "The next hit you take deals 30% less damage" end,
	Hooks = {
		damage_taken_mod = function(ply, Power, Damage, entAttacker)
			if Damage and Damage > 0 then
				Damage = Damage * 0.7
				if SERVER then ply:RemoveBuff("buff_black_pelt") end
			end
			return Damage, entAttacker
		end,
	},
})

RegisterBuff({
	Name = "buff_hollow_horn",
	PrintName = "The Hollow Horn",
	Icon = "icon16/sound.png",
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

local function IsBoss(ent)
	local tblNPC = NPCTable(ent:GetNWString("npc"))
	return tblNPC ~= nil and tblNPC.Boss == true
end

local function IsBeast(ent)
	return IsValid(ent) and (ent.UD_Animal or ent.Race == "beast")
end

local function HealShare(ply, flShare)
	if not SERVER or not IsValid(ply) or not ply:Alive() then return end
	local intMax = ply:GetStat("stat_maxhealth")
	ply:SetHealth(math.min(ply:Health() + math.max(math.Round(intMax * flShare), 1), intMax))
end

local function StrikeLater(ply, entTarget, flMultiplier, flDelay)
	timer.Simple(flDelay or 0, function()
		if IsValid(ply) and ply:Alive() and IsHostileSkillTarget(entTarget) then GAMEMODE:DealSkillDamage(ply, entTarget, flMultiplier) end
	end)
end

GM:MakeUniqueItem("ring_vigor", "unique_crownhorn_band", "Crownhorn Band", {
	Desc = "A ring cut from the base of Crownhorn's antler and polished smooth by a hunter's thumb.",
	Lore = "The stag wore his crown for twenty winters. It sits lighter on a finger.",
	Stats = {stat_maxhealth = 0.6, stat_agility = 0.4},
	Hooks = {on_avoid = function(ply, Rank, strKind, entAttacker)
		if strKind == "dodge" then HealShare(ply, 0.03) end
		return strKind, entAttacker
	end},
	PowerDesc = "Dodging a hit restores 3% of your health.",
})

GM:MakeUniqueItem("weapon_ranged_shortbow", "unique_hartsong", "Hartsong", {
	Desc = "A horn bow strung with gut from the great stag of Hart's Meadow. It hums when you draw it.",
	Lore = "Every hunter in the meadow has heard that sound. Only one ever got close enough to string it.",
	Stats = {stat_dexterity = 0.7, stat_agility = 0.3},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if IsBeast(entVictim) then flChance = flChance + 20 end
		return flChance, entVictim
	end},
	PowerDesc = "Hits on beasts have +20% critical hit chance.",
})

GM:MakeUniqueItem("weapon_melee_iron_hatchet", "unique_redmaw_fang", "Redmaw's Fang", {
	Desc = "An iron hatchet with one of Redmaw's fangs riveted to the beard of the blade. It still has a taste for it.",
	Lore = "The Grey Run wolves pull a stag down by tearing at it from every side. Redmaw only ever needed one bite.",
	Stats = {stat_strength = 0.6, stat_luck = 0.4},
	Hooks = {on_hit = function(ply, Rank, entVictim, intDamage)
		if SERVER and not ply.UD_AbilityHit and math.random() < 0.15 and IsHostileSkillTarget(entVictim) then
			entVictim:EmitSound("wolf/wolf_attack.mp3", 70, math.random(80, 95))
			StrikeLater(ply, entVictim, 0.5, 0.15)
		end
		return entVictim, intDamage
	end},
	PowerDesc = "Hits have a 15% chance to bite again for 50% of your weapon damage.",
})

GM:MakeUniqueItem("neck_medallion_1", "unique_tawnyclaw_eye", "Tawnyclaw's Eye", {
	Desc = "A medallion set with a cat's-eye stone the colour of Tawnyclaw's own. It never seems to blink.",
	Lore = "You never see the hill cat. You see where she was.",
	Stats = {stat_agility = 0.5, stat_dexterity = 0.5},
	Hooks = {
		on_avoid = function(ply, Rank, strKind, entAttacker)
			if SERVER and strKind == "dodge" and IsValid(ply) and ply:Alive() then ply:AddBuff("buff_tawnyclaw_pounce", 5, 1) end
			return strKind, entAttacker
		end,
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and not ply.UD_AbilityHit and ply:HasBuff("buff_tawnyclaw_pounce") then ply:RemoveBuff("buff_tawnyclaw_pounce") end
			return entVictim, intDamage
		end,
	},
	PowerDesc = "Dodging a hit makes your next hit within 5 seconds a critical hit.",
})

GM:MakeUniqueItem("armor_chest_steel", "unique_scarback_hide", "Scarback's Hide", {
	Desc = "A steel cuirass lined with Old Scarback's hide, every arrow scar still in it. He lived through all of them.",
	Lore = "The hunters gave up on him long before he gave up on them.",
	Stats = {stat_maxhealth = 0.7, stat_strength = 0.3},
	Hooks = {damage_taken_mod = function(ply, Rank, Damage, entAttacker)
		if Damage and ply:Health() < ply:GetStat("stat_maxhealth") * 0.4 then Damage = Damage * 0.85 end
		return Damage, entAttacker
	end},
	PowerDesc = "While you are below 40% health, you take 15% less damage.",
})

GM:MakeUniqueItem("ring_strength_3", "unique_scarback_claw", "Scarback's Claw", {
	Desc = "A steel band with one of Old Scarback's claws curled around it like a finger that won't let go.",
	Lore = "That paw took a lot of hunters. Now it works for one.",
	Stats = {stat_strength = 0.7, stat_maxhealth = 0.3},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if IsBeast(entNPC) then HealShare(ply, 0.06) end
		return entNPC
	end},
	PowerDesc = "Killing a beast restores 6% of your health.",
})

GM:MakeUniqueItem("armor_shoulder_silver", "unique_mournhowl_mantle", "Mournhowl Mantle", {
	Desc = "Silver pauldrons hung with Mournhowl's black pelt. In a wind it moves like it is still breathing.",
	Lore = "It howled every night for a pack that was never coming back.",
	Stats = {stat_maxhealth = 0.5, stat_strength = 0.5},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() then ply:AddBuff("buff_black_pelt", 6, 1) end
		return entNPC
	end},
	PowerDesc = "Each kill makes the next hit you take within 6 seconds deal 30% less damage.",
})

GM:MakeUniqueItem("neck_locket_3", "unique_hollow_horn", "The Hollow Horn", {
	Desc = "A hunting horn no bigger than a thumb, hollowed out of a bone that isn't quite a deer's. Blow it and nothing comes out.",
	Lore = "The Huntsman's hounds still hear it.",
	Stats = {stat_dexterity = 0.6, stat_luck = 0.4},
	Hooks = {
		on_kill = function(ply, Rank, entNPC)
			if SERVER and IsValid(ply) and ply:Alive() and not ply:IsMelee() then ply:AddBuff("buff_hollow_horn", 8, 1) end
			return entNPC
		end,
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and not ply.UD_AbilityHit and not ply:IsMelee() and ply:HasBuff("buff_hollow_horn") then ply:RemoveBuff("buff_hollow_horn") end
			return entVictim, intDamage
		end,
	},
	PowerDesc = "Each ranged kill makes your next ranged hit within 8 seconds a critical hit.",
})

GM:MakeUniqueItem("weapon_ranged_silver_recurve", "unique_huntsmans_recurve", "The Huntsman's Recurve", {
	Desc = "A silver-capped recurve that stays cold to the touch even in summer. The string never frays.",
	Lore = "He has been hunting for three hundred years, and he has never once come home.",
	Stats = {stat_dexterity = 0.7, stat_luck = 0.3},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if GAMEMODE:IsNight() then flChance = flChance + 20 end
		return flChance, entVictim
	end},
	PowerDesc = "At night, your hits have +20% critical hit chance.",
})

GM:MakeUniqueItem("armor_boots_glass", "unique_greyghost_treads", "Greyghost Treads", {
	Desc = "Glass sabatons padded with the Grey Ghost's fur. You can't hear yourself walk in them.",
	Lore = "Nobody has ever seen the Grey Ghost twice.",
	Stats = {stat_agility = 0.6, stat_maxhealth = 0.4},
	Hooks = {dodge_chance_mod = function(ply, Rank, flChance)
		return (tonumber(flChance) or 0) + 6
	end},
	PowerDesc = "+6% chance to dodge.",
})

GM:MakeUniqueItem("weapon_melee_ebony_hatchet", "unique_gnawbone", "Gnawbone", {
	Desc = "An ebony hatchet with a rat's tooth as long as a man's finger set into the blade. It is still growing.",
	Lore = "The Mother of Rats chewed through the Necromancer's crypt doors. Twice.",
	Stats = {stat_strength = 0.6, stat_luck = 0.4},
	Hooks = {on_hit = function(ply, Rank, entVictim, intDamage)
		if SERVER and not ply.UD_AbilityHit and math.random() < 0.12 and IsHostileSkillTarget(entVictim) then
			entVictim:EmitSound("rat/rat_attack.mp3", 70, math.random(80, 95))
			StrikeLater(ply, entVictim, 0.35, 0.15)
			StrikeLater(ply, entVictim, 0.35, 0.35)
		end
		return entVictim, intDamage
	end},
	PowerDesc = "Hits have a 12% chance to gnaw twice more, each for 35% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_melee_ebony_beardedaxe", "unique_vargr_claw", "Vargr's Claw", {
	Desc = "An ebony axe with the Ashen Vargr's claws bound along its beard. Under the moon the edge looks wet.",
	Lore = "The curse passes in the blood. The axe only takes the blood.",
	Stats = {stat_strength = 0.7, stat_agility = 0.3},
	Hooks = {
		crit_chance_mod = function(ply, Rank, flChance, entVictim)
			if GAMEMODE:IsNight() then flChance = flChance + 10 end
			return flChance, entVictim
		end,
		on_kill = function(ply, Rank, entNPC)
			if GAMEMODE:IsNight() then HealShare(ply, 0.06) end
			return entNPC
		end,
	},
	PowerDesc = "At night, your hits have +10% critical hit chance and each kill restores 6% of your health.",
})

GM:MakeUniqueItem("armor_chest_graven", "unique_kingsbane_pelt", "Kingsbane's Pelt", {
	Desc = "A gravensteel cuirass under the pelt of the bear that killed a king's whole hunt. The hide alone turns blades.",
	Lore = "The old king named the Chase for his hunts. The bear named it for his.",
	Stats = {stat_maxhealth = 0.7, stat_strength = 0.3},
	Hooks = {damage_taken_mod = function(ply, Rank, Damage, entAttacker)
		if Damage and IsValid(entAttacker) and (IsBeast(entAttacker) or IsBoss(entAttacker)) then Damage = Damage * 0.9 end
		return Damage, entAttacker
	end},
	PowerDesc = "Beasts and bosses deal 10% less damage to you.",
})

GM:MakeUniqueItem("neck_torc_6", "unique_kingsbane_torc", "Kingsbane Torc", {
	Desc = "A twisted gravensteel torc threaded with the old bear's claws. It sits heavy, like a paw on your shoulder.",
	Lore = "Some things in the Chase are older than the Keep.",
	Stats = {stat_strength = 0.6, stat_maxhealth = 0.4},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if IsValid(entVictim) and IsBoss(entVictim) then flChance = flChance + 15 end
		return flChance, entVictim
	end},
	PowerDesc = "Hits on bosses have +15% critical hit chance.",
})
