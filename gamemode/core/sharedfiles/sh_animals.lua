GM.AnimalClass = "npc_ud_animal"

GM.AnimalDefaults = {
	Temperament = "predator",
	WalkSpeed = 70,
	RunSpeed = 250,
	AggroRange = 550,
	WarnRange = 850,
	WarnTime = 3,
	FleeRange = 650,
	SafeRange = 1300,
	FleeHealth = 0,
	FleeTime = 6,
	PackRange = 0,
	WanderRadius = 350,
	WanderDelay = {5, 12},
	Scale = 1,
	StepHeight = 22,
	JumpHeight = 60,
	Acceleration = 900,
	Ragdoll = true,
	Corpse = 6,
	IdleSoundDelay = {8, 20},
	FlinchChance = 0.3,
	IgnoreLevelGap = 12,
	Leash = 1400,
	Anim = {},
	Sounds = {},
	Attack = {},
}

GM.AnimalAttackDefaults = {
	Range = 40,
	Interval = 1.5,
	HitTime = 0.45,
	Cone = 0.35,
	Damage = 1,
	Knockback = 0,
	MaxSwing = 1.6,
	HitSound = {"npc/zombie/claw_strike1.wav", "npc/zombie/claw_strike2.wav", "npc/zombie/claw_strike3.wav"},
	MissSound = {"npc/zombie/claw_miss1.wav", "npc/zombie/claw_miss2.wav"},
}

GM.AnimalTemperaments = {predator = true, territorial = true, defensive = true, skittish = true}

GM.AnimalAnimSlots = {
	{Key = "Idle", Act = ACT_IDLE, Words = {"idle", "stand", "breath", "graze", "sniff"}},
	{Key = "Walk", Act = ACT_WALK, Words = {"walk", "amble", "prowl", "stalk"}},
	{Key = "Run", Act = ACT_RUN, Words = {"run", "gallop", "sprint", "canter", "trot", "charge"}},
	{Key = "Attack", Act = ACT_MELEE_ATTACK1, Words = {"attack", "bite", "claw", "swipe", "maul", "strike", "melee", "gore", "kick", "ram", "headbutt", "pounce"}, Many = true},
	{Key = "Alert", Act = ACT_IDLE_ANGRY, Words = {"alert", "howl", "roar", "threat", "growl", "warn", "angry", "taunt", "bellow", "snarl", "bark", "hiss"}},
	{Key = "Flinch", Act = ACT_SMALL_FLINCH, Words = {"flinch", "pain", "hurt", "stagger", "hit", "react"}},
	{Key = "Death", Act = ACT_DIESIMPLE, Words = {"death", "die", "dead", "dying"}},
}

local AvoidWords = {"_to_", "turn", "start", "stop", "trans", "ragdoll", "reference"}

function GM:BuildAnimalConfig(tblAnimal)
	local tblConfig = table.Copy(self.AnimalDefaults)
	for strKey, Value in pairs(tblAnimal or {}) do
		if istable(Value) and not table.IsSequential(Value) and istable(tblConfig[strKey]) then
			table.Merge(tblConfig[strKey], table.Copy(Value))
		else
			tblConfig[strKey] = istable(Value) and table.Copy(Value) or Value
		end
	end
	local tblAttack = table.Copy(self.AnimalAttackDefaults)
	for strKey, Value in pairs(tblConfig.Attack or {}) do tblAttack[strKey] = Value end
	tblConfig.Attack = tblAttack
	if not self.AnimalTemperaments[tblConfig.Temperament] then tblConfig.Temperament = "defensive" end
	tblConfig.FleeSpeed = tblConfig.FleeSpeed or tblConfig.RunSpeed
	return tblConfig
end

local function SequenceNames(ent)
	local tblNames = {}
	for intSeq = 0, (ent:GetSequenceCount() or 0) - 1 do
		tblNames[intSeq] = string.lower(ent:GetSequenceName(intSeq) or "")
	end
	return tblNames
end

local function Avoided(strName)
	for _, strWord in ipairs(AvoidWords) do
		if string.find(strName, strWord, 1, true) then return true end
	end
	return false
end

