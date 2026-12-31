GM.RareTuning = {
	MinDistance = 1800,
	MaxDistance = 4000,
	OtherPlayerDistance = 1200,
	Offset = 300,
	SafeMargin = 400,
	TownDistance = 1600,
	LevelBelow = 4,
	LevelAbove = 6,
	AreaSlack = 8,
	IdleTimeout = 600,
	FarRange = 6000,
	FarTime = 60,
	PeaceRange = 2500,
	RareCooldown = 2700,
	RoamMin = 450,
	RoamMax = 1400,
	RoamPoints = 2,
	RoamWait = 8,
	MaxTries = 60,
	EventWeight = 2,
	EventCooldown = 1200,
	Bounds = {MinX = -13000, MaxX = 13600, MinY = -13950, MaxY = 14250},
}

function GM:GetRareRoster()
	local tblRoster = {}
	for strName, tblNPC in pairs(self.DataBase.NPCs) do
		if istable(tblNPC.Rare) then table.insert(tblRoster, strName) end
	end
	local tblNPCs = self.DataBase.NPCs
	table.sort(tblRoster, function(strA, strB)
		if tblNPCs[strA].Rare.Min ~= tblNPCs[strB].Rare.Min then return tblNPCs[strA].Rare.Min < tblNPCs[strB].Rare.Min end
		return strA < strB
	end)
	return tblRoster
end

function GM:IsRareCreature(strNPC)
	local tblNPC = strNPC and NPCTable(strNPC)
	return tblNPC ~= nil and istable(tblNPC.Rare)
end

