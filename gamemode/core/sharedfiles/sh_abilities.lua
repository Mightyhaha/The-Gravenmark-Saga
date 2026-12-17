local Player = FindMetaTable("Player")

function Player:GetAbilityCooldownLeft()
	return math.max(self:GetNWFloat("UD_AbilityReady", 0) - CurTime(), 0)
end

if SERVER then
	function Player:UseAbility()
		if not self.Data or not self:Alive() then return false end
		local tblSkill = self:GetAbilitySkill()
		if not tblSkill then return false end
		local flLeft = self:GetAbilityCooldownLeft()
		if flLeft > 0 then
			self:CreateNotification(tblSkill.PrintName .. " is ready in " .. math.ceil(flLeft) .. " seconds")
			return false
		end
		local boolUsed, strReason = tblSkill.Activate(self, tblSkill)
		if boolUsed == false then
			if strReason then self:CreateNotification(strReason) end
			return false
		end
		local Cooldown = self:CallSkillHook("ability_cooldown_mod", tblSkill.Cooldown or 60)
		local flCooldown = math.max(tonumber(Cooldown) or tblSkill.Cooldown or 60, 1)
		self:SetNWFloat("UD_AbilityCooldown", flCooldown)
		self:SetNWFloat("UD_AbilityReady", CurTime() + flCooldown)
		return true
	end

	concommand.Add("ud_ability", function(ply)
		if IsValid(ply) then ply:UseAbility() end
	end)

	hook.Add("PlayerSwitchFlashlight", "UD_AbilityKey", function(ply, boolOn)
		if not boolOn or not ply.Data or not ply:GetAbilitySkill() then return end
		ply:UseAbility()
		return false
	end)
end

if CLIENT then
	local MaterialCache = {}
	local IconSize = 41
	local clrReady = Color(235, 190, 70, 255)
	local clrText = Color(235, 225, 205, 255)
	local clrShadow = Color(0, 0, 0, 255)

	local function GetIconMaterial(strIcon)
		if not strIcon then return nil end
		if MaterialCache[strIcon] == nil then
			local matIcon = Material(strIcon, "smooth")
			MaterialCache[strIcon] = (matIcon and not matIcon:IsError()) and matIcon or false
		end
		return MaterialCache[strIcon] or nil
	end

	function GM:GetAbilityKeyName()
		local strKey = input.LookupBinding("impulse 100") or input.LookupBinding("ud_ability")
		return strKey and string.upper(strKey) or "F"
	end

	hook.Add("HUDPaint", "UD_DrawAbility", function()
		if not GAMEMODE.ConVarShowHUD or not GAMEMODE.ConVarShowHUD:GetBool() then return end
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply.Data or not ply:Alive() then return end
		local tblSkill = ply:GetAbilitySkill()
		if not tblSkill then return end
		local x, y = 320 + 9 * 40 + 9, ScrH() - IconSize - 10
		local flLeft = ply:GetAbilityCooldownLeft()
		if flLeft <= 0 then
			local flPulse = 0.6 + 0.4 * math.abs(math.sin(RealTime() * 2.5))
			draw.RoundedBox(4, x - 2, y - 2, IconSize + 4, IconSize + 4, Color(clrReady.r, clrReady.g, clrReady.b, 255 * flPulse))
		end
		draw.RoundedBox(4, x, y, IconSize, IconSize, Color(30, 26, 22, 230))
		local matIcon = GetIconMaterial(tblSkill.Icon)
		if matIcon then
			surface.SetDrawColor(255, 255, 255, flLeft > 0 and 110 or 255)
			surface.SetMaterial(matIcon)
			surface.DrawTexturedRect(x + 4, y + 4, IconSize - 8, IconSize - 8)
		end
		if flLeft > 0 then
			local flFraction = math.Clamp(flLeft / math.max(ply:GetNWFloat("UD_AbilityCooldown", tblSkill.Cooldown or 60), 1), 0, 1)
			local intShade = math.floor((IconSize - 2) * flFraction)
			surface.SetDrawColor(0, 0, 0, 160)
			surface.DrawRect(x + 1, y + IconSize - 1 - intShade, IconSize - 2, intShade)
			draw.SimpleTextOutlined(tostring(math.ceil(flLeft)), "UiBold", x + IconSize / 2, y + IconSize / 2, clrText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, clrShadow)
		end
		draw.SimpleTextOutlined(GAMEMODE:GetAbilityKeyName(), "DefaultSmall", x + 3, y + 1, clrText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, clrShadow)
		draw.SimpleTextOutlined(tblSkill.PrintName, "DefaultSmall", x + IconSize + 6, y + IconSize / 2, clrText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, clrShadow)
	end)
end
