-- Polkm 2015 | Still, your code is bad! ~26
local PANEL = {}
local GlossIcon = Material("icons/icon_gloss")
local BorderIcon = Material("icons/icon_border2")
local GradiantDown = Material("gui/gradient_down")
PANEL.Icon = nil
PANEL.Text = nil
PANEL.LastClick = 0
PANEL.Draggable = false
PANEL.Item = nil
PANEL.Slot = nil
PANEL.UseCommand = nil
PANEL.LeftMouseDown = false
PANEL.DoClick = function() end
PANEL.DoRightClick = function() end
PANEL.DoDoubleClick = function() end
PANEL.DoDropedOn = function() end
PANEL.OnHover = function() end

function PANEL:Init()
	GAMEMODE:AddHoverObject(self)
	self.OnHover = function()
		Theme.PlaySound("hover")
	end
end

function PANEL:OnMousePressed(mousecode)
	if mousecode == MOUSE_LEFT and self.Draggable then
		timer.Simple(0.1, function()
			if IsValid(self) and self.Draggable and input.IsMouseDown(MOUSE_LEFT) then
				GAMEMODE.DraggingPanel = self
			end
		end)
	end
end

function PANEL:OnMouseReleased(mousecode)
	if mousecode == MOUSE_RIGHT then
		self.DoRightClick()
		if GAMEMODE.DraggingPanel then
			GAMEMODE.DraggingPanel = nil
		end
	end
	if mousecode == MOUSE_LEFT then
		if GAMEMODE.DraggingPanel then
			if IsValid(GAMEMODE.HoveredIcon) and GAMEMODE.HoveredIcon.DoDropedOn then
				GAMEMODE.HoveredIcon.DoDropedOn()
			end
			GAMEMODE.DraggingPanel = nil
		else
			if (SysTime() - self.LastClick) < 0.3 then
				self.DoDoubleClick()
			else
				self.DoClick()
			end
		end
		self.LastClick = SysTime()
	end
end

function PANEL:Paint(w, h)
	local boolHUD = self.FromHotBar
	local DrawTexture = self.Icon or GradiantDown
	if not boolHUD then Theme.DrawSlot(w, h) end
	if boolHUD or DrawTexture == self.Icon then
		surface.SetDrawColor(0, 0, 0, 50)
		if DrawTexture == self.Icon then
			surface.SetDrawColor(self.Color or Color(255, 255, 255, 255))
		end
		surface.SetMaterial(DrawTexture)
		surface.DrawTexturedRect(0, 0, w, h)
	end
	if DrawTexture == self.Icon then
		surface.SetDrawColor(255, 255, 255, 70)
		surface.SetMaterial(GlossIcon)
		surface.DrawTexturedRect(0, 0, w, h)
	end
	if boolHUD then
		surface.SetDrawColor(255, 255, 255, 255)
		surface.SetMaterial(BorderIcon)
		surface.DrawTexturedRect(0, 0, w, h)
	else
		Theme.DrawSlotBorder(w, h)
	end
	if self.RarityColor then
		surface.SetDrawColor(self.RarityColor)
		surface.DrawOutlinedRect(1, 1, w - 2, h - 2)
		surface.DrawOutlinedRect(2, 2, w - 4, h - 4)
	end

	if self.Text then
		if tonumber(self.Text) and tonumber(self.Text) >= 1000  then
			local Amount = math.Round(tonumber(self.Text) / 1000)
			local Prefix = "K"
			if Amount > 1000 then
				Amount = math.Round(tonumber(self.Text) / 1000000)
				Prefix = "M"
			end
			self.Text = Amount .. "" .. Prefix
		end
		surface.SetFont("DefaultFixedOutline")
		local width, tall = surface.GetTextSize(tostring(self.Text))
		surface.SetTextColor(255, 255, 255, 255)
		surface.SetTextPos(w - width - 2, h - tall - 1)
		surface.DrawText(tostring(self.Text))
	end
	if self.CountText then
		surface.SetFont("DefaultFixedOutline")
		surface.SetTextColor(255, 255, 255, 255)
		surface.SetTextPos(2, 1)
		surface.DrawText(tostring(self.CountText))
	end

	-- spawnicon hover effect
	self.OverlayFade = math.Clamp((self.OverlayFade or 0) - RealFrameTime() * 640 * 2, 0, 255)
	if dragndrop.IsDragging() or not self:IsHovered() then return end
	self.OverlayFade = math.Clamp(self.OverlayFade + RealFrameTime() * 640 * 8, 0, 255)

	return true
