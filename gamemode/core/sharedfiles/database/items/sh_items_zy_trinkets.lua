
RegisterBuff({
	Name = "buff_barrow_ward",
	PrintName = "Barrow Ward",
	Icon = "icon16/shield.png",
	Category = "combat",
	Duration = 8,
	Desc = function(Power) return math.Round(Power * 5) .. "% less damage taken" end,
	Hooks = {
		damage_taken_mod = function(ply, Power, Damage, entAttacker)
			if Damage then Damage = Damage * (1 - 0.05 * Power) end
			return Damage, entAttacker
		end,
	},
})

RegisterBuff({
	Name = "buff_wall_holds",
	PrintName = "The Wall Holds",
	Icon = "icon16/brick.png",
	Category = "combat",
	Duration = 5,
	Desc = function() return "The next hit you take deals 50% less damage" end,
	Hooks = {
		damage_taken_mod = function(ply, Power, Damage, entAttacker)
			if Damage and Damage > 0 then
				Damage = Damage * 0.5
				if SERVER then ply:RemoveBuff("buff_wall_holds") end
			end
			return Damage, entAttacker
		end,
	},
})

local function IsBoss(ent)
	local tblNPC = NPCTable(ent:GetNWString("npc"))
	return tblNPC ~= nil and tblNPC.Boss == true
end

local function Trinket(strBase, strName, strPrintName, intLevel, tblInfo)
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
	table.insert(GM.LootPool.epic, strName)
	Register.Item(Item)
	return Item
end

Trinket("ring_fortune", "unique_tolltakers_ring", "Toll-Taker's Ring", 20, {
	Desc = "A fat silver ring stamped with a gallows, worn on Red Hal's thumb. Every traveller on the crag road kissed it, and then paid.",
	Lore = "The road is free. Leaving it costs extra.",
	Stats = {stat_luck = 0.6, stat_strength = 0.4},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() and IsValid(entNPC) and not entNPC.UD_Summoned and math.random() < 0.2 then
			local intLevel = entNPC.GetLevel and entNPC:GetLevel() or ply:GetLevel()
			local intToll = math.max(math.Round(GAMEMODE:GetGearPrice(math.max(intLevel, 5)) * 0.008), 2)
			ply:AddItem("money", intToll)
			ply:CreateIndicator("+" .. intToll .. "_toll", entNPC:GetPos() + Vector(0, 0, 60), "orange")
			ply:EmitSound("ambient/levels/labs/coinslot1.wav", 60, math.random(95, 110))
		end
		return entNPC
	end},
	PowerDesc = "Kills have a 20% chance to collect a toll: extra denars, more from stronger enemies.",
})

Trinket("neck_pendant_3", "unique_marshals_gorget", "Marshal's Gorget", 70, {
	Desc = "A steel gorget enamelled in Morvaine red, dented where Lord-Marshal Vane's own shield struck it.",
	Lore = "Vane held the Pale Sea coast through the whole war. Nobody got past his shield, and nobody got up quickly after trying.",
	Stats = {stat_maxhealth = 0.6, stat_strength = 0.4},
	Hooks = {
		block_chance_mod = function(ply, Rank, flChance)
			return (tonumber(flChance) or 0) + 5
		end,
		on_avoid = function(ply, Rank, strKind, entAttacker)
			if SERVER and strKind == "block" and IsHostileSkillTarget(entAttacker) then
				entAttacker:Stun(IsBoss(entAttacker) and 0.5 or 1, 0.1)
				entAttacker:EmitSound("physics/metal/metal_solid_impact_hard" .. math.random(1, 5) .. ".wav", 70, math.random(90, 105))
			end
			return strKind, entAttacker
		end,
	},
	PowerDesc = "+5% chance to block with a shield. Blocking a hit staggers the attacker for 1 second (0.5 seconds on bosses).",
})

