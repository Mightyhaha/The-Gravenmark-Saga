local Item = QuickCreateItemTable(BaseItem, "mat_gamemeat", "Raw Game Meat", "A cut of meat from a wild animal. Cook it into Hunter's Stew with a loaf of rye bread.", "icon16/heart.png")
Item.Model = {{Model = "models/props_junk/watermelon01_chunk01a.mdl", Position = Vector(0, 0, 0), Angle = Angle(0, 0, 0), Color = Color(150, 55, 50, 255)}}
Item.Stackable = true
Item.Weight = 0.5
Item.SellPrice = 3
Register.Item(Item)
