-- Part 5/11 · one Heartbeat for movement, flight, noclip, boats, waypoints.

local RunService = service("RunService")

local Move = {
	target = nil,
	speed = HUB.TravelSpeed,
	conn = nil,
	flying = false,
	noclip = false,
	restore = {},
	boat = nil,
	boatSpeed = 120,
	boatNoclip = false,
	boatRestore = {},

	-- Speed ceilings. These are the top value each slider may reach; the real
	-- limit is decided at runtime by `Move.accepts`, which watches whether the
	-- server actually lets the movement through. A hard number picked from a
	-- forum post is a guess, so none is presented as a fact.
	boatCeiling = 260,
	flyCeiling = 420,
	-- Set when the server starts rejecting our movement: speed is scaled down
	-- and the UI says so instead of silently rubber-banding.
	accepted = 1,
	lastProgress = 0,
	progressAt = 0,
	stallCount = 0,
	lastRepair = 0,
	lastStep = 0,
}

function Move.character()
	local player = Players and Players.LocalPlayer
	return player and player.Character
end

function Move.root()
	local character = Move.character()
	if not character then
		return nil
	end
	local ok, root = pcall(function()
		return character:FindFirstChild("HumanoidRootPart")
	end)
	if ok and root then
		return root
	end
	return nil
end

function Move.position()
	return positionOf(Move.root())
end

function Move.distanceTo(point)
	return distance(Move.position(), point)
end

function Move.humanoid()
	local character = Move.character()
	if not character then
		return nil
	end
	local ok, humanoid = pcall(function()
		return character:FindFirstChildOfClass("Humanoid")
	end)
	if ok then
		return humanoid
	end
	return nil
end

-- Advance one step toward the target. Kept separate from the Heartbeat so the
-- whole thing can be stepped in a test.
function Move.step(dt)
	dt = dt or 0.016
	Move.lastStep = os.clock()
	if not Move.target then
		return true
	end
	local root = Move.root()
	if not root then
		Move.target = nil
		return true
	end
	local here = positionOf(root)
	if not here then
		Move.target = nil
		return true
	end

	local gap = distance(here, Move.target)
	if gap <= HUB.ArriveDist then
		Move.target = nil
		Move.flying = false
		return true
	end

	-- Flight speed comes from the slider and is scaled by whatever the server has
	-- actually been accepting. The per-step distance is capped so one slow frame
	-- cannot turn into a 300-stud jump.
	local wanted = clamp(tonumber(Settings.Options.FlightSpeed) or Move.speed or HUB.TravelSpeed,
		40, Move.flyCeiling)
	local step = math.min(wanted * Move.accepted * dt, gap, 45)
	if Settings.Flags.BypassTeleportFarm then
		step = math.min(gap, 60)
	end
	-- The watchdog: if the last step asked for movement and the position did not
	-- change, remember it. `Move.step` is called from one Heartbeat, so the
	-- comparison is against the previous frame's expected destination.
	-- Guarded: a malformed position from an executor must not break travel.
	local moved
	local okMoved = pcall(function()
		if type(Move.expected) == "table" and type(here) == "table" then
			moved = distance(here, Move.expected)
		end
	end)
	if okMoved and moved then
		Move.checkProgress(os.clock(), moved, wanted)
	end
	local dir = Vector3.new(
		(Move.target.X - here.X) / gap,
		(Move.target.Y - here.Y) / gap,
		(Move.target.Z - here.Z) / gap
	)
	local nextPos = Vector3.new(
		here.X + dir.X * step,
		here.Y + dir.Y * step,
		here.Z + dir.Z * step
	)
	-- Flying over open sea: hold a floor above the water so the character does
	-- not sink and get stuck under geometry between islands. Only lifts, never
	-- pushes down, so walking on land is unaffected.
	if Move.hoverHeight and Move.hoverHeight > 0 then
		local floorY = (workspace and workspace.FogEnd and 0) or 0
		floorY = (Move.waterLevel or 0) + Move.hoverHeight
		if nextPos.Y < floorY then
			nextPos = Vector3.new(nextPos.X, floorY, nextPos.Z)
		end
	end
	Move.expected = nextPos
	pcall(function()
		if Settings.Flags.BypassTeleportFarm then
			root.CFrame = CFrame.new(nextPos)
		else
			root.CFrame = CFrame.lookAt(nextPos, Move.target)
			root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
		end
	end)
	return false
end

function Move.flyTo(point)
	if not point then
		return false
	end
	Move.target = point
	Move.flying = true
	return true
