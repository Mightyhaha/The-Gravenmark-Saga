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

local Quest = NewQuest("quest_ulric_keep", "To the Wall", 134, "quest_grell_dispatch",
	"Corvin has the Hand's report by now, and Corvin is an honest man. That is what makes him dangerous. He'll believe every word of it, and he'll ride out of Gravenmark Keep under the king's banner to burn Dunmarrow for what the Necromancer did. My nephew is already there. Casimir ordered Kaelmoor to reinforce the wall, so Aldric has camped his men on the field below the south gate, every one of them in a plain cloak. Take him this letter. Whatever he asks of you, do it. And whatever he tells you about Corvin, believe it. Aldric taught that boy to hold a sword.",
	"My uncle writes that you'll do what I ask. He also writes 'be kind to them'. He has never written that about anyone. And he sent my uncle Theobald's medallion with you. He has carried it since the war. Wear it. Casimir ordered Kaelmoor to the wall, and here we are, outside the gate, waiting for the prince to invite us in. He won't. Corvin has read the Hand's report. He has drilled his garrison twice since yesterday, and he means to march. So you'll go in first, and Kaelmoor will be very surprised to hear about it.")
Quest.StartingItems = {dm_ulric_keep_letter = 1}
Quest.ObtainItems = {dm_ulric_keep_letter = 1}
Quest.TurnInNPC = "quest_aldric_siege"
if game.GetMap() == "rp_bremergard_forest" then
	Quest.Route = {
		{Text = "Find Aldric's siege camp on the field south-east of Gravenmark Keep", Position = Vector(-3456, 8320, -256), Radius = 450},
	}
end
Quest.GainedExp = GM:GetQuestExp(134, "main")
Quest.GainedItems = {neck_reward_theobald = 1, money = GM:GetQuestMoney(134, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_siege_gate", "The South Gate", 135, "quest_ulric_keep",
	"The south gate is held by the Gravenguard, the Keep's own wardens. They are sworn to the wall, not to the king, and they don't break. When you press one he locks his shield and waits for you to tire. Let him wait. Hit him when the shield comes down. Kill six of them at the gate and in the outer bailey. My men will keep their hoods up and their swords sheathed. Kaelmoor is here to reinforce the wall, after all.",
	"Six, and the gate stands open with nobody to shut it. Corvin's sergeants will report that outlaws came out of the forest. They'll be right.")
Quest.Kill = {keep_gravenguard = 6}
Quest.GainedExp = GM:GetQuestExp(135, "main")
Quest.GainedItems = {[GM:GetQuestGear("slot_helm", 135)] = 1, money = GM:GetQuestMoney(135, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_siege_wall", "Arrows from the Wall", 138, "quest_siege_gate",
	"The archers on the walls can see the whole field from up there, this camp included. Every time one of my men crosses the open ground, an archer counts him. I would rather they stopped counting. Get up on the walls and kill six of them. The stairs are inside the bailey. Don't stand still in the open; they never miss a man who stands still.",
	"Quieter. I can walk to the edge of the field now without being written down. You'd be surprised how rare that is in this kingdom.")
Quest.Kill = {morvaine_wallarcher = 6}
Quest.GainedExp = GM:GetQuestExp(138, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(138, "side"), [GM:GetQuestGear("slot_shoulder", 138)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_siege_sworn", "Corvin's Sworn Swords", 141, "quest_siege_gate",
	"The pale knights in the bailey are Corvin's Bladesworn. He trained every one of them himself, and they fence the way he does. They wait for your swing, turn it, and answer. Then they cross the gap between you faster than you'd believe. When one goes still and watches your blade, stop swinging. When the ground under your feet is marked, move. Kill five. Every one of them is a lesson Corvin taught that you won't have to learn from Corvin.",
	"Five. You're learning his style from his students. Good. The master teaches the same lessons, only faster.")
Quest.Kill = {keep_bladesworn = 5}
Quest.GainedExp = GM:GetQuestExp(141, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(141, "side"), [GM:GetQuestGear("slot_waist", 141)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_siege_castellan", "The Castellan", 144, "quest_siege_gate",
	"Gerold Voss is Castellan of Gravenmark Keep. He holds the portcullis between the bailey and the castle, and he has held it for thirty years. He won't hide behind it. He'll stand in front of it with his wardens, because that is where a castellan stands. When he locks his guard, he means it. When he's hurt, he blows the wall horn and more wardens come running. Kill him, and three of the wardens beside him. With Voss gone, the inner ward is open.",
	"Voss is dead. Then nobody left at the Keep remembers the wall the way it was built. I knew him. He taught me to string a bow when I was nine. Take his ring. He'd rather a fighter wore it than a grave.")
Quest.Kill = {keep_castellan = 1, keep_gravenguard = 3}
Quest.GainedExp = GM:GetQuestExp(144, "main")
Quest.GainedItems = {ring_reward_wardenband = 1, [GM:GetQuestGear("slot_chest", 144)] = 1, money = GM:GetQuestMoney(144, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_siege_ward", "The Inner Ward", 147, "quest_siege_castellan",
	"Corvin has pulled his best people into the inner ward, around the great hall: Bladesworn and Gravenguard, shoulder to shoulder. Thin them out. Four of each. When Corvin comes out to meet you, I want him alone.",
	"The ward is quiet. Corvin knows you're coming now. He'll wait for you in the great hall, alone, by choice. He's like that.")
Quest.Kill = {keep_bladesworn = 4, keep_gravenguard = 4}
Quest.GainedExp = GM:GetQuestExp(147, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(147, "side"), [GM:GetQuestGear("slot_boots", 147)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_siege_corvin", "The Prince Who Never Lost", 149, "quest_siege_castellan",
	"Corvin Valcrest, the king's son. The finest sword in the kingdom, and he has never lost a duel, in practice or in earnest. I taught him to fence. His first lesson was footwork, and he never needed another teacher after me. So listen. When he goes still and watches your blade, he's parrying. Wait it out. He can cross the hall in one step, so when the floor under you is marked, move. And when he's hard pressed, he throws his sword to his other hand, and the answer comes from the left. Everyone watches the right hand. Don't. You won't have to kill him. A Valcrest knows when a duel is over, and he'll yield before he dies. Beat him, and bring me the second copy of the Hand's report. He keeps it on him. And no, I won't fight him myself. Not here, and not yet.",
	"He yielded? Corvin Valcrest, on one knee in his own hall. I'd have paid to see it. Give me the report. There. It's ash. Casimir will hear that his son lost a duel to an outlaw and that the Hand's report went missing on the same day. He will suspect everyone, and prove nothing. That's the best thing we could have given him. And this came to the camp an hour ago, carried by one of his Bladesworn, for 'the one who beat me'. His signet. A Valcrest gives his ring to whoever beats him. It's an old custom, and a foolish one. Wear it under a glove. One more thing. If Corvin ever asks who taught you to wait for his left hand, tell him you worked it out yourself.")
Quest.Kill = {valcrest_corvin = 1}
Quest.ObtainItems = {dm_hand_copy = 1}
Quest.GainedExp = GM:GetQuestExp(149, "main")
Quest.GainedItems = {ring_reward_valcrest = 1, [GM:GetQuestGear("sword", 149)] = 1, money = GM:GetQuestMoney(149, "main")}
Register.Quest(Quest)
