AddCSLuaFile("cl_init.lua")
AddCSLuaFile("shared.lua")
include("shared.lua")

local PerceiveInterval = 0.25
local ArriveDistance = 48
local GroundMask = bit.bor(MASK_NPCSOLID_BRUSHONLY, MASK_WATER)

local function Pick(Value)
	if istable(Value) then return Value[math.random(#Value)] end
	return Value
end

local function Range(Value, flDefault)
	if istable(Value) then return math.Rand(Value[1] or flDefault, Value[2] or Value[1] or flDefault) end
	return tonumber(Value) or flDefault
end

local function FlatDistance(vecA, vecB)
	return math.sqrt((vecA.x - vecB.x) ^ 2 + (vecA.y - vecB.y) ^ 2)
end

local function GroundAt(vecPos)
	local tr = util.TraceLine({start = vecPos + Vector(0, 0, 96), endpos = vecPos - Vector(0, 0, 256), mask = GroundMask})
	if not tr.Hit or tr.StartSolid or tr.HitNormal.z < 0.6 then return end
	if bit.band(util.PointContents(tr.HitPos - Vector(0, 0, 2)), MASK_WATER) ~= 0 then return end
	return tr.HitPos
end

local function Targetable(ent)
	if not IsValid(ent) or ent:Health() <= 0 then return false end
	if ent:IsPlayer() then
		return ent:Alive() and not ent:IsFlagSet(FL_NOTARGET) and ent:GetMoveType() ~= MOVETYPE_NOCLIP
	end
	return true
end

function ENT:Initialize()
	local strModel = self:GetModel()
	if not strModel or strModel == "" then self:SetModel("models/antlion.mdl") end
	if self:Health() <= 0 then self:SetHealth(100) end
	self.UD_Animal = true
	self.DontReturn = true
	self.UD_Born = CurTime()
	self.UD_State = "idle"
	self.UD_StateStart = CurTime()
	self.UD_Relations = {}
	self.UD_NextPerceive = 0
	self.UD_StuckTime = 0
end

function ENT:SetupAnimal()
	local tblNPC = NPCTable(self.Name or self:GetNWString("npc", ""))
	if not tblNPC then
		if CurTime() - (self.UD_Born or 0) < 1 then return end
		tblNPC = {}
	end
	local tblConfig = GAMEMODE:BuildAnimalConfig(tblNPC.Animal)
	if self.UD_TryTemperament then tblConfig.Temperament = self.UD_TryTemperament end
	if self.UD_TryModel and self.UD_TryModel ~= self:GetModel() then self:SetModel(self.UD_TryModel) end
	self.UD_Config = tblConfig
	self.UD_Leash = tblNPC.DistanceRetreat or tblConfig.Leash
	self.UD_Home = self.Position or self:GetPos()
	if tblConfig.Scale ~= 1 then self:SetModelScale(tblConfig.Scale, 0) end
	if tblConfig.Skin then self:SetSkin(istable(tblConfig.Skin) and tblConfig.Skin[math.random(#tblConfig.Skin)] or tblConfig.Skin) end
	if tblConfig.Material then self:SetMaterial(tblConfig.Material) end
	self:ApplyHull()
	self.loco:SetStepHeight(tblConfig.StepHeight)
	self.loco:SetJumpHeight(tblConfig.JumpHeight)
	self.loco:SetAcceleration(tblConfig.Acceleration)
	self.loco:SetDeceleration(tblConfig.Acceleration * 1.5)
	self.loco:SetMaxYawRate(tblConfig.TurnRate or 300)
	self.loco:SetDeathDropHeight(400)
	self.UD_Seq = GAMEMODE:ResolveAnimalAnims(self, tblConfig.Anim)
	self.UD_Ready = true
	self.UD_NextWander = CurTime() + Range(tblConfig.WanderDelay, 8) * 0.5
	self.UD_NextIdleSound = CurTime() + Range(tblConfig.IdleSoundDelay, 12)
	self:PlaySeq(self.UD_Seq.Idle, 1, true)
	if IsValid(self.UD_PendingEnemy) then
		local entPending = self.UD_PendingEnemy
		self.UD_PendingEnemy = nil
		self:SetEnemy(entPending)
	end
end

function ENT:ApplyHull()
	local tblHull = self.UD_Config.Hull
	local flScale = self:GetModelScale() or 1
	local vecMin, vecMax = self:GetModelBounds()
	local flRadius, flHeight
	if tblHull then
		flRadius, flHeight = tblHull[1], tblHull[2]
	else
		flRadius = math.Clamp(math.min(vecMax.x - vecMin.x, vecMax.y - vecMin.y) * 0.5 * flScale, 8, 48)
		flHeight = math.Clamp((vecMax.z - math.max(vecMin.z, 0)) * flScale, 16, 120)
	end
	self:SetCollisionBounds(Vector(-flRadius, -flRadius, 0), Vector(flRadius, flRadius, flHeight))
	self.UD_Radius = flRadius
	self.UD_Height = flHeight
	self.UD_Reach = math.max(math.max(vecMax.x - vecMin.x, vecMax.y - vecMin.y) * 0.5 * flScale, flRadius)
end

function ENT:PlaySeq(intSeq, flRate, boolRestart)
	if not intSeq or intSeq < 0 then return end
	if self.UD_CurSeq ~= intSeq or boolRestart then
		self:ResetSequence(intSeq)
		self:SetCycle(0)
		self.UD_CurSeq = intSeq
	elseif self:GetCycle() >= 1 then
		self:SetCycle(0)
	end
	self:SetPlaybackRate(flRate or 1)
end

function ENT:PlayAction(intSeq, flRate, boolHalt)
	if not intSeq or intSeq < 0 then return 0 end
	flRate = flRate or 1
	self:PlaySeq(intSeq, flRate, true)
	local flDuration = math.max(self:SequenceDuration(intSeq) or 0.5, 0.1) / flRate
	self.UD_ActionUntil = CurTime() + flDuration
	if boolHalt then self.UD_HaltUntil = self.UD_ActionUntil end
	return flDuration
end

function ENT:UpdateLocomotionAnim()
	if (self.UD_ActionUntil or 0) > CurTime() then return end
	local C = self.UD_Config
	local flSpeed = self.loco:GetVelocity():Length2D()
	if flSpeed < 10 then
		self:PlaySeq(self.UD_Seq.Idle, 1)
		return
	end
	local boolRun = flSpeed > (C.WalkSpeed + C.RunSpeed) * 0.5
	local intSeq = boolRun and self.UD_Seq.Run or self.UD_Seq.Walk
	local flGround = (self:GetSequenceGroundSpeed(intSeq) or 0) * (self:GetModelScale() or 1)
	self:PlaySeq(intSeq, flGround > 1 and math.Clamp(flSpeed / flGround, 0.5, 2) or 1)
	if self:LookupPoseParameter("move_x") >= 0 then self:SetPoseParameter("move_x", 1) end
	if self:LookupPoseParameter("move_yaw") >= 0 then self:SetPoseParameter("move_yaw", 0) end
end

function ENT:BodyUpdate()
	self:FrameAdvance()
end

function ENT:EmitPick(Sound, intLevel)
	local strSound = Pick(Sound)
	if not strSound then return end
	local C = self.UD_Config or {}
	self:EmitSound(strSound, intLevel or C.SoundLevel or 75, math.Round(Range(C.SoundPitch, 100)))
end

function ENT:SetAnimalState(strState)
	if self.UD_State == strState then return end
	self.UD_State = strState
	self.UD_StateStart = CurTime()
	self.UD_StuckTime = 0
	self.UD_DetourUntil = nil
	self.UD_PathGoal = nil
	self.UD_LastCheckPos = nil
end

function ENT:Halt()
	self.loco:SetDesiredSpeed(0)
end

function ENT:MoveTowards(vecGoal, flSpeed)
	self.loco:SetDesiredSpeed(flSpeed)
	local flNow = CurTime()
	if self.UD_DetourUntil and self.UD_DetourUntil > flNow then
		self.loco:Approach(self.UD_DetourGoal, 1)
		self.loco:FaceTowards(self.UD_DetourGoal)
	elseif navmesh.IsLoaded() and self:FollowPath(vecGoal) then
	else
		self.loco:Approach(vecGoal, 1)
		self.loco:FaceTowards(vecGoal)
	end
	self:CheckStuck(vecGoal)
end

function ENT:FollowPath(vecGoal)
	self.UD_Path = self.UD_Path or Path("Follow")
	local path = self.UD_Path
	if not self.UD_PathGoal or self.UD_PathGoal:DistToSqr(vecGoal) > 64 ^ 2 or path:GetAge() > 1 then
		path:SetMinLookAheadDistance(200)
		path:SetGoalTolerance(20)
		if not path:Compute(self, vecGoal) then
			self.UD_PathGoal = nil
			return false
		end
		self.UD_PathGoal = vecGoal
	end
	if not path:IsValid() then return false end
	path:Update(self)
	return true
end

function ENT:CheckStuck(vecGoal)
	local flNow = CurTime()
	if flNow < (self.UD_NextStuckCheck or 0) then return end
	self.UD_NextStuckCheck = flNow + 0.5
	local vecPos = self:GetPos()
	local flMoved = self.UD_LastCheckPos and FlatDistance(vecPos, self.UD_LastCheckPos) or 999
	self.UD_LastCheckPos = vecPos
	if flMoved < math.max(self.loco:GetDesiredSpeed() * 0.1, 6) then
		self.UD_StuckTime = (self.UD_StuckTime or 0) + 0.5
	else
		self.UD_StuckTime = 0
		return
	end
	if self.UD_StuckTime < 1 then return end
	if self.loco:IsOnGround() then self.loco:Jump() end
	local angDir = (vecGoal - vecPos):Angle()
	angDir.p = 0
	angDir:RotateAroundAxis(Vector(0, 0, 1), math.random() < 0.5 and -70 or 70)
	self.UD_DetourGoal = vecPos + angDir:Forward() * 160
	self.UD_DetourUntil = flNow + 1.2
end

function ENT:CanSee(ent)
	local tr = util.TraceLine({start = self:GetPos() + Vector(0, 0, (self.UD_Height or 32) * 0.8), endpos = ent:EyePos(), filter = {self, ent}, mask = MASK_BLOCKLOS})
	return not tr.Hit
end

function ENT:Hates(ply)
	local C = self.UD_Config
	if self:Disposition(ply) ~= D_HT then return false end
	return ply:GetLevel() - self:GetNWInt("level", 1) <= C.IgnoreLevelGap
end

function ENT:FindPlayer(flRange, boolHostile)
	local entBest, flBest = nil, flRange * flRange
	local vecPos = self:GetPos()
	for _, ply in ipairs(player.GetAll()) do
		if Targetable(ply) and (not boolHostile or self:Hates(ply)) then
			local flDist = ply:GetPos():DistToSqr(vecPos)
			if flDist < flBest and (not boolHostile or self:CanSee(ply)) then entBest, flBest = ply, flDist end
		end
	end
	return entBest, entBest and math.sqrt(flBest)
end

function ENT:FindCineFoe()
	local entBest, flBest = nil, 2500 * 2500
	local vecPos = self:GetPos()
	for ent, intRelation in pairs(self.UD_Relations or {}) do
		if intRelation == D_HT and IsValid(ent) and ent.UD_CineActor and not ent:IsPlayer() and ent:Health() > 0 then
			local flDist = vecPos:DistToSqr(ent:GetPos())
			if flDist < flBest then entBest, flBest = ent, flDist end
		end
	end
	return entBest
end

function ENT:Perceive()
	local C = self.UD_Config
	if self:GetNWInt("Health", 0) ~= self:Health() then self:SetNWInt("Health", math.max(self:Health(), 0)) end
	local strState = self.UD_State
	if self.UD_Patrolling and not IsValid(self.UD_Enemy) and (strState == "idle" or strState == "wander" or strState == "goto") then self.UD_Home = self:GetPos() end
	if self.UD_CineActor and not self.UD_CineHeld and C.Temperament ~= "skittish" and not IsValid(self.UD_Enemy) and (strState == "idle" or strState == "wander" or strState == "goto" or strState == "warn") then
		local entFoe = self:FindCineFoe()
		if entFoe then
			self:SetEnemy(entFoe)
			return
		end
	end
	if strState == "return" and self.UD_Evading then return end
	if C.FleeHealth > 0 and not self.UD_FledOnce and strState == "chase" and Targetable(self.UD_Enemy) and self:Health() <= self:GetMaxHealth() * C.FleeHealth then
		self.UD_FledOnce = true
		self.UD_FleeResume = true
		self:StartFlee(self.UD_Enemy)
		return
	end
	if strState ~= "idle" and strState ~= "wander" and strState ~= "goto" and strState ~= "warn" and strState ~= "return" then return end
	local strTemper = C.Temperament
	if strTemper == "skittish" then
		local ply = self:FindPlayer(C.FleeRange, false)
		if ply then self:StartFlee(ply) end
	elseif strTemper == "predator" then
		local ply = self:FindPlayer(C.AggroRange, true)
		if ply then self:SetEnemy(ply) end
	elseif strTemper == "territorial" then
		local ply, flDist = self:FindPlayer(C.WarnRange, true)
		if ply then
			if flDist <= C.AggroRange then
				self:SetEnemy(ply)
			elseif strState ~= "warn" then
				self:StartWarn(ply)
			end
		end
	end
end

function ENT:PickWanderSpot()
	local C = self.UD_Config
	for _ = 1, 6 do
		local vecTry = self.UD_Home + Angle(0, math.random(0, 359), 0):Forward() * math.Rand(C.WanderRadius * 0.3, C.WanderRadius)
		local vecGround = GroundAt(vecTry)
		if vecGround and math.abs(vecGround.z - self.UD_Home.z) < 160 then return vecGround end
	end
end

function ENT:PickFleeSpot(entFrom)
	local vecPos = self:GetPos()
	local vecAway = IsValid(entFrom) and (vecPos - entFrom:GetPos()) or (vecPos - self.UD_Home)
	vecAway.z = 0
	if vecAway:LengthSqr() < 1 then vecAway = Angle(0, math.random(0, 359), 0):Forward() end
	local angAway = vecAway:Angle()
	for _, flTurn in ipairs({0, 30, -30, 60, -60, 95, -95, 130, -130}) do
		local angTry = Angle(0, angAway.y + flTurn, 0)
		local vecGround = GroundAt(vecPos + angTry:Forward() * 420)
		if vecGround then
			local tr = util.TraceLine({start = vecPos + Vector(0, 0, 24), endpos = vecGround + Vector(0, 0, 24), filter = self, mask = MASK_NPCSOLID_BRUSHONLY})
			if tr.Fraction > 0.6 then return vecGround end
		end
	end
	return self.UD_Home
end

function ENT:StartWarn(ent)
	self.UD_WarnTarget = ent
	self:SetAnimalState("warn")
	if self.UD_Seq.Alert ~= self.UD_Seq.Idle then self:PlayAction(self.UD_Seq.Alert, 1) end
	self:EmitPick(self.UD_Config.Sounds.Alert)
end

function ENT:StartFlee(ent)
	local C = self.UD_Config
	self.UD_FleeFrom = ent
	self.UD_FleeUntil = CurTime() + C.FleeTime
	self.UD_FleeGoal = nil
	self:SetAnimalState("flee")
	self:EmitPick(C.Sounds.Flee)
end

function ENT:CallPack(ent)
	local C = self.UD_Config
	if C.PackRange <= 0 then return end
	local strPack = C.Pack or self.Name
	for _, entOther in ipairs(ents.FindInSphere(self:GetPos(), C.PackRange)) do
		if entOther ~= self and entOther.UD_Animal and entOther.UD_Ready and not entOther.UD_Dead and not entOther.UD_CineHeld and not IsValid(entOther.UD_Enemy) and (entOther.UD_Config.Pack or entOther.Name) == strPack then
			entOther:SetEnemy(ent, true)
		end
	end
end

function ENT:HealFull()
	self:SetHealth(self:GetMaxHealth())
	self:SetNWInt("Health", self:Health())
	self.UD_DamageMod = nil
	self.UD_AbilityDone = nil
	self.UD_AbilityNext = nil
	self.UD_FledOnce = nil
	self.UD_HitAt = nil
	self:SetNWBool("UD_Enraged", false)
	self.FirstPlayerAttacker = nil
	self.LastPlayerAttacker = nil
	for _, ply in ipairs(player.GetAll()) do
		if ply.EntityDamageData then ply.EntityDamageData[self] = nil end
	end
end

function ENT:LoseEnemy()
	self.UD_Enemy = nil
	self.UD_FleeResume = nil
	self.UD_Evading = false
	if FlatDistance(self:GetPos(), self.UD_Home) > math.max(self.UD_Config.WanderRadius, 200) then
		self:SetAnimalState("return")
	else
		self:HealFull()
		self:SetAnimalState("idle")
	end
end

function ENT:Evade()
	self.UD_Enemy = nil
	self.UD_FleeResume = nil
	self.UD_Evading = true
	self:SetAnimalState("return")
end

function ENT:StartAttack()
	local C = self.UD_Config
	local A = C.Attack
	local tblSeqs = self.UD_Seq.Attack
	local intSeq = tblSeqs[math.random(#tblSeqs)]
	local flDuration = math.max(self:SequenceDuration(intSeq) or 0.8, 0.3)
	local flRate = flDuration > A.MaxSwing and flDuration / A.MaxSwing or 1
	local flSwing = flDuration / flRate
	local flNow = CurTime()
	self:PlayAction(intSeq, flRate)
	self.UD_HitAt = flNow + flSwing * math.Clamp(A.HitTime, 0.05, 0.95)
	self.UD_SwingEnd = flNow + flSwing
	self.UD_NextAttack = flNow + math.max(A.Interval, flSwing)
	self:EmitPick(C.Sounds.Attack)
	self:SetAnimalState("attack")
end

function ENT:CreatureDamage(entVictim)
	local tblNPC = NPCTable(self:GetNWString("npc", "")) or {}
	return math.max(math.Round(GAMEMODE:GetNPCHitDamage(tblNPC, self:GetNWInt("level", 1)) * GAMEMODE:GetNPCDamageMod(self, tblNPC)), 1)
end

function ENT:ResolveHit()
	local A = self.UD_Config.Attack
	local entEnemy = self.UD_Enemy
	if not Targetable(entEnemy) then return end
	local vecTo = entEnemy:GetPos() - self:GetPos()
	local flDist = vecTo:Length2D()
	local vecDir = Vector(vecTo.x, vecTo.y, 0):GetNormalized()
	if flDist > (A.Range + self.UD_Reach) * 1.25 or math.abs(vecTo.z) > 90 or (flDist > self.UD_Radius + 16 and self:GetForward():Dot(vecDir) < A.Cone) then
		self:EmitPick(A.MissSound)
		return
	end
	local dmg = DamageInfo()
	dmg:SetAttacker(self)
	dmg:SetInflictor(self)
	dmg:SetDamageType(DMG_SLASH)
	dmg:SetDamagePosition(entEnemy:WorldSpaceCenter())
	dmg:SetDamageForce(vecDir * 100)
	local flOldMod = self.UD_DamageMod
	self.UD_DamageMod = (flOldMod or 1) * (A.Damage or 1)
	dmg:SetDamage(entEnemy:IsPlayer() and 1 or self:CreatureDamage(entEnemy))
	entEnemy:TakeDamageInfo(dmg)
	self.UD_DamageMod = flOldMod
	self:EmitPick(A.HitSound)
	if (A.Knockback or 0) > 0 and entEnemy:IsPlayer() then
		entEnemy:SetVelocity(vecDir * A.Knockback + Vector(0, 0, A.Knockback * 0.3))
	end
end

function ENT:State_idle(flNow)
	local C = self.UD_Config
	self:Halt()
	if self.UD_CineHeld or self.UD_Patrolling or flNow < self.UD_NextWander or C.WanderRadius <= 0 then return end
	self.UD_NextWander = flNow + Range(C.WanderDelay, 8)
	local vecGoal = self:PickWanderSpot()
	if vecGoal then
		self.UD_Goal = vecGoal
		self:SetAnimalState("wander")
	end
end

function ENT:State_wander(flNow)
	if not self.UD_Goal or FlatDistance(self:GetPos(), self.UD_Goal) < ArriveDistance or flNow - self.UD_StateStart > 15 or self.UD_StuckTime >= 3 then
		self:SetAnimalState("idle")
		return
	end
	self:MoveTowards(self.UD_Goal, self.UD_Config.WalkSpeed)
end

function ENT:State_goto(flNow)
	local C = self.UD_Config
	if not self.UD_Goal or FlatDistance(self:GetPos(), self.UD_Goal) < ArriveDistance or flNow - self.UD_StateStart > 20 or self.UD_StuckTime >= 4 then
		self:SetAnimalState("idle")
		return
	end
	self:MoveTowards(self.UD_Goal, self.UD_GotoRun and C.RunSpeed or C.WalkSpeed)
end

function ENT:State_warn(flNow)
	local C = self.UD_Config
	local ent = self.UD_WarnTarget
	if not Targetable(ent) or FlatDistance(self:GetPos(), ent:GetPos()) > C.WarnRange * 1.15 then
		self.UD_WarnTarget = nil
		self:SetAnimalState("idle")
		return
	end
	self:Halt()
	self.loco:FaceTowards(ent:GetPos())
	if flNow - self.UD_StateStart >= C.WarnTime then
		self:SetEnemy(ent)
	elseif (self.UD_ActionUntil or 0) < flNow - 0.6 and self.UD_Seq.Alert ~= self.UD_Seq.Idle then
		self:PlayAction(self.UD_Seq.Alert, 1)
	end
end

function ENT:State_chase(flNow)
	local C = self.UD_Config
	local ent = self.UD_Enemy
	if not Targetable(ent) then
		self:LoseEnemy()
		return
	end
	local vecPos = self:GetPos()
	if FlatDistance(vecPos, self.UD_Home) > self.UD_Leash or FlatDistance(vecPos, ent:GetPos()) > math.max(C.AggroRange * 2.5, 1200) then
		self:Evade()
		return
	end
	local vecTo = ent:GetPos() - vecPos
	local flDist = vecTo:Length2D()
	if flDist <= C.Attack.Range + self.UD_Reach and math.abs(vecTo.z) < 80 then
		self:Halt()
		self.loco:FaceTowards(ent:GetPos())
		local flDot = self:GetForward():Dot(Vector(vecTo.x, vecTo.y, 0):GetNormalized())
		if flNow >= (self.UD_NextAttack or 0) and (flDot > 0.6 or flDist < self.UD_Radius + 16) then self:StartAttack() end
		return
	end
	self:MoveTowards(ent:GetPos(), C.RunSpeed)
	if self.UD_StuckTime >= 6 then self:Evade() end
end

function ENT:State_attack(flNow)
	self:Halt()
	local ent = self.UD_Enemy
	if IsValid(ent) then self.loco:FaceTowards(ent:GetPos()) end
	if self.UD_HitAt and flNow >= self.UD_HitAt then
		self.UD_HitAt = nil
		self:ResolveHit()
	end
	if flNow >= (self.UD_SwingEnd or 0) then self:SetAnimalState("chase") end
end

function ENT:State_flee(flNow)
	local C = self.UD_Config
	local ent = self.UD_FleeFrom
	local vecPos = self:GetPos()
	if flNow >= (self.UD_FleeUntil or 0) or not IsValid(ent) or FlatDistance(vecPos, ent:GetPos()) >= C.SafeRange then
		self.UD_FleeFrom = nil
		if self.UD_FleeResume and Targetable(self.UD_Enemy) then
			self.UD_FleeResume = nil
			self:SetAnimalState("chase")
			return
		end
		self.UD_Enemy = nil
		self.UD_FleeResume = nil
		if FlatDistance(vecPos, self.UD_Home) > C.WanderRadius * 1.5 then
			self.UD_Evading = false
			self:SetAnimalState("return")
		else
			self:SetAnimalState("idle")
		end
		return
	end
	if not self.UD_FleeGoal or FlatDistance(vecPos, self.UD_FleeGoal) < 80 or flNow >= (self.UD_FleeRepick or 0) then
		self.UD_FleeGoal = self:PickFleeSpot(ent)
		self.UD_FleeRepick = flNow + 1.5
	end
	self:MoveTowards(self.UD_FleeGoal, C.FleeSpeed)
end

function ENT:State_return(flNow)
	local C = self.UD_Config
	if FlatDistance(self:GetPos(), self.UD_Home) < ArriveDistance * 1.5 then
		self.UD_Evading = false
		self:HealFull()
		self.UD_NextWander = flNow + Range(C.WanderDelay, 8)
		self:SetAnimalState("idle")
		return
	end
	if self.UD_StuckTime >= 4 or flNow - self.UD_StateStart > 25 then
		self:SetPos(self.UD_Home + Vector(0, 0, 8))
		self.UD_Evading = false
		self:HealFull()
		self:SetAnimalState("idle")
		return
	end
	self:MoveTowards(self.UD_Home, self.UD_Evading and C.RunSpeed or C.WalkSpeed * 1.5)
end

function ENT:IdleSounds(flNow)
	local C = self.UD_Config
	if not C.Sounds.Idle or flNow < self.UD_NextIdleSound then return end
	self.UD_NextIdleSound = flNow + Range(C.IdleSoundDelay, 12)
	if self.UD_State == "idle" or self.UD_State == "wander" then self:EmitPick(C.Sounds.Idle, 65) end
end

function ENT:AnimalTick()
	local flNow = CurTime()
	if self.UD_Surrendered or (self.UD_HoldUntil or 0) > flNow or (self.UD_HaltUntil or 0) > flNow then
		self:Halt()
		if self.UD_State == "attack" and (self.UD_HoldUntil or 0) > flNow then
			self.UD_HitAt = nil
			self:SetAnimalState("chase")
		end
		self:UpdateLocomotionAnim()
		return
	end
	if flNow >= self.UD_NextPerceive then
		self.UD_NextPerceive = flNow + PerceiveInterval
		self:Perceive()
	end
	local fncState = self["State_" .. self.UD_State]
	if fncState then fncState(self, flNow) end
	self:UpdateLocomotionAnim()
	self:IdleSounds(flNow)
end

function ENT:BehaveStep()
	if not self.UD_Ready then self:SetupAnimal() end
	if self.UD_Ready then self:AnimalTick() end
end

function ENT:RunBehaviour()
	while true do
		if not self.UD_Dead then
			local boolOk, strError = pcall(self.BehaveStep, self)
			if not boolOk and not self.UD_ErrorShown then
				self.UD_ErrorShown = true
				ErrorNoHalt("[Gravenmark] Animal " .. tostring(self.Name) .. ": " .. tostring(strError) .. "\n")
			end
		end
		coroutine.yield()
	end
end

function ENT:OnHurtBy(entAttacker)
	if self.UD_Dead then return end
	if not self.UD_Ready then
		if IsValid(entAttacker) then self.UD_PendingEnemy = entAttacker end
		return
	end
	if IsValid(entAttacker) and not entAttacker:IsPlayer() and IsValid(entAttacker:GetOwner()) and entAttacker:GetOwner():IsPlayer() then entAttacker = entAttacker:GetOwner() end
	local C = self.UD_Config
	local flNow = CurTime()
	if flNow >= (self.UD_NextPain or 0) then
		self.UD_NextPain = flNow + 1.2
		self:EmitPick(C.Sounds.Pain)
		if self.UD_Seq.Flinch and self.UD_State ~= "attack" and (self.UD_ActionUntil or 0) < flNow and math.random() < C.FlinchChance then
			self:PlayAction(self.UD_Seq.Flinch, 1, true)
		end
	end
	if not IsValid(entAttacker) or entAttacker == self or entAttacker.Race == self.Race then return end
	if self.UD_State == "return" and self.UD_Evading then
		if FlatDistance(entAttacker:GetPos(), self.UD_Home) > self.UD_Leash then return end
		self.UD_Evading = false
	end
	if not Targetable(self.UD_Enemy) then self:SetEnemy(entAttacker) end
end

function ENT:UD_Push(vecVelocity)
	if not self.loco then return end
	self.UD_HaltUntil = CurTime() + 0.4
	self.loco:Jump()
	self.loco:SetVelocity(vecVelocity + Vector(0, 0, 150))
end

function ENT:OnKilled(dmg)
	if self.UD_Dead then return end
	self.UD_Dead = true
	local C = self.UD_Config or GAMEMODE.AnimalDefaults
	hook.Run("OnNPCKilled", self, dmg:GetAttacker(), dmg:GetInflictor())
	self:EmitPick(C.Sounds and C.Sounds.Death)
	if C.Ragdoll ~= false and util.IsValidRagdoll(self:GetModel()) then
		self:BecomeRagdoll(dmg)
		return
	end
	self:SetNWInt("level", 0)
	self:SetNWInt("Health", 0)
	self:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
	self.loco:SetDesiredSpeed(0)
	local intDeath = self.UD_Seq and self.UD_Seq.Death
	if intDeath then
		self:PlayAction(intDeath, 1)
		SafeRemoveEntityDelayed(self, C.Corpse or 6)
	else
		SafeRemoveEntityDelayed(self, 0.1)
	end
end

function ENT:GetEnemy()
	if IsValid(self.UD_Enemy) then return self.UD_Enemy end
end

function ENT:SetEnemy(ent, boolFromPack)
	if self.UD_Dead then return end
	if not self.UD_Ready then
		self.UD_PendingEnemy = ent
		return
	end
	if not IsValid(ent) then
		self.UD_Enemy = nil
		self.UD_FleeResume = nil
		if self.UD_State == "chase" or self.UD_State == "attack" or self.UD_State == "warn" then self:SetAnimalState("idle") end
		return
	end
	if ent == self or (self.UD_State == "return" and self.UD_Evading) then return end
	if self.UD_Config.Temperament == "skittish" then
		if self.UD_State ~= "flee" then self:StartFlee(ent) end
		return
	end
	if self.UD_State == "flee" then
		if self.UD_FleeResume then self.UD_Enemy = ent end
		return
	end
	local boolNew = self.UD_Enemy ~= ent
	if self.UD_State == "warn" then self.UD_ActionUntil = nil end
	self.UD_Enemy = ent
	self.UD_WarnTarget = nil
	if self.UD_State ~= "attack" then self:SetAnimalState("chase") end
	if boolNew then
		self:EmitPick(self.UD_Config.Sounds.Aggro or self.UD_Config.Sounds.Alert)
		if not boolFromPack then self:CallPack(ent) end
	end
end

function ENT:SetTarget(ent)
	self.UD_Target = ent
end

function ENT:GetTarget()
	return self.UD_Target
end

function ENT:Disposition(ent)
	local intRelation = IsValid(ent) and self.UD_Relations and self.UD_Relations[ent]
	if intRelation then return intRelation end
	if not IsValid(ent) or not ent:IsPlayer() then return D_NU end
	local strTemper = self.UD_Config and self.UD_Config.Temperament
	if strTemper == "predator" or strTemper == "territorial" then return D_HT end
	if strTemper == "skittish" then return D_FR end
	return D_NU
end

function ENT:AddEntityRelationship(ent, intDisposition)
	if not IsValid(ent) then return end
	self.UD_Relations = self.UD_Relations or {}
	self.UD_Relations[ent] = intDisposition
end

function ENT:SetNPCState(intState)
	self.UD_NPCState = intState
end

function ENT:GetNPCState()
	if IsValid(self.UD_Enemy) then return NPC_STATE_COMBAT end
	return self.UD_NPCState or NPC_STATE_IDLE
end

function ENT:SetLastPosition(vecPos)
	self.UD_LastPos = vecPos
end

function ENT:SetSchedule(intSchedule)
	self.UD_Schedule = intSchedule
	if not self.UD_Ready then return end
	local strState = self.UD_State
	if intSchedule == SCHED_FORCED_GO or intSchedule == SCHED_FORCED_GO_RUN then
		if (strState == "idle" or strState == "wander" or strState == "goto") and self.UD_LastPos and not IsValid(self.UD_Enemy) then
			self.UD_Goal = self.UD_LastPos
			self.UD_GotoRun = intSchedule == SCHED_FORCED_GO_RUN
			self:SetAnimalState("goto")
		end
	elseif intSchedule == SCHED_IDLE_STAND and (strState == "goto" or strState == "wander") then
		self:SetAnimalState("idle")
	end
end

function ENT:IsCurrentSchedule(intSchedule)
	return self.UD_Schedule == intSchedule
end

function ENT:ClearSchedule()
	self.UD_Schedule = nil
end

function ENT:StopMoving()
	self.UD_HaltUntil = math.max(self.UD_HaltUntil or 0, CurTime() + 0.1)
end

function ENT:TaskComplete()
end

function ENT:GetBlockingEntity()
	return NULL
end

function ENT:ClearEnemyMemory()
	self.UD_Enemy = nil
end

function ENT:UpdateEnemyMemory()
end

hook.Add("EntityTakeDamage", "UD_AnimalHurt", function(ent, dmg)
	if not IsValid(ent) or not ent.UD_Animal or ent.UD_Dead then return end
	ent:OnHurtBy(dmg:GetAttacker())
end)
