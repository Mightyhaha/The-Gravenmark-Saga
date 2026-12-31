local LeashInterval = 0.25
local AggroRangeSqr = 200 ^ 2
local ReturnStuckTime = 3
local ReturnStuckMove = 40
local ReturnTimeout = 15

local function ResetLeashedNPC(npc)
	npc:SetHealth(npc:GetMaxHealth())
	npc:SetNWInt("Health", npc:Health())
	npc.UD_DamageMod = nil
	npc.UD_AbilityDone = nil
	npc.UD_AbilityNext = nil
	npc.UD_GuardUntil = nil
	npc.UD_ParryUntil = nil
	npc:SetNWBool("UD_Enraged", false)
	npc.FirstPlayerAttacker = nil
	npc.LastPlayerAttacker = nil
	npc.UD_ChaseLastPos = nil
	npc.UD_ChaseMovedAt = nil
	npc.UD_ChaseTarget = nil
	for _, ply in ipairs(player.GetAll()) do
		if ply.EntityDamageData then ply.EntityDamageData[npc] = nil end
	end
end

local function DisengageNPC(npc)
	if IsValid(npc:GetEnemy()) then npc:SetEnemy(NULL) end
	if npc.ClearEnemyMemory then npc:ClearEnemyMemory() end
end

local function FinishReturn(npc, vecTeleport)
	if vecTeleport then npc:SetPos(vecTeleport) end
	npc:Idle()
	npc.HasTask = false
	npc.UD_ReturnStarted = nil
	npc.UD_ReturnLastPos = nil
	npc.UD_ReturnMovedAt = nil
	ResetLeashedNPC(npc)
	for ply, intDisposition in pairs(npc.UD_ReturnDispositions or {}) do
		if IsValid(ply) then npc:AddEntityRelationship(ply, intDisposition, 99) end
	end
	npc.UD_ReturnDispositions = nil
end

function GM:SendNPCHome(npc)
	if not IsValid(npc) or npc.HasTask or npc.DontReturn or not npc.Position then return false end
	local NPCTable = NPCTable(npc.Name or npc:GetNWString("npc"))
	if not NPCTable or not NPCTable.DistanceRetreat then return false end
	npc.UD_ReturnDispositions = {}
	for _, ply in ipairs(player.GetAll()) do
		npc.UD_ReturnDispositions[ply] = npc:Disposition(ply)
		npc:AddEntityRelationship(ply, D_NU, 99)
	end
	DisengageNPC(npc)
	npc:ReturnSpawn()
	npc.HasTask = true
	local flNow = CurTime()
	npc.UD_ReturnStarted = flNow
	npc.UD_ReturnLastPos = npc:GetPos()
	npc.UD_ReturnMovedAt = flNow
	return true
end