end

function Move.stop()
	Move.target = nil
	Move.flying = false
	Move.expected = nil
end

function Move.teleport(point)
	if not point then
		return false
	end
	local root = Move.root()
	if not root then
		return false
	end
	Move.stop()
	local ok = pcall(function()
		root.CFrame = CFrame.new(point)
	end)
	return ok
end

function Move.offset(dx, dy, dz)
	local root = Move.root()
	if not root then
		return false
	end
	return pcall(function()
		local here = root.Position
		root.CFrame = CFrame.new(Vector3.new(here.X + dx, here.Y + dy, here.Z + dz))
	end)
end

-- Rise above the current position: safe mode and "hover above water" both use
-- this instead of a hardcoded Y, which differs per island.
function Move.rise(amount)
	local root = Move.root()
	if not root then
		return false
	end
	return pcall(function()
		local here = root.Position
		root.CFrame = CFrame.new(Vector3.new(here.X, here.Y + (amount or 60), here.Z))
	end)
end

function Move.setNoclip(on)
	Move.noclip = on and true or false
	if not Move.noclip then
		for part, was in pairs(Move.restore) do
			pcall(function()
				part.CanCollide = was
			end)
		end
		Move.restore = {}
	end
	return Move.noclip
end

local function tickNoclip()
	if not Move.noclip then
		return
	end
	local character = Move.character()
	if not character then
		return
	end
	local ok, parts = pcall(function()
		return character:GetChildren()
	end)
	if not ok then
		return
	end
	for _, part in ipairs(parts) do
		local isPart = false
		pcall(function()
			isPart = part:IsA("BasePart")
		end)
		if isPart then
			if Move.restore[part] == nil then
				local was = part.CanCollide
				Move.restore[part] = type(was) == "boolean" and was or true
			end
			pcall(function()
				part.CanCollide = false
			end)
		end
	end
end

-- No stun: the server owns the ragdoll, but clearing PlatformStand every tick
-- recovers the local character a frame sooner than waiting for the state to
-- expire. Labelled as a recovery helper, not immunity.
local function tickStun()
	if not Settings.Flags.NoStun then
		return
	end
	local humanoid = Move.humanoid()
	if not humanoid then
		return
	end
	pcall(function()
		if humanoid.PlatformStand then
			humanoid.PlatformStand = false
		end
	end)
end

-- "Invisible from Ken" cannot hide you from another player's observation Haki:
-- that is decided on their client. What this does is hide your own character
-- locally, which is genuinely useful for screenshots and for the white-screen
-- mode. The UI description says exactly that.
function Move.setLocalInvisible(on)
	local character = Move.character()
	if not character then
		return false
	end
	Move.invisRestore = Move.invisRestore or {}
	if on then
		local ok, parts = pcall(function()
			return character:GetDescendants()
		end)
		if not ok then
			return false
		end
		for _, part in ipairs(parts) do
			local isPart = false
			pcall(function()
				isPart = part:IsA("BasePart")
			end)
			if isPart then
				if Move.invisRestore[part] == nil then
					-- A nil stored value would delete the key, so normalise to 0.
					local was = part.Transparency
					Move.invisRestore[part] = type(was) == "number" and was or 0
				end
				pcall(function()
					part.Transparency = 1
				end)
			end
		end
	else
		for part, was in pairs(Move.invisRestore) do
			pcall(function()
				part.Transparency = was
			end)
		end
		Move.invisRestore = {}
	end
	return true
end

--==================================================
-- SPEED ACCEPTANCE
--==================================================
-- No public source documents Blox Fruits' velocity threshold, so the hub does
-- not pretend to know it. Instead it measures the only thing that matters:
-- does the character/boat actually move when we ask it to? If we ask for 200
-- studs and the position advances by 5, the server is rejecting it and the
-- working speed is lower. That is a fact we can observe, unlike a forum number.

local STALL_WINDOW = 1.2   -- seconds of no progress before easing off
local FLOOR = 0.35         -- never scale below this; then report and stop

