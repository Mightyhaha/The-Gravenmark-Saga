if CLIENT then return end

GM.UlricRaid = {
	Id = "raid_ulric",
	Map = "rp_bremergard_forest",
	Center = Vector(-12250, 3700, -760),
	Range = 3500,
	CampMins = Vector(-13150, 2780, -1400),
	CampMaxs = Vector(-11330, 4990, 0),
	MinLevel = 15,
	MaxLevel = 150,
	WarnMin = 30,
	WarnMax = 45,
	WaveGap = 75,
	WaveMinGap = 15,
	WaveEarly = 1,
	MaxPerWave = 8,
	TimeLimit = 420,
	AbandonTime = 90,
	AcquireRange = 900,
	CloseRange = 300,
	DropRange = 2200,
	ArriveRange = 160,
	StuckTime = 8,
	TeleportTime = 20,
	TeleportHidden = 1500,
	TeleportForce = 60,
	RewardExp = 0.3,
	RewardMoney = 0.4,
	Bands = {15, 40, 75, 110},
	Waves = {
		{Base = 3, PerPlayer = 2},
		{Base = 3, PerPlayer = 2},
		{Base = 2, PerPlayer = 1, Leader = true},
	},
	Approaches = {
		{Name = "the east road", Spawn = Vector(-9896, 3519, -691), Lane = {Vector(-10511, 3715, -744), Vector(-10912, 3735, -744), Vector(-11080, 3730, -744), Vector(-11380, 3720, -700), Vector(-11780, 3740, -744)}},
		{Name = "the north-east ridge", Spawn = Vector(-10522, 5122, -561), Lane = {Vector(-10445, 4222, -727), Vector(-11080, 3730, -744), Vector(-11380, 3720, -700), Vector(-11780, 3740, -744)}},
		{Name = "the south-east fields", Spawn = Vector(-9832, 2510, -744), Lane = {Vector(-10188, 2859, -744), Vector(-10575, 3276, -744), Vector(-10985, 3301, -744), Vector(-11080, 3730, -744), Vector(-11380, 3720, -700), Vector(-11780, 3740, -744)}},
	},
	CampPoints = {
		Vector(-12076, 3843, -744),
		Vector(-12172, 4121, -742),
		Vector(-12277, 4388, -743),
		Vector(-11928, 3457, -744),
		Vector(-12376, 3505, -729),
		Vector(-11677, 4042, -744),
		Vector(-11803, 3731, -744),
		Vector(-12280, 4676, -743),
	},
	Posts = {
		{NPC = "raid_defender_shield", Pos = Vector(-11760, 3660, -744), Yaw = 0},
		{NPC = "raid_defender_shield", Pos = Vector(-11760, 3810, -744), Yaw = 0},
		{NPC = "raid_defender_crossbow", Pos = Vector(-11677, 4042, -744), Yaw = 340},
		{NPC = "raid_defender_crossbow", Pos = Vector(-11928, 3457, -744), Yaw = 20},
	},
	Factions = {
		bandit = {
			Warn = "A scout rides in: the Gallows Company is marching on Ulric's camp! Hold the gate!",
			Wave = "Gallows raiders are coming in from %s!",
			Final = "%s leads the last charge on Ulric's gate!",
			Win = "Ulric's camp holds! The Gallows Company breaks and runs.",
			Lose = "The Gallows Company takes what it can carry and melts back into the forest.",
			Abandon = "With nobody holding the gate, the raiders loot the camp and slip away.",
			Troops = {
				{"bandit_deserter", "bandit_brigand", "bandit_brigand", "bandit_sellsword"},
				{"bandit_sellsword", "bandit_veteran", "bandit_footknight", "bandit_crossbowman"},
				{"bandit_veteran", "bandit_footknight", "bandit_hedgeknight", "bandit_cutthroat", "bandit_crossbowman"},
				{"bandit_hedgeknight", "bandit_footknight", "bandit_cutthroat", "bandit_headsman", "bandit_crossbowman"},
			},
			Leaders = {"raid_leader_bandit_1", "raid_leader_bandit_2", "raid_leader_bandit_3", "raid_leader_bandit_4"},
		},
		undead = {
			Warn = "The camp dogs howl at the dark. The dead are marching on Ulric's camp! Hold the gate!",
			Wave = "The dead are coming in from %s!",
			Final = "%s leads the dead against Ulric's gate!",
			Win = "Ulric's camp holds! The dead fall still and the bell stops ringing.",
			Lose = "The dead sink back into the earth, taking what they came for.",
			Abandon = "With nobody holding the gate, the dead wander the camp and sink back into the earth.",
			Troops = {
				{"undead_risen", "undead_risen", "undead_barrowguard", "undead_gravespear"},
				{"undead_risen", "undead_barrowguard", "undead_gravespear", "undead_wight"},
				{"undead_barrowguard", "undead_gravespear", "undead_wight", "undead_acolyte"},
				{"undead_wight", "undead_wight", "undead_gravespear", "undead_acolyte"},
			},
			Leaders = {"raid_leader_undead_1", "raid_leader_undead_2", "raid_leader_undead_3", "raid_leader_undead_4"},
		},
	},
}