local function UpdateNPCLeash()
	local Players = player.GetAll()
	for _, npc in ipairs(ents.FindByClass("npc_*")) do
		if not IsValid(npc) or npc.DontReturn or not npc.Position then continue end
		local NPCTable = NPCTable(npc.Name or npc:GetNWString("npc"))
		if not NPCTable or not NPCTable.DistanceRetreat then continue end

		local Leash = NPCTable.DistanceRetreat
		local Home = npc.Position
		if npc.UD_Patrolling then
			if not npc.HasTask and not IsValid(npc:GetEnemy()) then npc.UD_LeashAnchor = npc:GetPos() end
			Home = npc.UD_LeashAnchor or npc.Position
		end
		local DistSqr = npc:GetPos():DistToSqr(Home)

		if DistSqr > Leash ^ 2 and not npc.HasTask then
			GAMEMODE:SendNPCHome(npc)
		end
		if DistSqr > (Leash * 2) ^ 2 then
			npc:SetPos(Home)
			DistSqr = 0
		end
		if npc.HasTask then
			local vecNow = npc:GetPos()
			local flNow = CurTime()
			npc.UD_ReturnStarted = npc.UD_ReturnStarted or flNow
			npc.UD_ReturnMovedAt = npc.UD_ReturnMovedAt or flNow
			if (vecNow.x - Home.x) ^ 2 + (vecNow.y - Home.y) ^ 2 < math.max(Leash * 0.1, 80) ^ 2 then
				FinishReturn(npc)
			elseif npc:IsBlocked() or flNow - (npc.UD_ReturnStarted or flNow) > ReturnTimeout then
				FinishReturn(npc, Home)
			else
				if vecNow:DistToSqr(npc.UD_ReturnLastPos or vecNow) > ReturnStuckMove ^ 2 then
					npc.UD_ReturnLastPos = vecNow
					npc.UD_ReturnMovedAt = flNow
				end
				if flNow - (npc.UD_ReturnMovedAt or flNow) > ReturnStuckTime then
					FinishReturn(npc, Home)
				else
					DisengageNPC(npc)
					if not npc:IsCurrentSchedule(SCHED_FORCED_GO) then npc:ReturnSpawn() end
				end
			end
		end
		if npc:IsNPC() and not npc.HasTask and not npc.UD_CineActor and not IsValid(npc:GetEnemy()) then
			local NPCPos = npc:GetPos()
			local Nearest, NearestDistSqr = nil, AggroRangeSqr
			for _, ply in ipairs(Players) do
				local PlyDistSqr = ply:GetPos():DistToSqr(NPCPos)
				if PlyDistSqr < NearestDistSqr and ply:Alive() and not ply:IsFlagSet(FL_NOTARGET) and npc:Disposition(ply) == GAMEMODE.RelationHate then
					Nearest, NearestDistSqr = ply, PlyDistSqr
				end
			end
			if Nearest then
				npc:SetEnemy(Nearest)
				npc:UpdateEnemyMemory(Nearest, Nearest:GetPos())
			end
		end
	end
end
timer.Create("UD_NPCLeash", LeashInterval, 0, UpdateNPCLeash)

hook.Add("PostEntityTakeDamage", "UD_SyncNPCHealth", function(ent)
	if IsValid(ent) and ent:IsNPC() and ent:GetNWString("npc", "") ~= "" then ent:SetNWInt("Health", math.max(ent:Health(), 0)) end
end)

local function SpawnLoot(Target, Killer, Item, Amount)
	local Loot = CreateWorldItem(Item, Amount, Target:GetPos() + Vector(0, 0, 30))
	if not IsValid(Loot) then return end
	Loot:SetOwner(Killer)
	local LootPhys = Loot:GetPhysicsObject()
	if not IsValid(LootPhys) and IsValid(Loot.Grip) then LootPhys = Loot.Grip:GetPhysicsObject() end
	if not IsValid(LootPhys) then return end
	LootPhys:Wake()
	LootPhys:ApplyForceCenter(Vector(math.random(-100, 100), math.random(-100, 100), math.random(350, 400)))
end

