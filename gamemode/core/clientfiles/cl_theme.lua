Theme = Theme or {}

Theme.Parchment = Color(238, 224, 190, 255)
Theme.ParchmentDark = Color(214, 194, 152, 255)
Theme.Ink = Color(52, 34, 18, 255)
Theme.InkSoft = Color(98, 74, 50, 255)
Theme.InkFaint = Color(146, 124, 96, 255)
Theme.InkRed = Color(150, 36, 26, 255)
Theme.InkGreen = Color(46, 100, 36, 255)
Theme.InkBlue = Color(42, 74, 126, 255)
Theme.InkPurple = Color(98, 48, 128, 255)
Theme.Wood = Color(92, 60, 36, 255)
Theme.WoodDark = Color(40, 25, 14, 255)
Theme.WoodLight = Color(132, 92, 56, 255)
Theme.Gold = Color(196, 156, 78, 255)
Theme.GoldBright = Color(242, 208, 124, 255)
Theme.TextOnWood = Color(242, 228, 196, 255)
Theme.TextOnWoodDim = Color(184, 162, 126, 255)
Theme.Burn = Color(112, 72, 32, 255)
Theme.BarFill = Color(184, 136, 62, 255)
Theme.HoverShade = Color(120, 84, 44, 38)
Theme.StripeShade = Color(120, 84, 44, 18)
Theme.SectionShade = Color(120, 84, 44, 55)
Theme.TitleHeight = 24
Theme.Rim = 4

local TileSize = 512
local clrBurnSheet = ColorAlpha(Theme.Burn, 95)
local clrBurnInset = ColorAlpha(Theme.Burn, 75)
local clrBurnRow = ColorAlpha(Theme.Burn, 45)
local clrSheetLine = ColorAlpha(Theme.WoodDark, 210)
local clrInsetLine = ColorAlpha(Theme.InkSoft, 170)
local clrRowLine = ColorAlpha(Theme.InkFaint, 150)
local clrGoldTrim = ColorAlpha(Theme.Gold, 170)
local clrGoldDim = ColorAlpha(Theme.Gold, 120)
local clrWoodEdge = Color(0, 0, 0, 110)
local clrShine = Color(255, 232, 186, 34)
local clrShadowLine = Color(0, 0, 0, 80)
local clrHoverLight = Color(255, 224, 164, 30)
local clrDownShade = Color(0, 0, 0, 60)
local clrDisabledShade = Color(0, 0, 0, 100)
local clrTintInset = Color(228, 214, 188, 255)
local clrTintRow = Color(250, 244, 232, 255)
local clrScrollTrack = Color(120, 84, 44, 45)
local clrSlotFill = Color(96, 64, 34, 40)
local clrSlotEdge = Color(60, 38, 18, 70)
local clrSlotLine = ColorAlpha(Theme.WoodDark, 220)
local clrSlotShine = Color(255, 242, 214, 55)

local function LoadMaterial(strPath, strFlags)
	local matLoaded = Material(strPath, strFlags)
	if not matLoaded or matLoaded:IsError() then return nil end
	return matLoaded
end

local matParchment = LoadMaterial("gravenmark/ui/parchment.png", "noclamp smooth")
local matWood = LoadMaterial("gravenmark/ui/wood.png", "noclamp smooth")
local matEdgeV = LoadMaterial("gravenmark/ui/edge_v.png", "smooth")
local matEdgeH = LoadMaterial("gravenmark/ui/edge_h.png", "smooth")

local function CreateThemeFont(strName, strFace, intSize, intWeight)
	surface.CreateFont(strName, {font = strFace, size = intSize, weight = intWeight, antialias = true, extended = true})
end
CreateThemeFont("UD_ThemeTitle", "Palatino Linotype", 19, 700)
CreateThemeFont("UD_ThemeTab", "Palatino Linotype", 16, 700)
CreateThemeFont("UD_ThemeButton", "Palatino Linotype", 15, 700)
CreateThemeFont("UD_ThemeHeader", "Palatino Linotype", 19, 700)
CreateThemeFont("UD_ThemeLabel", "Palatino Linotype", 15, 700)
CreateThemeFont("UD_ThemeBody", "Georgia", 15, 400)
CreateThemeFont("UD_ThemeSmall", "Georgia", 13, 400)

