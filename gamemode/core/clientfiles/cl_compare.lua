local function DamagePerSecond(tblItem)
	if not tblItem.Power or not tblItem.FireRate then return nil end
	return tblItem.Power * (tblItem.NumOfBullets or 1) * tblItem.FireRate
end

local function FormatNumber(flValue)
	if math.abs(flValue - math.Round(flValue)) < 0.05 then return string.format("%d", math.Round(flValue)) end
	return string.format("%.1f", flValue)
end

local function AddLine(tblLines, flDiff, strLabel, strSuffix)
	if not flDiff or math.abs(flDiff) < 0.05 then return end
	table.insert(tblLines, (flDiff > 0 and "+" or "-") .. FormatNumber(math.abs(flDiff)) .. (strSuffix or "") .. " " .. strLabel)
end

local function ComparedSlot(ply, tblItem)
	local tblSlots = GetItemSlots(tblItem)
	if #tblSlots == 0 or not tblSlots[1] or not SlotTable(tblSlots[1]) then return nil end
	for _, strSlot in ipairs(tblSlots) do
		if not ply:GetSlot(strSlot) then return strSlot, nil end
	end
	return tblSlots[1], ItemTable(ply:GetSlot(tblSlots[1]))
end

function GM:GetComparisonText(tblItem)
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.Data or not tblItem or not tblItem.Slot or not tblItem.Name then return nil end
	if not GAMEMODE.DataBase.Slots[tblItem.Slot] or ply:IsWearing(tblItem.Name) then return nil end
	local strSlot, tblWorn = ComparedSlot(ply, tblItem)
	if not strSlot then return nil end
	local tblSlot = SlotTable(strSlot)
	if not tblWorn then return "Your " .. string.lower(tblSlot and tblSlot.PrintName or "slot") .. " slot is empty." end

	local tblLines = {}
	AddLine(tblLines, (tblItem.Power or 0) - (tblWorn.Power or 0), "Damage")
	local flNewDPS, flOldDPS = DamagePerSecond(tblItem), DamagePerSecond(tblWorn)
	if flNewDPS and flOldDPS and (tblItem.FireRate ~= tblWorn.FireRate or (tblItem.NumOfBullets or 1) ~= (tblWorn.NumOfBullets or 1)) then
		AddLine(tblLines, flNewDPS - flOldDPS, "damage per second")
	end
	AddLine(tblLines, (tblItem.Armor or 0) - (tblWorn.Armor or 0), "Armor")
	AddLine(tblLines, ((tblItem.CritBonus or 0) - (tblWorn.CritBonus or 0)) * 100, "critical chance", "%")

	local tblStats = {}
	for strStat in pairs(tblItem.Buffs or {}) do tblStats[strStat] = true end
	for strStat in pairs(tblWorn.Buffs or {}) do tblStats[strStat] = true end
	local tblOrdered = table.GetKeys(tblStats)
	table.sort(tblOrdered)
	for _, strStat in ipairs(tblOrdered) do
		local tblStat = StatTable(strStat)
		AddLine(tblLines, ((tblItem.Buffs or {})[strStat] or 0) - ((tblWorn.Buffs or {})[strStat] or 0), tblStat and tblStat.PrintName or strStat)
	end
	if tblItem.Range and not tblWorn.Range then table.insert(tblLines, "Gains long reach") end
	if tblWorn.Range and not tblItem.Range then table.insert(tblLines, "Loses long reach") end
	if tblItem.TwoHanded and not tblWorn.TwoHanded and ply:GetSlot("slot_offhand") then table.insert(tblLines, "Two-handed: takes off your shield") end

	local strHeader = "Compared with your " .. (tblWorn.PrintName or tblWorn.Name) .. ":"
	if #tblLines == 0 then return strHeader .. "\nThe same stats." end
	return strHeader .. "\n" .. table.concat(tblLines, "\n")
end
