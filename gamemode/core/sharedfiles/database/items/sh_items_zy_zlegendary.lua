local function IsGiant(ent)
	if not IsValid(ent) then return false end
	local strNPC = ent:GetNWString("npc")
	local tblNPC = NPCTable(strNPC)
	if not tblNPC then return false end
	return tblNPC.Boss == true or tblNPC.Animal ~= nil or ent:GetClass() == "npc_ud_animal" or GAMEMODE:IsNightRoamer(strNPC)
end

local function LegendaryGreatswordPower(intLevel)
	return math.max(math.Round(GM:GetWeaponTierPower("greatsword", intLevel) * GM.Rarities.legendary.PowerMult), 1)
end

local tblGiantslayerBase = GM.DataBase.Items["weapon_melee_ebony_greatsword"]

local Item = GM:MakeLegendaryItem(tblGiantslayerBase, "legendary_giantslayer", "Giantslayer", {
	Desc = "The Fell family's greatsword, made for the bears of the Northmoor back when the bears were bigger. Eirik Fell carried it into Snowmaw's den last winter. It came back out with you.",
	Lore = "The bigger they are.",
	Model = {
		{Model = "models/morrowind/ebony/longsword/w_ebony_longsword.mdl", Position = Vector(-4.67, -0.1, 3.02), Angle = Angle(4.66, -179.95, 8.73), Scale = Vector(1.65, 1.65, 1.65), Color = Color(196, 220, 244, 255), Material = "models/shiny"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(3.38, 0.88, -19.45), Angle = Angle(-10.84, 0, 0), Scale = Vector(0.0564, 0.047, 0.3899), Color = Color(112, 78, 52, 255), Material = "nayrbarr/round shield/leather-dark brown"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(3.44, 0.89, -12.43), Angle = Angle(-10.84, 0, 0), Scale = Vector(0.3088, 0.2891, 0.5059), Color = Color(98, 68, 46, 255), Material = "nayrbarr/round shield/leather-dark brown"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(0.88, -3.38, -8.8), Angle = Angle(0, 90, -10.84), Scale = Vector(0.0609, 0.0609, 0.0148), Color = Color(70, 50, 36, 255), Material = "nayrbarr/round shield/leather-dark brown"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(0.88, -3.38, -15.4), Angle = Angle(0, 90, -10.84), Scale = Vector(0.0609, 0.0609, 0.0148), Color = Color(70, 50, 36, 255), Material = "nayrbarr/round shield/leather-dark brown"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(0.88, -3.38, -19.45), Angle = Angle(0, 90, -10.84), Scale = Vector(0.0733, 0.0733, 0.04), Color = Color(222, 222, 214, 255), Material = "models/props_c17/furniturefabric002a"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(3.38, 0.88, -0.4), Angle = Angle(-10.84, 0, 0), Scale = Vector(0.423, 0.256, 0.1438), Color = Color(92, 96, 106, 255), Material = "nayrbarr/hammer/dark scuffed metal"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(3.38, 0.88, -0.6), Angle = Angle(-10.84, 0, 0), Scale = Vector(1.1168, 0.2099, 0.1015), Color = Color(92, 96, 106, 255), Material = "nayrbarr/hammer/dark scuffed metal"},
		{Model = "models/gibs/antlion_gib_medium_3a.mdl", Position = Vector(0.56, 10.42, 1.73), Angle = Angle(-0.92, -85.64, 11.9), Scale = Vector(0.8158, 0.3263, 0.8158), Color = Color(226, 216, 192, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(10.01, 0.88, 1.31), Angle = Angle(0, 0, 0), Scale = Vector(0.1602, 0.1602, 0.1602), Color = Color(92, 96, 106, 255), Material = "nayrbarr/hammer/dark scuffed metal"},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(7.61, 0.88, 5.88), Angle = Angle(42.41, 1.36, 0.92), Scale = Vector(0.3849, 0.4811, 0.4811), Color = Color(226, 216, 192, 255), Material = "models/shiny"},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(9.81, 0.84, 5.81), Angle = Angle(31.66, 1.18, 0.62), Scale = Vector(0.376, 0.47, 0.47), Color = Color(226, 216, 192, 255), Material = "models/shiny"},
		{Model = "models/gibs/antlion_gib_medium_3a.mdl", Position = Vector(1.8, 3.55, 1.85), Angle = Angle(0.75, 94.39, -9.72), Scale = Vector(0.8158, 0.3263, 0.8158), Color = Color(226, 216, 192, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(-3.15, 0.88, -1.21), Angle = Angle(0, 0, 0), Scale = Vector(0.1602, 0.1602, 0.1602), Color = Color(92, 96, 106, 255), Material = "nayrbarr/hammer/dark scuffed metal"},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(3.54, -0.82, 0.47), Angle = Angle(64.08, -177.69, 2.07), Scale = Vector(0.3849, 0.4811, 0.4811), Color = Color(226, 216, 192, 255), Material = "models/shiny"},
		{Model = "models/gibs/antlion_gib_small_1.mdl", Position = Vector(4.8, -0.84, 1.24), Angle = Angle(53.34, -178.31, 1.35), Scale = Vector(0.376, 0.47, 0.47), Color = Color(226, 216, 192, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(12.09, -17.12, 1.29), Angle = Angle(-38.84, 0, -90), Scale = Vector(0.1819, 0.0186, 0.0102), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(12.09, -16.4, 1.29), Angle = Angle(-38.84, 0, -90), Scale = Vector(0.2115, 0.0186, 0.0102), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(12.09, -15.68, 1.3), Angle = Angle(-38.84, 0, -90), Scale = Vector(0.1819, 0.0186, 0.0102), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(14.86, 22.44, -0.56), Angle = Angle(-38.84, 0, 90), Scale = Vector(0.1819, 0.0186, 0.0102), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(14.86, 21.72, -0.55), Angle = Angle(-38.84, 0, 90), Scale = Vector(0.2115, 0.0186, 0.0102), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(14.86, 21, -0.54), Angle = Angle(-38.84, 0, 90), Scale = Vector(0.1819, 0.0186, 0.0102), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(0.88, -3.38, -20.5), Angle = Angle(0, 90, -10.84), Scale = Vector(0.0665, 0.0665, 0.0211), Color = Color(92, 96, 106, 255), Material = "nayrbarr/hammer/dark scuffed metal"},
		{Model = "models/gibs/hgibs.mdl", Position = Vector(0.88, 3.38, 22.79), Angle = Angle(0, 90, 169.16), Scale = Vector(0.7045, 0.7045, 0.7045), Color = Color(226, 222, 210, 255)},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(8.55, 2.82, -22), Angle = Angle(0, 0, 0), Scale = Vector(0.0573, 0.0573, 0.0573), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(6.82, 2.82, -22.33), Angle = Angle(0, 0, 0), Scale = Vector(0.0573, 0.0573, 0.0573), Color = Color(175, 225, 255, 255), Material = "models/alyx/emptool_glow"},
	},
	Effects = {{Type = "light", Color = Color(170, 215, 255), Size = 0.55, Amount = 0.6, Pulse = 0.5}, {Type = "sparkle", Color = Color(215, 235, 255), Size = 0.45, Amount = 0.35, Pulse = 1}},
	Stats = {stat_strength = 0.6, stat_maxhealth = 0.4},
	Hooks = {
		crit_chance_mod = function(ply, Rank, flChance, entVictim)
			if IsGiant(entVictim) then flChance = flChance + 15 end
			return flChance, entVictim
		end,
		crit_damage_mod = function(ply, Rank, flMultiplier, entVictim)
			if IsGiant(entVictim) then flMultiplier = flMultiplier + 1 end
			return flMultiplier, entVictim
		end,
	},
	PowerDesc = "Against bosses, night monsters and beasts: +15% critical hit chance, and critical hits deal x3 damage.",
	Level = 100,
})
Item.Power = LegendaryGreatswordPower(Item.Level)
Item.Icon = "icons/weapon_cleaver"

