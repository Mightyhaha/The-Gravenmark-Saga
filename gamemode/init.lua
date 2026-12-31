AddCSLuaFile("shared.lua")
AddCSLuaFile("core/sh_resource.lua")
AddCSLuaFile("cl_init.lua")
include("shared.lua")
include("core/sharedfiles/database/items/sh_items_base.lua")
include("core/sh_resource.lua")

-- Add network strings
local NWStrings = {
	"UD_UpdateItem",
	"UD_UpdateBankItem",
	"UD_UpdateMasters",
	"UD_UpdateAuctions",
	"UD_UpdateLibrary",
	"UD_UpdatePaperDoll",
	"UD_UpdateSpawnPoint",
	"UD_RemoveSpawnPoint",
	"UD_UpdateWorldProp",
	"UD_RemoveWorldProp",
	"UD_UpdatePlayerSpawn",
	"UD_RemovePlayerSpawn",
	"UD_UpdateOreVein",
	"UD_RemoveOreVein",
	"UD_UpdatePatrolRoute",
	"UD_RemovePatrolRoute",
	"UD_UpdateCurrentBook",
	"UD_UpdateTradeItem",
	"UD_UpdateQuest",
	"UD_UpdateInvites",
	"UD_UpdateSquadTable",
	"UD_UpdateSkills",
	"UD_UpdateStats",
	"UD_FullyLoaded"
}

for _,v in ipairs(NWStrings) do
	util.AddNetworkString(v)
end

file.CreateDir(GM.DataFolder .. "/Maps")
file.CreateDir(GM.DataFolder .. "/backups")
file.CreateDir(GM.DataFolder .. "/previous")

function GM:PlayerInitialSpawn(ply)
	if not ply:IsBot() then return end
	timer.Simple(3, function()
		if IsValid(ply) then ply:LoadGame() end
	end)
end

net.Receive("UD_FullyLoaded", function(len, ply)
	if not IsValid(ply) or ply.UD_LoadRequested then return end
	ply.UD_LoadRequested = true
	ply:LoadGame()
end)

-- TODO: likely not needed, shouldn't be called with playerclass?
-- honestly, most of the data should be moved to a playerclass
function GM:PlayerSpawn(ply)
	hook.Run("PlayerLoadout", ply)
	ply:SetModel(ply.Data and ply.Data.Model or "models/player/Group01/male_02.mdl")

	-- Stops status effects continuing after respawn
	ply:ClearStatusEffects()

	local Spawn = self:PickPlayerSpawn()
	if Spawn then
		ply:SetPos(Spawn.Position + Vector(0, 0, 4))
		ply:SetEyeAngles(Angle(0, Spawn.Angle.y, 0))
	end
end

function GM:PlayerLoadout(ply)
	if not ply.Data or not ply.Data.Paperdoll then return end

	local PrimaryWeapon = ply.Data.Paperdoll["slot_primaryweapon"]
	if not PrimaryWeapon then return end

	local ItemTable = self.DataBase.Items[PrimaryWeapon]
	if not ItemTable then return end

	local primary = ply:Give("weapon_primaryweapon")
	if IsValid(primary) then
		primary:SetWeapon(ItemTable)
	else
		print("Failed to create 'weapon_primaryweapon' for " .. ply:Nick())
	end

	return true
end

local UseDistance = 85^2
local ignoreClasses = {
	weapon_primaryweapon = true
}

GM.SearchableProps = {
	{Model = "models/props/cs_militia/footlocker01_closed.mdl", OpenModel = "models/props/cs_militia/footlocker01_open.mdl"},
	{Model = "models/props/furnitures/humans/chests/poor_chest_01.mdl"},
	{Model = "models/props/furnitures/humans/chests/big_chest_metal01_dirty.mdl"},
	{Model = "models/props/furnitures/humans/chests/big_chest_metal_cov01.mdl"},
}
GM.SearchLoot = {"money", "wood", "item_canspoilingmeat", "item_orange"}

local function HasQuestBusiness(ply, entNPC)
	if not ply.Data then return true end
	local strNPC = entNPC:GetNWString("npc")
	for _, strQuest in ipairs(istable(entNPC.Quest) and entNPC.Quest or {}) do
		local tblInfo = ply:GetQuest(strQuest)
		if ply:CanAcceptQuest(strQuest) or (tblInfo and not tblInfo.Done) then return true end
	end
	for strQuest, tblInfo in pairs(ply.Data.Quests or {}) do
		local tblQuest = QuestTable(strQuest)
		if tblQuest and tblQuest.TurnInNPC == strNPC and not tblInfo.Done then return true end
	end
	return false