function GM:OnNPCKilled(Target, Killer, weapon)
	if Target:GetClass() == "npc_zombie" then GAMEMODE:RemoveAll("npc_headcrab") end
	if not Killer:IsPlayer() and Target.LastPlayerAttacker then Killer = Target.LastPlayerAttacker end
	if Killer.EntityDamageData then
		if Killer.EntityDamageData[Target] then
			for _, ply in pairs(player.GetAll()) do
				if ply.EntityDamageData then
					if ply.EntityDamageData[Target] then
						if ply.EntityDamageData[Target] > Killer.EntityDamageData[Target] then
							Killer = ply
						end
					end
				end
			end
		end
	end
	for _, ply in pairs(player.GetAll()) do
		if ply.EntityDamageData then
			if ply.EntityDamageData[Target] then
				ply.EntityDamageData[Target] = nil
			end
		end
	end
	if Target:GetNWInt("level") > 0 and Killer and Killer:IsValid() and Killer:IsPlayer() then
		local NPCTable = NPCTable(Target:GetNWString("npc"))
		local flExpShare = Target.UD_Summoned and GAMEMODE.SummonExpShare or 1
		if #(Killer.Squad or {}) > 1 then
			local TotalExp = math.Round(GAMEMODE:GetKillExp(Target, Killer:GetAverageSquadLevel()) * flExpShare * 6 / (#(Killer.Squad or {}) + 7))
			local PerPlayer = math.Round(TotalExp / #Killer.Squad)
			for _, ply in pairs(Killer.Squad) do
				if IsValid(ply) then
					ply:GiveExp(PerPlayer, true)
				end
			end
		else
			Killer:GiveExp(math.max(math.Round(GAMEMODE:GetKillExp(Target, Killer:GetLevel()) * flExpShare), 1), true)
		end
		if Target.UD_Summoned then return end
		for Item, Info in pairs(NPCTable.Drops or {}) do
			local ItemTable = ItemTable(Item)
			--Check Level of player and of npc
			if Target:GetLevel() >= (Info.MinLevel or 0) and Target:GetLevel() <= (Info.MaxLevel or math.huge) then
				if not ItemTable.QuestItem or (Killer:GetQuest(ItemTable.QuestItem) and not Killer:HasCompletedQuest(ItemTable.QuestItem)) then
					Item, Info = Killer:CallSkillHook("drop_mod", Item, Info)
					local Chance = (Info.Chance or 0) * (1 + (Killer:GetStat("stat_luck") / 45))
					local ItemChance = 100 / math.Clamp(Chance, 0, 100)
					if math.random(1, (ItemChance or 100)) == 1 then
						SpawnLoot(Target, Killer, Item, math.random(Info.Min or 1, Info.Max or Info.Min or 1))
					end
				end
			end
		end
		local strRecipe = GAMEMODE:RollRecipeDrop(Target, Killer, NPCTable)
		if strRecipe then
			SpawnLoot(Target, Killer, strRecipe, 1)
			Killer:ChatPrint("A recipe fell from " .. (NPCTable.PrintName or "your enemy") .. ": " .. (ItemTable(strRecipe).PrintName or strRecipe))
		end
		if NPCTable.EliteLoot then
			for _ = 1, NPCTable.EliteLoot.Rolls or 1 do
				local strLoot = GAMEMODE:RollEliteLoot(Target:GetLevel(), NPCTable.EliteLoot)
				if strLoot then
					SpawnLoot(Target, Killer, strLoot, 1)
					GAMEMODE:AnnounceLoot(Target, strLoot)
				end
			end
		end
	end
end

local function NPCAdjustDamage(Victim, DamageInfo)
	local Attacker = DamageInfo:GetAttacker()
	if not IsValid(Victim) or not IsValid(Attacker) or not NPCTable(Victim:GetNWString("npc")) then return end
	if Victim.UD_Surrendered then
		DamageInfo:SetDamage(0)
		return
	end
	if Attacker.OverrideDamge then DamageInfo:SetDamage(Attacker.OverrideDamge) end
	if not Attacker:IsPlayer() and Attacker:GetOwner():IsPlayer() then
		Attacker = Attacker:GetOwner()
	end
	local tblAttackerNPC = not Attacker:IsPlayer() and Attacker:IsCreature() and NPCTable(Attacker:GetNWString("npc"))
	local NPCTable = NPCTable(Victim:GetNWString("npc"))
	local Invincible = NPCTable.Invincible or Attacker.Race == NPCTable.Race
	if tblAttackerNPC and not Invincible and not Attacker.UD_ActorAbilityHit then
		local intAttackerLevel = Attacker:GetNWInt("level", 1)
		local flDamage = Attacker.UD_Animal and DamageInfo:GetDamage() or GAMEMODE:GetNPCHitDamage(tblAttackerNPC, intAttackerLevel) * math.Rand(0.9, 1.1) * GAMEMODE:GetNPCDamageMod(Attacker, tblAttackerNPC)
		flDamage = flDamage * GAMEMODE:GetLevelDifferenceFactor(intAttackerLevel - Victim:GetNWInt("level", 1)) * GAMEMODE:GetNPCDamageTakenMod(Victim)
		if NPCTable.Boss then flDamage = flDamage * GAMEMODE.Combat.BossNPCDamageTaken end
		DamageInfo:SetDamage(math.max(math.Round(flDamage), 1))
	end
	if Attacker:IsPlayer() and not Invincible then
		if Victim.HasTask and Victim:IsNPC() then
			Attacker:CreateIndicator("Evade!", DamageInfo:GetDamagePosition(), "white", true)
			DamageInfo:SetDamage(0)
			return
		end
		if GAMEMODE.NPCParry and GAMEMODE:NPCParry(Victim, Attacker) then
			DamageInfo:SetDamage(0)
			return
		end
		local DisplayColor = "white"
		DamageInfo:SetDamage(DamageInfo:GetDamage() * GAMEMODE:GetOutgoingDamageScale(Victim:GetNWInt("level"), Attacker:GetLevel()))
		local flCritChance = GAMEMODE:GetPlayerCritChance(Attacker, Victim)
		local strCritText = "Crit!"
		if not Attacker.UD_AbilityHit and Attacker:IsMelee() and Attacker:HasBuff("buff_overpower") then
			DamageInfo:SetDamage(DamageInfo:GetDamage() * (1 + Attacker:GetBuffPower("buff_overpower") / 100))
			Attacker:RemoveBuff("buff_overpower")
			flCritChance = 1
			strCritText = "Overpower!"
		end
		if math.random() < flCritChance then
			DamageInfo:SetDamage(math.Round(DamageInfo:GetDamage() * GAMEMODE:GetPlayerCritMultiplier(Attacker, Victim)))
			Attacker:CreateIndicator(strCritText, DamageInfo:GetDamagePosition(), "blue", true)
			DisplayColor = "blue"
		end
		if Victim:IsCreature() then
			if not IsValid(Victim:GetEnemy()) and not Victim.HasTask then
				if Victim:IsNPC() then
					Victim:SetEnemy(Attacker)
					Victim:UpdateEnemyMemory(Attacker, Attacker:GetPos())
				else
					Victim:AttackEnemy(Attacker)
				end
			end
			Victim:AddEntityRelationship(Attacker, GAMEMODE.RelationHate, 99)
		end
		if Victim:Health() < 2 and Victim:IsBuilding() then
			Attacker:AddQuestKill(Victim:GetNWString("npc"))
		end
		DamageInfo:SetDamage(math.Round(DamageInfo:GetDamage() + math.random(-1, math.Round(1 * (1 + (Attacker:GetStat("stat_luck") / 55))))))
		DamageInfo:SetDamage(math.max(math.Round(DamageInfo:GetDamage() * GAMEMODE:GetNPCDamageTakenMod(Victim)), 0))
		Attacker:CallSkillHook("on_hit", Victim, DamageInfo:GetDamage())
		if not Attacker.EntityDamageData then
			Attacker.EntityDamageData = {}
		end
		Attacker.EntityDamageData[Victim] = (Attacker.EntityDamageData[Victim] or 0) + math.Clamp(DamageInfo:GetDamage(),0,Victim:Health())
		Attacker:CreateIndicator(DamageInfo:GetDamage(), DamageInfo:GetDamagePosition(), DisplayColor, true)
		Victim.FirstPlayerAttacker = Victim.FirstPlayerAttacker or Attacker
		Victim.LastPlayerAttacker = Attacker
		if NPCTable.Surrender and Victim:IsNPC() and GAMEMODE.NPCSurrender and Victim:Health() - DamageInfo:GetDamage() <= Victim:GetMaxHealth() * (NPCTable.Surrender.Health or 0.05) then
			DamageInfo:SetDamage(0)
			GAMEMODE:NPCSurrender(Victim, Attacker)
			return
		end
		if Victim:Health() <= DamageInfo:GetDamage() then
			if Victim:IsCreature() then
				DamageInfo:SetDamage(Victim:Health() + DamageInfo:GetDamage())
				return
			end
			Victim:Remove()
		end
		Victim:SetHealth(Victim:Health() - DamageInfo:GetDamage())
		Victim:SetNWInt("Health", Victim:Health())
		DamageInfo:SetDamage(0)
	end
	if Invincible then DamageInfo:SetDamage(0) end
end
hook.Add("EntityTakeDamage", "UD_NPCAdjustDamage", NPCAdjustDamage)

function GM:ScaleNPCDamage(Victim, strHitGroup, DamageInfo)
	DamageInfo:ScaleDamage(1)
	local NPCTable = NPCTable(Victim:GetNWString("npc"))
	if not NPCTable then return end
	if NPCTable.Invincible or DamageInfo:GetAttacker().Race == NPCTable.Race then
		DamageInfo:ScaleDamage(0)
	end
end

local MedievalWeapons = {"npc_medieval_axe", "npc_axe_shield", "npc_short_sword", "npc_short_sword_shield", "npc_long_sword", "npc_long_sword_shield", "npc_silver_sword", "npc_silver_sword_shield"}

local function AnimalEnemy(entOwner)
	local entEnemy = IsValid(entOwner) and entOwner:IsNPC() and entOwner:GetEnemy()
	if IsValid(entEnemy) and entEnemy.UD_Animal and not entEnemy.UD_Dead then return entEnemy end
end

local WeaponAwakeRange = 3500
local WeaponAwakeCheck = 1

local function WeaponOwnerAwake(entWeapon)
	local entOwner = entWeapon:GetOwner()
	if not IsValid(entOwner) then return false end
	if entOwner.GetEnemy and IsValid(entOwner:GetEnemy()) then return true end
	local vecPos = entOwner:GetPos()
	for _, ply in ipairs(player.GetAll()) do
		if ply:GetPos():DistToSqr(vecPos) < WeaponAwakeRange * WeaponAwakeRange then return true end
	end
	return false
end

local function PatchMedievalThink(SWEP, strClass)
	if not isfunction(SWEP.onThink) then return end
	SWEP.UD_OrigThink = SWEP.UD_OrigThink or SWEP.onThink
	local fnThink = SWEP.UD_OrigThink
	SWEP.onThink = function(self)
		local flNow = CurTime()
		if (self.UD_NextAwakeCheck or 0) <= flNow then
			self.UD_NextAwakeCheck = flNow + WeaponAwakeCheck
			self.UD_OwnerAwake = WeaponOwnerAwake(self)
		end
		if not self.UD_OwnerAwake then return end
		return fnThink(self)
	end
	for _, entWeapon in ipairs(ents.FindByClass(strClass)) do
		if IsValid(entWeapon) then hook.Add("Think", entWeapon, SWEP.onThink) end
	end
end

local function PatchMedievalWeapons()
	for _, strClass in ipairs(MedievalWeapons) do
		local SWEP = weapons.GetStored(strClass)
		if SWEP then PatchMedievalThink(SWEP, strClass) end
		if SWEP and SWEP.PrimaryAttack and SWEP.Chase_Enemy then
			SWEP.UD_OrigPrimary = SWEP.UD_OrigPrimary or SWEP.PrimaryAttack
			SWEP.UD_OrigChase = SWEP.UD_OrigChase or SWEP.Chase_Enemy
			local fnSwing, fnChase = SWEP.UD_OrigPrimary, SWEP.UD_OrigChase
			SWEP.Chase_Enemy = function(self, ...)
				local entEnemy = AnimalEnemy(self.Owner)
				if not entEnemy then return fnChase(self, ...) end
				local vecFrom = self:GetPos()
				local flDist = entEnemy:NearestPoint(vecFrom):Distance(vecFrom)
				if flDist > 54 then self.Owner:SetSchedule(SCHED_CHASE_ENEMY) end
				if self.CooldownTimer == false and flDist <= 69 then
					self.CooldownTimer = true
					self.Owner:SetSchedule(SCHED_MELEE_ATTACK1)
					timer.Simple(0.4, function()
						if not IsValid(self) then return end
						self.CooldownTimer = false
						if IsValid(self.Owner) then self:PrimaryAttack() end
					end)
				end
			end
			SWEP.PrimaryAttack = function(self, ...)
				fnSwing(self, ...)
				local entEnemy = AnimalEnemy(self.Owner)
				if not entEnemy then return end
				local vecFrom = self.Owner:GetShootPos()
				local vecHit = entEnemy:NearestPoint(vecFrom)
				if vecHit:Distance(vecFrom) > 80 then return end
				local dmgInfo = DamageInfo()
				dmgInfo:SetDamage((tonumber(self.Primary and self.Primary.Damage) or 20) * math.Rand(0.9, 1.2))
				dmgInfo:SetDamageType(DMG_SLASH)
				dmgInfo:SetAttacker(self.Owner)
				dmgInfo:SetInflictor(self)
				dmgInfo:SetDamagePosition(vecHit)
				entEnemy:TakeDamageInfo(dmgInfo)
				entEnemy:EmitSound("npc_med_weapons/sword/sword_on_flesh_big0" .. math.random(1, 3) .. ".wav")
			end
		end
	end
end
hook.Add("InitPostEntity", "UD_PatchMedievalWeapons", PatchMedievalWeapons)
PatchMedievalWeapons()

local TransmitHideRange = 6900
local TransmitShowRange = 6500

local function KeepTransmitting(entNPC)
	if entNPC.UD_Roamer or entNPC.UD_CineActor or entNPC:GetNWBool("UD_Boss", false) then return true end
	return GAMEMODE:IsLandmarkNPC(NPCTable(entNPC:GetNWString("npc", "")))
end

local function SetHeldTransmit(entNPC, ply, boolHide)
	local entWeapon = entNPC.GetActiveWeapon and entNPC:GetActiveWeapon()
	if IsValid(entWeapon) then entWeapon:SetPreventTransmit(ply, boolHide) end
	for _, entChild in ipairs(entNPC:GetChildren()) do
		if IsValid(entChild) and entChild ~= entWeapon then entChild:SetPreventTransmit(ply, boolHide) end
	end
end

timer.Create("UD_FarNPCTransmit", 1, 0, function()
	local tblPlayers = player.GetAll()
	if #tblPlayers == 0 then return end
	for _, entNPC in ipairs(ents.FindByClass("npc_*")) do
		if IsValid(entNPC) and (entNPC:IsNPC() or entNPC.UD_Animal) then
			local tblHidden = entNPC.UD_HiddenFrom
			local boolKeep = KeepTransmitting(entNPC)
			local vecPos = entNPC:GetPos()
			for _, ply in ipairs(tblPlayers) do
				local boolHidden = tblHidden and tblHidden[ply]
				local flDist = ply:EyePos():DistToSqr(vecPos)
				if boolHidden and (boolKeep or flDist < TransmitShowRange * TransmitShowRange) then
					entNPC:SetPreventTransmit(ply, false)
					SetHeldTransmit(entNPC, ply, false)
					tblHidden[ply] = nil
				elseif not boolHidden and not boolKeep and flDist > TransmitHideRange * TransmitHideRange then
					tblHidden = tblHidden or {}
					entNPC.UD_HiddenFrom = tblHidden
					entNPC:SetPreventTransmit(ply, true)
					SetHeldTransmit(entNPC, ply, true)
					tblHidden[ply] = true
				elseif boolHidden then
					SetHeldTransmit(entNPC, ply, true)
				end
			end
		end
	end
end)
