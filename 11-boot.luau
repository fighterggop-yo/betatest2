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
