local MPositionX = ScrW() - 200
local MPositionY = 15
local MSizeW = 160
local MSizeH = 160
local IconSize = 8
local CameraHeight = 900

local RenderInterval = 1 / 15

local ConVarShowMiniMap = CreateClientConVar("ud_showminimap", 1, true, false)

local MiniMapRT = GetRenderTarget("UD_MiniMapRT", 256, 256)
local MiniMapMat = CreateMaterial("UD_MiniMapMat", "UnlitGeneric", {
	["$basetexture"] = MiniMapRT:GetName(),
	["$ignorez"] = 1,
})

local mat_cache = {}
local NextRender = 0
local RenderOrigin = nil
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
	if IsRendering or not ConVarShowMiniMap:GetBool() or RealTime() < NextRender then return end
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	NextRender = RealTime() + RenderInterval
	RenderOrigin = ply:GetPos()

	IsRendering = true
	render.PushRenderTarget(MiniMapRT)
	render.Clear(0, 0, 0, 255, true, true)
	render.RenderView({
		origin = RenderOrigin + Vector(0, 0, CameraHeight),
		angles = Angle(90, 0, 0),
		x = 0,
		y = 0,
		w = MiniMapRT:Width(),
		h = MiniMapRT:Height(),
		drawhud = false,
		drawviewmodel = false,
		dopostprocess = false,
		drawmonitors = false,
	})
	render.PopRenderTarget()
	IsRendering = false
end)

local function MapPoint(vecPosition, boolClamp)
	local Distance = RenderOrigin - vecPosition
	Distance:Rotate(Angle(0, 180, 0))
	local flDepth = math.max((CameraHeight * 1.5) + (Distance.z * 1.5), 1)
	local MapY = Distance.x * (MSizeW / flDepth)
	local MapX = Distance.y * (MSizeH / flDepth)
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

	if not MapBorder then
		MapBorder = jdraw.NewPanel()
		MapBorder:SetDimensions(MPositionX - 5, MPositionY - 5, MSizeW + 10, MSizeH + 10)
		MapBorder:SetStyle(4, Tan)
		MapBorder:SetBorder(1, DrakGray)
	end
	jdraw.DrawPanel(MapBorder)

	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(MiniMapMat)
	surface.DrawTexturedRect(MPositionX, MPositionY, MSizeW, MSizeH)

	for _, ent in ipairs(UD_EntCache.NPCs) do
		if IsValid(ent) and ent:IsCreature() then
			local NPCTable = NPCTable(ent:GetNWString("npc"))
			local strMarker = NPCTable and GAMEMODE.GetQuestMarker and GAMEMODE:GetQuestMarker(ent)
			if strMarker then
				local x, y = MapPosition(ent)
				if x then GAMEMODE:DrawQuestMarker(strMarker, x, y, true) end
				surface.SetDrawColor(255, 255, 255, 255)
			elseif NPCTable then
				DrawMapIcon(ent, GetNPCIconPath(NPCTable))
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
