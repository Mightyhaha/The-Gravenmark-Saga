local Bloodstone = "models/monsters/"
local PlaceholderModel = "models/antlion.mdl"
local BearModel = "models/animals/bear.mdl"
local Werewolf = "dragoteryx/skyrim/werewolf/"

local function Animal(Name, PrintName, Model, tblAnimal)
	local NPC = {}
	NPC.Name = Name
	NPC.PrintName = PrintName
	NPC.SpawnName = "npc_ud_animal"
	NPC.Race = "beast"
	NPC.Model = Model
	NPC.Animal = tblAnimal
	NPC.DistanceRetreat = tblAnimal.Leash or 1400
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

local AntlionSounds = {
	Idle = {"npc/antlion/idle1.wav", "npc/antlion/idle2.wav", "npc/antlion/idle3.wav"},
	Alert = {"npc/antlion/distract1.wav"},
	Attack = {"npc/antlion/attack_single1.wav", "npc/antlion/attack_single2.wav", "npc/antlion/attack_single3.wav"},
	Pain = {"npc/antlion/pain1.wav", "npc/antlion/pain2.wav"},
	Death = {"npc/antlion/pain1.wav"},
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

local LynxModel = "models/animals/lynx.mdl"

local LynxSounds = {
	Idle = {"puma/idle1.wav"},
	Alert = {"lynx/idle_inactive.wav"},
	Aggro = {"lynx/idle_inactive.wav"},
	Attack = {"puma/attack1.wav"},
	Pain = {"puma/attack1.wav"},
	Death = {"puma/idle1.wav"},
}

local NPC = Animal("animal_wolf", "Grey Wolf", Bloodstone .. "mdl_creature_wolf.mdl", {
	Temperament = "predator",
	Pack = "wolves",
	WalkSpeed = 75,
	RunSpeed = 300,
	AggroRange = 550,
	PackRange = 700,
	FleeHealth = 0.2,
	FleeTime = 4,
	WanderRadius = 400,
	Leash = 1600,
	Scale = 1.15,
	Sounds = WolfSounds,
	Attack = {Range = 40, Interval = 1.3, HitTime = 0.45, HitSound = BiteHits},
})
NPC = AddMultiplier(NPC, 16, 3)
NPC = AddHides(NPC, 45, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 35, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_direwolf", "Dire Wolf", Bloodstone .. "mdl_creature_slvrwolf.mdl", {
	Temperament = "predator",
	Pack = "wolves",
	WalkSpeed = 70,
	RunSpeed = 290,
	AggroRange = 650,
	PackRange = 900,
	WanderRadius = 300,
	Leash = 1800,
	Scale = 0.9,
	SoundPitch = {78, 88},
	Sounds = WolfSounds,
	Attack = {Range = 45, Interval = 1.6, HitTime = 0.5, Knockback = 160, HitSound = BiteHits},
})
NPC.Title = "Leader of the Pack"
NPC.Abilities = {{Type = "lunge", Interval = 12, FirstDelay = 4, Range = 450, MinRange = 160, Radius = 100, Windup = 0.7, Damage = 1.4, Line = "The dire wolf crouches to spring!"}}
NPC = AddMultiplier(NPC, 34, 5)
NPC = AddHides(NPC, 70, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 60, 1, 2)
Register.NPC(NPC)

local NPC = Animal("animal_whitewolf", "White Wolf", Bloodstone .. "mdl_creature_whtwolf.mdl", {
	Temperament = "predator",
	Pack = "whitewolves",
	WalkSpeed = 75,
	RunSpeed = 310,
	AggroRange = 600,
	PackRange = 800,
	FleeHealth = 0.15,
	FleeTime = 4,
	WanderRadius = 400,
	Leash = 1600,
	SoundPitch = {104, 112},
	Sounds = WolfSounds,
	Attack = {Range = 40, Interval = 1.3, HitTime = 0.45, HitSound = BiteHits},
})
NPC = AddMultiplier(NPC, 20, 4)
NPC = AddHides(NPC, 50, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 35, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_stag", "Red Stag", Bloodstone .. "mdl_creature_deer.mdl", {
	Temperament = "skittish",
	WalkSpeed = 65,
	RunSpeed = 340,
	FleeRange = 700,
	SafeRange = 1500,
	FleeTime = 7,
	WanderRadius = 500,
	Leash = 2000,
	Sounds = {Flee = {"deer/deer_alert.mp3"}, Pain = {"deer/deer_alert.mp3"}, Death = {"deer/deer_death.mp3"}},
	Attack = {Range = 45, Interval = 2, HitSound = BiteHits},
})
NPC = AddMultiplier(NPC, 14, 1)
NPC = AddHides(NPC, 60, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 60, 1, 2)
Register.NPC(NPC)

