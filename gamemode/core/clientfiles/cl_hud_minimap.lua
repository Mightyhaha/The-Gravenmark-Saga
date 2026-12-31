local MPositionX = ScrW() - 200
local MPositionY = 15
local MSizeW = 160
local MSizeH = 160
local IconSize = 8
local CameraHeight = 900

local MapRange = 675
local RenderRange = MapRange * 2
local RenderSize = 512
local RenderDepth = 2400
local RenderInterval = 1 / 3
local IdleRenderInterval = 2
local IdleMove = 24

local ConVarShowMiniMap = CreateClientConVar("ud_showminimap", 1, true, false)

local MiniMapRT = GetRenderTarget("UD_MiniMapRT_Ortho", RenderSize, RenderSize)
local MiniMapMat = CreateMaterial("UD_MiniMapMatOrtho", "UnlitGeneric", {
	["$basetexture"] = MiniMapRT:GetName(),
	["$ignorez"] = 1,
})

local mat_cache = {}
local NextRender = 0
local LastRender = 0
local RenderOrigin = nil
local ViewOrigin = nil
local IsRendering = false
local MapBorder = nil

local function GetIconMaterial(Path)
	local mat = mat_cache[Path]
	if not mat then
		mat = Material(Path)
		mat_cache[Path] = mat
	end
	return mat
end

local function GetNPCIconPath(NPCTable)
	if NPCTable.Appearance then return "icon16/palette.png" end
	if NPCTable.Bank then return "icon16/box.png" end
	if NPCTable.Auction then return "icon16/world.png" end
	if NPCTable.Quest then return "icon16/group.png" end
	if NPCTable.Shop then return "icon16/emoticon_smile.png" end
	return "icon16/exclamation.png"
end

function GM:GetNPCMapIcon(NPCTable)
	return GetIconMaterial(GetNPCIconPath(NPCTable))
end

hook.Add("RenderScene", "UD_RenderMiniMap", function()
	if IsRendering or not ConVarShowMiniMap:GetBool() then return end
	local flNow = RealTime()
	if flNow < NextRender then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local vecPos = ply:GetPos()
	if RenderOrigin and flNow - LastRender < IdleRenderInterval and vecPos:DistToSqr(RenderOrigin) < IdleMove * IdleMove then return end

	NextRender = flNow + RenderInterval
	LastRender = flNow
	RenderOrigin = vecPos

	IsRendering = true
	UD_MiniMapRendering = true
	render.PushRenderTarget(MiniMapRT)
	render.Clear(0, 0, 0, 255, true, true)
	pcall(render.RenderView, {
		origin = RenderOrigin + Vector(0, 0, CameraHeight),
		angles = Angle(90, 0, 0),
		x = 0,
		y = 0,
		w = RenderSize,
		h = RenderSize,
		ortho = {left = -RenderRange, right = RenderRange, top = -RenderRange, bottom = RenderRange},
		znear = 1,
		zfar = CameraHeight + RenderDepth,
		drawhud = false,
		drawviewmodel = false,
		dopostprocess = false,
		drawmonitors = false,
		bloomtone = false,
	})
	render.PopRenderTarget()
	UD_MiniMapRendering = false
	IsRendering = false
end)

local function MapPoint(vecPosition, boolClamp)
	local flScale = MSizeW / (MapRange * 2)
	local MapX = (vecPosition.y - ViewOrigin.y) * flScale
	local MapY = (vecPosition.x - ViewOrigin.x) * flScale
	local flLimit = MSizeW / 2.1
	local flFar = math.max(math.abs(MapX), math.abs(MapY))
	if flFar >= flLimit then
		if not boolClamp then return end
		MapX, MapY = MapX * flLimit / flFar, MapY * flLimit / flFar
	end
	return MPositionX + (MSizeW / 2) - MapX, MPositionY + (MSizeH / 2) - MapY
end

local function MapPosition(ent)
	return MapPoint(ent:GetPos())
end

local function DrawMapIcon(ent, IconPath)
	local x, y = MapPosition(ent)
	if not x then return end
	surface.SetMaterial(GetIconMaterial(IconPath))
	surface.DrawTexturedRect(x - IconSize / 2, y - IconSize / 2, IconSize, IconSize)
end

local function DrawUDMiniMap()
	if not ConVarShowMiniMap:GetBool() or not RenderOrigin then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	ViewOrigin = ply:GetPos()

	if not MapBorder then
		MapBorder = jdraw.NewPanel()
		MapBorder:SetDimensions(MPositionX - 5, MPositionY - 5, MSizeW + 10, MSizeH + 10)
		MapBorder:SetStyle(4, Tan)
		MapBorder:SetBorder(1, DrakGray)
	end
	jdraw.DrawPanel(MapBorder)

	local flHalf = MapRange / (RenderRange * 2)
	local u = math.Clamp(0.5 - (ViewOrigin.y - RenderOrigin.y) / (RenderRange * 2), flHalf, 1 - flHalf)
	local v = math.Clamp(0.5 - (ViewOrigin.x - RenderOrigin.x) / (RenderRange * 2), flHalf, 1 - flHalf)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(MiniMapMat)
	surface.DrawTexturedRectUV(MPositionX, MPositionY, MSizeW, MSizeH, u - flHalf, v - flHalf, u + flHalf, v + flHalf)

	local flScale = MSizeW / (MapRange * 2)
	local flLimit = MSizeW / 2.1
	local flOriginX, flOriginY = ViewOrigin.x, ViewOrigin.y
	for _, ent in ipairs(UD_EntCache.NPCs) do
		if IsValid(ent) then
			local vecPos = ent:GetPos()
			local MapX, MapY = (vecPos.y - flOriginY) * flScale, (vecPos.x - flOriginX) * flScale
			if math.abs(MapX) < flLimit and math.abs(MapY) < flLimit and ent:IsCreature() then
				local x, y = MPositionX + MSizeW / 2 - MapX, MPositionY + MSizeH / 2 - MapY
				local NPCTable = NPCTable(ent:GetNWString("npc"))
				local strMarker = NPCTable and GAMEMODE.GetQuestMarker and GAMEMODE:GetQuestMarker(ent)
				if strMarker then
					GAMEMODE:DrawQuestMarker(strMarker, x, y, true)
					surface.SetDrawColor(255, 255, 255, 255)
				elseif NPCTable then
					surface.SetMaterial(GetIconMaterial(GetNPCIconPath(NPCTable)))
					surface.DrawTexturedRect(x - IconSize / 2, y - IconSize / 2, IconSize, IconSize)
				end
			end
		end
	end
	for _, Active in ipairs(GAMEMODE:GetActiveRouteSteps()) do
		local x, y = MapPoint(Active.Step.Position, true)
		GAMEMODE:DrawRouteMarker(x, y, 6)
	end
	surface.SetDrawColor(255, 255, 255, 255)
	for _, ply in ipairs(player.GetAll()) do
		DrawMapIcon(ply, "gui/player")
	end
end
hook.Add("HUDPaint", "DrawUDMiniMap", DrawUDMiniMap)
