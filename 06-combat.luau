-- Part 6/11 · equipping, swinging, skills, mastery finishing, aura, aim.

local Combat = {
	swings = 0,
	kills = 0,
	lastAttack = 0,
	lastSkill = {},
	lastHaki = 0,
	lastAura = 0,
	toolName = nil,
	kind = nil,
	lastDodge = 0,
	VirtualUser = nil,
}

local SWORD_HINTS = { "sword", "katana", "blade", "saber", "trident", "scythe",
	"dagger", "rengoku", "yama", "tushita", "pole", "cutlass", "club" }
local GUN_HINTS = { "gun", "bow", "kabucha", "guitar", "slingshot", "cannon" }

-- Classify a tool by name. The game does not expose a weapon category, so this
-- is a name match; unknown tools fall through to "any" so a fresh account can
-- still fight.
function Combat.kindOf(tool)
	if not tool then
		return nil
	end
	local name = tostring(tool.Name):lower()
	if FRUIT_SET[normalise(tool.Name)] or name:find("fruit") then
		return "Fruit"
	end
	for _, hint in ipairs(SWORD_HINTS) do
		if name:find(hint) then
			return "Sword"
		end
	end
	for _, hint in ipairs(GUN_HINTS) do
		if name:find(hint) then
			return "Gun"
		end
	end
	return "Melee"
end