local function Tile(matTexture, clrFallback, x, y, w, h, clrTint, flOffset)
	if w <= 0 or h <= 0 then return end
	if matTexture then
		local flStart = flOffset or 0
		surface.SetMaterial(matTexture)
		surface.SetDrawColor(clrTint or color_white)
		surface.DrawTexturedRectUV(x, y, w, h, flStart, flStart, flStart + w / TileSize, flStart + h / TileSize)
	else
		surface.SetDrawColor(clrFallback)
		surface.DrawRect(x, y, w, h)
	end
end

function Theme.Outline(x, y, w, h, clrLine, intThick)
	surface.SetDrawColor(clrLine)
	for i = 0, (intThick or 1) - 1 do
		surface.DrawOutlinedRect(x + i, y + i, w - i * 2, h - i * 2)
	end
end

function Theme.DrawEdges(x, y, w, h, intSize, clrEdge, boolNoBottom)
	intSize = math.min(intSize, math.floor(w / 2), math.floor(h / 2))
	if intSize <= 0 then return end
	if not matEdgeV or not matEdgeH then
		surface.SetDrawColor(clrEdge.r, clrEdge.g, clrEdge.b, clrEdge.a * 0.6)
		surface.DrawOutlinedRect(x, y, w, h)
		return
	end
	surface.SetDrawColor(clrEdge)
	surface.SetMaterial(matEdgeV)
	surface.DrawTexturedRectUV(x, y, w, intSize, 0, 0, 1, 1)
	if not boolNoBottom then surface.DrawTexturedRectUV(x, y + h - intSize, w, intSize, 0, 1, 1, 0) end
	surface.SetMaterial(matEdgeH)
	surface.DrawTexturedRectUV(x, y, intSize, h, 0, 0, 1, 1)
	surface.DrawTexturedRectUV(x + w - intSize, y, intSize, h, 1, 0, 0, 1)
end

function Theme.DrawParchment(x, y, w, h, strStyle, intEdge)
	if strStyle == "inset" then
		Tile(matParchment, Theme.ParchmentDark, x, y, w, h, clrTintInset, 0.37)
		Theme.DrawEdges(x, y, w, h, intEdge or 10, clrBurnInset)
		Theme.Outline(x, y, w, h, clrInsetLine)
	elseif strStyle == "row" then
		Tile(matParchment, Theme.Parchment, x, y, w, h, clrTintRow, 0.71)
		Theme.DrawEdges(x, y, w, h, intEdge or 5, clrBurnRow)
		Theme.Outline(x, y, w, h, clrRowLine)
	else
		Tile(matParchment, Theme.Parchment, x, y, w, h, color_white, 0)
		Theme.DrawEdges(x, y, w, h, intEdge or 18, clrBurnSheet)
	end
end

function Theme.DrawWood(x, y, w, h, clrTint)
	Tile(matWood, Theme.Wood, x, y, w, h, clrTint, 0)
end

function Theme.DrawBoard(x, y, w, h, intTop)
	intTop = intTop or Theme.Rim
	local intRim = Theme.Rim
	Theme.DrawWood(x, y, w, h)
	Theme.DrawEdges(x, y, w, h, 6, clrWoodEdge)
	surface.SetDrawColor(clrShine)
	surface.DrawRect(x + 1, y + 1, w - 2, 1)
	local ix, iy, iw, ih = x + intRim, y + intTop, w - intRim * 2, h - intTop - intRim
	if iw > 0 and ih > 0 then
		Theme.DrawParchment(ix, iy, iw, ih, "sheet")
		Theme.Outline(ix - 1, iy - 1, iw + 2, ih + 2, clrGoldTrim)
	end
	Theme.Outline(x, y, w, h, clrSheetLine)
end

function Theme.DrawFrame(w, h)
	Theme.DrawBoard(0, 0, w, h, Theme.TitleHeight)
end

function Theme.DrawButton(pnl, w, h)
	local boolDisabled = pnl.IsEnabled and not pnl:IsEnabled()
	local boolDown = not boolDisabled and (pnl.Depressed or pnl.m_bSelected or (pnl.IsMenuOpen and pnl:IsMenuOpen()))
	local boolHover = not boolDisabled and pnl.Hovered
	Theme.DrawWood(0, 0, w, h)
	if boolDisabled then
		surface.SetDrawColor(clrDisabledShade)
		surface.DrawRect(0, 0, w, h)
	elseif boolDown then
		surface.SetDrawColor(clrDownShade)
		surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(clrShadowLine)
		surface.DrawRect(1, 1, w - 2, 1)
	else
		if boolHover then
			surface.SetDrawColor(clrHoverLight)
			surface.DrawRect(0, 0, w, h)
		end
		surface.SetDrawColor(clrShine)
		surface.DrawRect(1, 1, w - 2, 1)
		surface.SetDrawColor(clrShadowLine)
		surface.DrawRect(1, h - 2, w - 2, 1)
	end
	Theme.Outline(0, 0, w, h, boolHover and Theme.GoldBright or clrGoldDim)
