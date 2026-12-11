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
