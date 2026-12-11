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
