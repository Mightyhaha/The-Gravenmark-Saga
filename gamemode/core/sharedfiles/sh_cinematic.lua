GM.Cinematic = {
	Aspect = 2.39,
	ShotLength = 6,
	Ease = 0.35,
	FadeIn = 0.8,
	FadeOut = 0.8,
	Gap = 0.4,
	LeadIn = 0.8,
	EndHold = 1,
	HourWait = 3.2,
	CommandWait = 0.6,
	TextFade = 1.1,
	TextInset = 0.35,
	DegreeWeight = 6,
	FovWeight = 8,
	FlySpeed = 380,
	FastScale = 4,
	SlowScale = 0.2,
	FlyAccel = 7,
	ZoomSpeed = 30,
	ZoomStep = 3,
	RollSpeed = 25,
	MinFov = 8,
	MaxFov = 120,
	LookAtHeight = 16,
	LookAtSmoothing = 8,
	PVSInterval = 0.15,
	PVSMaxPoints = 24,
	UndoDepth = 30,
	PathSteps = 16,
	MarkerSize = 28,
	SnapshotWait = 1,
	SnapshotFirstWait = 3,
	SnapshotWidth = 960,
	SnapshotHeight = 540,
	SurveyStep = 256,
	SurveyPerFrame = 500,
	CheckSteps = 40,
	ActorWait = 1.5,
	CharacterStandoff = 320,
	CharacterLift = 128,
	ActorSpread = 80,
	MaxActorCopies = 8,
	AbilitySoundLevel = 140,
	MaxActors = 31,
	ActorMarker = 20,
	ActorLabelHeight = 84,
	ActorAimHeight = 56,
	EditorListLimit = 6,
	SayBase = 1.4,
	SayPerChar = 0.06,
	SayMin = 2.2,
	SayMax = 8,
	SayFade = 0.3,
	SayBottom = 0.95,
	SayWidth = 0.7,
	LightningFlicker = {1, 0.15, 0.9, 0.3, 0.75},
	FlickerStep = 0.06,
	LightningFade = 0.7,
	LightningOverlay = 120,
	LightningBrightness = 6,
	LightningSize = 2500,
	LightningAhead = 400,
	LightningHeight = 700,
	LightningLight = 7341,
	ThunderDelay = 0.6,
	MaxThunderDelay = 6,
	ThunderSounds = {"ambient/atmosphere/thunder1.wav", "ambient/atmosphere/thunder2.wav", "ambient/atmosphere/thunder3.wav", "ambient/atmosphere/thunder4.wav"},
	VignetteAlpha = 90,
	Fps = 30,
	Quality = 1,
	Bitrate = 25000,
	Grade = {
		["$pp_colour_addr"] = 0.018,
		["$pp_colour_addg"] = 0.008,
		["$pp_colour_addb"] = 0,
		["$pp_colour_brightness"] = -0.015,
		["$pp_colour_contrast"] = 1.08,
		["$pp_colour_colour"] = 0.84,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	},
	NightGrade = {
		["$pp_colour_addr"] = 0,
		["$pp_colour_addg"] = 0.004,
		["$pp_colour_addb"] = 0.03,
		["$pp_colour_brightness"] = -0.16,
		["$pp_colour_contrast"] = 1.15,
		["$pp_colour_colour"] = 0.45,
		["$pp_colour_mulr"] = 0,
		["$pp_colour_mulg"] = 0,
		["$pp_colour_mulb"] = 0,
	},
	TitleColor = Color(242, 214, 150),
	TextColor = Color(238, 224, 190),
	LineColor = Color(196, 156, 78),
	HighlightColor = Color(255, 190, 80),
	CardLineSpacing = 1.7,
	CardLineDelay = 0.35,
}

