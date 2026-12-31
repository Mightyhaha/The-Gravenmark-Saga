GM.WorldEvents = GM.WorldEvents or {}

function GM:RegisterWorldEvent(strId, tblDef)
	if not isstring(strId) or strId == "" or not istable(tblDef) then return end
	tblDef.Id = strId
	self.WorldEvents[strId] = tblDef
	return tblDef
end

if SERVER then
	GM.WorldEventGap = GM.WorldEventGap or {Min = 900, Max = 2100}
	GM.WorldEventCheckInterval = 60
	GM.WorldEventRunning = GM.WorldEventRunning or {}
	GM.WorldEventCooldowns = GM.WorldEventCooldowns or {}

	local function EventWeight(tblDef)
		return math.max(tonumber(tblDef.Weight) or 1, 0)
	end

	local function EventCooldown(tblDef)
		return math.max(tonumber(tblDef.Cooldown) or 1800, 0)
	end

	local function Report(strId, strWhere, Err)
		ErrorNoHalt("[Gravenmark] World event " .. tostring(strId) .. " failed in " .. strWhere .. ": " .. tostring(Err) .. "\n")
	end

	local function RandomGap()
		local Gap = GAMEMODE.WorldEventGap or {}
		local flMin = math.max(tonumber(Gap.Min) or 900, 0)
		local flMax = math.max(tonumber(Gap.Max) or flMin, flMin)
		return math.Rand(flMin, flMax)
	end

	local function MajorRunning()
		for strId, Running in pairs(GAMEMODE.WorldEventRunning) do
			if Running.Major then return strId end
		end
	end

	local function TestCanStart(strId, tblDef)
		if not isfunction(tblDef.CanStart) then return true end
		local bOk, Result = pcall(tblDef.CanStart, tblDef)
		if not bOk then
			Report(strId, "CanStart", Result)
			return false
		end
		return Result and true or false
	end

	local function EndEvent(strId, boolForced)
		local Running = GAMEMODE.WorldEventRunning[strId]
		if not Running then return false end
		GAMEMODE.WorldEventRunning[strId] = nil
		local tblDef = GAMEMODE.WorldEvents[strId] or Running.Def
		GAMEMODE.WorldEventCooldowns[strId] = CurTime() + EventCooldown(tblDef)
		if isfunction(tblDef.Stop) then
			local bOk, Err = pcall(tblDef.Stop, tblDef, Running.State, boolForced and true or false)
			if not bOk then Report(strId, "Stop", Err) end
		end
		hook.Run("UD_WorldEventEnded", strId, boolForced and true or false)
		return true
	end

	function GM:IsWorldEventRunning(strId)
		return self.WorldEventRunning[strId] ~= nil
	end

	function GM:GetWorldEventState(strId)
		local Running = self.WorldEventRunning[strId]
		return Running and Running.State
	end

	function GM:StartWorldEvent(strId, boolForce)
		local tblDef = self.WorldEvents[strId]
		if not tblDef or self.WorldEventRunning[strId] or not isfunction(tblDef.Start) then return false end
		if tblDef.Major and MajorRunning() then return false end
		if not boolForce then
			if #player.GetAll() == 0 then return false end
			if (self.WorldEventCooldowns[strId] or 0) > CurTime() then return false end
			if not TestCanStart(strId, tblDef) then return false end
		end
		local Running = {Def = tblDef, State = {}, Major = tblDef.Major and true or false, Started = CurTime()}
		self.WorldEventRunning[strId] = Running
		local bOk, State = pcall(tblDef.Start, tblDef)
		if not bOk then
			Report(strId, "Start", State)
			EndEvent(strId, true)
			return false
		end
		if not State then
			if self.WorldEventRunning[strId] == Running then self.WorldEventRunning[strId] = nil end
			return false
		end
		Running.State = istable(State) and State or {}
		hook.Run("UD_WorldEventStarted", strId)
		return true
	end

	function GM:StopWorldEvent(strId)
		return EndEvent(strId, true)
	end

	function GM:PickWorldEvent()
		local tblPool, flTotal = {}, 0
		local boolMajor = MajorRunning() ~= nil
		local flNow = CurTime()
		local tblIds = table.GetKeys(self.WorldEvents)
		table.sort(tblIds)
		for _, strId in ipairs(tblIds) do
			local tblDef = self.WorldEvents[strId]
			local flWeight = EventWeight(tblDef)
			if flWeight > 0 and isfunction(tblDef.Start) and not self.WorldEventRunning[strId] and (self.WorldEventCooldowns[strId] or 0) <= flNow and not (tblDef.Major and boolMajor) and TestCanStart(strId, tblDef) then
				tblPool[#tblPool + 1] = {Id = strId, Weight = flWeight}
				flTotal = flTotal + flWeight
			end
		end
		if flTotal <= 0 then return nil end
		local flRoll = math.Rand(0, flTotal)
		for _, Entry in ipairs(tblPool) do
			flRoll = flRoll - Entry.Weight
			if flRoll <= 0 then return Entry.Id end
		end
		return tblPool[#tblPool].Id
	end

	function GM:TryWorldEvent()
		if #player.GetAll() == 0 then return false end
		if CurTime() < (self.WorldEventNextAttempt or 0) then return false end
		local strId = self:PickWorldEvent()
		if not strId or not self:StartWorldEvent(strId) then return false end
		self.WorldEventNextAttempt = CurTime() + RandomGap()
		return true
	end

	local function ThinkEvents()
		local tblIds = table.GetKeys(GAMEMODE.WorldEventRunning)
		table.sort(tblIds)
		for _, strId in ipairs(tblIds) do
			local Running = GAMEMODE.WorldEventRunning[strId]
			if Running then
				local tblDef = GAMEMODE.WorldEvents[strId] or Running.Def
				Running.Def = tblDef
				if isfunction(tblDef.Think) then
					local bOk, Result = pcall(tblDef.Think, tblDef, Running.State)
					if GAMEMODE.WorldEventRunning[strId] == Running then
						if not bOk then
							Report(strId, "Think", Result)
							EndEvent(strId, true)
						elseif Result == true then
							EndEvent(strId, false)
						end
					end
				end
			end
		end
	end

	timer.Create("UD_WorldEvents", 1, 0, function()
		if not GAMEMODE or not GAMEMODE.WorldEventRunning then return end
		local flNow = CurTime()
		if not GAMEMODE.WorldEventNextAttempt then GAMEMODE.WorldEventNextAttempt = flNow + RandomGap() end
		ThinkEvents()
		if flNow < (GAMEMODE.WorldEventNextCheck or 0) then return end
		GAMEMODE.WorldEventNextCheck = flNow + (GAMEMODE.WorldEventCheckInterval or 60)
		local bOk, Err = pcall(GAMEMODE.TryWorldEvent, GAMEMODE)
		if not bOk then Report("scheduler", "TryWorldEvent", Err) end
	end)

	local function RegisterAll()
		if GAMEMODE then hook.Run("UD_RegisterWorldEvents") end
	end

	hook.Add("Initialize", "UD_RegisterWorldEvents", RegisterAll)
	timer.Simple(0, RegisterAll)

	local function DevAllowed(ply)
		return not IsValid(ply) or ply:IsAdmin()
	end

	local function DevSay(ply, strText)
		if IsValid(ply) then ply:PrintMessage(HUD_PRINTCONSOLE, strText) else print(strText) end
	end

	local function KnownIds()
		local tblIds = table.GetKeys(GAMEMODE.WorldEvents)
		table.sort(tblIds)
		return tblIds
	end

	concommand.Add("UD_Dev_Events", function(ply)
		if not DevAllowed(ply) then return end
		local flNow = CurTime()
		local tblIds = KnownIds()
		DevSay(ply, "[Gravenmark] " .. #tblIds .. " world events registered.")
		for _, strId in ipairs(tblIds) do
			local tblDef = GAMEMODE.WorldEvents[strId]
			local Running = GAMEMODE.WorldEventRunning[strId]
			local intCooldown = math.max(math.ceil((GAMEMODE.WorldEventCooldowns[strId] or 0) - flNow), 0)
			local strState = Running and ("RUNNING for " .. math.Round(flNow - Running.Started) .. "s") or "idle"
			local strCan = isfunction(tblDef.CanStart) and tostring(TestCanStart(strId, tblDef)) or "always"
			DevSay(ply, string.format("  %s (%s): %s, weight %s, %s, cooldown left %ds, can start now: %s", strId, tblDef.Name or strId, strState, EventWeight(tblDef), tblDef.Major and "major" or "minor", intCooldown, strCan))
		end
		for strId, Running in pairs(GAMEMODE.WorldEventRunning) do
			if not GAMEMODE.WorldEvents[strId] then DevSay(ply, "  " .. strId .. ": RUNNING but no longer registered") end
		end
		local Gap = GAMEMODE.WorldEventGap or {}
		local intNext = math.max(math.ceil((GAMEMODE.WorldEventNextAttempt or flNow) - flNow), 0)
		local intCheck = math.max(math.ceil((GAMEMODE.WorldEventNextCheck or flNow) - flNow), 0)
		DevSay(ply, string.format("  Next attempt in %ds (next check in %ds, gap %s-%ss, %d players online).", intNext, intCheck, tostring(Gap.Min), tostring(Gap.Max), #player.GetAll()))
	end)

	concommand.Add("UD_Dev_StartEvent", function(ply, strCmd, tblArgs)
		if not DevAllowed(ply) then return end
		local strId = tblArgs[1]
		if not strId or not GAMEMODE.WorldEvents[strId] then
			DevSay(ply, "[Gravenmark] Usage: UD_Dev_StartEvent <id>. Known events: " .. table.concat(KnownIds(), ", "))
			return
		end
		if GAMEMODE:IsWorldEventRunning(strId) then
			DevSay(ply, "[Gravenmark] " .. strId .. " is already running. Stop it first with UD_Dev_StopEvent " .. strId .. ".")
			return
		end
		local strMajor = GAMEMODE.WorldEvents[strId].Major and MajorRunning()
		if strMajor then
			DevSay(ply, "[Gravenmark] Only one major event runs at a time, and " .. strMajor .. " is running. Stop it first with UD_Dev_StopEvent " .. strMajor .. ".")
			return
		end
		if GAMEMODE:StartWorldEvent(strId, true) then
			DevSay(ply, "[Gravenmark] Started world event " .. strId .. ".")
		else
			DevSay(ply, "[Gravenmark] " .. strId .. " did not start (its Start cancelled or failed, see the console).")
		end
	end)

	concommand.Add("UD_Dev_StopEvent", function(ply, strCmd, tblArgs)
		if not DevAllowed(ply) then return end
		local strId = tblArgs[1]
		if strId == "all" then
			for _, strRunning in ipairs(table.GetKeys(GAMEMODE.WorldEventRunning)) do GAMEMODE:StopWorldEvent(strRunning) end
			DevSay(ply, "[Gravenmark] Stopped every running world event.")
			return
		end
		if not strId or not GAMEMODE:IsWorldEventRunning(strId) then
			DevSay(ply, "[Gravenmark] Usage: UD_Dev_StopEvent <id|all>. Running: " .. table.concat(table.GetKeys(GAMEMODE.WorldEventRunning), ", "))
			return
		end
		GAMEMODE:StopWorldEvent(strId)
		DevSay(ply, "[Gravenmark] Stopped world event " .. strId .. ".")
	end)
end
