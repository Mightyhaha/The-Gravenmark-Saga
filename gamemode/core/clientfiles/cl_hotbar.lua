local HotBarPadding = 1
local HotBarIconSize = 39
local Keys = 9
GM.HotBarBoundKeys = {}
function GM:SetHotBarKey(KeyIcon, Item, NewKey)
	local ItemTable = ItemTable(Item)
	if not ItemTable then return end
	for Key, BoundInfo in pairs(GAMEMODE.HotBarBoundKeys or {}) do
		if BoundInfo.Item == Item and IsValid(BoundInfo.Panel) then
			BoundInfo.Panel:SetItem(nil, Key, "none")
			BoundInfo.Panel:SetAlpha(255)
			BoundInfo.Panel:SetColor(nil)
			BoundInfo.Panel.CountText = nil
			GAMEMODE.HotBarBoundKeys[Key] = {Panel = BoundInfo.Panel, Item = nil}
		end
	end
	KeyIcon:SetItem(ItemTable, NewKey, "none")
	KeyIcon:SetColor((ItemTable.Level and ItemTable.Level > LocalPlayer():GetLevel()) and Red or nil)
	KeyIcon.CountText = ItemTable.Stackable and LocalPlayer():GetItem(Item) or nil
	KeyIcon:SetRightClick(function() GAMEMODE:ClearHotBarKey(NewKey) end)
	if LocalPlayer():GetItem(Item) <= 0 then
		KeyIcon:SetAlpha(100)
	else
		KeyIcon:SetAlpha(255)
	end
	GAMEMODE.HotBarBoundKeys[NewKey] = {Panel = KeyIcon, Item = Item}
end

function GM:ClearHotBarKey(Key)
	local Bound = GAMEMODE.HotBarBoundKeys[Key]
	if not Bound then return end
	if IsValid(Bound.Panel) then
		Bound.Panel:SetItem(nil, Key, "none")
		Bound.Panel:SetAlpha(255)
		Bound.Panel:SetColor(nil)
		Bound.Panel.CountText = nil
	end
	GAMEMODE.HotBarBoundKeys[Key] = {Panel = Bound.Panel, Item = nil}
	GAMEMODE:SaveHotBar()
end

function GM:SaveHotBar()
	for i = 1, Keys do
		local Bound = GAMEMODE.HotBarBoundKeys[i]
		cookie.Set("ud_hotbarkeybinds_" .. i, Bound and Bound.Item or nil)
	end
end

local function AddKeySlot(Parent, Key)
	local Item = vgui.Create("FIconItem", Parent)
	Item:SetSize(HotBarIconSize, HotBarIconSize)
	Item:SetText(Key)
	Item.FromHotBar = true
	Item:SetDropedOn(function()
		local Dragging = GAMEMODE.DraggingPanel
		if Dragging and Dragging.Item and (Dragging.FromInventory or Dragging.FromHotBar) then
			local strDisplaced = GAMEMODE.HotBarBoundKeys[Key] and GAMEMODE.HotBarBoundKeys[Key].Item
			local intFrom = nil
			if Dragging.FromHotBar then
				for BoundKey, BoundInfo in pairs(GAMEMODE.HotBarBoundKeys) do
					if BoundInfo.Panel == Dragging and BoundInfo.Item == Dragging.Item then intFrom = BoundKey end
				end
			end
			GAMEMODE:SetHotBarKey(Item, Dragging.Item, Key)
			if intFrom and intFrom ~= Key and strDisplaced and strDisplaced ~= Dragging.Item then
				GAMEMODE:SetHotBarKey(Dragging, strDisplaced, intFrom)
			end
			GAMEMODE:SaveHotBar()
		end
	end)
	Parent:AddItem(Item)
	return Item
end

