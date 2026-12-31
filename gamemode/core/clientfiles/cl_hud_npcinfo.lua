local Icon = Material("icon16/emoticon_smile.png")
local SkullIcon = Material("gravenmark/ui/skull.png", "smooth")
local ColorDanger = Color(200, 35, 30)

local function DrawNPCIcon(NPC, NPCPos)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.SetMaterial(Icon)
	surface.DrawTexturedRect(NPCPos.x - 8, NPCPos.y - 25 + 8, 16, 16)
end

local function DrawNameText(NPC, NPCPos, Friendly)
	local NpcTable = NPCTable(NPC:GetNWString("npc"))
	if not NpcTable then return end

	local Level = NPC:GetNWInt("level")
	local PLevel = math.Clamp(LocalPlayer():GetLevel(),0,math.huge)
	local DrawColor = White

	if Level < PLevel then DrawColor = Green end
	if Level > PLevel then DrawColor = Red   end
	if Friendly then DrawColor = White end

	local Title = NpcTable.Title or ""
	if NpcTable.Shop then
		local Shop = ShopTable(NpcTable.Shop)
		if Shop then
			Title = Shop.PrintName
		end
	end
	draw.SimpleTextOutlined(Title, "UiBold", NPCPos.x - 8, NPCPos.y - 20, DrawColor, 1, 1, 1, DrakGray)

	local DrawText = NpcTable.PrintName
	local boolDanger = not Friendly and not NPC:IsBuilding() and Level >= PLevel + (GAMEMODE.DangerLevelGap or 10)
	if boolDanger then
		DrawText = DrawText .. " lv. ??"
		DrawColor = ColorDanger
	elseif not Friendly and not NPC:IsBuilding() then
		DrawText = DrawText .. " lv. " .. Level
	end

	draw.SimpleTextOutlined(DrawText, "UiBold", NPCPos.x - 8, NPCPos.y - 10, DrawColor, 1, 1, 1, DrakGray)
	if boolDanger then
		surface.SetFont("UiBold")
		local intWide = surface.GetTextSize(DrawText)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(SkullIcon)
		surface.DrawTexturedRect(NPCPos.x - 8 - intWide / 2 - 20, NPCPos.y - 10 - 8, 16, 16)
	end

	if Friendly then
		surface.SetFont("UiBold")
		local wide1 = surface.GetTextSize(Title)
		local wide2 = surface.GetTextSize(DrawText)
		NPCPos.x = NPCPos.x + (math.Max(wide1, wide2) / 2) + 5
		DrawNPCIcon(NPC, NPCPos)
	end
end

local NpcHealthBar = nil

local function DrawNPCHealthBar(NPC, NPCPos)
	local BarColor = Green
	local MaxHealth = math.max(NPC:GetNWInt("MaxHealth"), 1)
	local Health = math.Clamp(NPC:GetNWInt("Health", NPC:Health()), 0, MaxHealth)
	if Health <= (MaxHealth * 0.2) then BarColor = Red end

	NpcHealthBar = NpcHealthBar or jdraw.NewProgressBar()
	NpcHealthBar:SetDimensions(NPCPos.x  - (80 / 2), NPCPos.y, 80, 11)
	NpcHealthBar:SetStyle(4, BarColor)
	NpcHealthBar:SetBorder(1, DrakGray)
	NpcHealthBar:SetText("UiBold", Health, DrakGray)
	NpcHealthBar:SetValue(Health, MaxHealth)
	jdraw.DrawProgressBar(NpcHealthBar)
end

local InfoRangeSqr = 500 ^ 2

local function DrawNPCInfo()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	local PlyPos = ply:GetPos()

	for _, ent in ipairs(UD_EntCache.NPCs) do
		if IsValid(ent) and ent:GetPos():DistToSqr(PlyPos) < InfoRangeSqr then
			local NpcTable = NPCTable(ent:GetNWString("npc"))
			if not NpcTable then continue end
			local Friendly = NpcTable.Race == "human"
			local NPCPos = (ent:GetPos() + Vector(0, 0, 80)):ToScreen()
			if not NPCPos.visible then continue end
			DrawNameText(ent, NPCPos, Friendly)
			if not Friendly then DrawNPCHealthBar(ent, NPCPos) end
		end
	end
end
hook.Add("HUDPaint", "UD_DrawNPCInfo", DrawNPCInfo)
