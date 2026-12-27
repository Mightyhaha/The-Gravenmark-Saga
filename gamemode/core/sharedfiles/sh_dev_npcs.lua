GM.DevSpawn = {
	MaxCount = 10,
	Spread = 80,
	PickRange = 3000,
}

if SERVER then
	local function Allowed(ply)
		return not IsValid(ply) or game.SinglePlayer() or ply:IsAdmin()
	end

	local function Say(ply, strText)
		if IsValid(ply) then ply:ChatPrint("[Gravenmark] " .. strText) else print("[Gravenmark] " .. strText) end
	end

	function GM:DevNPCLevel(strNPC, ply)
		for _, Spawn in ipairs(self.MapEntities.NPCSpawnPoints or {}) do
			if Spawn.NPC == strNPC and Spawn.Level then return Spawn.Level end
		end
		return IsValid(ply) and ply:GetLevel() or 1
	end

	local function DefaultLevel(strNPC, ply)
		return GAMEMODE:DevNPCLevel(strNPC, ply)
	end

	local function GroundAt(vecPos)
		local tr = util.TraceLine({start = vecPos + Vector(0, 0, 64), endpos = vecPos - Vector(0, 0, 256), mask = MASK_NPCSOLID_BRUSHONLY})
		if tr.Hit and not tr.StartSolid then return tr.HitPos + Vector(0, 0, 8) end
	end

	local function ClearSpawned(ply)
		local tblRemove = {}
		for _, entNPC in ipairs(ents.FindByClass("npc_*")) do
			local entMaster = entNPC.UD_SummonMaster
			if entNPC.UD_DevSpawned or (IsValid(entMaster) and entMaster.UD_DevSpawned) then tblRemove[#tblRemove + 1] = entNPC end
		end
		for _, entNPC in ipairs(tblRemove) do entNPC:Remove() end
		Say(ply, "Removed " .. #tblRemove .. " spawned NPCs.")
	end

	concommand.Add("_ud_dev_spawnnpc", function(ply, strCommand, tblArgs)
		if not Allowed(ply) then return end
		if tblArgs[1] == "clear" then
			ClearSpawned(ply)
			return
		end
		local strNPC = tblArgs[1]
		local tblNPC = strNPC and NPCTable(strNPC)
		if not tblNPC then
			Say(ply, "Usage: UD_Dev_SpawnNPC <npc> [level] [count], or UD_Dev_SpawnNPC clear. Tab completes the NPC name.")
			return
		end
		if not IsValid(ply) then return end
		local intLevel = math.Clamp(math.floor(tonumber(tblArgs[2]) or DefaultLevel(strNPC, ply)), 1, 200)
		local intCount = math.Clamp(math.floor(tonumber(tblArgs[3]) or 1), 1, GAMEMODE.DevSpawn.MaxCount)
		local tr = ply:GetEyeTrace()
		local vecCenter = GroundAt(tr.HitPos + tr.HitNormal * 16) or (tr.HitPos + tr.HitNormal * 16)
		local angFace = Angle(0, (ply:GetPos() - vecCenter):Angle().y, 0)
		local intSpawned = 0
		for i = 1, intCount do
			local vecPos = vecCenter
			if i > 1 then
				local vecTry = vecCenter + Angle(0, (i - 2) * 360 / (intCount - 1), 0):Forward() * GAMEMODE.DevSpawn.Spread
				vecPos = GroundAt(vecTry) or vecCenter
			end
			local entNPC = GAMEMODE:CreateNPC(strNPC, {Position = vecPos, Angle = angFace, Level = intLevel})
			if IsValid(entNPC) then
				entNPC.UD_DevSpawned = true
				intSpawned = intSpawned + 1
			end
		end
		Say(ply, string.format("Spawned %d x %s around level %d. UD_Dev_SpawnNPC clear removes them.", intSpawned, tblNPC.PrintName or strNPC, intLevel))
	end)

	local function PickNPC(ply)
		local entAimed = ply:GetEyeTrace().Entity
		if IsValid(entAimed) and entAimed:IsCreature() and entAimed:Health() > 0 then return entAimed end
		local entBest, flBest = nil, GAMEMODE.DevSpawn.PickRange ^ 2
		for _, entNPC in ipairs(ents.FindByClass("npc_*")) do
			local tblNPC = NPCTable(entNPC:GetNWString("npc", ""))
			if tblNPC and tblNPC.Abilities and entNPC:Health() > 0 then
				local flDistance = entNPC:GetPos():DistToSqr(ply:GetPos())
				if flDistance < flBest then entBest, flBest = entNPC, flDistance end
			end
		end
		return entBest
	end

	concommand.Add("_ud_dev_bossability", function(ply, strCommand, tblArgs)
		if not Allowed(ply) or not IsValid(ply) then return end
		local strType = tblArgs[1] and string.lower(tblArgs[1])
		if not strType then
			Say(ply, "Usage: UD_Dev_BossAbility <" .. table.concat(GAMEMODE:BossAbilityTypes(), " | ") .. ">")
			return
		end
		local entNPC = PickNPC(ply)
		if not IsValid(entNPC) then
			Say(ply, "No boss within " .. GAMEMODE.DevSpawn.PickRange .. " units. Aim at an NPC or stand closer.")
			return
		end
		if not IsValid(entNPC:GetEnemy()) then
			entNPC:SetEnemy(ply)
			entNPC:UpdateEnemyMemory(ply, ply:GetPos())
		end
		local boolUsed, strWhy = GAMEMODE:ForceBossAbility(entNPC, strType, ply)
		local strName = (NPCTable(entNPC:GetNWString("npc", "")) or {}).PrintName or entNPC:GetClass()
		if boolUsed then
			Say(ply, strName .. " uses " .. strType .. ".")
		else
			Say(ply, strName .. " could not use " .. strType .. ": " .. tostring(strWhy) .. ".")
		end
	end)

	concommand.Add("UD_Dev_God", function(ply)
		if not Allowed(ply) or not IsValid(ply) then return end
		if ply:HasGodMode() then
			ply:GodDisable()
			Say(ply, "God mode off.")
		else
			ply:GodEnable()
			Say(ply, "God mode on. You take no damage until you run UD_Dev_God again.")
		end
	end)
end

if CLIENT then
	local function NPCAutoComplete(strCommand, strArgs)
		local strTyped = string.lower(string.TrimLeft(strArgs))
		if string.find(strTyped, " ", 1, true) then return {} end
		local tblOut = {}
		for strName in SortedPairs(GAMEMODE.DataBase.NPCs) do
			if strTyped == "" or string.find(string.lower(strName), strTyped, 1, true) then
				tblOut[#tblOut + 1] = strCommand .. " " .. strName
				if #tblOut >= 60 then break end
			end
		end
		if string.find("clear", strTyped, 1, true) == 1 then tblOut[#tblOut + 1] = strCommand .. " clear" end
		return tblOut
	end

	local function AbilityAutoComplete(strCommand, strArgs)
		local strTyped = string.lower(string.Trim(strArgs))
		local tblTypes = {}
		for _, tblNPC in pairs(GAMEMODE.DataBase.NPCs) do
			for _, Ability in ipairs(tblNPC.Abilities or {}) do tblTypes[Ability.Type] = true end
		end
		local tblOut = {}
		for strType in SortedPairs(tblTypes) do
			if string.find(strType, strTyped, 1, true) == 1 then tblOut[#tblOut + 1] = strCommand .. " " .. strType end
		end
		return tblOut
	end

	concommand.Add("UD_Dev_SpawnNPC", function(ply, strCommand, tblArgs)
		RunConsoleCommand("_ud_dev_spawnnpc", unpack(tblArgs))
	end, NPCAutoComplete, "Spawns an NPC where you aim: UD_Dev_SpawnNPC <npc> [level] [count]. UD_Dev_SpawnNPC clear removes them.")

	concommand.Add("UD_Dev_BossAbility", function(ply, strCommand, tblArgs)
		RunConsoleCommand("_ud_dev_bossability", unpack(tblArgs))
	end, AbilityAutoComplete, "Makes the NPC you aim at, or the nearest boss, use an ability now: UD_Dev_BossAbility <type>")
end
