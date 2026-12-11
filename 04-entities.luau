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
