--Dont mess with this stuff its just for compatability
SWEP.WorldModel  = "models/weapons/w_pistol.mdl"
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
------------------------------------------------------

function SWEP:Initialize()
end

function SWEP:ReturnClip(entOwner)
	if not SERVER or not self.WeaponTable then return end
	local strAmmoType = self.WeaponTable.AmmoType
	if not IsValid(entOwner) then entOwner = self:GetOwner() end
	if not strAmmoType or strAmmoType == "none" or not IsValid(entOwner) or not entOwner:IsPlayer() then return end
	local intClip = self:Clip1()
	if intClip > 0 then
		self:SetClip1(0)
		entOwner:GiveAmmo(intClip, strAmmoType, true)
	end
end

function SWEP:OnRemove()
	self:ReturnClip()
end

function SWEP:SetWeapon(tblWeapon)
	if tblWeapon then
		self.WeaponTable = tblWeapon
		self:SetNWString("item", self.WeaponTable.Name)
		self:SetHoldType(self.WeaponTable.HoldType)
		return true
	end
	return false
end

function SWEP:Think()
	if self.Item ~= self:GetNWString("item") then
		self.Item = self:GetNWString("item")
		self.WeaponTable = GAMEMODE.DataBase.Items[self.Item] or {}
		if self.WeaponTable.AmmoType and self.WeaponTable.AmmoType ~= "none" then
			self:SetClip1(0)
			self:Reload()
		end
	end
end

function SWEP:Reload()
	if self:GetNWBool("reloading") == true then return false end
	local strAmmoType = self.WeaponTable.AmmoType
	local intClipSize = self.WeaponTable.ClipSize
	local intCurrentAmmo = self:GetOwner():GetAmmoCount(strAmmoType)
	if SERVER and strAmmoType and strAmmoType ~= "none" and intCurrentAmmo <= 0 and self:Clip1() <= 0 and (self.UD_NextRefill or 0) < CurTime() then
		self.UD_NextRefill = CurTime() + 2
		local ply = self:GetOwner()
		if IsValid(ply) and ply:IsPlayer() then
			for strItem, intAmount in pairs(ply.Data and ply.Data.Inventory or {}) do
				local tblItem = ItemTable(strItem)
				if intAmount > 0 and tblItem and tblItem.AmmoAmount and tblItem.AmmoType == strAmmoType then
					ply:UseItem(strItem)
					break
				end
			end
			intCurrentAmmo = ply:GetAmmoCount(strAmmoType)
			if intCurrentAmmo <= 0 then ply:CreateNotification(strAmmoType == "ud_bolt" and "You are out of bolts" or "You are out of arrows") end
		end
	end
	if strAmmoType ~= "none" and self:Clip1() < self.WeaponTable.ClipSize and intCurrentAmmo > 0 then
		self:SetNWBool("reloading", true)
		self:SetNextPrimaryFire(CurTime() + self.WeaponTable.ReloadTime)
		if (game.SinglePlayer() and SERVER) or (not game.SinglePlayer() and CLIENT) then
			if self.WeaponTable.ReloadSound then self:EmitSound(self.WeaponTable.ReloadSound) end
		end
		self:GetOwner():DoReloadEvent()
		timer.Simple(self.WeaponTable.ReloadTime, function()
			if not IsValid(self) or not IsValid(self:GetOwner()) or not self:GetOwner():Alive() then return end
			self:GetOwner():RemoveAmmo(self.WeaponTable.ClipSize - self:Clip1(), self.WeaponTable.AmmoType)
			self:SetClip1(math.Clamp(self.WeaponTable.ClipSize, 0, self:Clip1() + intCurrentAmmo))
			self:SetNWBool("reloading", false)
		end)
	end
end

function SWEP:PrimaryAttack()
	if self:Clip1() ~= 0 then
		self:WeaponAttack()
	else
		self:Reload()
	end
end

function SWEP:SecondaryAttack()
	local ply = self:GetOwner()
	self:RightCallBack(ply)
	local intFireRate = self:GetFireRate(self.WeaponTable.FireRate)
	self:SetNextSecondaryFire(CurTime() + (1 / intFireRate))
end

