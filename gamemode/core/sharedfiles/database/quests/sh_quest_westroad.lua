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

local OnMap = game.GetMap() == "rp_bremergard_forest"

local Quest = NewQuest("quest_bryn_riders", "Riders in the Valley", 17, "quest_dm_blackjory",
	"Varne's new blade? He said you'd turn up. Maren lets me share her fire. I'm meant to hold the mine road for the levy, and I've a pot of beans to do it with. Every morning Morvaine's outriders ride down the valley to count us. I'd like them to stop counting. Six outriders. You'll find them just west of here, down the valley.",
	"Six fewer, and nobody came to count us this morning. Take this helm. Its last owner went home to Dunmarrow and won't be needing it.")
Quest.Kill = {morvaine_outrider = 6}
Quest.GainedExp = GM:GetQuestExp(17, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_helm", 17)] = 1, money = GM:GetQuestMoney(17, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_westroad", "The West Road", 18, "quest_bryn_riders",
	"Over the ridge west of here, Morvaine has built a checkpoint across the West Road. Every cart bound for River Watch gets stopped and searched there, ours included. Go up and take a look at it. Then kill four of their soldiers, so they know someone's been looking.",
	"Tents, a brazier, archers on the bank and a sergeant who shouts. That's a garrison, not a toll post. Casimir means to stay. Take this spear. A levyman can hold a road with one, if he's stubborn enough.")
Quest.Kill = {morvaine_soldier = 4}
Quest.TurnInNPC = "quest_bryn"
if OnMap then
	Quest.Route = {
		{Text = "Climb the ridge across the valley", Position = Vector(7900, -5500, -460), Radius = 450},
		{Text = "Look over the West Road checkpoint", Position = Vector(7300, -4900, -560), Radius = 450},
	}
end
Quest.GainedExp = GM:GetQuestExp(18, "side")
Quest.GainedItems = {[GM:GetQuestGear("spear", 18)] = 1, food_trailrations = 2, money = GM:GetQuestMoney(18, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_horns", "Horns on the West Road", 20, "quest_bryn_westroad",
	"The wardens and archers at the checkpoint carry signal horns. One blast and the lighthouse hears it, and the outpost sends men down the road. Bring me four horns. A checkpoint that can't call for help is just some tents with soldiers in them.",
	"Four horns. I'm tempted to blow one just to watch them run about. Take the shoulder guards. They're better than what you've got on.")
Quest.ObtainItems = {dm_signal_horn = 4}
Quest.GainedExp = GM:GetQuestExp(20, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_shoulder", 20)] = 1, money = GM:GetQuestMoney(20, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_redhal", "Red Hal", 21, "quest_bryn_westroad",
	"Red Hal calls himself Hill-Captain of the Gallows Company. He sits on the north side of Deserters' Hill with his sellswords and takes a toll off every levy cart on the valley road, in silver or in blood. Varne can't spare men for him. I can spare you. Kill Red Hal, and four of his sellswords.",
	"Red Hal's dead? Then the valley road is ours again, for a while. He had levy silver in his purse, restamped with a gallows. Somebody taught him that trick. Take these boots from the levy stores. You'll be doing a lot more walking before this is done.")
Quest.Kill = {bandit_redhal = 1, bandit_sellsword = 4}
Quest.GainedExp = GM:GetQuestExp(21, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_boots", 21)] = 1, money = GM:GetQuestMoney(21, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_brask", "The Warden of the West Road", 24, "quest_bryn_horns",
	"The checkpoint belongs to Sergeant Odo Brask. He calls himself the Warden of the West Road, and he hangs anyone who argues with him over the toll. He stands at the north end of the camp, behind his wardens. Kill him, and bring me any orders he carries. I want to know who he answers to.",
	"'Search every cart for Kaelmoor seals. Anything bearing Lord Aldric's mark goes to Hallowgate unopened.' So the king is watching his own vassal. Lord Ulric should see this before his nephew does. Take the sword. Brask won't miss it.")
Quest.Kill = {morvaine_roadsergeant = 1}
Quest.ObtainItems = {dm_road_orders = 1}
Quest.GainedExp = GM:GetQuestExp(24, "side")
Quest.GainedItems = {[GM:GetQuestGear("sword", 24)] = 1, money = GM:GetQuestMoney(24, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_knoll", "Smoke on the Knoll", 25, "quest_bryn_redhal",
	"Red Hal's men didn't scatter when he died. They went up the knoll south-west of here, the high ground where the old levy used to hang thieves. Now there's smoke up there every night, and crossbowmen along the edge watching the valley road. Take the north path up and kill four crossbowmen.",
	"Four. They'll put more on the edge, but they'll think about it first. Take this axe. One of them dropped it on his way down.")
Quest.Kill = {bandit_crossbowman = 4}
Quest.TurnInNPC = "quest_bryn"
if OnMap then
	Quest.Route = {
		{Text = "Take the north path up Hangman's Knoll", Position = Vector(7000, -6900, -50), Radius = 450},
	}
end
Quest.GainedExp = GM:GetQuestExp(25, "side")
Quest.GainedItems = {[GM:GetQuestGear("axe", 25)] = 1, money = GM:GetQuestMoney(25, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_pay", "The Levy's Pay", 26, "quest_bryn_knoll",
	"The last pay wagon for Varne's camp never got there. The Company took it, silver and all, and carried it up the knoll. They'll have split it into their chests by now. Search the chests up there and bring me three paybags with the levy seal still on them. Use a chest and wait while you dig through it. Varne's recruits haven't been paid in two months.",
	"Three bags, seals unbroken. Varne's recruits will get their pay, and they'll never know who to thank. I'll tell them. Take a share, and this bow. You've earned both.")
Quest.ObtainItems = {dm_levy_pay = 3}
Quest.GainedExp = GM:GetQuestExp(26, "side")
Quest.GainedItems = {[GM:GetQuestGear("bow", 26)] = 1, money = GM:GetQuestMoney(26, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_hangman", "The Hangman", 28, "quest_bryn_pay",
	"The one in charge up there is Gib Rook. They call him the Hangman, because he hanged two of my levymen on the knoll and left them for the crows. He keeps his cutthroats close, at the south end. Kill him, and three of his cutthroats. Then I can cut my men down and bury them.",
	"It's done, then. I've buried Aldo and Pell under the oak at the foot of the knoll. Take the chest piece, and go back to Lord Ulric. He'll have harder work for you than mine, and you're ready for it.")
Quest.Kill = {bandit_hangman = 1, bandit_cutthroat = 3}
Quest.GainedExp = GM:GetQuestExp(28, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_chest", 28)] = 1, money = GM:GetQuestMoney(28, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_bryn_greyrun", "The Grey Run", 35, "quest_bryn_hangman",
	"Lord Ulric keeping you busy? I've one more job for you, and it isn't the Company this time. The levy's meat used to come off the Grey Run, the open ground north of Morvaine's outpost. Deer, boar, and the odd stray cow nobody asked about. The wolves have it now, led by a dire wolf twice the size of the rest, and Varne's foragers came back from their last trip two men short. Kill six of the grey wolves, and the dire wolf that leads them.",
	"Six, and the big one. Varne will pretend he isn't pleased, and then he'll make sure he eats first. Take the maul from the levy stores. Nobody here can lift it but you.")
Quest.Kill = {animal_wolf = 6, animal_direwolf = 1}
Quest.GainedExp = GM:GetQuestExp(35, "side")
Quest.GainedItems = {[GM:GetQuestGear("hammer", 35)] = 1, money = GM:GetQuestMoney(35, "side")}
Register.Quest(Quest)
