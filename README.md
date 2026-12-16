# Legacy grounds (FC27)

Rojo-synced Roblox place for an **FC27-style football grounds** prototype — pitch, goals, and a kickable ball. Edit Luau in this repo; Rojo syncs into Roblox Studio.

## What’s in the prototype

| Piece | Behavior |
| --- | --- |
| Grass pitch + markings | Center circle, halfway line, penalty boxes, touch/goal lines |
| Goals | Posts, crossbar, simple net volume at both ends |
| Ball | Physics ball at midfield; **E** / ProximityPrompt to kick; **R** to reset |
| Spawn | On the pitch, facing play |

This is a **starter shell**, not a full match engine (no teams, score UI, or AI yet).

## Prerequisites (Windows-friendly)

1. **[Roblox Studio](https://create.roblox.com/)** installed and logged in.
2. **[Rojo](https://rojo.space/docs/v7/getting-started/installation/)** — pick one:
   - **Aftman (recommended):** install [Aftman](https://github.com/LPGhatguy/aftman), then in this folder run:
     ```bat
     aftman install
     ```
     That installs the Rojo version pinned in `aftman.toml`.
   - **Or** download the Rojo binary / `cargo install rojo` and ensure `rojo` is on your `PATH`.
3. **Rojo Roblox Studio plugin** (same major version as the CLI, e.g. 7.x):
   - From [Rojo releases](https://github.com/rojo-rbx/rojo/releases), install the `.rbxm` plugin into Studio, **or**
   - In Studio: **Plugins → Manage Plugins** and install Rojo from the Creator Store if available.

## First sync into Studio

Open a terminal in this repo folder (`fc27-grounds`):

```bat
rojo serve
```

You should see something like `Rojo server listening on port 34872`.

Then in **Roblox Studio**:

1. **File → New** (empty baseplate is fine; Rojo will drive the DataModel).
2. Open the **Rojo** plugin panel.
3. Confirm host `localhost` and port `34872` (defaults).
4. Click **Connect**.
5. Press **Play** (F5). Walk with **WASD**, approach the white ball, press **E** (or use the on-screen Kick prompt). **R** resets the ball to center.

Hint text at the bottom of the screen confirms controls.

### Optional: build a place file

```bat
rojo build -o LegacyGrounds.rbxlx
```

Open `LegacyGrounds.rbxlx` in Studio. Prefer `rojo serve` while iterating so saves on disk sync live.

## Project layout

```
default.project.json   Rojo tree → DataModel mapping
aftman.toml            Pins Rojo version
src/
  server/              Builds pitch, goals, ball; handles kick/reset
  client/              E / R shortcuts + on-screen hint
  shared/              Constants + remote names
```

| Edit this… | To change… |
| --- | --- |
| `src/shared/Constants.luau` | Pitch size, goal size, kick strength |
| `src/server/PitchBuilder.luau` | How the grounds are built |
| `src/server/init.server.luau` | Kick rules, spawn walk speed |
| `src/client/init.client.luau` | Input / HUD hint |

## Iterate from git

1. Pull / edit Luau files in your editor.
2. Keep `rojo serve` running and the Studio plugin **Connected**.
3. Rojo pushes changes into Studio; start a new Play session if a script was already running.
4. Commit and push when you’re happy.

No secrets, API keys, or third-party game services are required for this scaffold.

## Troubleshooting

| Problem | Try |
| --- | --- |
| Plugin won’t connect | Confirm `rojo serve` is running; port matches; Windows Firewall allows local Rojo |
| Scripts missing in Studio | Check `default.project.json` paths; reconnect the plugin |
| Ball won’t kick | Stand closer; use **E** or the ProximityPrompt; check Output for `[Legacy grounds]` prints |
| `rojo` not found | Run `aftman install`, or add Rojo to your PATH, then reopen the terminal |

## License / credit

Built for Ulises Lopez — Legacy grounds / FC27 grounds exploration.
