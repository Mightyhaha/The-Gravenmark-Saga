local NPC = {}
NPC.Name = "quest_fisher"
NPC.PrintName = "Osgar Reed"
NPC.Title = "Fisherman of Bremer Mere"
NPC.SpawnName = "npc_breen"
NPC.Race = "human"
NPC.Model = "models/Humans/Group01/Male_07.mdl"
NPC.Frozen = false
NPC.Invincible = true
NPC.Idle = true
NPC.DeathDistance = 14
NPC.Shop = "shop_fisher"
NPC.Quest = {
	"quest_fish_line",
	"quest_fish_junk",
	"quest_fish_supper",
	"quest_fish_bream",
	"quest_fish_stew",
	"quest_fish_moonfin",
	"quest_fish_pike",
	"quest_fish_strongbox",
}
Register.NPC(NPC)
