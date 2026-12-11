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

local GITHUB = "https://github.com/fighterggop-yo/betatest2" -- <-- the only line you edit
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
