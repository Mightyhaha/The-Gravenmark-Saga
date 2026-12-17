local Fishing = GM.Fishing
local FishModel = "models/props/cs_militia/fishriver01.mdl"
local PanModel = "models/props_c17/metalpot002a.mdl"
local ScrollModel = "models/items/magic/scrolls/scroll_rolled.mdl"

local function FishPart(clrTint, flScale, vecPosition)
	return {Model = FishModel, Position = vecPosition or Vector(0, 0, 0), Angle = Angle(0, 0, 90), Color = clrTint, Scale = flScale}
end

for _, Fish in ipairs(Fishing.Fish) do
	Fish.Item = "fish_" .. Fish.Key
	Fish.Tier = GM:GetTradeTier(Fish.Level)
	local strDesc = Fish.Desc .. " Needs Fishing tier " .. Fish.Tier .. (Fish.Night and " and only bites at night." or ".")
	local Item = QuickCreateItemTable(BaseItem, Fish.Item, Fish.PrintName, strDesc, "icon16/water.png")
	Item.Model = {FishPart(Fish.Tint, Fish.Scale)}
	Item.Stackable = true
	Item.Weight = math.Round(0.5 * (Fish.Scale or 1), 1)
	Item.SellPrice = math.max(math.Round(GM:GetGearPrice(math.max(Fish.Level, 10)) * 0.02 * (Fish.Night and 1.5 or 1)), 2)
	Item.FishTier = Fish.Tier
	Register.Item(Item)
end

local function Junk(strName, strPrintName, strDesc, strIcon, strModel)
	local Item = QuickCreateItemTable(BaseItem, strName, strPrintName, strDesc, strIcon)
	Item.Model = strModel
	Item.Stackable = true
	Item.Weight = 0.5
	Item.SellPrice = 1
	Register.Item(Item)
end

Junk("fish_junk_boot", "Waterlogged Boot", "Somebody lost a boot in Bremer Mere. It is full of weed and one very surprised snail.", "icons/junk_shoe", "models/props_junk/shoe001a.mdl")
Junk("fish_junk_driftwood", "Driftwood", "Grey, smooth and soaked through. It might burn, once it dries.", "icons/item_wood", "models/props_debris/wood_board04a.mdl")

