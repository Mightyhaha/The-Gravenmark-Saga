local function QuickNPC(Name, PrintName, SpawnName, Race, Distance, Model)
	local NPC = {}
	NPC.Name = Name
	NPC.PrintName = PrintName
	NPC.SpawnName = SpawnName
	NPC.Race = Race
	NPC.DistanceRetreat = Distance
	NPC.Model = Model
	return NPC
end
local function AddBool(Table, IsFrozen, IsInvincible, IsIdle)
	Table.Frozen = IsFrozen
	Table.Invincible = IsInvincible
	Table.Idle = IsIdle
	return Table
end
local function AddMultiplier(Table, Health, Damage)
	Table.HealthPerLevel = Health
	Table.DamagePerLevel = Damage
	return Table
end
local function AddDrop(Table, Name, Chance, Min, Max, MinLevel, MaxLevel)
	Table.Drops = Table.Drops or {}
	Table.Drops[Name] = {Chance = Chance, Min = Min, Max = Max, MinLevel = MinLevel, MaxLevel = MaxLevel}
	return Table
end

local function AddMaterialDrops(Table)
	local intBands = #GM.CraftBands
	for intBand = 1, intBands do
		local intMin = intBand == 1 and 1 or (intBand - 1) * 20
		local intMax = intBand == intBands and 150 or intBand * 20 - 1
		for strKind, tblBands in pairs(GM.CraftMaterials) do
			if strKind == "leather" then
				AddDrop(Table, tblBands[intBand], GM.Combat.LeatherDropChance, 1, 1, intMin, intMax)
			elseif strKind ~= "metal" then
				AddDrop(Table, tblBands[intBand], GM.Combat.ClothDropChance, 1, 1, intMin, intMax)
			end
		end
	end
	return Table
end

local RedSide = "models/player/martin/camprouge/"
local Mercs = "models/npcs/"
local MeleeBase = "models/Humans/Group03/male_07.mdl"
local CitizenKeyValues = {citizentype = 4}

local function RedSideSet(strPrefix, intCount)
	local tblModels = {}
	for i = 1, intCount do
		table.insert(tblModels, RedSide .. strPrefix .. string.format("%02d", i) .. ".mdl")
	end
	return tblModels
end

local function MorvaineMelee(Name, PrintName, Distance, SkinModel, HeldItems)
	local NPC = QuickNPC(Name, PrintName, "npc_citizen", "combine", Distance, MeleeBase)
	NPC.Weapon = "weapon_crowbar"
	NPC.KeyValues = CitizenKeyValues
	NPC.SkinModel = SkinModel
	NPC.HeldItems = HeldItems
	NPC.DeathDistance = 14
	return AddMaterialDrops(NPC)
end

local function GallowsMelee(Name, PrintName, Distance, Model, Weapon)
	local NPC = QuickNPC(Name, PrintName, "npc_citizen", "bandit", Distance, Mercs .. Model)
	NPC.Weapon = Weapon
	NPC.KeyValues = CitizenKeyValues
	NPC.DeathDistance = 14
	return AddMaterialDrops(NPC)
end

local function QuestGiver(Name, PrintName, Title, Model, Quests)
	local NPC = QuickNPC(Name, PrintName, "npc_breen", "human", nil, Model)
	NPC = AddBool(NPC, false, true, true)
	NPC.Title = Title
	NPC.Quest = Quests
	NPC.DeathDistance = 14
	return NPC
end

local NPC = QuestGiver("quest_sergeant", "Sergeant Osric Varne", "Drillmaster of the Dunmarrow Levy", Mercs .. "mercsergeant.mdl", {
	"quest_dm_muster",
	"quest_dm_greensteel",
	"quest_dm_bogiron",
	"quest_dm_rations",
	"quest_dm_caches",
	"quest_trifecta_banners",
	"quest_dm_turncloaks",
	"quest_dm_coinpurses",
	"quest_dm_ironforthelevy",
	"quest_dm_blackjory",
	"quest_dm_sealedletter",
})
NPC.Voice = "hero"
Register.NPC(NPC)

local NPC = QuestGiver("quest_ulric", "Ulric of Dunmarrow", "Lord of Dunmarrow, Last of the Three Brothers", Mercs .. "merccommander.mdl", {
	"quest_trifecta_quietgift",
	"quest_ulric_ashbeads",
	"quest_trifecta_council",
	"quest_ulric_grellspride",
	"quest_ulric_ambush",
	"quest_ulric_robberknight",
	"quest_ulric_marshal",
	"quest_ulric_writ",
	"quest_ulric_sexton",
	"quest_ulric_grell",
	"quest_ulric_keep",
	"quest_rebellion_1",
	"quest_rebellion_2",
	"quest_rebellion_3",
	"quest_rebellion_4",
	"quest_rebellion_5",
	"quest_rebellion_6",
})
NPC.Voice = "keeper_neutral"
Register.NPC(NPC)

