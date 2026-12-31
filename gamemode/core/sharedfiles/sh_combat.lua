local Player = FindMetaTable("Player")

GM.Combat = {
	ReferenceHealthPerLevel = 20,
	ReferenceDamagePerLevel = 3,
	HitsToKillAtLevel1 = 4,
	HitsToKillAtMaxLevel = 6,
	HitsToDieUnarmored = 12,
	EarlyNPCDamage = 1.5,
	EarlyNPCHealth = 1.25,
	EarlyNPCFadeLevel = 25,
	WeaponPowerBase = 8,
	WeaponPowerPerLevel = 0.55,
	ExpectedStatPerLevel = 0.58,
	ExpectedSkillStat = {
		{Level = 1, PerLevel = 1, Points = 5},
		{Level = 20, PerLevel = 3, Points = 15},
		{Level = 105, PerLevel = 5, Points = 25},
	},
	StatDamageDivisor = 10,
	ExpectedArmorBase = 10,
	ExpectedArmorPerLevel = 3,
	LevelDifferenceStep = 0.03,
	LevelDifferenceMin = 0.25,
	LevelDifferenceMax = 1.5,
	BossNPCDamageTaken = 0.25,
	AgilityMoveSpeed = 4,
	BootSpeedBase = 6,
	BootSpeedPerLevel = 0.25,
	AgilityFireRateDivisor = 40,
	WeaponTierHalfGap = 5,
	ArmorTierHalfGap = 6,
	ReferenceFireRate = 1.5,
	BaseCritChance = 0.05,
	PriceBase = 16,
	PriceExponent = 1.5,
	ArmorPriceFactor = 0.6,
	CraftValueShare = 0.5,
	CraftUnitsAtBandTop = 10,
	MaxTradeTier = 15,
	ShopGearMaxLevel = 20,
	ShopMaterialMaxBand = 2,
	LeatherDropChance = 0.5,
	ClothDropChance = 4,
}

GM.WeaponClasses = {
	sword = {PrintName = "Sword", FireRate = 1.7, Output = 1, HoldType = "melee"},
	axe = {PrintName = "Axe", FireRate = 1.4, Output = 1, CritBonus = 0.1, HoldType = "melee"},
	spear = {PrintName = "Spear", FireRate = 1.2, Output = 0.95, Range = 95, HoldType = "melee"},
	hammer = {PrintName = "Hammer", FireRate = 0.9, Output = 1.05, HoldType = "melee"},
	greatsword = {PrintName = "Greatsword", FireRate = 1.2, Output = 1.25, HoldType = "melee2", TwoHanded = true},
	greataxe = {PrintName = "Greataxe", FireRate = 1.0, Output = 1.25, CritBonus = 0.15, HoldType = "melee2", TwoHanded = true},
	halberd = {PrintName = "Halberd", FireRate = 0.95, Output = 1.2, Range = 115, HoldType = "melee2", TwoHanded = true},
	bow = {PrintName = "Bow", FireRate = 2, ReloadTime = 0.5, Output = 0.85, HoldType = "pistol", AmmoType = "ud_arrow", ClipSize = 1, Accuracy = 0.015, Sound = "weapons/iceaxe/iceaxe_swing1.wav", ReloadSound = "weapons/crossbow/bolt_skewer1.wav"},
	crossbow = {PrintName = "Crossbow", FireRate = 2, ReloadTime = 1.5, Output = 0.9, HoldType = "crossbow", AmmoType = "ud_bolt", ClipSize = 1, Accuracy = 0.004, Sound = "weapons/crossbow/fire1.wav", ReloadSound = "weapons/crossbow/bolt_load1.wav"},
}

for _, Class in pairs(GM.WeaponClasses) do
	if Class.AmmoType then game.AddAmmoType({name = Class.AmmoType, dmgtype = DMG_BULLET, tracer = TRACER_LINE, maxcarry = 9999}) end
end

function GM:GetWeaponCycleRate(strClass)
	local Class = self.WeaponClasses[strClass]
	if not Class.ReloadTime then return Class.FireRate end
	return 1 / (1 / Class.FireRate + Class.ReloadTime)
end

GM.SlotUnlockLevel = {
	slot_primaryweapon = 1,
	slot_chest = 1,
	slot_offhand = 1,
	slot_boots = 5,
	slot_waist = 10,
	slot_helm = 15,
	slot_shoulder = 20,
	slot_neck = 30,
	slot_ring_1 = 15,
	slot_ring_2 = 15,
	slot_tool = 1,
}

GM.ArmorSlotShare = {
	slot_chest = 1.5,
	slot_offhand = 1.2,
	slot_helm = 1,
	slot_shoulder = 1,
	slot_waist = 1,
	slot_boots = 0.3,
}

GM.LevelGrowth = {
	stat_maxhealth = 6,
	stat_strength = 1 / 3,
	stat_dexterity = 1 / 3,
}

function GM:GetStatDamageMultiplier(intStat)
	return 1 + (math.max(tonumber(intStat) or 1, 1) - 1) / self.Combat.StatDamageDivisor
