local Bloodstone = "models/monsters/"
local BearModel = "models/animals/bear.mdl"
local LynxModel = "models/animals/lynx.mdl"
local PumaModel = "models/animals/puma.mdl"
local Werewolf = "dragoteryx/skyrim/werewolf/"

local function Animal(Name, PrintName, Title, Model, tblAnimal)
	local NPC = {}
	NPC.Name = Name
	NPC.PrintName = PrintName
	NPC.Title = Title
	NPC.SpawnName = "npc_ud_animal"
	NPC.Race = "beast"
	NPC.Model = Model
	NPC.Boss = true
	tblAnimal.IgnoreLevelGap = tblAnimal.IgnoreLevelGap or 200
	NPC.Animal = tblAnimal
	NPC.DistanceRetreat = tblAnimal.Leash or 1800
	return NPC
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

local function AddHides(Table, Chance, Max)
	local tblBands = GM.CraftMaterials.leather
	for intBand = 1, #tblBands do
		local intMin = intBand == 1 and 1 or (intBand - 1) * 20
		local intMax = intBand == #tblBands and 150 or intBand * 20 - 1
		AddDrop(Table, tblBands[intBand], Chance, 1, Max or 1, intMin, intMax)
	end
	return Table
end

local function RareLoot(tblEpic)
	return {Rolls = 2, Rarity = {uncommon = 20, rare = 50, epic = 30}, Epic = tblEpic}
end

local BiteHits = {"hit/hit_1.mp3", "hit/hit_2.mp3", "hit/hit_3.mp3", "hit/hit_4.mp3"}

local WolfSounds = {
	Alert = {"wolf/wolf_alert.mp3"},
	Aggro = {"wolf/wolf_alert.mp3"},
	Attack = {"wolf/wolf_attack.mp3"},
	Death = {"wolf/wolf_death.mp3"},
}

local RatSounds = {
	Alert = {"rat/rat_alert.mp3"},
	Aggro = {"rat/rat_alert.mp3"},
	Attack = {"rat/rat_attack.mp3"},
	Death = {"rat/rat_death.mp3"},
}

local BearSounds = {
	Idle = {"bear/idle1.wav", "bear/idle2.wav", "bear/idle3.wav"},
	Alert = {"bear/attack1.wav", "bear/attack2.wav"},
	Aggro = {"bear/attack2.wav"},
	Attack = {"bear/attack1.wav", "bear/attack2.wav"},
	Pain = {"bear/attack1.wav"},
	Death = {"bear/idle3.wav"},
}

local BearAnim = {Attack = {"attack1", "attack2"}, Alert = "shake"}

local CatSounds = {
	Idle = {"puma/idle1.wav"},
	Alert = {"lynx/idle_inactive.wav"},
	Aggro = {"leopard/attack1.wav"},
	Attack = {"puma/attack1.wav", "jaguar/attack1.wav"},
	Pain = {"puma/attack1.wav"},
	Death = {"puma/idle1.wav"},
}

local DeerSounds = {
	Idle = {"deer/idle1.wav"},
	Alert = {"deer/deer_alert.mp3"},
	Aggro = {"deer/deer_alert.mp3"},
	Attack = {"deer/deer_alert.mp3"},
	Pain = {"deer/deer_alert.mp3"},
	Death = {"deer/deer_death.mp3"},
}

local WerewolfSounds = {
	Idle = {Werewolf .. "growl1.ogg", Werewolf .. "growl2.ogg", Werewolf .. "growl3.ogg"},
	Aggro = {Werewolf .. "howl.ogg"},
	Attack = {Werewolf .. "attack1.ogg", Werewolf .. "attack2.ogg", Werewolf .. "attack3.ogg"},
	Pain = {Werewolf .. "injured1.ogg", Werewolf .. "injured2.ogg"},
	Death = {Werewolf .. "death1.ogg"},
}

