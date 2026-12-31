GM.MeleeAI = {
	Interval = 0.25,
	Reach = 75,
	ReachHeight = 70,
	RepathDistance = 80,
	RepathDelay = 0.5,
	ChaseRange = 2500,
	StuckTime = 6,
	StuckMove = 48,
	Classes = {"npc_citizen"},
}

GM.RangedAI = {
	Range = 1400,
	MinRange = 160,
	Interval = 2.4,
	Windup = 0.7,
	Speed = 1900,
	Lead = 0.5,
	Spread = 14,
	HitRadius = 38,
	HitHeight = 44,
	Arc = 0.03,
	StuckTime = 8,
	DrawSounds = {"physics/wood/wood_strain2.wav", "physics/wood/wood_strain3.wav", "physics/wood/wood_strain4.wav"},
	ReleaseSound = "weapons/iceaxe/iceaxe_swing1.wav",
	HitSounds = {"weapons/crossbow/hitbod1.wav", "weapons/crossbow/hitbod2.wav"},
	MissSound = "weapons/crossbow/hit1.wav",
	ArrowModel = "models/crossbow_bolt.mdl",
	ArrowColor = Color(125, 88, 52),
	ArrowScale = 0.8,
}

if CLIENT then
	local Arrows = {}

	local function RemoveArrow(intID)
		local Arrow = Arrows[intID]
		if Arrow and IsValid(Arrow.Model) then Arrow.Model:Remove() end
		Arrows[intID] = nil
	end

	net.Receive("UD_NPCArrow", function()
		local Settings = GAMEMODE.RangedAI
		local intID = net.ReadUInt(16)
		local vecStart, vecEnd = net.ReadVector(), net.ReadVector()
		local flFlight = math.max(net.ReadFloat(), 0.05)
		local boolStick = net.ReadBool()
		RemoveArrow(intID)
		local entModel = ClientsideModel(Settings.ArrowModel, RENDERGROUP_OPAQUE)
		if not IsValid(entModel) then return end
		entModel:SetModelScale(Settings.ArrowScale)
		entModel:SetColor(Settings.ArrowColor)
		entModel:SetPos(vecStart)
		entModel:SetAngles((vecEnd - vecStart):Angle())
		Arrows[intID] = {Model = entModel, Start = vecStart, End = vecEnd, Born = CurTime(), Flight = flFlight, Stick = boolStick}
	end)

	net.Receive("UD_NPCArrowHit", function()
		RemoveArrow(net.ReadUInt(16))
	end)

	hook.Add("Think", "UD_NPCArrows", function()
		local Settings = GAMEMODE.RangedAI
		local flNow = CurTime()
		for intID, Arrow in pairs(Arrows) do
			if not IsValid(Arrow.Model) then
				Arrows[intID] = nil
			elseif Arrow.RemoveAt then
				if flNow >= Arrow.RemoveAt then RemoveArrow(intID) end
			else
				local flProgress = (flNow - Arrow.Born) / Arrow.Flight
				local vecPath = Arrow.End - Arrow.Start
				if flProgress >= 1 then
					if Arrow.Stick then
						Arrow.Model:SetPos(Arrow.End - vecPath:GetNormalized() * 8)
						Arrow.Model:SetAngles(vecPath:Angle())
						Arrow.RemoveAt = flNow + Settings.StuckTime
					else
						RemoveArrow(intID)
					end
				else
					local flLength = vecPath:Length()
					local vecPos = Arrow.Start + vecPath * flProgress
					vecPos.z = vecPos.z + math.sin(flProgress * math.pi) * flLength * Settings.Arc
					local vecDir = Vector(vecPath.x, vecPath.y, vecPath.z + math.cos(flProgress * math.pi) * math.pi * flLength * Settings.Arc)
					Arrow.Model:SetPos(vecPos)
					Arrow.Model:SetAngles(vecDir:Angle())
				end
			end
		end
	end)

	return
end

util.AddNetworkString("UD_NPCArrow")
util.AddNetworkString("UD_NPCArrowHit")

local ArrowID = 0

