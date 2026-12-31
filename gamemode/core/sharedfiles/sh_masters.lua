local Player = FindMetaTable("Player")

function toMasterLevel(Exp)
	if not Exp then return end
	return math.floor(math.max((math.sqrt(tonumber(Exp) or 0) / 8), 1))
end

function toMasterExp(Level)
	local Exp = math.floor(math.pow((tonumber(Level) or 0) * 8, 2))
	if Exp <= 1 then Exp = 0 end
	return Exp
end

function Player:SetMaster(MasterName, Exp)
	if not IsValid(self) then return false end
	self.Data.Masters = self.Data.Masters or {}
	self.Data.Masters[MasterName] = Exp
	if SERVER then
		SendNetworkMessage("UD_UpdateMasters", self, {MasterName, Exp})
		self:SaveGame()
	end
	if CLIENT then
		if GAMEMODE.MainMenu then
			GAMEMODE.MainMenu.CharacterTab:LoadMasters()
		end
	end
	return true
end

function Player:GetMasterExp(MasterName)
	if not IsValid(self) or not self.Data.Masters then return 0 end
	return self.Data.Masters[MasterName] or 0
end

function Player:GetMasterExpNextLevel(MasterName)
	if not IsValid(self) then return 0 end
	return toMasterExp(self:GetMasterLevel(MasterName) + 1)
end

function Player:GetMasterLevel(MasterName)
	if not IsValid(self) or not self.Data.Masters then return 1 end
	return toMasterLevel(self.Data.Masters[MasterName] or 0)
end

function Player:AddMaster(MasterName, ExpGain, ShowExp)
	if not IsValid(self) then return false end
	local tblMaster = MasterTable(MasterName)
	local intOld = self:GetMasterExp(MasterName)
	local intCap = self:GetMasterExpNextLevel(MasterName) - 1
	local intNew = math.Clamp(intOld + ExpGain, 0, intCap)
	if SERVER and ShowExp and tblMaster and intNew > intOld then
		self:CreateIndicator("+_" .. (intNew - intOld) .. "_" .. string.gsub(tblMaster.PrintName, " ", "_"), self:GetPos() + Vector(0, 0, 70), "purple")
	end
	if SERVER and tblMaster and ExpGain > 0 and intNew >= intCap and self:GetMasterLevel(MasterName) < GAMEMODE.Combat.MaxTradeTier and self:GetTotalMasters() < GAMEMODE.MaxMaxtersTiers then
		self.UD_MasterFullNote = self.UD_MasterFullNote or {}
		if CurTime() >= (self.UD_MasterFullNote[MasterName] or 0) then
			self.UD_MasterFullNote[MasterName] = CurTime() + 60
			self:CreateNotification(tblMaster.PrintName .. " is ready for tier " .. (self:GetMasterLevel(MasterName) + 1) .. ". Raise it in the Character tab or new experience is lost")
		end
	end
	return self:SetMaster(MasterName, intNew)
end

function Player:RemoveMaster(MasterName, intRemoveExp)
	return self:AddMaster(MasterName, -intRemoveExp)
end

function Player:GetTotalMasters()
	if not IsValid(self) or not self.Data.Masters then return #GAMEMODE.DataBase.Masters end
	local Total = 0
	for MasterName, Master in pairs(GAMEMODE.DataBase.Masters) do
		Total = Total + self:GetMasterLevel(MasterName)
	end
	return Total
end

if SERVER then
	function Player:BuyMasterLevel(MasterName)
		if not IsValid(self) or not self.Data.Masters then return false end
		if self:GetMasterExp(MasterName) == self:GetMasterExpNextLevel(MasterName) - 1 then
			if self:GetTotalMasters() < GAMEMODE.MaxMaxtersTiers and self:GetMasterLevel(MasterName) < GAMEMODE.Combat.MaxTradeTier then
				self:SetMaster(MasterName, self:GetMasterExpNextLevel(MasterName))
			end
		end
	end
	concommand.Add("UD_BuyMasterLevel", function(ply, command, args) ply:BuyMasterLevel(args[1]) end)
end

if CLIENT then
	net.Receive("UD_UpdateMasters", function()
		LocalPlayer():SetMaster(net.ReadString(), net.ReadDouble())
	end)
end
