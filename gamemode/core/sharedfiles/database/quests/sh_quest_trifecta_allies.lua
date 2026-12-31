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

local Quest = NewQuest("quest_maren_wagons", "Spilled Wagons", 14, nil,
	"You're Varne's new blade? Good. I move goods out of Kaelmoor for people who'd rather not be named. Morvaine's outriders keep stopping my wagons on the north road and taking whatever they like. Bring back five crates of my cargo and I'll pay you for your trouble. Don't ask what's in them.",
	"All five, and none of them opened. You'd be surprised how rare that is.")
Quest.ObtainItems = {dm_seized_cargo = 5}
Quest.GainedExp = GM:GetQuestExp(14, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(14, "side"), food_herbaldraught = 2}
Register.Quest(Quest)

local Quest = NewQuest("quest_maren_wat", "A Loose Tongue", 24, "quest_maren_wagons",
	"Someone is selling my routes to Morvaine, and I've found him: Wat the Weasel, a Gallows Company sellsword who drinks in two camps and lies in both. Kill him, and kill the sellswords he runs with. Four should make the point.",
	"Quieter already. Take the helm. It fell off a Morvaine wagon. Several things did.")
Quest.Kill = {bandit_wat = 1, bandit_sellsword = 4}
Quest.GainedExp = GM:GetQuestExp(24, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_helm", 24)] = 1, money = GM:GetQuestMoney(24, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_maren_crag", "Mail on the Crag", 30, "quest_maren_wat",
	"With Wat gone, the Company has nobody left to sell my routes, so they've put men on them instead. Footknights in good mail now sit on Redhal's Crag, right where my mule track crosses. Mail like that costs money. Kill four of them, and I'll start asking who paid for it.",
	"The mule track's open again. And that mail was too good for sellswords. Somebody is paying the Company, and paying well. I'll find out who.")