local function toolsIn(container)
	local out = {}
	if not container then
		return out
	end
	pcall(function()
		for _, child in ipairs(container:GetChildren()) do
			if child.ClassName == "Tool" then
				out[#out + 1] = child
			end
		end
	end)
	return out
end

function Combat.tools()
	local player = Players and Players.LocalPlayer
	if not player then
		return {}
	end
	local owned = {}
	local backpack = player:FindFirstChild("Backpack")
	for _, tool in ipairs(toolsIn(backpack)) do
		owned[#owned + 1] = { tool = tool, kind = Combat.kindOf(tool) }
	end
	for _, tool in ipairs(toolsIn(Move.character())) do
		owned[#owned + 1] = { tool = tool, kind = Combat.kindOf(tool) }
	end
	return owned
end

local KIND_ORDER = { "Melee", "Sword", "Gun", "Fruit" }

-- Preference: exact name from Options.Weapon, then the requested category in
-- the order Melee → Sword → Gun → Fruit, then anything.
function Combat.pick(wanted)
	local owned = Combat.tools()
	if #owned == 0 then
		return nil
	end
	local exact = Settings.Options.Weapon
	if type(exact) == "string" and exact ~= "" and exact ~= "Any" then
		for _, item in ipairs(owned) do
			if item.tool.Name == exact then
				return item.tool
			end
		end
	end
	if wanted and wanted ~= "Any" then
		for _, item in ipairs(owned) do
			if item.kind == wanted then
				return item.tool
			end
		end
	end
	for _, kind in ipairs(KIND_ORDER) do
		for _, item in ipairs(owned) do
			if item.kind == kind then
				return item.tool
			end
		end
	end
	return owned[1].tool
end

function Combat.equip(wanted)
	local tool = Combat.pick(wanted)
	if not tool then
		Combat.toolName = nil
		return false
	end
	Combat.toolName = tool.Name
	Combat.kind = Combat.kindOf(tool)
	local character = Move.character()
	if character and tool.Parent == character then
		return true
	end
	local humanoid = Move.humanoid()
	if not humanoid then
		return false
	end
	pcall(function()
		humanoid:EquipTool(tool)
	end)
	if tool.Parent ~= character then
		Net.equipTool(tool.Name)
	end
	return tool.Parent == character
end

function Combat.equipped()
	for _, tool in ipairs(toolsIn(Move.character())) do
		return tool
	end
	return nil
end

function Combat.face(entry)
	local root = Move.root()
	local target = entry and (positionOf(entry.root) or positionOf(entry.model))
	if not root or not target then
		return false
	end
	return pcall(function()
		local here = root.Position
		root.CFrame = CFrame.lookAt(here, Vector3.new(target.X, here.Y, target.Z))
	end)
end

-- Aimbot only turns the camera; it never fires on its own unless the PvP
-- feature is enabled. Turning a camera is harmless when unused.
function Combat.aim(entry)
	local camera = workspace and workspace.CurrentCamera
	local target = entry and (positionOf(entry.root) or positionOf(entry.model))
	if not camera or not target then
		return false
	end
	return pcall(function()
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, target)
	end)
end

local function keyOf(slot)
	local map = { Z = "Z", X = "X", C = "C", V = "V", F = "F" }
	return map[tostring(slot)]
end

-- Skills are bound to keys by the game itself, so a key event is the honest
-- way to trigger them. VirtualInputManager is available in most executors;
-- `keypress` is the fallback.
function Combat.skill(slot, now)
	now = now or os.clock()
	if not keyOf(slot) then
		return false
	end
	if now - (Combat.lastSkill[slot] or 0) < (tonumber(Settings.Options.SkillDelay) or 0.4) then
		return false
	end
	Combat.lastSkill[slot] = now
	local key = keyOf(slot)
	local ok = pcall(function()
		local serviceInput = game:GetService("VirtualInputManager")
		serviceInput:SendKeyEvent(true, Enum.KeyCode[key], false, game)
		serviceInput:SendKeyEvent(false, Enum.KeyCode[key], false, game)
	end)
	if not ok then
		ok = pcall(function()
			keypress(Enum.KeyCode[key])
		end)
	end
	return ok
end

-- Which skill slots are enabled, from Options.Skills (a set written by the UI).
function Combat.skills(now)
	local set = Settings.Options.Skills
	if type(set) ~= "table" then
		return 0
	end
	local fired = 0
	for _, slot in ipairs(SKILL_SLOTS) do
		if set[slot] and Combat.skill(slot, now) then
			fired = fired + 1
		end
	end
	return fired
end

function Combat.attack(entry)
	if not Move.character() then
		return false
	end
	if Settings.Flags.AutoEquip ~= false then
		Combat.equip()
	end
	local tool = Combat.equipped()
	local fired = false
	if tool then
		fired = pcall(function()
			tool:Activate()
		end)
	end
	if not fired then
		local ok = Net.try("Attack", { { "Attack" }, { "Swing" } })
		fired = ok
	end
	if fired then
		Combat.swings = Combat.swings + 1
	end
	return fired
end

-- Rate from Options.AttackSpeed (swings per second), jittered. Fast attack is
-- a slider, not a fixed frame loop, so it stays inside what the server accepts.
function Combat.tick(entry, now)
	now = now or os.clock()
	local rate = tonumber(Settings.Options.AttackSpeed) or 7
	rate = clamp(rate, 1, 20)
	-- Fast attack off means the slider is ignored and swings stay at a plain
	-- once-per-second cadence, which is roughly the unmodified game speed.
	if Settings.Flags.FastAttack == false then
		rate = 1
	end
	local gap = (1 / rate) + (math.random() - 0.5) * 2 * HUB.AttackJitter
	if now - Combat.lastAttack < gap then
		return false
	end
	Combat.lastAttack = now
	Combat.face(entry)
	return Combat.attack(entry)
end

-- Kill-at percentage: switch to the mastery weapon for the last hit so the
-- mastery counter lands on the weapon being trained.
function Combat.finish(entry, masteryKind)
	local pct = tonumber(Settings.Options.KillAt) or 0
	if pct <= 0 or not entry or not entry.humanoid then
		return false
	end
	local maxHealth = entry.maxHealth or 100
	local health = entry.humanoid.Health or 0
	if health / math.max(maxHealth, 1) * 100 > pct then
		return false
	end
	local wanted = masteryKind or Settings.Options.MasteryKind or "Sword"
	Combat.equip(wanted)
	return Combat.attack(entry)
end

-- Mob aura: touch every enemy in range on a short interval. Touch events are
-- the same mechanism the game uses for contact damage, which is why it works
-- with melee tools that have no projectile.
function Combat.aura(now)
	now = now or os.clock()
	if now - Combat.lastAura < 0.25 then
		return 0
	end
	Combat.lastAura = now
	local root = Move.root()
	local origin = Move.position()
	if not root or not origin then
		return 0
	end
	local radius = tonumber(Settings.Options.AuraRadius) or 30
	local touched = 0
	for _, entry in ipairs(Cache.enemies) do
		if alive(entry.humanoid) then
			local pos = Cache.pointOf(entry)
			if pos and distance(origin, pos) <= radius then
				pcall(function()
					firetouchinterest(root, entry.root or entry.model, 0)
					firetouchinterest(root, entry.root or entry.model, 1)
				end)
				touched = touched + 1
			end
		end
	end
	return touched
end

function Combat.haki(now)
	now = now or os.clock()
	if now - Combat.lastHaki < 5 then
		return false
	end
	Combat.lastHaki = now
	if Settings.Flags.AutoBuso then
		Net.haki("buso")
	end
	if Settings.Flags.AutoKen then
		Net.haki("ken")
	end
	return true
end

-- Zigzag while fighting sea events: standing still under a terror shark is how
-- you get anchor-pulled into the water.
function Combat.dodge(now)
	now = now or os.clock()
	if now - Combat.lastDodge < 1.2 then
		return false
	end
	Combat.lastDodge = now
	local side = (math.random() < 0.5) and -1 or 1
	return Move.offset(side * 18, 6, 0)
end

-- Drop below the water line check: if our head is under y = 0 we rise. Blox
-- Fruits water damage applies near sea level, not at an absolute height, so
-- this is a heuristic and is labelled as one in the README.
function Combat.surface()
	local pos = Move.position()
	if pos and pos.Y < 2 then
		return Move.rise(30)
	end
	return false
end

function Combat.stats()
	return { swings = Combat.swings, kills = Combat.kills, tool = Combat.toolName, kind = Combat.kind }
end