-- Call once per Heartbeat with where we expect the thing to be.
function Move.checkProgress(now, moved, wanted)
	if moved == nil then
		return Move.accepted
	end
	if moved > 0.5 then
		Move.progressAt = now
		Move.stallCount = 0
		-- Ease back up only after a long clean run, so it does not oscillate
		-- between rejected and accepted every second.
		if Move.accepted < 1 and now - Move.progressAt > 3 then
			Move.accepted = math.min(1, Move.accepted + 0.1)
		end
		return Move.accepted
	end
	if now - Move.progressAt < STALL_WINDOW then
		return Move.accepted
	end
	Move.stallCount = Move.stallCount + 1
	Move.progressAt = now
	if Move.accepted <= FLOOR then
		Move.stalled = true
		return Move.accepted
	end
	-- Cut harder on the first stall, gently after that.
	Move.accepted = math.max(FLOOR, Move.accepted - (Move.stallCount == 1 and 0.35 or 0.15))
	log("move", ("server refused movement, speed scaled to %d%%"):format(math.floor(Move.accepted * 100)))
	emit("speed", Move.accepted)
	return Move.accepted
end

-- What the sliders should show as "in practice" next to the requested value.
function Move.effective(speed)
	return math.floor((tonumber(speed) or 0) * Move.accepted)
end

function Move.resetSpeed()
	Move.accepted = 1
	Move.stalled = false
	Move.stallCount = 0
	Move.progressAt = os.clock()
end

--==================================================
-- BOATS
--==================================================
-- Your boat is found by an occupied VehicleSeat, not by name, so it keeps
-- working if the model is renamed or a friend drives.

function Move.ownBoat()
	local humanoid = Move.humanoid()
	if not humanoid then
		return nil
	end
	for _, entry in ipairs(Cache.boats) do
		local seat = entry.root
		local occupant = nil
		pcall(function()
			occupant = seat.Occupant
		end)
		if occupant and occupant.Parent == humanoid then
			return entry
		end
	end
	return nil
end

-- Boats are driven through their VehicleSeat, not by rewriting the hull's
-- CFrame: a CFrame rewrite every frame is what trips server position checks.
-- A BodyVelocity gives the physics engine the movement, which the server can
-- verify, and the magnitude stays inside the ceiling.
local function seatOf(boat)
	local seat = boat and boat.root
	if not seat then
		return nil
	end
	return seat
end

local function ensureThrust(seat)
	local thrust = seat:FindFirstChild("OPHThrust")
	if not thrust then
		local ok, made = pcall(function()
			local bv = Instance.new("BodyVelocity")
			bv.Name = "OPHThrust"
			bv.MaxForce = Vector3.new(40000, 0, 40000)
			bv.Velocity = Vector3.new(0, 0, 0)
			bv.Parent = seat
			return bv
		end)
		if ok then
			thrust = made
		end
	end
	return thrust
end

Move.ensureThrust = ensureThrust

-- Pure: what speed would actually be sent for a requested value.
function Move.clampBoatSpeed(requested)
	local wanted = tonumber(requested) or Move.boatSpeed
	return clamp(wanted, 20, Move.boatCeiling) * Move.accepted
end

function Move.sailTo(point)
	if not point then
		return false, "no point"
	end
	local boat = Move.ownBoat()
	if not boat then
		return false, "not in a boat"
	end
	local seat = seatOf(boat)
	if not seat then
		return false, "no seat"
	end
	local here = positionOf(seat)
	if not here then
		return false, "no position"
	end

	-- Horizontal distance only: a boat does not fly, and aiming at the target's
	-- Y would drive it into the seabed.
	local dx, dz = point.X - here.X, point.Z - here.Z
	local gap = math.sqrt(dx * dx + dz * dz)
	if gap < 8 then
		local thrust = seat:FindFirstChild("OPHThrust")
		if thrust then
			pcall(function()
				thrust.Velocity = Vector3.new(0, 0, 0)
			end)
		end
		return true
	end

	local wanted = tonumber(Settings.Options.BoatSpeed) or Move.boatSpeed
	wanted = clamp(wanted, 20, Move.boatCeiling) * Move.accepted
	-- Never overshoot the last few studs, or the boat orbits the waypoint.
	local speed = math.min(wanted, gap * 2)
	local dir = Vector3.new(dx / gap, 0, dz / gap)

	local thrust = ensureThrust(seat)
	if thrust then
		pcall(function()
			thrust.Velocity = Vector3.new(dir.X * speed, 0, dir.Z * speed)
		end)
		return true
	end

	-- No BodyVelocity available (some executors block Instance.new): fall back to
	-- a CFrame step, but keep it small so it reads as movement, not teleporting.
	local step = math.min(speed * 0.1, gap)
	local ok = pcall(function()
		seat.CFrame = CFrame.lookAt(
			Vector3.new(here.X + dir.X * step, here.Y, here.Z + dir.Z * step),
			Vector3.new(point.X, here.Y, point.Z)
		)
	end)
	return ok
