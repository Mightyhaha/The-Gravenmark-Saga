local function Cook(strKey, strDish, tblIngredients, intTier, boolHidden)
	local tblItem = GM.DataBase.Items[strDish]
	if not tblItem then return end
	local Recipe = {}
	Recipe.Name = "recipe_cook_" .. strKey
	Recipe.PrintName = tblItem.PrintName
	Recipe.Group = "Cooking"
	Recipe.ItemLevel = math.max((intTier - 1) * 10, 1)
	Recipe.Trade = "master_cooking"
	Recipe.Station = "cooking"
	Recipe.Hidden = boolHidden
	Recipe.MakeTime = 3 + intTier * 0.2
	Recipe.Chance = 85
	Recipe.GainExp = 14 + 8 * intTier
	Recipe.Ingredients = tblIngredients
	Recipe.Products = {[strDish] = 1}
	Recipe.BadProducts = {food_charredfish = 1}
	Recipe.RequiredMasters = {master_cooking = intTier}
	Register.Recipe(Recipe)
end

Cook("grilledperch", "food_grilledperch", {fish_mudperch = 1}, 1)
Cook("breamskewers", "food_breamskewers", {fish_reedbream = 1}, 2)
Cook("fisherstew", "food_fisherstew", {fish_mudperch = 2, fish_reedbream = 1, food_ryebread = 1}, 3, true)
Cook("bakedtrout", "food_bakedtrout", {fish_meretrout = 1}, 4)
Cook("huntersstew", "food_stew", {mat_gamemeat = 2, food_ryebread = 1}, 4)
Cook("moonfinbroth", "food_moonfinbroth", {fish_moonfin = 1}, 5)
Cook("alepike", "food_alepike", {fish_greenpike = 1, food_ale = 1}, 6)
Cook("carppie", "food_carppie", {fish_bremercarp = 1, food_ryebread = 1}, 8)
Cook("merefeast", "food_merefeast", {fish_greenpike = 1, fish_bremercarp = 1, fish_meretrout = 1, food_wine = 1}, 8, true)
Cook("smokedchar", "food_smokedchar", {fish_silverchar = 1}, 10)
Cook("sturgeonrye", "food_sturgeonrye", {fish_miresturgeon = 1, food_ryebread = 1}, 12)
Cook("eelstew", "food_eelstew", {fish_walleel = 1, food_porridge = 1}, 14)
