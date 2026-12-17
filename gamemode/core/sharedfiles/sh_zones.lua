local Player = FindMetaTable("Player")

GM.MapEntities = GM.MapEntities or {}
GM.MapEntities.Zones = GM.MapEntities.Zones or {}
GM.WorldMapBounds = nil

function GM:GetZoneAt(vecPosition)
	local tblBest, flBestRadius = nil, math.huge
	for _, Zone in ipairs(self.MapEntities.Zones) do
		local flDistSqr = (vecPosition.x - Zone.Position.x) ^ 2 + (vecPosition.y - Zone.Position.y) ^ 2
		if flDistSqr <= Zone.Radius ^ 2 and Zone.Radius < flBestRadius then
			tblBest, flBestRadius = Zone, Zone.Radius
		end
	end
	return tblBest
end

function GM:GetZoneLevelText(Zone)
	local intMin, intMax = tonumber(Zone.MinLevel) or 0, tonumber(Zone.MaxLevel) or 0
	if intMin <= 0 and intMax <= 0 then return nil end
	if intMax <= intMin then return "Level " .. math.max(intMin, intMax) end
	return "Levels " .. intMin .. " to " .. intMax
end

function Player:HasDiscoveredZone(strName)
	return self.Data and self.Data.Zones and self.Data.Zones[strName] == true or false
end

function Player:GetDiscoveredZoneCount()
	local intCount = 0
	for _, Zone in ipairs(GAMEMODE.MapEntities.Zones) do
		if self:HasDiscoveredZone(Zone.Name) then intCount = intCount + 1 end
	end
	return intCount
end

local function ZonesForNetwork()
	local tblZones = {}
	for _, Zone in ipairs(GAMEMODE.MapEntities.Zones) do
		table.insert(tblZones, {Name = Zone.Name, X = Zone.Position.x, Y = Zone.Position.y, Z = Zone.Position.z, Radius = Zone.Radius, MinLevel = Zone.MinLevel, MaxLevel = Zone.MaxLevel})
	end
	return {Zones = tblZones, Bounds = GAMEMODE.WorldMapBounds}
end

local function ZonesFromNetwork(tblData)
	local tblZones = {}
	for _, Zone in ipairs(tblData.Zones or {}) do
		table.insert(tblZones, {Name = Zone.Name, Position = Vector(Zone.X, Zone.Y, Zone.Z), Radius = Zone.Radius, MinLevel = Zone.MinLevel, MaxLevel = Zone.MaxLevel})
	end
	return tblZones, tblData.Bounds
end