local NPC = Animal("animal_rat", "Plague Rat", Bloodstone .. "mdl_creature_rat.mdl", {
	Temperament = "predator",
	Pack = "rats",
	WalkSpeed = 45,
	RunSpeed = 170,
	AggroRange = 380,
	PackRange = 600,
	WanderRadius = 200,
	Leash = 900,
	Sounds = RatSounds,
	Attack = {Range = 30, Interval = 1.1, HitTime = 0.4, HitSound = BiteHits},
})
NPC = AddMultiplier(NPC, 9, 2)
Register.NPC(NPC)

local NPC = Animal("animal_giantrat", "Giant Rat", Bloodstone .. "mdl_creature_eyerat.mdl", {
	Temperament = "predator",
	Pack = "rats",
	WalkSpeed = 50,
	RunSpeed = 200,
	AggroRange = 450,
	PackRange = 600,
	WanderRadius = 200,
	Leash = 1000,
	SoundPitch = {70, 80},
	Sounds = RatSounds,
	Attack = {Range = 40, Interval = 1.4, HitTime = 0.45, Knockback = 120, HitSound = BiteHits},
})
NPC = AddMultiplier(NPC, 22, 4)
NPC = AddHides(NPC, 20, 1)
Register.NPC(NPC)

local NPC = Animal("roamer_werewolf", "Blackfang", "models/dragoteryx/skyrim/werewolf.mdl", {
	Temperament = "predator",
	WalkSpeed = 90,
	RunSpeed = 330,
	AggroRange = 750,
	WanderRadius = 0,
	Leash = 900,
	IgnoreLevelGap = 200,
	FlinchChance = 0.15,
	SoundLevel = 90,
	Sounds = {
		Idle = {Werewolf .. "growl1.ogg", Werewolf .. "growl2.ogg", Werewolf .. "growl3.ogg"},
		Aggro = {Werewolf .. "howl.ogg"},
		Attack = {Werewolf .. "attack1.ogg", Werewolf .. "attack2.ogg", Werewolf .. "attack3.ogg"},
		Pain = {Werewolf .. "injured1.ogg", Werewolf .. "injured2.ogg"},
		Death = {Werewolf .. "death1.ogg"},
	},
	Attack = {Range = 45, Interval = 1.4, HitTime = 0.45, Knockback = 200, HitSound = {Werewolf .. "claw1.ogg", Werewolf .. "claw2.ogg", Werewolf .. "claw3.ogg"}},
})
NPC.Title = "Werewolf of Bremer Wood"
NPC.Boss = true
NPC.EliteLoot = {Rolls = 2}
NPC.RoamerLine = "A howl rolls through the trees. Blackfang hunts tonight"
NPC.RoamerSound = Werewolf .. "howl.ogg"
NPC.Abilities = {
	{Type = "lunge", Interval = 10, FirstDelay = 4, Range = 550, MinRange = 180, Radius = 110, Windup = 0.7, Damage = 1.5, Sound = Werewolf .. "prepare_attack1.ogg", Line = "Blackfang drops to all fours and charges!"},
	{Type = "warcry", Interval = 25, FirstDelay = 8, Radius = 900, Duration = 10, Damage = 1.3, Sound = Werewolf .. "howl.ogg", Line = "Blackfang howls, and the wolves answer!"},
	{Type = "summon", Health = 0.5, NPC = {"animal_wolf"}, Count = 2, Rise = false, LevelOffset = -8, Sound = Werewolf .. "shout.ogg", Line = "Wolves come out of the dark at Blackfang's call!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = Werewolf .. "shout.ogg", Line = "Blackfang goes berserk!"},
}
NPC = AddMultiplier(NPC, 100, 9)
NPC = AddDrop(NPC, "money", 100, 800, 1600)
NPC = AddHides(NPC, 100, 2)
Register.NPC(NPC)

local NPC = Animal("animal_dreadwolf", "Dread Wolf", Bloodstone .. "mdl_creature_slvrwolf.mdl", {
	Temperament = "predator",
	Pack = "dreadwolves",
	WalkSpeed = 75,
	RunSpeed = 320,
	AggroRange = 650,
	PackRange = 800,
	WanderRadius = 350,
	Leash = 1700,
	SoundPitch = {70, 80},
	Sounds = WolfSounds,
	Attack = {Range = 45, Interval = 1.3, HitTime = 0.45, Knockback = 120, HitSound = BiteHits},
})
NPC = AddMultiplier(NPC, 24, 5)
NPC = AddHides(NPC, 50, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 35, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_lynx", "Shadow Lynx", LynxModel, {
	Temperament = "predator",
	WalkSpeed = 36,
	RunSpeed = 320,
	AggroRange = 350,
	WanderRadius = 250,
	WanderDelay = {8, 16},
	Leash = 1300,
	Ragdoll = false,
	Corpse = 4,
	FlinchChance = 0,
	Sounds = LynxSounds,
	Attack = {Range = 35, Interval = 1.6, HitTime = 0.7, HitSound = BiteHits},
})
NPC.Abilities = {{Type = "lunge", Interval = 8, FirstDelay = 2, Range = 450, MinRange = 150, Radius = 90, Windup = 0.5, Damage = 1.6, Sound = "lynx/idle_inactive.wav", Line = "The lynx bunches up to pounce!"}}
NPC = AddMultiplier(NPC, 18, 6)
NPC = AddHides(NPC, 55, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 25, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_greatbear", "Great Bear", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 265,
	AggroRange = 320,
	WarnRange = 700,
	WarnTime = 2.5,
	WanderRadius = 250,
	Leash = 1500,
	Scale = 1.05,
	Skin = 0,
	FlinchChance = 0,
	SoundPitch = {88, 96},
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 40, Interval = 1.9, HitTime = 0.65, Knockback = 240, MissSound = {"bear/woosh1.wav"}},
})
NPC.Abilities = {
	{Type = "slam", Interval = 13, FirstDelay = 5, Radius = 180, Range = 210, Windup = 1.2, Damage = 1.6, Sound = "bear/attack2.wav", Line = "The great bear rears up to crash down on you. Get clear!"},
	{Type = "enrage", Health = 0.35, Damage = 1.4, Sound = "bear/attack1.wav", Line = "The great bear roars and goes wild!"},
}
NPC = AddMultiplier(NPC, 45, 6)
NPC = AddHides(NPC, 75, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 60, 2, 3)
Register.NPC(NPC)

