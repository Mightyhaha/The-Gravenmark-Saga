GM.OreScatter = {
	VeinsPerRadius = 300,
	MinVeins = 3,
	MaxVeins = 10,
	Attempts = 300,
	VeinSpacing = 350,
	CampSpacing = 450,
	PlayerSpawnSpacing = 300,
	RoadSpacing = 140,
	MaxSlope = 0.82,
	BorderMargin = 400,
	Footprint = 40,
	FootprintStep = 40,
	MaxVeinWidth = 90,
	MaxVeinHeight = 70,
	Ground = {[MAT_DIRT] = true, [MAT_GRASS] = true, [MAT_SAND] = true, [MAT_SNOW] = true, [MAT_FOLIAGE] = true},
	KeepOut = {
		{Name = "Vane's Hold castle", Center = Vector(7940, 13670, 0), Radius = 1750},
	},
	Rings = {
		["Vane's Hold"] = {Inner = 1750, Outer = 2600},
		["Gravenmark Keep"] = {Inner = 2100},
	},
}

if CLIENT or not game.SinglePlayer() then return end

local function Dist2D(a, b)
	local dx, dy = a.x - b.x, a.y - b.y
	return math.sqrt(dx * dx + dy * dy)
end

local function DistToSegment2D(p, a, b)
	local abx, aby = b.x - a.x, b.y - a.y
	local flLen = abx * abx + aby * aby
	local t = flLen > 0 and math.Clamp(((p.x - a.x) * abx + (p.y - a.y) * aby) / flLen, 0, 1) or 0
	local dx, dy = p.x - (a.x + abx * t), p.y - (a.y + aby * t)
	return math.sqrt(dx * dx + dy * dy)
end

local function OreBandRange(Ore)
	local intLow = Ore.Band == 1 and 1 or (Ore.Band - 1) * 20
	local intHigh = Ore.Band == #GAMEMODE.OreTypes and GAMEMODE.MaxLevel or Ore.Band * 20 - 1
	return intLow, intHigh
end

