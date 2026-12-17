local ConVarZoneTitles = CreateClientConVar("ud_zonetitles", 1, true, false)

surface.CreateFont("UD_ZoneTitle", {font = "Georgia", size = 46, weight = 700, antialias = true})
surface.CreateFont("UD_ZoneSubtitle", {font = "Georgia", size = 22, weight = 600, antialias = true})

local ColorTitle = Color(240, 225, 195)
local ColorOutline = Color(30, 20, 12)
local ColorLevels = Color(215, 195, 160)
local ColorDanger = Color(225, 90, 70)
local ColorDiscovered = Color(235, 190, 80)

local FadeIn, Hold, FadeOut = 0.6, 3.2, 1.2

local Shown = nil
local LastTitled = nil
local CurrentZone = nil
local RecentlyDiscovered = {}

local function ShowTitle(Zone)
	local ply = LocalPlayer()
	local strLevels = GAMEMODE:GetZoneLevelText(Zone)
	local boolDanger = (tonumber(Zone.MinLevel) or 0) > 0 and ply:GetLevel() < Zone.MinLevel - 5
	Shown = {
		Name = Zone.Name,
		Levels = strLevels and (boolDanger and strLevels .. "  -  dangerous for you" or strLevels),
		Danger = boolDanger,
		Discovered = (RecentlyDiscovered[Zone.Name] or -10) > RealTime() - 3,
		Start = RealTime(),
	}
	if Shown.Discovered then surface.PlaySound("garrysmod/save_load1.wav") end
	LastTitled = Zone.Name
end

timer.Create("UD_ZoneTitleCheck", 0.25, 0, function()
	local ply = LocalPlayer()
	if not IsValid(ply) or not ply:Alive() then return end
	local Zone = GAMEMODE:GetZoneAt(ply:GetPos())
	local strName = Zone and Zone.Name
	if strName == CurrentZone then return end
	CurrentZone = strName
	hook.Run("UD_ZoneEntered", Zone)
	if Zone and Zone.Name ~= LastTitled and ConVarZoneTitles:GetBool() then ShowTitle(Zone) end
end)

hook.Add("UD_ZoneDiscovered", "UD_ZoneTitleDiscovered", function(strName)
	RecentlyDiscovered[strName] = RealTime()
	if Shown and Shown.Name == strName and RealTime() - Shown.Start < FadeIn + Hold then
		Shown.Discovered = true
		surface.PlaySound("garrysmod/save_load1.wav")
	end
end)

hook.Add("UD_ZonesChanged", "UD_ZoneTitleReset", function()
	CurrentZone = nil
	LastTitled = nil
end)

hook.Add("HUDPaint", "UD_DrawZoneTitle", function()
	if not Shown then return end
	local flAge = RealTime() - Shown.Start
	if flAge > FadeIn + Hold + FadeOut then
		Shown = nil
		return
	end
	local flAlpha
	if flAge < FadeIn then
		flAlpha = flAge / FadeIn
	elseif flAge < FadeIn + Hold then
		flAlpha = 1
	else
		flAlpha = 1 - (flAge - FadeIn - Hold) / FadeOut
	end
	local intAlpha = math.Clamp(math.Round(flAlpha * 255), 0, 255)
	local function A(Col) return Color(Col.r, Col.g, Col.b, intAlpha) end

	local x, y = ScrW() / 2, ScrH() * 0.16
	draw.SimpleTextOutlined(Shown.Name, "UD_ZoneTitle", x, y, A(ColorTitle), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, A(ColorOutline))
	y = y + 38
	if Shown.Levels then
		draw.SimpleTextOutlined(Shown.Levels, "UD_ZoneSubtitle", x, y, A(Shown.Danger and ColorDanger or ColorLevels), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, A(ColorOutline))
		y = y + 26
	end
	if Shown.Discovered then
		draw.SimpleTextOutlined("Discovered", "UD_ZoneSubtitle", x, y, A(ColorDiscovered), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, A(ColorOutline))
	end
end)