end

function Theme.DrawTab(pnl, w, h, boolActive)
	if boolActive then
		local intTall = math.max(h - 8 + Theme.Rim, 1)
		Theme.DrawWood(0, 0, w, intTall)
		surface.SetDrawColor(clrHoverLight)
		surface.DrawRect(0, 0, w, intTall)
		surface.SetDrawColor(Theme.Gold)
		surface.DrawRect(0, 0, w, 2)
		surface.SetDrawColor(clrSheetLine)
		surface.DrawRect(0, 0, 1, intTall)
		surface.DrawRect(w - 1, 0, 1, intTall)
	else
		Theme.DrawWood(0, 3, w, h - 3)
		surface.SetDrawColor(pnl.Hovered and clrDownShade or clrDisabledShade)
		surface.DrawRect(0, 3, w, h - 3)
		Theme.Outline(0, 3, w, h - 2, clrSheetLine)
	end
end

function Theme.DrawBar(x, y, w, h, flFraction, clrFill)
	Theme.DrawParchment(x, y, w, h, "inset", 3)
	local intFill = math.floor((w - 2) * math.Clamp(flFraction or 0, 0, 1))
	if intFill > 0 then
		surface.SetDrawColor(clrFill or Theme.BarFill)
		surface.DrawRect(x + 1, y + 1, intFill, h - 2)
		surface.SetDrawColor(clrShine)
		surface.DrawRect(x + 1, y + 1, intFill, math.floor((h - 2) / 2))
	end
	Theme.Outline(x, y, w, h, clrInsetLine)
end

function Theme.DrawSlot(w, h)
	surface.SetDrawColor(clrSlotFill)
	surface.DrawRect(0, 0, w, h)
	Theme.DrawEdges(0, 0, w, h, 6, clrSlotEdge)
end

function Theme.DrawSlotBorder(w, h)
	Theme.Outline(0, 0, w, h, clrSlotLine)
	surface.SetDrawColor(clrSlotShine)
	surface.DrawOutlinedRect(1, 1, w - 2, h - 2)
end

function Theme.DrawLine(x1, y1, x2, y2, flThickness, clrLine)
	local dx, dy = x2 - x1, y2 - y1
	local flLength = math.sqrt(dx * dx + dy * dy)
	if flLength < 1 then return end
	local nx, ny = -dy / flLength * flThickness / 2, dx / flLength * flThickness / 2
	surface.SetDrawColor(clrLine)
	draw.NoTexture()
	surface.DrawPoly({
		{x = x1 - nx, y = y1 - ny},
		{x = x2 - nx, y = y2 - ny},
		{x = x2 + nx, y = y2 + ny},
		{x = x1 + nx, y = y1 + ny},
	})
end

function Theme.DrawTriangle(x1, y1, x2, y2, x3, y3, clrFill)
	if (x2 - x1) * (y3 - y1) - (y2 - y1) * (x3 - x1) < 0 then
		x2, y2, x3, y3 = x3, y3, x2, y2
	end
	surface.SetDrawColor(clrFill)
	draw.NoTexture()
	surface.DrawPoly({{x = x1, y = y1}, {x = x2, y = y2}, {x = x3, y = y3}})
end

local function DrawArrow(w, h, strDir, clrFill)
	local cx, cy, s = w / 2, h / 2, math.max(math.min(w, h) / 4, 2)
	if strDir == "up" then
		Theme.DrawTriangle(cx, cy - s * 0.7, cx + s, cy + s * 0.6, cx - s, cy + s * 0.6, clrFill)
	elseif strDir == "down" then
		Theme.DrawTriangle(cx - s, cy - s * 0.6, cx + s, cy - s * 0.6, cx, cy + s * 0.7, clrFill)
	elseif strDir == "left" then
		Theme.DrawTriangle(cx - s * 0.7, cy, cx + s * 0.6, cy - s, cx + s * 0.6, cy + s, clrFill)
	else
		Theme.DrawTriangle(cx - s * 0.6, cy - s, cx + s * 0.7, cy, cx - s * 0.6, cy + s, clrFill)
	end
end

