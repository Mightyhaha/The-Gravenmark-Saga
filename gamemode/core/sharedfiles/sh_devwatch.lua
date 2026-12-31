GM.DevWatch = {
	Folder = "underdone/watch",
	Interval = 1,
	MinInterval = 0.25,
	StateInterval = 1,
	Frames = 30,
	Width = 960,
	Quality = 70,
	Radius = 3000,
	MaxNPCs = 40,
	InboxCheck = 0.5,
}

UD_DevWatchKeep = UD_DevWatchKeep or {}

local PerfSysTime = SysTime
local PerfFolder = GM.DevWatch.Folder
local PerfOwnSource = debug and debug.getinfo and string.gsub(debug.getinfo(1, "S").source or "", "^@", "") or ""

local PerfModes = {
	full = {Wrap = true, GM = true, Sample = true},
	time = {Wrap = true, GM = true},
	hooks = {Wrap = true},
	sample = {Sample = true},
	frames = {},
}

local PerfMethods = {"Think", "Tick", "Draw", "DrawTranslucent", "DrawWorldModel", "DrawWorldModelTranslucent", "RenderOverride", "ViewModelDrawn", "PreDrawViewModel", "PostDrawViewModel", "CalcView", "DrawHUD", "BehaveUpdate", "BodyUpdate", "RunAI", "SelectSchedule", "PhysicsUpdate", "PhysicsSimulate", "PhysicsCollide", "Touch", "StartTouch", "EndTouch", "OnTakeDamage", "ImpactTrace", "CalcAbsolutePosition", "FireAnimationEvent", "HandleAnimEvent", "TranslateActivity"}

local function PerfVector(vec)
	return string.format("[%d %d %d]", vec.x, vec.y, vec.z)
end

local function PerfZone(vec)
	local bOk, Zone = pcall(GAMEMODE.GetZoneAt, GAMEMODE, vec)
	return bOk and Zone and Zone.Name or "-"
end

local function PerfFinish(P, Stat, intDepth, flStart, ...)
	local flTime = PerfSysTime() - flStart
	P.Depth = intDepth
	if intDepth == 0 then P.Top = P.Top + flTime end
	Stat.T = Stat.T + flTime
	Stat.N = Stat.N + 1
	if flTime > Stat.M then Stat.M = flTime end
	return ...
end

local function PerfWrap(P, tblStats, strKey, fnOriginal)
	local Stat = tblStats[strKey]
	if not Stat then
		Stat = {T = 0, N = 0, M = 0}
		tblStats[strKey] = Stat
	end
	local function fnWrapper(...)
		local intDepth = P.Depth
		P.Depth = intDepth + 1
		local flStart = PerfSysTime()
		return PerfFinish(P, Stat, intDepth, flStart, fnOriginal(...))
	end
	P.Wrappers[fnWrapper] = true
	return fnWrapper
end