if SERVER then
	GM.RareCooldowns = GM.RareCooldowns or {}

	local Directions = {"east", "north-east", "north", "north-west", "west", "south-west", "south", "south-east"}
	local WhenNames = {[0] = "any time", [1] = "night only", [2] = "day only"}

	local function Compass(vecFrom, vecTo)
		local flAngle = math.deg(math.atan2(vecTo.y - vecFrom.y, vecTo.x - vecFrom.x))
		return Directions[math.floor(((flAngle + 22.5) % 360) / 45) + 1]
	end

	local function FlatDistSqr(vecA, vecB)
		return (vecA.x - vecB.x) ^ 2 + (vecA.y - vecB.y) ^ 2
	end

	local function Shuffle(tbl)
		for i = #tbl, 2, -1 do
			local j = math.random(i)
			tbl[i], tbl[j] = tbl[j], tbl[i]
		end
		return tbl
	end

	local function RareAlive(ent)
		return IsValid(ent) and not ent.UD_Dead and not ent.UD_RareSlain and ent:Health() > 0
	end

	local function InCinematic(ply)
		return ply.UD_CineSafe or ply.UD_CinePVS ~= nil or (istable(ply.UD_CineActors) and #ply.UD_CineActors > 0)
	end

	local function PlayerEligible(ply)
		return IsValid(ply) and ply:Alive() and ply.Data ~= nil and not InCinematic(ply)
	end

	local function RareInfo(strNPC)
		local tblNPC = NPCTable(strNPC)
		return tblNPC and tblNPC.Rare, tblNPC
	end

	local function ZoneHasLevel(Zone)
		return (tonumber(Zone.MinLevel) or 0) > 0 or (tonumber(Zone.MaxLevel) or 0) > 0
	end

	local function ZoneRange(Zone)
		local intMin, intMax = tonumber(Zone.MinLevel) or 0, tonumber(Zone.MaxLevel) or 0
		if intMin <= 0 then intMin = intMax end
		if intMax < intMin then intMax = intMin end
		return intMin, intMax
	end

	local function InSafeZone(vecPos, flMargin)
		for _, Zone in ipairs(GAMEMODE.MapEntities.Zones or {}) do
			if Zone.Position and not ZoneHasLevel(Zone) and FlatDistSqr(vecPos, Zone.Position) <= (Zone.Radius + flMargin) ^ 2 then return true end
		end
		return false
	end

	local function InBounds(vecPos)
		local B = GAMEMODE.RareTuning.Bounds
		return vecPos.x > B.MinX and vecPos.x < B.MaxX and vecPos.y > B.MinY and vecPos.y < B.MaxY
	end

	function GM:GetAreaLevel(vecPos, intAnchorLevel)
		local Zone = self:GetZoneAt(vecPos)
		if Zone and ZoneHasLevel(Zone) then return ZoneRange(Zone) end
		if intAnchorLevel and intAnchorLevel > 0 then return intAnchorLevel, intAnchorLevel end
		local tblBest, flBest = nil, math.huge
		for _, Other in ipairs(self.MapEntities.Zones or {}) do
			if Other.Position and ZoneHasLevel(Other) then
				local flEdge = math.sqrt(FlatDistSqr(vecPos, Other.Position)) - Other.Radius
				if flEdge < flBest then tblBest, flBest = Other, flEdge end
			end
		end
		if tblBest then return ZoneRange(tblBest) end
	end

	local function IsTownNPC(tblNPC)
		return tblNPC.Invincible or tblNPC.Quest or tblNPC.Shop or tblNPC.Bank or tblNPC.Auction or tblNPC.Race == "human"
	end

	local function CollectAnchors()
		local tblAnchors, tblTowns = {}, {}
		local MapEntities = GAMEMODE.MapEntities or {}
		for _, Spawn in ipairs(MapEntities.NPCSpawnPoints or {}) do
			local tblNPC = Spawn.Position and NPCTable(Spawn.NPC)
			if tblNPC then
				if IsTownNPC(tblNPC) then
					table.insert(tblTowns, Spawn.Position)
				else
					table.insert(tblAnchors, {Pos = Spawn.Position, Level = tonumber(Spawn.Level)})
				end
			end
		end
		for _, Route in ipairs(MapEntities.PatrolRoutes or {}) do
			for _, vecPoint in ipairs(Route.Points or {}) do
				table.insert(tblAnchors, {Pos = vecPoint, Level = tonumber(Route.Level)})
			end
		end
		return tblAnchors, tblTowns
	end

	local function NearTown(vecPos, tblTowns)
		local flRange = GAMEMODE.RareTuning.TownDistance ^ 2
		for _, vecTown in ipairs(tblTowns) do
			if FlatDistSqr(vecPos, vecTown) < flRange then return true end
		end
		return false
	end

	local function PlayersClear(vecPos, plyTarget, flTargetMin, flTargetMax, flOthers)
		for _, ply in ipairs(player.GetAll()) do
			local flDist = FlatDistSqr(vecPos, ply:GetPos())
			if ply == plyTarget then
				if flDist < flTargetMin ^ 2 or flDist > flTargetMax ^ 2 then return false end
			elseif flDist < flOthers ^ 2 then
				return false
			end
		end
		return true
	end

	local function Outdoors(vecPos)
		for _, vecShift in ipairs({Vector(0, 0, 0), Vector(48, 0, 0), Vector(0, 48, 0)}) do
			local vecStart = vecPos + vecShift + Vector(0, 0, 60)
			local tr = util.TraceLine({start = vecStart, endpos = vecStart + Vector(0, 0, 6000), mask = MASK_SOLID_BRUSHONLY})
			if not tr.Hit or tr.HitSky then return true end
		end
		return false
	end

	local function GoodGround(tr, flAnchorZ)
		if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.7 then return false end
		if flAnchorZ and math.abs(tr.HitPos.z - flAnchorZ) > 128 then return false end
		return bit.band(util.PointContents(tr.HitPos + Vector(0, 0, 4)), MASK_WATER) == 0
	end

	local function GroundNear(vecAnchor, flOffset)
		for _ = 1, 4 do
			local flTheta = math.Rand(0, math.pi * 2)
			local flDist = math.sqrt(math.Rand(0, 1)) * flOffset
			local vecTry = vecAnchor + Vector(math.cos(flTheta) * flDist, math.sin(flTheta) * flDist, 0)
			if InBounds(vecTry) then
				local tr = util.TraceLine({start = vecTry + Vector(0, 0, 64), endpos = vecTry - Vector(0, 0, 256), mask = MASK_NPCSOLID_BRUSHONLY})
				if GoodGround(tr, vecAnchor.z) then return tr.HitPos + Vector(0, 0, 8) end
			end
		end
		return vecAnchor + Vector(0, 0, 8)
	end

	local function PlayerFits(tblRare, intLevel)
		local T = GAMEMODE.RareTuning
		return intLevel >= tblRare.Min - T.LevelBelow and intLevel <= tblRare.Max + T.LevelAbove
	end

	local function AreaFits(intLevel, intMin, intMax)
		local flSlack = GAMEMODE.RareTuning.AreaSlack
		return intMin ~= nil and intLevel >= intMin - flSlack and intLevel <= intMax + flSlack
	end

	function GM:GetRareCandidates(ply, boolIgnoreCooldown)
		local tblOut = {}
		if not IsValid(ply) then return tblOut end
		local intLevel = ply:GetLevel()
		for _, strNPC in ipairs(self:GetRareRoster()) do
			local tblRare = RareInfo(strNPC)
			if PlayerFits(tblRare, intLevel) and self:SpawnTimeAllows(tblRare.When or 0) and (boolIgnoreCooldown or (self.RareCooldowns[strNPC] or 0) <= CurTime()) then
				table.insert(tblOut, strNPC)
			end
		end
		return tblOut
	end

	local function PickWeighted(tblNPCs)
		local flTotal = 0
		for _, strNPC in ipairs(tblNPCs) do flTotal = flTotal + (RareInfo(strNPC).Weight or 1) end
		local flRoll = math.Rand(0, flTotal)
		for _, strNPC in ipairs(tblNPCs) do
			flRoll = flRoll - (RareInfo(strNPC).Weight or 1)
			if flRoll <= 0 then return strNPC end
		end
		return tblNPCs[#tblNPCs]
	end

	local function RareLevel(tblRare, intPlayerLevel)
		return math.Clamp(intPlayerLevel + 1, tblRare.Min, tblRare.Max)
	end

	function GM:PlanRareSpawn(plyOnly)
		local T = self.RareTuning
		local tblAnchors, tblTowns = CollectAnchors()
		if #tblAnchors == 0 then return nil, "the map has no spawn points or patrol routes to use as anchors" end
		local tblPlayers = {}
		for _, ply in ipairs(plyOnly and {plyOnly} or player.GetAll()) do
			if PlayerEligible(ply) then table.insert(tblPlayers, ply) end
		end
		if #tblPlayers == 0 then return nil, "no player can see a rare right now" end
		local strWhy = "no rare creature fits any player's level and the time of day, or they are all on cooldown"
		local Indoor
		for _, ply in ipairs(Shuffle(tblPlayers)) do
			local tblCandidates = self:GetRareCandidates(ply)
			if #tblCandidates > 0 then
				strWhy = "no open ground of the right level was found 1800 to 4000 units from the player"
				local vecPlayer = ply:GetPos()
				local flNear, flFar = (T.MinDistance - T.Offset) ^ 2, (T.MaxDistance + T.Offset) ^ 2
				local tblRing = {}
				for _, Anchor in ipairs(tblAnchors) do
					local flDist = FlatDistSqr(Anchor.Pos, vecPlayer)
					if flDist >= flNear and flDist <= flFar then table.insert(tblRing, Anchor) end
				end
				local intTries = 0
				for _, Anchor in ipairs(Shuffle(tblRing)) do
					if intTries >= T.MaxTries then break end
					if not InSafeZone(Anchor.Pos, T.SafeMargin) and not NearTown(Anchor.Pos, tblTowns) then
						local intMin, intMax = self:GetAreaLevel(Anchor.Pos, Anchor.Level)
						local tblFit = {}
						for _, strNPC in ipairs(tblCandidates) do
							if AreaFits(RareLevel(RareInfo(strNPC), ply:GetLevel()), intMin, intMax) then table.insert(tblFit, strNPC) end
						end
						if #tblFit > 0 then
							intTries = intTries + 1
							local vecPos = GroundNear(Anchor.Pos, T.Offset)
							if not InSafeZone(vecPos, T.SafeMargin) and PlayersClear(vecPos, ply, T.MinDistance, T.MaxDistance, T.OtherPlayerDistance) then
								local strNPC = PickWeighted(tblFit)
								local Plan = {Player = ply, NPC = strNPC, Pos = vecPos, Level = RareLevel(RareInfo(strNPC), ply:GetLevel()), AreaMin = intMin, AreaMax = intMax, Towns = tblTowns, Anchors = tblAnchors}
								if Outdoors(vecPos) then return Plan end
								Indoor = Indoor or Plan
							end
						end
					end
				end
			end
		end
		if Indoor then return Indoor end
		return nil, strWhy
	end

	function GM:PlanRareNear(ply, strNPC, intLevel)
		if not IsValid(ply) then return nil, "no player to spawn it near" end
		local tblRare = RareInfo(strNPC)
		if not tblRare then return nil, "no rare creature called " .. tostring(strNPC) end
		local vecEye = ply:EyePos()
		local flYaw = ply:EyeAngles().y
		local vecPos
		for _, flDist in ipairs({550, 400, 750}) do
			for _, flTurn in ipairs({0, 45, -45, 90, -90, 135, -135, 180}) do
				local vecTry = ply:GetPos() + Angle(0, flYaw + flTurn, 0):Forward() * flDist
				local tr = util.TraceLine({start = vecTry + Vector(0, 0, 96), endpos = vecTry - Vector(0, 0, 256), mask = MASK_NPCSOLID_BRUSHONLY})
				if GoodGround(tr, ply:GetPos().z) and not util.TraceLine({start = vecEye, endpos = tr.HitPos + Vector(0, 0, 40), mask = MASK_SOLID_BRUSHONLY}).Hit then
					vecPos = tr.HitPos + Vector(0, 0, 8)
					break
				end
			end
			if vecPos then break end
		end
		if not vecPos then
			local tr = ply:GetEyeTrace()
			vecPos = tr.HitPos + tr.HitNormal * 16
		end
		local _, tblTowns = CollectAnchors()
		return {Player = ply, NPC = strNPC, Pos = vecPos, Level = math.Clamp(math.floor(intLevel or RareLevel(tblRare, ply:GetLevel())), 1, self.MaxLevel or 150), Dev = true, Towns = tblTowns}
	end

	local function BuildRoute(Plan)
		local T = GAMEMODE.RareTuning
		local tblAnchors = Plan.Anchors or CollectAnchors()
		local tblPoints = {Plan.Pos}
		local flMin, flMax = T.RoamMin ^ 2, T.RoamMax ^ 2
		for _, Anchor in ipairs(Shuffle(table.Copy(tblAnchors))) do
			if #tblPoints > T.RoamPoints then break end
			local flDist = FlatDistSqr(Anchor.Pos, Plan.Pos)
			if flDist >= flMin and flDist <= flMax and math.abs(Anchor.Pos.z - Plan.Pos.z) < 400 and not InSafeZone(Anchor.Pos, T.SafeMargin) and not NearTown(Anchor.Pos, Plan.Towns or {}) then
				local intMin, intMax = GAMEMODE:GetAreaLevel(Anchor.Pos, Anchor.Level)
				if Plan.Dev or AreaFits(Plan.Level, intMin, intMax) then table.insert(tblPoints, Anchor.Pos + Vector(0, 0, 8)) end
			end
		end
		if #tblPoints < 2 then return nil end
		return {Name = "", Points = tblPoints, Mode = "pingpong", Wait = T.RoamWait}
	end

	function GM:SpawnRareCreature(Plan)
		local tblRare, tblNPC = RareInfo(Plan.NPC)
		if not tblRare then return nil end
		local entRare = self:CreateNPC(Plan.NPC, {Position = Plan.Pos, Angle = Angle(0, math.random(0, 359), 0), Level = Plan.Level})
		if not IsValid(entRare) then return nil end
		if entRare:IsNPC() then entRare:SetKeyValue("spawnflags", bit.band(entRare:GetSpawnFlags(), bit.bnot(SF_NPC_WAIT_TILL_SEEN))) end
		entRare.UD_RareCreature = true
		entRare.UD_RareName = tblNPC.PrintName
		if tblNPC.RenderAlpha then
			entRare:SetRenderMode(RENDERMODE_TRANSCOLOR)
			local clr = entRare:GetColor()
			entRare:SetColor(Color(clr.r, clr.g, clr.b, tblNPC.RenderAlpha))
		end
		local flNow = CurTime()
		self.RareCooldowns[Plan.NPC] = flNow + (tblRare.Cooldown or self.RareTuning.RareCooldown)
		local State = {Ent = entRare, NPC = Plan.NPC, Player = Plan.Player, Started = flNow, LastEngaged = flNow, LastThink = flNow, Dev = Plan.Dev, Route = BuildRoute(Plan)}
		self.ActiveRare = State
		if IsValid(Plan.Player) and tblRare.Hint then
			self:Announce(string.format(tblRare.Hint, Compass(Plan.Player:GetPos(), entRare:GetPos())), Color(215, 190, 150), tblRare.Sound, Plan.Player)
		end
		return State
	end

	function GM:DespawnRare(State, strLine)
		if not State then return end
		local entRare = State.Ent
		if RareAlive(entRare) then
			if strLine then
				for _, ply in ipairs(player.GetAll()) do
					if ply:GetPos():DistToSqr(entRare:GetPos()) < 3000 ^ 2 then self:Announce((entRare.UD_RareName or "The creature") .. strLine, Color(215, 190, 150), nil, ply) end
				end
			end
			for _, entSummon in ipairs(entRare.UD_Summons or {}) do
				if IsValid(entSummon) and not entSummon.UD_Unbound then entSummon:Remove() end
			end
			local Effect = EffectData()
			Effect:SetOrigin(entRare:GetPos())
			Effect:SetScale(40)
			Effect:SetMagnitude(40)
			util.Effect("ThumperDust", Effect, true, true)
			entRare:Remove()
		end
		State.Done = true
		if self.ActiveRare == State then self.ActiveRare = nil end
	end

	function GM:RareThink(State)
		if not State or State.Done then return true end
		local flNow = CurTime()
		State.LastThink = flNow
		local entRare = State.Ent
		if not RareAlive(entRare) then
			State.Done = true
			if self.ActiveRare == State then self.ActiveRare = nil end
			return true
		end
		local T = self.RareTuning
		if entRare:IsNPC() then
			for _, ent in ipairs(ents.FindInSphere(entRare:GetPos(), T.PeaceRange)) do
				if ent ~= entRare and ent:IsNPC() and ent.Race ~= entRare.Race then
					if ent:Disposition(entRare) ~= D_NU then ent:AddEntityRelationship(entRare, D_NU, 99) end
					if entRare:Disposition(ent) ~= D_NU then entRare:AddEntityRelationship(ent, D_NU, 99) end
					if ent:GetEnemy() == entRare then ent:SetEnemy(NULL) end
					if entRare:GetEnemy() == ent then entRare:SetEnemy(NULL) end
				end
			end
		end
		local entEnemy = entRare:GetEnemy()
		local boolFighting = IsValid(entEnemy)
		local boolEngaged = boolFighting or entRare:Health() < entRare:GetMaxHealth()
		if boolEngaged then State.LastEngaged = flNow end
		local vecPos = entRare:GetPos()
		local boolNear = false
		for _, ply in ipairs(player.GetAll()) do
			if ply:GetPos():DistToSqr(vecPos) < T.FarRange ^ 2 then
				boolNear = true
				break
			end
		end
		if boolNear then State.FarSince = nil else State.FarSince = State.FarSince or flNow end
		if State.FarSince and flNow - State.FarSince > T.FarTime then
			self:DespawnRare(State)
			return true
		end
		if not State.Dev and not boolEngaged then
			if flNow - State.LastEngaged > T.IdleTimeout then
				self:DespawnRare(State, " slips away into the trees.")
				return true
			end
			local tblRare = RareInfo(State.NPC)
			if tblRare and not self:SpawnTimeAllows(tblRare.When or 0) then
				self:DespawnRare(State, self:IsNight() and " melts away into the dark." or " slips away with the dawn.")
				return true
			end
		end
		if State.Route and not boolFighting and self.PatrolStep then self:PatrolStep(entRare, State.Route, false) end
		return false
	end

	function GM:CanStartRare()
		if self.ActiveRare and RareAlive(self.ActiveRare.Ent) then return false end
		for _, ply in ipairs(player.GetAll()) do
			if PlayerEligible(ply) and #self:GetRareCandidates(ply) > 0 then return true end
		end
		return false
	end

	function GM:BeginRare()
		local Request = self.RareRequest
		self.RareRequest = nil
		local Plan, strWhy
		if Request and CurTime() - (Request.Time or 0) < 5 then
			Plan = Request.Plan
		else
			if self.ActiveRare and RareAlive(self.ActiveRare.Ent) then return nil end
			Plan, strWhy = self:PlanRareSpawn()
		end
		if not Plan then
			self.RareLastFailure = strWhy
			return nil
		end
		if self.ActiveRare then self:DespawnRare(self.ActiveRare) end
		return self:SpawnRareCreature(Plan)
	end

	local function RegisterRareEvent()
		if not GAMEMODE or not GAMEMODE.RegisterWorldEvent then return end
		GAMEMODE:RegisterWorldEvent("rare_creature", {
			Name = "Rare creature",
			Weight = GAMEMODE.RareTuning.EventWeight,
			Cooldown = GAMEMODE.RareTuning.EventCooldown,
			Major = false,
			CanStart = function() return GAMEMODE:CanStartRare() end,
			Start = function() return GAMEMODE:BeginRare() end,
			Think = function(tblDef, State) return GAMEMODE:RareThink(State) end,
			Stop = function(tblDef, State) GAMEMODE:DespawnRare(State) end,
		})
	end
	hook.Add("UD_RegisterWorldEvents", "UD_RareCreatures", RegisterRareEvent)
	RegisterRareEvent()

	timer.Create("UD_RareWatchdog", 1, 0, function()
		if not GAMEMODE or not GAMEMODE.RareThink then return end
		local State = GAMEMODE.ActiveRare
		if not State then return end
		if not State.SelfDriven and CurTime() - (State.LastThink or 0) < 15 then return end
		State.SelfDriven = true
		local boolOk, Result = pcall(GAMEMODE.RareThink, GAMEMODE, State)
		if not boolOk then
			ErrorNoHalt("[Gravenmark] Rare creature: " .. tostring(Result) .. "\n")
			GAMEMODE:DespawnRare(State)
		elseif Result then
			GAMEMODE:DespawnRare(State)
		end
	end)

	hook.Add("OnNPCKilled", "UD_RareCreatureSlain", function(entNPC, entAttacker)
		if not IsValid(entNPC) or not entNPC.UD_RareCreature or entNPC.UD_RareSlain then return end
		entNPC.UD_RareSlain = true
		if not (IsValid(entAttacker) and entAttacker:IsPlayer()) and IsValid(entNPC.LastPlayerAttacker) then entAttacker = entNPC.LastPlayerAttacker end
		local strKiller = IsValid(entAttacker) and entAttacker:IsPlayer() and entAttacker:Nick() or "Someone"
		local tblNPC = NPCTable(entNPC:GetNWString("npc", ""))
		local strName = entNPC.UD_RareName or "a rare creature"
		if tblNPC and tblNPC.Title then strName = strName .. ", " .. tblNPC.Title end
		GAMEMODE:Announce(strKiller .. " has slain " .. strName .. "!", Color(255, 215, 120), "ambient/levels/citadel/strange_talk5.wav")
		local State = GAMEMODE.ActiveRare
		if State and State.Ent == entNPC then
			State.Done = true
			GAMEMODE.ActiveRare = nil
		end
	end)

	local function Allowed(ply)
		return not IsValid(ply) or ply:IsAdmin()
	end

	concommand.Add("UD_Dev_SummonRare", function(ply, strCommand, tblArgs)
		if not Allowed(ply) then return end
		local function Say(strText)
			if IsValid(ply) then
				ply:PrintMessage(HUD_PRINTCONSOLE, strText)
				ply:ChatPrint(strText)
			else
				print(strText)
			end
		end
		local strArg = tblArgs[1]
		if strArg == "list" then
			for _, strNPC in ipairs(GAMEMODE:GetRareRoster()) do
				local tblRare, tblNPC = RareInfo(strNPC)
				local flLeft = math.max((GAMEMODE.RareCooldowns[strNPC] or 0) - CurTime(), 0)
				print(string.format("  %-16s %-22s levels %3d to %3d  %-10s cooldown %ds", strNPC, tblNPC.PrintName, tblRare.Min, tblRare.Max, WhenNames[tblRare.When or 0] or "?", math.Round(flLeft)))
			end
			local State = GAMEMODE.ActiveRare
			if State and RareAlive(State.Ent) then
				print(string.format("[Gravenmark] Active: %s level %d at %s, idle for %ds", State.NPC, State.Ent:GetNWInt("level", 0), tostring(State.Ent:GetPos()), math.Round(CurTime() - State.LastEngaged)))
			else
				print("[Gravenmark] No rare creature is out." .. (GAMEMODE.RareLastFailure and (" Last failed attempt: " .. GAMEMODE.RareLastFailure .. ".") or ""))
			end
			if IsValid(ply) then ply:ChatPrint("[Gravenmark] Rare creature list printed to the server console.") end
			return
		end
		if strArg == "clear" then
			if GAMEMODE.IsWorldEventRunning and GAMEMODE:IsWorldEventRunning("rare_creature") then GAMEMODE:StopWorldEvent("rare_creature") end
			GAMEMODE:DespawnRare(GAMEMODE.ActiveRare)
			table.Empty(GAMEMODE.RareCooldowns)
			Say("[Gravenmark] Removed the rare creature and reset every rare's cooldown.")
			return
		end
		local plyTarget = IsValid(ply) and ply or nil
		if not plyTarget then
			for _, plyOther in ipairs(player.GetAll()) do
				if plyOther:Alive() then
					plyTarget = plyOther
					break
				end
			end
		end
		if not IsValid(plyTarget) then
			Say("[Gravenmark] Nobody is on the server to spawn a rare creature near.")
			return
		end
		local strNPC = strArg
		if strNPC and strNPC ~= "" and not GAMEMODE:IsRareCreature(strNPC) then
			Say("[Gravenmark] No rare creature called " .. strNPC .. ". Rares: " .. table.concat(GAMEMODE:GetRareRoster(), ", "))
			return
		end
		if not strNPC or strNPC == "" then
			local tblFit = {}
			for _, strName in ipairs(GAMEMODE:GetRareRoster()) do
				if PlayerFits(RareInfo(strName), plyTarget:GetLevel()) then table.insert(tblFit, strName) end
			end
			if #tblFit == 0 then tblFit = GAMEMODE:GetRareRoster() end
			strNPC = tblFit[math.random(#tblFit)]
		end
		local Plan, strWhy = GAMEMODE:PlanRareNear(plyTarget, strNPC, tonumber(tblArgs[2]))
		if not Plan then
			Say("[Gravenmark] Could not summon a rare creature: " .. tostring(strWhy))
			return
		end
		GAMEMODE.RareRequest = {Plan = Plan, Time = CurTime()}
		local boolStarted = false
		if GAMEMODE.StartWorldEvent and GAMEMODE.WorldEvents and GAMEMODE.WorldEvents.rare_creature then
			if GAMEMODE.IsWorldEventRunning and GAMEMODE:IsWorldEventRunning("rare_creature") then GAMEMODE:StopWorldEvent("rare_creature") end
			boolStarted = GAMEMODE:StartWorldEvent("rare_creature", true) and true or false
		end
		if not boolStarted and GAMEMODE.RareRequest then
			local State = GAMEMODE:BeginRare()
			if State then State.SelfDriven = true end
		end
		GAMEMODE.RareRequest = nil
		local State = GAMEMODE.ActiveRare
		if State and RareAlive(State.Ent) and State.NPC == strNPC then
			Say(string.format("[Gravenmark] Summoned %s, level %d, at [%d %d %d]%s. Dev-summoned rares skip the 10-minute and time-of-day despawns. Remove it with UD_Dev_SummonRare clear.", State.Ent.UD_RareName or strNPC, State.Ent:GetNWInt("level", 0), State.Ent:GetPos().x, State.Ent:GetPos().y, State.Ent:GetPos().z, boolStarted and " through the world event" or ""))
		else
			Say("[Gravenmark] The rare creature did not spawn. Check the console for errors.")
		end
	end)
end