Trinket("neck_talisman_4", "unique_cranes_noose", "Crane's Noose", 85, {
	Desc = "A short length of hangman's rope, knotted thirteen times and capped in silver. Jasper Crane tied it for himself, in case the day ever came.",
	Lore = "It never did. He always found someone else to hang.",
	Stats = {stat_luck = 0.5, stat_strength = 0.5},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and IsValid(entNPC) then
			local vecPos = entNPC:GetPos()
			local boolAny = false
			for _, entTarget in ipairs(GAMEMODE:GetSkillTargets(ply, vecPos, 250)) do
				if entTarget ~= entNPC then
					entTarget:Stun(IsBoss(entTarget) and 0.4 or 0.8, 0.1)
					boolAny = true
				end
			end
			if boolAny then sound.Play("physics/wood/wood_strain" .. math.random(2, 4) .. ".wav", vecPos, 75, math.random(70, 85)) end
		end
		return entNPC
	end},
	PowerDesc = "Each kill staggers every other enemy within 250 units for 0.8 seconds (0.4 seconds on bosses).",
})

Trinket("neck_pendant_5", "unique_hill_kings_torc", "Hill-King's Torc", 110, {
	Desc = "A torc of twisted barrow gold, green at the joins. Hrothmund wore it into the ground and out again.",
	Lore = "The barrow kings were buried in their torcs, so the earth would know who they were.",
	Stats = {stat_maxhealth = 0.6, stat_strength = 0.4},
	Hooks = {on_kill = function(ply, Rank, entNPC)
		if SERVER and IsValid(ply) and ply:Alive() then
			ply:AddBuff("buff_barrow_ward", 8, math.min(ply:GetBuffPower("buff_barrow_ward") + 1, 3))
		end
		return entNPC
	end},
	PowerDesc = "Each kill grants Barrow Ward: 5% less damage taken for 8 seconds, up to 3 stacks.",
})

Trinket("ring_fortune_7", "unique_writ_of_seizure", "Writ of Seizure", 130, {
	Desc = "A ring of black iron with the Hand's seal cut into the bezel. Pressed into wax, it confiscated whole villages.",
	Lore = "All goods found on a traitor are forfeit to the crown. Quaile found traitors everywhere.",
	Stats = {stat_luck = 0.7, stat_strength = 0.3},
	Hooks = {drop_mod = function(ply, Rank, Item, Info)
		if istable(Info) and Info.Chance then
			local tblInfo = table.Copy(Info)
			tblInfo.Chance = Info.Chance * 1.25
			return Item, tblInfo
		end
		return Item, Info
	end},
	PowerDesc = "Enemies you kill drop their loot 25% more often.",
})

Trinket("ring_vigor_7", "unique_wallwardens_ring", "Wall-Warden's Ring", 140, {
	Desc = "A heavy iron ring, worn smooth on the inside by thirty years on the walls of Gravenmark Keep.",
	Lore = "Gerold Voss never once left his post. The wall remembers that.",
	Stats = {stat_maxhealth = 0.6, stat_strength = 0.4},
	Hooks = {on_avoid = function(ply, Rank, strKind, entAttacker)
		if SERVER and IsValid(ply) and ply:Alive() and (strKind == "block" or strKind == "parry") then
			ply:AddBuff("buff_wall_holds", 5, 1)
		end
		return strKind, entAttacker
	end},
	PowerDesc = "Blocking or parrying a hit grants The Wall Holds: the next hit you take within 5 seconds deals 50% less damage.",
})

GM.OneRing = {Item = "legendary_one_ring", Duration = 3, Cooldown = 20, Radius = 2500}

GM:MakeLegendaryItem(GM.DataBase.Items["ring_fortune_6"], "legendary_one_ring", "The One Ring", {
	Desc = "A plain band of gold, warm as if it had just left someone's finger. It came out of the belly of a fish from Bremer Mere, and nobody in Dunmarrow will say whose it was.",
	Lore = "Fishermen have pulled it out of rivers before. They never keep it for long.",
	Stats = {stat_luck = 0.5, stat_agility = 0.5},
	Hooks = {
		on_avoid = function(ply, Rank, strKind, entAttacker)
			if SERVER and strKind == "dodge" and IsValid(ply) and ply:Alive() and not ply.UD_Vanished and (ply.UD_VanishReady or 0) <= CurTime() then
				ply.UD_VanishReady = CurTime() + GAMEMODE.OneRing.Cooldown
				GAMEMODE:StartVanish(ply, GAMEMODE.OneRing.Duration)
			end
			return strKind, entAttacker
		end,
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and ply.UD_Vanished and not ply.UD_AbilityHit then GAMEMODE:EndVanish(ply) end
			return entVictim, intDamage
		end,
	},
	PowerDesc = "Dodging a hit makes you vanish for 3 seconds: enemies lose sight of you and stop attacking. Attacking ends it early. Once every 20 seconds.",
	Level = 120,
})