local NPC = Animal("rare_crownhorn", "Crownhorn", "The Great Stag", Bloodstone .. "mdl_creature_deer.mdl", {
	Temperament = "territorial",
	WalkSpeed = 70,
	RunSpeed = 330,
	AggroRange = 320,
	WarnRange = 800,
	WarnTime = 2,
	WanderRadius = 300,
	Leash = 1800,
	Scale = 1.35,
	FlinchChance = 0.1,
	SoundPitch = {76, 86},
	SoundLevel = 85,
	Sounds = DeerSounds,
	Attack = {Range = 50, Interval = 1.7, HitTime = 0.5, Knockback = 240, HitSound = BiteHits},
})
NPC.Color = {235, 215, 185, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 11, FirstDelay = 4, Range = 520, MinRange = 170, Radius = 115, Windup = 0.8, Damage = 1.5, Sound = "deer/deer_alert.mp3", Line = "Crownhorn lowers his antlers and charges!"},
	{Type = "slam", Interval = 16, FirstDelay = 9, Radius = 160, Range = 190, Windup = 1.1, Damage = 1.4, Sound = "deer/deer_alert.mp3", Line = "Crownhorn rears up to bring his hooves down on you. Get clear!"},
	{Type = "enrage", Health = 0.3, Damage = 1.4, Sound = "deer/deer_alert.mp3", Line = "Crownhorn bellows and tears up the turf!"},
}
NPC.EliteLoot = RareLoot({"unique_crownhorn_band", "unique_hartsong"})
NPC.Rare = {Min = 8, Max = 24, When = 2, Hint = "Antlers crack against the branches somewhere to the %s. Something big is moving through the trees.", Sound = "deer/deer_alert.mp3"}
NPC = AddMultiplier(NPC, 36, 3)
NPC = AddDrop(NPC, "money", 100, 60, 140)
NPC = AddHides(NPC, 100, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 2, 3)
Register.NPC(NPC)

local NPC = Animal("rare_redmaw", "Redmaw", "Terror of the Grey Run", Bloodstone .. "mdl_creature_wolf.mdl", {
	Temperament = "predator",
	Pack = "wolves",
	WalkSpeed = 80,
	RunSpeed = 320,
	AggroRange = 650,
	PackRange = 1100,
	WanderRadius = 300,
	Leash = 1800,
	Scale = 1.6,
	FlinchChance = 0.1,
	SoundPitch = {68, 78},
	SoundLevel = 88,
	Sounds = WolfSounds,
	Attack = {Range = 45, Interval = 1.3, HitTime = 0.45, Knockback = 180, HitSound = BiteHits},
})
NPC.Color = {205, 150, 125, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 9, FirstDelay = 4, Range = 550, MinRange = 170, Radius = 110, Windup = 0.7, Damage = 1.5, Line = "Redmaw crouches to spring!"},
	{Type = "warcry", Interval = 24, FirstDelay = 8, Radius = 1000, Duration = 10, Damage = 1.3, Sound = "wolf/wolf_alert.mp3", Line = "Redmaw howls, and every wolf on the Run howls back!"},
	{Type = "summon", Health = 0.5, NPC = {"animal_wolf"}, Count = 2, Rise = false, LevelOffset = -6, Sound = "wolf/wolf_alert.mp3", Line = "Grey wolves slink out of the trees at Redmaw's call!"},
	{Type = "enrage", Health = 0.25, Damage = 1.4, Line = "Redmaw goes berserk!"},
}
NPC.EliteLoot = RareLoot({"unique_redmaw_fang"})
NPC.Rare = {Min = 18, Max = 36, When = 0, Hint = "A long howl rises from the %s, deeper than any wolf you know.", Sound = "wolf/wolf_alert.mp3"}
NPC = AddMultiplier(NPC, 42, 4)
NPC = AddDrop(NPC, "money", 100, 120, 260)
NPC = AddHides(NPC, 100, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 1, 2)
Register.NPC(NPC)

