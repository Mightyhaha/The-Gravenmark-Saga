local function FishQuest(Name, PrintName, Level, QuestNeeded, Story, TurnInStory)
	local Quest = {}
	Quest.Name = Name
	Quest.PrintName = PrintName
	Quest.Level = Level
	Quest.QuestNeeded = QuestNeeded
	Quest.Story = Story
	Quest.TurnInStory = TurnInStory
	Quest.GainedExp = GM:GetQuestExp(Level, "trade")
	return Quest
end

local Quest = FishQuest("quest_fish_line", "A Line in the Water", 1, nil,
	"New to the Mere, are you? Name's Osgar. I've fished this water since before the wall had a name. Here, take my old hazel pole. It's sound enough. Put it in your tool slot, stand at the water's edge, look at the water and press E to cast. When the line jerks, strike quick or the fish is gone. Bring me four Mud Perch and I'll know you've got the knack.",
	"Four perch, and not one of them back in the water. You've got the hands for it. Keep the pole.")
Quest.StartingItems = {fishing_pole_hazel = 1}
Quest.ObtainItems = {fish_mudperch = 4}
Quest.GainedItems = {money = GM:GetQuestMoney(1, "trade")}
Quest.GainedMasters = {master_fishing = 60}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_junk", "Rubbish in the Reeds", 3, "quest_fish_line",
	"The Mere throws back all sorts. Boots, planks, once a whole cartwheel. It snags my nets something terrible. When you pull up rubbish, keep it. Two old boots and two pieces of driftwood will do, and I'll write down my stew for you.",
	"That's a fine pile of nothing. Here, my stew card. Perch, bream and a heel of rye bread, cooked slow at a hearth. My mother's recipe, and her mother's before that.")
Quest.ObtainItems = {fish_junk_boot = 2, fish_junk_driftwood = 2}
Quest.GainedItems = {money = GM:GetQuestMoney(3, "trade"), cookcard_fisherstew = 1}
Quest.GainedMasters = {master_fishing = 80}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_supper", "Supper by the Water", 5, "quest_fish_junk",
	"A fish is only half done until it's cooked. Find a cooking hearth or an old stove, press E on it, and grill two Mud Perch. Bring them both here. One's for me. Well, both are for me, but you can watch.",
	"Crisp skin, white meat. Not bad at all. If you burn one, don't throw it away. The gulls aren't proud.")
Quest.ObtainItems = {food_grilledperch = 2}
Quest.GainedItems = {money = GM:GetQuestMoney(5, "trade")}
Quest.GainedMasters = {master_cooking = 80}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_bream", "Bream in the Shallows", 10, "quest_fish_supper",
	"Once you've a feel for the water you'll start pulling Reed Bream from the shallows. They want Fishing tier 2. When your Fishing is ready for the next tier, raise it in your Character tab. Bring me three bream and you can have my spare willow rod.",
	"Three bream, fat as abbots. Take the willow rod. It bends without breaking, which is more than I can say for most men.")
Quest.ObtainItems = {fish_reedbream = 3}
Quest.GainedItems = {money = GM:GetQuestMoney(10, "trade"), fishing_pole_willow = 1}
Quest.GainedMasters = {master_fishing = 120}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_stew", "The Fisherman's Stew", 12, "quest_fish_bream",
	"Still got my stew card? Read it, then cook me two pots of Fisherman's Stew. You'll need Cooking tier 3. My knees ache when the wind comes off the water, and nothing fixes them like stew.",
	"Ahh. That's the taste. You'll make a Mere-man yet.")
Quest.ObtainItems = {food_fisherstew = 2}
Quest.GainedItems = {money = GM:GetQuestMoney(12, "trade")}
Quest.GainedMasters = {master_cooking = 150}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_moonfin", "Lights Under the Water", 15, "quest_fish_stew",
	"Some nights you'll see pale lights moving under the water. Moonfin. They only rise after dark, and you'll need Fishing tier 5 before one will take your hook. My daughter loved them. Bring me one, would you?",
	"Look at it glow. She used to say they were candles lost from the drowned chapel. I'll keep it in the water barrel tonight and let it go in the morning.")
Quest.ObtainItems = {fish_moonfin = 1}
Quest.GainedItems = {money = GM:GetQuestMoney(15, "trade")}
Quest.GainedMasters = {master_fishing = 250}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_pike", "Teeth in the Deep", 20, "quest_fish_moonfin",
	"Something's been biting through my lines out past the reeds. Greenback Pike, big ones, and they want Fishing tier 6. Pull two of them out and I'll teach you the Mere Feast. Fit for a lord, and cooked by a fisherman.",
	"Look at those teeth. Here, the feast card. Pike, carp, trout and a bottle of good red. Don't skimp on the wine.")
Quest.ObtainItems = {fish_greenpike = 2}
Quest.GainedItems = {money = GM:GetQuestMoney(20, "trade"), cookcard_merefeast = 1}
Quest.GainedMasters = {master_fishing = 300}
Register.Quest(Quest)

local Quest = FishQuest("quest_fish_strongbox", "What the Mere Keeps", 30, "quest_fish_pike",
	"My grandfather's boat went down in a storm with the village tithe aboard, an iron box of it. Folk still pull strongboxes out of the mud now and then. Bring me one, unopened. I'd like to think it's his. I'll give you the best rod I ever made.",
	"Rusted shut, like it should be. I won't open it. Some things the Mere keeps for a reason. The yew rod is yours. Treat it kindly.")
Quest.ObtainItems = {fish_strongbox = 1}
Quest.GainedItems = {money = GM:GetQuestMoney(30, "trade"), fishing_pole_yew = 1}
Quest.GainedMasters = {master_fishing = 400}
Register.Quest(Quest)
