local Spacing = 5
PANEL = {}
function PANEL:Init()
	self.OptionsList = CreateGenericList(self, Spacing, false, true)
	self.SecondaryOptionsList = CreateGenericList(self, Spacing, false, true)
	self:LoadOptions()
end

function PANEL:PerformLayout()
	self.OptionsList:SetSize((self:GetWide() / 2) - (Spacing / 2), self:GetTall())
	self.SecondaryOptionsList:SetPos((self:GetWide() / 2) + (Spacing / 2), 0)
	self.SecondaryOptionsList:SetSize((self:GetWide() / 2) - (Spacing / 2), self:GetTall())
end

function PANEL:LoadOptions()
	self.OptionsList:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", "Camera Options", Theme.Ink))
	self.OptionsList:AddItem(CreateGenericSlider(nil, "Camera Distance", 50, 200, 0, "ud_cameradistance"))
	self.OptionsList:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", "HUD Options", Theme.Ink))
	self.OptionsList:AddItem(CreateGenericCheckbox(nil, "Show HUD", "ud_showhud"))
	self.OptionsList:AddItem(CreateGenericCheckbox(nil, "Show Crosshair", "ud_showcrosshair"))
	self.OptionsList:AddItem(CreateGenericSlider(nil, "Crosshair Prongs", 2, 5, 0, "ud_crosshairprongs"))
	self.OptionsList:AddItem(CreateGenericCheckbox(nil, "Show Minimap", "ud_showminimap"))
	self.OptionsList:AddItem(CreateGenericCheckbox(nil, "Show zone names", "ud_zonetitles"))
	self.SecondaryOptionsList:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", "World", Theme.Ink))
	self.SecondaryOptionsList:AddItem(CreateGenericCheckbox(nil, "Carry a light at night", "ud_lantern"))
end
vgui.Register("optionstab", PANEL, "Panel")