if SERVER then
	util.AddNetworkString("UD_Zones")
	util.AddNetworkString("UD_ZoneDiscovered")

	function GM:SendZones(Target)
		net.Start("UD_Zones")
		net.WriteString(util.TableToJSON(ZonesForNetwork()))
		if Target then net.Send(Target) else net.Broadcast() end
	end

	local function CleanZone(strName, intRadius, intMinLevel, intMaxLevel)
		strName = string.Trim(tostring(strName or ""))
		if strName == "" or strName == "_" then strName = "Unnamed zone" end
		return string.sub(strName, 1, 48), math.Clamp(math.Round(tonumber(intRadius) or 1024), 64, 32768), math.Clamp(math.Round(tonumber(intMinLevel) or 0), 0, GAMEMODE.MaxLevel), math.Clamp(math.Round(tonumber(intMaxLevel) or 0), 0, GAMEMODE.MaxLevel)
	end

	function GM:CreateZone(vecPosition, strName, intRadius, intMinLevel, intMaxLevel, boolQuiet)
		local strCleanName, intCleanRadius, intMin, intMax = CleanZone(strName, intRadius, intMinLevel, intMaxLevel)
		table.insert(self.MapEntities.Zones, {Name = strCleanName, Position = vecPosition, Radius = intCleanRadius, MinLevel = intMin, MaxLevel = intMax})
		if not boolQuiet then self:SendZones() end
	end

	function GM:UpdateZone(intKey, vecPosition, strName, intRadius, intMinLevel, intMaxLevel)
		local Zone = self.MapEntities.Zones[intKey]
		if not Zone then return end
		if vecPosition then Zone.Position = vecPosition end
		if strName then
			Zone.Name, Zone.Radius, Zone.MinLevel, Zone.MaxLevel = CleanZone(strName, intRadius, intMinLevel, intMaxLevel)
		end
		self:SendZones()
	end

	function GM:RemoveZone(intKey)
		if not self.MapEntities.Zones[intKey] then return end
		table.remove(self.MapEntities.Zones, intKey)
		self:SendZones()
	end

	function GM:LoadZones(tblLayout)
		self.MapEntities.Zones = {}
		for _, Zone in ipairs(tblLayout.Zones or {}) do
			if Zone.Position then self:CreateZone(Zone.Position, Zone.Name, Zone.Radius, Zone.MinLevel, Zone.MaxLevel, true) end
		end
		local Bounds = tblLayout.WorldMapBounds
		if istable(Bounds) and tonumber(Bounds.MinX) and tonumber(Bounds.MaxX) and tonumber(Bounds.MinY) and tonumber(Bounds.MaxY) and tonumber(Bounds.Top) then
			self.WorldMapBounds = {MinX = tonumber(Bounds.MinX), MinY = tonumber(Bounds.MinY), MaxX = tonumber(Bounds.MaxX), MaxY = tonumber(Bounds.MaxY), Top = tonumber(Bounds.Top), Bottom = tonumber(Bounds.Bottom) or tonumber(Bounds.Top) - 8192, FlipY = Bounds.FlipY == true}
		end
		self:SendZones()
	end

	function GM:SaveZones(tblLayout)
		tblLayout.Zones = {}
		for _, Zone in ipairs(self.MapEntities.Zones) do
			table.insert(tblLayout.Zones, {Name = Zone.Name, Position = Zone.Position, Radius = Zone.Radius, MinLevel = Zone.MinLevel, MaxLevel = Zone.MaxLevel})
		end
		tblLayout.WorldMapBounds = self.WorldMapBounds
	end

	hook.Add("UD_Hook_PlayerLoad", "UD_SendZones", function(ply)
		GAMEMODE:SendZones(ply)
		SendNetworkMessage("UD_ZoneDiscovered", ply, {"", util.TableToJSON(ply.Data.Zones or {})})
	end)

	hook.Add("UD_Hook_LoadSaveData", "UD_LoadZones", function(ply, tblSave)
		ply.Data.Zones = {}
		for strName, boolFound in pairs(istable(tblSave.Zones) and tblSave.Zones or {}) do
			if boolFound == true then ply.Data.Zones[strName] = true end
		end
	end)

	timer.Create("UD_ZoneDiscovery", 1, 0, function()
		if #GAMEMODE.MapEntities.Zones == 0 then return end
		for _, ply in ipairs(player.GetAll()) do
			local Zone = ply.Loaded and ply.Data and ply:Alive() and GAMEMODE:GetZoneAt(ply:GetPos())
			if Zone and not ply:HasDiscoveredZone(Zone.Name) then
				ply.Data.Zones = ply.Data.Zones or {}
				ply.Data.Zones[Zone.Name] = true
				ply:SaveGame()
				SendNetworkMessage("UD_ZoneDiscovered", ply, {Zone.Name, ""})
				hook.Run("UD_Hook_ZoneDiscovered", ply, Zone.Name)
			end
		end
	end)

	if game.SinglePlayer() then
		local function IsEditor(ply) return IsValid(ply) and ply:IsAdmin() end
		local function VectorFromArgs(args, intStart)
			local x, y, z = tonumber(args[intStart]), tonumber(args[intStart + 1]), tonumber(args[intStart + 2])
			if x and y and z then return Vector(x, y, z) end
		end

		concommand.Add("UD_Dev_EditMap_AddZone", function(ply, command, args)
			if not IsEditor(ply) then return end
			local Position = VectorFromArgs(args, 1)
			if not Position then return end
			GAMEMODE:CreateZone(Position, table.concat(args, " ", 7), args[4], args[5], args[6])
		end)

		concommand.Add("UD_Dev_EditMap_UpdateZone", function(ply, command, args)
			if not IsEditor(ply) then return end
			GAMEMODE:UpdateZone(tonumber(args[1]), nil, table.concat(args, " ", 5), args[2], args[3], args[4])
		end)

		concommand.Add("UD_Dev_EditMap_MoveZone", function(ply, command, args)
			if not IsEditor(ply) then return end
			local Position = VectorFromArgs(args, 2)
			if Position then GAMEMODE:UpdateZone(tonumber(args[1]), Position) end
		end)

		concommand.Add("UD_Dev_EditMap_RemoveZone", function(ply, command, args)
			if not IsEditor(ply) then return end
			GAMEMODE:RemoveZone(tonumber(args[1]))
		end)

		concommand.Add("UD_Dev_SetWorldMapBounds", function(ply, command, args)
			if not IsEditor(ply) then return end
			local tblNumbers = {}
			for i = 1, 6 do
				tblNumbers[i] = tonumber(args[i])
				if not tblNumbers[i] then return end
			end
			GAMEMODE.WorldMapBounds = {MinX = tblNumbers[1], MinY = tblNumbers[2], MaxX = tblNumbers[3], MaxY = tblNumbers[4], Top = tblNumbers[5], Bottom = tblNumbers[6], FlipY = args[7] == "1"}
			GAMEMODE:SendZones()
			ply:ChatPrint("World map bounds set. Press Save map in the map editor (or run UD_Dev_EditMap_SaveMap) to keep them.")
		end)
	end
end

if CLIENT then
	net.Receive("UD_Zones", function()
		local tblData = util.JSONToTable(net.ReadString() or "") or {}
		GAMEMODE.MapEntities.Zones, GAMEMODE.WorldMapBounds = ZonesFromNetwork(tblData)
		hook.Run("UD_MapObjectsChanged")
		hook.Run("UD_ZonesChanged")
	end)

	net.Receive("UD_ZoneDiscovered", function()
		local strName = net.ReadString()
		local strAll = net.ReadString()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		ply.Data = ply.Data or {}
		ply.Data.Zones = ply.Data.Zones or {}
		if strAll ~= "" then ply.Data.Zones = util.JSONToTable(strAll) or {} end
		if strName ~= "" then
			ply.Data.Zones[strName] = true
			hook.Run("UD_ZoneDiscovered", strName)
		end
	end)
end
