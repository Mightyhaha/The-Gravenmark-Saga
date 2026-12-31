local function QuestItem(Name, PrintName, Desc, Icon, Model, Quest)
	local Item = DeriveTable(BaseItem)
	Item.Name = Name
	Item.PrintName = PrintName
	Item.Desc = Desc
	Item.Icon = Icon
	Item.Model = Model
	Item.QuestItem = Quest
	Item.Stackable = true
	Item.Dropable = true
	Item.Giveable = false
	Item.Weight = 1
	return Item
end

local Purse = "models/items/jewels/purses/very_big_purse.mdl"
local Scroll = "models/items/magic/scrolls/scroll_rolled.mdl"
local Crate = "models/props_junk/cardboard_box004a.mdl"

local Item = QuestItem("trifecta_supplycrate", "Kaelmoor Supply Bundle", "Supplies smuggled out of Kaelmoor's levy wagons, seized by a Morvaine patrol.", "icons/junk_box1", Crate, "quest_trifecta_quietgift")
Register.Item(Item)

local Item = QuestItem("dm_morvaine_rations", "Morvaine Marching Rations", "Salt pork and hard bread wrapped in a red cloth. Morvaine feeds its levies well.", "icons/junk_box1", "models/props_junk/garbage_bag001a.mdl", "quest_dm_rations")
Register.Item(Item)

local Item = QuestItem("dm_levy_cache", "Dunmarrow Levy Cache", "A bundle of flints, arrowheads and coin, hidden by the old levy before Morvaine came.", "icons/junk_box1", Crate, "quest_dm_caches")
Item.FoundBySearching = true
Register.Item(Item)

local Item = QuestItem("dm_stolen_purse", "Stolen Coin Purse", "A purse of copper and a few Morvaine crowns, taken from travellers on the forest roads.", "icons/item_cash", Purse, "quest_dm_coinpurses")
Register.Item(Item)

local Item = QuestItem("dm_sealed_letter", "Varne's Sealed Letter", "A letter for Lord Ulric, sealed with the Dunmarrow levy's wax. Sergeant Varne told you not to read it.", "icons/item_book1", Scroll, "quest_dm_sealedletter")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_seized_cargo", "Seized Kaelmoor Cargo", "One of Maren Holt's crates, taken by Morvaine outriders on the north road. It is nailed shut.", "icons/junk_box1", Crate, "quest_maren_wagons")
Register.Item(Item)

local Item = QuestItem("dm_ashbeads", "String of Ash-Beads", "Grey prayer beads of the Ashen Creed, Ossmere's faith, taken from a Gallows Company sellsword.", "icons/junk_cog", "models/props_junk/rock001a.mdl", "quest_ulric_ashbeads")
Register.Item(Item)

local Item = QuestItem("dm_company_toll", "Gallows Toll-Silver", "A silver coin with a gallows stamped over the old face. The Gallows Company charges it on every road it holds.", "icons/item_cash", Purse, "quest_maren_tolls")
Register.Item(Item)

local Item = QuestItem("dm_morvaine_banner", "Torn Morvaine Banner", "A red banner of Morvaine, cut from a knight's lance. Lord Grell collects them.", "icons/item_book3", Scroll, "quest_halvard_proof")
Register.Item(Item)

local Item = QuestItem("dm_marshal_seal", "Seal of the Crossing", "The Lord-Marshal's seal of command over the river crossing, still on its broken chain.", "icons/junk_cog", "models/props_c17/clock01.mdl", "quest_halvard_seal")
Register.Item(Item)

local Item = QuestItem("dm_council_writ", "Writ of the Threefold Council", "Lord Ulric's writ naming the day and place of the Threefold Council's first sitting. Three seats, and no throne.", "icons/item_book2", Scroll, "quest_ulric_writ")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_aldric_cipher", "Kaelmoor Cipher-Letter", "A letter in Lord Aldric's private cipher, passed to you by Halvard Grey. To anyone else it reads as a list of grain prices.", "icons/item_book1", Scroll, "quest_halvard_aldric")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_gallows_tally", "Gallows Tally-Stick", "A notched stick of ash wood. Every notch is a cart the Gallows Company stopped, and the marks beside it say what was inside.", "icons/junk_box1", "models/gibs/wood_gib01a.mdl", "quest_aldric_tally")
Register.Item(Item)

