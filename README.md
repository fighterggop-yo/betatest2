# OPINTHECHAT HUB · ALL SEAS

A Blox Fruits hub covering sea 1, 2 and 3, written as readable Luau in `src/`.
No obfuscation, no copied payloads, no telemetry.

- **161 rows** in **22 pages**: 122 switches, 57 buttons, 19 sliders,
  18 pickers, 4 skill rows, 5 text fields, plus 60 guide paragraphs. The keybind
  picker is gone: this build is touch-only.
- Strictly monochrome: every colour in every theme is a grey (`r == g == b`).
- Mobile only: one 430 px column at every width, thumb-sized rows, a horizontal
  tab strip, and pages built on first open and destroyed on leave.
- 171 checks in `test.luau` pass against a mocked Roblox API, and
  `tools/audit.py` confirms every statically-named switch (105 of them) has an
engine path behind it; the remaining switches are generated per boss, boat or
material and share the same handlers.

---

## 1. What you paste, and where it runs

| File | Destination |
|---|---|
| `main.luau` | **Paste this into FlowAuth** (or any executor). It is the only file you paste. |
| `OPINTHECHAT_ALLSEAS.luau` | Host it where the loader can download it (a public GitHub repo is fine). Never pasted by hand. |
| `src/*.luau` | Source for editing. Not used at runtime. |

I cannot run Roblox Studio, so nothing here has been executed in the real game.
Everything is verified in a mock that models Instances, remotes, Humanoids and
the GUI tree — that catches logic and layout errors, not game-specific ones.

### Setup

1. Push this folder to a **public** GitHub repo. `OPINTHECHAT_ALLSEAS.luau` must
   sit at the repo root, on the `main` branch.
2. Open `main.luau` and change **one line**:
   ```lua
   local GITHUB = "yourname/yourrepo"   -- <-- the only line you edit
   ```
3. Paste `main.luau` into FlowAuth and execute.

The loader tries **jsDelivr** first (`cdn.jsdelivr.net/gh/<repo>@main/...`), then
**raw.githubusercontent.com**, then `HUB_EXTRA` if you set a mirror. A CDN
failure therefore costs a retry, not a dead hub.

`build.mjs` prints the `fnv1a32` hash of the build. Put it in `HUB_HASH` and the
loader refuses a truncated or swapped download instead of running it. It is an
integrity check, not a signature.

If `GITHUB` is still the placeholder the loader stops with an instruction rather
than throwing, so a fresh clone fails loudly and harmlessly.

Running the loader twice is safe: it destroys the previous instance first, so you
never end up with two GUIs and two task loops.

---

## 2. Interface (mobile only)

There is no desktop mode. One layout serves every screen, sized for a thumb.

- **One stage**, `AnchorPoint 0.5, 0.5`, centred inside the safe area and shifted
  down by half of `GuiService.TopbarInset` because `IgnoreGuiInset` is on. The
  cap follows the orientation, because Roblox locks phones to landscape:
  **820 × 560** in landscape, **430 wide** in portrait. Capping landscape at
  430 px would throw away most of the screen.
- **Categories on the left, switches on the right** — a vertical rail, not a
  horizontal tab strip. The rail has three widths: **200 px** labelled at
  ≥ 620 px, **132 px** labelled at ≥ 430 px, and a **60 px icon-only rail**
  below that, so 22 categories never squeeze the page.
- **Active category is marked without colour**: an inverted row, a 4 px bar on
  the rail's left edge, and a bolder label. `ui.revealTab` scrolls it into view.
- **One column at every width.** Cards stack; nothing is packed side by side.
- **Thumb-sized targets**: 52 px rows, 44 px minimum for sliders and the close
  button, 46 px rail rows, 48×28 toggle pills, 44 px floating pill.
- **No keyboard.** The keybind row is gone; the floating `OPH` pill is the only
  way to reopen the hub. Tap toggles, drag moves it (clamped on screen), and a
  drag over 10 px does not count as a tap.
- **Pickers are phone sheets**, not centred popups: full-height, 52 px rows,
  with a search field once a list passes 8 options.
- **Sliders share one drag slot.** A finger that starts on the joystick cannot
  move a slider, because a slider only claims the slot while it is held.
- **Rotation is handled.** A settled `ViewportSize` change rebuilds the stage,
  so a landscape phone does not end up half off-screen.
- **No `AutomaticSize`.** Card height is the sum of its row heights, so the
  scrolling canvas is exact and cannot collapse.
- **Pages are lazy.** Opening a category builds it; leaving it destroys its
  frames (`Free pages when closed`, on by default). An unopened page costs zero
  frames and zero connections.

Themes are Ink (default), Paper and Ash — all greyscale by construction, not by
taste.

---

## 3. Trying it without Roblox

