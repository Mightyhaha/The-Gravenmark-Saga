local FAQ = {}
PANEL = {}
function PANEL:Init()
	self.HelpList = CreateGenericList(self, 2, false, true)
	self:CreateHelp()
	self:LoadHelp()
end

function PANEL:PerformLayout()
	self.HelpList:SetSize(self:GetWide(), self:GetTall())
end

function PANEL:CreateHelp()
	local s = GAMEMODE.Author
	s = s:gsub("Polkm, ", "")
	FAQ[1] = {Text = "What is this?", Color = Theme.Ink}
	FAQ[2] = {Text = "This is a gamemode called underdone, It's an RPG by @Polkm, refurbished by " .. s .. ".", Color = Theme.InkSoft}
	FAQ[3] = {Text = "What do I do?", Color = Theme.Ink}
	FAQ[4] = {Text = "You can do many things in underdone, such as doing quests, killing npcs, and collecting rare items. Play it as you would an normal RPG.", Color = Theme.InkSoft}
	FAQ[5] = {Text = "How do I get money?", Color = Theme.Ink}
	FAQ[7] = {Text = "Unlike some other gamemodes you might be famillar with underdone does not jsut give you money, You are expected to earn it through quests, selling items, and picking up droped items.", Color = Theme.InkSoft}
	FAQ[8] = {Text = "How do I open the Inventory?", Color = Theme.Ink}
	FAQ[9] = {Text = "To open your main menu containing the inventory and skills and players tabs press and hold the Q button, as you would in sandbox.", Color = Theme.InkSoft}
	FAQ[10] = {Text = "How do I use my Skill Points?", Color = Theme.Ink}
	FAQ[11] = {Text = "Open the main menu (see above) and go to the Skills tab. The tree has six linked columns, and new rows unlock as you level up. Skills with a pulsing gold border can be learned: click one to spend a point. You get one point per level and a bonus point every 10 levels. Forget skills gives every point back for a fee.", Color = Theme.InkSoft}
end

function PANEL:LoadHelp()
	self.HelpList:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", "Welcome to The Gravenmark Saga", Theme.Ink))
	for _, TextInfo in pairs(FAQ) do
		self.HelpList:AddItem(CreateGenericLabel(nil, nil, TextInfo.Text, TextInfo.Color))
	end
end
vgui.Register("helptab", PANEL, "Panel")