end

function GM:UseKeyPressed(ply)
	if ply.UD_Fishing then
		ply:FishingUse()
		return
	end

	local trace = ply:GetEyeTrace()

	if IsValid(trace.Entity) and trace.Entity:GetPos():DistToSqr(ply:GetPos()) <= 150 ^ 2 then
		for _, Searchable in ipairs(self.SearchableProps) do
			ply:SearchWorldProp(trace.Entity, Searchable.Model, self.SearchLoot, 1, Searchable.OpenModel)
		end
	end

	if IsValid(trace.Entity) and trace.Entity.UD_OreVeinKey then
		ply:MineVein(trace.Entity)
		return
	end

	local entStation = trace.Entity
	if IsValid(entStation) then
		local strStation = self:GetStationOf(entStation:GetModel(), entStation)
		if strStation and entStation:GetPos():DistToSqr(ply:GetPos()) <= UseDistance then
			ply:ConCommand("UD_OpenCraftMenu " .. strStation)
			return
		end
	end

	local UseTarget
	local dist = math.huge

	-- TODO: would be better using the dot product, but I'm not changing behavior for now, just cleanup
	for _, ent in ipairs(ents.FindInSphere(trace.HitPos, 20)) do
		local pos = ent:GetPos()

		if (ent.Item or ent.Shop or ent.Quest or ent.Bank or ent.Auction or ent.Appearance or ent.Travel) and not ignoreClasses[ent:GetClass()] and pos:DistToSqr(ply:GetPos()) <= UseDistance and (not ent:IsNPC() or GAMEMODE:IsNPCInPhase(ply, ent:GetNWString("npc"))) then
			local testDist = pos:DistToSqr(trace.HitPos)

			if pos:DistToSqr(trace.HitPos) < dist then
				UseTarget = ent
				dist = pos:DistToSqr(trace.HitPos)
			end
		end
	end

	if not UseTarget or not UseTarget:IsValid() then
		ply:TryCastLine()
		return
	end
	ply.UseTarget = UseTarget

	-- TODO: this is pretty awful, should be done with net messages
	if UseTarget.Item then
		local owner = UseTarget:GetOwner()

		if owner == ply or not IsValid(owner) or ply:IsInSquad(owner) then
			local intWanted = UseTarget.Amount or 1
			local intTaken = ply:AddItem(UseTarget.Item, intWanted)
			if not intTaken then
				ply:CreateNotification("You are carrying too much")
			elseif intTaken < intWanted then
				UseTarget.Amount = intWanted - intTaken
				UseTarget:SetNWInt("Amount", UseTarget.Amount)
				ply:CreateNotification("You can only carry " .. intTaken .. " of them")
			else
				if IsValid(UseTarget:GetParent()) then
					UseTarget:GetParent():Remove()
				end

				UseTarget:Remove()
			end
		end
	elseif UseTarget.Quest and (not UseTarget.Shop or HasQuestBusiness(ply, UseTarget)) then
		GAMEMODE:PlayNPCVoice(UseTarget, "greeting", ply)
		ply:ConCommand("UD_OpenQuestMenu " .. UseTarget:GetNWString("npc"))
	elseif UseTarget.Shop then
		GAMEMODE:PlayNPCVoice(UseTarget, "greeting", ply)
		ply:ConCommand("UD_OpenShopMenu " .. UseTarget.Shop)
	elseif UseTarget.Bank then
		ply:ConCommand("UD_OpenBankMenu " .. UseTarget:EntIndex())
	elseif UseTarget.Auction then
		ply:ConCommand("UD_OpenAuctionMenu")
	elseif UseTarget.Appearance then
		ply:ConCommand("UD_OpenAppearanceMenu")
	end
end

function GM:KeyPress(ply, key)
	if key == IN_USE then
		self:UseKeyPressed(ply, key)
	end
end

function GM:PlayerUse(ply, ent)
	return true
end

function GM:ShowHelp(ply)
	ply:ConCommand("UD_OpenHelp")
end

