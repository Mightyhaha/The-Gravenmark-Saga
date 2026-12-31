GM.ConVarShowHUD = CreateClientConVar("ud_showhud", 1, true, false)
GM.ConVarShowCrossHair = CreateClientConVar("ud_showcrosshair", 1, true, false)
GM.ConVarCrossHairProngs = CreateClientConVar("ud_crosshairprongs", 4, true, false)
GM.PlayerHUDBarWidth = 300
local CrossHairAngle = 45
local function GetAnglesCos(Angle, Size)
	return math.cos(math.rad(Angle)) * Size
end
local function GetAnglesSin(Angle, Size)
	return math.sin(math.rad(Angle)) * Size
end
local function DrawAngleLine(PosX, PosY, Angle, Size)
	surface.DrawLine(PosX, PosY, PosX + GetAnglesCos(Angle, Size), PosY + GetAnglesSin(Angle, Size))
end

local squad_leader = Material("icon16/star.png")
local done         = Material("icon16/accept.png")

function GM:HUDPaint()
	if not GAMEMODE.ConVarShowHUD:GetBool() then return end
	self.PlayerBox = self.PlayerBox or jdraw.NewPanel()

	local wep = LocalPlayer():GetActiveWeapon()
	local drawAmmo = not LocalPlayer():IsMelee() and IsValid(wep) and wep.Primary and wep.Primary.ClipSize > 0

	if not drawAmmo then
		self.PlayerBox:SetDimensions(10, ScrH() - 55, GAMEMODE.PlayerHUDBarWidth, 45)
	else
		self.PlayerBox:SetDimensions(10, ScrH() - 73, GAMEMODE.PlayerHUDBarWidth, 63)
	end
	self.PlayerBox:SetStyle(4, Tan)
	self.PlayerBox:SetBorder(1, DrakGray)
	self:DrawSkillPoints()
	jdraw.DrawPanel(self.PlayerBox)

	self:DrawHealthBar()
	self:DrawLevelBar()

	if drawAmmo then self:DrawAmmoBar() end

	self:DrawQuestToDoList()
	local YOffset = self.PlayerBox.Position.Y
	if LocalPlayer():GetNWInt("SkillPoints") > 0 then YOffset = YOffset - 25 end
	self:DrawSquadMembers(10, -1)

	if GAMEMODE.ConVarShowCrossHair:GetBool() then
		local Size = 4
		local Lines = GAMEMODE.ConVarCrossHairProngs:GetInt()
		local Rate = 0
		local X = ScrW() / 2.0
		local Y = LocalPlayer():GetEyeTraceNoCursor().HitPos:ToScreen().y
		surface.SetDrawColor(Green)
		CrossHairAngle = CrossHairAngle + Rate
		for i = 0, (Lines - 1) do
			DrawAngleLine(X, Y, CrossHairAngle + ((i / Lines) * 360), Size)
		end
	end
	if not LocalPlayer():Alive() then
		surface.SetDrawColor(50, 50, 50, 200)
		local DrawBoxY = ScrH() * 0.1
		surface.DrawRect(0, DrawBoxY, ScrW(), 100)
		surface.SetDrawColor(10, 10, 10, 150)
		surface.DrawRect(0, DrawBoxY, ScrW(), 20)
		surface.DrawRect(0, DrawBoxY + 100 - 20, ScrW(), 20)
		if not LocalPlayer().Respawning then
			LocalPlayer().Respawning = true
			RespawnTime = 10
			for i = 1, 10 do
				timer.Simple(i, function() RespawnTime = 10 - i end)
			end
			timer.Simple(10, function() LocalPlayer().Respawning = false end)
		end
		draw.DrawText("Respawn in: " .. (RespawnTime or 10) .. " Seconds", "ScoreboardDefaultTitle", ScrW() * 0.5, DrawBoxY + 35, White, 1, 1)
		local strKiller = LocalPlayer():GetNWString("UD_KilledBy", "")
		if strKiller ~= "" then
			draw.DrawText("Slain by " .. strKiller, "UiBold", ScrW() * 0.5, DrawBoxY + 62, White, 1, 1)
		end
	end