end

function GM:GetExpectedWeaponPower(intLevel)
	return self.Combat.WeaponPowerBase + self.Combat.WeaponPowerPerLevel * intLevel
end

function GM:GetExpectedSkillStat(intLevel)
	local intTotal = 0
	for _, Step in ipairs(self.Combat.ExpectedSkillStat or {}) do
		intTotal = intTotal + math.Clamp((intLevel - Step.Level + 1) * Step.PerLevel, 0, Step.Points)
	end
	return intTotal
end

function GM:GetExpectedPlayerDamage(intLevel)
	local intStat = 1 + self.Combat.ExpectedStatPerLevel * (intLevel - 1) + self:GetExpectedSkillStat(intLevel)
	return self:GetExpectedWeaponPower(intLevel) * self:GetStatDamageMultiplier(intStat)
end

function GM:GetExpectedPlayerHealth(intLevel)
	local tblStat = GAMEMODE and StatTable("stat_maxhealth")
	return (tblStat and tblStat.Default or 100) + self.LevelGrowth.stat_maxhealth * (intLevel - 1)
end

function GM:GetHitsToKill(intLevel)
	local Fraction = (math.Clamp(intLevel, 1, self.MaxLevel) - 1) / math.max(self.MaxLevel - 1, 1)
	return self.Combat.HitsToKillAtLevel1 + (self.Combat.HitsToKillAtMaxLevel - self.Combat.HitsToKillAtLevel1) * Fraction
end

function GM:GetEarlyNPCScale(intNPCLevel, flBonus)
	local intFade = self.Combat.EarlyNPCFadeLevel
	local Fraction = math.Clamp((intFade - (tonumber(intNPCLevel) or 1)) / math.max(intFade - 1, 1), 0, 1)
	return 1 + ((flBonus or 1) - 1) * Fraction
end

function GM:GetLevelDifferenceFactor(intDifference)
	local Factor = 1 + self.Combat.LevelDifferenceStep * (intDifference or 0)
	return math.Clamp(Factor, self.Combat.LevelDifferenceMin, self.Combat.LevelDifferenceMax)
end

function GM:GetOutgoingDamageScale(intNPCLevel, intPlayerLevel)
	intNPCLevel = math.max(tonumber(intNPCLevel) or 1, 1)
	local Health = intNPCLevel * self.Combat.ReferenceHealthPerLevel
	local Scale = Health / (self:GetHitsToKill(intNPCLevel) * self:GetExpectedPlayerDamage(intNPCLevel))
	return Scale * self:GetLevelDifferenceFactor((intPlayerLevel or intNPCLevel) - intNPCLevel)
end

function GM:GetExpectedArmor(intLevel)
	return self.Combat.ExpectedArmorBase + self.Combat.ExpectedArmorPerLevel * intLevel
end

function GM:GetArmorDamageFactor(intArmor, intLevel)
	local Expected = self:GetExpectedArmor(math.max(intLevel or 1, 1))
	return Expected / (Expected + math.max(intArmor or 0, 0))
end

function GM:GetNPCHitDamage(tblNPCTable, intNPCLevel, plyVictim)
	intNPCLevel = math.max(tonumber(intNPCLevel) or 1, 1)
	local Strength = (tblNPCTable.DamagePerLevel or 0) / self.Combat.ReferenceDamagePerLevel
	local Damage = Strength * self:GetExpectedPlayerHealth(intNPCLevel) / self.Combat.HitsToDieUnarmored * self:GetEarlyNPCScale(intNPCLevel, self.Combat.EarlyNPCDamage)
	if IsValid(plyVictim) and plyVictim:IsPlayer() then
		Damage = Damage * self:GetArmorDamageFactor((plyVictim:GetArmorRating() or 1) - 1, intNPCLevel)
		Damage = Damage * self:GetLevelDifferenceFactor(intNPCLevel - plyVictim:GetLevel())
	end
	return Damage
end

GM.CraftBands = {"scrap", "iron", "steel", "silver", "glass", "ebony", "graven", "dread"}