local NPC = Animal("animal_elderbear", "Elder Bear", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 270,
	AggroRange = 340,
	WarnRange = 750,
	WarnTime = 2.5,
	WanderRadius = 250,
	Leash = 1500,
	Scale = 1.1,
	Skin = 2,
	FlinchChance = 0,
	SoundPitch = {80, 90},
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 45, Interval = 1.9, HitTime = 0.65, Knockback = 250, MissSound = {"bear/woosh1.wav"}},
})
NPC.Abilities = {
	{Type = "lunge", Interval = 13, FirstDelay = 6, Range = 480, MinRange = 180, Radius = 115, Windup = 0.8, Damage = 1.5, Sound = "bear/attack2.wav", Line = "The elder bear drops low and charges!"},
	{Type = "slam", Interval = 15, FirstDelay = 9, Radius = 185, Range = 215, Windup = 1.3, Damage = 1.6, Sound = "bear/attack1.wav", Line = "The elder bear rears up to crash down on you. Get clear!"},
	{Type = "enrage", Health = 0.3, Damage = 1.4, Sound = "bear/attack2.wav", Line = "The elder bear roars and goes wild!"},
}
NPC = AddMultiplier(NPC, 50, 7)
NPC = AddHides(NPC, 80, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 60, 2, 3)
Register.NPC(NPC)

