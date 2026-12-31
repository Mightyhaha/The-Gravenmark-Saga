GM.DangerLevelGap = 10
GM.QuestMarkerSoonLevels = 3

local MarkerRange = 3000
local CacheTime = 0.5

surface.CreateFont("UD_QuestMarker", {font = "Georgia", size = 44, weight = 800, antialias = true})
surface.CreateFont("UD_QuestMarkerSmall", {font = "Georgia", size = 18, weight = 800, antialias = true})

GM.QuestMarkerStyles = {
	turnin = {Text = "?", Color = Color(255, 205, 40)},
	available = {Text = "!", Color = Color(255, 205, 40)},
	progress = {Text = "?", Color = Color(175, 175, 175)},
	soon = {Text = "!", Color = Color(175, 175, 175)},
}
local Priority = {turnin = 4, available = 3, progress = 2, soon = 1}
local ColorOutline = Color(30, 20, 12)

local function TurnedInHere(tblQuest, strQuest, strNPC, tblNPC)
	if tblQuest.TurnInNPC then return tblQuest.TurnInNPC == strNPC end
	return table.HasValue(tblNPC.Quest or {}, strQuest)
end

local function IsSoon(ply, strQuest)
	local tblQuest = QuestTable(strQuest)
	if not tblQuest or ply:GetQuest(strQuest) then return false end
	if tblQuest.QuestNeeded and not ply:HasCompletedQuest(tblQuest.QuestNeeded) then return false end
	return (tblQuest.Level or 1) <= ply:GetLevel() + GAMEMODE.QuestMarkerSoonLevels
end

local function Better(strA, strB)
	if not strA then return strB end
	if not strB then return strA end
	return Priority[strA] >= Priority[strB] and strA or strB
end

local function ComputeMarker(strNPC)
	local ply = LocalPlayer()
	local tblNPC = NPCTable(strNPC)
	if not IsValid(ply) or not ply.Data or not tblNPC then return nil end
	if not GAMEMODE:IsNPCInPhase(ply, strNPC) then return nil end
	local strMarker
	for strQuest, tblInfo in pairs(ply.Data.Quests or {}) do
		local tblQuest = QuestTable(strQuest)
		if tblQuest and not tblInfo.Done and TurnedInHere(tblQuest, strQuest, strNPC, tblNPC) then
			if ply:HasMetQuestObjectives(strQuest) then return "turnin" end
			strMarker = Better(strMarker, "progress")
		end
	end
	if istable(tblNPC.Quest) then
		for _, strQuest in ipairs(tblNPC.Quest) do
			if ply:CanAcceptQuest(strQuest) then
				strMarker = Better(strMarker, "available")
			elseif IsSoon(ply, strQuest) then
				strMarker = Better(strMarker, "soon")
			end
		end
	end
	return strMarker
end

local Cache = {}
function GM:GetQuestMarkerByName(strNPC)
	if not strNPC or strNPC == "" then return nil end
	local tblCached = Cache[strNPC]
	if tblCached and tblCached.Expires > RealTime() then return tblCached.Marker end
	local boolOk, strMarker = pcall(ComputeMarker, strNPC)
	if not boolOk then strMarker = nil end
	Cache[strNPC] = {Marker = strMarker, Expires = RealTime() + CacheTime}
	return strMarker
end

function GM:GetQuestMarker(ent)
	if not IsValid(ent) then return nil end
	return self:GetQuestMarkerByName(ent:GetNWString("npc"))
end

function GM:DrawQuestMarker(strMarker, x, y, boolSmall, intAlpha)
	local Style = self.QuestMarkerStyles[strMarker]
	if not Style then return end
	local Col = Style.Color
	if intAlpha then Col = Color(Col.r, Col.g, Col.b, intAlpha) end
	local Outline = intAlpha and Color(ColorOutline.r, ColorOutline.g, ColorOutline.b, intAlpha) or ColorOutline
	draw.SimpleTextOutlined(Style.Text, boolSmall and "UD_QuestMarkerSmall" or "UD_QuestMarker", x, y, Col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, boolSmall and 1 or 2, Outline)
