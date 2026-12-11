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
