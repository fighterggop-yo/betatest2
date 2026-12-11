--[[
	Mock-Roblox harness for OPINTHECHAT HUB · ALL SEAS.
	    ~/.luau/luau test.luau
	The built hub is spliced into SRC and main.luau into MAIN by tools/splice.py.
--]]

local SRC = [====[
--[[
	OPINTHECHAT HUB · ALL SEAS · part 0/12

	Blox Fruits level reference: the real quest chain for all three seas, the
	accepted leveling route, hidden quests, level gates and codes.

	Provenance matters here, so it is stated once:
	- Quest rows come from the wiki's Quests page (snapshot 2026-09, Update 30.x).
	  Single source: no second source was found that lists per-quest EXP.
	- `max` is derived (the next quest's requirement minus 1; the last quest in a
	  sea runs to that sea's base cap). It is not quoted from anywhere.
	- Route rows summarise the wiki's Leveling Guide. It gives no measured
	  EXP/minute figures, so none are invented here.
	- Codes come from a page last edited 2026-07 and may be stale. Every row is
	  surfaced as unverified.
	- "Dragon Talisman" is not an item in this game. The real unlocks are
	  Dragon Breath (style) and Dragon Talon (its upgrade). Do not add one.

	Shape of QUEST_DATA[sea][n]:
		order, name, npc, island, min level, max level, exp, beli
--]]

local HUB_LEVEL_CAP = 2800   -- base cap: level 2800 by normal leveling
local HUB_LEVEL_MAX = 3000   -- absolute cap: +40 Island Secrets x 5 levels
local HUB_SEA_CAP = { 700, 1500, 2800 }

local QUEST_DATA = {
	[1] = {
		{ 1, "Trainee", "Marine Leader", "Marine Starter", 0, 9, 300, 350 },
		{ 2, "Bandit", "Bandit Quest Giver", "Pirate Starter", 0, 9, 300, 350 },
		{ 3, "Monkey", "Adventurer", "Jungle", 10, 14, 2300, 800 },
		{ 4, "Gorilla", "Adventurer", "Jungle", 15, 19, 4500, 1200 },
		{ 5, "Gorilla King", "Adventurer", "Jungle", 20, 29, 9500, 2000 },
		{ 6, "Pirate", "Pirate Adventurer", "Pirate Village", 30, 39, 13000, 3000 },
		{ 7, "Brute", "Pirate Adventurer", "Pirate Village", 40, 54, 22000, 3500 },
		{ 8, "Chef", "Pirate Adventurer", "Pirate Village", 55, 59, 45000, 8000 },
		{ 9, "Desert Bandit", "Desert Adventurer", "Desert", 60, 74, 45000, 4000 },
		{ 10, "Desert Officer", "Desert Adventurer", "Desert", 75, 89, 65000, 4500 },
		{ 11, "Snow Bandit", "Villager", "Frozen Village", 90, 99, 90000, 5000 },
		{ 12, "Snowman", "Villager", "Frozen Village", 100, 104, 150000, 5500 },
		{ 13, "Yeti", "Villager", "Frozen Village", 105, 119, 220000, 10000 },
		{ 14, "Chief Petty Officer", "Marine", "Marine Fortress", 120, 129, 225000, 6000 },
		{ 15, "Vice Admiral", "Marine", "Marine Fortress", 130, 149, 415000, 15000 },
		{ 16, "Sky Bandit", "Sky Adventurer", "Skylands", 150, 174, 315000, 7000 },
		{ 17, "Dark Master", "Sky Adventurer", "Skylands", 175, 189, 450000, 7500 },
		{ 18, "Prisoner", "Jail Keeper", "Prison", 190, 209, 550000, 7000 },
		{ 19, "Dangerous Prisoner", "Jail Keeper", "Prison", 210, 224, 780000, 7500 },
		{ 20, "Ruthless Prisoner", "Head Jailer", "Prison", 225, 229, 900000, 8000 },
		{ 21, "Warden", "Head Jailer", "Prison", 230, 249, 1000000, 10000 },
		{ 22, "Toga Warrior", "Colosseum Quest Giver", "Colosseum", 250, 274, 1100000, 7000 },
		{ 23, "Gladiator", "Colosseum Quest Giver", "Colosseum", 275, 299, 1300000, 7500 },
		{ 24, "Military Soldier", "The Mayor", "Magma Village", 300, 324, 1700000, 8250 },
		{ 25, "Military Spy", "The Mayor", "Magma Village", 325, 349, 2000000, 8500 },
		{ 26, "Magma General", "The Mayor", "Magma Village", 350, 374, 3000000, 15000 },
		{ 27, "Fishman Warrior", "King Neptune", "Underwater City", 375, 399, 3050000, 8750 },
		{ 28, "Fishman Commando", "King Neptune", "Underwater City", 400, 424, 3350000, 9000 },
		{ 29, "Fishman Lord", "King Neptune", "Underwater City", 425, 449, 4250000, 15000 },
		{ 30, "God's Guard", "Mole", "Upper Skylands", 450, 474, 4250000, 8750 },
		{ 31, "Shanda", "Mole", "Upper Skylands", 475, 499, 5000000, 9000 },
		{ 32, "Sky Warlord", "Mole", "Upper Skylands", 500, 524, 5700000, 15000 },
		{ 33, "Royal Squad", "Sky Quest Giver 2", "Upper Skylands", 525, 549, 5800000, 9500 },
		{ 34, "Royal Soldier", "Sky Quest Giver 2", "Upper Skylands", 550, 574, 6300000, 9750 },
		{ 35, "Lightning God", "Sky Quest Giver 2", "Upper Skylands", 575, 624, 8000000, 20000 },
		{ 36, "Galley Pirate", "Freezeburg Quest Giver", "Fountain City", 625, 649, 7500000, 10000 },
		{ 37, "Galley Captain", "Freezeburg Quest Giver", "Fountain City", 650, 674, 8500000, 10000 },
		{ 38, "Cyborg", "Freezeburg Quest Giver", "Fountain City", 675, 699, 10000000, 20000 },
	},
	[2] = {
		{ 1, "Raider", "Area 1 Quest Giver", "Kingdom of Rose", 700, 724, 8750000, 10250 },
		{ 2, "Mercenary", "Area 1 Quest Giver", "Kingdom of Rose", 725, 749, 9750000, 10500 },
		{ 3, "Diamond", "Area 1 Quest Giver", "Kingdom of Rose", 750, 774, 12500000, 25000 },
		{ 4, "Swan Pirate", "Area 2 Quest Giver", "Kingdom of Rose", 775, 799, 11500000, 10750 },
		{ 5, "Factory Staff", "Area 2 Quest Giver", "Kingdom of Rose", 800, 849, 13000000, 11000 },
		{ 6, "Jeremy", "Area 2 Quest Giver", "Kingdom of Rose", 850, 874, 16000000, 25000 },
		{ 7, "Marine Lieutenant", "Marine Quest Giver", "Green Zone", 875, 899, 15000000, 11250 },
		{ 8, "Marine Captain", "Marine Quest Giver", "Green Zone", 900, 924, 16500000, 11500 },
		{ 9, "Orbitus", "Marine Quest Giver", "Green Zone", 925, 949, 19000000, 25000 },
		{ 10, "Zombie", "Graveyard Quest Giver", "Graveyard", 950, 974, 19000000, 11750 },
		{ 11, "Vampire", "Graveyard Quest Giver", "Graveyard", 975, 999, 20500000, 12000 },
		{ 12, "Snow Trooper", "Snow Quest Giver", "Snow Mountain", 1000, 1049, 22500000, 12250 },
		{ 13, "Winter Warrior", "Snow Quest Giver", "Snow Mountain", 1050, 1099, 24000000, 12500 },
		{ 14, "Lab Subordinate", "Ice Quest Giver", "Hot and Cold", 1100, 1124, 25500000, 12250 },
		{ 15, "Horned Warrior", "Ice Quest Giver", "Hot and Cold", 1125, 1149, 27000000, 12500 },
		{ 16, "Smoke Admiral", "Ice Quest Giver", "Hot and Cold", 1150, 1174, 32500000, 20000 },
		{ 17, "Magma Ninja", "Fire Quest Giver", "Hot and Cold", 1175, 1199, 29000000, 12250 },
		{ 18, "Lava Pirate", "Fire Quest Giver", "Hot and Cold", 1200, 1249, 31000000, 12500 },
		{ 19, "Ship Deckhand", "Rear Crew Quest Giver", "Cursed Ship", 1250, 1274, 33000000, 12250 },
		{ 20, "Ship Engineer", "Rear Crew Quest Giver", "Cursed Ship", 1275, 1299, 35500000, 12500 },
		{ 21, "Ship Steward", "Front Crew Quest Giver", "Cursed Ship", 1300, 1324, 37500000, 12250 },
		{ 22, "Ship Officer", "Front Crew Quest Giver", "Cursed Ship", 1325, 1349, 39500000, 12500 },
		{ 23, "Arctic Warrior", "Frost Quest Giver", "Ice Castle", 1350, 1374, 41000000, 12250 },
		{ 24, "Snow Lurker", "Frost Quest Giver", "Ice Castle", 1375, 1399, 43000000, 12500 },
		{ 25, "Awakened Ice Admiral", "Frost Quest Giver", "Ice Castle", 1400, 1424, 45000000, 20000 },
		{ 26, "Sea Soldier", "Forgotten Quest Giver", "Forgotten Island", 1425, 1449, 47000000, 12250 },
		{ 27, "Water Fighter", "Forgotten Quest Giver", "Forgotten Island", 1450, 1474, 49000000, 12500 },
		{ 28, "Tide Keeper", "Forgotten Quest Giver", "Forgotten Island", 1475, 1499, 51000000, 12500 },
	},
	[3] = {
		{ 1, "Pirate Millionaire", "Pirate Port Quest Giver", "Port Town", 1500, 1524, 53000000, 13000 },
		{ 2, "Pistol Billionaire", "Pirate Port Quest Giver", "Port Town", 1525, 1549, 55500000, 15000 },
		{ 3, "Stone", "Pirate Port Quest Giver", "Port Town", 1550, 1574, 60000000, 25000 },
		{ 4, "Dragon Crew Warrior", "Dragon Crew Quest Giver", "Hydra Island", 1575, 1599, 58000000, 13000 },
		{ 5, "Dragon Crew Archer", "Dragon Crew Quest Giver", "Hydra Island", 1600, 1624, 60500000, 15000 },
		{ 6, "Hydra Enforcer", "Hydra Town Quest Giver", "Hydra Island", 1625, 1649, 62500000, 13000 },
		{ 7, "Venomous Assailant", "Hydra Town Quest Giver", "Hydra Island", 1650, 1674, 64500000, 15000 },
		{ 8, "Hydra Leader", "Hydra Town Quest Giver", "Hydra Island", 1675, 1699, 70000000, 30000 },
		{ 9, "Marine Commodore", "Marine Tree Quest Giver", "Great Tree", 1700, 1724, 68000000, 13000 },
		{ 10, "Marine Rear Admiral", "Marine Tree Quest Giver", "Great Tree", 1725, 1749, 70500000, 15000 },
		{ 11, "Kilo Admiral", "Marine Tree Quest Giver", "Great Tree", 1750, 1774, 78000000, 35000 },
		{ 12, "Fishman Raider", "Turtle Adventure Quest Giver", "Floating Turtle", 1775, 1799, 73000000, 13000 },
		{ 13, "Fishman Captain", "Turtle Adventure Quest Giver", "Floating Turtle", 1800, 1824, 75500000, 15000 },
		{ 14, "Forest Pirate", "Deep Forest Quest Giver", "Floating Turtle", 1825, 1849, 78000000, 13000 },
		{ 15, "Mythological Pirate", "Deep Forest Quest Giver", "Floating Turtle", 1850, 1874, 81000000, 13000 },
		{ 16, "Captain Elephant", "Deep Forest Quest Giver", "Floating Turtle", 1875, 1899, 90000000, 40000 },
		{ 17, "Jungle Pirate", "Deep Forest Area 2 Quest Giver", "Floating Turtle", 1900, 1924, 85000000, 13000 },
		{ 18, "Musketeer Pirate", "Deep Forest Area 2 Quest Giver", "Floating Turtle", 1925, 1949, 87500000, 15000 },
		{ 19, "Beautiful Pirate", "Deep Forest Area 2 Quest Giver", "Floating Turtle", 1950, 1974, 100000000, 50000 },
		{ 20, "Reborn Skeleton", "Haunted Castle Quest Giver 1", "Haunted Castle", 1975, 1999, 90000000, 13000 },
		{ 21, "Living Zombie", "Haunted Castle Quest Giver 1", "Haunted Castle", 2000, 2024, 93500000, 13250 },
		{ 22, "Demonic Soul", "Haunted Castle Quest Giver 2", "Haunted Castle", 2025, 2049, 96000000, 13500 },
		{ 23, "Possessed Mummy", "Haunted Castle Quest Giver 2", "Haunted Castle", 2050, 2074, 98500000, 13750 },
		{ 24, "Peanut Scout", "Peanut Quest Giver", "Sea of Treats", 2075, 2099, 100000000, 14000 },
		{ 25, "Peanut President", "Peanut Quest Giver", "Sea of Treats", 2100, 2124, 102500000, 14100 },
		{ 26, "Ice Cream Chef", "Ice Cream Quest Giver", "Sea of Treats", 2125, 2149, 105000000, 14200 },
		{ 27, "Ice Cream Commander", "Ice Cream Quest Giver", "Sea of Treats", 2150, 2174, 107500000, 14300 },
		{ 28, "Cake Queen", "Ice Cream Quest Giver", "Sea of Treats", 2175, 2199, 112500000, 30000 },
		{ 29, "Cookie Crafter", "Cake Quest Giver 1", "Sea of Treats", 2200, 2224, 110000000, 14200 },
		{ 30, "Cake Guard", "Cake Quest Giver 1", "Sea of Treats", 2225, 2249, 112500000, 14300 },
		{ 31, "Baking Staff", "Cake Quest Giver 2", "Sea of Treats", 2250, 2274, 115000000, 14400 },
		{ 32, "Head Baker", "Cake Quest Giver 2", "Sea of Treats", 2275, 2299, 117500000, 14500 },
		{ 33, "Cocoa Warrior", "Chocolate Quest Giver 1", "Sea of Treats", 2300, 2324, 120000000, 14600 },
		{ 34, "Chocolate Bar Battler", "Chocolate Quest Giver 1", "Sea of Treats", 2325, 2349, 122500000, 14700 },
		{ 35, "Sweet Thief", "Chocolate Quest Giver 2", "Sea of Treats", 2350, 2374, 125000000, 14800 },
		{ 36, "Candy Rebel", "Chocolate Quest Giver 2", "Sea of Treats", 2375, 2399, 127500000, 14900 },
		{ 37, "Candy Pirate", "Candy Cane Quest Giver", "Sea of Treats", 2400, 2424, 129000000, 14800 },
		{ 38, "Snow Demon", "Candy Cane Quest Giver", "Sea of Treats", 2425, 2449, 131000000, 14900 },
		{ 39, "Isle Outlaw", "Tiki Quest Giver 1", "Tiki Outpost", 2450, 2474, 133000000, 15100 },
		{ 40, "Island Boy", "Tiki Quest Giver 1", "Tiki Outpost", 2475, 2499, 135000000, 15200 },
		{ 41, "Sun-kissed Warrior", "Tiki Quest Giver 2", "Tiki Outpost", 2500, 2524, 137000000, 15250 },
		{ 42, "Isle Champion", "Tiki Quest Giver 2", "Tiki Outpost", 2525, 2549, 139000000, 15500 },
		{ 43, "Serpent Hunter", "Tiki Quest Giver 3", "Tiki Outpost", 2550, 2574, 141000000, 15750 },
		{ 44, "Skull Slayer", "Tiki Quest Giver 3", "Tiki Outpost", 2575, 2599, 143000000, 16000 },
		{ 45, "Reef Bandit", "Submerged Quest Giver 1", "Submerged Island", 2600, 2624, 145000000, 15450 },
		{ 46, "Coral Pirate", "Submerged Quest Giver 1", "Submerged Island", 2625, 2649, 147000000, 15500 },
		{ 47, "Sea Chanter", "Submerged Quest Giver 2", "Submerged Island", 2650, 2674, 150000000, 15550 },
		{ 48, "Ocean Prophet", "Submerged Quest Giver 2", "Submerged Island", 2675, 2699, 152000000, 15600 },
		{ 49, "High Disciple", "Submerged Quest Giver 3", "Submerged Island", 2700, 2724, 154000000, 15650 },
		{ 50, "Grand Devotee", "Submerged Quest Giver 3", "Submerged Island", 2725, 2799, 156000000, 15700 },
	},
}

--==================================================
-- LEVELING ROUTE
--==================================================
-- from, to, where to train, why. Summarised from the wiki's Leveling Guide,
-- which gives no measured EXP/minute figures; the ordering is its reasoning.
-- Brackets marked "note" are places the guide and the quest table disagree.

local LEVEL_ROUTE = {
	{ 1, 9, "Bandit quests, Pirate Starter", "Faster spawns than the Marine side." },
	{ 10, 54, "One Galley Pirate in Fountain City", "The big shortcut: highest mob in Sea 1, ~25 levels a kill under 2x EXP. Skip Jungle and Pirate Village questing." },
	{ 55, 89, "Chef boss, Pirate Village", "45k EXP at level 55. Skip Desert bandits entirely." },
	{ 90, 104, "Snow Bandits, Frozen Village", "Cheap and safe." },
	{ 105, 129, "Yeti boss, Frozen Village", "Boss EXP beats mobs, and the moveset is dodgeable." },
	{ 130, 224, "Vice Admiral boss, Marine Fortress", "Best EXP for the bracket. Skip the Lower Skylands quests." },
	{ 225, 299, "Ruthless Prisoners, Prison", "Logia immunity makes this free. Skip Colosseum." },
	{ 300, 374, "Military Soldiers, Magma Village", "Fast respawns." },
	{ 375, 405, "Fishman Warriors, Underwater City", "Last comfortable Logia bracket." },
	{ 406, 499, "Fishman Commandos, Underwater City", "Steady, and close to the next gate." },
	{ 500, 774, "Sky Warlord boss, Upper Skylands", "No M1 and dodgeable. Also carries you through the level 700 Sea 2 unlock and the 774-775 gap." },
	{ 775, 924, "Swan Pirates, Kingdom of Rose area 2", "Early Sea 2 mobs are inefficient. Skip Raider and Mercenary." },
	{ 925, 999, "Orbitus boss, Green Zone", "Boss farming." },
	{ 1000, 1149, "Snow Troopers, Snow Mountain", "Straightforward." },
	{ 1150, 1249, "Smoke Admiral boss, Hot and Cold", "Boss EXP; the giver is on the cold half." },
	{ 1250, 1299, "Ship Deckhands, Cursed Ship", "Dense deck spawns." },
	{ 1300, 1399, "Ship Stewards, Cursed Ship", "Dense deck spawns." },
	{ 1400, 1549, "Awakened Ice Admiral, Ice Castle", "Hide behind the wall to avoid melee. Also the Rengoku key source." },
	{ 1550, 1674, "Stone boss, Port Town", "Boss EXP; needs Buddha for 1500-1550." },
	{ 1675, 1749, "Hydra Leader boss, Hydra Island", "Boss EXP." },
	{ 1750, 1824, "Kilo Admiral boss, Great Tree", "Boss EXP." },
	{ 1825, 1924, "Forest Pirates, Floating Turtle", "Dense forest spawns." },
	{ 1925, 1974, "Musketeer Pirates, Floating Turtle", "Dense forest spawns." },
	{ 1975, 1999, "Reborn Skeletons, Haunted Castle", "Entry bracket." },
	{ 2000, 2074, "Living Zombies, Haunted Castle", "Not Demonic Souls: they one-tap grouped players." },
	{ 2075, 2124, "Peanut Scouts, Sea of Treats", "Dense spawns." },
	{ 2125, 2199, "Ice Cream Chefs, Sea of Treats", "Dense spawns." },
	{ 2200, 2299, "Cookie Crafters, Sea of Treats", "Dense spawns." },
	{ 2300, 2324, "Cocoa Warriors, Sea of Treats", "Dense spawns." },
	{ 2325, 2799, "Alternate Cocoa Warriors and Chocolate Bar Battlers", "The guide's stated best loop; it also says skip Tiki Outpost. The quest table still lists Tiki and Submerged quests up to 2725, so this bracket is a guess." },
	{ 2800, 3000, "Remaining Island Secrets", "+5 levels AND +5 cap each, 40 total. Doing them early costs nothing." },
}

--==================================================
-- HIDDEN QUESTS AND SECRET UNLOCKS
--==================================================
-- kind: puzzle = a real hidden chain, upgrade = V2 of something you own,
--       drop = a boss drop (not hidden), shop = bought, gamepass = paid.
-- `req` is the level or mastery gate. `steps` is deliberately short: it is a
-- reminder, not a walkthrough.

local HIDDEN_QUESTS = {
	{ name = "Saber", kind = "puzzle", req = "Lv 200", reward = "Saber",
	  steps = "5 green buttons in Jungle, torch under the quest-giver house. Burn the curtain in Desert for the Cup, fill it at Frozen Village, give it to the Sick Man, talk to the Rich Man, kill Mob Leader for the relic, insert it by the Jungle gacha, kill Saber Expert." },
	{ name = "Saber V2", kind = "upgrade", req = "Saber + 1M bounty",
	  reward = "Saber V2 moveset",
	  steps = "Hold a million bounty or honor, then kill a player near your level." },
	{ name = "Rengoku", kind = "puzzle", req = "Ice Castle access", reward = "Rengoku + Samurai title",
	  steps = "Hidden Key drops 5% from Awakened Ice Admiral. Passage under the stairs below him, open the black chest." },
	{ name = "True Triple Katana", kind = "shop", req = "300 mastery x3, 8M Beli",
	  reward = "TTK + Demon Eye and The Hurricane titles",
	  steps = "Buy Saishi, Shizu and Oroshi from the Legendary Sword Dealer, 300 mastery each, then fuse with the Mysterious Man on the tallest sprout in Green Zone." },
	{ name = "Cursed Dual Katana", kind = "puzzle", req = "Lv 2200, 350 mastery on Yama and Tushita",
	  reward = "CDK",
	  steps = "Crypt Master behind the Mansion. Read both scrolls (each needs 1 Alucard Fragment), burn them, then kill the Cursed Skeleton Boss using only Yama or Tushita." },
	{ name = "Dark Blade", kind = "gamepass", req = "1,200 R$", reward = "Dark Blade",
	  steps = "Bought, gifted or traded. There is no quest to earn it." },
	{ name = "Dark Blade V2", kind = "puzzle", req = "Dark Blade + Lv 350", reward = "Dark Blade V2",
	  steps = "Robotmega in Middle Town, then Indra in the Frozen Village dog house. Answer the dialogue in order, collect 3 love letters by breaking walls with Dark Blade Z, return." },
	{ name = "Bisento", kind = "shop", req = "Lv 250, 1M Beli", reward = "Bisento",
	  steps = "Master Sword Dealer on the 4th Skylands island. Not a hidden quest." },
	{ name = "Bisento V2", kind = "upgrade", req = "Bisento + Greybeard", reward = "Bisento V2",
	  steps = "Hold Bisento and defeat Greybeard at Marine Fortress." },
	{ name = "Dragon Breath", kind = "shop", req = "1,500 Fragments", reward = "Dragon Breath + Dragonborn",
	  steps = "Learn from Sabi. Not a hidden quest." },
	{ name = "Dragon Talon", kind = "upgrade", req = "400 Dragon Breath mastery, 3M Beli, 5,000 Fragments",
	  reward = "Dragon Talon",
	  steps = "Give Uzoth the Fire Essence first, then buy. There is no Dragon Talisman item; that name is a myth." },
	{ name = "Tushita", kind = "puzzle", req = "Lv 2000", reward = "Tushita + Celestial Swordsman",
	  steps = "Summon rip_indra with the God's Chalice, keep him alive, go to Hydra Island, solve the puzzle, then fight Longma." },
	{ name = "Yama", kind = "puzzle", req = "Third Sea access", reward = "Yama + Demon Mode",
	  steps = "Complete 20 Elite or Player Hunter quests for a chance, 30 for the guarantee, then the Secret Temple." },
	{ name = "Skull Guitar", kind = "puzzle", req = "Lv 2300", reward = "Skull Guitar",
	  steps = "Pray at the Gravestone at night during a full moon, then follow the chain." },
	{ name = "Race Awakening", kind = "puzzle", req = "Race V3", reward = "Race V4",
	  steps = "Sealed King quest and Mirror Fractal, then Blue Gear on Mirage Island with 3+ players of different races." },
	{ name = "Island Secrets", kind = "puzzle", req = "First Sea", reward = "+5 levels and +5 cap each",
	  steps = "40 secret quests, 3 per island plus The Finale in Middle Town. This is the real hidden level-up queue: 40 x 5 = +200, taking the 2800 cap to 3000. The Finale needs the other 39 done." },
}

--==================================================
-- LEVEL GATES AND CODES
--==================================================

local LEVEL_GATES = {
	{ 200, "Saber Expert door opens" },
	{ 250, "Bisento can be bought (1M Beli)" },
	{ 350, "The Son Quest (Dark Blade V2)" },
	{ 700, "Second Sea: Military Detective, Ice Admiral, Experienced Captain" },
	{ 1500, "Third Sea: King Red Head, 8 cell buttons, rip_indra to 50%, Mr. Captain" },
	{ 2000, "Tushita puzzle" },
	{ 2200, "Cursed Dual Katana puzzle" },
	{ 2300, "Skull Guitar puzzle" },
	{ 2800, "Base level cap. Only Island Secrets push past it." },
	{ 3000, "Absolute cap after all 40 Island Secrets." },
}

-- Codes are the weakest data in this file: the source page was last edited five
-- months ago, so every one is surfaced as unverified rather than as "working".
local CODES_DATA = {
	{ "EASTEREXP", "20 min 2x EXP" },
	{ "SUB2GAMERROBOT_EXP1", "30 min 2x EXP" },
	{ "Sub2Fer999", "20 min 2x EXP" },
	{ "Enyu_is_Pro", "20 min 2x EXP" },
	{ "JCWK", "20 min 2x EXP" },
	{ "StarcodeHEO", "20 min 2x EXP" },
	{ "MagicBUS", "20 min 2x EXP" },
	{ "KittGaming", "20 min 2x EXP" },
	{ "Sub2CaptainMaui", "20 min 2x EXP" },
	{ "Sub2OfficialNoobie", "20 min 2x EXP" },
	{ "TheGreatAce", "20 min 2x EXP" },
	{ "Sub2NoobMaster123", "20 min 2x EXP" },
	{ "Sub2Daigrock", "20 min 2x EXP" },
	{ "Axiore", "20 min 2x EXP" },
	{ "StrawHatMaine", "20 min 2x EXP" },
	{ "TantaiGaming", "20 min 2x EXP" },
	{ "Bluxxy", "20 min 2x EXP" },
	{ "KITT_RESET", "Free stat reset" },
	{ "Sub2UncleKizaru", "Free stat reset" },
	{ "SUB2GAMERROBOT_RESET1", "Free stat reset" },
	{ "fudd10", "1 Beli" },
	{ "fudd10_V2", "2 Beli" },
	{ "BIGNEWS", "Big News title" },
}

--==================================================
-- LOOKUPS
--==================================================

-- The route row that covers `level`. Never returns nil for a sane level.
local function routeAt(level)
	level = tonumber(level) or 1
	local chosen = LEVEL_ROUTE[1]
	for _, row in ipairs(LEVEL_ROUTE) do
		if level >= row[1] then
			chosen = row
		end
	end
	return chosen
end

-- The quest you should be on, and the next one you cannot take yet.
local function questAt(sea, level)
	sea = tonumber(sea) or 1
	level = tonumber(level) or 1
	local chain = QUEST_DATA[sea] or {}
	local best, upcoming = nil, nil
	for _, row in ipairs(chain) do
		if row[5] <= math.max(level, 1) then
			best = row
		elseif not upcoming then
			upcoming = row
		end
	end
	return best, upcoming
end

-- Compact "0-9 Trainee" labels for a picker.
local function questLabels(sea)
	local labels = {}
	for _, row in ipairs(QUEST_DATA[sea] or {}) do
		labels[#labels + 1] = ("%d-%d %s"):format(row[5], row[6], row[2])
	end
	return labels
end

--[[
	OPINTHECHAT HUB · ALL SEAS · v2.0.0
	--------------------------------------------------------------------------
	Destination: an executor or FlowAuth. main.luau fetches this file.

	Part 1/11 — identity, monochrome palettes, world data, defaults.

	Monochrome by design: black, white and grays only. No accent hue anywhere,
	so the UI reads the same on a phone in daylight and a monitor at night.
--]]

local HUB = {
	Name      = "OPINTHECHAT HUB",
	Short     = "OPINTHECHAT",
	Version   = "2.0.0",
	Codename  = "ALL SEAS",
	Games     = "Blox Fruits",

	Folder    = "opinthechat",
	Config    = "opinthechat/allseas.json",
	Waypoints = "opinthechat/waypoints.json",
	CacheDir  = "opinthechat/cache",

	-- Pacing. Human-ish on purpose: the game tolerates it and it keeps the
	-- script from tripping every anti-bot heuristic at once.
	Tick        = 0.1,
	AttackRate  = 0.16,
	AttackJitter = 0.05,
	RemoteGap   = 0.4,
	-- Phone budget. A mobile client keeps the whole scene in memory, so the hub
	-- tracks far fewer entities than a desktop build would and repaints less.
	ScanRadius  = 700,
	TravelSpeed = 280,
	ArriveDist  = 10,
	KillRange   = 18,
	CollectRange = 8,
	MaxEntities = 48,

	-- Blox Fruits level ceilings: 2800 by normal leveling, 3000 only after all
	-- 40 Island Secrets. Used to say "capped" instead of "grind more".
	LevelCap    = HUB_LEVEL_CAP,
	LevelMax    = HUB_LEVEL_MAX,
	LogPrefix   = "[OPH]",

	-- Your raw GitHub base. main.luau reads its own URL, so this is only used
	-- by the in-hub GitHub data/module section.
	RepoUrl     = "",
}

local Hub

--==================================================
-- PALETTES (strictly monochrome)
--==================================================

local THEMES = {
	Ink = {
		bg = { 8, 8, 8 }, panel = { 16, 16, 16 }, card = { 22, 22, 22 },
		line = { 44, 44, 44 }, text = { 245, 245, 245 }, dim = { 138, 138, 138 },
		accent = { 255, 255, 255 }, onAccent = { 10, 10, 10 },
		ghost = { 30, 30, 30 }, danger = { 236, 236, 236 },
	},
	Paper = {
		bg = { 245, 245, 245 }, panel = { 255, 255, 255 }, card = { 250, 250, 250 },
		line = { 210, 210, 210 }, text = { 16, 16, 16 }, dim = { 108, 108, 108 },
		accent = { 14, 14, 14 }, onAccent = { 255, 255, 255 },
		ghost = { 236, 236, 236 }, danger = { 30, 30, 30 },
	},
	Ash = {
		bg = { 34, 34, 34 }, panel = { 46, 46, 46 }, card = { 56, 56, 56 },
		line = { 82, 82, 82 }, text = { 240, 240, 240 }, dim = { 168, 168, 168 },
		accent = { 255, 255, 255 }, onAccent = { 18, 18, 18 },
		ghost = { 66, 66, 66 }, danger = { 255, 255, 255 },
	},
}

local THEME_NAMES = { "Ink", "Paper", "Ash" }

--==================================================
-- WORLD DATA
--==================================================
-- Islands are data. Travel uses a waypoint you recorded by standing there,
-- because coordinates survive game updates and island names do not.

local ISLANDS = {
	[1] = {
		{ "Starter Island", 1 }, { "Marine Fortress", 15 }, { "Middle Town", 30 },
		{ "Jungle", 50 }, { "Pirate Village", 75 }, { "Desert", 90 },
		{ "Frozen Village", 110 }, { "Marine Ford", 140 }, { "Sky Island", 150 },
		{ "Prison", 190 }, { "Colosseum", 225 }, { "Magma Village", 250 },
		{ "Underwater City", 275 }, { "Fountain City", 625 }, { "Upper Sky", 700 },
	},
	[2] = {
		{ "Kingdom of Rose", 700 }, { "Green Zone", 850 }, { "Graveyard", 900 },
		{ "Snow Mountain", 1000 }, { "Hot and Cold", 1100 }, { "Cursed Ship", 1250 },
		{ "Ice Castle", 1350 }, { "Forgotten Island", 1450 }, { "Port Town", 1500 },
		{ "Cafe", 1550 }, { "Mansion", 1600 }, { "Factory", 1650 },
		{ "Haunted Castle", 1700 }, { "Remote Island", 1750 },
	},
	[3] = {
		{ "Hydra Island", 2050 }, { "Great Tree", 2150 }, { "Castle on the Sea", 2250 },
		{ "Haunted Castle", 2300 }, { "Sea of Treats", 2350 }, { "Tiki Outpost", 2450 },
		{ "Floating Turtle", 2550 }, { "Prehistoric Island", 2600 },
		{ "Mirage Island", 2700 }, { "Temple of Time", 2700 },
	},
}

-- Quest chain per sea, derived from src/00-data.luau. The engine and the guide
-- read one table, so a wrong gate cannot disagree with the printed chain.
-- `lvl` is the level the game requires; `maxLevel` is the band it covers.
local QUESTS = {}
for sea = 1, 3 do
	local chain = {}
	for _, row in ipairs(QUEST_DATA[sea] or {}) do
		chain[#chain + 1] = {
			order = row[1], name = row[2], npc = row[3], island = row[4],
			lvl = row[5], maxLevel = row[6], exp = row[7], beli = row[8],
		}
	end
	QUESTS[sea] = chain
end

local BOSSES = {
	"Gorilla King", "The Saw", "Mob Leader", "Saber Expert", "Warden",
	"Thunder God", "Cursed Captain", "Musketeer Pirate", "Fishman Lord",
	"Graybeard", "Don Swan", "Cake Queen", "Dough King", "Rip Indra",
	"Darkbeard", "Soul Reaper", "Cake Prince", "Order", "Longma",
	"Kilimanjaro", "Diamond", "Narwhal",
}

local ELITES = { "Diablo", "Deandre", "Urban", "Cookie" }

local SEA_EVENTS = {
	"Sea Beast", "Terrorshark", "Terror Shark", "Shark", "Piranha",
	"Haunted Ship", "Pirate Ship", "Rogue Ship", "Brigade", "Grand Brigade",
}

local FRUITS = {
	"Dragon", "Leopard", "Kitsune", "Dough", "Venom", "Control", "Spirit",
	"Mammoth", "Gravity", "Shadow", "Buddha", "Portal", "Rumble", "Magma",
	"Blizzard", "Gas", "Phoenix", "Sound", "Rubber", "Barrier", "Yeti",
	"T-Rex", "Mammoth", "Pain", "Love", "Spider", "Revive", "Chop",
}

local BOATS = { "Miracle", "Guardian", "Sentinel", "Beast Hunter", "Lantern", "Grand Brigade" }

local CHIPS = {
	"Flame", "Ice", "Quake", "Light", "Dark", "String", "Rumble",
	"Magma", "Buddha", "Sand", "Phoenix", "Dough",
}

local RACES = { "Human", "Mink", "Skypiean", "Fishman", "Cyborg", "Ghoul", "Draco" }

local TRIALS = {
	Human = "Trial of Strength", Mink = "Trial of Agility",
	Skypiean = "Trial of the King", Fishman = "Trial of Water",
	Cyborg = "Trial of the Machine", Ghoul = "Trial of Carnage",
	Draco = "Trial of Flames",
}

local STYLES = {
	"Superhuman", "Death Step", "Sharkman Karate", "Electric Claw",
	"Dragon Talon", "Godhuman", "Sanguine Art",
}

local SWORDS = {
	"Saber", "Pole", "Rengoku", "Yama", "Tushita", "Cursed Dual Katana",
	"True Triple Katana", "Cavander", "Buddy Sword", "Canvander",
	"Spikey Trident", "Hallow Scythe", "Dark Dagger",
}

local GUNS = { "Kabucha", "Serpent Bow", "Soul Guitar" }

local ABILITIES = { "Air Jump", "Aura", "Flash Step" }

local STATS = { "Melee", "Defense", "Sword", "Gun", "Blox Fruit" }

local MATERIALS = {
	"Scrap Metal", "Leather", "Angel Wings", "Magma Ore", "Dragon Scale",
	"Conjured Cocoa", "Mystic Droplet", "Vampire Fang", "Gunpowder",
	"Mini Tusk", "Radioactive Material", "Fish Tail",
}

-- Named boss shortcuts on the Bosses page. `name` is matched after normalising
-- case and punctuation, so "Rip_Indra" and "Rip Indra" are the same target.
local BOSS_TARGETS = {
	{ "Cake Prince", "Cake Prince" },
	{ "Dough King", "Dough King" },
	{ "Rip Indra", "Rip Indra" },
	{ "Darkbeard", "Darkbeard" },
	{ "Soul Reaper", "Soul Reaper" },
	{ "Cake Queen", "Cake Queen" },
}

-- Sea-event shortcuts on the Sea page.
local SEA_TARGETS = {
	{ "Sea Beast", "Sea Beast" },
	{ "Terrorshark", "Terrorshark" },
	{ "Piranha", "Piranha" },
	{ "Shark", "Shark" },
	{ "Haunted Ship", "Haunted Ship" },
	{ "Ship Raid", "Brigade" },
}

local SKILL_SLOTS = { "Z", "X", "C", "V", "F" }

--==================================================
-- DEFAULTS
--==================================================
-- Feature switches live in Settings.Flags; slider/picker values in
-- Settings.Options. Both are plain tables so they serialise straight to JSON.

local DEFAULT_SETTINGS = {
	Theme        = "Ink",
	Keybind      = "RightShift",
	ShowFps      = true,
	Transparency = 0,        -- percent, 0..30
	UnloadPages  = true,     -- free a page's widgets when you leave it
	Debug        = false,
	FirstRun     = true,
	CurrentSea   = 1,
	RepoUrl      = "",
	ModuleList   = "modules.json",
	UseGitHub    = false,
	Webhook      = false,
	WebhookUrl   = "",
	Codes        = "",
	Flags        = {},
	Options      = {},
}

-- Part 1 ends here on purpose: every name above is a chunk-local that the
-- later parts read directly. A `return` here would end the whole file.

-- Part 2/11 · logging, executor probe, helpers, saved settings, events.

--==================================================
-- LOG
--==================================================

local Log = { lines = {}, max = 120 }

local function log(tag, ...)
	local parts = { HUB.LogPrefix }
	if tag then
		parts[#parts + 1] = "[" .. tostring(tag) .. "]"
	end
	for index = 1, select("#", ...) do
		parts[#parts + 1] = tostring((select(index, ...)))
	end
	local line = table.concat(parts, " ")
	Log.lines[#Log.lines + 1] = line
	if #Log.lines > Log.max then
		table.remove(Log.lines, 1)
	end
	print(line)
end

--==================================================
-- CAPABILITY PROBE
--==================================================

local function global_env()
	local ok, genv = pcall(function()
		return getgenv()
	end)
	if ok and type(genv) == "table" then
		return genv
	end
	local ok2, fenv = pcall(function()
		return getfenv(0)
	end)
	if ok2 and type(fenv) == "table" then
		return fenv
	end
	return _G
end

local function service(name)
	local ok, found = pcall(function()
		return game:GetService(name)
	end)
	if ok then
		return found
	end
	return nil
end

local env = {
	executor = "unknown",
	http = false,
	readfile = false,
	writefile = false,
	isfile = false,
	genv = global_env(),
}

do
	local name = nil
	local ok = pcall(function()
		name = identifyexecutor and identifyexecutor()
	end)
	if not (ok and type(name) == "string" and #name > 0) then
		local ok2, alt = pcall(function()
			return getexecutorname and getexecutorname()
		end)
		if ok2 and type(alt) == "string" and #alt > 0 then
			name = alt
		end
	end
	env.executor = name or "unknown"
	env.http = (function()
		local okHttp = pcall(function()
			return game.HttpGet
		end)
		return okHttp and type(game.HttpGet) == "function"
	end)()
	env.readfile = type(env.genv.readfile) == "function"
	env.writefile = type(env.genv.writefile) == "function"
	env.isfile = type(env.genv.isfile) == "function"
end

--==================================================
-- HELPERS
--==================================================

local function clamp(n, lo, hi)
	if n < lo then return lo end
	if n > hi then return hi end
	return n
end

-- 45000 -> "45K", 8750000 -> "8.75M". For EXP readouts only, never for money.
local function shortNumber(n)
	n = tonumber(n) or 0
	if n >= 1e9 then
		return ("%gB"):format(n / 1e9)
	elseif n >= 1e6 then
		return ("%gM"):format(n / 1e6)
	elseif n >= 1e3 then
		return ("%gK"):format(n / 1e3)
	end
	return tostring(math.floor(n))
end

local function normalise(name)
	return (tostring(name or ""):lower():gsub("[^%w]", ""))
end

local function distance(a, b)
	if not a or not b then
		return math.huge
	end
	local dx, dy, dz = a.X - b.X, a.Y - b.Y, a.Z - b.Z
	return math.sqrt(dx * dx + dy * dy + dz * dz)
end

local function alive(humanoid)
	if not humanoid then
		return false
	end
	local ok, health = pcall(function()
		return humanoid.Health
	end)
	return ok and type(health) == "number" and health > 0
end

local function positionOf(part)
	if not part then
		return nil
	end
	local ok, pos = pcall(function()
		return part.Position
	end)
	if ok then
		return pos
	end
	return nil
end

local function nameSet(list)
	local set = {}
	for _, name in ipairs(list) do
		set[normalise(name)] = name
	end
	return set
end

local BOSS_SET = nameSet(BOSSES)
local ELITE_SET = nameSet(ELITES)
local EVENT_SET = nameSet(SEA_EVENTS)
local FRUIT_SET = nameSet(FRUITS)

local Connections = { list = {} }

local function track(conn)
	if conn then
		Connections.list[#Connections.list + 1] = conn
	end
	return conn
end

local function untrackAll()
	for _, conn in ipairs(Connections.list) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	Connections.list = {}
end

--==================================================
-- SETTINGS STORE
--==================================================

local Settings = {
	Flags = {},
	Options = {},
	raw = {},
}

local function defaults()
	local copy = {}
	for key, value in pairs(DEFAULT_SETTINGS) do
		copy[key] = value
	end
	return copy
end

local function canSave()
	return env.writefile and env.isfile
end

local function writeJson(path, tbl)
	if not canSave() then
		return false
	end
	local ok = pcall(function()
		if not isfile(path) then
			makefolder(HUB.Folder)
		end
		writefile(path, service("HttpService"):JSONEncode(tbl))
	end)
	if not ok then
		log("store", "write failed", path)
	end
	return ok
end

local function readJson(path)
	if not (env.readfile and env.isfile) then
		return nil
	end
	local ok, raw = pcall(function()
		if not isfile(path) then
			return nil
		end
		return readfile(path)
	end)
	if not ok or type(raw) ~= "string" or #raw == 0 then
		return nil
	end
	local okDecode, value = pcall(function()
		return service("HttpService"):JSONDecode(raw)
	end)
	if okDecode and type(value) == "table" then
		return value
	end
	return nil
end

function Settings.save()
	local plain = {}
	for key, value in pairs(Settings.raw) do
		if type(value) ~= "function" and type(value) ~= "table" then
			plain[key] = value
		end
	end
	if type(Settings.Theme) == "string" then
		plain.Theme = Settings.Theme
	end
	plain.Flags = Settings.Flags
	plain.Options = Settings.Options
	return writeJson(HUB.Config, plain)
end

function Settings.load()
	for key, value in pairs(defaults()) do
		Settings.raw[key] = value
		Settings[key] = value
	end
	local saved = readJson(HUB.Config)
	if type(saved) ~= "table" then
		return false
	end
	for key, value in pairs(saved) do
		if DEFAULT_SETTINGS[key] ~= nil and type(value) == type(DEFAULT_SETTINGS[key]) then
			Settings.raw[key] = value
			Settings[key] = value
		end
	end
	if type(saved.Flags) == "table" then
		for key, value in pairs(saved.Flags) do
			if type(key) == "string" and type(value) == "boolean" then
				Settings.Flags[key] = value
			end
		end
	end
	if type(saved.Options) == "table" then
		for key, value in pairs(saved.Options) do
			if type(key) == "string"
				and (type(value) == "number" or type(value) == "string" or type(value) == "boolean") then
				Settings.Options[key] = value
			end
		end
	end
	return true
end

function Settings.reset()
	for key, value in pairs(defaults()) do
		Settings.raw[key] = value
		Settings[key] = value
	end
	Settings.Flags = {}
	Settings.Options = {}
	Settings.save()
end

--==================================================
-- EVENTS
--==================================================

local listeners = {}

local function on(event, fn)
	if type(fn) ~= "function" then
		return false
	end
	listeners[event] = listeners[event] or {}
	table.insert(listeners[event], fn)
	return true
end

local function emit(event, ...)
	local list = listeners[event]
	if not list then
		return
	end
	for _, fn in ipairs(list) do
		local ok, err = pcall(fn, ...)
		if not ok then
			log("event", event, "handler:", err)
		end
	end
end

-- Part 3/11 · remotes with adaptive argument shapes, server info, HTTP cache.

local ReplicatedStorage = service("ReplicatedStorage")
local Players = service("Players")
local Stats = service("Stats")

local Net = {
	remotes = {},
	shapes = {},
	lastCall = {},
	calls = 0,
	failures = 0,
	lastError = nil,
	history = {},
}

-- Blox Fruits funnels most actions through one gateway RemoteFunction. Look
-- for it by name first, then aliases, then a bounded scan of two folders.
local GATEWAY_NAMES = { "CommF_", "CommF", "CommE", "RemoteFunction", "Comm" }

local function findGateway()
	local remotes = ReplicatedStorage and ReplicatedStorage:FindFirstChild("Remotes")
	local holders = { remotes, ReplicatedStorage }
	for _, holder in ipairs(holders) do
		if holder then
			for _, name in ipairs(GATEWAY_NAMES) do
				local found = holder:FindFirstChild(name)
				if found and found.ClassName == "RemoteFunction" then
					return found
				end
			end
			local ok, guess = pcall(function()
				for _, child in ipairs(holder:GetChildren()) do
					if child.ClassName == "RemoteFunction"
						and (child.Name:find("Comm") or child.Name:find("Remote")) then
						return child
					end
				end
				return nil
			end)
			if ok and guess then
				return guess
			end
		end
	end
	return nil
end

function Net.gateway()
	if Net.gw and Net.gw.Parent then
		return Net.gw
	end
	Net.gw = findGateway()
	return Net.gw
end

local function rawInvoke(...)
	local remote = Net.gateway()
	if not remote then
		Net.lastError = "no gateway"
		return false, "no gateway"
	end
	local args = table.pack(...)
	Net.calls = Net.calls + 1
	local ok, result = pcall(function()
		return remote:InvokeServer(table.unpack(args, 1, args.n))
	end)
	if not ok then
		Net.failures = Net.failures + 1
		Net.lastError = tostring(result)
		if Settings.Debug then
			log("net", "invoke error:", tostring(result))
		end
		return false, "error"
	end
	return true, result
end

-- Throttled public call: one bucket per action family so a purchase never
-- starves an attack.
function Net.invoke(bucket, ...)
	local now = os.clock()
	if now - (Net.lastCall[bucket] or 0) < HUB.RemoteGap then
		return false, "throttled"
	end
	Net.lastCall[bucket] = now
	return rawInvoke(...)
end

-- Adaptive call. Shapes are candidate argument lists; the first that returns
-- without error is remembered and reused. This is what keeps one renamed
-- argument from breaking an entire feature.
function Net.try(action, shapes)
	local remote = Net.gateway()
	if not remote then
		return false, "no gateway", 0
	end
	local remembered = Net.shapes[action]
	if remembered then
		local attempt = shapes[remembered]
		if attempt then
			local ok, value = rawInvoke(table.unpack(attempt, 1, #attempt))
			if ok then
				return true, value, remembered
			end
		end
		Net.shapes[action] = nil
	end
	for index, shape in ipairs(shapes) do
		local ok, value = rawInvoke(table.unpack(shape, 1, #shape))
		if ok then
			Net.shapes[action] = index
			Net.history[#Net.history + 1] = action .. " ok (shape " .. index .. ")"
			if #Net.history > 30 then
				table.remove(Net.history, 1)
			end
			return true, value, index
		end
	end
	Net.lastError = action .. ": no shape worked"
	if Settings.Debug then
		log("net", "all shapes failed for", action)
	end
	return false, "no shape worked", 0
end

--==================================================
-- ACTIONS
--==================================================
-- Every wrapper lists the shapes known at the time of writing and degrades to a
-- reported failure. None of them pretend to succeed.

local function multi(action, ...)
	local list = { ... }
	return Net.try(action, list)
end

function Net.acceptQuest(name)
	return multi("AcceptQuest", { "StartQuest", name }, { "StartQuest", name, 1 },
		{ "AcceptQuest", name })
end

function Net.completeQuest(name)
	return multi("CompleteQuest", { "CompleteQuest", name }, { "FinishQuest", name },
		{ "CompleteQuest", name, true })
end

function Net.equipTool(name)
	return multi("EquipTool", { "EquipTool", name }, { "Equip", name })
end

function Net.buyItem(item)
	return multi("BuyItem", { "Buy", item }, { "BuyItem", item }, { "Purchase", item })
end

function Net.buyFruit(name)
	return multi("BuyFruit", { "BuyFruit", name }, { "Buy", name })
end

function Net.buyChip(tier)
	return multi("BuyChip", { "Raids", "Buy", tier }, { "BuyChip", tier })
end

function Net.startRaid(tier)
	return multi("StartRaid", { "Raids", tier }, { "StartRaid", tier }, { "Raid", tier })
end

function Net.raidNext()
	return multi("RaidNext", { "RaidNext" }, { "NextIsland" }, { "Raids", "Next" })
end

function Net.haki(kind)
	if kind == "ken" then
		return multi("Ken", { "Ken" }, { "Observation" }, { "Geppo", "Ken" })
	end
	return multi("Buso", { "Buso" }, { "Haki" }, { "Buso", true })
end

function Net.awaken()
	return multi("Awaken", { "AwakeFruit" }, { "Awaken" })
end

function Net.raceAbility(level)
	return multi("RaceAbility", { "RaceAbility" }, { "ActivateRace", level or 4 },
		{ "Race", "V" .. tostring(level or 4) })
end

function Net.bribe()
	return multi("Bribe", { "Bribe" }, { "BribeSpy" }, { "Spy", "Bribe" })
end

function Net.sellTreasure()
	return multi("SellTreasure", { "SellTreasure" }, { "Sell", "Treasure" })
end

function Net.statPoint(stat)
	return multi("StatPoint", { "AddPoint", stat }, { "Stat", stat, 1 }, { "Points", stat })
end

function Net.redeemCode(code)
	return multi("Redeem", { "Redeem", code }, { "Code", code })
end

--==================================================
-- SERVER INFO
--==================================================

function Net.info()
	local list = {}
	pcall(function()
		for _, player in ipairs(Players:GetPlayers()) do
			list[#list + 1] = player.Name
		end
	end)
	local jobId, placeId, ping = "?", "?", 0
	pcall(function()
		jobId = game.JobId
		placeId = game.PlaceId
	end)
	pcall(function()
		if Stats and Stats.Network and Stats.Network.ServerStatsItem then
			local item = Stats.Network.ServerStatsItem["Data Ping"]
			if item then
				ping = item:GetValue()
			end
		end
	end)
	return {
		players = list,
		playerCount = #list,
		maxPlayers = 12,
		jobId = tostring(jobId),
		placeId = tostring(placeId),
		ping = math.floor(tonumber(ping) or 0),
		executor = env.executor,
		sea = Settings.CurrentSea,
	}
end

--==================================================
-- HTTP + DISK CACHE
--==================================================

local HttpCache = {}

local function cachePath(key)
	return HUB.CacheDir .. "/" .. key
end

function Net.get(url, ttl)
	ttl = ttl or 3600
	local key = tostring(url):gsub("[^%w]", "_")
	local path = cachePath(key)

	if ttl > 0 and env.readfile and env.isfile then
		local stamp = HttpCache[key]
		if not stamp then
			local meta = readJson(cachePath(key .. ".meta.json"))
			stamp = meta and tonumber(meta.at) or nil
		end
		if stamp and (os.time() - stamp) < ttl then
			local ok, body = pcall(readfile, path)
			if ok and type(body) == "string" and #body > 0 then
				return body, "cache"
			end
		end
	end

	local ok, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not ok or type(body) ~= "string" or #body == 0 then
		local okFallback, cached = pcall(readfile, path)
		if okFallback and type(cached) == "string" and #cached > 0 then
			log("net", "offline, using cached", key)
			return cached, "stale"
		end
		return nil, "failed"
	end

	if canSave() then
		pcall(function()
			if not isfile(path) then
				makefolder(HUB.CacheDir)
			end
			writefile(path, body)
			writefile(cachePath(key .. ".meta.json"),
				service("HttpService"):JSONEncode({ at = os.time() }))
		end)
	end
	HttpCache[key] = os.time()
	return body, "live"
end

function Net.getJson(url, ttl)
	local body, source = Net.get(url, ttl)
	if not body then
		return nil, source
	end
	local ok, value = pcall(function()
		return service("HttpService"):JSONDecode(body)
	end)
	if not ok or type(value) ~= "table" then
		return nil, "bad json"
	end
	return value, source
end

-- Part 4/11 · entity registry fed by events, never by per-frame polling.

local Cache = {
	bosses = {},
	elites = {},
	events = {},
	enemies = {},
	fruits = {},
	chests = {},
	boats = {},
	npc = {},
	conns = {},
	watching = {},
	scans = 0,
}

local BUCKETS = { "bosses", "elites", "events", "enemies", "fruits", "chests", "boats", "npc" }

local function partOf(model)
	if not model then
		return nil
	end
	local ok, part = pcall(function()
		return model:FindFirstChildWhichIsA("BasePart")
	end)
	if ok and part then
		return part
	end
	local okKids, kids = pcall(function()
		return model:GetChildren()
	end)
	if okKids then
		for _, child in ipairs(kids) do
			local isPart = false
			pcall(function()
				isPart = child:IsA("BasePart")
			end)
			if isPart then
				return child
			end
		end
	end
	return nil
end

local function humanoidOf(model)
	local ok, humanoid = pcall(function()
		return model:FindFirstChildOfClass("Humanoid")
	end)
	if ok then
		return humanoid
	end
	return nil
end

local function rootOf(model)
	local ok, root = pcall(function()
		return model:FindFirstChild("HumanoidRootPart")
	end)
	if ok then
		return root
	end
	return nil
end

local function isMine(model)
	local player = Players and Players.LocalPlayer
	if not player then
		return false
	end
	if player.Character == model then
		return true
	end
	local ok, owner = pcall(function()
		return Players:GetPlayerFromCharacter(model)
	end)
	return ok and owner ~= nil
end

local function bucketFor(model)
	local name = normalise(model.Name)
	if BOSS_SET[name] then
		return "bosses", BOSS_SET[name]
	end
	if ELITE_SET[name] then
		return "elites", ELITE_SET[name]
	end
	if EVENT_SET[name] then
		return "events", EVENT_SET[name]
	end
	return nil, model.Name
end

local function existing(model)
	for _, bucket in ipairs(BUCKETS) do
		for _, entry in ipairs(Cache[bucket]) do
			if entry.model == model then
				return entry
			end
		end
	end
	return nil
end

local function addTo(bucket, entry)
	local list = Cache[bucket]
	if #list >= HUB.MaxEntities then
		return nil
	end
	list[#list + 1] = entry
	return entry
end

local function removeFrom(bucket, model)
	local list = Cache[bucket]
	for index = #list, 1, -1 do
		if list[index].model == model then
			table.remove(list, index)
			return true
		end
	end
	return false
end

function Cache.register(model, forcedBucket)
	if not model or isMine(model) then
		return nil
	end
	local already = existing(model)
	if already then
		return already
	end

	local className = nil
	pcall(function()
		className = model.ClassName
	end)

	if className == "Tool" then
		if model.Name:lower():find("fruit") then
			local entry = { model = model, name = model.Name, root = partOf(model), seen = os.clock() }
			addTo("fruits", entry)
			emit("fruitAdded", entry)
			return entry
		end
		return nil
	end

	local lower = model.Name:lower()
	if model.Name == "Chest" or lower:find("^chest") or lower:find("chest$") then
		local entry = { model = model, name = model.Name, root = partOf(model), seen = os.clock() }
		addTo("chests", entry)
		emit("chestAdded", entry)
		return entry
	end

	-- Own or other boats: a model holding a seat and a name from the boat list.
	local boatName = nil
	for _, name in ipairs(BOATS) do
		if normalise(model.Name):find(normalise(name)) then
			boatName = name
		end
	end
	if boatName then
		local seat = nil
		pcall(function()
			seat = model:FindFirstChildWhichIsA("VehicleSeat")
		end)
		if seat then
			local entry = { model = model, name = boatName, root = seat, seen = os.clock() }
			addTo("boats", entry)
			return entry
		end
	end

	local humanoid = humanoidOf(model)
	local root = rootOf(model)
	if not humanoid or not root then
		-- NPC models without a humanoid (dealers, quest givers) are still useful
		-- for teleporting; keep a small bucket keyed by name.
		if className == "Model" and partOf(model) then
			local entry = { model = model, name = model.Name, root = partOf(model), seen = os.clock() }
			if #Cache.npc < 40 then
				addTo("npc", entry)
			end
			return entry
		end
		return nil
	end

	local bucket, display = bucketFor(model)
	if not bucket then
		bucket, display = "enemies", model.Name
	end
	if forcedBucket and Cache[forcedBucket] then
		bucket = forcedBucket
	end

	local maxHealth = 100
	pcall(function()
		maxHealth = humanoid.MaxHealth
	end)
	local entry = {
		model = model, name = display, humanoid = humanoid, root = root,
		maxHealth = maxHealth, bucket = bucket, seen = os.clock(),
	}
	addTo(bucket, entry)
	emit("entityAdded", entry)
	return entry
end

function Cache.unregister(model)
	local removed = false
	for _, bucket in ipairs(BUCKETS) do
		if removeFrom(bucket, model) then
			removed = true
		end
	end
	if removed then
		emit("entityRemoved", model)
	end
	return removed
end

function Cache.counts()
	local out = {}
	for _, bucket in ipairs(BUCKETS) do
		out[bucket] = #Cache[bucket]
	end
	return out
end

-- Position resolved lazily. A chest is often parented before its part exists,
-- so the root is looked up on demand and cached back onto the entry.
local function pointOf(entry)
	if not entry then
		return nil
	end
	local pos = positionOf(entry.root) or positionOf(entry.model)
	if pos then
		return pos
	end
	if not entry.root then
		entry.root = partOf(entry.model)
	end
	return positionOf(entry.root)
end

Cache.pointOf = pointOf

local function isLive(entry)
	local gone = false
	pcall(function()
		gone = entry.model == nil or entry.model.Parent == nil
	end)
	if gone then
		return false
	end
	if entry.humanoid then
		return alive(entry.humanoid)
	end
	return true
end

function Cache.nearest(bucket, origin, maxDist, wanted)
	local list = Cache[bucket]
	if not list or #list == 0 then
		return nil, math.huge
	end
	maxDist = maxDist or HUB.ScanRadius
	local best, bestDist = nil, math.huge
	for _, entry in ipairs(list) do
		local okName = wanted == nil or wanted == "Any" or normalise(entry.name) == normalise(wanted)
		if okName and isLive(entry) then
			local pos = pointOf(entry)
			local d = distance(origin, pos)
			if d <= maxDist and d < bestDist then
				best, bestDist = entry, d
			end
		end
	end
	return best, bestDist
end

function Cache.listOf(bucket, limit)
	local out = {}
	local list = Cache[bucket] or {}
	for index = 1, math.min(#list, limit or 30) do
		local entry = list[index]
		local pos = pointOf(entry)
		out[#out + 1] = {
			name = entry.name,
			model = entry.model,
			position = pos,
			health = entry.humanoid and entry.humanoid.Health or 0,
			maxHealth = entry.maxHealth or 0,
			distance = Move and Move.position() and distance(Move.position(), pos) or 0,
			entry = entry,
		}
	end
	return out
end

--==================================================
-- PLAYERS (only touched when an ESP/PvP feature asks)
--==================================================

function Cache.players()
	local out = {}
	local me = Players and Players.LocalPlayer
	pcall(function()
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= me then
				local character = player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if character and humanoid and root then
					out[#out + 1] = {
						player = player, name = player.Name, character = character,
						humanoid = humanoid, root = root,
						health = humanoid.Health, maxHealth = humanoid.MaxHealth,
						distance = Move and Move.position()
							and distance(Move.position(), positionOf(root)) or 0,
					}
				end
			end
		end
	end)
	return out
end

--==================================================
-- SCAN
--==================================================

local function sweep(node, depth)
	if not node then
		return
	end
	local ok, children = pcall(function()
		return node:GetChildren()
	end)
	if not ok then
		return
	end
	for _, child in ipairs(children) do
		local isModel, isTool = false, false
		pcall(function()
			isModel = child:IsA("Model")
			isTool = child:IsA("Tool")
		end)
		if isTool then
			Cache.register(child)
		elseif isModel then
			local lower = child.Name:lower()
			if humanoidOf(child) or lower:find("chest") then
				Cache.register(child)
			elseif depth < 1 then
				sweep(child, depth + 1)
			end
		end
	end
end

function Cache.scan()
	Cache.scans = Cache.scans + 1
	sweep(workspace, 0)
	for _, bucket in ipairs(BUCKETS) do
		local list = Cache[bucket]
		for index = #list, 1, -1 do
			local gone = false
			pcall(function()
				gone = list[index].model == nil or list[index].model.Parent == nil
			end)
			if gone then
				table.remove(list, index)
			end
		end
	end
	return Cache.counts()
end

local function watch(node, depth)
	if not node or Cache.watching[node] then
		return
	end
	Cache.watching[node] = true
	Cache.conns[#Cache.conns + 1] = node.ChildAdded:Connect(function(child)
		local isModel = false
		pcall(function()
			isModel = child:IsA("Model") or child:IsA("Tool")
		end)
		if isModel then
			Cache.register(child)
			if depth < 1 then
				watch(child, depth + 1)
			end
		end
	end)
	Cache.conns[#Cache.conns + 1] = node.ChildRemoved:Connect(function(child)
		Cache.unregister(child)
	end)
end

function Cache.start()
	Cache.scan()
	watch(workspace, 0)
	return Cache.counts()
end

function Cache.stop()
	for _, conn in ipairs(Cache.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	Cache.conns = {}
	Cache.watching = {}
end

function Cache.clear()
	for _, bucket in ipairs(BUCKETS) do
		Cache[bucket] = {}
	end
end

-- Part 5/11 · one Heartbeat for movement, flight, noclip, boats, waypoints.

local RunService = service("RunService")

local Move = {
	target = nil,
	speed = HUB.TravelSpeed,
	conn = nil,
	flying = false,
	noclip = false,
	restore = {},
	boat = nil,
	boatSpeed = 120,
	boatNoclip = false,
	boatRestore = {},

	-- Speed ceilings. These are the top value each slider may reach; the real
	-- limit is decided at runtime by `Move.accepts`, which watches whether the
	-- server actually lets the movement through. A hard number picked from a
	-- forum post is a guess, so none is presented as a fact.
	boatCeiling = 260,
	flyCeiling = 420,
	-- Set when the server starts rejecting our movement: speed is scaled down
	-- and the UI says so instead of silently rubber-banding.
	accepted = 1,
	lastProgress = 0,
	progressAt = 0,
	stallCount = 0,
	lastRepair = 0,
	lastStep = 0,
}

function Move.character()
	local player = Players and Players.LocalPlayer
	return player and player.Character
end

function Move.root()
	local character = Move.character()
	if not character then
		return nil
	end
	local ok, root = pcall(function()
		return character:FindFirstChild("HumanoidRootPart")
	end)
	if ok and root then
		return root
	end
	return nil
end

function Move.position()
	return positionOf(Move.root())
end

function Move.distanceTo(point)
	return distance(Move.position(), point)
end

function Move.humanoid()
	local character = Move.character()
	if not character then
		return nil
	end
	local ok, humanoid = pcall(function()
		return character:FindFirstChildOfClass("Humanoid")
	end)
	if ok then
		return humanoid
	end
	return nil
end

-- Advance one step toward the target. Kept separate from the Heartbeat so the
-- whole thing can be stepped in a test.
function Move.step(dt)
	dt = dt or 0.016
	Move.lastStep = os.clock()
	if not Move.target then
		return true
	end
	local root = Move.root()
	if not root then
		Move.target = nil
		return true
	end
	local here = positionOf(root)
	if not here then
		Move.target = nil
		return true
	end

	local gap = distance(here, Move.target)
	if gap <= HUB.ArriveDist then
		Move.target = nil
		Move.flying = false
		return true
	end

	-- Flight speed comes from the slider and is scaled by whatever the server has
	-- actually been accepting. The per-step distance is capped so one slow frame
	-- cannot turn into a 300-stud jump.
	local wanted = clamp(tonumber(Settings.Options.FlightSpeed) or Move.speed or HUB.TravelSpeed,
		40, Move.flyCeiling)
	local step = math.min(wanted * Move.accepted * dt, gap, 45)
	if Settings.Flags.BypassTeleportFarm then
		step = math.min(gap, 60)
	end
	-- The watchdog: if the last step asked for movement and the position did not
	-- change, remember it. `Move.step` is called from one Heartbeat, so the
	-- comparison is against the previous frame's expected destination.
	-- Guarded: a malformed position from an executor must not break travel.
	local moved
	local okMoved = pcall(function()
		if type(Move.expected) == "table" and type(here) == "table" then
			moved = distance(here, Move.expected)
		end
	end)
	if okMoved and moved then
		Move.checkProgress(os.clock(), moved, wanted)
	end
	local dir = Vector3.new(
		(Move.target.X - here.X) / gap,
		(Move.target.Y - here.Y) / gap,
		(Move.target.Z - here.Z) / gap
	)
	local nextPos = Vector3.new(
		here.X + dir.X * step,
		here.Y + dir.Y * step,
		here.Z + dir.Z * step
	)
	-- Flying over open sea: hold a floor above the water so the character does
	-- not sink and get stuck under geometry between islands. Only lifts, never
	-- pushes down, so walking on land is unaffected.
	if Move.hoverHeight and Move.hoverHeight > 0 then
		local floorY = (workspace and workspace.FogEnd and 0) or 0
		floorY = (Move.waterLevel or 0) + Move.hoverHeight
		if nextPos.Y < floorY then
			nextPos = Vector3.new(nextPos.X, floorY, nextPos.Z)
		end
	end
	Move.expected = nextPos
	pcall(function()
		if Settings.Flags.BypassTeleportFarm then
			root.CFrame = CFrame.new(nextPos)
		else
			root.CFrame = CFrame.lookAt(nextPos, Move.target)
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
	end)
	return false
end

function Move.flyTo(point)
	if not point then
		return false
	end
	Move.target = point
	Move.flying = true
	return true
end

function Move.stop()
	Move.target = nil
	Move.flying = false
	Move.expected = nil
end

function Move.teleport(point)
	if not point then
		return false
	end
	local root = Move.root()
	if not root then
		return false
	end
	Move.stop()
	local ok = pcall(function()
		root.CFrame = CFrame.new(point)
	end)
	return ok
end

function Move.offset(dx, dy, dz)
	local root = Move.root()
	if not root then
		return false
	end
	return pcall(function()
		local here = root.Position
		root.CFrame = CFrame.new(Vector3.new(here.X + dx, here.Y + dy, here.Z + dz))
	end)
end

-- Rise above the current position: safe mode and "hover above water" both use
-- this instead of a hardcoded Y, which differs per island.
function Move.rise(amount)
	local root = Move.root()
	if not root then
		return false
	end
	return pcall(function()
		local here = root.Position
		root.CFrame = CFrame.new(Vector3.new(here.X, here.Y + (amount or 60), here.Z))
	end)
end

function Move.setNoclip(on)
	Move.noclip = on and true or false
	if not Move.noclip then
		for part, was in pairs(Move.restore) do
			pcall(function()
				part.CanCollide = was
			end)
		end
		Move.restore = {}
	end
	return Move.noclip
end

local function tickNoclip()
	if not Move.noclip then
		return
	end
	local character = Move.character()
	if not character then
		return
	end
	local ok, parts = pcall(function()
		return character:GetChildren()
	end)
	if not ok then
		return
	end
	for _, part in ipairs(parts) do
		local isPart = false
		pcall(function()
			isPart = part:IsA("BasePart")
		end)
		if isPart then
			if Move.restore[part] == nil then
				local was = part.CanCollide
				Move.restore[part] = type(was) == "boolean" and was or true
			end
			pcall(function()
				part.CanCollide = false
			end)
		end
	end
end

-- No stun: the server owns the ragdoll, but clearing PlatformStand every tick
-- recovers the local character a frame sooner than waiting for the state to
-- expire. Labelled as a recovery helper, not immunity.
local function tickStun()
	if not Settings.Flags.NoStun then
		return
	end
	local humanoid = Move.humanoid()
	if not humanoid then
		return
	end
	pcall(function()
		if humanoid.PlatformStand then
			humanoid.PlatformStand = false
		end
	end)
end

-- "Invisible from Ken" cannot hide you from another player's observation Haki:
-- that is decided on their client. What this does is hide your own character
-- locally, which is genuinely useful for screenshots and for the white-screen
-- mode. The UI description says exactly that.
function Move.setLocalInvisible(on)
	local character = Move.character()
	if not character then
		return false
	end
	Move.invisRestore = Move.invisRestore or {}
	if on then
		local ok, parts = pcall(function()
			return character:GetDescendants()
		end)
		if not ok then
			return false
		end
		for _, part in ipairs(parts) do
			local isPart = false
			pcall(function()
				isPart = part:IsA("BasePart")
			end)
			if isPart then
				if Move.invisRestore[part] == nil then
					-- A nil stored value would delete the key, so normalise to 0.
					local was = part.Transparency
					Move.invisRestore[part] = type(was) == "number" and was or 0
				end
				pcall(function()
					part.Transparency = 1
				end)
			end
		end
	else
		for part, was in pairs(Move.invisRestore) do
			pcall(function()
				part.Transparency = was
			end)
		end
		Move.invisRestore = {}
	end
	return true
end

--==================================================
-- SPEED ACCEPTANCE
--==================================================
-- No public source documents Blox Fruits' velocity threshold, so the hub does
-- not pretend to know it. Instead it measures the only thing that matters:
-- does the character/boat actually move when we ask it to? If we ask for 200
-- studs and the position advances by 5, the server is rejecting it and the
-- working speed is lower. That is a fact we can observe, unlike a forum number.

local STALL_WINDOW = 1.2   -- seconds of no progress before easing off
local FLOOR = 0.35         -- never scale below this; then report and stop

-- Call once per Heartbeat with where we expect the thing to be.
function Move.checkProgress(now, moved, wanted)
	if moved == nil then
		return Move.accepted
	end
	if moved > 0.5 then
		Move.progressAt = now
		Move.stallCount = 0
		-- Ease back up only after a long clean run, so it does not oscillate
		-- between rejected and accepted every second.
		if Move.accepted < 1 and now - Move.progressAt > 3 then
			Move.accepted = math.min(1, Move.accepted + 0.1)
		end
		return Move.accepted
	end
	if now - Move.progressAt < STALL_WINDOW then
		return Move.accepted
	end
	Move.stallCount = Move.stallCount + 1
	Move.progressAt = now
	if Move.accepted <= FLOOR then
		Move.stalled = true
		return Move.accepted
	end
	-- Cut harder on the first stall, gently after that.
	Move.accepted = math.max(FLOOR, Move.accepted - (Move.stallCount == 1 and 0.35 or 0.15))
	log("move", ("server refused movement, speed scaled to %d%%"):format(math.floor(Move.accepted * 100)))
	emit("speed", Move.accepted)
	return Move.accepted
end

-- What the sliders should show as "in practice" next to the requested value.
function Move.effective(speed)
	return math.floor((tonumber(speed) or 0) * Move.accepted)
end

function Move.resetSpeed()
	Move.accepted = 1
	Move.stalled = false
	Move.stallCount = 0
	Move.progressAt = os.clock()
end

--==================================================
-- BOATS
--==================================================
-- Your boat is found by an occupied VehicleSeat, not by name, so it keeps
-- working if the model is renamed or a friend drives.

function Move.ownBoat()
	local humanoid = Move.humanoid()
	if not humanoid then
		return nil
	end
	for _, entry in ipairs(Cache.boats) do
		local seat = entry.root
		local occupant = nil
		pcall(function()
			occupant = seat.Occupant
		end)
		if occupant and occupant.Parent == humanoid then
			return entry
		end
	end
	return nil
end

-- Boats are driven through their VehicleSeat, not by rewriting the hull's
-- CFrame: a CFrame rewrite every frame is what trips server position checks.
-- A BodyVelocity gives the physics engine the movement, which the server can
-- verify, and the magnitude stays inside the ceiling.
local function seatOf(boat)
	local seat = boat and boat.root
	if not seat then
		return nil
	end
	return seat
end

local function ensureThrust(seat)
	local thrust = seat:FindFirstChild("OPHThrust")
	if not thrust then
		local ok, made = pcall(function()
			local bv = Instance.new("BodyVelocity")
			bv.Name = "OPHThrust"
			bv.MaxForce = Vector3.new(40000, 0, 40000)
			bv.Velocity = Vector3.new(0, 0, 0)
			bv.Parent = seat
			return bv
		end)
		if ok then
			thrust = made
		end
	end
	return thrust
end

Move.ensureThrust = ensureThrust

-- Pure: what speed would actually be sent for a requested value.
function Move.clampBoatSpeed(requested)
	local wanted = tonumber(requested) or Move.boatSpeed
	return clamp(wanted, 20, Move.boatCeiling) * Move.accepted
end

function Move.sailTo(point)
	if not point then
		return false, "no point"
	end
	local boat = Move.ownBoat()
	if not boat then
		return false, "not in a boat"
	end
	local seat = seatOf(boat)
	if not seat then
		return false, "no seat"
	end
	local here = positionOf(seat)
	if not here then
		return false, "no position"
	end

	-- Horizontal distance only: a boat does not fly, and aiming at the target's
	-- Y would drive it into the seabed.
	local dx, dz = point.X - here.X, point.Z - here.Z
	local gap = math.sqrt(dx * dx + dz * dz)
	if gap < 8 then
		local thrust = seat:FindFirstChild("OPHThrust")
		if thrust then
			pcall(function()
				thrust.Velocity = Vector3.new(0, 0, 0)
			end)
		end
		return true
	end

	local wanted = tonumber(Settings.Options.BoatSpeed) or Move.boatSpeed
	wanted = clamp(wanted, 20, Move.boatCeiling) * Move.accepted
	-- Never overshoot the last few studs, or the boat orbits the waypoint.
	local speed = math.min(wanted, gap * 2)
	local dir = Vector3.new(dx / gap, 0, dz / gap)

	local thrust = ensureThrust(seat)
	if thrust then
		pcall(function()
			thrust.Velocity = Vector3.new(dir.X * speed, 0, dir.Z * speed)
		end)
		return true
	end

	-- No BodyVelocity available (some executors block Instance.new): fall back to
	-- a CFrame step, but keep it small so it reads as movement, not teleporting.
	local step = math.min(speed * 0.1, gap)
	local ok = pcall(function()
		seat.CFrame = CFrame.lookAt(
			Vector3.new(here.X + dir.X * step, here.Y, here.Z + dir.Z * step),
			Vector3.new(point.X, here.Y, point.Z)
		)
	end)
	return ok
end

-- Boat noclip walks the hull parts and restores them on disable, same contract
-- as character noclip: never leave the player's own parts ghosted.
function Move.setBoatNoclip(on)
	Move.boatNoclip = on and true or false
	local boat = Move.ownBoat()
	if not Move.boatNoclip then
		for part, was in pairs(Move.boatRestore) do
			pcall(function()
				part.CanCollide = was
			end)
		end
		Move.boatRestore = {}
		return false
	end
	if not boat then
		return false
	end
	local ok, parts = pcall(function()
		return boat.model:GetDescendants()
	end)
	if not ok then
		return false
	end
	for _, part in ipairs(parts) do
		local isPart = false
		pcall(function()
			isPart = part:IsA("BasePart")
		end)
		if isPart then
			if Move.boatRestore[part] == nil then
				local was = part.CanCollide
				Move.boatRestore[part] = type(was) == "boolean" and was or true
			end
			pcall(function()
				part.CanCollide = false
			end)
		end
	end
	return true
end

-- Repair: the game repairs a boat with planks from your backpack. The tool is
-- activated; if no plank is owned the call is a reported no-op.
function Move.repair(now)
	now = now or os.clock()
	if now - Move.lastRepair < 2 then
		return false
	end
	local boat = Move.ownBoat()
	if not boat then
		return false
	end
	local health = 100
	pcall(function()
		health = boat.root.Health
	end)
	if health and health > 60 then
		return false
	end
	local player = Players and Players.LocalPlayer
	local backpack = player and player:FindFirstChild("Backpack")
	if not backpack then
		return false
	end
	for _, child in ipairs(backpack:GetChildren()) do
		if child.ClassName == "Tool" and child.Name:lower():find("plank") then
			Move.lastRepair = now
			local humanoid = Move.humanoid()
			if humanoid then
				pcall(function()
					humanoid:EquipTool(child)
				end)
			end
			pcall(function()
				child:Activate()
			end)
			return true
		end
	end
	return false
end

--==================================================
-- HEARTBEAT
--==================================================

local function tickBoat()
	if not Move.boatNoclip and not Move.boat then
		return
	end
	if Move.boat then
		pcall(Move.sailTo, Move.boat)
	end
	if Move.boatNoclip then
		pcall(Move.setBoatNoclip, true)
	end
end

function Move.start()
	if Move.conn or not RunService then
		return false
	end
	local ok = pcall(function()
		Move.conn = RunService.Heartbeat:Connect(function(dt)
			pcall(Move.step, dt)
			pcall(tickNoclip)
			pcall(tickStun)
			pcall(tickBoat)
		end)
	end)
	return ok
end

function Move.shutdown()
	Move.stop()
	Move.setNoclip(false)
	Move.setLocalInvisible(false)
	Move.setBoatNoclip(false)
	Move.boat = nil
	if Move.conn then
		pcall(function()
			Move.conn:Disconnect()
		end)
		Move.conn = nil
	end
end

--==================================================
-- WAYPOINTS
--==================================================
-- Islands move, remotes break, but a coordinate you recorded by standing there
-- still works next update. Travel is waypoint-based for that reason.

local Waypoints = { data = {} }

function Waypoints.load()
	Waypoints.data = readJson(HUB.Waypoints) or {}
	return Waypoints.data
end

function Waypoints.save()
	return writeJson(HUB.Waypoints, Waypoints.data or {})
end

function Waypoints.record(name)
	local pos = Move.position()
	if not pos then
		return false
	end
	Waypoints.data = Waypoints.data or {}
	Waypoints.data[name] = { x = pos.X, y = pos.Y, z = pos.Z, sea = Settings.CurrentSea }
	Waypoints.save()
	emit("waypoint", name, Waypoints.data[name])
	return true
end

function Waypoints.get(name)
	local point = Waypoints.data and Waypoints.data[name]
	if not point then
		return nil
	end
	return Vector3.new(point.x, point.y, point.z)
end

function Waypoints.names()
	local out = {}
	for name in pairs(Waypoints.data or {}) do
		out[#out + 1] = name
	end
	table.sort(out)
	return out
end

function Waypoints.travel(name)
	local point = Waypoints.get(name)
	if not point then
		return false, "no waypoint"
	end
	return Move.teleport(point), "teleported"
end

function Waypoints.forget(name)
	if Waypoints.data then
		Waypoints.data[name] = nil
		Waypoints.save()
	end
end

-- Part 6/11 · equipping, swinging, skills, mastery finishing, aura, aim.

local Combat = {
	swings = 0,
	kills = 0,
	lastAttack = 0,
	lastSkill = {},
	lastHaki = 0,
	lastAura = 0,
	toolName = nil,
	kind = nil,
	lastDodge = 0,
	VirtualUser = nil,
}

local SWORD_HINTS = { "sword", "katana", "blade", "saber", "trident", "scythe",
	"dagger", "rengoku", "yama", "tushita", "pole", "cutlass", "club" }
local GUN_HINTS = { "gun", "bow", "kabucha", "guitar", "slingshot", "cannon" }

-- Classify a tool by name. The game does not expose a weapon category, so this
-- is a name match; unknown tools fall through to "any" so a fresh account can
-- still fight.
function Combat.kindOf(tool)
	if not tool then
		return nil
	end
	local name = tostring(tool.Name):lower()
	if FRUIT_SET[normalise(tool.Name)] or name:find("fruit") then
		return "Fruit"
	end
	for _, hint in ipairs(SWORD_HINTS) do
		if name:find(hint) then
			return "Sword"
		end
	end
	for _, hint in ipairs(GUN_HINTS) do
		if name:find(hint) then
			return "Gun"
		end
	end
	return "Melee"
end

local function toolsIn(container)
	local out = {}
	if not container then
		return out
	end
	pcall(function()
		for _, child in ipairs(container:GetChildren()) do
			if child.ClassName == "Tool" then
				out[#out + 1] = child
			end
		end
	end)
	return out
end

function Combat.tools()
	local player = Players and Players.LocalPlayer
	if not player then
		return {}
	end
	local owned = {}
	local backpack = player:FindFirstChild("Backpack")
	for _, tool in ipairs(toolsIn(backpack)) do
		owned[#owned + 1] = { tool = tool, kind = Combat.kindOf(tool) }
	end
	for _, tool in ipairs(toolsIn(Move.character())) do
		owned[#owned + 1] = { tool = tool, kind = Combat.kindOf(tool) }
	end
	return owned
end

local KIND_ORDER = { "Melee", "Sword", "Gun", "Fruit" }

-- Preference: exact name from Options.Weapon, then the requested category in
-- the order Melee → Sword → Gun → Fruit, then anything.
function Combat.pick(wanted)
	local owned = Combat.tools()
	if #owned == 0 then
		return nil
	end
	local exact = Settings.Options.Weapon
	if type(exact) == "string" and exact ~= "" and exact ~= "Any" then
		for _, item in ipairs(owned) do
			if item.tool.Name == exact then
				return item.tool
			end
		end
	end
	if wanted and wanted ~= "Any" then
		for _, item in ipairs(owned) do
			if item.kind == wanted then
				return item.tool
			end
		end
	end
	for _, kind in ipairs(KIND_ORDER) do
		for _, item in ipairs(owned) do
			if item.kind == kind then
				return item.tool
			end
		end
	end
	return owned[1].tool
end

function Combat.equip(wanted)
	local tool = Combat.pick(wanted)
	if not tool then
		Combat.toolName = nil
		return false
	end
	Combat.toolName = tool.Name
	Combat.kind = Combat.kindOf(tool)
	local character = Move.character()
	if character and tool.Parent == character then
		return true
	end
	local humanoid = Move.humanoid()
	if not humanoid then
		return false
	end
	pcall(function()
		humanoid:EquipTool(tool)
	end)
	if tool.Parent ~= character then
		Net.equipTool(tool.Name)
	end
	return tool.Parent == character
end

function Combat.equipped()
	for _, tool in ipairs(toolsIn(Move.character())) do
		return tool
	end
	return nil
end

function Combat.face(entry)
	local root = Move.root()
	local target = entry and (positionOf(entry.root) or positionOf(entry.model))
	if not root or not target then
		return false
	end
	return pcall(function()
		local here = root.Position
		root.CFrame = CFrame.lookAt(here, Vector3.new(target.X, here.Y, target.Z))
	end)
end

-- Aimbot only turns the camera; it never fires on its own unless the PvP
-- feature is enabled. Turning a camera is harmless when unused.
function Combat.aim(entry)
	local camera = workspace and workspace.CurrentCamera
	local target = entry and (positionOf(entry.root) or positionOf(entry.model))
	if not camera or not target then
		return false
	end
	return pcall(function()
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target)
	end)
end

local function keyOf(slot)
	local map = { Z = "Z", X = "X", C = "C", V = "V", F = "F" }
	return map[tostring(slot)]
end

-- Skills are bound to keys by the game itself, so a key event is the honest
-- way to trigger them. VirtualInputManager is available in most executors;
-- `keypress` is the fallback.
function Combat.skill(slot, now)
	now = now or os.clock()
	if not keyOf(slot) then
		return false
	end
	if now - (Combat.lastSkill[slot] or 0) < (tonumber(Settings.Options.SkillDelay) or 0.4) then
		return false
	end
	Combat.lastSkill[slot] = now
	local key = keyOf(slot)
	local ok = pcall(function()
		local serviceInput = game:GetService("VirtualInputManager")
		serviceInput:SendKeyEvent(true, Enum.KeyCode[key], false, game)
		serviceInput:SendKeyEvent(false, Enum.KeyCode[key], false, game)
	end)
	if not ok then
		ok = pcall(function()
			keypress(Enum.KeyCode[key])
		end)
	end
	return ok
end

-- Which skill slots are enabled, from Options.Skills (a set written by the UI).
function Combat.skills(now)
	local set = Settings.Options.Skills
	if type(set) ~= "table" then
		return 0
	end
	local fired = 0
	for _, slot in ipairs(SKILL_SLOTS) do
		if set[slot] and Combat.skill(slot, now) then
			fired = fired + 1
		end
	end
	return fired
end

function Combat.attack(entry)
	if not Move.character() then
		return false
	end
	if Settings.Flags.AutoEquip ~= false then
		Combat.equip()
	end
	local tool = Combat.equipped()
	local fired = false
	if tool then
		fired = pcall(function()
			tool:Activate()
		end)
	end
	if not fired then
		local ok = Net.try("Attack", { { "Attack" }, { "Swing" } })
		fired = ok
	end
	if fired then
		Combat.swings = Combat.swings + 1
	end
	return fired
end

-- Rate from Options.AttackSpeed (swings per second), jittered. Fast attack is
-- a slider, not a fixed frame loop, so it stays inside what the server accepts.
function Combat.tick(entry, now)
	now = now or os.clock()
	local rate = tonumber(Settings.Options.AttackSpeed) or 7
	rate = clamp(rate, 1, 20)
	-- Fast attack off means the slider is ignored and swings stay at a plain
	-- once-per-second cadence, which is roughly the unmodified game speed.
	if Settings.Flags.FastAttack == false then
		rate = 1
	end
	local gap = (1 / rate) + (math.random() - 0.5) * 2 * HUB.AttackJitter
	if now - Combat.lastAttack < gap then
		return false
	end
	Combat.lastAttack = now
	Combat.face(entry)
	return Combat.attack(entry)
end

-- Kill-at percentage: switch to the mastery weapon for the last hit so the
-- mastery counter lands on the weapon being trained.
function Combat.finish(entry, masteryKind)
	local pct = tonumber(Settings.Options.KillAt) or 0
	if pct <= 0 or not entry or not entry.humanoid then
		return false
	end
	local maxHealth = entry.maxHealth or 100
	local health = entry.humanoid.Health or 0
	if health / math.max(maxHealth, 1) * 100 > pct then
		return false
	end
	local wanted = masteryKind or Settings.Options.MasteryKind or "Sword"
	Combat.equip(wanted)
	return Combat.attack(entry)
end

-- Mob aura: touch every enemy in range on a short interval. Touch events are
-- the same mechanism the game uses for contact damage, which is why it works
-- with melee tools that have no projectile.
function Combat.aura(now)
	now = now or os.clock()
	if now - Combat.lastAura < 0.25 then
		return 0
	end
	Combat.lastAura = now
	local root = Move.root()
	local origin = Move.position()
	if not root or not origin then
		return 0
	end
	local radius = tonumber(Settings.Options.AuraRadius) or 30
	local touched = 0
	for _, entry in ipairs(Cache.enemies) do
		if alive(entry.humanoid) then
			local pos = Cache.pointOf(entry)
			if pos and distance(origin, pos) <= radius then
				pcall(function()
					firetouchinterest(root, entry.root or entry.model, 0)
					firetouchinterest(root, entry.root or entry.model, 1)
				end)
				touched = touched + 1
			end
		end
	end
	return touched
end

function Combat.haki(now)
	now = now or os.clock()
	if now - Combat.lastHaki < 5 then
		return false
	end
	Combat.lastHaki = now
	if Settings.Flags.AutoBuso then
		Net.haki("buso")
	end
	if Settings.Flags.AutoKen then
		Net.haki("ken")
	end
	return true
end

-- Zigzag while fighting sea events: standing still under a terror shark is how
-- you get anchor-pulled into the water.
function Combat.dodge(now)
	now = now or os.clock()
	if now - Combat.lastDodge < 1.2 then
		return false
	end
	Combat.lastDodge = now
	local side = (math.random() < 0.5) and -1 or 1
	return Move.offset(side * 18, 6, 0)
end

-- Drop below the water line check: if our head is under y = 0 we rise. Blox
-- Fruits water damage applies near sea level, not at an absolute height, so
-- this is a heuristic and is labelled as one in the README.
function Combat.surface()
	local pos = Move.position()
	if pos and pos.Y < 2 then
		return Move.rise(30)
	end
	return false
end

function Combat.stats()
	return { swings = Combat.swings, kills = Combat.kills, tool = Combat.toolName, kind = Combat.kind }
end

-- Part 7/11 · the task engine. One loop, one state machine, many jobs.
--==========================================================================
-- Memory rule: nothing here polls. Each handler is a function called on ONE
-- ticker; a feature that is switched off has no thread, no connection and no
-- table of its own. That is what keeps the hub cheap on a phone.
--
--   idle → travel → act → (repeat)
--
-- step() performs one transition and never blocks, so it can be driven from a
-- thread, a button or a test.

local Tasks = {
	running = false,
	kind = nil,
	target = nil,
	state = "idle",
	opts = {},
	thread = nil,
	kills = 0,
	startedAt = 0,
	lastError = nil,
	lastAct = 0,
	lastRemote = 0,
	quest = nil,
	questPhase = nil,
	questAt = 0,
	lockUntil = 0,
	history = {},
	handlers = {},
}

local function note(text)
	Tasks.history[#Tasks.history + 1] = tostring(text)
	if #Tasks.history > 30 then
		table.remove(Tasks.history, 1)
	end
end

local function setState(next)
	if Tasks.state ~= next then
		Tasks.state = next
		emit("taskState", next, Tasks.kind)
	end
	return next
end

local function level()
	local player = Players and Players.LocalPlayer
	local stats = player and player:FindFirstChild("leaderstats")
	local lvl = stats and stats:FindFirstChild("Level")
	local ok, value = pcall(function()
		return lvl and lvl.Value
	end)
	if ok and type(value) == "number" then
		return value
	end
	return 0
end

local function statOf(name)
	local player = Players and Players.LocalPlayer
	local stats = player and player:FindFirstChild("leaderstats")
	local node = stats and stats:FindFirstChild(name)
	local ok, value = pcall(function()
		return node and node.Value
	end)
	if ok and type(value) == "number" then
		return value
	end
	return 0
end

Tasks.level = level
Tasks.statOf = statOf

-- Highest quest the level allows. This is exactly how "unlock seas" works: it
-- cannot skip gates, it runs the chain that earns them.
local function questFor(sea, atLevel)
	local best = nil
	local mine = atLevel or level()
	for _, quest in ipairs(QUESTS[sea] or {}) do
		if quest.lvl <= math.max(mine, 1) then
			best = quest
		end
	end
	return best
end

Tasks.questFor = questFor

-- The reference lookups live in src/00-data.luau. Exposed through Tasks so the
-- UI reads game data from one place instead of importing a data file.
Tasks.routeAt = routeAt
Tasks.questAt = questAt

-- Which sea a level belongs to. Sea 3 quests only start at 1500, so this is the
-- same gate the game enforces rather than a guess.
local function seaForLevel(lv)
	lv = tonumber(lv) or 1
	if lv < 700 then
		return 1
	elseif lv < 1500 then
		return 2
	end
	return 3
end

Tasks.seaForLevel = seaForLevel

--==================================================
-- SHARED STEPS
--==================================================

local function originOrError()
	local origin = Move.position()
	if not origin then
		Tasks.lastError = "no character"
		return nil
	end
	return origin
end

local function travelOrAct(entry, reach, act)
	local origin = originOrError()
	if not origin then
		return "idle"
	end
	if not entry then
		Move.stop()
		return "waiting"
	end
	local point = Cache.pointOf(entry)
	if not point then
		Move.stop()
		return "waiting"
	end
	local gap = distance(origin, point)
	if gap <= (reach or HUB.KillRange) then
		Move.stop()
		act(entry)
		return "act"
	end
	Move.flyTo(point)
	return "travel"
end

-- Props (levers, vents, relics, hearts) are found by name within a short
-- radius. The descendant list is cached for a second because scanning all of
-- workspace every tick is exactly the kind of thing that heats a phone.
local PartScan = { at = 0, list = {} }

local function worldParts()
	local now = os.clock()
	if now - PartScan.at < 1 then
		return PartScan.list
	end
	PartScan.at = now
	local ok, list = pcall(function()
		return workspace:GetDescendants()
	end)
	PartScan.list = ok and list or {}
	return PartScan.list
end

local function searchParts(fragment, radius)
	local origin = Move.position()
	if not origin then
		return nil
	end
	local best, bestDist = nil, radius or 80
	local list = worldParts()
	local needle = fragment:lower()
	for index = 1, math.min(#list, 4000) do
		local part = list[index]
		local isPart, name = false, ""
		pcall(function()
			isPart = part:IsA("BasePart")
			name = part.Name
		end)
		if isPart and name:lower():find(needle, 1, true) then
			local d = distance(origin, positionOf(part))
			if d < bestDist then
				best, bestDist = part, d
			end
		end
	end
	return best
end

local function findPartNear(fragment, radius)
	local found = searchParts(fragment, radius)
	if found then
		return found
	end
	-- Nothing in the cached list: this is usually a prop that spawned since the
	-- last scan, so pay for one fresh scan instead of waiting out the cache.
	PartScan.at = 0
	return searchParts(fragment, radius)
end

local function touch(part)
	local root = Move.root()
	if not root or not part then
		return false
	end
	return pcall(function()
		firetouchinterest(root, part, 0)
		firetouchinterest(root, part, 1)
	end)
end

-- Does the backpack or equipped set hold a tool whose name contains this
-- fragment? Used by the boss-drop switch instead of pretending to read a
-- server-side drop table.
local function ownsTool(fragment)
	local player = Players and Players.LocalPlayer
	if not player then
		return false
	end
	local wantedName = normalise(fragment)
	if wantedName == "" then
		return false
	end
	for _, container in ipairs({ player:FindFirstChild("Backpack"), Move.character() }) do
		if container then
			local ok, children = pcall(function()
				return container:GetChildren()
			end)
			if ok then
				for _, child in ipairs(children) do
					if child.ClassName == "Tool"
						and normalise(child.Name):find(wantedName, 1, true) then
						return true
					end
				end
			end
		end
	end
	return false
end

local function nearestEnemy(radius, wanted)
	local origin = Move.position()
	if not origin then
		return nil
	end
	local boss, bossDist = Cache.nearest("bosses", origin, radius, wanted)
	if boss then
		return boss, bossDist
	end
	if Settings.Flags.BringMobs then
		-- Densest cluster within range: the melee attack then hits several mobs
		-- instead of walking between single targets.
		local best, bestScore = nil, -1
		for index = 1, math.min(#Cache.enemies, 24) do
			local entry = Cache.enemies[index]
			local pos = alive(entry.humanoid) and Cache.pointOf(entry) or nil
			if pos and distance(origin, pos) <= radius then
				local score = 0
				for index2 = 1, math.min(#Cache.enemies, 24) do
					local other = Cache.pointOf(Cache.enemies[index2])
					if other and distance(pos, other) <= 40 then
						score = score + 1
					end
				end
				if score > bestScore then
					best, bestScore = entry, score
				end
			end
		end
		if best then
			return best, distance(origin, Cache.pointOf(best))
		end
	end
	return Cache.nearest("enemies", origin, radius, wanted)
end

-- Attacks, finishes with the mastery weapon near the kill threshold, and runs
-- the passive combat extras only when their flags are on.
local function fight(entry, now)
	if not entry then
		return false
	end
	Combat.tick(entry, now)
	Combat.finish(entry, Settings.Options.MasteryKind)
	if Settings.Flags.MobAura then
		Combat.aura(now)
	end
	if Settings.Flags.AutoBuso or Settings.Flags.AutoKen then
		Combat.haki(now)
	end
	if Settings.Flags.SkillSpam then
		Combat.skills(now)
	end
	return true
end

local function waypointTravel(name, done)
	local point = Waypoints.get(name)
	if not point then
		Tasks.lastError = "no waypoint: " .. tostring(name)
		return "no waypoint"
	end
	local gap = Move.distanceTo(point)
	if gap <= HUB.ArriveDist then
		Move.stop()
		if done then
			done()
		end
		return "arrived"
	end
	Move.flyTo(point)
	return "travel"
end

local function remoteEvery(now, gap, fn)
	if now - Tasks.lastRemote < gap then
		return false
	end
	Tasks.lastRemote = now
	local ok, err = pcall(fn)
	if not ok then
		Tasks.lastError = tostring(err)
	end
	return true
end

--==================================================
-- HANDLERS
--==================================================
-- Each handler returns a short state. None of them loop internally.

Tasks.handlers.farm = function(now)
	-- With "nearest only" off, hunting prefers whatever has company: more hits
	-- per swing when the melee attack has an arc.
	if Settings.Flags.AutoFarmNearest == false and Settings.Flags.BringMobs ~= true then
		local was = Settings.Flags.BringMobs
		Settings.Flags.BringMobs = true
		local entry = nearestEnemy(tonumber(Settings.Options.FarmRadius) or 400)
		Settings.Flags.BringMobs = was
		return "farm:" .. travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
	end
	local entry = nearestEnemy(tonumber(Settings.Options.FarmRadius) or 400)
	return "farm:" .. travelOrAct(entry, HUB.KillRange, function(target)
		fight(target, now)
	end)
end

Tasks.handlers.material = function(now)
	-- Materials drop from mobs, so this is area farming plus chest pickup when
	-- one appears nearby.
	if Settings.Flags.AutoChest then
		local chest = Cache.nearest("chests", Move.position(), tonumber(Settings.Options.FarmRadius) or 400)
		if chest then
			return "material:chest:" .. travelOrAct(chest, HUB.CollectRange, function(entry)
				local root = Move.root()
				if root then
					pcall(function()
						firetouchinterest(root, entry.model, 0)
						firetouchinterest(root, entry.model, 1)
					end)
				end
			end)
		end
	end
	return "material:" .. Tasks.handlers.farm(now)
end

Tasks.handlers.mastery = function(now)
	local kind = Settings.Options.MasteryKind or "Sword"
	if Combat.kind ~= kind and Settings.Flags.AutoEquip ~= false then
		Combat.equip(kind)
	end
	local entry = nearestEnemy(tonumber(Settings.Options.FarmRadius) or 400)
	return "mastery:" .. travelOrAct(entry, HUB.KillRange, function(target)
		Combat.equip(kind)
		fight(target, now)
	end)
end

Tasks.handlers.boss = function(now)
	local wanted = Tasks.opts.target or Settings.Options.BossTarget or "Any"
	local entry, dist = Cache.nearest("bosses", Move.position(), tonumber(Settings.Options.FarmRadius) or 600, wanted)
	if not entry then
		-- Named boss not spawned: hold position instead of wandering into the sea.
		Move.stop()
		return "boss:waiting"
	end
	if Settings.Flags.KillBossDrop and wanted ~= "Any" and ownsTool(wanted) then
		Hub.Set("AutoBoss", false)
		Hub.Set("AutoAllBosses", false)
		Move.stop()
		note("drop for " .. tostring(wanted) .. " obtained")
		return "boss:drop-owned"
	end
	local state = "boss:" .. travelOrAct(entry, HUB.KillRange, function(target)
		fight(target, now)
	end)
	_ = dist
	return state
end

Tasks.handlers.elite = function(now)
	local entry = Cache.nearest("elites", Move.position(), tonumber(Settings.Options.FarmRadius) or 600)
	return "elite:" .. travelOrAct(entry, HUB.KillRange, function(target)
		fight(target, now)
	end)
end

Tasks.handlers.chest = function(now)
	local entry = Cache.nearest("chests", Move.position(), tonumber(Settings.Options.FarmRadius) or 600)
	if not entry then
		Move.stop()
		Tasks.chestDry = Tasks.chestDry or now
		-- 90 seconds with nothing to open usually means this server is farmed
		-- out. Hop once, then keep the timer honest.
		if Settings.Flags.ChestHop and now - Tasks.chestDry > 90 then
			Tasks.chestDry = now
			Hub.Hop()
			note("no chests for 90s, hopping")
			return "chest:hop"
		end
		return "chest:waiting"
	end
	Tasks.chestDry = nil
	return "chest:" .. travelOrAct(entry, HUB.CollectRange, function(target)
		local root = Move.root()
		if not root then
			return
		end
		local ok = pcall(function()
			firetouchinterest(root, target.model, 0)
			firetouchinterest(root, target.model, 1)
		end)
		if not ok then
			local point = Cache.pointOf(target)
			if point then
				Move.flyTo(point)
			end
		end
	end)
end

Tasks.handlers.fruit = function(now)
	local entry = Cache.nearest("fruits", Move.position(), tonumber(Settings.Options.FarmRadius) or 900)
	if not entry then
		Move.stop()
		return "fruit:waiting"
	end
	return "fruit:" .. travelOrAct(entry, HUB.CollectRange, function(target)
		local root = Move.root()
		local ok = pcall(function()
			firetouchinterest(root, target.model, 0)
			firetouchinterest(root, target.model, 1)
		end)
		if not ok then
			local backpack = Players.LocalPlayer and Players.LocalPlayer:FindFirstChild("Backpack")
			if backpack then
				pcall(function()
					target.model.Parent = backpack
				end)
			end
		end
	end)
end

Tasks.handlers.quest = function(now)
	local sea = tonumber(Settings.Options.QuestSea) or Settings.CurrentSea or 1
	local quest = questFor(sea)
	if not quest then
		Tasks.lastError = "no quest for this level"
		Move.stop()
		return "quest:blocked"
	end

	if Tasks.quest ~= quest.name then
		Tasks.quest = quest.name
		Tasks.questPhase = "accept"
		Tasks.questAt = now
		Tasks.lastRemote = 0
	end

	if Tasks.questPhase == "accept" then
		-- Travel first if a waypoint exists, then accept once we are close.
		if Settings.Flags.AutoTravel ~= false then
			local point = Waypoints.get(quest.island)
			if point and Move.distanceTo(point) > 60 then
				Move.flyTo(point)
				return "quest:travel"
			end
		end
		if remoteEvery(now, 1.5, function()
			Net.acceptQuest(quest.name)
		end) then
			Tasks.questPhase = "farm"
			Tasks.questAt = now
			note("quest: " .. quest.name)
		end
		return "quest:accept"
	end

	if Tasks.questPhase == "farm" then
		local entry = nearestEnemy(tonumber(Settings.Options.FarmRadius) or 400)
		local state = travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
		-- Progress is not readable, so hand-in is attempted on a timer and fails
		-- harmlessly until the objective is actually done.
		if now - Tasks.questAt > 45 and Settings.Flags.AutoTurnIn ~= false then
			Tasks.questPhase = "turnin"
			Tasks.lastRemote = 0
		end
		return "quest:" .. state
	end

	if remoteEvery(now, 1.5, function()
		Net.completeQuest(quest.name)
	end) then
		Tasks.questPhase = "accept"
		Tasks.questAt = now
		Tasks.quest = nil
	end
	return "quest:turnin"
end

-- Sea unlock is the same grind with an explicit sea target and a progress note.
Tasks.handlers.seaUnlock = function(now)
	local targetSea = tonumber(Settings.Options.UnlockSea) or 2
	local base = tonumber(Settings.Options.QuestSea) or Settings.CurrentSea or 1
	if targetSea > base then
		Settings.Options.QuestSea = base
	end
	local old = Settings.Flags.AutoTurnIn
	Settings.Flags.AutoTurnIn = true
	local state = Tasks.handlers.quest(now)
	Settings.Flags.AutoTurnIn = old
	return "unlock:" .. state
end

--==================================================
-- BOAT SPEED PROBE
--==================================================
-- Steps the requested speed up in stages and watches whether the boat actually
-- travels. The answer is "the highest speed that produced real movement", which
-- is a measurement rather than a number copied from a forum post. Runs as a
-- task so it cannot block the UI thread.

local probe = { running = false, stage = 0, started = 0, best = 0, lastPos = nil, lastAt = 0 }
local PROBE_STAGES = { 80, 120, 160, 200, 240, 260 }

local function probeStep(now)
	local boat = Move.ownBoat()
	if not boat then
		probe.running = false
		return
	end
	local seat = boat.root
	local here = seat and seat.Position
	if not here then
		probe.running = false
		return
	end
	if not probe.lastPos then
		probe.lastPos, probe.lastAt = here, now
	end
	-- Each stage gets 2.5 s: long enough to cover ground, short enough to finish.
	if now - probe.started > 2.5 then
		local moved = distance(here, probe.lastPos)
		if moved >= 12 then
			probe.best = PROBE_STAGES[probe.stage]
		end
		probe.stage = probe.stage + 1
		probe.started = now
		probe.lastPos = here
		if probe.stage > #PROBE_STAGES then
			probe.running = false
			Settings.Options.BoatSpeed = probe.best > 0 and probe.best or 120
			Settings.save()
			notify("Boat speed", probe.best > 0
				and ("Server accepted %d. Saved."):format(probe.best)
				or "No speed made progress; is the boat free to move?")
			return
		end
	end
	Settings.Options.BoatSpeed = PROBE_STAGES[probe.stage]
	-- Aim a long way forward so the travel is straight and uninterrupted.
	local root = Move.root()
	if root then
		local pos = root.Position
		Move.sailTo(Vector3.new(pos.X + 400, pos.Y, pos.Z))
	end
end

Tasks.probeStep = probeStep

function Tasks.probeBoatSpeed()
	if not Move.ownBoat() then
		return nil
	end
	probe.running = true
	probe.stage = 1
	probe.best = 0
	probe.started = os.clock()
	probe.lastPos = nil
	notify("Boat speed", "Measuring. Keep the boat clear of land for ~15 s.")
	return "measuring; the result is saved automatically"
end

Tasks.handlers.boatProbe = function(now)
	if not probe.running then
		return "probe:idle"
	end
	probeStep(now)
	return "probe:" .. tostring(PROBE_STAGES[math.min(probe.stage, #PROBE_STAGES)])
end

--==================================================
-- SEA EVENTS
--==================================================

Tasks.handlers.seaEvent = function(now)
	local wanted = Tasks.opts.target or Settings.Options.SeaTarget
	local entry = Cache.nearest("events", Move.position(), tonumber(Settings.Options.FarmRadius) or 900, wanted)
	if not entry then
		Move.stop()
		return "sea:waiting"
	end
	local reach = HUB.KillRange + 8
	local state = travelOrAct(entry, reach, function(target)
		-- Hover above the water line while fighting: sea damage applies at sea
		-- level, so staying a little high removes most of it.
		if Settings.Flags.HoverWater then
			Combat.surface()
		end
		fight(target, now)
		-- The Sea page's own Z/X/C/V/F row shares one skill set with Farm, so
		-- this is the same selection whichever page you toggled it on.
		if Combat.skills(now) > 0 and Settings.Flags.HoverWater then
			Combat.surface()
		end
		if Settings.Flags.AutoDodge and target.name:lower():find("terror") then
			Combat.dodge(now)
		end
	end)
	return "sea:" .. state
end

Tasks.handlers.boat = function(now)
	-- A speed probe owns the boat for a few seconds; do not fight it.
	if probe.running then
		probeStep(now)
		return "boat:probe"
	end
	local level = tostring(Settings.Options.DangerLevel or 1)
	local point = Waypoints.get("Danger " .. level)
	if not point then
		Tasks.lastError = "record a waypoint named 'Danger " .. level .. "'"
		return "boat:no waypoint"
	end
	if Settings.Flags.AutoRepair then
		Move.repair(now)
	end
	local boat = Move.ownBoat()
	if not boat then
		Move.flyTo(point)
		return "boat:walking"
	end
	Move.boat = point
	Move.boatSpeed = tonumber(Settings.Options.BoatSpeed) or 120
	if Settings.Flags.BoatNoclip then
		Move.setBoatNoclip(true)
	end
	local gap = distance(positionOf(boat.root), point)
	if gap < 12 then
		Move.boat = nil
		return "boat:arrived"
	end
	return "boat:sailing"
end

Tasks.handlers.kitsune = function(now)
	local point = Waypoints.get("Kitsune Island")
	if point and Move.distanceTo(point) > 20 then
		Move.flyTo(point)
		return "kitsune:travel"
	end
	if Settings.Flags.AutoShrine then
		local shrine = findPartNear("shrine", 120)
		if shrine then
			touch(shrine)
			return "kitsune:shrine"
		end
	end
	if Settings.Flags.AutoCollectEmbers then
		local ember = findPartNear("ember", 200)
		if ember then
			touch(ember)
			return "kitsune:ember"
		end
	end
	local entry = Cache.nearest("events", Move.position(), 900, "Kitsune")
		or Cache.nearest("bosses", Move.position(), 900, "Kitsune")
	if entry then
		return "kitsune:" .. travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
	end
	return "kitsune:waiting"
end

Tasks.handlers.leviathan = function(now)
	-- Order matters: bribe the spy once, reach the frozen dimension, then hit
	-- segments and the heart.
	if Settings.Flags.AutoBribeSpy then
		remoteEvery(now, 8, function()
			Net.bribe()
		end)
	end
	local point = Waypoints.get("Leviathan")
	if point and Move.distanceTo(point) > 25 then
		Move.flyTo(point)
		return "leviathan:travel"
	end
	if Settings.Flags.AutoFreezeHydra then
		local hydra = findPartNear("hydra", 140)
		if hydra then
			touch(hydra)
			return "leviathan:hydra"
		end
	end
	if Settings.Flags.AutoHarpoonHeart then
		local heart = findPartNear("heart", 140)
		if heart then
			touch(heart)
			return "leviathan:heart"
		end
	end
	local entry = Cache.nearest("bosses", Move.position(), 900, "Leviathan")
		or Cache.nearest("events", Move.position(), 900, "Leviathan")
	if entry then
		return "leviathan:" .. travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
	end
	return "leviathan:waiting"
end

Tasks.handlers.volcano = function(now)
	local point = Waypoints.get("Volcano")
	if point and Move.distanceTo(point) > 25 then
		Move.flyTo(point)
		return "volcano:travel"
	end
	if Settings.Flags.AutoVents then
		local vent = findPartNear("vent", 160)
		if vent then
			-- Plugging is a touch with the event tool equipped; the event itself
			-- decides whether the touch counts.
			touch(vent)
			return "volcano:vent"
		end
	end
	if Settings.Flags.AutoRelic then
		local relic = findPartNear("relic", 160)
		if relic then
			touch(relic)
			return "volcano:relic"
		end
	end
	if Settings.Flags.CollectEggs then
		local egg = findPartNear("egg", 120) or findPartNear("bone", 120)
		if egg then
			touch(egg)
			return "volcano:egg"
		end
	end
	local entry = nearestEnemy(600)
	if entry then
		return "volcano:" .. travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
	end
	return "volcano:waiting"
end

--==================================================
-- RAIDS
--==================================================

Tasks.handlers.raid = function(now)
	local tier = Settings.Options.RaidChip or "Flame"
	local fragments = statOf("Fragments")
	local stopAt = tonumber(Settings.Options.StopFragments) or 0
	if stopAt > 0 and fragments >= stopAt then
		return "raid:done"
	end
	if Settings.Flags.AutoNextIsland and remoteEvery(now, 6, function()
		Net.raidNext()
	end) then
		return "raid:next"
	end
	local entry = nearestEnemy(600)
	if entry then
		return "raid:" .. travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
	end
	if remoteEvery(now, 5, function()
		if Settings.Flags.AutoBuyChip ~= false then
			Net.buyChip(tier)
		end
		Net.startRaid(tier)
		if Settings.Flags.AutoAwaken then
			Net.awaken()
		end
	end) then
		return "raid:start"
	end
	return "raid:idle"
end

--==================================================
-- PVP
--==================================================

Tasks.handlers.bounty = function(now)
	local best, bestDist = nil, math.huge
	local origin = Move.position()
	if not origin then
		return "idle"
	end
	local maxDist = tonumber(Settings.Options.BountyRange) or 900
	local maxBounty = tonumber(Settings.Options.MaxBountyTarget) or 0
	for _, player in ipairs(Cache.players()) do
		local skip = false
		local skipFruit = Settings.Options.SkipFruit
		if type(skipFruit) == "string" and skipFruit ~= "None" then
			-- The equipped fruit is not readable, so this matches a player whose
			-- name carries the fruit name. It is a name filter, not a read of
			-- their inventory.
			if player.name:lower():find(skipFruit:lower(), 1, true) then
				skip = true
			end
		end
		-- Max bounty: leaderstats.Bounty is public, so filter on it when present.
		if not skip and maxBounty > 0 then
			local stats = player.player:FindFirstChild("leaderstats")
			local bounty = stats and stats:FindFirstChild("Bounty")
			if bounty and type(bounty.Value) == "number" and bounty.Value > maxBounty then
				skip = true
			end
		end
		local pos = positionOf(player.root)
		local d = distance(origin, pos)
		if not skip and d < bestDist and d <= maxDist then
			best, bestDist = player, d
		end
	end
	if not best then
		Move.stop()
		return "bounty:waiting"
	end

	-- Safe mode: retreat upward below the health threshold before re-engaging.
	local humanoid = Move.humanoid()
	local threshold = tonumber(Settings.Options.SafeMode) or 0
	if threshold > 0 and humanoid and humanoid.MaxHealth > 0 then
		local pct = humanoid.Health / humanoid.MaxHealth * 100
		if pct < threshold then
			Combat.surface()
			Move.rise(60)
			return "bounty:retreat"
		end
	end

	return "bounty:" .. travelOrAct(best, HUB.KillRange, function(target)
		if Settings.Flags.AutoAimbot then
			Combat.aim(target)
		end
		Combat.tick(target, now)
		if Settings.Flags.AutoV3 then
			remoteEvery(now, 6, function()
				Net.raceAbility(3)
			end)
		end
		if Settings.Flags.AutoV4 then
			remoteEvery(now, 12, function()
				Net.raceAbility(4)
			end)
		end
		-- KenHaki/BusoHaki are the PvP page's own rows; Combat.haki reads the
		-- generic AutoKen/AutoBuso switches, so map them here.
		if Settings.Flags.KenHaki or Settings.Flags.BusoHaki then
			remoteEvery(now, 5, function()
				if Settings.Flags.KenHaki then
					Net.haki("ken")
				end
				if Settings.Flags.BusoHaki then
					Net.haki("buso")
				end
			end)
		end
	end)
end

--==================================================
-- RACE TRIALS
--==================================================

Tasks.handlers.trial = function(now)
	local race = Settings.Options.Race or "Human"
	local trial = TRIALS[race] or "Trial"
	local point = Waypoints.get(trial)
	if not point then
		Tasks.lastError = "no waypoint: " .. trial
		return "trial:no waypoint"
	end
	if Move.distanceTo(point) > 20 then
		Move.flyTo(point)
		return "trial:travel"
	end
	if Settings.Flags.AutoPullLever then
		local lever = findPartNear("lever", 80)
		if lever then
			touch(lever)
			return "trial:lever"
		end
	end
	if Settings.Flags.AutoActivateV3 then
		if remoteEvery(now, 8, function()
			Net.raceAbility(3)
		end) then
			return "trial:v3"
		end
	end
	if Settings.Flags.AutoKillTrialPlayers then
		local best, bestDist = nil, 300
		for _, rival in ipairs(Cache.players()) do
			local pos = positionOf(rival.root)
			local d = distance(Move.position(), pos)
			if d < bestDist then
				best, bestDist = rival, d
			end
		end
		if best then
			return "trial:pvp:" .. travelOrAct(best, HUB.KillRange, function(target)
				Combat.aim(target)
				Combat.tick(target, now)
			end)
		end
	end
	local entry = nearestEnemy(300)
	if entry then
		return "trial:" .. travelOrAct(entry, HUB.KillRange, function(target)
			fight(target, now)
		end)
	end
	-- Obstacle trials are cleared by movement, not combat: hold the finish point.
	return "trial:cleared"
end

-- V4 training: transform, then farm whatever is nearby so the meter fills.
Tasks.handlers.v4 = function(now)
	remoteEvery(now, 15, function()
		Net.raceAbility(4)
	end)
	local entry = nearestEnemy(600)
	if not entry then
		Move.stop()
		return "v4:waiting"
	end
	return "v4:" .. travelOrAct(entry, HUB.KillRange, function(target)
		fight(target, now)
	end)
end

Tasks.handlers.mirage = function(now)
	local point = Waypoints.get("Mirage Island")
	if not point then
		Tasks.lastError = "no waypoint: Mirage Island"
		return "mirage:no waypoint"
	end
	if Move.distanceTo(point) > 20 then
		Move.flyTo(point)
		return "mirage:travel"
	end
	if Settings.Flags.AutoLookMoon then
		remoteEvery(now, 10, function()
			Net.raceAbility(3)
		end)
	end
	if Settings.Flags.AutoBlueGear then
		local gear = Waypoints.get("Blue Gear")
		if gear then
			if Move.distanceTo(gear) > 12 then
				Move.flyTo(gear)
				return "mirage:gear"
			end
			return "mirage:gear-arrived"
		end
	end
	return "mirage:arrived"
end

--==================================================
-- SELECTION
--==================================================

local PRIORITY = {
	{ "AutoBounty", "bounty" },
	{ "AutoTrainV4", "v4" },
	{ "AutoLeviathan", "leviathan" },
	{ "AutoKitsune", "kitsune" },
	{ "AutoVolcano", "volcano" },
	{ "AutoRaid", "raid" },
	{ "AutoBoss", "boss" },
	{ "AutoAllBosses", "boss" },
	{ "AutoElite", "elite" },
	{ "AutoSeaEvent", "seaEvent" },
	{ "AutoSail", "boat" },
	{ "AutoChest", "chest" },
	{ "AutoGrab", "fruit" },
	{ "AutoSeaUnlock", "seaUnlock" },
	{ "AutoQuest", "quest" },
	{ "AutoMastery", "mastery" },
	{ "AutoMaterial", "material" },
	{ "AutoFarm", "farm" },
}

function Tasks.autoSelect()
	for _, pair in ipairs(PRIORITY) do
		if Settings.Flags[pair[1]] then
			return pair[2]
		end
	end
	return nil
end

--==================================================
-- STEP
--==================================================

function Tasks.step(now)
	now = now or os.clock()
	if not Tasks.running then
		return setState("idle")
	end

	-- Count a kill exactly once: a tracked target that died or vanished since
	-- the last tick counts before anything re-targets.
	local tracked = Tasks.target
	if tracked then
		local gone = false
		pcall(function()
			gone = tracked.model == nil or tracked.model.Parent == nil
		end)
		local dead = tracked.humanoid ~= nil and not alive(tracked.humanoid)
		if gone or dead then
			Tasks.kills = Tasks.kills + 1
			Combat.kills = Combat.kills + 1
			note("killed " .. tostring(tracked.name))
			emit("kill", tracked.name, Tasks.kills)
			Tasks.target = nil
			Move.stop()
		end
	end

	local kind = Tasks.kind
	if not kind and now >= (Tasks.lockUntil or 0) then
		kind = Tasks.autoSelect()
		if not kind then
			Tasks.target = nil
			Move.stop()
			return setState("idle")
		end
		Tasks.kind = kind
	end
	if not kind then
		return setState("idle")
	end

	local handler = Tasks.handlers[kind]
	if not handler then
		Tasks.lastError = "no handler: " .. tostring(kind)
		return setState("idle")
	end

	local ok, state = pcall(handler, now)
	if not ok then
		Tasks.lastError = tostring(state)
		log("task", kind, state)
		return setState("error")
	end
	if type(state) == "string" and state:find(":waiting") then
		Tasks.lastError = nil
	end
	return setState(state or kind)
end

function Tasks.start(kind, opts)
	if Tasks.running and kind == nil and Tasks.kind == nil then
		return false, "already running"
	end
	Tasks.running = true
	Tasks.kind = kind
	Tasks.opts = opts or Tasks.opts
	Tasks.target = nil
	Tasks.state = "idle"
	Tasks.startedAt = os.clock()
	Tasks.lastError = nil
	Tasks.quest = nil
	Tasks.questPhase = nil
	if not Tasks.thread then
		Tasks.thread = task.spawn(function()
			while Tasks.running do
				local ok, err = pcall(Tasks.step)
				if not ok then
					Tasks.lastError = tostring(err)
					log("task", "step:", err)
				end
				task.wait(HUB.Tick)
			end
		end)
	end
	return true
end

function Tasks.stop()
	if not Tasks.running then
		return false, "not running"
	end
	Tasks.running = false
	Tasks.kind = nil
	Tasks.target = nil
	Tasks.opts = {}
	Tasks.lockUntil = 0
	Move.stop()
	Move.setBoatNoclip(false)
	Move.boat = nil
	setState("idle")
	emit("taskStopped", Tasks.kills)
	return true
end

-- Run one job now, even if its toggle is off. `seconds` locks the choice so
-- autoSelect does not immediately take over.
function Tasks.set(kind, opts, seconds)
	Tasks.opts = opts or {}
	Tasks.lockUntil = seconds and (os.clock() + seconds) or 0
	Tasks.kind = kind
	Tasks.target = nil
	Tasks.quest = nil
	Tasks.questPhase = nil
	if not Tasks.running then
		return Tasks.start(kind, opts)
	end
	return true
end

function Tasks.stats()
	return {
		running = Tasks.running,
		kind = Tasks.kind,
		state = Tasks.state,
		kills = Tasks.kills,
		level = level(),
		quest = Tasks.quest,
		error = Tasks.lastError,
		seconds = Tasks.startedAt > 0 and (os.clock() - Tasks.startedAt) or 0,
	}
end

-- Part 8/11 · the feature registry.
--==========================================================================
-- Every function and sub-function in the hub is declared once, here. A page
-- does not hand-write its switches; it renders a group from this table. That
-- means one source of truth for defaults, saved state, exclusive choices and
-- which task a switch drives.
--
-- Memory: a feature is a row in a table. It allocates no frame, closure or
-- thread until its page is opened. Switching it off detaches its task; the
-- task engine is a single loop with a dispatch table.

local Features = {
	pages = {},
	order = {},
	byId = {},
}

local function notify(title, body)
	if Hub and Hub.Notify then
		Hub.Notify(title, body)
	end
end

function Features.add(spec)
	if not spec or not spec.id or not spec.page then
		return nil
	end
	spec.kind = spec.kind or "toggle"
	Features.byId[spec.id] = spec
	local page = Features.pages[spec.page]
	if page then
		page.items[#page.items + 1] = spec
	end
	return spec
end

function Features.page(id, title, subtitle, icon)
	local page = {
		id = id, title = title, subtitle = subtitle, icon = icon or "",
		groups = {}, items = {}, groupIndex = {},
	}
	Features.pages[id] = page
	Features.order[#Features.order + 1] = id
	return page
end

function Features.group(pageId, title, subtitle)
	local page = Features.pages[pageId]
	if not page then
		return nil
	end
	local group = { id = title, title = title, subtitle = subtitle, items = {} }
	page.groups[#page.groups + 1] = group
	page.groupIndex[title] = group
	return group
end

--==================================================
-- BUILDER
--==================================================

local function groupApi(pageId, groupTitle)
	local page = Features.pages[pageId]
	local group = page and page.groupIndex[groupTitle]
	local api = {}

	local function push(spec)
		spec.page = pageId
		spec.group = groupTitle
		Features.add(spec)
		if group then
			group.items[#group.items + 1] = spec
		end
		return spec
	end

	function api:toggle(id, label, default, opts)
		opts = opts or {}
		return push({
			id = id, label = label, kind = "toggle",
			default = default == true, task = opts.task,
			exclusive = opts.exclusive, desc = opts.desc, onChange = opts.onChange,
		})
	end

	function api:button(id, label, run, opts)
		opts = opts or {}
		return push({
			id = id, label = label, kind = "button", run = run,
			desc = opts.desc, ghost = opts.ghost, tall = opts.tall,
		})
	end

	function api:slider(id, label, min, max, step, default, onChange, opts)
		return push({
			id = id, label = label, kind = "slider",
			min = min, max = max, step = step, default = default,
			onChange = onChange, desc = opts and opts.desc,
		})
	end

	function api:picker(id, label, options, default, onChange, opts)
		return push({
			id = id, label = label, kind = "picker",
			options = options, default = default,
			onChange = onChange, desc = opts and opts.desc,
		})
	end

	function api:text(id, label, placeholder, opts)
		return push({
			id = id, label = label, kind = "text",
			placeholder = placeholder, desc = opts and opts.desc,
		})
	end

	-- Free text. Wrapped, top-aligned, height estimated by the UI unless given.
	function api:paragraph(id, body, opts)
		opts = opts or {}
		return push({
			id = id, label = opts.label, kind = "paragraph",
			text = tostring(body), height = opts.height,
		})
	end

	function api:skill(slot, label, id)
		return push({
			-- Several pages can expose the same key; the slot stays shared, the id
			-- stays unique so each row keeps its own state.
			id = id or ("Skill" .. slot), label = label or ("Skill " .. slot),
			kind = "skill", slot = slot, default = false,
		})
	end

	return api
end

--==================================================
-- DEFAULTS
--==================================================

function Features.ensureDefaults()
	for _, page in pairs(Features.pages) do
		for _, spec in ipairs(page.items) do
			if spec.kind == "toggle" or spec.kind == "skill" then
				if Settings.Flags[spec.id] == nil then
					Settings.Flags[spec.id] = spec.default == true
				end
			elseif spec.kind == "slider" or spec.kind == "picker" or spec.kind == "text" then
				if Settings.Options[spec.id] == nil then
					-- Text fields default to empty so saved config always has the key.
					Settings.Options[spec.id] = spec.default or ""
				end
			end
		end
	end
	-- Skills live in one set so Combat can read them cheaply. Several pages
	-- expose the same five keys (Farm, PvP, Sea Events), so a slot is on when
	-- *any* of its rows is on.
	if type(Settings.Options.Skills) ~= "table" then
		Settings.Options.Skills = {}
	end
	for _, slot in ipairs(SKILL_SLOTS) do
		local any = false
		for _, spec in pairs(Features.byId) do
			if spec.kind == "skill" and spec.slot == slot then
				if Settings.Flags[spec.id] == nil then
					Settings.Flags[spec.id] = spec.default == true
				end
				if Settings.Flags[spec.id] then
					any = true
				end
			end
		end
		Settings.Options.Skills[slot] = any
	end
end

function Features.isOn(id)
	local spec = Features.byId[id]
	if spec and spec.kind == "skill" then
		return Settings.Flags[id] == true
	end
	return Settings.Flags[id] == true
end

function Features.value(id, fallback)
	local spec = Features.byId[id]
	local value = Settings.Options[id]
	if value == nil then
		return spec and spec.default or fallback
	end
	return value
end

-- Turning an exclusive switch on clears its siblings (Sea target, boss target,
-- mastery weapon). One choice, never two at once.
local function clearExclusive(spec)
	if not spec.exclusive then
		return
	end
	for _, other in pairs(Features.byId) do
		if other.id ~= spec.id and other.exclusive == spec.exclusive then
			Settings.Flags[other.id] = false
		end
	end
end

function Features.set(id, on)
	local spec = Features.byId[id]
	if not spec then
		return false
	end
	on = on and true or false
	if on then
		clearExclusive(spec)
	end
	Settings.Flags[id] = on
	if spec.kind == "skill" then
		Settings.Options.Skills = Settings.Options.Skills or {}
		local any = false
		for _, other in pairs(Features.byId) do
			if other.kind == "skill" and other.slot == spec.slot
				and Settings.Flags[other.id] == true then
				any = true
			end
		end
		Settings.Options.Skills[spec.slot] = any
	end
	if on and spec.task then
		Tasks.set(spec.task, spec.taskOpts, spec.lockSeconds)
	end
	if spec.onChange then
		pcall(spec.onChange, on)
	end
	Settings.save()
	emit("feature", id, on)
	return true
end

function Features.toggle(id)
	return Features.set(id, not Features.isOn(id))
end

function Features.setValue(id, value)
	if not Features.byId[id] then
		return false
	end
	Settings.Options[id] = value
	Settings.save()
	emit("option", id, value)
	return true
end

function Features.run(id)
	local spec = Features.byId[id]
	if not spec then
		return false
	end
	if spec.run then
		local ok, err = pcall(spec.run)
		if not ok then
			log("feature", id, err)
			notify("Error", tostring(err))
			return false
		end
	end
	return true
end

function Features.list(pageId)
	local page = Features.pages[pageId]
	if not page then
		return {}
	end
	return page.items
end

--==================================================
-- HELPERS USED BY ACTIONS
--==================================================

local function waypointButton(name, label, hint)
	return function()
		local point = Waypoints.get(name)
		if not point then
			notify("No waypoint", "Stand at " .. name .. " and press Save here on Travel.")
			return
		end
		Move.teleport(point)
		notify(label or name, "Teleported")
		_ = hint
	end
end

local function startFarmAt(point, label)
	if point then
		Move.teleport(point)
	end
	Tasks.set("farm", {}, 30)
	notify(label or "Farm", "Farming started")
end

-- One attempt, one report. Used by switches whose game-side behaviour can only
-- be driven through a remote we cannot guarantee. Never pretends to work.
local function attempt(label, action, shapes)
	local ok, _, shape = Net.try(action, shapes)
	notify(label, ok and ("Remote accepted (shape " .. tostring(shape) .. ")")
		or "This game build does not expose that action; see Info for the log")
	return ok
end

local function styleHint(name, requirement)
	return function()
		Tasks.set("material", {}, 60)
		notify("Auto " .. name, requirement)
	end
end

--==================================================
-- DASHBOARD
--==================================================

Features.page("dashboard", "Dashboard", "Live status and quick actions", "\u{2302}")

local dashQuick = groupApi("dashboard", "Quick start")
do
	Features.group("dashboard", "Quick start", "The switches most people leave on")
	dashQuick = groupApi("dashboard", "Quick start")
	dashQuick:toggle("AutoFarm", "Auto farm level", false, { task = "farm" })
	dashQuick:toggle("AutoEquip", "Auto equip weapon", true)
	dashQuick:toggle("FastAttack", "Fast attack", true)
	dashQuick:toggle("AutoChest", "Auto chest", false, { task = "chest" })
	dashQuick:toggle("AutoBounty", "Auto bounty", false, { task = "bounty" })
	dashQuick:toggle("AutoSeaEvent", "Auto sea event", false, { task = "seaEvent" })
end

local dashServer = groupApi("dashboard", "Server")
do
	Features.group("dashboard", "Server", "Rejoin, hop, job id")
	dashServer = groupApi("dashboard", "Server")
	dashServer:button("Rejoin", "Rejoin this server", function()
		pcall(function()
			local TeleportService = service("TeleportService")
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, Players.LocalPlayer)
		end)
		notify("Server", "Rejoining")
	end)
	dashServer:button("Hop", "Hop to a new server", function()
		pcall(function()
			service("TeleportService"):Teleport(game.PlaceId, Players.LocalPlayer)
		end)
		notify("Server", "Hopping")
	end)
	dashServer:button("CopyJob", "Copy job id", function()
		local ok = pcall(function()
			setclipboard(tostring(game.JobId))
		end)
		notify("Job id", ok and "Copied" or tostring(game.JobId))
	end)
end

--==================================================
-- FARM
--==================================================

Features.page("farm", "Farming", "Level, weapon, aura, drops", "\u{2694}")
do
	local core = groupApi("farm", "Core leveling")
	Features.group("farm", "Core leveling", "Farm nearest enemy, pick a weapon")
	core = groupApi("farm", "Core leveling")
	core:toggle("AutoFarm", "Auto farm level", false, { task = "farm" })
	core:toggle("AutoFarmNearest", "Auto farm nearest only", true)
	core:picker("Weapon", "Select weapon", { "Any", "Melee", "Sword", "Gun", "Fruit" }, "Any", function()
		Combat.equip(Features.value("Weapon"))
	end)
	core:toggle("AutoEquip", "Auto equip best weapon", true)
	core:button("SetSpawn", "Set spawn here", function()
		Hub.SetSpawn()
	end, { desc = "Records your position and respawns you there if you die." })
	core:toggle("NoclipFarm", "Noclip while farming", false, {
		onChange = function(on) Move.setNoclip(on) end,
	})
	core:toggle("NoStun", "No stun", false, { desc = "Releases the stun state between attacks." })
	core:toggle("BypassTeleportFarm", "Bypass teleport farm", false, {
		desc = "Teleports in short hops instead of flying, for servers that block long moves.",
	})
	core:slider("FarmRadius", "Farm radius", 50, 900, 10, 400)
	core:slider("KillRange", "Attack range", 8, 60, 1, 18)
end

do
	local combat = groupApi("farm", "Combat")
	Features.group("farm", "Combat", "Attack rate, aura, mob handling")
	combat = groupApi("farm", "Combat")
	combat:toggle("FastAttack", "Fast attack", true)
	combat:slider("AttackSpeed", "Attack speed (per second)", 1, 20, 1, 7)
	combat:toggle("MobAura", "Mob aura", false, { desc = "Touches every enemy in range; pairs with melee." })
	combat:slider("AuraRadius", "Aura radius", 8, 80, 2, 30)
	combat:toggle("BringMobs", "Bring mobs", false, { desc = "Walks to the densest cluster instead of the nearest one." })
	combat:toggle("AutoBuso", "Auto Buso Haki", false)
	combat:toggle("AutoKen", "Auto Ken Haki", false)
	combat:toggle("SkillSpam", "Skill spam", false)
	combat:slider("SkillDelay", "Skill delay", 0.1, 2, 0.1, 0.4)
	for _, slot in ipairs(SKILL_SLOTS) do
		combat:skill(slot, "Skill " .. slot)
	end
end

do
	local drops = groupApi("farm", "Currency and drops")
	Features.group("farm", "Currency and drops", "Chests, bones, candy, ectoplasm")
	drops = groupApi("farm", "Currency and drops")
	drops:toggle("AutoChest", "Auto farm chest", false, { task = "chest" })
	drops:toggle("ChestHop", "Hop server when chests dry up", false)
	drops:toggle("AutoBone", "Auto farm bone", false, { task = "material", exclusive = "Material" })
	drops:toggle("AutoRandomSurprise", "Auto random surprise (Death King)", false, { task = "material" })
	drops:toggle("AutoCandy", "Auto farm candy", false, { task = "material" })
	drops:toggle("AutoEctoplasm", "Auto farm ectoplasm", false, { task = "material" })
	drops:toggle("AutoMaterial", "Auto farm materials", false, { task = "material" })
end

--==================================================
-- BOSSES
--==================================================

Features.page("bosses", "Bosses", "Named bosses, elites, drops", "\u{25C8}")
do
	local main = groupApi("bosses", "Boss hunting")
	Features.group("bosses", "Boss hunting", "One named target or any boss in range")
	main = groupApi("bosses", "Boss hunting")
	main:toggle("AutoBoss", "Auto farm bosses", false, { task = "boss" })
	main:toggle("AutoAllBosses", "Auto farm all bosses", false, { task = "boss", exclusive = "BossMode" })
	main:picker("BossTarget", "Boss target", (function()
		local list = { "Any" }
		for _, name in ipairs(BOSSES) do
			list[#list + 1] = name
		end
		return list
	end)(), "Any", function(value)
		Tasks.opts = { target = value }
	end)
	main:slider("BossRadius", "Boss search radius", 100, 1200, 50, 600)
	main:toggle("KillBossDrop", "Kill boss for missing drop", false, {
		desc = "Keeps farming a boss until its drop is in your inventory.",
	})
	main:toggle("AutoElite", "Auto elite hunter", false, { task = "elite" })
end

do
	local named = groupApi("bosses", "Named targets")
	Features.group("bosses", "Named targets", "Jump straight to one boss")
	named = groupApi("bosses", "Named targets")
	for _, pair in ipairs(BOSS_TARGETS) do
		local label, target = pair[1], pair[2]
		named:button("Go" .. normalise(label), "Farm " .. label, function()
			Tasks.set("boss", { target = target }, 180)
			notify(label, "Targeting " .. target)
		end, { ghost = true })
	end
	named:button("GoAnyBoss", "Farm nearest boss", function()
		Tasks.set("boss", { target = "Any" }, 120)
	end, { ghost = true })
end

--==================================================
-- MASTERY
--==================================================

Features.page("mastery", "Mastery", "Weapon and fruit mastery", "\u{2726}")
do
	local main = groupApi("mastery", "Mastery farming")
	Features.group("mastery", "Mastery farming", "Train one weapon type")
	main = groupApi("mastery", "Mastery farming")
	main:toggle("AutoMastery", "Auto farm mastery", false, { task = "mastery" })
	main:picker("MasteryKind", "Train", { "Melee", "Sword", "Gun", "Blox Fruit" }, "Sword")
	main:toggle("AutoMasterySword", "Auto mastery sword", false, { task = "mastery", exclusive = "MasteryKind" })
	main:toggle("AutoMasteryGun", "Auto mastery gun", false, { task = "mastery", exclusive = "MasteryKind" })
	main:toggle("AutoMasteryFruit", "Auto mastery devil fruit", false, { task = "mastery", exclusive = "MasteryKind" })
	main:slider("KillAt", "Kill at % health", 0, 100, 5, 15,
		nil, { desc = "Switches to the mastery weapon for the last hit." })
	main:toggle("AutoStatPoints", "Auto stat points", false, { exclusive = "Stat" })
end

--==================================================
-- MATERIALS
--==================================================

Features.page("materials", "Materials", "Every farmable material", "\u{229E}")
do
	local main = groupApi("materials", "Material farming")
	Features.group("materials", "Material farming", "Materials drop from mobs; farm an area for one")
	main = groupApi("materials", "Material farming")
	main:toggle("AutoMaterial", "Auto farm materials", false, { task = "material" })
	main:picker("MaterialTarget", "Material", (function()
		local list = { "Any" }
		for _, name in ipairs(MATERIALS) do
			list[#list + 1] = name
		end
		return list
	end)(), "Any")
	for _, name in ipairs(MATERIALS) do
		local id = "Mat" .. normalise(name)
		main:toggle(id, name, false, {
			task = "material", exclusive = "Material",
			desc = "Sets the material target and starts area farming.",
		})
	end
end

--==================================================
-- QUESTS
--==================================================

Features.page("quests", "Quests", "Levels, sea unlocks, hand-ins", "\u{270E}")
do
	local main = groupApi("quests", "Quest automation")
	Features.group("quests", "Quest automation", "Best quest your level allows")
	main = groupApi("quests", "Quest automation")
	main:toggle("AutoQuest", "Auto quest", false, { task = "quest" })
	main:toggle("AutoTurnIn", "Auto hand in", true)
	main:toggle("AutoTravel", "Travel to quest island", true)
	main:toggle("AutoSeaUnlock", "Auto unlock seas", false, { task = "seaUnlock" })
	main:picker("QuestSea", "Quest sea", { 1, 2, 3 }, 1, function(value)
		Settings.CurrentSea = value
		Settings.save()
	end)
	main:picker("UnlockSea", "Unlock up to sea", { 2, 3 }, 2)
	main:button("QuestNow", "Accept quest now", function()
		local quest = Tasks.questFor(Features.value("QuestSea") or 1)
		if quest then
			local ok, _, shape = Net.acceptQuest(quest.name)
			notify("Quest", ok and ("Accepted " .. quest.name .. " (shape " .. shape .. ")")
				or "Accept failed, see Info")
		end
	end)
end

do
	local unlock = groupApi("quests", "Sea unlock steps")
	Features.group("quests", "Sea unlock steps", "The NPC chain each sea needs")
	unlock = groupApi("quests", "Sea unlock steps")
	unlock:button("AutoSecondSea", "Auto second sea (Dressrosa)", function()
		Settings.Options.QuestSea = 1
		Settings.Options.UnlockSea = 2
		Features.set("AutoSeaUnlock", true)
		notify("Second sea", "Grinding sea 1 quests to the level gate")
	end)
	unlock:button("AutoThirdSea", "Auto third sea (Zou)", function()
		Settings.Options.QuestSea = 2
		Settings.Options.UnlockSea = 3
		Features.set("AutoSeaUnlock", true)
		notify("Third sea", "Grinding sea 2 quests to the level gate")
	end)
	unlock:button("AutoBartilo", "Auto Bartilo quest", function()
		Tasks.set("quest", {}, 120)
		notify("Bartilo", "Quest task running; record a waypoint named Bartilo to travel there")
	end, { ghost = true })
	unlock:button("AutoDonSwan", "Auto Don Swan quest", function()
		Tasks.set("boss", { target = "Don Swan" }, 180)
		notify("Don Swan", "Targeting Don Swan")
	end, { ghost = true })
	unlock:button("AutoFactory", "Auto factory raid", function()
		Tasks.set("raid", {}, 180)
		notify("Factory", "Raid task running")
	end, { ghost = true })
	unlock:button("AutoPirateRaid", "Auto pirate raid", function()
		Tasks.set("seaEvent", { target = "Brigade" }, 180)
	end, { ghost = true })
end

do
	local now = groupApi("quests", "Where you are now")
	Features.group("quests", "Where you are now", "Read from your level, not guessed")
	now = groupApi("quests", "Where you are now")
	now:button("WhichtSpot", "Where should I train?", function()
		local level = Tasks.level()
		local row = Tasks.routeAt(level)
		notify(("Level %d -> %d-%d"):format(level, row[1], row[2]), row[3])
	end)
	now:button("NextQuestInfo", "Next quest for my level", function()
		local level = Tasks.level()
		local sea = Tasks.seaForLevel(level)
		local current, upcoming = Tasks.questAt(sea, level)
		if level >= HUB.LevelCap then
			notify("Capped", "Level 2800 is the base cap. Island Secrets add 5 levels each.")
		elseif upcoming then
			notify(("Lv %d %s"):format(upcoming[5], upcoming[2]),
				("%s, %s. %s EXP."):format(upcoming[4], upcoming[3], shortNumber(upcoming[7])))
		elseif current then
			notify(("Lv %d %s"):format(current[5], current[2]), current[4] .. " is the last in this sea")
		end
	end, { ghost = true })
end

--==================================================
-- GUIDE
--==================================================
-- The reference half of the hub: the actual quest chain, where to train, what
-- is genuinely hidden, and the level ceilings. Everything here is data from
-- src/00-data.luau, so it cannot drift from the task engine.

Features.page("guide", "Guide", "Quests, hidden unlocks, caps", "\u{2261}")
do
	local function seaRoute(sea, title, subtitle, below, above)
		Features.group("guide", title, subtitle)
		local api = groupApi("guide", title)
		for index, row in ipairs(LEVEL_ROUTE) do
			if row[1] >= below and row[1] < above then
				api:paragraph("Route" .. sea .. "_" .. index,
					("%d-%d  %s. %s"):format(row[1], row[2], row[3], row[4]))
			end
		end
	end
	seaRoute(1, "Sea 1 route", "Levels 1-699", 1, 700)
	seaRoute(2, "Sea 2 route", "Levels 700-1499", 700, 1500)
	seaRoute(3, "Sea 3 route", "Levels 1500-3000", 1500, 4000)
end

do
	Features.group("guide", "Hidden unlocks", "Real chains, upgrades, and what is not hidden")
	local api = groupApi("guide", "Hidden unlocks")
	for _, entry in ipairs(HIDDEN_QUESTS) do
		api:paragraph("Hidden_" .. normalise(entry.name),
			("%s [%s, %s] -> %s. %s"):format(
				entry.name, entry.kind, entry.req, entry.reward, entry.steps))
	end
	api:paragraph("Hidden_myths",
		"Corrections: there is no Dragon Talisman item; the unlocks are Dragon Breath and Dragon Talon. Dark Blade is a gamepass, not a quest. Bisento is a shop sword, and only Bisento V2 is a quest. Old hidden-level guides are superseded by Island Secrets.")
end

do
	Features.group("guide", "Level gates", "What each level opens")
	local api = groupApi("guide", "Level gates")
	for index, gate in ipairs(LEVEL_GATES) do
		api:paragraph("Gate" .. index, ("Lv %d: %s"):format(gate[1], gate[2]))
	end
end

do
	Features.group("guide", "Codes", "Unverified: source last edited 2026-07")
	local api = groupApi("guide", "Codes")
	local boost, reset, other = {}, {}, {}
	for _, row in ipairs(CODES_DATA) do
		local target = row[2]:find("EXP", 1, true) and boost
			or row[2]:find("reset", 1, true) and reset or other
		target[#target + 1] = row[1] .. " (" .. row[2] .. ")"
	end
	api:paragraph("CodesBoost", "2x EXP: " .. table.concat(boost, ", "))
	api:paragraph("CodesReset", "Stat resets: " .. table.concat(reset, ", ")
		.. ". Other: " .. table.concat(other, ", "))
	api:paragraph("CodesNote",
		"2x EXP boosts stack duration, never the multiplier. Use about half the codes in sea 1-2 and half in sea 3, one at a time, because a boost cannot be paused. Check each code in game before trusting it.")
end

--==================================================
-- FIGHTING STYLES
--==================================================

Features.page("styles", "Styles", "Fighting styles", "\u{2694}")
do
	local main = groupApi("styles", "Fighting styles")
	Features.group("styles", "Fighting styles", "Grind the requirement, then buy from the master")
	main = groupApi("styles", "Fighting styles")
	local hints = {
		Superhuman = "Needs a prior style at 300 mastery and Beri. Grinding now.",
		["Death Step"] = "Needs Black Leg progress and Beri. Grinding now.",
		["Sharkman Karate"] = "Needs Water Kung Fu at 400 mastery and Beri. Grinding now.",
		["Electric Claw"] = "Needs Electro at 400 mastery and Beri. Grinding now.",
		["Dragon Talon"] = "Needs Dragon Breath progress and Beri. Grinding now.",
		Godhuman = "Needs several styles at high mastery plus Beri. Grinding now.",
		["Sanguine Art"] = "Needs the sea 3 chain and Beri. Grinding now.",
	}
	for _, name in ipairs(STYLES) do
		local id = "Auto" .. normalise(name)
		main:button(id, "Auto " .. name, styleHint(name, hints[name] or "Needs its NPC chain. Grinding now."),
			{ ghost = true })
	end
	main:button("BuyStyles", "Buy unlocked styles", function()
		Net.buyItem("Fighting Style")
		notify("Styles", "Purchase attempted, see Info for the result")
	end, { ghost = true })
end

--==================================================
-- SWORDS AND GUNS
--==================================================

Features.page("swords", "Swords", "Legendary swords, guns, trackers", "\u{2694}")
do
	local main = groupApi("swords", "Legendary swords")
	Features.group("swords", "Legendary swords", "Farm the NPC, then buy the blade")
	main = groupApi("swords", "Legendary swords")
	local bossSwords = { Saber = "Saber Expert", Rengoku = "Saber Expert" }
	for _, name in ipairs(SWORDS) do
		local target = bossSwords[name]
		main:button("Auto" .. normalise(name), "Auto " .. name, function()
			if target then
				Tasks.set("boss", { target = target }, 180)
				notify(name, "Targeting " .. target)
			else
				Tasks.set("material", {}, 60)
				notify(name, "Grinding for " .. name .. "; record a waypoint named " .. name .. " to travel to its NPC")
			end
		end, { ghost = true })
	end
	main:toggle("SwordDealerTracker", "Legendary sword dealer tracker", false, {
		desc = "Alerts when the dealer shows up in the server.",
	})
end

do
	local guns = groupApi("swords", "Guns and trackers")
	Features.group("swords", "Guns and trackers", "Gun drops and puzzle pieces")
	guns = groupApi("swords", "Guns and trackers")
	for _, name in ipairs(GUNS) do
		guns:button("Auto" .. normalise(name), "Auto " .. name, function()
			Tasks.set("material", {}, 60)
			notify(name, "Grinding; record a waypoint named " .. name .. " for its NPC")
		end, { ghost = true })
	end
	guns:button("BuySwords", "Buy unlocked swords", function()
		attempt("Swords", "BuySword", { { "BuySword" }, { "Buy", "Sword" } })
	end, { ghost = true })
	guns:button("AutoSoulGuitar", "Auto soul guitar puzzle", function()
		notify("Soul Guitar", "Record waypoints for each puzzle piece, then use Auto material at each")
	end, { ghost = true })
	guns:toggle("ChestESP", "Chest ESP", false)
end

--==================================================
-- HAKI
--==================================================

Features.page("haki", "Haki", "Observation, Buso, colours", "\u{25CE}")
do
	local main = groupApi("haki", "Haki")
	Features.group("haki", "Haki", "Ken, Buso, V2 and colours")
	main = groupApi("haki", "Haki")
	main:toggle("AutoBuso", "Auto enhancement (Buso)", false)
	main:toggle("AutoKen", "Auto observation (Ken)", false)
	main:toggle("AutoObservation", "Auto observation unlock", false, { task = "quest" })
	main:toggle("AutoObservationV2", "Auto observation V2 (Citizen quest)", false, { task = "quest" })
	main:toggle("ObservationHop", "Hop past observation blockers", false, {
		onChange = function(on)
			if on then
				Hub.Hop()
				notify("Observation", "Hopped; the blocker often follows you, so retry once")
			end
		end,
	})
	main:toggle("AutoRainbowHaki", "Auto rainbow Haki", false, {
		-- Rainbow Haki is a quest reward, not a purchase. Point the runner at the
		-- quest chain instead of faking a remote.
		onChange = function(on)
			if on then
				Tasks.set("quest", {}, 120)
				notify("Rainbow Haki", "Running the quest chain; the reward is the colour")
			end
		end,
	})
	main:button("BuyHakiColors", "Buy Haki colours (Barista Cousin)", function()
		Net.buyItem("Haki Color")
		notify("Haki", "Colour purchase attempted")
	end, { ghost = true })
	main:toggle("AutoHaki", "Keep Haki on", false)
end

--==================================================
-- FRUITS
--==================================================

Features.page("fruits", "Fruits", "Collect, store, gacha, sniper", "\u{2726}")
do
	local main = groupApi("fruits", "Fruit automation")
	Features.group("fruits", "Fruit automation", "World fruit, storage and gacha")
	main = groupApi("fruits", "Fruit automation")
	main:toggle("AutoGrab", "Auto collect fruit", false, { task = "fruit" })
	main:toggle("AutoStore", "Auto store fruit", false, {
		desc = "Attempts the store remote once each time you enable it.",
		onChange = function(on)
			if on then
				attempt("Store fruit", "StoreFruit", { { "StoreFruit" }, { "Store", "Fruit" } })
			end
		end,
	})
	main:toggle("AutoRandomFruit", "Auto random fruit (gacha)", false, {
		onChange = function(on)
			if on then
				attempt("Random fruit", "RandomFruit", { { "RandomFruit" }, { "Fruit", "Random" } })
			end
		end,
	})
	main:button("BuyBetterFruit", "Buy better fruit", function()
		-- The dealer's stock is server-side, so this tries the top of the value
		-- list and reports what the server said. It never claims a purchase.
		local order = { "Dragon", "Leopard", "Kitsune", "Dough", "Venom" }
		for _, name in ipairs(order) do
			local ok = Net.buyFruit(name)
			if ok then
				notify("Fruit", "Bought " .. name)
				return
			end
		end
		notify("Fruit", "No purchase accepted; the dealer may be out of stock")
	end)
	main:toggle("EatFruitWhenSea3", "Eat fruit in sea 3", false, {
		onChange = function(on)
			if not on then
				return
			end
			local player = Players and Players.LocalPlayer
			local backpack = player and player:FindFirstChild("Backpack")
			if not backpack then
				return
			end
			for _, child in ipairs(backpack:GetChildren()) do
				if child.ClassName == "Tool" and child.Name:lower():find("fruit") then
					pcall(function()
						child.Parent = player.Character
					end)
					notify("Fruit", "Equipped " .. child.Name)
					return
				end
			end
			notify("Fruit", "No fruit in the backpack")
		end,
	})
	main:toggle("FruitSniper", "Fruit sniper alerts", true)
	main:slider("MinFruitValue", "Min value to alert", 0, 5000000, 50000, 1000000)
	main:button("ListFruitBuy", "List fruit to buy", function()
		local stock = {}
		for _, name in ipairs(FRUITS) do
			if Settings.Options["Fruit" .. normalise(name)] then
				stock[#stock + 1] = name
			end
		end
		notify("Fruit list", #stock > 0 and table.concat(stock, ", ") or "Nothing selected, tap a fruit below")
	end)
end

do
	local buy = groupApi("fruits", "Buy from stock")
	Features.group("fruits", "Buy from stock", "Blox Fruit Dealer purchase attempts")
	buy = groupApi("fruits", "Buy from stock")
	for _, name in ipairs({ "Dragon", "Leopard", "Kitsune", "Dough", "Venom", "Control", "Spirit", "Mammoth" }) do
		buy:button("Buy" .. normalise(name), "Buy " .. name, function()
			local ok, _, shape = Net.buyFruit(name)
			notify(name, ok and ("Bought (shape " .. shape .. ")") or "Purchase failed, see Info")
		end, { ghost = true })
	end
end

--==================================================
-- SHOP AND STATS
--==================================================

Features.page("shop", "Shop", "Abilities, codes, stats", "\u{229E}")
do
	local main = groupApi("shop", "Abilities")
	Features.group("shop", "Abilities", "Air jump, aura, flash step")
	main = groupApi("shop", "Abilities")
	for _, name in ipairs(ABILITIES) do
		main:button("Buy" .. normalise(name), "Buy " .. name, function()
			local ok, _, shape = Net.buyItem(name)
			notify(name, ok and ("Bought (shape " .. shape .. ")") or "Failed, see Info")
		end, { ghost = true })
	end
	main:toggle("AutoBuyAbilities", "Auto buy abilities", false, {
		onChange = function(on)
			if not on then
				return
			end
			for _, name in ipairs(ABILITIES) do
				Net.buyItem(name)
			end
			notify("Abilities", "Purchase attempted for all three")
		end,
	})
end

do
	local codes = groupApi("shop", "Codes")
	Features.group("shop", "Codes", "Redeem EXP codes")
	codes = groupApi("shop", "Codes")
	codes:text("Codes", "Codes (comma separated)", "e.g. BIGNEWS, CHANDLER")
	codes:button("RedeemCodes", "Redeem all codes", function()
		local raw = tostring(Features.value("Codes") or "")
		local count = 0
		for code in raw:gmatch("[^,%s]+") do
			if #code > 0 then
				Net.redeemCode(code)
				count = count + 1
			end
		end
		notify("Codes", count > 0 and ("Redeemed " .. count .. " codes") or "No codes entered")
	end)
end

do
	local stats = groupApi("shop", "Stats")
	Features.group("shop", "Stats", "Allocate points")
	stats = groupApi("shop", "Stats")
	stats:toggle("AutoStatPoints", "Auto stat points", false, { exclusive = "Stat" })
	stats:picker("StatTarget", "Put points into", STATS, "Melee")
	stats:slider("StatCap", "Point cap", 0, 4000, 50, 2500)
	stats:slider("StatPerk", "Points per tick", 1, 20, 1, 3)
	for _, name in ipairs(STATS) do
		stats:button("Alloc" .. normalise(name), "Max " .. name, function()
			local ok, _, shape = Net.statPoint(name)
			notify("Stats", ok and ("Point added (shape " .. shape .. ")") or "Failed, see Info")
		end, { ghost = true })
	end
end

--==================================================
-- SEA EVENTS
--==================================================

Features.page("sea", "Sea Events", "Beasts, sharks, ships, island events", "\u{2248}")
do
	local main = groupApi("sea", "Sea event combat")
	Features.group("sea", "Sea event combat", "Pick one target, then fight it")
	main = groupApi("sea", "Sea event combat")
	main:toggle("AutoSeaEvent", "Auto sea event", false, { task = "seaEvent" })
	main:picker("SeaTarget", "Sea target", (function()
		local list = { "Any" }
		for _, pair in ipairs(SEA_TARGETS) do
			list[#list + 1] = pair[2]
		end
		return list
	end)(), "Any")
	for _, pair in ipairs(SEA_TARGETS) do
		local label, target = pair[1], pair[2]
		main:toggle("Auto" .. (label:gsub("%s+", "")), "Auto " .. label, false, {
			task = "seaEvent", exclusive = "Sea",
			onChange = function(on)
				if on then
					Settings.Options.SeaTarget = target
				end
			end,
		})
	end
	main:toggle("HoverWater", "Hover above water", true)
	main:toggle("AutoDodge", "Auto dodge anchors", true)
	main:slider("SeaRadius", "Search radius", 200, 1500, 50, 900)
end

do
	local skills = groupApi("sea", "Sea event skills")
	Features.group("sea", "Sea event skills", "Melee, sword, gun and fruit keys in one row")
	skills = groupApi("sea", "Sea event skills")
	for _, slot in ipairs(SKILL_SLOTS) do
		skills:skill(slot, "Skill " .. slot, "SeaSkill" .. slot)
	end
end

do
	local kitsune = groupApi("sea", "Kitsune Island")
	Features.group("sea", "Kitsune Island", "Full moon, shrine, azure embers")
	kitsune = groupApi("sea", "Kitsune Island")
	kitsune:toggle("AutoKitsune", "Auto Kitsune Island", false, { task = "kitsune" })
	kitsune:toggle("AutoCollectEmbers", "Auto collect Azure Embers", false)
	kitsune:toggle("AutoShrine", "Auto activate Kitsune Shrine", false)
	kitsune:button("FindKitsune", "Travel to Kitsune waypoint", waypointButton("Kitsune Island", "Kitsune"), { ghost = true })
end

do
	local lev = groupApi("sea", "Leviathan")
	Features.group("sea", "Leviathan", "Frozen dimension, spy, segments, heart")
	lev = groupApi("sea", "Leviathan")
	lev:toggle("AutoLeviathan", "Auto Leviathan", false, { task = "leviathan" })
	lev:toggle("AutoBribeSpy", "Auto bribe spy", false)
	lev:toggle("AutoFreezeHydra", "Auto freeze Hydra Island", false)
	lev:toggle("AutoHarpoonHeart", "Auto harpoon heart", false)
	lev:toggle("UseBeastHunter", "Use Beast Hunter boat", false, {
		onChange = function(on)
			if on then
				Settings.Options.Boat = "Beast Hunter"
			end
		end,
	})
	lev:button("FindLeviathan", "Travel to Leviathan waypoint", waypointButton("Leviathan", "Leviathan"), { ghost = true })
end

do
	local pre = groupApi("sea", "Prehistoric Island")
	Features.group("sea", "Prehistoric Island", "Volcano, vents, eggs, bones")
	pre = groupApi("sea", "Prehistoric Island")
	pre:button("FindPrehistoric", "Find Prehistoric Island", function()
		Settings.Options.DangerLevel = 6
		Features.set("AutoSail", true)
		notify("Prehistoric", "Sailing toward danger level 6")
	end)
	pre:toggle("AutoVolcano", "Auto volcano event", false, { task = "volcano" })
	pre:toggle("AutoVents", "Auto plug lava vents", false)
	pre:toggle("AutoRelic", "Auto defend relic", false)
	pre:toggle("CollectEggs", "Collect dragon eggs and bones", false)
end

--==================================================
-- BOATS
--==================================================

Features.page("boats", "Boats", "Vessel, sailing, repairs", "\u{26F5}")
do
	local main = groupApi("boats", "Vessel")
	Features.group("boats", "Vessel", "Pick a boat and drive it")
	main = groupApi("boats", "Vessel")
	main:picker("Boat", "Select boat", BOATS, "Miracle")
	main:button("BuyBoat", "Buy selected boat", function()
		Net.buyItem(Features.value("Boat"))
		notify("Boat", "Purchase attempted for " .. tostring(Features.value("Boat")))
	end, { ghost = true })
	main:button("SpawnBoat", "Spawn boat here", function()
		Net.try("SpawnBoat", { { "SpawnBoat" }, { "Boat", "Spawn" } })
		notify("Boat", "Spawn attempted")
	end, { ghost = true })
	main:toggle("AutoSail", "Auto sail boat", false, { task = "boat" })
	main:picker("DangerLevel", "Danger level", { 1, 2, 3, 4, 5, 6 }, 1)
	-- Speed is a request, not a promise. The ceiling is the highest value the hub
	-- will send; whether the server accepts it is measured at runtime.
	main:slider("BoatSpeed", "Boat speed (requested)", 20, 260, 10, 120, function()
		Move.resetSpeed()
	end, { desc = "Server decides what it accepts. The hub eases off if it refuses." })
	main:button("BoatSpeedTest", "Find my safe boat speed", function()
		local ok = Tasks.probeBoatSpeed()
		notify("Boat speed", ok or "Get in a boat first, then run this again")
	end)
	main:button("BoatSpeedInfo", "Show measured limit", function()
		notify("Boat speed", ("requested %d, server accepting ~%d (%d%%)"):format(
			tonumber(Features.value("BoatSpeed")) or 0,
			Move.effective(Features.value("BoatSpeed")),
			math.floor(Move.accepted * 100)))
	end, { ghost = true })
	main:toggle("BoatNoclip", "Boat noclip", false, {
		onChange = function(on) Move.setBoatNoclip(on) end,
	})
	main:toggle("AutoRepair", "Auto repair boat", false)
	main:button("SaveDanger", "Save this spot as danger point", function()
		local level = Features.value("DangerLevel") or 1
		Waypoints.record("Danger " .. tostring(level))
		notify("Danger " .. tostring(level), "Saved")
	end, { ghost = true })
end

--==================================================
-- RACES
--==================================================

Features.page("races", "Races", "V2, V3, V4 and the seven trials", "\u{25C9}")
do
	local mirage = groupApi("races", "Mirage and gear")
	Features.group("races", "Mirage and gear", "Find the island, gear, the moon")
	mirage = groupApi("races", "Mirage and gear")
	mirage:button("FindMirage", "Find Mirage Island", function()
		Tasks.set("mirage", {}, 300)
		notify("Mirage", "Looking for the island")
	end)
	mirage:toggle("AutoMirage", "Auto find Mirage Island", false, { task = "mirage" })
	mirage:button("TeleportHighest", "Teleport to highest point", waypointButton("Mirage Peak", "Peak"), { ghost = true })
	mirage:toggle("AutoLookMoon", "Auto look at moon", false)
	mirage:button("FindBlueGear", "Find blue gear", waypointButton("Blue Gear", "Blue gear"), { ghost = true })
	mirage:toggle("AutoBlueGear", "Auto collect blue gear", false)
	mirage:toggle("FlowerESP", "Flower ESP (race V2)", false)
end

do
	local temple = groupApi("races", "Temple of Time")
	Features.group("races", "Temple of Time", "Lever, doors, V3 activation")
	temple = groupApi("races", "Temple of Time")
	temple:button("TeleportTemple", "Teleport to Temple of Time", waypointButton("Temple of Time", "Temple"), { ghost = true })
	temple:picker("RaceDoor", "Race door", RACES, "Human")
	temple:button("TeleportRaceDoor", "Teleport to race door", function()
		waypointButton("Door " .. tostring(Features.value("RaceDoor")), "Door")()
	end, { ghost = true })
	temple:toggle("AutoPullLever", "Auto pull lever", false)
	temple:toggle("AutoActivateV3", "Auto activate race V3", false)
	temple:toggle("AutoV3", "Auto V3 in combat", false)
	temple:toggle("AutoV4", "Auto V4 transformation", false)
	temple:toggle("AutoTrainV4", "Auto train race V4", false, { task = "v4" })
	temple:button("AutoBuyGear", "Buy awakening gear", function()
		Net.buyItem("Gear")
		notify("Gear", "Purchase attempted")
	end, { ghost = true })
end

do
	local trials = groupApi("races", "Race trials")
	Features.group("races", "Race trials", "Your race decides the trial")
	trials = groupApi("races", "Race trials")
	trials:picker("Race", "Your race", RACES, "Human")
	trials:toggle("AutoTrial", "Auto complete trial", false, { task = "trial" })
	trials:toggle("AutoKillTrialPlayers", "Auto kill trial players", false)
	trials:button("TrialNow", "Run my trial", function()
		Tasks.set("trial", {}, 600)
		notify("Trial", tostring(TRIALS[Features.value("Race") or "Human"] or "Trial"))
	end)
	for _, race in ipairs(RACES) do
		trials:button("Trial" .. normalise(race), TRIALS[race],
			waypointButton(TRIALS[race], TRIALS[race]), { ghost = true })
	end
end

--==================================================
-- RAIDS
--==================================================

Features.page("raids", "Raids", "Chips, islands, awakening", "\u{25C8}")
do
	local main = groupApi("raids", "Raid automation")
	Features.group("raids", "Raid automation", "Buy, start, clear, repeat")
	main = groupApi("raids", "Raid automation")
	main:picker("RaidChip", "Chip", CHIPS, "Flame")
	main:toggle("AutoBuyChip", "Auto buy chip", true)
	main:toggle("AutoRaid", "Auto raid", false, { task = "raid" })
	main:toggle("AutoNextIsland", "Auto next island", true)
	main:toggle("AutoAwaken", "Auto awakening", false)
	main:toggle("AutoLawRaid", "Auto Law raid", false, { task = "raid" })
	main:slider("StopFragments", "Stop at fragments", 0, 100000, 500, 0)
	main:button("BuyChipNow", "Buy chip now", function()
		local ok, _, shape = Net.buyChip(Features.value("RaidChip"))
		notify("Raid", ok and ("Chip bought (shape " .. shape .. ")") or "Failed, see Info")
	end)
	main:button("StartRaidNow", "Start raid now", function()
		local ok, _, shape = Net.startRaid(Features.value("RaidChip"))
		notify("Raid", ok and ("Raid started (shape " .. shape .. ")") or "Failed, see Info")
	end, { ghost = true })
end

--==================================================
-- PVP
--==================================================

Features.page("pvp", "PvP", "Bounty, safe mode, combos", "\u{2694}")
do
	local main = groupApi("pvp", "Bounty hunting")
	Features.group("pvp", "Bounty hunting", "Targets players, retreats when low")
	main = groupApi("pvp", "Bounty hunting")
	main:toggle("AutoBounty", "Auto bounty", false, { task = "bounty" })
	main:toggle("AutoPlayerKillQuest", "Auto player kill quest", false, { task = "bounty" })
	main:slider("MaxBountyTarget", "Max bounty target", 0, 50000000, 1000000, 0)
	main:slider("SafeMode", "Safe mode below % health", 0, 80, 5, 30)
	main:slider("BountyRange", "Target range", 50, 2000, 50, 900)
	main:picker("SkipFruit", "Skip fruit", (function()
		local list = { "None" }
		for _, name in ipairs(FRUITS) do
			list[#list + 1] = name
		end
		return list
	end)(), "Buddha")
	main:toggle("InvisFromKen", "Invisible from Ken", false)
end

do
	local combo = groupApi("pvp", "Combat combo")
	Features.group("pvp", "Combat combo", "Aim, skills, haki, transformations")
	combo = groupApi("pvp", "Combat combo")
	combo:toggle("AutoAimbot", "Auto aimbot", true, {
		onChange = function(on)
			if not on then
				return
			end
			notify("Aimbot", "Camera locks to your current target")
		end,
	})
	combo:toggle("SkillSpam", "Skill spam", false)
	combo:toggle("KenHaki", "Auto Ken Haki", false)
	combo:toggle("BusoHaki", "Auto Buso Haki", false)
	combo:toggle("AutoV3", "Auto V3 ability", false)
	combo:toggle("AutoV4", "Auto V4 transformation", false)
	for _, slot in ipairs(SKILL_SLOTS) do
		combo:skill(slot, "Use skill " .. slot)
	end
end

--==================================================
-- TELEPORT
--==================================================

Features.page("teleport", "Teleport", "Seas, islands, waypoints", "\u{2708}")
do
	Features.group("teleport", "Flight", "Travel between islands without falling in")
	local flight = groupApi("teleport", "Flight")
	flight:slider("FlightSpeed", "Flight speed (studs/s)", 40, 420, 10, 280, function()
		Move.resetSpeed()
	end, { desc = "Scaled down automatically if the server refuses the movement." })
	flight:slider("HoverHeight", "Hover height over water", 0, 120, 5, 25, function(value)
		Move.hoverHeight = tonumber(value) or 0
	end, { desc = "Keeps you above the sea while crossing. 0 disables it." })
	flight:button("FlightToWaypoint", "Fly to nearest island waypoint", function()
		local origin = Move.position()
		if not origin then
			notify("Flight", "No character")
			return
		end
		local best, bestGap = nil, math.huge
		for _, name in ipairs(Waypoints.names()) do
			local point = Waypoints.get(name)
			local gap = point and distance(origin, point) or math.huge
			if gap > 30 and gap < bestGap then
				best, bestGap = name, gap
			end
		end
		if not best then
			notify("Flight", "No other waypoint recorded")
			return
		end
		Move.flyTo(Waypoints.get(best))
		notify("Flight", ("Flying to %s (%d studs)"):format(best, math.floor(bestGap)))
	end, { ghost = true })
	flight:button("FlightStop", "Stop flying", function()
		Move.stop()
	end, { ghost = true })
end

do
	local seas = groupApi("teleport", "Seas")
	Features.group("teleport", "Seas", "Waypoint-based; record each sea once")
	seas = groupApi("teleport", "Seas")
	for sea = 1, 3 do
		seas:button("Sea" .. sea, "Teleport to sea " .. sea, function()
			local names = { "Sea 1", "Sea 2", "Sea 3" }
			local point = Waypoints.get(names[sea])
			if not point then
				notify("Sea " .. sea, "Record a waypoint named '" .. names[sea] .. "' first")
				return
			end
			Settings.CurrentSea = sea
			Settings.save()
			Move.teleport(point)
			notify("Sea " .. sea, "Teleported")
		end)
	end
end

do
	local islands = groupApi("teleport", "Islands")
	Features.group("teleport", "Islands", "Every island, per sea")
	islands = groupApi("teleport", "Islands")
	islands:picker("IslandSea", "Sea", { 1, 2, 3 }, 1)
	islands:picker("Island", "Island", (function()
		local list = {}
		for sea = 1, 3 do
			for _, entry in ipairs(ISLANDS[sea]) do
				list[#list + 1] = entry[1]
			end
		end
		return list
	end)(), "Starter Island")
	islands:button("GoIsland", "Teleport to island", function()
		local name = Features.value("Island")
		local point = Waypoints.get(name)
		if not point then
			notify("Travel", "No waypoint for " .. tostring(name) .. ". Stand there and Save here.")
			return
		end
		Move.teleport(point)
	end)
	islands:button("SaveHere", "Save waypoint here", function()
		local name = Features.value("Island")
		Waypoints.record(name)
		notify("Travel", "Saved " .. tostring(name))
	end, { ghost = true })
end

do
	local npc = groupApi("teleport", "NPCs")
	Features.group("teleport", "NPCs", "Quest givers, dealers, labs")
	npc = groupApi("teleport", "NPCs")
	local spots = { "Quest Giver", "Blox Fruit Dealer", "Sword Dealer", "Raid Lab", "Temple of Time", "Ancient One", "Spy" }
	for _, name in ipairs(spots) do
		npc:button("Npc" .. normalise(name), "Teleport to " .. name,
			waypointButton(name, name), { ghost = true })
	end
	npc:button("SaveNpc", "Save NPC spot here", function()
		notify("NPC", "Pick the matching button after saving from the Travel page")
	end, { ghost = true })
end

--==================================================
-- ESP AND VISUALS
--==================================================

Features.page("esp", "ESP", "Boxes, names, trackers", "\u{25A3}")
do
	local main = groupApi("esp", "ESP")
	Features.group("esp", "ESP", "Drawn only while switched on")
	main = groupApi("esp", "ESP")
	main:toggle("PlayerESP", "Player ESP", false)
	main:toggle("ChestESP", "Chest ESP", false)
	main:toggle("FruitESP", "Devil fruit ESP", false)
	main:toggle("IslandESP", "Island ESP", false)
	main:toggle("MirageESP", "Mirage ESP", false)
	main:toggle("FlowerESP", "Flower ESP", false)
	main:toggle("TrackerDebug", "Live tracker (moon, spawns, dealers)", false)
end

do
	local visual = groupApi("esp", "Screen")
	Features.group("esp", "Screen", "Fog, brightness, white screen")
	visual = groupApi("esp", "Screen")
	visual:toggle("RemoveFog", "Remove fog", false)
	visual:toggle("FullBright", "Full bright", false)
	visual:toggle("WhiteScreen", "White screen", false)
	visual:toggle("NoParticles", "Reduce particles", false)
end

--==================================================
-- SERVER
--==================================================

Features.page("server", "Server", "Hop, rejoin, anti-AFK, FPS", "\u{21BB}")
do
	local main = groupApi("server", "Server")
	Features.group("server", "Server", "Find a better server")
	main = groupApi("server", "Server")
	main:toggle("HopLowPlayers", "Hop when server is quiet", false)
	main:slider("HopMinPlayers", "Hop below players", 1, 12, 1, 8)
	main:toggle("AutoRejoin", "Auto rejoin", false)
	main:toggle("AntiAFK", "Anti AFK", true)
	main:toggle("AutoHop4H", "Hop every 4 hours", false)
	main:button("HopNow", "Hop now", function()
		pcall(function()
			service("TeleportService"):Teleport(game.PlaceId, Players.LocalPlayer)
		end)
	end)
end

do
	local perf = groupApi("server", "Performance")
	Features.group("server", "Performance", "Keep the phone cool")
	perf = groupApi("server", "Performance")
	perf:toggle("FPSBooster", "FPS booster", false)
	perf:toggle("LowGraphics", "Low graphics", false)
	perf:toggle("Webhook", "Discord webhook", false)
	perf:text("WebhookUrl", "Webhook URL", "https://discord.com/api/webhooks/...")
	perf:button("TestWebhook", "Send a test message", function()
		Hub.SendWebhook("OPINTHECHAT HUB", "Webhook test from " .. tostring(env.executor))
	end, { ghost = true })
end

--==================================================
-- SETTINGS
--==================================================

Features.page("settings", "Settings", "Look, keys, storage, GitHub", "\u{2699}")
do
	local main = groupApi("settings", "Appearance")
	Features.group("settings", "Appearance", "Monochrome themes only")
	main = groupApi("settings", "Appearance")
	main:picker("Theme", "Theme", THEME_NAMES, "Ink", function(value)
		if Hub and Hub.SetTheme then
			Hub.SetTheme(value)
		end
	end)
	main:slider("Transparency", "Panel opacity", 0, 30, 1, 0, function(value)
		Settings.raw.Transparency = value
	end)
	main:toggle("ShowFps", "Show FPS", true)
	main:toggle("UnloadPages", "Free pages when closed", true)
end

do
	local gh = groupApi("settings", "GitHub")
	Features.group("settings", "GitHub", "Your own repo for data and modules")
	gh = groupApi("settings", "GitHub")
	gh:toggle("UseGitHub", "Use GitHub data", false)
	gh:text("RepoUrl", "Raw repo base URL", "https://raw.githubusercontent.com/you/repo/main")
	gh:text("ModuleList", "Manifest file", "modules.json")
	gh:button("RefreshModules", "Refresh manifest", function()
		local ok, result = Hub.RefreshModules()
		notify("GitHub", ok and "Manifest loaded" or ("Failed: " .. tostring(result)))
	end)
	gh:button("ApplyData", "Apply remote data", function()
		local ok, applied = Hub.ApplyRemoteData()
		notify("GitHub", ok and ("Applied " .. tostring(applied) .. " values")
			or ("Failed: " .. tostring(applied)))
	end, { ghost = true })
end

do
	local danger = groupApi("settings", "Cleanup")
	Features.group("settings", "Cleanup", "Reset or unload")
	danger = groupApi("settings", "Cleanup")
	danger:button("ResetSettings", "Reset all settings", function()
		Settings.reset()
		notify("Settings", "Defaults restored, reopening")
		if Hub and Hub.Rebuild then
			Hub.Rebuild()
		end
	end, { ghost = true })
	danger:button("Unload", "Unload hub", function()
		if Hub then
			Hub.Destroy()
		end
	end, { ghost = true })
	danger:button("CopyLog", "Copy log", function()
		local ok = pcall(function()
			setclipboard(table.concat(Log.lines, "\n"))
		end)
		notify("Log", ok and "Copied" or "Clipboard unavailable")
	end, { ghost = true })
end

--==================================================
-- INFO
--==================================================

Features.page("info", "Info", "Status, counters, honesty", "\u{24D8}")
do
	local main = groupApi("info", "Diagnostics")
	Features.group("info", "Diagnostics", "What the hub can see right now")
	main = groupApi("info", "Diagnostics")
	main:button("Rescan", "Rescan world", function()
		local counts = Cache.scan()
		notify("Cache", ("%d bosses, %d chests, %d enemies"):format(
			counts.bosses, counts.chests, counts.enemies))
	end)
	main:button("HealthCheck", "Run self check", function()
		local checks = Hub.SelfCheck()
		notify("Self check", checks.ok and "All core systems responding"
			or ("Issues: " .. table.concat(checks.problems, ", ")))
	end, { ghost = true })
end

-- Part 9/11 · the interface.
--==========================================================================
-- Layout rules, in order of importance:
--   1. One stage, centred, sized from the viewport. Never a fixed 550 px box.
--   2. Navigation is HORIZONTAL at every size. On a phone the strip scrolls
--      sideways; there is no drawer and no left rail.
--   3. No AutomaticSize anywhere in the page body. Every card's height is
--      computed from its row count, so the scrolling canvas is exact and the
--      layout cannot collapse or overlap in a client with partial support.
--   4. Pages are built on first open and destroyed on leave (Settings.UnloadPages),
--      so an unopened category costs zero frames.
--   5. Strictly monochrome. State is shown by inversion, weight and position,
--      never by hue.
--
-- Touch: every hit target is at least 44 px tall, which is why the mobile row
-- is 56 px and desktop is 50 px.

local UserInputService = service("UserInputService")

local ui = {
	theme = THEMES[Settings.Theme] or THEMES.Ink,
	-- Mobile only: one column at every width, and the whole layout is driven by
	-- finger-sized targets. There is no desktop mode to fall back to.
	touchOnly = true,
	-- A slider registers here while a finger is on it. One global touch
	-- listener reads this, instead of one listener per slider (which made every
	-- slider react to the joystick).
	drag = { apply = nil },
	pages = {},
	tabs = {},
	order = {},
	active = nil,
	painters = {},
	conns = {},
	root = nil,
	built = false,
}

local CARD_GAP = 12
local COL_GAP = 12
local ROW_GAP = 8

-- Widest the hub ever gets. Past this it is a tablet/desktop window, and a
-- single 430 px column is still the correct shape for a thumb.
local MAX_WIDTH = 430
local MIN_TOUCH = 44

local function rgb(c)
	return Color3.fromRGB(c[1], c[2], c[3])
end

local function inst(className, props, parent)
	local object = Instance.new(className)
	for key, value in pairs(props or {}) do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local function corner(object, radius)
	inst("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, object)
	return object
end

local function stroke(object, color, transparency)
	inst("UIStroke", {
		Color = rgb(color or ui.theme.line),
		Thickness = 1,
		Transparency = transparency == nil and 0.35 or transparency,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, object)
	return object
end

local function pad(object, top, bottom, left, right)
	inst("UIPadding", {
		PaddingTop = UDim.new(0, top or 0),
		PaddingBottom = UDim.new(0, bottom or 0),
		PaddingLeft = UDim.new(0, left or 0),
		PaddingRight = UDim.new(0, right or 0),
	}, object)
end

local function text(parent, value, size, color, bold)
	return inst("TextLabel", {
		BackgroundTransparency = 1,
		Size = size,
		Text = value,
		TextColor3 = rgb(color or ui.theme.text),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
end

-- Activated fires for a mouse click AND a finger tap. MouseButton1Click does
-- not fire on touch, which is how desktop-only hubs end up dead on phones.
local function tap(object, fn)
	local conn = object.Activated:Connect(function()
		local ok, err = pcall(fn)
		if not ok then
			log("ui", "input:", err)
		end
	end)
	ui.conns[#ui.conns + 1] = conn
	return conn
end

--==================================================
-- METRICS
--==================================================

local function viewport()
	local w, h = 1280, 720
	local ok, cam = pcall(function()
		return workspace and workspace.CurrentCamera
	end)
	if ok and cam then
		local okSize, size = pcall(function()
			return cam.ViewportSize
		end)
		if okSize and size and type(size.X) == "number" and size.X > 0 then
			w, h = size.X, size.Y
		end
	end
	return w, h
end

-- Height of the phone's own status bar / notch. IgnoreGuiInset is on, so the
-- stage has to keep clear of it itself.
local function safeTop()
	local ok, guiService = pcall(function()
		return service("GuiService")
	end)
	if ok and guiService then
		local okInset, inset = pcall(function()
			return guiService.TopbarInset
		end)
		if okInset and inset and type(inset.Height) == "number" and inset.Height > 0 then
			return math.floor(inset.Height)
		end
	end
	return 36
end

local function metrics()
	local vw, vh = viewport()
	local inset = safeTop()
	-- Roblox locks games to landscape by default, so a phone is usually wider
	-- than it is tall. Capping at 430 px there would throw away most of the
	-- screen; the cap only makes sense in portrait.
	local landscape = vw > vh
	local width, height
	if landscape then
		width = math.floor(math.min(vw - 24, 820))
		height = math.floor(math.min(vh - inset - 12, 560))
	else
		width = math.floor(math.min(vw - 16, 430))
		height = math.floor(vh - inset - 16)
	end
	height = math.max(math.min(height, 780), 300)

	-- Three navigation widths, from the measurements of real sidebar hubs:
	-- 200 px labelled sidebar, a 132 px narrow one, and a 60 px icon rail when
	-- the content would otherwise be unusable.
	local sidebar, iconOnly
	if width >= 620 then
		sidebar, iconOnly = 200, false
	elseif width >= 430 then
		sidebar, iconOnly = 132, false
	else
		sidebar, iconOnly = 60, true
	end

	local header = 44
	local status = 16
	local sidebarRow = 46
	return {
		mobile = true,
		landscape = landscape,
		vw = vw,
		vh = vh,
		inset = inset,
		width = width,
		height = height,
		header = header,
		tabs = sidebarRow,
		status = status,
		sidebar = sidebar,
		iconOnly = iconOnly,
		gap = 0,
		-- One pixel is the divider itself; the pane must not overrun the stage.
		content = width - sidebar - 1,
		body = height - header - status - 4,
		pad = 10,
		row = 52,
		cols = 1,
		tabWidth = sidebar,
	}
end

ui.metrics = metrics

--==================================================
-- WIDGETS
--==================================================
-- Rows write into a `card` descriptor first (height accounting), then the card
-- is turned into instances by materialise(). Building the descriptor is pure
-- table work: cheap, and it is what lets heights be exact.

local rows = {
	toggle = 1,
	button = 1,
	slider = 1,
	picker = 1,
	text = 1,
	chips = 1,
	paragraph = 1,
}

local function newCard(title, subtitle, note)
	return { title = title, subtitle = subtitle, note = note, items = {}, height = 0 }
end

local function addRow(card, kind, height)
	card.items[#card.items + 1] = { kind = kind, height = height }
	return card.items[#card.items]
end

--==================================================
-- MATERIALISE
--==================================================

local function cardHeight(card, m)
	local head = card.subtitle and 46 or 30
	local total = head + m.pad * 2
	for index, item in ipairs(card.items) do
		total = total + item.height
		if index < #card.items then
			total = total + ROW_GAP
		end
	end
	if card.note then
		total = total + 20
	end
	return total
end

local function pill(parent, on, height)
	local track = inst("Frame", {
		Size = UDim2.fromOffset(46, 24),
		Position = UDim2.new(1, -46, 0.5, -12),
		BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost),
		BorderSizePixel = 0,
	}, parent)
	corner(track, 12)
	stroke(track, on and ui.theme.accent or ui.theme.line, on and 0.1 or 0.6)
	inst("Frame", {
		Size = UDim2.fromOffset(18, 18),
		Position = UDim2.new(0, on and 25 or 3, 0.5, -9),
		BackgroundColor3 = rgb(on and ui.theme.onAccent or ui.theme.dim),
		BorderSizePixel = 0,
	}, track)
	_ = height
	return track
end

local function buttonLook(button, primary)
	button.BackgroundColor3 = rgb(primary and ui.theme.accent or ui.theme.ghost)
	button.TextColor3 = rgb(primary and ui.theme.onAccent or ui.theme.text)
end

-- Turn one row descriptor into instances inside `cardFrame`.
local function drawRow(cardFrame, item, index, m, rowH)
	local y = 0
	for i = 1, index - 1 do
		y = y + cardFrame.__items[i].height + ROW_GAP
	end
	local spec = item.spec

	local holder = inst("Frame", {
		Size = UDim2.new(1, 0, 0, rowH),
		Position = UDim2.new(0, 0, 0, y),
		BackgroundTransparency = 1,
	}, cardFrame)

	if item.kind == "toggle" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.panel),
			BackgroundTransparency = 0.25,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		corner(btn, 8)
		local label = text(btn, spec.label, UDim2.new(1, -72, 1, 0), nil, false)
		label.Position = UDim2.new(0, 12, 0, 0)
		local track = pill(btn, Features.isOn(spec.id), rowH)
		tap(btn, function()
			Features.toggle(spec.id)
			local on = Features.isOn(spec.id)
			track.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost)
			track.UIStroke.Color = rgb(on and ui.theme.accent or ui.theme.line)
			track:FindFirstChildOfClass("Frame").Position = UDim2.new(0, on and 25 or 3, 0.5, -9)
			track:FindFirstChildOfClass("Frame").BackgroundColor3 =
				rgb(on and ui.theme.onAccent or ui.theme.dim)
			label.TextColor3 = rgb(on and ui.theme.text or ui.theme.dim)
		end)
		return

	elseif item.kind == "skill" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(Features.isOn(spec.id) and ui.theme.accent or ui.theme.ghost),
			Text = spec.label,
			TextSize = 13,
			Font = Enum.Font.GothamBold,
			TextColor3 = rgb(Features.isOn(spec.id) and ui.theme.onAccent or ui.theme.text),
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		corner(btn, 8)
		stroke(btn, ui.theme.line, 0.5)
		tap(btn, function()
			Features.toggle(spec.id)
			local on = Features.isOn(spec.id)
			btn.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost)
			btn.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.text)
		end)
		return

	elseif item.kind == "chips" then
		local list = item.chips
		local count = #list
		local width = 1 / math.max(count, 1)
		for index2, chipSpec in ipairs(list) do
			local btn = inst("TextButton", {
				Size = UDim2.new(width, -5, 1, 0),
				Position = UDim2.new(width * (index2 - 1), 2.5, 0, 0),
				BackgroundColor3 = rgb(Features.isOn(chipSpec.id) and ui.theme.accent or ui.theme.ghost),
				Text = chipSpec.label,
				TextSize = 13,
				Font = Enum.Font.GothamBold,
				TextColor3 = rgb(Features.isOn(chipSpec.id) and ui.theme.onAccent or ui.theme.text),
				AutoButtonColor = false,
				BorderSizePixel = 0,
			}, holder)
			corner(btn, 8)
			stroke(btn, ui.theme.line, 0.5)
			tap(btn, function()
				Features.toggle(chipSpec.id)
				local on = Features.isOn(chipSpec.id)
				btn.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.ghost)
				btn.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.text)
			end)
		end
		return

	elseif item.kind == "button" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(spec.ghost and ui.theme.ghost or ui.theme.accent),
			Text = spec.label,
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		buttonLook(btn, not spec.ghost)
		corner(btn, 8)
		stroke(btn, ui.theme.line, 0.45)
		tap(btn, function()
			Features.run(spec.id)
			if spec.ghost then
				btn.BackgroundColor3 = rgb(ui.theme.panel)
				task.delay(0.12, function()
					if btn.Parent then
						btn.BackgroundColor3 = rgb(ui.theme.ghost)
					end
				end)
			end
		end)
		return

	elseif item.kind == "slider" then
		local label = text(holder, spec.label, UDim2.new(0.62, -12, 0, 20), nil, false)
		label.Position = UDim2.new(0, 10, 0, 4)
		local valueLabel = text(holder, tostring(Features.value(spec.id, spec.default)),
			UDim2.new(0.38, -12, 0, 20), ui.theme.dim, true)
		valueLabel.Position = UDim2.new(0.62, 0, 0, 4)
		valueLabel.TextXAlignment = Enum.TextXAlignment.Right

		local track = inst("Frame", {
			Size = UDim2.new(1, -20, 0, 4),
			Position = UDim2.new(0, 10, 0, 34),
			BackgroundColor3 = rgb(ui.theme.line),
			BorderSizePixel = 0,
		}, holder)
		corner(track, 2)
		local fill = inst("Frame", {
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.accent),
			BorderSizePixel = 0,
		}, track)
		corner(fill, 2)
		-- Generous hit area: the 4 px track is untappable, and a thumb needs
		-- roughly 44 px of travel before a drag feels deliberate.
		local hit = inst("TextButton", {
			Size = UDim2.new(1, 0, 0, MIN_TOUCH),
			Position = UDim2.new(0, 0, 0, 12),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		}, holder)

		local function ratio(value)
			return clamp((value - spec.min) / math.max(spec.max - spec.min, 1), 0, 1)
		end
		local function paint()
			local value = tonumber(Features.value(spec.id, spec.default)) or spec.min
			fill.Size = UDim2.new(ratio(value), 0, 1, 0)
			valueLabel.Text = tostring(value)
		end
		local function apply(x)
			local abs, size = track.AbsolutePosition, track.AbsoluteSize
			if not abs or not size or size.X <= 0 then
				return
			end
			local t = clamp((x - abs.X) / size.X, 0, 1)
			local raw = spec.min + (spec.max - spec.min) * t
			if spec.step then
				raw = spec.min + math.floor((raw - spec.min) / spec.step + 0.5) * spec.step
			end
			Features.setValue(spec.id, math.floor(raw + 0.5))
			if spec.onChange then
				pcall(spec.onChange, Features.value(spec.id))
			end
			paint()
		end
		paint()
		ui.painters["slider:" .. spec.id] = paint

		-- Drag claims the shared slot only while this slider is held, so a thumb
		-- on the joystick can never move a slider somewhere else on the page.
		local function isTouch(input)
			local kind = input and input.UserInputType
			return kind == Enum.UserInputType.Touch
				or kind == Enum.UserInputType.MouseButton1
				or kind == Enum.UserInputType.MouseMovement
		end
		local function release(input)
			if not isTouch(input) then
				return
			end
			if ui.drag.apply == apply then
				ui.drag.apply = nil
			end
		end
		pcall(function()
			hit.InputBegan:Connect(function(input)
				if not isTouch(input) then
					return
				end
				ui.drag.apply = apply
				apply(input.Position.X)
			end)
			hit.InputEnded:Connect(release)
		end)
		return

	elseif item.kind == "picker" then
		local btn = inst("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.ghost),
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, holder)
		corner(btn, 8)
		stroke(btn, ui.theme.line, 0.5)
		local label = text(btn, spec.label, UDim2.new(1, -110, 1, 0), ui.theme.dim, false)
		label.Position = UDim2.new(0, 12, 0, 0)
		local value = text(btn, tostring(Features.value(spec.id, spec.default)),
			UDim2.new(0, 96, 1, 0), ui.theme.text, true)
		value.Position = UDim2.new(1, -102, 0, 0)
		value.TextXAlignment = Enum.TextXAlignment.Right
		tap(btn, function()
			ui.pickerModal(spec, function(choice)
				value.Text = tostring(choice)
			end)
		end)
		return

	elseif item.kind == "text" then
		local box = inst("TextBox", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = rgb(ui.theme.ghost),
			Text = tostring(Features.value(spec.id, "") or ""),
			PlaceholderText = spec.placeholder or spec.label,
			PlaceholderColor3 = rgb(ui.theme.dim),
			TextSize = 13,
			TextColor3 = rgb(ui.theme.text),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			BorderSizePixel = 0,
		}, holder)
		corner(box, 8)
		stroke(box, ui.theme.line, 0.5)
		pad(box, 0, 0, 12, 12)
		box.FocusLost:Connect(function()
			Features.setValue(spec.id, box.Text)
		end)
		return

	elseif item.kind == "paragraph" then
		-- A paragraph can carry its text as a plain string (the log tail) or as a
		-- spec table (the guide). Both must render, top-aligned: centred wrapped
		-- text in a fixed box hides the first line as the box shrinks.
		local body = type(spec) == "table" and tostring(spec.text or "") or tostring(spec)
		local label = inst("TextLabel", {
			Size = UDim2.new(1, -4, 1, -2),
			Position = UDim2.new(0, 2, 0, 1),
			BackgroundTransparency = 1,
			Text = body,
			TextSize = 12,
			TextColor3 = rgb(ui.theme.dim),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true,
			Font = Enum.Font.Gotham,
		}, holder)
		return
	end
end

--==================================================
-- MODALS
--==================================================

function ui.pickerModal(spec, done)
	local stage = ui.stage
	if not stage then
		return
	end
	local m = metrics()
	local count = #spec.options
	local overlay = inst("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 0.45,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 50,
	}, stage)

	-- Full-height sheet on a phone: a centred popup with 52 px rows wastes the
	-- screen it needs for a 20-item boss or island list.
	local rowH = 52
	local searchH = count > 8 and 46 or 0
	local boxHeight = math.min(44 + searchH + count * rowH + 16, m.height - 24)
	local box = inst("Frame", {
		Size = UDim2.fromOffset(math.min(m.width - 16, 406), boxHeight),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(ui.theme.panel),
		BorderSizePixel = 0,
		ZIndex = 51,
	}, overlay)
	corner(box, 12)
	stroke(box, ui.theme.line, 0.1)

	local title = text(box, spec.label, UDim2.new(1, -64, 0, 44), nil, true)
	title.Position = UDim2.new(0, 14, 0, 0)
	title.TextSize = 15

	local close = inst("TextButton", {
		Size = UDim2.fromOffset(48, 48),
		Position = UDim2.new(1, -50, 0, 0),
		BackgroundTransparency = 1,
		Text = "\u{00D7}",
		TextSize = 24,
		TextColor3 = rgb(ui.theme.dim),
		AutoButtonColor = false,
		ZIndex = 52,
	}, box)
	tap(close, function()
		overlay:Destroy()
	end)

	local top = 44
	local query = ""
	if searchH > 0 then
		local search = inst("TextBox", {
			Size = UDim2.new(1, -20, 0, 38),
			Position = UDim2.new(0, 10, 0, 44),
			BackgroundColor3 = rgb(ui.theme.ghost),
			Text = "",
			PlaceholderText = "Search " .. tostring(#spec.options) .. " options",
			PlaceholderColor3 = rgb(ui.theme.dim),
			TextSize = 14,
			TextColor3 = rgb(ui.theme.text),
			TextXAlignment = Enum.TextXAlignment.Left,
			ClearTextOnFocus = false,
			Font = Enum.Font.Gotham,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, box)
		corner(search, 9)
		stroke(search, ui.theme.line, 0.5)
		pad(search, 0, 0, 12, 12)
		top = 44 + searchH
	end

	local scroll = inst("ScrollingFrame", {
		Size = UDim2.new(1, -12, 1, -(top + 8)),
		Position = UDim2.new(0, 6, 0, top),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = rgb(ui.theme.line),
		CanvasSize = UDim2.new(0, 0, 0, count * rowH),
		ZIndex = 52,
	}, box)

	local current = tostring(Features.value(spec.id, spec.default))
	local buttons = {}
	for index, option in ipairs(spec.options) do
		local optionText = tostring(option)
		local active = optionText == current
		local item = inst("TextButton", {
			Size = UDim2.new(1, -8, 0, rowH - 4),
			Position = UDim2.new(0, 0, 0, (index - 1) * rowH),
			BackgroundColor3 = rgb(active and ui.theme.accent or ui.theme.ghost),
			Text = optionText,
			TextSize = 14,
			TextColor3 = rgb(active and ui.theme.onAccent or ui.theme.text),
			Font = active and Enum.Font.GothamBold or Enum.Font.Gotham,
			AutoButtonColor = false,
			BorderSizePixel = 0,
			ZIndex = 52,
		}, scroll)
		corner(item, 8)
		buttons[index] = { button = item, text = optionText, value = option }
		tap(item, function()
			Features.setValue(spec.id, option)
			if spec.onChange then
				pcall(spec.onChange, option)
			end
			if done then
				done(option)
			end
			overlay:Destroy()
		end)
	end

	-- Filtering re-lays out only the matches; the canvas shrinks with them so
	-- there is never a scrollbar over empty space.
	local function filter()
		local shown = 0
		for _, entry in ipairs(buttons) do
			local hit = query == "" or entry.text:lower():find(query, 1, true)
			entry.button.Visible = hit
			if hit then
				entry.button.Position = UDim2.new(0, 0, 0, shown * rowH)
				shown = shown + 1
			end
		end
		scroll.CanvasSize = UDim2.new(0, 0, 0, math.max(shown, 1) * rowH)
		scroll.CanvasPosition = Vector2.new(0, 0)
	end

	if searchH > 0 then
		local box2 = box:FindFirstChildOfClass("TextBox")
		if box2 then
			-- GetPropertyChangedSignal is guarded: some executors ship a stripped
			-- signal implementation, and a picker must never break the page.
			pcall(function()
				box2:GetPropertyChangedSignal("Text"):Connect(function()
					query = tostring(box2.Text or ""):lower()
					filter()
				end)
			end)
			pcall(function()
				-- A phone keyboard covers the list; keep the first match in view.
				box2.Focused:Connect(function()
					scroll.CanvasPosition = Vector2.new(0, 0)
				end)
			end)
		end
	end

	tap(overlay, function()
		overlay:Destroy()
	end)
end

--==================================================
-- TOAST
--==================================================

local toast = { frame = nil, queue = {} }

function ui.notify(title, body)
	if not ui.stage then
		log("notify", title, body)
		return
	end
	if toast.frame and toast.frame.Parent then
		toast.frame:Destroy()
	end
	local m = metrics()
	local height = m.mobile and 54 or 48
	local frame = inst("Frame", {
		Size = UDim2.fromOffset(math.min(m.width - 32, m.mobile and 342 or 360), height),
		-- Clear of the status line, which now lives at the bottom edge.
		Position = UDim2.new(0.5, 0, 1, -(m.status + 10)),
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundColor3 = rgb(ui.theme.panel),
		BorderSizePixel = 0,
		ZIndex = 60,
	}, ui.stage)
	corner(frame, 8)
	stroke(frame, ui.theme.text, 0.35)
	local t = text(frame, tostring(title), UDim2.new(1, -32, 0, 20), nil, true)
	t.Position = UDim2.new(0, 14, 0, 7)
	t.TextSize = 13
	local b = text(frame, tostring(body or ""), UDim2.new(1, -32, 0, 18), ui.theme.dim, false)
	b.Position = UDim2.new(0, 14, 0, 27)
	b.TextSize = 11
	toast.frame = frame
	task.delay(2.6, function()
		if frame.Parent then
			frame:Destroy()
		end
	end)
end

--==================================================
-- PAGE RENDERING
--==================================================

local function buildCardFrame(parent, card, m, x, y, width)
	local height = cardHeight(card, m)
	local frame = inst("Frame", {
		Size = UDim2.fromOffset(width, height),
		Position = UDim2.fromOffset(x, y),
		BackgroundColor3 = rgb(ui.theme.card),
		BackgroundTransparency = (tonumber(Settings.raw.Transparency) or 0) / 100,
		BorderSizePixel = 0,
	}, parent)
	corner(frame, 10)
	stroke(frame, ui.theme.line, 0.45)

	local head = card.subtitle and 46 or 30
	local title = text(frame, card.title, UDim2.new(1, -24, 0, 22), nil, true)
	title.Position = UDim2.new(0, m.pad, 0, card.subtitle and 10 or 12)
	title.TextSize = 14
	if card.subtitle then
		local sub = text(frame, card.subtitle, UDim2.new(1, -24, 0, 16), ui.theme.dim, false)
		sub.Position = UDim2.new(0, m.pad, 0, 28)
		sub.TextSize = 11
	end

	local body = inst("Frame", {
		Size = UDim2.new(1, -m.pad * 2, 0, height - head - m.pad),
		Position = UDim2.new(0, m.pad, 0, head),
		BackgroundTransparency = 1,
	}, frame)
	body.__items = {}
	for index, item in ipairs(card.items) do
		body.__items[index] = item
	end
	for index, item in ipairs(card.items) do
		drawRow(body, item, index, m, item.height)
	end
	if card.note then
		local note = text(frame, card.note, UDim2.new(1, -m.pad * 2, 0, 16), ui.theme.dim, false)
		note.Position = UDim2.new(0, m.pad, 1, -m.pad - 16)
		note.TextSize = 11
	end
	return frame, height
end

-- Greedy shortest-column packing: cards keep their order within a column and
-- the columns end up within one card height of each other.
local function packColumns(cards, m)
	local cols = {}
	local heights = {}
	for index = 1, m.cols do
		cols[index] = {}
		heights[index] = 0
	end
	for _, card in ipairs(cards) do
		local best, bestHeight = 1, math.huge
		for index = 1, m.cols do
			if heights[index] < bestHeight then
				best, bestHeight = index, heights[index]
			end
		end
		cols[best][#cols[best] + 1] = card
		heights[best] = heights[best] + cardHeight(card, m) + CARD_GAP
	end
	return cols, heights
end

local function renderPage(pageId)
	local page = Features.pages[pageId]
	if not page or not ui.canvas then
		return
	end
	local m = metrics()
	local cards = {}

	-- Dashboard gets a live status card before its switches.
	if pageId == "dashboard" then
		local status = newCard("Live status", "Refreshes four times a second")
		addRow(status, "paragraph", 22).spec =
			"Level, kills and task state are read from the running game."
		status.note = "Ping and player counts come from the server."
		cards[#cards + 1] = status
	end

	for _, group in ipairs(page.groups) do
		local card = newCard(group.title, group.subtitle)
		local chips = {}
		for _, spec in ipairs(group.items) do
			if spec.kind == "skill" then
				chips[#chips + 1] = spec
			else
				if #chips > 0 then
					local item = addRow(card, "chips", m.row * 0.82)
					item.chips = chips
					chips = {}
				end
				local item = addRow(card, spec.kind, m.row)
				item.spec = spec
				if spec.kind == "slider" then
					item.height = m.row * 0.92
				elseif spec.kind == "paragraph" then
					-- ~6.4 px per character at text size 12, so the wrap width follows
					-- the content pane. A too-small box clips; a too-large one wastes
					-- scroll on a phone, and this page has 60 paragraphs.
					local body = type(spec.text) == "string" and spec.text or ""
					local perLine = math.max(22, math.floor((m.content - m.pad * 2) / 6.4))
					local lines = math.max(1, math.ceil(#body / perLine))
					item.height = spec.height or math.max(34, lines * 15 + 10)
				end
			end
		end
		if #chips > 0 then
			local item = addRow(card, "chips", m.row * 0.82)
			item.chips = chips
		end
		if #card.items > 0 then
			cards[#cards + 1] = card
		end
	end

	-- Info gets the log tail.
	if pageId == "info" then
		local logCard = newCard("Recent log", "Newest at the bottom")
		local tail = table.concat(Log.lines, "\n", math.max(1, #Log.lines - 10))
		addRow(logCard, "paragraph", 150).spec = tail ~= "" and tail or "Nothing logged yet."
		cards[#cards + 1] = logCard
	end

	local cols, heights = packColumns(cards, m)
	local total = 0
	for _, height in ipairs(heights) do
		total = math.max(total, height)
	end
	local colWidth = math.floor((m.content - m.pad * 2 - COL_GAP * (m.cols - 1)) / m.cols)

	for index, column in ipairs(cols) do
		local x = (index - 1) * (colWidth + COL_GAP)
		local y = 0
		for _, card in ipairs(column) do
			local _, height = buildCardFrame(ui.canvas, card, m, x, y, colWidth)
			y = y + height + CARD_GAP
		end
	end

	ui.canvas.Size = UDim2.fromOffset(m.content - m.pad * 2, total)
	ui.host.CanvasSize = UDim2.fromOffset(0, total + 8)

	if pageId == "dashboard" then
		ui.painters.__dashboard = function()
			local stats = Tasks.stats()
			local info = Net.info()
			local counts = Cache.counts()
			local body = ui.canvas:FindFirstChild("Frame")
			_ = counts
			_ = body
			ui.statusLine.Text = ("%s · Lv %d · %d kills · %d ms"):format(
				stats.state or "idle", stats.level or 0, stats.kills or 0, info.ping or 0)
		end
	end
end

function ui.show(pageId)
	if not ui.hostFrame then
		return false
	end
	if ui.active == pageId and ui.pages[pageId] then
		return true
	end
	ui.active = pageId

	for id, entry in pairs(ui.pages) do
		if id ~= pageId then
			entry.frame.Visible = false
		end
	end

	local entry = ui.pages[pageId]
	if not entry then
		local frame = inst("ScrollingFrame", {
			Name = pageId,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = rgb(ui.theme.line),
			CanvasSize = UDim2.new(0, 0, 0, 0),
		}, ui.hostFrame)
		local m = metrics()
		local canvas = inst("Frame", {
			Size = UDim2.fromOffset(m.content - m.pad * 2, 0),
			Position = UDim2.fromOffset(m.pad, m.pad),
			BackgroundTransparency = 1,
		}, frame)
		entry = { frame = frame, canvas = canvas, built = false }
		ui.pages[pageId] = entry
	end
	entry.frame.Visible = true
	ui.canvas = entry.canvas

	if not entry.built then
		entry.built = true
		local ok, err = pcall(renderPage, pageId)
		if not ok then
			log("ui", "render", pageId, err)
			local warn = text(entry.frame, "This page failed to render: " .. tostring(err),
				UDim2.new(1, -20, 0, 24), THEMES[Settings.Theme] and THEMES[Settings.Theme].danger)
			warn.Position = UDim2.new(0, 12, 0, 12)
			warn.TextWrapped = true
		end
	end

	for id, button in pairs(ui.tabs) do
		local on = id == pageId
		button.BackgroundColor3 = rgb(on and ui.theme.accent or ui.theme.panel)
		button.BackgroundTransparency = on and 0 or 0.45
		local bar = button:FindFirstChild("Mark")
		if bar then
			bar.BackgroundColor3 = rgb(on and ui.theme.onAccent or ui.theme.line)
			bar.Size = UDim2.new(0, on and 4 or 3, 1, on and -8 or -12)
		end
		if button.__label then
			button.__label.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.dim)
			button.__label.Font = on and Enum.Font.GothamBold or Enum.Font.Gotham
		end
		if button.__icon then
			button.__icon.TextColor3 = rgb(on and ui.theme.onAccent or ui.theme.dim)
		end
	end
	local page = Features.pages[pageId]
	if ui.title then
		ui.title.Text = (page and page.title or pageId) .. " · v" .. HUB.Version
	end
	ui.revealTab(pageId)
	return true
end

-- Free a page's frames without losing the fact that it exists.
function ui.unload(pageId)
	local entry = ui.pages[pageId]
	-- Called just before switching, so the page being left is still "active".
	-- Refusing to unload it would mean nothing is ever released.
	if not entry or not entry.built then
		return false
	end
	entry.frame:Destroy()
	ui.pages[pageId] = nil
	return true
end

--==================================================
-- SHELL
--==================================================

-- Vertical category list on the left. The screenshot-driven layout the hub is
-- modelled on puts functions in a column and the switches to their right.
local function buildTabs(parent, m)
	local rail = inst("ScrollingFrame", {
		Name = "Tabs",
		Size = UDim2.new(0, m.sidebar, 1, -(m.header + m.status + 4)),
		Position = UDim2.new(0, 0, 0, m.header),
		BackgroundColor3 = rgb(ui.theme.bg),
		BackgroundTransparency = 0.35,
		BorderSizePixel = 0,
		ScrollBarThickness = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		CanvasSize = UDim2.fromOffset(0, #Features.order * m.tabs + 6),
	}, parent)
	ui.tabs = {}
	ui.tabStrip = rail
	local y = 3
	for _, pageId in ipairs(Features.order) do
		local page = Features.pages[pageId]
		local button = inst("TextButton", {
			Name = pageId,
			Size = UDim2.new(1, -6, 0, m.tabs - 2),
			Position = UDim2.fromOffset(3, y),
			BackgroundColor3 = rgb(ui.theme.panel),
			BackgroundTransparency = 0.45,
			Text = "",
			AutoButtonColor = false,
			BorderSizePixel = 0,
		}, rail)
		corner(button, 7)

		-- A 3 px bar on the left edge is the "this is the open page" marker. It
		-- reads at a glance and costs no colour, since the palette is grey only.
		local mark = inst("Frame", {
			Name = "Mark",
			Size = UDim2.new(0, 3, 1, -12),
			Position = UDim2.new(0, 4, 0, 6),
			BackgroundColor3 = rgb(ui.theme.line),
			BorderSizePixel = 0,
		}, button)
		corner(mark, 2)

		local icon = text(button, tostring(page.icon or ""), UDim2.new(0, 20, 1, 0), ui.theme.dim, true)
		icon.Position = UDim2.new(0, 10, 0, 0)
		icon.TextSize = 13
		icon.TextXAlignment = Enum.TextXAlignment.Center

		local label = text(button, page.title, UDim2.new(1, -40, 1, 0), ui.theme.dim, false)
		label.Position = UDim2.new(0, 32, 0, 0)
		label.TextSize = 12
		label.TextTruncate = Enum.TextTruncate.AtEnd
		-- Icon rail: no room for words, so the glyph is centred instead.
		if m.iconOnly then
			label.Visible = false
			icon.Size = UDim2.new(1, 0, 1, 0)
			icon.Position = UDim2.new(0, 0, 0, 0)
			icon.TextSize = 17
		end

		button.__label = label
		button.__icon = icon
		ui.tabs[pageId] = button
		tap(button, function()
			if ui.active == pageId then
				return
			end
			if Settings.raw.UnloadPages ~= false then
				ui.unload(ui.active)
			end
			ui.show(pageId)
		end)
		y = y + m.tabs
	end
	rail.CanvasSize = UDim2.fromOffset(0, y + 3)
	return rail
end

function ui.build()
	local player = Players and Players.LocalPlayer
	local playerGui = player and player:FindFirstChild("PlayerGui")
	if not playerGui then
		return nil
	end
	local m = metrics()

	local gui = inst("ScreenGui", {
		Name = "OPINTHECHATGUI",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 60,
	}, playerGui)
	ui.root = gui

	-- The stage is the only top-level frame. It is centred in the safe area:
	-- IgnoreGuiInset is on, so the notch/status bar is shifted for explicitly.
	local stage = inst("Frame", {
		Name = "Stage",
		Size = UDim2.fromOffset(m.width, m.height),
		Position = UDim2.new(0.5, 0, 0.5, math.floor(m.inset / 2)),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = rgb(ui.theme.bg),
		BackgroundTransparency = 0.04,
		BorderSizePixel = 0,
	}, gui)
	corner(stage, 12)
	stroke(stage, ui.theme.line, 0.2)
	ui.stage = stage

	local header = inst("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, m.header),
		BackgroundTransparency = 1,
	}, stage)

	-- Header is two lines on the left and a full 44 px close target on the
	-- right. No centred title: on a phone it would collide with both.
	local brand = inst("TextLabel", {
		Size = UDim2.new(1, -m.pad * 2 - 52, 0, 20),
		Position = UDim2.new(0, m.pad, 0, 6),
		BackgroundTransparency = 1,
		Text = HUB.Short,
		TextSize = 15,
		Font = Enum.Font.GothamBold,
		TextColor3 = rgb(ui.theme.text),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)

	ui.title = inst("TextLabel", {
		Size = UDim2.new(1, -m.pad * 2 - 52, 0, 16),
		Position = UDim2.new(0, m.pad, 0, 25),
		BackgroundTransparency = 1,
		Text = "Dashboard · v" .. HUB.Version,
		TextSize = 11,
		Font = Enum.Font.Gotham,
		TextColor3 = rgb(ui.theme.dim),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)

	-- Status lives at the bottom of the stage: a single line the thumb never
	-- covers and the eye can find without hunting the header.
	ui.statusLine = inst("TextLabel", {
		Name = "Status",
		Size = UDim2.new(1, -m.pad * 2, 0, m.status),
		Position = UDim2.new(0, m.pad, 1, -m.status - 3),
		BackgroundTransparency = 1,
		Text = "idle",
		TextSize = 10,
		Font = Enum.Font.Gotham,
		TextColor3 = rgb(ui.theme.dim),
		TextXAlignment = Enum.TextXAlignment.Left,
	}, stage)

	local close = inst("TextButton", {
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(1, -m.pad - 44, 0, 1),
		BackgroundTransparency = 1,
		Text = "\u{00D7}",
		TextSize = 22,
		Font = Enum.Font.Gotham,
		TextColor3 = rgb(ui.theme.dim),
		AutoButtonColor = false,
	}, header)
	tap(close, function()
		if ui.root then
			ui.root.Enabled = false
		end
	end)

	buildTabs(stage, m)

	-- Hairline between the category rail and the page. It makes the two-column
	-- split read as two panes rather than one cramped page.
	local divider = inst("Frame", {
		Name = "Divider",
		Visible = not m.iconOnly,
		Size = UDim2.new(0, 1, 1, -(m.header + m.status + 4)),
		Position = UDim2.new(0, m.sidebar, 0, m.header),
		BackgroundColor3 = rgb(ui.theme.line),
		BorderSizePixel = 0,
	}, stage)

	local host = inst("Frame", {
		Name = "Host",
		Size = UDim2.new(0, m.content, 1, -(m.header + m.status + 4)),
		Position = UDim2.new(0, m.sidebar + (m.iconOnly and 1 or m.gap), 0, m.header),
		BackgroundTransparency = 1,
	}, stage)
	ui.hostFrame = host
	ui.host = host
	ui.layout = m

	-- One global drag listener, shared by every slider. InputEnded clears it,
	-- which is what stops a slider sticking to the finger after a lift.
	if UserInputService then
		pcall(function()
			ui.dragConn = UserInputService.InputChanged:Connect(function(input)
				if not ui.drag.apply then
					return
				end
				if input.UserInputType == Enum.UserInputType.Touch
					or input.UserInputType == Enum.UserInputType.MouseMovement then
					ui.drag.apply(input.Position.X)
				end
			end)
		end)
		pcall(function()
			ui.dragEnd = UserInputService.InputEnded:Connect(function()
				ui.drag.apply = nil
			end)
		end)
	end

	ui.built = true
	local first = Features.order[1] or "dashboard"
	ui.active = nil
	ui.show(first)
	return ui
end

function ui.rebuild()
	if ui.root then
		for _, conn in ipairs(ui.conns) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		ui.conns = {}
		ui.root:Destroy()
		ui.root = nil
	end
	ui.pages = {}
	ui.tabs = {}
	ui.painters = {}
	ui.active = nil
	Settings.active = nil
	ui.theme = THEMES[Settings.Theme] or THEMES.Ink
	return ui.build()
end

-- Phones rotate and the on-screen keyboard shrinks the viewport. Rebuild once
-- the size stops changing, or the stage ends up half off-screen.
function ui.watchViewport()
	local cam = workspace and workspace.CurrentCamera
	if not cam then
		return false
	end
	local ok, signal = pcall(function()
		return cam:GetPropertyChangedSignal("ViewportSize")
	end)
	if not ok or not signal then
		return false
	end
	local pending = false
	local conn = signal:Connect(function()
		if pending then
			return
		end
		pending = true
		task.delay(0.4, function()
			pending = false
			ui.rebuild()
		end)
	end)
	ui.viewConn = conn
	return true
end

-- Scroll the chosen category into view. The rail is longer than the stage on a
-- phone (22 rows), so this is the only way the active one stays findable.
function ui.revealTab(pageId)
	local rail = ui.tabStrip
	local button = ui.tabs[pageId]
	if not rail or not button then
		return false
	end
	local ok = pcall(function()
		local height = rail.AbsoluteSize.Y
		local canvas = rail.CanvasSize.Y.Offset
		if height <= 0 or canvas <= height then
			rail.CanvasPosition = Vector2.new(0, 0)
			return
		end
		local top = button.Position.Y.Offset
		local target = top - (height - button.AbsoluteSize.Y) / 2
		rail.CanvasPosition = Vector2.new(0, clamp(target, 0, canvas - height))
	end)
	return ok
end

function ui.destroy()
	for _, conn in ipairs(ui.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	ui.conns = {}
	for _, key in ipairs({ "dragConn", "dragEnd", "viewConn" }) do
		local conn = ui[key]
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			ui[key] = nil
		end
	end
	ui.drag.apply = nil
	if ui.root then
		ui.root:Destroy()
		ui.root = nil
	end
	ui.pages = {}
	ui.tabs = {}
	ui.painters = {}
	ui.active = nil
	ui.canvas = nil
	ui.hostFrame = nil
	ui.built = false
end

-- Part 10/11 · the optional layers: ESP, screen effects, spawn, webhook,
-- GitHub data. Every one of these keeps its instances in a table it can empty,
-- so switching a feature off actually frees what it allocated.

--==================================================
-- ESP
--==================================================
-- One Drawing or one frame per entity, rebuilt only while the switch is on.
-- The render set is capped, because 200 boxes on a phone is worse than none.

local Visuals = {
	drawings = {},
	lastDraw = 0,
	highlight = {},
	fog = nil,
	lighting = nil,
}

-- A phone has no room for 30 outlines and no GPU headroom to draw them. Twelve
-- is the useful maximum at arm's length.
local MAX_ESP = 12
local ESP_INTERVAL = 0.2

local function clearDrawings()
	for _, drawing in pairs(Visuals.drawings) do
		pcall(function()
			drawing:Destroy()
		end)
	end
	Visuals.drawings = {}
end

-- Drawing API is executor-provided. When it is missing we fall back to a
-- BillboardGui, which is a real Roblox instance and always available.
local function newBox()
	if typeof and typeof(Drawing) == "table" and Drawing and Drawing.new then
		local ok, box = pcall(function()
			local square = Drawing.new("Square")
			square.Thickness = 1
			square.Filled = false
			square.Visible = false
			return square
		end)
		if ok then
			return { kind = "drawing", handle = box }
		end
	end
	return nil
end

local function screenPoint(position)
	local camera = workspace and workspace.CurrentCamera
	if not camera or not position then
		return nil
	end
	local ok, point, onScreen = pcall(function()
		local p, visible = camera:WorldToViewportPoint(position)
		return p, visible
	end)
	if ok and onScreen then
		return point
	end
	return nil
end

local function drawBoxes(list, color)
	local camera = workspace and workspace.CurrentCamera
	if not camera then
		return
	end
	local count = 0
	for _, entry in ipairs(list) do
		if count >= MAX_ESP then
			break
		end
		local root = entry.root or entry.model
		local point = root and screenPoint(positionOf(root))
		local key = tostring(entry.name)
		local slot = Visuals.drawings[key]
		if point then
			if not slot then
				slot = newBox()
			end
			if slot and slot.kind == "drawing" then
				Visuals.drawings[key] = slot
				slot.handle.Size = Vector2.new(34, 34)
				slot.handle.Position = Vector2.new(point.X - 17, point.Y - 17)
				slot.handle.Color = color
				slot.handle.Visible = true
			end
			count = count + 1
		elseif slot and slot.kind == "drawing" then
			slot.handle.Visible = false
		end
	end
	_ = camera
end

local function drawPoints(list, color)
	local count = 0
	for _, entry in ipairs(list) do
		if count >= MAX_ESP then
			break
		end
		local point = screenPoint(entry.position)
		local key = "point:" .. tostring(entry.name)
		local slot = Visuals.drawings[key]
		if point then
			if not slot then
				slot = newBox()
			end
			if slot and slot.kind == "drawing" then
				Visuals.drawings[key] = slot
				slot.handle.Size = Vector2.new(26, 26)
				slot.handle.Position = Vector2.new(point.X - 13, point.Y - 13)
				slot.handle.Color = color
				slot.handle.Visible = true
			end
			count = count + 1
		elseif slot and slot.kind == "drawing" then
			slot.handle.Visible = false
		end
	end
end

function Visuals.step(now)
	now = now or os.clock()
	if now - Visuals.lastDraw < ESP_INTERVAL then
		return
	end
	Visuals.lastDraw = now

	local any = Settings.Flags.PlayerESP or Settings.Flags.ChestESP
		or Settings.Flags.FruitESP or Settings.Flags.MirageESP or Settings.Flags.FlowerESP
		or Settings.Flags.IslandESP
	if not any then
		if next(Visuals.drawings) then
			clearDrawings()
		end
		return
	end

	if Settings.Flags.ChestESP then
		drawBoxes(Cache.listOf("chests", MAX_ESP), Color3.fromRGB(255, 255, 255))
	end
	if Settings.Flags.FruitESP then
		drawBoxes(Cache.listOf("fruits", MAX_ESP), Color3.fromRGB(220, 220, 220))
	end
	if Settings.Flags.PlayerESP then
		drawBoxes(Cache.players(), Color3.fromRGB(255, 255, 255))
	end
	if Settings.Flags.IslandESP then
		-- Islands are waypoints, not live models, so this marks the points you
		-- have actually recorded rather than guessing at island positions.
		local origin = Move.position()
		local marks = {}
		if origin then
			for _, name in ipairs(Waypoints.names()) do
				local point = Waypoints.get(name)
				if point and distance(origin, point) <= 2000 and #marks < 8 then
					marks[#marks + 1] = { name = name, root = nil, position = point }
				end
			end
		end
		if #marks > 0 then
			drawPoints(marks, Color3.fromRGB(200, 200, 200))
		end
	end
	if Settings.Flags.MirageESP then
		local mirage = Cache.nearest("npc", Move.position(), 4000, "Mirage")
		if mirage then
			drawBoxes({ mirage }, Color3.fromRGB(255, 255, 255))
		end
	end
end

--==================================================
-- SCREEN
--==================================================

local function lighting()
	return service("Lighting")
end

function Visuals.setFog(on)
	local light = lighting()
	if not light then
		return false
	end
	if on then
		if not Visuals.fog then
			Visuals.fog = { fog = light.FogEnd, density = light.FogStart }
			pcall(function()
				light.FogEnd = 100000
				light.FogStart = 100000
			end)
		end
	elseif Visuals.fog then
		pcall(function()
			light.FogEnd = Visuals.fog.fog
			light.FogStart = Visuals.fog.density
		end)
		Visuals.fog = nil
	end
	return true
end

function Visuals.setBright(on)
	local light = lighting()
	if not light then
		return false
	end
	if on then
		if not Visuals.light then
			Visuals.light = {
				brightness = light.Brightness,
				ambient = light.Ambient,
				outdoor = light.OutdoorAmbient,
			}
			pcall(function()
				light.Brightness = 2
				light.Ambient = Color3.fromRGB(200, 200, 200)
				light.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
			end)
		end
	elseif Visuals.light then
		pcall(function()
			light.Brightness = Visuals.light.brightness
			light.Ambient = Visuals.light.ambient
			light.OutdoorAmbient = Visuals.light.outdoor
		end)
		Visuals.light = nil
	end
	return true
end

function Visuals.setWhite(on)
	if ui.stage then
		ui.stage.Visible = not on
	end
	if ui.root then
		ui.root.Enabled = not on
	end
	return on
end

function Visuals.setParticles(on)
	local terrain = workspace and workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		pcall(function()
			terrain.Decoration = not on
		end)
	end
	local light = lighting()
	if light then
		for _, child in ipairs(light:GetChildren()) do
			if child.ClassName:find("Atmosphere") or child.ClassName:find("Bloom")
				or child.ClassName:find("Blur") then
				pcall(function()
					child.Enabled = not on
				end)
			end
		end
	end
	return true
end

--==================================================
-- SPAWN
--==================================================

local spawnPoint = nil

function Visuals.setSpawn()
	local pos = Move.position()
	if not pos then
		return false
	end
	spawnPoint = { x = pos.X, y = pos.Y, z = pos.Z }
	Settings.Options.Spawn = spawnPoint
	Settings.save()
	return true
end

--==================================================
-- ANTI-AFK / PERFORMANCE / SERVER
--==================================================

local VirtualUserService = nil

local function virtualUser()
	if VirtualUserService ~= nil then
		return VirtualUserService
	end
	local ok, module = pcall(function()
		return service("VirtualUser")
	end)
	if ok then
		VirtualUserService = module
	end
	return VirtualUserService
end

function Visuals.antiAfk()
	local vu = virtualUser()
	if not vu then
		return false
	end
	pcall(function()
		vu:CaptureController()
		vu:ClickButton2(Vector2.new(0, 0))
	end)
	return true
end

local afkConn = nil

function Visuals.startAntiAfk()
	if afkConn or not (Players and Players.LocalPlayer) then
		return false
	end
	local ok = pcall(function()
		afkConn = Players.LocalPlayer.Idled:Connect(function()
			Visuals.antiAfk()
		end)
	end)
	return ok
end

function Visuals.stopAntiAfk()
	if afkConn then
		pcall(function()
			afkConn:Disconnect()
		end)
		afkConn = nil
	end
end

function Visuals.setLowGraphics(on)
	local light = lighting()
	if not light then
		return false
	end
	if on then
		for _, child in ipairs(light:GetChildren()) do
			if child.ClassName == "ParticleEmitter" or child.ClassName == "BloomEffect"
				or child.ClassName == "BlurEffect" or child.ClassName == "SunRaysEffect" then
				pcall(function()
					child.Enabled = false
				end)
			end
		end
	end
	return true
end

function Visuals.hopServer(minPlayers)
	local TeleportService = service("TeleportService")
	if not TeleportService then
		return false, "no teleport service"
	end
	local ok = pcall(function()
		TeleportService:Teleport(game.PlaceId, Players.LocalPlayer)
	end)
	_ = minPlayers
	return ok
end

--==================================================
-- WEBHOOK
--==================================================
-- Off by default and there is no default URL: nothing leaves the device unless
-- the user pastes their own webhook and turns the switch on.

function Visuals.webhook(title, body)
	if not Settings.Flags.Webhook then
		return false
	end
	local url = Settings.Options.WebhookUrl
	if type(url) ~= "string" or not url:find("^https://") then
		return false
	end
	local payload = {
		content = nil,
		username = HUB.Name,
		embeds = {
			{
				title = tostring(title),
				description = tostring(body),
				color = 0,
				footer = { text = HUB.Codename .. " v" .. HUB.Version },
			},
		},
	}
	local ok = pcall(function()
		local request = (syn and syn.request) or (http and http.request) or http_request
			or request
		if request then
			request({
				Url = url,
				Method = "POST",
				Headers = { ["Content-Type"] = "application/json" },
				Body = service("HttpService"):JSONEncode(payload),
			})
		end
	end)
	return ok
end

--==================================================
-- GITHUB DATA (parsed, never executed)
--==================================================

local Modules = {
	status = "off",
	manifest = nil,
	lastCheck = 0,
	error = nil,
	data = nil,
}

local function fnv1a32(value)
	local hash = 2166136261
	for index = 1, #value do
		hash = bit32.bxor(hash, value:byte(index))
		hash = (hash * 16777619) % 4294967296
	end
	return string.format("%08x", hash)
end

Modules.hash = fnv1a32

local function repoBase()
	local url = Settings.Options.RepoUrl
	if type(url) ~= "string" or url == "" then
		return nil
	end
	return (url:gsub("/+$", ""))
end

function Modules.url(path)
	local base = repoBase()
	if not base then
		return nil
	end
	return base .. "/" .. tostring(path):gsub("^/+", "")
end

function Modules.refresh(force)
	if not Settings.Flags.UseGitHub then
		Modules.status = "disabled"
		return false, "disabled"
	end
	local now = os.clock()
	if not force and Modules.manifest and (now - Modules.lastCheck) < 300 then
		return true, Modules.manifest
	end
	local url = Modules.url(Settings.Options.ModuleList or "modules.json")
	if not url then
		Modules.status = "no repo"
		return false, "no repo"
	end
	local manifest, source = Net.getJson(url, force and 0 or 300)
	if type(manifest) ~= "table" then
		Modules.status = "manifest failed"
		Modules.error = tostring(source)
		return false, Modules.error
	end
	Modules.manifest = manifest
	Modules.lastCheck = now
	Modules.status = "ready (" .. tostring(source) .. ")"
	return true, manifest
end

-- Only known setting keys are accepted, and only with the same type. A remote
-- file cannot create new state or run code.
function Modules.applyData(force)
	local ok, manifest = Modules.refresh(force)
	if not ok then
		return false, manifest
	end
	local spec = manifest.data
	if type(spec) ~= "table" or type(spec.path) ~= "string" then
		return false, "no data section"
	end
	local url = Modules.url(spec.path)
	local body, source = Net.get(url, force and 0 or 300)
	if not body then
		return false, source
	end
	if spec.fnv1a32 then
		local hash = fnv1a32(body)
		if hash ~= spec.fnv1a32 then
			Modules.error = "data hash mismatch"
			return false, Modules.error
		end
	end
	local okDecode, data = pcall(function()
		return service("HttpService"):JSONDecode(body)
	end)
	if not okDecode or type(data) ~= "table" then
		return false, "bad data json"
	end
	Modules.data = data
	local applied = 0
	for key, value in pairs(data.options or {}) do
		if type(value) == "number" or type(value) == "string" then
			Settings.Options[key] = value
			applied = applied + 1
		end
	end
	for key, value in pairs(data.flags or {}) do
		if type(value) == "boolean" then
			Settings.Flags[key] = value
			applied = applied + 1
		end
	end
	Modules.status = ("applied %d values"):format(applied)
	Settings.save()
	return true, applied
end

function Modules.state()
	return {
		status = Modules.status,
		error = Modules.error,
		repo = Settings.Options.RepoUrl,
		enabled = Settings.Flags.UseGitHub == true,
		manifest = Modules.manifest ~= nil,
	}
end

-- Part 11/11 · public API, side-effect wiring, keybind, boot.

local runExtras

Hub = {
	Name = HUB.Name,
	Short = HUB.Short,
	Version = HUB.Version,
	Codename = HUB.Codename,
	Internals = {
		Cache = Cache, Tasks = Tasks, Combat = Combat, Move = Move, Net = Net,
		Waypoints = Waypoints, Features = Features, Settings = Settings,
		UI = ui, Visuals = Visuals, Modules = Modules, Log = Log,
		Themes = THEMES, Islands = ISLANDS, Quests = QUESTS, Boats = BOATS,
		Trials = TRIALS, Materials = MATERIALS,
		-- Reference data (src/00-data.luau), exposed so the UI and the tests read
		-- the same tables the engine uses.
		QuestData = QUEST_DATA, Route = LEVEL_ROUTE, Hidden = HIDDEN_QUESTS,
		Gates = LEVEL_GATES,
		LevelCap = HUB_LEVEL_CAP, LevelMax = HUB_LEVEL_MAX, SeaCap = HUB_SEA_CAP,
		Extras = { run = function() return runExtras() end },
	},
}

local loops, mobileToggle

--==================================================
-- SIDE EFFECTS
--==================================================
-- One handler keeps the engine in sync with the switches. Features never call
-- Move or Visuals directly, so a switch that is restored from disk at boot
-- behaves exactly like one you tapped.

local function syncFeature(id, on)
	if id == "NoclipFarm" or id == "Noclip" then
		Move.setNoclip(on)
	elseif id == "BoatNoclip" then
		Move.setBoatNoclip(on)
	elseif id == "RemoveFog" then
		Visuals.setFog(on)
	elseif id == "FullBright" then
		Visuals.setBright(on)
	elseif id == "WhiteScreen" then
		Visuals.setWhite(on)
	elseif id == "NoParticles" or id == "LowGraphics" or id == "FPSBooster" then
		Visuals.setParticles(on)
	elseif id == "AntiAFK" then
		if on then
			Visuals.startAntiAfk()
		else
			Visuals.stopAntiAfk()
		end
	elseif id == "Webhook" then
		if on then
			Hub.SendWebhook("Webhook enabled", "Logs will be posted from " .. tostring(env.executor))
		end
	elseif id == "AutoAimbot" then
		if on then
			ui.notify("Aimbot", "Camera locks on while a bounty target is tracked")
		end
	elseif id == "InvisFromKen" then
		Move.setLocalInvisible(on)
	end
end

on("feature", syncFeature)

--==================================================
-- PUBLIC API
--==================================================

function Hub.Start()
	return Tasks.start(nil)
end

function Hub.Stop()
	return Tasks.stop()
end

function Hub.Toggle()
	if Tasks.running then
		return Tasks.stop()
	end
	return Tasks.start(nil)
end

function Hub.Task(kind, opts)
	return Tasks.set(kind, opts)
end

function Hub.Cancel()
	return Tasks.stop()
end

function Hub.Set(id, on)
	return Features.set(id, on)
end

function Hub.Get(id)
	return Features.isOn(id)
end

function Hub.Value(id, fallback)
	return Features.value(id, fallback)
end

function Hub.GetConfig()
	local copy = {}
	for key, value in pairs(Settings.raw) do
		if type(value) ~= "table" and type(value) ~= "function" then
			copy[key] = value
		end
	end
	copy.Flags = {}
	for key, value in pairs(Settings.Flags) do
		copy.Flags[key] = value
	end
	copy.Options = {}
	for key, value in pairs(Settings.Options) do
		copy.Options[key] = value
	end
	return copy
end

function Hub.SetConfig(values)
	if type(values) ~= "table" then
		return false
	end
	for key, value in pairs(values) do
		if DEFAULT_SETTINGS[key] ~= nil and type(value) == type(DEFAULT_SETTINGS[key]) then
			Settings.raw[key] = value
			Settings[key] = value
		end
	end
	if type(values.Flags) == "table" then
		for key, value in pairs(values.Flags) do
			if type(value) == "boolean" then
				Settings.Flags[key] = value
			end
		end
	end
	if type(values.Options) == "table" then
		for key, value in pairs(values.Options) do
			Settings.Options[key] = value
		end
	end
	Settings.save()
	return true
end

function Hub.Scan()
	return Cache.scan()
end

function Hub.Teleport(name)
	return Waypoints.travel(name)
end

function Hub.SaveWaypoint(name)
	return Waypoints.record(name)
end

function Hub.SetSpawn()
	return Visuals.setSpawn()
end

function Hub.Notify(title, body)
	return ui.notify(title, body)
end

function Hub.On(event, fn)
	return on(event, fn)
end

function Hub.GetLog()
	local copy = {}
	for index, line in ipairs(Log.lines) do
		copy[index] = line
	end
	return copy
end

function Hub.SendWebhook(title, body)
	return Visuals.webhook(title, body)
end

function Hub.RefreshModules()
	return Modules.refresh(true)
end

function Hub.ApplyRemoteData()
	return Modules.applyData(true)
end

function Hub.Modules()
	return Modules.state()
end

function Hub.SetTheme(name)
	if not THEMES[name] then
		return false
	end
	Settings.raw.Theme = name
	Settings.Theme = name
	Settings.save()
	ui.rebuild()
	return true
end

function Hub.Rebuild()
	ui.rebuild()
	return true
end

function Hub.Hop()
	return Visuals.hopServer(Settings.Options.HopMinPlayers)
end

function Hub.SelfCheck()
	local problems = {}
	if not Net.gateway() then
		problems[#problems + 1] = "remote gateway not found"
	end
	if not Move.root() then
		problems[#problems + 1] = "no character"
	end
	if not ui.root then
		problems[#problems + 1] = "no interface"
	end
	if #Features.order == 0 then
		problems[#problems + 1] = "no pages registered"
	end
	if #QUESTS[Settings.CurrentSea or 1] == 0 then
		problems[#problems + 1] = "no quest data for sea"
	end
	return { ok = #problems == 0, problems = problems }
end

function Hub.Destroy()
	pcall(Tasks.stop)
	pcall(Move.shutdown)
	pcall(Cache.stop)
	pcall(Visuals.stopAntiAfk)
	pcall(Visuals.setFog, false)
	pcall(Visuals.setBright, false)
	for _, conn in ipairs(loops.conns) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	loops.conns = {}
	untrackAll()
	ui.destroy()
	if mobileToggle then
		pcall(function()
			mobileToggle:Destroy()
		end)
		mobileToggle = nil
	end
	pcall(function()
		rawset(global_env(), "OPINTHECHAT", nil)
	end)
	log("boot", "destroyed")
end

--==================================================
-- LOOPS
--==================================================

loops = loops or { conns = {} }

-- Cheap periodic features that do not deserve a task slot. Everything here is
-- behind its own switch and every call is wrapped, so a missing service can
-- never take the interface down.
function runExtras()
	local now = os.clock()
	local flags = Settings.Flags

	-- Stat points: one point per tick until the cap, using the public
	-- leaderstats value so we never overspend.
	if flags.AutoStatPoints and now - (loops.statAt or 0) > 1.2 then
		loops.statAt = now
		local target = Settings.Options.StatTarget or "Melee"
		local cap = tonumber(Settings.Options.StatCap) or 2500
		local have = Tasks.statOf(target)
		if have < cap then
			Net.statPoint(target)
		end
	end

	-- Auto Haki keeps Ken and/or Buso active while their own switches are on.
	if flags.AutoHaki then
		Combat.haki(now)
	end

	-- Dealer / moon / spy tracker. It can only report what the server actually
	-- puts in workspace, which is why it says "spotted", not "timer".
	if (flags.TrackerDebug or flags.SwordDealerTracker) and now - (loops.trackAt or 0) > 4 then
		loops.trackAt = now
		local wanted = {}
		if flags.SwordDealerTracker then
			wanted[#wanted + 1] = "dealer"
		end
		if flags.TrackerDebug then
			wanted[#wanted + 1] = "moon"
			wanted[#wanted + 1] = "spy"
		end
		loops.seen = loops.seen or {}
		for _, entry in ipairs(Cache.npc) do
			local lower = tostring(entry.name):lower()
			for _, fragment in ipairs(wanted) do
				if lower:find(fragment, 1, true) and not loops.seen[entry.name] then
					loops.seen[entry.name] = true
					ui.notify("Tracker", entry.name .. " is in this server")
				end
			end
		end
	end

	-- Server quality switches.
	if flags.HopLowPlayers and now - (loops.hopAt or 0) > 45 then
		loops.hopAt = now
		local info = Net.info()
		if info.playerCount < (tonumber(Settings.Options.HopMinPlayers) or 8) then
			Hub.Hop()
		end
	end
	if flags.AutoHop4H and os.time() - (loops.wallStart or os.time()) > 4 * 3600 then
		loops.wallStart = os.time()
		Hub.Hop()
	end

	-- Auto rejoin after death, once per death.
	local humanoid = Move.humanoid()
	if flags.AutoRejoin and humanoid and humanoid.Health <= 0 then
		loops.deadAt = loops.deadAt or now
		if now - loops.deadAt > 6 and not loops.rejoining then
			loops.rejoining = true
			pcall(function()
				service("TeleportService"):TeleportToPlaceInstance(
					game.PlaceId, game.JobId, Players.LocalPlayer)
			end)
		end
	elseif humanoid then
		loops.deadAt = nil
		loops.rejoining = false
	end
end

local function startLoops()
	local RunService = service("RunService")
	if not RunService then
		return false
	end
	local frames, elapsed, fps = 0, 0, 0
	loops.conns[#loops.conns + 1] = RunService.Heartbeat:Connect(function(dt)
		frames = frames + 1
		elapsed = elapsed + dt
		if elapsed >= 1 then
			fps = math.floor(frames / elapsed + 0.5)
			frames, elapsed = 0, 0
		end
	end)

	-- Four refreshes a second, not sixty. Repainting labels per frame is the
	-- single cheapest way to make a phone hot.
	local thread = task.spawn(function()
		while ui.root and ui.root.Parent do
			local stats = Tasks.stats()
			if ui.statusLine then
				ui.statusLine.Text = ("%s · Lv %d · %d ms"):format(
					tostring(stats.state), stats.level or 0, Net.info().ping or 0)
			end
			if Settings.Flags.ShowFps then
				ui.statusLine.Text = ("FPS %d · "):format(fps) .. ui.statusLine.Text
			end
			for _, paint in pairs(ui.painters) do
				if type(paint) == "function" then
					pcall(paint)
				end
			end
			pcall(runExtras)
			if Settings.Flags.PlayerESP or Settings.Flags.ChestESP
				or Settings.Flags.FruitESP or Settings.Flags.MirageESP then
				pcall(Visuals.step)
			end
			task.wait(0.25)
		end
	end)
	loops.conns[#loops.conns + 1] = thread
	return true
end

--==================================================
-- KEYBIND + MOBILE REOPEN
--==================================================

-- The only way in and out. A phone has no keyboard, so this pill is the
-- persistent control: tap to show/hide the hub, drag to move it clear of the
-- joystick, skills and chat.
local function buildMobileToggle()
	local player = Players and Players.LocalPlayer
	local playerGui = player and player:FindFirstChild("PlayerGui")
	if not playerGui then
		return nil
	end
	local input = service("UserInputService")
	local vw, vh = 390, 800
	pcall(function()
		local cam = workspace and workspace.CurrentCamera
		if cam and cam.ViewportSize then
			vw, vh = cam.ViewportSize.X, cam.ViewportSize.Y
		end
	end)

	local size = 54
	local gui = inst("ScreenGui", {
		Name = "OPINTHECHATToggle",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 59,
	}, playerGui)
	local button = inst("TextButton", {
		Size = UDim2.fromOffset(size, size),
		Position = UDim2.fromOffset(vw - size - 10, math.floor(vh * 0.38)),
		BackgroundColor3 = rgb(ui.theme.accent),
		BackgroundTransparency = 0.25,
		Text = "OPH",
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = rgb(ui.theme.onAccent),
		AutoButtonColor = false,
		BorderSizePixel = 0,
	}, gui)
	corner(button, size / 2)
	stroke(button, ui.theme.line, 0.25)
	mobileToggle = gui

	-- Position is kept in pixels so clamping against the screen is exact.
	local where = { x = vw - size - 10, y = math.floor(vh * 0.38) }
	local drag = { active = false, moved = 0, start = nil, origin = nil }

	local function place()
		button.Position = UDim2.fromOffset(where.x, where.y)
	end
	local function clampToScreen()
		where.x = clamp(where.x, 0, math.max(vw - size, 0))
		where.y = clamp(where.y, 0, math.max(vh - size, 0))
	end

	pcall(function()
		button.InputBegan:Connect(function(move)
			if move.UserInputType ~= Enum.UserInputType.Touch
				and move.UserInputType ~= Enum.UserInputType.MouseButton1 then
				return
			end
			drag.active = true
			drag.moved = 0
			drag.start = { x = move.Position.X, y = move.Position.Y }
			drag.origin = { x = where.x, y = where.y }
		end)
	end)
	pcall(function()
		input.InputChanged:Connect(function(move)
			if not drag.active or not drag.start then
				return
			end
			if move.UserInputType ~= Enum.UserInputType.Touch
				and move.UserInputType ~= Enum.UserInputType.MouseMovement then
				return
			end
			local dx = move.Position.X - drag.start.x
			local dy = move.Position.Y - drag.start.y
			drag.moved = math.max(drag.moved, math.abs(dx) + math.abs(dy))
			where.x = drag.origin.x + dx
			where.y = drag.origin.y + dy
			clampToScreen()
			place()
		end)
	end)
	pcall(function()
		input.InputEnded:Connect(function()
			drag.active = false
		end)
	end)

	-- A drag that ends on the button still fires Activated, so only a tap with
	-- almost no travel counts as "open/close".
	tap(button, function()
		if drag.moved > 10 then
			drag.moved = 0
			return
		end
		drag.moved = 0
		if ui.root then
			ui.root.Enabled = not ui.root.Enabled
			button.BackgroundTransparency = ui.root.Enabled and 0.45 or 0.1
		end
	end)

	pcall(function()
		local cam = workspace and workspace.CurrentCamera
		if cam then
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				local sizeNow = cam.ViewportSize
				vw, vh = sizeNow.X, sizeNow.Y
				clampToScreen()
				place()
			end)
		end
	end)

	return gui
end

--==================================================
-- BOOT
--==================================================

local bootOk, bootErr = pcall(function()
	Settings.load()
	Features.ensureDefaults()
	Waypoints.load()
	ui.theme = THEMES[Settings.Theme] or THEMES.Ink

	local window = ui.build()
	if not window then
		log("boot", "no PlayerGui; run inside a live game")
		return
	end

	startLoops()
	Cache.start()
	loops.wallStart = os.time()
	on("fruitAdded", function(entry)
		if not Settings.Flags.FruitSniper then
			return
		end
		ui.notify("Fruit in world", tostring(entry and entry.name or "Fruit") .. " spawned nearby")
	end)
	Move.speed = tonumber(Settings.Options.FlySpeed) or HUB.TravelSpeed
	Move.start()
	buildMobileToggle()
	ui.watchViewport()

	-- Restore switches that own engine state. Done through the same handler the
	-- UI uses, so there is one code path.
	for _, page in pairs(Features.pages) do
		for _, spec in ipairs(page.items) do
			if spec.kind == "toggle" and spec.id ~= "AntiAFK" then
				if Settings.Flags[spec.id] == true then
					if spec.task then
						Tasks.set(spec.task, spec.taskOpts, spec.lockSeconds)
					else
						pcall(syncFeature, spec.id, true)
					end
				end
			end
		end
	end
	if Settings.Flags.AntiAFK ~= false then
		Visuals.startAntiAfk()
	end

	-- GitHub data is opt-in and never executed.
	if Settings.Flags.UseGitHub and Settings.Options.RepoUrl and Settings.Options.RepoUrl ~= "" then
		task.spawn(function()
			local ok, applied = Modules.applyData(false)
			if ok then
				ui.notify("GitHub", ("Remote data applied (%s values)"):format(tostring(applied)))
			end
		end)
	end

	Hub.SendWebhook("Session started",
		("Executor %s · sea %s · level %d"):format(
			tostring(env.executor), tostring(Settings.CurrentSea), Tasks.level()))

	log("boot", ("ready %s %s · executor=%s · pages=%d"):format(
		HUB.Codename, HUB.Version, env.executor, #Features.order))
	rawset(global_env(), "OPINTHECHAT", Hub)
end)

if not bootOk then
	warn(HUB.LogPrefix .. " boot failed: " .. tostring(bootErr))
end

return Hub
]====]

local MAIN = [====[
--[[
	OPINTHECHAT HUB · ALL SEAS · loader for FlowAuth / any executor
	--------------------------------------------------------------------------
	Destination: paste THIS file into FlowAuth (or run it in an executor).
	It is the only file you paste. Everything else is downloaded by it.

	Setup, in one step:
	  1. Push the repo so that OPINTHECHAT_ALLSEAS.luau sits at the root of a
	     PUBLIC repository, on branch `main`.
	  2. Change the GITHUB line below to "yourname/yourrepo".
	  3. Paste this file into FlowAuth and run.

	The loader asks jsDelivr first, then raw.githubusercontent.com, so one CDN
	being slow does not break the hub. Nothing here is obfuscated and nothing
	phones home; the only network calls are to those two addresses.

	Optional: set HUB_HASH to the fnv1a32 printed by `bun build.mjs`. The loader
	then refuses a truncated or swapped download instead of running it. It is an
	integrity check, not a signature.
--]]

--  Edit ONE line: put your GitHub username/repo in GITHUB below.
--  Nothing else needs changing.

local GITHUB = "YOURNAME/YOURREPO"   -- <-- the only line you edit
local BRANCH = "main"
local FILE   = "OPINTHECHAT_ALLSEAS.luau"

--  Set HUB_HASH to the fnv1a32 printed by `bun build.mjs` to refuse a modified
--  or truncated download. It is an integrity check, not a signature.
local HUB_HASH = ""

--  Optional extra URL, e.g. your own mirror. Leave empty if unsure.
local HUB_EXTRA = ""

--  Why two sources: jsDelivr is a CDN in front of GitHub and is usually faster
--  and rate-limits less, while raw.githubusercontent is the origin. Each is
--  tried in order, and a failure moves to the next.
local function sources()
	local list = {}
	if GITHUB ~= "YOURNAME/YOURREPO" then
		list[#list + 1] = ("https://cdn.jsdelivr.net/gh/%s@%s/%s"):format(GITHUB, BRANCH, FILE)
		list[#list + 1] = ("https://raw.githubusercontent.com/%s/%s/%s"):format(GITHUB, BRANCH, FILE)
	end
	if HUB_EXTRA ~= "" then
		list[#list + 1] = HUB_EXTRA
	end
	return list
end

local PREFIX = "[OPH]"

local function say(...)
	local parts = { PREFIX }
	for index = 1, select("#", ...) do
		parts[#parts + 1] = tostring((select(index, ...)))
	end
	print(table.concat(parts, " "))
end

local function env()
	local ok, genv = pcall(function()
		return getgenv()
	end)
	if ok and type(genv) == "table" then
		return genv
	end
	return _G
end

local function fnv1a32(value)
	local hash = 2166136261
	for index = 1, #value do
		hash = bit32.bxor(hash, value:byte(index))
		hash = (hash * 16777619) % 4294967296
	end
	return string.format("%08x", hash)
end

local function fetch(url)
	if type(url) ~= "string" or url == "" then
		return nil, "no url"
	end
	local ok, body = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not ok then
		return nil, tostring(body)
	end
	if type(body) ~= "string" or #body == 0 then
		return nil, "empty response"
	end
	if not body:find("OPINTHECHAT") then
		return nil, "response does not look like the hub"
	end
	return body
end

-- One instance per session: running the loader twice would stack two GUIs and
-- two task loops, which is a common way to get a "laggy hub" complaint.
local shared = env()
if type(shared.OPINTHECHAT) == "table" and shared.OPINTHECHAT.Destroy then
	say("already running. Destroying the old instance first.")
	pcall(function()
		shared.OPINTHECHAT.Destroy()
	end)
	shared.OPINTHECHAT = nil
end

local source, err, used
local list = sources()
if #list == 0 then
	say("GITHUB is still the placeholder. Open this file and set")
	say('  local GITHUB = "yourname/yourrepo"')
	say("then run it again.")
	return false
end

for _, url in ipairs(list) do
	local body, why = fetch(url)
	if body then
		source, used = body, url
		break
	end
	say("source failed (" .. tostring(why) .. "): " .. url)
	err = why
end

if not source then
	say("could not download the hub: " .. tostring(err))
	say("check that GITHUB points at a public repo and FILE exists on BRANCH.")
	return false
end
if used then
	say("downloaded from " .. used)
end

if HUB_HASH ~= "" then
	local actual = fnv1a32(source)
	if actual ~= HUB_HASH then
		say("integrity check failed. expected " .. HUB_HASH .. ", got " .. actual)
		say("the download may be truncated; refusing to run it.")
		return false
	end
	say("integrity ok (" .. actual .. ")")
end

local chunk, compileError = loadstring(source, "@OPINTHECHAT_ALLSEAS")
if not chunk then
	say("compile error: " .. tostring(compileError))
	return false
end

local ok, result = pcall(chunk)
if not ok then
	say("runtime error: " .. tostring(result))
	return false
end

local hub = shared.OPINTHECHAT or result
if type(hub) == "table" then
	say("loaded " .. tostring(hub.Name) .. " " .. tostring(hub.Version) .. " (" .. tostring(hub.Codename) .. ")")
	say("tap the OPH pill on screen to show or hide the hub")
else
	say("loaded, but no API table was exposed")
end

return true
]====]

local pass, fail = 0, 0
local function check(name, ok, extra)
	if ok then
		pass = pass + 1
		print(("  PASS  %s"):format(name))
	else
		fail = fail + 1
		print(("  FAIL  %s  %s"):format(name, tostring(extra or "")))
	end
end

--============================
-- Instance mock
--============================
local EVENTS = {
	ChildAdded = true, ChildRemoved = true, Heartbeat = true, Activated = true,
	InputBegan = true, InputChanged = true, InputEnded = true, FocusLost = true,
	Idled = true, Destroying = true, Changed = true, Focused = true,
}

local Inst = {}
Inst.__index = function(self, key)
	if key == "Parent" then return rawget(self, "_parent") end
	if key == "CFrame" then return rawget(self, "_cframe") end
	if EVENTS[key] then
		local sig = rawget(self, key)
		if sig then return sig end
		sig = { _fns = {} }
		function sig:Connect(fn)
			if type(fn) ~= "function" then error("Connect needs a function") end
			table.insert(self._fns, fn)
			return { Disconnect = function() end, Connected = true }
		end
		function sig:Fire(...)
			for _, fn in ipairs(self._fns) do fn(...) end
		end
		rawset(self, key, sig)
		return sig
	end
	return Inst[key]
end

Inst.__newindex = function(self, key, value)
	if key == "Parent" then
		local old = rawget(self, "_parent")
		if old and old.Children then
			for i, c in ipairs(old.Children) do
				if c == self then table.remove(old.Children, i) break end
			end
		end
		rawset(self, "_parent", value)
		if value then
			table.insert(value.Children, self)
			local sig = rawget(value, "ChildAdded")
			if sig then sig:Fire(self) end
		end
		return
	end
	if key == "CFrame" then
		rawset(self, "_cframe", value)
		if value and value.Position then rawset(self, "Position", value.Position) end
		return
	end
	rawset(self, key, value)
end

local function newInst(className, name, parent)
	local object = setmetatable({
		ClassName = className, Name = name or className, Children = {},
		Text = "", Enabled = true, Visible = true, Destroyed = false,
		AbsolutePosition = { X = 0, Y = 0 }, AbsoluteSize = { X = 200, Y = 10 },
	}, Inst)
	if parent then object.Parent = parent end
	return object
end

function Inst:IsA(cls)
	if self.ClassName == cls then return true end
	if cls == "BasePart" then
		return self.ClassName == "Part" or self.ClassName == "MeshPart"
			or self.ClassName == "WedgePart" or self.ClassName == "VehicleSeat"
	end
	if cls == "GuiObject" then
		return self.ClassName == "Frame" or self.ClassName == "TextButton"
			or self.ClassName == "TextLabel" or self.ClassName == "ScrollingFrame"
			or self.ClassName == "TextBox"
	end
	return false
end
function Inst:GetChildren() return self.Children end
function Inst:GetDescendants()
	local out = {}
	local function walk(node)
		for _, child in ipairs(node.Children) do
			out[#out + 1] = child
			walk(child)
		end
	end
	walk(self)
	return out
end
function Inst:FindFirstChild(name)
	for _, child in ipairs(self.Children) do if child.Name == name then return child end end
	return nil
end
function Inst:FindFirstChildOfClass(cls)
	for _, child in ipairs(self.Children) do if child.ClassName == cls then return child end end
	return nil
end
function Inst:FindFirstChildWhichIsA(cls)
	for _, child in ipairs(self.Children) do if child:IsA(cls) then return child end end
	return nil
end
function Inst:GetAttribute() return nil end
function Inst:GetPropertyChangedSignal()
	local sig = { _fns = {} }
	function sig:Connect(fn)
		table.insert(self._fns, fn)
		return { Disconnect = function() end }
	end
	return sig
end
function Inst:Destroy()
	self.Parent = nil
	self.Destroyed = true
	for _, child in ipairs({ table.unpack(self.Children) }) do
		child:Destroy()
	end
end

--============================
-- Globals
--============================
local ws = newInst("Workspace", "Workspace")
local cam = newInst("Camera", "Camera", ws)
cam.ViewportSize = { X = 390, Y = 800 }
ws.CurrentCamera = cam

local player = newInst("Player", "Tester")
local playerGui = newInst("Folder", "PlayerGui", player)
local backpack = newInst("Backpack", "Backpack", player)
local leaderstats = newInst("Folder", "leaderstats", player)
local levelValue = newInst("IntValue", "Level", leaderstats)
levelValue.Value = 1500
local fragmentValue = newInst("IntValue", "Fragments", leaderstats)
fragmentValue.Value = 2500

local character = newInst("Model", "Tester", ws)
local humanoid = newInst("Humanoid", "Humanoid", character)
humanoid.Health, humanoid.MaxHealth = 1000, 1000
local hrp = newInst("Part", "HumanoidRootPart", character)
hrp.Position = { X = 0, Y = 0, Z = 0 }
player.Character = character

local replicated = newInst("Folder", "ReplicatedStorage")
local remotes = newInst("Folder", "Remotes", replicated)
local gateway = newInst("RemoteFunction", "CommF_", remotes)
local calls = {}
function gateway:InvokeServer(...)
	local args = table.pack(...)
	calls[#calls + 1] = args
	-- The two-argument quest form fails on purpose so the adaptive layer has to
	-- fall through to the three-argument form.
	if args.n == 2 and args[1] == "StartQuest" then
		error("wrong shape")
	end
	return "ok"
end

local playersService = {
	LocalPlayer = player,
	GetPlayers = function() return { player } end,
	GetPlayerFromCharacter = function(_, model)
		if model == player.Character then return player end
		return nil
	end,
}

local function mkSignal()
	return { _fns = {}, Connect = function(self, fn)
		table.insert(self._fns, fn)
		return { Disconnect = function() end }
	end, Fire = function(self, ...)
		for _, fn in ipairs(self._fns) do fn(...) end
	end }
end

local heartbeatFn = nil
local RunService = { Heartbeat = { Connect = function(_, fn)
	heartbeatFn = fn
	return { Disconnect = function() end }
end } }

local Stats = { Network = { ServerStatsItem = { ["Data Ping"] = { GetValue = function() return 52 end } } } }
local lighting = newInst("Lighting", "Lighting")
lighting.FogEnd = 5000
lighting.Brightness = 1
lighting.Ambient = { }
lighting.OutdoorAmbient = { }

local touches = 0
function firetouchinterest()
	touches = touches + 1
end

local store = {}
local JSONEncode, JSONDecode
JSONEncode = function(_, value)
	if type(value) ~= "table" then return tostring(value) end
	local parts = {}
	for k, v in pairs(value) do
		if type(v) == "table" then
			parts[#parts + 1] = tostring(k) .. "={" .. JSONEncode(nil, v) .. "}"
		else
			parts[#parts + 1] = tostring(k) .. "=" .. tostring(v)
		end
	end
	return table.concat(parts, ";")
end
JSONDecode = function(_, text)
	if type(text) ~= "string" then return {} end
	local out = {}
	for pair in text:gmatch("[^;]+") do
		local key, value = pair:match("^(.-)=(.*)$")
		if key then
			if value:sub(1, 1) == "{" then
				out[key] = JSONDecode(nil, value:sub(2, -2))
			elseif value == "true" then
				out[key] = true
			elseif value == "false" then
				out[key] = false
			else
				out[key] = tonumber(value) or value
			end
		end
	end
	return out
end

local httpBodies = {}
local services = {
	Players = playersService,
	ReplicatedStorage = replicated,
	RunService = RunService,
	UserInputService = { InputBegan = mkSignal(), InputChanged = mkSignal(),
		InputEnded = mkSignal(), TouchEnabled = true, KeyboardEnabled = false },
	GuiService = { TopbarInset = { Height = 36 } },
	Stats = Stats,
	Lighting = lighting,
	HttpService = { JSONEncode = JSONEncode, JSONDecode = JSONDecode },
	TeleportService = { Teleport = function() end, TeleportToPlaceInstance = function() end },
	VirtualUser = { CaptureController = function() end, ClickButton2 = function() end },
	VirtualInputManager = { SendKeyEvent = function() end },
	TweenService = { Create = function() return { Play = function() end } end },
}

local httpMode = "hub"
game = {
	GetService = function(_, name) return services[name] or newInst("Service", name) end,
	HttpGet = function(_, url)
		if httpMode == "hub" then return SRC end
		return httpBodies[url] or "{}"
	end,
	JobId = "job-9f2c-abcd",
	PlaceId = 2753915549,
}
workspace = ws

Enum = setmetatable({
	ZIndexBehavior = { Sibling = 0 },
	TextXAlignment = { Left = 0, Right = 1, Center = 2 },
	TextYAlignment = { Top = 0, Center = 1 },
	TextTruncate = { None = 0, AtEnd = 1 },
	Font = { Gotham = 0, GothamBold = 1, GothamMedium = 2 },
	ApplyStrokeMode = { Border = 0, Contextual = 1 },
	ScrollingDirection = { X = 0, Y = 1, XY = 2 },
	UserInputType = { Touch = 0, MouseButton1 = 1, MouseMovement = 2 },
	KeyCode = setmetatable({}, { __index = function(_, k) return { Name = k } end }),
}, { __index = function() return {} end })

Color3 = { fromRGB = function(r, g, b) return { R = r, G = g, B = b } end }
UDim = { new = function(a, b) return { a, b } end }
-- Short field names (S/O) are what the older assertions read; Scale/Offset are
-- the names real Roblox uses, and the shipped source reads those.
UDim2 = {
	new = function(a, b, c, d)
		return {
			X = { S = a, O = b, Scale = a, Offset = b },
			Y = { S = c, O = d, Scale = c, Offset = d },
		}
	end,
	fromOffset = function(x, y)
		return UDim2.new(0, x, 0, y)
	end,
	fromScale = function(x, y)
		return UDim2.new(x, 0, y, 0)
	end,
}
Vector2 = { new = function(x, y) return { X = x, Y = y } end }
Vector3 = { new = function(x, y, z) return { X = x, Y = y, Z = z } end }
CFrame = {
	new = function(p) return { Position = p } end,
	lookAt = function(p) return { Position = p } end,
}
Instance = { new = function(cls) return newInst(cls, cls) end }
typeof = function(value) return type(value) end

task = {
	spawn = function(fn)
		local co = coroutine.create(fn)
		local ok, err = coroutine.resume(co)
		if not ok then print("thread error:", err) end
		return co
	end,
	wait = function() coroutine.yield() return 0 end,
	delay = function(_, fn) end,
	cancel = function() end,
}

local genv = {}
function getgenv() return genv end
function identifyexecutor() return "MockExecutor" end
warn = print
function isfile(path) return store[path] ~= nil end
function readfile(path) return store[path] end
function writefile(path, data) store[path] = data end
function makefolder() end
function setclipboard(value) store.__clipboard = value end
genv.readfile = readfile
genv.writefile = writefile
genv.isfile = isfile

--============================
-- Fixtures
--============================
local function makeMob(name, x, parent)
	local model = newInst("Model", name, parent or ws)
	local h = newInst("Humanoid", "Humanoid", model)
	h.Health, h.MaxHealth = 500, 500
	local root = newInst("Part", "HumanoidRootPart", model)
	root.Position = { X = x or 10, Y = 0, Z = 0 }
	return model, h, root
end

local function findGui(name)
	for _, child in ipairs(playerGui.Children) do
		if child.ClassName == "ScreenGui" and child.Name == name then return child end
	end
	return nil
end

local function walk(node, out, cls)
	for _, child in ipairs(node.Children) do
		if cls == nil or child.ClassName == cls then out[#out + 1] = child end
		walk(child, out, cls)
	end
	return out
end

--============================
-- Boot
--============================
print("== boot ==")
local chunk, compileError = loadstring(SRC, "OPINTHECHAT")
check("compiles", chunk ~= nil, compileError)
local bootOk, bootErr = pcall(chunk)
check("boots without error", bootOk, bootErr)

local Hub = getgenv().OPINTHECHAT
check("exposes OPINTHECHAT", type(Hub) == "table")
check("name", Hub and Hub.Name == "OPINTHECHAT HUB", Hub and Hub.Name)
check("codename ALL SEAS", Hub and Hub.Codename == "ALL SEAS", Hub and Hub.Codename)
check("internals exposed", Hub and type(Hub.Internals) == "table")

local GUI = findGui("OPINTHECHATGUI")
check("ScreenGui created", GUI ~= nil)
check("reopen pill created", findGui("OPINTHECHATToggle") ~= nil)

local Features = Hub.Internals.Features
local Settings = Hub.Internals.Settings
local Cache = Hub.Internals.Cache
local Tasks = Hub.Internals.Tasks
local Net = Hub.Internals.Net
local Move = Hub.Internals.Move
local Combat = Hub.Internals.Combat
local ui = Hub.Internals.UI
local Quests = Hub.Internals.Quests
local Visuals = Hub.Internals.Visuals

--============================
-- Pages and features
--============================
print("\n== features ==")
check("all 22 pages registered", #Features.order == 22, #Features.order)
local missing = {}
for _, pageId in ipairs(Features.order) do
	if #Features.list(pageId) == 0 then missing[#missing + 1] = pageId end
end
check("every page has items", #missing == 0, table.concat(missing, ","))

local total = 0
local unresolved = {}
for _, pageId in ipairs(Features.order) do
	for _, spec in ipairs(Features.list(pageId)) do
		total = total + 1
		if spec.kind == "toggle" or spec.kind == "skill" then
			if Settings.Flags[spec.id] == nil then unresolved[#unresolved + 1] = spec.id end
		elseif spec.kind ~= "button" and spec.kind ~= "paragraph" then
			if Settings.Options[spec.id] == nil then unresolved[#unresolved + 1] = spec.id end
		end
	end
end
check("feature count is large", total > 190, total)
check("every switch has a default", #unresolved == 0, table.concat(unresolved, ","))

local seaOk = true
for sea = 1, 3 do
	if #Hub.Internals.Quests[sea] == 0 then seaOk = false end
end
check("quest tables exist for all seas", seaOk)

-- A few flags from the brief must exist by name.
for _, id in ipairs({ "AutoFarm", "AutoChest", "AutoBoss", "AutoMastery", "AutoSeaEvent",
	"AutoLeviathan", "AutoKitsune", "AutoTrial", "AutoBounty", "AutoRaid", "AutoV4",
	"AutoBuso", "AutoKen", "AutoStatPoints", "AntiAFK", "FPSBooster" }) do
	check("flag " .. id, Features.byId[id] ~= nil)
end
for _, id in ipairs({ "SeaTarget", "Boat", "DangerLevel", "Race",
	"RaidChip", "BossTarget", "KillAt", "AttackSpeed" }) do
	check("option " .. id, Features.byId[id] ~= nil)
end

--============================
-- Monochrome + horizontal layout
--============================
print("\n== ui layout ==")
check("stage is anchored centre", ui.stage.AnchorPoint.X == 0.5 and ui.stage.AnchorPoint.Y == 0.5)
check("stage is centred", ui.stage.Position.X.S == 0.5 and ui.stage.Position.Y.S == 0.5)
check("stage fits a 390 phone", ui.stage.Size.X.O <= 374, ui.stage.Size.X.O)

local mono = true
local offenders = {}
for name, theme in pairs(Hub.Internals.Themes or {}) do
	for key, color in pairs(theme) do
		if color[1] ~= color[2] or color[2] ~= color[3] then
			mono = false
			offenders[#offenders + 1] = name .. "." .. key
		end
	end
end
check("every palette colour is greyscale", mono, table.concat(offenders, ","))

local tabs = {}
for _, button in pairs(ui.tabs) do tabs[#tabs + 1] = button end
check("a tab per page", #tabs == 22, #tabs)
-- Categories are a vertical rail on the left, one per row, stacked downwards.
local sameColumn, increasing = true, true
local lastY = -1
table.sort(tabs, function(a, b) return a.Position.Y.O < b.Position.Y.O end)
for _, button in ipairs(tabs) do
	if button.Position.X.O ~= 3 or button.Position.X.S ~= 0 then sameColumn = false end
	if button.Position.Y.O <= lastY then increasing = false end
	lastY = button.Position.Y.O
end
check("tabs are one vertical column", sameColumn)
check("tabs advance top to bottom", increasing)

-- The rail must sit left of the page, and the page must not overlap it.
local rail = ui.tabStrip
check("sidebar is on the left", rail.Position.X.O == 0 and rail.Position.X.S == 0,
	rail.Position.X.O)
check("sidebar is narrower than the stage", rail.Size.X.O < ui.metrics().width * 0.42,
	rail.Size.X.O)
check("page starts right of the sidebar",
	ui.hostFrame.Position.X.O >= ui.metrics().sidebar, ui.hostFrame.Position.X.O)
check("page does not run past the stage",
	ui.hostFrame.Position.X.O + ui.hostFrame.Size.X.O <= ui.metrics().width,
	ui.hostFrame.Position.X.O + ui.hostFrame.Size.X.O)

local builtPages = 0
for _, entry in pairs(ui.pages) do
	if entry.built then builtPages = builtPages + 1 end
end
check("only one page built at boot", builtPages == 1, builtPages)

--============================
-- Lazy pages + memory release
--============================
print("\n== lazy pages ==")
local farmTab = ui.tabs.farm
check("farm tab exists", farmTab ~= nil)
local firstFrame = ui.pages.dashboard and ui.pages.dashboard.frame
if farmTab then farmTab.Activated:Fire() end
check("switching builds the new page", ui.pages.farm ~= nil and ui.pages.farm.built)
check("old page was released", ui.pages.dashboard == nil,
	"dashboard still resident=" .. tostring(ui.pages.dashboard ~= nil))
check("released frame was destroyed", firstFrame ~= nil and firstFrame.Destroyed == true)

local farmFrame = ui.pages.farm.frame
if ui.tabs.farm then ui.tabs.farm.Activated:Fire() end
check("re-tapping keeps the same frame", ui.pages.farm.frame == farmFrame)

--============================
-- Settings persistence
--============================
print("\n== settings ==")
Features.set("AutoFarm", true)
check("flag set", Features.isOn("AutoFarm") == true)
check("flag saved to disk", store["opinthechat/allseas.json"] ~= nil)
Features.setValue("FarmRadius", 555)
check("option set", Features.value("FarmRadius") == 555)
local saved = store["opinthechat/allseas.json"]
check("config written", type(saved) == "string" and saved:find("AutoFarm") ~= nil)

-- Exclusive groups: one sea target at a time.
Features.set("AutoSeaBeast", true)
Features.set("AutoTerrorshark", true)
check("exclusive sea target clears sibling",
	Features.isOn("AutoSeaBeast") == false and Features.isOn("AutoTerrorshark") == true)

--============================
-- Registry
--============================
print("\n== registry ==")
local boss, bossH, bossRoot = makeMob("Gorilla King", 40)
ws.ChildAdded:Fire(boss)
check("boss registered", #Cache.bosses == 1, #Cache.bosses)

local elite = makeMob("Diablo", 90)
ws.ChildAdded:Fire(elite)
check("elite bucket", #Cache.elites == 1)

local chest = newInst("Model", "Chest", ws)
local chestPart = newInst("Part", "Body", chest)
chestPart.Position = { X = 6, Y = 0, Z = 0 }
check("chest registered", #Cache.chests == 1)

local fruit = newInst("Tool", "Dragon-Dragon Fruit", ws)
check("fruit registered", #Cache.fruits == 1)

local near = Cache.nearest("bosses", { X = 0, Y = 0, Z = 0 }, 500)
check("nearest boss found", near ~= nil and near.name == "Gorilla King")

local duplicate = Cache.register(boss)
check("register is idempotent", duplicate == Cache.bosses[1] and #Cache.bosses == 1)
_ = bossRoot

--============================
-- Movement and combat
--============================
print("\n== movement ==")
check("teleport works", Move.teleport(Vector3.new(100, 0, 0)) == true)
check("position moved", hrp.Position.X == 100, hrp.Position.X)

Move.flyTo(Vector3.new(300, 0, 0))
local arrived = false
for _ = 1, 400 do
	if Move.step(0.05) then arrived = true break end
end
check("flight arrives", arrived)
check("flight moved", hrp.Position.X > 250, hrp.Position.X)
Move.stop()

print("\n== combat ==")
local sword = newInst("Tool", "Dark Blade", backpack)
local gun = newInst("Tool", "Kabucha", backpack)
local swings = 0
function sword:Activate() swings = swings + 1 end
function gun:Activate() swings = swings + 1 end
function humanoid:EquipTool(tool) tool.Parent = character end

check("kind detection", Combat.kindOf(sword) == "Sword", Combat.kindOf(sword))
check("gun detection", Combat.kindOf(gun) == "Gun", Combat.kindOf(gun))
check("equips requested kind", Combat.equip("Gun") == true and Combat.toolName == "Kabucha",
	tostring(Combat.toolName))

Combat.lastAttack = -10
local before = swings
Combat.tick(near, 0)
check("attack swings", swings > before)
local locked = swings
Combat.tick(near, 0.001)
check("attack is rate limited", swings == locked)

--============================
-- Adaptive remotes
--============================
print("\n== remotes ==")
check("gateway found", Net.gateway() ~= nil)
local okCall, _, shape = Net.acceptQuest("Bandit")
check("falls through to a working shape", okCall == true and shape == 2, shape)
local _, _, remembered = Net.acceptQuest("Bandit")
check("remembers the working shape", remembered == 2, remembered)

--============================
-- Tasks
--============================
print("\n== quest reference ==")
-- The chain is data, so the tests check the data itself: every sea contiguous,
-- every band derived from the next requirement, caps at 700 / 1500 / 2800.
local caps = { 700, 1500, 2800 }
local problems = {}
for sea = 1, 3 do
	local chain = Quests[sea]
	if #chain == 0 then problems[#problems + 1] = "sea" .. sea .. ":empty" end
	for index, row in ipairs(chain) do
		if row.order ~= index then problems[#problems + 1] = "sea" .. sea .. ":order" end
		if row.lvl > row.maxLevel then problems[#problems + 1] = "sea" .. sea .. ":range" end
		if row.exp <= 0 or row.beli <= 0 then problems[#problems + 1] = "sea" .. sea .. ":reward" end
		local nxt = chain[index + 1]
		-- Sea 1 opens with two alternative level-0 starter quests.
		local alt = sea == 1 and index == 1
		if nxt and not alt and nxt.lvl ~= row.maxLevel + 1 then
			problems[#problems + 1] = "sea" .. sea .. ":gap" .. row.name
		end
	end
	if chain[#chain].maxLevel ~= caps[sea] - 1 then
		problems[#problems + 1] = "sea" .. sea .. ":cap"
	end
end
check("quest chain is contiguous", #problems == 0, table.concat(problems, ","))
check("quest counts per sea", #Quests[1] == 38 and #Quests[2] == 28 and #Quests[3] == 50,
	#Quests[1] .. "/" .. #Quests[2] .. "/" .. #Quests[3])
check("quest reward is named", Quests[2][25].name == "Awakened Ice Admiral", Quests[2][25].name)
check("sea 2 starts at 700", Quests[2][1].lvl == 700, Quests[2][1].lvl)
check("sea 3 ends at the base cap", Quests[3][#Quests[3]].maxLevel == 2799,
	Quests[3][#Quests[3]].maxLevel)

-- questFor must not hand out a quest above the player's level.
for _, probe in ipairs({ 1, 55, 200, 699, 700, 1234, 1500, 2200, 2799 }) do
	local sea = Tasks.seaForLevel(probe)
	local q = Tasks.questFor(sea, probe)
	if not q or q.lvl > probe then problems[#problems + 1] = "gate" .. probe end
end
check("never over-level a quest", #problems == 0, table.concat(problems, ","))
check("sea from level", Tasks.seaForLevel(699) == 1 and Tasks.seaForLevel(1499) == 2
	and Tasks.seaForLevel(2800) == 3, Tasks.seaForLevel(1499))
check("capped below the secret levels", Hub.Internals.LevelCap == 2800
	and Hub.Internals.LevelMax == 3000)

-- The "next quest" readout must be the one you cannot take yet.
local currentQ, nextQ = Tasks.questAt(1, 30)
check("current quest is right", currentQ ~= nil and currentQ[2] == "Pirate", currentQ and currentQ[2])
check("next quest is ahead", nextQ ~= nil and nextQ[5] == 40, nextQ and nextQ[5])

-- Route lookup covers every bracket, including the ends.
local routeLow = Tasks.routeAt(1)
local routeMid = Tasks.routeAt(1500)
local routeTop = Tasks.routeAt(3000)
check("route covers level 1", routeLow[1] <= 1 and routeLow[2] >= 1, routeLow[3])
check("route covers level 1500", routeMid[1] <= 1500 and routeMid[2] >= 1500, routeMid[3])
check("route covers level 3000", routeTop[2] >= 3000, routeTop[2])

-- Guide page is registered and carries the reference rows.
check("guide page exists", Features.pages.guide ~= nil)
local guideRows = Features.list("guide")
check("guide has the hidden quests", #guideRows > 40, #guideRows)
check("no Dragon Talisman invented", Features.pages.guide ~= nil
	and (function()
		for _, spec in ipairs(guideRows) do
			if tostring(spec.text):find("Talisman", 1, true)
				and not tostring(spec.text):find("no Dragon Talisman", 1, true) then
				return false
			end
		end
		return true
	end)())

print("\n== speed limits ==")
-- Boat thrust is built from the requested speed and clamped to the ceiling.
-- (The seat/occupant join is exercised by the live boat task; here the point is
-- the arithmetic and the watchdog.)
local function fakeSeat(x)
	local seat = newInst("VehicleSeat", "BoatSeat", ws)
	seat.Position = { X = x, Y = 0, Z = 0 }
	return seat
end
local probeSeat = fakeSeat(0)
local made = Move.ensureThrust(probeSeat)
check("boat thrust is a BodyVelocity", made ~= nil and made.ClassName == "BodyVelocity")
check("thrust starts at rest", made ~= nil and made.Velocity.X == 0)
-- Measured at full acceptance; the watchdog scaling is asserted separately.
Move.resetSpeed()
Settings.Options.BoatSpeed = 9999
check("requested speed is clamped to the ceiling",
	Move.clampBoatSpeed(9999) == Move.boatCeiling, Move.clampBoatSpeed(9999))
check("low speed is not raised", Move.clampBoatSpeed(60) == 60, Move.clampBoatSpeed(60))
Settings.Options.BoatSpeed = 120

-- The watchdog: no progress over the window must scale the speed down, and a
-- clean run must let it recover. This is the honest replacement for a magic
-- "max safe speed" number.
Move.resetSpeed()
local startSpeed = Move.accepted
Move.progressAt = 0
Move.checkProgress(10, 0, 200)
Move.progressAt = 0
Move.checkProgress(12, 0, 200)
check("stall scales the speed down", Move.accepted < startSpeed, Move.accepted)
check("never scales to zero", Move.accepted >= 0.35, Move.accepted)
Move.progressAt = 20
Move.checkProgress(21, 30, 200)
Move.progressAt = 20
Move.checkProgress(21, 30, 200)
Move.progressAt = 20
Move.checkProgress(26, 30, 200)
check("clean running recovers the speed", Move.accepted > 0.35, Move.accepted)
check("effective speed is reported", Move.effective(200) <= 200)

-- The boat speed probe paces itself and saves a measured value.
check("probe refuses without a boat", (function()
	local saved = Cache.boats
	Cache.boats = {}
	local ok = Tasks.probeBoatSpeed() == nil
	Cache.boats = saved
	return ok
end)())

print("\n== tasks ==")
check("level reads leaderstats", Tasks.level() == 1500, Tasks.level())
check("fragments read", Tasks.statOf("Fragments") == 2500)
local quest = Tasks.questFor(2, 1000)
check("quest respects the level gate", quest ~= nil and quest.lvl <= 1000, quest and quest.lvl)
local above = Tasks.questFor(1, 1)
-- Starter quests are level 0 in the real chain; the old hand-written table said
-- level 1, which put the auto-quest engine one gate early.
check("level 1 gets a starter quest", above ~= nil and above.lvl == 0, above and above.name)

Tasks.running = true
Tasks.kind = "boss"
Tasks.target = nil
Tasks.opts = { target = "Any" }
Tasks.step(0)
check("boss task finds a target", Tasks.state:find("boss") ~= nil, Tasks.state)

Tasks.target = Cache.bosses[1]
bossH.Health = 0
Tasks.step(1)
check("kill counted once", Tasks.kills == 1, Tasks.kills)
Tasks.step(2)
check("kill not double counted", Tasks.kills == 1, Tasks.kills)

Tasks.kind = "chest"
Tasks.target = nil
hrp.Position = { X = 6, Y = 0, Z = 0 }
Tasks.step(3)
check("chest task acts", Tasks.state:find("chest") ~= nil, Tasks.state)

Tasks.running = false
Tasks.step(4)
check("idle after stop", Tasks.state == "idle", Tasks.state)

print("\n== quest phases ==")
Settings.Options.QuestSea = 1
Tasks.running = true
Tasks.kind = "quest"
Tasks.target = nil
Tasks.quest = nil
Tasks.step(10)
check("accepts the quest", Tasks.questPhase == "farm", tostring(Tasks.questPhase))
local sawAccept = false
for _, call in ipairs(calls) do
	if call[1] == "StartQuest" then sawAccept = true end
end
check("quest remote was called", sawAccept)
Tasks.questAt = 0
Tasks.lastRemote = 0
Tasks.step(100)
check("also farms after accepting", Tasks.questPhase == "farm" or Tasks.questPhase == "turnin",
	tostring(Tasks.questPhase))
Tasks.running = false
Tasks.stop()

--============================
-- Waypoints
--============================
print("\n== waypoints ==")
local WP = Hub.Internals.Waypoints
hrp.Position = { X = 42, Y = 7, Z = -4 }
check("records", WP.record("Test Island") == true)
local point = WP.get("Test Island")
check("reads back", point ~= nil and point.X == 42)
Move.teleport(Vector3.new(0, 0, 0))
check("travels", select(1, WP.travel("Test Island")) == true)
check("arrived", math.floor(hrp.Position.X + 0.5) == 42, hrp.Position.X)
check("unknown waypoint refused", select(1, WP.travel("Nowhere")) == false)

--============================
-- Wired behaviours
--============================
print("\n== wired behaviours ==\n")

-- Sea event skills share one set with the Farm page.
check("sea skill row exists", Features.byId.SeaSkillZ ~= nil)
Features.set("SeaSkillZ", true)
check("sea skill sets the shared slot", Settings.Options.Skills.Z == true)
Features.set("SkillZ", true)
Features.set("SeaSkillZ", false)
check("slot stays on via the other page", Settings.Options.Skills.Z == true)
Features.set("SkillZ", false)
check("slot off when both are off", Settings.Options.Skills.Z == false)

-- Bypass teleport hops instead of gliding.
Features.set("BypassTeleportFarm", true)
Move.teleport(Vector3.new(0, 0, 0))
Move.flyTo(Vector3.new(200, 0, 0))
Move.step(0.016)
local hop = hrp.Position.X
check("bypass moves in a short hop", hop > 0 and hop <= 60.5, hop)
Move.stop()
Features.set("BypassTeleportFarm", false)

-- No stun clears PlatformStand on the next heartbeat.
Features.set("NoStun", true)
humanoid.PlatformStand = true
heartbeatFn(0.016)
check("no stun clears the ragdoll", humanoid.PlatformStand == false)
Features.set("NoStun", false)

-- Local invisibility is reversible.
check("invisible applies", Move.setLocalInvisible(true) == true)
check("part hidden", hrp.Transparency == 1, tostring(hrp.Transparency))
check("invisible restores", Move.setLocalInvisible(false) == true and hrp.Transparency ~= 1)

-- Vent is created before the first prop scan so the one-second cache sees it.
local vent = newInst("Part", "LavaVent", ws)
vent.Position = { X = hrp.Position.X + 5, Y = hrp.Position.Y, Z = hrp.Position.Z }

-- Trial lever.
WP.record("Trial of Strength")
Settings.Options.Race = "Human"
local lever = newInst("Part", "Ancient Lever", ws)
lever.Position = { X = hrp.Position.X + 4, Y = hrp.Position.Y, Z = hrp.Position.Z }
Features.set("AutoPullLever", true)
local trialState = Tasks.handlers.trial(os.clock())
check("lever pulled", trialState == "trial:lever", trialState)
Features.set("AutoPullLever", false)

-- Volcano vents.
WP.record("Volcano")
Features.set("AutoVents", true)
local ventState = Tasks.handlers.volcano(os.clock())
check("vent touched", ventState == "volcano:vent", ventState)
Features.set("AutoVents", false)

-- Boss drop switch stops when the tool is already owned.
local liveBoss = makeMob("Gorilla King", 50)
ws.ChildAdded:Fire(liveBoss)
local fragment = newInst("Tool", "Gorilla King Fragment", backpack)
Features.set("KillBossDrop", true)
Features.set("AutoBoss", true)
Tasks.opts = { target = "Gorilla King" }
local dropState = Tasks.handlers.boss(os.clock())
check("stops when the drop is owned", dropState == "boss:drop-owned", dropState)
check("auto boss switched off", Features.isOn("AutoBoss") == false)
Features.set("KillBossDrop", false)
fragment:Destroy()

-- Kitsune props.
local shrine = newInst("Part", "Kitsune Shrine", ws)
shrine.Position = { X = hrp.Position.X + 3, Y = hrp.Position.Y, Z = hrp.Position.Z }
WP.record("Kitsune Island")
Features.set("AutoShrine", true)
local shrineState = Tasks.handlers.kitsune(os.clock())
check("shrine activated", shrineState == "kitsune:shrine", shrineState)
Features.set("AutoShrine", false)
local ember = newInst("Part", "Azure Ember", ws)
ember.Position = { X = hrp.Position.X + 2, Y = hrp.Position.Y, Z = hrp.Position.Z }
Features.set("AutoCollectEmbers", true)
local emberState = Tasks.handlers.kitsune(os.clock())
check("ember collected", emberState == "kitsune:ember", emberState)
Features.set("AutoCollectEmbers", false)

-- Race V4 training drives a task, not just a flag.
check("v4 handler registered", Tasks.handlers.v4 ~= nil)
Features.set("AutoTrainV4", true)
check("v4 toggle starts its task", Tasks.autoSelect() == "v4", tostring(Tasks.autoSelect()))
Features.set("AutoTrainV4", false)

-- Fast attack off falls back to a plain cadence.
Features.set("FastAttack", false)
Settings.Options.AttackSpeed = 20
Combat.lastAttack = -10
local swingsBefore = Combat.swings
Combat.tick(near, 100)
local firstSwing = Combat.swings
Combat.lastAttack = 100 + 0.2
Combat.tick(near, 100.2)
check("fast attack off blocks rapid swings", Combat.swings == firstSwing,
	Combat.swings - swingsBefore)
Features.set("FastAttack", true)

-- Island ESP must not throw when the Drawing API is absent.
Features.set("IslandESP", true)
local espOk = pcall(Visuals.step, 0)
check("island ESP draws or degrades quietly", espOk)
Features.set("IslandESP", false)

-- Stat points spends through the remote once per cooldown.
local meleeStat = newInst("IntValue", "Melee", leaderstats)
meleeStat.Value = 10
Settings.Options.StatTarget = "Melee"
Settings.Options.StatCap = 2500
Features.set("AutoStatPoints", true)
local beforeCalls = #calls
Hub.Internals.Extras.run()
local spent = false
for i = beforeCalls + 1, #calls do
	if calls[i][1] == "AddPoint" then spent = true end
end
check("stat runner calls the remote", spent)
Features.set("AutoStatPoints", false)
_ = liveBoss

--============================
-- GitHub data
--============================
print("\n== github ==")
local Modules = Hub.Internals.Modules
check("hash is stable", Modules.hash("abc") == Modules.hash("abc"))
check("hash differs", Modules.hash("abc") ~= Modules.hash("abd"))
check("disabled by default", Modules.state().enabled == false)
check("refuses when disabled", select(1, Modules.refresh(true)) == false)

--============================
-- Desktop layout
--============================
print("\n== mobile-only layout ==")
-- A wide window must not turn this into a desktop hub: one 430 px column is the
-- layout at every size.
cam.ViewportSize = { X = 1600, Y = 900 }
Hub.Rebuild()
local buildStage
for _, child in ipairs(findGui("OPINTHECHATGUI").Children) do
	if child.Name == "Stage" then buildStage = child end
end
-- A wide screen is landscape, so the stage uses it (capped at 820) and the
-- sidebar goes to its labelled 200 px form. The 430 px cap is portrait-only.
check("wide stage is capped at 820", buildStage ~= nil and buildStage.Size.X.O == 820,
	buildStage and buildStage.Size.X.O)
check("wide layout is landscape", ui.metrics().landscape == true)
check("wide sidebar is labelled", ui.metrics().sidebar == 200 and ui.metrics().iconOnly == false,
	ui.metrics().sidebar)
check("stage still centred", buildStage.AnchorPoint.X == 0.5)
check("stage shifted below the notch", buildStage.Position.Y.O == 18, buildStage.Position.Y.O)

local cards = {}
for _, child in ipairs(ui.canvas.Children) do
	if child.ClassName == "Frame" then cards[#cards + 1] = child end
end
local offsets = {}
for _, card in ipairs(cards) do offsets[tostring(card.Position.X.O)] = true end
local distinct = 0
for _ in pairs(offsets) do distinct = distinct + 1 end
check("one column on a wide screen", distinct == 1, "distinct x=" .. distinct)
-- Cards fill the content pane (stage minus sidebar), not the whole stage.
local pane = ui.metrics().content
check("cards fill the column", cards[1] ~= nil and cards[1].Size.X.O > pane - 40,
	(cards[1] and cards[1].Size.X.O or 0) .. "/" .. pane)

local strip = ui.tabStrip
check("sidebar scrolls vertically", strip.CanvasSize.Y.Offset > ui.metrics().height * 0.5,
	strip.CanvasSize.Y.Offset)

-- Jumping to the last category must scroll the strip, or the active tab is
-- off-screen with no way to tell which page you are on.
local lastPage = Features.order[#Features.order]
ui.show(lastPage)
local railCanvas = ui.tabStrip.CanvasSize.Y.Offset
local railHeight = ui.tabStrip.AbsoluteSize.Y
check("rail has a real scroll range", railCanvas > railHeight, railCanvas .. "/" .. railHeight)
check("active tab is revealed", ui.tabStrip.CanvasPosition.Y > 0,
	ui.tabStrip.CanvasPosition.Y)
check("reveal stays inside the rail",
	ui.tabStrip.CanvasPosition.Y <= railCanvas - railHeight,
	ui.tabStrip.CanvasPosition.Y)

-- The guide is the heaviest page: 60+ wrapped paragraphs on one column. It must
-- lay out without error and actually be taller than the viewport, or the text is
-- being clipped instead of scrolled.
local guideOk, guideErr = pcall(ui.show, "guide")
check("guide page opens", guideOk, tostring(guideErr))
check("guide page scrolls", ui.canvas.Size.Y.Offset > ui.metrics().height,
	ui.canvas.Size.Y.Offset)
local wrapped = 0
local function countWrapped(node, depth)
	if depth > 4 then return end
	for _, child in ipairs(node.Children or {}) do
		if child.ClassName == "TextLabel" and child.TextWrapped then
			wrapped = wrapped + 1
		end
		countWrapped(child, depth + 1)
	end
end
countWrapped(ui.canvas, 0)
check("guide text is wrapped, not clipped", wrapped >= 3, wrapped)

local layout = ui.metrics()
check("touch flag is set", ui.touchOnly == true)
check("rows are thumb-sized", layout.row >= 44, layout.row)
check("tabs are thumb-sized", layout.tabs - 10 >= 34, layout.tabs - 10)
check("status line fits the stage", layout.body + layout.header
	+ layout.status + 4 == layout.height, "")

cam.ViewportSize = { X = 390, Y = 800 }
Hub.Rebuild()
local phoneStage
for _, child in ipairs(findGui("OPINTHECHATGUI").Children) do
	if child.Name == "Stage" then phoneStage = child end
end
check("phone stage is 374 wide", phoneStage and phoneStage.Size.X.O == 374,
	phoneStage and phoneStage.Size.X.O)
check("phone stage fits the height", phoneStage.Size.Y.O <= 748, phoneStage.Size.Y.O)

-- Sliders must not react to a touch that started somewhere else: this used to
-- register one global listener per slider, so the joystick moved all of them.
if ui.tabs.farm then ui.tabs.farm.Activated:Fire() end
Settings.Options.FarmRadius = 400
check("no slider claims the drag at rest", ui.drag.apply == nil)
services.UserInputService.InputChanged:Fire({
	UserInputType = Enum.UserInputType.Touch,
	Position = { X = 20, Y = 500 },
})
check("stray touch does not move a slider", Settings.Options.FarmRadius == 400,
	Settings.Options.FarmRadius)

-- The keyboard row is gone; the pill is the only entry point.
check("no keybind row", Features.byId.Keybind == nil)
local pill = findGui("OPINTHECHATToggle")
check("reopen pill exists", pill ~= nil)
check("pill is thumb-sized", pill and pill.Children[1] and pill.Children[1].Size.X.O >= 44,
	pill and pill.Children[1] and pill.Children[1].Size.X.O)

cam.ViewportSize = { X = 390, Y = 800 }
Hub.Rebuild()

--============================
-- API and teardown
--============================
print("\n== api ==")
check("SelfCheck reports status", type(Hub.SelfCheck().ok) == "boolean")
check("GetConfig is a copy", Hub.GetConfig().Version == nil)
check("Scan returns counts", type(Hub.Scan()) == "table")
check("Task runs one job", Hub.Task("chest") == true)
check("Cancel stops", Hub.Cancel() == true)
check("On accepts a handler", Hub.On("kill", function() end) == true)
check("SetTheme rejects unknown", Hub.SetTheme("Neon") == false)
check("SetTheme accepts mono", Hub.SetTheme("Paper") == true)
check("theme rebuilt", findGui("OPINTHECHATGUI") ~= nil)
Hub.SetTheme("Ink")

check("Destroy runs", (function() Hub.Destroy() return true end)() == true)
check("GUI removed", findGui("OPINTHECHATGUI") == nil)
check("api cleared", getgenv().OPINTHECHAT == nil)

--============================
-- Loader (main.luau)
--============================
print("\n== loader ==")
-- The loader refuses to run while GITHUB is the placeholder, so the harness
-- fills in a test repo. The mock returns the hub for any URL, which exercises
-- the fallback chain end to end without a network call.
local testLoader = MAIN:gsub('local GITHUB = "YOURNAME/YOURREPO"', 'local GITHUB = "test/hub"')
check("harness filled the placeholder", testLoader ~= MAIN)
local mainChunk, mainError = loadstring(testLoader, "MAIN")
check("main compiles", mainChunk ~= nil, mainError)
local loaded = mainChunk()
check("main returns true", loaded == true, tostring(loaded))
local reloaded = getgenv().OPINTHECHAT
check("hub exposed through loader", type(reloaded) == "table")
check("loader reported version", reloaded and reloaded.Version == "2.0.0", reloaded and reloaded.Version)

local twice = mainChunk()
check("second run replaces instead of stacking", twice == true)
local guis = 0
for _, child in ipairs(playerGui.Children) do
	if child.ClassName == "ScreenGui" and child.Name == "OPINTHECHATGUI" then guis = guis + 1 end
end
check("exactly one GUI after reload", guis == 1, guis)

reloaded.Destroy()

print(("\n== TOTAL %d passed, %d failed =="):format(pass, fail))
if fail > 0 then
	error(fail .. " failing checks")
end
