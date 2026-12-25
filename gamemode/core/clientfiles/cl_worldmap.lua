local ConVarKey = CreateClientConVar("ud_worldmapkey", "m", true, false, "Key that opens the world map")

local DataFolder = "gravenmark_worldmap"
local RenderSize = 1024

surface.CreateFont("UD_WorldMapZone", {font = "Georgia", size = 20, weight = 700, antialias = true})
surface.CreateFont("UD_WorldMapSmall", {font = "Georgia", size = 15, weight = 600, antialias = true})
surface.CreateFont("UD_WorldMapTitle", {font = "Georgia", size = 26, weight = 700, antialias = true})

local ColorParchment = Color(214, 190, 150)
local ColorInk = Color(45, 30, 18)
local ColorInkSoft = Color(45, 30, 18, 150)
local ColorZoneLine = Color(70, 45, 25, 170)
local ColorUnknown = Color(110, 90, 70)
local ColorText = Color(245, 232, 205)
local ColorPlayer = Color(80, 160, 255)
local ColorSelf = Color(255, 215, 60)
local ColorLabel = Color(235, 222, 195, 235)
local LandmarkIconSize = 12
local HoverRange = 10

local WorldMap = {}
GM.WorldMap = WorldMap

local function MapName() return game.GetMap() end

local function WorldBounds()
	local boolOk, vecMins, vecMaxs = pcall(function() return game.GetWorld():GetModelBounds() end)
	if boolOk and isvector(vecMins) and isvector(vecMaxs) and vecMaxs.x > vecMins.x then return vecMins, vecMaxs end
	return Vector(-16384, -16384, -16384), Vector(16384, 16384, 16384)
end

local function SquareBounds(flMinX, flMinY, flMaxX, flMaxY, flTop, flBottom)
	local flCX, flCY = (flMinX + flMaxX) / 2, (flMinY + flMaxY) / 2
	local flHalf = math.max(flMaxX - flMinX, flMaxY - flMinY) / 2
	return {MinX = flCX - flHalf, MinY = flCY - flHalf, MaxX = flCX + flHalf, MaxY = flCY + flHalf, Top = flTop, Bottom = flBottom}
end

function WorldMap.ComputeBounds(strMode)
	local vecMins, vecMaxs = WorldBounds()
	local tblZones = GAMEMODE.MapEntities.Zones or {}
	if strMode ~= "world" and #tblZones > 0 then
		local flMinX, flMinY, flMaxX, flMaxY = math.huge, math.huge, -math.huge, -math.huge
		for _, Zone in ipairs(tblZones) do
			flMinX = math.min(flMinX, Zone.Position.x - Zone.Radius)
			flMinY = math.min(flMinY, Zone.Position.y - Zone.Radius)
			flMaxX = math.max(flMaxX, Zone.Position.x + Zone.Radius)
			flMaxY = math.max(flMaxY, Zone.Position.y + Zone.Radius)
		end
		local flPad = math.max(flMaxX - flMinX, flMaxY - flMinY) * 0.08
		return SquareBounds(flMinX - flPad, flMinY - flPad, flMaxX + flPad, flMaxY + flPad, vecMaxs.z, vecMins.z)
	end
	return SquareBounds(vecMins.x, vecMins.y, vecMaxs.x, vecMaxs.y, vecMaxs.z, vecMins.z)
end

function WorldMap.GetBounds()
	return GAMEMODE.WorldMapBounds or WorldMap.ComputeBounds()
end

function WorldMap.ToMap(vecPosition, x, y, intSize, Bounds)
	local u = (vecPosition.x - Bounds.MinX) / (Bounds.MaxX - Bounds.MinX)
	local v = (Bounds.MaxY - vecPosition.y) / (Bounds.MaxY - Bounds.MinY)
	return x + u * intSize, y + v * intSize
end

local RenderTarget, RenderMaterial
local function GetRenderMaterial()
	RenderTarget = RenderTarget or GetRenderTarget("UD_WorldMapRT", RenderSize, RenderSize)
	RenderMaterial = RenderMaterial or CreateMaterial("UD_WorldMapRTMat", "UnlitGeneric", {["$basetexture"] = RenderTarget:GetName(), ["$ignorez"] = 1})
	return RenderMaterial
end