local function OresForLevels(intMin, intMax, intCount)
	local tblShares = {}
	local intSpan = intMax - intMin + 1
	for _, Ore in ipairs(GAMEMODE.OreTypes) do
		local intLow, intHigh = OreBandRange(Ore)
		local intOverlap = math.min(intMax, intHigh) - math.max(intMin, intLow) + 1
		if intOverlap > 0 then table.insert(tblShares, {Key = Ore.Key, Exact = intCount * intOverlap / intSpan}) end
	end
	if #tblShares == 0 then return {} end
	local intGiven = 0
	for _, Share in ipairs(tblShares) do
		Share.Count = math.floor(Share.Exact)
		intGiven = intGiven + Share.Count
	end
	table.sort(tblShares, function(a, b) return a.Exact - a.Count > b.Exact - b.Count end)
	for i = 1, intCount - intGiven do
		local Share = tblShares[(i - 1) % #tblShares + 1]
		Share.Count = Share.Count + 1
	end
	local tblOres = {}
	for _, Share in ipairs(tblShares) do
		for i = 1, Share.Count do table.insert(tblOres, Share.Key) end
	end
	return tblOres
end

local function TraceGround(x, y, flStart, flEnd, Settings, tblSurfaces)
	local tr = util.TraceLine({start = Vector(x, y, flStart), endpos = Vector(x, y, flEnd), mask = MASK_SOLID})
	if not tr.Hit or tr.StartSolid or tr.HitSky or tr.HitNoDraw then return nil, "sky" end
	if tr.HitTexture == "**studio**" or (IsValid(tr.Entity) and not tr.Entity:IsWorld()) then return nil, "prop" end
	if not Settings.Ground[tr.MatType] then
		if tblSurfaces then
			local strMat = tr.MatType and tr.MatType > 0 and string.char(tr.MatType) or "?"
			tblSurfaces[strMat] = (tblSurfaces[strMat] or 0) + 1
		end
		return nil, "surface"
	end
	if tr.HitNormal.z < Settings.MaxSlope then return nil, "slope" end
	if bit.band(util.PointContents(tr.HitPos + Vector(0, 0, 8)), CONTENTS_WATER) ~= 0 then return nil, "water" end
	return tr.HitPos
end

local function SkyStart(x, y, flTop)
	local flStart = flTop
	for i = 1, 6 do
		if bit.band(util.PointContents(Vector(x, y, flStart)), CONTENTS_SOLID) == 0 then return flStart end
		flStart = flStart - 256
	end
	return flStart
end

local function FindSpot(x, y, flTop, flBottom, Settings, tblSurfaces)
	local vecGround, strWhy = TraceGround(x, y, SkyStart(x, y, flTop), flBottom, Settings, tblSurfaces)
	if not vecGround then return nil, strWhy end
	local f = Settings.Footprint
	for _, vecOffset in ipairs({Vector(f, 0, 0), Vector(-f, 0, 0), Vector(0, f, 0), Vector(0, -f, 0)}) do
		local vecSide = TraceGround(x + vecOffset.x, y + vecOffset.y, vecGround.z + 120, vecGround.z - 80, Settings)
		if not vecSide or math.abs(vecSide.z - vecGround.z) > Settings.FootprintStep then return nil, "cramped" end
	end
	return vecGround
end

local function SpotFits(vecPos, Zone, boolRing, tblPlaced, Settings)
	for _, Keep in ipairs(Settings.KeepOut) do
		if Dist2D(vecPos, Keep.Center) < Keep.Radius then return false, "castle" end
	end
	local Owner = GAMEMODE:GetZoneAt(vecPos)
	if boolRing then
		if Owner and Owner ~= Zone then return false, "zone" end
	elseif Owner ~= Zone then
		return false, "zone"
	end
	for _, Other in ipairs(GAMEMODE.MapEntities.Zones) do
		if Other ~= Zone and Dist2D(vecPos, Other.Position) < Other.Radius + Settings.BorderMargin then return false, "border" end
	end
	for _, Vein in ipairs(GAMEMODE.MapEntities.OreVeins) do
		if Dist2D(vecPos, Vein.Position) < Settings.VeinSpacing then return false, "vein" end
	end
	for _, vecOther in ipairs(tblPlaced) do
		if Dist2D(vecPos, vecOther) < Settings.VeinSpacing then return false, "vein" end
	end
	for _, Spawn in ipairs(GAMEMODE.MapEntities.NPCSpawnPoints) do
		if Spawn.Position and Dist2D(vecPos, Spawn.Position) < Settings.CampSpacing then return false, "camp" end
	end
	for _, Spawn in ipairs(GAMEMODE.MapEntities.PlayerSpawns) do
		if Spawn.Position and Dist2D(vecPos, Spawn.Position) < Settings.PlayerSpawnSpacing then return false, "spawn" end
	end
	for _, Route in ipairs(GAMEMODE.MapEntities.PatrolRoutes or {}) do
		local tblPoints = Route.Points or {}
		for i = 1, #tblPoints - 1 do
			if DistToSegment2D(vecPos, tblPoints[i], tblPoints[i + 1]) < Settings.RoadSpacing then return false, "road" end
		end
		if Route.Mode == "loop" and #tblPoints > 2 and DistToSegment2D(vecPos, tblPoints[#tblPoints], tblPoints[1]) < Settings.RoadSpacing then return false, "road" end
	end
	return true
end

local function InScatterArea(vecPos, Zone, tblRing)
	local flDist = Dist2D(vecPos, Zone.Position)
	if tblRing then return flDist >= (tblRing.Inner or 0) and flDist <= (tblRing.Outer or Zone.Radius) end
	return flDist <= Zone.Radius
end

local function SmallVeinModels(Settings)
	local tblSmall, tblSizes = {}, {}
	local strSmallest, flSmallest
	for _, strModel in ipairs(GAMEMODE.OreVeinModels) do
		if util.IsValidModel(strModel) then
			local entProbe = ents.Create("prop_dynamic")
			if IsValid(entProbe) then
				entProbe:SetModel(strModel)
				local vecMins, vecMaxs = entProbe:GetModelBounds()
				entProbe:Remove()
				local vecSize = vecMaxs - vecMins
				local flWidth = math.max(vecSize.x, vecSize.y)
				local boolSmall = flWidth <= Settings.MaxVeinWidth and vecSize.z <= Settings.MaxVeinHeight
				if boolSmall then table.insert(tblSmall, strModel) end
				if not flSmallest or flWidth < flSmallest then strSmallest, flSmallest = strModel, flWidth end
				table.insert(tblSizes, string.format("%s %dx%d%s", string.GetFileFromFilename(strModel), math.Round(flWidth), math.Round(vecSize.z), boolSmall and "" or " (too big)"))
			end
		end
	end
	if #tblSmall == 0 and strSmallest then table.insert(tblSmall, strSmallest) end
	return tblSmall, tblSizes
end

local function ScatterZone(Zone, Settings, flTop, flBottom, tblNew, tblModels)
	local tblRing = Settings.Rings[Zone.Name]
	local intWanted = math.Clamp(math.Round(Zone.Radius / Settings.VeinsPerRadius), Settings.MinVeins, Settings.MaxVeins)
	local intHave = 0
	for _, Vein in ipairs(GAMEMODE.MapEntities.OreVeins) do
		if InScatterArea(Vein.Position, Zone, tblRing) and (tblRing or GAMEMODE:GetZoneAt(Vein.Position) == Zone) then intHave = intHave + 1 end
	end
	local tblReport = {Zone = Zone, Wanted = math.max(intWanted - intHave, 0), Placed = {}, Reasons = {}, Surfaces = {}}
	if tblReport.Wanted == 0 then return tblReport end
	local tblOres = OresForLevels(Zone.MinLevel, Zone.MaxLevel, tblReport.Wanted)
	local flInner = tblRing and (tblRing.Inner or 0) or 0
	local flOuter = tblRing and (tblRing.Outer or Zone.Radius) or Zone.Radius
	local tblPlaced = {}
	local intAttempts = 0
	for _, strOre in ipairs(tblOres) do
		while intAttempts < Settings.Attempts do
			intAttempts = intAttempts + 1
			local flTheta = math.Rand(0, math.pi * 2)
			local flDist = math.sqrt(math.Rand((flInner / flOuter) ^ 2, 1)) * flOuter
			local x, y = Zone.Position.x + math.cos(flTheta) * flDist, Zone.Position.y + math.sin(flTheta) * flDist
			local vecSpot, strWhy = FindSpot(x, y, flTop, flBottom, Settings, tblReport.Surfaces)
			local boolFits = false
			if vecSpot then boolFits, strWhy = SpotFits(vecSpot, Zone, tblRing ~= nil, tblPlaced, Settings) end
			if boolFits then
				table.insert(tblPlaced, vecSpot)
				GAMEMODE:CreateOreVein(vecSpot, Angle(0, math.random(0, 359), 0), strOre, nil, tblModels[math.random(#tblModels)])
				table.insert(tblNew, GAMEMODE.MapEntities.OreVeins[#GAMEMODE.MapEntities.OreVeins])
				tblReport.Placed[strOre] = (tblReport.Placed[strOre] or 0) + 1
				break
			end
			tblReport.Reasons[strWhy] = (tblReport.Reasons[strWhy] or 0) + 1
		end
	end
	return tblReport
end

local function CountText(tbl)
	local tblParts = {}
	for strKey, intCount in SortedPairsByValue(tbl, true) do table.insert(tblParts, strKey .. " " .. intCount) end
	return table.concat(tblParts, ", ")
end

local function Say(ply, strText)
	print("[Ore scatter] " .. strText)
	if IsValid(ply) then ply:ChatPrint(strText) end
end

concommand.Add("UD_Dev_ScatterOres", function(ply, command, args)
	if IsValid(ply) and not ply:IsAdmin() then return end
	local tblLast = GAMEMODE.OreScatterLast or {}
	if args[1] == "undo" then
		local intRemoved = 0
		for i = #tblLast, 1, -1 do
			for intKey, Vein in ipairs(GAMEMODE.MapEntities.OreVeins) do
				if Vein == tblLast[i] then
					GAMEMODE:RemoveOreVein(intKey)
					intRemoved = intRemoved + 1
					break
				end
			end
		end
		GAMEMODE.OreScatterLast = {}
		Say(ply, "Removed " .. intRemoved .. " ore veins from the last scatter.")
		return
	end
	local Settings = GAMEMODE.OreScatter
	local Bounds = GAMEMODE.WorldMapBounds
	local flTop = (Bounds and Bounds.Top or 4096) - 64
	local flBottom = (Bounds and Bounds.Bottom or -8192) + 64
	local strFilter = string.lower(table.concat(args, " "))
	local tblModels, tblSizes = SmallVeinModels(Settings)
	print("[Ore scatter] Rock models (width x height): " .. table.concat(tblSizes, ", "))
	if #tblModels == 0 then
		Say(ply, "No ore vein rock models are mounted.")
		return
	end
	local tblNew = {}
	local intZones = 0
	for _, Zone in ipairs(GAMEMODE.MapEntities.Zones) do
		if (tonumber(Zone.MaxLevel) or 0) > 0 and (strFilter == "" or string.find(string.lower(Zone.Name), strFilter, 1, true)) then
			intZones = intZones + 1
			local tblReport = ScatterZone(Zone, Settings, flTop, flBottom, tblNew, tblModels)
			local intPlaced = 0
			for _, intCount in pairs(tblReport.Placed) do intPlaced = intPlaced + intCount end
			local strLine = Zone.Name .. " (" .. Zone.MinLevel .. "-" .. Zone.MaxLevel .. "): placed " .. intPlaced .. " of " .. tblReport.Wanted
			if intPlaced > 0 then strLine = strLine .. " [" .. CountText(tblReport.Placed) .. "]" end
			if intPlaced < tblReport.Wanted then
				strLine = strLine .. ". Rejected: " .. CountText(tblReport.Reasons)
				if next(tblReport.Surfaces) then strLine = strLine .. ". Surface types skipped: " .. CountText(tblReport.Surfaces) end
			end
			Say(ply, strLine)
		end
	end
	if intZones == 0 then
		Say(ply, "No levelled zone matches '" .. strFilter .. "'.")
		return
	end
	GAMEMODE.OreScatterLast = tblNew
	Say(ply, "Placed " .. #tblNew .. " ore veins, using " .. #tblModels .. " small rock models. Look them over in the map editor (Ore veins mode). UD_Dev_ScatterOres undo removes them; press Save map to keep them.")
end)