local NPC = QuestGiver("quest_grell", "Lord Mordecai Grell", "Lord of Vestergrim", "models/Humans/Group03/Male_03.mdl", {
	"quest_grell_enforcers",
	"quest_grell_writs",
	"quest_grell_questioners",
	"quest_grell_westbank",
	"quest_grell_charge",
	"quest_grell_hand",
	"quest_grell_dispatch",
})
NPC.Voice = "hero"
Register.NPC(NPC)

local NPC = QuestGiver("quest_maren", "Maren Holt", "Smuggler of Kaelmoor", "models/Humans/Group03/Female_02.mdl", {
	"quest_maren_wagons",
	"quest_maren_wat",
	"quest_maren_crag",
	"quest_maren_tolls",
	"quest_maren_gully",
	"quest_maren_nightcrossing",
	"quest_maren_grimhide",
})
Register.NPC(NPC)

local NPC = QuestGiver("quest_bryn", "Bryn Tallow", "Corporal of the Dunmarrow Levy", "models/Humans/Group03/Female_07.mdl", {
	"quest_bryn_riders",
	"quest_bryn_westroad",
	"quest_bryn_horns",
	"quest_bryn_redhal",
	"quest_bryn_brask",
	"quest_bryn_knoll",
	"quest_bryn_pay",
	"quest_bryn_hangman",
	"quest_bryn_greyrun",
})
Register.NPC(NPC)

local NPC = QuestGiver("quest_halvard", "Halvard Grey", "Envoy of Vestergrim", "models/Humans/Group03/Male_09.mdl", {
	"quest_halvard_proof",
	"quest_halvard_honour",
	"quest_halvard_count",
	"quest_halvard_furs",
	"quest_halvard_manifests",
	"quest_halvard_bowmen",
	"quest_halvard_seal",
	"quest_halvard_kingsown",
	"quest_halvard_pickets",
	"quest_halvard_aldric",
})
NPC.Voice = "keeper_groan"
Register.NPC(NPC)

local NPC = QuestGiver("quest_aldric", "Aldric of Kaelmoor", "Lord of Kaelmoor", "models/Humans/Group03/Male_06.mdl", {
	"quest_aldric_knives",
	"quest_aldric_bolts",
	"quest_aldric_tally",
	"quest_aldric_council",
	"quest_aldric_gallowsmaster",
	"quest_aldric_deadcarts",
})
NPC.Voice = "hero"
NPC.PhaseUntil = "quest_grell_dispatch"
Register.NPC(NPC)

local NPC = QuestGiver("quest_aldric_siege", "Aldric of Kaelmoor", "Lord of Kaelmoor", "models/Humans/Group03/Male_06.mdl", {
	"quest_aldric_council",
	"quest_siege_gate",
	"quest_siege_wall",
	"quest_siege_sworn",
	"quest_siege_castellan",
	"quest_siege_ward",
	"quest_siege_corvin",
})
NPC.Voice = "hero"
NPC.PhaseAfter = "quest_grell_dispatch"
Register.NPC(NPC)

local NPC = QuestGiver("quest_hakon", "Hakon Fell", "Huntsman of the Northmoor", "models/Humans/Group03/Male_08.mdl", {
	"quest_hakon_wolves",
	"quest_hakon_lynx",
	"quest_hakon_bears",
	"quest_hakon_blackfang",
	"quest_hakon_snowmaw",
})
NPC.Voice = "keeper_groan"
Register.NPC(NPC)

local NPC = QuickNPC("kaelmoor_retainer", "Kaelmoor Retainer", "npc_breen", "human", nil, Mercs .. "mercveteran.mdl")
NPC = AddBool(NPC, false, true, true)
NPC.Title = "In a Plain Cloak"
NPC.PhaseAfter = "quest_grell_dispatch"
NPC.DeathDistance = 14
Register.NPC(NPC)

local NPC = QuickNPC("shop_quartermaster", "Hilde Rook", "npc_breen", "human", nil, "models/Humans/Group03/Female_01.mdl")
NPC = AddBool(NPC, false, true, true)
NPC.Shop = "shop_dunmarrow_quartermaster"
NPC.DeathDistance = 14
Register.NPC(NPC)

local NPC = QuickNPC("shop_provisioner", "Old Bettany", "npc_breen", "human", nil, "models/Humans/Group03/Female_04.mdl")
NPC = AddBool(NPC, false, true, true)
NPC.Title = "Camp Cook"
NPC.Shop = "shop_provisions"
NPC.Quest = {"quest_bettany_narpan"}
NPC.DeathDistance = 14
Register.NPC(NPC)

