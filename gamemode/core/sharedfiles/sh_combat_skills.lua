local Player = FindMetaTable("Player")

GM.Avoidance = {
	ShieldBlock = 5,
	Max = 75,
	ParryClasses = {sword = true, spear = true, greatsword = true, halberd = true},
	Labels = {
		dodge = {Text = "Dodged!", Color = "green"},
		parry = {Text = "Parried!", Color = "tan"},
		block = {Text = "Blocked!", Color = "blue"},
	},
	Sounds = {
		dodge = {"npc/zombie/claw_miss1.wav", "npc/zombie/claw_miss2.wav"},
		parry = {"weapons/crowbar/crowbar_impact1.wav", "weapons/crowbar/crowbar_impact2.wav"},
		block = {"physics/wood/wood_plank_impact_hard1.wav", "physics/wood/wood_plank_impact_hard4.wav", "physics/metal/metal_solid_impact_hard1.wav"},
	},
}

local function HookValue(ply, strHook, flDefault, ...)
	local Value = ply:CallSkillHook(strHook, flDefault, ...)
	return tonumber(Value) or flDefault
end

function Player:HasShield()
	return ItemTable(self:GetSlot("slot_offhand")) ~= nil
end

function Player:CanParryWithWeapon()
	local tblWeapon = ItemTable(self:GetSlot("slot_primaryweapon"))
	return tblWeapon ~= nil and GAMEMODE.Avoidance.ParryClasses[tblWeapon.WeaponClass or ""] == true
end

function Player:GetBlockChance()
	if not self:HasShield() then return 0 end
	return math.Clamp(HookValue(self, "block_chance_mod", GAMEMODE.Avoidance.ShieldBlock), 0, GAMEMODE.Avoidance.Max)
end

function Player:GetParryChance()
	if not self:CanParryWithWeapon() then return 0 end
	return math.Clamp(HookValue(self, "parry_chance_mod", 0), 0, GAMEMODE.Avoidance.Max)
end

function Player:GetDodgeChance()
	return math.Clamp(HookValue(self, "dodge_chance_mod", 0), 0, GAMEMODE.Avoidance.Max)
end

function GM:GetPlayerCritChance(ply, entVictim)
	local flBase = self:GetCritChance(ply, ItemTable(ply:GetSlot("slot_primaryweapon"))) * 100
	return math.Clamp(HookValue(ply, "crit_chance_mod", flBase, entVictim) / 100, 0, 1)
end

function GM:GetPlayerCritMultiplier(ply, entVictim)
	return math.max(HookValue(ply, "crit_damage_mod", 2, entVictim), 1)
end

if SERVER then
	function GM:RollAvoidance(ply, entAttacker)
		if not IsValid(entAttacker) or not entAttacker:IsCreature() or entAttacker.UD_AbilityDamageMod then return nil end
		local tblRolls = {{"dodge", ply:GetDodgeChance()}, {"parry", entAttacker.UD_RangedHit and 0 or ply:GetParryChance()}, {"block", ply:GetBlockChance()}}
		for _, tblRoll in ipairs(tblRolls) do
			if tblRoll[2] > 0 and math.Rand(0, 100) < tblRoll[2] then return tblRoll[1] end
		end
		return nil
	end

	function GM:PlayAvoidSound(ply, strKind)
		local tblSounds = self.Avoidance.Sounds[strKind]
		if strKind == "parry" then
			local tblWeapon = ItemTable(ply:GetSlot("slot_primaryweapon"))
			local tblClash = self.ClashSounds and self.ClashSounds[self.ClashSoundGroups[tblWeapon and tblWeapon.WeaponClass or ""] or "sword"]
			if tblClash and #tblClash > 0 then tblSounds = tblClash end
		end
		if tblSounds and #tblSounds > 0 then ply:EmitSound(tblSounds[math.random(#tblSounds)], 75, math.random(95, 110)) end
	end

	function GM:OnPlayerAvoided(ply, strKind, entAttacker, vecPos)
		local tblLabel = self.Avoidance.Labels[strKind]
		if tblLabel then ply:CreateIndicator(tblLabel.Text, vecPos, tblLabel.Color) end
		self:PlayAvoidSound(ply, strKind)
		ply:CallSkillHook("on_avoid", strKind, entAttacker)
	end

	function GM:GetSkillTargets(ply, vecPos, flRadius)
		local tblTargets = {}
		for _, ent in ipairs(ents.FindInSphere(vecPos, flRadius)) do
			if IsHostileSkillTarget(ent) then table.insert(tblTargets, ent) end
		end
		return tblTargets
	end

	function GM:DealSkillDamage(ply, entTarget, flMultiplier)
		if not IsValid(ply) or not IsHostileSkillTarget(entTarget) then return false end
		local entWeapon = ply:GetActiveWeapon()
		if not IsValid(entWeapon) or not entWeapon.GetDamage or not entWeapon.WeaponTable then return false end
		local Damage = DamageInfo()
		Damage:SetAttacker(ply)
		Damage:SetInflictor(entWeapon)
		Damage:SetDamage(math.max(entWeapon:GetDamage(entWeapon.WeaponTable.Power or 3) * flMultiplier, 1))
		Damage:SetDamageType(DMG_CLUB)
		Damage:SetDamagePosition(entTarget:WorldSpaceCenter())
		ply.UD_AbilityHit = true
		entTarget:TakeDamageInfo(Damage)
		ply.UD_AbilityHit = nil
		return true
	end
end
