local Player = FindMetaTable("Player")

function Player:DepositItem(Item, Amount)
	if not IsValid(self) or not self.Data then return false end
	if not IsValid(self.UseTarget) or not self.UseTarget.Bank or self.UseTarget:GetPos():Distance(self:GetPos()) > 100 then return end
	Amount = math.floor(tonumber(Amount) or 1)
	if not self:HasItem(Item, Amount) then return false end
	if self:GetItem(Item) - Amount < #self:GetWornSlots(Item) then
		self:CreateNotification("Take it off before you put it in the bank")
		return false
	end
	if self:AddItemToBank(Item, Amount) then
		self:RemoveItem(Item, Amount)
		return true
	end
	self:CreateNotification("Your bank is full")
	return false
end
concommand.Add("UD_DepositItem", function(ply, command, args)
	ply:DepositItem(args[1], tonumber(args[2] or 1))
end)
function Player:WithdrawItem(Item, Amount)
	if not IsValid(self) or not self.Data then return end
	if not IsValid(self.UseTarget) or not self.UseTarget.Bank or self.UseTarget:GetPos():Distance(self:GetPos()) > 100 then return end
	Amount = math.floor(tonumber(Amount) or 1)
	if Amount < 1 or not self:HasBankItem(Item, Amount) then return false end
	local intTaken = self:AddItem(Item, Amount)
	if not intTaken then
		self:CreateNotification("You are carrying too much")
		return false
	end
	self:RemoveItemFromBank(Item, intTaken)
	if intTaken < Amount then self:CreateNotification("You could only carry " .. intTaken) end
	return true
end
concommand.Add("UD_WithdrawItem", function(ply, command, args)
	ply:WithdrawItem(args[1], math.floor(tonumber(args[2]) or 1))
end)

