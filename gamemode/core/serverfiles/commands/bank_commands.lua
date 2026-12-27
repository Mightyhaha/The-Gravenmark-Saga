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
	return false
end
concommand.Add("UD_DepositItem", function(ply, command, args)
	ply:DepositItem(args[1], tonumber(args[2] or 1))
end)
function Player:WithdrawItem(Item, Amount)
	if not IsValid(self) then return end
	if not self.UseTarget.Bank or self.UseTarget:GetPos():Distance(self:GetPos()) > 100 then return end
	if self:HasBankItem(Item, Amount) and self:AddItem(Item, Amount) then
		self:RemoveItemFromBank(Item, Amount)
		return true
	end
	return false
end
concommand.Add("UD_WithdrawItem", function(ply, command, args)
	ply:WithdrawItem(args[1], tonumber(args[2] or 1))
end)

