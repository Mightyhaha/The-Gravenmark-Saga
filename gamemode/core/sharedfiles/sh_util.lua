-- This code is a mess but its basicly a dump for useful functions we cant live with out. (yeH)
local Entity = FindMetaTable("Entity")
local Player = FindMetaTable("Player")

GM.MaxLevel = 150
GM.ExpCurveVersion = 2

local MaxLevel = GM.MaxLevel
local ExpNeeded = {}
local ExpTotal = {[1] = 0}
for Level = 1, MaxLevel + 1 do
	ExpNeeded[Level] = math.floor(25 * Level + 1.5 * Level ^ 2)
	ExpTotal[Level + 1] = ExpTotal[Level] + ExpNeeded[Level]
end

function ExpToNextLevel(level)
	level = math.Clamp(math.floor(tonumber(level) or 1), 1, MaxLevel + 1)
	return ExpNeeded[level]
end

function toExp(level)
	level = math.floor(tonumber(level) or 1)
	if level <= 1 then return 0 end
	return ExpTotal[math.min(level, MaxLevel + 1)]
end

function toLevel(exp)
	if not exp then return end
	exp = tonumber(exp) or 0
	local Low, High = 1, MaxLevel
	while Low < High do
		local Mid = math.ceil((Low + High) / 2)
		if ExpTotal[Mid] <= exp then Low = Mid else High = Mid - 1 end
	end
	return Low
end

function LegacyExpToExp(exp)
	exp = math.max(tonumber(exp) or 0, 0)
	local OldLevel = math.max(math.floor(math.sqrt(exp) / 6), 1)
	local OldBase = OldLevel <= 1 and 0 or (6 * OldLevel) ^ 2
	local OldNext = (6 * (OldLevel + 1)) ^ 2
	local Progress = math.Clamp((exp - OldBase) / (OldNext - OldBase), 0, 1)
	if OldLevel >= MaxLevel then return toExp(MaxLevel) end
	return toExp(OldLevel) + math.floor(Progress * ExpToNextLevel(OldLevel))
end

function Entity:GetLevel()
	if self:IsPlayer() then
		return toLevel(self:GetNWInt("exp"))
	elseif self:IsCreature() then
		return self:GetNWInt("level")
	end
end

function Entity:CreateGrip()
	local Grip = ents.Create("prop_physics")
		Grip:SetModel("models/props_junk/cardboard_box004a.mdl")
		Grip:SetPos(self:GetPos())
		Grip:SetAngles(self:GetAngles())
		Grip:SetCollisionGroup(COLLISION_GROUP_WORLD)
		Grip:SetRenderMode(RENDERMODE_TRANSALPHA)
		Grip:SetColor(Color(0, 0, 0, 0))
	Grip:Spawn()
	self:SetParent(Grip)
	self.Grip = Grip
end

function GetPropClass(strModel)
	local EntClass = "prop_physics"
	if SERVER and strModel and not util.IsValidProp(strModel) then
		EntClass = "prop_dynamic"
	end
	return EntClass
end

function StringatizeVector(vec)
	local Vector_Table = {}
	Vector_Table[1] = math.Round(vec.x * 100) / 100
	Vector_Table[2] = math.Round(vec.y * 100) / 100
	Vector_Table[3] = math.Round(vec.z * 100) / 100
	return table.concat(Vector_Table, "!")
end

function VectortizeString(VectorString)
	local DecodeTable = string.Explode("!", VectorString)
	return Vector(DecodeTable[1] or 0, DecodeTable[2] or 0, DecodeTable[3] or 0)
end

function GetFlushToGround(entEntity)
	local Trace	= {}
	Trace.start	= entEntity:GetPos()
	Trace.endpos = entEntity:GetPos() + (entEntity:GetAngles():Up() * -500)
	Trace.filter = entEntity
	local NewTrace = util.TraceLine(Trace)

	local NewPosition = NewTrace.HitPos - (NewTrace.HitNormal * 512)
	NewPosition = entEntity:NearestPoint(NewPosition)
	NewPosition = entEntity:GetPos() - NewPosition
	NewPosition = NewTrace.HitPos + NewPosition
	return NewPosition