local NPC = Animal("animal_palebear", "Snowmaw", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 275,
	AggroRange = 400,
	WarnRange = 850,
	WarnTime = 2,
	WanderRadius = 200,
	Leash = 1400,
	IgnoreLevelGap = 200,
	Scale = 1.25,
	Skin = 2,
	Material = "gravenmark/animals/snow_bear",
	FlinchChance = 0,
	SoundPitch = {72, 82},
	SoundLevel = 88,
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 50, Interval = 1.8, HitTime = 0.65, Knockback = 280, MissSound = {"bear/woosh1.wav"}},
})
NPC.Title = "The Pale Bear"
NPC.Boss = true
NPC.EliteLoot = {Rolls = 1}
NPC.Abilities = {
	{Type = "lunge", Interval = 11, FirstDelay = 5, Range = 520, MinRange = 180, Radius = 125, Windup = 0.8, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Snowmaw drops low and charges!"},
	{Type = "slam", Interval = 14, FirstDelay = 9, Radius = 200, Range = 230, Windup = 1.3, Damage = 1.7, Sound = "bear/attack1.wav", Line = "Snowmaw rears up to crash down on you. Get clear!"},
	{Type = "warcry", Interval = 30, FirstDelay = 12, Radius = 1200, Duration = 10, Damage = 1.3, Sound = "bear/attack2.wav", Line = "Snowmaw bellows, and every beast on the moor answers!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Snowmaw goes berserk!"},
}
NPC = AddMultiplier(NPC, 70, 8)
NPC = AddDrop(NPC, "money", 100, 700, 1200)
NPC = AddHides(NPC, 100, 3)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 3, 4)
Register.NPC(NPC)

local NPC = Animal("animal_wolfking", "Ashmane", Bloodstone .. "mdl_creature_whtwolf.mdl", {
	Temperament = "predator",
	Pack = "dreadwolves",
	WalkSpeed = 80,
	RunSpeed = 330,
	AggroRange = 700,
	PackRange = 1000,
	WanderRadius = 250,
	Leash = 1500,
	IgnoreLevelGap = 200,
	Scale = 1.6,
	SoundPitch = {58, 66},
	SoundLevel = 90,
	Sounds = WolfSounds,
	Attack = {Range = 50, Interval = 1.3, HitTime = 0.45, Knockback = 220, HitSound = BiteHits},
})
NPC.Title = "The Wolf-King"
NPC.Boss = true
NPC.EliteLoot = {Rolls = 2}
NPC.Abilities = {
	{Type = "lunge", Interval = 9, FirstDelay = 4, Range = 600, MinRange = 180, Radius = 120, Windup = 0.6, Damage = 1.6, Line = "Ashmane crouches to spring!"},
	{Type = "warcry", Interval = 22, FirstDelay = 8, Radius = 1100, Duration = 10, Damage = 1.3, Sound = "wolf/wolf_alert.mp3", Line = "Ashmane howls, and the whole Chase howls with him!"},
	{Type = "summon", Health = 0.5, NPC = {"animal_dreadwolf"}, Count = 3, Rise = false, LevelOffset = -6, Sound = "wolf/wolf_alert.mp3", Line = "Dread wolves pour out of the trees at Ashmane's call!"},
	{Type = "enrage", Health = 0.25, Damage = 1.5, Line = "Ashmane goes berserk!"},
}
NPC = AddMultiplier(NPC, 80, 9)
NPC = AddDrop(NPC, "money", 100, 1500, 2500)
NPC = AddHides(NPC, 100, 3)
Register.NPC(NPC)

local NPC = Animal("animal_boar", "Wild Boar", PlaceholderModel, {
	Temperament = "territorial",
	WalkSpeed = 60,
	RunSpeed = 280,
	AggroRange = 300,
	WarnRange = 700,
	WarnTime = 2.5,
	WanderRadius = 300,
	Leash = 1300,
	Scale = 0.9,
	Sounds = AntlionSounds,
	Attack = {Range = 45, Interval = 1.6, HitTime = 0.5, Knockback = 180},
})
NPC.Color = {110, 80, 60, 255}
NPC.Abilities = {{Type = "lunge", Interval = 11, FirstDelay = 3, Range = 450, MinRange = 160, Radius = 100, Windup = 0.7, Damage = 1.4, Line = "The boar lowers its tusks and charges!"}}
NPC = AddMultiplier(NPC, 22, 3)
NPC = AddHides(NPC, 40, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 50, 1, 2)
Register.NPC(NPC)

