local Mercs = "models/npcs/"
local CitizenKeyValues = {citizentype = 4}
local SkeletonBase = "models/Humans/Group03/male_07.mdl"
local SkeletonModel = "models/player/skeleton.mdl"
local BoneSounds = {"physics/wood/wood_box_break1.wav", "physics/wood/wood_box_break2.wav", "physics/wood/wood_crate_break3.wav"}

local function AddDrop(Table, Name, Chance, Min, Max, MinLevel, MaxLevel)
	Table.Drops = Table.Drops or {}
	Table.Drops[Name] = {Chance = Chance, Min = Min, Max = Max, MinLevel = MinLevel, MaxLevel = MaxLevel}
	return Table
end

local function AddMaterialDrops(Table, boolCloth)
	local intBands = #GM.CraftBands
	for intBand = 1, intBands do
		local intMin = intBand == 1 and 1 or (intBand - 1) * 20
		local intMax = intBand == intBands and 150 or intBand * 20 - 1
		if boolCloth then AddDrop(Table, GM.CraftMaterials.cloth[intBand], GM.Combat.ClothDropChance, 1, 1, intMin, intMax) end
		AddDrop(Table, GM.CraftMaterials.leather[intBand], GM.Combat.LeatherDropChance, 1, 1, intMin, intMax)
	end
	return Table
end

local function Defender(Name, PrintName, Model, Weapon, Health)
	local NPC = {}
	NPC.Name = Name
	NPC.PrintName = PrintName
	NPC.Title = "Holding Ulric's Gate"
	NPC.SpawnName = "npc_citizen"
	NPC.Race = "human"
	NPC.DistanceRetreat = 650
	NPC.Model = Mercs .. Model
	NPC.Weapon = Weapon
	NPC.KeyValues = CitizenKeyValues
	NPC.HealthPerLevel = Health
	NPC.DamagePerLevel = 1.5
	return NPC
end

local NPC = Defender("raid_defender_shield", "Dunmarrow Gatewarden", "englishconscript.mdl", "npc_short_sword_shield", 45)
Register.NPC(NPC)

local NPC = Defender("raid_defender_crossbow", "Dunmarrow Crossbowman", "mercarbalest.mdl", "npc_short_sword", 30)
NPC.HeldItems = {"weapon_ranged_steel_crossbow"}
NPC.Ranged = {Range = 1600, Hold = true, Interval = 3.2, Windup = 1, Speed = 2600, Spread = 10}
Register.NPC(NPC)

local BandLoot = {
	{"unique_campfire_brand", "unique_stockade_ring"},
	{"unique_sentrys_crossbow", "unique_muster_medallion"},
	{"unique_torn_banner", "unique_gatewardens_shield"},
	{"unique_raidbreaker", "unique_last_stand"},
}

local BandMoney = {{150, 300}, {350, 600}, {700, 1100}, {1300, 2000}}

local function RaidLeader(NPC, intBand, Health, Damage)
	NPC.Boss = true
	NPC.HealthPerLevel = Health
	NPC.DamagePerLevel = Damage
	NPC.EliteLoot = {Rolls = 2, Rarity = {uncommon = 30, rare = 45, epic = 25}, Epic = BandLoot[intBand]}
	AddDrop(NPC, "money", 100, BandMoney[intBand][1], BandMoney[intBand][2])
	return NPC
end

local function GallowsLeader(Name, PrintName, Title, Model, Weapon, intBand, Health, Damage)
	local NPC = {}
	NPC.Name = Name
	NPC.PrintName = PrintName
	NPC.Title = Title
	NPC.SpawnName = "npc_citizen"
	NPC.Race = "bandit"
	NPC.DistanceRetreat = 600
	NPC.Model = Mercs .. Model
	NPC.Weapon = Weapon
	NPC.KeyValues = CitizenKeyValues
	AddMaterialDrops(NPC, true)
	return RaidLeader(NPC, intBand, Health, Damage)
end

