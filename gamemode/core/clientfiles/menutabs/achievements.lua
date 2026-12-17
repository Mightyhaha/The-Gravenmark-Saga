PANEL = {}

local ColorEarned = Theme.InkGreen
local ColorLocked = Theme.Ink
local ColorDesc = Theme.InkSoft

function PANEL:Init()
	self.Scroll = vgui.Create("DScrollPanel", self)
	self:Refresh()
end

function PANEL:PerformLayout()
	self.Scroll:SetPos(0, 0)
	self.Scroll:SetSize(self:GetWide(), self:GetTall())
end

local function AddHeader(Parent, strText)
	local Header = Parent:Add("DPanel")
	Header:Dock(TOP)
	Header:DockMargin(0, 6, 4, 2)
	Header:SetTall(18)
	Header.Paint = function(_, w, h)
		draw.SimpleText(strText, "UD_ThemeLabel", 4, h / 2, Theme.Ink, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

local function AddRow(Parent, Ach)
	local ply = LocalPlayer()
	local boolEarned = ply:HasAchievement(Ach.Name)
	local intHave, intNeeded = ply:GetAchievementProgress(Ach)
	local Row = Parent:Add("DPanel")
	Row:Dock(TOP)
	Row:DockMargin(0, 0, 4, 2)
	Row:SetTall(40)
	Row.Paint = function(_, w, h)
		Theme.DrawParchment(0, 0, w, h, "row")
		draw.SimpleText(Ach.PrintName, "UD_ThemeLabel", 8, 11, boolEarned and ColorEarned or ColorLocked, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local strDesc = Ach.Desc .. (Ach.Title and ("  Title: " .. Ach.Title) or "")
		draw.SimpleText(strDesc, "UD_ThemeSmall", 8, 28, ColorDesc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		local intRight = w - (Row.TitleButton and 130 or 8)
		if boolEarned then
			local intTime = ply.Data.Achievements[Ach.Name]
			draw.SimpleText("Earned " .. os.date("%d %b %Y", tonumber(intTime) or os.time()), "DefaultSmall", intRight, 11, ColorEarned, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		elseif intNeeded <= 0 then
			draw.SimpleText("Not on this map", "DefaultSmall", intRight, 11, ColorDesc, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		else
			local intShown = math.min(intHave, intNeeded)
			draw.SimpleText(string.Comma(intShown) .. " / " .. string.Comma(intNeeded), "DefaultSmall", intRight, 11, ColorLocked, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			if intNeeded > 1 then
				Theme.DrawBar(intRight - 100, 23, 100, 9, intShown / intNeeded)
			end
		end
	end
	if boolEarned and Ach.Title then
		local boolInUse = ply.Data.Title == Ach.Name
		local Button = CreateGenericButton(Row, boolInUse and "Remove title" or "Use this title")
		Button:SetSize(116, 22)
		Row.TitleButton = Button
		Row.PerformLayout = function(_, w, h) Button:SetPos(w - 122, (h - 22) / 2) end
		Button.DoClick = function() RunConsoleCommand("UD_SetTitle", boolInUse and "none" or Ach.Name) end
	end
end

function PANEL:Refresh()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply.Data or not ply.GetAchievementProgress then return end
	self.Scroll:Clear()
	local Canvas = self.Scroll
	local intEarned = 0
	for _, Ach in ipairs(GAMEMODE.Achievements) do
		if ply:HasAchievement(Ach.Name) then intEarned = intEarned + 1 end
	end
	AddHeader(Canvas, "Achievements earned: " .. intEarned .. " / " .. #GAMEMODE.Achievements .. ((ply:GetTitleText() ~= "") and ("    Your title: " .. ply:GetTitleText()) or ""))
	for _, strCategory in ipairs(GAMEMODE.AchievementCategories) do
		AddHeader(Canvas, strCategory)
		for _, Ach in ipairs(GAMEMODE.Achievements) do
			if Ach.Category == strCategory then AddRow(Canvas, Ach) end
		end
	end
end
vgui.Register("achievementstab", PANEL, "Panel")

hook.Add("UD_AchievementsChanged", "UD_RefreshAchievementsTab", function()
	if GAMEMODE.MainMenu and IsValid(GAMEMODE.MainMenu.AchievementsTab) then GAMEMODE.MainMenu.AchievementsTab:Refresh() end
end)

surface.CreateFont("UD_AchievementToast", {font = "Georgia", size = 26, weight = 700, antialias = true})
surface.CreateFont("UD_AchievementToastSmall", {font = "Georgia", size = 18, weight = 600, antialias = true})

local Toasts = {}
hook.Add("UD_AchievementEarned", "UD_AchievementToast", function(Ach)
	table.insert(Toasts, {Ach = Ach, Start = RealTime()})
	Theme.PlaySound("seal")
end)

hook.Add("HUDPaint", "UD_DrawAchievementToast", function()
	local Toast = Toasts[1]
	if not Toast then return end
	local flAge = RealTime() - Toast.Start
	if flAge > 5 then
		table.remove(Toasts, 1)
		if Toasts[1] then Toasts[1].Start = RealTime() end
		return
	end
	local flAlpha = math.Clamp(math.min(flAge / 0.4, (5 - flAge) / 0.8), 0, 1)
	local intAlpha = math.Round(flAlpha * 255)
	local w, h = 420, Toast.Ach.Title and 78 or 58
	local x, y = ScrW() / 2 - w / 2, ScrH() * 0.72
	surface.SetDrawColor(30, 20, 12, math.Round(intAlpha * 0.85))
	surface.DrawRect(x, y, w, h)
	surface.SetDrawColor(255, 205, 40, intAlpha)
	surface.DrawOutlinedRect(x, y, w, h, 2)
	draw.SimpleText("Achievement earned", "UD_AchievementToastSmall", ScrW() / 2, y + 14, Color(215, 195, 160, intAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(Toast.Ach.PrintName, "UD_AchievementToast", ScrW() / 2, y + 36, Color(255, 205, 40, intAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if Toast.Ach.Title then
		draw.SimpleText("New title: " .. Toast.Ach.Title .. "  (pick it in the Achievements tab)", "UD_AchievementToastSmall", ScrW() / 2, y + 60, Color(240, 225, 195, intAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end)