local NPC = QuickNPC("shop_scribe", "Brother Aldwin", "npc_breen", "human", nil, "models/Humans/Group03/Male_04.mdl")
NPC = AddBool(NPC, false, true, true)
NPC.Title = "Scribe of Dunmarrow"
NPC.Shop = "shop_scribe"
NPC.Voice = "keeper_neutral"
NPC.DeathDistance = 14
Register.NPC(NPC)

local NPC = QuickNPC("shop_smith", "Brannoc Hale", "npc_breen", "human", nil, "models/Humans/Group03/Male_07.mdl")
NPC = AddBool(NPC, false, true, true)
NPC.Title = "Master Smith"
NPC.Shop = "shop_craftsupplies"
NPC.Quest = {}
NPC.Voice = "dwarf"
NPC.DeathDistance = 14
Register.NPC(NPC)

local NPC = QuickNPC("dunmarrow_levyman", "Dunmarrow Levyman", "npc_citizen", "human", 400, Mercs .. "englishconscript.mdl")
NPC = AddMultiplier(NPC, 25, 3)
NPC.Weapon = "npc_short_sword_shield"
NPC.KeyValues = CitizenKeyValues
NPC.DeathDistance = 14
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_recruit", "Morvaine Levy Recruit", 400, RedSideSet("recruerouge", 6), {"weapon_melee_rustysword"})
NPC = AddDrop(NPC, "money", 40, 3, 8)
NPC = AddDrop(NPC, "dm_morvaine_rations", 55)
NPC = AddDrop(NPC, "item_orange", 10)
NPC = AddDrop(NPC, "weapon_melee_rustysword", 3)
NPC = AddMultiplier(NPC, 12, 1)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_warden", "Morvaine Warden", 600, RedSide .. "harmesrouge00.mdl", {"weapon_melee_spear"})
NPC = AddDrop(NPC, "money", 50, 10, 20)
NPC = AddDrop(NPC, "item_arrows", 20)
NPC = AddDrop(NPC, "dm_morvaine_rations", 30)
NPC = AddDrop(NPC, "trifecta_supplycrate", 40)
NPC = AddDrop(NPC, "dm_signal_horn", 35)
NPC = AddDrop(NPC, "weapon_melee_spear", 2)
NPC = AddMultiplier(NPC, 15, 2)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_soldier", "Morvaine Soldier", 300, RedSideSet("fantassinrouge", 6), {"weapon_melee_sword", "armor_shield_round"})
NPC = AddDrop(NPC, "money", 50, 25, 40)
NPC = AddDrop(NPC, "item_arrows", 20)
NPC = AddDrop(NPC, "trifecta_supplycrate", 40)
NPC = AddDrop(NPC, "weapon_melee_sword", 2)
NPC = AddDrop(NPC, "armor_shield_buckler", 3)
NPC = AddDrop(NPC, "armor_belt_quilted", 3)
NPC = AddDrop(NPC, "armor_helm_paddedcoif", 2)
NPC = AddMultiplier(NPC, 20, 3)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_captain", "Morvaine Garrison Captain", 300, RedSide .. "officierrouge.mdl", {"weapon_melee_sword"})
NPC = AddDrop(NPC, "money", 100, 80, 120)
NPC = AddDrop(NPC, "weapon_melee_sword", 25)
NPC = AddDrop(NPC, "armor_shield_round", 15)
NPC = AddDrop(NPC, "weapon_melee_waraxe", 10)
NPC = AddMultiplier(NPC, 30, 4)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_roadsergeant", "Sergeant Odo Brask", 400, RedSide .. "officierrouge.mdl", {"weapon_melee_sword", "armor_shield_round"})
NPC.Title = "Warden of the West Road"
NPC.Boss = true
NPC.Abilities = {
	{Type = "guard", Interval = 16, FirstDelay = 6, Duration = 3, Reduction = 0.7, Line = "Brask locks his shield and bellows for the toll. Wait for it to drop!"},
	{Type = "enrage", Health = 0.35, Damage = 1.4, Line = "Brask: \"Nobody uses my road without paying!\""},
}
NPC = AddDrop(NPC, "money", 100, 120, 200)
NPC = AddDrop(NPC, "dm_signal_horn", 100)
NPC = AddDrop(NPC, "dm_road_orders", 100)
NPC = AddDrop(NPC, "weapon_melee_sword", 20)
NPC = AddDrop(NPC, "armor_shield_round", 15)
NPC = AddMultiplier(NPC, 50, 4)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_outrider", "Morvaine Outrider", 600, RedSide .. "archerrouge.mdl", {"weapon_melee_handaxe"})
NPC = AddDrop(NPC, "money", 50, 20, 35)
NPC = AddDrop(NPC, "dm_seized_cargo", 45)
NPC = AddDrop(NPC, "trifecta_supplycrate", 30)
NPC = AddDrop(NPC, "weapon_melee_handaxe", 2)
NPC = AddMultiplier(NPC, 18, 3)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_archer", "Morvaine Archer", 900, RedSide .. "archerrouge.mdl", {"weapon_ranged_yewlongbow"})
NPC.Ranged = {Range = 1400}
NPC = AddDrop(NPC, "money", 50, 25, 45)
NPC = AddDrop(NPC, "item_arrows", 45)
NPC = AddDrop(NPC, "trifecta_supplycrate", 25)
NPC = AddDrop(NPC, "dm_signal_horn", 35)
NPC = AddDrop(NPC, "weapon_ranged_yewlongbow", 2)
NPC = AddMultiplier(NPC, 14, 3)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_wallarcher", "Morvaine Wall Archer", 900, RedSide .. "archerrouge.mdl", {"weapon_ranged_steel_warbow"})
NPC.Ranged = {Range = 1800, Hold = true, Interval = 2.8}
NPC.DeathDistance = nil
NPC = AddDrop(NPC, "money", 55, 30, 55)
NPC = AddDrop(NPC, "item_arrows", 60)
NPC = AddDrop(NPC, "dm_morvaine_banner", 15)
NPC = AddDrop(NPC, "weapon_ranged_steel_warbow", 2)
NPC = AddMultiplier(NPC, 14, 3)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_knight", "Morvaine Knight", 400, RedSide .. "chvrouge.mdl", {"weapon_melee_sword", "armor_shield_round"})
NPC = AddDrop(NPC, "money", 60, 40, 70)
NPC = AddDrop(NPC, "dm_morvaine_banner", 35)
NPC = AddDrop(NPC, "dm_kaelmoor_manifest", 30, 1, 1, 60)
NPC = AddDrop(NPC, "armor_shield_round", 3)
NPC = AddDrop(NPC, "armor_chest_breastplate", 2)
NPC = AddDrop(NPC, "armor_shoulder_pauldrons", 2)
NPC = AddMultiplier(NPC, 30, 4)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_royalguard", "Hallowgate Guard", 400, RedSide .. "groyalrouge.mdl", {"weapon_melee_silver_halberd"})
NPC = AddDrop(NPC, "money", 60, 50, 90)
NPC = AddDrop(NPC, "dm_morvaine_banner", 35)
NPC = AddDrop(NPC, "dm_kaelmoor_manifest", 35, 1, 1, 60)
NPC = AddDrop(NPC, "weapon_melee_boarspear", 3)
NPC = AddDrop(NPC, "weapon_melee_silver_halberd", 2, 1, 1, 64)
NPC = AddDrop(NPC, "armor_helm_greathelm", 2)
NPC = AddMultiplier(NPC, 34, 5)
Register.NPC(NPC)