if SERVER then
	util.AddNetworkString("UD_CinePVS")
	util.AddNetworkString("UD_CineSafe")
	util.AddNetworkString("UD_CineTeleport")
	util.AddNetworkString("UD_CineActors")
	util.AddNetworkString("UD_CineEvent")

	local function Allowed(ply)
		return IsValid(ply) and (game.SinglePlayer() or ply:IsAdmin())
	end

	net.Receive("UD_CinePVS", function(intLength, ply)
		if not Allowed(ply) then return end
		local intCount = math.min(net.ReadUInt(6), GAMEMODE.Cinematic.PVSMaxPoints)
		local tblPoints = {}
		for i = 1, intCount do tblPoints[i] = net.ReadVector() end
		ply.UD_CinePVS = intCount > 0 and tblPoints or nil
	end)

	hook.Add("SetupPlayerVisibility", "UD_CinematicPVS", function(ply)
		local tblPoints = ply.UD_CinePVS
		if not tblPoints then return end
		for _, vecPoint in ipairs(tblPoints) do AddOriginToPVS(vecPoint) end
	end)

	net.Receive("UD_CineSafe", function(intLength, ply)
		if not Allowed(ply) then return end
		local boolSafe = net.ReadBool()
		if boolSafe == (ply.UD_CineSafe or false) then return end
		ply.UD_CineSafe = boolSafe
		ply:SetNoTarget(boolSafe)
		if boolSafe then
			ply.UD_CineHadGod = ply:HasGodMode()
			ply:GodEnable()
		elseif not ply.UD_CineHadGod then
			ply:GodDisable()
		end
	end)

	local function ActorGround(vecPos)
		local tr = util.TraceLine({start = vecPos + Vector(0, 0, 64), endpos = vecPos - Vector(0, 0, 256), mask = MASK_NPCSOLID_BRUSHONLY})
		if tr.Hit and not tr.StartSolid then return tr.HitPos end
	end

	local function ClearActors(ply)
		for _, tblGroup in ipairs(ply.UD_CineActors or {}) do
			for _, entActor in ipairs(tblGroup) do
				if IsValid(entActor) then
					for _, entSummon in ipairs(entActor.UD_Summons or {}) do
						if IsValid(entSummon) then entSummon:Remove() end
					end
					entActor:Remove()
				end
			end
		end
		ply.UD_CineActors = {}
	end

	hook.Add("PlayerDisconnected", "UD_CineActors", ClearActors)

	local function SetHeld(entActor, boolHeld)
		entActor.UD_CineHeld = boolHeld or nil
		local tblOthers = player.GetAll()
		for _, ent in ipairs(ents.FindByClass("npc_*")) do tblOthers[#tblOthers + 1] = ent end
		for _, ent in ipairs(tblOthers) do
			if IsValid(ent) and ent ~= entActor then
				if boolHeld then
					entActor:AddEntityRelationship(ent, GAMEMODE.RelationNeutral, 99)
					if ent:IsNPC() then ent:AddEntityRelationship(entActor, GAMEMODE.RelationNeutral, 99) end
				else
					GAMEMODE:SetNPCRelationship(entActor, ent)
					if ent.UD_CineHeld and ent:IsNPC() then ent:AddEntityRelationship(entActor, GAMEMODE.RelationNeutral, 99) end
				end
			end
		end
		if boolHeld then
			entActor:SetEnemy(NULL)
			entActor:ClearEnemyMemory()
			entActor:SetSchedule(SCHED_IDLE_STAND)
		end
	end

	local function LinkCreatureFoes(tblGroups)
		local tblActors = {}
		for _, tblGroup in ipairs(tblGroups or {}) do
			for _, entActor in ipairs(tblGroup) do
				if IsValid(entActor) and entActor:Health() > 0 and not entActor.UD_CineHeld then tblActors[#tblActors + 1] = entActor end
			end
		end
		for _, entA in ipairs(tblActors) do
			local entNearest, flNearest = nil, math.huge
			for _, entB in ipairs(tblActors) do
				if entA ~= entB and entA.Race ~= entB.Race then
					if entA.UD_Animal or entB.UD_Animal then entA:AddEntityRelationship(entB, GAMEMODE.RelationHate, 99) end
					local flDistance = entA:GetPos():DistToSqr(entB:GetPos())
					if flDistance < flNearest then entNearest, flNearest = entB, flDistance end
				end
			end
			if entNearest and entNearest.UD_Animal and entA:IsNPC() and not IsValid(entA:GetEnemy()) then
				entA:SetEnemy(entNearest)
				entA:UpdateEnemyMemory(entNearest, entNearest:GetPos())
			end
		end
	end

	local function WakeGroup(tblGroup)
		local plyOwner
		for _, entActor in ipairs(tblGroup or {}) do
			if IsValid(entActor) then
				if entActor.UD_CineHeld then SetHeld(entActor, false) end
				plyOwner = plyOwner or entActor:GetNWEntity("UD_CineOwner")
			end
		end
		if IsValid(plyOwner) then LinkCreatureFoes(plyOwner.UD_CineActors) end
	end

	hook.Add("EntityTakeDamage", "UD_CineHeldWake", function(entVictim, dmgInfo)
		if not entVictim.UD_CineHeld then return end
		local entAttacker = dmgInfo:GetAttacker()
		if not IsValid(entAttacker) or entAttacker == entVictim then return end
		WakeGroup(entVictim.UD_CineGroup)
		if entAttacker:IsCreature() or entAttacker:IsPlayer() then
			entVictim:SetEnemy(entAttacker)
			entVictim:UpdateEnemyMemory(entAttacker, entAttacker:GetPos())
		end
	end)

	hook.Add("EntityEmitSound", "UD_CineLoudAbility", function(tblData)
		local ent = tblData.Entity
		if not IsValid(ent) or not ent.UD_CineLoud then return end
		if ent.UD_Mute and tblData.Channel == CHAN_VOICE then return end
		tblData.SoundLevel = math.max(tblData.SoundLevel or 0, GAMEMODE.Cinematic.AbilitySoundLevel)
		return true
	end)

	hook.Add("EntityTakeDamage", "UD_CineCreatureFoes", function(entVictim, dmgInfo)
		if not entVictim.UD_CineActor or entVictim.UD_CineHeld or not entVictim:IsNPC() then return end
		local entAttacker = dmgInfo:GetAttacker()
		if not IsValid(entAttacker) or not entAttacker.UD_Animal or entAttacker.Race == entVictim.Race then return end
		entVictim:AddEntityRelationship(entAttacker, GAMEMODE.RelationHate, 99)
		if not IsValid(entVictim:GetEnemy()) then
			entVictim:SetEnemy(entAttacker)
			entVictim:UpdateEnemyMemory(entAttacker, entAttacker:GetPos())
		end
	end)

	net.Receive("UD_CineActors", function(intLength, ply)
		if not Allowed(ply) then return end
		ClearActors(ply)
		local intCount = net.ReadUInt(5)
		for i = 1, intCount do
			local strNPC = net.ReadString()
			local intLevel = net.ReadUInt(8)
			local vecPos = net.ReadVector()
			local flYaw = net.ReadFloat()
			local intCopies = math.Clamp(net.ReadUInt(4), 1, GAMEMODE.Cinematic.MaxActorCopies)
			local boolHold = net.ReadBool()
			local tblGroup = {Hold = boolHold}
			if NPCTable(strNPC) then
				if intLevel <= 0 then intLevel = GAMEMODE.DevNPCLevel and GAMEMODE:DevNPCLevel(strNPC, ply) or ply:GetLevel() end
				for intCopy = 1, intCopies do
					local vecSpawn = vecPos
					if intCopy > 1 then vecSpawn = ActorGround(vecPos + Angle(0, flYaw + (intCopy - 2) * 360 / (intCopies - 1), 0):Forward() * GAMEMODE.Cinematic.ActorSpread) or vecPos end
					local entActor = GAMEMODE:CreateNPC(strNPC, {Position = vecSpawn + Vector(0, 0, 8), Angle = Angle(0, flYaw, 0), Level = intLevel})
					if IsValid(entActor) then
						entActor.UD_CineActor = true
						entActor.UD_DevSpawned = true
						entActor.UD_CineGroup = tblGroup
						if entActor:IsNPC() then entActor:SetKeyValue("spawnflags", bit.band(entActor:GetSpawnFlags(), bit.bnot(SF_NPC_WAIT_TILL_SEEN))) end
						entActor:SetNWInt("UD_CineActor", i)
						entActor:SetNWEntity("UD_CineOwner", ply)
						tblGroup[#tblGroup + 1] = entActor
					end
				end
			end
			ply.UD_CineActors[i] = tblGroup
		end
		for _, tblGroup in ipairs(ply.UD_CineActors) do
			if tblGroup.Hold then
				for _, entActor in ipairs(tblGroup) do SetHeld(entActor, true) end
			end
		end
		LinkCreatureFoes(ply.UD_CineActors)
	end)

	local function FirstAlive(tblGroup)
		for _, entActor in ipairs(tblGroup or {}) do
			if IsValid(entActor) and entActor:Health() > 0 then return entActor end
		end
	end

	net.Receive("UD_CineEvent", function(intLength, ply)
		if not Allowed(ply) then return end
		local intCaster = net.ReadUInt(5)
		local strAbility = net.ReadString()
		local intTarget = net.ReadUInt(5)
		local tblGroups = ply.UD_CineActors or {}
		if strAbility == "wake" then
			local entTarget = intTarget > 0 and FirstAlive(tblGroups[intTarget]) or nil
			for intGroup, tblGroup in ipairs(tblGroups) do
				if intCaster == 0 or intGroup == intCaster then
					WakeGroup(tblGroup)
					if entTarget then
						for _, entActor in ipairs(tblGroup) do
							if IsValid(entActor) and entActor:Health() > 0 and entActor ~= entTarget and entActor.AttackEnemy then
								entActor:UpdateEnemyMemory(entTarget, entTarget:GetPos())
								entActor:AttackEnemy(entTarget)
							end
						end
					end
				end
			end
			return
		end
		if strAbility == "fish" then
			for _, entActor in ipairs(tblGroups[intCaster] or {}) do
				if IsValid(entActor) and entActor:Health() > 0 and GAMEMODE.ActorFish and not GAMEMODE:ActorFish(entActor) then
					ply:PrintMessage(HUD_PRINTCONSOLE, string.format("[Cinematic] Actor %d found no water to fish in ahead of it.", intCaster))
				end
			end
			return
		end
		local entCaster = FirstAlive(tblGroups[intCaster])
		if not entCaster or not GAMEMODE.ForceBossAbility then return end
		WakeGroup(tblGroups[intCaster])
		local entTarget = intTarget > 0 and FirstAlive(tblGroups[intTarget]) or nil
		if not entTarget and not IsValid(entCaster:GetEnemy()) then
			local flBest = math.huge
			for _, tblGroup in ipairs(tblGroups) do
				for _, entActor in ipairs(tblGroup) do
					if IsValid(entActor) and entActor ~= entCaster and entActor:Health() > 0 and entActor.Race ~= entCaster.Race then
						local flDistance = entActor:GetPos():DistToSqr(entCaster:GetPos())
						if flDistance < flBest then entTarget, flBest = entActor, flDistance end
					end
				end
			end
			entTarget = entTarget or ply
		end
		if IsValid(entTarget) then
			entCaster:SetEnemy(entTarget)
			entCaster:UpdateEnemyMemory(entTarget, entTarget:GetPos())
		end
		if strAbility == "attack" then
			if not IsValid(entTarget) then return end
			for _, entActor in ipairs(tblGroups[intCaster]) do
				if IsValid(entActor) and entActor:Health() > 0 and entActor.AttackEnemy then
					entActor:UpdateEnemyMemory(entTarget, entTarget:GetPos())
					entActor:AttackEnemy(entTarget)
				end
			end
			return
		end
		entCaster.UD_CineLoud = true
		local boolOk, boolUsed, strWhy = pcall(GAMEMODE.ForceBossAbility, GAMEMODE, entCaster, strAbility, entTarget)
		entCaster.UD_CineLoud = nil
		if not boolOk then ErrorNoHalt(tostring(boolUsed) .. "\n") return end
		if not boolUsed then ply:PrintMessage(HUD_PRINTCONSOLE, string.format("[Cinematic] Actor %d could not use %s: %s.", intCaster, strAbility, tostring(strWhy))) end
	end)

	local function StandSpot(ply, vecWant)
		local vecMins, vecMaxs = Vector(-16, -16, 0), Vector(16, 16, 72)
		for _, flRadius in ipairs({0, 64, 128, 192, 256}) do
			for intStep = 0, flRadius > 0 and 7 or 0 do
				local flYaw = math.rad(intStep * 45)
				local vecFrom = vecWant + Vector(math.cos(flYaw) * flRadius, math.sin(flYaw) * flRadius, 0)
				local tr = util.TraceHull({start = vecFrom, endpos = vecFrom - Vector(0, 0, 8192), mins = vecMins, maxs = vecMaxs, filter = ply, mask = MASK_PLAYERSOLID})
				if tr.Hit and not tr.StartSolid and not tr.HitSky and tr.HitNormal.z > 0.5 then return tr.HitPos + Vector(0, 0, 2) end
			end
		end
	end

	net.Receive("UD_CineTeleport", function(intLength, ply)
		if not Allowed(ply) or not ply:Alive() then return end
		local vecSpot = StandSpot(ply, net.ReadVector())
		if not vecSpot then
			ply:ChatPrint("[Cinematic] No ground below the camera.")
			return
		end
		ply:SetPos(vecSpot)
		ply:SetVelocity(-ply:GetVelocity())
	end)
end

if CLIENT then
	local CN = GM.Cinematic

	local ConVarAspect = CreateClientConVar("ud_cine_aspect", tostring(CN.Aspect), true, false, "Letterbox aspect ratio during cinematics, 0 turns the bars off")
	local ConVarGrade = CreateClientConVar("ud_cine_grade", "1", true, false, "Warm colour grade and vignette during cinematics")
	local ConVarFps = CreateClientConVar("ud_cine_fps", tostring(CN.Fps), true, false, "Frames per second of recorded cinematics")
	local ConVarWidth = CreateClientConVar("ud_cine_width", "0", true, false, "Width of recorded cinematics, 0 uses the screen width")
	local ConVarQuality = CreateClientConVar("ud_cine_quality", tostring(CN.Quality), true, false, "Video quality of recorded cinematics, 0 to 1")
	local ConVarBitrate = CreateClientConVar("ud_cine_bitrate", tostring(CN.Bitrate), true, false, "Bitrate of recorded cinematics in kbit/s")
	local ConVarSound = CreateClientConVar("ud_cine_sound", "1", true, false, "Record game sound with cinematics")

	local Data = {Version = 1, Shots = {}}
	local boolLoaded = false
	local Current = 1
	local SelectedKey = 0
	local Undo = {}
	local Cache = setmetatable({}, {__mode = "k"})
	local Play
	local Free
	local Clean
	local Recorder
	local Snap
	local Survey
	local HiddenParts
	local boolSafe = false
	local boolPVSActive = false
	local boolActorsLive = false
	local flNextPVS = 0
	local DefaultFov = 75
	local boolShowHelp = true
	local boolShowPaths = true
	local KeyState = {}
	local Binds = {}
	local StopPlay

	if GAMEMODE then
		GAMEMODE.CinematicHideHUD = nil
		GAMEMODE.CinematicFreecam = nil
	end

	local function Smooth(fl)
		return fl * fl * (3 - 2 * fl)
	end

	local function Notice(strText)
		chat.AddText(Color(242, 208, 124), "[Cinematic] ", Color(238, 224, 190), strText)
	end

	local function UISound(strKind)
		if Theme and Theme.PlaySound then Theme.PlaySound(strKind) end
	end

	local function Allowed()
		local ply = LocalPlayer()
		if game.SinglePlayer() or (IsValid(ply) and ply:IsAdmin()) then return true end
		Notice("Cinematics are for admins only.")
		return false
	end

	local function DataPath()
		return GAMEMODE.DataFolder .. "/cinematics/" .. game.GetMap() .. ".txt"
	end

	local function ResetCache()
		Cache = setmetatable({}, {__mode = "k"})
	end

	local function Load()
		boolLoaded = true
		local strJSON = file.Read(DataPath(), "DATA")
		local tblLoaded = strJSON and util.JSONToTable(strJSON)
		Data = istable(tblLoaded) and istable(tblLoaded.Shots) and tblLoaded or {Version = 1, Shots = {}}
		for _, Shot in ipairs(Data.Shots) do Shot.Keys = Shot.Keys or {} end
		Current = math.Clamp(Current, 1, math.max(#Data.Shots, 1))
		ResetCache()
	end

	local function EnsureLoaded()
		if not boolLoaded then Load() end
	end

	local function Save()
		file.CreateDir(GAMEMODE.DataFolder .. "/cinematics")
		file.Write(DataPath(), util.TableToJSON(Data, true))
	end

	local function Snapshot()
		table.insert(Undo, util.TableToJSON(Data))
		if #Undo > CN.UndoDepth then table.remove(Undo, 1) end
	end

	local function Changed(Shot)
		if Shot then Cache[Shot] = nil else ResetCache() end
		Save()
	end

	local function CurrentShot()
		return Data.Shots[Current]
	end

	local function AllShots()
		local tblShots = {}
		for intIndex, Shot in ipairs(Data.Shots) do tblShots[intIndex] = Shot end
		return tblShots
	end

	local function ClampSelection()
		Current = math.Clamp(Current, 1, math.max(#Data.Shots, 1))
		local Shot = CurrentShot()
		SelectedKey = Shot and math.Clamp(SelectedKey, 0, #Shot.Keys) or 0
	end

	local function UndoLast()
		local strJSON = table.remove(Undo)
		if not strJSON then
			Notice("Nothing to undo.")
			return
		end
		local tblRestored = util.JSONToTable(strJSON)
		if not istable(tblRestored) or not istable(tblRestored.Shots) then return end
		Data = tblRestored
		for _, Shot in ipairs(Data.Shots) do Shot.Keys = Shot.Keys or {} end
		ClampSelection()
		Changed()
		UISound("page")
	end

	local function Unwrap(tblValues)
		local tblOut = {tblValues[1]}
		for i = 2, #tblValues do
			tblOut[i] = tblOut[i - 1] + math.NormalizeAngle(tblValues[i] - tblValues[i - 1])
		end
		return tblOut
	end

	local function BuildCache(Shot)
		local intKeys = #Shot.Keys
		local C = {N = intKeys, P = {}, Fov = {}, Cum = {0}}
		local tblPitch, tblYaw, tblRoll = {}, {}, {}
		for i, Key in ipairs(Shot.Keys) do
			C.P[i] = Key.Pos
			tblPitch[i], tblYaw[i], tblRoll[i] = Key.Ang.p, Key.Ang.y, Key.Ang.r
			C.Fov[i] = Key.Fov or DefaultFov
		end
		C.Pitch, C.Yaw, C.Roll = Unwrap(tblPitch), Unwrap(tblYaw), Unwrap(tblRoll)
		local tblWeights, flTotal = {}, 0
		for i = 1, intKeys - 1 do
			local flTurn = math.abs(C.Pitch[i + 1] - C.Pitch[i]) + math.abs(C.Yaw[i + 1] - C.Yaw[i]) + math.abs(C.Roll[i + 1] - C.Roll[i])
			tblWeights[i] = C.P[i]:Distance(C.P[i + 1]) + flTurn * CN.DegreeWeight + math.abs(C.Fov[i + 1] - C.Fov[i]) * CN.FovWeight
			flTotal = flTotal + tblWeights[i]
		end
		for i = 1, intKeys - 1 do
			C.Cum[i + 1] = C.Cum[i] + (flTotal > 0.001 and tblWeights[i] / flTotal or 1 / (intKeys - 1))
		end
		if intKeys > 1 then C.Cum[intKeys] = 1 end
		Cache[Shot] = C
		return C
	end

	local function KnotStep(vecA, vecB)
		return math.max(math.sqrt(vecA:Distance(vecB)), 0.001)
	end

	local function CatmullVector(P0, P1, P2, P3, s)
		local t1 = KnotStep(P0, P1)
		local t2 = t1 + KnotStep(P1, P2)
		local t3 = t2 + KnotStep(P2, P3)
		local t = t1 + (t2 - t1) * s
		local A1 = P0 * ((t1 - t) / t1) + P1 * (t / t1)
		local A2 = P1 * ((t2 - t) / (t2 - t1)) + P2 * ((t - t1) / (t2 - t1))
		local A3 = P2 * ((t3 - t) / (t3 - t2)) + P3 * ((t - t2) / (t3 - t2))
		local B1 = A1 * ((t2 - t) / t2) + A2 * (t / t2)
		local B2 = A2 * ((t3 - t) / (t3 - t1)) + A3 * ((t - t1) / (t3 - t1))
		return B1 * ((t2 - t) / (t2 - t1)) + B2 * ((t - t1) / (t2 - t1))
	end

	local function CatmullNumber(a, b, c, d, s)
		local s2 = s * s
		return 0.5 * (2 * b + (c - a) * s + (2 * a - 5 * b + 4 * c - d) * s2 + (3 * b - a - 3 * c + d) * s2 * s)
	end

	local function ActorSource(Shot)
		if not Shot or not Shot.KeepActors then return Shot end
		local intIndex = table.KeyFromValue(Data.Shots, Shot)
		if not intIndex then return nil end
		for i = intIndex - 1, 1, -1 do
			if not Data.Shots[i].KeepActors then return Data.Shots[i] end
		end
	end

	local function ActorList(Shot)
		local Source = ActorSource(Shot)
		return Source and Source.Actors or {}, Source
	end

	local function ActorName(Actor)
		local tblNPC = NPCTable(Actor.NPC or "")
		return tblNPC and tblNPC.PrintName or (Actor.NPC or "?")
	end

	local function ActorCopyPositions(Actor)
		local intCopies = math.Clamp(Actor.Count or 1, 1, CN.MaxActorCopies)
		local tblOut = {Actor.Pos}
		for intCopy = 2, intCopies do
			tblOut[intCopy] = Actor.Pos + Angle(0, (Actor.Yaw or 0) + (intCopy - 2) * 360 / (intCopies - 1), 0):Forward() * CN.ActorSpread
		end
		return tblOut
	end

	local function SendActors(tblActors)
		tblActors = tblActors or {}
		local intCount = math.min(#tblActors, CN.MaxActors)
		if intCount == 0 and not boolActorsLive then return false end
		net.Start("UD_CineActors")
		net.WriteUInt(intCount, 5)
		for i = 1, intCount do
			local Actor = tblActors[i]
			net.WriteString(Actor.NPC or "")
			net.WriteUInt(math.Clamp(math.Round(Actor.Level or 0), 0, 255), 8)
			net.WriteVector(Actor.Pos or vector_origin)
			net.WriteFloat(Actor.Yaw or 0)
			net.WriteUInt(math.Clamp(Actor.Count or 1, 1, CN.MaxActorCopies), 4)
			net.WriteBool(Actor.Hold == true)
		end
		net.SendToServer()
		boolActorsLive = intCount > 0
		return boolActorsLive
	end

	local function SendEvent(Event)
		net.Start("UD_CineEvent")
		net.WriteUInt(math.Clamp(Event.Actor or 1, 0, CN.MaxActors), 5)
		net.WriteString(Event.Ability or "")
		net.WriteUInt(math.Clamp(Event.Target or 0, 0, CN.MaxActors), 5)
		net.SendToServer()
	end

	local LiveCache = {Frame = -1}

	local function LiveActor(intActor)
		local intFrame = FrameNumber()
		if LiveCache.Frame ~= intFrame then
			LiveCache = {Frame = intFrame}
			local ply = LocalPlayer()
			for _, ent in ipairs(ents.FindByClass("npc_*")) do
				local intIndex = ent:GetNWInt("UD_CineActor", 0)
				if intIndex > 0 and not LiveCache[intIndex] and ent:GetNWEntity("UD_CineOwner") == ply then LiveCache[intIndex] = ent end
			end
		end
		local ent = LiveCache[intActor]
		return IsValid(ent) and ent or nil
	end

	local function ShotOrigin(Shot)
		if Shot.FollowActor then
			local ent = Play and LiveActor(Shot.FollowActor)
			if ent then return ent:GetPos() end
			local Actor = (ActorList(Shot))[Shot.FollowActor]
			return Actor and Actor.Pos or vector_origin
		end
		local ply = LocalPlayer()
		if Shot.Follow and IsValid(ply) then return ply:GetPos() end
		return vector_origin
	end

	local function LookTarget(Shot)
		if Shot.LookAtActor then
			local ent = LiveActor(Shot.LookAtActor)
			if ent then return ent:WorldSpaceCenter() + Vector(0, 0, CN.LookAtHeight) end
			local Actor = (ActorList(Shot))[Shot.LookAtActor]
			return Actor and (Actor.Pos + Vector(0, 0, CN.ActorAimHeight)) or nil
		end
		local ply = LocalPlayer()
		if Shot.LookAt and IsValid(ply) then return ply:WorldSpaceCenter() + Vector(0, 0, CN.LookAtHeight) end
	end

	local function ShotLength(Shot)
		return Shot.Length or CN.ShotLength
	end

	local function EvaluateShot(Shot, flTime)
		local C = Cache[Shot] or BuildCache(Shot)
		local intKeys = C.N
		if intKeys == 0 then return nil end
		local vecBase = ShotOrigin(Shot)
		if intKeys == 1 then
			return vecBase + C.P[1], Angle(C.Pitch[1], C.Yaw[1], C.Roll[1]), C.Fov[1]
		end
		local u = math.Clamp(flTime / math.max(ShotLength(Shot), 0.01), 0, 1)
		u = u + (Smooth(u) - u) * (Shot.Ease or CN.Ease)
		local i = 1
		while i < intKeys - 1 and u > C.Cum[i + 1] do i = i + 1 end
		local flSpan = C.Cum[i + 1] - C.Cum[i]
		local s = flSpan > 0 and math.Clamp((u - C.Cum[i]) / flSpan, 0, 1) or 0
		local P = C.P
		local P1, P2 = P[i], P[i + 1]
		local vecPos = CatmullVector(P[i - 1] or (P1 * 2 - P2), P1, P2, P[i + 2] or (P2 * 2 - P1), s)
		local function Scalar(tblValues)
			local b, c = tblValues[i], tblValues[i + 1]
			return CatmullNumber(tblValues[i - 1] or (2 * b - c), b, c, tblValues[i + 2] or (2 * c - b), s)
		end
		local angView = Angle(math.Clamp(Scalar(C.Pitch), -89, 89), Scalar(C.Yaw), Scalar(C.Roll))
		return vecBase + vecPos, angView, math.Clamp(Scalar(C.Fov), CN.MinFov, CN.MaxFov)
	end

	local function SetSafe(boolWanted)
		boolWanted = boolWanted and true or false
		if boolWanted == boolSafe then return end
		boolSafe = boolWanted
		net.Start("UD_CineSafe")
		net.WriteBool(boolWanted)
		net.SendToServer()
	end

	local function PVSPoints()
		local tblPoints = {}
		local function Add(vecPoint)
			if vecPoint and #tblPoints < CN.PVSMaxPoints then tblPoints[#tblPoints + 1] = vecPoint end
		end
		if Free then
			Add(Free.Pos)
			for _, Actor in ipairs((ActorList(Data.Shots[Current]))) do Add(Actor.Pos + Vector(0, 0, 32)) end
		end
		if Snap and Snap.Jobs[Snap.Index] then
			Add(Snap.Jobs[Snap.Index].Origin)
			for _, Actor in ipairs((ActorList(Snap.Jobs[Snap.Index].Shot))) do Add(Actor.Pos + Vector(0, 0, 32)) end
		end
		if Play then
			if Play.LastView then Add(Play.LastView.origin) end
			for _, Actor in ipairs((ActorList(Play.Shots[Play.Index]))) do Add(Actor.Pos + Vector(0, 0, 32)) end
			for i = Play.Index or 1, math.min((Play.Index or 1) + 1, #Play.Shots) do
				local Shot = Play.Shots[i]
				local vecBase = ShotOrigin(Shot)
				for _, Key in ipairs(Shot.Keys) do Add(vecBase + Key.Pos) end
			end
		end
		return tblPoints
	end

	local function SendPVS(boolForce)
		if not Free and not Play and not Snap then
			if not boolPVSActive then return end
			boolPVSActive = false
			net.Start("UD_CinePVS")
			net.WriteUInt(0, 6)
			net.SendToServer()
			return
		end
		if not boolForce and RealTime() < flNextPVS then return end
		flNextPVS = RealTime() + CN.PVSInterval
		boolPVSActive = true
		local tblPoints = PVSPoints()
		net.Start("UD_CinePVS")
		net.WriteUInt(#tblPoints, 6)
		for _, vecPoint in ipairs(tblPoints) do net.WriteVector(vecPoint) end
		net.SendToServer()
	end

	local function SetPlayerHidden(boolHide)
		if boolHide == (HiddenParts ~= nil) then return end
		if boolHide then
			HiddenParts = {}
			local ply = LocalPlayer()
			if not IsValid(ply) then return end
			local tblParts = {}
			for _, entChild in ipairs(ply:GetChildren()) do tblParts[#tblParts + 1] = entChild end
			for _, entPart in pairs(GAMEMODE.PaperDollEnts and GAMEMODE.PaperDollEnts[ply:SteamID64() or ""] or {}) do
				tblParts[#tblParts + 1] = entPart
				for _, entKid in pairs(IsValid(entPart) and entPart.Children or {}) do tblParts[#tblParts + 1] = entKid end
			end
			for _, entPart in ipairs(tblParts) do
				if IsValid(entPart) and not entPart:GetNoDraw() then
					entPart:SetNoDraw(true)
					HiddenParts[#HiddenParts + 1] = entPart
				end
			end
		else
			for _, entPart in ipairs(HiddenParts) do
				if IsValid(entPart) then entPart:SetNoDraw(false) end
			end
			HiddenParts = nil
		end
	end

	local function UpdateFlags()
		GAMEMODE.CinematicHideHUD = (Play or Free or Clean) and true or nil
		GAMEMODE.CinematicFreecam = (Free or (Play and Play.FromEditor)) and true or nil
	end

	local function StartRecording(strLabel)
		if not video or not video.Record then
			Notice("This copy of GMod cannot record video. Play the cinematic with UD_Cine_Play and record it with OBS instead.")
			return false
		end
		if Recorder then return true end
		local intWidth = ConVarWidth:GetInt()
		if intWidth <= 0 or intWidth > ScrW() then intWidth = ScrW() end
		intWidth = intWidth - intWidth % 2
		local intHeight = math.Round(ScrH() * intWidth / ScrW())
		intHeight = intHeight - intHeight % 2
		local intFps = math.Clamp(ConVarFps:GetInt(), 10, 60)
		local strName = "gravenmark_" .. (strLabel or "trailer") .. "_" .. os.date("%Y%m%d_%H%M%S")
		local Writer, strError = video.Record({
			name = strName,
			container = "webm",
			video = "vp8",
			audio = "vorbis",
			quality = math.Clamp(ConVarQuality:GetFloat(), 0, 1),
			bitrate = math.max(ConVarBitrate:GetInt(), 1000),
			width = intWidth,
			height = intHeight,
			fps = intFps,
			lockfps = true,
		})
		if not Writer then
			Notice("Could not start recording: " .. tostring(strError))
			return false
		end
		Writer:SetRecordSound(ConVarSound:GetBool())
		Recorder = {Writer = Writer, Name = strName, Started = SysTime(), Frames = 0}
		print(string.format("[Cinematic] Recording %dx%d at %d fps to garrysmod/videos/%s.webm", intWidth, intHeight, intFps, strName))
		return true
	end

	local function StopRecording()
		if not Recorder then return end
		local Old = Recorder
		Recorder = nil
		Old.Writer:Finish()
		Notice(string.format("Saved garrysmod/videos/%s.webm (%d frames, %.1f s of video, took %.0f s).", Old.Name, Old.Frames, Old.Frames / math.Clamp(ConVarFps:GetInt(), 10, 60), SysTime() - Old.Started))
	end

	local function NightDiffers(flHour)
		return math.abs(GAMEMODE:GetNightFactor(flHour) - GAMEMODE:GetNightFactor()) > 0.05
	end

	local function PreLength(Prev, Shot)
		local flLength = 0
		if not Prev then
			flLength = CN.LeadIn
		elseif (Prev.FadeOut or CN.FadeOut) > 0 or (Shot.FadeIn or CN.FadeIn) > 0 then
			flLength = CN.Gap
		end
		if Shot.Hour and NightDiffers(Shot.Hour) then flLength = math.max(flLength, CN.HourWait) end
		if Shot.Command and Shot.Command ~= "" then flLength = math.max(flLength, CN.CommandWait) end
		if not Shot.KeepActors and Shot.Actors and #Shot.Actors > 0 then flLength = math.max(flLength, CN.ActorWait) end
		return flLength
	end

	local function SendTeleport(vecPos)
		net.Start("UD_CineTeleport")
		net.WriteVector(vecPos)
		net.SendToServer()
	end

	local function EnterPre(intIndex)
		local Shot = Play.Shots[intIndex]
		Play.StageLength = PreLength(Play.Shots[intIndex - 1], Shot)
		Play.Index = intIndex
		Play.Stage = "pre"
		Play.TrackTarget = nil
		Play.NextEvent = 1
		local tblActors, Source = ActorList(Shot)
		local boolRestage = not Shot.KeepActors or Source ~= Play.ActorSource
		if boolRestage and Shot.HidePlayer and tblActors[1] and tblActors[1].Pos then
			local vecActor = tblActors[1].Pos
			local vecToward = Shot.Keys[1] and (Shot.Keys[1].Pos - vecActor) or Vector(1, 0, 0)
			vecToward.z = 0
			vecToward:Normalize()
			Play.ReturnPos = Play.ReturnPos or LocalPlayer():GetPos()
			Play.Moved = true
			SendTeleport(vecActor + vecToward * CN.CharacterStandoff + Vector(0, 0, CN.CharacterLift))
		elseif Play.Moved and not Shot.HidePlayer then
			Play.Moved = nil
			SendTeleport(Play.ReturnPos + Vector(0, 0, 16))
		end
		if boolRestage then
			if SendActors(tblActors) then Play.StageLength = math.max(Play.StageLength, CN.ActorWait) end
			Play.ActorSource = Source
		end
		if Shot.Hour then RunConsoleCommand("UD_Dev_SetTime", tostring(Shot.Hour)) end
		if Shot.Command and Shot.Command ~= "" then LocalPlayer():ConCommand(Shot.Command) end
		SendPVS(true)
	end

	local function IsSoundFile(strPath)
		local strExtension = string.lower(string.GetExtensionFromFilename(strPath or "") or "")
		return strExtension == "wav" or strExtension == "mp3" or strExtension == "ogg"
	end

	local function EventStart(Event)
		return Play.Time - math.max(Play.Clock - (Event.Time or 0), 0)
	end

	local ClientEvents = {}

	ClientEvents.say = function(Event)
		local Actor = (Event.Actor or 0) > 0 and (ActorList(Play.Shots[Play.Index]))[Event.Actor] or nil
		local strText = Event.Text or ""
		local flLength = math.Clamp(CN.SayBase + (utf8.len(strText) or #strText) * CN.SayPerChar, CN.SayMin, CN.SayMax)
		if Event.Sound and IsSoundFile(Event.Sound) then
			surface.PlaySound(Event.Sound)
			local flSound = SoundDuration(Event.Sound) or 0
			if flSound > 0 then flLength = math.max(flLength, flSound + 0.4) end
		end
		Play.Lines = Play.Lines or {}
		Play.Lines[#Play.Lines + 1] = {Speaker = Actor and ActorName(Actor) or nil, Text = strText, Start = EventStart(Event), Length = flLength}
	end

	ClientEvents.lightning = function(Event)
		Play.Flash = {Start = EventStart(Event), Delay = Event.Delay or CN.ThunderDelay, Level = 0}
	end

	local function FireEvents(Shot, flUntil)
		local tblEvents = Shot.Events
		if not tblEvents then return end
		while tblEvents[Play.NextEvent] and (tblEvents[Play.NextEvent].Time or 0) <= flUntil do
			local Event = tblEvents[Play.NextEvent]
			Play.NextEvent = Play.NextEvent + 1
			local Run = ClientEvents[Event.Ability]
			if Run then Run(Event) else SendEvent(Event) end
		end
	end

	StopPlay = function()
		if not Play then return end
		local Old = Play
		Play = nil
		SetPlayerHidden(false)
		SendActors({})
		if Old.Moved then SendTeleport(Old.ReturnPos + Vector(0, 0, 16)) end
		if Old.Recording then StopRecording() end
		if Old.FromEditor and Old.EditorCam then
			Free = Old.EditorCam
			Free.Vel = Vector(0, 0, 0)
			Free.Primed = nil
		else
			SetSafe(false)
		end
		UpdateFlags()
		SendPVS(true)
	end

	function GM:GetCinematicStatus()
		if not Play then return end
		local Shot = Play.Shots[Play.Index]
		return {Index = Play.Index, Name = Shot and Shot.Name, Stage = Play.Stage, Clock = Play.Clock, Recording = Play.Recording}
	end

	local function StartPlay(tblShots, boolRecord, strLabel)
		local tblPlayable, tblSkipped = {}, {}
		for _, Shot in ipairs(tblShots) do
			if #Shot.Keys > 0 or Shot.Title or Shot.Subtitle or Shot.Caption then
				tblPlayable[#tblPlayable + 1] = Shot
			else
				tblSkipped[#tblSkipped + 1] = Shot.Name or "?"
			end
		end
		if #tblSkipped > 0 then
			Notice("Skipped " .. table.concat(tblSkipped, ", ") .. ": no keyframes and no text. In the editor, fly to a spot and left click to add keyframes.")
		end
		tblShots = tblPlayable
		if #tblShots == 0 then
			Notice("Nothing to play yet. Open UD_Dev_Cinematic, fly to where a shot starts, left click, fly to where it ends, left click again.")
			return
		end
		if Play then StopPlay() end
		local EditorCam = Free
		Free = nil
		Play = {Shots = tblShots, Clock = 0, Time = 0, FromEditor = EditorCam ~= nil, EditorCam = EditorCam}
		if boolRecord then
			if not StartRecording(strLabel) then
				Play = nil
				Free = EditorCam
				UpdateFlags()
				return
			end
			Play.Recording = true
		end
		EnterPre(1)
		UpdateFlags()
	end

	local function AdvancePlay(flDelta)
		Play.Clock = Play.Clock + flDelta
		Play.Time = Play.Time + flDelta
		for _ = 1, 8 do
			local Shot = Play.Shots[Play.Index]
			if Play.Stage == "shot" then FireEvents(Shot, math.min(Play.Clock, Play.StageLength)) end
			if Play.Clock < Play.StageLength then return end
			Play.Clock = Play.Clock - Play.StageLength
			if Play.Stage == "pre" then
				Play.Stage = "shot"
				Play.StageLength = ShotLength(Shot)
			elseif Play.Stage == "shot" then
				if Play.Shots[Play.Index + 1] then
					EnterPre(Play.Index + 1)
				else
					Play.Stage = "end"
					Play.StageLength = (Shot.FadeOut or CN.FadeOut) > 0 and CN.EndHold or 0
				end
			else
				StopPlay()
				return
			end
		end
	end

	local function UpdatePlayState()
		local Shot = Play.Shots[Play.Index]
		SetPlayerHidden(Shot.HidePlayer == true and Play.Stage ~= "end")
		SetSafe(Play.FromEditor or Shot.HidePlayer == true)
		local vecTarget = LookTarget(Shot)
		if vecTarget then
			Play.TrackTarget = Play.TrackTarget and LerpVector(math.min(FrameTime() * CN.LookAtSmoothing, 1), Play.TrackTarget, vecTarget) or vecTarget
		end
	end

	local function FlashLevel(flAge)
		if flAge < 0 then return 0 end
		local tblFlicker = CN.LightningFlicker
		local intStep = math.floor(flAge / CN.FlickerStep) + 1
		if intStep <= #tblFlicker then return tblFlicker[intStep] end
		local flFade = 1 - (flAge - #tblFlicker * CN.FlickerStep) / CN.LightningFade
		return flFade > 0 and tblFlicker[#tblFlicker] * flFade * flFade or 0
	end

	local function UpdateLightning()
		local Flash = Play.Flash
		if not Flash then return end
		local flAge = Play.Time - Flash.Start
		if not Flash.Thundered and flAge >= Flash.Delay then
			Flash.Thundered = true
			surface.PlaySound(CN.ThunderSounds[math.random(#CN.ThunderSounds)])
		end
		Flash.Level = FlashLevel(flAge)
		if Flash.Level > 0 and Play.LastView then
			local Light = DynamicLight(CN.LightningLight)
			if Light then
				Light.pos = Play.LastView.origin + Play.LastView.angles:Forward() * CN.LightningAhead + Vector(0, 0, CN.LightningHeight)
				Light.r, Light.g, Light.b = 185, 200, 255
				Light.brightness = CN.LightningBrightness * Flash.Level
				Light.decay = 0
				Light.size = CN.LightningSize
				Light.dietime = CurTime() + 0.2
			end
		elseif Flash.Thundered then
			Play.Flash = nil
		end
	end

	local function PlayView()
		local Shot = Play.Shots[Play.Index]
		local flTime = 0
		if Play.Stage == "shot" then
			flTime = Play.Clock
		elseif Play.Stage == "end" then
			flTime = ShotLength(Shot)
		end
		local vecPos, angView, flFov = EvaluateShot(Shot, flTime)
		if not vecPos then return Play.LastView end
		if (Shot.LookAt or Shot.LookAtActor) and Play.TrackTarget then
			local angLook = (Play.TrackTarget - vecPos):Angle()
			angLook.r = angView.r
			angView = angLook
		end
		Play.LastView = {origin = vecPos, angles = angView, fov = flFov, drawviewer = not Shot.HidePlayer}
		return Play.LastView
	end

	local function PlayBlack()
		if Play.Stage == "pre" then return 1 end
		local Shot = Play.Shots[Play.Index]
		local flFadeOut = Shot.FadeOut or CN.FadeOut
		if Play.Stage == "end" then return flFadeOut > 0 and 1 or 0 end
		if #Shot.Keys == 0 then return 1 end
		local flLength, flTime = Play.StageLength, Play.Clock
		local flFadeIn = Shot.FadeIn or CN.FadeIn
		local flBlack = 0
		if flFadeIn > 0 and flTime < flFadeIn then flBlack = 1 - flTime / flFadeIn end
		if flFadeOut > 0 and flTime > flLength - flFadeOut then flBlack = math.max(flBlack, (flTime - (flLength - flFadeOut)) / flFadeOut) end
		return Smooth(math.Clamp(flBlack, 0, 1))
	end

	local function RoundVector(vec)
		return Vector(math.Round(vec.x, 2), math.Round(vec.y, 2), math.Round(vec.z, 2))
	end

	local function CaptureKey(Shot)
		return {
			Pos = RoundVector(Free.Pos - ShotOrigin(Shot)),
			Ang = Angle(math.Round(Free.Ang.p, 3), math.Round(Free.Ang.y, 3), math.Round(Free.Ang.r, 3)),
			Fov = math.Round(Free.Fov, 2),
		}
	end

	local function JumpToKey(Shot, intKey)
		local Key = Shot and Shot.Keys[intKey]
		if not Key or not Free then return end
		Free.Pos = ShotOrigin(Shot) + Key.Pos
		Free.Ang = Angle(Key.Ang.p, Key.Ang.y, Key.Ang.r)
		Free.Fov = Key.Fov or DefaultFov
		Free.Vel = Vector(0, 0, 0)
	end

	local function NewShot(strName)
		Snapshot()
		local intAt = #Data.Shots == 0 and 1 or Current + 1
		table.insert(Data.Shots, intAt, {Name = strName or ("Shot " .. (#Data.Shots + 1)), Keys = {}})
		Current = intAt
		SelectedKey = 0
		Changed()
		UISound("page")
	end

	local function AddKey()
		local Shot = CurrentShot()
		if not Shot then return end
		Snapshot()
		SelectedKey = math.Clamp(SelectedKey, 0, #Shot.Keys) + 1
		table.insert(Shot.Keys, SelectedKey, CaptureKey(Shot))
		Changed(Shot)
		UISound("quill")
		if #Shot.Keys == 1 then
			Notice("Keyframe 1 added to " .. (Shot.Name or "this shot") .. ". Now fly to where the shot should end and left click again, then press P to preview.")
		else
			Notice(string.format("Keyframe %d added to %s (%d in this shot).", SelectedKey, Shot.Name or "this shot", #Shot.Keys))
		end
	end

	local function RetakeKey()
		local Shot = CurrentShot()
		if not Shot or not Shot.Keys[SelectedKey] then
			Notice("Select a keyframe first (Left / Right arrow).")
			return
		end
		Snapshot()
		Shot.Keys[SelectedKey] = CaptureKey(Shot)
		Changed(Shot)
		UISound("quill")
		Notice("Keyframe " .. SelectedKey .. " retaken.")
	end

	local function DeleteKey()
		local Shot = CurrentShot()
		if not Shot or not Shot.Keys[SelectedKey] then return end
		Snapshot()
		table.remove(Shot.Keys, SelectedKey)
		SelectedKey = math.min(SelectedKey, #Shot.Keys)
		if SelectedKey == 0 and #Shot.Keys > 0 then SelectedKey = 1 end
		Changed(Shot)
		UISound("knock")
	end

	local function SelectKey(intDelta)
		local Shot = CurrentShot()
		if not Shot or #Shot.Keys == 0 then return end
		SelectedKey = math.Clamp(SelectedKey + intDelta, 1, #Shot.Keys)
		JumpToKey(Shot, SelectedKey)
		UISound("tap")
	end

	local function SelectShot(intIndex)
		if #Data.Shots == 0 then return end
		Current = math.Clamp(intIndex, 1, #Data.Shots)
		local Shot = CurrentShot()
		SelectedKey = #Shot.Keys
		JumpToKey(Shot, SelectedKey)
		UISound("page")
	end

	local function DeleteShot(intIndex)
		if not Data.Shots[intIndex] then return end
		Snapshot()
		table.remove(Data.Shots, intIndex)
		if #Data.Shots == 0 then table.insert(Data.Shots, {Name = "Shot 1", Keys = {}}) end
		Current = math.Clamp(intIndex, 1, #Data.Shots)
		SelectedKey = #CurrentShot().Keys
		Changed()
		UISound("knock")
	end

	local function MoveCharacter()
		if not Free then return end
		net.Start("UD_CineTeleport")
		net.WriteVector(Free.Pos)
		net.SendToServer()
		UISound("tap")
	end

	local function LookupBinds()
		local function Bind(strBind, intFallback)
			local strKey = input.LookupBinding(strBind, true)
			local intCode = strKey and input.GetKeyCode(strKey)
			return (intCode and intCode > 0) and intCode or intFallback
		end
		Binds.Forward = Bind("+forward", KEY_W)
		Binds.Back = Bind("+back", KEY_S)
		Binds.Left = Bind("+moveleft", KEY_A)
		Binds.Right = Bind("+moveright", KEY_D)
		Binds.Up = Bind("+jump", KEY_SPACE)
		Binds.Down = Bind("+duck", KEY_LCONTROL)
		Binds.Fast = Bind("+speed", KEY_LSHIFT)
		Binds.Slow = Bind("+walk", KEY_LALT)
	end

	local function OpenEditor()
		EnsureLoaded()
		if Play then StopPlay() end
		if Free then return end
		local ply = LocalPlayer()
		local angStart = GAMEMODE.CameraAngle or ply:EyeAngles()
		Free = {
			Pos = GAMEMODE.CameraPosition and Vector(GAMEMODE.CameraPosition) or ply:EyePos(),
			Ang = Angle(angStart.p, angStart.y, 0),
			Fov = DefaultFov,
			Vel = Vector(0, 0, 0),
		}
		LookupBinds()
		if #Data.Shots == 0 then NewShot() end
		ClampSelection()
		SelectedKey = #CurrentShot().Keys
		SetSafe(true)
		UpdateFlags()
		SendPVS(true)
		print("[Cinematic] Editor open. The keys are listed on screen (H hides them). Shots save by themselves to data/" .. DataPath())
		print("  UD_Cine_Shot <field> <value>   change the selected shot: name, length, ease, fadein, fadeout, title, subtitle, caption, captionsub, hour, command, follow, lookat, hideplayer, keepactors, lookatactor, followactor")
		print("  UD_Cine_Actor <npc> [level] [count] [hold]   place an NPC where the camera aims. UD_Cine_Actor list | move <n> | hold <n> | remove <n> | clear | spawn | despawn")
		print("  UD_Cine_Event <seconds> <ability> [actor] [target]   make an actor use an ability or attack. Also say, wake and lightning. UD_Cine_Event list | remove <n> | clear")
		print("  UD_Cine_List, UD_Cine_Select <n>, UD_Cine_New [name], UD_Cine_Copy, UD_Cine_Delete [n], UD_Cine_MoveShot <to>, UD_Cine_Undo")
		print("  UD_Cine_Play [n | a-b | name], UD_Cine_Record [n | a-b | name], UD_Cine_Stop, UD_Cine_Clean [record]")
		Notice("Editor open. Fly with your movement keys, left click to drop a keyframe. Commands are in the console.")
	end

	local function CloseEditor()
		if Play and Play.FromEditor then
			Play.FromEditor = false
			StopPlay()
		elseif not Free then
			return
		end
		Free = nil
		SendActors({})
		SetSafe(false)
		UpdateFlags()
		SendPVS(true)
		Notice("Editor closed. Your shots are saved.")
	end

	local function InputBlocked()
		local ply = LocalPlayer()
		return gui.IsGameUIVisible() or gui.IsConsoleVisible() or (IsValid(ply) and ply:IsTyping()) or vgui.CursorVisible()
	end

	local function Pressed(intCode, boolBlocked)
		local boolDown = input.IsButtonDown(intCode)
		local boolWas = KeyState[intCode]
		KeyState[intCode] = boolDown
		return not boolBlocked and boolDown and not boolWas
	end

	local EditorActions = {
		{KEY_BACKSPACE, DeleteKey},
		{KEY_LEFT, function() SelectKey(-1) end},
		{KEY_RIGHT, function() SelectKey(1) end},
		{KEY_UP, function() SelectShot(Current - 1) end},
		{KEY_DOWN, function() SelectShot(Current + 1) end},
		{KEY_N, function() NewShot() end},
		{KEY_P, function() StartPlay({CurrentShot()}) end},
		{KEY_ENTER, function() StartPlay(AllShots()) end},
		{KEY_R, function()
			Free.Ang.r = 0
			Free.Fov = DefaultFov
		end},
		{KEY_G, MoveCharacter},
		{KEY_U, UndoLast},
		{KEY_F, function() boolShowPaths = not boolShowPaths end},
		{KEY_H, function() boolShowHelp = not boolShowHelp end},
		{KEY_X, CloseEditor},
	}

	local PreviewStopKeys = {KEY_P, KEY_ENTER, KEY_X, KEY_BACKSPACE}

	local function ThinkFree(flDelta)
		local boolBlocked = InputBlocked()
		if not Free.Primed then
			Free.Primed = true
			for _, Action in ipairs(EditorActions) do KeyState[Action[1]] = input.IsButtonDown(Action[1]) end
			return
		end
		for _, Action in ipairs(EditorActions) do
			if Pressed(Action[1], boolBlocked) then
				Action[2]()
				if not Free then return end
			end
		end
		local function Held(intCode) return not boolBlocked and input.IsButtonDown(intCode) end
		local angView = Free.Ang
		local vecWish = Vector(0, 0, 0)
		if Held(Binds.Forward) then vecWish = vecWish + angView:Forward() end
		if Held(Binds.Back) then vecWish = vecWish - angView:Forward() end
		if Held(Binds.Right) then vecWish = vecWish + angView:Right() end
		if Held(Binds.Left) then vecWish = vecWish - angView:Right() end
		if Held(Binds.Up) then vecWish = vecWish + Vector(0, 0, 1) end
		if Held(Binds.Down) then vecWish = vecWish - Vector(0, 0, 1) end
		if vecWish:LengthSqr() > 0 then vecWish:Normalize() end
		local flSpeed = CN.FlySpeed * (Held(Binds.Fast) and CN.FastScale or 1) * (Held(Binds.Slow) and CN.SlowScale or 1)
		Free.Vel = LerpVector(math.min(flDelta * CN.FlyAccel, 1), Free.Vel, vecWish * flSpeed)
		Free.Pos = Free.Pos + Free.Vel * flDelta
		if Held(KEY_Q) then angView.r = math.NormalizeAngle(angView.r - CN.RollSpeed * flDelta) end
		if Held(KEY_E) then angView.r = math.NormalizeAngle(angView.r + CN.RollSpeed * flDelta) end
		if Held(KEY_Z) then Free.Fov = math.Clamp(Free.Fov - CN.ZoomSpeed * flDelta, CN.MinFov, CN.MaxFov) end
		if Held(KEY_C) then Free.Fov = math.Clamp(Free.Fov + CN.ZoomSpeed * flDelta, CN.MinFov, CN.MaxFov) end
	end

	hook.Add("Think", "UD_Cinematic", function()
		if Free then ThinkFree(math.min(RealFrameTime(), 0.1)) end
		if Play then
			if Play.FromEditor then
				local boolBlocked = InputBlocked()
				for _, intCode in ipairs(PreviewStopKeys) do
					if Pressed(intCode, boolBlocked) then
						StopPlay()
						return
					end
				end
			end
			AdvancePlay(FrameTime())
			if Play then
				UpdatePlayState()
				UpdateLightning()
			end
		end
		SendPVS(false)
	end)

	hook.Add("CalcView", "UD_Cinematic", function(ply, vecOrigin, angView, flFov)
		if not Play and not Free then
			DefaultFov = flFov
			return
		end
		if Play then return PlayView() end
		return {origin = Free.Pos, angles = Free.Ang, fov = Free.Fov, drawviewer = true}
	end)

	hook.Add("CreateMove", "UD_Cinematic", function(cmd)
		if not Free and not (Play and Play.FromEditor) then return end
		cmd:ClearMovement()
		cmd:ClearButtons()
	end)

	hook.Add("InputMouseApply", "UD_Cinematic", function(cmd, x, y, angView)
		if not Free and not (Play and Play.FromEditor) then return end
		if Free and not vgui.CursorVisible() then
			local flScale = GetConVar("sensitivity"):GetFloat() * Free.Fov / math.max(DefaultFov, 1)
			Free.Ang.p = math.Clamp(Free.Ang.p + y * GetConVar("m_pitch"):GetFloat() * flScale, -89, 89)
			Free.Ang.y = math.NormalizeAngle(Free.Ang.y - x * GetConVar("m_yaw"):GetFloat() * flScale)
		end
		cmd:SetMouseX(0)
		cmd:SetMouseY(0)
		cmd:SetViewAngles(angView)
		return true
	end)

	local PassBinds = {messagemode = true, toggleconsole = true, cancelselect = true, jpeg = true, screenshot = true}

	hook.Add("PlayerBindPress", "UD_Cinematic", function(ply, strBind, boolPressed)
		if not Free and not (Play and Play.FromEditor) then return end
		local strLower = string.lower(string.Trim(strBind))
		if Free and boolPressed then
			if string.find(strLower, "+attack2", 1, true) then
				RetakeKey()
				return true
			end
			if string.find(strLower, "+attack", 1, true) then
				AddKey()
				return true
			end
			if string.find(strLower, "invprev", 1, true) then
				Free.Fov = math.Clamp(Free.Fov - CN.ZoomStep, CN.MinFov, CN.MaxFov)
				return true
			end
			if string.find(strLower, "invnext", 1, true) then
				Free.Fov = math.Clamp(Free.Fov + CN.ZoomStep, CN.MinFov, CN.MaxFov)
				return true
			end
		end
		if PassBinds[strLower] or string.find(strLower, "ud_cine", 1, true) or string.find(strLower, "ud_dev_cinematic", 1, true) then return end
		return true
	end)

	hook.Add("HUDShouldDraw", "UD_Cinematic", function(strName)
		if Free then
			if strName == "CHudChat" then return end
			return false
		end
		if Play or Clean then return false end
	end)

	hook.Add("PreDrawViewModel", "UD_Cinematic", function()
		if Play or Free then return true end
	end)

	hook.Add("PreDrawPlayerHands", "UD_Cinematic", function()
		if Play or Free then return true end
	end)

	local matColour = Material("pp/colour")

	hook.Add("RenderScreenspaceEffects", "UD_CinematicGrade", function()
		if not (Play or Free or Clean) or not ConVarGrade:GetBool() then return end
		render.UpdateScreenEffectTexture()
		matColour:SetTexture("$fbtexture", render.GetScreenEffectTexture())
		local Shot = Play and Play.Shots and Play.Shots[Play.Index]
		local flDarken = Shot and math.Clamp(Shot.Darken or 0, 0, 1) or 0
		for strKey, flValue in pairs(CN.Grade) do matColour:SetFloat(strKey, Lerp(flDarken, flValue, CN.NightGrade[strKey] or flValue)) end
		render.SetMaterial(matColour)
		render.DrawScreenQuad()
	end)

	local clrPath = Color(242, 208, 124, 255)
	local clrPathDim = Color(242, 208, 124, 60)
	local clrKey = Color(238, 224, 190, 210)
	local clrSelected = Color(130, 230, 120, 255)

	local function DrawCameraMarker(vecPos, angView, flFov, clrMarker)
		local vecForward, vecRight, vecUp = angView:Forward(), angView:Right(), angView:Up()
		local flDepth = CN.MarkerSize
		local flHalfWidth = math.tan(math.rad(math.Clamp(flFov, 10, 120) / 2)) * flDepth
		local flHalfHeight = flHalfWidth * ScrH() / ScrW()
		local vecCenter = vecPos + vecForward * flDepth
		local tblCorners = {
			vecCenter + vecRight * flHalfWidth + vecUp * flHalfHeight,
			vecCenter - vecRight * flHalfWidth + vecUp * flHalfHeight,
			vecCenter - vecRight * flHalfWidth - vecUp * flHalfHeight,
			vecCenter + vecRight * flHalfWidth - vecUp * flHalfHeight,
		}
		for i = 1, 4 do
			render.DrawLine(vecPos, tblCorners[i], clrMarker, false)
			render.DrawLine(tblCorners[i], tblCorners[i % 4 + 1], clrMarker, false)
		end
		render.DrawLine(vecCenter + vecUp * flHalfHeight, vecCenter + vecUp * flHalfHeight * 1.7, clrMarker, false)
	end

	local function DrawShotPath(Shot, boolCurrent)
		local intKeys = #Shot.Keys
		if intKeys == 0 then return end
		if intKeys > 1 then
			local intSteps = (intKeys - 1) * CN.PathSteps
			local flLength = ShotLength(Shot)
			local clrLine = boolCurrent and clrPath or clrPathDim
			local vecPrevious = EvaluateShot(Shot, 0)
			for i = 1, intSteps do
				local vecNext = EvaluateShot(Shot, flLength * i / intSteps)
				render.DrawLine(vecPrevious, vecNext, clrLine, false)
				vecPrevious = vecNext
			end
		end
		local vecBase = ShotOrigin(Shot)
		for intKey, Key in ipairs(Shot.Keys) do
			local vecPos = vecBase + Key.Pos
			if vecPos:DistToSqr(Free.Pos) > 2500 then
				DrawCameraMarker(vecPos, Key.Ang, Key.Fov or DefaultFov, boolCurrent and (intKey == SelectedKey and clrSelected or clrKey) or clrPathDim)
			end
		end
	end

	local clrActor = Color(225, 95, 80, 255)
	local clrActorKept = Color(225, 150, 80, 200)

	local function DrawRing(vecCenter, flRadius, clrRing)
		local vecPrevious = vecCenter + Vector(flRadius, 0, 0)
		for i = 1, 16 do
			local flAngle = math.rad(i * 22.5)
			local vecNext = vecCenter + Vector(math.cos(flAngle) * flRadius, math.sin(flAngle) * flRadius, 0)
			render.DrawLine(vecPrevious, vecNext, clrRing, false)
			vecPrevious = vecNext
		end
	end

	local function DrawActors(Shot)
		local tblActors, Source = ActorList(Shot)
		local clrMarker = Source == Shot and clrActor or clrActorKept
		for _, Actor in ipairs(tblActors) do
			for intCopy, vecPos in ipairs(ActorCopyPositions(Actor)) do
				DrawRing(vecPos + Vector(0, 0, 2), intCopy == 1 and CN.ActorMarker or CN.ActorMarker * 0.6, clrMarker)
			end
			local vecPos = Actor.Pos
			render.DrawLine(vecPos, vecPos + Vector(0, 0, 72), clrMarker, false)
			local vecChest = vecPos + Vector(0, 0, 40)
			render.DrawLine(vecChest, vecChest + Angle(0, Actor.Yaw or 0, 0):Forward() * CN.ActorMarker * 2, clrMarker, false)
		end
	end

	hook.Add("PostDrawTranslucentRenderables", "UD_CinematicPaths", function(boolDepth, boolSkybox)
		if boolDepth or boolSkybox or not Free or not boolShowPaths then return end
		for intShot, Shot in ipairs(Data.Shots) do
			if intShot ~= Current then DrawShotPath(Shot, false) end
		end
		local Shot = CurrentShot()
		if Shot then
			DrawShotPath(Shot, true)
			DrawActors(Shot)
		end
	end)

	local function CreateFonts()
		local intHeight = ScrH()
		surface.CreateFont("UD_CineTitle", {font = "Palatino Linotype", size = math.max(math.Round(intHeight * 0.085), 24), weight = 700, antialias = true, extended = true})
		surface.CreateFont("UD_CineSubtitle", {font = "Georgia", size = math.max(math.Round(intHeight * 0.03), 14), weight = 400, italic = true, antialias = true, extended = true})
		surface.CreateFont("UD_CineCaption", {font = "Palatino Linotype", size = math.max(math.Round(intHeight * 0.038), 16), weight = 700, antialias = true, extended = true})
		surface.CreateFont("UD_CineCaptionSub", {font = "Georgia", size = math.max(math.Round(intHeight * 0.022), 12), weight = 400, italic = true, antialias = true, extended = true})
		surface.CreateFont("UD_CineSay", {font = "Georgia", size = math.max(math.Round(intHeight * 0.03), 14), weight = 500, antialias = true, extended = true})
		surface.CreateFont("UD_CineSpeaker", {font = "Palatino Linotype", size = math.max(math.Round(intHeight * 0.02), 12), weight = 700, antialias = true, extended = true})
	end
	CreateFonts()
	hook.Add("OnScreenSizeChanged", "UD_CinematicFonts", CreateFonts)

	local function PictureRect()
		local intWidth, intHeight = ScrW(), ScrH()
		local flAspect = ConVarAspect:GetFloat()
		if flAspect <= 0 or intWidth / intHeight >= flAspect then return 0, 0, intWidth, intHeight end
		local intBar = math.floor((intHeight - math.Round(intWidth / flAspect)) / 2)
		return 0, intBar, intWidth, intHeight - intBar * 2
	end

	local function DrawBars(intY, intPictureHeight, intAlpha)
		if intY <= 0 then return end
		surface.SetDrawColor(0, 0, 0, intAlpha)
		surface.DrawRect(0, 0, ScrW(), intY)
		surface.DrawRect(0, intY + intPictureHeight, ScrW(), ScrH() - intY - intPictureHeight)
	end

	local function DrawVignette(x, y, w, h)
		local intSteps = 20
		local intSide, intTop = math.floor(w * 0.2), math.floor(h * 0.22)
		for i = 0, intSteps - 1 do
			local flShade = 1 - (i + 0.5) / intSteps
			surface.SetDrawColor(0, 0, 0, CN.VignetteAlpha * flShade * flShade)
			local intX1, intX2 = math.floor(intSide * i / intSteps), math.floor(intSide * (i + 1) / intSteps)
			local intY1, intY2 = math.floor(intTop * i / intSteps), math.floor(intTop * (i + 1) / intSteps)
			surface.DrawRect(x + intX1, y, intX2 - intX1, h)
			surface.DrawRect(x + w - intX2, y, intX2 - intX1, h)
			surface.DrawRect(x, y + intY1, w, intY2 - intY1)
			surface.DrawRect(x, y + h - intY2, w, intY2 - intY1)
		end
	end

	local function MarkupColor(strTag, clrText)
		if strTag == "/" then return clrText end
		local tblRarity = GAMEMODE.Rarities and GAMEMODE.Rarities[strTag]
		if tblRarity then return tblRarity.Color end
		if strTag == "gold" then return CN.HighlightColor end
		local strHex = string.match(strTag, "^#(%x%x%x%x%x%x)$")
		if strHex then return Color(tonumber(string.sub(strHex, 1, 2), 16), tonumber(string.sub(strHex, 3, 4), 16), tonumber(string.sub(strHex, 5, 6), 16)) end
	end

	local function DrawSpaced(strText, strFont, flX, flY, clrText, flAlpha, flSpacing, boolLeft)
		surface.SetFont(strFont)
		local _, intHeight = surface.GetTextSize("Ag")
		local tblChars, tblWidths, tblColors, flTotal = {}, {}, {}, 0
		local clrNow = clrText
		local function AddChar(strChar)
			tblChars[#tblChars + 1] = strChar
			tblWidths[#tblWidths + 1] = surface.GetTextSize(strChar)
			tblColors[#tblColors + 1] = clrNow
			flTotal = flTotal + tblWidths[#tblWidths]
		end
		local intPos = 1
		while intPos <= #strText do
			local intOpen, intClose, strTag = string.find(strText, "^{([^{}]*)}", intPos)
			local clrTag = intOpen and MarkupColor(strTag, clrText)
			if clrTag then
				clrNow = clrTag
				intPos = intClose + 1
			else
				local intNext = string.find(strText, "{", intPos + 1, true) or (#strText + 1)
				local strRun = string.sub(strText, intPos, intNext - 1)
				if utf8.len(strRun) then
					for _, intCode in utf8.codes(strRun) do AddChar(utf8.char(intCode)) end
				else
					AddChar(strRun)
				end
				intPos = intNext
			end
		end
		flTotal = flTotal + flSpacing * math.max(#tblChars - 1, 0)
		if flAlpha <= 0 then return flTotal, intHeight end
		local flStart = boolLeft and flX or (flX - flTotal / 2)
		local intShadow = math.max(math.Round(intHeight / 26), 1)
		for intPass = 1, 2 do
			local flCursor = flStart
			local intOffset = intPass == 1 and intShadow or 0
			if intPass == 1 then surface.SetTextColor(0, 0, 0, 170 * flAlpha) end
			for i, strChar in ipairs(tblChars) do
				if intPass == 2 then surface.SetTextColor(tblColors[i].r, tblColors[i].g, tblColors[i].b, 255 * flAlpha) end
				surface.SetTextPos(math.Round(flCursor + intOffset), math.Round(flY + intOffset))
				surface.DrawText(strChar)
				flCursor = flCursor + tblWidths[i] + flSpacing
			end
		end
		return flTotal, intHeight
	end

	local function DrawOrnament(flX, flY, flWidth, flAlpha)
		if flAlpha <= 0 or flWidth <= 0 then return end
		local clrLine = CN.LineColor
		local intThick = math.max(math.Round(ScrH() / 720), 1)
		local flDiamond = math.max(ScrH() / 200, 3)
		local flGap = flDiamond * 2.2
		surface.SetDrawColor(clrLine.r, clrLine.g, clrLine.b, 220 * flAlpha)
		local flHalf = flWidth / 2
		if flHalf > flGap then
			surface.DrawRect(flX - flHalf, flY, flHalf - flGap, intThick)
			surface.DrawRect(flX + flGap, flY, flHalf - flGap, intThick)
		end
		draw.NoTexture()
		local flMid = flY + intThick / 2
		surface.DrawPoly({{x = flX, y = flMid - flDiamond}, {x = flX + flDiamond, y = flMid}, {x = flX, y = flMid + flDiamond}, {x = flX - flDiamond, y = flMid}})
	end

	local function TextAlpha(Shot, flTime, flDelay)
		local flLength = ShotLength(Shot)
		local flFade = math.max(math.min(CN.TextFade, flLength / 4), 0.05)
		local flIn = (flTime - CN.TextInset - flDelay) / flFade
		local flOut = (flLength - CN.TextInset - flTime) / flFade
		return Smooth(math.Clamp(math.min(flIn, flOut), 0, 1))
	end

	local function SubtitleLines(strText)
		return string.Explode("\n", (string.gsub(strText, "\\n", "\n")))
	end

	local function DrawShotText(Shot, flTime, x, y, w, h)
		local tblLines = Shot.Subtitle and SubtitleLines(Shot.Subtitle) or {}
		surface.SetFont("UD_CineSubtitle")
		local _, intSubHeight = surface.GetTextSize("Ag")
		local flStep = intSubHeight * CN.CardLineSpacing
		if Shot.Title then
			surface.SetFont("UD_CineTitle")
			local _, intTitleHeight = surface.GetTextSize("Ag")
			local flTop = y + h * 0.5 - intTitleHeight / 2 - (Shot.Subtitle and h * 0.045 or 0) - flStep * math.max(#tblLines - 1, 0) / 2
			local flTitleWidth = DrawSpaced(Shot.Title, "UD_CineTitle", x + w / 2, flTop, CN.TitleColor, TextAlpha(Shot, flTime, 0), intTitleHeight * 0.08)
			local flLineY = flTop + intTitleHeight + h * 0.012
			local flLineAlpha = TextAlpha(Shot, flTime, 0.25)
			DrawOrnament(x + w / 2, flLineY, math.min(flTitleWidth * 0.75, w * 0.5) * flLineAlpha, flLineAlpha)
			for intLine, strLine in ipairs(tblLines) do
				DrawSpaced(strLine, "UD_CineSubtitle", x + w / 2, flLineY + h * 0.03 + flStep * (intLine - 1), CN.TextColor, TextAlpha(Shot, flTime, 0.5 + CN.CardLineDelay * (intLine - 1)), 2)
			end
		elseif Shot.Subtitle then
			local flTop = y + h * 0.5 - (intSubHeight + flStep * (#tblLines - 1)) / 2
			for intLine, strLine in ipairs(tblLines) do
				DrawSpaced(strLine, "UD_CineSubtitle", x + w / 2, flTop + flStep * (intLine - 1), CN.TextColor, TextAlpha(Shot, flTime, CN.CardLineDelay * (intLine - 1)), 2)
			end
		end
		if Shot.Caption then
			surface.SetFont("UD_CineCaption")
			local _, intCaptionHeight = surface.GetTextSize("Ag")
			surface.SetFont("UD_CineCaptionSub")
			local _, intSubHeight = surface.GetTextSize("Ag")
			local flGap = math.max(ScrH() / 140, 4)
			local flBlock = intCaptionHeight + (Shot.CaptionSub and flGap * 2 + intSubHeight or flGap)
			local flAlpha = TextAlpha(Shot, flTime, 0.15)
			local flX = x + w * 0.065 - (1 - flAlpha) * h * 0.03
			local flY = y + h * 0.9 - flBlock
			local flCaptionWidth = DrawSpaced(Shot.Caption, "UD_CineCaption", flX, flY, CN.TitleColor, flAlpha, intCaptionHeight * 0.06, true)
			local clrLine = CN.LineColor
			surface.SetDrawColor(clrLine.r, clrLine.g, clrLine.b, 220 * flAlpha)
			surface.DrawRect(flX, flY + intCaptionHeight + flGap * 0.5, flCaptionWidth * flAlpha, math.max(math.Round(ScrH() / 720), 1))
			if Shot.CaptionSub then
				DrawSpaced(Shot.CaptionSub, "UD_CineCaptionSub", flX, flY + intCaptionHeight + flGap * 1.5, CN.TextColor, TextAlpha(Shot, flTime, 0.45), 1, true)
			end
		end
	end

	local function WrapText(strText, strFont, flWidth)
		surface.SetFont(strFont)
		local tblLines, strLine = {}, ""
		for strWord in string.gmatch(strText, "%S+") do
			local strTry = strLine == "" and strWord or (strLine .. " " .. strWord)
			if strLine ~= "" and surface.GetTextSize(strTry) > flWidth then
				tblLines[#tblLines + 1] = strLine
				strLine = strWord
			else
				strLine = strTry
			end
		end
		if strLine ~= "" then tblLines[#tblLines + 1] = strLine end
		return tblLines
	end

	local function DrawLines(x, y, w, h)
		if not Play.Lines then return end
		surface.SetFont("UD_CineSay")
		local _, intLineHeight = surface.GetTextSize("Ag")
		surface.SetFont("UD_CineSpeaker")
		local _, intSpeakerHeight = surface.GetTextSize("Ag")
		local flBottom = y + h * CN.SayBottom
		for i = #Play.Lines, 1, -1 do
			local Line = Play.Lines[i]
			local flAge = Play.Time - Line.Start
			if flAge > Line.Length then
				table.remove(Play.Lines, i)
			else
				local flAlpha = Smooth(math.Clamp(math.min(flAge, Line.Length - flAge) / CN.SayFade, 0, 1))
				Line.Wrapped = Line.Wrapped or WrapText(Line.Text, "UD_CineSay", w * CN.SayWidth)
				for j = #Line.Wrapped, 1, -1 do
					flBottom = flBottom - intLineHeight
					DrawSpaced(Line.Wrapped[j], "UD_CineSay", x + w / 2, flBottom, CN.TextColor, flAlpha, 0)
				end
				if Line.Speaker then
					flBottom = flBottom - intSpeakerHeight - 2
					DrawSpaced(string.upper(Line.Speaker), "UD_CineSpeaker", x + w / 2, flBottom, CN.TitleColor, flAlpha, intSpeakerHeight * 0.12)
				end
				flBottom = flBottom - intLineHeight * 0.6
			end
		end
	end

	local function DrawFrame()
		local x, y, w, h = PictureRect()
		if ConVarGrade:GetBool() then DrawVignette(x, y, w, h) end
		if Play then
			if Play.Flash and (Play.Flash.Level or 0) > 0 then
				surface.SetDrawColor(200, 212, 255, CN.LightningOverlay * Play.Flash.Level)
				surface.DrawRect(x, y, w, h)
			end
			local flBlack = PlayBlack()
			if flBlack > 0 then
				surface.SetDrawColor(0, 0, 0, 255 * flBlack)
				surface.DrawRect(0, 0, ScrW(), ScrH())
			end
		end
		DrawBars(y, h, 255)
		if Play and Play.Stage == "shot" then DrawShotText(Play.Shots[Play.Index], Play.Clock, x, y, w, h) end
		if Play then DrawLines(x, y, w, h) end
	end

	local HelpLines = {
		{"Mouse", "Look"},
		{"Move keys", "Fly"},
		{"Jump / Crouch", "Up / down"},
		{"Sprint / Walk", "Fast / slow"},
		{"Wheel, Z / C", "Zoom"},
		{"Q / E", "Roll"},
		{"R", "Reset roll and zoom"},
		{"Left click", "Add keyframe"},
		{"Right click", "Retake selected keyframe"},
		{"Backspace", "Delete selected keyframe"},
		{"Left / Right", "Select keyframe"},
		{"Up / Down", "Select shot"},
		{"N", "New shot"},
		{"P", "Preview shot"},
		{"Enter", "Play every shot"},
		{"G", "Move your character here"},
		{"U", "Undo"},
		{"F", "Show or hide paths"},
		{"H", "Hide this help"},
		{"X", "Close the editor"},
	}

	local function DrawPanel(x, y, w, h)
		if Theme and Theme.DrawParchment then
			Theme.DrawParchment(x, y, w, h)
		else
			surface.SetDrawColor(238, 224, 190, 235)
			surface.DrawRect(x, y, w, h)
		end
	end

	local function ShotSummary(Shot)
		local tblParts = {}
		if Shot.Follow then tblParts[#tblParts + 1] = "follows you" end
		if Shot.FollowActor then tblParts[#tblParts + 1] = "follows actor #" .. Shot.FollowActor end
		if Shot.LookAt then tblParts[#tblParts + 1] = "looks at you" end
		if Shot.LookAtActor then tblParts[#tblParts + 1] = "looks at actor #" .. Shot.LookAtActor end
		if Shot.HidePlayer then tblParts[#tblParts + 1] = "you are hidden" end
		if Shot.Hour then tblParts[#tblParts + 1] = "hour " .. Shot.Hour end
		if Shot.Darken then tblParts[#tblParts + 1] = "darkened " .. Shot.Darken end
		if Shot.Command then tblParts[#tblParts + 1] = "runs " .. Shot.Command end
		if Shot.Title then tblParts[#tblParts + 1] = "title \"" .. Shot.Title .. "\"" end
		if Shot.Subtitle then tblParts[#tblParts + 1] = "subtitle \"" .. Shot.Subtitle .. "\"" end
		if Shot.Caption then tblParts[#tblParts + 1] = "caption \"" .. Shot.Caption .. "\"" end
		if Shot.CaptionSub then tblParts[#tblParts + 1] = "captionsub \"" .. Shot.CaptionSub .. "\"" end
		if Shot.KeepActors then
			tblParts[#tblParts + 1] = "keeps actors"
		elseif Shot.Actors and #Shot.Actors > 0 then
			tblParts[#tblParts + 1] = #Shot.Actors .. (#Shot.Actors == 1 and " actor" or " actors")
		end
		if Shot.Events and #Shot.Events > 0 then tblParts[#tblParts + 1] = #Shot.Events .. (#Shot.Events == 1 and " event" or " events") end
		return table.concat(tblParts, ", ")
	end

	local function ActorLine(intIndex, Actor)
		local strLevel = Actor.Level and ("level " .. Actor.Level) or "map level"
		local strCount = (Actor.Count or 1) > 1 and (" x" .. Actor.Count) or ""
		return string.format("#%d %s (%s)%s%s", intIndex, ActorName(Actor), strLevel, strCount, Actor.Hold and ", held" or "")
	end

	local function ActorRef(intActor, tblActors)
		local Actor = tblActors[intActor]
		return "#" .. intActor .. " " .. (Actor and ActorName(Actor) or "(missing)")
	end

	local function Shorten(strText, intMax)
		if (utf8.len(strText) or #strText) <= intMax then return strText end
		local intCut = utf8.offset(strText, intMax - 2)
		return (intCut and string.sub(strText, 1, intCut - 1) or string.sub(strText, 1, intMax - 3)) .. "..."
	end

	local function EventLine(intIndex, Event, tblActors)
		local strType = Event.Ability or "?"
		local strWhat
		if strType == "lightning" then
			strWhat = string.format("lightning, thunder %.1f s later", Event.Delay or CN.ThunderDelay)
		elseif strType == "say" then
			strWhat = string.format("%s says \"%s\"%s", (Event.Actor or 0) > 0 and ActorRef(Event.Actor, tblActors) or "narrator", Shorten(Event.Text or "", 48), Event.Sound and (" with " .. string.GetFileFromFilename(Event.Sound)) or "")
		elseif strType == "wake" then
			strWhat = "wake " .. ((Event.Actor or 0) > 0 and ActorRef(Event.Actor, tblActors) or "every actor") .. ((Event.Target or 0) > 0 and (", attacking " .. ActorRef(Event.Target, tblActors)) or "")
		elseif strType == "fish" then
			strWhat = ActorRef(Event.Actor or 1, tblActors) .. " casts a fishing line, gets a bite and reels in"
		else
			strWhat = string.format("%s: %s on %s", ActorRef(Event.Actor or 1, tblActors), strType, (Event.Target or 0) > 0 and ActorRef(Event.Target, tblActors) or "nearest foe")
		end
		return string.format("%d. at %.1f s %s", intIndex, Event.Time or 0, strWhat)
	end

	local function ShotProblems(Shot)
		local tblProblems = {}
		local tblActors, Source = ActorList(Shot)
		if Shot.KeepActors and not Source then tblProblems[#tblProblems + 1] = "keepactors is on, but no earlier shot has its own actors." end
		if Shot.LookAtActor and not tblActors[Shot.LookAtActor] then tblProblems[#tblProblems + 1] = string.format("lookatactor uses actor #%d, which this shot does not have.", Shot.LookAtActor) end
		if Shot.FollowActor and not tblActors[Shot.FollowActor] then tblProblems[#tblProblems + 1] = string.format("followactor uses actor #%d, which this shot does not have.", Shot.FollowActor) end
		for intIndex, Event in ipairs(Shot.Events or {}) do
			if (Event.Time or 0) > ShotLength(Shot) then tblProblems[#tblProblems + 1] = string.format("Event %d at %.1f s is after the shot ends (%.1f s) and never happens.", intIndex, Event.Time, ShotLength(Shot)) end
			if Event.Ability ~= "lightning" then
				local intActor = Event.Actor or 1
				if intActor > 0 and not tblActors[intActor] then tblProblems[#tblProblems + 1] = string.format("Event %d uses actor #%d, which this shot does not have.", intIndex, intActor) end
				if (Event.Target or 0) > 0 and not tblActors[Event.Target] then tblProblems[#tblProblems + 1] = string.format("Event %d targets actor #%d, which this shot does not have.", intIndex, Event.Target) end
			end
		end
		return tblProblems
	end

	local function DrawEditor()
		local x, y, w, h = PictureRect()
		DrawBars(y, h, 165)
		local clrLine = CN.LineColor
		surface.SetDrawColor(clrLine.r, clrLine.g, clrLine.b, 45)
		for i = 1, 2 do
			surface.DrawLine(x + w * i / 3, y, x + w * i / 3, y + h)
			surface.DrawLine(x, y + h * i / 3, x + w, y + h * i / 3)
		end
		surface.SetDrawColor(255, 255, 255, 140)
		surface.DrawRect(ScrW() / 2 - 1, ScrH() / 2 - 1, 2, 2)

		local Shot = CurrentShot()
		if not Shot then return end

		if boolShowPaths then
			local vecBase = ShotOrigin(Shot)
			surface.SetFont("UD_ThemeLabel")
			for intKey, Key in ipairs(Shot.Keys) do
				local vecPos = vecBase + Key.Pos
				if vecPos:DistToSqr(Free.Pos) > 2500 then
					local tblScreen = vecPos:ToScreen()
					if tblScreen.visible then
						surface.SetTextColor(intKey == SelectedKey and clrSelected or clrPath)
						surface.SetTextPos(tblScreen.x + 6, tblScreen.y - 18)
						surface.DrawText(tostring(intKey))
					end
				end
			end
			local tblActors, Source = ActorList(Shot)
			surface.SetTextColor(Source == Shot and clrActor or clrActorKept)
			for intActor, Actor in ipairs(tblActors) do
				local tblScreen = (Actor.Pos + Vector(0, 0, CN.ActorLabelHeight)):ToScreen()
				if tblScreen.visible then
					local strLabel = ActorLine(intActor, Actor)
					local intLabelWidth = surface.GetTextSize(strLabel)
					surface.SetTextPos(tblScreen.x - intLabelWidth / 2, tblScreen.y)
					surface.DrawText(strLabel)
				end
			end
		end

		local tblLines = {
			{"UD_ThemeTitle", string.format("Shot %d of %d: %s", Current, #Data.Shots, Shot.Name or "?"), Theme and Theme.Ink or color_black},
			{"UD_ThemeBody", string.format("%d keyframes, %s selected    %.1f s    ease %.2f    fade %.1f / %.1f", #Shot.Keys, SelectedKey > 0 and ("#" .. SelectedKey) or "none", ShotLength(Shot), Shot.Ease or CN.Ease, Shot.FadeIn or CN.FadeIn, Shot.FadeOut or CN.FadeOut), Theme and Theme.InkSoft or color_black},
			{"UD_ThemeBody", string.format("Camera: FOV %d    roll %d", math.Round(Free.Fov), math.Round(Free.Ang.r)), Theme and Theme.InkSoft or color_black},
		}
		local strSummary = ShotSummary(Shot)
		if strSummary ~= "" then tblLines[#tblLines + 1] = {"UD_ThemeBody", strSummary, Theme and Theme.InkGreen or color_black} end
		local tblActors, Source = ActorList(Shot)
		if Source and Source ~= Shot and #tblActors > 0 then
			tblLines[#tblLines + 1] = {"UD_ThemeBody", "Actors kept from " .. (Source.Name or "an earlier shot") .. ":", Theme and Theme.InkSoft or color_black}
		end
		for intActor, Actor in ipairs(tblActors) do
			if intActor > CN.EditorListLimit then
				tblLines[#tblLines + 1] = {"UD_ThemeBody", string.format("  and %d more actors (UD_Cine_Actor list)", #tblActors - CN.EditorListLimit), Theme and Theme.InkSoft or color_black}
				break
			end
			tblLines[#tblLines + 1] = {"UD_ThemeBody", "  " .. ActorLine(intActor, Actor), Theme and Theme.InkSoft or color_black}
		end
		for intEvent, Event in ipairs(Shot.Events or {}) do
			if intEvent > CN.EditorListLimit then
				tblLines[#tblLines + 1] = {"UD_ThemeBody", string.format("  and %d more events (UD_Cine_Event list)", #Shot.Events - CN.EditorListLimit), Theme and Theme.InkSoft or color_black}
				break
			end
			tblLines[#tblLines + 1] = {"UD_ThemeBody", "  Event " .. EventLine(intEvent, Event, tblActors), Theme and Theme.InkSoft or color_black}
		end
		for _, strProblem in ipairs(ShotProblems(Shot)) do
			tblLines[#tblLines + 1] = {"UD_ThemeBody", strProblem, Theme and Theme.InkRed or color_black}
		end
		if #Shot.Keys == 0 then
			tblLines[#tblLines + 1] = {"UD_ThemeBody", "No keyframes yet. Fly to where this shot starts and left click.", Theme and Theme.InkRed or color_black}
			tblLines[#tblLines + 1] = {"UD_ThemeBody", "Then fly to where it ends and left click again. P previews it.", Theme and Theme.InkRed or color_black}
		elseif #Shot.Keys == 1 then
			tblLines[#tblLines + 1] = {"UD_ThemeBody", "One keyframe: the camera holds still. Left click somewhere else to make it move.", Theme and Theme.InkRed or color_black}
		end
		local intWidth, intHeight = 0, 16
		for _, Line in ipairs(tblLines) do
			surface.SetFont(Line[1])
			local intLineWidth, intLineHeight = surface.GetTextSize(Line[2])
			intWidth = math.max(intWidth, intLineWidth)
			Line.Height = intLineHeight + 2
			intHeight = intHeight + Line.Height
		end
		local intBoxX, intBoxY = 16, 16
		DrawPanel(intBoxX, intBoxY, intWidth + 32, intHeight)
		local intCursor = intBoxY + 8
		for _, Line in ipairs(tblLines) do
			surface.SetFont(Line[1])
			surface.SetTextColor(Line[3])
			surface.SetTextPos(intBoxX + 16, intCursor)
			surface.DrawText(Line[2])
			intCursor = intCursor + Line.Height
		end

		if not boolShowHelp then return end
		surface.SetFont("UD_ThemeLabel")
		local intKeyWidth, intRowHeight = 0, 0
		for _, Line in ipairs(HelpLines) do
			local intLineWidth, intLineHeight = surface.GetTextSize(Line[1])
			intKeyWidth = math.max(intKeyWidth, intLineWidth)
			intRowHeight = math.max(intRowHeight, intLineHeight)
		end
		surface.SetFont("UD_ThemeBody")
		local intTextWidth = 0
		for _, Line in ipairs(HelpLines) do intTextWidth = math.max(intTextWidth, (surface.GetTextSize(Line[2]))) end
		local intHelpWidth = intKeyWidth + intTextWidth + 48
		local intHelpHeight = #HelpLines * (intRowHeight + 2) + 20
		local intHelpX, intHelpY = ScrW() - intHelpWidth - 16, math.max(16, ScrH() / 2 - intHelpHeight / 2)
		DrawPanel(intHelpX, intHelpY, intHelpWidth, intHelpHeight)
		for i, Line in ipairs(HelpLines) do
			local intRowY = intHelpY + 10 + (i - 1) * (intRowHeight + 2)
			surface.SetFont("UD_ThemeLabel")
			surface.SetTextColor(Theme and Theme.Ink or color_black)
			surface.SetTextPos(intHelpX + 16, intRowY)
			surface.DrawText(Line[1])
			surface.SetFont("UD_ThemeBody")
			surface.SetTextColor(Theme and Theme.InkSoft or color_black)
			surface.SetTextPos(intHelpX + 32 + intKeyWidth, intRowY)
			surface.DrawText(Line[2])
		end
	end

	hook.Add("DrawOverlay", "UD_Cinematic", function()
		local boolMenu = gui.IsGameUIVisible() or gui.IsConsoleVisible()
		if (Play or Clean) and (Recorder or not boolMenu) then DrawFrame() end
		if Free and not boolMenu then DrawEditor() end
		if Recorder and FrameTime() > 0 then
			Recorder.Writer:AddFrame(FrameTime(), true)
			Recorder.Frames = Recorder.Frames + 1
		end
	end)

	local function ShotsFromArgs(tblArgs)
		EnsureLoaded()
		local strArg = tblArgs[1]
		if not strArg or strArg == "" then return AllShots() end
		local intFrom, intTo = string.match(strArg, "^(%d+)%-(%d+)$")
		if intFrom then
			local tblShots = {}
			for i = math.max(tonumber(intFrom), 1), math.min(tonumber(intTo), #Data.Shots) do tblShots[#tblShots + 1] = Data.Shots[i] end
			return tblShots
		end
		local intIndex = tonumber(strArg)
		if intIndex then return {Data.Shots[intIndex]} end
		local strName = string.lower(table.concat(tblArgs, " "))
		for _, Shot in ipairs(Data.Shots) do
			if string.lower(Shot.Name or "") == strName then return {Shot} end
		end
		return {}
	end

	local ShotFields = {
		name = {Kind = "text", Key = "Name", Help = "label shown in the editor and the list"},
		length = {Kind = "number", Key = "Length", Min = 0.1, Max = 600, Help = "seconds the shot lasts"},
		ease = {Kind = "number", Key = "Ease", Min = 0, Max = 1, Help = "0 steady speed, 1 slow start and stop"},
		fadein = {Kind = "number", Key = "FadeIn", Min = 0, Max = 10, Help = "seconds of fade from black, 0 is a hard cut"},
		fadeout = {Kind = "number", Key = "FadeOut", Min = 0, Max = 10, Help = "seconds of fade to black, 0 is a hard cut"},
		title = {Kind = "text", Key = "Title", Help = "large centred title"},
		subtitle = {Kind = "text", Key = "Subtitle", Help = "line under the title"},
		caption = {Kind = "text", Key = "Caption", Help = "place name in the lower left"},
		captionsub = {Kind = "text", Key = "CaptionSub", Help = "small line under the caption"},
		hour = {Kind = "number", Key = "Hour", Min = 0, Max = 23.99, Help = "time of day set before the shot"},
		darken = {Kind = "number", Key = "Darken", Min = 0, Max = 1, Help = "0 to 1, shifts the colour grade towards a dark blue night look"},
		command = {Kind = "text", Key = "Command", Help = "console command run before the shot"},
		follow = {Kind = "bool", Key = "Follow", Help = "camera path moves with your character"},
		lookat = {Kind = "bool", Key = "LookAt", Help = "camera always aims at your character"},
		hideplayer = {Kind = "bool", Key = "HidePlayer", Help = "hide your character during the shot"},
		lookatactor = {Kind = "actor", Key = "LookAtActor", Help = "camera always aims at this actor number"},
		followactor = {Kind = "actor", Key = "FollowActor", Help = "camera path moves with this actor number"},
		keepactors = {Kind = "bool", Key = "KeepActors", Help = "keep the actors of the shot before instead of spawning new ones"},
	}

	local ExclusiveFields = {Follow = "FollowActor", FollowActor = "Follow", LookAt = "LookAtActor", LookAtActor = "LookAt"}

	local function FollowAnchor(Shot)
		if Shot.FollowActor then
			local Actor = (ActorList(Shot))[Shot.FollowActor]
			return Actor and Actor.Pos or vector_origin
		end
		if Shot.Follow then return LocalPlayer():GetPos() end
		return vector_origin
	end

	local function SetShotValue(Shot, strKey, Value)
		local vecOld = FollowAnchor(Shot)
		Shot[strKey] = Value
		if Value ~= nil and ExclusiveFields[strKey] then Shot[ExclusiveFields[strKey]] = nil end
		local vecNew = FollowAnchor(Shot)
		if vecOld ~= vecNew then
			for _, Key in ipairs(Shot.Keys) do Key.Pos = Key.Pos + vecOld - vecNew end
		end
	end

	local BoolWords = {["1"] = true, ["0"] = false, on = true, off = false, yes = true, no = false, ["true"] = true, ["false"] = false}

	local function DescribeShot(Shot, intIndex)
		print(string.format("[Cinematic] Shot %d of %d: %s, %d keyframes", intIndex, #Data.Shots, Shot.Name or "?", #Shot.Keys))
		local tblNames = table.GetKeys(ShotFields)
		table.sort(tblNames)
		for _, strField in ipairs(tblNames) do
			local Spec = ShotFields[strField]
			local Value = Shot[Spec.Key]
			local strValue
			if Value == nil then
				local Default = CN[Spec.Key == "Length" and "ShotLength" or Spec.Key]
				strValue = (Spec.Kind ~= "text" and Default ~= nil) and (tostring(Default) .. " (default)") or "-"
			else
				strValue = tostring(Value)
			end
			print(string.format("  %-11s %-28s %s", strField, strValue, Spec.Help))
		end
		print("  Change with UD_Cine_Shot <field> <value>, clear with UD_Cine_Shot <field> -")
		local tblActors, Source = ActorList(Shot)
		if #tblActors > 0 then
			print(Source == Shot and "  Actors:" or ("  Actors kept from " .. (Source.Name or "an earlier shot") .. ":"))
			for intActor, Actor in ipairs(tblActors) do print("    " .. ActorLine(intActor, Actor)) end
		end
		if Shot.Events and #Shot.Events > 0 then
			print("  Events:")
			for intEvent, Event in ipairs(Shot.Events) do print("    " .. EventLine(intEvent, Event, tblActors)) end
		end
		for _, strProblem in ipairs(ShotProblems(Shot)) do print("  Problem: " .. strProblem) end
	end

	local function ShotAutoComplete(strCommand, strArgs)
		local strPrefix = string.lower(string.Trim(strArgs))
		local tblOut = {}
		local tblNames = table.GetKeys(ShotFields)
		table.sort(tblNames)
		for _, strField in ipairs(tblNames) do
			if string.sub(strField, 1, #strPrefix) == strPrefix then tblOut[#tblOut + 1] = strCommand .. " " .. strField end
		end
		return tblOut
	end

	concommand.Add("UD_Dev_Cinematic", function()
		if not Allowed() then return end
		if Free or (Play and Play.FromEditor) then CloseEditor() else OpenEditor() end
	end, nil, "Opens or closes the cinematic camera editor")

	concommand.Add("UD_Cine_Play", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		StartPlay(ShotsFromArgs(tblArgs))
	end, nil, "Plays every cinematic shot, or one shot (number or name), or a range like 2-4")

	concommand.Add("UD_Cine_Record", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		StartPlay(ShotsFromArgs(tblArgs), true, tblArgs[1] and string.gsub(table.concat(tblArgs, "_"), "[^%w_%-]", "") or "trailer")
	end, nil, "Plays the cinematic and records it to garrysmod/videos as .webm")

	concommand.Add("UD_Cine_Stop", function()
		StopPlay()
		Clean = nil
		StopRecording()
		UpdateFlags()
	end, nil, "Stops cinematic playback, clean mode and recording")

	concommand.Add("UD_Cine_Clean", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		if Clean then
			Clean = nil
			StopRecording()
			UpdateFlags()
			Notice("Clean mode off.")
			return
		end
		Clean = {}
		UpdateFlags()
		if tblArgs[1] == "record" then StartRecording("gameplay") end
	end, nil, "Hides the HUD and adds letterbox bars for recording gameplay. Add 'record' to record it too.")

	concommand.Add("UD_Cine_Shot", function(ply, strCommand, tblArgs, strArgs)
		if not Allowed() then return end
		EnsureLoaded()
		local Shot = CurrentShot()
		if not Shot then
			Notice("There are no shots yet. Open the editor with UD_Dev_Cinematic.")
			return
		end
		local strField = tblArgs[1] and string.lower(tblArgs[1])
		if not strField then
			DescribeShot(Shot, Current)
			return
		end
		local Spec = ShotFields[strField]
		if not Spec then
			local tblNames = table.GetKeys(ShotFields)
			table.sort(tblNames)
			Notice("Unknown field " .. strField .. ". Fields: " .. table.concat(tblNames, ", "))
			return
		end
		local strValue = string.Trim(string.match(strArgs or "", "^%s*%S+%s*(.*)$") or "")
		strValue = string.match(strValue, "^\"(.*)\"$") or strValue
		local boolClear = strValue == "" or strValue == "-"
		if Spec.Kind == "number" then
			local flValue = tonumber(strValue)
			if not boolClear and not flValue then
				Notice(strField .. " needs a number.")
				return
			end
			Snapshot()
			Shot[Spec.Key] = flValue and math.Clamp(flValue, Spec.Min, Spec.Max) or nil
		elseif Spec.Kind == "actor" then
			local intActor = tonumber(strValue)
			intActor = intActor and math.floor(intActor)
			if not boolClear and (not intActor or not (ActorList(Shot))[intActor]) then
				Notice(strField .. " needs the number of one of this shot's actors. UD_Cine_Actor list shows them.")
				return
			end
			Snapshot()
			SetShotValue(Shot, Spec.Key, not boolClear and intActor or nil)
		elseif Spec.Kind == "bool" then
			local boolNew
			if boolClear then
				boolNew = not Shot[Spec.Key]
			else
				boolNew = BoolWords[string.lower(strValue)]
				if boolNew == nil then
					Notice(strField .. " needs on or off.")
					return
				end
			end
			Snapshot()
			SetShotValue(Shot, Spec.Key, boolNew or nil)
		else
			Snapshot()
			Shot[Spec.Key] = not boolClear and strValue or nil
			if Spec.Key == "Name" and not Shot.Name then Shot.Name = "Shot " .. Current end
		end
		Changed(Shot)
		UISound("quill")
		local Value = Shot[Spec.Key]
		Notice(string.format("Shot %d %s: %s", Current, strField, Value == nil and "cleared" or tostring(Value)))
	end, ShotAutoComplete, "Changes the selected cinematic shot. Run it alone to list the fields.")

	concommand.Add("UD_Cine_List", function()
		if not Allowed() then return end
		EnsureLoaded()
		local flTotal = 0
		print("[Cinematic] " .. #Data.Shots .. " shots on " .. game.GetMap() .. ":")
		for intIndex, Shot in ipairs(Data.Shots) do
			local flPre = PreLength(Data.Shots[intIndex - 1], Shot)
			flTotal = flTotal + flPre + ShotLength(Shot)
			local strSummary = ShotSummary(Shot)
			print(string.format("  %s%d. %s  %d keyframes, %.1f s%s", intIndex == Current and "> " or "  ", intIndex, Shot.Name or "?", #Shot.Keys, ShotLength(Shot), strSummary ~= "" and (", " .. strSummary) or ""))
		end
		print(string.format("  About %.0f seconds in all.", flTotal + CN.EndHold))
	end, nil, "Lists the cinematic shots")

	concommand.Add("UD_Cine_Select", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		EnsureLoaded()
		local tblShots = ShotsFromArgs(tblArgs)
		local intIndex = tblShots[1] and table.KeyFromValue(Data.Shots, tblShots[1])
		if not intIndex then
			Notice("No such shot. See UD_Cine_List.")
			return
		end
		SelectShot(intIndex)
		Notice("Selected shot " .. intIndex .. ": " .. (CurrentShot().Name or "?"))
	end, nil, "Selects a cinematic shot by number or name")

	concommand.Add("UD_Cine_New", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		EnsureLoaded()
		NewShot(tblArgs[1] and table.concat(tblArgs, " ") or nil)
		Notice("Added shot " .. Current .. ".")
	end, nil, "Adds a new cinematic shot after the selected one")

	concommand.Add("UD_Cine_Copy", function()
		if not Allowed() then return end
		EnsureLoaded()
		local Shot = CurrentShot()
		if not Shot then return end
		Snapshot()
		local Copy = util.JSONToTable(util.TableToJSON(Shot))
		Copy.Name = (Shot.Name or "Shot") .. " copy"
		Copy.Keys = Copy.Keys or {}
		table.insert(Data.Shots, Current + 1, Copy)
		Current = Current + 1
		SelectedKey = #Copy.Keys
		Changed()
		Notice("Copied into shot " .. Current .. ".")
	end, nil, "Duplicates the selected cinematic shot")

	concommand.Add("UD_Cine_Delete", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		EnsureLoaded()
		local intIndex = tonumber(tblArgs[1]) or Current
		if not Data.Shots[intIndex] then
			Notice("No such shot.")
			return
		end
		DeleteShot(intIndex)
		Notice("Deleted shot " .. intIndex .. ". UD_Cine_Undo brings it back.")
	end, nil, "Deletes the selected cinematic shot, or the given number")

	concommand.Add("UD_Cine_MoveShot", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		EnsureLoaded()
		local intTo = tonumber(tblArgs[1])
		if not intTo or not CurrentShot() then
			Notice("Usage: UD_Cine_MoveShot <new position>")
			return
		end
		intTo = math.Clamp(math.floor(intTo), 1, #Data.Shots)
		Snapshot()
		local Shot = table.remove(Data.Shots, Current)
		table.insert(Data.Shots, intTo, Shot)
		Current = intTo
		Changed()
		Notice("Moved the shot to position " .. intTo .. ".")
	end, nil, "Moves the selected cinematic shot to a new position")

	concommand.Add("UD_Cine_Undo", function()
		if not Allowed() then return end
		EnsureLoaded()
		UndoLast()
	end, nil, "Undoes the last cinematic change")

	concommand.Add("UD_Cine_Reload", function()
		if not Allowed() then return end
		if Play then StopPlay() end
		Load()
		Undo = {}
		ClampSelection()
		Notice("Reloaded " .. #Data.Shots .. " shots from data/" .. DataPath() .. ".")
	end, nil, "Reloads the cinematic shots from the data file")

	local ActorWords = {"list", "spawn", "despawn", "move", "hold", "remove", "clear"}
	local EventWords = {"list", "remove", "clear"}

	local function ShotForActors()
		EnsureLoaded()
		local Shot = CurrentShot()
		if not Shot then Notice("There are no shots yet. Open the editor with UD_Dev_Cinematic.") end
		return Shot
	end

	local function FindNPC(strTyped)
		local tblNPCs = GAMEMODE.DataBase.NPCs
		if tblNPCs[strTyped] then return strTyped, {strTyped} end
		local strLower = string.lower(strTyped)
		local tblFound = {}
		for strName, tblNPC in SortedPairs(tblNPCs) do
			if string.lower(strName) == strLower or string.lower(tblNPC.PrintName or "") == strLower then return strName, {strName} end
			if string.find(string.lower(strName), strLower, 1, true) or string.find(string.lower(tblNPC.PrintName or ""), strLower, 1, true) then tblFound[#tblFound + 1] = strName end
		end
		return #tblFound == 1 and tblFound[1] or nil, tblFound
	end

	local function AbilityNames()
		local tblTypes = {attack = true, fish = true}
		for _, tblNPC in pairs(GAMEMODE.DataBase.NPCs) do
			for _, Ability in ipairs(tblNPC.Abilities or {}) do
				if Ability.Type then tblTypes[Ability.Type] = true end
			end
		end
		local tblOut = table.GetKeys(tblTypes)
		table.sort(tblOut)
		return tblOut
	end

	local function EventTypes()
		local tblOut = AbilityNames()
		for _, strType in ipairs({"say", "wake", "lightning"}) do tblOut[#tblOut + 1] = strType end
		table.sort(tblOut)
		return tblOut
	end

	local SpeakerWords = {narrator = 0, ["-"] = 0}

	local function SplitLine(strRest)
		local strText, strSound = string.match(strRest, "^(.-)%s+(%S+)$")
		if not strSound or not IsSoundFile(strSound) then strText, strSound = strRest, nil end
		if strSound then strSound = string.gsub((string.gsub(strSound, "\\", "/")), "^sound/", "") end
		strText = string.Trim(string.match(strText, '^%s*"(.*)"%s*$') or strText)
		return strText, strSound
	end

	local function AimPlacement()
		local ply = LocalPlayer()
		local tr, vecFrom
		if Free then
			vecFrom = Free.Pos
			tr = util.TraceLine({start = vecFrom, endpos = vecFrom + Free.Ang:Forward() * 32768, mask = MASK_SOLID, filter = ply})
		else
			vecFrom = ply:EyePos()
			tr = ply:GetEyeTrace()
		end
		if not tr.Hit or tr.HitSky then
			Notice("Aim the camera at the ground where the actor should stand.")
			return nil
		end
		local vecLift = tr.HitPos + tr.HitNormal * 16
		local trDown = util.TraceLine({start = vecLift, endpos = vecLift - Vector(0, 0, 1024), mask = MASK_NPCSOLID_BRUSHONLY})
		local vecPos = (trDown.Hit and not trDown.StartSolid) and trDown.HitPos or tr.HitPos
		return RoundVector(vecPos), math.Round((vecFrom - vecPos):Angle().y)
	end

	local function PrintActors(Shot)
		local tblActors, Source = ActorList(Shot)
		if #tblActors == 0 then
			print("[Cinematic] " .. (Shot.Name or "This shot") .. " has no actors. Aim the camera at the ground and run UD_Cine_Actor <npc> [level] [count].")
			return
		end
		print("[Cinematic] Actors in " .. (Shot.Name or "this shot") .. (Source ~= Shot and (", kept from " .. (Source.Name or "an earlier shot")) or "") .. ":")
		for intActor, Actor in ipairs(tblActors) do
			print(string.format("  %s at [%d %d %d] facing %d", ActorLine(intActor, Actor), math.Round(Actor.Pos.x), math.Round(Actor.Pos.y), math.Round(Actor.Pos.z), math.Round(Actor.Yaw or 0)))
		end
	end

	concommand.Add("UD_Cine_Actor", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		local Shot = ShotForActors()
		if not Shot then return end
		local strFirst = string.lower(tblArgs[1] or "list")
		if strFirst == "list" then
			PrintActors(Shot)
			return
		end
		if strFirst == "spawn" then
			local tblActors = ActorList(Shot)
			if #tblActors == 0 then
				Notice("This shot has no actors to spawn.")
				return
			end
			SendActors(tblActors)
			Notice(string.format("Spawned %d actors. They stay until UD_Cine_Actor despawn, a preview or closing the editor.", #tblActors))
			return
		end
		if strFirst == "despawn" then
			SendActors({})
			Notice("Removed the spawned actors.")
			return
		end
		if Shot.KeepActors then
			Notice("This shot keeps the actors of the shot before it. Change them there, or run UD_Cine_Shot keepactors off.")
			return
		end
		local tblActors = Shot.Actors or {}
		if strFirst == "clear" then
			if #tblActors == 0 then
				Notice("This shot has no actors.")
				return
			end
			Snapshot()
			Shot.Actors = nil
			Changed(Shot)
			UISound("knock")
			Notice("Removed every actor from " .. (Shot.Name or "this shot") .. ".")
			return
		end
		if strFirst == "hold" then
			local intActor = tonumber(tblArgs[2])
			local Actor = intActor and tblActors[intActor]
			if not Actor then
				Notice("Usage: UD_Cine_Actor hold <number> [on|off]. UD_Cine_Actor list shows the numbers.")
				return
			end
			local boolNew = not Actor.Hold
			if tblArgs[3] then
				boolNew = BoolWords[string.lower(tblArgs[3])]
				if boolNew == nil then
					Notice("hold needs on or off.")
					return
				end
			end
			Snapshot()
			Actor.Hold = boolNew or nil
			Changed(Shot)
			UISound("quill")
			Notice(boolNew and ("Actor #" .. intActor .. " now stands still and ignores everyone until a wake event, until it is hit or until it uses an event.") or ("Actor #" .. intActor .. " fights from the start again."))
			return
		end
		if strFirst == "remove" or strFirst == "move" then
			local intActor = tonumber(tblArgs[2])
			local Actor = intActor and tblActors[intActor]
			if not Actor then
				Notice("Usage: UD_Cine_Actor " .. strFirst .. " <number>. UD_Cine_Actor list shows the numbers.")
				return
			end
			if strFirst == "remove" then
				Snapshot()
				table.remove(tblActors, intActor)
				if #tblActors == 0 then Shot.Actors = nil end
				Changed(Shot)
				UISound("knock")
				Notice("Removed actor #" .. intActor .. ". The actors after it moved up one number, so check UD_Cine_Event list.")
				return
			end
			local vecPos, flYaw = AimPlacement()
			if not vecPos then return end
			Snapshot()
			Actor.Pos, Actor.Yaw = vecPos, flYaw
			Changed(Shot)
			UISound("quill")
			Notice("Moved actor #" .. intActor .. " to where the camera aims.")
			return
		end
		local strNPC, tblMatches = FindNPC(tblArgs[1])
		if not strNPC then
			if #tblMatches > 1 then
				Notice(#tblMatches .. " NPCs match " .. tblArgs[1] .. ": " .. table.concat(tblMatches, ", ", 1, math.min(#tblMatches, 8)) .. (#tblMatches > 8 and ", ..." or ""))
			else
				Notice("There is no NPC called " .. tblArgs[1] .. ". Tab completes the names.")
			end
			return
		end
		if #tblActors >= CN.MaxActors then
			Notice("A shot can have at most " .. CN.MaxActors .. " actors.")
			return
		end
		local vecPos, flYaw = AimPlacement()
		if not vecPos then return end
		local tblNumbers, boolHold = {}, false
		for i = 2, #tblArgs do
			local strArg = string.lower(tblArgs[i])
			if strArg == "hold" then boolHold = true else tblNumbers[#tblNumbers + 1] = strArg end
		end
		local intLevel = tonumber(tblNumbers[1])
		local intCount = tonumber(tblNumbers[2])
		Snapshot()
		tblActors[#tblActors + 1] = {
			NPC = strNPC,
			Level = intLevel and math.Clamp(math.floor(intLevel), 1, 255) or nil,
			Pos = vecPos,
			Yaw = flYaw,
			Count = (intCount and intCount >= 2) and math.Clamp(math.floor(intCount), 2, CN.MaxActorCopies) or nil,
			Hold = boolHold or nil,
		}
		Shot.Actors = tblActors
		Changed(Shot)
		UISound("quill")
		Notice(ActorLine(#tblActors, tblActors[#tblActors]) .. " added. It spawns while the screen is black before this shot.")
	end, function(strCommand, strArgs)
		local strTyped = string.lower(string.TrimLeft(strArgs))
		if string.find(strTyped, " ", 1, true) then return {} end
		local tblOut = {}
		for _, strWord in ipairs(ActorWords) do
			if string.find(strWord, strTyped, 1, true) == 1 then tblOut[#tblOut + 1] = strCommand .. " " .. strWord end
		end
		for strName in SortedPairs(GAMEMODE.DataBase.NPCs) do
			if strTyped == "" or string.find(string.lower(strName), strTyped, 1, true) then
				tblOut[#tblOut + 1] = strCommand .. " " .. strName
				if #tblOut >= 60 then break end
			end
		end
		return tblOut
	end, "Places an NPC actor in the selected cinematic shot where the camera aims: UD_Cine_Actor <npc> [level] [count] [hold]")

	concommand.Add("UD_Cine_Event", function(ply, strCommand, tblArgs, strArgs)
		if not Allowed() then return end
		local Shot = ShotForActors()
		if not Shot then return end
		local tblActors = ActorList(Shot)
		local strFirst = string.lower(tblArgs[1] or "list")
		if strFirst == "list" then
			if not Shot.Events or #Shot.Events == 0 then
				print("[Cinematic] " .. (Shot.Name or "This shot") .. " has no events. Example: UD_Cine_Event 1.5 drain 1 2")
				return
			end
			print("[Cinematic] Events in " .. (Shot.Name or "this shot") .. ":")
			for intEvent, Event in ipairs(Shot.Events) do print("  " .. EventLine(intEvent, Event, tblActors)) end
			for _, strProblem in ipairs(ShotProblems(Shot)) do print("  Problem: " .. strProblem) end
			return
		end
		if strFirst == "clear" then
			if not Shot.Events then
				Notice("This shot has no events.")
				return
			end
			Snapshot()
			Shot.Events = nil
			Changed(Shot)
			UISound("knock")
			Notice("Removed every event from " .. (Shot.Name or "this shot") .. ".")
			return
		end
		if strFirst == "remove" then
			local intEvent = tonumber(tblArgs[2])
			if not intEvent or not Shot.Events or not Shot.Events[intEvent] then
				Notice("Usage: UD_Cine_Event remove <number>. UD_Cine_Event list shows the numbers.")
				return
			end
			Snapshot()
			table.remove(Shot.Events, intEvent)
			if #Shot.Events == 0 then Shot.Events = nil end
			Changed(Shot)
			UISound("knock")
			Notice("Removed event " .. intEvent .. ".")
			return
		end
		local flTime = tonumber(tblArgs[1])
		local strType = tblArgs[2] and string.lower(tblArgs[2])
		if not flTime or not strType then
			Notice("Usage: UD_Cine_Event <seconds> <ability> [actor] [target]. Example: UD_Cine_Event 1.5 drain 1 2. Also say, wake and lightning; see the console.")
			print("[Cinematic] UD_Cine_Event <seconds> <ability or attack> [actor] [target]")
			print("  UD_Cine_Event <seconds> say <actor, or 0 for a narrator> \"line\" [sound file]")
			print("  UD_Cine_Event <seconds> wake [actor or all] [target]")
			print("  UD_Cine_Event <seconds> lightning [seconds until the thunder]")
			print("  UD_Cine_Event <seconds> fish [actor]")
			return
		end
		local Event = {Time = math.Round(math.max(flTime, 0), 2), Ability = strType}
		if strType == "lightning" then
			local flDelay = tonumber(tblArgs[3])
			Event.Delay = flDelay and math.Round(math.Clamp(flDelay, 0, CN.MaxThunderDelay), 2) or nil
		elseif strType == "say" then
			local strSpeaker, strRest = string.match(strArgs or "", "^%s*%S+%s+%S+%s+(%S+)%s*(.-)%s*$")
			local intSpeaker = strSpeaker and (SpeakerWords[string.lower(strSpeaker)] or tonumber(strSpeaker))
			local strText, strSound
			if strRest and strRest ~= "" then strText, strSound = SplitLine(strRest) end
			if not intSpeaker or not strText or strText == "" then
				Notice("Usage: UD_Cine_Event <seconds> say <actor, or 0 for a narrator> \"line\" [sound file]. Example: UD_Cine_Event 2 say 1 \"The dead do not forget.\"")
				return
			end
			intSpeaker = math.max(math.floor(intSpeaker), 0)
			if intSpeaker > 0 and not tblActors[intSpeaker] then
				Notice("This shot has no actor #" .. intSpeaker .. ". Use 0 for a narrator.")
				return
			end
			Event.Actor, Event.Text, Event.Sound = intSpeaker, strText, strSound
			if strSound and not file.Exists("sound/" .. strSound, "GAME") then Notice("Could not find sound/" .. strSound .. ". The line still shows, but without a voice until the file is there.") end
		elseif strType == "wake" then
			local strWho = string.lower(tblArgs[3] or "all")
			local intActor = strWho == "all" and 0 or tonumber(strWho)
			intActor = intActor and math.floor(intActor)
			if not intActor or intActor < 0 or (intActor > 0 and not tblActors[intActor]) then
				Notice("wake needs the number of one of this shot's actors, or all.")
				return
			end
			local intTarget = math.floor(tonumber(tblArgs[4]) or 0)
			if intTarget > 0 and not tblActors[intTarget] then
				Notice("This shot has no actor #" .. intTarget .. " to attack.")
				return
			end
			Event.Actor, Event.Target = intActor, intTarget > 0 and intTarget or nil
		else
			local intActor = math.floor(tonumber(tblArgs[3]) or 1)
			local intTarget = math.floor(tonumber(tblArgs[4]) or 0)
			if not tblActors[intActor] then
				Notice("This shot has no actor #" .. intActor .. ". Add actors first with UD_Cine_Actor.")
				return
			end
			if intTarget > 0 and not tblActors[intTarget] then
				Notice("This shot has no actor #" .. intTarget .. " to target. Leave the target out to pick the nearest foe.")
				return
			end
			if not table.HasValue(AbilityNames(), strType) then
				Notice("No NPC uses an ability called " .. strType .. ", so it may not exist. Known: " .. table.concat(EventTypes(), ", ") .. ".")
			end
			Event.Actor, Event.Target = intActor, intTarget > 0 and intTarget or nil
		end
		Snapshot()
		Shot.Events = Shot.Events or {}
		local intAt = #Shot.Events + 1
		for intEvent, Other in ipairs(Shot.Events) do
			if (Other.Time or 0) > Event.Time then
				intAt = intEvent
				break
			end
		end
		table.insert(Shot.Events, intAt, Event)
		Changed(Shot)
		UISound("quill")
		Notice("Event " .. EventLine(intAt, Event, tblActors))
		if Event.Time > ShotLength(Shot) then Notice(string.format("The shot is only %.1f s long, so this event never happens. Lengthen it with UD_Cine_Shot length.", ShotLength(Shot))) end
	end, function(strCommand, strArgs)
		local strTyped = string.lower(string.TrimLeft(strArgs))
		local tblOut = {}
		local strTime, strRest = string.match(strTyped, "^(%S+)%s+(%S*)$")
		if strTime and tonumber(strTime) then
			for _, strType in ipairs(EventTypes()) do
				if string.find(strType, strRest, 1, true) == 1 then tblOut[#tblOut + 1] = strCommand .. " " .. strTime .. " " .. strType end
			end
		elseif not string.find(strTyped, " ", 1, true) then
			for _, strWord in ipairs(EventWords) do
				if string.find(strWord, strTyped, 1, true) == 1 then tblOut[#tblOut + 1] = strCommand .. " " .. strWord end
			end
		end
		return tblOut
	end, "Adds a timed event to the selected cinematic shot: UD_Cine_Event <seconds> <ability> [actor] [target], or say, wake, lightning")

	local function PreviewFolder()
		return GAMEMODE.DataFolder .. "/cinematics/preview"
	end

	local function FormatVector(vec)
		return string.format("[%d %d %d]", math.Round(vec.x), math.Round(vec.y), math.Round(vec.z))
	end

	local function FormatAngle(ang)
		return string.format("{%d %d %d}", math.Round(ang.p), math.Round(ang.y), math.Round(ang.r))
	end

	local function Clearance(vecPos)
		local tr = util.TraceLine({start = vecPos, endpos = vecPos - Vector(0, 0, 8192), mask = MASK_SOLID, filter = LocalPlayer()})
		if tr.StartSolid then return -1 end
		return tr.Hit and math.Round(vecPos.z - tr.HitPos.z) or nil
	end

	local function InsideSolid(vecPos)
		return bit.band(util.PointContents(vecPos), CONTENTS_SOLID) ~= 0
	end

	local function SampleView(Shot, flTime)
		local vecPos, angView, flFov = EvaluateShot(Shot, flTime)
		local vecTarget = vecPos and LookTarget(Shot)
		if vecTarget then
			local angLook = (vecTarget - vecPos):Angle()
			angLook.r = angView.r
			angView = angLook
		end
		return vecPos, angView, flFov
	end

	local function CheckShot(Shot, intIndex, tblReport)
		local flLength = ShotLength(Shot)
		tblReport[#tblReport + 1] = string.format("Shot %d \"%s\": %d keyframes, %.1f s%s", intIndex, Shot.Name or "?", #Shot.Keys, flLength, ShotSummary(Shot) ~= "" and (", " .. ShotSummary(Shot)) or "")
		local vecBase = ShotOrigin(Shot)
		for intKey, Key in ipairs(Shot.Keys) do
			local vecPos = vecBase + Key.Pos
			local intClear = Clearance(vecPos)
			tblReport[#tblReport + 1] = string.format("  key %d %s %s fov %d: %s", intKey, FormatVector(vecPos), FormatAngle(Key.Ang), math.Round(Key.Fov or DefaultFov), InsideSolid(vecPos) and "INSIDE SOLID" or (intClear and (intClear .. " above the ground") or "nothing below"))
		end
		if #Shot.Keys < 2 then return end
		local intSteps = (#Shot.Keys - 1) * CN.CheckSteps
		local vecPrevious = EvaluateShot(Shot, 0)
		local intLowest, flLowestAt = math.huge, 0
		local intHits = 0
		for i = 1, intSteps do
			local flTime = flLength * i / intSteps
			local vecNext = EvaluateShot(Shot, flTime)
			local tr = util.TraceLine({start = vecPrevious, endpos = vecNext, mask = MASK_SOLID, filter = LocalPlayer()})
			if tr.Hit and intHits < 6 then
				intHits = intHits + 1
				tblReport[#tblReport + 1] = string.format("  PATH BLOCKED at %.1f s %s by %s", flTime, FormatVector(tr.HitPos), tr.HitTexture or "?")
			end
			local intClear = Clearance(vecNext)
			if intClear and intClear < intLowest then intLowest, flLowestAt = intClear, flTime end
			vecPrevious = vecNext
		end
		if intHits == 0 then tblReport[#tblReport + 1] = "  path clear" end
		if intLowest < math.huge then tblReport[#tblReport + 1] = string.format("  lowest point %d above the ground at %.1f s", intLowest, flLowestAt) end
	end

	local function CheckActors(Shot, tblReport)
		local tblActors, Source = ActorList(Shot)
		if Source and Source ~= Shot and #tblActors > 0 then tblReport[#tblReport + 1] = "  actors kept from " .. (Source.Name or "an earlier shot") end
		for intActor, Actor in ipairs(tblActors) do
			local vecPos = Actor.Pos + Vector(0, 0, 8)
			local intClear = Clearance(vecPos)
			local strGround = InsideSolid(vecPos) and "INSIDE SOLID" or (intClear and (intClear .. " above the ground") or "NOTHING BELOW")
			tblReport[#tblReport + 1] = string.format("  actor %s at %s facing %d: %s", ActorLine(intActor, Actor), FormatVector(Actor.Pos), math.Round(Actor.Yaw or 0), strGround)
		end
		for intEvent, Event in ipairs(Shot.Events or {}) do tblReport[#tblReport + 1] = "  event " .. EventLine(intEvent, Event, tblActors) end
		for _, strProblem in ipairs(ShotProblems(Shot)) do tblReport[#tblReport + 1] = "  PROBLEM: " .. strProblem end
	end

	local function FinishSnapshots()
		local Old = Snap
		Snap = nil
		SendActors({})
		SendPVS(true)
		file.Write(PreviewFolder() .. "/report.txt", table.concat(Old.Report, "\n"))
		Notice(string.format("Saved %d pictures and a report to data/%s/.", Old.Index - 1, PreviewFolder()))
	end

	hook.Add("PostRender", "UD_CinematicSnapshots", function()
		if not Snap then return end
		local Job = Snap.Jobs[Snap.Index]
		if not Job then
			FinishSnapshots()
			return
		end
		local _, Source = ActorList(Job.Shot)
		if Source ~= Snap.ActorSource then
			Snap.ActorSource = Source
			if SendActors(Source and Source.Actors) then Snap.ReadyAt = math.max(Snap.ReadyAt, RealTime() + CN.ActorWait) end
			return
		end
		if RealTime() < Snap.ReadyAt then return end
		render.RenderView({origin = Job.Origin, angles = Job.Angles, fov = Job.Fov, x = 0, y = 0, w = Snap.Width, h = Snap.Height, drawhud = false, drawviewmodel = false, dopostprocess = false})
		local strData = render.Capture({format = "jpeg", quality = 85, x = 0, y = 0, w = Snap.Width, h = Snap.Height})
		if strData then file.Write(PreviewFolder() .. "/" .. Job.File, strData) end
		Snap.Index = Snap.Index + 1
		Snap.ReadyAt = RealTime() + CN.SnapshotWait
		SendPVS(true)
	end)

	concommand.Add("UD_Cine_Snapshots", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		EnsureLoaded()
		if Play then StopPlay() end
		file.CreateDir(PreviewFolder())
		for _, strFile in ipairs(file.Find(PreviewFolder() .. "/*", "DATA")) do file.Delete(PreviewFolder() .. "/" .. strFile) end
		local tblJobs = {}
		local tblReport = {"Cinematic preview for " .. game.GetMap() .. ", " .. os.date("%Y-%m-%d %H:%M") .. ", time of day " .. GAMEMODE:FormatTimeOfDay(), "Your position " .. FormatVector(LocalPlayer():GetPos()), ""}
		for _, Shot in ipairs(ShotsFromArgs(tblArgs)) do
			local intIndex = table.KeyFromValue(Data.Shots, Shot) or 0
			CheckShot(Shot, intIndex, tblReport)
			CheckActors(Shot, tblReport)
			local intFrames = #Shot.Keys == 0 and 0 or (#Shot.Keys == 1 and 1 or math.max(3, (#Shot.Keys - 1) * 2 + 1))
			for intFrame = 1, intFrames do
				local flTime = intFrames > 1 and ShotLength(Shot) * (intFrame - 1) / (intFrames - 1) or 0
				local vecPos, angView, flFov = SampleView(Shot, flTime)
				local strFile = string.format("shot%02d_%02d.jpg", intIndex, intFrame)
				tblJobs[#tblJobs + 1] = {Origin = vecPos, Angles = angView, Fov = flFov, File = strFile, Shot = Shot}
				tblReport[#tblReport + 1] = string.format("  %s at %.1f s: %s %s fov %d", strFile, flTime, FormatVector(vecPos), FormatAngle(angView), math.Round(flFov))
			end
			tblReport[#tblReport + 1] = ""
		end
		if #tblJobs == 0 then
			file.Write(PreviewFolder() .. "/report.txt", table.concat(tblReport, "\n"))
			Notice("No shots with keyframes to photograph. The report is in data/" .. PreviewFolder() .. "/report.txt.")
			return
		end
		Snap = {Jobs = tblJobs, Index = 1, ReadyAt = RealTime() + CN.SnapshotFirstWait, Report = tblReport, Width = math.min(CN.SnapshotWidth, ScrW()), Height = math.min(CN.SnapshotHeight, ScrH())}
		SendPVS(true)
		Notice(string.format("Taking %d pictures, about %d seconds. Stand still.", #tblJobs, math.ceil(#tblJobs * CN.SnapshotWait + CN.SnapshotFirstWait)))
	end, nil, "Saves a picture from points along each cinematic shot and a report on blocked paths to data/underdone/cinematics/preview/")

	local function DownTrace(vecStart, vecEnd, intMask)
		local tr = util.TraceLine({start = vecStart, endpos = vecEnd, mask = intMask})
		if tr.StartSolid then
			if tr.AllSolid or tr.FractionLeftSolid >= 1 then return nil end
			tr = util.TraceLine({start = LerpVector(tr.FractionLeftSolid, vecStart, vecEnd) - Vector(0, 0, 2), endpos = vecEnd, mask = intMask})
			if tr.StartSolid then return nil end
		end
		return tr.Hit and tr or nil
	end

	local function SurveyValue(tr)
		if not tr or tr.HitSky then return "-" end
		return tostring(math.Round(tr.HitPos.z))
	end

	hook.Add("Think", "UD_CinematicSurvey", function()
		if not Survey then return end
		local B = Survey.Bounds
		for _ = 1, CN.SurveyPerFrame do
			if Survey.Y > B.MaxY then
				file.Write(GAMEMODE.DataFolder .. "/cinematics/survey.txt", table.concat(Survey.Lines, "\n"))
				Notice(string.format("Survey done: %d points written to data/%s/cinematics/survey.txt.", #Survey.Lines - 2, GAMEMODE.DataFolder))
				Survey = nil
				return
			end
			local vecTop = Vector(Survey.X, Survey.Y, B.Top - 8)
			local vecBottom = Vector(Survey.X, Survey.Y, B.Bottom)
			local trGround = DownTrace(vecTop, vecBottom, MASK_SOLID_BRUSHONLY)
			local trTop = DownTrace(vecTop, vecBottom, MASK_SOLID)
			local trWater = DownTrace(vecTop, vecBottom, MASK_WATER)
			local strWater = "-"
			if trWater and (not trGround or trWater.HitPos.z > trGround.HitPos.z) then strWater = tostring(math.Round(trWater.HitPos.z)) end
			Survey.Lines[#Survey.Lines + 1] = string.format("%d %d %s %s %s", Survey.X, Survey.Y, SurveyValue(trGround), SurveyValue(trTop), strWater)
			Survey.X = Survey.X + Survey.Step
			if Survey.X > B.MaxX then
				Survey.X = B.MinX
				Survey.Y = Survey.Y + Survey.Step
			end
		end
	end)

	concommand.Add("UD_Cine_Survey", function(ply, strCommand, tblArgs)
		if not Allowed() then return end
		local intStep = math.Clamp(math.floor(tonumber(tblArgs[1]) or CN.SurveyStep), 64, 2048)
		local WB = GAMEMODE.WorldMapBounds or {}
		local Bounds = {MinX = WB.MinX or -16000, MinY = WB.MinY or -16000, MaxX = WB.MaxX or 16000, MaxY = WB.MaxY or 16000, Top = WB.Top or 3000, Bottom = WB.Bottom or -8500}
		Bounds.MinX = math.floor(Bounds.MinX / intStep) * intStep
		Bounds.MinY = math.floor(Bounds.MinY / intStep) * intStep
		file.CreateDir(GAMEMODE.DataFolder .. "/cinematics")
		Survey = {Step = intStep, Bounds = Bounds, X = Bounds.MinX, Y = Bounds.MinY, Lines = {
			string.format("survey %s step %d top %d bottom %d", game.GetMap(), intStep, Bounds.Top, Bounds.Bottom),
			"x y ground(brushes) top(with props) water",
		}}
		Notice("Surveying the map from above. It takes a few seconds.")
	end, nil, "Writes the ground and obstacle heights of the map to data/underdone/cinematics/survey.txt")
end