end

local QuestDoneIcon = Material("gui/accept")
local QuestGiverNames = {}

local function QuestGiverName(strQuest, tblQuest)
	if tblQuest.TurnInNPC then return GAMEMODE:GetQuestTurnInName(tblQuest) end
	if QuestGiverNames[strQuest] == nil then
		QuestGiverNames[strQuest] = false
		for _, tblNPC in pairs(GAMEMODE.DataBase.NPCs or {}) do
			if istable(tblNPC.Quest) and table.HasValue(tblNPC.Quest, strQuest) then
				QuestGiverNames[strQuest] = tblNPC.PrintName
				break
			end
		end
	end
	return QuestGiverNames[strQuest] or "the quest giver"
end

local function AddWayPoint(ent)
	if ent.HasWayPoint then return end
	ent.HasWayPoint = true
	local vPoint = ent:GetPos()
	local WayPoint = EffectData()
	WayPoint:SetStart(vPoint)
	WayPoint:SetOrigin(vPoint)
	WayPoint:SetEntity(ent)
	WayPoint:SetScale(1)
	util.Effect("selection_ring", WayPoint)
end

function GM:UpdateQuestWaypoints()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.Data then return end
	for Quest, Info in pairs(ply.Data.Quests or {}) do
		local quest = QuestTable(Quest)
		if not quest or ply:HasCompletedQuest(Quest) or ply:CanTurnInQuest(Quest) then continue end
		for NPCName, Needed in pairs(quest.Kill or {}) do
			if ((Info.Kills or {})[NPCName] or 0) < Needed then
				for _, ent in ipairs(UD_EntCache.NPCs) do
					if IsValid(ent) and ent:GetNWString("npc") == NPCName then AddWayPoint(ent) end
				end
			end
		end
		for Item, AmountNeeded in pairs(quest.ObtainItems or {}) do
			local item = ItemTable(Item)
			if item and (ply:GetItem(Item) or 0) < AmountNeeded then
				for _, prop in ipairs(UD_EntCache.Props) do
					if IsValid(prop) and item.Model == prop:GetModel() then AddWayPoint(prop) end
				end
			end
		end
	end
end