local PictureCache = {}
function WorldMap.GetPicture()
	if WorldMap.RenderedThisSession then return GetRenderMaterial() end
	local strMap = MapName()
	if PictureCache[strMap] ~= nil then return PictureCache[strMap] or nil end
	local strContent = "gravenmark/worldmap/" .. strMap .. ".png"
	local strData = DataFolder .. "/" .. strMap .. ".png"
	local Picture = false
	if file.Exists("materials/" .. strContent, "GAME") then
		Picture = Material(strContent, "smooth")
	elseif file.Exists(strData, "DATA") then
		Picture = Material("../data/" .. strData, "smooth")
	end
	if Picture and Picture:IsError() then Picture = false end
	PictureCache[strMap] = Picture
	return Picture or nil
end

local PendingRender
local function RenderPicture(Bounds)
	local flHalf = (Bounds.MaxX - Bounds.MinX) / 2
	local vecOrigin = Vector((Bounds.MinX + Bounds.MaxX) / 2, (Bounds.MinY + Bounds.MaxY) / 2, Bounds.Top + 16)
	GetRenderMaterial()
	render.PushRenderTarget(RenderTarget)
	render.Clear(ColorParchment.r, ColorParchment.g, ColorParchment.b, 255, true, true)
	render.RenderView({
		origin = vecOrigin,
		angles = Angle(90, 90, 0),
		x = 0, y = 0, w = RenderSize, h = RenderSize,
		ortho = {left = -flHalf, right = flHalf, top = -flHalf, bottom = flHalf},
		znear = 1,
		zfar = (Bounds.Top - Bounds.Bottom) + 64,
		drawhud = false,
		drawviewmodel = false,
		dopostprocess = false,
		drawmonitors = false,
		bloomtone = false,
	})
	local strData = render.Capture({format = "png", x = 0, y = 0, w = RenderSize, h = RenderSize, alpha = false})
	render.PopRenderTarget()
	return strData
end

hook.Add("PostRender", "UD_WorldMapRender", function()
	if not PendingRender then return end
	PendingRender.Frames = PendingRender.Frames + 1
	if PendingRender.Frames < 3 then return end
	local Bounds = PendingRender.Bounds
	PendingRender = nil
	local boolOk, strData = pcall(RenderPicture, Bounds)
	if not boolOk or not isstring(strData) or #strData == 0 then
		print("[World map] Rendering failed: " .. tostring(strData))
		return
	end
	file.CreateDir(DataFolder)
	file.Write(DataFolder .. "/" .. MapName() .. ".png", strData)
	WorldMap.RenderedThisSession = true
	print("[World map] Saved data/" .. DataFolder .. "/" .. MapName() .. ".png. Copy it to content/materials/gravenmark/worldmap/ to ship it, and press Save map in the map editor to keep the bounds.")
end)

concommand.Add("UD_Dev_RenderWorldMap", function(ply, command, args)
	if not game.SinglePlayer() or not LocalPlayer():IsAdmin() then
		print("[World map] UD_Dev_RenderWorldMap only works in single player.")
		return
	end
	local strMode = args[1] == "world" and "world" or "zones"
	local Bounds = (args[1] == "keep" and GAMEMODE.WorldMapBounds) or WorldMap.ComputeBounds(strMode)
	local boolFlip = args[2] == "flip" or args[1] == "flip"
	RunConsoleCommand("UD_Dev_SetWorldMapBounds", math.Round(Bounds.MinX), math.Round(Bounds.MinY), math.Round(Bounds.MaxX), math.Round(Bounds.MaxY), math.Round(Bounds.Top), math.Round(Bounds.Bottom), boolFlip and "1" or "0")
	PendingRender = {Bounds = Bounds, Frames = 0}
	print("[World map] Rendering " .. (strMode == "world" and "the whole map" or "the area around the zones") .. "...")
end)

