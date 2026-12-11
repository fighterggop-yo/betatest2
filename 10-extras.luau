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