There is no Roblox client here, so the checks are a Luau mock: it models
Instances, remotes, Humanoids and the GUI tree, then asserts layout arithmetic
and feature wiring. It catches logic and layout errors, **not** game-specific
behaviour such as whether a specific remote still exists on a given update.

`artifacts/` is a leftover static mock of the **old horizontal-tab layout** and
is not shipped in the repo. Redraw it before publishing screenshots.

```sh
bun build.mjs                      # writes OPINTHECHAT_ALLSEAS.luau + hash
python3 tools/splice.py            # copies build + loader into test.luau
~/.luau/luau test.luau             # expect: TOTAL 187 passed, 0 failed
python3 tools/audit.py             # expect: 105 switches checked, 0 without an engine path
~/.luau/luau-compile --binary OPINTHECHAT_ALLSEAS.luau
~/.luau/luau-compile --binary main.luau
```

The Luau CLI (release 0.663) is not part of the repo; reinstall it if it is
missing:

```sh
mkdir -p ~/.luau && cd ~/.luau
curl -fsSL -o luau.zip https://github.com/luau-lang/luau/releases/download/0.663/luau-ubuntu.zip
unzip -oq luau.zip && chmod +x luau luau-compile luau-analyze luau-ast
```

---

## 4. How the engine stays cheap

Every feature is one row in a registry (`src/08-features.luau`). Turning a row
on hands a job name to a single task engine (`src/07-tasks.luau`); turning it off
leaves nothing behind.

- One ticker at 10 Hz drives every job through a dispatch table. No feature owns
  a thread, a `while` loop or a `RunService` connection.
- One `Heartbeat` handles movement, noclip, stun recovery and boat steering.
- Entity tracking is event-driven (`ChildAdded`/`ChildRemoved`), with a capped
  scan on demand — never per frame.
- Panels repaint 4× a second, not 60.
- Writes to disk are debounced through one settings save.

---

## 5. The Guide page

`src/00-data.luau` is the accuracy-critical file. It holds the real quest chain
for all three seas — 38 / 28 / 50 quests with NPC, island, level band, EXP and
Beli — and the task engine *derives* its `QUESTS` table from it, so the printed
chain and auto-quest cannot disagree. The same file holds the leveling route,
40 hidden unlocks, level gates and codes.

Provenance, stated plainly:
- Quest rows are one source (the wiki's Quests page, snapshot 2026-09, Update
  30.x). `maxLevel` is derived from the next requirement, not quoted.
- The route summarises the wiki Leveling Guide, which publishes no EXP/minute
  figures — so no invented rates.
- Codes come from a page last edited 2026-07 and are labelled **unverified**.
- The old table was wrong in a way that mattered: it started Sea 1 at level 1
  on Starter Island, when the real chain opens with two level-0 quests and 38
  steps. Auto-quest was a gate early for every Sea 1 bracket.
- "Dragon Talisman" is not an item in the game. The real unlocks are Dragon
  Breath and Dragon Talon; the guide says so instead of shipping the myth.

## 6. Honest feature table

Three kinds of feature live here, and they are not equally reliable.

**Local / movement** — works from your own client, independent of game updates.

| Feature | Note |
|---|---|
| Auto farm, mastery, materials, bosses, elites | Target selection + attack; needs the mob to exist |
| Mob aura, bring mobs, fast attack, kill-at-% | Touch/attack cadence, all rate-limited |
| Noclip, boat noclip, fly-to, teleport | Sets your own CFrame; server may rubber-band |
| No stun | Clears `PlatformStand` early — recovery, not immunity |
| Bypass teleport farm | 60-stud hops instead of a glide |
| ESP (player, chest, fruit, island) | Uses the executor's `Drawing`, falls back to nothing |
| Fog / bright / white screen / particles | Lighting and GUI properties you own |
| Anti-AFK, FPS booster, low graphics | Local client tweaks |
| Waypoints, sea/island/NPC teleport | Your recorded coordinates |

**Remote-driven** — a named remote must exist in this game build. These can and
will break after an update; the hub reports the failure instead of pretending.

| Feature | Shape fallback |
|---|---|
| Quest accept / hand-in | 2 argument forms, remembered |
| Equip tool, buy item, buy fruit, buy chip | 2–3 forms each |
| Start raid, next island, awakening | 2–3 forms |
| Ken / Buso, race ability V3/V4, bribe spy | 2–3 forms |
| Stat points, redeem code | 2–3 forms |

**Heuristic / best-effort** — the honest part. Read these before complaining.