local function DrawArrow(x, y, flYaw, intSize, Col)
	local flRad = math.rad(flYaw)
	local function Point(flAngle, flLength)
		return {x = x + math.cos(flRad + flAngle) * flLength, y = y - math.sin(flRad + flAngle) * flLength}
	end
	local tblPoly = {Point(0, intSize), Point(2.5, intSize * 0.8), Point(math.pi, intSize * 0.35), Point(-2.5, intSize * 0.8)}
	draw.NoTexture()
	surface.SetDrawColor(ColorInk)
	for i = 1, #tblPoly do
		local A, B = tblPoly[i], tblPoly[i % #tblPoly + 1]
		surface.DrawLine(A.x, A.y, B.x, B.y)
	end
	surface.SetDrawColor(Col)
	surface.DrawPoly(tblPoly)
	surface.DrawPoly({tblPoly[1], tblPoly[4], tblPoly[3], tblPoly[2]})
end

function WorldMap.PaintMap(x, y, intSize, sx, sy)
	local Bounds = WorldMap.GetBounds()
	local ply = LocalPlayer()
	local Picture = WorldMap.GetPicture()

	surface.SetDrawColor(ColorParchment)
	surface.DrawRect(x, y, intSize, intSize)
	if Picture then
		surface.SetDrawColor(235, 222, 195, 255)
		surface.SetMaterial(Picture)
		if Bounds.FlipY then
			surface.DrawTexturedRectUV(x, y, intSize, intSize, 0, 1, 1, 0)
		else
			surface.DrawTexturedRect(x, y, intSize, intSize)
		end
	end

	render.SetScissorRect(sx, sy, sx + intSize, sy + intSize, true)
	local flScale = intSize / (Bounds.MaxX - Bounds.MinX)
	for _, Zone in ipairs(GAMEMODE.MapEntities.Zones or {}) do
		local zx, zy = WorldMap.ToMap(Zone.Position, x, y, intSize, Bounds)
		local boolKnown = ply:HasDiscoveredZone(Zone.Name)
		surface.DrawCircle(zx, zy, Zone.Radius * flScale, boolKnown and ColorZoneLine or ColorInkSoft)
		local strName = boolKnown and Zone.Name or "???"
		draw.SimpleTextOutlined(strName, "UD_WorldMapZone", zx, zy, boolKnown and ColorText or ColorUnknown, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, ColorInk)
		local strLevels = boolKnown and GAMEMODE:GetZoneLevelText(Zone)
		if strLevels then
			draw.SimpleTextOutlined(strLevels, "UD_WorldMapSmall", zx, zy + 18, ColorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorInk)
		end
	end

	local tblHover = {}
	local tblShown = {}
	for _, Mark in ipairs(GAMEMODE.Landmarks or {}) do
		local tblNPCTable = NPCTable(Mark.NPC)
		if tblNPCTable and GAMEMODE:IsNPCInPhase(ply, Mark.NPC) then
			tblShown[Mark.NPC] = true
			local mx, my = WorldMap.ToMap(Mark.Position, x, y, intSize, Bounds)
			local strMarker = GAMEMODE:GetQuestMarkerByName(Mark.NPC)
			local Zone = GAMEMODE:GetZoneAt(Mark.Position)
			if strMarker then
				GAMEMODE:DrawQuestMarker(strMarker, mx, my - 6, true)
				table.insert(tblHover, {X = mx, Y = my, Text = GAMEMODE:GetLandmarkLabel(tblNPCTable)})
			elseif not Zone or ply:HasDiscoveredZone(Zone.Name) then
				surface.SetDrawColor(255, 255, 255, 255)
				surface.SetMaterial(GAMEMODE:GetNPCMapIcon(tblNPCTable))
				surface.DrawTexturedRect(mx - LandmarkIconSize / 2, my - LandmarkIconSize / 2, LandmarkIconSize, LandmarkIconSize)
				table.insert(tblHover, {X = mx, Y = my, Text = GAMEMODE:GetLandmarkLabel(tblNPCTable)})
			end
		end
	end
	for _, ent in ipairs(UD_EntCache.NPCs) do
		local strMarker = IsValid(ent) and not tblShown[ent:GetNWString("npc")] and GAMEMODE:GetQuestMarker(ent)
		if strMarker then
			local mx, my = WorldMap.ToMap(ent:GetPos(), x, y, intSize, Bounds)
			GAMEMODE:DrawQuestMarker(strMarker, mx, my - 6, true)
		end
	end

	for _, Active in ipairs(GAMEMODE:GetActiveRouteSteps()) do
		for intStep = #Active.Route, Active.Index, -1 do
			local Step = Active.Route[intStep]
			local mx, my = WorldMap.ToMap(Step.Position, x, y, intSize, Bounds)
			local boolNext = intStep == Active.Index
			GAMEMODE:DrawRouteMarker(mx, my, boolNext and 8 or 5, boolNext and 255 or 160)
			table.insert(tblHover, {X = mx, Y = my, Text = intStep .. ". " .. Step.Text})
		end
	end

	for _, Other in ipairs(player.GetAll()) do
		if Other ~= ply and Other:Alive() then
			local px, py = WorldMap.ToMap(Other:GetPos(), x, y, intSize, Bounds)
			DrawArrow(px, py, Other:EyeAngles().y, 9, ColorPlayer)
			draw.SimpleTextOutlined(Other:Nick(), "UD_WorldMapSmall", px, py - 14, ColorText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorInk)
		end
	end
	local px, py = WorldMap.ToMap(ply:GetPos(), x, y, intSize, Bounds)
	DrawArrow(px, py, ply:EyeAngles().y, 12, ColorSelf)
	render.SetScissorRect(0, 0, 0, 0, false)

	local intMouseX, intMouseY = gui.MousePos()
	local flMouseX, flMouseY = intMouseX - sx + x, intMouseY - sy + y
	local Hover, flBest
	for _, Spot in ipairs(tblHover) do
		local flDist = (Spot.X - flMouseX) ^ 2 + (Spot.Y - flMouseY) ^ 2
		if flDist <= HoverRange ^ 2 and (not flBest or flDist < flBest) then Hover, flBest = Spot, flDist end
	end
	if Hover then
		surface.SetFont("UD_WorldMapSmall")
		local intW, intH = surface.GetTextSize(Hover.Text)
		local lx = math.Clamp(Hover.X - intW / 2 - 4, x, x + intSize - intW - 8)
		local ly = math.Clamp(Hover.Y - intH - 18, y, y + intSize - intH - 4)
		surface.SetDrawColor(ColorLabel)
		surface.DrawRect(lx, ly, intW + 8, intH + 4)
		surface.SetDrawColor(ColorInk)
		surface.DrawOutlinedRect(lx, ly, intW + 8, intH + 4, 1)
		draw.SimpleText(Hover.Text, "UD_WorldMapSmall", lx + 4, ly + 2, ColorInk)
	end

	surface.SetDrawColor(ColorInk)
	surface.DrawOutlinedRect(x, y, intSize, intSize, 2)
	if not Picture then
		draw.SimpleText("No picture of this map yet. An admin can make one with UD_Dev_RenderWorldMap.", "UD_WorldMapSmall", x + intSize / 2, y + intSize - 16, ColorInk, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function WorldMap.Open()
	if IsValid(WorldMap.Frame) then return end
	local intSize = math.min(ScrW(), ScrH()) - 120
	local Frame = vgui.Create("DPanel")
	Frame:SetSize(intSize + 20, intSize + 56)
	Frame:Center()
	Frame:MakePopup()
	Frame:SetKeyboardInputEnabled(false)
	Frame.Paint = function(self, w, h)
		jdraw.QuickDrawPanel(Tan, 0, 0, w, h)
		surface.SetDrawColor(ColorInk)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		local intDiscovered, intTotal = LocalPlayer():GetDiscoveredZoneCount(), #(GAMEMODE.MapEntities.Zones or {})
		draw.SimpleText("Map of the Gravenmark", "UD_WorldMapTitle", 10, 18, ColorInk, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		if intTotal > 0 then
			draw.SimpleText("Places discovered: " .. intDiscovered .. " / " .. intTotal, "UD_WorldMapSmall", w - 40, 18, ColorInk, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
		local sx, sy = self:LocalToScreen(10, 36)
		WorldMap.PaintMap(10, 36, intSize, sx, sy)
	end
	local Close = vgui.Create("DButton", Frame)
	Close:SetSize(24, 24)
	Close:SetPos(Frame:GetWide() - 30, 6)
	Close:SetText("X")
	Close.DoClick = function() WorldMap.Close() end
	WorldMap.Frame = Frame
end

function WorldMap.Close()
	if IsValid(WorldMap.Frame) then WorldMap.Frame:Remove() end
	WorldMap.Frame = nil
end

function WorldMap.Toggle()
	if IsValid(WorldMap.Frame) then WorldMap.Close() else WorldMap.Open() end
end
concommand.Add("ud_worldmap", function() WorldMap.Toggle() end)

local boolWasDown = false
hook.Add("Think", "UD_WorldMapKey", function()
	local intKey = input.GetKeyCode(ConVarKey:GetString())
	if not intKey or intKey <= 0 then return end
	local boolDown = input.IsKeyDown(intKey)
	if boolDown and not boolWasDown then
		local ply = LocalPlayer()
		local Focus = vgui.GetKeyboardFocus()
		local boolTyping = IsValid(ply) and ply:IsTyping() or (IsValid(Focus) and Focus:GetClassName() == "TextEntry")
		if IsValid(ply) and ply.Data and not boolTyping and not GAMEMODE.CinematicFreecam and not gui.IsGameUIVisible() and not gui.IsConsoleVisible() then
			WorldMap.Toggle()
		end
	end
	boolWasDown = boolDown
end)