local Item = QuickCreateItemTable(BaseItem, "fish_strongbox", "Sunken Strongbox", "An iron-bound box pulled from the mud of Bremer Mere, rusted shut. Use it to break it open. It holds denars and sometimes a gem.", "icons/junk_box1")
Item.Model = {{Model = "models/props/furnitures/humans/chests/poor_chest_01.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Scale = 0.35}}
Item.Stackable = true
Item.Weight = 2
Item.SellPrice = 20
function Item:Use(usr, itemtable)
	if not SERVER or not IsValid(usr) or not usr:Alive() then return end
	if not usr:AddItem(itemtable.Name, -1) then return end
	local intLevel = math.max(usr:GetLevel(), usr:GetMasterLevel("master_fishing") * 10, 5)
	local intCoins = math.max(math.Round(GAMEMODE:GetGearPrice(intLevel) * GAMEMODE.Fishing.StrongboxCoinShare * math.Rand(0.6, 1.4)), 10)
	usr:AddItem("money", intCoins)
	usr:EmitSound("physics/metal/metal_box_break" .. math.random(1, 2) .. ".wav")
	local strText = "You break open the strongbox and find " .. intCoins .. " denars"
	if GAMEMODE.RollGem and math.Rand(0, 100) < GAMEMODE.Fishing.StrongboxGemChance then
		local strGem = GAMEMODE:RollGem(GAMEMODE:GetCraftBand(intLevel))
		if strGem and ItemTable(strGem) and usr:AddItem(strGem, 1) then strText = strText .. " and " .. ItemTable(strGem).PrintName end
	end
	usr:ChatPrint(strText .. ".")
end
Register.Item(Item)

local function Pole(strName, strPrintName, strFlavor, intLevel, intLand, flBite, intPrice, clrRod, tblBuffs)
	local strDesc = strFlavor .. " Equip it in the tool slot: +" .. intLand .. "% chance to land a fish, and bites come " .. math.Round(flBite * 100) .. "% sooner."
	local Item = QuickCreateItemTable(BaseArmor, strName, strPrintName, strDesc, "icons/weapon_pipe")
	Item.Slot = "slot_tool"
	Item.Armor = 0
	Item.Level = intLevel
	Item.Buffs = tblBuffs or {}
	Item.LandBonus = intLand
	Item.BiteSpeed = flBite
	Item.RodColor = clrRod
	Item.Model = {{Model = "models/props_junk/harpoon002a.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Color = clrRod}}
	Item.Weight = 2
	Item.SellPrice = intPrice
	Register.Item(Item)
end

Pole("fishing_pole_hazel", "Hazel Pole", "A straight hazel switch with a horsehair line. Every fisherman on the Mere starts with one.", 1, 10, 0.05, 10, Color(170, 130, 85, 255))
Pole("fishing_pole_willow", "Willow Rod", "Bends without breaking, which is more than can be said for most fishermen.", 10, 18, 0.10, 60, Color(190, 170, 110, 255))
Pole("fishing_pole_ash", "Ashwood Rod", "Seasoned ash with a bone reel. Strong enough for a pike.", 20, 26, 0.15, 300, Color(205, 185, 150, 255))
Pole("fishing_pole_yew", "Yew Angler's Rod", "Osgar Reed's finest work, oiled every winter for thirty years.", 30, 34, 0.20, 900, Color(150, 80, 50, 255))
Pole("fishing_pole_drowned", "Drowned Lord's Rod", "Black wood and a silver reel that never rusts. It lay at the bottom of the Mere for longer than anyone remembers.", 35, 44, 0.30, 2000, Color(60, 70, 90, 255), {stat_luck = 3})

local function CookCard(strName, strPrintName, strRecipe, strDish, strStory)
	local Item = QuickCreateItemTable(BaseBook, strName, strPrintName, "Teaches the cooking recipe for " .. strDish .. ". Use it to learn it for good.", "icons/item_book1")
	Item.Model = ScrollModel
	Item.Stackable = true
	Item.Weight = 0.1
	Item.SaveInLibrary = true
	Item.GainRecipes = {strRecipe}
	Item.Story = strStory
	Item.SellPrice = 15
	function Item:Use(usr, itemtable)
		if not IsValid(usr) or usr:Health() <= 0 then return end
		if usr:HasReadBook(itemtable.Name) then
			usr:CreateNotification("You already know this recipe")
			return
		end
		usr:AddBookToLibrary(itemtable.Name)
		usr:AddItem(itemtable.Name, -1)
		usr:CreateNotification("You learned to cook " .. strDish)
	end
	Register.Item(Item)
end

CookCard("cookcard_fisherstew", "Osgar's Stew Card", "recipe_cook_fisherstew", "Fisherman's Stew", "Two Mud Perch, one Reed Bream and a heel of rye bread. Cook it slow at a hearth and do not stir it more than you must. /n /n Needs Cooking tier 3.")
CookCard("cookcard_merefeast", "Osgar's Feast Card", "recipe_cook_merefeast", "Mere Feast", "Pike, carp and trout from the Mere, and a bottle of Kaelmoor Red. Do not skimp on the wine. /n /n Needs Cooking tier 8.")

local function PercentOfMaxHealth(flPercent)
	return function(ply)
		return {stat_maxhealth = math.Round(ply:GetMaximumHealth() * flPercent / 100)}
	end
end

local function DamageBonus(flPercent, strKind)
	return function(ply, Power, Damage)
		local boolMelee = ply:IsMelee()
		if strKind == "all" or (strKind == "melee" and boolMelee) or (strKind == "ranged" and not boolMelee) then
			Damage = Damage * (1 + flPercent / 100)
		end
		return Damage
	end
end

local function DamageTaken(flPercent)
	return function(ply, Power, Damage, entAttacker)
		if Damage then Damage = Damage * (1 + flPercent / 100) end
		return Damage, entAttacker
	end
end

local function ExpBonus(flPercent)
	return function(ply, Power, Amount)
		return Amount * (1 + flPercent / 100)
	end
end

local function LandBonus(flBonus)
	return function(ply, Power, flChance)
		return flChance + flBonus
	end
end

local function BiteBonus(flShare)
	return function(ply, Power, flSeconds)
		return flSeconds * (1 - flShare)
	end
end

local function PriceOf(tblItems, flMarkup)
	local intTotal = 0
	for strItem, intAmount in pairs(tblItems) do
		local tblItem = GM.DataBase.Items[strItem]
		intTotal = intTotal + (tblItem and tblItem.SellPrice or 0) * intAmount
	end
	return math.max(math.Round(intTotal * flMarkup), 2)
end

local function Dish(Info)
	RegisterBuff({Name = Info.Buff, PrintName = Info.BuffName, Icon = Info.Icon, Category = "food", Duration = Info.Minutes * 60, KeepOnDeath = true,
		Desc = function() return Info.BuffText end,
		Stats = Info.Stats,
		Hooks = Info.Hooks,
	})
	local strDesc = Info.Flavor .. " Heals " .. Info.Heal .. "% over " .. Info.Time .. " seconds. " .. Info.BuffName .. ": " .. Info.BuffText .. " for " .. Info.Minutes .. " minutes."
	local Item = QuickCreateItemTable(BaseProvision, Info.Name, Info.PrintName, strDesc, Info.Icon)
	Item.Model = Info.Model
	Item.HealPercent = Info.Heal
	Item.AddTime = Info.Time
	Item.FoodBuff = Info.Buff
	Item.SellPrice = PriceOf(Info.From, 1.4)
	Item.Message = Info.Message
	Register.Item(Item)
end

Dish({Name = "food_grilledperch", PrintName = "Grilled Mud Perch", Flavor = "Crisp skin, white meat and a few too many bones.", Heal = 15, Time = 6,
	Buff = "food_buff_shoresupper", BuffName = "Shore Supper", BuffText = "6% more max health", Minutes = 15,
	Stats = PercentOfMaxHealth(6),
	Icon = "icon16/water.png", Model = {FishPart(Color(130, 95, 60, 255))}, From = {fish_mudperch = 1}, Message = "You eat the grilled perch"})

Dish({Name = "food_breamskewers", PrintName = "Reed Bream Skewers", Flavor = "Bream on willow sticks, the way the Mere fishermen eat them at the water's edge.", Heal = 15, Time = 6,
	Buff = "food_buff_anglersluck", BuffName = "Angler's Luck", BuffText = "+8% chance to land a fish and bites come 10% sooner", Minutes = 20,
	Hooks = {fishing_land_mod = LandBonus(8), fishing_bite_mod = BiteBonus(0.1)},
	Icon = "icon16/water.png", Model = {FishPart(Color(175, 135, 85, 255))}, From = {fish_reedbream = 1}, Message = "You eat the bream skewers"})

Dish({Name = "food_fisherstew", PrintName = "Fisherman's Stew", Flavor = "Osgar Reed's family recipe. Perch, bream and rye, cooked slow.", Heal = 25, Time = 8,
	Buff = "food_buff_patience", BuffName = "Angler's Patience", BuffText = "+15% chance to land a fish, bites come 20% sooner and 5% more max health", Minutes = 30,
	Stats = PercentOfMaxHealth(5),
	Hooks = {fishing_land_mod = LandBonus(15), fishing_bite_mod = BiteBonus(0.2)},
	Icon = "icons/junk_pan2", Model = "models/props_interiors/pot02a.mdl", From = {fish_mudperch = 2, fish_reedbream = 1, food_ryebread = 1}, Message = "You eat the fisherman's stew"})

Dish({Name = "food_bakedtrout", PrintName = "Herb-baked Mere Trout", Flavor = "Baked in a clay crust with wild thyme from the shore.", Heal = 20, Time = 6,
	Buff = "food_buff_keeneye", BuffName = "Keen Eye", BuffText = "8% more ranged damage", Minutes = 20,
	Hooks = {damage_mod = DamageBonus(8, "ranged")},
	Icon = "icons/junk_pan1", Model = {{Model = PanModel, Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0)}, FishPart(Color(185, 140, 90, 255), nil, Vector(0, 0, 3))}, From = {fish_meretrout = 1}, Message = "You eat the baked trout"})

Dish({Name = "food_moonfinbroth", PrintName = "Moonfin Broth", Flavor = "A pale, faintly glowing broth. It tastes of cold water and starlight.", Heal = 20, Time = 6,
	Buff = "food_buff_moonlit", BuffName = "Moonlit", BuffText = "10% more experience", Minutes = 20,
	Hooks = {exp_mod = ExpBonus(10)},
	Icon = "icon16/drink.png", Model = {{Model = "models/props_interiors/pot01a.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Color = Color(200, 220, 255, 255)}}, From = {fish_moonfin = 1}, Message = "You drink the moonfin broth"})

Dish({Name = "food_alepike", PrintName = "Ale-braised Pike", Flavor = "Pike stewed in Dunmarrow ale until the bones go soft.", Heal = 25, Time = 8,
	Buff = "food_buff_ironbelly", BuffName = "Iron Belly", BuffText = "6% less damage taken", Minutes = 20,
	Hooks = {damage_taken_mod = DamageTaken(-6)},
	Icon = "icons/junk_pan2", Model = "models/props_interiors/pot02a.mdl", From = {fish_greenpike = 1, food_ale = 1}, Message = "You eat the braised pike"})

Dish({Name = "food_carppie", PrintName = "Bremer Carp Pie", Flavor = "A fast-day pie from the old Bremergard abbey. Nobody fasted for long.", Heal = 30, Time = 8,
	Buff = "food_buff_carppie", BuffName = "Abbey Fare", BuffText = "8% more melee damage and 4% more max health", Minutes = 25,
	Stats = PercentOfMaxHealth(4),
	Hooks = {damage_mod = DamageBonus(8, "melee")},
	Icon = "icon16/cake.png", Model = PanModel, From = {fish_bremercarp = 1, food_ryebread = 1}, Message = "You eat the carp pie"})

Dish({Name = "food_merefeast", PrintName = "Mere Feast", Flavor = "Pike, carp and trout on one platter, with a bottle of red. Fit for a lord, cooked by a fisherman.", Heal = 50, Time = 10,
	Buff = "food_buff_merefeast", BuffName = "Mere Feast", BuffText = "8% more damage, 10% more max health and 6% more experience", Minutes = 30,
	Stats = PercentOfMaxHealth(10),
	Hooks = {damage_mod = DamageBonus(8, "all"), exp_mod = ExpBonus(6)},
	Icon = "icon16/cup.png", Model = PanModel, From = {fish_greenpike = 1, fish_bremercarp = 1, fish_meretrout = 1, food_wine = 1}, Message = "You eat like a lord of the Mere"})

Dish({Name = "food_smokedchar", PrintName = "Smoked Silver Char", Flavor = "Cold-smoked over alder for two days.", Heal = 30, Time = 8,
	Buff = "food_buff_fishervigor", BuffName = "Fisher's Vigor", BuffText = "6% more damage and 6% more max health", Minutes = 25,
	Stats = PercentOfMaxHealth(6),
	Hooks = {damage_mod = DamageBonus(6, "all")},
	Icon = "icon16/water.png", Model = {FishPart(Color(165, 120, 75, 255), 1.2)}, From = {fish_silverchar = 1}, Message = "You eat the smoked char"})

Dish({Name = "food_sturgeonrye", PrintName = "Sturgeon Roe on Rye", Flavor = "Black roe on dark bread. Lords in Hallowgate pay a fortune for it.", Heal = 35, Time = 8,
	Buff = "food_buff_lordlyfare", BuffName = "Lordly Fare", BuffText = "5% more damage, 5% less damage taken and 5% more experience", Minutes = 30,
	Hooks = {damage_mod = DamageBonus(5, "all"), damage_taken_mod = DamageTaken(-5), exp_mod = ExpBonus(5)},
	Icon = "icon16/cake.png", Model = {{Model = "models/props_phx/misc/potato.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Color = Color(90, 65, 45, 255)}}, From = {fish_miresturgeon = 1, food_ryebread = 1}, Message = "You eat the sturgeon roe"})

Dish({Name = "food_eelstew", PrintName = "Wallshadow Eel Stew", Flavor = "Black eel and barley. Eat it with friends, the fishermen say, and never alone.", Heal = 40, Time = 8,
	Buff = "food_buff_eelblood", BuffName = "Eelblood", BuffText = "10% more damage and 8% more max health", Minutes = 30,
	Stats = PercentOfMaxHealth(8),
	Hooks = {damage_mod = DamageBonus(10, "all")},
	Icon = "icons/junk_pan2", Model = {{Model = "models/props_interiors/pot01a.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Color = Color(70, 70, 80, 255)}}, From = {fish_walleel = 1, food_porridge = 1}, Message = "You eat the eel stew"})

local Item = QuickCreateItemTable(BaseProvision, "food_charredfish", "Charred Fish", "Burnt black on one side and raw on the other. Heals 5% over 4 seconds.", "icon16/water.png")
Item.Model = {FishPart(Color(40, 35, 30, 255))}
Item.HealPercent = 5
Item.AddTime = 4
Item.SellPrice = 1
Item.Message = "You chew the charred fish. It does not get better"
Register.Item(Item)