function SWEP:WeaponAttack()

	local isMelee = self.WeaponTable.Melee

	if isMelee then
		self:GetOwner():DoAnimationEvent(self.WeaponTable.HoldType == "melee2" and ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE2 or ACT_HL2MP_GESTURE_RANGE_ATTACK_MELEE)
	else
		self:GetOwner():DoAttackEvent()
	end

	if self.WeaponTable then
		local intRange = self:GetOwner():GetEyeTrace().HitPos:Distance(self:GetOwner():GetEyeTrace().StartPos)
		local intMaxRange = 4000
		if isMelee then intMaxRange = self.WeaponTable.Range or 70 end
		local tblBullet = {}
		tblBullet.Src     = self:GetOwner():GetShootPos()
		tblBullet.Dir     = self:GetOwner():GetAimVector()
		tblBullet.Force    = (self.WeaponTable.Power or 3) / 2
		tblBullet.Spread   = Vector(self.WeaponTable.Accuracy, self.WeaponTable.Accuracy, 0)
		tblBullet.Num     = self.WeaponTable.NumOfBullets
		tblBullet.Damage  = self:GetDamage(self.WeaponTable.Power or 3)
		tblBullet.TracerName = self.WeaponTable.TracerName or "Tracer"
		tblBullet.Tracer  = 2
		if isMelee then tblBullet.Tracer = 0 end
		tblBullet.AmmoType  = self.WeaponTable.AmmoType
		if isMelee then tblBullet.AmmoType = "pistol" end
		tblBullet.Callback = function(plyShooter, trcTrace, tblDamageInfo)
			--if tblDamageInfo:GetDamagePosition():Distance(self:GetOwner():GetPos()) > intMaxRange then tblDamageInfo:SetDamage(0) return false, false end
			self:BulletCallBack(plyShooter, trcTrace, tblDamageInfo)
		end
		if intRange <= intMaxRange then
			self:GetOwner():FireBullets(tblBullet)
		end
		if SERVER and not isMelee then
			self:SetClip1(self:Clip1() - 1)
		end
		local intFireRate = self:GetFireRate(self.WeaponTable.FireRate)
		if not intFireRate then return end
	
		if SERVER then
			self:GetOwner():SlowDown((1 / intFireRate))
		end
		if ((game.SinglePlayer() and SERVER) or (not game.SinglePlayer() and CLIENT)) and not GAMEMODE:PlaySwingSound(self, self.WeaponTable) and self.WeaponTable.Sound then
			self:EmitSound(self.WeaponTable.Sound)
		end
		self:SetNextPrimaryFire(CurTime() + (1 / intFireRate))
	end
end

function SWEP:BulletCallBack(plyShooter, trcTrace, tblDamageInfo)
	if SERVER then GAMEMODE:PlayClashSound(self.WeaponTable, trcTrace) end
	for strSkill, intSkillLevel in pairs(plyShooter.Data.Skills or {}) do
		local tblSkillTable = SkillTable(strSkill)
		if plyShooter:GetSkill(strSkill) > 0 and tblSkillTable.BulletCallBack then
			tblSkillTable:BulletCallBack(plyShooter, plyShooter:GetSkill(strSkill), trcTrace, tblDamageInfo)
		end
	end
end

function SWEP:RightCallBack(ply)
	for strItem, intAmount in pairs(ply.Data.Inventory or {}) do
		local tblItemTable = ItemTable(strItem)
		if ply:GetItem(strItem) > 0 and tblItemTable.SecondaryCallBack then
			local tblweapon = ItemTable(ply:GetSlot("slot_primaryweapon"))
			if tblweapon.Name == strItem then
				tblItemTable:SecondaryCallBack(ply)
			end
		end
	end
end

function SWEP:GetDamage(intDamage)
	for strStat, tblStatTable in pairs(GAMEMODE.DataBase.Stats) do
		if self:GetOwner():GetStat(strStat) and tblStatTable.DamageMod then
			intDamage = tblStatTable:DamageMod(self:GetOwner(), self:GetOwner():GetStat(strStat), intDamage)
		end
	end
	intDamage = self:GetOwner():CallSkillHook("damage_mod", intDamage)
	return intDamage
end

function SWEP:GetFireRate(intFireRate)
	for strStat, tblStatTable in pairs(GAMEMODE.DataBase.Stats) do
		if self:GetOwner():GetStat(strStat) and tblStatTable.FireRateMod then
			intFireRate = tblStatTable:FireRateMod(self:GetOwner(), self:GetOwner():GetStat(strStat), intFireRate)
		end
	end
	intFireRate = self:GetOwner():CallSkillHook("firerate_mod", intFireRate)
	return intFireRate
end