local NPC = Animal("animal_bear", "Brown Bear", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 260,
	AggroRange = 280,
	WarnRange = 650,
	WarnTime = 3,
	WanderRadius = 250,
	Leash = 1500,
	Scale = 0.9,
	Skin = 0,
	FlinchChance = 0,
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 40, Interval = 2, HitTime = 0.65, Knockback = 220, MissSound = {"bear/woosh1.wav"}},
})
NPC.Abilities = {
	{Type = "slam", Interval = 14, FirstDelay = 5, Radius = 170, Range = 200, Windup = 1.3, Damage = 1.6, Sound = "bear/attack2.wav", Line = "The bear rears up to crash down on you. Get clear!"},
	{Type = "enrage", Health = 0.35, Damage = 1.4, Sound = "bear/attack1.wav", Line = "The bear roars and goes wild!"},
}
NPC = AddMultiplier(NPC, 40, 5)
NPC = AddHides(NPC, 70, 2)
NPC = AddDrop(NPC, "mat_gamemeat", 60, 2, 3)
Register.NPC(NPC)

local NPC = Animal("animal_cavebear", "Old Grimhide", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 270,
	AggroRange = 380,
	WarnRange = 800,
	WarnTime = 2.5,
	WanderRadius = 200,
	Leash = 1400,
	IgnoreLevelGap = 200,
	Scale = 1.15,
	Skin = 2,
	FlinchChance = 0,
	SoundPitch = {78, 88},
	SoundLevel = 85,
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 45, Interval = 1.8, HitTime = 0.65, Knockback = 260, MissSound = {"bear/woosh1.wav"}},
})
NPC.Title = "The Cave Bear"
NPC.Boss = true
NPC.Abilities = {
	{Type = "lunge", Interval = 12, FirstDelay = 5, Range = 500, MinRange = 180, Radius = 120, Windup = 0.8, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Grimhide drops low and charges!"},
	{Type = "slam", Interval = 15, FirstDelay = 9, Radius = 190, Range = 220, Windup = 1.3, Damage = 1.7, Sound = "bear/attack1.wav", Line = "Grimhide rears up to crash down on you. Get clear!"},
	{Type = "enrage", Health = 0.3, Damage = 1.5, Sound = "bear/attack2.wav", Line = "Grimhide roars, and the whole gully shakes!"},
}
NPC = AddMultiplier(NPC, 60, 6)
NPC = AddDrop(NPC, "money", 100, 150, 300)
NPC = AddHides(NPC, 100, 3)
NPC = AddDrop(NPC, "mat_gamemeat", 100, 3, 4)
Register.NPC(NPC)

local NPC = Animal("animal_fox", "Red Fox", Bloodstone .. "mdl_creature_wolf.mdl", {
	Temperament = "predator",
	Pack = "wildfox",
	WalkSpeed = 70,
	RunSpeed = 300,
	AggroRange = 320,
	PackRange = 450,
	FleeHealth = 0.4,
	FleeTime = 5,
	WanderRadius = 250,
	Leash = 1100,
	Scale = 0.7,
	SoundPitch = {125, 140},
	Sounds = WolfSounds,
	Attack = {Range = 32, Interval = 1.2, HitTime = 0.4, HitSound = BiteHits},
})
NPC.Color = {215, 125, 70, 255}
NPC = AddMultiplier(NPC, 10, 2)
NPC = AddHides(NPC, 40, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 25, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_timberwolf", "Timber Wolf", Bloodstone .. "mdl_creature_wolf.mdl", {
	Temperament = "predator",
	Pack = "wildtimber",
	WalkSpeed = 75,
	RunSpeed = 300,
	AggroRange = 450,
	PackRange = 600,
	FleeHealth = 0.2,
	FleeTime = 4,
	WanderRadius = 250,
	Leash = 1400,
	Scale = 1.1,
	SoundPitch = {90, 98},
	Sounds = WolfSounds,
	Attack = {Range = 40, Interval = 1.3, HitTime = 0.45, HitSound = BiteHits},
})
NPC.Color = {165, 140, 112, 255}
NPC = AddMultiplier(NPC, 15, 3)
NPC = AddHides(NPC, 45, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 35, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_gloamwolf", "Gloam Wolf", Bloodstone .. "mdl_creature_slvrwolf.mdl", {
	Temperament = "predator",
	Pack = "wildgloam",
	WalkSpeed = 80,
	RunSpeed = 320,
	AggroRange = 500,
	PackRange = 650,
	WanderRadius = 300,
	Leash = 1500,
	SoundPitch = {80, 88},
	Sounds = WolfSounds,
	Attack = {Range = 42, Interval = 1.3, HitTime = 0.45, Knockback = 100, HitSound = BiteHits},
})
NPC.Color = {90, 95, 130, 255}
NPC = AddMultiplier(NPC, 20, 4)
NPC = AddHides(NPC, 50, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 35, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_carrionwolf", "Carrion Wolf", Bloodstone .. "mdl_creature_whtwolf.mdl", {
	Temperament = "predator",
	Pack = "wildcarrion",
	WalkSpeed = 75,
	RunSpeed = 315,
	AggroRange = 480,
	PackRange = 650,
	WanderRadius = 280,
	Leash = 1500,
	Scale = 1.15,
	SoundPitch = {68, 78},
	Sounds = WolfSounds,
	Attack = {Range = 45, Interval = 1.3, HitTime = 0.45, Knockback = 120, HitSound = BiteHits},
})
NPC.Color = {150, 158, 128, 255}
NPC = AddMultiplier(NPC, 24, 5)
NPC = AddHides(NPC, 50, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 30, 1, 1)
Register.NPC(NPC)