Quest.Kill = {bandit_footknight = 4}
Quest.GainedExp = GM:GetQuestExp(30, "side")
Quest.GainedItems = {food_herbaldraught = 2, money = GM:GetQuestMoney(30, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_maren_tolls", "Toll-Silver", 32, "quest_maren_wat",
	"The Gallows Company charges a toll on every road it holds, paid in silver with a gallows stamped over the old face. Bring me five of their toll-coins. If I know whose mint struck them, I'll know who's paying the company.",
	"Morvaine silver, restamped. Or Ossmere silver made to look like it. The weight is wrong for either. Somebody is working very hard to stay hidden. I'll keep digging.")
Quest.ObtainItems = {dm_company_toll = 5}
Quest.GainedExp = GM:GetQuestExp(32, "side")
Quest.GainedItems = {[GM:GetQuestGear("crossbow", 32)] = 1, money = GM:GetQuestMoney(32, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_maren_gully", "Bears in the Gully", 38, "quest_maren_tolls",
	"There's a gully along the east edge, behind Morvaine's outpost. It's the one road north that no patrol bothers to watch, and for years it was my best mule road. Then the bears moved in. My muleteer went up last week and came back without his mules, and very nearly without his legs. Kill five of the bears, and the road is mine again.",
	"Five. My muleteer says he'll go up again, once he's finished being sick. Take the bow. Bears are better shot from a distance, as I'm sure you noticed.")
Quest.Kill = {animal_bear = 5}
Quest.GainedExp = GM:GetQuestExp(38, "side")
Quest.GainedItems = {[GM:GetQuestGear("bow", 38)] = 1, money = GM:GetQuestMoney(38, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_maren_nightcrossing", "Night Crossing", 40, "quest_maren_tolls",
	"Lord Aldric is sending a whole season's grain across the river tonight, hidden in Kaelmoor's levy train. Morvaine knights ride the far bank. If the grain is seen, Aldric hangs. Clear the knights from the crossing: six of them.",
	"The grain is across. Dunmarrow eats this winter, and Lord Aldric will tell Casimir he lost it to rebels. In a sense, he did.")
Quest.Kill = {morvaine_knight = 6}
Quest.GainedExp = GM:GetQuestExp(40, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(40, "side"), [GM:GetQuestGear("slot_chest", 40)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_maren_grimhide", "Old Grimhide", 45, "quest_maren_gully",
	"One bear is still up there. My muleteer calls him Old Grimhide: the old cave bear at the south end of the gully, bigger than the rest of them put together. He's had two of my mules and a cart-wheel, and I would very much like to know what he wanted with the wheel. Kill him.",
	"Old Grimhide, dead at last. I'll have his hide tanned for a wagon cover. Nobody searches a cart with that over it. Take the shield. The town watch is missing a few of those.")
Quest.Kill = {animal_cavebear = 1}
Quest.GainedExp = GM:GetQuestExp(45, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_offhand", 45)] = 1, money = GM:GetQuestMoney(45, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_proof", "Trophies for Vestergrim", 45, "quest_ulric_grellspride",
	"Lord Grell is a loyal son of the old Trifecta, and he likes to see loyalty proved. Bring me four Morvaine banners, taken from their knights or the Hallowgate Guard. He will hang them in his hall at Vestergrim, where his guests can count them.",
	"Four banners. Lord Grell will be pleased, and when he is pleased he is generous. When he isn't, the whole Trifecta hears about it.")
Quest.ObtainItems = {dm_morvaine_banner = 4}
Quest.GainedExp = GM:GetQuestExp(45, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(45, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_honour", "Grell's Honour", 55, "quest_halvard_proof",
	"Knights of the Gallows Company burned a Vestergrim village on the border and hanged its reeve from his own gate. Lord Grell takes it as an insult to himself, more than to the village. Kill five Gallows Company knights, and make sure they know it is Vestergrim that sends you.",
	"Lord Grell thanks you. He will tell the story at the Council, and in his telling it will have been his idea.")
Quest.Kill = {bandit_footknight = 5}
Quest.GainedExp = GM:GetQuestExp(55, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(55, "side"), [GM:GetQuestGear("greatsword", 55)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_count", "A Count of Knights", 62, "quest_halvard_honour",
	"Casimir has given the old castle in the north to Vane's knights, and Lord Grell wants to know how many there are. He doesn't trust a number he can't hold in his hands. Go up to the hold and thin them out: six Morvaine knights. I'll send him the count. He'll tell everyone else it was twelve.",
	"Six. Lord Grell has already written to Kaelmoor and Dunmarrow. In his letter it's a dozen, and he led the charge himself.")
Quest.Kill = {morvaine_knight = 6}
Quest.GainedExp = GM:GetQuestExp(62, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(62, "side"), [GM:GetQuestGear("slot_shoulder", 62)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_furs", "White Furs for Vestergrim", 63, "quest_halvard_count",
	"Lord Grell has written again. He wants a collar of white wolf-fur to wear at the Council, for the dignity of Vestergrim. He means his own dignity, of course, but I have learned not to say so in writing. The white wolves run in the wood west of the hold. Bring down eight of them, and I'll send the pelts north.",
	"Eight white pelts. Lord Grell's collar will be the finest thing at the Council, and he will make sure everyone says so. The furrier lined these sabatons with what was left over. Lord Grell need never know.")
Quest.Kill = {animal_whitewolf = 8}
Quest.GainedExp = GM:GetQuestExp(63, "side")
Quest.GainedItems = {[GM:GetQuestGear("slot_boots", 63)] = 1, money = GM:GetQuestMoney(63, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_manifests", "Maren's Manifests", 65, "quest_halvard_count",
	"A message came through Vestergrim from Maren, the Kaelmoor wagon-mistress. Vestergrim and Kaelmoor use the same back roads, and the same blind eyes. Vane's knights stopped one of her wagons on the north road and found the false floor: grain and arrowheads for Dunmarrow, and four pages of manifest in Kaelmoor's cipher. Vane means to send them to Hallowgate. Casimir has suspected Lord Aldric for years. Those pages would end the suspecting. The knights and the Hallowgate Guard at the hold are passing them between them. Bring me all four before a rider leaves the castle.",
	"All four, and the cipher unbroken. They go in the fire. Casimir keeps his suspicions and loses his proof. Maren asked me to give you this. It's her signet. She says it opens doors in Kaelmoor that officially don't exist, and that if anyone asks, she has never heard of you.")
Quest.ObtainItems = {dm_kaelmoor_manifest = 4}
Quest.GainedExp = GM:GetQuestExp(65, "side")
Quest.GainedItems = {ring_reward_smuggler = 1, money = GM:GetQuestMoney(65, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_bowmen", "Bowmen of the Hold", 64, "quest_halvard_count",
	"Vane keeps bowmen in the yards of his hold, by the stables and under the south wall. While they're there, nobody reaches the keep doors alive. That includes Lord Grell, who means to walk through those doors one day. Kill five of the Morvaine archers.",
	"The yards are quiet. Lord Grell asks whether you saw a good spot to plant Vestergrim's banner. I told him you were busy.")
Quest.Kill = {morvaine_archer = 5}
Quest.GainedExp = GM:GetQuestExp(64, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(64, "side"), [GM:GetQuestGear("slot_helm", 64)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_seal", "The Marshal's Seal", 68, "quest_halvard_bowmen",
	"Lord Grell will sit at no council that cannot prove it has beaten Morvaine in the field. Lord-Marshal Vane wears the seal of the crossing on his belt. Bring it to me, and Lord Grell will lay it on the council table himself.",
	"The Marshal's seal, still bloody. Lord Grell will be very proud of himself. Lord Ulric will be proud of you. Try to make sure only one of them hears about it.")
Quest.ObtainItems = {dm_marshal_seal = 1}
Quest.GainedExp = GM:GetQuestExp(68, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(68, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_kingsown", "The King's Own", 71, "quest_halvard_seal",
	"With Vane dead, Casimir has sent his own Hallowgate Guard to hold the castle until a new marshal arrives. They are the king's household, every one of them sworn to him by name. Lord Grell wants them gone before the new marshal comes, so that he rides in to an empty hall. Kill six of the Hallowgate Guard at the hold.",
	"The new marshal will find no one to hand him the keys. Lord Grell calls it the finest insult Vestergrim has given Morvaine in twenty years. For once, I agree with him.")
Quest.Kill = {morvaine_royalguard = 6}
Quest.GainedExp = GM:GetQuestExp(71, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(71, "side"), [GM:GetQuestGear("halberd", 71)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_pickets", "The New Marshal's Pickets", 73, "quest_halvard_kingsown",
	"The new marshal hasn't arrived yet, but his pickets have. Knights and bowmen are camped on the field south of the hold, keeping the road open for him. Lord Grell wants him to ride past an empty field as well as into an empty hall. Kill four of the knights and two of the archers.",
	"The field is empty. Lord Grell now calls him 'the man who arrived to nothing', and he has said it at dinner three nights running. Take the arbalest. Its owner won't be needing it.")
Quest.Kill = {morvaine_knight = 4, morvaine_archer = 2}
Quest.GainedExp = GM:GetQuestExp(73, "side")
Quest.GainedItems = {[GM:GetQuestGear("crossbow", 73)] = 1, money = GM:GetQuestMoney(73, "side")}
Register.Quest(Quest)

local Quest = NewQuest("quest_halvard_aldric", "The Lord of Kaelmoor", 76, "quest_ulric_writ",
	"One more thing. A letter came through Vestergrim for you, in Lord Aldric of Kaelmoor's own cipher. Casimir has ordered Kaelmoor to clear the Gallows Company out of the Great Hideout, and Aldric has obeyed, very loudly. His levy is camped on the high ground west of the Hideout, and he asks for you by name. Take him the letter, and don't let anyone in red see you do it.",
	"You're my uncle's blade. Sit. He writes that you are reliable. That word is usually a mistake, but I'm told it isn't in your case. Casimir wants the Gallows Company broken, and he wants Kaelmoor to do it where he can watch. So we will. And while his eyes are on the Hideout, my wagons will be on the road to Dunmarrow.")
Quest.StartingItems = {dm_aldric_cipher = 1}
Quest.ObtainItems = {dm_aldric_cipher = 1}
Quest.TurnInNPC = "quest_aldric"
if game.GetMap() == "rp_bremergard_forest" then
	Quest.Route = {
		{Text = "Find Aldric's camp on the high ground west of the Great Hideout", Position = Vector(7168, 9472, -512), Radius = 450},
	}
end
Quest.GainedExp = GM:GetQuestExp(76, "main")
Quest.GainedItems = {money = GM:GetQuestMoney(76, "main")}
Register.Quest(Quest)