function GM:DrawQuestToDoList()
	local YOffset = 200
	local Padding = 13
	local ply = LocalPlayer()
	if not ply.Data then return end
	local tblActive = {}
	for Quest, Info in pairs(ply.Data.Quests or {}) do
		local quest = QuestTable(Quest)
		if quest and not Info.Done then table.insert(tblActive, Quest) end
	end
	table.sort(tblActive, function(strA, strB)
		local tblA, tblB = QuestTable(strA), QuestTable(strB)
		if (tblA.Level or 0) ~= (tblB.Level or 0) then return (tblA.Level or 0) < (tblB.Level or 0) end
		if (tblA.PrintName or strA) ~= (tblB.PrintName or strB) then return (tblA.PrintName or strA) < (tblB.PrintName or strB) end
		return strA < strB
	end)
	for _, Quest in ipairs(tblActive) do
		local quest = QuestTable(Quest)
		local Info = ply:GetQuest(Quest)
		local tblLines = {}
		for NPC, Needed in pairs(quest.Kill or {}) do
			local KillTable = NPCTable(NPC)
			if KillTable then
				local Amount = (Info.Kills or {})[NPC] or 0
				table.insert(tblLines, {Text = "Kill " .. KillTable.PrintName .. " (" .. math.min(Amount, Needed) .. "/" .. Needed .. ")", Color = Amount >= Needed and Green or White})
			end
		end
		for Item, AmountNeeded in pairs(quest.ObtainItems or {}) do
			local item = ItemTable(Item)
			if item then
				local ItemsGot = ply:GetItem(Item) or 0
				table.insert(tblLines, {Text = item.PrintName .. " (" .. math.min(ItemsGot, AmountNeeded) .. "/" .. AmountNeeded .. ")", Color = ItemsGot >= AmountNeeded and Green or White})
			end
		end
		local intStep, Step = ply:GetRouteStep(Quest)
		if intStep then
			table.insert(tblLines, {Text = Step.Text .. " (" .. self:GetRouteDistanceText(Step.Position) .. ")", Color = self.RouteMarkerColor})
		end
		if ply:HasMetQuestObjectives(Quest) then
			table.insert(tblLines, {Text = "Speak to " .. QuestGiverName(Quest, quest), Color = White})
			if not ply:HasRoomForQuestReward(Quest) then
				table.insert(tblLines, {Text = "Pack too full: free up " .. ply:QuestRewardOverweight(Quest) .. " weight", Color = Red})
			end
		end
		surface.SetFont("Trebuchet20")
		local intWidest = surface.GetTextSize(quest.PrintName)
		surface.SetFont("Trebuchet18")
		for _, Line in ipairs(tblLines) do
			intWidest = math.max(intWidest, surface.GetTextSize(Line.Text) + 20)
		end
		local XOffset = math.min(ScrW() - 200, ScrW() - 10 - intWidest)
		local NameColour = White
		if quest.Level and ply:GetLevel() > quest.Level then
			NameColour = Blue
		end
		if ply:HasMetQuestObjectives(Quest) then
			surface.SetDrawColor(255, 255, 255, 255)
			surface.SetMaterial(QuestDoneIcon)
			surface.DrawTexturedRect(XOffset - 20, YOffset - 8, 16, 16)
		end
		draw.SimpleTextOutlined(quest.PrintName, "Trebuchet20", XOffset, YOffset, NameColour, 0, 1, 1, DrakGray)
		YOffset = YOffset + Padding + 5
		XOffset = XOffset + 20
		for _, Line in ipairs(tblLines) do
			draw.SimpleTextOutlined(".", "Trebuchet20", XOffset - 8, YOffset - 5, White, 0, 1, 1, DrakGray)
			draw.SimpleTextOutlined(Line.Text, "Trebuchet18", XOffset, YOffset, Line.Color, 0, 1, 1, DrakGray)
			YOffset = YOffset + Padding
		end
		YOffset = YOffset + 10
	end
end

function GM:DrawSquadMembers(YOffset, Direction)
	Direction = Direction or 1
	local Padding = 40
	local Key = 0
	if #(LocalPlayer().Squad or {}) <= 1 then return end
	for key, SquadMate in pairs(LocalPlayer().Squad or {}) do
		if not IsValid(SquadMate) then LocalPlayer().Squad[key] = nil end
		if IsValid(SquadMate) and SquadMate ~= LocalPlayer() then
			if SquadMate ~= LocalPlayer() then
				self:DrawSquadHealthBar(SquadMate)
			end
			jdraw.QuickDrawPanel(Tan, 10, YOffset - (Key * Padding * Direction), 250, Padding - 5)
			draw.SimpleTextOutlined(SquadMate:Nick() .. " lv." .. SquadMate:GetLevel(), "Trebuchet18", 15, YOffset - (Key * Padding * Direction), DrakGray, 0, 0, 0, DrakGray)
			jdraw.DrawHealthBar(SquadMate:Health(), SquadMate:GetNWInt("MaxHealth"), 15, YOffset - ((Key) * Padding * Direction) + 17, 250 - 10, 13)
			if SquadMate == LocalPlayer():GetNWEntity("SquadLeader") then
				jdraw.DrawIcon(squad_leader, 3, YOffset - 5 - (Key * Padding * Direction), 16)
			end
			Key = Key + 1
		end
	end
end

function GM:DrawSquadHealthBar(SquadMate)
	if SquadMate:GetPos():Distance(LocalPlayer():GetPos()) < 500 then
		local PosSquadPos = (SquadMate:GetPos() + Vector(0, 0, 80)):ToScreen()
		if not PosSquadPos.visible then return end
		jdraw.DrawHealthBar(SquadMate:Health(), SquadMate:GetNWInt("MaxHealth"), PosSquadPos.x - (80 / 2), PosSquadPos.y + 8, 80, 11)
	end
end