end

-- Boat noclip walks the hull parts and restores them on disable, same contract
-- as character noclip: never leave the player's own parts ghosted.
function Move.setBoatNoclip(on)
	Move.boatNoclip = on and true or false
	local boat = Move.ownBoat()
	if not Move.boatNoclip then
		for part, was in pairs(Move.boatRestore) do
			pcall(function()
				part.CanCollide = was
			end)
		end
		Move.boatRestore = {}
		return false
	end
	if not boat then
		return false
	end
	local ok, parts = pcall(function()
		return boat.model:GetDescendants()
	end)
	if not ok then
		return false
	end
	for _, part in ipairs(parts) do
		local isPart = false
		pcall(function()
			isPart = part:IsA("BasePart")
		end)
		if isPart then
			if Move.boatRestore[part] == nil then
				local was = part.CanCollide
				Move.boatRestore[part] = type(was) == "boolean" and was or true
			end
			pcall(function()
				part.CanCollide = false
			end)
		end
	end
	return true
end

-- Repair: the game repairs a boat with planks from your backpack. The tool is
-- activated; if no plank is owned the call is a reported no-op.
function Move.repair(now)
	now = now or os.clock()
	if now - Move.lastRepair < 2 then
		return false
	end
	local boat = Move.ownBoat()
	if not boat then
		return false
	end
	local health = 100
	pcall(function()
		health = boat.root.Health
	end)
	if health and health > 60 then
		return false
	end
	local player = Players and Players.LocalPlayer
	local backpack = player and player:FindFirstChild("Backpack")
	if not backpack then
		return false
	end
	for _, child in ipairs(backpack:GetChildren()) do
		if child.ClassName == "Tool" and child.Name:lower():find("plank") then
			Move.lastRepair = now
			local humanoid = Move.humanoid()
			if humanoid then
				pcall(function()
					humanoid:EquipTool(child)
				end)
			end
			pcall(function()
				child:Activate()
			end)
			return true
		end
	end
	return false
end

--==================================================
-- HEARTBEAT
--==================================================

local function tickBoat()
	if not Move.boatNoclip and not Move.boat then
		return
	end
	if Move.boat then
		pcall(Move.sailTo, Move.boat)
	end
	if Move.boatNoclip then
		pcall(Move.setBoatNoclip, true)
	end
end

function Move.start()
	if Move.conn or not RunService then
		return false
	end
	local ok = pcall(function()
		Move.conn = RunService.Heartbeat:Connect(function(dt)
			pcall(Move.step, dt)
			pcall(tickNoclip)
			pcall(tickStun)
			pcall(tickBoat)
		end)
	end)
	return ok
end

function Move.shutdown()
	Move.stop()
	Move.setNoclip(false)
	Move.setLocalInvisible(false)
	Move.setBoatNoclip(false)
	Move.boat = nil
	if Move.conn then
		pcall(function()
			Move.conn:Disconnect()
		end)
		Move.conn = nil
	end
end

--==================================================
-- WAYPOINTS
--==================================================
-- Islands move, remotes break, but a coordinate you recorded by standing there
-- still works next update. Travel is waypoint-based for that reason.

local Waypoints = { data = {} }

function Waypoints.load()
	Waypoints.data = readJson(HUB.Waypoints) or {}
	return Waypoints.data
end

function Waypoints.save()
	return writeJson(HUB.Waypoints, Waypoints.data or {})
end

function Waypoints.record(name)
	local pos = Move.position()
	if not pos then
		return false
	end
	Waypoints.data = Waypoints.data or {}
	Waypoints.data[name] = { x = pos.X, y = pos.Y, z = pos.Z, sea = Settings.CurrentSea }
	Waypoints.save()
	emit("waypoint", name, Waypoints.data[name])
	return true
end

function Waypoints.get(name)
	local point = Waypoints.data and Waypoints.data[name]
	if not point then
		return nil
	end
	return Vector3.new(point.x, point.y, point.z)
end

function Waypoints.names()
	local out = {}
	for name in pairs(Waypoints.data or {}) do
		out[#out + 1] = name
	end
	table.sort(out)
	return out
end

function Waypoints.travel(name)
	local point = Waypoints.get(name)
	if not point then
		return false, "no waypoint"
	end
	return Move.teleport(point), "teleported"
end

function Waypoints.forget(name)
	if Waypoints.data then
		Waypoints.data[name] = nil
		Waypoints.save()
	end
end
