local HeaderHeight = 24
local BranchHeaderHeight = 30
local TierColumnWidth = 44
local DefaultRowHeight = 62
local IconSize = 34
local MaterialCache = {}

local clrStripe = Theme.StripeShade
local clrText = Theme.Ink
local clrDimText = Theme.InkFaint
local clrMaxed = Theme.InkGreen
local clrAvailable = Color(214, 148, 36, 255)
local clrOwned = Theme.WoodLight
local clrLocked = Color(160, 140, 112, 255)
local clrCapstone = Theme.InkPurple
local clrLine = Color(150, 128, 98, 200)
local clrLineActive = Color(140, 86, 34, 255)
local clrLineHover = Theme.InkRed
local clrShadow = Color(0, 0, 0, 255)
local clrIconText = Theme.TextOnWood
local clrIconBack = Theme.WoodDark
local clrPlate = Color(250, 242, 222, 230)

local function GetIconMaterial(strIcon)
	if not strIcon then return nil end
	if MaterialCache[strIcon] == nil then
		local matIcon = Material(strIcon, "smooth")
		MaterialCache[strIcon] = (matIcon and not matIcon:IsError()) and matIcon or false
	end
	return MaterialCache[strIcon] or nil
end

local DrawThickLine = Theme.DrawLine

local function GetSkillState(ply, tblSkill)
	local intRank = ply:GetSkill(tblSkill.Name)
	if intRank >= tblSkill.Levels then return "maxed", intRank end
	if not ply:MeetsSkillLevel(tblSkill.Name) then return "level", intRank end
	if not ply:MeetsSkillPrerequisite(tblSkill.Name) then return "prereq", intRank end
	if ply:GetExclusiveConflict(tblSkill.Name) then return "exclusive", intRank end
	if ply:GetNWInt("SkillPoints") >= (tblSkill.Cost or 1) then return "available", intRank end
	if intRank > 0 then return "owned", intRank end
	return "nopoints", intRank
end