function GM:DrawSkillPoints()
	if LocalPlayer():GetNWInt("SkillPoints") > 0 then
		self.SkillBar = self.SkillBar or jdraw.NewProgressBar(self.PlayerBox, true)
		self.SkillBar:SetDimensions(3, -21, 125, 23)
		self.SkillBar:SetStyle(4, Tan)
		self.SkillBar:SetText("UiBold", "Unused SkillPoints " .. LocalPlayer():GetNWInt("SkillPoints"), DrakGray)
		jdraw.DrawProgressBar(self.SkillBar)
	end
end

function GM:DrawHealthBar()
	local BarColor = Green
	if LocalPlayer():GetStat("stat_maxhealth") then
		if LocalPlayer():Health() <= (LocalPlayer():GetStat("stat_maxhealth") * 0.2) then BarColor = Red end
		self.HealthBar = self.HealthBar or jdraw.NewProgressBar(self.PlayerBox, true)
		self.HealthBar:SetDimensions(3, 3, self.PlayerBox.Size.Width - 6, 20)
		self.HealthBar:SetStyle(4, BarColor)
		self.HealthBar:SetValue(LocalPlayer():Health(), LocalPlayer():GetStat("stat_maxhealth"))
		self.HealthBar:SetText("UiBold", "Health " .. LocalPlayer():Health(), DrakGray)
		jdraw.DrawProgressBar(self.HealthBar)
	end
end

function GM:DrawLevelBar()
	local playerlevel = tonumber(LocalPlayer():GetLevel()) or 1
	local BarColor = Orange
	self.LevelBar = self.LevelBar or jdraw.NewProgressBar(self.PlayerBox, true)
	self.LevelBar:SetDimensions(3, self.HealthBar.Size.Height + 6, self.PlayerBox.Size.Width - 6, 15)
	self.LevelBar:SetStyle(4, BarColor)
	if playerlevel >= GAMEMODE.MaxLevel then
		self.LevelBar:SetValue(1, 1)
		self.LevelBar:SetText("UiBold", "Level " .. playerlevel .. " (max)", DrakGray)
	else
		local CurrentLevelExp = toExp(playerlevel)
		local Needed = ExpToNextLevel(playerlevel)
		local Progress = math.Clamp(LocalPlayer():GetNWInt("exp") - CurrentLevelExp, 0, Needed)
		self.LevelBar:SetValue(Progress, Needed)
		self.LevelBar:SetText("UiBold", "Level " .. playerlevel .. "  " .. Progress .. " / " .. Needed, DrakGray)
	end
	jdraw.DrawProgressBar(self.LevelBar)
end

function GM:DrawAmmoBar()
	local ActiveWeapon = LocalPlayer():GetActiveWeapon()
	local CurrentClip = ActiveWeapon:Clip1()
	local WeaponTable = ActiveWeapon.WeaponTable or {}
	local AmmoType = WeaponTable.AmmoType or "none"
	local BarColor = Blue
	self.AmmoBar = self.AmmoBar or jdraw.NewProgressBar(self.PlayerBox, true)
	self.AmmoBar:SetDimensions(3, self.HealthBar.Size.Height + self.LevelBar.Size.Height + 9, self.PlayerBox.Size.Width - 6, 15)
	self.AmmoBar:SetStyle(4, BarColor)
	self.AmmoBar:SetValue(CurrentClip, WeaponTable.ClipSize or 1)
	self.AmmoBar:SetText("UiBold", (AmmoType == "ud_bolt" and "Bolts " or "Arrows ") .. CurrentClip .. "  " .. LocalPlayer():GetAmmoCount(AmmoType), DrakGray)
	jdraw.DrawProgressBar(self.AmmoBar)
end

function GM:HUDShouldDraw(name)
	local ply = LocalPlayer()
	if ply and ply:IsValid() then
		local wep = ply:GetActiveWeapon()
		if wep and wep:IsValid() and wep.HUDShouldDraw ~= nil then
			return wep.HUDShouldDraw(wep, name)
		end
	end
	if name == "CHudHealth" or name == "CHudBattery" or name == "CHudAmmo" or name == "CHudSecondaryAmmo" or name == "CHudWeaponSelection" then
		return false
	end
	return true
end
