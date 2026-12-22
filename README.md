# AutoGrind Hub — Blox Fruits

Standalone Blox Fruits autogrind with a Redz Hub-style tabbed panel, packaged as a GitHub repo you can load with one `loadstring`.

The code is original. It is not a copy of Redz Hub, Banana Hub or any other hub; the tab layout and toggle names follow the familiar hub style. The Redz Hub and Banana Hub sources on GitHub are currently empty, 404 or obfuscated, so a verbatim copy was not possible.

## Files

| File | Purpose |
| --- | --- |
| `main.lua` | The whole script: quest data (Lv 1–2800, all 3 seas), farm engines, tabbed GUI, loader-safe (no external libraries). |
| `loader.lua` | One-line raw GitHub loader. |
| `README.md` | This file. |

## Use it

### 1. Put it on GitHub

```bash
cd bloxfruits-autogrind
git init
git add main.lua loader.lua README.md
git commit -m "AutoGrind Hub v2.1.0"
git branch -M main
git remote add origin https://github.com/selcouthhh/bloxfruits-autogrind.git
git push -u origin main
```

Use a **public** repo, or the raw URL will 404. If you rename the repo, update the URL in `loader.lua`.

### 2. Load it

`loader.lua` already points at the raw URL:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/selcouthhh/bloxfruits-autogrind/main/main.lua"))()
```

Join Blox Fruits, paste that line into your executor, execute.

### Without GitHub

Paste the entire contents of `main.lua` into the executor and execute. Same script, no HTTP call.

## Panel

| Tab | Controls |
| --- | --- |
| **Main** | Status readout (Level / Beli / Fragments / Quest / Target / Status), Auto Farm Level, Bring Mob, Auto Haki, Auto Skills, Auto Attack, Stop, Server Hop |
| **Farm** | Auto Farm Nearest, Auto Farm Chest, Auto Equip, Bring Mob Range slider (100–600 studs), Teleport Speed slider (200–1500 studs/s), Weapon box |
| **Sea** | Auto Leviathan, Auto Open Leviathan Gate, Spy status line, Check Spy Status, Bribe Spy (6,000 fragments) |
| **Teleport** | First Sea, Second Sea (Lv 700+), Third Sea (Lv 1500+), Teleport to Quest Giver |
| **Settings** | Toggle keybind for Auto Farm Level (default `F`, blank = off), Unload Script |

Header drags to move; `-` collapses to the header; `X` unloads. Re-executing the script unloads the previous instance first.

## What each feature does

- **Auto Farm Level** — picks the quest bracket for your level and team (Lv 1–9 uses `Pirates`/`Marines`, any unchosen team farms Bandits), abandons a wrong active quest, travels to the quest giver, calls `CommF_:InvokeServer("StartQuest", quest, idx)`, teleports above the matching mob, attacks, repeats. Quest data covers Lv 1–2800 across First/Second/Third Sea.
- **Auto Farm Nearest** — ignores quests, fights the closest alive enemy in `workspace.Enemies`. Mutually exclusive with the other Sea/Farm modes.
- **Auto Farm Chest** — collects the nearest enabled chest from `CollectionService:GetTagged("_ChestTagged")`, skipping chests with `IsDisabled == true`. Mutually exclusive with the other Sea/Farm modes.
- **Auto Leviathan** — Banana Hub-style sea-event autofarm. Scans `workspace.SeaBeasts` and `workspace.Enemies` for a `Leviathan*` model with `Health > 0` (or Humanoid health, or no health object exposed), targets its `Leviathan Segment` part (falls back to `HumanoidRootPart`, then any part named `*Segment*`), teleports 18 studs above it, and attacks with clicks + skills until every segment is gone. Mutually exclusive with Auto Farm Level / Nearest / Chest.
- **Auto Open Leviathan Gate** — helper used by Auto Leviathan while no Leviathan is alive: if `workspace.Map.LeviathanGate` exists, teleports to it and calls `CommF_:InvokeServer("OpenLeviathanGate")` at most once every 2 s. Off by default; a spawned Leviathan always takes priority.
- **Check Spy Status** — calls `CommF_:InvokeServer("InfoLeviathan", "1")` and writes the returned value to the Spy status line.
- **Bribe Spy (6,000 fragments)** — calls `CommF_:InvokeServer("InfoLeviathan", "2")`. Spends your fragments, so it is a button, not a toggle.
- **Bring Mob** — magnet for same-name enemies within **Bring Mob Range** of the player: resizes their root to 45³, sets `CanCollide = false`, moves them to the anchor, sets Humanoid state 14 (Physics), raises `SimulationRadius` to `math.huge`. Capped at 40 mobs per tick.
- **Auto Haki** — fires `CommF_:InvokeServer("Buso")` when `HasBuso` is missing and `CommE:FireServer("Ken", true)`, at most once every 1.5 s.
- **Auto Skills** — sends `Z X C V` for tools with `ToolTip == "Blox Fruit"`, otherwise `Z X`, at most once every 0.35 s.
- **Auto Attack** — left-click via `VirtualUser` each farm step.
- **Auto Equip** — equips `Weapon` if the exact tool name is found in the backpack, else the first `Tool` in the backpack.
- **Teleport to Sea** — calls `CommF_:InvokeServer("TravelMain")` / `"TravelDressrosa"` / `"TravelZou"` after stopping all farm modes.
- **Teleport to Quest Giver** — moves your root to the current bracket's quest giver CFrame.
- **Server Hop** — queries `games.roblox.com/v1/games/{PlaceId}/servers/Public`, teleports to the first joinable server that is not the current one.
- **Toggle keybind** — keyboard key from Settings toggles Auto Farm Level (`gameProcessed` presses are ignored).
- **Anti-AFK** — `LocalPlayer.Idled` triggers `VirtualUser:ClickButton2`.

## Executor requirements

The executor must expose:

- `VirtualUser` and `VirtualInputManager` for clicks and skill keys
- `sethiddenproperty` for the magnet `SimulationRadius`
- `gethui` (falls back to `CoreGui`) and `game:HttpGet` for the loader
- `CollectionService` (always present in Roblox) for chest tags

## Verification

- `luau-compile --null main.lua` — passes (Luau bytecode compiles clean).
- Mocked-Roblox harness (`luau` CLI with mocked services, remotes, enemies, chests, sea beasts, TweenService, UserInputService): **138/138 checks pass** — five tabs/pages, every toggle, minimize/restore, Auto Farm Level full loop (StartQuest args, teleport, click/skills, autoequip, magnet pull/resize, far-mob isolation, quest rollover, Stop), Auto Attack and Auto Equip gating, weapon box trim/fallback, keybind on/off/ignored/invalid, both sliders and drag release, Auto Farm Nearest (target selection, anchor pull, handover, empty field, range threshold at 100 vs 480), Auto Farm Chest (enabled/disabled selection, next chest, none available), Auto Leviathan (mutual exclusion, waiting for spawn, segment targeting + 18-stud offset, HP readout and formatting, segment death, gate teleport, `OpenLeviathanGate` call + 2 s cooldown, Leviathan-over-gate priority, spy buttons `InfoLeviathan 1/2` + spy status line), sea travel commands, quest giver teleport at Lv 1 and Lv 2500, server hop empty list, Unload (GUI destroyed, all threads end).
- **Not tested against live Blox Fruits.** Remote names/arguments come from readable community sources (`QuestCheck`, CuongHub dumps); if a game update changes a remote, the affected feature fails in `pcall` and surfaces in the Status line instead of crashing the script.

## Notes

- Clicking attack relies on your executor's `VirtualUser`; some executors throttle it.
- Chest collection assumes the game's `_ChestTagged` CollectionService tag; if chests stop being tagged, the Status line reads `Chest: none available`.
- Sea travel is subject to the game's own unlock checks; the buttons only send the travel remote.
- Auto Leviathan attacks `workspace.SeaBeasts.Leviathan` (its `Leviathan Segment` / `Health` children), as used by readable community scripts; it does not sail a boat, complete the Leviathan cutscene, harpoon the Leviathan Heart, or deliver it to Tiki Outpost (that needs the Beast Hunter boat and is manual). If the game renames the model/segment, the Status line stays on `Leviathan: waiting for spawn` and the finder in `findLeviathan` is the one place to update.
- `Auto Open Leviathan Gate` and the spy requests (`InfoLeviathan 1/2`) are based on the same community dumps; the game decides whether the gate opens / bribe succeeds, and the script only reports the result.
- The script does not bypass Hyperion or build an executor.
- Using automation scripts can get your account banned. Use on an account you can afford to lose.
