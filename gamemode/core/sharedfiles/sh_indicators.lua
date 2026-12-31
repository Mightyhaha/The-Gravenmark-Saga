if CLIENT then
	local tblIndacators = {}
	local intLifeTime = 4
	local intFadeRate = 1
	local intGravity = 0.02
	local intFriction = 1.1

	local function DrawIndacators()
		local flStep = math.min(FrameTime() * 60, 4)
		for _, tblInfo in pairs(tblIndacators) do
			local posIndicatorPos = tblInfo.Position:ToScreen()
			local clrDrawColor = tblInfo.Color
			local clrDrawColorBorder = Color(DrakGray.r, DrakGray.g, DrakGray.b, clrDrawColor.a)
			draw.SimpleTextOutlined(tblInfo.String, "Trebuchet24", posIndicatorPos.x, posIndicatorPos.y, clrDrawColor, 1, 1, 1, clrDrawColorBorder)
			tblInfo.Color.a = math.Clamp(tblInfo.Color.a - intFadeRate * flStep, 0, 255)
			tblInfo.Velocity.z = tblInfo.Velocity.z - intGravity * flStep
			tblInfo.Velocity = tblInfo.Velocity * (intFriction ^ -flStep)
			tblInfo.Position = tblInfo.Position + tblInfo.Velocity * flStep
		end
	end
	hook.Add("HUDPaint", "DrawIndacators", DrawIndacators)

	function GM:AddIndacator(tblInfo)
		table.insert(tblIndacators, 1, tblInfo)
		timer.Simple(intLifeTime, function() table.remove(tblIndacators, #tblIndacators) end)
	end
	net.Receive("UD_Indicator", function()
		local strMessage = net.ReadString()
		local vecPosition = net.ReadVector()
		local clrColor = GAMEMODE:GetColor(net.ReadString())
		local tblInfo = {}
		tblInfo.String = string.gsub(strMessage, "_", " ")
		tblInfo.Color = Color(clrColor.r, clrColor.g, clrColor.b, clrColor.a)
		tblInfo.Velocity = Vector(math.random(-3, 3), math.random(-3, 3), 3)
		tblInfo.Position = vecPosition + Vector(math.random(-10, 10), math.random(-10, 10), math.random(0, 20))
		GAMEMODE:AddIndacator(tblInfo)
	end)
end

if SERVER then
	util.AddNetworkString("UD_Indicator")

	local Player = FindMetaTable("Player")
	function Player:CreateIndicator(strMessage, vecPosition, strColor, boolSendAll)
		if not IsValid(self) or not vecPosition then return end
		local tblTargets = {self}
		if boolSendAll then
			for _, ply in ipairs(player.GetAll()) do
				if self ~= ply and ply:GetPos():Distance(self:GetPos()) < 200 then
					table.insert(tblTargets, ply)
				end
			end
		end
		net.Start("UD_Indicator")
		net.WriteString(tostring(strMessage))
		net.WriteVector(vecPosition)
		net.WriteString(strColor or "white")
		net.Send(tblTargets)
	end
end