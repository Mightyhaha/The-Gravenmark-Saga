local Player = FindMetaTable("Player")

GM.Travel = {
	NPC = "travel_carter",
	UseRange = 200,
	MinPrice = 5,
	BasePrice = 2,
	PricePerUnit = 1 / 1000,
	LevelBase = 0.3,
	LevelRate = 0.02,
	FadeTime = 1,
	HoldTime = 1.4,
	ArriveDistance = 90,
	Cooldown = 3,
	Wild = "the wilds",
}

function GM:GetCarterPosts()
	local tblPosts = {}
	for intKey, Spawn in ipairs(self.MapEntities.NPCSpawnPoints or {}) do
		if Spawn.NPC == self.Travel.NPC and Spawn.Position then
			local Zone = self:GetZoneAt(Spawn.Position)
			table.insert(tblPosts, {Key = intKey, Position = Spawn.Position, Angle = Spawn.Angle or Angle(0, 90, 0), Zone = Zone and Zone.Name, Name = Zone and Zone.Name or self.Travel.Wild})
		end
	end
	return tblPosts
end

function GM:GetTravelPrice(intLevel, vecFrom, vecTo)
	local Travel = self.Travel
	local flBase = Travel.BasePrice + vecFrom:Distance(vecTo) * Travel.PricePerUnit
	return math.max(Travel.MinPrice, math.Round(flBase * (Travel.LevelBase + (intLevel or 1) * Travel.LevelRate)))
end