| Feature | Reality |
|---|---|
| Auto Kitsune Island | Travels to your waypoint, touches shrine/ember props **if they exist in workspace**; it cannot force a full moon |
| Auto Leviathan | Bribes, reaches your waypoint, touches hydra/heart props, fights the model if registered |
| Auto volcano / vents / relic / eggs | Touches named props within range; the event decides whether it counts |
| Race trials | Travels to the trial waypoint, pulls the lever, activates V3, fights the room. Obstacle trials are movement — hold the finish point |
| Auto look at moon | Fires the V3 race ability, not the camera |
| Race V4 training | Transforms and farms to fill the meter |
| Invisible from Ken | Hides **your own** character locally; it cannot hide you from another player's Haki |
| Bounty max / skip fruit | Filters on public `leaderstats` and player names, not on their inventory |
| Tracker (moon, dealer, spy) | Reports what the server spawns; there is no moon timer to read |
| Auto store / random fruit | One attempt on enable, reported |
| Buy better fruit | Tries the top of the value list once; the dealer's stock is server-side |
| Chest hop | Hops after 90 s with no chest — a guess, not detection |
| Sea unlock (2nd / 3rd sea) | Runs the quest chain to the level gate. No script can skip the gate |

Nothing in this repo claims to read server-side state that Roblox does not
replicate. Where a feature is a guess, the row's description and the toast say
so.

---

## 7. Waypoint names to record

Travel is waypoint-based because coordinates survive updates while island names
do not. Stand at the spot, open **Teleport**, pick the matching name and press
**Save waypoint here**. The hub never invents positions.

| Name | Where |
|---|---|
| `Sea 1`, `Sea 2`, `Sea 3` | a safe spawn point on each sea |
| `Danger 1` … `Danger 6` | the danger-level bands you sail into |
| `Kitsune Island` | on the island (used by Auto Kitsune) |
| `Leviathan` | the frozen dimension entry |
| `Volcano` | Prehistoric Island's volcano |
| `Mirage Island`, `Mirage Peak`, `Blue Gear` | Mirage, for race V2/V3 |
| `Temple of Time` | the lever chamber |
| `Door Human` … `Door Draco` | each race door |
| `Trial of Strength`, `Trial of Agility`, `Trial of the King`, `Trial of Water`, `Trial of the Machine`, `Trial of Carnage`, `Trial of Flames` | each trial's entry |
| `Bartilo`, `Don Swan`, `Quest Giver`, `Blox Fruit Dealer`, `Sword Dealer`, `Raid Lab`, `Ancient One`, `Spy` | NPCs |

Missing waypoint = a toast telling you to record it. It will not wander off and
guess.

---

## 8. Layout of the source

| Part | Contents |
|---|---|
| `01-config` | identity, greyscale themes, islands, quests, bosses, boats, chips, races, trials, materials |
| `02-core` | logging, executor probe, helpers, saved settings, events |
| `03-net` | gateway discovery, adaptive argument shapes, server info, HTTP cache |
| `04-entities` | event-driven entity registry |
| `05-move` | movement, flight, noclip, boats, waypoints |
| `06-combat` | equipping, swings, skills, mastery finishing, aura |
| `07-tasks` | the task engine and every handler |
| `00-data` | the Blox Fruits reference: 116 quests, leveling route, hidden unlocks, gates, codes |
| `08-features` | the registry: all 22 pages and 161 rows |
| `09-ui` | horizontal tabs, centred stage, card maths, picker, toast, lazy pages |
| `10-extras` | ESP, screen effects, spawn, anti-AFK, webhook, GitHub data |
| `11-boot` | public API, side-effect sync, draggable OPH pill, boot restore |

`main.luau` is the loader. `tools/splice.py` copies the build and the loader into
`test.luau` so the tests always exercise the shipped artefact.

### GitHub data (opt-in, never code)

**Settings → GitHub** can fetch a JSON manifest and a data file. The data file is
parsed and type-checked against known setting keys; a mismatched `fnv1a32` is
rejected. Only `options` and `flags` can be applied — remote code execution is
deliberately absent.

```json
{
  "data": { "path": "data.json", "fnv1a32": "1a2b3c4d" }
}
```

---

## 9. Known limits

- The remote gateway is found by name. If Roblox renames it, every
  remote-driven action reports "no gateway" — local movement and ESP keep working.
- Attack speed is capped at 20/s with jitter; higher values trip server checks.
- ESP is capped at **12 boxes, repainted 5× a second**. A phone has neither the
  screen room nor the GPU headroom for 30 outlines at 10 Hz.
- Entity tracking is capped at **48 entries** and scans 700 studs, which is the
  phone budget rather than the desktop one.
- Settings persist through the executor's `writefile`. Without it, the hub runs
  with defaults and says so in the log.
- There is no keyboard path: the 54 px `OPH` pill is the only entry point, and
  it floats above the game (DisplayOrder 59, below the hub at 60) so it is
  hidden while the hub is open.