local NPC = Animal("animal_blackbear", "Black Bear", BearModel, {
	Temperament = "territorial",
	WalkSpeed = 55,
	RunSpeed = 255,
	AggroRange = 260,
	WarnRange = 600,
	WarnTime = 3,
	WanderRadius = 220,
	Leash = 1300,
	Scale = 0.8,
	Skin = 0,
	FlinchChance = 0.1,
	SoundPitch = {104, 114},
	Sounds = BearSounds,
	Anim = BearAnim,
	Attack = {Range = 38, Interval = 2, HitTime = 0.65, Knockback = 180, MissSound = {"bear/woosh1.wav"}},
})
NPC.Color = {75, 68, 64, 255}
NPC.Abilities = {{Type = "slam", Interval = 16, FirstDelay = 6, Radius = 150, Range = 180, Windup = 1.3, Damage = 1.4, Sound = "bear/attack2.wav", Line = "The black bear rears up to crash down on you. Get clear!"}}
NPC = AddMultiplier(NPC, 32, 4)
NPC = AddHides(NPC, 65, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 55, 1, 2)
Register.NPC(NPC)

local NPC = Animal("animal_greyhorn", "Greyhorn Stag", Bloodstone .. "mdl_creature_deer.mdl", {
	Temperament = "defensive",
	WalkSpeed = 65,
	RunSpeed = 330,
	FleeHealth = 0.3,
	FleeTime = 6,
	SafeRange = 1500,
	WanderRadius = 450,
	Leash = 1600,
	Scale = 1.2,
	FlinchChance = 0.2,
	Sounds = {Aggro = {"deer/deer_alert.mp3"}, Flee = {"deer/deer_alert.mp3"}, Attack = {"deer/deer_attack.mp3"}, Pain = {"deer/deer_alert.mp3"}, Death = {"deer/deer_death.mp3"}},
	Attack = {Range = 50, Interval = 1.8, HitTime = 0.5, Knockback = 200, HitSound = BiteHits},
})
NPC.Color = {210, 205, 192, 255}
NPC.Abilities = {{Type = "lunge", Interval = 12, FirstDelay = 3, Range = 420, MinRange = 160, Radius = 100, Windup = 0.7, Damage = 1.4, Sound = "deer/deer_alert.mp3", Line = "The stag lowers its antlers and charges!"}}
NPC = AddMultiplier(NPC, 20, 3)
NPC = AddHides(NPC, 65, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 70, 1, 2)
Register.NPC(NPC)

local NPC = Animal("animal_test", "Test Animal", PlaceholderModel, {
	Temperament = "defensive",
	WanderRadius = 200,
})
NPC = AddMultiplier(NPC, 15, 2)
Register.NPC(NPC)
