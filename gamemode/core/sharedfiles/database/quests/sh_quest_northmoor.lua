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

local Quest = NewQuest("quest_hakon_wolves", "Dread on the Moor", 92, "quest_aldric_gallowsmaster",
	"So Crane is dead, and the road north of the Hideout is open again. The first thing up it was you. The Fells have hunted this moor for six generations, and we kept the wolves thin. Then my son went into the north-east corner last winter and didn't come back, and one old man can't keep anything thin. The dread wolves run the basin in packs now, grey as frost and bigger than any dog. Kill eight. Start with the pack nearest my camp. They've been watching it.",
	"Eight. They'll be quiet for a night or two, then the next pack moves in. That's the moor. My father used to say you never win out here. You only stay ahead.")
Quest.Kill = {animal_dreadwolf = 8}
Quest.GainedExp = GM:GetQuestExp(92, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(92, "side"), [GM:GetQuestGear("crossbow", 92)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_hakon_lynx", "Eyes in the Grass", 94, "quest_hakon_wolves",
	"There are lynx on the moor. Grey as the rocks, and they lie so flat you'll step on one before you see it. They took two of my dogs this autumn, and they'll take a careless man the same way. Kill three. There aren't many of them, so you'll have to wait for one to come back. Sit still and let it come to you. That's most of hunting.",
	"Three. You waited. Most men can't. Eirik never could. Take this bow. Out on the open moor you'll want something that reaches.")
Quest.Kill = {animal_lynx = 3}
Quest.GainedExp = GM:GetQuestExp(94, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(94, "side"), [GM:GetQuestGear("bow", 94)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_hakon_bears", "The Great Bears", 97, "quest_hakon_lynx",
	"The great bears hold the high shelf and the basin below it. They aren't wicked, only big, and they don't want you on their moor. Kill four. When one rears up, get out from under it, or it comes down on you like a barn roof. Do that and come back, and I'll tell you about the den.",
	"Four, and you're still walking. Take this axe. It's heavy, and it doesn't care about fur. Now sit down. I said I'd tell you about the den.")
Quest.Kill = {animal_greatbear = 4}
Quest.GainedExp = GM:GetQuestExp(97, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(97, "side"), [GM:GetQuestGear("greataxe", 97)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_hakon_blackfang", "Blackfang", 100, "quest_hakon_bears",
	"There's something else out here, and it isn't a bear. Some nights a howl goes up from the basin and every wolf on the moor answers it. Blackfang. It walks on two legs when it likes and on four when it's in a hurry. It only comes out after dark, and not every night. When you hear that howl, go and find it. Kill it and come back and tell me. If you don't come back, I'll know that too.",
	"Blackfang. My grandfather swore he saw it when he was a boy, and everyone laughed at him for fifty years. I'll go and tell his stone. He'd want to know it was real.")
Quest.Kill = {roamer_werewolf = 1}
Quest.GainedExp = GM:GetQuestExp(100, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(100, "side"), [GM:GetQuestGear("slot_shoulder", 100)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_hakon_snowmaw", "Giantslayer", 100, "quest_hakon_bears",
	"My family has a sword. Giantslayer. My great-grandfather had it made for the bears of this moor, back when the bears were bigger. They aren't, now. Except one: the pale one, Snowmaw, in the den in the far north-east corner. Last winter my son Eirik took Giantslayer down off the wall and went into that den to finish her. He was twenty-two and he'd never missed in his life. He didn't come out. I'm not asking you to bring him back. There won't be much to bring. Kill the bear.",
	"That's it. That's Eirik's sword. So you found him. Don't tell me how. No, put it away. Keep it. My arms are too old to swing it the way it wants, and a sword like that shouldn't hang on a wall over an empty bed. Eirik would rather it went on killing big things. It's yours now. The Fells might want it back one day. Not today.")
Quest.Kill = {animal_palebear = 1}
Quest.GainedExp = GM:GetQuestExp(100, "main")
Quest.GainedItems = {legendary_giantslayer = 1, money = GM:GetQuestMoney(100, "main")}
Register.Quest(Quest)