local NPC = MorvaineMelee("morvaine_marshal", "Lord-Marshal Edric Vane", 400, RedSide .. "generalrouge.mdl", {"weapon_melee_sword", "armor_shield_round"})
NPC.Title = "Marshal of the Crossing"
NPC.Boss = true
NPC.Abilities = {
	{Type = "guard", Interval = 16, Duration = 4, Reduction = 0.75, FirstDelay = 8, Line = "Vane locks his shield. Strike when it drops!"},
	{Type = "slam", Interval = 13, Radius = 200, Range = 220, Windup = 1.3, Damage = 1.8},
	{Type = "summon", Health = 0.5, NPC = {"morvaine_soldier", "morvaine_knight"}, Count = 2, Rise = false, Bound = false, LevelOffset = -2, Sound = "ambient/alarms/warningbell1.wav", Line = "Vane sounds the bell. Reinforcements!"},
	{Type = "enrage", Health = 0.25, Damage = 1.4},
}
NPC = AddDrop(NPC, "money", 100, 250, 400)
NPC = AddDrop(NPC, "dm_marshal_seal", 100)
NPC = AddDrop(NPC, "unique_marshals_gorget", 8)
NPC = AddDrop(NPC, "weapon_melee_iron_longsword", 15)
NPC = AddDrop(NPC, "armor_helm_greathelm", 10)
NPC = AddMultiplier(NPC, 70, 7)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_deserter", "Banner Deserter", 500, "merclevy.mdl", "npc_short_sword")
NPC = AddDrop(NPC, "money", 45, 5, 15)
NPC = AddDrop(NPC, "dm_stolen_purse", 45)
NPC = AddDrop(NPC, "item_canspoilingmeat", 10)
NPC = AddMultiplier(NPC, 14, 2)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_brigand", "Forest Brigand", 500, "mercfootman.mdl", "npc_medieval_axe")
NPC = AddDrop(NPC, "money", 50, 10, 20)
NPC = AddDrop(NPC, "dm_stolen_purse", 40)
NPC = AddDrop(NPC, "weapon_melee_handaxe", 2)
NPC = AddMultiplier(NPC, 16, 2)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_jory", "Black Jory", 300, "mercveteran.mdl", "npc_short_sword_shield")
NPC.Title = "Chief of the Deserters"
NPC.Boss = true
NPC.Abilities = {{Type = "enrage", Health = 0.4, Damage = 1.4, Line = "Black Jory snarls and swings wildly!"}}
NPC = AddDrop(NPC, "money", 100, 60, 90)
NPC = AddDrop(NPC, "armor_shield_buckler", 25)
NPC = AddDrop(NPC, "weapon_melee_sword", 20)
NPC = AddMultiplier(NPC, 45, 3)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_redhal", "Red Hal", 350, "mercfootman.mdl", "npc_medieval_axe")
NPC.Title = "Hill-Captain of the Gallows Company"
NPC.Boss = true
NPC.Abilities = {
	{Type = "warcry", Interval = 22, Radius = 700, Damage = 1.3, Duration = 10, Line = "Red Hal bellows for the Company!"},
	{Type = "enrage", Health = 0.35, Damage = 1.4},
}
NPC.EliteLoot = {Epic = {"unique_gravemaw"}}
NPC = AddDrop(NPC, "money", 100, 200, 350)
NPC = AddDrop(NPC, "dm_company_toll", 100, 2, 3)
NPC = AddDrop(NPC, "dm_ashbeads", 100, 1, 2)
NPC = AddDrop(NPC, "unique_tolltakers_ring", 8)
NPC = AddDrop(NPC, "weapon_melee_waraxe", 15)
NPC = AddMultiplier(NPC, 60, 5)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_sellsword", "Gallows Company Sellsword", 500, "mercarbalest.mdl", "npc_long_sword")
NPC = AddDrop(NPC, "money", 50, 20, 40)
NPC = AddDrop(NPC, "dm_ashbeads", 40)
NPC = AddDrop(NPC, "dm_company_toll", 35)
NPC = AddDrop(NPC, "weapon_melee_waraxe", 2)
NPC = AddMultiplier(NPC, 22, 3)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_wat", "Wat the Weasel", 300, "merclevy.mdl", "npc_short_sword")
NPC.Title = "Informer"
NPC = AddDrop(NPC, "money", 100, 80, 120)
NPC = AddMultiplier(NPC, 35, 3)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_veteran", "Gallows Company Veteran", 400, "mercveteran.mdl", "npc_long_sword_shield")
NPC = AddDrop(NPC, "money", 55, 30, 60)
NPC = AddDrop(NPC, "dm_company_toll", 35)
NPC = AddDrop(NPC, "dm_ashbeads", 30)
NPC = AddDrop(NPC, "weapon_melee_shortsword", 2)
NPC = AddDrop(NPC, "armor_shield_round", 2)
NPC = AddMultiplier(NPC, 28, 4)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_footknight", "Gallows Company Knight", 400, "mercfootknight.mdl", "npc_long_sword_shield")
NPC = AddDrop(NPC, "money", 60, 50, 90)
NPC = AddDrop(NPC, "weapon_melee_shortsword", 3)
NPC = AddDrop(NPC, "armor_shield_round", 3)
NPC = AddMultiplier(NPC, 34, 5)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_hedgeknight", "Hedge Knight", 400, "hedgeknight.mdl", "npc_silver_sword")
NPC = AddDrop(NPC, "money", 60, 50, 90)
NPC = AddDrop(NPC, "weapon_melee_iron_longsword", 2)
NPC = AddMultiplier(NPC, 34, 5)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_raubritter", "Sir Gaspard Thorne", 400, "raubritter.mdl", "npc_silver_sword_shield")
NPC.Title = "The Robber Knight"
NPC.Boss = true
NPC.Abilities = {
	{Type = "slam", Interval = 11, Radius = 170, Range = 200, Windup = 1.1, Damage = 1.7},
	{Type = "warcry", Health = 0.6, Radius = 800, Damage = 1.35, Duration = 12, Line = "Thorne roars: \"To me, you dogs!\""},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Line = "Sir Gaspard Thorne will not yield!"},
}
NPC.EliteLoot = {Epic = {"unique_thornes_oath", "unique_butchers_hymn"}}
NPC = AddDrop(NPC, "money", 100, 300, 500)
NPC = AddDrop(NPC, "weapon_melee_longsword", 12)
NPC = AddDrop(NPC, "armor_helm_greathelm", 10)
NPC = AddMultiplier(NPC, 75, 7)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_cutthroat", "Gallows Cutthroat", 450, "merclevy.mdl", "npc_short_sword")
NPC.Color = {105, 95, 95, 255}
NPC.Abilities = {
	{Type = "blink", Behind = true, Range = 550, Interval = 18, FirstDelay = 6, Sound = "npc/fast_zombie/claw_miss1.wav"},
}
NPC = AddDrop(NPC, "money", 60, 70, 120)
NPC = AddDrop(NPC, "dm_gallows_tally", 35, 1, 1, 70)
NPC = AddDrop(NPC, "dm_council_casket", 20, 1, 1, 70)
NPC = AddDrop(NPC, "weapon_melee_shortsword", 2)
NPC = AddMultiplier(NPC, 20, 5)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_crossbowman", "Gallows Crossbowman", 900, "mercarbalest.mdl", "npc_short_sword")
NPC.HeldItems = {"weapon_ranged_steel_crossbow"}
NPC.Ranged = {Range = 1500, Interval = 3.2, Windup = 1, Speed = 2600, Spread = 10}
NPC = AddDrop(NPC, "money", 60, 70, 120)
NPC = AddDrop(NPC, "item_arrows", 50)
NPC = AddDrop(NPC, "dm_gallows_tally", 35, 1, 1, 70)
NPC = AddDrop(NPC, "dm_council_casket", 20, 1, 1, 70)
NPC = AddDrop(NPC, "weapon_ranged_steel_crossbow", 2)
NPC = AddMultiplier(NPC, 16, 5)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_headsman", "Gallows Headsman", 350, "mercveteran.mdl", "npc_medieval_axe")
NPC.Color = {85, 75, 75, 255}
NPC.HeldItems = {"weapon_melee_glass_greataxe"}
NPC.Abilities = {
	{Type = "slam", Interval = 15, Radius = 150, Range = 180, Windup = 1.4, Damage = 1.5, FirstDelay = 6},
}
NPC = AddDrop(NPC, "money", 70, 90, 150)
NPC = AddDrop(NPC, "dm_gallows_tally", 40)
NPC = AddDrop(NPC, "weapon_melee_silver_beardedaxe", 2)
NPC = AddDrop(NPC, "weapon_melee_glass_greataxe", 1)
NPC = AddMultiplier(NPC, 40, 6)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_hangman", "Gib Rook", 350, "mercveteran.mdl", "npc_medieval_axe")
NPC.Title = "The Hangman of the Knoll"
NPC.Boss = true
NPC.Color = {95, 85, 80, 255}
NPC.HeldItems = {"weapon_melee_iron_greataxe"}
NPC.Abilities = {
	{Type = "slam", Interval = 14, Radius = 160, Range = 190, Windup = 1.4, Damage = 1.6, FirstDelay = 6},
	{Type = "enrage", Health = 0.35, Damage = 1.4, Line = "Gib Rook: \"There's rope enough for you too!\""},
}
NPC = AddDrop(NPC, "money", 100, 150, 260)
NPC = AddDrop(NPC, "dm_company_toll", 100, 1, 2)
NPC = AddDrop(NPC, "dm_ashbeads", 100, 1, 2)
NPC = AddDrop(NPC, "weapon_melee_waraxe", 15)
NPC = AddDrop(NPC, "weapon_melee_iron_greataxe", 2)
NPC = AddDrop(NPC, "armor_helm_paddedcoif", 10)
NPC = AddMultiplier(NPC, 55, 5)
Register.NPC(NPC)