function GM:GetCraftBand(intLevel)
	return math.Clamp(math.floor(intLevel / 20) + 1, 1, #self.CraftBands)
end

function GM:GetCritChance(plyAttacker, tblWeapon)
	local intLuck = IsValid(plyAttacker) and plyAttacker:GetStat("stat_luck") or 1
	local Chance = 1 / math.max(math.Round(1 / self.Combat.BaseCritChance / (1 + intLuck / 50)), 1)
	return Chance + ((tblWeapon and tblWeapon.CritBonus) or 0)
end

function GM:GetWeaponTierPower(strClass, intLevel)
	local Class = self.WeaponClasses[strClass]
	local Offset = math.min(self.Combat.WeaponTierHalfGap, intLevel)
	local Crit = 1 + self.Combat.BaseCritChance
	local Reference = self:GetExpectedWeaponPower(intLevel + Offset) * self.Combat.ReferenceFireRate * Crit
	return math.max(math.Round(Reference * Class.Output / (self:GetWeaponCycleRate(strClass) * (Crit + (Class.CritBonus or 0)))), 1)
end

function GM:GetRawArmorTierValue(strSlot, intLevel)
	local Share = self.ArmorSlotShare[strSlot]
	if not Share then return 0 end
	local Available = 0
	for strOther, Weight in pairs(self.ArmorSlotShare) do
		if (self.SlotUnlockLevel[strOther] or 1) <= intLevel then Available = Available + Weight end
	end
	local Offset = math.min(self.Combat.ArmorTierHalfGap, intLevel)
	return math.max(math.Round(self:GetExpectedArmor(intLevel + Offset) * Share / math.max(Available, Share)), 1)
end

function GM:GetArmorTierValue(strSlot, intLevel)
	local Value = self:GetRawArmorTierValue(strSlot, intLevel)
	local intUnlock = self.SlotUnlockLevel[strSlot] or 1
	for _, intBoundary in pairs(self.SlotUnlockLevel) do
		if intBoundary >= intUnlock and intBoundary < intLevel then
			Value = math.max(Value, self:GetRawArmorTierValue(strSlot, intBoundary))
		end
	end
	return Value
end

function GM:GetGearPrice(intLevel, flFactor)
	return math.max(math.Round(self.Combat.PriceBase * intLevel ^ self.Combat.PriceExponent * (flFactor or 1)), 1)
end

function GM:GetArmorPrice(strSlot, intLevel)
	return self:GetGearPrice(intLevel, self.Combat.ArmorPriceFactor * (self.ArmorSlotShare[strSlot] or 1))
end

GM.QuestRewards = {
	starter = {Exp = 0.5, Money = 0.5},
	main = {Exp = 0.9, Money = 0.6},
	side = {Exp = 0.4, Money = 0.4},
	trade = {Exp = 0.2, Money = 0.4},
}

GM.KillExp = {
	Scale = 1 / 12,
	MinRatio = 0.25,
	MaxRatio = 1.5,
	LevelDivisor = 40,
	EarlyBonus = 2,
	EarlyFullUntil = 10,
	EarlyEndsAt = 20,
}

function GM:GetEarlyExpBonus(flPlayerLevel)
	local KillExp = self.KillExp
	local flFade = math.Clamp((KillExp.EarlyEndsAt - (flPlayerLevel or 1)) / (KillExp.EarlyEndsAt - KillExp.EarlyFullUntil), 0, 1)
	return 1 + (KillExp.EarlyBonus - 1) * flFade
end

function GM:GetKillExp(entNPC, flPlayerLevel)
	local KillExp = self.KillExp
	local flRatio = math.Clamp(entNPC:GetLevel() / math.max(flPlayerLevel or 1, 1), KillExp.MinRatio, KillExp.MaxRatio)
	return entNPC:GetMaxHealth() * flRatio * KillExp.Scale * (1 + entNPC:GetLevel() / KillExp.LevelDivisor) * self:GetEarlyExpBonus(flPlayerLevel)
end

function GM:GetQuestExp(intLevel, strKind)
	local tblKind = self.QuestRewards[strKind or "side"] or self.QuestRewards.side
	return math.max(math.Round(ExpToNextLevel(intLevel) * tblKind.Exp), 10)
end

function GM:GetQuestMoney(intLevel, strKind)
	local tblKind = self.QuestRewards[strKind or "side"] or self.QuestRewards.side
	return math.max(math.Round(self:GetGearPrice(intLevel) * tblKind.Money), 10)
end

function GM:GetQuestGear(strKind, intLevel)
	local strBest, intBest, strLowest, intLowest
	for strName, tblItem in pairs(self.DataBase.Items) do
		if tblItem.Crafted and not tblItem.Generated and (tblItem.WeaponClass == strKind or (not tblItem.WeaponClass and tblItem.Slot == strKind)) then
			local intItemLevel = tblItem.Level or 1
			if intItemLevel <= intLevel and (not intBest or intItemLevel > intBest or (intItemLevel == intBest and strName < strBest)) then
				strBest, intBest = strName, intItemLevel
			end
			if not intLowest or intItemLevel < intLowest or (intItemLevel == intLowest and strName < strLowest) then
				strLowest, intLowest = strName, intItemLevel
			end
		end
	end
	return strBest or strLowest
end

function GM:GetTradeTier(intLevel)
	return math.Clamp(math.ceil(intLevel / 10), 1, self.Combat.MaxTradeTier)
end

function GM:GetLevelGrowthTotal(strStat, intLevel)
	local Rate = self.LevelGrowth[strStat] or 0
	return math.floor((math.max(intLevel, 1) - 1) * Rate + 0.0001)
end

if SERVER then
	function Player:ApplyLevelGrowth(intFromLevel, intToLevel)
		for strStat in pairs(GAMEMODE.LevelGrowth) do
			local intDelta = GAMEMODE:GetLevelGrowthTotal(strStat, intToLevel) - GAMEMODE:GetLevelGrowthTotal(strStat, intFromLevel)
			if intDelta ~= 0 then self:AddStat(strStat, intDelta) end
		end
	end
end