local NPC = Animal("rare_tawnyclaw", "Tawnyclaw", "The Hill Cat", PumaModel, {
	Temperament = "predator",
	WalkSpeed = 40,
	RunSpeed = 330,
	AggroRange = 420,
	WanderRadius = 280,
	WanderDelay = {8, 16},
	Leash = 1700,
	Scale = 1.1,
	Ragdoll = false,
	Corpse = 4,
	FlinchChance = 0,
	SoundPitch = {86, 94},
	SoundLevel = 85,
	Sounds = CatSounds,
	Attack = {Range = 25, Interval = 1.4, HitTime = 0.6, HitSound = BiteHits},
})
NPC.Abilities = {
	{Type = "lunge", Interval = 7, FirstDelay = 2, Range = 520, MinRange = 140, Radius = 95, Windup = 0.5, Damage = 1.6, Sound = "lynx/idle_inactive.wav", Line = "Tawnyclaw flattens herself in the grass to pounce!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = "leopard/attack1.wav", Line = "Tawnyclaw spits and lashes out wildly!"},
}
NPC.EliteLoot = RareLoot({"unique_tawnyclaw_eye"})
NPC.Rare = {Min = 30, Max = 50, When = 0, Hint = "Birds burst out of the trees to the %s, and then everything goes quiet. Something is hunting out there.", Sound = "puma/idle1.wav"}
NPC = AddMultiplier(NPC, 44, 5)
NPC = AddDrop(NPC, "money", 100, 200, 400)
NPC = AddHides(NPC, 100, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 60, 1, 2)
Register.NPC(NPC)

local NPC = Animal("rare_scarback", "Old Scarback", "The Bear That Was Hunted", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 275,
	AggroRange = 380,
	WarnRange = 850,
	WarnTime = 2,
	WanderRadius = 250,
	Leash = 1700,
	Scale = 1.3,
	Skin = 0,
	FlinchChance = 0,
	SoundPitch = {76, 86},
	SoundLevel = 88,
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 40, Interval = 1.8, HitTime = 0.65, Knockback = 270, MissSound = {"bear/woosh1.wav"}},
})
NPC.Color = {175, 145, 125, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 12, FirstDelay = 5, Range = 520, MinRange = 180, Radius = 125, Windup = 0.8, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Old Scarback drops low and charges!"},
	{Type = "slam", Interval = 14, FirstDelay = 9, Radius = 200, Range = 230, Windup = 1.3, Damage = 1.7, Sound = "bear/attack1.wav", Line = "Old Scarback rears up to crash down on you. Get clear!"},
	{Type = "warcry", Interval = 30, FirstDelay = 12, Radius = 1000, Duration = 10, Damage = 1.3, Sound = "bear/attack2.wav", Line = "Old Scarback roars, and the whole wood goes still!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Old Scarback goes berserk, every old arrow wound bleeding!"},
}
NPC.EliteLoot = RareLoot({"unique_scarback_hide", "unique_scarback_claw"})
NPC.Rare = {Min = 44, Max = 64, When = 2, Hint = "Something huge is crashing through the undergrowth to the %s. You can hear the branches snapping from here.", Sound = "bear/attack2.wav"}
NPC = AddMultiplier(NPC, 55, 6)
NPC = AddDrop(NPC, "money", 100, 400, 700)
NPC = AddHides(NPC, 100, 3)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 3, 4)
Register.NPC(NPC)