local function ResolveValue(ent, Value)
	if isnumber(Value) then
		local intSeq = ent:SelectWeightedSequence(Value)
		if intSeq and intSeq >= 0 then return intSeq end
	elseif isstring(Value) then
		local intSeq = ent:LookupSequence(Value)
		if intSeq and intSeq >= 0 then return intSeq end
	end
end

local function AllWithActivity(ent, intAct)
	local tblFound = {}
	if not isnumber(intAct) or not ent.GetSequenceActivity then return tblFound end
	for intSeq = 0, (ent:GetSequenceCount() or 0) - 1 do
		if ent:GetSequenceActivity(intSeq) == intAct then tblFound[#tblFound + 1] = intSeq end
		if #tblFound >= 4 then break end
	end
	return tblFound
end

local function FindByWords(tblNames, tblWords, boolMany)
	local tblFound, tblSeen = {}, {}
	local function Add(intSeq)
		if tblSeen[intSeq] then return end
		tblSeen[intSeq] = true
		tblFound[#tblFound + 1] = intSeq
	end
	for _, strWord in ipairs(tblWords) do
		for intPass = 1, 3 do
			for intSeq = 0, table.maxn(tblNames) do
				local strName = tblNames[intSeq]
				if strName and strName ~= "" and not Avoided(strName) then
					local boolMatch = (intPass == 1 and strName == strWord) or (intPass == 2 and string.StartWith(strName, strWord)) or (intPass == 3 and string.find(strName, strWord, 1, true))
					if boolMatch then Add(intSeq) end
				end
			end
			if #tblFound > 0 and not boolMany then return tblFound[1] end
		end
	end
	if boolMany then
		while #tblFound > 4 do table.remove(tblFound) end
		return tblFound
	end
	return tblFound[1]
end

function GM:ResolveAnimalAnims(ent, tblAnim)
	tblAnim = tblAnim or {}
	local tblNames = SequenceNames(ent)
	local tblSeq, tblSource = {}, {}
	for _, Slot in ipairs(self.AnimalAnimSlots) do
		local Given = tblAnim[Slot.Key]
		if Given ~= nil then
			if Slot.Many then
				local tblList = {}
				for _, Value in ipairs(istable(Given) and Given or {Given}) do
					local intSeq = ResolveValue(ent, Value)
					if intSeq then tblList[#tblList + 1] = intSeq end
				end
				if #tblList > 0 then tblSeq[Slot.Key], tblSource[Slot.Key] = tblList, "set" end
			else
				local intSeq = ResolveValue(ent, istable(Given) and Given[1] or Given)
				if intSeq then tblSeq[Slot.Key], tblSource[Slot.Key] = intSeq, "set" end
			end
		end
		if tblSeq[Slot.Key] == nil then
			local intAct = ResolveValue(ent, Slot.Act)
			local tblActs = Slot.Many and AllWithActivity(ent, Slot.Act) or {}
			if #tblActs > 0 then
				tblSeq[Slot.Key], tblSource[Slot.Key] = tblActs, "activity"
			elseif intAct then
				tblSeq[Slot.Key], tblSource[Slot.Key] = Slot.Many and {intAct} or intAct, "activity"
			else
				local Found = FindByWords(tblNames, Slot.Words, Slot.Many)
				if Found and (not Slot.Many or #Found > 0) then tblSeq[Slot.Key], tblSource[Slot.Key] = Found, "name" end
			end
		end
	end
	tblSeq.Idle = tblSeq.Idle or 0
	tblSeq.Walk = tblSeq.Walk or tblSeq.Run or tblSeq.Idle
	tblSeq.Run = tblSeq.Run or tblSeq.Walk
	tblSeq.Alert = tblSeq.Alert or tblSeq.Idle
	tblSeq.Attack = tblSeq.Attack or {tblSeq.Idle}
	return tblSeq, tblSource
end

function GM:DescribeAnimalModel(ent, tblAnim)
	local tblLines = {}
	local strModel = ent:GetModel() or "?"
	tblLines[#tblLines + 1] = "Model " .. strModel .. ": " .. ent:GetSequenceCount() .. " sequences" .. (util.IsValidRagdoll(strModel) and ", has a ragdoll" or ", no ragdoll")
	local mins, maxs = ent:GetModelBounds()
	tblLines[#tblLines + 1] = string.format("Size %d x %d x %d units", math.Round(maxs.x - mins.x), math.Round(maxs.y - mins.y), math.Round(maxs.z - mins.z))
	for intSeq = 0, ent:GetSequenceCount() - 1 do
		local strAct = ent:GetSequenceActivityName(intSeq) or ""
		tblLines[#tblLines + 1] = string.format("  %3d  %-28s %-26s %5.2fs  speed %d", intSeq, ent:GetSequenceName(intSeq) or "", strAct ~= "" and strAct or "-", ent:SequenceDuration(intSeq) or 0, math.Round(ent:GetSequenceGroundSpeed(intSeq) or 0))
	end
	local tblSeq, tblSource = self:ResolveAnimalAnims(ent, tblAnim)
	tblLines[#tblLines + 1] = "Picked:"
	for _, Slot in ipairs(self.AnimalAnimSlots) do
		local Value = tblSeq[Slot.Key]
		local strShown = "none"
		if istable(Value) then
			local tblParts = {}
			for _, intSeq in ipairs(Value) do tblParts[#tblParts + 1] = ent:GetSequenceName(intSeq) end
			strShown = table.concat(tblParts, ", ")
		elseif Value then
			strShown = ent:GetSequenceName(Value)
		end
		tblLines[#tblLines + 1] = string.format("  %-7s %s%s", Slot.Key, strShown, tblSource[Slot.Key] and (" (" .. tblSource[Slot.Key] .. ")") or " (fallback)")
	end
	return tblLines
end

if SERVER then
	local function Allowed(ply)
		return not IsValid(ply) or game.SinglePlayer() or ply:IsAdmin()
	end

	local function Say(ply, strText)
		if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, strText) else print(strText) end
	end

	concommand.Add("UD_Dev_AnimalModel", function(ply, strCommand, tblArgs)
		if not Allowed(ply) then return end
		local strModel = tblArgs[1]
		if not strModel or not util.IsValidModel(strModel) then
			Say(ply, "[Gravenmark] Usage: UD_Dev_AnimalModel <model>. The model must be mounted (" .. tostring(strModel) .. ").")
			return
		end
		local entProbe = ents.Create("prop_dynamic")
		entProbe:SetModel(strModel)
		entProbe:SetPos(IsValid(ply) and ply:GetPos() or vector_origin)
		entProbe:Spawn()
		for _, strLine in ipairs(GAMEMODE:DescribeAnimalModel(entProbe)) do Say(ply, strLine) end
		entProbe:Remove()
		if IsValid(ply) then ply:ChatPrint("[Gravenmark] Sequence list printed to the console.") end
	end)

	concommand.Add("UD_Dev_AnimalTry", function(ply, strCommand, tblArgs)
		if not Allowed(ply) or not IsValid(ply) then return end
		local strModel = tblArgs[1]
		if not strModel or not util.IsValidModel(strModel) then
			ply:ChatPrint("[Gravenmark] Usage: UD_Dev_AnimalTry <model> [predator|territorial|defensive|skittish] [level]. The model must be mounted.")
			return
		end
		local strTemperament = GAMEMODE.AnimalTemperaments[tblArgs[2] or ""] and tblArgs[2] or "defensive"
		local intLevel = math.Clamp(math.floor(tonumber(tblArgs[3]) or ply:GetLevel()), 1, 150)
		local tr = ply:GetEyeTrace()
		local entAnimal = GAMEMODE:CreateNPC("animal_test", {Position = tr.HitPos + tr.HitNormal * 16, Angle = Angle(0, (ply:GetPos() - tr.HitPos):Angle().y, 0), Level = intLevel})
		if not IsValid(entAnimal) then return end
		entAnimal.UD_DevSpawned = true
		entAnimal.UD_TryModel = strModel
		entAnimal.UD_TryTemperament = strTemperament
		ply:ChatPrint("[Gravenmark] Spawned a " .. strTemperament .. " test animal (" .. strModel .. "). Remove it with UD_Dev_SpawnNPC clear.")
	end)
end