if SERVER then
	function GM:EndVanish(ply)
		if not IsValid(ply) or not ply.UD_Vanished then return end
		ply.UD_Vanished = nil
		timer.Remove("UD_Vanish" .. ply:EntIndex())
		if not ply.UD_CineSafe then ply:SetNoTarget(false) end
		ply:SetNWFloat("UD_VanishUntil", 0)
		ply:EmitSound("ambient/levels/citadel/weapon_disintegrate4.wav", 55, 160)
	end

	function GM:StartVanish(ply, flDuration)
		ply.UD_Vanished = true
		ply:SetNoTarget(true)
		ply:SetNWFloat("UD_VanishUntil", CurTime() + flDuration)
		for _, entNPC in ipairs(ents.FindInSphere(ply:GetPos(), self.OneRing.Radius)) do
			if entNPC:IsCreature() and entNPC:GetEnemy() == ply then
				entNPC:SetEnemy(NULL)
				entNPC:ClearEnemyMemory()
				entNPC.UD_ChaseTarget = nil
			end
		end
		ply:EmitSound("ambient/levels/citadel/strange_talk3.wav", 55, 150)
		timer.Create("UD_Vanish" .. ply:EntIndex(), flDuration, 1, function()
			if IsValid(ply) then GAMEMODE:EndVanish(ply) end
		end)
	end

	hook.Add("PlayerDeath", "UD_VanishDeath", function(ply) GAMEMODE:EndVanish(ply) end)
	hook.Add("PlayerSpawn", "UD_VanishSpawn", function(ply) GAMEMODE:EndVanish(ply) end)
else
	local function SetFaded(ent, boolFade)
		if not IsValid(ent) then return end
		if boolFade then
			if ent.UD_VanishMode == nil then ent.UD_VanishMode = ent:GetRenderMode() end
			local clr = ent:GetColor()
			ent:SetRenderMode(RENDERMODE_TRANSCOLOR)
			ent:SetColor(Color(clr.r, clr.g, clr.b, 45))
		elseif ent.UD_VanishMode ~= nil then
			local clr = ent:GetColor()
			ent:SetColor(Color(clr.r, clr.g, clr.b, 255))
			ent:SetRenderMode(ent.UD_VanishMode)
			ent.UD_VanishMode = nil
		end
	end

	hook.Add("Think", "UD_VanishFade", function()
		local flNow = CurTime()
		for _, ply in ipairs(player.GetAll()) do
			local boolFade = ply:GetNWFloat("UD_VanishUntil", 0) > flNow
			if boolFade or ply.UD_VanishFaded then
				ply.UD_VanishFaded = boolFade or nil
				SetFaded(ply, boolFade)
				for _, entPart in pairs(GAMEMODE.PaperDollEnts and GAMEMODE.PaperDollEnts[ply:SteamID64()] or {}) do
					SetFaded(entPart, boolFade)
					for _, entKid in pairs(IsValid(entPart) and entPart.Children or {}) do SetFaded(entKid, boolFade) end
				end
			end
		end
	end)

	hook.Add("RenderScreenspaceEffects", "UD_VanishGrey", function()
		local ply = LocalPlayer()
		if not IsValid(ply) or ply:GetNWFloat("UD_VanishUntil", 0) <= CurTime() then return end
		DrawColorModify({
			["$pp_colour_addr"] = 0,
			["$pp_colour_addg"] = 0,
			["$pp_colour_addb"] = 0.02,
			["$pp_colour_brightness"] = -0.04,
			["$pp_colour_contrast"] = 0.9,
			["$pp_colour_colour"] = 0.15,
			["$pp_colour_mulr"] = 0,
			["$pp_colour_mulg"] = 0,
			["$pp_colour_mulb"] = 0,
		})
	end)
end