local NPC = Animal("rare_mournhowl", "Mournhowl", "The Black Wolf", Bloodstone .. "mdl_creature_slvrwolf.mdl", {
	Temperament = "predator",
	Pack = "mournhowl",
	WalkSpeed = 80,
	RunSpeed = 330,
	AggroRange = 700,
	WanderRadius = 300,
	Leash = 1800,
	Scale = 1.3,
	FlinchChance = 0.1,
	SoundPitch = {60, 70},
	SoundLevel = 90,
	Sounds = WolfSounds,
	Attack = {Range = 50, Interval = 1.3, HitTime = 0.45, Knockback = 200, HitSound = BiteHits},
})
NPC.Color = {75, 70, 82, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 9, FirstDelay = 4, Range = 600, MinRange = 180, Radius = 120, Windup = 0.6, Damage = 1.6, Line = "Mournhowl crouches to spring!"},
	{Type = "warcry", Interval = 26, FirstDelay = 8, Radius = 1100, Duration = 10, Damage = 1.3, Sound = "wolf/wolf_alert.mp3", Line = "Mournhowl howls, long and low. Nothing answers, and something in you wants to."},
	{Type = "summon", Health = 0.5, NPC = {"animal_dreadwolf"}, Count = 2, Rise = false, LevelOffset = -8, Sound = "wolf/wolf_alert.mp3", Line = "Dread wolves come out of the dark at Mournhowl's call!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "Mournhowl goes berserk!"},
}
NPC.EliteLoot = RareLoot({"unique_mournhowl_mantle"})
NPC.Rare = {Min = 58, Max = 82, When = 0, Hint = "A howl drifts in from the %s, low and long. Nothing answers it.", Sound = "wolf/wolf_alert.mp3"}
NPC = AddMultiplier(NPC, 52, 6)
NPC = AddDrop(NPC, "money", 100, 600, 1000)
NPC = AddHides(NPC, 100, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 1, 2)
Register.NPC(NPC)

local NPC = {}
NPC.Name = "rare_huntsman"
NPC.PrintName = "The Hollow Huntsman"
NPC.Title = "Who Hunts the Hunters"
NPC.SpawnName = "npc_citizen"
NPC.Race = "undead"
NPC.DistanceRetreat = 1400
NPC.Model = "models/npcs/mercveteran.mdl"
NPC.Weapon = "npc_short_sword"
NPC.KeyValues = {citizentype = 4}
NPC.HeldItems = {"weapon_ranged_silver_recurve"}
NPC.Ranged = {Range = 1600, Interval = 2.6, Windup = 0.8, Speed = 2400, Spread = 9}
NPC.Mute = true
NPC.Boss = true
NPC.Color = {150, 205, 175, 255}
NPC.RenderAlpha = 160
NPC.DeathSound = {"ambient/levels/citadel/weapon_disintegrate2.wav"}
NPC.Abilities = {
	{Type = "blink", Behind = true, Interval = 12, Range = 900, FirstDelay = 6, Sound = "ambient/wind/wind_snippet2.wav"},
	{Type = "summon", Health = 0.6, NPC = {"animal_wolf"}, Count = 2, Rise = false, LevelOffset = -8, Sound = "ambient/levels/citadel/strange_talk3.wav", Line = "The Huntsman's hounds come baying out of the dark!"},
	{Type = "guard", Health = 0.35, Duration = 5, Reduction = 0.8, Line = "The Huntsman fades half out of the world!"},
	{Type = "enrage", Health = 0.2, Damage = 1.4, Line = "The Huntsman draws faster, and his eyes burn green!"},
}
NPC.EliteLoot = RareLoot({"unique_hollow_horn", "unique_huntsmans_recurve"})
NPC.Rare = {Min = 66, Max = 92, When = 1, Hint = "A hunting horn sounds somewhere to the %s. Nobody living blows a horn like that.", Sound = "ambient/levels/citadel/strange_talk3.wav"}
NPC = AddMultiplier(NPC, 50, 5)
NPC = AddDrop(NPC, "money", 100, 800, 1300)
NPC = AddDrop(NPC, "item_arrows", 100, 20, 40)
Register.NPC(NPC)

