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
