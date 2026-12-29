local Player = FindMetaTable("Player")

GM.Fishing = {
	Lake = "Bremer Mere",
	Reach = 420,
	MoveTolerance = 40,
	MinWait = 7,
	MaxWait = 16,
	WaitFloor = 2.5,
	StrikeWindow = 1.5,
	StrikeGrace = 0.2,
	BaseLand = 32,
	LandCap = 90,
	LuckPerLand = 10,
	LuckLandMax = 10,
	GearChance = 1,
	GearLuckDivisor = 100,
	RodChance = 0.3,
	RodTier = 6,
	RodItem = "fishing_pole_drowned",
	OneRingItem = "legendary_one_ring",
	OneRingTier = 15,
	OneRingChance = 0.1,
	StrongboxChance = 2,
	StrongboxItem = "fish_strongbox",
	StrongboxGemChance = 25,
	StrongboxCoinShare = 0.05,
	JunkChance = 12,
	JunkPerTier = 0.5,
	JunkMin = 5,
	Junk = {"fish_junk_boot", "fish_junk_driftwood"},
	ActorPole = "fishing_pole_willow",
	ActorBite = 3,
	ActorReel = 1.6,
	ActorMinCast = 210,
	ActorCastStep = 30,
	ExpBase = 14,
	ExpPerTier = 8,
	ExpJunk = 4,
	ExpTreasure = 15,
	ExpEscaped = 2,
	Fish = {
		{Key = "mudperch", PrintName = "Mud Perch", Level = 1, Tint = Color(150, 140, 95, 255), Desc = "A bony little perch from the shallows of Bremer Mere. Better fried than raw."},
		{Key = "reedbream", PrintName = "Reed Bream", Level = 15, Tint = Color(205, 205, 190, 255), Desc = "Flat and silver. It feeds among the reeds at the edge of the Mere."},
		{Key = "meretrout", PrintName = "Mere Trout", Level = 35, Tint = Color(175, 150, 120, 255), Desc = "A speckled trout from the cold middle of the Mere."},
		{Key = "moonfin", PrintName = "Pale Moonfin", Level = 45, Night = true, Weight = 1.5, Tint = Color(190, 215, 255, 255), Desc = "It only rises after dark. The scales glow faintly, like a candle behind horn."},
		{Key = "greenpike", PrintName = "Greenback Pike", Level = 55, Scale = 1.4, Tint = Color(110, 140, 80, 255), Desc = "A long, mean pike with too many teeth. Hold it by the gills."},
		{Key = "bremercarp", PrintName = "Bremer Carp", Level = 75, Scale = 1.3, Tint = Color(220, 170, 70, 255), Desc = "Fat and golden. The old monks of Bremergard kept carp in their ponds for fast days."},
		{Key = "silverchar", PrintName = "Silver Char", Level = 95, Scale = 1.2, Tint = Color(230, 235, 245, 255), Desc = "A deep-water char, bright as a new coin."},
		{Key = "miresturgeon", PrintName = "Mire Sturgeon", Level = 115, Scale = 1.8, Tint = Color(105, 100, 90, 255), Desc = "Armoured like a knight and nearly as old. It sleeps on the bottom of the Mere."},
		{Key = "walleel", PrintName = "Wallshadow Eel", Level = 135, Scale = 1.5, Tint = Color(45, 45, 55, 255), Desc = "Black and cold. Fishermen say the eels come from under the old wall, and that you should not eat one alone."},
	},
}

function GM:GetFishingPole(ply)
	local tblPole = ItemTable(ply:GetSlot("slot_tool") or "")
	if tblPole and tblPole.LandBonus then return tblPole end
end

function GM:FishingWaterTrace(ply)
	local Config = self.Fishing
	local vecStart = ply:EyePos()
	if bit.band(util.PointContents(vecStart), CONTENTS_WATER) ~= 0 then return end
	local vecEnd = vecStart + ply:GetAimVector() * Config.Reach
	local trWater = util.TraceLine({start = vecStart, endpos = vecEnd, mask = MASK_WATER, filter = ply})
	if not trWater.Hit or trWater.StartSolid then return end
	local trSolid = util.TraceLine({start = vecStart, endpos = vecEnd, mask = MASK_SOLID, filter = ply})
	if trSolid.Hit and trSolid.Fraction < trWater.Fraction then return end
	return trWater.HitPos