local function DriveMelee(entNPC, entEnemy, Settings)
	local vecEnemy = entEnemy:GetPos()
	local vecTo = vecEnemy - entNPC:GetPos()
	local flDist = vecTo:Length2D()
	if flDist > Settings.ChaseRange then return end
	entNPC:UpdateEnemyMemory(entEnemy, vecEnemy)

	local flBulk = math.max((entEnemy:OBBMaxs().x - entEnemy:OBBMins().x) * 0.5 - 16, 0)
	if flDist - flBulk <= Settings.Reach and math.abs(vecTo.z) < Settings.ReachHeight then
		entNPC.UD_ChaseTarget = nil
		entNPC.UD_ChaseLastPos = nil
		if entNPC:IsCurrentSchedule(SCHED_MELEE_ATTACK1) then return end
		entNPC:SetSchedule(SCHED_MELEE_ATTACK1)
		return
	end

	if entEnemy:IsPlayer() and entNPC.Position and not entNPC.DontReturn and not entNPC.UD_CineActor and GAMEMODE.SendNPCHome then
		local flNow = CurTime()
		local vecNPC = entNPC:GetPos()
		if not entNPC.UD_ChaseLastPos or flNow - (entNPC.UD_ChaseSeen or 0) > 1 or vecNPC:DistToSqr(entNPC.UD_ChaseLastPos) > Settings.StuckMove ^ 2 then
			entNPC.UD_ChaseLastPos = vecNPC
			entNPC.UD_ChaseMovedAt = flNow
		elseif flNow - (entNPC.UD_ChaseMovedAt or flNow) > Settings.StuckTime and GAMEMODE:SendNPCHome(entNPC) then
			entNPC.UD_ChaseLastPos = nil
			entNPC.UD_ChaseTarget = nil
			return
		end
		entNPC.UD_ChaseSeen = flNow
	end

	if entNPC:IsCurrentSchedule(SCHED_FORCED_GO_RUN) and entNPC.UD_ChaseTarget then
		if CurTime() < (entNPC.UD_NextRepath or 0) then return end
		if entNPC.UD_ChaseTarget:DistToSqr(vecEnemy) < Settings.RepathDistance ^ 2 then return end
	end
	entNPC.UD_ChaseTarget = vecEnemy
	entNPC.UD_NextRepath = CurTime() + Settings.RepathDelay
	entNPC:SetLastPosition(vecEnemy)
	entNPC:SetSchedule(SCHED_FORCED_GO_RUN)
end

local function RangedValue(tblRanged, strKey)
	if tblRanged[strKey] ~= nil then return tblRanged[strKey] end
	return GAMEMODE.RangedAI[strKey]
end

local function FaceEnemy(entNPC, entEnemy)
	local flYaw = (entEnemy:GetPos() - entNPC:GetPos()):Angle().y
	if entNPC.UD_Planted then
		entNPC:SetAngles(Angle(0, flYaw, 0))
	else
		entNPC:SetIdealYawAndUpdate(flYaw)
	end
end

