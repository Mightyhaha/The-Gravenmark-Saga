if SERVER then
	util.AddNetworkString("UD_ProgressBar")

	local Player = FindMetaTable("Player")
	function Player:CreateProgressBar(strMessage, intTime)
		intTime = tonumber(intTime)
		if not IsValid(self) or not intTime or intTime <= 0 then return end
		net.Start("UD_ProgressBar")
		net.WriteString(tostring(strMessage or ""))
		net.WriteFloat(intTime)
		net.Send(self)
	end
end

if CLIENT then
	local tblProgressBars = {}
	local intBarWidth = 200
	local intBarHieght = 20
	local intSpacing = 5

	local function DrawProgressBars()
		local intNow = CurTime()
		local intX = (ScrW() / 2) - (intBarWidth / 2)
		local intY = ScrH() - intBarHieght - 100
		for strNotification, tblTime in pairs(tblProgressBars) do
			if intNow >= tblTime.Finish then
				tblProgressBars[strNotification] = nil
			else
				local tblProgressBar = jdraw.NewProgressBar()
				tblProgressBar:SetDimensions(intX, intY, intBarWidth, intBarHieght)
				tblProgressBar:SetStyle(4, Green)
				tblProgressBar:SetBorder(1, DrakGray)
				tblProgressBar:SetValue(tblTime.Finish - intNow, tblTime.Length)
				tblProgressBar:SetText("Default", strNotification, White)
				jdraw.DrawProgressBar(tblProgressBar)
				intY = intY - intBarHieght - intSpacing
			end
		end
	end
	hook.Add("HUDPaint", "DrawProgressBars", DrawProgressBars)

	function AddProgressBar(strNotification, intTime)
		intTime = tonumber(intTime)
		if not strNotification or not intTime or intTime <= 0 then return end
		tblProgressBars[strNotification] = {Length = intTime, Finish = CurTime() + intTime}
	end

	net.Receive("UD_ProgressBar", function()
		AddProgressBar(net.ReadString(), net.ReadFloat())
	end)
end