local function Alive(ent)
	return IsValid(ent) and ent:Health() > 0
end

local function FlatDistSqr(vecA, vecB)
	return (vecA.x - vecB.x) ^ 2 + (vecA.y - vecB.y) ^ 2
end

local function InCamp(Raid, vecPos)
	return vecPos.x >= Raid.CampMins.x and vecPos.x <= Raid.CampMaxs.x and vecPos.y >= Raid.CampMins.y and vecPos.y <= Raid.CampMaxs.y
end

local function Targetable(ent)
	if not IsValid(ent) then return false end
	if ent:IsPlayer() then return ent:Alive() and not ent.UD_CineSafe and not ent:IsFlagSet(FL_NOTARGET) end
	return ent:Health() > 0
end

local function PlayersNear(Raid)
	local tblNear = {}
	local flRange = Raid.Range ^ 2
	for _, ply in ipairs(player.GetAll()) do
		if ply.Loaded and ply:Alive() and ply:GetPos():DistToSqr(Raid.Center) < flRange then tblNear[#tblNear + 1] = ply end
	end
	return tblNear
end

local function PlayerWithin(vecPos, flRange)
	for _, ply in ipairs(player.GetAll()) do
		if ply:Alive() and ply:GetPos():DistToSqr(vecPos) < flRange ^ 2 then return true end
	end
	return false
end

local function GroundAt(vecPos)
	local trc = util.TraceLine({start = vecPos + Vector(0, 0, 96), endpos = vecPos - Vector(0, 0, 256), mask = MASK_NPCSOLID_BRUSHONLY})
	if trc.Hit and not trc.StartSolid then return trc.HitPos end
end

local function Puff(vecPos)
	local Effect = EffectData()
	Effect:SetOrigin(vecPos)
	Effect:SetScale(40)
	Effect:SetMagnitude(40)
	util.Effect("ThumperDust", Effect, true, true)
end

local function Vanish(ent)
	if not IsValid(ent) then return end
	for _, entSummon in ipairs(ent.UD_Summons or {}) do
		if IsValid(entSummon) then entSummon:Remove() end
	end
	Puff(ent:GetPos())
	ent:Remove()
end

local function SpawnRaidNPC(Raid, strNPC, vecAround, flSpread, flYaw, intLevel)
	local vecBase = GroundAt(vecAround) or vecAround
	local vecPos = vecBase
	if flSpread > 0 or PlayerWithin(vecBase, 64) then
		for _ = 1, 6 do
			local vecGround = GroundAt(vecAround + Angle(0, math.random(0, 359), 0):Forward() * math.Rand(60, math.max(flSpread, 120)))
			if vecGround and math.abs(vecGround.z - vecBase.z) < 96 and not PlayerWithin(vecGround, 64) then
				vecPos = vecGround
				break
			end
		end
	end
	local ent = GAMEMODE:CreateNPC(strNPC, {Position = vecPos + Vector(0, 0, 8), Angle = Angle(0, flYaw, 0), Level = math.Clamp(intLevel, 1, GAMEMODE.MaxLevel or 150)})
	if not IsValid(ent) then return end
	if ent:IsNPC() then ent:SetKeyValue("spawnflags", bit.band(ent:GetSpawnFlags(), bit.bnot(SF_NPC_WAIT_TILL_SEEN))) end
	ent.UD_WorldEvent = Raid.Id
	return ent
end

local function ApproachYaw(Approach)
	return (Approach.Lane[1] - Approach.Spawn):Angle().y
end

local function PickApproaches(Raid, intCount)
	local tblOrder = {}
	for intIndex = 1, #Raid.Approaches do tblOrder[intIndex] = intIndex end
	for intIndex = #tblOrder, 2, -1 do
		local intSwap = math.random(intIndex)
		tblOrder[intIndex], tblOrder[intSwap] = tblOrder[intSwap], tblOrder[intIndex]
	end
	local tblPicked = {}
	for intIndex = 1, math.min(intCount, #tblOrder) do tblPicked[intIndex] = Raid.Approaches[tblOrder[intIndex]] end
	return tblPicked
end

local function EnlistRaider(State, ent, Approach, boolLeader)
	ent.DontReturn = true
	ent.UD_Raider = true
	ent.UD_RaidLeader = boolLeader or nil
	ent.UD_RaidLane = Approach.Lane
	ent.UD_RaidStep = 1
	ent.UD_RaidMovedAt = CurTime()
	State.Raiders[ent] = true
	State.Spawned = (State.Spawned or 0) + 1
end

local function SpawnDefenders(Raid, State)
	for _, Post in ipairs(Raid.Posts) do
		local ent = SpawnRaidNPC(Raid, Post.NPC, Post.Pos, 0, Post.Yaw, State.Level - 3)
		if IsValid(ent) then State.Defenders[#State.Defenders + 1] = ent end
	end
end

local function SpawnWave(Raid, State, intWave, tblNear)
	local Wave = Raid.Waves[intWave]
	local Faction = Raid.Factions[State.Faction]
	local tblTroops = Faction.Troops[State.Band] or Faction.Troops[1]
	local intPlayers = math.max(#tblNear, 1)
	local intCount = math.Clamp(Wave.Base + Wave.PerPlayer * (intPlayers - 1), 1, Raid.MaxPerWave)
	local tblApproaches = PickApproaches(Raid, 2)
	local intSpawned = 0
	local strLeader
	if Wave.Leader then
		local Approach = tblApproaches[1]
		local strNPC = Faction.Leaders[State.Band] or Faction.Leaders[1]
		local ent = SpawnRaidNPC(Raid, strNPC, Approach.Spawn, 0, ApproachYaw(Approach), State.Level + 1)
		if IsValid(ent) then
			EnlistRaider(State, ent, Approach, true)
			intSpawned = intSpawned + 1
			local tblNPC = NPCTable(strNPC)
			strLeader = tblNPC and tblNPC.PrintName or "The raid leader"
		end
	end
	for intIndex = 1, intCount do
		local Approach = tblApproaches[(intIndex - 1) % #tblApproaches + 1]
		local ent = SpawnRaidNPC(Raid, tblTroops[math.random(#tblTroops)], Approach.Spawn, 160, ApproachYaw(Approach), State.Level - 1)
		if IsValid(ent) then
			EnlistRaider(State, ent, Approach)
			intSpawned = intSpawned + 1
		end
	end
	local flNow = CurTime()
	State.Wave = intWave
	State.WaveAt = flNow
	State.NextWave = flNow + Raid.WaveGap
	State.FirstWaveAt = State.FirstWaveAt or flNow
	local tblNames = {}
	for _, Approach in ipairs(tblApproaches) do tblNames[#tblNames + 1] = Approach.Name end
	local strText = strLeader and string.format(Faction.Final, strLeader) or string.format(Faction.Wave, table.concat(tblNames, " and "))
	if #tblNear > 0 and intSpawned > 0 then GAMEMODE:Announce(strText, strLeader and Color(255, 110, 80) or Color(255, 150, 90), "ambient/alarms/warningbell1.wav", tblNear) end
	return intSpawned
end

local function CountRaiders(State)
	local intAlive = 0
	for entRaider in pairs(State.Raiders) do
		if Alive(entRaider) then
			intAlive = intAlive + 1
			for _, entSummon in ipairs(entRaider.UD_Summons or {}) do
				if IsValid(entSummon) then State.Summons[entSummon] = true end
			end
		else
			State.Raiders[entRaider] = nil
		end
	end
	return intAlive
end

local function NearestTarget(Raid, State, entRaider)
	local vecPos = entRaider:GetPos()
	local entBest, flBest = nil, Raid.AcquireRange ^ 2
	local flClose = Raid.CloseRange ^ 2
	local function Consider(ent)
		if not Targetable(ent) then return end
		local flDist = ent:GetPos():DistToSqr(vecPos)
		if flDist < flBest and (flDist < flClose or entRaider:Visible(ent)) then entBest, flBest = ent, flDist end
	end
	for _, ply in ipairs(player.GetAll()) do Consider(ply) end
	for _, entDefender in ipairs(State.Defenders) do Consider(entDefender) end
	return entBest
end

local function LaneGoal(Raid, entRaider)
	local tblLane = entRaider.UD_RaidLane
	if not tblLane then return end
	local vecPos = entRaider:GetPos()
	if InCamp(Raid, vecPos) then
		entRaider.UD_RaidLane = nil
		return
	end
	local intStep = entRaider.UD_RaidStep or 1
	while tblLane[intStep] and FlatDistSqr(vecPos, tblLane[intStep]) < Raid.ArriveRange ^ 2 do intStep = intStep + 1 end
	entRaider.UD_RaidStep = intStep
	if tblLane[intStep] then return tblLane[intStep] end
	entRaider.UD_RaidLane = nil
end

local function CampGoal(Raid, entRaider)
	local vecPos = entRaider:GetPos()
	local plyBest, flBest
	for _, ply in ipairs(player.GetAll()) do
		if Targetable(ply) then
			local vecPly = ply:GetPos()
			local flDist = vecPly:DistToSqr(vecPos)
			if (InCamp(Raid, vecPly) or flDist < Raid.DropRange ^ 2) and (not flBest or flDist < flBest) then plyBest, flBest = ply, flDist end
		end
	end
	if plyBest then return plyBest:GetPos() end
	local vecRoam = entRaider.UD_RaidRoam
	if not vecRoam or FlatDistSqr(vecPos, vecRoam) < Raid.ArriveRange ^ 2 then
		vecRoam = Raid.CampPoints[math.random(#Raid.CampPoints)]
		entRaider.UD_RaidRoam = vecRoam
	end
	return vecRoam
end

local function ForcedDrop(Raid, entRaider, vecGoal)
	if entRaider.UD_RaidLane then return vecGoal end
	local vecBest, flBest
	for _, vecPoint in ipairs(Raid.CampPoints) do
		local flDist = FlatDistSqr(vecPoint, vecGoal)
		if not flBest or flDist < flBest then vecBest, flBest = vecPoint, flDist end
	end
	return vecBest or vecGoal
end

local function MoveRaider(Raid, entRaider, vecGoal, flNow)
	local vecPos = entRaider:GetPos()
	if not entRaider.UD_RaidLastPos or vecPos:DistToSqr(entRaider.UD_RaidLastPos) > 40 ^ 2 then
		entRaider.UD_RaidLastPos = vecPos
		entRaider.UD_RaidMovedAt = flNow
	end
	local flStill = flNow - (entRaider.UD_RaidMovedAt or flNow)
	local boolHidden = not PlayerWithin(vecPos, Raid.TeleportHidden) and not PlayerWithin(vecGoal, Raid.TeleportHidden)
	if flStill >= Raid.TeleportTime and (boolHidden or flStill >= Raid.TeleportForce) then
		local vecDrop = GroundAt(boolHidden and vecGoal or ForcedDrop(Raid, entRaider, vecGoal))
		if vecDrop then
			if not boolHidden then
				Puff(vecPos)
				Puff(vecDrop)
			end
			entRaider:SetPos(vecDrop + Vector(0, 0, 8))
		end
		entRaider.UD_RaidMovedAt = flNow
		entRaider.UD_RaidLastPos = nil
		entRaider.UD_RaidGoal = nil
		return
	end
	if flStill >= Raid.StuckTime and entRaider.UD_RaidLane and flNow - (entRaider.UD_RaidSkipAt or 0) >= Raid.StuckTime then
		entRaider.UD_RaidSkipAt = flNow
		entRaider.UD_RaidStep = (entRaider.UD_RaidStep or 1) + 1
		entRaider.UD_RaidGoal = nil
		vecGoal = LaneGoal(Raid, entRaider) or CampGoal(Raid, entRaider)
	end
	local boolNew = not entRaider.UD_RaidGoal or entRaider.UD_RaidGoal:DistToSqr(vecGoal) > 64 ^ 2
	if boolNew or not entRaider:IsCurrentSchedule(SCHED_FORCED_GO_RUN) then
		entRaider.UD_ChaseTarget = nil
		entRaider:SetLastPosition(vecGoal)
		entRaider:SetSchedule(SCHED_FORCED_GO_RUN)
		entRaider.UD_RaidGoal = vecGoal
	end
end

local function DriveRaider(Raid, State, entRaider, flNow)
	if not Alive(entRaider) or not entRaider:IsNPC() or entRaider.UD_Surrendered then return end
	local entEnemy = entRaider:GetEnemy()
	if IsValid(entEnemy) then
		if Targetable(entEnemy) and entEnemy:GetPos():DistToSqr(entRaider:GetPos()) < Raid.DropRange ^ 2 then
			entRaider.UD_RaidGoal = nil
			entRaider.UD_RaidMovedAt = flNow
			return
		end
		entRaider:SetEnemy(NULL)
		entRaider:ClearEnemyMemory()
	end
	local entTarget = NearestTarget(Raid, State, entRaider)
	if entTarget then
		entRaider:SetEnemy(entTarget)
		entRaider:UpdateEnemyMemory(entTarget, entTarget:GetPos())
		entRaider.UD_RaidGoal = nil
		entRaider.UD_RaidMovedAt = flNow
		return
	end
	if flNow < (entRaider.UD_HoldUntil or 0) then return end
	local vecGoal = LaneGoal(Raid, entRaider) or CampGoal(Raid, entRaider)
	if vecGoal then MoveRaider(Raid, entRaider, vecGoal, flNow) end
end

local function RewardDefenders(Raid, State)
	local intMoney = math.max(math.Round(GAMEMODE:GetGearPrice(State.Level) * Raid.RewardMoney), 10)
	for ply in pairs(State.Participants) do
		if IsValid(ply) and ply.Data then
			local intExp = math.max(math.Round((ExpToNextLevel(ply:GetLevel()) or 0) * Raid.RewardExp), 10)
			ply:GiveExp(intExp, true)
			ply:AddItem("money", intMoney, true)
			ply:CreateNotification("Ulric rewards you for holding the camp: " .. intExp .. " experience and " .. intMoney .. " denars.")
		end
	end
end

local function Finish(Raid, State, strResult)
	State.Result = strResult
	local Faction = Raid.Factions[State.Faction]
	if strResult == "won" then
		GAMEMODE:Announce(Faction.Win, Color(150, 230, 140), "gravenmark/ui/seal_1.wav")
		RewardDefenders(Raid, State)
	elseif strResult == "abandoned" then
		GAMEMODE:Announce(Faction.Abandon, Color(230, 170, 120))
	else
		GAMEMODE:Announce(Faction.Lose, Color(230, 170, 120))
	end
	print("[Gravenmark] Raid on Ulric's camp ended: " .. strResult .. ".")
end

local function RaidCanStart()
	local Raid = GAMEMODE.UlricRaid
	if game.GetMap() ~= Raid.Map or not GAMEMODE.MapEntities then return false end
	local boolLevel = false
	for _, ply in ipairs(PlayersNear(Raid)) do
		if ply.UD_CineSafe then return false end
		if (ply:GetLevel() or 1) >= Raid.MinLevel then boolLevel = true end
	end
	return boolLevel
end

local function RaidStart()
	local Raid = GAMEMODE.UlricRaid
	if game.GetMap() ~= Raid.Map then
		print("[Gravenmark] The raid on Ulric's camp only runs on " .. Raid.Map .. ".")
		return nil
	end
	local tblNear = PlayersNear(Raid)
	local tblLevelFrom = #tblNear > 0 and tblNear or player.GetAll()
	local flSum = 0
	for _, ply in ipairs(tblLevelFrom) do flSum = flSum + (ply:GetLevel() or 1) end
	local intLevel = math.Clamp(math.Round(flSum / math.max(#tblLevelFrom, 1)), Raid.MinLevel, Raid.MaxLevel)
	local intBand = 1
	for intIndex, intFrom in ipairs(Raid.Bands) do
		if intLevel >= intFrom then intBand = intIndex end
	end
	local strFaction = Raid.ForceFaction or (GAMEMODE:IsNight() and "undead" or "bandit")
	local flNow = CurTime()
	local State = {
		Faction = strFaction,
		Level = intLevel,
		Band = intBand,
		Wave = 0,
		NextWave = flNow + math.Rand(Raid.WarnMin, Raid.WarnMax),
		Raiders = {},
		Summons = {},
		Defenders = {},
		Participants = {},
		LastSeen = flNow,
		Started = flNow,
		Spawned = 0,
	}
	for _, ply in ipairs(tblNear) do State.Participants[ply] = true end
	GAMEMODE:Announce(Raid.Factions[strFaction].Warn, Color(255, 150, 90), "ambient/alarms/warningbell1.wav")
	print(string.format("[Gravenmark] Raid on Ulric's camp: %s, level %d, band %d, first wave in %ds.", strFaction, intLevel, intBand, math.Round(State.NextWave - flNow)))
	return State
end

local function RaidThink(tblDef, State)
	local Raid = GAMEMODE.UlricRaid
	local flNow = CurTime()
	local tblNear = PlayersNear(Raid)
	for _, ply in ipairs(tblNear) do State.Participants[ply] = true end
	if #tblNear > 0 then State.LastSeen = flNow end
	if not State.Mustered then
		State.Mustered = true
		SpawnDefenders(Raid, State)
	end
	local intAlive = CountRaiders(State)
	if State.Wave < #Raid.Waves then
		local boolEarly = State.Wave > 0 and intAlive <= Raid.WaveEarly and flNow - (State.WaveAt or flNow) >= Raid.WaveMinGap
		if flNow >= State.NextWave or boolEarly then
			if SpawnWave(Raid, State, State.Wave + 1, tblNear) == 0 then
				State.Result = "failed"
				GAMEMODE:Announce("The attack on Ulric's camp falters and the raiders fall back.", Color(230, 170, 120))
				print("[Gravenmark] The raid on Ulric's camp could not spawn any raiders and was called off.")
				return true
			end
			intAlive = CountRaiders(State)
		end
	elseif intAlive == 0 then
		Finish(Raid, State, "won")
		return true
	end
	if State.FirstWaveAt and flNow - State.FirstWaveAt >= Raid.TimeLimit then
		Finish(Raid, State, "lost")
		return true
	end
	if flNow - State.LastSeen >= Raid.AbandonTime then
		Finish(Raid, State, "abandoned")
		return true
	end
	for entRaider in pairs(State.Raiders) do DriveRaider(Raid, State, entRaider, flNow) end
	return false
end

local function RaidStop(tblDef, State, boolForced)
	State = State or {}
	for entRaider in pairs(State.Raiders or {}) do Vanish(entRaider) end
	for entSummon in pairs(State.Summons or {}) do Vanish(entSummon) end
	local boolLinger = State.Result == "won" and not boolForced
	for _, entDefender in ipairs(State.Defenders or {}) do
		if boolLinger then
			timer.Simple(math.Rand(6, 10), function() Vanish(entDefender) end)
		else
			Vanish(entDefender)
		end
	end
	if boolForced and not State.Result then print("[Gravenmark] The raid on Ulric's camp was stopped and its raiders and defenders removed.") end
end

local function RegisterUlricRaid()
	GAMEMODE:RegisterWorldEvent(GAMEMODE.UlricRaid.Id, {
		Name = "Raid on Ulric's Camp",
		Weight = 2,
		Cooldown = 2700,
		Major = true,
		CanStart = RaidCanStart,
		Start = RaidStart,
		Think = RaidThink,
		Stop = RaidStop,
	})
end

hook.Add("UD_RegisterWorldEvents", "UD_UlricRaid", RegisterUlricRaid)
if GAMEMODE and GAMEMODE.RegisterWorldEvent and GAMEMODE.UlricRaid then RegisterUlricRaid() end

hook.Add("OnNPCKilled", "UD_UlricRaidLeader", function(entNPC, entAttacker)
	if not IsValid(entNPC) or not entNPC.UD_RaidLeader then return end
	if not (IsValid(entAttacker) and entAttacker:IsPlayer()) and IsValid(entNPC.LastPlayerAttacker) then entAttacker = entNPC.LastPlayerAttacker end
	local tblNPC = NPCTable(entNPC:GetNWString("npc", ""))
	local strName = tblNPC and tblNPC.PrintName or "the raid leader"
	local strText = IsValid(entAttacker) and entAttacker:IsPlayer() and (entAttacker:Nick() .. " has cut down " .. strName .. "!") or ("The camp's defenders have cut down " .. strName .. "!")
	GAMEMODE:Announce(strText, Color(255, 215, 120))
end)

concommand.Add("UD_Dev_RaidFaction", function(ply, strCmd, tblArgs)
	if IsValid(ply) and not ply:IsAdmin() then return end
	local strFaction = string.lower(tblArgs[1] or "auto")
	GAMEMODE.UlricRaid.ForceFaction = GAMEMODE.UlricRaid.Factions[strFaction] and strFaction or nil
	local strText = "[Gravenmark] Ulric's camp raids will use " .. (GAMEMODE.UlricRaid.ForceFaction or "bandits by day and the dead by night") .. "."
	if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, strText) else print(strText) end
end)

concommand.Add("UD_Dev_RaidNext", function(ply)
	if IsValid(ply) and not ply:IsAdmin() then return end
	local State = GAMEMODE.GetWorldEventState and GAMEMODE:GetWorldEventState(GAMEMODE.UlricRaid.Id)
	local strText
	if not State then
		strText = "[Gravenmark] The raid on Ulric's camp is not running. Start it with UD_Dev_StartEvent " .. GAMEMODE.UlricRaid.Id .. "."
	elseif State.Wave >= #GAMEMODE.UlricRaid.Waves then
		local intAlive = 0
		for entRaider in pairs(State.Raiders) do
			if Alive(entRaider) then intAlive = intAlive + 1 end
		end
		strText = "[Gravenmark] Every wave is in. " .. intAlive .. " raiders left alive."
	else
		State.NextWave = 0
		strText = "[Gravenmark] Wave " .. (State.Wave + 1) .. " of " .. #GAMEMODE.UlricRaid.Waves .. " comes on the next tick."
	end
	if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, strText) else print(strText) end
end)