local Item = QuestItem("dm_kaelmoor_manifest", "Kaelmoor Manifest", "A wagon manifest in Kaelmoor's cipher: grain, salt and arrowheads, bound for Dunmarrow. Enough to hang a lord, if the right man reads it.", "icons/item_book2", Scroll, "quest_halvard_manifests")
Register.Item(Item)

local Item = QuestItem("dm_council_casket", "Jeweller's Casket", "A small iron-bound casket sealed with Kaelmoor wax. Something inside clinks like rings.", "icons/junk_box1", {{Model = "models/props/furnitures/humans/chests/poor_chest_01.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Scale = 0.25}}, "quest_aldric_council")
Register.Item(Item)

local Item = QuestItem("dm_gallows_ledger", "The Gallowsmaster's Ledger", "Jasper Crane's account book. Most of it is debts. The last pages list carts marked with a cross, and every one of them carried the dead.", "icons/item_book2", Scroll, "quest_aldric_deadcarts")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_grell_letter", "Ulric's Letter to Lord Grell", "Sealed with Dunmarrow wax and addressed in Lord Ulric's hand to Mordecai Grell, Lord of Vestergrim. It is very short.", "icons/item_book1", Scroll, "quest_ulric_grell")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_hand_writ", "Writ of Search", "A king's writ on good vellum, sealed in black wax. It lets the bearer search any cart, barn or house it names, and it names a great many.", "icons/item_book3", Scroll, "quest_grell_writs")
Register.Item(Item)

local Item = QuestItem("dm_hand_seal", "Seal of the King's Hand", "Ser Roderick Quaile's seal of office: a black iron hand closed around a crown. Anyone who carries it speaks with the king's voice.", "icons/junk_cog", "models/props_c17/clock01.mdl", "quest_grell_hand")
Item.Dropable = false
Register.Item(Item)

local Item = QuestItem("dm_hand_dispatch", "The Hand's Dispatch", "Quaile's report to King Casimir, sewn into an oilcloth case. The case has room for two copies, and only one is inside.", "icons/item_book2", Scroll, "quest_grell_dispatch")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_ulric_keep_letter", "Ulric's Letter to Aldric", "Folded small and sealed with plain wax, no crest. Lord Ulric's hand, addressed only to 'my nephew, at the wall'.", "icons/item_book1", Scroll, "quest_ulric_keep")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_hand_copy", "The Second Copy", "Quaile's report to the king in the Hand's careful script, with a rubbing of a barrow-silver coin pinned to the last page. In the margin, in a different hand, one word: 'Verify.'", "icons/item_book2", Scroll, "quest_siege_corvin")
Item.Dropable = false
Item.Weight = 0
Register.Item(Item)

local Item = QuestItem("dm_signal_horn", "Morvaine Signal Horn", "An ox horn bound in brass, on a red cord. One long blast carries from the West Road to the lighthouse.", "icons/junk_cog", "models/props_junk/garbage_glassbottle003a.mdl", "quest_bryn_horns")
Register.Item(Item)

local Item = QuestItem("dm_road_orders", "Brask's Orders", "Orders under the seal of the lighthouse garrison, folded small. Sergeant Brask kept them inside his gauntlet.", "icons/item_book1", Scroll, "quest_bryn_brask")
Register.Item(Item)

local Item = QuestItem("dm_levy_pay", "Levy Paybag", "A canvas bag of silver, sewn shut and sealed with the Dunmarrow levy's wax. The seal is still whole.", "icons/item_cash", Purse, "quest_bryn_pay")
Item.FoundBySearching = true
Register.Item(Item)

local Item = QuestItem("dm_narpan_handle", "Narpan's Handle", "A black iron skillet handle with a hanging ring on the end, worn smooth by three generations of cooks. The Hill-King kept it with his grave-goods. The barrow dead are not fussy about iron.", "icons/junk_pan1", "models/props_interiors/pot02a.mdl", "quest_bettany_narpan")
Register.Item(Item)

local Item = QuestItem("dm_narpan_rim", "Narpan's Rim", "A curved band of black iron, the lip of a very large skillet. Gerold Voss kept it on his gatehouse wall with a label under it: Taken in Battle.", "icons/junk_sawblade", "models/props_junk/sawblade001a.mdl", "quest_bettany_narpan")
Register.Item(Item)

local Item = QuestItem("dm_narpan_bottom", "The Bottom of Narpan", "A round slab of scorched black iron, dented in the shape of a very large skull. It spent twenty years stuck in the Night Beast's hide.", "icons/junk_pan2", "models/props_interiors/pot02a.mdl", "quest_bettany_narpan")
Register.Item(Item)