end

function Player:ApplyBuffTable(BuffTable, Multiplier)
	if not SERVER or not BuffTable then return end

	for Skill, Amount in pairs(BuffTable) do
		self:AddStat(Skill, Amount * (Multiplier or 1))
	end
end

function ColorCopy(ToCopy, Alpha)
	return Color(ToCopy.r, ToCopy.g, ToCopy.b, Alpha or ToCopy.a)
end

function GM:NotifyAll(Text)
	for _, ply in ipairs(player.GetAll()) do
		if not ply.CreateNotification then continue end
		
		ply:CreateNotification(Text)
	end
end

if SERVER then
	function SendNetworkMessage(Name, Target, Args)
		net.Start(Name)
		for _, value in pairs(Args or {}) do
			if type(value) == "string" then
				net.WriteString(value)
			elseif type(value) == "number" then
				net.WriteDouble(value)
			elseif type(value) == "boolean" then
				net.WriteBool(value)
			elseif IsEntity(value) then
				net.WriteEntity(value)
			elseif type(value) == "Vector" then
				net.WriteVector(value)
			elseif type(value) == "Angle" then
				net.WriteAngle(value)
			elseif type(value) == "table" then
				net.WriteString(util.TableToJSON(value))
			end
		end
		net.Send(Target)
	end

	local origin = Vector(0, 0, 0)
	function CreateWorldItem(Item, Amount, Position)
		local ItemTable = ItemTable(Item)
		if not ItemTable then return NULL end -- type correct

		local WorldProp = GAMEMODE:BuildModel(ItemTable.Model)
		if not IsValid(WorldProp) then return NULL end
			WorldProp.Item = Item
			WorldProp.Amount = Amount or 1
			WorldProp:SetPos(Position or origin)
		WorldProp:Spawn()

		WorldProp:SetNWString("PrintName", ItemTable.PrintName)
		WorldProp:SetNWInt("Amount", WorldProp.Amount)

		if not util.IsValidProp(WorldProp:GetModel()) then
			WorldProp:CreateGrip()
		end

		if not ItemTable.QuestItem then
			-- After 15 seconds the item can be picked up by anyone
			-- TODO: config?
			timer.Simple(15 ,function()
				if IsValid(WorldProp) then
					WorldProp:SetOwner(nil)
				end
			end)
		end

		-- Clean up if nobody wants it after a minute
		SafeRemoveEntityDelayed(WorldProp, 60) -- TODO: config?

		return WorldProp
	end

	local function RestoreStatusColor(ent)
		if not ent.UD_BeingSlowed and not ent.UD_BeingBurned and ent.UD_originalColor then
			ent:SetColor(ent.UD_originalColor)
			ent.UD_originalColor = nil
		end
	end

	function Entity:Stun(Time, Severity)
		if self.Resistance and self.Resistance == "Ice" then return end
		if self.UD_BeingSlowed then return end

		Time = Time or 3
		Severity = Severity or 0.1

		local TotalTime = 0
		local SlowRate = 0.1
		local TimerName = "UD_Stun" .. self:EntIndex()
		self.UD_originalColor = self.UD_originalColor or self:GetColor()

		timer.Create(TimerName, SlowRate, 0, function()
			if not IsValid(self) then timer.Remove(TimerName) return end

			if TotalTime < Time then
				self:SetPlaybackRate(Severity)
				TotalTime = TotalTime + SlowRate
			else
				self:SetPlaybackRate(1)
				self.UD_BeingSlowed = false
				RestoreStatusColor(self)
				timer.Remove(TimerName)
			end
		end)

		self:SetColor(Color(200, 200, 255, 255))
		self.UD_BeingSlowed = true
	end

	function Entity:IgniteFor(Time, Damage, Player)
		if self.Resistance and self.Resistance == "Fire" then return end
		if self.UD_BeingBurned then return end

		Time = Time or 3
		Damage = Damage or 1

		local TotalTime = 0
		local IgnitedRate = 0.35
		local TimerName = "UD_Burn" .. self:EntIndex()

		self.UD_originalColor = self.UD_originalColor or self:GetColor()
		self:Ignite(Time, 0)

		timer.Create(TimerName, IgnitedRate, 0, function()
			if not IsValid(self) then timer.Remove(TimerName) return end

			if TotalTime < Time then
				if IsValid(Player) then
					Player:CreateIndicator(Damage, self:GetPos(), "red", true)
				end

				self:SetHealth(math.max(self:Health() - Damage, 1))
				self:SetNWInt("Health", self:Health())
				TotalTime = TotalTime + IgnitedRate
			else
				self:Extinguish()
				self.UD_BeingBurned = false
				RestoreStatusColor(self)
				timer.Remove(TimerName)
			end
		end)
		self:SetColor(Color(200, 0, 0, 255))
		self.UD_BeingBurned = true
	end

	function Entity:ClearStatusEffects()
		timer.Remove("UD_Stun" .. self:EntIndex())
		timer.Remove("UD_Burn" .. self:EntIndex())
		if self.UD_BeingBurned then self:Extinguish() end
		if self.UD_BeingSlowed then self:SetPlaybackRate(1) end
		self.UD_BeingSlowed = false
		self.UD_BeingBurned = false
		RestoreStatusColor(self)
	end

	function GM:RemoveAll(strClass, Time)
		for _, ent in ipairs(ents.FindByClass(strClass .. "*")) do
			SafeRemoveEntityDelayed(ent, Time or 0)
		end
	end
