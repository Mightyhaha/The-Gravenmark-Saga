RegisterBuff({
	Name = "buff_torn_banner",
	PrintName = "The Torn Banner",
	Icon = "icon16/flag_red.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return "+" .. math.Round(Power * 4) .. "% critical hit chance" end,
	Hooks = {
		crit_chance_mod = function(ply, Power, flChance, entVictim)
			return (tonumber(flChance) or 0) + 4 * Power, entVictim
		end,
	},
})

local function StrikeLater(ply, entTarget, flMultiplier, flDelay)
	timer.Simple(flDelay or 0, function()
		if IsValid(ply) and ply:Alive() and IsHostileSkillTarget(entTarget) then GAMEMODE:DealSkillDamage(ply, entTarget, flMultiplier) end
	end)
end

local function RaidTrinket(strBase, strName, strPrintName, intLevel, tblInfo)
	local tblBase = GM.DataBase.Items[strBase]
	if not tblBase then return end
	local Item = GM:MakeRarityItem(tblBase, strName, strPrintName, "epic")
	Item.Level = intLevel
	Item.SellPrice = math.max(math.Round(GM:GetGearPrice(intLevel, 0.9) * GM.Rarities.epic.SellShare), 1)
	GM:AddRarityStats(Item, tblInfo.Stats, GM.Rarities.epic.Budget * GM.RarityTuning.PowerStatShare)
	Item.Desc = tblInfo.Desc
	Item.Lore = tblInfo.Lore
	Item.Hooks = tblInfo.Hooks
	Item.PowerDesc = tblInfo.PowerDesc
	Item.Unique = true
	GM.LootPool.epic = GM.LootPool.epic or {}
	if not table.HasValue(GM.LootPool.epic, strName) then table.insert(GM.LootPool.epic, strName) end
	Register.Item(Item)
	return Item
end

GM:MakeUniqueItem("weapon_melee_shortsword", "unique_campfire_brand", "Campfire Brand", {
	Desc = "A raider's short sword with an oil rag still knotted round the blade. He meant to set Ulric's tents alight with it.",
	Lore = "The camp fires are lit every night. Only some of them are meant to be.",
	Effects = {{Type = "embers", Color = Color(255, 140, 60), Size = 0.5, Amount = 0.35, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_luck = 0.4},
	Hooks = {
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and not ply.UD_AbilityHit then ply.UD_BrandHit = tonumber(intDamage) or ply.UD_BrandHit end
			return entVictim, intDamage
		end,
		on_kill = function(ply, Rank, entNPC)
			if SERVER and IsValid(ply) and IsValid(entNPC) then
				local vecPos = entNPC:GetPos()
				local intBurn = math.max(math.Round((ply.UD_BrandHit or 1) * 0.08), 1)
				local boolAny = false
				for _, entTarget in ipairs(GAMEMODE:GetSkillTargets(ply, vecPos, 160)) do
					if entTarget ~= entNPC and entTarget.IgniteFor then
						entTarget:IgniteFor(3, intBurn, ply)
						boolAny = true
					end
				end
				if boolAny then sound.Play("ambient/fire/ignite.wav", vecPos, 75, math.random(95, 110), 1) end
			end
			return entNPC
		end,
	},
	PowerDesc = "Kills spread the fire: every enemy within 160 units of the one you slew catches alight for 3 seconds.",
})

RaidTrinket("ring_vigor", "unique_stockade_ring", "Stockade Ring", 20, {
	Desc = "A ring hammered out of an iron staple pulled from Ulric's palisade, still bent to the shape of the stake it held.",
	Lore = "A wall is only a row of sharpened logs until somebody stands behind it.",
	Stats = {stat_maxhealth = 0.6, stat_strength = 0.4},
	Hooks = {on_avoid = function(ply, Rank, strKind, entAttacker)
		if SERVER and IsValid(ply) and ply:Alive() and (strKind == "block" or strKind == "parry") then ply:HealPercent(4) end
		return strKind, entAttacker
	end},
	PowerDesc = "Blocking or parrying a hit restores 4% of your max health.",
})

GM:MakeUniqueItem("weapon_ranged_steel_crossbow", "unique_sentrys_crossbow", "Sentry's Crossbow", {
	Desc = "The crossbow that hung in the watchtower by Ulric's gate. The raiders took it down first, and you can see why.",
	Lore = "The sentry never missed a man at the treeline. He never saw the ones already inside.",
	Stats = {stat_dexterity = 0.7, stat_luck = 0.3},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if IsValid(entVictim) and not ply:IsMelee() and ply:GetPos():DistToSqr(entVictim:GetPos()) > 800 * 800 then flChance = 100 end
		return flChance, entVictim
	end},
	PowerDesc = "Ranged hits on enemies more than 800 units away are always critical hits.",
})

