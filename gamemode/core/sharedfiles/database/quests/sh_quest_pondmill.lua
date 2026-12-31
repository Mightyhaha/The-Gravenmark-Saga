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

local Quest = NewQuest("quest_ulric_grell", "A Lord Out of Doors", 110, "quest_ulric_sexton",
	"Grell has left Vestergrim. In person, with his household knights and his banner, and he's camped on the high ground above Pond Mill. Casimir's King's Hand have taken the old sawmill down there. They're the king's own questioners, sent to find out who feeds Dunmarrow, and they're closer than they've ever been. If one of them sees Vestergrim's colours at Pond Mill, Casimir has his proof, and Vestergrim burns. Take Grell this letter. It asks him to furl his banner and go home. He won't. So stay with him, and do what he wants done, as a Dunmarrow outlaw and nobody else's man.",
	"Ulric writes to me like a nursemaid to a boy with a stick. 'Furl the banner.' I carried that banner before he could grow a beard. Still, he sent me a sword arm instead of a sermon, which is more than I expected. Stay. The Hand is down there, and Vestergrim has a long memory.")
Quest.StartingItems = {dm_grell_letter = 1}
Quest.ObtainItems = {dm_grell_letter = 1}
Quest.TurnInNPC = "quest_grell"
if game.GetMap() == "rp_bremergard_forest" then
	Quest.Route = {
		{Text = "Find Lord Grell's camp on the high ground north-east of Pond Mill", Position = Vector(-11264, -9216, -512), Radius = 450},
	}
end
Quest.GainedExp = GM:GetQuestExp(110, "main")
Quest.GainedItems = {money = GM:GetQuestMoney(110, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_enforcers", "The King's Enforcers", 113, "quest_ulric_grell",
	"The Hand brought enforcers: big men in black mail with the king's leave to break doors. They stop every cart on the mill road and take it apart down to the axles. Half of those carts are mine. Kill eight of them. If one of them starts shouting for his friends, kill him first. They fight harder together.",
	"Eight. My carts can move again, for a day or two. The Hand will send for more men, of course. Casimir never runs out of men. That's the whole trouble with him.")
Quest.Kill = {hand_enforcer = 8}
Quest.GainedExp = GM:GetQuestExp(113, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(113, "side"), [GM:GetQuestGear("hammer", 113)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_writs", "Writs of Search", 117, "quest_grell_enforcers",
	"Every one of the Hand's men carries writs: sealed orders naming the barns, carts and houses they mean to search. I want to know whose names are on them. Bring me six.",
	"A Kaelmoor grain barge. Two Vestergrim tithe-barns. A ferryman at the crossing. And here: 'the lodging of Halvard Grey, envoy, at the Weeping Statue.' They're not guessing any more. They're counting.")
Quest.ObtainItems = {dm_hand_writ = 6}
Quest.GainedExp = GM:GetQuestExp(117, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(117, "side"), [GM:GetQuestGear("bow", 117)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_questioners", "The Questioners", 121, "quest_grell_writs",
	"Last week the Hand took four of Maren Holt's smugglers on the mill road: Kaelmoor folk, the ones who carry my letters south. The inquisitors have them now, and they're asking questions the way inquisitors ask them. Every inquisitor is a duellist. When one stops and holds his blade up, stop swinging, or he'll turn your blade aside and put his own in you. Kill four of them.",
	"Two of Maren's people are alive, and they'll be back in Kaelmoor in three days. The other two talked before they died, and an inquisitor wrote it all down: the road runs through Vestergrim. Through me. I will not sit in a tent while a clerk with a sword writes my name in a book.")
Quest.Kill = {hand_inquisitor = 4}
Quest.GainedExp = GM:GetQuestExp(121, "main")
Quest.GainedItems = {[GM:GetQuestGear("spear", 121)] = 1, money = GM:GetQuestMoney(121, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_westbank", "Bolts from the West Bank", 124, "quest_grell_questioners",
	"Halvard counted the Hand's crossbowmen for me: arbalesters with gravensteel prods that put a bolt through a shield at two hundred paces. Most of them sit on the high bank west of the mill and watch the road. Before my knights ride down there, I want that bank empty. Six of them.",
	"The west bank is clear. My knights have polished their helms twice this morning. They're as eager as I am. Halvard says that's exactly the problem.")
Quest.Kill = {hand_arbalester = 6}
Quest.GainedExp = GM:GetQuestExp(124, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(124, "side"), [GM:GetQuestGear("slot_shoulder", 124)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_charge", "Grell's Charge", 127, "quest_grell_westbank",
	"Today Vestergrim takes the mill yard. My knights ride down the slope under my banner, and you go in ahead of them and clear the yard: six enforcers and four arbalesters, in front of the mill door. And yes, I know what Ulric's letter says. Ulric has never ridden down a hill under his own banner. He doesn't know what it's for.",
	"The yard was ours for an hour, and my banner hung over that door for an hour. And Quaile, the Hand himself, stood at the mill window and watched it the whole time, and wrote. Halvard hasn't said a word to me since. He doesn't need to.")
Quest.Kill = {hand_enforcer = 6, hand_arbalester = 4}
Quest.GainedExp = GM:GetQuestExp(127, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(127, "side"), [GM:GetQuestGear("slot_boots", 127)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_hand", "The Hand of the King", 130, "quest_grell_charge",
	"Ser Roderick Quaile, the Hand of the King. He saw my banner. By now he's written it down and sealed it. If his letter reaches Hallowgate, Casimir has what he's wanted for twenty years: a Trifecta lord in arms against the crown, in a letter under the Hand's own seal. Kill Quaile in his mill yard, and the two inquisitors who guard him, and bring me his seal. He parries like a fencing master, he hits like a smith, and when he's hurt he calls for the watch.",
	"His seal. And his dispatch case, under his coat. He writes that the Trifecta pays the Necromancer in old silver, and he's pinned a rubbing of a coin to the page: a gallows struck over a crown. I know that crown. My grandfather wore one on a chain. It's barrow silver, the crown of the hill-kings, dug out of the old graves. The dead paid for their own digging up, and Casimir's Hand writes that we did.")
Quest.Kill = {hand_quaile = 1, hand_inquisitor = 2}
Quest.ObtainItems = {dm_hand_seal = 1}
Quest.GainedExp = GM:GetQuestExp(130, "main")
Quest.GainedItems = {[GM:GetQuestGear("slot_chest", 130)] = 1, money = GM:GetQuestMoney(130, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_grell_dispatch", "The Second Copy", 133, "quest_grell_hand",
	"The case has room for two copies, and only one is inside. Quaile sent the other three days ago, before my charge, and not to Hallowgate: to Gravenmark Keep, to the king's son who holds the wall. Take this to Ulric. Tell him I was wrong about the banner. Then tell him I'd do it again. He'll understand both.",
	"'Barrow silver.' So the Necromancer paid the Gallows Company with grave-goods, and the King's Hand blames us for the corpses. And the other copy went to Gravenmark Keep, to Prince Corvin. Corvin is the finest sword in the kingdom, and he has never once lost. He'll read that report and march on Dunmarrow with a clear conscience and the king's banner. Then we go to the Keep before he comes out of it.")
Quest.StartingItems = {dm_hand_dispatch = 1}
Quest.ObtainItems = {dm_hand_dispatch = 1}
Quest.TurnInNPC = "quest_ulric"
Quest.GainedExp = GM:GetQuestExp(133, "side")
Quest.GainedItems = {[GM:GetQuestGear("crossbow", 133)] = 1, money = GM:GetQuestMoney(133, "side")}
Register.Quest(Quest)