local NPC = GallowsMelee("bandit_gallowsmaster", "Jasper Crane", 800, "hedgeknight.mdl", "npc_medieval_axe")
NPC.Title = "The Gallowsmaster"
NPC.Boss = true
NPC.Color = {80, 70, 70, 255}
NPC.HeldItems = {"unique_long_drop"}
NPC.Abilities = {
	{Type = "slam", Interval = 12, Radius = 190, Range = 210, Windup = 1.3, Damage = 1.8, Sound = "physics/wood/wood_plank_break1.wav"},
	{Type = "blink", Behind = true, Range = 700, Interval = 17, FirstDelay = 10, Sound = "npc/fast_zombie/claw_miss2.wav"},
	{Type = "summon", Health = 0.6, NPC = {"bandit_cutthroat"}, Count = 2, Rise = false, Bound = false, LevelOffset = -3, Sound = "ambient/alarms/warningbell1.wav", Line = "Crane whistles, and knives come out of the dark!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Line = "Jasper Crane laughs: every road ends at a rope!"},
}
NPC.EliteLoot = {Epic = {"unique_long_drop"}}
NPC = AddDrop(NPC, "money", 100, 450, 700)
NPC = AddDrop(NPC, "unique_cranes_noose", 8)
NPC = AddDrop(NPC, "weapon_melee_silver_beardedaxe", 15)
NPC = AddDrop(NPC, "armor_helm_greathelm", 10)
NPC = AddMultiplier(NPC, 90, 8)
Register.NPC(NPC)

local NPC = MorvaineMelee("hand_enforcer", "King's Enforcer", 400, RedSide .. "chvrouge.mdl", {"weapon_melee_ebony_mace", "armor_shield_graven"})
NPC.Color = {80, 80, 95, 255}
NPC.Abilities = {
	{Type = "warcry", Health = 0.5, Radius = 500, Damage = 1.25, Duration = 8, Quiet = true, Sound = "physics/metal/metal_solid_impact_hard4.wav"},
}
NPC = AddDrop(NPC, "money", 70, 110, 180)
NPC = AddDrop(NPC, "dm_hand_writ", 30)
NPC = AddDrop(NPC, "weapon_melee_ebony_mace", 2)
NPC = AddDrop(NPC, "armor_shield_graven", 1)
NPC = AddMultiplier(NPC, 36, 6)
Register.NPC(NPC)

local NPC = MorvaineMelee("hand_arbalester", "King's Arbalester", 900, RedSide .. "archerrouge.mdl", {"weapon_ranged_gravensteel_crossbow"})
NPC.Color = {85, 85, 100, 255}
NPC.Ranged = {Range = 1700, Interval = 3.4, Windup = 1.1, Speed = 2800, Spread = 8}
NPC = AddDrop(NPC, "money", 70, 110, 180)
NPC = AddDrop(NPC, "item_arrows", 50)
NPC = AddDrop(NPC, "dm_hand_writ", 30)
NPC = AddDrop(NPC, "weapon_ranged_gravensteel_crossbow", 2)
NPC = AddMultiplier(NPC, 16, 6)
Register.NPC(NPC)

local NPC = MorvaineMelee("hand_inquisitor", "King's Inquisitor", 400, RedSide .. "officierrouge.mdl", {"weapon_melee_gravensteel_longsword"})
NPC.Color = {65, 62, 75, 255}
NPC.Abilities = {
	{Type = "parry", Interval = 9, FirstDelay = 4, Duration = 1.8, Riposte = 1.4, Range = 240, Quiet = true},
}
NPC = AddDrop(NPC, "money", 75, 130, 210)
NPC = AddDrop(NPC, "dm_hand_writ", 40)
NPC = AddDrop(NPC, "weapon_melee_gravensteel_longsword", 2)
NPC = AddMultiplier(NPC, 26, 6)
Register.NPC(NPC)

local NPC = MorvaineMelee("hand_quaile", "Ser Roderick Quaile", 350, RedSide .. "generalrouge.mdl", {"unique_kings_warrant", "armor_shield_graven"})
NPC.Title = "The Hand of the King"
NPC.Boss = true
NPC.Color = {70, 65, 82, 255}
NPC.Abilities = {
	{Type = "parry", Interval = 11, FirstDelay = 6, Duration = 2, Riposte = 1.6, Range = 260, Line = "Quaile raises his mace and waits. Hold your swing!"},
	{Type = "slam", Interval = 13, Radius = 190, Range = 210, Windup = 1.3, Damage = 1.8, FirstDelay = 9},
	{Type = "summon", Health = 0.6, NPC = {"hand_enforcer"}, Count = 2, Rise = false, Bound = false, LevelOffset = -4, Sound = "ambient/alarms/warningbell1.wav", Line = "Quaile calls the King's watch!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "Quaile: \"Everything you do here goes in my report!\""},
}
NPC.EliteLoot = {Epic = {"unique_kings_warrant"}}
NPC = AddDrop(NPC, "money", 100, 1200, 1800)
NPC = AddDrop(NPC, "dm_hand_seal", 100)
NPC = AddDrop(NPC, "unique_writ_of_seizure", 8)
NPC = AddDrop(NPC, "weapon_melee_gravensteel_mace", 15)
NPC = AddDrop(NPC, "armor_shield_graven", 10)
NPC = AddMultiplier(NPC, 95, 8)
Register.NPC(NPC)

local NPC = MorvaineMelee("keep_gravenguard", "Gravenguard", 400, RedSide .. "groyalrouge.mdl", {"weapon_melee_gravensteel_beardedaxe", "armor_shield_graven"})
NPC.Color = {135, 120, 160, 255}
NPC.Abilities = {
	{Type = "guard", Interval = 12, FirstDelay = 5, Duration = 3, Reduction = 0.7, Quiet = true},
}
NPC = AddDrop(NPC, "money", 70, 140, 220)
NPC = AddDrop(NPC, "weapon_melee_gravensteel_beardedaxe", 2)
NPC = AddDrop(NPC, "armor_shield_graven", 1)
NPC = AddDrop(NPC, "armor_helm_graven", 1)
NPC = AddMultiplier(NPC, 40, 6)
Register.NPC(NPC)

local NPC = MorvaineMelee("keep_bladesworn", "Valcrest Bladesworn", 400, RedSide .. "harmesrouge00.mdl", {"weapon_melee_gravensteel_zweihander"})
NPC.Color = {225, 220, 235, 255}
NPC.Abilities = {
	{Type = "parry", Interval = 10, FirstDelay = 5, Duration = 1.6, Riposte = 1.4, Range = 240, Quiet = true},
	{Type = "lunge", Interval = 11, FirstDelay = 7, Range = 520, MinRange = 200, Radius = 110, Windup = 0.9, Damage = 1.5, Quiet = true},
}
NPC = AddDrop(NPC, "money", 75, 150, 240)
NPC = AddDrop(NPC, "weapon_melee_gravensteel_bastard", 2)
NPC = AddDrop(NPC, "weapon_melee_gravensteel_zweihander", 1)
NPC = AddDrop(NPC, "armor_shoulder_graven", 1)
NPC = AddMultiplier(NPC, 28, 7)
Register.NPC(NPC)

local NPC = MorvaineMelee("keep_castellan", "Gerold Voss", 350, RedSide .. "generalrouge.mdl", {"weapon_melee_gravensteel_maul"})
NPC.Title = "Castellan of Gravenmark Keep"
NPC.Boss = true
NPC.Color = {150, 130, 175, 255}
NPC.Abilities = {
	{Type = "guard", Interval = 15, FirstDelay = 7, Duration = 4, Reduction = 0.75, Line = "Voss sets his feet and holds his maul across his body. Wait for it to drop!"},
	{Type = "slam", Interval = 12, Radius = 210, Range = 220, Windup = 1.3, Damage = 1.9, FirstDelay = 4},
	{Type = "summon", Health = 0.5, NPC = {"keep_gravenguard"}, Count = 2, Rise = false, Bound = false, LevelOffset = -3, Sound = "ambient/alarms/train_horn_distant1.wav", Line = "Voss blows the wall horn. Wardens come running!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "Voss: \"Thirty years on this wall! You'll not have it in an afternoon!\""},
}
NPC = AddDrop(NPC, "money", 100, 1500, 2200)
NPC = AddDrop(NPC, "unique_wallwardens_ring", 8)
NPC = AddDrop(NPC, "dm_narpan_rim", 100, 1, 1)
NPC = AddDrop(NPC, "weapon_melee_gravensteel_maul", 15)
NPC = AddDrop(NPC, "armor_helm_graven", 10)
NPC = AddMultiplier(NPC, 100, 8)
Register.NPC(NPC)

local NPC = MorvaineMelee("valcrest_corvin", "Corvin Valcrest", 750, RedSide .. "roirouge.mdl", {"unique_the_other_hand"})
NPC.Title = "The Prince Who Never Lost"
NPC.Boss = true
NPC.Abilities = {
	{Type = "parry", Interval = 10, FirstDelay = 5, Duration = 2, Riposte = 1.8, Range = 260, Line = "Corvin tosses his sword to his other hand and waits. Hold your swing!"},
	{Type = "lunge", Interval = 9, FirstDelay = 8, Range = 650, MinRange = 180, Radius = 120, Windup = 0.8, Damage = 1.8, Quiet = true},
	{Type = "blink", Interval = 16, FirstDelay = 12, Behind = true, Range = 600, Sound = "weapons/iceaxe/iceaxe_swing1.wav"},
	{Type = "summon", Health = 0.6, NPC = {"keep_bladesworn"}, Count = 2, Rise = false, Bound = false, LevelOffset = -4, Sound = "ambient/alarms/warningbell1.wav", Line = "Corvin: \"Bladesworn, to me. Watch how it's done.\""},
	{Type = "enrage", Health = 0.3, Damage = 1.4, Line = "Corvin: \"Good. Nobody has made me work this hard since my father's master-at-arms.\""},
}
NPC.Surrender = {Health = 0.06, Linger = 6, Line = "Corvin lowers his sword and goes down on one knee. \"Enough. I yield.\" He sounds surprised."}
NPC.EliteLoot = {Rolls = 2, Epic = {"unique_the_other_hand"}}
NPC = AddDrop(NPC, "money", 100, 3000, 4500)
NPC = AddDrop(NPC, "dm_hand_copy", 100)
NPC = AddDrop(NPC, "weapon_melee_daedric_longsword", 10)
NPC = AddMultiplier(NPC, 110, 9)
Register.NPC(NPC)
