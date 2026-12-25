GM.Landmarks = GM.Landmarks or {}

function GM:IsLandmarkNPC(tblNPCTable)
	return tblNPCTable and (tblNPCTable.Quest or tblNPCTable.Shop or tblNPCTable.Bank or tblNPCTable.Auction or tblNPCTable.Appearance) and true or false
end

function GM:GetLandmarkLabel(tblNPCTable)
	local strRole = tblNPCTable.Title or (tblNPCTable.Shop and "Trader") or (tblNPCTable.Bank and "Bank") or (tblNPCTable.Auction and "Auction house") or (tblNPCTable.Appearance and "Barber")
	if strRole then return tblNPCTable.PrintName .. ", " .. strRole end
	return tblNPCTable.PrintName
end

function GM:IsNPCInPhase(ply, strNPC)
	local tblNPC = NPCTable(strNPC)
	if not tblNPC or not (tblNPC.PhaseAfter or tblNPC.PhaseUntil) then return true end
	if not IsValid(ply) or not ply.Data then return not tblNPC.PhaseAfter end
	if tblNPC.PhaseAfter and not ply:HasCompletedQuest(tblNPC.PhaseAfter) then return false end
	if tblNPC.PhaseUntil and ply:HasCompletedQuest(tblNPC.PhaseUntil) then return false end
	return true
end

hook.Add("ShouldCollide", "UD_PhaseCollide", function(entA, entB)
	if entB:IsPlayer() then entA, entB = entB, entA end
	if not entA:IsPlayer() or not entB:IsNPC() then return end
	if not GAMEMODE:IsNPCInPhase(entA, entB:GetNWString("npc")) then return false end
end)

if SERVER then
	util.AddNetworkString("UD_Landmarks")

	function GM:BuildLandmarks()
		local tblLandmarks = {}
		for _, Spawn in ipairs(self.MapEntities.NPCSpawnPoints or {}) do
			if Spawn.Position and self:IsLandmarkNPC(NPCTable(Spawn.NPC)) then
				table.insert(tblLandmarks, {NPC = Spawn.NPC, X = math.Round(Spawn.Position.x), Y = math.Round(Spawn.Position.y), Z = math.Round(Spawn.Position.z)})
			end
		end
		return tblLandmarks
	end

	function GM:SendLandmarks(Target)
		net.Start("UD_Landmarks")
		net.WriteString(util.TableToJSON(self:BuildLandmarks()))
		if Target then net.Send(Target) else net.Broadcast() end
	end

	function GM:QueueLandmarks()
		timer.Create("UD_SendLandmarks", 0.5, 1, function() GAMEMODE:SendLandmarks() end)
	end

	hook.Add("UD_Hook_PlayerLoad", "UD_SendLandmarks", function(ply)
		GAMEMODE:SendLandmarks(ply)
	end)
end

if CLIENT then
	net.Receive("UD_Landmarks", function()
		local tblLandmarks = {}
		for _, Mark in ipairs(util.JSONToTable(net.ReadString() or "") or {}) do
			if Mark.NPC and Mark.X and Mark.Y and Mark.Z then
				table.insert(tblLandmarks, {NPC = Mark.NPC, Position = Vector(Mark.X, Mark.Y, Mark.Z)})
			end
		end
		GAMEMODE.Landmarks = tblLandmarks
	end)
end