local function BarrowLeader(Name, PrintName, Title, HeldItems, intBand, Health, Damage)
	local NPC = {}
	NPC.Name = Name
	NPC.PrintName = PrintName
	NPC.Title = Title
	NPC.SpawnName = "npc_citizen"
	NPC.Race = "undead"
	NPC.DistanceRetreat = 600
	NPC.Model = SkeletonBase
	NPC.Weapon = "weapon_crowbar"
	NPC.KeyValues = CitizenKeyValues
	NPC.SkinModel = SkeletonModel
	NPC.HeldItems = HeldItems
	NPC.Mute = true
	NPC.DeathSound = BoneSounds
	AddMaterialDrops(NPC, false)
	return RaidLeader(NPC, intBand, Health, Damage)
end

local NPC = GallowsLeader("raid_leader_bandit_1", "Coll Varrick", "Raid-Captain of the Gallows Company", "mercveteran.mdl", "npc_long_sword_shield", 1, 55, 4)
NPC.Abilities = {
	{Type = "warcry", Interval = 22, FirstDelay = 6, Radius = 700, Damage = 1.3, Duration = 10, Line = "Varrick roars: \"Burn the tents and take the stores!\""},
	{Type = "enrage", Health = 0.35, Damage = 1.4, Line = "Coll Varrick spits blood and swings wildly!"},
}
NPC = AddDrop(NPC, "dm_company_toll", 100, 1, 2)
NPC = AddDrop(NPC, "weapon_melee_waraxe", 12)
Register.NPC(NPC)

local NPC = GallowsLeader("raid_leader_bandit_2", "Hesk the Torch", "Firebrand of the Gallows Company", "mercfootman.mdl", "npc_medieval_axe", 2, 65, 5)
NPC.Color = {120, 95, 85, 255}
NPC.Abilities = {
	{Type = "slam", Interval = 12, FirstDelay = 5, Radius = 180, Range = 200, Windup = 1.3, Damage = 1.6, Sound = "ambient/fire/ignite.wav"},
	{Type = "warcry", Health = 0.6, Radius = 800, Damage = 1.3, Duration = 12, Line = "Hesk the Torch howls: \"Light it all!\""},
	{Type = "enrage", Health = 0.3, Damage = 1.4},
}
NPC = AddDrop(NPC, "dm_company_toll", 100, 1, 2)
NPC = AddDrop(NPC, "weapon_melee_steel_beardedaxe", 12)
Register.NPC(NPC)

local NPC = GallowsLeader("raid_leader_bandit_3", "Sir Aldo Crake", "Banner-Knight of the Gallows Company", "hedgeknight.mdl", "npc_silver_sword_shield", 3, 75, 7)
NPC.HeldItems = {"unique_torn_banner"}
NPC.Abilities = {
	{Type = "guard", Interval = 16, FirstDelay = 6, Duration = 3, Reduction = 0.7, Line = "Crake plants the banner and sets his feet. Wait for his guard to drop!"},
	{Type = "lunge", Interval = 11, FirstDelay = 9, Range = 520, MinRange = 200, Radius = 110, Windup = 0.9, Damage = 1.5},
	{Type = "warcry", Health = 0.5, Radius = 800, Damage = 1.35, Duration = 12, Line = "Crake raises the banner: \"To me! The gate is ours!\""},
	{Type = "enrage", Health = 0.25, Damage = 1.5},
}
NPC = AddDrop(NPC, "weapon_melee_silver_partisan", 10)
Register.NPC(NPC)

local NPC = GallowsLeader("raid_leader_bandit_4", "Varga Hollowhand", "Warlord of the Gallows Company", "raubritter.mdl", "npc_silver_sword", 4, 85, 8)
NPC.Color = {95, 85, 85, 255}
NPC.HeldItems = {"unique_raidbreaker"}
NPC.Abilities = {
	{Type = "parry", Interval = 11, FirstDelay = 6, Duration = 2, Riposte = 1.6, Range = 260, Line = "Hollowhand raises his axe and waits. Hold your swing!"},
	{Type = "lunge", Interval = 10, FirstDelay = 9, Range = 600, MinRange = 180, Radius = 120, Windup = 0.85, Damage = 1.6},
	{Type = "summon", Health = 0.6, NPC = {"bandit_cutthroat"}, Count = 2, Rise = false, Bound = false, LevelOffset = -4, Sound = "ambient/alarms/warningbell1.wav", Line = "Hollowhand whistles, and cutthroats come over the palisade!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "Varga Hollowhand: \"I'll have this camp if I have to burn it to the ground!\""},
}
NPC = AddDrop(NPC, "weapon_melee_ebony_beardedaxe", 10)
Register.NPC(NPC)

