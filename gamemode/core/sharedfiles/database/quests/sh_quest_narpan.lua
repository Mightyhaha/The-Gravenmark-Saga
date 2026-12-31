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

local Quest = NewQuest("quest_bettany_narpan", "The Skillet That Was Broken", 145, nil,
	"Sit down. You've the look of someone who's lived on trail rations since the spring. Let me tell you about Narpan. It was my grandmother's skillet: black iron, wide as a shield, and she cooked for two kings with it. One of them asked for seconds. Twenty years back, when this camp was a lot smaller, the Night Beast came through it while I was frying supper. Everyone else ran. I didn't have a sword. I had Narpan. I hit that thing between the eyes so hard the pan broke in three, and it ran off into the dark with the bottom stuck in its hide. It still has it, as far as I know. The rim rolled down the road to the Keep, and Gerold Voss hung it in his gatehouse as a trophy, the old goat. The handle ended up in the graveyard, and the Hill-King keeps it with his grave-goods now. Bring all three pieces to Brannoc. He says he can mend anything. I'd like to see him try.",
	"Bettany wanted her skillet back. She is not getting her skillet back. Narpan was broken, and I have reforged it, and it is a sword now. I've named it Panduril. It has an edge and a point and it holds both. If it still has a pour spout, that is for blood. The handle stays. It is a very good handle. Take it, and if Bettany asks, tell her it was past saving. She'd only fry eggs on it.")
Quest.ObtainItems = {dm_narpan_handle = 1, dm_narpan_rim = 1, dm_narpan_bottom = 1}
Quest.TurnInNPC = "shop_smith"
Quest.GainedExp = GM:GetQuestExp(145, "side")
Quest.GainedItems = {legendary_panduril = 1, money = GM:GetQuestMoney(145, "side")}
Register.Quest(Quest)