local function BuildTooltip(ply, tblSkill)
	local intRank = ply:GetSkill(tblSkill.Name)
	local tblLines = {}
	table.insert(tblLines, tblSkill.PrintName .. "  (" .. intRank .. "/" .. tblSkill.Levels .. ")" .. (tblSkill.Exclusive and "  - Capstone" or ""))
	if tblSkill.Desc.story then table.insert(tblLines, tblSkill.Desc.story) end
	table.insert(tblLines, "")
	if intRank > 0 and tblSkill.Desc[intRank] then table.insert(tblLines, "Now: " .. tblSkill.Desc[intRank]) end
	if intRank < tblSkill.Levels and tblSkill.Desc[intRank + 1] then
		table.insert(tblLines, (intRank > 0 and "Next: " or "Rank 1: ") .. tblSkill.Desc[intRank + 1])
	end
	if tblSkill.Desc.ability then
		table.insert(tblLines, "Ability (" .. GAMEMODE:GetAbilityKeyName() .. ", " .. (tblSkill.Cooldown or 60) .. "s cooldown): " .. tblSkill.Desc.ability)
	end
	table.insert(tblLines, "")
	local intCost = tblSkill.Cost or 1
	table.insert(tblLines, "Cost: " .. intCost .. (intCost == 1 and " point per rank" or " points"))
	local intTierLevel = GAMEMODE:GetSkillTierLevel(tblSkill.Tier)
	if ply:GetLevel() < intTierLevel then table.insert(tblLines, "Requires level " .. intTierLevel) end
	if tblSkill.Links and not ply:MeetsSkillPrerequisite(tblSkill.Name) then
		local tblNames = GAMEMODE:GetSkillLinkNames(tblSkill)
		table.insert(tblLines, (#tblNames > 1 and "Requires one of: " or "Requires: ") .. table.concat(tblNames, ", "))
	end
	if tblSkill.Exclusive then
		local tblConflict = ply:GetExclusiveConflict(tblSkill.Name)
		if tblConflict then
			table.insert(tblLines, "You already chose " .. tblConflict.PrintName .. ". Only one capstone can be learned.")
		else
			table.insert(tblLines, "Only one capstone can be learned. Choose the path you want to master.")
		end
	end
	local strState = GetSkillState(ply, tblSkill)
	if strState == "available" then table.insert(tblLines, "Click to learn (Shift-click for every rank you can afford)") end
	return table.concat(tblLines, "\n")
end

local NODE = {}

function NODE:Init()
	self:SetCursor("hand")
end

function NODE:SetSkill(tblSkill)
	self.Skill = tblSkill
end

function NODE:UpdateTooltip()
	if self.Skill then self:SetTooltip(BuildTooltip(LocalPlayer(), self.Skill)) end
end

function NODE:OnCursorEntered()
	self:UpdateTooltip()
end

function NODE:OnMousePressed(intCode)
	if intCode ~= MOUSE_LEFT or not self.Skill then return end
	local strState = GetSkillState(LocalPlayer(), self.Skill)
	if strState == "available" then
		RunConsoleCommand("UD_BuySkill", self.Skill.Name, input.IsShiftDown() and tostring(self.Skill.Levels or 1) or "1")
		Theme.PlaySound("quill")
	else
		Theme.PlaySound("knock")
	end
end

function NODE:Paint(w, h)
	local tblSkill = self.Skill
	if not tblSkill then return end
	local ply = LocalPlayer()
	local strState, intRank = GetSkillState(ply, tblSkill)
	local x, y = math.floor((w - IconSize) / 2), 2
	local clrBorder = clrLocked
	if strState == "maxed" then
		clrBorder = clrMaxed
	elseif strState == "available" then
		local flPulse = 0.65 + 0.35 * math.abs(math.sin(RealTime() * 3))
		clrBorder = Color(clrAvailable.r, clrAvailable.g, clrAvailable.b, 255 * flPulse)
	elseif intRank > 0 then
		clrBorder = clrOwned
	end
	if tblSkill.Exclusive then
		draw.RoundedBox(6, x - 6, y - 5, IconSize + 12, IconSize + 12, strState == "exclusive" and clrLocked or clrCapstone)
	end
	draw.RoundedBox(4, x - 3, y - 2, IconSize + 6, IconSize + 6, clrBorder)
	draw.RoundedBox(4, x - 1, y, IconSize + 2, IconSize + 2, clrIconBack)
	local matIcon = GetIconMaterial(tblSkill.Icon)
	local intAlpha = (strState == "level" or strState == "prereq" or strState == "exclusive") and 70 or 255
	if matIcon then
		surface.SetDrawColor(255, 255, 255, intAlpha)
		surface.SetMaterial(matIcon)
		surface.DrawTexturedRect(x + 1, y + 2, IconSize - 2, IconSize - 2)
	end
	if strState == "level" then
		draw.SimpleTextOutlined("Lv " .. GAMEMODE:GetSkillTierLevel(tblSkill.Tier), "UiBold", x + IconSize / 2, y + IconSize / 2, clrIconText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, clrShadow)
	elseif strState == "exclusive" then
		draw.SimpleTextOutlined("X", "UiBold", x + IconSize / 2, y + IconSize / 2, Color(220, 90, 80, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, clrShadow)
	end
	draw.SimpleTextOutlined(intRank .. "/" .. tblSkill.Levels, "DefaultFixedOutline", x + IconSize, y + IconSize, clrIconText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_BOTTOM, 0, Color(0, 0, 0, 0))
	local clrName = intRank > 0 and clrText or Theme.InkSoft
	local strShort = self:GetShortName(w - 10)
	surface.SetFont("DefaultSmall")
	local intTextWide, intTextTall = surface.GetTextSize(strShort)
	draw.RoundedBox(4, math.floor(w / 2 - intTextWide / 2) - 3, y + IconSize + 5, intTextWide + 6, intTextTall + 2, clrPlate)
	draw.SimpleText(strShort, "DefaultSmall", w / 2, y + IconSize + 6, clrName, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
end

function NODE:GetShortName(intMaxWide)
	if self.ShortName and self.ShortNameWide == intMaxWide then return self.ShortName end
	local strName = self.Skill.PrintName
	surface.SetFont("DefaultSmall")
	if surface.GetTextSize(strName) > intMaxWide then
		while #strName > 1 and surface.GetTextSize(strName .. "..") > intMaxWide do
			strName = string.sub(strName, 1, -2)
		end
		strName = string.TrimRight(strName) .. ".."
	end
	self.ShortName = strName
	self.ShortNameWide = intMaxWide
	return strName
end
vgui.Register("UD_SkillNode", NODE, "Panel")

local VIEW = {}

function VIEW:Init()
	self.RowHeight = DefaultRowHeight
	self.Header = vgui.Create("DPanel", self)
	self.Header.Paint = function(pnl, w, h)
		Theme.DrawParchment(0, 0, w, h, "inset", 4)
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply.GetSpentSkillPoints then return end
		local strText = "Level " .. ply:GetLevel() .. "    Points: " .. ply:GetNWInt("SkillPoints") .. "    Spent: " .. ply:GetSpentSkillPoints()
		draw.SimpleText(strText, "UD_ThemeLabel", 8, h / 2, Theme.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	self.ResetButton = CreateGenericButton(self.Header, "Forget skills")
	self.ResetButton.DoClick = function()
		if LocalPlayer():GetSpentSkillPoints() <= 0 then Theme.PlaySound("knock") return end
		local intCost = GAMEMODE:GetSkillResetCost(LocalPlayer():GetLevel())
		Theme.Query("Forget every skill and get all your points back for " .. intCost .. " denars?", "Forget skills", "Yes", function()
			RunConsoleCommand("UD_ResetSkills")
		end, "No")
	end
	self.LargeButton = CreateGenericButton(self.Header, "Large view")
	self.LargeButton.DoClick = function()
		GAMEMODE:OpenSkillTreeWindow()
	end

	self.Scroll = vgui.Create("DScrollPanel", self)
	self.Canvas = vgui.Create("DPanel")
	self.Canvas.Paint = function(pnl, w, h) self:PaintCanvas(w, h) end
	self.Scroll:AddItem(self.Canvas)
	self.Nodes = {}
	self:BuildNodes()
end

function VIEW:SetLarge(boolLarge)
	self.Large = boolLarge
	self.LargeButton:SetVisible(not boolLarge)
	self:InvalidateLayout()
end

function VIEW:BuildNodes()
	for _, pnlNode in pairs(self.Nodes) do pnlNode:Remove() end
	self.Nodes = {}
	self.MaxTier = 1
	for strSkill, tblSkill in pairs(GAMEMODE.DataBase.Skills) do
		local pnlNode = vgui.Create("UD_SkillNode", self.Canvas)
		pnlNode:SetSkill(tblSkill)
		self.Nodes[strSkill] = pnlNode
		self.MaxTier = math.max(self.MaxTier, tblSkill.Tier or 1)
	end
	self:InvalidateLayout()
end

function VIEW:GetBranchIndex(strBranch)
	for intIndex, tblBranch in ipairs(GAMEMODE.SkillBranches) do
		if tblBranch.Name == strBranch then return intIndex end
	end
	return #GAMEMODE.SkillBranches
end

function VIEW:PerformLayout()
	local w, h = self:GetWide(), self:GetTall()
	self.Header:SetPos(0, 0)
	self.Header:SetSize(w, HeaderHeight)
	self.ResetButton:SetSize(100, HeaderHeight - 6)
	self.ResetButton:SetPos(w - 103, 3)
	self.LargeButton:SetSize(80, HeaderHeight - 6)
	self.LargeButton:SetPos(w - 187, 3)
	self.Scroll:SetPos(0, HeaderHeight + 4)
	self.Scroll:SetSize(w, h - HeaderHeight - 4)

	local intAvailable = h - HeaderHeight - 4 - BranchHeaderHeight - 6
	self.RowHeight = self.Large and math.max(DefaultRowHeight, math.floor(intAvailable / math.max(self.MaxTier, 1))) or DefaultRowHeight
	local intCanvasWide = w - 16
	local intBranches = math.max(#GAMEMODE.SkillBranches, 1)
	self.ColumnWidth = math.floor((intCanvasWide - TierColumnWidth) / intBranches)
	self.Canvas:SetSize(intCanvasWide, BranchHeaderHeight + self.MaxTier * self.RowHeight + 6)

	for _, pnlNode in pairs(self.Nodes) do
		local tblSkill = pnlNode.Skill
		local intColumn = self:GetBranchIndex(tblSkill.Branch)
		local x = TierColumnWidth + (intColumn - 1) * self.ColumnWidth
		local y = BranchHeaderHeight + (tblSkill.Tier - 1) * self.RowHeight + math.max(math.floor((self.RowHeight - DefaultRowHeight) / 2), 0) + 4
		pnlNode:SetPos(x, y)
		pnlNode:SetSize(self.ColumnWidth, DefaultRowHeight - 6)
	end
end

function VIEW:GetNodeAnchor(pnlNode)
	local x, y = pnlNode:GetPos()
	return x + pnlNode:GetWide() / 2, y + 2 + IconSize / 2
end

function VIEW:PaintCanvas(w, h)
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	Theme.DrawParchment(0, 0, w, h, "inset")
	for intTier = 1, self.MaxTier do
		local y = BranchHeaderHeight + (intTier - 1) * self.RowHeight
		if intTier % 2 == 0 then
			surface.SetDrawColor(clrStripe)
			surface.DrawRect(0, y, w, self.RowHeight)
		end
		local intLevel = GAMEMODE:GetSkillTierLevel(intTier)
		local clrTier = ply:GetLevel() >= intLevel and clrText or clrDimText
		draw.SimpleText("Lv", "UD_ThemeSmall", TierColumnWidth / 2, y + self.RowHeight / 2 - 7, clrTier, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(tostring(intLevel), "UD_ThemeLabel", TierColumnWidth / 2, y + self.RowHeight / 2 + 7, clrTier, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local intColumnWidth = self.ColumnWidth or 0
	for intIndex, tblBranch in ipairs(GAMEMODE.SkillBranches) do
		local x = TierColumnWidth + (intIndex - 1) * intColumnWidth
		draw.SimpleText(tblBranch.PrintName, "UD_ThemeLabel", x + intColumnWidth / 2, 10, clrText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		draw.SimpleText(ply:GetBranchSkillPoints(tblBranch.Name) .. " pts", "UD_ThemeSmall", x + intColumnWidth / 2, 23, Theme.InkSoft, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	local pnlHovered
	for _, pnlNode in pairs(self.Nodes) do
		if pnlNode:IsHovered() then pnlHovered = pnlNode break end
	end
	local tblHighlighted = {}
	for _, pnlNode in pairs(self.Nodes) do
		local tblSkill = pnlNode.Skill
		for _, strLink in ipairs(tblSkill.Links or {}) do
			local pnlParent = self.Nodes[strLink]
			if IsValid(pnlParent) then
				local x1, y1 = self:GetNodeAnchor(pnlParent)
				local x2, y2 = self:GetNodeAnchor(pnlNode)
				if pnlHovered and (pnlHovered == pnlNode or pnlHovered == pnlParent) then
					table.insert(tblHighlighted, {x1, y1, x2, y2})
				else
					DrawThickLine(x1, y1, x2, y2, 2, ply:GetSkill(strLink) > 0 and clrLineActive or clrLine)
				end
			end
		end
	end
	for _, tblLine in ipairs(tblHighlighted) do
		DrawThickLine(tblLine[1], tblLine[2], tblLine[3], tblLine[4], 3, clrLineHover)
	end
end

function VIEW:Refresh()
	local intCount = table.Count(GAMEMODE.DataBase.Skills)
	if intCount ~= table.Count(self.Nodes) then self:BuildNodes() end
	for _, pnlNode in pairs(self.Nodes) do
		if pnlNode:IsHovered() then pnlNode:UpdateTooltip() end
	end
end
vgui.Register("UD_SkillsView", VIEW, "Panel")

vgui.Register("skillstab", {}, "UD_SkillsView")

function GM:OpenSkillTreeWindow()
	if IsValid(self.SkillTreeWindow) then self.SkillTreeWindow:Remove() end
	local w, h = math.min(ScrW() - 40, 1000), math.min(ScrH() - 40, 800)
	local Frame = CreateGenericFrame("Skill tree", true, true)
	Frame:SetSize(w, h)
	Frame:Center()
	Frame:MakePopup()
	Theme.PlaySound("page")
	local View = vgui.Create("UD_SkillsView", Frame)
	View:SetPos(5, 28)
	View:SetSize(w - 10, h - 33)
	View:SetLarge(true)
	Frame.View = View
	self.SkillTreeWindow = Frame
end
