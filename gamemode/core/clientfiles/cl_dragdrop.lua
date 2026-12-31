GM.HoveredIcon = nil
GM.DraggingPanel = nil
GM.DraggingGhost = nil

function GM:GetSortedItemKeys(tblItems)
	local tblKeys = {}
	for strItem, intAmount in pairs(tblItems or {}) do
		if strItem ~= "money" and (tonumber(intAmount) or 0) > 0 and ItemTable(strItem) then
			table.insert(tblKeys, strItem)
		end
	end
	local function Group(tbl) return tbl.Slot and 1 or (tbl.Use and 2 or 3) end
	table.sort(tblKeys, function(strA, strB)
		local tblA, tblB = ItemTable(strA), ItemTable(strB)
		local intA, intB = Group(tblA), Group(tblB)
		if intA ~= intB then return intA < intB end
		if (tblA.Slot or "") ~= (tblB.Slot or "") then return (tblA.Slot or "") < (tblB.Slot or "") end
		if (tblA.Level or 0) ~= (tblB.Level or 0) then return (tblA.Level or 0) > (tblB.Level or 0) end
		local strNameA, strNameB = tblA.PrintName or strA, tblB.PrintName or strB
		if strNameA ~= strNameB then return strNameA < strNameB end
		return strA < strB
	end)
	return tblKeys
end

function GM:DragDropThink()
	if GAMEMODE.DraggingPanel and not IsValid(GAMEMODE.DraggingPanel) then GAMEMODE.DraggingPanel = nil end
	if GAMEMODE.HoveredIcon and not IsValid(GAMEMODE.HoveredIcon) then GAMEMODE.HoveredIcon = nil end
	if GAMEMODE.DraggingPanel then
		if not GAMEMODE.DraggingGhost then
			GAMEMODE.DraggingGhost = vgui.Create("FIconItem")
			GAMEMODE.DraggingGhost:SetSize(GAMEMODE.DraggingPanel:GetWide(), GAMEMODE.DraggingPanel:GetTall())
			GAMEMODE.DraggingGhost.Icon = GAMEMODE.DraggingPanel.Icon
			GAMEMODE.DraggingGhost.Amount = GAMEMODE.DraggingPanel.Amount
			GAMEMODE.DraggingGhost:SetAlpha(255)
			GAMEMODE.DraggingGhost:MakePopup()
			GAMEMODE.DraggingGhost.IsGhost = true
		end
		GAMEMODE.DraggingGhost:SetPos(gui.MouseX() + 1, gui.MouseY() + 1)
		if not input.IsMouseDown(MOUSE_LEFT) then
			if IsValid(GAMEMODE.HoveredIcon) and GAMEMODE.HoveredIcon.DoDropedOn then
				GAMEMODE.HoveredIcon.DoDropedOn()
			end
			GAMEMODE.DraggingPanel = nil
		end
	else
		if GAMEMODE.DraggingGhost then
			GAMEMODE.DraggingGhost:Remove()
			GAMEMODE.DraggingGhost = nil
		end
	end
end
hook.Add("Think", "DragDropThink", function() GAMEMODE:DragDropThink() end)

function GM:DragDropGUIMouseReleased(mousecode)
	if GAMEMODE.DraggingPanel then
		if GAMEMODE.DraggingPanel.DoDropItem and GAMEMODE.DraggingPanel.FromInventory then
			GAMEMODE.DraggingPanel.DoDropItem()
		elseif GAMEMODE.DraggingPanel.FromHotBar then
			for Key, BoundInfo in pairs(GAMEMODE.HotBarBoundKeys or {}) do
				if BoundInfo.Panel == GAMEMODE.DraggingPanel and BoundInfo.Item then
					GAMEMODE:ClearHotBarKey(Key)
				end
			end
		end
		GAMEMODE.DraggingPanel = nil
	end
end
hook.Add("GUIMouseReleased", "DragDropGUIMouseReleased", function() GAMEMODE:DragDropGUIMouseReleased() end)

function GM:AddHoverObject(NewHoverObject, ParentObject)
	if not NewHoverObject then
		return
	end
	
	if not NewHoverObject.IsGhost then
		NewHoverObject.OnCursorEntered = function()
			GAMEMODE.HoveredIcon = ParentObject or NewHoverObject
			if NewHoverObject.OnHover then NewHoverObject.OnHover() end
		end
		NewHoverObject.OnCursorExited = function()
			GAMEMODE.HoveredIcon = nil
		end
	end
end