local NPC = Animal("rare_greyghost", "The Grey Ghost", "Lynx of the High Moor", LynxModel, {
	Temperament = "predator",
	WalkSpeed = 36,
	RunSpeed = 340,
	AggroRange = 380,
	WanderRadius = 250,
	WanderDelay = {8, 16},
	Leash = 1600,
	Scale = 1.45,
	Ragdoll = false,
	Corpse = 4,
	FlinchChance = 0,
	SoundPitch = {80, 88},
	SoundLevel = 85,
	Sounds = CatSounds,
	Attack = {Range = 40, Interval = 1.4, HitTime = 0.7, HitSound = BiteHits},
})
NPC.Color = {205, 205, 215, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 7, FirstDelay = 2, Range = 500, MinRange = 150, Radius = 100, Windup = 0.5, Damage = 1.6, Sound = "lynx/idle_inactive.wav", Line = "The Grey Ghost bunches up to pounce!"},
	{Type = "blink", Behind = true, Interval = 14, Range = 600, FirstDelay = 6, Sound = "lynx/idle_inactive.wav"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = "leopard/attack1.wav", Line = "The Grey Ghost hisses and goes wild!"},
}
NPC.EliteLoot = RareLoot({"unique_greyghost_treads"})
NPC.Rare = {Min = 76, Max = 102, When = 0, Hint = "Your neck prickles. Something pale is watching you from the trees to the %s.", Sound = "lynx/idle_inactive.wav"}
NPC = AddMultiplier(NPC, 52, 6)
NPC = AddDrop(NPC, "money", 100, 800, 1400)
NPC = AddHides(NPC, 100, 2)
Register.NPC(NPC)