local tblPandurilBase = GM.DataBase.Items["weapon_melee_dreadforged_greatsword"]

local Item = GM:MakeLegendaryItem(tblPandurilBase, "legendary_panduril", "Panduril", {
	Desc = "Reforged by Brannoc Hale from the shards of Narpan, the skillet that was broken. He swears it is a sword now. It still has a pour spout.",
	Lore = "Flame of the West. The west side of the kitchen.",
	Model = {
		{Model = "models/morrowind/iron/longsword/w_iron_longsword.mdl", Position = Vector(-4.53, -0.09, 3.01), Angle = Angle(4.66, -179.95, 8.73), Scale = Vector(1.58, 1.58, 1.58), Color = Color(238, 238, 246, 255), Material = "models/shiny"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(3.31, 0.79, -18.74), Angle = Angle(-9.87, 0, 0), Scale = Vector(0.0464, 0.0386, 0.3772), Color = Color(60, 52, 50, 255), Material = "nayrbarr/bow/leather - black"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(3.23, 0.79, -10.72), Angle = Angle(-9.87, 0, 0), Scale = Vector(0.3084, 0.3064, 0.6667), Color = Color(60, 52, 50, 255), Material = "nayrbarr/bow/leather - black"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(0.79, -3.31, -15.74), Angle = Angle(0, 90, -9.87), Scale = Vector(0.0496, 0.0496, 0.0084), Color = Color(255, 205, 110, 255), Material = "models/shiny"},
		{Model = "models/props_c17/metalpot002a.mdl", Position = Vector(-0.6, 0.76, 0.21), Angle = Angle(-9.87, 0, 0), Scale = Vector(0.85, 0.85, 0.85)},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(0.79, -3.31, 0.97), Angle = Angle(0, 90, -9.87), Scale = Vector(0.2576, 0.2576, 0.0105), Color = Color(255, 205, 110, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(-11.68, 0.79, -0.85), Angle = Angle(0, 0, 0), Scale = Vector(0.1046, 0.1046, 0.1046), Color = Color(255, 205, 110, 255), Material = "models/shiny"},
		{Model = "models/hunter/tubes/tube1x1x1.mdl", Position = Vector(-0.79, 1.56, 8.56), Angle = Angle(0, -90, -67.72), Scale = Vector(0.0211, 0.0211, 0.1096), Color = Color(255, 205, 110, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(13.52, 0.79, 3.85), Angle = Angle(0, 0, 0), Scale = Vector(0.1433, 0.1433, 0.1433), Color = Color(255, 205, 110, 255), Material = "models/shiny"},
		{Model = "models/props_phx/misc/egg.mdl", Position = Vector(-0.79, 1.56, 13.71), Angle = Angle(0, -90, -67.72), Scale = Vector(0.2664, 0.2664, 0.2664), Color = Color(255, 120, 30, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(3.64, -3.61, -0.51), Angle = Angle(0, 90, -9.87), Scale = Vector(0.2951, 0.2951, 0.0413), Color = Color(246, 244, 236, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(3.79, -3.81, -0.29), Angle = Angle(0, 90, -9.87), Scale = Vector(0.1147, 0.1147, 0.0631), Color = Color(255, 172, 30, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(-2.06, -2.81, -0.51), Angle = Angle(0, 90, -9.87), Scale = Vector(0.2951, 0.2951, 0.0413), Color = Color(246, 244, 236, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(-2.21, -2.61, -0.29), Angle = Angle(0, 90, -9.87), Scale = Vector(0.1147, 0.1147, 0.0631), Color = Color(255, 172, 30, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(6.05, -1.39, 1.14), Angle = Angle(-54.87, 0, -90), Scale = Vector(0.0812, 0.0812, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(6.05, 1.39, -0.42), Angle = Angle(-54.87, 0, 90), Scale = Vector(0.0812, 0.0812, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(11.86, 3.3, 1.1), Angle = Angle(-80.13, 180, 90), Scale = Vector(0.1015, 0.0341, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(11.86, -3.3, -0.45), Angle = Angle(-80.13, 180, -90), Scale = Vector(0.1015, 0.0341, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(15.39, -10.72, 1.06), Angle = Angle(-54.87, 0, -90), Scale = Vector(0.0812, 0.0812, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(15.39, 10.72, -0.48), Angle = Angle(-54.87, 0, 90), Scale = Vector(0.0812, 0.0812, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(25.06, 3.31, 1.02), Angle = Angle(-80.13, 180, 90), Scale = Vector(0.1015, 0.0341, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(25.06, -3.31, -0.52), Angle = Angle(-80.13, 180, -90), Scale = Vector(0.1015, 0.0341, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(24.73, -20.05, 0.98), Angle = Angle(-54.87, 0, -90), Scale = Vector(0.0812, 0.0812, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(24.73, 20.05, -0.55), Angle = Angle(-54.87, 0, 90), Scale = Vector(0.0812, 0.0812, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(38.26, 3.32, 0.94), Angle = Angle(-80.13, 180, 90), Scale = Vector(0.1015, 0.0341, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/blocks/cube025x025x025.mdl", Position = Vector(38.26, -3.32, -0.58), Angle = Angle(-80.13, 180, -90), Scale = Vector(0.1015, 0.0341, 0.0118), Color = Color(255, 165, 60, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(0.79, -3.31, -19.04), Angle = Angle(0, 90, -9.87), Scale = Vector(0.2263, 0.2263, 0.095), Color = Color(255, 205, 110, 255), Material = "models/shiny"},
		{Model = "models/hunter/misc/sphere025x025.mdl", Position = Vector(0.79, -3.31, -21.14), Angle = Angle(0, 90, -9.87), Scale = Vector(0.2614, 0.2614, 0.4051), Color = Color(238, 238, 246, 255), Material = "models/shiny"},
		{Model = "models/props_phx/misc/egg.mdl", Position = Vector(-0.79, -3.31, 21.69), Angle = Angle(0, -90, -170.13), Scale = Vector(0.302, 0.302, 0.302), Color = Color(255, 120, 30, 255), Material = "models/shiny"},
	},
	Effects = {{Type = "embers", Color = Color(255, 140, 50), Size = 0.6, Amount = 0.45, Pulse = 1}, {Type = "glow", Color = Color(255, 120, 40), Size = 0.4, Amount = 0.7, Pulse = 0.5}, {Type = "light", Color = Color(255, 150, 70), Size = 0.45, Amount = 0.45, Pulse = 0.8}},
	Stats = {stat_strength = 0.5, stat_luck = 0.25, stat_maxhealth = 0.25},
	Hooks = {
		on_hit = function(ply, Rank, entVictim, intDamage)
			if SERVER and not ply.UD_AbilityHit and math.random() < 0.2 and IsHostileSkillTarget(entVictim) and entVictim.IgniteFor and entVictim:Health() > (intDamage or 0) then
				entVictim:IgniteFor(3, math.max(math.Round((intDamage or 0) * 0.12), 1), ply)
			end
			return entVictim, intDamage
		end,
		on_kill = function(ply, Rank, entNPC)
			if SERVER and IsValid(ply) and ply:Alive() and math.random() < 0.1 and ply:AddItem("food_porridge", 1) then
				ply:CreateNotification("Second breakfast.")
			end
			return entNPC
		end,
	},
	PowerDesc = "Hits have a 20% chance to set the target alight. Kills have a 10% chance to serve you a second breakfast.",
	Level = 145,
})
Item.Power = LegendaryGreatswordPower(Item.Level)
Item.Icon = "icons/junk_pan2"
