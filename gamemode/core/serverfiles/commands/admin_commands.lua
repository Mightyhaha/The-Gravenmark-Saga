function GM:ChangeMapTimed(NewMap, MapChangeDelay)
	MapChangeDelay = MapChangeDelay or 10
	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) then
			ply:CreateNotification("Saving Accounts")
			ply:SaveGameNow()
		end
	end
	for _, ply in ipairs(player.GetAll()) do
		if IsValid(ply) then
			ply:CreateNotification("Server changing map to " .. NewMap .. " in " .. MapChangeDelay .. " seconds")
			for i = 1, MapChangeDelay do
				timer.Simple(i, function()
					if IsValid(ply) then ply:CreateNotification(tostring(MapChangeDelay - (i - 1)) .. " ...") end
				end)
			end
		end
	end
	timer.Simple(MapChangeDelay, function()
		for _, ply in ipairs(player.GetAll()) do ply:SaveGameNow() end
		GAMEMODE.StopSaving = true
		RunConsoleCommand("changelevel", NewMap)
	end)
end
concommand.Add("UD_Admin_ChangeMap", function(ply, command, args)
	if IsValid(ply) and not ply:IsAdmin() then return end
	local NewMap = args[1]
	if not NewMap or not string.match(NewMap, "^[%w_%-]+$") or not file.Exists("maps/" .. NewMap .. ".bsp", "GAME") then return end
	GAMEMODE:ChangeMapTimed(NewMap, math.Clamp(math.floor(tonumber(args[2]) or 10), 1, 120))
end)

function GM:AdminBackup()
	for _, ply in ipairs(player.GetAll()) do
		if ply.Loaded then
			ply:SaveGameNow("backups")
			ply:ChatPrint("Admin has saved a backup of player data")
		end
	end
end

concommand.Add("UD_Admin_SaveBackup", function(ply, command, args)
	if not IsValid(ply) or ply:IsAdmin() then
		GAMEMODE:AdminBackup()
	end
end)