local NPC = BarrowLeader("raid_leader_undead_1", "The Grave-Reaver", "Raider from the Barrows", {"weapon_melee_shortsword", "armor_shield_round"}, 1, 55, 4)
NPC.Color = {200, 190, 160, 255}
NPC.Abilities = {
	{Type = "slam", Interval = 13, FirstDelay = 5, Radius = 170, Range = 200, Windup = 1.3, Damage = 1.5, Sound = "npc/zombie/zombie_alert1.wav"},
	{Type = "enrage", Health = 0.35, Damage = 1.4, Sound = "npc/zombie/zombie_pain6.wav", Line = "The Grave-Reaver's bones blaze with grave-light!"},
}
Register.NPC(NPC)

local NPC = BarrowLeader("raid_leader_undead_2", "The Bone Marshal", "Who Musters the Dead", {"weapon_melee_steel_mace", "armor_shield_guard"}, 2, 65, 5)
NPC.Color = {180, 185, 200, 255}
NPC.Abilities = {
	{Type = "guard", Interval = 16, FirstDelay = 6, Duration = 3, Reduction = 0.7, Line = "The Bone Marshal locks its shield. Wait it out!"},
	{Type = "slam", Interval = 12, FirstDelay = 9, Radius = 180, Range = 200, Windup = 1.3, Damage = 1.6, Sound = "npc/zombie/zombie_alert2.wav"},
	{Type = "enrage", Health = 0.3, Damage = 1.4, Sound = "npc/zombie/zombie_pain6.wav", Line = "The Bone Marshal rattles and charges!"},
}
Register.NPC(NPC)

local NPC = BarrowLeader("raid_leader_undead_3", "The Hollow Herald", "Banner-Bearer of the Barrows", {"unique_torn_banner"}, 3, 75, 6)
NPC.SkinModel = "models/mailer/characters/arantir.mdl"
NPC.Color = {150, 150, 140, 255}
NPC.Abilities = {
	{Type = "drain", Interval = 14, FirstDelay = 5, Range = 900, Radius = 150, Windup = 1.5, Damage = 1.3, Heal = 0.03, Line = "The Hollow Herald drinks the warmth from the camp!"},
	{Type = "slam", Interval = 12, FirstDelay = 9, Radius = 180, Range = 200, Windup = 1.3, Damage = 1.6, Sound = "npc/zombie/zombie_alert1.wav"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "The Hollow Herald shrieks. The banner snaps in a wind nobody feels."},
}
NPC.DeathSound = {"npc/stalker/go_alert2a.wav"}
NPC = AddDrop(NPC, "ud_bone_candle", 60)
Register.NPC(NPC)

local NPC = BarrowLeader("raid_leader_undead_4", "The Barrow Warlord", "Last Captain of the Hill-Kings", {"unique_raidbreaker", "armor_shield_graven"}, 4, 85, 8)
NPC.Color = {215, 195, 150, 255}
NPC.Abilities = {
	{Type = "slam", Interval = 11, FirstDelay = 5, Radius = 200, Range = 220, Windup = 1.3, Damage = 1.8, Sound = "npc/zombie/zombie_alert1.wav"},
	{Type = "guard", Interval = 18, FirstDelay = 9, Duration = 4, Reduction = 0.75, Line = "The Barrow Warlord raises its shield of bone. Wait it out!"},
	{Type = "summon", Health = 0.5, NPC = {"undead_wight"}, Count = 2, LevelOffset = -4, Sound = "npc/stalker/go_alert2a.wav", Line = "The Barrow Warlord calls its household up through the camp floor!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Sound = "npc/zombie/zombie_pain6.wav", Line = "The Barrow Warlord howls for the camp to burn!"},
}
NPC = AddDrop(NPC, "ud_ledger_page", 100, 1, 2)
Register.NPC(NPC)