local NPC = Animal("rare_gnawbone", "Gnawbone", "Mother of Rats", Bloodstone .. "mdl_creature_eyerat.mdl", {
	Temperament = "predator",
	Pack = "rats",
	WalkSpeed = 55,
	RunSpeed = 230,
	AggroRange = 500,
	PackRange = 900,
	WanderRadius = 250,
	Leash = 1500,
	Scale = 1.6,
	FlinchChance = 0,
	SoundPitch = {55, 65},
	SoundLevel = 88,
	Sounds = RatSounds,
	Attack = {Range = 15, Interval = 1.4, HitTime = 0.45, Knockback = 160, HitSound = BiteHits},
})
NPC.Color = {155, 140, 128, 255}
NPC.Abilities = {
	{Type = "summon", Health = 0.8, NPC = {"animal_giantrat", "animal_rat"}, Count = 2, Max = 4, Rise = false, LevelOffset = -8, Sound = "rat/rat_alert.mp3", Line = "Rats pour out of the ground at Gnawbone's squeal!"},
	{Type = "summon", Health = 0.45, NPC = {"animal_giantrat", "animal_rat"}, Count = 2, Max = 4, Rise = false, LevelOffset = -8, Sound = "rat/rat_alert.mp3", Line = "More rats swarm up out of the grass!"},
	{Type = "drain", Interval = 15, FirstDelay = 9, Range = 700, Radius = 150, Windup = 1.4, Damage = 1.4, Heal = 0.04, Sound = "rat/rat_alert.mp3", Line = "Gnawbone retches up a cloud of plague. Get out of it!"},
	{Type = "lunge", Interval = 11, FirstDelay = 4, Range = 480, MinRange = 170, Radius = 110, Windup = 0.7, Damage = 1.4, Line = "Gnawbone gathers herself to leap!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "Gnawbone shrieks and goes berserk!"},
}
NPC.EliteLoot = RareLoot({"unique_gnawbone"})
NPC.Rare = {Min = 92, Max = 120, When = 0, Hint = "Rats are streaming out of the grass to the %s, all of them running the same way. Something is calling them.", Sound = "rat/rat_alert.mp3"}
NPC = AddMultiplier(NPC, 58, 6)
NPC = AddDrop(NPC, "money", 100, 1000, 1700)
NPC = AddHides(NPC, 100, 2)
Register.NPC(NPC)

local NPC = Animal("rare_vargr", "The Ashen Vargr", "Moon-Cursed", "models/dragoteryx/skyrim/werewolf2.mdl", {
	Temperament = "predator",
	WalkSpeed = 90,
	RunSpeed = 340,
	AggroRange = 750,
	WanderRadius = 250,
	Leash = 1500,
	FlinchChance = 0.1,
	SoundPitch = {86, 94},
	SoundLevel = 92,
	Sounds = WerewolfSounds,
	Attack = {Range = 45, Interval = 1.3, HitTime = 0.45, Knockback = 220, HitSound = {Werewolf .. "claw1.ogg", Werewolf .. "claw2.ogg", Werewolf .. "claw3.ogg"}},
})
NPC.Color = {200, 195, 190, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 9, FirstDelay = 4, Range = 600, MinRange = 180, Radius = 115, Windup = 0.6, Damage = 1.6, Sound = Werewolf .. "prepare_attack1.ogg", Line = "The Vargr drops to all fours and charges!"},
	{Type = "slam", Interval = 15, FirstDelay = 10, Radius = 190, Range = 220, Windup = 1.2, Damage = 1.7, Sound = Werewolf .. "shout.ogg", Line = "The Vargr rears up to smash the ground. Get clear!"},
	{Type = "warcry", Interval = 26, FirstDelay = 8, Radius = 1000, Duration = 10, Damage = 1.3, Sound = Werewolf .. "howl.ogg", Line = "The Vargr howls at the moon, and the dark howls back!"},
	{Type = "summon", Health = 0.5, NPC = {"animal_dreadwolf"}, Count = 2, Rise = false, LevelOffset = -8, Sound = Werewolf .. "shout.ogg", Line = "Dread wolves answer the Vargr's call!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Sound = Werewolf .. "shout.ogg", Line = "The Vargr goes berserk!"},
}
NPC.EliteLoot = RareLoot({"unique_vargr_claw"})
NPC.Rare = {Min = 108, Max = 136, When = 1, Hint = "A howl splits the night to the %s. It isn't a wolf. It sounds like a man trying to be one.", Sound = Werewolf .. "howl.ogg"}
NPC = AddMultiplier(NPC, 66, 8)
NPC = AddDrop(NPC, "money", 100, 1400, 2400)
NPC = AddHides(NPC, 100, 3)
Register.NPC(NPC)

local NPC = Animal("rare_kingsbane", "Kingsbane", "The Ancient Bear", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 280,
	AggroRange = 420,
	WarnRange = 900,
	WarnTime = 2,
	WanderRadius = 200,
	Leash = 1600,
	Scale = 1.5,
	Skin = 2,
	FlinchChance = 0,
	SoundPitch = {64, 74},
	SoundLevel = 92,
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 35, Interval = 1.8, HitTime = 0.65, Knockback = 300, MissSound = {"bear/woosh1.wav"}},
})
NPC.Color = {125, 115, 110, 255}
NPC.Abilities = {
	{Type = "lunge", Interval = 11, FirstDelay = 5, Range = 540, MinRange = 180, Radius = 130, Windup = 0.8, Damage = 1.6, Sound = "bear/attack2.wav", Line = "Kingsbane drops low and charges!"},
	{Type = "slam", Interval = 13, FirstDelay = 8, Radius = 230, Range = 260, Windup = 1.3, Damage = 1.8, Sound = "bear/attack1.wav", Line = "Kingsbane rears up to crash down on you. Get clear!"},
	{Type = "warcry", Interval = 28, FirstDelay = 12, Radius = 1300, Duration = 10, Damage = 1.3, Sound = "bear/attack2.wav", Line = "Kingsbane roars, and the whole Chase answers!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Kingsbane goes berserk!"},
}
NPC.EliteLoot = RareLoot({"unique_kingsbane_pelt", "unique_kingsbane_torc"})
NPC.Rare = {Min = 124, Max = 150, When = 0, Hint = "The ground shakes to the %s, slow and heavy, like something enormous waking up.", Sound = "bear/attack2.wav"}
NPC = AddMultiplier(NPC, 72, 8)
NPC = AddDrop(NPC, "money", 100, 2000, 3200)
NPC = AddHides(NPC, 100, 3)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 3, 4)
Register.NPC(NPC)
