GM.DevWatch = {
	Folder = "underdone/watch",
	Interval = 1,
	MinInterval = 0.25,
	StateInterval = 1,
	Frames = 30,
	Width = 960,
	Quality = 70,
	Radius = 3000,
	MaxNPCs = 40,
	InboxCheck = 0.5,
}

UD_DevWatchKeep = UD_DevWatchKeep or {}

if SERVER then
	util.AddNetworkString("UD_DevWatch")

	local DW = GM.DevWatch
	local Watchers = UD_DevWatchKeep.Watchers or {}
	UD_DevWatchKeep.Watchers = Watchers

	local function Allowed(ply)
		return IsValid(ply) and (game.SinglePlayer() or ply:IsSuperAdmin())
	end

	local function FormatVector(vec)
		return string.format("[%d %d %d]", vec.x, vec.y, vec.z)
	end

	local function Describe(ent)
		if not IsValid(ent) then return "-" end
		if ent:IsPlayer() then return "player" end
		local strNPC = ent:GetNWString("npc", "")
		return (strNPC ~= "" and strNPC or ent:GetClass()) .. "#" .. ent:EntIndex()
	end

	local function NPCLine(ent, vecFrom)
		local tblParts = {string.format("%5d", vecFrom:Distance(ent:GetPos())), Describe(ent), "L" .. ent:GetNWInt("level", 0), string.format("hp %d/%d", ent:Health(), ent:GetMaxHealth()), FormatVector(ent:GetPos())}
		if ent.UD_State then tblParts[#tblParts + 1] = "state " .. ent.UD_State end
		if ent:GetSkin() > 0 then tblParts[#tblParts + 1] = "skin " .. ent:GetSkin() end
		if ent:GetMaterial() ~= "" then tblParts[#tblParts + 1] = "material " .. ent:GetMaterial() end
		if ent:IsNPC() then
			tblParts[#tblParts + 1] = "sched " .. ent:GetCurrentSchedule()
			local entWeapon = ent:GetActiveWeapon()
			tblParts[#tblParts + 1] = IsValid(entWeapon) and ("weapon " .. entWeapon:GetClass()) or "unarmed"
		end
		local entEnemy = ent:GetEnemy()
		if IsValid(entEnemy) then tblParts[#tblParts + 1] = "enemy " .. Describe(entEnemy) end
		if ent.UD_CineActor then tblParts[#tblParts + 1] = ent.UD_CineHeld and "actor, held" or "actor" end
		if ent.UD_Summoned then tblParts[#tblParts + 1] = "summoned" end
		return table.concat(tblParts, "  ")
	end

	local function WriteState(ply)
		local vecPos = ply:GetPos()
		local angAim = ply:EyeAngles()
		local Zone = GAMEMODE:GetZoneAt(vecPos)
		local tblLines = {
			string.format("%s  hour %s  curtime %.1f  map %s", os.date("%Y-%m-%d %H:%M:%S"), GAMEMODE:FormatTimeOfDay(), CurTime(), game.GetMap()),
			string.format("you: level %d  hp %d/%d  %s  aim {%d %d}  zone %s%s", ply:GetLevel(), ply:Health(), ply:GetMaxHealth(), FormatVector(vecPos), angAim.p, angAim.y, Zone and Zone.Name or "-", ply:Alive() and "" or "  DEAD"),
		}
		local tblAll = ents.FindByClass("npc_*")
		local tblNear = {}
		for _, ent in ipairs(tblAll) do
			if ent:IsCreature() and ent:Health() > 0 and (ent.UD_CineActor or ent:GetPos():DistToSqr(vecPos) <= DW.Radius ^ 2) then tblNear[#tblNear + 1] = ent end
		end
		table.sort(tblNear, function(entA, entB) return entA:GetPos():DistToSqr(vecPos) < entB:GetPos():DistToSqr(vecPos) end)
		local intShown = math.min(#tblNear, DW.MaxNPCs)
		tblLines[#tblLines + 1] = string.format("%d NPCs on the map. %d within %d of you or in a cinematic, nearest first:", #tblAll, intShown, DW.Radius)
		for intIndex = 1, intShown do tblLines[#tblLines + 1] = NPCLine(tblNear[intIndex], vecPos) end
		file.Write(DW.Folder .. "/state.txt", table.concat(tblLines, "\n"))
	end

	function GM:DevWatchNote(strText)
		if not next(Watchers) then return end
		file.Append(DW.Folder .. "/notes.txt", string.format("%s  %.1f  %s\n", os.date("%H:%M:%S"), CurTime(), strText))
	end

	net.Receive("UD_DevWatch", function(intLength, ply)
		if not Allowed(ply) then return end
		Watchers[ply] = net.ReadBool() or nil
		if Watchers[ply] then
			file.CreateDir(DW.Folder)
			WriteState(ply)
		end
	end)

	timer.Create("UD_DevWatchState", DW.StateInterval, 0, function()
		for ply in pairs(Watchers) do
			if IsValid(ply) then WriteState(ply) else Watchers[ply] = nil end
		end
	end)

	local function SortedKeys(tbl)
		local tblKeys = table.GetKeys(tbl)
		table.sort(tblKeys)
		return tblKeys
	end

	concommand.Add("UD_Dev_Census", function(ply)
		if IsValid(ply) and not Allowed(ply) then return end
		local DB = GAMEMODE.DataBase
		local tblLines = {}
		for _, strName in ipairs(SortedKeys(DB.Items)) do
			local Item = DB.Items[strName]
			tblLines[#tblLines + 1] = table.concat({"item", strName, GAMEMODE:GetRarity(Item), (Item.Generated or Item.BaseItem) and "generated" or "base", Item.Slot or "-", tostring(Item.Level or 0)}, "\t")
		end
		for _, strName in ipairs(SortedKeys(DB.NPCs)) do
			local NPC = DB.NPCs[strName]
			local strRole = NPC.Quest and "quest" or NPC.Shop and "shop" or NPC.Bank and "bank" or NPC.Auction and "auction" or (NPC.Invincible or NPC.Frozen) and "service" or "fighter"
			tblLines[#tblLines + 1] = table.concat({"npc", strName, strRole, NPC.Boss and "boss" or "-", NPC.Race or "-", NPC.SpawnName or "-", NPC.Ranged and "ranged" or "-"}, "\t")
		end
		for _, strKind in ipairs({"Quests", "Recipes", "Skills", "Masters", "EquipmentSets", "Shops", "Events", "Buffs", "Stats"}) do
			for _, strName in ipairs(SortedKeys(DB[strKind] or {})) do tblLines[#tblLines + 1] = string.lower(strKind) .. "\t" .. strName end
		end
		file.CreateDir(DW.Folder)
		file.Write(DW.Folder .. "/census.txt", table.concat(tblLines, "\n"))
		print(string.format("[Gravenmark] Census of %d lines written to data/%s/census.txt", #tblLines, DW.Folder))
	end)

	local function ActorName(ent)
		return IsValid(ent) and string.format("%s#%d", ent.Name or ent:GetClass(), ent:EntIndex()) or "none"
	end

	local function RelationLines(tblLines, intTick)
		local tblActors = {}
		for _, ent in ipairs(ents.FindByClass("npc_*")) do
			if ent.UD_CineActor and ent:IsNPC() and ent:Health() > 0 then tblActors[#tblActors + 1] = ent end
		end
		tblLines[#tblLines + 1] = string.format("second %d  curtime %.1f  %d actors", intTick, CurTime(), #tblActors)
		for _, entA in ipairs(tblActors) do
			tblLines[#tblLines + 1] = string.format("  %s  %s  race %s%s  enemy %s  state %d  sched %d  hp %d", ActorName(entA), entA:GetClass(), tostring(entA.Race), entA.UD_CineHeld and "  held" or "", ActorName(entA:GetEnemy()), entA:GetNPCState(), entA:GetCurrentSchedule(), entA:Health())
			local tblDone = {}
			for _, entB in ipairs(tblActors) do
				if entB ~= entA and entB.Race ~= entA.Race and not tblDone[entB.Name or entB] then
					tblDone[entB.Name or entB] = true
					tblLines[#tblLines + 1] = string.format("      to %s  disposition %d  visible %s  distance %d", ActorName(entB), entA:Disposition(entB), tostring(entA:Visible(entB)), entA:GetPos():Distance(entB:GetPos()))
				end
			end
		end
	end

	concommand.Add("UD_Dev_Relations", function(ply, strCommand, tblArgs)
		if IsValid(ply) and not Allowed(ply) then return end
		local intSeconds = math.Clamp(math.floor(tonumber(tblArgs[1] or "") or 1), 1, 30)
		local tblLines = {}
		file.CreateDir(DW.Folder)
		for intTick = 0, intSeconds - 1 do
			timer.Simple(intTick, function()
				RelationLines(tblLines, intTick)
				file.Write(DW.Folder .. "/relations.txt", table.concat(tblLines, "\n"))
			end)
		end
		print(string.format("[Gravenmark] Writing cinematic actor relations to data/%s/relations.txt for %d s", DW.Folder, intSeconds))
	end)
end

if CLIENT then
	local DW = GM.DevWatch
	local Watch = UD_DevWatchKeep.Live

	local function Stamp()
		return string.format("%s +%.1fs", os.date("%H:%M:%S"), RealTime() - Watch.Start)
	end

	local function SetWatching(boolOn)
		net.Start("UD_DevWatch")
		net.WriteBool(boolOn)
		net.SendToServer()
	end

	local function CinematicText()
		local Status = GAMEMODE.GetCinematicStatus and GAMEMODE:GetCinematicStatus()
		if not Status then return "" end
		return string.format("  cinematic: %s, %s %.1f s", Status.Name or ("shot " .. Status.Index), Status.Stage or "?", Status.Clock or 0)
	end

	local function AddLog(strLine)
		table.insert(Watch.Log, strLine)
		while #Watch.Log > DW.Frames * 2 do table.remove(Watch.Log, 1) end
		file.Write(DW.Folder .. "/frames.txt", "Newest last.\n" .. table.concat(Watch.Log, "\n"))
	end

	local function CaptureFrame()
		local intScreenW, intScreenH = ScrW(), ScrH()
		local intWidth = math.min(DW.Width, intScreenW)
		local intHeight = math.Round(intWidth * intScreenH / intScreenW)
		local rtSmall = GetRenderTarget("UD_DevWatch_" .. intWidth .. "x" .. intHeight, intWidth, intHeight)
		render.UpdateScreenEffectTexture()
		local texScreen = render.GetScreenEffectTexture()
		render.PushRenderTarget(rtSmall)
		render.DrawTextureToScreenRect(texScreen, 0, 0, intScreenW, intScreenH)
		local strData = render.Capture({format = "jpeg", quality = DW.Quality, x = 0, y = 0, w = intWidth, h = intHeight})
		render.PopRenderTarget()
		return strData, texScreen
	end

	function GM:DrawOverlay()
		if not Watch or (not Watch.SnapNow and RealTime() < Watch.NextFrame) then return end
		local Status = self.GetCinematicStatus and self:GetCinematicStatus()
		if Status and Status.Recording then return end
		Watch.SnapNow = nil
		Watch.NextFrame = RealTime() + Watch.Interval
		local strData, texScreen = CaptureFrame()
		if not strData then return end
		if not Watch.SizeLogged then
			Watch.SizeLogged = true
			AddLog(string.format("screen %dx%d, screen buffer %dx%d", ScrW(), ScrH(), texScreen:Width(), texScreen:Height()))
		end
		Watch.Frame = Watch.Frame + 1
		local strFile = string.format("frame_%02d.jpg", (Watch.Frame - 1) % DW.Frames + 1)
		file.Write(DW.Folder .. "/" .. strFile, strData)
		AddLog(string.format("%s  %s%s", strFile, Stamp(), CinematicText()))
	end

	local function RunInboxLine(strLine)
		local strEvery = string.match(strLine, "^every%s+([%d%.]+)$")
		local strMaterial = string.match(strLine, "^material%s+(%S+)$")
		if strLine == "snap" then
			Watch.SnapNow = true
		elseif strMaterial then
			AddLog(string.format("%s  material %s: file %s, %s", Stamp(), strMaterial, file.Exists("materials/" .. strMaterial .. ".vmt", "GAME") and "found" or "missing", Material(strMaterial):IsError() and "error material" or "loads"))
		elseif strEvery then
			Watch.Interval = math.max(tonumber(strEvery) or DW.Interval, DW.MinInterval)
			Watch.NextFrame = 0
		else
			LocalPlayer():ConCommand(strLine)
		end
		AddLog(Stamp() .. "  ran: " .. strLine)
	end

	hook.Add("Think", "UD_DevWatchInbox", function()
		if not Watch or RealTime() < Watch.NextInbox then return end
		Watch.NextInbox = RealTime() + DW.InboxCheck
		local strPath = DW.Folder .. "/inbox.txt"
		if not file.Exists(strPath, "DATA") then return end
		local strText = file.Read(strPath, "DATA") or ""
		file.Delete(strPath)
		for strLine in string.gmatch(strText, "[^\r\n]+") do
			strLine = string.Trim(strLine)
			if strLine ~= "" then RunInboxLine(strLine) end
		end
	end)

	concommand.Add("UD_Dev_Watch", function(ply, strCommand, tblArgs)
		if not game.SinglePlayer() and not LocalPlayer():IsSuperAdmin() then
			print("[Watch] Only in single player or for superadmins.")
			return
		end
		local strArg = string.lower(tblArgs[1] or "")
		if Watch and (strArg == "" or strArg == "off") then
			Watch = nil
			UD_DevWatchKeep.Live = nil
			SetWatching(false)
			print("[Watch] Off.")
			return
		end
		if strArg == "off" then return end
		file.CreateDir(DW.Folder)
		for _, strFile in ipairs(file.Find(DW.Folder .. "/*", "DATA")) do file.Delete(DW.Folder .. "/" .. strFile) end
		Watch = {Start = RealTime(), Interval = math.max(tonumber(strArg) or DW.Interval, DW.MinInterval), NextFrame = 0, NextInbox = 0, Frame = 0, Log = {}}
		UD_DevWatchKeep.Live = Watch
		SetWatching(true)
		print(string.format("[Watch] On. A picture every %.2g s and the NPC state every second go to garrysmod/data/%s/. Lines written to inbox.txt there run as console commands. UD_Dev_Watch again turns it off.", Watch.Interval, DW.Folder))
	end)
end
