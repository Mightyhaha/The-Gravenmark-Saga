# The Gravenmark Saga

An RPG gamemode for Garry's Mod set during the Trifecta rebellion. It is built on Underdone, originally made by Polkm and refactored for GMod 13 by Zeni, TwentySix and Q2F2.

## Installing

Copy or clone this repository into `garrysmod/gamemodes/gravenmark/`. The folder name must match `gravenmark.txt`; the Lua loader works out its own paths from the folder name.

The main map is `rp_bremergard_forest`, which the menu lists under the gamemode. The older `ud_rebellland_beta_02b` is still included under `content/maps/`; pick the gamemode manually for it.

Saves, auctions and map layouts are stored in `garrysmod/data/underdone/` (set by `GM.DataFolder` in `gamemode/shared.lua`).

### Workshop content

Subscribe to these. A server sends them to joining players automatically (`GM.RequiredWorkshop` in `gamemode/core/sh_resource.lua`; the Rebellland map only on its own map). A dedicated server also needs them mounted itself, for example through a Workshop collection and `+host_workshop_collection`.

| Workshop id | Addon | Used for |
| --- | --- | --- |
| [908477738](https://steamcommunity.com/sharedfiles/filedetails/?id=908477738) | Medieval playermodels - red side | Morvaine soldiers (`NPC.SkinModel`) |
| [3686861961](https://steamcommunity.com/sharedfiles/filedetails/?id=3686861961) | rp_bremergard_forest | The map, its props, and the medieval weapon and shield models |
| [3686864365](https://steamcommunity.com/sharedfiles/filedetails/?id=3686864365) | rp_bremergard_forest content | Textures for the map, props and weapons |
| [1941832894](https://steamcommunity.com/sharedfiles/filedetails/?id=1941832894) | The Mercenaries (PM, Ragdoll & NPC) | Sergeant, Ulric and the Gallows Company bandits (used directly as NPC models) |
| [2210971880](https://steamcommunity.com/sharedfiles/filedetails/?id=2210971880) | TES Morrowind swords | The iron to dreadforged longswords |
| [385795223](https://steamcommunity.com/sharedfiles/filedetails/?id=385795223) | Medieval NPC Melee Weapons | Guard shield, short, long and silvered swords, war axe; NPC melee weapons for the bandits |
| [2905070104](https://steamcommunity.com/sharedfiles/filedetails/?id=2905070104) | zombie!! playermodels | The 11 looks of the Plague Dead and Barrow Runners |
| [903784487](https://steamcommunity.com/sharedfiles/filedetails/?id=903784487) | Arantir | The Necromancer |
| [512787089](https://steamcommunity.com/sharedfiles/filedetails/?id=512787089) | [VJ] Bloodstone SNPCs | The wolves, the stag and the rats (only its models and sounds are used, so VJ Base isn't needed) |
| [1804779803](https://steamcommunity.com/sharedfiles/filedetails/?id=1804779803) | Werewolf \| Skyrim Nextbots | Blackfang the werewolf (only its model and sounds are used) |
| [522764555](https://steamcommunity.com/sharedfiles/filedetails/?id=522764555) | [VJ] Animals SNPCs | The bears (only the bear model and sounds are used, so VJ Base isn't needed) |
| [104782818](https://steamcommunity.com/sharedfiles/filedetails/?id=104782818) | Rebellland Beta02b for Underdone | The old `ud_rebellland_beta_02b` map |

## Building content

| What | Where |
| --- | --- |
| Quests | `gamemode/core/sharedfiles/database/quests/` |
| NPC types (enemies, quest givers, shopkeepers) | `gamemode/core/sharedfiles/database/npcs/` |
| Animals (see Animals) | `sh_npcs_animals.lua` in the NPC folder, behaviour in `entities/entities/npc_ud_animal/` and `sharedfiles/sh_animals.lua` |
| Items, including quest items | `gamemode/core/sharedfiles/database/items/` |
| Shops | `gamemode/core/sharedfiles/database/shops/` |
| Crafting trades and recipes | `gamemode/core/sharedfiles/database/masters/` and `.../recipes/` |

`sh_quest_trifecta.lua`, `sh_npcs_trifecta.lua` and `sh_items_trifecta.lua` are a small working example chain (Ulric of Dunmarrow).

A quest giver offers the quests listed in its `NPC.Quest = {...}`. Quest fields:

| Field | Meaning |
| --- | --- |
| `Name` | Unique id, used in the quest giver's `NPC.Quest` list |
| `PrintName` | Title in the quest menu and HUD tracker |
| `Story` / `TurnInStory` | Text shown when reading the quest / after completing it |
| `Level` | Minimum player level to accept it |
| `QuestNeeded` | Optional quest that must be completed first; hidden until then |
| `Kill` | `{npc_name = count}`, using names from the NPC database |
| `ObtainItems` | `{item_name = count}`, taken from the player on turn-in |
| `StartingItems` | Optional `{item_name = count}`, given on accept |
| `GainedExp` / `GainedItems` | Rewards |
| `TurnInNPC` | Optional NPC name the quest is turned in to instead of its giver. That NPC's quest menu lists it, the giver shows "Turn in to ...". With no kill or item objectives it is a "go and talk to" step |
| `Route` | Optional list of places to walk to in order, each `{Text = "...", Position = Vector(...), Radius = 250}`. The next one shows as a blue diamond on screen, on the minimap (pinned to its edge when far away) and on the world map, and in the HUD tracker with its distance. Reaching a later place also ticks off the ones before it, so a teleport can't leave a step behind. The quest can't be turned in until the last place is reached |

An item with `Item.QuestItem = "<quest name>"` only drops while the killer has that quest active. With `Item.FoundBySearching = true` it is also found by searching a chest from `GM.SearchableProps` while the quest needs it (one per chest per player).

### Story NPCs and quests

All of these are placed with the map editor (`UD_Dev_EditMap`). They are defined in `sh_npcs_trifecta.lua`, `sh_quest_dunmarrow_levy.lua`, `sh_quest_trifecta.lua`, `sh_quest_trifecta_allies.lua`, `sh_quest_westroad.lua`, `sh_quest_kaelmoor.lua`, `sh_quest_graveyard.lua`, `sh_quest_pondmill.lua`, `sh_quest_gravenmark.lua`, `sh_quest_northmoor.lua`, `sh_quest_narpan.lua` and `sh_items_trifecta.lua` (Edda and Wystan are in `sh_npcs_undead.lua`).

| NPC | Where | Quests |
| --- | --- | --- |
| Sergeant Osric Varne (`quest_sergeant`) | Levy Camp | Levels 1 to 19: gear, first kills, looting, searching chests; ends by sending you to Ulric |
| Ulric of Dunmarrow (`quest_ulric`) | Ulric's Camp, far west | Levels 25 to 74: the Threefold Council main story; then sends you to Wystan (90), Grell (110) and Aldric at Gravenmark Keep (135) |
| Maren Holt (`quest_maren`) | The Old Mine Tunnel, by the west mouth | Levels 14 to 45: Kaelmoor smuggling side quests, and the bears of Bruin's Gully |
| Bryn Tallow (`quest_bryn`) | The Old Mine Tunnel, beside Maren Holt at the west mouth, (10752, -5632) | Levels 17 to 35: the West Road checkpoint, Red Hal, Hangman's Knoll and the wolves of The Grey Run. Varne sends you to her after Black Jory |
| Halvard Grey (`quest_halvard`) | The Weeping Statue | Levels 45 to 76: Vestergrim side quests at Ferryman's Rest, Vane's Hold and Whitefang Wood; receives Ulric's council writ, then sends you to Aldric |
| Aldric of Kaelmoor (`quest_aldric`) | High ground west of The Great Hideout, (7168, 9472) | Levels 78 to 88: breaking the Gallows Company; ends by sending you to Ulric. Hidden once you finish The Second Copy (see Phasing) |
| Wystan (`quest_wystan`) | Outside the north gate of the Necromancer's Graveyard, (-11650, -1650) | Levels 92 to 125: clearing the graveyard; the last quest is turned in to Edda |
| Hakon Fell (`quest_hakon`), "Huntsman of the Northmoor" | A hunter's camp at (12288, 11008) on the moor's south edge, just north-east of The Great Hideout | Levels 92 to 100: hunting the Northmoor once Jasper Crane is dead, ending with Snowmaw and the legendary greatsword Giantslayer (see Legendaries: Giantslayer and Panduril) |
| Lord Mordecai Grell (`quest_grell`) | High ground north-east of Pond Mill, (-11264, -9216) | Levels 113 to 133: driving the King's Hand out of Pond Mill; ends by sending you to Ulric |
| Aldric of Kaelmoor (`quest_aldric_siege`) | Siege camp on the field south-east of Gravenmark Keep, (-3456, 8320) | Levels 135 to 149: the siege of Gravenmark Keep, ending with Corvin Valcrest. Shown only after The Second Copy, with three Kaelmoor Retainers (`kaelmoor_retainer`) |
| Mother Edda (`quest_edda`) | Barrow House, east edge of the field | Levels 36 to 60: the Barrow Dead chain (below), with a side branch to the grave-robbers at Smugglers' Hollow; takes the Necromancer's staff at 125 |
| Hilde Rook (`shop_quartermaster`) | Not placed yet | Sells gear up to level 20 and starter materials |
| Old Bettany (`shop_provisioner`) | Ulric's Camp | Camp cook, sells food and bedrolls. Gives The Skillet That Was Broken (145) |
| Brannoc Hale (`shop_smith`) | Ulric's Camp | Master smith, sells every crafting material. Takes the hand-in for The Skillet That Was Broken and gives Panduril |

**Traders with quests.** Old Bettany (`NPC.Quest = {"quest_bettany_narpan"}`) and Brannoc Hale (`NPC.Quest = {}`, so he can take a hand-in without giving any quest) have quests as well as a shop, and so does Osgar Reed, the fisher. Using an NPC that has both opens the shop straight away unless you have business there: a quest in its list that you can take or have running, or a running quest that is handed in to it (`HasQuestBusiness` in `init.lua`). Then it opens the quest list as before, with its **Browse wares** button. On the minimap and world map these traders show the quest-giver icon instead of the trader icon.

Enemies are Morvaine (`morvaine_recruit`, `_warden`, `_soldier`, `_outrider`, `_captain`, `_knight`, `_royalguard`, bosses `_roadsergeant` and `_marshal`) and the Gallows Company bandits (`bandit_deserter`, `_brigand`, `_sellsword`, `_veteran`, `_footknight`, `_hedgeknight`, named `bandit_jory` and `bandit_wat`, bosses `bandit_redhal`, `bandit_hangman` and `bandit_raubritter`, and at The Great Hideout `_cutthroat`, `_crossbowman`, `_headsman` and boss `bandit_gallowsmaster`). Bandits are their own race, so they fight Morvaine too. At Pond Mill, the King's Hand (`hand_enforcer`, `_arbalester`, `_inquisitor`, boss `hand_quaile`) are King Casimir's own questioners. They are Morvaine's race and wear the Morvaine models in a dark Hallowgate tint. The Gravenmark Keep garrison (`keep_gravenguard`, `keep_bladesworn`, boss `keep_castellan`, and Prince Corvin, `valcrest_corvin`) are Morvaine's race too.

The Hideout bandits each have a trick. The Gallows Cutthroat (HP 20 per level, hits hard) steps behind its target every 18 seconds or so (`blink` with `Behind`). The Gallows Crossbowman is an archer (`NPC.Ranged`) holding a steel crossbow: slower shots than a bow (every 3.2 seconds) with faster bolts. The Gallows Headsman (HP 40 per level) swings a two-handed glass greataxe and has a small slam every 15 seconds. Jasper Crane, the Gallowsmaster (87), is the boss: see Boss abilities. Cutthroats and crossbowmen also hold Hangman's Knoll at levels 25 to 28, so players meet both tricks early.

The story is spread over levels 1 to 150, and the Rebellion legendary chain (Ulric, after "The First Sitting") runs from 100 to 150. Two more legendaries end side questlines: Giantslayer, at the end of Hakon Fell's Northmoor hunts (92 to 100), and Panduril, from Old Bettany's The Skillet That Was Broken (145). Grinding is expected between quests. Quest experience, coin and gear scale with the quest's level (`GM.QuestRewards`, `GM:GetQuestExp`, `GM:GetQuestMoney` and `GM:GetQuestGear` in `sh_combat.lua`): the Dunmarrow quests give half a level's worth of experience, main story quests 0.9, side quests 0.4, and a gear reward is the best crafted item of its kind at or below the quest's level.

There is no fast travel. The way to Ulric's camp is the old smugglers' tunnel. On the valley floor in the Old Mine Tunnel zone, a cave at about (11230, -5790) runs down to an iron gate at (10336, -4992). Past the gate, the map's own teleport at (10036, -4552) puts you in the mine under Ulric's camp, and a second teleport at that end brings you back. Varne's last quest, A Letter for the Lord (19), walks you through it with a `Route`: the cave, the gate, the end of the tunnel, then the mine at Ulric's camp. The route only exists on rp_bremergard_forest. On any other map the quest is a plain "take the letter to Ulric".

The map zones on rp_bremergard_forest, roughly in levelling order. Spawn levels are the spawn point's level; each enemy rolls up to 2 levels either side of it.

| Zone | Levels | What's there |
| --- | --- | --- |
| Levy Camp | 1 to 5 | Sergeant Varne |
| Road Camp | 3 to 10 | Morvaine recruits 2 to 4 on the road from Levy Camp, then recruits 5 and 7, wardens 9, soldiers 10 |
| Bremer Mere | hub | The fisher |
| Hart's Meadow | 3 to 8 | Two herds of Red Stags, 5 and 7, on the open ground west of Road Camp and north of Barrow House. They run from you; hunt them for hides and game meat |
| Deserters' Hill | 8 to 20 | Deserters 11 to 12, brigands 16, Black Jory 18, sellswords 20, Red Hal (`bandit_redhal`) 20 |
| The Old Mine Tunnel | 14 to 25 | Maren Holt and Bryn Tallow by the west mouth; the cave into the tunnel to Ulric's camp; Morvaine outriders 14 to 16 in the valley west of it; sellswords 19 to 23 and veterans 25 on the east side |
| Redhal's Crag | 20 to 30 | Veterans 25 to 30, Wat 26, Gallows knights 27 to 30 |
| The West Road | 19 to 29 | West of the Old Mine Tunnel, across the valley and over the ridge, a Morvaine checkpoint: soldiers 19 at the south-east corner, outriders 20 on the road east of it, soldiers 21 and 23, wardens 21 to 24, archers 22 and 24 on the edges, and Sergeant Odo Brask 25 at the north end. South of the checkpoint, the Gallows Company on Hangman's Knoll (the north path leads up): sellswords 24 and 26, crossbowmen 25 and 27 on the east edge, cutthroats 26 and 28, veterans 27 and 28, and Gib Rook the Hangman 29 at the south end. Three chests for The Levy's Pay |
| The Grey Run | 30 to 35 | Open ground north of Morvaine Outpost: three packs of Grey Wolves 31 to 33, and the Dire Wolf 35 at the south end, close enough to the 33 pack that they answer each other's calls |
| Bruin's Gully | 36 to 44 | The hills along the east edge of the playable map, east of Morvaine Outpost: Brown Bears 37 to 42, alone or in pairs, and Old Grimhide the Cave Bear 44 at the south end. The bears growl and warn before they charge |
| Morvaine Outpost | 30 to 45 | Soldiers, wardens and outriders 31 to 38 around the foot of the castle; a captain, soldiers and knights 41 to 43 inside |
| Barrow House | 35 to 60 | Mother Edda at the east edge. By day: Plague Dead 36 to 39, Barrow Runners 37, Bloated Dead 46. At night: Plague Dead and Runners 33 to 42, a pair of Plague Dead 46 and Bloated Dead 46 to 48 for The Swollen Dead, skeletons 51 (Barrow Guards 56) and the Barrow Lord 60 in and around the house. Bloated Dead 60 on the house mound at all hours |
| Smugglers' Hollow | 45 to 55 | A Gallows Company camp in the old smugglers' tents, west past the barrows: veterans 46 and 50, crossbowmen 48 and Gallows knights 53 |
| Ferryman's Rest | 45 to 58 | Gallows knights 46 to 55, hedge knights 56 and Sir Gaspard Thorne 58 on the east side; three Morvaine wall archers 56 on the wall |
| River Watch | 50 to 60 | Soldiers 50, Hallowgate Guards 52, knights 57 |
| The Weeping Statue | hub | Halvard Grey |
| Ulric's Camp | hub | Ulric, the smith, the cook and the weapon sellers |
| Vane's Hold | 60 to 75 | Knights 62 to 64, archers 63 to 65 (east yard by the stables, and under the south wall), wall archers 64 on the keep roof, Hallowgate Guards 66 to 68 at the keep and 72 to 74 in the yards, Marshal Vane 70. On the field south of the hold, the new marshal's pickets: knights 71, archers 73 and Hallowgate Guards 75 |
| Whitefang Wood | 62 to 68 | The woods west of Vane's Hold: packs of White Wolves 63, 66 and 68 |
| The Great Hideout | 75 to 88 | Aldric's camp on the high ground to the west. In the basin: cutthroats 77 to 86, crossbowmen 79 to 84, headsmen 83 to 85, and Jasper Crane the Gallowsmaster 87 on the east side |
| The Northmoor | 90 to 102 | The open basin and the high shelf north-east of The Great Hideout: Hakon Fell's hunter's camp on the south edge, (12288, 11008); Dread Wolf packs 90, 92 and 97, Shadow Lynxes 94 and 96, Great Bears 95 in the basin and 99 on the north shelf, and Snowmaw the Pale Bear 102 at the basin's north-east end. Blackfang may roam the basin at night (route 4, level 100) |
| Necromancer's Graveyard | 85 to 125 | Wystan outside the north gate. At all hours, east side: ghouls 89 to 94, acolytes 92 and 99, wights 96. The old rows in the middle: wights 101, risen 103, acolytes 105, ghouls 106, and Hrothmund the Hill-King 109 with two wights 107 in the south rows. West side: grave spearmen 113, barrow guards 115, acolytes 117, and the plague pit by the south-west wall (Bloated Dead 119, Plague Dead 121). On the flat ground past the low ledge south of the pit: Plague Rats 114 and Giant Rats 118. At night, in the crypt under the north-west corner: spearmen 115 at the door, risen 120 and the Necromancer 125. The Night Beast may roam here (route 3, level 150) |
| Pond Mill | 110 to 135 | Lord Grell's camp on the high ground to the north-east. The King's Hand: on the east ridge, enforcers 111 and 114 and arbalesters 112; on the north shelf, arbalesters 116, enforcers 117 and inquisitors 122; in the basin, inquisitors 119 and enforcers 120; on the west bank, arbalesters 122 to 126. In the mill yard: enforcers 127, arbalesters 128, and Ser Roderick Quaile, the Hand of the King, 132 with two inquisitors 130 in front of the sawmill door |
| Gravenmark Keep | 130 to 150 | Aldric's siege camp on the field south-east of the south gate, out of bow range. Outer bailey: Gravenguard 132 to 138 (three at the gate), Bladesworn 137 to 141, and Gerold Voss the Castellan 144 with two Gravenguard 142 in front of the portcullis to the inner castle; wall archers 132 to 136 on the outer walls. Inner ward, around the keep: Bladesworn and Gravenguard 143 to 147; wall archers 138 to 144 on the inner walls and the keep roof. Corvin Valcrest 150, alone in the great hall |
| The King's Chase | 136 to 148 | The old royal hunting ground, the wooded hills between Gravenmark Keep's west wall and the edge of the map: Dread Wolves 136 at the south end, a Shadow Lynx 139, Elder Bears 141 and 145, Dread Wolves 144, and Ashmane the Wolf-King 148 at the north end |

| Quest | Level | Targets and where |
| --- | --- | --- |
| Green Steel | 2 | Recruits 2 to 4, on the road west of Levy Camp |
| Bog Iron | 3 | Bog iron rocks by the river west of Levy Camp, smelted at the camp brazier |
| Wardens on the Road | 8 | Wardens 9, Road Camp |
| Turncloaks in the Pines | 10 | Deserters 11 to 12, Deserters' Hill |
| Iron for the Levy | 13 | Soldiers 10, Road Camp |
| Spilled Wagons (Maren) | 14 | Seized cargo from outriders 14 to 16, the valley west of the Old Mine Tunnel |
| Black Jory | 16 | Brigands 16 and Jory 18, Deserters' Hill |
| Riders in the Valley (Bryn) | 17 | Outriders 14 to 16, the valley west of the Old Mine Tunnel |
| The West Road (Bryn) | 18 | A `Route` over the ridge to the checkpoint, then soldiers 19 to 23 there |
| Horns on the West Road (Bryn) | 20 | 4 Signal Horns from wardens and archers (35%) at the checkpoint |
| Red Hal (Bryn) | 21 | Red Hal 20 and sellswords 20, north side of Deserters' Hill |
| A Loose Tongue (Maren) | 24 | Sellswords 19 to 23 at the Old Mine Tunnel (or 20 on Deserters' Hill), Wat 26 at Redhal's Crag |
| The Warden of the West Road (Bryn) | 24 | Sergeant Odo Brask 25 and the orders he carries, the West Road |
| Smoke on the Knoll (Bryn) | 25 | A `Route` up the north path, then crossbowmen 25 and 27, Hangman's Knoll |
| A Quiet Gift from Kaelmoor | 25 | Supply bundles from Morvaine soldiers, wardens, outriders and archers; the West Road checkpoint is the nearest |
| The Levy's Pay (Bryn) | 26 | 3 Levy Paybags from searching chests (`FoundBySearching`); three stand on Hangman's Knoll |
| The Hangman (Bryn) | 28 | Gib Rook 29 and cutthroats 26 to 28, Hangman's Knoll |
| Mail on the Crag (Maren) | 30 | Gallows knights 27 to 30, Redhal's Crag |
| Beads of Ash | 31 | 4 strings of ash-beads from Gallows sellswords (40%) and veterans (30%) while on the quest; Red Hal and Gib Rook always drop 1 or 2 |
| Toll-Silver (Maren) | 32 | Company tolls from Red Hal, sellswords and veterans |
| The Threefold Council | 35 | Soldiers 34 to 38 around the outpost, the captain 41 inside |
| The Grey Run (Bryn) | 35 | 6 Grey Wolves 31 to 33 and the Dire Wolf 35, The Grey Run north of Morvaine Outpost |
| Bears in the Gully (Maren) | 38 | 5 Brown Bears 37 to 42, Bruin's Gully |
| Night Crossing (Maren), Grell's Pride | 40, 42 | Knights 41 to 43, Morvaine Outpost |
| Trophies for Vestergrim (Halvard) | 45 | Banners from wall archers, knights and Hallowgate Guards |
| Old Grimhide (Maren) | 45 | Old Grimhide the Cave Bear 44, south end of Bruin's Gully |
| The Nephew's Warning | 50 | Soldiers 50 and Hallowgate Guards 52, River Watch |
| Grell's Honour (Halvard) | 55 | Gallows knights 46 to 55, Ferryman's Rest |
| The Robber Knight | 58 | Hedge knights 56 and Sir Gaspard Thorne 58, Ferryman's Rest |
| A Count of Knights (Halvard) | 62 | Knights 62 to 64, Vane's Hold |
| White Furs for Vestergrim (Halvard) | 63 | 8 White Wolves 63 to 68, Whitefang Wood west of Vane's Hold |
| Bowmen of the Hold (Halvard) | 64 | Archers 63 to 65 in the yards, Vane's Hold (not the wall archers on the roof) |
| Maren's Manifests (Halvard) | 65 | 4 Kaelmoor Manifests from Morvaine knights (30%) and Hallowgate Guards (35%) of level 60 and up while on the quest, Vane's Hold. Gives the Kaelmoor Smuggler's Signet |
| The Marshal of the Crossing | 67 | Knights 62 to 64 and Marshal Vane 70, Vane's Hold |
| The Marshal's Seal (Halvard) | 68 | Marshal Vane's seal |
| The King's Own (Halvard) | 71 | Hallowgate Guards 66 to 74, Vane's Hold |
| The New Marshal's Pickets (Halvard) | 73 | 4 knights 71 and 2 archers 73, the pickets on the field south of Vane's Hold |
| The First Sitting | 74 | Carry Ulric's writ to Halvard |
| The Lord of Kaelmoor (Halvard) | 76 | Carry Aldric's cipher-letter to his camp west of The Great Hideout; a `Route` marks the camp |
| Knives in the Dark (Aldric) | 78 | Cutthroats 77 to 86, The Great Hideout |
| Bolts from the Treeline (Aldric) | 80 | Crossbowmen 79 to 84 |
| The Company's Tally (Aldric) | 82 | 6 Gallows Tally-Sticks, dropped by any Hideout bandit while on the quest (cutthroats and crossbowmen only from level 70 up, so not the ones on Hangman's Knoll) |
| Three Seats (Aldric) | 83 | The Jeweller's Casket, from cutthroats and crossbowmen (20%) of level 70 and up while on the quest. Gives the Council Seal Ring |
| The Gallowsmaster (Aldric) | 85 | 3 headsmen and Jasper Crane 87, east side of the Hideout |
| Carts of the Dead (Aldric) | 88 | Carry the Gallowsmaster's ledger to Ulric |
| Dread on the Moor (Hakon) | 92 | 8 Dread Wolves, 90 to 97, the Northmoor. Opens once The Gallowsmaster is done |
| Eyes in the Grass (Hakon) | 94 | 3 Shadow Lynxes, 94 and 96. Only two spawn, so wait for one to come back |
| The Great Bears (Hakon) | 97 | 4 Great Bears, 95 and 99 |
| Blackfang (Hakon) | 100 | Blackfang, the night monster of route 4 in the Northmoor basin. Optional: the finale doesn't need it |
| Giantslayer (Hakon) | 100 | Snowmaw 102, far north-east corner of the Northmoor. Gives Giantslayer |
| The Last Sexton | 90 | Carry Ulric's letter to Wystan outside the graveyard's north gate; a `Route` marks him |
| Ghouls at the Gate (Wystan) | 92 | 8 ghouls, 89 to 106 |
| Grave-Silver (Wystan) | 95 | 5 Grave-Silver coins from acolytes (55% while on the quest) |
| Wights in Mail (Wystan) | 98 | 6 wights, 96 to 107 |
| Bone Candles (Wystan) | 102 | 5 Bone Candles from acolytes (40%) and wights (30%) |
| The Restless Rows (Wystan) | 105 | 10 risen and 6 ghouls; the risen acolytes raise count too |
| The Hill-King (Wystan) | 108 | Hrothmund 109 and 3 wights, south rows |
| The Crypt Watch (Wystan) | 112 | 6 grave spearmen and 4 barrow guards, west side |
| The Ledger of Names (Wystan) | 116 | 5 Ledger Pages, from skeletons of level 90 and up (25%), wights (15%) and the Hill-King (always 2) |
| What the Rats Eat (Wystan) | 117 | 6 Plague Rats 114 and 3 Giant Rats 118, on the flat ground past the ledge south of the plague pit |
| The Plague Pit (Wystan) | 120 | 4 Bloated Dead and 6 Plague Dead, south-west wall |
| Who Wakes the Barrows (Wystan, turned in to Edda) | 125 | The Necromancer, at night in the crypt |
| A Lord Out of Doors | 110 | Carry Ulric's letter to Lord Grell's camp above Pond Mill; a `Route` marks it |
| The King's Enforcers (Grell) | 113 | 8 enforcers, 111 to 127 |
| Writs of Search (Grell) | 117 | 6 Writs of Search, from any of the King's Hand (30 to 40% while on the quest) |
| The Questioners (Grell) | 121 | 4 inquisitors, 119 and 122 |
| Bolts from the West Bank (Grell) | 124 | 6 arbalesters, 122 to 126 on the west bank (or the 116s on the north shelf; the 112s on the east ridge are mostly too low to count) |
| Grell's Charge (Grell) | 127 | 6 enforcers and 4 arbalesters; the mill yard has both |
| The Hand of the King (Grell) | 130 | Quaile 132 and 2 inquisitors, and his seal (he always drops it) |
| The Second Copy (Grell) | 133 | Carry the Hand's dispatch to Ulric |
| To the Wall | 135 | Carry Ulric's letter to Aldric's siege camp south-east of Gravenmark Keep; a `Route` marks it |
| The South Gate (Aldric) | 135 | 6 Gravenguard, 132 to 138 in the outer bailey |
| Arrows from the Wall (Aldric) | 138 | 6 wall archers, 132 to 136 on the outer walls or 138 to 144 on the inner castle |
| Corvin's Sworn Swords (Aldric) | 141 | 5 Bladesworn, 137 to 141 in the outer bailey |
| The Castellan (Aldric) | 144 | Gerold Voss 144 and 3 Gravenguard; he stands in front of the portcullis with two of them |
| The Inner Ward (Aldric) | 147 | 4 Bladesworn and 4 Gravenguard, 143 to 147 around the keep |
| The Prince Who Never Lost (Aldric) | 149 | Beat Corvin Valcrest 150 in the great hall and take the second copy of the Hand's report (he always drops it) |
| The Skillet That Was Broken (Bettany, handed in to Brannoc) | 145 | Narpan's Handle from Hrothmund 109 (graveyard south rows), Narpan's Rim from Gerold Voss 144 (Gravenmark Keep) and the Bottom of Narpan from the Night Beast (night monster, route 3). Each always drops while the quest is running. Gives Panduril |

Quest kills only count when the enemy is no more than 10 levels below the quest (`QuestKillLevelGap` in `sh_quest.lua`), so a level 60 quest can't be finished on level 45 copies of its target. The quest items that low-level enemies also carry have a level floor (the sixth argument of `AddDrop`): Kaelmoor Manifests drop only from level 60 up, Gallows Tally-Sticks and the Jeweller's Casket from cutthroats and crossbowmen of level 70 and up, and Ledger Pages from skeletons of level 90 and up.

Sir Gaspard Thorne (`bandit_raubritter`) respawns every 3 minutes and is far stronger than the knights around him. The Gallows camp at Ferryman's Rest is about 1,100 units from the three Morvaine wall archers, so the two sides may fight each other. Outriders and veterans (outside Smugglers' Hollow) aren't quest targets and are good grinding packs. The Morvaine column on patrol route 2 (three knights and three outriders) is level 55, so it's no danger to anyone who has reached Ferryman's Rest. After 88, Ulric sends you to Wystan at the Necromancer's Graveyard (90 to 125), at 110 to Lord Grell at Pond Mill (110 to 133), and at 135 to Aldric's siege camp outside Gravenmark Keep (135 to 150), the end of the story. With Crane dead, Hakon Fell's hunts on the Northmoor (92 to 100) open as well, just north-east of the Hideout. "The Old Caches" needs at least two searchable chests near the camp.

**Phasing.** An NPC can be shown to some players and not to others, by quest. `NPC.PhaseAfter = "<quest>"` shows it only to players who have finished that quest, and `NPC.PhaseUntil = "<quest>"` hides it from players once they have. A hidden NPC is still there on the server, but for that player it isn't drawn and has no name plate, quest marker, minimap dot or world map icon; it can't be used, and the player walks through it (`GM:IsNPCInPhase` in `sh_landmarks.lua`). Aldric uses this to move. The Hideout Aldric (`quest_aldric`, `PhaseUntil = "quest_grell_dispatch"`) disappears when you finish The Second Copy, and at the same moment the siege-camp Aldric (`quest_aldric_siege`) and his retainers appear outside Gravenmark Keep. Every player sees exactly one Aldric.

**The Barrow Dead** (`sh_npcs_undead.lua`, race `undead`) fight everyone, Morvaine and bandits included. Skeletons are `npc_citizen` wearing Garry's Mod's own `models/player/skeleton.mdl` as a `SkinModel`, with held items and their voices muted (`NPC.Mute`); they clatter apart when they die (`NPC.DeathSound`). The zombies are HL2's own zombies, so they move and attack like them, with their headcrabs taken off (`NPC.NoHeadcrab`): the headcrab bodygroups are hidden at spawn, and any headcrab that pops out of one on death is removed. The Plague Dead and Barrow Runners wear one of the 11 zombie playermodels at random; the Bloated Dead keep HL2's poison zombie, tinted a grave grey-green.

The Necromancer (`undead_necromancer`, the Arantir model) raises two skeletons from the ground every 12 seconds while he has an enemy, up to four at a time, 3 levels below his own (`NPC.Summon`). Raised skeletons give a quarter of the usual experience (`GM.SummonExpShare`) and no loot, and they crumble when he dies. He carries Gravecaller (`unique_gravecaller`), his staff, which is also the reward for killing him.

The graveyard dead walk by day, unlike the Harrow house. The Grave Ghoul (HP 18 per level) is a fast zombie in a pale-tinted zombie playermodel. The Barrow Wight (HP 32 per level) is a skeleton in old Dunmarrow kit, steel longsword and guard shield, and raises its shield every 15 seconds or so (`guard`, 70% less damage for 3 seconds, without an announcement: `Quiet = true`). The Grave Acolyte (HP 16 per level) is one of the Necromancer's students in his robes: it drains life from under you every 13 seconds and raises a Risen Bones every 20, up to two, 6 levels below its own. Hrothmund the Hill-King (109) is a boss: see Boss abilities.

The King's Hand each have a trick too. The King's Enforcer (HP 36 per level) carries an ebony mace and a graven shield; the first time one drops to half health it bangs its shield and every Hand nearby hits harder for 8 seconds (a quiet `warcry`), so kill the one that's hurt first. The King's Arbalester is an archer with a gravensteel crossbow: long range (1700), slow shots, very fast bolts. The King's Inquisitor (HP 26 per level) is a duellist: every 9 seconds or so it stops, faces you and holds its sword up for 1.8 seconds, glowing silver (`parry`). Any melee hit in that window is parried ("Parried!") and answered with a riposte. Stop swinging, or switch to a bow. Ser Roderick Quaile (132) is the boss: see Boss abilities.

The Keep garrison fights like the King's Hand, only better. The Gravenguard (HP 40 per level) are the wardens of the wall. They carry a gravensteel bearded axe and a graven shield, and lock the shield every 12 seconds or so (a quiet `guard`: 70% less damage for 3 seconds), so hit them when it drops. The Valcrest Bladesworn (HP 28 per level, hits hard) are Corvin's own students, in pale steel with two-handed gravensteel zweihanders. They parry like inquisitors (a quiet `parry`), and if you back away they `lunge`: a silver circle marks the ground under you, and a moment later they cross the gap and cut everyone still inside it. Gerold Voss, the Castellan (144), and Corvin Valcrest (150) are bosses: see Boss abilities.

| NPC | Base | Suggested levels |
| --- | --- | --- |
| Plague Dead (`undead_plaguedead`) | HL2 zombie in a zombie playermodel, slow and tough | 35 to 45, Harrow house yard |
| Barrow Runner (`undead_runner`) | HL2 fast zombie in a zombie playermodel, fragile | 38 to 45, Harrow house yard |
| Bloated Dead (`undead_bloated`) | HL2 poison zombie, no headcrabs to throw | 44 to 50, Harrow house yard |
| Risen Bones (`undead_risen`) | Skeleton, rusty sword | 50 to 54 in the Harrow house; 103 in the graveyard rows, 120 in the crypt at night |
| Grave Spearman (`undead_gravespear`) | Skeleton, spear | 55 to 60 in the Harrow house; 113 on the graveyard's west side, 115 at the crypt door at night |
| Barrow Guard (`undead_barrowguard`) | Skeleton, sword and shield | 55 to 60 in the Harrow house; 115 on the graveyard's west side |
| Barrow Lord (`undead_bonelord`), elite | Skeleton, longsword and shield | 60, Harrow house at night |
| Grave Ghoul (`undead_ghoul`) | HL2 fast zombie in a pale zombie playermodel | 89 to 106, graveyard |
| Barrow Wight (`undead_wight`) | Skeleton, steel longsword and guard shield, raises its guard | 96 to 107, graveyard |
| Grave Acolyte (`undead_acolyte`) | Arantir robes, spear, drains and raises risen | 92 to 117, graveyard |
| Hrothmund the Hill-King (`undead_gravelord`), boss | Skeleton tinted old gold, the Hill-King's Maul | 109, the graveyard's south rows, back every 3 minutes |
| The Necromancer (`undead_necromancer`), boss | Arantir, raises skeletons | 125, the crypt under the graveyard's north-west corner, at night |

Mother Edda's quests (`sh_quest_barrows.lua`), each needing the one before, except Diggers in the Night and The Covered Cart: a side branch after Grave-Tokens that follows the grave-robbers to Smugglers' Hollow. The last two are now Wystan's: he gives them in the graveyard chain (see the quest table above), and the Necromancer's staff goes back to Edda.

| Quest | Level | Task | Reward |
| --- | --- | --- | --- |
| The Restless Field | 36 | Kill 8 Plague Dead | Edda's Rowan Charm, coin, 2 Herbal Draughts |
| Runners in the Rows | 40 | Kill 6 Barrow Runners | Boots, coin |
| Grave-Tokens | 44 | Bring 6 Grave-Tokens (any zombie, while on the quest) | Helmet, coin |
| Diggers in the Night | 47 | Kill 8 Gallows veterans at Smugglers' Hollow | Greataxe, coin |
| The Swollen Dead | 48 | Kill 3 Bloated Dead and 6 Plague Dead | Dunmarrow Oathring, coin |
| The Covered Cart | 51 | Kill 4 Gallows knights and 4 Gallows crossbowmen at Smugglers' Hollow | Halberd, coin |
| The Harrow Cellar | 52 | Kill 10 Risen Bones | Harrow Cellar Key, coin, 4 Herbal Draughts |
| The Old Watch | 57 | Kill 6 Grave Spearmen and 4 Barrow Guards | Spear, coin |
| The Barrow Lord | 60 | Kill the Barrow Lord and 6 Barrow Guards | Chest piece, coin |
| The Ledger of Names (Wystan) | 116 | Bring 5 Ledger Pages (skeletons of level 90 and up, or wights; the Hill-King always drops 2) | Edda's Mourning Jet, coin |
| Who Wakes the Barrows (Wystan, turned in to Edda) | 125 | Kill the Necromancer | Gravecaller, Ashen Vow, coin |

Gravecaller (`sh_items_zy_undead.lua`) is an epic level 125 spear-class staff built on the Gravensteel spear, tinted grave-green with a green glow. Each kill with it heals 8% of your health.

### Equipment slots

Slots are defined in `gamemode/core/sharedfiles/database/items/sh_slots.lua`. `Position` places the slot in the paperdoll panel (percent of its width and height). A slot with `NoModel = true` gives stats only and attaches nothing to the character, like the necklace and ring slots.

Slots that share a `Group` accept the same items. Rings use `Item.SlotGroup = "ring"` and fit either ring slot; a player who owns two of the same ring can wear both. The boots slot attaches to `ValveBiped.Bip01_R_Foot` and mirrors the same model onto `ValveBiped.Bip01_L_Foot` (`SLOT.MirrorAttachment`), so you build the right boot only. With `SLOT.RestAligned` the attachment is turned so that, in the standing pose, its forward, left and up match the body's; the offset is measured once per playermodel from its idle pose (`GM:GetRestOffset`).

A part of an item model can follow its own bone instead of the slot: add `Bone = "ValveBiped.Bip01_Spine1"` to that part (in `sh_items_armor_medieval.lua` it is the seventh argument of `Part`). The part is still placed in the slot's frame, as if the body stood in its reference pose. While playing, it keeps that offset from the bone, so it bends and twists with that part of the body. The offset is measured once per playermodel from its `reference` sequence (`GM:GetFollowOffset`). Use it for anything big below the chest attachment: the chest slot sits on `Bip01_Spine2`, but the belly is skinned to `Bip01_Spine` and `Bip01_Spine1` and the hips to `Bip01_Pelvis`. In the melee stance the hips are turned about 36 degrees from the chest, and up to 77 in a swing, so a rigid chest piece lets the belly through its front. The same works for arms: the gambeson's sleeves follow the upper arm and forearm bones. The armor builder sets it with the Follows list. Mirrored slots (boots) ignore it.

Double-clicking a ring puts it in a free ring slot (or takes it off if it's worn), and dragging it onto a ring slot puts it in that one. Another slot with `Group = "ring"` adds a third ring slot without touching any items.

### NPCs wearing other models (bonemerge)

Workshop playermodels have no NPC animations, so setting one as an NPC's `Model` makes it T-pose or slide. Instead, give the NPC a `SkinModel`:

```lua
local NPC = QuickNPC("guard_red", "Red Guard", "npc_combine_s", "human", 400)
NPC.SkinModel = "models/path/to/playermodel.mdl"
```

The base NPC still does the AI and animation, but each client draws the `SkinModel` in its place, copying the NPC's bone positions every frame so it follows every animation. Bones the NPC's skeleton lacks (such as the wrist helper bones many playermodels have) keep their natural position relative to their parent bone instead of stretching. Notes:

- Only works on human NPC classes with the standard skeleton (`npc_citizen`, `npc_combine_s`, `npc_metropolice`, `npc_breen`, `npc_eli`, `npc_kleiner`), not zombies, antlions or vortigaunts. The model needs `ValveBiped` bone names, like normal playermodels.
- `NPC.Color` tints the worn model; freeze and burn effects do too.
- The ragdoll wears the same model when the NPC dies.
- If the model isn't mounted (the Workshop addon is missing), the NPC spawns with its normal look and a warning is printed in the server console.
- `SkinModel` can also be a list of models; each NPC that spawns picks one at random, like the six Morvaine Soldier variants in `sh_npcs_trifecta.lua`.

### NPCs holding items

`NPC.HeldItems = {"weapon_melee_sword", "armor_shield_round"}` puts item models in an NPC's hands, using each item's slot attachment and its `AddModel` offsets, so an item positioned for players is held the same way by NPCs. The NPC keeps its HL2 `NPC.Weapon` for its AI, but that weapon is hidden, and removed when the NPC dies. Use a melee weapon, or the NPC will shoot an invisible gun. The Morvaine units use `npc_citizen` with `weapon_crowbar`; `weapon_stunstick` would also work (with `npc_metropolice`), but its hits flash the player's screen red and kick their view.

`NPC.KeyValues = {key = value}` sets engine keyvalues before the NPC spawns. The Morvaine units use `citizentype = 4` so citizens keep the male rebel model (and voice) given in `QuickNPC` instead of picking a random one.

An item whose model has `BoneMerge = true` (the Morrowind longswords) snaps onto the hand bones instead of using offsets, on players and on NPCs.

The Medieval NPC Melee Weapons addon also gives NPC weapons that show their own sword and shield and run their own melee AI (`npc_short_sword`, `npc_short_sword_shield`, `npc_long_sword`, `npc_long_sword_shield`, `npc_silver_sword`, `npc_silver_sword_shield`, `npc_medieval_axe`, `npc_axe_shield`). Use them as `NPC.Weapon` without `HeldItems`, as most of the Gallows Company does. The crossbowmen, headsmen, Gib Rook and Jasper Crane keep the addon weapon for its AI and add `HeldItems`, which hides it like any other NPC weapon. The gamemode cancels their view kick and knockback on players and undoes the fixed health they set on their owner.

### Day and night

`sh_daynight.lua` runs a clock: a full day takes 48 real minutes (`GM.DayNight.CycleMinutes`), starting at 09:00 when the map loads. Day is 07:00 to 19:00, dusk 19:00 to 21:00, night until 05:00 and dawn until 07:00. The time shows in the top-left corner of the minimap.

- The map's own lighting is dimmed through light style 0 (`engine.LightStyle`), from `m` by day to `c` at night, in 3 steps across dusk and dawn (`GM.DayNight.LightSteps`). Each step makes clients reload all of the map's lightmaps, which stutters for a moment, so there are only a few; fog and the sky overlay still fade smoothly in between. Only the ground and buildings are relit: relighting the map's static models (`render.RedownloadAllLightmaps(true)`) turns the distant trees dark on this map, so trees and rocks keep their daytime light and night fog darkens them with distance instead. The fog fades in from the map's own fog toward a near-black blue that closes in at 2200 units (`NightFogEnd`, `NightFogDensity`), and nothing is reloaded at all until the first dusk.
- The sky is darkened with an overlay, and at night every player carries a small warm light that lights nearby characters and props (not the ground, because lighting the world makes the engine rebuild lightmaps every frame). `ud_lantern 0` turns that light off for yourself.
- **Braziers and lanterns give light.** A world prop with the brazier model (or the map's `it_lantern2`, `wall_lamp2` or `wall_lamp3`, all in the map editor's prop list) glows with a flickering fire light: at night outdoors, and all the time when it stands under a roof, such as in a cave or crypt (checked once with a trace straight up). Only the 4 nearest within 1600 units are lit, because every lit light makes the engine relight the surfaces around it each frame. The Old Mine Tunnel (both halves, mirrored across the teleporter so the jump stays seamless), the Necromancer's crypt and the Barrow House cellar have braziers. `UD_Dev_ProbeCave <name> <x> <y> <z>` maps the walkable floor of a cave into the dev watch folder, which is how those spots were picked.
- At nightfall and dawn every player gets an announcement in the middle of the screen and in chat.
- The undead hit 25% harder at night (`GM.DayNight.NightUndeadDamage`).
- `UD_Dev_SetTime <hour>` sets the clock, for example `UD_Dev_SetTime 22`.

### Patrols and night monsters

`sh_world.lua`, placed with the map editor's **Patrol routes** mode.

- **Patrol routes** are chains of nodes (up to 250). NPCs from a spawn point with that route's number start at the nearest node and walk the chain, either as a **loop** (after the last node, back to the first) or **back and forth** (to the end, then turn around). A route can make them wait a number of seconds at each node, and walk or run. They break off to fight, and the leash then pulls them back to where they left the route, not to their spawn point, so routes can be as long as you like. An NPC that hasn't moved for 8 seconds skips to the next node. A one-node route sends them to that spot and keeps them there.
- **Day or night spawns:** a spawn point can spawn **Always**, **Only at night** or **Only by day**. Out of their time, NPCs vanish in a puff of dust within a few seconds and come back when their time returns. One that is fighting someone within 1500 units gets 20 more seconds (`GM.OutOfTimeGrace`), then vanishes anyway. Bosses are the exception: they stay until the fight is over, then fade, and players within 1500 units are told it "melts away into the night" or "sinks back into the earth with the dawn". Use night-only spawn points for rare night creatures. Summoned minions whose summoner is gone vanish after 60 seconds out of a fight.
- **Stuck spawns:** an NPC that spawns with its body inside a wall, tree or rock is moved to the nearest clear spot within 256 units at about the same height, and the console prints `[Gravenmark] Moved <npc> out of a wall or prop: [from] to [to]`, so you can move that spawn point in the map editor. Quest givers, shopkeepers, bankers and invincible NPCs are left where they are.
- **NPC limit:** at most 600 NPCs are alive at once (`MaxNPCs` in `sh_map.lua`). When the limit is reached, the spawn points further down the list wait until there's room. Day-only and night-only spawns never count at the same time.
- **Streaming:** only spawn points near a player have their NPCs out. A spawn point more than 8500 units from every player has its idle, unhurt NPCs removed, and they come back as soon as a player is within 7500 units, at most 30 new NPCs a second (`StreamInRange`, `StreamOutRange`, `StreamSpawnBudget` in `sh_map.lua`). NPCs that are fighting, hurt, on a patrol route, roaming or in a cinematic stay, and so do quest givers, traders, banks and other landmark NPCs. A killed NPC keeps its normal respawn time; streaming only skips the wait for NPCs that were alive when they were removed. Far NPCs that are still out are also not sent to clients beyond 6900 units (`sv_ai.lua`).
- **Night monsters:** tick **A night monster may roam this route** on a route, pick which monster from the dropdown (or leave it on **any**) and set the monster's level. Each nightfall there is a 60% chance (`GM.NightRoamerChance`) that, 20 to 90 seconds later, one of the night monsters (`GM.NightRoamers`) appears at the first node of a random ticked route and walks it from there. If a player online has a running quest that still needs a night monster, as a kill target (Blackfang) or for a quest item it drops (the Night Beast's Bottom of Narpan), only the routes whose monster is needed are picked, so that monster comes on most roaming nights; the 60% chance stays the same. Everyone gets an announcement, naming the place if the route has a name. If it's still alive at dawn and not fighting, it fades away. Whoever kills it is announced to everyone. Only one walks at a time.
- On rp_bremergard_forest each night monster has its own route: the Gravewight (55) on the River Watch road (route 1), the Pale Knight (65) on the graveyard road (route 2), the Night Beast (150) on the long loop from the Necromancer's graveyard round the whole map (route 3) and Blackfang (100) in the Northmoor basin (route 4). A monster appears at its route's first node, so routes 1 and 2 start away from the soldier camps on them. The Morvaine soldiers and the bandits on those roads fight whichever monster comes by.
- The night monsters (`sh_npcs_roamers.lua`) are bosses with elite loot (two rolls, and a good chance of a gem):
  - **The Gravewight**, "Walker of the Night Roads": a skeleton with an iron longsword. It raises Risen Bones as it walks, slams the ground and goes into a rage at 30%.
  - **The Pale Knight**, "Who Rides After Midnight": a see-through ghostly knight with a two-handed silver greatsword. It steps behind its target, slams, turns half-ethereal at half health (takes 80% less damage for 5 seconds) and rages at 25%.
  - **The Night Beast**, "That Which Hunts the Dark": an antlion guard tinted almost black (`roamer_nightbeast`). It charges and shoves like any antlion guard, pounds the ground in a wide circle every 13 seconds and rages at 30%. It is its own race, so it also fights bandits, soldiers and the dead it meets, and as a boss it takes only a quarter of their damage. While you have The Skillet That Was Broken running, it always drops the Bottom of Narpan.
  - **Blackfang**, "Werewolf of Bremer Wood": a werewolf (`roamer_werewolf`, an animal, see Animals). It lunges at you from up to 550 units, howls every 25 seconds so that it and every beast within 900 units hit 30% harder for 10 seconds, calls two Grey Wolves at half health and goes berserk at 30%. It attacks players of any level, and drops hides from every leather band. Hakon Fell's side quest Blackfang (100) asks for it.
- `UD_Dev_SummonRoamer [route] [npc]` spawns one straight away, for example `UD_Dev_SummonRoamer 3 roamer_paleknight` or just `UD_Dev_SummonRoamer roamer_nightbeast` (any ticked route). It works by day too: a summoned one doesn't fade at dawn, and stays until it is killed or another is summoned. The console prints where it spawned.

### Wild packs between the POIs

The open country between the camps, castles and graveyards is no longer empty. 42 small groups of animals, plus a few bandit bands, live in the wilds between the named areas. They are not zones or new POIs, just things you meet on the way. Each group is 1 to 3 creatures.

Their levels come from the areas around them, so the wilds blend from one area into the next. Animals near Levy Camp are level 8-12; those between Ulric's Camp and the Keep are 135-140. Hunters stand back from the roads: a wolf pack or bear will not run onto a patrol road or into a camp edge from where it idles. Prey animals may graze closer to the paths.

New animals:
- **Red Fox** (levels 2-16): small and skittish. It bites low-level travellers and runs off when it's hurt.
- **Timber Wolf** (levels 10-95): the common wild wolf. It hunts in pairs or threes and calls only its own pack.
- **Gloam Wolf** (night only): blue-black wolves that come out after dark.
- **Carrion Wolf** (levels 85-150): grey-green wolves around the Necromancer's Graveyard, Pond Mill and the Keep.
- **Black Bear** (levels 12-45): a smaller, darker bear. It growls first, then charges if you come closer.
- **Greyhorn Stag** (levels 45-150): a big pale stag that leaves you alone but fights back with its antlers when struck, and bolts when badly hurt.

Wild animals keep to their own packs (`wildfox`, `wildtimber`, `wildgloam`, `wildcarrion`). Fighting a Timber Wolf beside the Grey Run will not bring the Grey Run wolves, and the zone wolves never call wild ones.

The rest of the wilds use familiar animals: Red Stags, Brown Bears, a Great Bear, Shadow Lynx and Elder Bears.

Bandits make up about a fifth of the groups. They camp away from the roads and other factions:
- Forest Brigands by the east wall below the Old Mine.
- Gallows Company veterans and knights around Smugglers' Hollow and west of Ferryman's Rest.
- Veterans on the east bank above the Grey Run.
- Gallows cutthroats on the road from Ferryman's Rest to the Weeping Statue, on the approach to the Great Hideout, and west of Whitefang Wood.

Where to look:
- Start side: stags and foxes around Hart's Meadow and Deserters' Hill; Timber Wolves west of the West Road and around Barrow House; black bears at the north end of the West Road.
- Centre: Greyhorn Stags west of Ferryman's Rest and the Weeping Statue; Gloam Wolves in the south-west woods at night; a Great Bear at the west end of the central plain, on the way to Ulric's Camp.
- North: Timber Wolves and a lynx on the plateau north of the Weeping Statue and south of Whitefang Wood.
- West: Carrion Wolves east of the graveyard, north of its gate and east of Pond Mill; Elder Bears between the graveyard and Pond Mill, by Ulric's Camp and at the Keep's east edge.

### World events

Every 15 to 35 minutes (`GM.WorldEventGap` in `sh_world_events.lua`) the server may start a random world event. There must be players online and the event must be off cooldown and able to start. Only one major event runs at a time. Events register themselves through `GM:RegisterWorldEvent(id, def)`. Call it from `hook.Add("UD_RegisterWorldEvents", ...)` or directly once `GAMEMODE.RegisterWorldEvent` exists. A definition can have these fields:

- `Name`, `Weight` (default 1), `Cooldown` (default 1800 s), `Major`
- `CanStart(def)`
- `Start(def)`: returns a State table, or nil to cancel
- `Think(def, State)`: called every second; return true when the event is finished
- `Stop(def, State, forced)`: always called exactly once when the event ends

If an event throws an error, it is logged and the event is stopped cleanly.

### Raid on Ulric's Camp

When a player of level 15 or higher is near Ulric's camp, the camp can come under attack. By day it is the Gallows Company. By night it is the dead.

- A scout sounds the warning, and four Dunmarrow defenders (two gatewardens, two crossbowmen) take up posts inside the east gate.
- Three waves march in from two of three approaches (the east road, the north-east ridge and the south-east fields) and come through the only gate in the palisade.
- Waves get bigger with each extra player nearby. The last wave is led by a named raid boss, picked by the raid's level band (15+, 40+, 75+, 110+):
  - Gallows Company: Coll Varrick, Hesk the Torch, Sir Aldo Crake, Varga Hollowhand
  - The dead: the Grave-Reaver, the Bone Marshal, the Hollow Herald, the Barrow Warlord
- Kill every raider to hold the camp. Everyone who helped gets 30% of a level in experience and a purse of denars.
- If the raiders are still standing 7 minutes after the first wave, or nobody stays to defend for 90 seconds, the raid fails and the attackers melt away.
- A raider stuck out of sight for 20 seconds is moved along its route. One stuck for a minute is moved into the camp even if you can see it, so a lost raider can't cost you the raid.
- Waves, rewards, timers and every position are in `GM.UlricRaid` (`sh_world_raid.lua`).

Raid bosses drop epic uniques for their band:

- **Campfire Brand** (shortsword, L20): kills set nearby enemies alight.
- **Stockade Ring** (L20): blocking or parrying heals 4%.
- **Sentry's Crossbow** (L42): shots from beyond 800 units always crit.
- **Muster Medallion** (L50): kills while below half health heal 6%.
- **The Torn Banner** (partisan, L78): each kill adds 4% crit for 8 s, stacking to 5.
- **Gatewarden's Shield** (L80): +6 block, and blocks strike back for 40%.
- **Raidbreaker** (bearded axe, L115): +50% crit chance against enemies fighting someone else.
- **The Last Stand** (chest, L120): take 25% less damage while below 35% health.

Dev commands (admin or server console):

- `UD_Dev_Events`: list events, state, cooldowns and the next attempt
- `UD_Dev_StartEvent <id>`: force an event to start. It skips the gap, cooldown and start conditions, but still runs only one major event at a time
- `UD_Dev_StopEvent <id|all>`
- `UD_Dev_RaidFaction <bandit|undead|auto>`
- `UD_Dev_RaidNext`: skip the warning or bring the next wave now

### Rare creatures

Now and then something big and named turns up in the wild near you: a great stag, a wolf twice the size of the pack, a bear the hunters gave up on. It isn't on the map and doesn't come back on a timer. The world-event scheduler (`sh_world_events.lua`) runs it as the event `rare_creature`. When it fires, it picks one player, a rare creature that fits that player's level and the time of day, and a spot 1800 to 4000 units away. Only that player gets a vague hint with a direction, for example "A long howl rises from the south-east, deeper than any wolf you know." Everyone else has to find it themselves.

Each rare is a boss (boss bar, title, telegraphed abilities). It drops coin and hides, plus two elite loot rolls, each with a 30% chance of an epic from its own unique items. Killing one is announced to the whole server. The Hollow Huntsman ignores soldiers, bandits and other factions, and they ignore him, so nothing but a player can bring him down.

**Where they appear.**
- Only out in the open, near the map's existing spawn points and patrol routes.
- Never in a zone with no level (Ulric's Camp, The Weeping Statue, Bremer Mere) or within 1600 units of a shop, quest giver or bank.
- At least 1200 units from every other player.
- The creature's level is your level + 1, kept inside its band, and the ground it appears on must be within 8 levels of that. So a level-140 bear never shows up next to Levy Camp.
- It roams slowly between a few nearby spawn points.

**When they leave.**
- After 10 minutes if nobody fights it.
- After a minute with no player within 6000 units.
- Night-only and day-only rares slip away when the time turns, unless they are in a fight.
- One rare is out at a time, and the same one won't come back for 45 minutes.

| Rare (`id`) | Title | Levels | When | Model and fight | Epic drops |
| --- | --- | --- | --- | --- | --- |
| Crownhorn (`rare_crownhorn`) | The Great Stag | 8 to 24 | Day | Bloodstone deer, 135%. Warns, charges with his antlers, rears up and stamps, rages | Crownhorn Band (ring 15: a dodge restores 3% health), Hartsong (horn bow 16: +20% crit chance on beasts) |
| Redmaw (`rare_redmaw`) | Terror of the Grey Run | 18 to 36 | Any | Grey wolf, 160%, red-brown. Calls nearby wolves, springs, howls (wolves hit 30% harder), calls 2 Grey Wolves at half health, rages | Redmaw's Fang (iron hatchet 25: 15% chance to bite again for 50%) |
| Tawnyclaw (`rare_tawnyclaw`) | The Hill Cat | 30 to 50 | Any | VJ puma. Stalks, pounces every few seconds, rages | Tawnyclaw's Eye (medallion 30: a dodge makes your next hit a crit) |
| Old Scarback (`rare_scarback`) | The Bear That Was Hunted | 44 to 64 | Day | Bear, 130%. Charges, slams, roars, rages | Scarback's Hide (steel cuirass 40: 15% less damage below 40% health), Scarback's Claw (ring 55: beast kills restore 6% health) |
| Mournhowl (`rare_mournhowl`) | The Black Wolf | 58 to 82 | Any | Dark silver wolf, 130%. Springs, howls, calls 2 Dread Wolves, rages | Mournhowl Mantle (silver pauldrons 60: a kill makes the next hit on you within 6 s deal 30% less) |
| The Hollow Huntsman (`rare_huntsman`) | Who Hunts the Hunters | 66 to 92 | Night | Ghostly archer. Shoots, steps behind you, looses his hounds, fades half out of the world, rages | The Hollow Horn (locket 70: a ranged kill makes your next ranged hit a crit), The Huntsman's Recurve (76: +20% crit chance at night) |
| The Grey Ghost (`rare_greyghost`) | Lynx of the High Moor | 76 to 102 | Any | Pale lynx, 145%. Pounces, vanishes and appears behind you, rages | Greyghost Treads (glass sabatons 80: +6% dodge) |
| Gnawbone (`rare_gnawbone`) | Mother of Rats | 92 to 120 | Any | Eye-rat, 160%. Calls rats at 80% and 45% health, spits a plague cloud that heals her, leaps, rages | Gnawbone (ebony hatchet 105: 12% chance to gnaw twice more for 35% each) |
| The Ashen Vargr (`rare_vargr`) | Moon-Cursed | 108 to 136 | Night | Skyrim werewolf (second model), ash-grey. Charges, slams, howls, calls 2 Dread Wolves, rages | Vargr's Claw (ebony axe 115: at night, +10% crit chance and kills restore 6% health) |
| Kingsbane (`rare_kingsbane`) | The Ancient Bear | 124 to 150 | Any | Dark bear, 150%. Charges, slams, roars across the Chase, rages | Kingsbane's Pelt (gravensteel cuirass 120: beasts and bosses deal 10% less damage), Kingsbane Torc (torc 130: +15% crit chance on bosses) |

**Adding one.** Define a boss NPC as usual (any `SpawnName`; animals go in `sh_npcs_rare.lua`) and give it `NPC.Rare = {Min = 40, Max = 60, When = 0, Hint = "Something is moving to the %s.", Sound = "..."}`. `When` is 0 for any time, 1 for night only and 2 for day only. `%s` becomes a compass direction. Optional: `Weight` (default 1) and `Cooldown` in seconds (default 2700). Give it `EliteLoot = {Rolls = 2, Rarity = {uncommon = 20, rare = 50, epic = 30}, Epic = {...}}` with unique items whose level falls inside its band. `RenderAlpha` makes it see-through, like the Huntsman. Distances, timers and the level slack are in `GM.RareTuning` (`sh_rare_creatures.lua`).

**Dev commands** (admin or server console):
- `UD_Dev_SummonRare [id] [level]` spawns a rare about 550 units in front of you. With no id it picks one that fits your level. Summoned rares skip the 10-minute and time-of-day despawns.
- `UD_Dev_SummonRare list` prints every rare with its band, time and cooldown, plus the reason the last attempt failed.
- `UD_Dev_SummonRare clear` removes the rare and resets every cooldown.
- `UD_Dev_StartEvent rare_creature` runs the real thing: a spot 1800 to 4000 units away and the hint.
- `UD_Dev_Events` shows when the scheduler tries next.

### Melee AI

Hostile humans and skeletons are `npc_citizen`, whose own AI hangs back, strafes and runs from danger. `sh_npc_melee_ai.lua` takes over while they have an enemy: four times a second it makes them run straight at their target, and swing once they are within `GM.MeleeAI.Reach` units. The leash (`DistanceRetreat`) still sends them home when they are pulled too far. Hostile NPCs attack players of any level; the old Underdone rule that left players above an NPC's level alone is gone.

**Aggro.** Hostile NPCs that aren't fighting anything attack the nearest player within 200 units (`AggroRangeSqr` in `sv_ai.lua`), and an NPC hit by a player turns on them. Both used to do nothing because of a broken check, so NPCs only noticed you when the engine's own sight check did. Cinematic actors and NPCs walking home are left alone.

**Stuck melee NPCs.** A melee NPC that is chasing a player out of its reach and hasn't moved 48 units in 6 seconds (`StuckTime` and `StuckMove` in `GM.MeleeAI`), for example because you stand on a rock or a table it can't climb, gives up and walks home like a leashed NPC: it heals and can't be hurt on the way.

**The leash.** An NPC the leash sends home heals to full and forgets who hit it once it is back (within a tenth of its leash, at least 80 units). While it walks home, hits from players show **Evade!** and do no damage, so it can't be pulled out and worn down. Boss abilities that move an NPC (blink and lunge) never take it past 90% of its leash. A few leashes were too short to fight in and were raised: the Gallowsmaster 800, Lord Corvin 750, the Necromancer 700 and the night monsters 750. Area attacks (slam, drain and lunge) only hit players within 96 units of the NPC's height who it can see, so they no longer reach through floors and walls.

**NPCs fighting NPCs.** A hit from one NPC on another deals the attacker's level damage, the same as it would deal a player, times the level-difference factor (3% per level, between 25% and 150%). A boss (`NPC.Boss`) takes only a quarter of it (`BossNPCDamageTaken` in `GM.Combat`), so the night monsters and the world bosses win their fights. Reach is measured to the edge of the target, so fighters can reach big creatures such as bears and The Night Beast. Same-race NPCs never hurt each other, and boss abilities that hit cinematic actors keep their own damage.

**Archers.** An NPC with `NPC.Ranged` shoots arrows instead. On the ground it closes to bow range, stops, draws for a moment (a wooden creak) and shoots; if you get within `MinRange` it fights in melee. With `Hold = true` it plants its feet where it lands and only turns and shoots, for walls and rooftops. Each arrow is drawn flying (it sticks in walls and the ground for a few seconds) and is aimed where you were heading, so moving sideways can dodge it. A hit counts as a normal hit from that NPC, so its level and `DamagePerLevel` set the damage. Archers shoot at NPC foes too (a rival faction, an animal, a cinematic actor), and those hits follow the NPC-vs-NPC rules above. Arrows can be dodged or blocked with a shield, but not parried. Settings, all optional, with defaults in `GM.RangedAI` (`sh_npc_melee_ai.lua`): `Range` (1400), `MinRange` (160), `Interval` (2.4 seconds), `Windup` (0.7), `Speed` (1900 units a second), `Lead` (0.5), `Spread` (14 units per 1000), `Hold`. The Morvaine Archer (`morvaine_archer`), Morvaine Wall Archer (`morvaine_wallarcher`, `Hold`), Gallows Crossbowman (`bandit_crossbowman`) and King's Arbalester (`hand_arbalester`) use it.

### Animals

Animals are their own kind of NPC, built for four-legged models: `npc_ud_animal` (`entities/entities/npc_ud_animal/`), a NextBot that walks with its own movement code, so it doesn't need a navmesh (it uses one when the map has it). Wolves, boars, deer and bears all run on it; you only pick a model and fill in a few numbers. They spawn from the map editor like any NPC. Kills, experience, loot, quest kills, health bars, name plates, the leash, block, parry and dodge, and the boss abilities in the next section all work as they do for other enemies. The damage they deal comes from their level and `DamagePerLevel`, like everyone else. NPCs with the Medieval NPC Melee Weapons (axes and swords) can hurt them too: that addon's swing only hurts players and HL2 NPCs, and it measures reach to the target's centre, so `sv_ai.lua` wraps those weapons to measure to an animal's edge and land the blow, which lets soldiers fight a bear.

The animals are in `sh_npcs_animals.lua`. The wolves, the stag and the rats use the models and sounds from [VJ] Bloodstone SNPCs, the bears the bear from [VJ] Animals SNPCs, and Blackfang the Skyrim werewolf (see Workshop content).

| Animal | Model | Temperament | On the map |
| --- | --- | --- | --- |
| Red Stag (`animal_stag`) | Bloodstone deer | skittish | Hart's Meadow, 5 and 7 |
| Grey Wolf (`animal_wolf`) | Bloodstone wolf, 15% bigger | predator, pack `wolves` | The Grey Run, 31 to 33 |
| Dire Wolf (`animal_direwolf`), "Leader of the Pack" | Bloodstone silver wolf | predator, pack `wolves`, lunges | The Grey Run, 35 |
| White Wolf (`animal_whitewolf`) | Bloodstone white wolf | predator, pack `whitewolves` | Whitefang Wood, 63 to 68 |
| Plague Rat (`animal_rat`) | Bloodstone rat | predator, pack `rats` | Necromancer's Graveyard, 114 |
| Giant Rat (`animal_giantrat`) | Bloodstone eye rat | predator, pack `rats` | Necromancer's Graveyard, 118 |
| Brown Bear (`animal_bear`) | VJ bear, brown skin, 90% size | territorial, slams and rages | Bruin's Gully, 37 to 42 |
| Old Grimhide (`animal_cavebear`), "The Cave Bear" | VJ bear, dark cave skin, 115% size | territorial boss: charges, slams and rages | Bruin's Gully, 44 |
| Dread Wolf (`animal_dreadwolf`) | Bloodstone silver wolf | predator, pack `dreadwolves`, never flees | The Northmoor, 90 to 97; The King's Chase, 136 and 144 |
| Shadow Lynx (`animal_lynx`) | VJ lynx | predator, alone, short sight range, pounces (`lunge`) | The Northmoor, 94 and 96; The King's Chase, 139 |
| Great Bear (`animal_greatbear`) | VJ bear, brown skin, 105% size | territorial, slams and rages | The Northmoor, 95 and 99 |
| Elder Bear (`animal_elderbear`) | VJ bear, dark cave skin, 110% size | territorial, charges, slams and rages | The King's Chase, 141 and 145 |
| Snowmaw (`animal_palebear`), "The Pale Bear" | VJ bear, 125% size, with the gamemode's `gravenmark/animals/snow_bear` material (the cave fur, lightened, because the addon's snow skin has no texture) | territorial boss: charges, slams, bellows (beasts within 1200 units hit 30% harder for 10 seconds) and rages | The Northmoor, 102 |
| Ashmane (`animal_wolfking`), "The Wolf-King" | Bloodstone white wolf, 160% size | predator boss: springs, howls (like Snowmaw's bellow), calls three Dread Wolves at half health and rages | The King's Chase, 148 |
| Blackfang (`roamer_werewolf`) | Skyrim werewolf | predator, night monster | Any night-monster route (see Night monsters) |
| Red Fox (`animal_fox`) | Bloodstone wolf, orange tint, 70% size | predator, pack `wildfox`, runs at 40% health | The wilds (see Wild packs between the POIs) |
| Timber Wolf (`animal_timberwolf`) | Bloodstone wolf, brown tint, 110% size | predator, pack `wildtimber` | The wilds |
| Gloam Wolf (`animal_gloamwolf`) | Bloodstone silver wolf, blue-grey tint | predator, pack `wildgloam` | The wilds, night only |
| Carrion Wolf (`animal_carrionwolf`) | Bloodstone white wolf, grey-green tint, 115% size | predator, pack `wildcarrion` | The wilds in the west |
| Black Bear (`animal_blackbear`) | VJ bear, dark tint, 80% size | territorial, slams | The wilds |
| Greyhorn Stag (`animal_greyhorn`) | Bloodstone deer, pale tint, 120% size | defensive, antler charge (`lunge`), runs at 30% health | The wilds |
| Wild Boar (`animal_boar`) | HL2 antlion placeholder | territorial | Not placed; it needs a real model first |

Most drop raw game meat and hides from the leather band of their level (Rough Hide up to level 19, Tanned Leather 20 to 39, and so on). Plague Rats drop nothing, and Giant Rats only hides. Two meat and a rye bread cook into Hunter's Stew (Cooking tier 4).

**How they behave.** Every animal has a `Temperament`:

| Temperament | What it does |
| --- | --- |
| `predator` | Attacks any player it can see within `AggroRange`. With `PackRange`, it calls the others of its pack within that distance to join in (same NPC name, or the same `Pack` tag). The wolves hunt in packs. |
| `territorial` | Inside `WarnRange` it stops, faces you, plays its alert animation and sound, and attacks after `WarnTime` seconds, or at once if you come inside `AggroRange`. Walk away and it calms down. The boar and the bear. |
| `defensive` | Ignores you until you hit it, then fights back. |
| `skittish` | Runs from any player within `FleeRange`, and from anyone who hits it, until it is `SafeRange` away or `FleeTime` runs out, then wanders back home. The stag. |

Any temperament can also run when its health drops below `FleeHealth` (a share, such as 0.2), once per fight; it comes back after `FleeTime` seconds, and uses no abilities while it runs. The wolves do this. Predators and territorial animals leave players alone who are more than `IgnoreLevelGap` (12) levels above them, but still fight back. An animal pulled further than its leash from its spawn point runs home and heals to full on the way back; a player who hits it again close to home pulls it back into the fight. In between fights it wanders within `WanderRadius` of its spawn every few seconds (`WanderDelay`), never into water.

**Defining one.** Every setting is optional; the defaults are in `GM.AnimalDefaults` in `sh_animals.lua`.

```lua
local NPC = Animal("animal_wolf", "Grey Wolf", "models/your/wolf.mdl", {
	Temperament = "predator",
	WalkSpeed = 75, RunSpeed = 300,
	AggroRange = 600, PackRange = 700,
	FleeHealth = 0.2, FleeTime = 4,
	WanderRadius = 450, Leash = 1600,
	Scale = 1,
	Sounds = {Idle = {...}, Alert = {...}, Attack = {...}, Pain = {...}, Death = {...}},
	Attack = {Range = 40, Interval = 1.3, HitTime = 0.45},
})
NPC = AddMultiplier(NPC, 16, 3)
NPC = AddHides(NPC, 45, 1)
NPC = AddDrop(NPC, "mat_gamemeat", 35, 1, 1)
Register.NPC(NPC)
```

| Setting | Default | Meaning |
| --- | --- | --- |
| `WalkSpeed` / `RunSpeed` / `FleeSpeed` | 70 / 250 / RunSpeed | Units a second when wandering, chasing and fleeing |
| `AggroRange`, `WarnRange`, `WarnTime` | 550, 850, 3 | See the temperaments |
| `FleeRange`, `SafeRange`, `FleeTime`, `FleeHealth` | 650, 1300, 6, 0 | See the temperaments |
| `PackRange`, `Pack` | 0, the NPC name | How far a call for help reaches, and who answers it |
| `WanderRadius`, `WanderDelay` | 350, `{5, 12}` | How far from its spawn it wanders, and the seconds between walks |
| `Leash` | 1400 | How far it chases from its spawn point (sets `DistanceRetreat`) |
| `Scale` | 1 | Model size; the collision box and reach follow it |
| `Skin` | the model's first | Which of the model's skins to use, or a list to pick one at random |
| `Material` | none | A material that replaces the whole model's look, such as `gravenmark/animals/snow_bear` |
| `Hull` | from the model | `{radius, height}` for the collision box, if the automatic one is wrong |
| `StepHeight`, `JumpHeight`, `Acceleration`, `TurnRate` | 22, 60, 900, 300 | Movement tuning |
| `Ragdoll` | true | Falls as a ragdoll on death when the model has one; otherwise it plays its death animation and is removed after `Corpse` seconds (6) |
| `Sounds` | none | Lists of sounds, one picked at random: `Idle` (every `IdleSoundDelay` seconds, `{8, 20}`, while calm), `Alert`, `Aggro`, `Attack`, `Pain`, `Flee`, `Death`. `SoundLevel` (75) and `SoundPitch` (`{min, max}`) are optional |
| `Attack.Range` | 40 | How close its nose gets before it bites, in units beyond its own half length. Keep it low: players' melee weapons reach about 70 units from the eye |
| `Attack.Interval` | 1.5 | Seconds between attacks at least |
| `Attack.HitTime` | 0.45 | When the hit lands, as a share of the attack animation (0.45 is a little before halfway). The target is hit only if it is still in front and in reach, so players can step back |
| `Attack.Damage` | 1 | Multiplies its normal hit |
| `Attack.Knockback` | 0 | Pushes the player back on a hit |
| `Attack.MaxSwing` | 1.6 | Longer attack animations are sped up to fit this many seconds |
| `Attack.HitSound`, `Attack.MissSound` | claw sounds | Played on a hit or a miss; a list here replaces the default list |
| `FlinchChance` | 0.3 | Chance to play the flinch animation when hurt (at most every 1.2 seconds) |
| `Anim` | automatic | See below |

`NPC.Abilities`, `NPC.Boss`, `NPC.Color` and `NPC.Mute` work as on other NPCs. The Dire Wolf and the boar have a `lunge` (they charge you), the bear a ground `slam` and `enrage`, and Old Grimhide all three. The bear model's three skins are all used: brown (`Skin = 0`), white snow (`1`, Snowmaw) and dark cave (`2`, Grimhide and the Elder Bears).

**Finding models.** On the Workshop, look for animal NPC or ragdoll packs whose models have their own animations (idle, walk, run and an attack at least). A ragdoll-only model has none and will slide around in its reference pose. Subscribe, restart, and then:

1. `UD_Dev_AnimalModel <model path>` prints every animation in the model to the console: its number, name, activity, length and ground speed, its size, whether it has a ragdoll, and which animation the game picked for each job.
2. `UD_Dev_AnimalTry <model path> [temperament] [level]` spawns a test animal with that model where you aim, so you can watch it walk, run and fight. `UD_Dev_SpawnNPC clear` removes it.
3. Put the model in the animal's `Model`. If the game picked the wrong animation for a job, name it in `Anim`, for example `Anim = {Idle = "idle_sniff", Run = "gallop", Attack = {"bite_01", "bite_02"}, Alert = "howl"}`. A name is an animation name from step 1; a number is an activity (`ACT_RUN`).

The jobs are `Idle`, `Walk`, `Run`, `Attack` (a list; it picks one at random each time), `Alert`, `Flinch` and `Death`. For each one the game first asks the model for the standard activity (`ACT_IDLE`, `ACT_WALK`, `ACT_RUN`, `ACT_MELEE_ATTACK1`, `ACT_IDLE_ANGRY`, `ACT_SMALL_FLINCH`, `ACT_DIESIMPLE`), and otherwise looks for names containing words such as idle, walk, run or gallop, bite or claw, howl or roar, pain, and death or die (`GM.AnimalAnimSlots`). A model with no walk uses its run and the other way round; with no attack or alert it uses its idle. The walk and run animations are sped up or slowed down to match how fast the animal moves, so their feet don't slide.

### Boss abilities

`sh_bosses.lua` gives NPCs abilities through `NPC.Abilities`, a list of entries, and `NPC.Boss = true` shows a health bar at the top of the screen to everyone within 1200 units. An entry with `Health` fires once when the NPC drops to that share of its health; one with `Interval` fires every so many seconds (randomised by 15%, first after `FirstDelay`, default 4) while it has an enemy and the ability can be used.

| Type | What it does | Settings |
| --- | --- | --- |
| `slam` | A red circle grows on the ground under the boss, then everyone inside is hit (the boss's normal hit times `Damage`) and knocked back. Step out of the circle. | `Radius`, `Range` (only used when the target is this close), `Windup`, `Damage`, `Sound` |
| `enrage` | Hits harder from then on, glows red and the health bar turns orange. | `Damage`, `Line`, `Sound` |
| `warcry` | Every NPC of its race nearby hits harder for a while and glows amber. Announced unless `Quiet = true`. | `Radius`, `Damage`, `Duration`, `Line`, `Quiet`, `Sound` |
| `guard` | Takes much less damage for a few seconds and glows blue. Wait it out. Announced to nearby players unless `Quiet = true`. | `Duration`, `Reduction`, `Line`, `Quiet` |
| `blink` | Vanishes in dust: away from a target that gets too close, or with `Behind = true` to just behind the target. | `Range`, `Behind`, `Sound` |
| `parry` | Stops, faces its target (who must be within `Range`) and holds its weapon up, glowing silver. Melee hits from players in that window do no damage and show "Parried!", and the NPC ripostes (its normal hit times `Riposte`, at most once every 0.8 seconds; it is an ability hit, so it can't be blocked, parried or dodged). Ranged hits and skill abilities get through. Announced unless `Quiet = true`. | `Range` (260), `Duration` (2), `Riposte` (1.3), `Line`, `Quiet`, `Sound` |
| `lunge` | When its target is between `MinRange` and `Range` away and in sight, a silver circle appears under the target. After `Windup` the NPC dashes to the edge of the circle, stopping at walls, and everyone still inside is hit (its normal hit times `Damage`). Step out of the circle, or stay close so it never starts. Announced unless `Quiet = true`. | `Range` (600), `MinRange` (180), `Radius` (120), `Windup` (0.9), `Damage` (1.5), `Line`, `Quiet`, `Sound` |
| `drain` | The boss stops and chants while a green circle grows under its target, who must be within `Range` and in sight. Everyone still inside when it fills is hit (the boss's normal hit times `Damage`), and the boss heals `Heal` of its health for each player caught. Step out of the circle. | `Range` (900), `Radius` (160), `Windup` (1.4), `Damage` (1.4), `Heal`, `Line`, `Sound`, `HitSound` |
| `summon` | Calls NPCs. By default they rise from the ground and crumble when the boss dies; `Rise = false` and `Bound = false` make them walk in and stay, for soldiers. They give a quarter of the experience and no loot. | `NPC` (list), `Count`, `Max`, `LevelOffset`, `Line`, `Sound` |

`NPC.Surrender = {Health = 0.06, Line = "..."}` makes an NPC yield instead of dying. When a player's hit would take it to that share of its health or below, it stops fighting, lowers its weapon and announces `Line`. That hit counts as the kill: experience, loot, quest kills and achievements all happen as normal. After `Linger` seconds (5) the NPC, and anything it summoned, leaves in a puff of dust and respawns as usual. It takes no damage once it has yielded. Corvin Valcrest uses it.

`Line` is announced to players near the boss. The bosses so far:

| Boss | Abilities |
| --- | --- |
| Black Jory (18) | Rages at 40% |
| Red Hal (20) | War cry every 22 seconds, rages at 35% |
| Sergeant Odo Brask (25) | Locks his shield every 16 seconds (70% less damage for 3 seconds), rages at 35% |
| Gib Rook, the Hangman (29) | Slam every 14 seconds, rages at 35% |
| Sir Gaspard Thorne (61) | Slam, war cry at 60%, rages at 30% |
| Lord-Marshal Vane (70) | Raises his guard every 16 seconds, slam, rings a bell for two soldiers or knights at 50%, rages at 25% |
| Barrow Lord (60) | Slam, rages at 35% |
| Jasper Crane, the Gallowsmaster (87) | Slam every 12 seconds, steps behind you every 17, whistles up two cutthroats at 60%, rages at 30% |
| Hrothmund the Hill-King (109) | Wide slam every 11 seconds, raises his guard every 18 (75% less damage for 4 seconds), calls two wights up from the earth at 50%, rages at 25% |
| Ser Roderick Quaile, the Hand of the King (132) | Parries every 11 seconds (2 seconds, riposte for 1.6 times a normal hit), slam every 13, calls two enforcers at 60%, rages at 25% |
| Gerold Voss, Castellan of Gravenmark Keep (144) | Locks his guard every 15 seconds (75% less damage for 4 seconds), slam every 12, blows the wall horn for two Gravenguard at 50%, rages at 25% |
| Corvin Valcrest, the Prince Who Never Lost (150) | Parries every 10 seconds (2 seconds, riposte for 1.8 times a normal hit), lunges when you back away, steps behind you every 16, calls two Bladesworn at 60%, rages at 30%, and yields at 6% health (`Surrender`) |
| The Necromancer (125) | Raises skeletons every 12 seconds, blinks away when you close in, drains life from under you every 14 seconds (healing 3% for each player caught), tears open the graves for three more at 50%, rages at 20% |
| The Gravewight, The Pale Knight, The Night Beast | See Night monsters |

### Medieval weapons

`sh_items_medieval.lua` holds nine weapon classes: seven melee (three of them two-handed) and two ranged. Each class has its own ladder with a new weapon every 10 levels up to level 150. The ladders are staggered, so something new turns up every few levels, and any class can be used at any level.

| Class | Ladder levels | Speed | Trait |
| --- | --- | --- | --- |
| Sword | 1, 10, 20 ... 150 | 1.7, fast | Quickest swings |
| Axe | 5, 15, 25 ... 145 | 1.4 | +10% critical chance (`Item.CritBonus`) |
| Spear | 8, 18, 28 ... 148 | 1.2 | Reaches 95 units instead of 70 (`Item.Range`). One-handed, so it works with a shield |
| Hammer and mace | 3, 13, 23 ... 143 | 0.9, slow | Hits about 1.8 times harder per swing |
| Greatsword | 4, 14, 24 ... 144 | 1.2 | Two-handed, no shield (see Two-handed weapons). 25% more damage per second, and it can parry |
| Greataxe | 7, 17, 27 ... 147 | 1.0, slow | Two-handed. 25% more damage per second and +15% critical chance, but no parry |
| Halberd | 9, 19, 29 ... 149 | 0.95, slow | Two-handed. 20% more damage per second, reaches 115 units, and it can parry |
| Bow | 6, 16, 26 ... 146 | 1 shot a second (0.5 s draw, 0.5 s nock) | Ranged, uses arrows. 85% of melee damage per second |
| Crossbow | 12, 22, 32 ... 142 | 1 shot every 2 seconds (1.5 s reload) | Ranged and very accurate, uses bolts. Big single hits, 90% of melee damage per second |

Damage comes from `GM:GetWeaponTierPower(class, level)` in `gamemode/core/sharedfiles/sh_combat.lua`. It reads the `8 + 0.55 x level` curve half a gap ahead of the weapon's level (5 levels), so a weapon is a little strong when you get it and a little weak when the next one arrives. The class traits are paid for in swing speed, so damage per second stays within about 10% across classes, counting crits for axes. Hammers get 5% more because every swing slows you for `1 / speed` seconds, and the two-handed classes 20 to 25% more to make up for the shield they cost. Class numbers are in `GM.WeaponClasses`.

| Class | Ladder |
| --- | --- |
| Sword | Rusty Sword, Arming Sword, Short Sword, Iron Longsword, Knight's Longsword, Steel Longsword, Silvered Sword, Silver Longsword, Glass Longsword, Moonglass Longsword, Ebony Longsword, Ashen Ebony Longsword, Gravensteel Longsword, Gravensteel Bastard Sword, Dreadforged Longsword, Dreadforged Oathblade |
| Axe | Hand Axe, War Axe, then a Hatchet and a Bearded Axe in each of Iron, Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged War Axe |
| Spear | Spear, Boar Spear, then a Spear and a Partisan in each of Iron, Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged Spear |
| Hammer and mace | Smithing Hammer, War Hammer, then a Mace and a Maul in each of Iron, Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged Maul |
| Greatsword | Rusty Greatsword, Greatsword, then a Greatsword and a Claymore in each of Iron, Steel and Silver, then Glass, Moonglass, Ebony and Ashen Ebony Greatswords, a Gravensteel Greatsword and Gravensteel Zweihander, then Dreadforged Greatsword |
| Greataxe | Woodsman's Felling Axe, Greataxe, then a Greataxe and a Broadaxe in each of Iron, Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged Greataxe |
| Halberd | Billhook, Halberd, then a Halberd and a Glaive in each of Iron, Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged Halberd |
| Bow | Hunting Bow, Horn Short Bow, Yew Longbow, then two bows in each of Iron/Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged Longbow |
| Crossbow | Light Crossbow, then a Crossbow and an Arbalest in each of Iron, Steel, Silver, Glass, Ebony and Gravensteel, then Dreadforged Arbalest |

**Bows and crossbows.** They use the Bremergard bow and crossbow models. Damage per tier comes from the full shot cycle, draw plus reload (`GM:GetWeaponCycleRate`), so a slow crossbow hits much harder per bolt. Both are two-handed, so no shield. Ammo is `item_arrows` (20 arrows) and `item_bolts` (15 bolts): use a bundle from your inventory to fill your quiver. The General Store and the Bowyer and Fletcher (`shop_ranged`) sell both, and the bowyer sells bows and crossbows up to level 20. Any forge or brazier also makes them from Scrap Iron with Blacksmithing: one bar makes three bundles of arrows or two of bolts (`sh_recipes_smelting.lua`), so spare bog iron is never wasted. Bows are crafted by Leatherworking at a leatherworking bench, crossbows by Blacksmithing with leather.

**Removed Underdone items.** The old sci-fi gear is gone: all guns and gun ammo, the cyborg, Overseer and Combine armor, the jetpack, gas mask, headcrab hat, scanner goggles, meta-carbon and composite shields, the EMP tool, power hammer, circular saw, car exhaust and anti-virus. Their two quests (Arsenal Upgrade and An offer you can't refuse) and the two sets went with them. A saved character that still holds one of these items is paid its old sell price in denars when it loads (`GM.RemovedItemValues` in `sh_items_removed.lua`). New characters start with a Rusty Sword, a Hunting Bow and 40 arrows. The Health Kit is gone as well: quests that gave it now give Herbal Draughts (Varne's rations quest gives Trail Rations), and a saved kit is paid 12 denars.

Only a few weapon shapes exist (Bremergard sword, axe, spear and hammer, the five NPC Melee Weapons models, and the six Morrowind longswords), so every tier is built from one of them and then given its own fittings out of props (see Crafted looks below). Swap in a better model or adjust positions with the armor builder (below). The NPC Melee Weapons models use the hand positions from that addon. Item ids did not change, so old saves still load, but levels moved: the Iron Longsword went from 10 to 30, the Steel Longsword from 25 to 50 and the Glass Longsword from 70 to 80.

### Two-handed weapons

Greatswords, greataxes and halberds take both hands (`HoldType = "melee2"` and `TwoHanded = true` in `GM.WeaponClasses`, copied to each item as `Item.TwoHanded`). Equipping one takes your shield off, and putting a shield on takes the two-handed weapon off, the same as with a bow: `ShouldClear` in `sh_slots.lua` only keeps the off hand while the main weapon has `HoldType = "melee"`. To pay for the lost shield they deal 20 to 25% more damage per second than the one-handed classes. Per swing they land about as hard as a hammer (greatswords a little less, halberds a little more).

| Class | Ladder levels | Speed (`FireRate`) | Damage per second (`Output`) | Critical chance | Reach | Parry |
| --- | --- | --- | --- | --- | --- | --- |
| Greatsword | 4, 14, 24 ... 144 | 1.2 | 1.25 | Normal | 70 | Yes |
| Greataxe | 7, 17, 27 ... 147 | 1.0 | 1.25 | +15% (`CritBonus = 0.15`) | 70 | No |
| Halberd | 9, 19, 29 ... 149 | 0.95 | 1.2 | Normal | 115 (`Range = 115`) | Yes |

For comparison, a sword is speed 1.7 and output 1, an axe 1.4 and 1 with +10% critical chance, a spear 1.2 and 0.95 with a reach of 95, and a hammer 0.9 and 1.05. Damage per swing comes from `GM:GetWeaponTierPower` like every other class, so the greataxe's output already counts its extra crits.

- **Parry.** Greatswords and halberds can parry, like swords and spears (`GM.Avoidance.ParryClasses` in `sh_combat_skills.lua`). Greataxes can't, and get +15% critical chance instead (one-handed axes get 10%).
- **Reach.** A halberd reaches 115 units, against 95 for a spear and 70 for everything else.
- **Ladders.** 15 weapons each, one every 10 levels: greatswords from 4 to 144, greataxes from 7 to 147 and halberds from 9 to 149, so they fall between the one-handed ladders. Recipes, recipe scrolls, the Blacksmith's stock up to level 20, rarity variants and loot pick them up like any crafted weapon, and the level 4, 7 and 9 recipes are starter scrolls in the Book Store.
- **In the menus.** Tooltips say "Two-handed (no shield)", the crafting window shows a Two-handed label next to Long reach, and the gear comparison adds "Two-handed: takes off your shield" when the weapon you wear is one-handed and you have a shield on.
- **Hammers and mauls stay one-handed**, so they still work with a shield.
- **Looks.** Like the other crafted weapons, each one is built from composite parts in `sh_items_medieval_looks.lua` on a root model (a scaled-up sword or longsword for greatswords, a scaled-up axe for greataxes, the unscaled Bremergard spear for halberds), with a long wrapped grip and its tier's fittings. The parts were placed outside the game against the model meshes, and the second hand comes from the `melee2` animation, so the grip alignment may need tuning in game: wear one with `UD_Dev_Wear <item>`, open `UD_Dev_EditPaperDoll` on the primary weapon slot, move the parts, and copy the numbers from **Copy item Lua** into that item's entry in `sh_items_medieval_looks.lua`.
- **Icons.** They show placeholder icons (the cleaver for greatswords, the axe for greataxes, the pipe for halberds) until you run `UD_Dev_RenderIcons` and copy the files as described in Item icons.

**NPCs.** Five melee enemies carry one now, each the ladder weapon nearest their level, and none of them holds a shield:

| NPC | Level | Carries | Drop |
| --- | --- | --- | --- |
| Gib Rook, the Hangman (`bandit_hangman`) | 29 | Iron Greataxe (27), in place of the addon axe | 2% |
| Hallowgate Guard (`morvaine_royalguard`) | 52 at River Watch, 66 to 74 at Vane's Hold | Silver Halberd (69), in place of the spear | 2%, only from guards of level 64 and up (`MinLevel`), so not at River Watch |
| The Pale Knight (`roamer_paleknight`) | 65 | Silver Greatsword (64), in place of the silver longsword and guard shield | 2% |
| Gallows Headsman (`bandit_headsman`) | 83 to 85 | Glass Greataxe (87), in place of the addon axe | 1% |
| Valcrest Bladesworn (`keep_bladesworn`) | 137 to 147 | Gravensteel Zweihander (134), in place of the bastard sword | 1% |

They keep their other drops and their `NPC.Weapon` for the AI (Gib Rook and the headsmen still fight with the addon's `npc_medieval_axe`, which is now hidden). An NPC only draws the root part of a held item, at one uniform scale (`AttachHeldItem` in `sh_npc_bonemerge.lua`), so on NPCs these show as the plain longsword, axe or spear shape without the tier fittings, in the right hand of the normal NPC animations.

### Medieval armor

Slots open by item level. Chest and off hand are open from 1, boots from 5, the waist from 10, the helmet from 15 and shoulders from 20. `GM.SlotUnlockLevel` in `sh_combat.lua` holds the numbers, and `sh_items_zz_slotlevels.lua` raises any item in those slots to its unlock level, including leftover Underdone items. Rings and necklaces are in Jewelry below.

`sh_items_armor_medieval.lua` builds armor out of base-game shapes, textured with the Bremergard pack's leather, iron, steel and wood, and fitted to the default player body. A set arrives every 20 levels. Each set is four pieces (helmet, chest, shoulders, belt) with a set bonus; shields are a separate ladder at the same levels and are not part of a set, so ranged builds are not penalised.

| Level | Set | Helmet, chest, shoulders, belt | Shield |
| --- | --- | --- | --- |
| 1 to 15 | Recruit's Kit | Padded Coif (15), Padded Gambeson (1), Quilted Belt (10), no shoulders yet | Buckler (1) |
| 20 | Garrison Plate | Great Helm, Iron Breastplate, Iron Pauldrons, Sword Belt | Round Shield |
| 40 | Warden's Plate | Kettle Hat, Steel Cuirass, Steel Pauldrons, Steel-Studded Belt | Guard Shield |
| 60 | Silverguard Plate | Silver Great Helm, Cuirass, Pauldrons, Studded Belt | Silvered Guard Shield |
| 80 | Glasswright Plate | Glass Kettle Helm, Cuirass, Pauldrons, Studded Belt | Glass Round Shield |
| 100 | Ebon Bulwark | Ebony Great Helm, Cuirass, Pauldrons, Studded Belt | Ebony Guard Shield |
| 120 | Gravenwarden Plate | Gravensteel Helm, Cuirass, Pauldrons, Belt | Gravensteel Round Shield |
| 140 | Dreadforged Regalia | Dreadforged Great Helm, Cuirass, Pauldrons, Belt | Dreadforged Guard Shield |

Boots are their own ladder and not part of any set: Leather Boots (5), Iron-Shod Boots (20), then Steel, Silver, Glass, Ebony, Gravensteel and Dreadforged Sabatons at 40, 60, 80, 100, 120 and 140.

How the numbers are set, all in `sh_combat.lua`:

- Armor per piece is `GM:GetArmorTierValue(slot, level)`. It takes the combat armor curve (`10 + 3 x level`) 6 levels ahead of the piece's level and splits it by slot share (chest 1.5, shield 1.2, helmet, shoulders and belt 1 each, boots 0.3) across only the slots open at that level. A full set therefore always matches the curve, and the early pieces are not under-armored because later slots are not open yet. The gap between sets means you take a little less damage than the curve right after a new set and a little more just before the next one.
- Price is `16 x level^1.5` for weapons (`GM:GetGearPrice`). Armor uses 0.6 times its slot share of that (`GM:GetArmorPrice`).
- Piece buffs: helmets give max health equal to half the level; shoulders and belts give strength equal to level / 60 from level 30. Boots are mostly for speed: they add `6 + level / 4` move speed (`stat_movespeed`, a hidden stat added straight to walk and run speed, base 270; `GM.Combat.BootSpeedBase` and `BootSpeedPerLevel`) and agility equal to level / 60 from level 30. The set bonus is max health equal to the level and strength equal to level / 40 (at least 1).

The sets reuse the same prop-built shapes (three helmet shapes, the gambeson and breastplate, one pair of pauldrons, the sword belt and quilted belt, and the buckler, round and guard shields) with the metal parts re-textured and tinted per tier, and each tier from 40 up adds its own fittings on top (see Crafted looks). Fit and tweak any of them with the armor builder.

Both chest shapes follow the player model's torso, measured on the citizen player models at the `chest` attachment.

- **Gambeson:** quilted cloth (`models/props_c17/furnituremattress002a`, a diamond-quilted cloth) in three bands: chest, waist (follows `Bip01_Spine1`) and hips (follows `Bip01_Pelvis`, under the belt). The waist band sits 0.25 units outside the bands above and below it, so they never touch at rest. When the body twists, any overlap shows cloth against cloth. The leather bindings it had on the seams were removed, because they broke up into brown blotches when the chest band pushed through them. A skirt and hem hang from the hips. There is a leather shoulder yoke, standing collar, front placket and four toggles.
- **Gambeson sleeves:** a quilted tube on each upper arm (follows `Bip01_R_UpperArm` / `Bip01_L_UpperArm`) and forearm (`Bip01_R_Forearm` / `Bip01_L_Forearm`). A quilted ball at the elbow hides the joint when the arm bends, there is a leather cuff at the wrist, and a leather cap on the shoulder joint hides the top of the sleeve however the arm turns. The sleeves follow the arm's centre line, which sits about 1 unit below and in front of the arm bones. In every pose tested, less than 0.2% of the arms show.
- **Breastplate:** front and back plates down to the waist, a ridge down the middle, a shoulder yoke and a gorget, then two steel lames (following `Bip01_Spine1` and `Bip01_Spine`) and a mail band and two skirt plates (faulds) on the hips. Each lame tucks under the plate above it.
- **Mail sleeves:** the breastplate, and so every tier cuirass, has full mail sleeves with a leather cuff at the wrist. They use the gambeson sleeves' fit, converted to the breastplate's root part, so they follow the arms the same way. The mail is `gravenmark/armor/mail` (`content/materials/gravenmark/armor/mail.vmt`), The Mercenaries' chainmail texture scaled up with `$basetexturetransform` so the rings read at third-person distance on the PHX tubes. Plate tiers tint the mail too (`Skins[...].Mail` in `sh_items_armor_medieval.lua`): bright on silver, dark on ebony, violet on Gravensteel, red-black on Dreadforged.
- **Fit at the waist:** both are cinched inside the belt band at the waist (about 7 x 9 units across) and flare out just below it, so belts stay visible on top. The parts on the hips follow the same bone as the belt, so the belt stays seated when you swing.
- **Bending:** the bands overlap by about 2 units so no gap opens as the body bends. Measured on the posed player model, the old one-piece shapes let 25 to 44% of the torso through in the melee stance and swing. The banded ones let through under 1%, mostly where the thighs push the skirt hem.
- **Tier fittings:** each fitting follows the band it sits on. The look generator picks the nearest base part and copies its `Bone`.

The coif and the quilted belt use the same quilted cloth so the Recruit's Kit matches.

The quilted texture has a plain edge strip. Tubes never show it. Domes and spheres repeat it four times around as smooth bands. On the small coif crown those bands read as the seams of a four-panel cap, but on the big shoulder yoke they looked wrong, so the yoke is leather.

### Crafted looks

Every crafted weapon, and every armor piece from the Warden's tier up, has a look of its own. The looks live in `sh_items_medieval_looks.lua`, which loads after `sh_items_medieval.lua` and `sh_items_armor_medieval.lua` and before `sh_items_zy_rarity.lua`, so the rarity variants ("of the Bear" and so on) get the same looks as their base item.

- **Weapons.** `Looks` replaces each weapon's `Model`. Each weapon keeps its base shape and gets a kit for its metal, plus extras for its variant: rag wraps on the Rusty Sword, a crossbar on the Boar Spear, wings on partisans, flanges on maces, plates on mauls, horn tips on the short bow, curled tips on recurves, and winch gears on arbalests.
- **Armor.** `Extras` adds parts to the end of the shapes in `sh_items_armor_medieval.lua`, so changes to a shape there still carry through. The Recruit's Kit, Garrison Plate, Leather and Iron-Shod Boots, the Buckler and the Round Shield stay plain, as the base look of their shapes.
- **Kits by metal.**

  | Metal | Kit |
  | --- | --- |
  | Iron | Rivets and side lugs |
  | Steel | Spikes, langets and rows of rivets |
  | Silver | Gear rosettes and blue gems |
  | Glass | Crystal shards |
  | Moonglass | Glowing orbs |
  | Ebony | Black spikes |
  | Ashen | Bone ribs and a skull pommel |
  | Gravensteel | Battlement blocks, matching the wall, and violet gems |
  | Dreadforged | Red claws, skulls and ember gems |
  | Oathblade | A gold crown of spikes |

- **Effects.** Glass, moonglass, ashen, gravensteel and dreadforged weapons and the Oathblade carry a faint effect from the Item effects system. On armor, only the glass, gravensteel and dreadforged helmets and shields do, so a full set does not turn into a light show.
- **Old models kept.** The old model is kept in `Item.PlainModel`. The Rebellion legendaries copy that one, so they still look different from the crafted swords they are built on. Gravecaller tints the whole decorated Gravensteel Spear green.
- **Morrowind longswords.** They used to bonemerge to the hand. They now attach at the hand like the other weapons, with the same position for all six, so their fittings also show on icons and dropped weapons.
- **Hammers.** They now have a wrapped grip extension, with the pommel below the fist.
- **NPCs.** An NPC holding a weapon with a `Vector` scale (the archers' yew longbow and steel warbow) now holds it at the right size (`sh_npc_bonemerge.lua`).

The part positions were worked out outside the game against the real model meshes. If something sits wrong, wear the item with `UD_Dev_Wear <item>`, move the part in `UD_Dev_EditPaperDoll`, and copy the numbers into that item's entry in `sh_items_medieval_looks.lua`. Old icons show the old looks: run `UD_Dev_RenderIcons weapon_ force` and `UD_Dev_RenderIcons armor_ force`, then copy the files as described in Item icons.

### Jewelry

`sh_items_jewelry.lua`. Rings fit either ring slot and are only obtained by crafting at first. Necklaces are crafted and sold. Every crafted piece gets its recipe and its Jeweller's Sketch automatically.

| Item | Levels | Effect |
| --- | --- | --- |
| Band of Might | 15, 35, 55 ... 135 | Strength, level / 45 (at least 1) |
| Band of Finesse | same | Dexterity, level / 45 (at least 1) |
| Band of Vigor | same | Max health, 0.35 x level |
| Band of Fortune | same | Luck, level / 8 |
| Band of Grace | same | Agility, level / 60 (at least 1) |
| Pendant | 30, 50, 70 ... 150 | Max health, 0.7 x level |
| Talisman | same | Luck, level / 6 |
| Torc | same | Strength, level / 30 |
| Locket | same | Dexterity, level / 30 |
| Medallion | same | Agility, level / 40 |

Rings are not sold in shops. Twelve pieces of jewelry come from quests (`Item.QuestReward = true`), a ring or an amulet roughly every 10 levels from 36 to 145:

| Item | Level | Stats | Quest (giver) |
| --- | --- | --- | --- |
| Edda's Rowan Charm (amulet) | 36 | 32 health, 6 luck | The Restless Field (Edda) |
| Dunmarrow Oathring | 45 | 2 strength, 30 health | The Swollen Dead (Edda) |
| Harrow Cellar Key (amulet) | 52 | 40 health, 2 strength | The Harrow Cellar (Edda) |
| Kaelmoor Smuggler's Signet | 65 | 14 luck, 2 strength | Maren's Manifests (Halvard, from Maren) |
| Threefold Knot (amulet) | 74 | 3 strength, 58 health | The First Sitting (turned in to Halvard) |
| Council Seal Ring | 83 | 55 health, 10 luck | Three Seats (Aldric) |
| Grave-Silver Locket (amulet) | 95 | 18 luck, 70 health | Grave-Silver (Wystan) |
| Gravenmark Wardenband | 140 | 5 strength, 80 health | The Castellan (Aldric) |
| Edda's Mourning Jet (amulet) | 116 | 88 health, 4 strength | The Ledger of Names (Wystan) |
| Ashen Vow | 125 | 24 luck, 4 strength | Who Wakes the Barrows (Edda) |
| Theobald's Medallion (amulet) | 134 | 5 strength, 105 health | To the Wall (turned in to Aldric) |
| Valcrest Signet | 145 | 5 strength, 90 health | The Prince Who Never Lost (Aldric) |

The quest-giver lines mention each one as it is handed over. Theobald was the third brother, Ulric's and Ansgar's, who fell in the war; Ulric sends his medallion to the wall with you.

**Boss jewelry.** `sh_items_zy_trinkets.lua`. Six epic rings and amulets, each built on a crafted piece with its own level. Each one has an 8% drop chance from its boss (`AddDrop`), raised by Luck like any drop. They are separate from the bosses' trophy rolls, so the trophy weapons are as likely as before.

| Item | Level | Dropped by | Power |
| --- | --- | --- | --- |
| Toll-Taker's Ring (`unique_tolltakers_ring`) | 20 | Red Hal | Kills have a 20% chance to collect a toll: extra denars, more from stronger enemies |
| Marshal's Gorget (`unique_marshals_gorget`), amulet | 70 | Lord-Marshal Vane | +5% block chance with a shield; blocking a hit staggers the attacker for 1 second (0.5 on bosses) |
| Crane's Noose (`unique_cranes_noose`), amulet | 85 | Jasper Crane | Each kill staggers every other enemy within 250 units for 0.8 seconds (0.4 on bosses) |
| Hill-King's Torc (`unique_hill_kings_torc`), amulet | 110 | Hrothmund the Hill-King | Each kill grants Barrow Ward, 5% less damage taken for 8 seconds, up to 3 stacks |
| Writ of Seizure (`unique_writ_of_seizure`) | 130 | Ser Roderick Quaile | Enemies you kill drop their loot 25% more often |
| Wall-Warden's Ring (`unique_wallwardens_ring`) | 140 | Gerold Voss | Blocking or parrying a hit makes the next hit you take within 5 seconds deal 50% less damage |

**The One Ring** (`legendary_one_ring`, legendary, level 120, luck and agility) can only be fished up. At Fishing tier 15, each landed catch has a 0.1% chance to be the ring, more with Luck (the same multiplier as the Drowned Lord's Rod, up to double), and you can only find it while you don't already own one (inventory, bank or worn). The whole server is told when someone finds it. It can't be dropped, traded or sold. Its power: dodging a hit makes you vanish for 3 seconds, once every 20 seconds. Enemies within 2500 units that were fighting you forget you, and none pick you up again until it ends (`ply:SetNoTarget`, and the idle-aggro loop in `sv_ai.lua` now skips no-target players). Attacking ends it early. While it lasts you and your armor turn almost invisible to everyone, and your own screen goes grey. The settings are `GM.OneRing` in `sh_items_zy_trinkets.lua` and `OneRingItem`, `OneRingTier` and `OneRingChance` in `GM.Fishing`.

### Loot rarity

`sh_rarity.lua` and `sh_items_zy_rarity.lua`. Besides the crafted (common) gear there are three rarities, shown as a coloured frame around the icon and a line in the tooltip:

| Rarity | Frame | Base damage or armor | Stat bonus (share of expected stats at the item's level) | Sells for |
| --- | --- | --- | --- | --- |
| Uncommon | Green | x 1.05 | 8% | 40% of the crafted item |
| Rare | Blue | x 1.10 | 16%, or 8% plus a power | 60% |
| Epic | Purple | x 1.15 | 16%, or 8% plus a power | 80% |

Loot sells for less than the crafted item it is based on because elites drop it on every kill; at full price elites would be the best way to make denars.

Greens and blues are generated at load time: every crafted weapon and armor piece (not jewelry) gets one copy per fitting suffix in `GM.LootSuffixes`, named `<item>_<suffix>` (for example `weapon_melee_steel_longsword_bear`, "Steel Longsword of the Bear"). Melee weapons get strength suffixes, ranged weapons dexterity ones, and armor both plus health. Rare suffixes "of Embers" (hits can set the target alight) and "of the Leech" (kills heal) carry powers. Bonuses scale with the expected stats and health at the item's level, so a suffix is worth about the same at level 10 and level 150. Copies keep their base item's model, icon and equipment set (a variant counts as the set piece), and are never crafted or sold in shops.

Epics are hand-made uniques built on a crafted item with `GM:MakeUniqueItem(base, name, print name, info)` from `sh_items_zy_rarity.lua`. The first is Thorne's Oath, Sir Gaspard Thorne's sword (based on the Knight's Longsword, kills restore 5% health). An epic can bring its own `Model` and `Effects` in `info`; it then gets its own icon from the icon renderer instead of using its base item's. The boss trophies below are built this way.

Items with powers use the skill hooks: anything in an item's `Hooks` runs from `Player:CallSkillHook` while it is worn, at rank 1, and there is a new `on_hit` hook (`ply, rank, victim, damage`) called whenever a player damages an NPC.

An NPC with `NPC.EliteLoot` always drops exactly one of these on top of its normal drops:

```lua
NPC.EliteLoot = {
	Epic = {"unique_thornes_oath"},             -- epics this elite can drop; without any, an epic roll becomes rare
	Rarity = {uncommon = 70, rare = 25, epic = 5}, -- optional, these are the defaults
	LevelRange = 10,                             -- optional, greens and blues from (elite level - 10) to its level
	Slots = {"slot_primaryweapon"},              -- optional, only these slots
	Rolls = 1,                                   -- optional, more than one guaranteed drop
}
```

Sir Gaspard Thorne is the first elite. Rare and epic drops are announced in chat. All numbers are in `GM.Rarities` and `GM.RarityTuning` in `sh_rarity.lua`. Give yourself a variant with its name, for example `UD_Dev_GiveItem weapon_melee_longsword_warlord`; the item editor's give menu leaves the variants out.

### Trophy weapons

`sh_items_zy_trophies.lua`. Twelve epic boss trophies, each a crafted weapon dressed up with HL2 bone, gib and antlion props: skulls, ribs, a spine, shoulder blades, claws, fangs and a meathook. The bosses' `NPC.EliteLoot.Epic` lists name their trophies, so every elite roll has the usual 5% epic chance to drop one. The Necromancer, the Night Beast and Corvin Valcrest roll twice.

| Item | Built on | Level | Dropped by | Power |
| --- | --- | --- | --- | --- |
| Gravemaw (`unique_gravemaw`) | War Axe | 15 | Red Hal | +5% critical chance, and critical hits deal x2.5 instead of x2 |
| Ossuary Blade (`unique_ossuary_blade`) | Steel Longsword | 50 | Barrow Lord | Kills burst into bone shards that hit every enemy within 160 units for 40% weapon damage |
| Skullbreaker (`unique_skullbreaker`) | Steel Maul | 53 | Barrow Lord | Hits have a 12% chance to stagger for 1.5 seconds (0.75 on bosses) |
| Butcher's Hymn (`unique_butchers_hymn`) | Steel Bearded Axe | 55 | Sir Gaspard Thorne | Each kill: attack 5% faster for 8 seconds, up to 3 stacks |
| The Long Drop (`unique_long_drop`) | Silver Bearded Axe | 75 | Jasper Crane, the Gallowsmaster | Each kill springs the trap on the nearest enemy within 320 units, hitting it for 80% weapon damage |
| Hill-King's Maul (`unique_hill_kings_maul`) | Glass Maul | 93 | Hrothmund the Hill-King | +30% critical chance against enemies at 90% health or more |
| Barrow King's Blade (`unique_barrow_king`) | Gravensteel Longsword | 120 | The Necromancer | Blocking, parrying or dodging heals 2% and hits the attacker for 50% weapon damage |
| The King's Warrant (`unique_kings_warrant`) | Gravensteel Mace | 123 | Ser Roderick Quaile, the Hand of the King | Blocking, parrying or dodging a hit makes your next melee hit within 6 seconds a critical hit |
| Gravelight Bow (`unique_gravelight_bow`) | Gravensteel Recurve | 126 | The Necromancer | A ranged kill makes the next ranged hit within 8 seconds a critical hit |
| The Other Hand (`unique_the_other_hand`) | Dreadforged Longsword | 140 | Corvin Valcrest | Every third melee hit in a row on the same enemy is followed by a strike from the other hand for 70% weapon damage |
| Wyrmfang Partisan (`unique_wyrmfang`) | Dreadforged Spear | 148 | The Night Beast | Hits have a 15% chance to strike again for 60% weapon damage |
| Sawtooth (`unique_sawtooth`) | Dreadforged Oathblade | 150 | The Night Beast | Hits on enemies below 30% health are always critical hits |

Every power reacts to something (a kill, a hit, an avoided blow or a critical hit); none of them tick. Butcher's Hymn and Gravelight use two buffs defined in the same file, `buff_butchers_hymn` and `buff_gravelight`.

To try them, `UD_Dev_Wear <item>` gives you the item if you don't have it and equips it whatever your level (single player, or superadmin). `UD_Dev_RenderIcons unique_` renders their icons. The part positions were worked out outside the game, so if a skull or claw sits wrong, wear the weapon, open `UD_Dev_EditPaperDoll` on the primary weapon slot, move the part, and copy the new numbers from **Copy item Lua** into that part's line in the `Model` table.

### Legendaries: the Rebellion

`sh_items_zy_rebellion.lua` and `quests/sh_quest_rebellion.lua`. Legendary (orange) items are quest rewards only: they never drop, can't be sold, dropped or given away, and get their own icons from the icon renderer. Base damage or armor x 1.20, and a 20% stat budget split with their power. `GM:MakeLegendaryItem` in `sh_items_zy_rarity.lua` makes new ones.

Ulric's questline "The Rebellion" starts at level 100 after "The First Sitting". The first quest gives the sword; each later quest takes the current stage and crafting materials and gives the next, so the sword is awakened every 10 levels and changes its look each time:

| Level | Sword | Look | Also rewards |
| --- | --- | --- | --- |
| 100 | Start of the Rebellion | Plain iron longsword | |
| 110 | Voice of the Rebellion | Steel | |
| 120 | Banner of the Rebellion | Silver | Signet of the Trifecta |
| 130 | Fire of the Rebellion | Gravensteel | |
| 140 | Fury of the Rebellion | Blood-dark ebony | Ember of Dunmarrow |
| 150 | Rebellion | Crimson dreadforged | |

| Item | Power |
| --- | --- |
| The sword | Each kill grants a stack of Rally (+3% damage for 10 seconds), up to as many stacks as its stage. At stage six, kills at full Rally also restore 3% health |
| Signet of the Trifecta (ring, 120) | One more food effect at once, and food and Rested last 25% longer |
| Ember of Dunmarrow (amulet, 140) | 15% less damage taken while below half health |

Wearing all three gives the "Regalia of the Rebellion" set bonus. Every stage of the sword counts as the sword for the set (later stages have `BaseItem = "legendary_rebellion_1"`). The quest story text is a first draft.

### Legendaries: Giantslayer and Panduril

`sh_items_zy_zlegendary.lua`, `quests/sh_quest_northmoor.lua` and `quests/sh_quest_narpan.lua`. Two legendary two-handed greatswords, each the reward at the end of a questline. Like the Rebellion sword they can't be sold, dropped or given away. They keep everything from the greatsword class (two hands, `melee2`, parry), but their damage comes from their own level, not their base item's: `GM:GetWeaponTierPower("greatsword", level)` times the legendary 1.20. That makes Giantslayer 124 and Panduril 175, against 106 for the Ebony Greatsword (104) and 141 for the Dreadforged Greatsword (144). Both split the 20% legendary stat budget with their power.

| Item | Level | Built on | Stats | Power | How to get it |
| --- | --- | --- | --- | --- | --- |
| Giantslayer (`legendary_giantslayer`) | 100 | Ebony Greatsword | Strength 60%, max health 40% | Against bosses (`NPC.Boss`), night monsters and beasts (any animal): +15% critical hit chance, and critical hits deal x3 damage instead of x2 | Giantslayer (100), the end of Hakon Fell's hunts: kill Snowmaw |
| Panduril (`legendary_panduril`) | 145 | Dreadforged Greatsword | Strength 50%, luck 25%, max health 25% | Hits have a 20% chance to set the target alight for 3 seconds (12% of the hit every 0.35 seconds, about one extra hit in total; "of Embers" is a 10% chance at 15%). Kills have a 10% chance to give you a Barley Porridge: "Second breakfast." | The Skillet That Was Broken (145), from Old Bettany, handed in to Brannoc Hale |

Giantslayer's power uses the `crit_chance_mod` and `crit_damage_mod` hooks with the enemy that was hit, so the Character tab's critical chance (no enemy) leaves it out. Panduril's burn uses `on_hit` and skips ability hits; its porridge uses `on_kill` and only tells you when it fits in your pack. For now both use their base greatsword's look: the `Model` and `Effects` lines in each item's table are where their own looks go. Their icons are the greatsword cleaver and a pan until `UD_Dev_RenderIcons legendary_` renders them.

**Hakon Fell's hunts** (`quest_hakon`, "Huntsman of the Northmoor", in `sh_npcs_trifecta.lua`). Hakon stands at a hunter's camp at (12288, 11008) on the moor's south edge, just north-east of The Great Hideout. The Fells have hunted the Northmoor for six generations. Last winter his son Eirik took the family sword into Snowmaw's den and didn't come out.

| Quest | Level | Needs | Task | Reward |
| --- | --- | --- | --- | --- |
| Dread on the Moor | 92 | The Gallowsmaster (Aldric) | Kill 8 Dread Wolves | Crossbow, coin |
| Eyes in the Grass | 94 | Dread on the Moor | Kill 3 Shadow Lynxes | Bow, coin |
| The Great Bears | 97 | Eyes in the Grass | Kill 4 Great Bears | Greataxe, coin |
| Blackfang | 100 | The Great Bears | Kill Blackfang, who only walks some nights | Shoulders, coin |
| Giantslayer | 100 | The Great Bears | Kill Snowmaw, the Pale Bear | Giantslayer, coin |

Blackfang is a side branch: the finale needs only The Great Bears, so nobody waits on a night monster for the sword.

**The Skillet That Was Broken** (`quest_bettany_narpan`, 145). Twenty years ago Old Bettany broke Narpan, her grandmother's skillet, over the Night Beast's skull, and the three pieces went their own ways. Bring them to Brannoc Hale (`Quest.TurnInNPC = "shop_smith"`), who reforges them into Panduril. Each piece is a quest item that its holder always drops (`Chance = 100`), but only while you have the quest running:

| Piece | Dropped by |
| --- | --- |
| Narpan's Handle (`dm_narpan_handle`) | Hrothmund the Hill-King (`undead_gravelord`), the graveyard's south rows. He keeps it with his grave-goods |
| Narpan's Rim (`dm_narpan_rim`) | Gerold Voss, the Castellan (`keep_castellan`), Gravenmark Keep. He hung it in his gatehouse as a trophy |
| The Bottom of Narpan (`dm_narpan_bottom`) | The Night Beast (`roamer_nightbeast`), the night monster of route 3. It is still stuck in its hide |

### Gems and sockets

Gems (`sh_gems.lua`, `sh_items_gems.lua`) socket into gear for small extra stats. There are five kinds, ruby (Strength), emerald (Dexterity), sapphire (Max Health), topaz (Agility) and amethyst (Luck), in eight grades that follow the craft bands: Chipped (1), Rough (20), Flawed (40), Cut (60), Clear (80), Bright (100), Flawless (120) and Perfect (140). A gem gives `GM:GetAffixStat(stat, grade level, 0.05)`, a small share of what a piece of gear gives at that level.

Weapons have one socket, two if they are epic, legendary or unique. Helmets, chests, shoulders, belts, off hands and boots have one. Necklaces and rings have none.

- **Where gems come from:** every mined vein has a 4% chance (more with Luck) to give a gem of the ore's band. Elites drop one 25% of the time and bosses (`EliteLoot.Rolls` 2 or more) 50%, of the band of their level. Summoned NPCs drop none.
- **Socketing:** double-click a gem to set it into your worn weapon, or the first worn armor piece with a free socket. Or right-click it and pick any worn or carried item under "Socket into ...". The item's tooltip lists each socket, filled or empty.
- **Removing:** right-click a socketed item and choose "Remove gems". You get the gems and the plain item back, for half the gems' value in denars.
- **How it is stored:** a socketed item is its own item name, `<item>__gem_<kind>_<grade>`, with one part per gem, built on demand from that name on the server and client. Saving, trading, banks and shops treat it like any other item, and set bonuses still count it as the original piece.
- **Tuning:** `GM.Gems` holds the stat budget, drop chances, removal fee and which armor slots get a socket.
- **Testing:** `UD_Dev_GiveGems <grade>` gives one of each kind; `UD_Dev_GiveItem gem_ruby_3` gives one gem.

### Crafting

Three trades replace the old Underdone ones: **Blacksmithing**, **Leatherworking** and **Tailoring**. Trades level from tier 1 to 15 in the Character tab. A recipe needs the trade tier `ceil(item level / 10)`, so a level 30 sword needs tier 3 and a level 150 sword tier 15. Mining (below) is a fourth trade. You can hold 60 tiers in total, enough for all four trades at 15, and you pay one tier at a time with the arrow button once the bar is full. Crafting gives trade experience (`25 + 12 x tier`, scaled down when the recipe is easy for you), and a craft always succeeds when you meet the requirements.

| Item | Trades |
| --- | --- |
| Weapons, helmets, rings, necklaces | Blacksmithing |
| Shoulders, shields | Blacksmithing and Leatherworking |
| Chest pieces from level 20 | Blacksmithing and Tailoring |
| Belts from level 20 | Leatherworking |
| Gambeson, coif and quilted belt (the Recruit's Kit) | Tailoring |

**Stations.** Each trade crafts at its own station, within 200 units: Blacksmithing (and smelting) at a forge or anvil, Leatherworking at a leatherworking bench, and Tailoring at a tailoring table. Place them with the map editor's **World props** mode: the first three icons in the grid are the stations. On rp_bremergard_forest there are leatherworking benches in Levy Camp and Ulric's Camp, tailoring tables next to both, and cooking hearths in Ulric's Camp and on the lakeside south of Osgar's house. A world prop in the map file with `"Flush": true` drops onto the ground when the map loads, so a hand-written height can be a little off; saving the map in the editor stores the real height.

| Station | Built around | Decoration |
| --- | --- | --- |
| Forge (`station:forge`) | Stone fireplace | Coal brazier in the hearth, anvil with tongs and hammer, iron bars, quenching trough, log pile |
| Tailoring table (`station:tailoring`) | Work table | Cloth basket, open pattern scroll, three bolts of cloth, a dressed mannequin, a stool |
| Leatherworking bench (`station:leatherwork`) | Wooden bench | Hide on the bench, a mallet, a stretching frame with a hide, a tanning vat, a stool |

Only the main prop is solid; the decoration is drawn on every client around it. The stations are defined in `GM.StationBuilds` in `sh_stations.lua`, where each decoration part has a model, position and angle relative to the main prop, and an optional scale, material and tint. The Bremergard anvil and brazier still count as smithing stations on their own (`GM.CraftingStations` in `sh_recipes.lua`). Press E on a station to open the crafting window on its trade, or use **Library > Crafting ...** in the inventory, or `UD_OpenCraftMenu [smithing|leatherwork|tailoring]`.

**Recipes** are generated in `sh_recipes_gear.lua`, one per equipment item marked `Item.Crafted = true`. Every recipe is known from the start, and the window shows what you can make and what you are missing. A recipe can still use `Recipe.Hidden = true` to need a book (`GainRecipes` on a book item).

**Materials** (`sh_items_materials.lua`) come in eight bands of 20 levels, each with a metal, a leather and a cloth. An item uses the band of its level, so a level 30 item uses the iron band.

| Band | Levels | Metal | Leather | Cloth |
| --- | --- | --- | --- | --- |
| 1 | 1 to 19 | Scrap Iron | Rough Hide | Linen Bolt |
| 2 | 20 to 39 | Iron Ingot | Tanned Leather | Wool Bolt |
| 3 | 40 to 59 | Steel Ingot | Boiled Leather | Canvas Bolt |
| 4 | 60 to 79 | Silver Ingot | Waxed Leather | Silk Bolt |
| 5 | 80 to 99 | Glass Ingot | Stag Leather | Brocade Bolt |
| 6 | 100 to 119 | Ebony Ingot | Bearhide | Velvet Bolt |
| 7 | 120 to 139 | Gravensteel Ingot | Direwolf Hide | Gilded Brocade |
| 8 | 140 to 150 | Dreadforged Ingot | Wyrmhide | Royal Velvet |

**Where materials come from.** Metal comes from mining ore and smelting it (below). Every Morvaine and Gallows Company enemy drops the cloth of its own level band (4% chance, one at a time, `GM.Combat.ClothDropChance`) and, rarely, its leather (0.5%, one at a time, `GM.Combat.LeatherDropChance`), so what drops follows the level you spawn the enemy at. Brannoc Hale (`shop_smith`, shop `shop_craftsupplies`) sells bands 1 and 2 only (`GM.Combat.ShopMaterialMaxBand`), and the Dunmarrow Quartermaster sells band 1. The level 13 quest "Iron for the Levy" hands out a starter bundle and three starter recipes.

**Recipes.** Gear recipes have to be learned (`sh_items_zz_zrecipescrolls.lua`). Every craftable weapon, armor piece and piece of jewelry has a recipe scroll named after its trade: "Smith's Notes: Steel Longsword", "Tanner's Pattern: ...", "Tailor's Pattern: ...", "Bowyer's Notes: ..." for bows and crossbows, and "Jeweller's Sketch: ..." for rings and necklaces. Use a scroll to learn the recipe for good (it is kept in your library and saved). A scroll for a recipe you already know can be sold or given away. Every equipment set with two or more crafted pieces also has a folio, for example "Folio: Warden's Plate", that teaches the whole set at once. Smelting recipes are always known.

| Source | What |
| --- | --- |
| Any enemy | 1.5% chance per kill for a scroll (Luck raises it) |
| Elites | 12% per kill, and 40% of those are folios |
| Book Store (`shop_books`) and Brother Aldwin's Scribe's Satchel (`shop_scribe`) | Starter scrolls: every recipe of level 12 or below (Rusty Sword, Arming Sword, Rusty Greatsword, Hand Axe, Woodsman's Felling Axe, Spear, Billhook, Smithing Hammer, Hunting Bow, Light Crossbow, Padded Gambeson, Buckler, Quilted Belt) |
| "Bog Iron" (Varne, level 3) | Smithing Hammer, Hand Axe and Spear, with a Rough Hide for each |
| "Iron for the Levy" | Arming Sword, Hunting Bow and Padded Gambeson |

A dropped scroll is for an item between 15 levels below and 3 levels above the enemy, and it is one you don't know yet if there is one. Morvaine soldiers lean towards smithing notes, and Gallows Company bandits towards leather and tailoring patterns. The killer gets a chat line naming the scroll. All numbers are in `GM.RecipeDrops`. Brother Aldwin (`shop_scribe`, "Scribe of Dunmarrow") is a new camp NPC: place him with the map editor. Give yourself a scroll by name, for example `UD_Dev_GiveItem recipe_scroll_weapon_melee_steel_longsword` or `UD_Dev_GiveItem recipe_folio_set_recruit`.

**Shops.** The Blacksmith (`shop_melee`) and the Armor Store (`shop_armor`) sell weapons, armor and necklaces up to level 20 (`GM.Combat.ShopGearMaxLevel`) at 2.7 times the item's sell price, listed by level. Better gear is crafted or looted. The Quartermaster sells gear up to level 20.

**Fair crafting.** The material value of a recipe is at least half of the item's sell price (`GM.Combat.CraftValueShare`, rounded up), so crafting from bought materials costs roughly half of buying the item. It can never make money by buying materials, crafting and selling, even with the two price skills stacked (about 17% off). Recipe counts follow the item's price, so higher-level items in a band cost more materials than lower ones. Material prices are set from the band's top level (`GM.Combat.CraftUnitsAtBandTop`).

The old Underdone trades (Mechanical, Electrical, Chemical, Physics, Biotech, Culinary, Horticulture and Crafting) and their recipes were removed. Their recipe books are still defined so old saves load, but teach nothing and are no longer sold.

### Mining and smelting

Ore veins are placed with the map editor's **Ore veins** mode (`sh_items_ores.lua`, `sh_mining.lua`). Press E on a vein to mine it for 3 seconds: you get 2 or 3 ore (sometimes one more with Luck) and Mining experience, and the vein disappears until its respawn time has passed (180 seconds by default, set per vein). Looking at a vein shows its ore and whether your Mining tier is high enough.

| Ore | Smelts into | Mining and Blacksmithing tier | Place veins in areas of level |
| --- | --- | --- | --- |
| Bog Iron | Scrap Iron | 1 | 1 to 19 |
| Iron | Iron Ingot | 2 | 20 to 39 |
| Blackiron | Steel Ingot | 4 | 40 to 59 |
| Silver | Silver Ingot | 6 | 60 to 79 |
| Glass Crystal | Glass Ingot | 8 | 80 to 99 |
| Ebony | Ebony Ingot | 10 | 100 to 119 |
| Gravenstone | Gravensteel Ingot | 12 | 120 to 139 |
| Dreadstone | Dreadforged Ingot | 14 | 140 to 150 |

**Scattering veins.** In single player, `UD_Dev_ScatterOres` fills every zone that has levels with veins of the ores for those levels (the table above). A zone that spans two bands gets a share of each. The number of veins depends on the zone's size, between 3 and 10, counting veins already there. Each vein goes on open natural ground (dirt, grass, sand or snow) found by tracing down from the sky. It skips props, roofs, water, slopes and tight spots, and keeps away from camps (NPC spawn points), patrol roads, player spawns and other veins. It also stays 400 units clear of every other zone (`BorderMargin`), so high-level ore never sits right beside a low-level area. Only the small rock models are used: the command measures each model in `GM.OreVeinModels` and skips any wider than 90 or taller than 70 units (`MaxVeinWidth`, `MaxVeinHeight`), and prints every model's size in the console. Castles stay clear: `GM.OreScatter.KeepOut` in `sh_ore_scatter.lua` lists no-ore areas (the Vane's Hold castle walls), and `GM.OreScatter.Rings` places a castle zone's veins in a ring around it instead (Vane's Hold, Gravenmark Keep). These go by zone name, so update them if you rename a zone. The console and chat show what was placed per zone, and why spots were skipped where a zone got fewer than planned. `UD_Dev_ScatterOres undo` removes the last batch, and `UD_Dev_ScatterOres <part of a zone name>` does one zone. The veins are only kept when you press Save map in the map editor.

Smelting is a Blacksmithing recipe at an anvil or forge (`sh_recipes_smelting.lua`): 2 ore make 1 ingot, or 10 ore make 5 in one go. The Smelting filter in the crafting window lists them. Each vein uses one of the stone models in `GM.OreVeinModels` (the rp_bremergard_forest stones first, then two HL2 granite rocks), tinted per ore, with the bottom 30% sunk into the ground where you click (`GM.OreVeinSink`).

### Fishing and cooking

Look at water (the lake in the middle of the map, Bremer Mere) and press E to cast. When the line jerks and "Strike! Press E" appears, press E within about a second and a half, or the fish steals your bait. A strike is not a sure catch: with no pole, about two thirds of fish get away (32% to land). A fishing pole in the new Tool slot raises the landing chance and makes bites come sooner, and Luck helps a little (the chance is capped at 90%). Moving away, taking damage or changing your weapon or tool ends the cast. Press E early to reel in.

Fishing is a trade like Mining. Higher Fishing tiers can catch better fish: Mud Perch at tier 1, up to the Wallshadow Eel at tier 14. The Pale Moonfin only bites at night. You can also pull up junk, a Sunken Strongbox (use it for denars and sometimes a gem) and, rarely, gear (about 1%) or the Drowned Lord's Rod. At tier 15, very rarely, a fish has The One Ring inside (see Jewelry). When Fishing is ready for its next tier, raise it in the Character tab. All trades together can now have 90 tiers.

| Pole | Level | Landing chance | Bites sooner | Where |
| --- | --- | --- | --- | --- |
| Hazel Pole | 1 | +10% | 5% | Osgar's shop, or his first quest |
| Willow Rod | 10 | +18% | 10% | Osgar's shop |
| Ashwood Rod | 20 | +26% | 15% | Osgar's shop |
| Yew Angler's Rod | 30 | +34% | 20% | Osgar's last quest |
| Drowned Lord's Rod | 35 | +44% | 30% | Rare catch at Fishing tier 6 or higher, also +3 Luck |

Cook fish at a cooking hearth or an old stove, under the new Cooking trade. Dishes heal and give a food buff for 15 to 30 minutes: more max health, more damage, less damage taken, more experience, or a better chance to land fish. Cooking can fail at low tiers and leaves you a Charred Fish. Osgar Reed (`quest_fisher`, "Fisherman of Bremer Mere"), the fisherman by the lake, sells poles and bait-shop food and gives eight small quests. They give little character experience (about a fifth of a level each), Fishing or Cooking experience, two extra recipe cards and the Yew Angler's Rod. The Wayfarer skill Patient Angler also helps with bites and landing.

Osgar Reed (`quest_fisher`) stands in his house by the lake, with a cooking hearth (`station:hearth`) on the flat ground just south of it, and there is a second hearth in Ulric's Camp. Stove props already on the map work as cooking stations too. The new items use placeholder icons until you run `UD_Dev_RenderIcons` and copy the results into `content/materials/icons/gen/`. Fishing settings are in `sh_fishing.lua`, items and dishes in `sh_items_zy_fishing.lua`, and recipes in `sh_recipes_cooking.lua`.

### Armor builder

`UD_Dev_EditPaperDoll` opens the armor builder (single player). It shows a live preview on your character:

1. Pick a **slot**. It loads the item you wear there, or press **Start empty**.
2. **Add part**, then choose its model with **Browse** or type any model path and press Enter. Browse opens a searchable window of model pictures: a suggested set (shapes, bones and creatures such as skulls, spines and antlion shell, household props, medieval models), or every model in a folder such as the Bremergard pack, gibs, junk or street props. Click one to put it on the selected part; the window stays open so you can try several.
3. Move it with **Position**. On the head, chest, shoulder and waist slots this is forward / left / up from the slot point, so it means the same on every slot. Turn it with **Angle**, size it per axis with **Scale**.
4. **Follows** picks the bone the part moves with: the slot (default), hips, lower back, waist, chest, upper chest, neck, head, or either upper arm, forearm or hand. **Mirror** swaps a right-arm bone for the left one. Lower torso parts should follow the waist or hips so they bend with the body (see Equipment slots). The parts list shows `(follows ...)`, and **Copy item Lua** adds an `Item.Model[#Item.Model].Bone = "..."` line.
5. Give it a **Material** and a **Tint**. Browse shows texture swatches: the suggested set (Bremergard leather, iron, steel and wood, cloth, and specials such as flesh, crystal, swirling energy and glow), every texture in a folder, or **Materials of a model**, which lists the textures of any model you type. **Own** puts the model's own material back.
6. Add **Effects** for the whole item (glow, embers, smoke, sparkles, light) and set their colour, size, amount and pulse. See Item effects below.
7. **Duplicate** copies a part, **Mirror** copies it to the other side of the body (pauldrons, greaves), **Remove** deletes it. The selected part has a yellow box.
8. **Copy item Lua** puts the `AddModel` lines (and `Item.Effects`) on the clipboard (and in the console). Paste them into an item. While the builder is open your design is worn live in that slot and follows every slider. **Apply to worn item** keeps the design on the item you wear there after you close the builder, until the map changes.

The camera sliders orbit around your character (0 is the front). To get items to test with, use `UD_Dev_GiveItem <item> [amount]`.

### Item effects

Any item can glow, smoke or throw sparks while it is worn (`sh_item_effects.lua`). Add them in the armor builder's Effects section, or by hand:

```lua
Item.Effects = {
	{Type = "glow", Color = Color(220, 30, 30), Size = 1, Amount = 1, Pulse = 1},
	{Type = "embers", Color = Color(255, 90, 40), Size = 1, Amount = 1, Pulse = 1},
}
```

| Type | Look | Size | Amount | Pulse |
| --- | --- | --- | --- | --- |
| `glow` | A coloured sheen over every part of the item | Brightness | Not used | Pulse speed (0 = steady) |
| `embers` | Glowing motes drifting up off the item | Mote size | How many | Not used |
| `smoke` | Thin smoke curling off the item | Puff size | How many | Not used |
| `sparkle` | Short twinkles along the item | Twinkle size | How many | Not used |
| `light` | Lights up the surroundings | Light radius | Brightness | Pulse speed |

Particles appear at random points on the item's parts. Effects show on worn gear (yours and other players'), not yet on items held by NPCs. The later Rebellion swords use them: Fire of the Rebellion has embers, Fury of the Rebellion a dark red glow and smoke, and Rebellion a crimson glow, embers and a red light.

### Weapon clash sounds

A melee hit on an armed enemy (a player, or an NPC with `HeldItems`) plays a random weapon clash from the attacker's weapon group (`sh_sounds.lua`): swords (and greatswords), axes (and greataxes), spears (and halberds), and maces for hammers. Hits on unarmed creatures keep the normal impact sound. The 623 clips in `content/sound/gravenmark/clash/` were cut from the 48 recordings of "Medieval sound effects - Weapon impacts" (see Credits): every hit in a recording became its own clip, converted from 24-bit 192 kHz to 16-bit mono 44.1 kHz (the game cannot play the originals), with a short fade and even volume. The file names start with the group (`axe_`, `mace_`, `spear_`, `sword_`), so new clips dropped into the folder with the right prefix are used automatically.

### NPC voices

Quest givers and shopkeepers speak (`sh_sounds.lua`): a greeting when you press E on them, a "new objective" line when you accept a quest, and an "objective met" line when you hand one in. An NPC waits 4 seconds between lines (`GM.VoiceCooldown`), but accepting or handing in always plays.

There are four voices, from "Voice acting sketch [Open Dungeons]" (see Credits): `hero`, `dwarf`, `keeper_groan` (gruff) and `keeper_neutral` (calm). Set one with `NPC.Voice = "dwarf"`, or `NPC.Voice = false` for a silent NPC. An NPC without one gets a fixed voice picked from its name, except NPCs with a female model, who stay silent because all four voices are male. Sergeant Osric, Aldric and Grell use `hero`, Ulric `keeper_neutral`, Halvard and Wystan `keeper_groan` and Brannoc `dwarf`.

The lines are in `content/sound/gravenmark/voice/<voice>/<line>_<n>.ogg`, where `<line>` is `greeting`, `objectivenew`, `objectivemet`, `objectivefailed`, `victory`, `defeat`, `enemydefeated`, `allydefeated` or `underattack`. Only the first three are used so far. The pack's dungeon-management lines about creatures were left out.

### Menus and UI sounds

Every menu uses a parchment and dark wood look (`cl_theme.lua`). Windows are parchment sheets in a wooden frame with gold trim. Lists are a slightly darker, inset parchment. Buttons, inactive tabs, dropdowns and scroll bars are wood with gold edges. Text is dark brown ink, with Palatino Linotype for titles and Georgia for quest and book text. The look is a Derma skin called "Gravenmark", set for the whole gamemode with `GM:ForceDermaSkin`, so plain Derma controls, right-click menus and tooltips match too. The HUD and the hotbar keep their old look.

Colours and drawing helpers are in the `Theme` table:

- Colours such as `Theme.Ink` and `Theme.Parchment`.
- `Theme.DrawFrame`, `Theme.DrawButton` and `Theme.DrawBar`.
- `Theme.DrawParchment(x, y, w, h, style)`, where style is `"sheet"`, `"inset"` or `"row"`.
- `Theme.Query`, a themed yes/no box.

The textures are in `content/materials/gravenmark/ui/`. `parchment.png` and `wood.png` both tile, and `edge_v.png` and `edge_h.png` darken the edges. If a texture is missing, the menus use plain colours instead.

The old beeps are gone. Menus play paper and quill sounds through `Theme.PlaySound(kind)`:

| Sound | When |
| --- | --- |
| `page` | Opening the main menu, a quest giver, a shop, the bank, a book, crafting or the large skill tree, and switching tabs |
| `quill` | Accepting a quest or learning a skill |
| `seal` | Handing in a quest (a quill stroke and a wax seal) |
| `tap` | Clicking a button |
| `hover` | Moving the mouse over an item (very quiet) |
| `knock` | Clicking a skill you can't learn yet |
| `discover` | Finding a new zone (a plucked lute, a bell and a frame drum) |

The files are in `content/sound/gravenmark/ui/`: `page_1.wav` to `page_3.wav`, `quill_1.wav` to `quill_3.wav`, `seal_1.wav`, `tap_1.wav`, `tap_2.wav`, `hover_1.wav`, `hover_2.wav`, `knock_1.wav`, `discover_1.wav` and `discover_2.wav`. They were generated by a script, not recorded, so treat them as placeholders. To use real recordings, replace a file with a 16-bit, 44.1 kHz WAV of the same name, or change the file lists in `Theme.Sounds`. A missing file is skipped without a sound.

### Item icons

`UD_Dev_RenderIcons` (single player) renders inventory icons from the items' own models (`cl_icon_renderer.lua`). Each item is drawn off-screen at 128 x 128 on a parchment background with fixed studio lighting, framed automatically to fill the icon, and saved to `data/gravenmark_icons/<item>.png`. The new icon shows in your inventory straight away.

| Command | Renders |
| --- | --- |
| `UD_Dev_RenderIcons` | Every gear item, ore and crafting material that has a model and no generated icon yet |
| `UD_Dev_RenderIcons <filter>` | Only items whose name contains the filter, for any item with a model except jewelry (rings and necklaces have no model of their own and keep their icons), for example `weapon_melee_iron` |
| `UD_Dev_RenderIcons <filter> force` | The same, even if an icon already exists. Use `UD_Dev_RenderIcons all force` to redo everything |

Armor is shown from the front (helmets three-quarter front), weapons from the side running diagonally, and shields from their face. An item that looks wrong can set its own view, where `Zoom` above 1 moves closer:

```lua
Item.IconView = {Angle = Angle(0, 210, 0), Zoom = 1.1}
```

To keep the icons, copy the PNG files from `garrysmod/data/gravenmark_icons/` to `content/materials/icons/gen/` and commit them. `sh_items_zzz_icons.lua` gives every item with a file there its generated icon, and items without one keep their old icon. Icons only in the data folder are also used, but only on your own machine. An icon rendered again with `force` shows its new picture after a map change, because the game caches images it has already loaded.

### Skills and leveling

Characters can reach level 150. Each level needs more experience than the last (25 x level + 1.5 x level², about 4,000 equal-level kills from 1 to 150 without quests, about 3,500 with every quest done), and every level adds 6 max health and, every third level, 1 Strength and 1 Dexterity. Admins can use `UD_Admin_GiveExp <amount> [name]` and `UD_Admin_SetLevel <level> [name]`.

| Level | Experience to next level | Equal-level kills per level |
| --- | --- | --- |
| 1 | 26 | about 8 (15 without the early bonus) |
| 10 | 400 | about 10 (19 without) |
| 15 | 712 | about 14 (21 without) |
| 25 | 1,562 | about 23 |
| 50 | 5,000 | about 27 |
| 100 | 17,500 | about 30 |
| 149 | 37,026 | about 32 |

A kill gives the enemy's max health x its level / your level / 12 x (1 + its level / 40) (`GM.KillExp` in `sh_combat.lua`). The level ratio is held between 0.25 and 1.5, so enemies far above you don't give runaway experience and grey enemies still give a little. The last factor (`LevelDivisor`) makes kills worth more as levels rise, so the number of kills per level stays between about 15 and 32 instead of climbing to 150. The table counts a standard enemy (`HealthPerLevel` 20) at your level; quests cover part of each level, so you need fewer kills than this.

The first levels go faster: kills give double experience up to level 10, and the bonus shrinks evenly to nothing at level 20 (1.5x at level 15). Change it with `EarlyBonus`, `EarlyFullUntil` and `EarlyEndsAt` in `GM.KillExp`; `GM:GetEarlyExpBonus(level)` returns the current multiplier.

You get one skill point per level and a bonus point every 10 levels (165 at level 150). The Skills tab in the main menu shows one linked tree with six columns: **Vitality** (health, armor, shields), **Strength** (melee, parrying), **Agility** (speed, dodging), **Dexterity** (bows and crossbows), **Fortune** (luck, coin, experience, squad) and **Wayfarer** (food, rest, carrying, fishing). Rows unlock at levels 1, 5, 12, 20, 30, 45, 60, 80, 105, 130 and 150. A skill needs at least one rank in **any one** of the skills it is linked to, and many skills link to the column next door as well as the one above, so you can cross from one column to another partway down. Agility has no starting skill of its own: Footwork opens from Steel Discipline (Strength) or Steady Aim (Dexterity). Hover a skill to light up its links. **Large view** opens the whole tree in a bigger window. Click a skill with a gold border to learn it, or shift-click to learn every rank you can afford (`UD_BuySkill <skill> [ranks]`); **Forget skills** refunds everything for 20 denars per level (at least 100).

Learning every skill would take 204 points before a capstone, so you have to choose. No skill heals or buffs you on a timer. Effects come from passive stats, kills, crits, or hits you block, parry or dodge.

**Block, parry and dodge.** Before an enemy hit lands, the game rolls dodge, then parry, then block. Any of them cancels the whole hit and shows "Dodged!", "Parried!" or "Blocked!". Boss ability hits (slams, drains, lunges and ripostes) can't be avoided.

| | Who can do it | Chance |
| --- | --- | --- |
| Block | Anyone with something in the off-hand slot (a shield) | 5% base, more from Shield Training |
| Parry | Only with the Parry skill, and only while holding a sword, spear, greatsword or halberd | From Parry, nothing without it |
| Dodge | Anyone with dodge skills | From Evasion, Acrobat and Wind Step |

Each chance is capped at 75%. The Character tab shows your current block, parry, dodge and critical hit chances. Skills that react to these: **Overpower** (your next melee hit within 5 seconds is a critical hit with bonus damage), **Shield Bash** (blocking staggers the attacker), **Riposte** (parrying hits back for part of your weapon damage), **Unbroken** (avoiding a hit heals you) and **Blade Dancer** (attack faster after a dodge or parry).

**Capstones.** Each column ends in a 5-point capstone at level 150, and you can only learn **one**, so it marks what you have specialised in. Each capstone gives a small passive bonus and an ability you use with the flashlight key (**F** by default). You can also bind any key to `ud_ability`. The ability's icon and cooldown show next to the hotbar. Characters without a capstone keep the normal flashlight.

| Capstone | Passive | Ability (cooldown) |
| --- | --- | --- |
| The Gravenmark Wall (Vitality) | +100 Max Health | 8 seconds of 60% less damage; every block, parry or dodge heals 5%; enemies within 600 units turn on you (60 s) |
| Earthbreaker (Strength) | +10 Strength | 300% weapon damage to every enemy within 250 units and a 2-second stagger; needs a melee weapon (40 s) |
| Wind Step (Agility) | +10 Agility | Dash forward, then 6 seconds of +40% dodge and 40% faster attacks (45 s) |
| Eye of the Gravenmark (Dexterity) | +10 Dexterity | 8 seconds where every ranged hit is a critical hit and ranged attacks are 30% faster; needs a bow or crossbow (60 s) |
| Rally the Banner (Fortune) | +5 Luck, 10% more experience | You and squadmates within 800 units heal 35% and deal 20% more damage for 10 seconds (90 s) |
| Hearthfire (Wayfarer) | Two food effects at once, Rested lasts 50% longer | You and squadmates within 400 units heal 40% and become Rested (120 s) |

Skills from the old five-branch tree no longer exist, so existing characters get all their points back to spend in the new tree.

Skills live in `gamemode/core/sharedfiles/database/skills/`, one file per column plus `sh_skills_buffs.lua`. Use `CreateSkill(name, printName, column, row, ranks, icon, story, links)`, where `links` is a skill name or a list of names (any one is enough). Then call `AddSkillStatDesc` / `SetSkillDesc` and `RegisterSkill`. `MakeCapstone(skill, cooldown, activate, abilityText)` turns a skill into a capstone: `activate(ply)` returns `false, "reason"` to refuse. Skill hooks:

- Existing: `damage_mod`, `firerate_mod`, `damage_taken_mod`, `armor_mod`, `exp_mod`, `food_mod`, `price_mod`, `drop_mod`, `buff_duration_mod`, `on_kill`, `on_hit` and `Skill:BulletCallBack`.
- New: `block_chance_mod`, `parry_chance_mod`, `dodge_chance_mod` (chances in percent), `crit_chance_mod` (percent), `crit_damage_mod` (multiplier, 2 by default), `on_avoid(kind, attacker)` (kind is "dodge", "parry" or "block"), `ability_cooldown_mod`, and the fishing hooks `fishing_bite_mod` and `fishing_land_mod`.

`Skill:Think` is no longer called. The avoidance and crit code is in `sh_combat_skills.lua`, and abilities are in `sh_abilities.lua`.

Combat balance numbers are in `GM.Combat` in `gamemode/core/sharedfiles/sh_combat.lua`. An enemy's `HealthPerLevel` is its health per level (20 is a standard soldier, about 4 to 6 hits at equal level), and `DamagePerLevel` is its hitting power relative to 3 (a standard soldier takes about 12 hits to kill an unarmored player of its level, 24 in a full set of level-appropriate armor).

The expected player damage counts the flat stat skills of the damage branches (Steel Discipline or Steady Aim +5 from level 1, Iron Grip or Fletcher's Patience +15 from level 20, Weapon Master or Marksman +25 from level 105), taken about one rank a level once their tier opens (`ExpectedSkillStat`). A player who takes them kills a standard soldier in about 4 to 6 hits. One who spends those points elsewhere needs about 6 to 9. Gear stat budgets (`GM:GetExpectedStat`) don't include them.

Low-level enemies get an extra push so the early game isn't a walkover. At level 1 they hit 50% harder (`EarlyNPCDamage = 1.5`) and have 25% more health (`EarlyNPCHealth = 1.25`). The bonus shrinks evenly to nothing at level 25 (`EarlyNPCFadeLevel`), so later zones are unchanged. Health is set when an enemy spawns, so a change shows on new spawns. Damage changes straight away.

### Food and rest

Food from the camp cook heals a share of your max health and gives a timed effect shown at the bottom left of the screen. Only one food effect is active at a time (two with the Wayfarer capstone); eating another replaces it.

| Food | Effect | Duration |
| --- | --- | --- |
| Rye Bread | 8% more max health | 15 min |
| Barley Porridge | 1% health every 4 seconds | 15 min |
| Trail Rations | 4% more max health, +3 max weight | 30 min |
| Smoked River Trout | 6% more ranged damage | 20 min |
| Summer Melon | 5% less damage taken | 10 min |
| Jar of Forest Honey | +25 movement speed | 10 min |
| Dunmarrow Ale | 10% more melee damage, 5% more damage taken | 10 min |
| Hunter's Stew | 6% more melee damage, 5% more max health | 20 min |
| Kaelmoor Red | 6% more experience | 15 min |
| Captain's Feast | 5% more damage, 10% more max health, 5% more experience | 30 min |

Use the Wayfarer's Bedroll (or press E on a bed or bedroll prop) to sleep for a few seconds and wake up **Rested**: full health, 25% more experience and slow healing out of combat for 30 minutes (45 in a real bed). You can't rest within 10 seconds of being hit, with an enemy chasing you, or while Rested still has more than 5 minutes left. Food and Rested survive death; combat effects don't. Beds compiled into the map itself can't be used; place bed props with the map editor instead.

### Zones and the world map

`sh_zones.lua`, `cl_zones.lua` and `cl_worldmap.lua`. Zones are named circles placed with the map editor's **Zones** mode, each with an optional level range. They are saved in the map layout with everything else and sent to every player, so they also work on a server.

- Walking into a zone fades its name in at the top of the screen, with its levels underneath (in red when you are more than 5 levels below them). Walking out and back into the same zone doesn't show it again. Zones may overlap: you are in the smallest one containing you, so a camp can sit inside a larger forest zone. Height is ignored.
- The first visit to a zone discovers it, which is saved with the character and counts for the Explorer achievements.
- **M** (`ud_worldmapkey`) opens the world map: a top-down picture of the map with the zones drawn on it, their levels and every player as an arrow. Zones you haven't discovered show as "???".
- Every quest giver placed on the map shows its quest marker there, wherever it stands, so the map is how you find the next quest. Traders, banks and other service NPCs show their minimap icon once you have discovered their zone. Hover over a marker to see who it is. The places in a running quest's `Route` show as blue diamonds, the next one larger.
- `sh_landmarks.lua` sends the list of these NPCs (any NPC with `Quest`, `Shop`, `Bank`, `Auction` or `Appearance`) to each player when they load, and again whenever a spawn point changes in the map editor.

The world map's picture is made once per map: stand somewhere in daylight (`UD_Dev_SetTime 12`) in single player and run `UD_Dev_RenderWorldMap`. It renders the area around the zones (`UD_Dev_RenderWorldMap world` renders the whole map instead) to `data/gravenmark_worldmap/<map>.png` and sets the map's bounds; press **Save map** in the map editor to keep the bounds. Copy the picture to `content/materials/gravenmark/worldmap/<map>.png` to ship it. If the picture comes out mirrored top to bottom compared with the player arrows, run `UD_Dev_RenderWorldMap keep flip`. Without a picture the map still shows zones and players on parchment.

### Name plates and quest markers

`cl_questmarkers.lua` and `cl_hud_npcinfo.lua`. Quest givers show a marker above their head, seen from far away, and the same marker on the minimap and world map:

| Marker | Meaning |
| --- | --- |
| Gold **?** | A quest you can turn in here |
| Gold **!** | A quest you can take here |
| Grey **?** | A quest you have running that is turned in here |
| Grey **!** | A quest here you can take within 3 levels (`GM.QuestMarkerSoonLevels`) |
| Blue diamond | The next place in a running quest's `Route`, with its distance in metres. Off screen it sits at the left or right edge, on the side to turn to |

Enemies 10 or more levels above you (`GM.DangerLevelGap`) show a skull in front of their name, in red, with their level hidden as "lv. ??". Other players show their chosen title under their name.

### Gear comparison

`cl_compare.lua`. Tooltips for weapons, armor and jewelry end with how the item differs from what you wear in that slot: damage, damage per second (when attack speed differs), armor, critical chance, every stat and long reach, as "+6 Damage" or "-14 Max Health". A two-handed weapon compared with a one-handed one adds "Two-handed: takes off your shield". Rings compare with the ring they would replace; an empty slot says so instead. Gems in sockets are included.

### Achievements and titles

`sh_achievements.lua` and the Achievements tab in the main menu. 34 achievements in four groups count kills (all enemies, Morvaine, bandits, Barrow Dead, night monsters), named bosses, levels, quests and discovered zones. Most give a title: pick one in the Achievements tab and it shows under your name for other players. Earning one is announced in chat with a toast on screen.

Progress is saved with the character as `Achievements`, `KillCounts` and `Title`. Levels, quests and zones count straight away for existing characters (caught up quietly when they load), while kill counts start from zero when this was added. Add achievements with `Achievement({...})` at the top of the file: `Kills = {Any = true}`, `{Race = "undead"}` or `{NPCs = {...}}` with a `Count`, or `Level`, `Quest`, `Quests` (any completed) or `Zones` (a number or `"all"`), plus an optional `Title`.

### Searchable containers

Using a prop whose model is listed in `GM.SearchableProps` (`gamemode/init.lua`) searches it for a random item from `GM.SearchLoot`. That covers the medieval chests from the Bremergard pack, including the two placed at Road Camp and the three on Hangman's Knoll.

### Quality of life

- **Hotbar.** Drag an item from your inventory onto a slot and press 1 to 9 to use it. Stackable items show how many you carry in the top left corner, and the icon turns red when your level is too low for it. Dragging one slot onto another swaps them. Right-click a slot, or drag it off the bar, to clear it. The bar is saved as soon as it changes, and the keys don't fire while you type in a text box, the console or the game menu.
- **Shops and the bank.** Shift+double-click (or shift+drag) an item to sell, deposit or withdraw the whole stack. The right-click menu has **Sell All**, **Deposit All** and **Withdraw All**. Selling gear above common rarity, or with gems in it, asks you to confirm first. The amount box takes whole numbers, starts at 1, and Enter confirms it. Withdrawing more than you can carry takes what fits and tells you how many, and a full bank tells you so.
- **Sorted lists.** Your inventory, the bank and the shop's sell list are sorted: gear first (by slot, highest level first), then usable items, then the rest, by name.
- **Quest journal.** The main menu has a **Quests** tab with every running quest (story, objectives, where to hand it in and the rewards) and the ones you have finished. When you finish a quest's objectives, a message tells you who to speak to.
- **Quest givers** list quests you can hand in first, then ones you can take, then ones in progress, then ones you can't take yet, with finished quests last. The first one is shown straight away. If your pack is too full for the reward, the hand-in button says so. A trader who also has quests opens the shop straight away when you have no quest business with them (see Traders with quests).
- **Quest tracker** (top right of the screen). Quests are listed by level, every objective shows from the start (kills you haven't begun too), finished objectives turn green, and long names move left to stay on screen. The tick next to a quest means its objectives are done.
- **Crafting.** **Craft all (N)** makes as many as your materials allow, up to 50. While it runs the button reads **Stop (N left)**, and taking damage also stops it. You are told what you made, or that it went wrong. Console: `UD_CraftRecipe <recipe> [count]` and `UD_CraftStop`.
- **Death screen.** It says what killed you and its level.
- **Inventory tab.** Hover a stat to see what it does.
- **Options** (F1). The minimap, zone names and the night light can be turned off there too, and the help page lists the controls.
- **Bows and crossbows** load a bundle of arrows or bolts from your pack by themselves when the quiver runs dry, and tell you when you have none left.
- **Saves.** Before each save the old one is copied to `data/underdone/previous/`. If your save can't be read when you join, that copy is loaded instead and you are told. Arrows and bolts, carried and loaded, are saved too.
- **Squads.** Squad chat is switched on the server (`UD_ToggleSquadChat`, or the option in the Players tab). Squads hold up to 5, you can't invite yourself, and there are 3 seconds between invites.
- **Trading.** Giving an item needs the other player within 300 units. Auctions can only be posted, collected or bought out while you are speaking to an auctioneer. Picking up items from the ground takes as many as you can carry and leaves the rest.
- Damage and experience numbers last as long at any frame rate.

## In-game editors (single player, admin)

| Console command | What it does |
| --- | --- |
| `UD_Dev_EditMap` | Opens or closes the map editor for NPC spawn points, props, player spawns, ore veins, patrol routes and zones. Layouts are saved per map to `data/underdone/Maps/<map>.txt`. |
| `UD_Dev_RenderWorldMap [world\|keep] [flip]` | Renders the world map's picture from above and sets the map's bounds (see Zones and the world map). Run it in daylight, then press Save map in the map editor. |
| `UD_Dev_SetTime <hour>` | Sets the time of day, 0 to 24. Without a number it prints the time. |
| `UD_Dev_Cinematic` | Opens or closes the cinematic camera for trailers (see Cinematic camera below). Shots are saved per map to `data/underdone/cinematics/<map>.txt`. |
| `UD_Dev_NightCheck` | Lists every NPC with a day or night spawn time in the console: whether it is allowed out now, whether it counts as fighting, its enemy and how long until it is forced out. |
| `UD_Dev_SummonRoamer [route] [npc]` | Spawns a night monster on a ticked route, or on the route number given. |
| `UD_Dev_SpawnNPC <npc> [level] [count]` | Spawns any NPC where you aim, facing you (Tab completes the name, and part of a name works, such as `necro`). The level defaults to the level of that NPC's spawn point on the map, otherwise yours. They are not saved to the map and do not respawn; `UD_Dev_SpawnNPC clear` removes them and anything they summoned. They fight, drop loot and give experience as normal. |
| `UD_Dev_BossAbility <type>` | Makes the NPC you aim at, or else the nearest NPC with abilities within 3000 units, use an ability right now: `slam`, `enrage`, `warcry`, `guard`, `blink`, `parry`, `lunge`, `summon` or `drain`. It uses the settings from that NPC's own ability list when it has one. It targets you if it has no enemy, and the ability's own range and sight checks still apply. |
| `UD_Dev_AnimalModel <model>` | Prints every animation in a model to the console and which one an animal would use for idle, walk, run, attack, alert, flinch and death (see Animals). |
| `UD_Dev_AnimalTry <model> [temperament] [level]` | Spawns a test animal with that model where you aim: `predator`, `territorial`, `defensive` (the default) or `skittish`. `UD_Dev_SpawnNPC clear` removes it. |
| `UD_Dev_God` | Turns god mode on or off, so you take no damage (handy when filming a fight). |
| `UD_Dev_Watch [seconds\|off]` | Lets an outside tool such as Claude Code follow the game. While it is on, a 960-pixel picture of your screen is saved every second (or every `seconds`) to `data/underdone/watch/frame_01.jpg` to `frame_30.jpg`, in a ring, and `frames.txt` lists them with times and the cinematic shot playing. `state.txt` is rewritten every second with the time of day, your level, health, position and zone, and every NPC within 3000 units or in a cinematic: level, health, position, its state, schedule, weapon, skin, material override and enemy, and whether it is a held actor. Server code can add lines to `notes.txt` there with `GAMEMODE:DevWatchNote(text)`, which does nothing while no one is watching. Each line written to `inbox.txt` there is run as a console command and the file is deleted; `snap` takes a picture now, `every 0.5` changes the interval, and `material <path>` writes to `frames.txt` whether that material's file exists and loads. Pictures pause while a cinematic is recording. Single player or superadmin. Any program that can write to the data folder can run console commands while it is on, so turn it off when you are done (`UD_Dev_Watch` again). Start GMod with `-condebug` to also have the console written to `garrysmod/console.log`. |
| `UD_Dev_Census` | Writes every registered item (with its rarity, whether it is a generated rarity variant, its slot and level), every NPC type (with its role, boss flag, race, spawn class and whether it is an archer), and the names of all quests, recipes, skills, trades, armour sets, shops, events, buffs and stats to `data/underdone/watch/census.txt`, one per line with tab-separated fields. Used to count what has been added, for example for the trailer's end cards. |
| `UD_Dev_Relations [seconds]` | Writes every living cinematic actor to `data/underdone/watch/relations.txt` once a second (1 second by default, up to 30): its class, race, whether it is held, its enemy, NPC state and schedule, and its disposition to each actor type of another side (1 = hate, 4 = neutral), whether it can see it and how far away it is. Run it while a shot plays to find out why actors don't fight. |
| `UD_Dev_GiveGems <grade>` | Gives one gem of each kind, grade 1 to 8. |
| `UD_ResetCharacter confirm` | Wipes your character (level, items, bank, skills, quests, trades) and starts a new one. Your old save is copied to `data/underdone/backups/` first. In single player the map restarts; on a server you are kicked and start fresh when you rejoin. Anyone can use it on themselves. |
| `UD_Dev_EditPaperDoll` | The armor builder: design or adjust worn equipment from props and copy the item Lua. |
| `UD_Dev_RenderIcons [filter] [force]` | Renders item icons from the item models into `data/gravenmark_icons/` (see Item icons). |
| `UD_Dev_EditPaperDoll_Debug` | Prints what the armor builder and your character are drawing, for tracking down display problems. |
| `UD_Dev_GiveItem <item> [amount]` | Gives you an item (single player, or superadmin). |
| `UD_Dev_Wear <item>` | Gives you a wearable item if you don't have it and equips it, ignoring its level (single player, or superadmin). |
| `UD_Dev_SetTrade <blacksmithing\|leatherworking\|tailoring\|mining\|fishing\|cooking\|all> <tier>` | Sets a trade to tier 1 to 15 (single player, or superadmin). |
| `UD_Dev_FishingKit [tier]` | Admin or single player. Gives every pole, 3 of each fish, junk, a strongbox, both recipe cards and the market food used in recipes. With a tier, also sets Fishing and Cooking to that tier. |
| `UD_OpenCraftMenu [smithing\|leatherwork\|tailoring]` | Opens the crafting window on that trade. Press E on a station to open it in game. |

Using the map editor:

- It opens with the mouse cursor on. Press **C** to switch between using the cursor (window and clicking in the world) and looking around with the mouse. WASD moves you either way. `UD_Dev_EditMap_Mouse` does the same as C.
- **Left-click** the ground (with the cursor, or with the crosshair while the cursor is off) to place a marker, then pick its settings and press **Add**. Nothing spawns until you add it.
- **Left-click** an existing marker to select it: change its settings and press **Apply changes**, **Move** it to your next click, or **Remove** it.
- **Right-click** cancels or deselects. Your weapon does not fire while the editor is open.
- A spawn point spawns **How many NPCs** at once, randomly inside its **Spawn area radius** (0 means exactly on the marker). Each one respawns its own **Respawn** seconds after dying.
- **Ore veins** mode places mineable rocks: pick the ore, the stone model and the respawn time, then Add. Click a vein's marker to change, move or remove it.
- **Player spawns** mode places where players appear, facing the arrow's direction. Players spawn at a random one that nobody is standing on; with none placed, the map's own spawn is used.
- Spawn points also take a **Patrol route #** (0 keeps them where they spawn) and when they spawn: **Always**, **Only at night** or **Only by day**. The marker label shows both.
- **Patrol routes** mode: click the ground and press **Start a new route here**, then keep clicking to add nodes. The route is drawn in orange (purple if a night monster may roam it) with arrows showing the walking direction; the selected route shows a number on every node, and the selected node has a white ring.
  - Click a node to select it. Clicking the ground adds a new node **after the selected node**, so you can insert nodes in the middle of a route; **Select last node** goes back to adding at the end.
  - **Move selected node** then a click moves it; **Delete selected node** removes it.
  - Pick **Loop** or **Back and forth**, the wait at each node and whether they run, give it a place name (used in night monster announcements), tick **A night monster may roam this route**, pick the monster and set its level. Route settings take effect as soon as you change them; press **Save map** to keep them.
  - Click a node of another route to switch to it. Routes are also drawn in NPC spawn point mode, with a purple line from each spawn point to the nearest node of its route.
- **Zones** mode: click the ground for a zone's centre, give it a name, a radius and optionally a level range, and press **Add zone**. Its circle is drawn on the ground. Click near a zone's centre to change, move or remove it.
- Press **Save map** when you are done; the window shows when there are unsaved changes.

### Cinematic camera

`UD_Dev_Cinematic` turns the view into a free camera for making trailers. Your character stays where it was, and NPCs ignore it and cannot hurt it while the editor is open. A cinematic is a list of **shots**. Each shot is a camera path through **keyframes** (position, angle, zoom and roll), and the camera glides along a smooth curve through them over the shot's length. A shot with no keyframes plays as a black title card. Shots save by themselves after every change.

| Key | In the editor |
| --- | --- |
| Mouse, movement keys | Look and fly. Jump and crouch fly up and down, sprint is fast, walk is slow |
| Mouse wheel, Z / C | Zoom |
| Q / E, R | Roll the camera; R resets roll and zoom |
| Left click | Add a keyframe after the selected one |
| Right click | Retake the selected keyframe from the current view |
| Backspace | Delete the selected keyframe |
| Left / Right arrow | Select the previous or next keyframe (the camera jumps to it) |
| Up / Down arrow | Select the previous or next shot |
| N | New shot after the selected one |
| P | Preview the selected shot (P again stops) |
| Enter | Play every shot |
| G | Move your character to the ground below the camera |
| U | Undo |
| F, H, X | Show or hide paths, show or hide the key list, close the editor |

The screen shows the letterbox bars and a rule-of-thirds grid so you can frame shots, and every shot's path is drawn in the world, with numbered camera markers for the selected shot.

`UD_Cine_Shot <field> <value>` changes the selected shot. Run it alone to see the shot's values; `-` clears a field.

| Field | Meaning |
| --- | --- |
| `name` | Label in the editor and in `UD_Cine_List` |
| `length` | Seconds the shot lasts (default 6) |
| `ease` | 0 moves at a steady speed, 1 starts and stops slowly (default 0.35) |
| `fadein`, `fadeout` | Seconds of fade from and to black (default 0.8); 0 makes a hard cut |
| `title`, `subtitle` | Large centred title in gold with a line under it, and a smaller line below. Use them on a shot with no keyframes for a title card. A `subtitle` can have several lines: write `\n` between them, and each line fades in a moment after the one above (`CardLineSpacing` and `CardLineDelay` in `GM.Cinematic`). Colour part of any title, subtitle, caption or spoken line with a tag: `{rare}412 Rare{/}` uses that rarity's colour (`common`, `uncommon`, `rare`, `epic`, `legendary`), `{gold}` the highlight gold, `{#ff8000}` any colour, and `{/}` goes back to the normal colour |
| `caption`, `captionsub` | Place name in the lower left with a small line under it, such as `Vane's Hold` and `Seat of the Morvaine` |
| `hour` | Time of day set just before the shot. When it changes day to night the screen stays black for about 3 seconds while the light changes |
| `darken` | 0 to 1. Shifts the shot's colour grade towards a dark, cold, washed-out night look (`NightGrade` in `GM.Cinematic`). For night shots in places where the map's own fog or smoke stays bright after dark, such as Barrow House |
| `command` | A console command run just before the shot, such as `UD_Dev_SummonRoamer 2` |
| `follow` | The camera path moves with your character, so you can play while the camera tracks you |
| `lookat` | The camera always aims at your character |
| `hideplayer` | Hides your character and its gear for the shot (NPCs also ignore it). In a shot with actors it also moves your character next to them while it plays (see Playing and recording) |
| `keepactors` | Keeps the actors of the shot before instead of spawning new ones, so one staged fight can be filmed from several angles (see Actors and events) |
| `lookatactor` | The camera always aims at this actor number, following it as it moves. Replaces `lookat` |
| `followactor` | The camera path moves with this actor number, so the camera travels alongside it. Replaces `follow`; the keyframes you already placed keep their place around the actor |

Other commands: `UD_Cine_List`, `UD_Cine_Select <n or name>`, `UD_Cine_New [name]`, `UD_Cine_Copy`, `UD_Cine_Delete [n]`, `UD_Cine_MoveShot <position>`, `UD_Cine_Undo`, `UD_Cine_Stop`, and `UD_Cine_Reload`, which reloads the shots from the data file after it was edited outside the game.

#### Actors and events

**Actors** are NPCs that belong to a shot. They spawn while the screen is black just before the shot (at least 1.5 seconds of black) and are removed when it ends. They fight, use their own abilities and react like any NPC, but they are not saved to the map and never respawn. Actors of different sides fight each other, and inside a cinematic `slam` and `drain` also hurt actors of the other side (40% of their health per hit), so a boss can be filmed fighting soldiers. Animal actors count as their own side: in a cinematic, wolves, bears and Blackfang fight soldiers and bandits, which they never do in the open world, and the creatures they summon join in. Two animals never hurt each other, but an `attack` or `wake` event with a target still sends one after the other, and a stag runs from it, so a wolf pack can be filmed chasing deer. Hits between actors follow the same rules as any NPC fight (see Melee AI). An actor that spawns inside a tree or rock is moved to the nearest clear spot, like any NPC (see Stuck spawns).

- `UD_Cine_Actor <npc> [level] [count] [hold]` places an actor on the ground where the editor camera aims, facing the camera. Tab completes the name and part of a name works, such as `necro`. The level defaults to the level of that NPC's spawn point on the map; `-` keeps the default, so `UD_Cine_Actor morvaine_soldier - 3` places three at the map level. With a count, the copies stand in a ring around the first one.
- The editor draws each actor as a red ring with a line showing which way it faces, labelled `#1 The Necromancer (map level)`. The numbers are used by events. The info box lists the shot's actors and events and shows any problems in red.
- Adding `hold` (`UD_Cine_Actor morvaine_soldier 120 3 hold`) makes the actor stand still and ignore everyone, so the shot opens calm instead of with a fight already under way. A held actor wakes at a `wake` event, when it is hit, or when it is given an ability or `attack` event. Without `hold`, actors of different sides start fighting the moment they spawn. `UD_Cine_Actor hold <n> [on|off]` changes it later; held actors are labelled `held`.
- Actors always see each other. Map NPCs are spawned with Source's "wait till seen" flag, which leaves an NPC blind until a player looks at it; actors have it cleared, because the hidden player and the camera don't count as looking.
- `UD_Cine_Actor list`, `UD_Cine_Actor move <n>` (to where the camera aims), `UD_Cine_Actor remove <n>`, `UD_Cine_Actor clear`.
- `UD_Cine_Actor spawn` spawns the shot's actors now so you can frame the shot around them; `UD_Cine_Actor despawn`, a preview or closing the editor removes them.

**Events** happen at a set second of a shot: `UD_Cine_Event <seconds> <ability> [actor] [target]`. For example, `UD_Cine_Event 1.5 drain 1 2` makes actor #1 use `drain` on actor #2 one and a half seconds into the shot. Any actor can use `slam`, `drain`, `enrage`, `warcry`, `guard`, `blink` and `lunge` (with that NPC's own settings when it has the ability, otherwise the defaults); `summon` only works for NPCs with a summon list. `attack` sends the actor after the target without an ability. With no actor number it is #1; with no target it is the actor's current enemy, otherwise the nearest actor of another side, otherwise you. The ability's own range and sight checks still apply; if one fails, the console says why. The sound an ability makes when it is cast from an event is played at `AbilitySoundLevel` (140 dB, in `GM.Cinematic`) instead of the usual 85–90, so it carries to a camera far away; in normal play abilities sound as before. Tab completes the ability after the seconds. `UD_Cine_Event list`, `UD_Cine_Event remove <n>` and `UD_Cine_Event clear` manage them.

Other events:

| Event | What happens |
| --- | --- |
| `UD_Cine_Event 3 wake [actor or all] [target]` | Wakes held actors (all of them when no number is given). Without a target each one picks the nearest foe and uses its own chase, so fast zombies sprint. With a target they walk straight for it, which is slow for zombies. |
| `UD_Cine_Event 2 say 1 "The dead do not forget."` | A subtitle at the bottom of the picture with the speaker's name above it in gold. Use `0` instead of an actor number for a narrator with no name. Put a sound file after the line to play a voice with it, such as `... "Hold the line!" gravenmark/voice/hero/underattack_01.ogg`. The voice is played from the camera, so it is always heard and recorded. The subtitle stays up for a time that suits its length, or for the voice's length, whichever is longer. |
| `UD_Cine_Event 1 fish [actor]` | The actor casts a fishing line into the water in front of it, gets a bite 3 seconds later and reels in 1.6 seconds after that, with the same rod, line, red bobber and splashes a fishing player gets. Turn the actor (its `Yaw`) toward open water: the bobber lands on the first water between 210 and 420 units ahead that it can see. The pole and timings are `ActorPole`, `ActorBite`, `ActorReel`, `ActorMinCast` and `ActorCastStep` in `GM.Fishing`. If there is no water ahead, the console says so. |
| `UD_Cine_Event 4 lightning [delay]` | A flicker of blue-white light over the scene, with thunder `delay` seconds later (default 0.6; a longer delay sounds further away). Best at night. |

To film one fight from several angles, put the actors in the first shot and turn on `keepactors` for the shots after it (`UD_Cine_Shot keepactors on`). Those shots use the first shot's actors and numbers, so their events can go on with the same fight, and they can cut hard (`fadeout 0` on the shot before, `fadein 0` on this one) because nothing new has to spawn. Previewing a `keepactors` shot on its own spawns the actors of the shot it keeps them from.

Checking shots without watching them:

- `UD_Cine_Snapshots [n | a-b | name]` flies to points along each shot (with its actors spawned) and saves a picture of each to `data/underdone/cinematics/preview/`, with `report.txt`: every keyframe's height above the ground, whether the path goes through walls, where each actor stands and any problems with the events.
- `UD_Cine_Survey` writes the ground, roof and water height on a grid over the whole map to `data/underdone/cinematics/survey.txt`, for planning camera paths.

Playing and recording:

- `UD_Cine_Play` plays every shot. `UD_Cine_Play 3` plays one shot, `UD_Cine_Play 2-4` a range, or give a shot's name. The HUD is hidden, black letterbox bars are added and the picture gets a warm grade and vignette (`ud_cine_grade 0` turns those off).
- `UD_Cine_Record` takes the same arguments and records to `garrysmod/videos/gravenmark_<label>_<date>.webm` (VP8 video, Vorbis sound), with GMod's built-in recorder. The game runs at a locked frame rate while recording, so the video is smooth even if the game is slow, and it may play slower than real time while it records. To get an MP4: `ffmpeg -i in.webm -c:v libx264 -crf 16 -c:a aac out.mp4`.
- `UD_Cine_Clean` hides the HUD and adds the bars and grade while you play normally, for gameplay footage; `UD_Cine_Clean record` also records it. Run it again to stop.
- To record with OBS instead, play with `UD_Cine_Play` while OBS records the game window.
- While a cinematic plays or the editor is open, the area around the camera is sent to you even when your character is far away. NPCs far from every player barely move, so when a `hideplayer` shot with actors plays, your hidden character is first put on the ground a few steps from actor #1, on the camera's side, and stays safe there. The next shot without `hideplayer` and the end of the cinematic put you back where you started. In the editor, press G to put your character near a shot. Sounds are heard from where your character stands, not from the camera.

## Client options

| Console variable | Default | Effect |
| --- | --- | --- |
| `ud_showhud` | 1 | Show the HUD |
| `ud_showminimap` | 1 | Show the minimap (turn off on slow machines) |
| `ud_showcrosshair` | 1 | Show the crosshair |
| `ud_zonetitles` | 1 | Show a zone's name when you walk into it |
| `ud_worldmapkey` | m | Key that opens the world map (`ud_worldmap` toggles it too) |
| `ud_lantern` | 1 | Carry a small light at night |
| `ud_cine_aspect` | 2.39 | Letterbox shape during cinematics (0 turns the bars off) |
| `ud_cine_grade` | 1 | Warm colour grade and vignette during cinematics |
| `ud_cine_fps` | 30 | Frames per second of recorded cinematics (10 to 60) |
| `ud_cine_width` | 0 | Width of recorded video; 0 uses your screen width |
| `ud_cine_quality` | 1 | Video quality, 0 to 1 (1 is best and slowest) |
| `ud_cine_bitrate` | 25000 | Video bitrate in kbit/s |
| `ud_cine_sound` | 1 | Record game sound |

## Credits

| Asset | Author | License |
| --- | --- | --- |
| Weapon clash sounds, from [Medieval sound effects - Weapon impacts](https://opengameart.org/content/medieval-sound-effects-weapon-impacts) | Ben Jaszczak and Brian Nelson (Still North Media) | CC0 |
| NPC voices, from [Voice acting sketch [Open Dungeons]](https://opengameart.org/content/voice-acting-sketch-open-dungeons) | Eugene Loza | CC0 (dual-licensed CC0 and CC-BY-SA 3.0; used under CC0) |
| The Necromancer's drain sound (`content/sound/gravenmark/boss/necromancer_drain.wav`), from unused sounds made for another game | Fjumberg Games | Used with permission |