end

GM.RouteMarkerColor = Color(110, 190, 255)
local ColorRouteText = Color(235, 225, 200)

function GM:GetActiveRouteSteps()
	local ply = LocalPlayer()
	local tblSteps = {}
	if not IsValid(ply) or not ply.Data then return tblSteps end
	for strQuest in pairs(ply.Data.Quests or {}) do
		local intNext, Step = ply:GetRouteStep(strQuest)
		if intNext then table.insert(tblSteps, {Quest = strQuest, Index = intNext, Step = Step, Route = QuestTable(strQuest).Route}) end
	end
	return tblSteps
end

function GM:GetRouteDistanceText(vecPosition)
	return math.Round(LocalPlayer():GetPos():Distance(vecPosition) * 0.01905) .. " m"
end

function GM:DrawRouteMarker(x, y, intSize, intAlpha)
	local Col = self.RouteMarkerColor
	local intA = intAlpha or 255
	local tblPoly = {{x = x, y = y - intSize}, {x = x + intSize * 0.7, y = y}, {x = x, y = y + intSize}, {x = x - intSize * 0.7, y = y}}
	draw.NoTexture()
	surface.SetDrawColor(Col.r, Col.g, Col.b, intA)
	surface.DrawPoly(tblPoly)
	surface.SetDrawColor(ColorOutline.r, ColorOutline.g, ColorOutline.b, intA)
	for i = 1, #tblPoly do
		local A, B = tblPoly[i], tblPoly[i % #tblPoly + 1]
		surface.DrawLine(A.x, A.y, B.x, B.y)
	end
end

hook.Add("HUDPaint", "UD_DrawRouteMarkers", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.Data or GAMEMODE.CinematicFreecam then return end
	local intMargin = 40
	for _, Active in ipairs(GAMEMODE:GetActiveRouteSteps()) do
		local vecTarget = Active.Step.Position + Vector(0, 0, 48)
		local Screen = vecTarget:ToScreen()
		local x, y = Screen.x, Screen.y
		if not Screen.visible then
			local flYaw = math.AngleDifference((vecTarget - EyePos()):Angle().y, EyeAngles().y)
			x = flYaw > 0 and intMargin or ScrW() - intMargin
			y = ScrH() / 2
		end
		x = math.Clamp(x, intMargin, ScrW() - intMargin)
		y = math.Clamp(y, intMargin, ScrH() - intMargin)
		GAMEMODE:DrawRouteMarker(x, y, 11)
		draw.SimpleTextOutlined(GAMEMODE:GetRouteDistanceText(Active.Step.Position), "UD_QuestMarkerSmall", x, y + 22, ColorRouteText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorOutline)
	end
end)

hook.Add("HUDPaint", "UD_DrawQuestMarkers", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.Data then return end
	local vecEye = EyePos()
	for _, ent in ipairs(UD_EntCache.NPCs) do
		if IsValid(ent) then
			local flDistSqr = ent:GetPos():DistToSqr(vecEye)
			if flDistSqr < MarkerRange ^ 2 then
				local strMarker = GAMEMODE:GetQuestMarker(ent)
				if strMarker then
					local flBob = math.sin(RealTime() * 2.5 + ent:EntIndex()) * 3
					local Screen = (ent:GetPos() + Vector(0, 0, 112)):ToScreen()
					if Screen.visible then
						local intAlpha = math.Clamp(math.Round(255 * (1 - (math.sqrt(flDistSqr) - MarkerRange * 0.75) / (MarkerRange * 0.25))), 0, 255)
						GAMEMODE:DrawQuestMarker(strMarker, Screen.x - 8, Screen.y + flBob, false, intAlpha)
					end
				end
			end
		end
	end
end)