local function PerfSwap(P, tbl, key, tblStats, strKey)
	local fn = rawget(tbl, key)
	if not isfunction(fn) or P.Wrappers[fn] then return end
	local fnWrapper = PerfWrap(P, tblStats, strKey, fn)
	P.Names[fn] = P.Names[fn] or strKey
	P.Restore[#P.Restore + 1] = {tbl, key, fn, fnWrapper}
	rawset(tbl, key, fnWrapper)
end

local function PerfHookName(strEvent, id)
	if isstring(id) then return strEvent .. "  " .. id end
	local bOk, strName = pcall(function() return id.GetClass and id:GetClass() or id.GetClassName and id:GetClassName() or type(id) end)
	return strEvent .. "  [" .. (bOk and tostring(strName) or type(id)) .. "]"
end

local function PerfWrapAll(P)
	for strEvent, tblHooks in pairs(hook.GetTable()) do
		for id, fn in pairs(tblHooks) do
			if isfunction(fn) and not P.Wrappers[fn] and not (isstring(id) and string.sub(id, 1, 10) == "UD_DevPerf") then
				PerfSwap(P, tblHooks, id, P.Hooks, PerfHookName(strEvent, id))
			end
		end
	end
	if P.Mode.GM and istable(GAMEMODE) then
		for strName, fn in pairs(GAMEMODE) do
			if isfunction(fn) and not P.Wrappers[fn] then PerfSwap(P, GAMEMODE, strName, P.GM, "GM:" .. tostring(strName)) end
		end
	end
	if istable(net.Receivers) then
		for strName, fn in pairs(net.Receivers) do
			if isfunction(fn) and not P.Wrappers[fn] then PerfSwap(P, net.Receivers, strName, P.Net, "net " .. tostring(strName)) end
		end
	end
	for _, ent in ipairs(ents.GetAll()) do
		local tbl = ent:GetTable()
		if istable(tbl) and not P.Seen[tbl] then
			P.Seen[tbl] = true
			local strClass
			for _, strMethod in ipairs(PerfMethods) do
				local fn = rawget(tbl, strMethod)
				if isfunction(fn) and not P.Wrappers[fn] then
					strClass = strClass or ent:GetClass()
					PerfSwap(P, tbl, strMethod, P.Ents, strClass .. ":" .. strMethod)
				end
			end
		end
	end
end

local function PerfRestore(P)
	for intIndex = #P.Restore, 1, -1 do
		local R = P.Restore[intIndex]
		if rawget(R[1], R[2]) == R[4] then rawset(R[1], R[2], R[3]) end
	end
end

local function PerfCalibrate()
	local Dummy = {Depth = 0, Top = 0, Wrappers = {}}
	local fnEmpty = function(intValue) return intValue end
	local fnWrapped = PerfWrap(Dummy, {}, "calibration", fnEmpty)
	local flStart = PerfSysTime()
	for intIndex = 1, 20000 do fnEmpty(intIndex) end
	local flPlain = PerfSysTime() - flStart
	flStart = PerfSysTime()
	for intIndex = 1, 20000 do fnWrapped(intIndex) end
	return math.max(PerfSysTime() - flStart - flPlain, 0) / 20000
end

local function PerfSamplerStart(P)
	if not (debug and isfunction(debug.sethook) and isfunction(debug.gethook) and isfunction(debug.getinfo)) then
		P.SampleNote = "debug.sethook is not available, sampler skipped"
		return
	end
	local fnGetInfo = debug.getinfo
	local tblSelf, tblRoots, tblWrappers, tblIsC = P.SelfLines, P.Roots, P.Wrappers, {}
	local tblSkip = {}
	for _, fnDispatch in pairs({hook.Call, hook.Run, net.Incoming, gamemode and gamemode.Call, concommand and concommand.Run, usermessage and usermessage.IncomingMessage}) do
		if isfunction(fnDispatch) then tblSkip[fnDispatch] = true end
	end
	P.OldHook = {debug.gethook()}
	local function fnSample()
		local Info = fnGetInfo(2, "fl")
		if not Info or not Info.func then return end
		local fnSelf = Info.func
		P.Samples = P.Samples + 1
		local tblLines = tblSelf[fnSelf]
		if not tblLines then
			tblLines = {}
			tblSelf[fnSelf] = tblLines
		end
		local intLine = Info.currentline or 0
		tblLines[intLine] = (tblLines[intLine] or 0) + 1
		local fnRoot = fnSelf
		for intLevel = 3, 60 do
			local Up = fnGetInfo(intLevel, "f")
			if not Up then break end
			local fnUp = Up.func
			if fnUp and not tblSkip[fnUp] and not tblWrappers[fnUp] then
				local boolC = tblIsC[fnUp]
				if boolC == nil then
					local Src = fnGetInfo(fnUp, "S")
					boolC = not Src or Src.what == "C"
					tblIsC[fnUp] = boolC
				end
				if not boolC then fnRoot = fnUp end
			end
		end
		tblRoots[fnRoot] = (tblRoots[fnRoot] or 0) + 1
	end
	P.Sampler = fnSample
	debug.sethook(fnSample, "", P.Count)
end

local function PerfSamplerStop(P)
	if not P.Sampler then return end
	if debug.gethook() == P.Sampler then
		local Old = P.OldHook or {}
		if isfunction(Old[1]) then debug.sethook(Old[1], Old[2] or "", Old[3] or 0) else debug.sethook() end
	end
	P.Sampler = nil
end

local function PerfStop(P)
	if P.Stopped then return end
	P.Stopped = true
	P.Elapsed = math.max(PerfSysTime() - (P.Start or PerfSysTime()), 0.001)
	P.CurElapsed = CurTime() - (P.CurStart or CurTime())
	P.Problems = {}
	if not pcall(PerfSamplerStop, P) then
		pcall(debug.sethook)
		P.Problems[#P.Problems + 1] = "the sampler did not stop cleanly, so the debug hook was cleared"
	end
	timer.Remove("UD_DevPerfStop")
	timer.Remove("UD_DevPerfWrap")
	local bOk, strErr = pcall(PerfRestore, P)
	if not bOk then P.Problems[#P.Problems + 1] = "restoring wrapped functions failed: " .. tostring(strErr) end
	for _, Id in ipairs(P.HookIds) do hook.Remove(Id[1], Id[2]) end
	if UD_DevWatchKeep.Perf == P then UD_DevWatchKeep.Perf = nil end
	if not P.Report then return end
	bOk, strErr = pcall(P.Report, P)
	if not bOk then print(string.format("[Perf] The %s report failed: %s", P.Realm, tostring(strErr))) end
end

local function PerfBegin(strRealm, flSeconds, strMode, intCount)
	local P = {Realm = strRealm, Seconds = flSeconds, ModeName = strMode, Mode = PerfModes[strMode] or PerfModes.full, Count = intCount, Hooks = {}, GM = {}, Ents = {}, Net = {}, Wrappers = {}, Names = {}, Restore = {}, Seen = {}, HookIds = {}, SelfLines = {}, Roots = {}, Samples = 0, Depth = 0, Top = 0, Steps = {}, StepCount = 0, Alloc = 0, WrapPasses = 0, WrapTime = 0, WrapMax = 0, EndAt = math.huge}
	P.Overhead = P.Mode.Wrap and PerfCalibrate() or 0
	P.MemStart = collectgarbage("count")
	P.MemMin, P.MemMax, P.MemLast = P.MemStart, P.MemStart, P.MemStart
	return P
end

local function PerfAddHook(P, strEvent, fn)
	local strId = "UD_DevPerf" .. strEvent
	hook.Add(strEvent, strId, fn)
	P.HookIds[#P.HookIds + 1] = {strEvent, strId}
end

local function PerfStep(P)
	local flNow = PerfSysTime()
	if P.LastStep then P.Steps[#P.Steps + 1] = flNow - P.LastStep end
	P.LastStep = flNow
	P.StepCount = P.StepCount + 1
	if CLIENT and not system.HasFocus() then P.Unfocused = (P.Unfocused or 0) + 1 end
	P.Depth = 0
	local flMem = collectgarbage("count")
	if flMem > P.MemLast then P.Alloc = P.Alloc + flMem - P.MemLast end
	if flMem < P.MemMin then P.MemMin = flMem end
	if flMem > P.MemMax then P.MemMax = flMem end
	P.MemLast = flMem
	if flNow >= P.EndAt then PerfStop(P) end
end

local function PerfArm(P)
	UD_DevWatchKeep.Perf = P
	P.Stop = function() PerfStop(P) end
	if P.Mode.Wrap then
		PerfWrapAll(P)
		timer.Create("UD_DevPerfWrap", 1, 0, function()
			local flStart = PerfSysTime()
			pcall(PerfWrapAll, P)
			local flTime = PerfSysTime() - flStart
			P.WrapPasses = P.WrapPasses + 1
			P.WrapTime = P.WrapTime + flTime
			if flTime > P.WrapMax then P.WrapMax = flTime end
		end)
	end
	timer.Create("UD_DevPerfStop", P.Seconds + 5, 1, P.Stop)
	P.Start = PerfSysTime()
	P.CurStart = CurTime()
	P.EndAt = P.Start + P.Seconds
	if P.Mode.Sample then PerfSamplerStart(P) end
end

local function PerfLaunch(P)
	local bOk, strErr = pcall(PerfArm, P)
	if not bOk then
		P.Report = nil
		PerfStop(P)
		print(string.format("[Perf] The %s capture could not start: %s", P.Realm, tostring(strErr)))
		return
	end
	print(string.format("[Perf] %s capture running for %g s, mode %s%s. Results go to garrysmod/data/%s/perf_%s.txt", P.Realm, P.Seconds, P.ModeName, P.SampleNote and (" (" .. P.SampleNote .. ")") or "", PerfFolder, P.Realm == "client" and "cl" or "sv"))
end

local function PerfArgs(tblArgs)
	local strFirst = string.lower(tostring(tblArgs[1] or ""))
	if strFirst == "stop" or strFirst == "off" then return 0, "full", 5000, true end
	local flSeconds, strMode, intCount = nil, "full", 5000
	for intIndex = 1, 3 do
		local strArg = string.lower(tostring(tblArgs[intIndex] or ""))
		local flNumber = tonumber(strArg)
		if PerfModes[strArg] then
			strMode = strArg
		elseif flNumber and not flSeconds then
			flSeconds = flNumber
		elseif flNumber then
			intCount = math.Clamp(math.floor(flNumber), 100, 10000000)
		end
	end
	return math.Clamp(flSeconds or 10, 1, 120), strMode, intCount, false
end

local function PerfSeries(tblSeries)
	local tblSorted, flSum = {}, 0
	for intIndex, flValue in ipairs(tblSeries) do
		tblSorted[intIndex] = flValue
		flSum = flSum + flValue
	end
	table.sort(tblSorted)
	local intCount = #tblSorted
	local function At(flFraction)
		if intCount == 0 then return 0 end
		return tblSorted[math.Clamp(math.ceil(intCount * flFraction), 1, intCount)] * 1000
	end
	return {N = intCount, Avg = intCount > 0 and flSum / intCount * 1000 or 0, P50 = At(0.5), P95 = At(0.95), P99 = At(0.99), Max = At(1), Sorted = tblSorted}
end

local function PerfSeriesText(S)
	return string.format("n %d  avg %.2f  p50 %.2f  p95 %.2f  p99 %.2f  max %.2f ms", S.N, S.Avg, S.P50, S.P95, S.P99, S.Max)
end

local function PerfCountOver(S, flMs)
	local intCount = 0
	for _, flValue in ipairs(S.Sorted) do
		if flValue * 1000 > flMs then intCount = intCount + 1 end
	end
	return intCount
end

local function PerfLabel(P, fn)
	if P.Wrappers[fn] then return "profiler wrapper", PerfOwnSource end
	local Info = debug.getinfo(fn, "S")
	local strSrc = Info and string.gsub(Info.source or "?", "^@", "") or "?"
	local strLabel = strSrc .. ":" .. tostring(Info and Info.linedefined or 0)
	if P.Names[fn] then strLabel = P.Names[fn] .. "  " .. strLabel end
	return strLabel, strSrc
end

local function PerfCountSection(tblLines, strTitle, tblCounts, intTotal, intMax)
	local tblRows = {}
	for strKey, intCount in pairs(tblCounts) do tblRows[#tblRows + 1] = {strKey, intCount} end
	table.sort(tblRows, function(A, B) return A[2] > B[2] end)
	tblLines[#tblLines + 1] = ""
	tblLines[#tblLines + 1] = string.format("%s: %d entries", strTitle, #tblRows)
	for intIndex = 1, math.min(#tblRows, intMax) do
		tblLines[#tblLines + 1] = string.format("%7d %6.2f%%  %s", tblRows[intIndex][2], tblRows[intIndex][2] * 100 / math.max(intTotal, 1), tblRows[intIndex][1])
	end
end

local function PerfStatSection(P, tblLines, strTitle, tblStats, intSteps, strPer, intMax)
	local tblRows = {}
	for strKey, Stat in pairs(tblStats) do
		if Stat.N > 0 then tblRows[#tblRows + 1] = {strKey, Stat} end
	end
	table.sort(tblRows, function(A, B) return A[2].T > B[2].T end)
	tblLines[#tblLines + 1] = ""
	tblLines[#tblLines + 1] = string.format("%s: %d called, sorted by total time", strTitle, #tblRows)
	tblLines[#tblLines + 1] = string.format("%10s %9s %10s %9s %9s %9s %6s  %s", "total ms", "ms/s", "ms/" .. strPer, "calls", "avg us", "max ms", "ovh%", "name")
	for intIndex = 1, math.min(#tblRows, intMax) do
		local strKey, Stat = tblRows[intIndex][1], tblRows[intIndex][2]
		tblLines[#tblLines + 1] = string.format("%10.2f %9.3f %10.4f %9d %9.1f %9.3f %6.1f  %s", Stat.T * 1000, Stat.T * 1000 / P.Elapsed, Stat.T * 1000 / math.max(intSteps, 1), Stat.N, Stat.T * 1e6 / Stat.N, Stat.M * 1000, math.min(Stat.N * P.Overhead * 100 / math.max(Stat.T, 1e-9), 100), strKey)
	end
	if #tblRows > intMax then tblLines[#tblLines + 1] = string.format("... and %d more", #tblRows - intMax) end
end

local function PerfSampleSection(P, tblLines)
	tblLines[#tblLines + 1] = ""
	if not P.Mode.Sample then
		tblLines[#tblLines + 1] = "Sampler: off in this mode."
		return
	end
	if P.SampleNote then
		tblLines[#tblLines + 1] = "Sampler: " .. P.SampleNote
		return
	end
	local intTotal = math.max(P.Samples, 1)
	local tblFuncs, tblLineCounts, tblFiles, tblRoots, intOwn = {}, {}, {}, {}, 0
	for fn, tblFnLines in pairs(P.SelfLines) do
		local strLabel, strSrc = PerfLabel(P, fn)
		local intFn = 0
		for intLine, intCount in pairs(tblFnLines) do
			intFn = intFn + intCount
			local strKey = strSrc .. ":" .. intLine .. (P.Names[fn] and ("  in " .. P.Names[fn]) or "")
			tblLineCounts[strKey] = (tblLineCounts[strKey] or 0) + intCount
		end
		tblFuncs[strLabel] = (tblFuncs[strLabel] or 0) + intFn
		tblFiles[strSrc] = (tblFiles[strSrc] or 0) + intFn
		if strSrc == PerfOwnSource then intOwn = intOwn + intFn end
	end
	for fn, intCount in pairs(P.Roots) do
		local strLabel = PerfLabel(P, fn)
		tblRoots[strLabel] = (tblRoots[strLabel] or 0) + intCount
	end
	tblLines[#tblLines + 1] = string.format("Sampler: %d samples (%.0f per second), one every %d Lua VM instructions; %d (%.1f%%) landed in this profiler's own code.", P.Samples, P.Samples / P.Elapsed, P.Count, intOwn, intOwn * 100 / intTotal)
	tblLines[#tblLines + 1] = "Samples count Lua instructions run, not time: time inside C calls (traces, finds, rendering, file writes) and inside JIT-compiled loops is not seen here. The timed sections above do include it."
	PerfCountSection(tblLines, "Entry points (outermost Lua function on the stack, inclusive: hook and GM functions, timer callbacks, entity callbacks, net receivers)", tblRoots, intTotal, 30)
	PerfCountSection(tblLines, "Functions (self)", tblFuncs, intTotal, 30)
	PerfCountSection(tblLines, "Lines (self)", tblLineCounts, intTotal, 40)
	PerfCountSection(tblLines, "Files (self)", tblFiles, intTotal, 20)
end

local function PerfCensus(vecFrom)
	local C = {Total = 0, NPCs = 0, Near = 0, Busy = 0, Dormant = 0, Clientside = 0, Classes = {}, NPCClasses = {}, Clientsides = {}}
	for _, ent in ipairs(ents.GetAll()) do
		local strClass = ent:GetClass()
		C.Total = C.Total + 1
		C.Classes[strClass] = (C.Classes[strClass] or 0) + 1
		if CLIENT then
			if ent:EntIndex() < 0 then
				C.Clientside = C.Clientside + 1
				C.Clientsides[strClass] = (C.Clientsides[strClass] or 0) + 1
			end
			if ent.IsDormant and ent:IsDormant() then C.Dormant = C.Dormant + 1 end
		end
		if ent:IsNPC() or (ent.IsNextBot and ent:IsNextBot()) then
			C.NPCs = C.NPCs + 1
			C.NPCClasses[strClass] = (C.NPCClasses[strClass] or 0) + 1
			if vecFrom and ent:GetPos():DistToSqr(vecFrom) <= 9000000 then C.Near = C.Near + 1 end
			if SERVER and ent:IsNPC() and IsValid(ent:GetEnemy()) then C.Busy = C.Busy + 1 end
		end
	end
	return C
end

local function PerfCensusLines(tblLines, C)
	tblLines[#tblLines + 1] = ""
	tblLines[#tblLines + 1] = string.format("Entities: %d total, %d NPCs or nextbots (%d within 3000 of you%s)%s", C.Total, C.NPCs, C.Near, SERVER and (", " .. C.Busy .. " NPCs with an enemy") or "", CLIENT and string.format(", %d dormant, %d clientside (index -1)", C.Dormant, C.Clientside) or "")
	PerfCountSection(tblLines, "Entity classes (top 15)", C.Classes, C.Total, 15)
	PerfCountSection(tblLines, "NPC classes (top 15)", C.NPCClasses, C.NPCs, 15)
	if CLIENT then PerfCountSection(tblLines, "Clientside entity classes (top 10)", C.Clientsides, C.Clientside, 10) end
end

local function PerfConVarText(tblNames)
	local tblParts = {}
	for _, strName in ipairs(tblNames) do
		local bOk, cvar = pcall(GetConVar, strName)
		if bOk and cvar then tblParts[#tblParts + 1] = strName .. "=" .. cvar:GetString() end
	end
	return table.concat(tblParts, "  ")
end

local function PerfMemoryText(P)
	return string.format("  Lua memory: start %.0f KB, end %.0f KB, min %.0f, max %.0f; grew %.0f KB/s between collections (includes the profiler's own allocations)", P.MemStart, P.MemLast, P.MemMin, P.MemMax, P.Alloc / P.Elapsed)
end

local function PerfServerFrameText()
	if not engine.ServerFrameTime then return nil end
	local bOk, flTime, flDeviation = pcall(engine.ServerFrameTime)
	if not bOk or not isnumber(flTime) then return nil end
	return string.format("  engine.ServerFrameTime: %.2f ms, deviation %.2f ms", flTime * 1000, (tonumber(flDeviation) or 0) * 1000)
end

local function PerfHeader(P, strTitle)
	local strJit = "unknown"
	if jit and jit.status then strJit = (jit.status() and "on" or "off") .. " (" .. tostring(jit.version) .. ")" end
	local tblLines = {
		"Gravenmark perf capture: " .. strTitle,
		string.format("%s  map %s  single player %s  branch %s  jit %s", os.date("%Y-%m-%d %H:%M:%S"), game.GetMap(), game.SinglePlayer() and "yes" or "no", tostring(BRANCH), strJit),
		string.format("window %.2f s real, %.2f s game time  mode %s  sampler %s  %d functions wrapped  wrapper overhead %.3f us per call (included in the times below; ovh%% is the share of a row that is likely overhead)", P.Elapsed, P.CurElapsed, P.ModeName, P.Mode.Sample and ("every " .. P.Count .. " instructions") or "off", #P.Restore, P.Overhead * 1e6),
	}
	if P.Mode.Wrap then tblLines[#tblLines + 1] = string.format("profiler cost inside the window: %d rewrap passes for new hooks and entities, %.2f ms total, %.2f ms max", P.WrapPasses, P.WrapTime * 1000, P.WrapMax * 1000) end
	for _, strProblem in ipairs(P.Problems or {}) do tblLines[#tblLines + 1] = "problem: " .. strProblem end
	return tblLines
end

local function PerfTimingSections(P, tblLines, intSteps, strPer)
	if P.Mode.Wrap then
		PerfStatSection(P, tblLines, "Hooks (hook.Add functions, inclusive)", P.Hooks, intSteps, strPer, 80)
		if P.Mode.GM then PerfStatSection(P, tblLines, "Gamemode functions (GM:*, inclusive, nested calls overlap)", P.GM, intSteps, strPer, 60) end
		PerfStatSection(P, tblLines, "Entity methods (per class, inclusive)", P.Ents, intSteps, strPer, 50)
		PerfStatSection(P, tblLines, "Net receivers", P.Net, intSteps, strPer, 30)
	else
		tblLines[#tblLines + 1] = ""
		tblLines[#tblLines + 1] = "Function timing: off in this mode."
	end
	PerfSampleSection(P, tblLines)
end

local function PerfTopTimed(P)
	local strBest, flBest = "-", 0
	for _, tblStats in ipairs({P.Hooks, P.GM, P.Ents, P.Net}) do
		for strKey, Stat in pairs(tblStats) do
			if Stat.T > flBest then strBest, flBest = strKey, Stat.T end
		end
	end
	return strBest, flBest
end

if SERVER then
	util.AddNetworkString("UD_DevWatch")
	util.AddNetworkString("UD_DevPerf")

	local DW = GM.DevWatch
	local Watchers = UD_DevWatchKeep.Watchers or {}
	UD_DevWatchKeep.Watchers = Watchers

	local function Allowed(ply)
		return IsValid(ply) and (game.SinglePlayer() or ply:IsSuperAdmin())
	end

	local function FormatVector(vec)
		return string.format("[%d %d %d]", vec.x, vec.y, vec.z)
	end

	local function Describe(ent)
		if not IsValid(ent) then return "-" end
		if ent:IsPlayer() then return "player" end
		local strNPC = ent:GetNWString("npc", "")
		return (strNPC ~= "" and strNPC or ent:GetClass()) .. "#" .. ent:EntIndex()
	end

	local function NPCLine(ent, vecFrom)
		local tblParts = {string.format("%5d", vecFrom:Distance(ent:GetPos())), Describe(ent), "L" .. ent:GetNWInt("level", 0), string.format("hp %d/%d", ent:Health(), ent:GetMaxHealth()), FormatVector(ent:GetPos())}
		if ent.UD_State then tblParts[#tblParts + 1] = "state " .. ent.UD_State end
		if ent:GetSkin() > 0 then tblParts[#tblParts + 1] = "skin " .. ent:GetSkin() end
		if ent:GetMaterial() ~= "" then tblParts[#tblParts + 1] = "material " .. ent:GetMaterial() end
		if ent:IsNPC() then
			tblParts[#tblParts + 1] = "sched " .. ent:GetCurrentSchedule()
			local entWeapon = ent:GetActiveWeapon()
			tblParts[#tblParts + 1] = IsValid(entWeapon) and ("weapon " .. entWeapon:GetClass()) or "unarmed"
		end
		local entEnemy = ent:GetEnemy()
		if IsValid(entEnemy) then tblParts[#tblParts + 1] = "enemy " .. Describe(entEnemy) end
		if ent.UD_CineActor then tblParts[#tblParts + 1] = ent.UD_CineHeld and "actor, held" or "actor" end
		if ent.UD_Summoned then tblParts[#tblParts + 1] = "summoned" end
		return table.concat(tblParts, "  ")
	end

	local function WriteState(ply)
		local vecPos = ply:GetPos()
		local angAim = ply:EyeAngles()
		local Zone = GAMEMODE:GetZoneAt(vecPos)
		local tblLines = {
			string.format("%s  hour %s  curtime %.1f  map %s", os.date("%Y-%m-%d %H:%M:%S"), GAMEMODE:FormatTimeOfDay(), CurTime(), game.GetMap()),
			string.format("you: level %d  hp %d/%d  %s  aim {%d %d}  zone %s%s", ply:GetLevel(), ply:Health(), ply:GetMaxHealth(), FormatVector(vecPos), angAim.p, angAim.y, Zone and Zone.Name or "-", ply:Alive() and "" or "  DEAD"),
		}
		local tblAll = ents.FindByClass("npc_*")
		local tblNear = {}
		for _, ent in ipairs(tblAll) do
			if ent:IsCreature() and ent:Health() > 0 and (ent.UD_CineActor or ent:GetPos():DistToSqr(vecPos) <= DW.Radius ^ 2) then tblNear[#tblNear + 1] = ent end
		end
		table.sort(tblNear, function(entA, entB) return entA:GetPos():DistToSqr(vecPos) < entB:GetPos():DistToSqr(vecPos) end)
		local intShown = math.min(#tblNear, DW.MaxNPCs)
		tblLines[#tblLines + 1] = string.format("%d NPCs on the map. %d within %d of you or in a cinematic, nearest first:", #tblAll, intShown, DW.Radius)
		for intIndex = 1, intShown do tblLines[#tblLines + 1] = NPCLine(tblNear[intIndex], vecPos) end
		file.Write(DW.Folder .. "/state.txt", table.concat(tblLines, "\n"))
	end

	function GM:DevWatchNote(strText)
		if not next(Watchers) then return end
		file.Append(DW.Folder .. "/notes.txt", string.format("%s  %.1f  %s\n", os.date("%H:%M:%S"), CurTime(), strText))
	end

	net.Receive("UD_DevWatch", function(intLength, ply)
		if not Allowed(ply) then return end
		Watchers[ply] = net.ReadBool() or nil
		if Watchers[ply] then
			file.CreateDir(DW.Folder)
			WriteState(ply)
		end
	end)

	timer.Create("UD_DevWatchState", DW.StateInterval, 0, function()
		for ply in pairs(Watchers) do
			if IsValid(ply) then WriteState(ply) else Watchers[ply] = nil end
		end
	end)

	local function SortedKeys(tbl)
		local tblKeys = table.GetKeys(tbl)
		table.sort(tblKeys)
		return tblKeys
	end

	concommand.Add("UD_Dev_Census", function(ply)
		if IsValid(ply) and not Allowed(ply) then return end
		local DB = GAMEMODE.DataBase
		local tblLines = {}
		for _, strName in ipairs(SortedKeys(DB.Items)) do
			local Item = DB.Items[strName]
			tblLines[#tblLines + 1] = table.concat({"item", strName, GAMEMODE:GetRarity(Item), (Item.Generated or Item.BaseItem) and "generated" or "base", Item.Slot or "-", tostring(Item.Level or 0)}, "\t")
		end
		for _, strName in ipairs(SortedKeys(DB.NPCs)) do
			local NPC = DB.NPCs[strName]
			local strRole = NPC.Quest and "quest" or NPC.Shop and "shop" or NPC.Bank and "bank" or NPC.Auction and "auction" or (NPC.Invincible or NPC.Frozen) and "service" or "fighter"
			tblLines[#tblLines + 1] = table.concat({"npc", strName, strRole, NPC.Boss and "boss" or "-", NPC.Race or "-", NPC.SpawnName or "-", NPC.Ranged and "ranged" or "-"}, "\t")
		end
		for _, strKind in ipairs({"Quests", "Recipes", "Skills", "Masters", "EquipmentSets", "Shops", "Events", "Buffs", "Stats"}) do
			for _, strName in ipairs(SortedKeys(DB[strKind] or {})) do tblLines[#tblLines + 1] = string.lower(strKind) .. "\t" .. strName end
		end
		file.CreateDir(DW.Folder)
		file.Write(DW.Folder .. "/census.txt", table.concat(tblLines, "\n"))
		print(string.format("[Gravenmark] Census of %d lines written to data/%s/census.txt", #tblLines, DW.Folder))
	end)

	local function ActorName(ent)
		return IsValid(ent) and string.format("%s#%d", ent.Name or ent:GetClass(), ent:EntIndex()) or "none"
	end

	local function RelationLines(tblLines, intTick)
		local tblActors = {}
		for _, ent in ipairs(ents.FindByClass("npc_*")) do
			if ent.UD_CineActor and ent:IsNPC() and ent:Health() > 0 then tblActors[#tblActors + 1] = ent end
		end
		tblLines[#tblLines + 1] = string.format("second %d  curtime %.1f  %d actors", intTick, CurTime(), #tblActors)
		for _, entA in ipairs(tblActors) do
			tblLines[#tblLines + 1] = string.format("  %s  %s  race %s%s  enemy %s  state %d  sched %d  hp %d", ActorName(entA), entA:GetClass(), tostring(entA.Race), entA.UD_CineHeld and "  held" or "", ActorName(entA:GetEnemy()), entA:GetNPCState(), entA:GetCurrentSchedule(), entA:Health())
			local tblDone = {}
			for _, entB in ipairs(tblActors) do
				if entB ~= entA and entB.Race ~= entA.Race and not tblDone[entB.Name or entB] then
					tblDone[entB.Name or entB] = true
					tblLines[#tblLines + 1] = string.format("      to %s  disposition %d  visible %s  distance %d", ActorName(entB), entA:Disposition(entB), tostring(entA:Visible(entB)), entA:GetPos():Distance(entB:GetPos()))
				end
			end
		end
	end

	local ProbeHullMin, ProbeHullMax = Vector(-12, -12, 0), Vector(12, 12, 44)
	local ProbeDirs = {{1, 0}, {-1, 0}, {0, 1}, {0, -1}, {1, 1}, {1, -1}, {-1, 1}, {-1, -1}}

	local function ProbeFloor(vecPos, tblFilter, flDown)
		local tr = util.TraceLine({start = vecPos + Vector(0, 0, 48), endpos = vecPos - Vector(0, 0, flDown or 96), mask = MASK_PLAYERSOLID_BRUSHONLY, filter = tblFilter})
		if tr.Hit and not tr.StartSolid and tr.HitNormal.z > 0.6 then return tr.HitPos end
	end

	local function ProbeRoof(vecFloor)
		local tr = util.TraceLine({start = vecFloor + Vector(0, 0, 4), endpos = vecFloor + Vector(0, 0, 3000), mask = MASK_SOLID_BRUSHONLY})
		return tr.Hit and not tr.HitSky, tr.HitPos.z - vecFloor.z
	end

	concommand.Add("UD_Dev_ProbeCave", function(ply, strCommand, tblArgs)
		if IsValid(ply) and not Allowed(ply) then return end
		local strName = string.gsub(tblArgs[1] or "cave", "[^%w_]", "")
		local tblFilter = {}
		for _, strClass in ipairs({"func_door", "func_door_rotating", "prop_door_rotating", "func_movelinear"}) do
			for _, entDoor in ipairs(ents.FindByClass(strClass)) do tblFilter[#tblFilter + 1] = entDoor end
		end
		local vecSeed = ProbeFloor(Vector(tonumber(tblArgs[2]) or 0, tonumber(tblArgs[3]) or 0, tonumber(tblArgs[4]) or 0), tblFilter, 800)
		local intMax = math.Clamp(math.floor(tonumber(tblArgs[5] or "") or 3000), 50, 12000)
		local flStep = math.Clamp(tonumber(tblArgs[6] or "") or 48, 16, 128)
		if not vecSeed then
			print("[Probe] no floor under the seed point")
			return
		end
		local tblCells, tblQueue, tblLines = {}, {vecSeed}, {}
		local function Key(vecPos) return math.Round(vecPos.x / flStep) .. " " .. math.Round(vecPos.y / flStep) .. " " .. math.floor(vecPos.z / 64) end
		tblCells[Key(vecSeed)] = true
		local intHead, intOpen = 1, 0
		while tblQueue[intHead] and intHead <= intMax do
			local vecFloor = tblQueue[intHead]
			intHead = intHead + 1
			local boolRoof, flRoof = ProbeRoof(vecFloor)
			local intWalls = 0
			if boolRoof then
				for _, Dir in ipairs(ProbeDirs) do
					local vecNext = ProbeFloor(vecFloor + Vector(Dir[1] * flStep, Dir[2] * flStep, 0), tblFilter)
					local boolPass = vecNext and not util.TraceHull({start = vecFloor + Vector(0, 0, 20), endpos = vecNext + Vector(0, 0, 20), mins = ProbeHullMin, maxs = ProbeHullMax, mask = MASK_PLAYERSOLID_BRUSHONLY, filter = tblFilter}).Hit
					if boolPass then
						local strKey = Key(vecNext)
						if not tblCells[strKey] then
							tblCells[strKey] = true
							tblQueue[#tblQueue + 1] = vecNext
						end
					else
						intWalls = intWalls + 1
					end
				end
			else
				intOpen = intOpen + 1
			end
			tblLines[#tblLines + 1] = string.format("%d %d %d %s %d %d", vecFloor.x, vecFloor.y, vecFloor.z, boolRoof and "roof" or "open", math.min(flRoof, 9999), intWalls)
		end
		file.CreateDir(DW.Folder)
		file.Write(DW.Folder .. "/probe_" .. strName .. ".txt", table.concat(tblLines, "\n"))
		print(string.format("[Probe] %s: %d cells (%d open to the sky), %s, written to probe_%s.txt", strName, #tblLines, intOpen, tblQueue[intHead] and "stopped at the cell limit" or "fully explored", strName))
	end)

	concommand.Add("UD_Dev_PlaceProps", function(ply, strCommand, tblArgs)
		if IsValid(ply) and not Allowed(ply) then return end
		local strFile = DW.Folder .. "/" .. string.gsub(tblArgs[1] or "props.txt", "[^%w_%.]", "")
		local tblPlan = util.JSONToTable(file.Read(strFile, "DATA") or "")
		if not istable(tblPlan) then
			print("[Props] could not read " .. strFile)
			return
		end
		local intAdded, intSkipped, intRemoved = 0, 0, 0
		for _, Entry in ipairs(tblPlan) do
			local vecPos = istable(Entry.pos) and Vector(Entry.pos[1], Entry.pos[2], Entry.pos[3])
			if vecPos and isstring(Entry.model) and Entry.remove then
				for intKey = #GAMEMODE.MapEntities.WorldProps, 1, -1 do
					local Prop = GAMEMODE.MapEntities.WorldProps[intKey]
					if Prop.Model == Entry.model and Prop.Position and Prop.Position:DistToSqr(vecPos) < 32 * 32 then
						GAMEMODE:RemoveWorldProp(intKey)
						intRemoved = intRemoved + 1
					end
				end
			elseif vecPos and isstring(Entry.model) then
				local boolExists = false
				for _, Prop in ipairs(GAMEMODE.MapEntities.WorldProps) do
					if Prop.Model == Entry.model and Prop.Position and Prop.Position:DistToSqr(vecPos) < 32 * 32 then boolExists = true break end
				end
				if boolExists then
					intSkipped = intSkipped + 1
				else
					GAMEMODE:CreateWorldProp(Entry.model, vecPos, Angle(0, tonumber(Entry.yaw) or 0, 0), nil, true, false)
					intAdded = intAdded + 1
				end
			end
		end
		print(string.format("[Props] %d added, %d already there, %d removed (not saved to the map file until the map is saved)", intAdded, intSkipped, intRemoved))
	end)

	concommand.Add("UD_Dev_Relations", function(ply, strCommand, tblArgs)
		if IsValid(ply) and not Allowed(ply) then return end
		local intSeconds = math.Clamp(math.floor(tonumber(tblArgs[1] or "") or 1), 1, 30)
		local tblLines = {}
		file.CreateDir(DW.Folder)
		for intTick = 0, intSeconds - 1 do
			timer.Simple(intTick, function()
				RelationLines(tblLines, intTick)
				file.Write(DW.Folder .. "/relations.txt", table.concat(tblLines, "\n"))
			end)
		end
		print(string.format("[Gravenmark] Writing cinematic actor relations to data/%s/relations.txt for %d s", DW.Folder, intSeconds))
	end)

	local function PerfReportServer(P)
		local ply = IsValid(P.Player) and P.Player or player.GetAll()[1]
		local vecPos = IsValid(ply) and ply:GetPos() or nil
		local Ticks = PerfSeries(P.Steps)
		local flInterval = engine.TickInterval()
		local flTicks = P.StepCount / P.Elapsed
		local flLuaTick = P.Top * 1000 / math.max(P.StepCount, 1)
		local tblLines = PerfHeader(P, "server")
		tblLines[#tblLines + 1] = "dev watch state writer " .. (next(Watchers) and "on (state.txt every second)" or "off")
		if vecPos then tblLines[#tblLines + 1] = string.format("you: %s  zone %s", PerfVector(vecPos), PerfZone(vecPos)) end
		tblLines[#tblLines + 1] = "convars: " .. PerfConVarText({"host_timescale", "sv_cheats", "ai_disabled", "ai_serverragdolls", "phys_timescale", "g_ragdoll_maxcount", "sv_maxvelocity"})
		tblLines[#tblLines + 1] = ""
		tblLines[#tblLines + 1] = "Ticks"
		tblLines[#tblLines + 1] = string.format("  %d ticks in %.2f s: %.1f ticks per second achieved, nominal %.1f (tick interval %.2f ms)", P.StepCount, P.Elapsed, flTicks, 1 / flInterval, flInterval * 1000)
		tblLines[#tblLines + 1] = "  time between ticks: " .. PerfSeriesText(Ticks)
		local strServerFrame = PerfServerFrameText()
		if strServerFrame then tblLines[#tblLines + 1] = strServerFrame end
		if P.Mode.Wrap then tblLines[#tblLines + 1] = string.format("  Lua in timed entry points (hooks, GM, entity methods, net; nested calls counted once): %.2f ms per tick, %.1f ms per second", flLuaTick, P.Top * 1000 / P.Elapsed) end
		tblLines[#tblLines + 1] = PerfMemoryText(P)
		PerfCensusLines(tblLines, PerfCensus(vecPos))
		PerfTimingSections(P, tblLines, P.StepCount, "tick")
		file.CreateDir(PerfFolder)
		file.Write(PerfFolder .. "/perf_sv.txt", table.concat(tblLines, "\n"))
		local strTop, flTop = PerfTopTimed(P)
		print(string.format("[Perf] server %.1f s, mode %s: %.1f ticks/s (nominal %.1f), tick gap p95 %.1f max %.1f ms%s. Written to garrysmod/data/%s/perf_sv.txt", P.Elapsed, P.ModeName, flTicks, 1 / flInterval, Ticks.P95, Ticks.Max, P.Mode.Wrap and string.format(", Lua %.2f ms/tick, top %s %.2f ms/tick", flLuaTick, strTop, flTop * 1000 / math.max(P.StepCount, 1)) or "", PerfFolder))
	end

	local function PerfServerCommand(ply, flSeconds, strMode, intCount)
		local Running = UD_DevWatchKeep.Perf
		if not (flSeconds > 0) then
			if Running and Running.Stop then Running.Stop() else print("[Perf] No server capture is running.") end
			return
		end
		if Running and not Running.Stopped then
			print("[Perf] A server capture is already running. UD_Dev_Perf stop ends it.")
			return
		end
		local P = PerfBegin("server", math.Clamp(flSeconds, 1, 120), PerfModes[strMode] and strMode or "full", math.Clamp(math.floor(intCount), 100, 10000000))
		P.Player = ply
		P.Report = PerfReportServer
		PerfAddHook(P, "Tick", function() PerfStep(P) end)
		PerfLaunch(P)
	end

	net.Receive("UD_DevPerf", function(intLength, ply)
		if not Allowed(ply) then return end
		local flSeconds = net.ReadFloat()
		local strMode = net.ReadString()
		local intCount = net.ReadUInt(32)
		PerfServerCommand(ply, flSeconds, strMode, intCount)
	end)

	concommand.Add("UD_Dev_PerfSV", function(ply, strCommand, tblArgs)
		if IsValid(ply) and not Allowed(ply) then return end
		local flSeconds, strMode, intCount, boolStop = PerfArgs(tblArgs)
		PerfServerCommand(ply, boolStop and 0 or flSeconds, strMode, intCount)
	end)
end

if CLIENT then
	local DW = GM.DevWatch
	local Watch = UD_DevWatchKeep.Live

	local function Stamp()
		return string.format("%s +%.1fs", os.date("%H:%M:%S"), RealTime() - Watch.Start)
	end

	local function SetWatching(boolOn)
		net.Start("UD_DevWatch")
		net.WriteBool(boolOn)
		net.SendToServer()
	end

	local function CinematicText()
		local Status = GAMEMODE.GetCinematicStatus and GAMEMODE:GetCinematicStatus()
		if not Status then return "" end
		return string.format("  cinematic: %s, %s %.1f s", Status.Name or ("shot " .. Status.Index), Status.Stage or "?", Status.Clock or 0)
	end

	local function AddLog(strLine)
		table.insert(Watch.Log, strLine)
		while #Watch.Log > DW.Frames * 2 do table.remove(Watch.Log, 1) end
		file.Write(DW.Folder .. "/frames.txt", "Newest last.\n" .. table.concat(Watch.Log, "\n"))
	end

	local function CaptureFrame()
		local intScreenW, intScreenH = ScrW(), ScrH()
		local intWidth = math.min(DW.Width, intScreenW)
		local intHeight = math.Round(intWidth * intScreenH / intScreenW)
		local rtSmall = GetRenderTarget("UD_DevWatch_" .. intWidth .. "x" .. intHeight, intWidth, intHeight)
		render.UpdateScreenEffectTexture()
		local texScreen = render.GetScreenEffectTexture()
		render.PushRenderTarget(rtSmall)
		render.DrawTextureToScreenRect(texScreen, 0, 0, intScreenW, intScreenH)
		local strData = render.Capture({format = "jpeg", quality = DW.Quality, x = 0, y = 0, w = intWidth, h = intHeight})
		render.PopRenderTarget()
		return strData, texScreen
	end

	function GM:DrawOverlay()
		if not Watch or UD_DevWatchKeep.Perf or (not Watch.SnapNow and RealTime() < Watch.NextFrame) then return end
		local Status = self.GetCinematicStatus and self:GetCinematicStatus()
		if Status and Status.Recording then return end
		Watch.SnapNow = nil
		Watch.NextFrame = RealTime() + Watch.Interval
		local strData, texScreen = CaptureFrame()
		if not strData then return end
		if not Watch.SizeLogged then
			Watch.SizeLogged = true
			AddLog(string.format("screen %dx%d, screen buffer %dx%d", ScrW(), ScrH(), texScreen:Width(), texScreen:Height()))
		end
		Watch.Frame = Watch.Frame + 1
		local strFile = string.format("frame_%02d.jpg", (Watch.Frame - 1) % DW.Frames + 1)
		file.Write(DW.Folder .. "/" .. strFile, strData)
		AddLog(string.format("%s  %s%s", strFile, Stamp(), CinematicText()))
	end

	local function RunInboxLine(strLine)
		local strEvery = string.match(strLine, "^every%s+([%d%.]+)$")
		local strMaterial = string.match(strLine, "^material%s+(%S+)$")
		if strLine == "snap" then
			Watch.SnapNow = true
		elseif strMaterial then
			AddLog(string.format("%s  material %s: file %s, %s", Stamp(), strMaterial, file.Exists("materials/" .. strMaterial .. ".vmt", "GAME") and "found" or "missing", Material(strMaterial):IsError() and "error material" or "loads"))
		elseif strEvery then
			Watch.Interval = math.max(tonumber(strEvery) or DW.Interval, DW.MinInterval)
			Watch.NextFrame = 0
		else
			LocalPlayer():ConCommand(strLine)
		end
		AddLog(Stamp() .. "  ran: " .. strLine)
	end

	hook.Add("Think", "UD_DevWatchInbox", function()
		if not Watch or RealTime() < Watch.NextInbox then return end
		Watch.NextInbox = RealTime() + DW.InboxCheck
		local strPath = DW.Folder .. "/inbox.txt"
		if not file.Exists(strPath, "DATA") then return end
		local strText = file.Read(strPath, "DATA") or ""
		file.Delete(strPath)
		for strLine in string.gmatch(strText, "[^\r\n]+") do
			strLine = string.Trim(strLine)
			if strLine ~= "" then RunInboxLine(strLine) end
		end
	end)

	concommand.Add("UD_Dev_Watch", function(ply, strCommand, tblArgs)
		if not game.SinglePlayer() and not LocalPlayer():IsSuperAdmin() then
			print("[Watch] Only in single player or for superadmins.")
			return
		end
		local strArg = string.lower(tblArgs[1] or "")
		if Watch and (strArg == "" or strArg == "off") then
			Watch = nil
			UD_DevWatchKeep.Live = nil
			SetWatching(false)
			print("[Watch] Off.")
			return
		end
		if strArg == "off" then return end
		file.CreateDir(DW.Folder)
		for _, strFile in ipairs(file.Find(DW.Folder .. "/*", "DATA")) do file.Delete(DW.Folder .. "/" .. strFile) end
		Watch = {Start = RealTime(), Interval = math.max(tonumber(strArg) or DW.Interval, DW.MinInterval), NextFrame = 0, NextInbox = 0, Frame = 0, Log = {}}
		UD_DevWatchKeep.Live = Watch
		SetWatching(true)
		print(string.format("[Watch] On. A picture every %.2g s and the NPC state every second go to garrysmod/data/%s/. Lines written to inbox.txt there run as console commands. UD_Dev_Watch again turns it off.", Watch.Interval, DW.Folder))
	end)

	local PerfConVarsClient = {"fps_max", "fps_max_nofocus", "mat_queue_mode", "gmod_mcore_test", "cl_threaded_bone_setup", "r_threaded_renderables", "r_threaded_particles", "mat_vsync", "mat_antialias", "mat_picmip", "r_lod", "r_rootlod", "r_3dsky", "r_drawdetailprops", "cl_detaildist", "cl_detailfade", "r_shadows", "r_shadowrendertotexture", "r_flashlightdepthtexture", "mat_hdr_level", "mat_motion_blur_enabled", "r_decals", "cl_ragdoll_physics_enable", "g_ragdoll_maxcount"}

	local function PerfReportClient(P)
		local ply = LocalPlayer()
		local vecPos = IsValid(ply) and ply:GetPos() or Vector(0, 0, 0)
		local angAim = IsValid(ply) and ply:EyeAngles() or Angle(0, 0, 0)
		local bOkLevel, intLevel = pcall(function() return ply:GetLevel() end)
		local Frames = PerfSeries(P.Steps)
		local Render = PerfSeries(P.Render)
		local flFps = P.StepCount / P.Elapsed
		local flLuaFrame = P.Top * 1000 / math.max(P.StepCount, 1)
		local tblLines = PerfHeader(P, "client")
		tblLines[#tblLines + 1] = string.format("screen %dx%d  dev watch %s", ScrW(), ScrH(), Watch and "on (frame captures paused during the capture)" or "off")
		tblLines[#tblLines + 1] = string.format("you: level %s  %s  zone %s  aim {%d %d}%s", bOkLevel and tostring(intLevel) or "?", PerfVector(vecPos), PerfZone(vecPos), angAim.p, angAim.y, IsValid(ply) and not ply:Alive() and "  DEAD" or "")
		tblLines[#tblLines + 1] = "convars: " .. PerfConVarText(PerfConVarsClient)
		tblLines[#tblLines + 1] = ""
		tblLines[#tblLines + 1] = "Frames"
		tblLines[#tblLines + 1] = string.format("  %d frames in %.2f s: %.1f fps average", P.StepCount, P.Elapsed, flFps)
		if (P.Unfocused or 0) > 0 then tblLines[#tblLines + 1] = string.format("  WINDOW NOT FOCUSED for %d of %d frames: fps_max_nofocus %s caps the frame rate, so frame times show the cap, not the real cost", P.Unfocused, P.StepCount, GetConVar("fps_max_nofocus") and GetConVar("fps_max_nofocus"):GetString() or "?") end
		tblLines[#tblLines + 1] = "  frame time: " .. PerfSeriesText(Frames)
		tblLines[#tblLines + 1] = string.format("  slow frames: %d over 33.3 ms, %d over 50 ms, %d over 100 ms", PerfCountOver(Frames, 33.3), PerfCountOver(Frames, 50), PerfCountOver(Frames, 100))
		tblLines[#tblLines + 1] = "  render phase, PreRender to PostRender on the main thread: " .. PerfSeriesText(Render)
		local strServerFrame = PerfServerFrameText()
		if strServerFrame then tblLines[#tblLines + 1] = strServerFrame end
		if P.Mode.Wrap then tblLines[#tblLines + 1] = string.format("  Lua in timed entry points (hooks, GM, entity methods, net; nested calls counted once): %.2f ms per frame, %.1f%% of frame time", flLuaFrame, P.Top * 100 / P.Elapsed) end
		tblLines[#tblLines + 1] = PerfMemoryText(P)
		PerfCensusLines(tblLines, PerfCensus(vecPos))
		PerfTimingSections(P, tblLines, P.StepCount, "frame")
		file.CreateDir(PerfFolder)
		file.Write(PerfFolder .. "/perf_cl.txt", table.concat(tblLines, "\n"))
		local strTop, flTop = PerfTopTimed(P)
		local strSummary = string.format("[Perf] client %.1f s, mode %s: %.1f fps%s, frame p50 %.1f p95 %.1f p99 %.1f max %.1f ms%s. Written to garrysmod/data/%s/perf_cl.txt", P.Elapsed, P.ModeName, flFps, (P.Unfocused or 0) > 0 and string.format(" (window not focused for %d of %d frames)", P.Unfocused, P.StepCount) or "", Frames.P50, Frames.P95, Frames.P99, Frames.Max, P.Mode.Wrap and string.format(", Lua %.2f ms/frame, top %s %.2f ms/frame", flLuaFrame, strTop, flTop * 1000 / math.max(P.StepCount, 1)) or "", PerfFolder)
		print(strSummary)
		if Watch then AddLog(Stamp() .. "  " .. strSummary) end
	end

	concommand.Add("UD_Dev_Perf", function(ply, strCommand, tblArgs)
		if not game.SinglePlayer() and not LocalPlayer():IsSuperAdmin() then
			print("[Perf] Only in single player or for superadmins.")
			return
		end
		local flSeconds, strMode, intCount, boolStop = PerfArgs(tblArgs)
		net.Start("UD_DevPerf")
		net.WriteFloat(flSeconds)
		net.WriteString(strMode)
		net.WriteUInt(intCount, 32)
		net.SendToServer()
		local Running = UD_DevWatchKeep.Perf
		if boolStop then
			if Running and Running.Stop then Running.Stop() else print("[Perf] No client capture is running.") end
			return
		end
		if Running and not Running.Stopped then
			print("[Perf] A client capture is already running. UD_Dev_Perf stop ends it.")
			return
		end
		local P = PerfBegin("client", flSeconds, strMode, intCount)
		P.Render = {}
		P.Report = PerfReportClient
		PerfAddHook(P, "Think", function() PerfStep(P) end)
		PerfAddHook(P, "PreRender", function() P.RenderStart = PerfSysTime() end)
		PerfAddHook(P, "PostRender", function()
			if P.RenderStart then
				P.Render[#P.Render + 1] = PerfSysTime() - P.RenderStart
				P.RenderStart = nil
			end
		end)
		PerfLaunch(P)
	end)
end