end

do -- spawnicon hover effect
	local border = 4
	local border_w = 5
	local matHover = Material("gui/sm_hover.png", "nocull")
	local boxHover = GWEN.CreateTextureBorder(border, border, 64 - border * 2, 64 - border * 2, border_w, border_w, border_w, border_w, matHover)

	function PANEL:PaintOver(w, h)
		if self.OverlayFade > 0 then
			if self.FromHotBar then
				boxHover(0, 0, w, h, Color(255, 255, 255, self.OverlayFade))
			else
				boxHover(0, 0, w, h, Color(Theme.GoldBright.r, Theme.GoldBright.g, Theme.GoldBright.b, self.OverlayFade))
			end
		end
	end
end

function PANEL:SetIcon(IconText)
	self.Icon = IconText and Material(IconText)
end

function PANEL:SetText(Text)
	self.Text = Text
end

function PANEL:SetDragable(Draggable)
	self.Draggable = Draggable
end

function PANEL:SetRightClick(RightClick)
	self.DoRightClick = RightClick
end

function PANEL:SetDoubleClick(DoubleClick)
	self.DoDoubleClick = DoubleClick
end

function PANEL:SetDropedOn(DropedOn)
	self.DoDropedOn = DropedOn
end

function PANEL:SetColor(Color)
	self.Color = Color
end

local RarityInk = {
	uncommon = Color(36, 128, 22),
	rare = Color(18, 86, 180),
	epic = Color(122, 42, 182),
	legendary = Color(204, 98, 0),
}

local StatOrder = {stat_maxhealth = 1, stat_strength = 2, stat_dexterity = 3, stat_agility = 4, stat_intellect = 5, stat_luck = 6, stat_maxweight = 7, stat_movespeed = 8}

local function FormatAmount(flValue)
	if math.abs(flValue - math.Round(flValue)) < 0.05 then return string.format("%d", math.Round(flValue)) end
	return string.format("%.1f", flValue)
end

local function StatName(strStat)
	local tblStat = StatTable(strStat)
	return tblStat and tblStat.PrintName or strStat
end

local function SortedStats(tblBuffs)
	local tblKeys = table.GetKeys(tblBuffs or {})
	table.sort(tblKeys, function(strA, strB)
		local intA, intB = StatOrder[strA] or 99, StatOrder[strB] or 99
		if intA ~= intB then return intA < intB end
		return StatName(strA) < StatName(strB)
	end)
	return tblKeys
end

local function SignedStat(flAmount, strStat)
	return (flAmount < 0 and "-" or "+") .. FormatAmount(math.abs(flAmount)) .. " " .. StatName(strStat)
end

local function Seg(Text, clrColor, strFont)
	return {Text = tostring(Text), Color = clrColor or Theme.Ink, Font = strFont or "UD_ThemeSmall"}
end

local function AddLine(tblLines, ...)
	table.insert(tblLines, {...})
end

local function AddBlank(tblLines)
	if #tblLines > 0 and #tblLines[#tblLines] > 0 then table.insert(tblLines, {}) end
end

local function AddText(tblLines, strText, clrColor)
	for _, strPart in ipairs(string.Explode("\n", strText)) do
		if string.Trim(strPart) == "" then
			AddBlank(tblLines)
		else
			AddLine(tblLines, Seg(strPart, clrColor))
		end
	end
end

