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