local function DrawArrowButton(pnl, w, h, strDir)
	Theme.DrawButton(pnl, w, h)
	DrawArrow(w, h, strDir, pnl.Hovered and Theme.GoldBright or Theme.TextOnWood)
end

Theme.Sounds = {
	page = {"gravenmark/ui/page_1.wav", "gravenmark/ui/page_2.wav", "gravenmark/ui/page_3.wav"},
	quill = {"gravenmark/ui/quill_1.wav", "gravenmark/ui/quill_2.wav", "gravenmark/ui/quill_3.wav"},
	seal = {"gravenmark/ui/seal_1.wav"},
	tap = {"gravenmark/ui/tap_1.wav", "gravenmark/ui/tap_2.wav"},
	hover = {"gravenmark/ui/hover_1.wav", "gravenmark/ui/hover_2.wav"},
	knock = {"gravenmark/ui/knock_1.wav"},
	discover = {"gravenmark/ui/discover_1.wav", "gravenmark/ui/discover_2.wav"},
}
Theme.SoundGap = {page = 0.15, quill = 0.3, seal = 0.5, tap = 0.05, hover = 0.06, knock = 0.15, discover = 2}

local SoundExists = {}
local SoundLastPlayed = {}
function Theme.PlaySound(strKind)
	local tblSounds = Theme.Sounds[strKind]
	if not tblSounds or #tblSounds == 0 then return end
	local flNow = RealTime()
	if (SoundLastPlayed[strKind] or 0) + (Theme.SoundGap[strKind] or 0.05) > flNow then return end
	SoundLastPlayed[strKind] = flNow
	local strSound = tblSounds[math.random(#tblSounds)]
	if SoundExists[strSound] == nil then SoundExists[strSound] = file.Exists("sound/" .. strSound, "GAME") end
	if SoundExists[strSound] then surface.PlaySound(strSound) end
end

function Theme.Query(strText, strTitle, strYes, fncYes, strNo, fncNo)
	local Frame = CreateGenericFrame(strTitle or "", false, true)
	Frame:SetSize(360, 126)
	Frame:Center()
	Frame:MakePopup()
	local Label = vgui.Create("DLabel", Frame)
	Label:SetPos(12, 32)
	Label:SetSize(336, 50)
	Label:SetFont("UD_ThemeBody")
	Label:SetTextColor(Theme.Ink)
	Label:SetWrap(true)
	Label:SetContentAlignment(5)
	Label:SetText(strText or "")
	local YesButton = CreateGenericButton(Frame, strYes or "Yes")
	YesButton:SetPos(12, 90)
	YesButton:SetSize(162, 24)
	YesButton.DoClick = function()
		Frame:Close()
		if fncYes then fncYes() end
	end
	local NoButton = CreateGenericButton(Frame, strNo or "No")
	NoButton:SetPos(186, 90)
	NoButton:SetSize(162, 24)
	NoButton.DoClick = function()
		Frame:Close()
		if fncNo then fncNo() end
	end
	return Frame
end

local SKIN = {}
SKIN.PrintName = "Gravenmark"
SKIN.Author = "The Gravenmark Saga"
SKIN.DermaVersion = 1

local DefaultSkin = derma.GetNamedSkin("Default")
SKIN.Colours = DefaultSkin and DefaultSkin.Colours and table.Copy(DefaultSkin.Colours) or {}
SKIN.Colours.Window = SKIN.Colours.Window or {}
SKIN.Colours.Window.TitleActive = Theme.TextOnWood
SKIN.Colours.Window.TitleInactive = Theme.TextOnWoodDim
SKIN.Colours.Button = {Normal = Theme.TextOnWood, Hover = Theme.GoldBright, Down = Theme.TextOnWoodDim, Disabled = Theme.TextOnWoodDim}
SKIN.Colours.Combo = {Normal = Theme.TextOnWood, Hover = Theme.GoldBright, Down = Theme.TextOnWoodDim, Disabled = Theme.TextOnWoodDim}
SKIN.Colours.Tab = {
	Active = {Normal = Theme.GoldBright, Hover = Theme.GoldBright, Down = Theme.GoldBright, Disabled = Theme.TextOnWoodDim},
	Inactive = {Normal = Theme.TextOnWoodDim, Hover = Theme.TextOnWood, Down = Theme.TextOnWood, Disabled = Theme.TextOnWoodDim},
}
SKIN.Colours.Label = {Default = Theme.Ink, Bright = Theme.TextOnWood, Dark = Theme.Ink, Highlight = Theme.InkRed}
SKIN.Colours.TooltipText = Theme.Ink

SKIN.colTextEntryText = Theme.Ink
SKIN.colTextEntryTextHighlight = Theme.Gold
SKIN.colTextEntryTextCursor = Theme.Ink
SKIN.colTextEntryTextPlaceholder = Theme.InkFaint

function SKIN:PaintFrame(panel, w, h)
	if panel.m_bBackgroundBlur then Derma_DrawBackgroundBlur(panel, panel.m_fCreateTime) end
	Theme.DrawFrame(w, h)
end

function SKIN:PaintPanel(panel, w, h)
	if not panel.m_bBackground then return end
	if panel.m_bgColor then
		surface.SetDrawColor(panel.m_bgColor)
		surface.DrawRect(0, 0, w, h)
		return
	end
	Theme.DrawParchment(0, 0, w, h, "inset")
end

function SKIN:PaintButton(panel, w, h)
	if not panel.m_bBackground then return end
	Theme.DrawButton(panel, w, h)
end

function SKIN:PaintPropertySheet(panel, w, h)
	local ActiveTab = panel:GetActiveTab()
	local intOffset = IsValid(ActiveTab) and (ActiveTab:GetTall() - 8) or 0
	Theme.DrawBoard(0, intOffset, w, h - intOffset)
end

function SKIN:PaintTab(panel, w, h)
	Theme.DrawTab(panel, w, h, panel:IsActive())
end

function SKIN:PaintWindowCloseButton(panel, w, h)
	if not panel.m_bBackground then return end
	local x, y, bw, bh = 6, 4, w - 12, h - 8
	Theme.DrawWood(x, y, bw, bh)
	surface.SetDrawColor(panel.Depressed and clrDisabledShade or clrDownShade)
	surface.DrawRect(x, y, bw, bh)
	local clrMark = panel.Hovered and Theme.GoldBright or Theme.TextOnWood
	Theme.Outline(x, y, bw, bh, panel.Hovered and Theme.GoldBright or clrGoldDim)
	local cx, cy, s = x + bw / 2, y + bh / 2, 3.5
	Theme.DrawLine(cx - s, cy - s, cx + s, cy + s, 2, clrMark)
	Theme.DrawLine(cx - s, cy + s, cx + s, cy - s, 2, clrMark)
end

function SKIN:PaintWindowMinimizeButton(panel, w, h) end
function SKIN:PaintWindowMaximizeButton(panel, w, h) end

function SKIN:PaintVScrollBar(panel, w, h)
	surface.SetDrawColor(clrScrollTrack)
	surface.DrawRect(0, 0, w, h)
end

function SKIN:PaintHScrollBar(panel, w, h)
	surface.SetDrawColor(clrScrollTrack)
	surface.DrawRect(0, 0, w, h)
end

function SKIN:PaintScrollBarGrip(panel, w, h)
	Theme.DrawButton(panel, w, h)
end

function SKIN:PaintButtonUp(panel, w, h) DrawArrowButton(panel, w, h, "up") end
function SKIN:PaintButtonDown(panel, w, h) DrawArrowButton(panel, w, h, "down") end
function SKIN:PaintButtonLeft(panel, w, h) DrawArrowButton(panel, w, h, "left") end
function SKIN:PaintButtonRight(panel, w, h) DrawArrowButton(panel, w, h, "right") end

function SKIN:PaintTextEntry(panel, w, h)
	if panel.m_bBackground then
		Theme.DrawParchment(0, 0, w, h, "row", 3)
		if panel:HasFocus() then Theme.Outline(0, 0, w, h, Theme.Gold) end
	end
	local boolBackground = panel.m_bBackground
	local BaseSkin = derma.GetNamedSkin("Default")
	panel.m_bBackground = false
	if BaseSkin and BaseSkin.PaintTextEntry then
		BaseSkin.PaintTextEntry(self, panel, w, h)
	else
		panel:DrawTextEntryText(panel:GetTextColor(), panel:GetHighlightColor(), panel:GetCursorColor())
	end
	panel.m_bBackground = boolBackground
end

function SKIN:PaintComboBox(panel, w, h)
	Theme.DrawButton(panel, w, h)
	local boolEnabled = not panel.IsEnabled or panel:IsEnabled()
	panel:SetTextColor(not boolEnabled and Theme.TextOnWoodDim or panel.Hovered and Theme.GoldBright or Theme.TextOnWood)
end

function SKIN:PaintComboDownArrow(panel, w, h)
	local Combo = panel.ComboBox
	DrawArrow(w, h, "down", IsValid(Combo) and Combo.Hovered and Theme.GoldBright or Theme.TextOnWood)
end

function SKIN:PaintMenu(panel, w, h)
	Theme.DrawParchment(0, 0, w, h, "row")
	if panel.GetDrawColumn and panel:GetDrawColumn() then
		surface.SetDrawColor(clrRowLine)
		surface.DrawRect(24, 2, 1, h - 4)
	end
	Theme.Outline(0, 0, w, h, clrSheetLine)
end

function SKIN:PaintMenuOption(panel, w, h)
	local boolHighlight = panel.m_bBackground and (panel.Hovered or panel.Highlight)
	if boolHighlight then
		Theme.DrawWood(1, 0, w - 2, h)
		surface.SetDrawColor(clrHoverLight)
		surface.DrawRect(1, 0, w - 2, h)
	end
	panel:SetTextColor(boolHighlight and Theme.TextOnWood or Theme.Ink)
	if panel.GetChecked and panel:GetChecked() then
		local clrMark = boolHighlight and Theme.TextOnWood or Theme.Ink
		Theme.DrawLine(7, h / 2, 10, h / 2 + 4, 2, clrMark)
		Theme.DrawLine(10, h / 2 + 4, 17, h / 2 - 4, 2, clrMark)
	end
end

function SKIN:PaintMenuSpacer(panel, w, h)
	surface.SetDrawColor(clrRowLine)
	surface.DrawRect(0, 0, w, h)
end

function SKIN:PaintMenuRightArrow(panel, w, h)
	DrawArrow(w, h, "right", Theme.Ink)
end

function SKIN:PaintTooltip(panel, w, h)
	Theme.DrawParchment(0, 0, w, h, "row", 6)
	Theme.Outline(0, 0, w, h, clrSheetLine)
end

function SKIN:PaintListView(panel, w, h)
	if not panel.m_bBackground then return end
	Theme.DrawParchment(0, 0, w, h, "inset")
end

function SKIN:PaintListViewLine(panel, w, h)
	if panel:IsSelected() then
		Theme.DrawWood(0, 0, w, h)
		surface.SetDrawColor(clrHoverLight)
		surface.DrawRect(0, 0, w, h)
	elseif panel.Hovered then
		surface.SetDrawColor(Theme.HoverShade)
		surface.DrawRect(0, 0, w, h)
	elseif panel.m_bAlt then
		surface.SetDrawColor(Theme.StripeShade)
		surface.DrawRect(0, 0, w, h)
	end
end

function SKIN:PaintCheckBox(panel, w, h)
	Theme.DrawParchment(0, 0, w, h, "row", 2)
	Theme.Outline(0, 0, w, h, clrInsetLine)
	if panel:GetChecked() then
		local clrMark = (panel.IsEnabled and not panel:IsEnabled()) and Theme.InkFaint or Theme.Ink
		Theme.DrawLine(3, h * 0.55, w * 0.42, h - 3.5, 2, clrMark)
		Theme.DrawLine(w * 0.42, h - 3.5, w - 3, 3, 2, clrMark)
	end
end

function SKIN:PaintNumSlider(panel, w, h)
	surface.SetDrawColor(clrInsetLine)
	surface.DrawRect(8, math.floor(h / 2) - 1, w - 16, 2)
	local intNotches = panel.GetNotches and panel:GetNotches()
	if intNotches and intNotches > 0 then
		local flSpace = (w - 16) / intNotches
		surface.SetDrawColor(clrRowLine)
		for i = 0, intNotches do
			surface.DrawRect(8 + math.Round(flSpace * i), math.floor(h / 2) + 4, 1, 4)
		end
	end
end

function SKIN:PaintSlider(panel, w, h)
	self:PaintNumSlider(panel, w, h)
end

function SKIN:PaintSliderKnob(panel, w, h)
	Theme.DrawButton(panel, w, h)
end

derma.DefineSkin("Gravenmark", "Parchment and wood for The Gravenmark Saga", SKIN)

function GM:ForceDermaSkin()
	return "Gravenmark"
end

do
	local tblTooltip = vgui.GetControlTable and vgui.GetControlTable("DTooltip")
	if tblTooltip and not tblTooltip.UD_ThemeFont then
		tblTooltip.UD_ThemeFont = true
		local fncInit = tblTooltip.Init
		tblTooltip.Init = function(self, ...)
			if fncInit then fncInit(self, ...) end
			self:SetFont("UD_ThemeSmall")
		end
	end
end