local function StartsWith(strText, strStart)
	return string.sub(strText, 1, #strStart) == strStart
end

local function BuildItemTooltip(ItemTable, Amount, UseCommand, Cost)
	local ply = LocalPlayer()
	local tblLines = {}
	local strRarity = GAMEMODE:GetRarity(ItemTable)
	local clrRarity = RarityInk[strRarity] or Theme.Ink
	local strName = ItemTable.PrintName or ItemTable.Name or ""
	if Amount and Amount >= 1000 then strName = strName .. " (x" .. Amount .. ")" end
	AddLine(tblLines, Seg(strName, clrRarity, "UD_ThemeLabel"))

	local tblInfo = {}
	local tblRarity = GAMEMODE.Rarities[strRarity]
	if tblRarity and strRarity ~= "common" then table.insert(tblInfo, Seg(tblRarity.PrintName, clrRarity)) end
	if ItemTable.Level and ItemTable.Level > 1 then
		if ItemTable.Level > ply:GetLevel() then
			table.insert(tblInfo, Seg("Requires level " .. ItemTable.Level, Theme.InkRed))
		else
			table.insert(tblInfo, Seg("Level " .. ItemTable.Level, Theme.InkSoft))
		end
	end
	if ItemTable.Weight and ItemTable.Weight > 0 then table.insert(tblInfo, Seg("Weight " .. ItemTable.Weight, Theme.InkSoft)) end
	if #tblInfo > 0 then
		local tblRow = {}
		for intIndex, tblSeg in ipairs(tblInfo) do
			if intIndex > 1 then table.insert(tblRow, Seg("  ·  ", Theme.InkFaint)) end
			table.insert(tblRow, tblSeg)
		end
		table.insert(tblLines, tblRow)
	end

	if ItemTable.Desc and ItemTable.Desc ~= "" then AddText(tblLines, ItemTable.Desc, Theme.InkSoft) end

	if ItemTable.Power then
		local intBullets = ItemTable.NumOfBullets or 1
		local tblRow = {Seg("Damage: ", Theme.InkSoft), Seg(ItemTable.Power)}
		if intBullets > 1 then table.insert(tblRow, Seg(" x" .. intBullets)) end
		if ItemTable.FireRate then table.insert(tblRow, Seg(" (" .. FormatAmount(ItemTable.Power * intBullets * ItemTable.FireRate) .. " per second)", Theme.InkSoft)) end
		table.insert(tblLines, tblRow)
	end
	if ItemTable.FireRate then AddLine(tblLines, Seg("Speed: ", Theme.InkSoft), Seg(ItemTable.FireRate)) end
	local tblClass = ItemTable.WeaponClass and GAMEMODE.WeaponClasses[ItemTable.WeaponClass]
	if tblClass then AddLine(tblLines, Seg("Type: ", Theme.InkSoft), Seg(tblClass.PrintName)) end
	if ItemTable.CritBonus then AddLine(tblLines, Seg("+" .. math.Round(ItemTable.CritBonus * 100) .. "% critical chance", Theme.InkGreen)) end
	if ItemTable.Range then AddLine(tblLines, Seg("Long reach", Theme.InkGreen)) end
	if ItemTable.TwoHanded then AddLine(tblLines, Seg("Two-handed (no shield)", Theme.InkSoft)) end
	if ItemTable.ClipSize and ItemTable.ClipSize >= 0 then AddLine(tblLines, Seg("Clipsize: ", Theme.InkSoft), Seg(ItemTable.ClipSize)) end
	local tblSlot = ItemTable.Slot and ItemTable.Slot ~= "slot_primaryweapon" and SlotTable(ItemTable.Slot)
	if tblSlot then AddLine(tblLines, Seg("Slot: ", Theme.InkSoft), Seg(tblSlot.PrintName)) end
	if ItemTable.Armor then AddLine(tblLines, Seg("Armor: ", Theme.InkSoft), Seg(ItemTable.Armor)) end

	local tblBuffs = ItemTable.SocketBaseBuffs or ItemTable.Buffs or {}
	for _, strStat in ipairs(SortedStats(tblBuffs)) do
		local flAmount = tonumber(tblBuffs[strStat]) or 0
		AddLine(tblLines, Seg(SignedStat(flAmount, strStat), flAmount < 0 and Theme.InkRed or Theme.InkGreen))
	end

	if GAMEMODE.AddSocketTooltip then
		for _, strSocket in ipairs(string.Explode("\n", GAMEMODE:AddSocketTooltip("", ItemTable))) do
			local strGem, strParts = string.match(strSocket, "^Socket: (.-) %((.*)%)$")
			if strGem then
				AddLine(tblLines, Seg("Socket: ", Theme.InkSoft), Seg(strGem), Seg(" (" .. strParts .. ")", Theme.InkGreen))
			elseif strSocket ~= "" then
				AddLine(tblLines, Seg(strSocket, Theme.InkFaint))
			end
		end
	end

	if ItemTable.PowerDesc then AddText(tblLines, ItemTable.PowerDesc, Theme.InkGreen) end
	if ItemTable.Lore then
		AddBlank(tblLines)
		AddText(tblLines, "\"" .. ItemTable.Lore .. "\"", Theme.InkFaint)
	end

	local SetTable = EquipmentSetTable(ItemTable.Set) or {}
	if SetTable.Items then
		local intWorn = 0
		for _, strItem in ipairs(SetTable.Items) do
			if ply:IsWearingPiece(strItem) then intWorn = intWorn + 1 end
		end
		local boolFull = intWorn >= #SetTable.Items
		AddBlank(tblLines)
		AddLine(tblLines, Seg("Set: " .. (SetTable.PrintName or ItemTable.Set), Theme.InkBlue), Seg(" (" .. intWorn .. "/" .. #SetTable.Items .. ")", Theme.InkSoft))
		for _, strItem in ipairs(SetTable.Items) do
			local SetItemTable = GAMEMODE.DataBase.Items[strItem]
			if SetItemTable then
				AddLine(tblLines, Seg(SetItemTable.PrintName or strItem, ply:IsWearingPiece(strItem) and Theme.Ink or Theme.InkFaint))
			end
		end
		for _, strStat in ipairs(SortedStats(SetTable.Buffs)) do
			local flAmount = tonumber(SetTable.Buffs[strStat]) or 0
			local clrBonus = boolFull and (flAmount < 0 and Theme.InkRed or Theme.InkGreen) or Theme.InkFaint
			AddLine(tblLines, Seg("Set bonus: " .. SignedStat(flAmount, strStat), clrBonus))
		end
	end

	local strCompare = GAMEMODE.GetComparisonText and GAMEMODE:GetComparisonText(ItemTable)
	if strCompare then
		AddBlank(tblLines)
		for intLine, strLine in ipairs(string.Explode("\n", strCompare)) do
			local clrLine = intLine == 1 and Theme.Ink or Theme.InkSoft
			if intLine > 1 then
				if StartsWith(strLine, "+") or StartsWith(strLine, "Gains") then
					clrLine = Theme.InkGreen
				elseif StartsWith(strLine, "-") or StartsWith(strLine, "Loses") or StartsWith(strLine, "Two-handed") then
					clrLine = Theme.InkRed
				end
			end
			AddLine(tblLines, Seg(strLine, clrLine))
		end
	end

	if UseCommand == "buy" and Cost > 0 then
		local boolAfford = ply.Data and ply.Data.Inventory and ply:HasItem("money", Cost)
		AddBlank(tblLines)
		AddLine(tblLines, Seg("Buy for ", Theme.InkSoft), Seg(Cost .. " denars", boolAfford and Theme.Ink or Theme.InkRed))
	end
	if UseCommand == "sell" and Cost > 0 then
		AddBlank(tblLines)
		AddLine(tblLines, Seg("Sell for ", Theme.InkSoft), Seg(Cost .. " denars"))
	end
	if (UseCommand == "sell" or UseCommand == "deposit" or UseCommand == "withdraw") and Amount > 1 then
		AddLine(tblLines, Seg("Shift+double-click: whole stack", Theme.InkFaint))
	end
	return tblLines
end

local TOOLTIP = {}
TOOLTIP.MaxWidth = 300
TOOLTIP.BlankHeight = 6

function TOOLTIP:Init()
	self.Lines = {}
	self:SetMouseInputEnabled(false)
	self:SetKeyboardInputEnabled(false)
	self:SetVisible(false)
end

function TOOLTIP:SetLines(tblLines)
	self.Lines = tblLines or {}
	self.Placed = nil
	if self:IsVisible() then
		self:SizeToContents()
		local pnlParent = self:GetParent()
		if IsValid(pnlParent) then pnlParent:InvalidateLayout() end
	end
end

function TOOLTIP:BuildLayout()
	local tblPlaced, intWidest, intY = {}, 0, 0
	for _, tblLine in ipairs(self.Lines) do
		if #tblLine == 0 then
			intY = intY + self.BlankHeight
		else
			local intX, intRowTall = 0, 0
			for _, tblSeg in ipairs(tblLine) do
				surface.SetFont(tblSeg.Font)
				local _, intTall = surface.GetTextSize("Ag")
				intRowTall = math.max(intRowTall, intTall)
				for strToken in string.gmatch(tblSeg.Text, "%s*%S+%s*") do
					local intW = surface.GetTextSize(strToken)
					if intX > 0 and intX + surface.GetTextSize(string.TrimRight(strToken)) > self.MaxWidth then
						intY = intY + intRowTall
						intX, intRowTall = 0, intTall
						strToken = string.TrimLeft(strToken)
						intW = surface.GetTextSize(strToken)
					end
					table.insert(tblPlaced, {Text = strToken, Font = tblSeg.Font, Color = tblSeg.Color, X = intX, Y = intY})
					intWidest = math.max(intWidest, intX + surface.GetTextSize(string.TrimRight(strToken)))
					intX = intX + intW
				end
			end
			intY = intY + intRowTall
		end
	end
	self.Placed = tblPlaced
	return intWidest, intY
end

function TOOLTIP:SizeToContents()
	local intW, intH = self:BuildLayout()
	self:SetSize(math.ceil(intW) + 4, math.ceil(intH) + 2)
end

function TOOLTIP:Paint(w, h)
	if not self.Placed then self:BuildLayout() end
	for _, tblPlaced in ipairs(self.Placed) do
		surface.SetFont(tblPlaced.Font)
		surface.SetTextColor(tblPlaced.Color.r, tblPlaced.Color.g, tblPlaced.Color.b, tblPlaced.Color.a or 255)
		surface.SetTextPos(2 + tblPlaced.X, 1 + tblPlaced.Y)
		surface.DrawText(tblPlaced.Text)
	end
end
vgui.Register("UD_ItemTooltip", TOOLTIP, "Panel")

function PANEL:OnRemove()
	if IsValid(self.TooltipPanel) then self.TooltipPanel:Remove() end
end

function PANEL:SetItemTooltip(tblLines)
	self:SetTooltip(nil)
	if not IsValid(self.TooltipPanel) then self.TooltipPanel = vgui.Create("UD_ItemTooltip") end
	self.TooltipPanel:SetLines(tblLines)
	self:SetTooltipPanel(self.TooltipPanel)
end

function PANEL:ClearItemTooltip()
	self:SetTooltipPanel(nil)
end

local function RunPromptAmount(ItemTable, Amount, Question, Command, CallAmount)
	if (Amount >= 5) and not CallAmount then
		GAMEMODE:DisplayPrompt("number", Question, function(ItemAmount)
			RunConsoleCommand(Command, ItemTable.Name, ItemAmount)
		end, Amount)
	else
		RunConsoleCommand(Command, ItemTable.Name, CallAmount or 1)
	end
end

function PANEL:SetItem(ItemTable, Amount, UseCommand, Cost)
	if not ItemTable then
		self.RarityColor = nil
		self:SetIcon(nil)
		self:SetText(Amount or nil)
		self:SetDragable(false)
		self:SetRightClick(function() end)
		self:SetDoubleClick(function() end)
		self:SetTooltip(nil)
		self:ClearItemTooltip()
		return
	end
	local Rarity = GAMEMODE.Rarities[GAMEMODE:GetRarity(ItemTable)]
	self.RarityColor = Rarity and GAMEMODE:GetRarity(ItemTable) ~= "common" and Rarity.Color or nil
	Cost = Cost or 0
	UseCommand = UseCommand or "use"
	self.UseCommand = UseCommand
	Amount = Amount or 1
	self:SetDragable(true)
	if ItemTable.Icon then self:SetIcon(ItemTable.Icon) end
	if ItemTable.Stackable and Amount > 1 then self:SetText(Amount) end
	if ItemTable.Name then self.Item = ItemTable.Name end
	if ItemTable.Slot then self.Slot = ItemTable.Slot end
	if UseCommand == "use" and ItemTable.Dropable then
		self.DoDropItem = function()
			RunPromptAmount(ItemTable, Amount, "How many to drop", "UD_DropItem")
		end
	end
	if UseCommand == "use" and ItemTable.Giveable then
		self.DoGiveItem = function(plyGivePlayer)
			if ItemTable.Stackable or Amount >= 5 then
				GAMEMODE:DisplayPrompt("number", "How many to give", function(itemamount)
					RunConsoleCommand("UD_GiveItem", ItemTable.Name, itemamount, plyGivePlayer:EntIndex())
				end, Amount)
			else
				RunConsoleCommand("UD_GiveItem", ItemTable.Name, 1, plyGivePlayer:EntIndex())
			end
		end
	end
	if UseCommand == "use" and ItemTable.Use then
		self.DoUseItem = function() RunConsoleCommand("UD_UseItem", ItemTable.Name) end
	end
	if UseCommand == "buy" then
		self.DoUseItem = function() RunConsoleCommand("UD_BuyItem", ItemTable.Name) end
	end
	if UseCommand == "sell" then
		self.DoUseItem = function(AmountToSell)
			AmountToSell = AmountToSell or (input.IsShiftDown() and Amount or nil)
			local function Sell() RunPromptAmount(ItemTable, Amount, "How many to sell", "UD_SellItem", AmountToSell) end
			local boolValuable = ItemTable.Slot and (GAMEMODE:GetRarity(ItemTable) ~= "common" or (ItemTable.Gems and #ItemTable.Gems > 0))
			if boolValuable then
				local strPrice = (AmountToSell or Amount < 5) and (" for " .. Cost * (AmountToSell or 1) .. " denars") or ""
				Theme.Query("Sell " .. ItemTable.PrintName .. strPrice .. "?", "Sell", "Sell", Sell, "Keep")
			else
				Sell()
			end
		end
	end
	if UseCommand == "deposit" then
		self.DoUseItem = function(AmountToDeposit)
			AmountToDeposit = AmountToDeposit or (input.IsShiftDown() and Amount or nil)
			RunPromptAmount(ItemTable, Amount, "How many to deposit", "UD_DepositItem", AmountToDeposit)
		end
	end
	if UseCommand == "withdraw" then
		self.DoUseItem = function(AmountToWithdraw)
			AmountToWithdraw = AmountToWithdraw or (input.IsShiftDown() and Amount or nil)
			RunPromptAmount(ItemTable, Amount, "How many to withdraw", "UD_WithdrawItem", AmountToWithdraw)
		end
	end
	if ItemTable.Level and ItemTable.Level > LocalPlayer():GetLevel() then self:SetColor(Red) end
	self:SetItemTooltip(BuildItemTooltip(ItemTable, Amount, UseCommand, Cost))
	------Double Click------
	if self.DoUseItem then self:SetDoubleClick(self.DoUseItem) end
	-------Right Click-------
	local menuFunc = function()
		if UseCommand == "none" then return end
		GAMEMODE.ActiveMenu = nil
		GAMEMODE.ActiveMenu = DermaMenu()
		if UseCommand == "use" and ItemTable.Use and self.DoUseItem then GAMEMODE.ActiveMenu:AddOption("Use", function() self.DoUseItem() end) end
		if UseCommand == "buy" and self.DoUseItem then GAMEMODE.ActiveMenu:AddOption("Buy", function() self.DoUseItem() end) end
		if UseCommand == "sell" and Cost > 0 and self.DoUseItem then GAMEMODE.ActiveMenu:AddOption("Sell", function() self.DoUseItem() end) end
		if UseCommand == "sell" and Cost > 0 and Amount > 1 then GAMEMODE.ActiveMenu:AddOption("Sell All", function() self.DoUseItem(Amount) end) end
		if UseCommand == "deposit" and self.DoUseItem then GAMEMODE.ActiveMenu:AddOption("Deposit", function() self.DoUseItem() end) end
		if UseCommand == "withdraw" and self.DoUseItem then GAMEMODE.ActiveMenu:AddOption("Withdraw", function() self.DoUseItem() end) end
		if UseCommand == "deposit" and self.DoUseItem and Amount > 1 then GAMEMODE.ActiveMenu:AddOption("Deposit All", function() self.DoUseItem(Amount) end) end
		if UseCommand == "withdraw" and self.DoUseItem and Amount > 1 then GAMEMODE.ActiveMenu:AddOption("Withdraw All", function() self.DoUseItem(Amount) end) end
		if UseCommand == "use" and GAMEMODE.AddSocketMenu then GAMEMODE:AddSocketMenu(GAMEMODE.ActiveMenu, ItemTable) end
		if UseCommand == "use" and ItemTable.Dropable then GAMEMODE.ActiveMenu:AddOption("Drop", function() self.DoDropItem() end) end
		if UseCommand == "use" and ItemTable.Giveable and player.GetCount() > 1 then
			local GiveSubMenu = nil
			for _, player in ipairs(player.GetAll()) do
				if player:GetPos():DistToSqr(LocalPlayer():GetPos()) < 62500 and player ~= LocalPlayer() then
					GiveSubMenu = GiveSubMenu or GAMEMODE.ActiveMenu:AddSubMenu("Give ...")
					GiveSubMenu:AddOption(player:Nick(), function() self.DoGiveItem(player) end)
				end
			end
		end
		GAMEMODE.ActiveMenu:Open()
	end
	self:SetRightClick(menuFunc)
end

function PANEL:RunPromptAmount(ItemTable, Amount, Question, Command, CallAmount)
	return RunPromptAmount(ItemTable, Amount, Question, Command, CallAmount)
end

function PANEL:SetSlot(SlotTable)
	local Tooltip = ""
	if SlotTable then
		if SlotTable.PrintName then Tooltip = Format("%s", SlotTable.PrintName) end
		if SlotTable.Desc then Tooltip = Format("%s\n%s", Tooltip, SlotTable.Desc) end
	end
	self.IsPaperDollSlot = true
	self:SetDragable(false)
	self:SetIcon(nil)
	self:ClearItemTooltip()
	self:SetTooltip(Tooltip)
	self:SetDropedOn(function()
		local Dragging = GAMEMODE.DraggingPanel
		if not Dragging or not Dragging.Item or Dragging.IsPaperDollSlot then return end
		if not SlotAcceptsItem(SlotTable.Name, ItemTable(Dragging.Item)) then return end
		if LocalPlayer().Data.Paperdoll[SlotTable.Name] ~= Dragging.Item then
			RunConsoleCommand("UD_UseItem", Dragging.Item, SlotTable.Name)
		end
	end)
	self:SetDoubleClick(function() end)
	self:SetRightClick(function() end)
end

function PANEL:SetSkill(SkillTable, SkillLevel)
	if not SkillTable then return false end
	local Tooltip = ""
	if SkillTable.PrintName then Tooltip = Format("%s", SkillTable.PrintName) end
	if SkillTable.Desc["SkillNeeded"] then Tooltip = Format("%s\n%s", Tooltip, "Skill Needed: " .. SkillTable.Desc["SkillNeeded"]) end
	if SkillTable.Desc["story"] then Tooltip = Format("%s\n%s", Tooltip, SkillTable.Desc["story"]) end
	if SkillTable.Desc[SkillLevel] then Tooltip = Format("%s\n%s", Tooltip, SkillTable.Desc[SkillLevel]) end
	if SkillTable.Desc[SkillLevel + 1] and SkillTable.Desc[SkillLevel] then Tooltip = Format("%s\n\n%s", Tooltip, "Next Level") end
	if SkillTable.Desc[SkillLevel + 1] then Tooltip = Format("%s\n%s", Tooltip, SkillTable.Desc[SkillLevel + 1]) end
	self:ClearItemTooltip()
	self:SetTooltip(Tooltip)
	self:SetIcon(SkillTable.Icon or nil)
	self:SetText((SkillLevel or 0) .. "/" .. SkillTable.Levels)
	self:SetDragable(false)

	self:SetDoubleClick(function() RunConsoleCommand("UD_BuySkill", SkillTable.Name) end)
end
vgui.Register("FIconItem", PANEL, "Panel")