end

if SERVER then
	util.AddNetworkString("UD_FishingLine")

	local function SendLine(ply, intStage, vecWater)
		net.Start("UD_FishingLine")
		net.WriteEntity(ply)
		net.WriteUInt(intStage, 2)
		net.WriteVector(vecWater or vector_origin)
		net.Broadcast()
	end

	function GM:FishingWaterAhead(ent)
		local Config = self.Fishing
		local vecEye = ent:EyePos()
		local vecForward = Angle(0, ent:GetAngles().y, 0):Forward()
		for flDist = Config.ActorMinCast, Config.Reach, Config.ActorCastStep do
			local vecAbove = vecEye + vecForward * flDist
			local vecBelow = vecAbove - Vector(0, 0, Config.Reach)
			local trWater = util.TraceLine({start = vecAbove, endpos = vecBelow, mask = MASK_WATER, filter = ent})
			if trWater.Hit and not trWater.StartSolid then
				local trGround = util.TraceLine({start = vecAbove, endpos = vecBelow, mask = MASK_SOLID, filter = ent})
				local boolDry = trGround.Hit and trGround.HitPos.z > trWater.HitPos.z
				local trView = util.TraceLine({start = vecEye, endpos = trWater.HitPos + Vector(0, 0, 2), mask = MASK_SOLID, filter = ent})
				if not boolDry and not trView.Hit then return trWater.HitPos end
			end
		end
	end

	function GM:ActorFish(ent)
		local vecWater = self:FishingWaterAhead(ent)
		if not vecWater then return false end
		local Config = self.Fishing
		ent:EmitSound("weapons/iceaxe/iceaxe_swing1.wav", 60, 80)
		timer.Simple(0.35, function()
			if IsValid(ent) then sound.Play("ambient/water/water_splash" .. math.random(1, 2) .. ".wav", vecWater, 65, 130) end
		end)
		SendLine(ent, 1, vecWater)
		timer.Simple(Config.ActorBite, function()
			if not IsValid(ent) then return end
			ent:EmitSound("physics/wood/wood_strain" .. math.random(2, 4) .. ".wav", 65, math.random(115, 135))
			sound.Play("ambient/water/water_splash" .. math.random(2, 3) .. ".wav", vecWater, 70, math.random(120, 140))
			SendLine(ent, 2, vecWater)
		end)
		timer.Simple(Config.ActorBite + Config.ActorReel, function()
			if not IsValid(ent) then return end
			sound.Play("ambient/water/water_splash1.wav", vecWater, 70, 100)
			ent:EmitSound("physics/flesh/flesh_squishy_impact_hard" .. math.random(1, 2) .. ".wav", 65, 120)
			SendLine(ent, 0)
		end)
		return true
	end

	function GM:GetFishingLandChance(ply)
		local Config = self.Fishing
		local tblPole = self:GetFishingPole(ply)
		local flChance = Config.BaseLand + (tblPole and tblPole.LandBonus or 0)
		flChance = ply:CallSkillHook("fishing_land_mod", flChance) or flChance
		flChance = flChance + math.min(math.max(ply:GetStat("stat_luck") or 0, 0) / Config.LuckPerLand, Config.LuckLandMax)
		return math.Clamp(flChance, 0, Config.LandCap)
	end

	function GM:GetFishExp(ply, Fish)
		local Config = self.Fishing
		local intTier = math.max(ply:GetMasterLevel("master_fishing"), 1)
		return math.max(math.Round((Config.ExpBase + Config.ExpPerTier * Fish.Tier) * Fish.Tier / intTier), 1)
	end

	function GM:PickFish(ply)
		local intTier = ply:GetMasterLevel("master_fishing")
		local boolNight = self.IsNight and self:IsNight()
		local tblPool, flTotal, intRank = {}, 0, 0
		for _, Fish in ipairs(self.Fishing.Fish) do
			if (Fish.Tier or 1) <= intTier and (not Fish.Night or boolNight) then
				intRank = intRank + 1
				local flWeight = intRank ^ 2 * (Fish.Weight or 1)
				table.insert(tblPool, {Fish = Fish, Weight = flWeight})
				flTotal = flTotal + flWeight
			end
		end
		local flRoll = math.Rand(0, flTotal)
		for _, Entry in ipairs(tblPool) do
			flRoll = flRoll - Entry.Weight
			if flRoll <= 0 then return Entry.Fish end
		end
		return tblPool[#tblPool] and tblPool[#tblPool].Fish
	end

	local function OwnsItem(ply, strItem)
		if ply:HasItem(strItem) or ply:HasBankItem(strItem) then return true end
		for _, strWorn in pairs(ply.Data and ply.Data.Paperdoll or {}) do
			if strWorn == strItem then return true end
		end
		return false
	end

	local function GiveCatch(ply, strItem)
		local tblItem = ItemTable(strItem)
		if not tblItem then return end
		if not ply:AddItem(strItem, 1) then
			local entLoot = CreateWorldItem(strItem, 1, ply:GetPos() + Vector(0, 0, 20))
			if IsValid(entLoot) then entLoot:SetOwner(ply) end
			ply:ChatPrint("Your pack is full. The " .. tblItem.PrintName .. " lands at your feet.")
		end
		ply:CreateIndicator("+1_" .. string.gsub(tblItem.PrintName, " ", "_"), ply:GetPos() + Vector(0, 0, 50), "green")
	end

	function GM:LandCatch(ply, vecWater)
		local Config = self.Fishing
		local intTier = ply:GetMasterLevel("master_fishing")
		local flLuckMult = 1 + math.min(math.max(ply:GetStat("stat_luck") or 0, 0), 100) / Config.GearLuckDivisor
		sound.Play("ambient/water/water_splash3.wav", vecWater, 70, 100)

		local tblRing = ItemTable(Config.OneRingItem)
		if tblRing and intTier >= Config.OneRingTier and not OwnsItem(ply, Config.OneRingItem) and math.Rand(0, 100) < Config.OneRingChance * flLuckMult then
			GiveCatch(ply, Config.OneRingItem)
			self:Announce(ply:Nick() .. " cut open a fish from " .. Config.Lake .. " and found " .. tblRing.PrintName .. " inside!", self.Rarities.legendary.Color)
			ply:ChatPrint("A plain gold ring, warm as if it had just left someone's finger. You feel watched.")
			ply:EmitSound("ambient/levels/citadel/strange_talk3.wav", 60, 90)
			ply:AddMaster("master_fishing", Config.ExpTreasure, true)
			return
		end

		local tblRod = ItemTable(Config.RodItem)
		if tblRod and intTier >= Config.RodTier and math.Rand(0, 100) < Config.RodChance * flLuckMult then
			GiveCatch(ply, Config.RodItem)
			self:Announce(ply:Nick() .. " pulled the " .. tblRod.PrintName .. " out of " .. Config.Lake .. "!", self.Rarities.legendary.Color)
			ply:AddMaster("master_fishing", Config.ExpTreasure, true)
			return
		end

		if math.Rand(0, 100) < Config.GearChance * flLuckMult then
			local strItem, strRarity = self:RollEliteLoot(ply:GetLevel(), {})
			local tblItem = strItem and ItemTable(strItem)
			if tblItem then
				GiveCatch(ply, strItem)
				local tblRarity = self.Rarities[strRarity] or self.Rarities.uncommon
				if self:GetRarityRank(strRarity) >= self:GetRarityRank(self.RarityTuning.AnnounceFrom) then
					self:Announce(ply:Nick() .. " fished " .. tblItem.PrintName .. " (" .. tblRarity.PrintName .. ") out of " .. Config.Lake .. "!", tblRarity.Color)
				else
					self:Announce("Something heavy on the line: " .. tblItem.PrintName .. "!", tblRarity.Color, nil, ply)
				end
				ply:AddMaster("master_fishing", Config.ExpTreasure, true)
				return
			end
		end

		if math.Rand(0, 100) < Config.StrongboxChance * flLuckMult then
			GiveCatch(ply, Config.StrongboxItem)
			ply:EmitSound("physics/metal/metal_box_impact_soft2.wav")
			ply:ChatPrint("You haul up a Sunken Strongbox, crusted with mud. Use it to break it open.")
			ply:AddMaster("master_fishing", Config.ExpTreasure, true)
			return
		end

		if math.Rand(0, 100) < math.max(Config.JunkChance - Config.JunkPerTier * intTier, Config.JunkMin) then
			GiveCatch(ply, Config.Junk[math.random(#Config.Junk)])
			ply:EmitSound("physics/wood/wood_box_impact_soft1.wav")
			ply:AddMaster("master_fishing", Config.ExpJunk, true)
			return
		end

		local Fish = self:PickFish(ply)
		if not Fish then return end
		GiveCatch(ply, Fish.Item)
		ply:EmitSound("physics/flesh/flesh_squishy_impact_hard" .. math.random(1, 2) .. ".wav", 65, 120)
		ply:AddMaster("master_fishing", self:GetFishExp(ply, Fish), true)
	end

	function Player:StopFishing(strMessage)
		if not self.UD_Fishing then return end
		self.UD_Fishing = nil
		self.UD_NextCast = CurTime() + 0.75
		if strMessage then self:CreateNotification(strMessage) end
		SendLine(self, 0)
	end

	function Player:TryCastLine()
		if self.UD_Fishing or self.UD_Mining or self.UD_Resting or not self:Alive() or self:InVehicle() then return false end
		if (self.UD_NextCast or 0) > CurTime() or self:WaterLevel() >= 2 then return false end
		local vecWater = GAMEMODE:FishingWaterTrace(self)
		if not vecWater then return false end
		local Config = GAMEMODE.Fishing
		if not self:HasRoomFor({[Config.Fish[1].Item] = 1}) then
			self:ChatPrint("You are carrying too much to fish.")
			return false
		end
		local tblPole = GAMEMODE:GetFishingPole(self)
		local flWait = math.Rand(Config.MinWait, Config.MaxWait) * (1 - (tblPole and tblPole.BiteSpeed or 0))
		flWait = math.max(self:CallSkillHook("fishing_bite_mod", flWait) or flWait, Config.WaitFloor)
		self.UD_Fishing = {
			Stage = 1,
			Water = vecWater,
			Origin = self:GetPos(),
			BiteAt = CurTime() + flWait,
			Pole = self:GetSlot("slot_tool"),
			Weapon = self:GetSlot("slot_primaryweapon"),
		}
		self.UD_NextCast = CurTime() + 1
		self:EmitSound("weapons/iceaxe/iceaxe_swing1.wav", 60, 80)
		timer.Simple(0.35, function()
			if IsValid(self) and self.UD_Fishing then sound.Play("ambient/water/water_splash" .. math.random(1, 2) .. ".wav", vecWater, 65, 130) end
		end)
		SendLine(self, 1, vecWater)
		return true
	end

	function Player:FishingUse()
		local Fishing = self.UD_Fishing
		if not Fishing then return end
		if Fishing.Stage ~= 2 then
			self:StopFishing("You reel in your line.")
			return
		end
		local vecWater = Fishing.Water
		self:StopFishing()
		if math.Rand(0, 100) > GAMEMODE:GetFishingLandChance(self) then
			sound.Play("ambient/water/water_splash1.wav", vecWater, 70, 80)
			self:CreateNotification("It got away!")
			self:AddMaster("master_fishing", GAMEMODE.Fishing.ExpEscaped, true)
			return
		end
		GAMEMODE:LandCatch(self, vecWater)
	end

	timer.Create("UD_Fishing", 0.1, 0, function()
		local Config = GAMEMODE and GAMEMODE.Fishing
		if not Config then return end
		local flNow = CurTime()
		for _, ply in ipairs(player.GetAll()) do
			local Fishing = ply.UD_Fishing
			if Fishing then
				if not ply:Alive() or ply:InVehicle() then
					ply:StopFishing()
				elseif ply:GetPos():DistToSqr(Fishing.Origin) > Config.MoveTolerance ^ 2 then
					ply:StopFishing("You moved and your line went slack.")
				elseif ply:GetSlot("slot_tool") ~= Fishing.Pole or ply:GetSlot("slot_primaryweapon") ~= Fishing.Weapon then
					ply:StopFishing("You put your line away.")
				elseif Fishing.Stage == 1 and flNow >= Fishing.BiteAt then
					Fishing.Stage = 2
					Fishing.StrikeUntil = flNow + Config.StrikeWindow + Config.StrikeGrace
					ply:EmitSound("physics/wood/wood_strain" .. math.random(2, 4) .. ".wav", 65, math.random(115, 135))
					sound.Play("ambient/water/water_splash" .. math.random(2, 3) .. ".wav", Fishing.Water, 70, math.random(120, 140))
					SendLine(ply, 2, Fishing.Water)
				elseif Fishing.Stage == 2 and flNow > Fishing.StrikeUntil then
					ply:StopFishing("Too slow. The fish stole your bait.")
				end
			end
		end
	end)

	hook.Add("PostEntityTakeDamage", "UD_FishingDamage", function(entVictim, dmgInfo, boolTook)
		if boolTook and IsValid(entVictim) and entVictim:IsPlayer() and entVictim.UD_Fishing and dmgInfo:GetDamage() > 0 then
			entVictim:StopFishing("You were hit and dropped your line.")
		end
	end)

	concommand.Add("UD_Dev_FishingKit", function(ply, command, args)
		if not IsValid(ply) or not (ply:IsAdmin() or game.SinglePlayer()) then return end
		local Config = GAMEMODE.Fishing
		local intTier = tonumber(args[1])
		if intTier then
			intTier = math.Clamp(math.floor(intTier), 1, GAMEMODE.Combat.MaxTradeTier)
			ply:SetMaster("master_fishing", toMasterExp(intTier))
			ply:SetMaster("master_cooking", toMasterExp(intTier))
		end
		for _, strPole in ipairs({"fishing_pole_hazel", "fishing_pole_willow", "fishing_pole_ash", "fishing_pole_yew", Config.RodItem}) do
			if not ply:HasItem(strPole) then ply:AddItem(strPole, 1) end
		end
		for _, Fish in ipairs(Config.Fish) do ply:AddItem(Fish.Item, 3) end
		for _, strJunk in ipairs(Config.Junk) do ply:AddItem(strJunk, 2) end
		ply:GiveItems({[Config.StrongboxItem] = 1, cookcard_fisherstew = 1, cookcard_merefeast = 1, food_ryebread = 4, food_ale = 2, food_porridge = 2, food_wine = 2})
		ply:ChatPrint("[Gravenmark] Fishing kit given" .. (intTier and (", Fishing and Cooking set to tier " .. intTier) or "") .. ".")
	end)
else
	GM.FishingLines = {}

	local RodModel = "models/props_c17/oildrum001.mdl"
	local RodScale = Vector(0.035, 0.035, 1.6)
	local RodLength = 72
	local BobberModel = "models/hunter/misc/sphere025x025.mdl"
	local LineColor = Color(225, 225, 225, 200)
	local ColorShadow = Color(0, 0, 0, 255)
	local ColorHint = Color(150, 200, 255, 255)
	local ColorDim = Color(180, 180, 180, 255)
	local ColorStrike = Color(255, 215, 90, 255)

	local function ClearLine(Line)
		if IsValid(Line.Rod) then Line.Rod:Remove() end
		if IsValid(Line.Bobber) then Line.Bobber:Remove() end
		for _, entHidden in ipairs(Line.Hidden or {}) do
			if IsValid(entHidden) then entHidden:SetNoDraw(false) end
		end
	end

	net.Receive("UD_FishingLine", function()
		local ply = net.ReadEntity()
		local intStage = net.ReadUInt(2)
		local vecWater = net.ReadVector()
		if not IsValid(ply) then return end
		local Line = GAMEMODE.FishingLines[ply]
		if intStage == 0 then
			if Line then
				ClearLine(Line)
				if ply:IsPlayer() then ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_PLACE, true) end
			end
			GAMEMODE.FishingLines[ply] = nil
			return
		end
		if not Line then
			Line = {Start = CurTime(), Hidden = {}}
			GAMEMODE.FishingLines[ply] = Line
			if ply:IsPlayer() then ply:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_ITEM_THROW, true) end
		end
		Line.Stage = intStage
		Line.Water = vecWater
		if intStage == 2 then
			Line.BiteTime = CurTime()
			if ply == LocalPlayer() then surface.PlaySound("buttons/blip1.wav") end
		end
	end)

	local function HideWeapon(ply, Line)
		local tblEnts = GAMEMODE.PaperDollEnts and GAMEMODE.PaperDollEnts[ply:SteamID64() or ""]
		local entWeapon = tblEnts and tblEnts.slot_primaryweapon
		if not IsValid(entWeapon) then return end
		for _, entPart in ipairs(table.Add({entWeapon}, entWeapon.Children or {})) do
			if IsValid(entPart) and not entPart:GetNoDraw() then
				entPart:SetNoDraw(true)
				table.insert(Line.Hidden, entPart)
			end
		end
	end

	local function HandTransform(ply)
		local intAttachment = ply:LookupAttachment("anim_attachment_RH")
		local tblAttachment = intAttachment and intAttachment > 0 and ply:GetAttachment(intAttachment)
		if tblAttachment then return tblAttachment.Pos end
		return ply:GetPos() + Vector(0, 0, 45)
	end

	local function UpdateLine(ply, Line)
		local boolPlayer = ply:IsPlayer()
		local tblPole = boolPlayer and GAMEMODE:GetFishingPole(ply) or not boolPlayer and ItemTable(GAMEMODE.Fishing.ActorPole)
		local vecHand = HandTransform(ply)
		local angYaw = Angle(0, (boolPlayer and ply:EyeAngles() or ply:GetAngles()).y, 0)
		local vecDir = (angYaw:Forward() * 0.75 + Vector(0, 0, 0.66)):GetNormalized()
		if tblPole then
			if not IsValid(Line.Rod) then
				Line.Rod = ClientsideModel(RodModel, RENDERGROUP_OPAQUE)
				if IsValid(Line.Rod) then
					local matScale = Matrix()
					matScale:Scale(RodScale)
					Line.Rod:EnableMatrix("RenderMultiply", matScale)
					Line.Rod:SetMaterial("models/props_foliage/driftwood_01a")
				end
			end
			if IsValid(Line.Rod) then
				local vecBase = vecHand - vecDir * 10
				local angRod = vecDir:Angle()
				angRod.p = angRod.p + 90
				Line.Rod:SetPos(vecBase)
				Line.Rod:SetAngles(angRod)
				Line.Rod:SetColor(tblPole.RodColor or Color(150, 110, 70, 255))
				Line.Tip = vecBase + vecDir * RodLength
			end
		else
			if IsValid(Line.Rod) then Line.Rod:Remove() end
			Line.Tip = vecHand
		end
		if not IsValid(Line.Bobber) then
			Line.Bobber = ClientsideModel(BobberModel, RENDERGROUP_OPAQUE)
			if IsValid(Line.Bobber) then
				Line.Bobber:SetModelScale(0.3, 0)
				Line.Bobber:SetMaterial("models/debug/debugwhite")
				Line.Bobber:SetColor(Color(200, 40, 30, 255))
			end
		end
		local flTime = CurTime() - Line.Start
		local flBob = Line.Stage == 2 and (-3 + math.sin(CurTime() * 25) * 1.5) or math.sin(flTime * 2.2) * 0.6
		Line.BobberPos = Line.Water + Vector(0, 0, flBob)
		if IsValid(Line.Bobber) then Line.Bobber:SetPos(Line.BobberPos) end
		if boolPlayer then HideWeapon(ply, Line) end
	end

	hook.Add("Think", "UD_FishingLines", function()
		for ply, Line in pairs(GAMEMODE.FishingLines) do
			if not IsValid(ply) or (ply:IsPlayer() and not ply:Alive()) or (not ply:IsPlayer() and ply:Health() <= 0) then
				ClearLine(Line)
				GAMEMODE.FishingLines[ply] = nil
			elseif not ply:IsDormant() then
				UpdateLine(ply, Line)
			end
		end
	end)

	hook.Add("PostDrawTranslucentRenderables", "UD_FishingLines", function(boolDepth, boolSkybox)
		if boolSkybox then return end
		render.SetColorMaterial()
		for ply, Line in pairs(GAMEMODE.FishingLines) do
			if IsValid(ply) and not ply:IsDormant() and Line.Tip and Line.BobberPos then
				local flSag = Line.Stage == 2 and 0 or Line.Tip:Distance(Line.BobberPos) * 0.08
				local vecLast = Line.Tip
				for intStep = 1, 10 do
					local flFrac = intStep / 10
					local vecPoint = LerpVector(flFrac, Line.Tip, Line.BobberPos) - Vector(0, 0, flSag * 4 * flFrac * (1 - flFrac))
					render.DrawBeam(vecLast, vecPoint, 0.3, 0, 1, LineColor)
					vecLast = vecPoint
				end
			end
		end
	end)

	local NextHintTrace, HintWater = 0, nil

	hook.Add("HUDPaint", "UD_FishingHUD", function()
		local ply = LocalPlayer()
		if not IsValid(ply) then return end
		local intX, intY = ScrW() / 2, ScrH() * 0.62
		local Line = GAMEMODE.FishingLines[ply]
		if Line then
			if Line.Stage == 2 then
				local flLeft = math.Clamp(1 - (CurTime() - (Line.BiteTime or CurTime())) / GAMEMODE.Fishing.StrikeWindow, 0, 1)
				local intAlpha = 180 + math.sin(CurTime() * 20) * 75
				draw.SimpleTextOutlined("Strike! Press E", "Trebuchet22", intX, intY, Color(ColorStrike.r, ColorStrike.g, ColorStrike.b, intAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorShadow)
				draw.RoundedBox(2, intX - 60, intY + 16, 120, 6, Color(0, 0, 0, 180))
				draw.RoundedBox(2, intX - 60, intY + 16, 120 * flLeft, 6, ColorStrike)
			else
				draw.SimpleTextOutlined("Waiting for a bite...", "UiBold", intX, intY, ColorHint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorShadow)
				draw.SimpleTextOutlined("Press E to reel in", "UiBold", intX, intY + 14, ColorDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorShadow)
			end
			return
		end
		if not ply:Alive() or ply:GetVelocity():Length2D() > 60 then
			HintWater = nil
			return
		end
		if CurTime() >= NextHintTrace then
			NextHintTrace = CurTime() + 0.25
			local entLook = ply:GetEyeTrace().Entity
			HintWater = not (IsValid(entLook) and not entLook:IsWorld()) and GAMEMODE:FishingWaterTrace(ply) or nil
		end
		if not HintWater then return end
		local Screen = HintWater:ToScreen()
		if not Screen.visible then return end
		local tblPole = GAMEMODE:GetFishingPole(ply)
		draw.SimpleTextOutlined("Press E to fish", "UiBold", Screen.x, Screen.y - 12, ColorHint, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorShadow)
		draw.SimpleTextOutlined(tblPole and tblPole.PrintName or "Hand line (equip a fishing pole for better catches)", "UiBold", Screen.x, Screen.y + 2, ColorDim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, ColorShadow)
	end)
end
