if SERVER then
	function GM:ApplyNPCSkin(entNPC, tblNPCTable)
		local strModel = tblNPCTable.SkinModel
		if istable(strModel) then strModel = strModel[math.random(#strModel)] end
		if not strModel or not IsValid(entNPC) then return end

		if not util.IsValidModel(strModel) then
			print("[Gravenmark] SkinModel for NPC '" .. tostring(tblNPCTable.Name) .. "' is not mounted: " .. strModel)
			return
		end

		entNPC:SetNWString("UD_SkinModel", strModel)
	end

	local function AttachHeldItem(entNPC, strItem)
		local tblItemTable = ItemTable(strItem)
		local tblPart = tblItemTable and istable(tblItemTable.Model) and tblItemTable.Model[1]
		local tblSlotTable = tblItemTable and SlotTable(tblItemTable.Slot)
		if not tblPart or not tblSlotTable or not tblSlotTable.Attachment then return end
		if not util.IsValidModel(tblPart.Model) then
			print("[Gravenmark] Held item '" .. strItem .. "' model is not mounted: " .. tostring(tblPart.Model))
			return
		end
		local intAttachment = entNPC:LookupAttachment(tblSlotTable.Attachment)
		if not tblPart.BoneMerge and (not intAttachment or intAttachment <= 0) then return end

		local entProp = ents.Create("prop_dynamic")
		if not IsValid(entProp) then return end
		entProp:SetModel(tblPart.Model)
		entProp:SetKeyValue("solid", "0")
		entProp:Spawn()

		local flScale = isnumber(tblPart.Scale) and tblPart.Scale or nil
		if isvector(tblPart.Scale) then flScale = math.max(tblPart.Scale.x, tblPart.Scale.y, tblPart.Scale.z) end

		if tblPart.BoneMerge then
			entProp:SetParent(entNPC)
			entProp:AddEffects(EF_BONEMERGE)
		else
			entProp:SetParent(entNPC, intAttachment)
			local angLocal = tblPart.Angle or Angle(0, 0, 0)
			local vecLocal = Vector(tblPart.Position or vector_origin)
			if isvector(tblPart.Scale) then
				vecLocal = Vector(vecLocal.x / tblPart.Scale.x * flScale, vecLocal.y / tblPart.Scale.y * flScale, vecLocal.z / tblPart.Scale.z * flScale)
			end
			vecLocal:Rotate(angLocal)
			entProp:SetLocalPos(vecLocal)
			entProp:SetLocalAngles(angLocal)
		end

		entProp:SetNotSolid(true)
		entProp:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
		entProp:DrawShadow(false)
		if tblPart.Material then entProp:SetMaterial(tblPart.Material) end
		if tblPart.Color then entProp:SetColor(tblPart.Color) end
		if flScale then entProp:SetModelScale(flScale) end
		entNPC:DeleteOnRemove(entProp)
		return entProp
	end

	local function HideNPCWeapons(entNPC)
		local tblCandidates = entNPC:GetChildren()
		table.insert(tblCandidates, entNPC:GetActiveWeapon())
		for _, entChild in ipairs(tblCandidates) do
			if IsValid(entChild) and entChild:IsWeapon() then
				entChild:SetNoDraw(true)
				entNPC.UD_HiddenWeapons = entNPC.UD_HiddenWeapons or {}
				entNPC.UD_HiddenWeapons[entChild] = true
			end
		end
	end

	function GM:ApplyNPCHeldItems(entNPC, tblNPCTable)
		if not istable(tblNPCTable.HeldItems) or not IsValid(entNPC) then return end
		local boolAttached = false
		for _, strItem in ipairs(tblNPCTable.HeldItems) do
			if AttachHeldItem(entNPC, strItem) then boolAttached = true end
		end
		if not boolAttached then return end
		HideNPCWeapons(entNPC)
		timer.Simple(0.5, function()
			if IsValid(entNPC) then HideNPCWeapons(entNPC) end
		end)
	end

	hook.Add("OnNPCKilled", "UD_RemoveHiddenNPCWeapons", function(entNPC)
		local tblWeapons = entNPC.UD_HiddenWeapons
		if not tblWeapons then return end
		timer.Simple(0, function()
			for entWeapon in pairs(tblWeapons) do
				if IsValid(entWeapon) then entWeapon:Remove() end
			end
		end)
	end)

	hook.Add("EntityTakeDamage", "UD_NoNPCMeleeKick", function(entVictim, dmg)
		if not IsValid(entVictim) or not entVictim:IsPlayer() then return end
		local entAttacker = dmg:GetAttacker()
		if not IsValid(entAttacker) or not entAttacker:IsCreature() then return end
		dmg:SetDamageForce(vector_origin)
		entVictim:ViewPunchReset()
	end)

	hook.Add("CreateEntityRagdoll", "UD_SkinnedNPCRagdoll", function(entOwner, entRagdoll)
		if not IsValid(entOwner) then return end
		local strModel = entOwner:GetNWString("UD_SkinModel", "")
		if strModel ~= "" then entRagdoll:SetNWString("UD_SkinModel", strModel) end
	end)
else
	local function BuildBoneMap(entSkin, entParent)
		local tblMap, tblParents = {}, {}
		for i = 0, entSkin:GetBoneCount() - 1 do
			local strBone = entSkin:GetBoneName(i) or ""
			if string.find(strBone, "Finger", 1, true) then
				tblMap[i] = false
			else
				tblMap[i] = entParent:LookupBone(strBone) or false
			end
			tblParents[i] = entSkin:GetBoneParent(i) or -1
		end
		return tblMap, tblParents
	end

	local BoneLocalPasses = 3

	local function CopyParentBones(entSkin, intNumBones)
		local entParent = entSkin.UD_SkinParent
		if not IsValid(entParent) then return end
		local strParentModel = entParent:GetModel()
		if entSkin.UD_BoneMapModel ~= strParentModel then
			entSkin.UD_BoneMap, entSkin.UD_BoneParents = BuildBoneMap(entSkin, entParent)
			entSkin.UD_BoneMapModel = strParentModel
			entSkin.UD_BoneLocal = {}
			entSkin.UD_BoneLocalPasses = 0
		end
		local tblMap, tblParents, tblLocal = entSkin.UD_BoneMap, entSkin.UD_BoneParents, entSkin.UD_BoneLocal

		if entSkin.UD_BoneLocalPasses < BoneLocalPasses then
			entSkin.UD_BoneLocalPasses = entSkin.UD_BoneLocalPasses + 1
			for i = 0, intNumBones - 1 do
				local intOwnParent = tblParents[i]
				if not tblMap[i] and intOwnParent and intOwnParent >= 0 then
					local matOwn, matOwnParent = entSkin:GetBoneMatrix(i), entSkin:GetBoneMatrix(intOwnParent)
					tblLocal[i] = matOwn and matOwnParent and matOwnParent:GetInverseTR() * matOwn or nil
				end
			end
		end

		for i = 0, intNumBones - 1 do
			local intTarget = tblMap[i]
			if intTarget then
				local matNew = entParent:GetBoneMatrix(intTarget)
				if matNew then entSkin:SetBoneMatrix(i, matNew) end
			else
				local matLocal = tblLocal[i]
				local matNewParent = matLocal and entSkin:GetBoneMatrix(tblParents[i])
				if matNewParent then entSkin:SetBoneMatrix(i, matNewParent * matLocal) end
			end
		end
	end

	local FogCullMargin = 256

	local function BeyondFog(ent)
		local _, flFogEnd = render.GetFogDistances()
		if not flFogEnd or flFogEnd <= 0 then return false end
		return ent:GetPos():DistToSqr(EyePos()) > (flFogEnd + FogCullMargin) ^ 2
	end

	local function GetSkinEntity(ent, strModel)
		local entSkin = ent.UD_SkinEntity
		if IsValid(entSkin) and entSkin.UD_SkinModel == strModel then return entSkin end
		if IsValid(entSkin) then entSkin:Remove() end

		entSkin = ClientsideModel(strModel, RENDERGROUP_OPAQUE)
		if not IsValid(entSkin) then return end
		entSkin.UD_SkinModel = strModel
		entSkin.UD_SkinParent = ent
		entSkin:SetPos(ent:GetPos())
		entSkin:SetAngles(ent:GetAngles())
		entSkin:SetParent(ent)
		entSkin:SetNoDraw(true)
		entSkin:AddCallback("BuildBonePositions", CopyParentBones)
		ent.UD_SkinEntity = entSkin
		ent:CallOnRemove("UD_RemoveSkin", function()
			if IsValid(entSkin) then entSkin:Remove() end
		end)
		return entSkin
	end

	local function DrawSkinned(self, intFlags)
		if UD_MiniMapRendering or BeyondFog(self) then return end
		local strModel = self.UD_SkinModelOverride or self:GetNWString("UD_SkinModel", "")
		local entSkin = strModel ~= "" and GetSkinEntity(self, strModel)
		if not entSkin then
			self:DrawModel(intFlags)
			return
		end
		self:SetupBones()
		local Col = self:GetColor()
		render.SetColorModulation(Col.r / 255, Col.g / 255, Col.b / 255)
		entSkin:DrawModel(intFlags)
		render.SetColorModulation(1, 1, 1)
	end

	local HeldScratch = Matrix()
	local HeldZero = Angle(0, 0, 0)

	local function FastHeldElements(self)
		local tblElements = self.WElements
		if not istable(tblElements) or self.ShowWorldModel ~= false then return false end
		local tblFast = {}
		for _, v in pairs(tblElements) do
			if v.type ~= "Model" or (v.rel and v.rel ~= "") or v.surpresslightning or v.hide or not v.pos or not v.angle or not v.size or not v.color then return false end
			if not IsValid(v.modelEnt) then return nil end
			local angLocal = Angle(0, 0, 0)
			angLocal:RotateAroundAxis(angLocal:Up(), v.angle.y)
			angLocal:RotateAroundAxis(angLocal:Right(), v.angle.p)
			angLocal:RotateAroundAxis(angLocal:Forward(), v.angle.r)
			local matLocal = Matrix()
			matLocal:SetAngles(angLocal)
			matLocal:SetTranslation(HeldZero:Forward() * v.pos.x + HeldZero:Right() * v.pos.y + HeldZero:Up() * v.pos.z)
			local entModel = v.modelEnt
			local matScale = Matrix()
			matScale:Scale(v.size)
			entModel:EnableMatrix("RenderMultiply", matScale)
			entModel:SetMaterial(v.material or "")
			if v.skin then entModel:SetSkin(v.skin) end
			for intGroup, intValue in pairs(v.bodygroup or {}) do entModel:SetBodygroup(intGroup, intValue) end
			tblFast[#tblFast + 1] = {Model = entModel, Bone = v.bone or "ValveBiped.Bip01_R_Hand", Local = matLocal, R = v.color.r / 255, G = v.color.g / 255, B = v.color.b / 255, A = v.color.a / 255}
		end
		return tblFast
	end

	local function DrawFastHeld(self, tblFast)
		local entOwner = self:GetOwner()
		if not IsValid(entOwner) then
			self:DrawModel()
			return true
		end
		for _, Elem in ipairs(tblFast) do
			if not IsValid(Elem.Model) then return false end
		end
		local strModel = entOwner:GetModel()
		if self.UD_FastOwner ~= entOwner or self.UD_FastModel ~= strModel then
			self.UD_FastOwner, self.UD_FastModel = entOwner, strModel
			for _, Elem in ipairs(tblFast) do Elem.BoneId = entOwner:LookupBone(Elem.Bone) end
		end
		for _, Elem in ipairs(tblFast) do
			local matBone = Elem.BoneId and entOwner:GetBoneMatrix(Elem.BoneId)
			if matBone then
				HeldScratch:SetAngles(matBone:GetAngles())
				HeldScratch:SetTranslation(matBone:GetTranslation())
				HeldScratch:Mul(Elem.Local)
				local entModel = Elem.Model
				entModel:SetPos(HeldScratch:GetTranslation())
				entModel:SetAngles(HeldScratch:GetAngles())
				render.SetColorModulation(Elem.R, Elem.G, Elem.B)
				render.SetBlend(Elem.A)
				entModel:DrawModel()
				render.SetBlend(1)
				render.SetColorModulation(1, 1, 1)
			end
		end
		return true
	end

	local function DrawHeld(self, intFlags)
		if UD_MiniMapRendering then return end
		local entOwner = self.UD_HeldBy
		if IsValid(entOwner) and BeyondFog(entOwner) then return end
		if self.UD_HeldDraw then
			local tblFast = self.UD_FastHeld
			if tblFast == nil then
				tblFast = FastHeldElements(self)
				self.UD_FastHeld = tblFast
			end
			if tblFast and DrawFastHeld(self, tblFast) then return end
			if tblFast then self.UD_FastHeld = nil end
			self:UD_HeldDraw(intFlags)
		else
			self:DrawModel(intFlags)
		end
	end

	local function FnFrom(fn, strFile)
		if not isfunction(fn) then return false end
		local tblInfo = debug.getinfo(fn, "S")
		return tblInfo and string.find(tblInfo.short_src or "", strFile, 1, true) ~= nil or false
	end

	local function CullHeld(entOwner, entHeld)
		if not IsValid(entHeld) or entHeld.UD_SkinParent then return end
		entHeld.UD_HeldBy = entOwner
		local fnDraw = entHeld:IsWeapon() and entHeld.DrawWorldModel
		if isfunction(fnDraw) then
			if FnFrom(entHeld.RenderOverride, "sh_npc_bonemerge") then entHeld.RenderOverride = nil end
			if fnDraw == DrawHeld or FnFrom(fnDraw, "sh_devwatch") then return end
			if not FnFrom(fnDraw, "sh_npc_bonemerge") then entHeld.UD_HeldDraw = fnDraw end
			if entHeld.UD_HeldDraw then entHeld.DrawWorldModel = DrawHeld end
			return
		end
		local fnOverride = entHeld.RenderOverride
		if fnOverride == DrawHeld or (fnOverride and not FnFrom(fnOverride, "sh_npc_bonemerge")) then return end
		entHeld.RenderOverride = DrawHeld
	end

	timer.Create("UD_HeldCull", 1, 0, function()
		for _, ent in ipairs(ents.FindByClass("npc_*")) do
			if ent:IsNPC() then
				CullHeld(ent, ent:GetActiveWeapon())
				for _, entChild in ipairs(ent:GetChildren()) do CullHeld(ent, entChild) end
			end
		end
	end)

	hook.Add("OnEntityCreated", "UD_SkinnedNPCRender", function(ent)
		if not IsValid(ent) then return end
		if ent:IsNPC() or ent:GetClass() == "prop_ragdoll" then
			ent.RenderOverride = DrawSkinned
		end
	end)

	hook.Add("CreateClientsideRagdoll", "UD_SkinnedNPCRagdoll", function(entOwner, entRagdoll)
		if not IsValid(entOwner) then return end
		local strModel = entOwner:GetNWString("UD_SkinModel", "")
		if strModel == "" then return end
		entRagdoll.UD_SkinModelOverride = strModel
		entRagdoll.RenderOverride = DrawSkinned
	end)
end