local function AttemptLoad()
	if LocalPlayer().Data and LocalPlayer():GetNWBool("Loaded") then
		local HotBarKeysPanel = vgui.Create("DPanel")
		GAMEMODE.HotBarPanel = HotBarKeysPanel

		HotBarKeysPanel:SetSize((HotBarIconSize + HotBarPadding) * Keys + HotBarPadding, HotBarIconSize + (HotBarPadding * 2))
		HotBarKeysPanel:SetPos(300 + 20, ScrH() - HotBarKeysPanel:GetTall() - 10)
		HotBarKeysPanel.Paint = function() end
		HotBarKeysPanel.KeysList = CreateGenericList(HotBarKeysPanel, HotBarPadding, true, false)
		HotBarKeysPanel.KeysList:SetSize(HotBarKeysPanel:GetWide(), HotBarKeysPanel:GetTall())
		HotBarKeysPanel.KeysList.Paint = function(pnl, w, h)
			jdraw.QuickDrawPanel(Gray, 0, 0, w, h)
		end

		for i = 1, Keys do
			local NewSlot = AddKeySlot(HotBarKeysPanel.KeysList, i)
			GAMEMODE:SetHotBarKey(NewSlot, cookie.GetString("ud_hotbarkeybinds_" .. i), i)
		end
		return
	end
	timer.Simple(0.1, AttemptLoad)
end
hook.Add("Initialize", "UD_HotBar_AttemptLoad", AttemptLoad)

function GM:UpdateHotBar()
	for Key, BoundInfo in pairs(GAMEMODE.HotBarBoundKeys) do
		GAMEMODE:SetHotBarKey(BoundInfo.Panel, BoundInfo.Item, Key)
	end
end

local function DoKeyRelease(Key)
	local Bound = GAMEMODE.HotBarBoundKeys[Key - 1]
	if Bound and Bound.Item then
		RunConsoleCommand("UD_UseItem", Bound.Item)
	end
end
local KeyEvents = {}
local KeyEventsDebug = false
local KeyEventsDebugChaty = false
local function ThinkKeyDetect()
	if IsValid(GAMEMODE.HotBarPanel) then
		GAMEMODE.HotBarPanel:SetVisible(GAMEMODE.ConVarShowHUD:GetBool() and not GAMEMODE.CinematicHideHUD)
	end

	if LocalPlayer().UD_IsChating or GAMEMODE.CinematicFreecam then return end
	local Focus = vgui.GetKeyboardFocus()
	local boolTyping = gui.IsConsoleVisible() or gui.IsGameUIVisible() or (IsValid(Focus) and Focus:GetClassName() == "TextEntry")
	for i = KEY_1, KEY_9 do
		KeyEvents[i] = KeyEvents[i] or 0
		if input.IsKeyDown(i) then
			if KeyEvents[i] == 0 then KeyEvents[i] = 1
			elseif KeyEvents[i] == 1 then KeyEvents[i] = 2
			elseif KeyEvents[i] == 2 then KeyEvents[i] = 2
			elseif KeyEvents[i] == 3 then KeyEvents[i] = 1 end
		else
			if KeyEvents[i] == 0 then KeyEvents[i] = 0
			elseif KeyEvents[i] == 1 then KeyEvents[i] = 3
			elseif KeyEvents[i] == 2 then KeyEvents[i] = 3
			elseif KeyEvents[i] == 3 then KeyEvents[i] = 0 end
		end
		if KeyEvents[i] == 3 and not boolTyping then DoKeyRelease(i) end
		if KeyEventsDebug then
			if KeyEvents[i] == 1 then LocalPlayer():ChatPrint("You pressed key " .. i)
			elseif KeyEvents[i] == 3 then LocalPlayer():ChatPrint("You released key " .. i) end
		end
		if KeyEventsDebug and KeyEventsDebugChaty then
			if KeyEvents[i] == 0 then LocalPlayer():ChatPrint("You are not pressing key " .. i)
			elseif KeyEvents[i] == 2 then LocalPlayer():ChatPrint("You are hpressing key " .. i) end
		end
	end
end
hook.Add("Think", "UD_HotBar_ThinkKeyDetect", ThinkKeyDetect)

hook.Add("StartChat", "UD_HotBar_StartChatIsChatting", function() LocalPlayer().UD_IsChating = true end)
hook.Add("FinishChat", "UD_HotBar_FinishChatIsChatting", function() LocalPlayer().UD_IsChating = false end)
hook.Add("ShutDown", "UD_HotBar_PlayerSaveShutDown", function() if GAMEMODE.HotBarPanel then GAMEMODE:SaveHotBar() end end)