if SERVER then
	util.AddNetworkString("UD_TravelOpen")
	util.AddNetworkString("UD_TravelGo")
	util.AddNetworkString("UD_TravelFade")

	local function NearestPost(vecPos)
		local tblBest, flBest
		for _, Post in ipairs(GAMEMODE:GetCarterPosts()) do
			local flDist = Post.Position:DistToSqr(vecPos)
			if not flBest or flDist < flBest then tblBest, flBest = Post, flDist end
		end
		return tblBest
	end

	function Player:GetTravelChoices(Post)
		local tblChoices = {}
		for _, Other in ipairs(GAMEMODE:GetCarterPosts()) do
			if Other.Key ~= Post.Key and Other.Name ~= Post.Name then
				table.insert(tblChoices, {
					Key = Other.Key,
					Name = Other.Name,
					Post = Other,
					Price = GAMEMODE:GetTravelPrice(self:GetLevel(), Post.Position, Other.Position),
					Known = not Other.Zone or self:HasDiscoveredZone(Other.Zone),
					Distance = Post.Position:Distance(Other.Position),
				})
			end
		end
		table.sort(tblChoices, function(A, B) return A.Distance < B.Distance end)
		return tblChoices
	end

	local function CarterInReach(ply)
		local entCarter = ply.UD_TravelCarter
		return IsValid(entCarter) and entCarter:GetPos():DistToSqr(ply:GetPos()) <= GAMEMODE.Travel.UseRange ^ 2
	end

	function Player:OpenTravel(entCarter)
		if self.UD_Travelling then return end
		local Post = NearestPost(entCarter:GetPos())
		if not Post then return end
		local tblChoices = self:GetTravelChoices(Post)
		if #tblChoices == 0 then
			self:CreateNotification("This carter has nowhere to go yet")
			return
		end
		self.UD_TravelCarter = entCarter
		self.UD_TravelPost = Post.Key
		net.Start("UD_TravelOpen")
		net.WriteString(Post.Name)
		net.WriteUInt(#tblChoices, 8)
		for _, Choice in ipairs(tblChoices) do
			net.WriteUInt(Choice.Key, 16)
			net.WriteString(Choice.Name)
			net.WriteUInt(Choice.Price, 24)
			net.WriteBool(Choice.Known)
		end
		net.Send(self)
	end

	local function ArrivalSpot(Post)
		local Travel = GAMEMODE.Travel
		local vecForward = Angle(0, Post.Angle.y, 0):Forward()
		local vecRight = Angle(0, Post.Angle.y, 0):Right()
		local tblOffsets = {vecForward, vecForward + vecRight, vecForward - vecRight, vecRight, -vecRight, -vecForward}
		for _, vecOffset in ipairs(tblOffsets) do
			local vecCandidate = Post.Position + vecOffset:GetNormalized() * Travel.ArriveDistance
			local tr = util.TraceHull({start = vecCandidate + Vector(0, 0, 64), endpos = vecCandidate - Vector(0, 0, 256), mins = Vector(-16, -16, 0), maxs = Vector(16, 16, 72), mask = MASK_PLAYERSOLID})
			if tr.Hit and not tr.StartSolid then return tr.HitPos + Vector(0, 0, 2), vecOffset end
		end
		return Post.Position + Vector(0, 0, 8), vecForward
	end

	local function FinishTravel(ply, strName)
		if not IsValid(ply) then return end
		ply:Freeze(false)
		ply.UD_Travelling = nil
		if not ply:Alive() then return end
		ply:CreateNotification("You arrive at " .. strName)
	end

	local function MoveTraveller(ply, Post, strName)
		if not IsValid(ply) then return end
		if ply:Alive() then
			local vecSpot, vecOffset = ArrivalSpot(Post)
			ply:SetPos(vecSpot)
			ply:SetVelocity(-ply:GetVelocity())
			ply:SetEyeAngles(Angle(0, vecOffset:Angle().y, 0))
		end
		timer.Simple(GAMEMODE.Travel.HoldTime, function() FinishTravel(ply, strName) end)
	end

	net.Receive("UD_TravelGo", function(intLength, ply)
		local intKey = net.ReadUInt(16)
		if not IsValid(ply) or not ply:Alive() or not ply.Loaded or ply.UD_Travelling then return end
		if (ply.UD_NextTravel or 0) > CurTime() then return end
		ply.UD_NextTravel = CurTime() + GAMEMODE.Travel.Cooldown
		if not CarterInReach(ply) then
			ply:CreateNotification("You walked away from the carter")
			return
		end
		local Here
		for _, Post in ipairs(GAMEMODE:GetCarterPosts()) do
			if Post.Key == ply.UD_TravelPost then Here = Post end
		end
		if not Here then return end
		local Choice
		for _, Other in ipairs(ply:GetTravelChoices(Here)) do
			if Other.Key == intKey then Choice = Other end
		end
		if not Choice then return end
		if not Choice.Known then
			ply:CreateNotification("You have not found " .. Choice.Name .. " yet")
			return
		end
		if ply:IsInCombat() then
			ply:CreateNotification("You cannot travel with enemies nearby")
			return
		end
		if not ply:HasItem("money", Choice.Price) then
			ply:CreateNotification("You need " .. Choice.Price .. " coins to travel there")
			return
		end
		ply:RemoveItem("money", Choice.Price)
		ply.UD_Travelling = true
		ply:Freeze(true)
		net.Start("UD_TravelFade")
		net.WriteString(Choice.Name)
		net.WriteFloat(GAMEMODE.Travel.FadeTime)
		net.WriteFloat(GAMEMODE.Travel.HoldTime)
		net.Send(ply)
		timer.Simple(GAMEMODE.Travel.FadeTime, function() MoveTraveller(ply, Choice.Post, Choice.Name) end)
	end)

	hook.Add("PlayerDeath", "UD_TravelReset", function(ply)
		if ply.UD_Travelling then
			ply:Freeze(false)
			ply.UD_Travelling = nil
		end
	end)
end

if CLIENT then
	local Fade
	local TravelFrame

	local function Coins()
		local ply = LocalPlayer()
		local Inventory = ply.Data and ply.Data.Inventory or {}
		return Inventory["money"] or 0
	end

	local function OpenTravelMenu(strHere, tblChoices)
		if IsValid(TravelFrame) then TravelFrame:Close() end
		local intCoins = Coins()
		local intWidth, intRow = 340, 30
		local Frame = CreateGenericFrame("Carter at " .. strHere, false, true)
		Frame:SetSize(intWidth, 78 + #tblChoices * intRow)
		Frame:Center()
		Frame:MakePopup()
		TravelFrame = Frame
		Theme.PlaySound("page")

		local Label = vgui.Create("DLabel", Frame)
		Label:SetPos(12, 32)
		Label:SetSize(intWidth - 24, 34)
		Label:SetFont("UD_ThemeBody")
		Label:SetTextColor(Theme.Ink)
		Label:SetWrap(true)
		Label:SetText("Where to? You carry " .. intCoins .. " coins.")

		for i, Choice in ipairs(tblChoices) do
			local strText
			if not Choice.Known then
				strText = Choice.Name .. "  (not found yet)"
			else
				strText = Choice.Name .. "  -  " .. Choice.Price .. " coins"
			end
			local Button = CreateGenericButton(Frame, strText)
			Button:SetPos(12, 66 + (i - 1) * intRow)
			Button:SetSize(intWidth - 24, intRow - 4)
			Button:SetEnabled(Choice.Known and intCoins >= Choice.Price)
			Button.DoClick = function()
				net.Start("UD_TravelGo")
				net.WriteUInt(Choice.Key, 16)
				net.SendToServer()
				Frame:Close()
			end
		end
	end

	net.Receive("UD_TravelOpen", function()
		local strHere = net.ReadString()
		local tblChoices = {}
		for i = 1, net.ReadUInt(8) do
			tblChoices[i] = {Key = net.ReadUInt(16), Name = net.ReadString(), Price = net.ReadUInt(24), Known = net.ReadBool()}
		end
		OpenTravelMenu(strHere, tblChoices)
	end)

	net.Receive("UD_TravelFade", function()
		Fade = {Name = net.ReadString(), Start = RealTime()}
		Fade.FadeTime = math.max(net.ReadFloat(), 0.1)
		Fade.HoldTime = net.ReadFloat()
		Theme.PlaySound("seal")
	end)

	hook.Add("HUDPaint", "UD_TravelFade", function()
		if not Fade then return end
		local flTime = RealTime() - Fade.Start
		local flIn, flHold = Fade.FadeTime, Fade.HoldTime
		local flAlpha
		if flTime < flIn then
			flAlpha = flTime / flIn
		elseif flTime < flIn + flHold then
			flAlpha = 1
		elseif flTime < flIn * 2 + flHold then
			flAlpha = 1 - (flTime - flIn - flHold) / flIn
		else
			Fade = nil
			return
		end
		surface.SetDrawColor(0, 0, 0, 255 * flAlpha)
		surface.DrawRect(0, 0, ScrW(), ScrH())
		local clrText = Theme.TextOnWood
		draw.SimpleText("Travelling to " .. Fade.Name, "UD_ThemeTitle", ScrW() / 2, ScrH() / 2, Color(clrText.r, clrText.g, clrText.b, 255 * flAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end)
end
