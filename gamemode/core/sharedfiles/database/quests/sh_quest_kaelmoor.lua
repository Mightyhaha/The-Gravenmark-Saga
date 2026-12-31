local function NewQuest(Name, PrintName, Level, QuestNeeded, Story, TurnInStory)
	local Quest = {}
	Quest.Name = Name
	Quest.PrintName = PrintName
	Quest.Level = Level
	Quest.QuestNeeded = QuestNeeded
	Quest.Story = Story
	Quest.TurnInStory = TurnInStory
	return Quest
end

local Quest = NewQuest("quest_aldric_knives", "Knives in the Dark", 78, "quest_halvard_aldric",
	"The Company lost its master when Thorne died, and the man who took his place hires cutthroats instead of knights. They're cheaper, and quieter. They've been killing my levymen in their bedrolls. Kill eight of them. Kaelmoor will report it to Hallowgate as a great victory for the crown. You won't be in the report.",
	"Eight. My levy will sleep tonight. Casimir will get a very dull letter about it, which is the only kind of letter he trusts.")
Quest.Kill = {bandit_cutthroat = 8}
Quest.GainedExp = GM:GetQuestExp(78, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(78, "side"), [GM:GetQuestGear("spear", 78)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_aldric_bolts", "Bolts from the Treeline", 80, "quest_aldric_knives",
	"Someone sold the Company crossbows. Good ones, Morvaine-made. Their bowmen sit in the Hideout and shoot anyone who comes up the road, my wagons included. Kill six of the crossbowmen. Don't bring me their crossbows. I don't want to know whose they were.",
	"Six. My levy pulled no bolts out of the wagons this morning. That is the number I prefer.")
Quest.Kill = {bandit_crossbowman = 6}
Quest.GainedExp = GM:GetQuestExp(80, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(80, "side"), [GM:GetQuestGear("slot_offhand", 80)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_aldric_tally", "The Company's Tally", 82, "quest_aldric_bolts",
	"The Company keeps its accounts on tally-sticks, one notch for every cart it stops. My grain wagons are on those sticks, and so are carts I can't account for. Bring me six tally-sticks from the Company's men. I want to know what else they've been taking off the north road.",
	"Grain. Grain. Kaelmoor cloth. And here, eleven carts marked with a cross, the same mark every time. The Company doesn't rob those carts. It guards them. I'd like to know what a thief thinks is worth guarding.")
Quest.ObtainItems = {dm_gallows_tally = 6}
Quest.GainedExp = GM:GetQuestExp(82, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(82, "side"), [GM:GetQuestGear("slot_waist", 82)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_aldric_council", "Three Seats", 83, "quest_aldric_tally",
	"The writ you carried named the day of the Council's first sitting, and Grell signed it. Kaelmoor was to bring the seals: three rings cut by my own jeweller, one for each lord. Three seats, and no throne. The wagon carrying them never reached this camp. Crane's cutthroats were seen sharing out its cargo in the Hideout. To a thief, those are three gold rings. To Casimir, they are a conspiracy with a seal on it. Find the jeweller's casket.",
	"The casket, and my wax still on it. My uncle's ring, Grell's and mine. Grell will say his is the smallest. The jeweller cut a fourth, in case one of us was dead before the sitting. None of us is, yet. Keep it. The Council will need someone who can walk into a room without being announced.")
Quest.ObtainItems = {dm_council_casket = 1}
Quest.GainedExp = GM:GetQuestExp(83, "side")
Quest.GainedItems = {ring_reward_council = 1, money = GM:GetQuestMoney(83, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_aldric_gallowsmaster", "The Gallowsmaster", 85, "quest_aldric_tally",
	"His name is Jasper Crane. He was Thorne's hangman, and when Thorne died he took the Company the way he took everything else: by being the last man standing near the rope. He keeps his headsmen close, on the east side of the Hideout. Kill three of them, and then kill Crane. Kaelmoor will tell Casimir it was a Kaelmoor blade. I'll know it wasn't.",
	"Crane is dead, and the Company has no one left who can count. Casimir will thank me in writing. He thanked me once before, in person, when I taught his son to fight. It was the coldest thing anyone has ever said to me.")
Quest.Kill = {bandit_headsman = 3, bandit_gallowsmaster = 1}
Quest.GainedExp = GM:GetQuestExp(85, "main")
Quest.GainedItems = {[GM:GetQuestGear("axe", 85)] = 1, money = GM:GetQuestMoney(85, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_aldric_deadcarts", "Carts of the Dead", 88, "quest_aldric_gallowsmaster",
	"Crane kept a ledger. Most of it is debts. The last pages are the carts with the cross, and now I know what they carried: the dead. Fresh graves dug up all over Dunmarrow, and the bodies carted west to the old graveyard beyond my uncle's camp. Somebody there pays well for corpses. Take the ledger to Lord Ulric. A letter from Kaelmoor is a letter Casimir's men might open. You, they won't.",
	"Graves robbed across Dunmarrow, and the bodies sold. My people's dead, sold by the cartload. Edda at the barrows has been telling me for a year that something wakes the dead faster than they can be put down, and I thought she was an old woman afraid of the dark. Rest, and sharpen your blade. When we go to that graveyard, we go in force.")
Quest.StartingItems = {dm_gallows_ledger = 1}
Quest.ObtainItems = {dm_gallows_ledger = 1}
Quest.TurnInNPC = "quest_ulric"
Quest.GainedExp = GM:GetQuestExp(88, "main")
Quest.GainedItems = {[GM:GetQuestGear("slot_chest", 88)] = 1, money = GM:GetQuestMoney(88, "main")}
Register.Quest(Quest)