RaidTrinket("neck_medallion_2", "unique_muster_medallion", "Muster Medallion", 50, {
	Desc = "A bronze medallion stamped with the Dunmarrow boar. Ulric gives one to every levyman who holds the gate, and the raiders collect them.",
	Lore = "Stand when the bell rings. Fall back when it stops.",
	Stats = {stat_maxhealth = 0.6, stat_strength = 0.4},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() and ply:Health() < ply:GetMaximumHealth() * 0.5 then ply:HealPercent(6) end
		return entNPC
	end},
	PowerDesc = "Kills you make while below half health restore 6% of your max health.",
})

GM:MakeUniqueItem("weapon_melee_silver_partisan", "unique_torn_banner", "The Torn Banner", {
	Desc = "A war-partisan with a raiders' banner still lashed below the blade, half of it torn away in the fighting at Ulric's gate.",
	Lore = "Every raid has a banner, and every banner needs a fool to carry it home.",
	Effects = {{Type = "smoke", Color = Color(70, 40, 35), Size = 0.5, Amount = 0.3, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_luck = 0.4},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() then
			ply:AddBuff("buff_torn_banner", 8, math.min(ply:GetBuffPower("buff_torn_banner") + 1, 5))
		end
		return entNPC
	end},
	PowerDesc = "Each kill raises the banner: +4% critical hit chance for 8 seconds, up to 5 times.",
})

GM:MakeUniqueItem("armor_shield_glass", "unique_gatewardens_shield", "Gatewarden's Shield", {
	Desc = "The shield of the levyman who held Ulric's gate alone until the bell stopped ringing. Every dent in it faces outward.",
	Lore = "Nobody comes through the gate. Nobody.",
	Stats = {stat_maxhealth = 0.6, stat_strength = 0.4},
	Hooks = {
		block_chance_mod = function(ply, Rank, flChance)
			return (tonumber(flChance) or 0) + 6
		end,
		on_avoid = function(ply, Rank, strKind, entAttacker)
			if SERVER and strKind == "block" and IsHostileSkillTarget(entAttacker) then StrikeLater(ply, entAttacker, 0.4, 0.1) end
			return strKind, entAttacker
		end,
	},
	PowerDesc = "+6% chance to block with a shield. Blocking a hit strikes the attacker back for 40% of your weapon damage.",
})

GM:MakeUniqueItem("weapon_melee_ebony_beardedaxe", "unique_raidbreaker", "Raidbreaker", {
	Desc = "A black bearded axe taken from the raid's warlord, its edge notched by shields and by the stakes of Ulric's palisade.",
	Lore = "A raid breaks the moment its captain looks behind him.",
	Effects = {{Type = "smoke", Color = Color(45, 40, 40), Size = 0.6, Amount = 0.35, Pulse = 1}},
	Stats = {stat_strength = 0.7, stat_luck = 0.3},
	Hooks = {crit_chance_mod = function(ply, Rank, flChance, entVictim)
		if SERVER and IsValid(entVictim) and entVictim:IsCreature() then
			local entFoe = entVictim:IsNPC() and entVictim:GetEnemy() or entVictim.UD_Enemy
			if IsValid(entFoe) and entFoe ~= ply then flChance = (tonumber(flChance) or 0) + 50 end
		end
		return flChance, entVictim
	end},
	PowerDesc = "+50% critical hit chance against enemies that are fighting someone else.",
})

GM:MakeUniqueItem("armor_chest_graven", "unique_last_stand", "The Last Stand", {
	Desc = "A gravensteel cuirass the raiders stripped from one of Ulric's household guard. There is blood on the straps, and none of it ran down the back.",
	Lore = "He never turned around. The armour remembers.",
	Stats = {stat_maxhealth = 0.7, stat_strength = 0.3},
	Hooks = {damage_taken_mod = function(ply, Rank, Damage, entAttacker)
		if Damage and Damage > 0 and ply:Health() < ply:GetMaximumHealth() * 0.35 then Damage = Damage * 0.75 end
		return Damage, entAttacker
	end},
	PowerDesc = "While you are below 35% health, hits against you deal 25% less damage.",
})
