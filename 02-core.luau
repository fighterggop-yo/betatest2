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
