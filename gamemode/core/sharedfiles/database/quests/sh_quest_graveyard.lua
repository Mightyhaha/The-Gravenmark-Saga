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

local Quest = NewQuest("quest_ulric_sexton", "The Last Sexton", 90, "quest_aldric_deadcarts",
	"I sent riders south to the old graveyard. Two came back. The dead walk there in daylight now, and the graves stand open in rows. But one man still lives by the north gate: Wystan, the sexton. He has buried Dunmarrow's dead for forty years, and he won't leave them. Take him this letter. It says Dunmarrow hasn't forgotten him, and that you are what we can spare.",
	"Ulric's hand. He always did write like a man sharpening a knife. 'What we can spare.' Well. You're more than I've had in a year. Come inside the gate, and don't step on the graves. The ones that are still full, I mean.")
Quest.StartingItems = {ud_ulric_letter = 1}
Quest.ObtainItems = {ud_ulric_letter = 1}
Quest.TurnInNPC = "quest_wystan"
if game.GetMap() == "rp_bremergard_forest" then
	Quest.Route = {
		{Text = "Find Wystan outside the north gate of the old graveyard", Position = Vector(-11650, -1650, -512), Radius = 450},
	}
end
Quest.GainedExp = GM:GetQuestExp(90, "main")
Quest.GainedItems = {money = GM:GetQuestMoney(90, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_ghouls", "Ghouls at the Gate", 92, "quest_ulric_sexton",
	"They were the newest dead. The carts brought them in still wrapped in their shrouds, and something down in the crypt woke them before they'd gone cold. Now they run the rows on all fours and come at my gate every night. Kill eight of the ghouls. They were somebody's, once. Be quick with them.",
	"Eight. I'll write their names in the book if I can find them. Most of them I buried myself, the first time.")
Quest.Kill = {undead_ghoul = 8}
Quest.GainedExp = GM:GetQuestExp(92, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(92, "side"), [GM:GetQuestGear("sword", 92)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_silver", "Grave-Silver", 95, "quest_wystan_ghouls",
	"The carts weren't all that came in. Men in grey robes walk among the graves: the acolytes, the Necromancer's students. They paid the Gallows Company for every body, and they paid in silver. Bring me five of their coins. Lord Ulric will want to know whose silver buys a dead man.",
	"Look at the stamp. A gallows struck over an older face, the same as the Company's toll-silver. Under it there's another crown, worn too smooth to read. Somebody has been paying for this a long time. I'll send the coins to Ulric. He can lose sleep over them. I've none left to lose. Keep this one. I melted a coin into an old locket. Silver that bought the dead can guard the living for a change.")
Quest.ObtainItems = {ud_grave_silver = 5}
Quest.GainedExp = GM:GetQuestExp(95, "main")
Quest.GainedItems = {neck_reward_gravesilver = 1, money = GM:GetQuestMoney(95, "main"), food_herbaldraught = 4}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_wights", "Wights in Mail", 98, "quest_wystan_silver",
	"Some of the dead went into the ground in their armour: old soldiers of Dunmarrow, buried with their swords so they'd have them in the next life. The Necromancer gave them this one instead. They know how to hold a shield, and they'll wait behind it while you tire. Kill six of the wights.",
	"Six of the old guard back in the earth. I knew one of them. He used to bring me apples. He didn't remember me. That's a mercy, I suppose.")
Quest.Kill = {undead_wight = 6}
Quest.GainedExp = GM:GetQuestExp(98, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(98, "side"), [GM:GetQuestGear("spear", 98)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_candles", "Bone Candles", 102, "quest_wystan_wights",
	"Every grave the acolytes mean to open, they mark with a candle: tallow and bone dust, with a wick of shroud. Where the candles burn, the dead get up. Bring me five of them, unlit, and I'll bury them under holy water where nobody can light them again.",
	"Five. Hold them away from your face. The smell is the worst of it, and that's saying a good deal.")
Quest.ObtainItems = {ud_bone_candle = 5}
Quest.GainedExp = GM:GetQuestExp(102, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(102, "side"), [GM:GetQuestGear("slot_chest", 102)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_rows", "The Restless Rows", 105, "quest_wystan_candles",
	"The rows in the middle of the graveyard were the oldest graves in Dunmarrow, and they're empty now. The bones walk there in the open, rusted swords and all, and the ghouls run with them. Clear the rows: ten of the risen bones and six ghouls.",
	"The old rows are quiet. I'll start filling the graves tomorrow. It'll take me the rest of my life. That's all right. That's what it's for.")
Quest.Kill = {undead_risen = 10, undead_ghoul = 6}
Quest.GainedExp = GM:GetQuestExp(105, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(105, "side"), [GM:GetQuestGear("slot_boots", 105)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_hillking", "The Hill-King", 108, "quest_wystan_rows",
	"There's a king under this graveyard, older than the graveyard itself. Hrothmund, the first king of the barrow-folk, was laid in his mound with his household around him. The Necromancer opened it and took his sword, and Hrothmund got up to look for it. He walks the south rows with what's left of his household, and he hasn't stopped looking. Put him back in his mound: the king, and three of his wights.",
	"The Hill-King sleeps again. He'll want his sword when he wakes, and the Necromancer still has it. Perhaps you'll take it back for him one day. Perhaps you'll keep it. I wouldn't blame you.")
Quest.Kill = {undead_gravelord = 1, undead_wight = 3}
Quest.GainedExp = GM:GetQuestExp(108, "main")
Quest.GainedItems = {[GM:GetQuestGear("sword", 108)] = 1, money = GM:GetQuestMoney(108, "main")}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_crypt", "The Crypt Watch", 112, "quest_wystan_hillking",
	"Nearer the crypt, the dead keep a proper watch: spearmen and shield-bearers in rank, on the west side. Mother Edda writes that somebody cleared her Harrow house of exactly this. If that was you, you know the way of it. Six spearmen and four guards.",
	"The watch is broken. Now there's only the crypt, and whatever's down there writing in his book.")
Quest.Kill = {undead_gravespear = 6, undead_barrowguard = 4}
Quest.GainedExp = GM:GetQuestExp(112, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(112, "side"), [GM:GetQuestGear("sword", 112)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_rats", "What the Rats Eat", 117, "quest_wystan_crypt",
	"Past the plague pit, on the south side, the ground drops away to a ledge, and the rats live under it. They eat from the pit, and it doesn't kill them. It feeds them. They grow. Some of them are the size of dogs now, and they've started coming up over the ledge. Kill six of the rats and three of the big ones, before they carry the pit into Lord Ulric's camp.",
	"Nine. I'll lime the ledge tonight, for all the good lime does down there. Take the axe. One of Lord Ulric's riders leaned it against my gate the night he went in to look for his brother. He never came back for it.")
Quest.Kill = {animal_rat = 6, animal_giantrat = 3}
Quest.GainedExp = GM:GetQuestExp(117, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(117, "side"), [GM:GetQuestGear("greataxe", 117)] = 1}
Register.Quest(Quest)

local Quest = NewQuest("quest_wystan_pit", "The Plague Pit", 120, "quest_barrow_ledger",
	"In the bad winter before the war, the plague dead went into one pit by the south-west wall, all together, with lime over them. The Necromancer has woken the pit. They're swollen now, and they burst. Kill four of the bloated dead and six of the plague dead, and keep your mouth shut while you do it.",
	"The pit is quiet. I'll lime it again tonight and say the words over it. There's nothing left between you and the crypt now.")
Quest.Kill = {undead_bloated = 4, undead_plaguedead = 6}
Quest.GainedExp = GM:GetQuestExp(120, "side")
Quest.GainedItems = {money = GM:GetQuestMoney(120, "side"), [GM:GetQuestGear("slot_offhand", 120)] = 1}
Register.Quest(Quest)
