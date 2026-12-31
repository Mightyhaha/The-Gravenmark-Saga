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
	local strAbilityKey = string.upper(input.LookupBinding("impulse 100") or "F")
	local strMapKey = string.upper(GetConVarString("ud_worldmapkey") ~= "" and GetConVarString("ud_worldmapkey") or "M")
	FAQ = {
		{Text = "What is this?", Color = Theme.Ink, Font = "UD_ThemeLabel"},
		{Text = "The Gravenmark Saga is a medieval RPG for Garry's Mod, built on Underdone by Polkm. Level up to 150, take quests from the people of the realm, hunt beasts and bosses, and gather, craft and trade along the way.", Color = Theme.InkSoft},
		{Text = "Controls", Color = Theme.Ink, Font = "UD_ThemeLabel"},
		{Text = "Q (hold): main menu with your inventory, character, skills, quests and players.", Color = Theme.InkSoft},
		{Text = "1 to 9: use the item in that hotbar slot. Drag items from your inventory onto the hotbar. Right-click a slot to clear it.", Color = Theme.InkSoft},
		{Text = strMapKey .. ": world map.", Color = Theme.InkSoft},
		{Text = strAbilityKey .. ": use your capstone ability, once you have learned one.", Color = Theme.InkSoft},
		{Text = "E: talk to people, loot, mine ore and fish (look at water).", Color = Theme.InkSoft},
		{Text = "F1: this help. F3: show or hide the mouse cursor.", Color = Theme.InkSoft},
		{Text = "How do I get money?", Color = Theme.Ink, Font = "UD_ThemeLabel"},
		{Text = "Nobody hands you denars. Earn them from quests, by selling items to shopkeepers and by picking up what enemies drop.", Color = Theme.InkSoft},
		{Text = "How do I use my skill points?", Color = Theme.Ink, Font = "UD_ThemeLabel"},
		{Text = "Open the main menu and go to the Skills tab. The tree has six linked columns, and new rows unlock as you level up. Skills with a pulsing gold border can be learned: click one to spend a point, or shift-click to buy every rank you can afford. You get one point per level and a bonus point every 10 levels. Forget skills gives every point back for a fee.", Color = Theme.InkSoft},
		{Text = "Trading tips", Color = Theme.Ink, Font = "UD_ThemeLabel"},
		{Text = "In a shop or bank, shift+double-click an item to move the whole stack, or right-click it for Sell All, Deposit All or Withdraw All. Selling rare gear asks you to confirm first.", Color = Theme.InkSoft},
	}
end

function PANEL:LoadHelp()
	self.HelpList:AddItem(CreateGenericLabel(nil, "UD_ThemeHeader", "Welcome to The Gravenmark Saga", Theme.Ink))
	for _, TextInfo in ipairs(FAQ) do
		self.HelpList:AddItem(CreateGenericLabel(nil, TextInfo.Font, TextInfo.Text, TextInfo.Color))
	end
end
vgui.Register("helptab", PANEL, "Panel")