end

if CLIENT then
	function CreateGenericFrame(Title, Draggable, Close)
		local NewFrame = vgui.Create("DFrame")
		NewFrame:SetTitle(Title)
		NewFrame:SetDraggable(Draggable)
		NewFrame:ShowCloseButton(Close)
		if IsValid(NewFrame.btnMaxim) then NewFrame.btnMaxim:SetVisible(false) end
		if IsValid(NewFrame.btnMinim) then NewFrame.btnMinim:SetVisible(false) end
		if IsValid(NewFrame.lblTitle) then NewFrame.lblTitle:SetFont("UD_ThemeTitle") end

		function NewFrame:Paint(w, h)
			Theme.DrawFrame(w, h)
		end

		return NewFrame
	end

	function CreateGenericList(Parent, Spacing, HorizontalScrollEnabled, VerticalScrollEnabled)
		local NewList = vgui.Create("DPanelList", Parent)
		NewList:SetSpacing(Spacing)
		NewList:SetPadding(Spacing)
		NewList:EnableHorizontal(HorizontalScrollEnabled)
		NewList:EnableVerticalScrollbar(VerticalScrollEnabled)

		local fncClear = NewList.Clear
		function NewList:Clear()
			return fncClear(self, true)
		end

		function NewList:Paint(w, h)
			Theme.DrawParchment(0, 0, w, h, "inset")
		end

		return NewList
	end

	function CreateGenericLabel(Parent, Font, Text, Color)
		local Label = vgui.Create("FMultiLabel", Parent)
		Label:SetFont(Font or "Default")
		Label:SetText(Text or "Default")
		Label:SetColor(Color or Theme.Ink)

		return Label
	end

	local weight_format = "Weight %s/%s"
	function CreateGenericWeightBar(Parent, Weight, MaxWeight)
		local WeightBar = vgui.Create("FPercentBar", Parent)
		WeightBar:SetMax(MaxWeight)
		WeightBar:SetValue(Weight)
		WeightBar:SetText(string.format(weight_format, math.Round(tonumber(Weight) or 0, 1), math.Round(tonumber(MaxWeight) or 0, 1)))

		function WeightBar:Update(NewValue)
			NewValue = tonumber(NewValue) or 0

			WeightBar:SetValue(NewValue)
			WeightBar:SetText(string.format(weight_format, math.Round(NewValue, 1), math.Round(tonumber(self:GetMax()) or 0, 1)))
		end

		return WeightBar
	end

	function CreateGenericTabPanel(Parent)
		local TabSheet = vgui.Create("DPropertySheet", Parent)

		function TabSheet:Paint(w, h)
			Theme.DrawBoard(0, 20, w, h - 20)
		end

		function TabSheet:NewTab(Name, PanelObject, Icon, Desc)
			local NewPanel = vgui.Create(PanelObject)
			local tab = self:AddSheet(Name, NewPanel, Icon, false, false, Desc).Tab
			tab:SetFont("UD_ThemeTab")

			local fncTabClick = tab.DoClick
			tab.DoClick = function(pnlTab, ...)
				if TabSheet:GetActiveTab() ~= pnlTab then Theme.PlaySound("page") end
				if fncTabClick then return fncTabClick(pnlTab, ...) end
			end

			function tab:Paint(w, h)
				Theme.DrawTab(self, w, h, TabSheet:GetActiveTab() == self)
			end

			return NewPanel
		end

		return TabSheet
	end

	function CreateGenericListItem(HeaderSize, NameText, Desc, Icon, Color, Expandable, Expanded)
		local NewListItem = vgui.Create("FListItem")
		NewListItem:SetHeaderSize(intHeaderSize)
		NewListItem:SetNameText(NameText)
		NewListItem:SetDescText(Desc)
		NewListItem:SetIcon(Icon)
		NewListItem:SetColor(Color)
		NewListItem:SetExpandable(Expandable)
		NewListItem:SetExpanded(Expanded)

		return NewListItem
	end

	function CreateGenericSlider(Parent, Text, Min, Max, Decimals, ConVar)
		local NewNumSlider = vgui.Create("DNumSlider", Parent)
		NewNumSlider:SetText(Text)
		NewNumSlider:SetMin(Min)
		NewNumSlider:SetMax(Max or Min)
		NewNumSlider:SetDecimals(Decimals or 0)
		NewNumSlider:SetConVar(ConVar)

		return NewNumSlider
	end

	function CreateGenericCheckbox(Parent, Text, ConVar)
		local NewCheckbox = vgui.Create("DCheckboxLabel", Parent)
		NewCheckbox:SetText(Text)
		NewCheckbox:SetConVar(ConVar)
		NewCheckbox:SizeToContents()

		return NewCheckbox
	end

	function CreateGenericImageButton(Parent, Image, ToolTip, Callback)
		local NewButton = vgui.Create("DImageButton", Parent)
		NewButton:SetImage(Image)
		NewButton:SetTooltip(ToolTip)
		NewButton:SizeToContents()
		NewButton.DoClick = Callback

		return NewButton
	end

	function CreateGenericButton(Parent, Text)
		local NewButton = vgui.Create("DButton", Parent)
		NewButton:SetText(Text)
		NewButton:SetFont("UD_ThemeButton")
		NewButton.DoClickInternal = function() Theme.PlaySound("tap") end

		function NewButton:Paint(w, h)
			Theme.DrawButton(self, w, h)
		end

		return NewButton
	end

	function CreateGenericPanel(Parent, X, Y, Width, Hieght)
		local NewPanel = vgui.Create("DPanel", Parent)
		NewPanel:SetPos(X, Y)
		NewPanel:SetSize(Width, Hieght)

		function NewPanel:Paint(w, h)
			Theme.DrawParchment(0, 0, w, h, "inset")
		end

		return NewPanel
	end

	function CreateGenericMultiChoice(Parent, Text, IsEditable)
		local NewMultiChoice = vgui.Create("DComboBox", Parent)
		NewMultiChoice:SetText(Text or "")
		NewMultiChoice:SetEnabled(IsEditable)

		return NewMultiChoice
	end

	function CreateGenericCollapse(Parent, Name, Spacing, HorizontalScrollEnabled)
		local NewCollapseCat = vgui.Create("DCollapsibleCategory", Parent)
		NewCollapseCat:SetLabel(Name)

		NewCollapseCat.List = vgui.Create("DPanelList")
		NewCollapseCat.List:SetAutoSize(true)
		NewCollapseCat.List:SetSpacing(Spacing)
		NewCollapseCat.List:SetPadding(Spacing)
		NewCollapseCat.List:EnableHorizontal(HorizontalScrollEnabled)
		NewCollapseCat:SetContents(NewCollapseCat.List)

		return NewCollapseCat
	end
end