local function HitArrow(entNPC, entEnemy, vecAim, vecDir, intID)
	local Settings = GAMEMODE.RangedAI
	net.Start("UD_NPCArrowHit")
	net.WriteUInt(intID, 16)
	net.Broadcast()
	local Damage = DamageInfo()
	Damage:SetAttacker(entNPC)
	Damage:SetInflictor(entNPC)
	Damage:SetDamage(1)
	Damage:SetDamageType(DMG_BULLET)
	Damage:SetDamagePosition(vecAim)
	Damage:SetDamageForce(vecDir * 200)
	entNPC.UD_RangedHit = true
	entEnemy:TakeDamageInfo(Damage)
	entNPC.UD_RangedHit = nil
	sound.Play(Settings.HitSounds[math.random(#Settings.HitSounds)], vecAim, 75, math.random(95, 105), 1)
	local Effect = EffectData()
	Effect:SetOrigin(vecAim)
	Effect:SetNormal(-vecDir)
	util.Effect("BloodImpact", Effect, true, true)
end

local function FireArrow(entNPC, entEnemy, tblRanged)
	local Settings = GAMEMODE.RangedAI
	local vecStart = entNPC:EyePos() + entNPC:GetForward() * 12 - Vector(0, 0, 8)
	local vecAim = entEnemy:WorldSpaceCenter() + Vector(0, 0, 6)
	local flSpeed = RangedValue(tblRanged, "Speed")
	local flDist = vecStart:Distance(vecAim)
	vecAim = vecAim + entEnemy:GetVelocity() * (flDist / flSpeed) * RangedValue(tblRanged, "Lead")
	vecAim = vecAim + VectorRand() * RangedValue(tblRanged, "Spread") * flDist / 1000
	local vecDir = (vecAim - vecStart):GetNormalized()

	local trBlock = util.TraceLine({start = vecStart, endpos = vecAim, mask = MASK_SOLID_BRUSHONLY})
	local vecEnd, boolStick = trBlock.HitPos, trBlock.Hit
	if not trBlock.Hit then
		local trBeyond = util.TraceLine({start = vecAim, endpos = vecAim + vecDir * 700, mask = MASK_SOLID_BRUSHONLY})
		vecEnd, boolStick = trBeyond.HitPos, trBeyond.Hit
	end

	ArrowID = ArrowID % 65535 + 1
	local intID = ArrowID
	local flToEnd = vecStart:Distance(vecEnd) / flSpeed
	net.Start("UD_NPCArrow")
	net.WriteUInt(intID, 16)
	net.WriteVector(vecStart)
	net.WriteVector(vecEnd)
	net.WriteFloat(flToEnd)
	net.WriteBool(boolStick)
	net.Broadcast()
	entNPC:EmitSound(Settings.ReleaseSound, 75, math.random(118, 132))

	local function Thud()
		if boolStick then sound.Play(Settings.MissSound, vecEnd, 70, math.random(95, 110), 1) end
	end
	if trBlock.Hit then
		timer.Simple(flToEnd, Thud)
		return
	end
	timer.Simple(vecStart:Distance(vecAim) / flSpeed, function()
		if IsValid(entNPC) and entNPC:Health() > 0 and IsValid(entEnemy) and entEnemy:Health() > 0 and (not entEnemy:IsPlayer() or entEnemy:Alive()) then
			local vecCenter = entEnemy:WorldSpaceCenter()
			local vecFlat = Vector(vecCenter.x - vecAim.x, vecCenter.y - vecAim.y, 0)
			if vecFlat:Length() <= Settings.HitRadius and math.abs(vecCenter.z - vecAim.z) <= Settings.HitHeight then
				HitArrow(entNPC, entEnemy, vecAim, vecDir, intID)
				return
			end
		end
		timer.Simple(math.max(flToEnd - vecStart:Distance(vecAim) / flSpeed, 0), Thud)
	end)
end

local function TryShoot(entNPC, entEnemy, tblRanged)
	if CurTime() < (entNPC.UD_NextShot or 0) then return end
	local flWindup = RangedValue(tblRanged, "Windup")
	entNPC.UD_NextShot = CurTime() + RangedValue(tblRanged, "Interval") * math.Rand(0.85, 1.15)
	entNPC.UD_HoldUntil = CurTime() + flWindup + 0.15
	if not entNPC.UD_Planted then entNPC:StopMoving() end
	local tblDraw = GAMEMODE.RangedAI.DrawSounds
	entNPC:EmitSound(tblDraw[math.random(#tblDraw)], 65, math.random(130, 150))
	timer.Simple(flWindup, function()
		if not IsValid(entNPC) or entNPC:Health() <= 0 or not IsValid(entEnemy) or entEnemy:Health() <= 0 then return end
		if entEnemy:IsPlayer() and not entEnemy:Alive() then return end
		if not entNPC:Visible(entEnemy) then return end
		FaceEnemy(entNPC, entEnemy)
		FireArrow(entNPC, entEnemy, tblRanged)
	end)
end

local function SetArcherStill(entNPC, boolStill)
	if (entNPC.UD_ArcherStill or false) == boolStill then return end
	entNPC.UD_ArcherStill = boolStill
	if boolStill then
		entNPC:StopMoving()
		entNPC:ClearSchedule()
		entNPC:CapabilitiesRemove(CAP_MOVE_GROUND)
	else
		entNPC:CapabilitiesAdd(CAP_MOVE_GROUND)
	end
end

local function PlantArcher(entNPC)
	if entNPC.UD_Planted or not entNPC:IsOnGround() then return end
	SetArcherStill(entNPC, true)
	entNPC:SetMoveType(MOVETYPE_NONE)
	entNPC.UD_Planted = true
end

local function DriveRanged(entNPC, entEnemy, tblRanged)
	local flDist = entNPC:GetPos():Distance(entEnemy:GetPos())
	if not tblRanged.Hold and flDist <= RangedValue(tblRanged, "MinRange") then
		SetArcherStill(entNPC, false)
		return false
	end
	local boolCanShoot = flDist <= RangedValue(tblRanged, "Range") and entNPC:Visible(entEnemy)
	if tblRanged.Hold then
		entNPC:UpdateEnemyMemory(entEnemy, entEnemy:GetPos())
		FaceEnemy(entNPC, entEnemy)
		if boolCanShoot then TryShoot(entNPC, entEnemy, tblRanged) end
		return true
	end
	if not boolCanShoot then
		SetArcherStill(entNPC, false)
		return false
	end
	entNPC:UpdateEnemyMemory(entEnemy, entEnemy:GetPos())
	entNPC.UD_ChaseTarget = nil
	SetArcherStill(entNPC, true)
	FaceEnemy(entNPC, entEnemy)
	TryShoot(entNPC, entEnemy, tblRanged)
	return true
end

timer.Create("UD_MeleeAI", 0.25, 0, function()
	if not GAMEMODE or not GAMEMODE.MeleeAI then return end
	local Settings = GAMEMODE.MeleeAI
	local flNow = CurTime()
	for _, strClass in ipairs(Settings.Classes) do
		for _, entNPC in ipairs(ents.FindByClass(strClass)) do
			if entNPC.Name and not entNPC.Invincible and entNPC:Health() > 0 then
				local tblNPC = NPCTable(entNPC.Name)
				local tblRanged = tblNPC and tblNPC.Ranged
				if tblRanged then
					if tblRanged.Hold then
						PlantArcher(entNPC)
					elseif entNPC.HasTask then
						SetArcherStill(entNPC, false)
					end
				end
				if not entNPC.HasTask and flNow >= (entNPC.UD_HoldUntil or 0) then
					local entEnemy = entNPC:GetEnemy()
					if IsValid(entEnemy) and entEnemy:Health() > 0 and (not entEnemy:IsPlayer() or entEnemy:Alive()) then
						if not (tblRanged and DriveRanged(entNPC, entEnemy, tblRanged)) and not entNPC.UD_Planted then
							DriveMelee(entNPC, entEnemy, Settings)
						end
					else
						entNPC.UD_ChaseTarget = nil
						if tblRanged and not tblRanged.Hold then SetArcherStill(entNPC, false) end
					end
				end
			end
		end
	end
end)
