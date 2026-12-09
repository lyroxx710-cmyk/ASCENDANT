# MERIDIAN

A glass cheat menu for any Roblox place, delivered through
[FlowAuth](https://flowauth.net).

Two files:

- `src/gate.lua` — the key screen. This is what you hand out.
- `src/meridian.lua` — the menu. This is what you upload to FlowAuth.

## Why it is two files

FlowAuth does not hand the script over until the key passes. Read their loader:
it carries a single-use launch ticket, downloads the runtime, and calls
`runtime(credential)`. The key check lives inside that runtime, server side.
Nothing on the client can ask "is this key valid?" and get an answer, because
the protected script does not exist on the machine yet.

So the gate cannot validate anything itself. It collects the key, calls the
FlowAuth loader with the key as the argument, and reports whatever comes back.
A rejected key raises inside the loader; the gate catches it and shows the
message. A valid key runs MERIDIAN and the panel disappears.

```
gate.lua  ──asks for key──►  FlowAuth loader  ──checks server side──►  meridian.lua
```

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/gate/v1.0.0/gate.lua"))()
```

The panel saves the key to `meridian_key.txt` and tries it once on the next
launch, so it only appears on a new machine.

## Setting it up

1. **flowauth.net** → create the project.
2. Upload `src/meridian.lua` — raw source, not the packed build.
3. Copy the loader hash from the dashboard.
4. Paste it into `LOADER_URL` at the top of `src/gate.lua`.
5. Create keys in the dashboard. Hand out the gate loadstring above.

If the dashboard lets you enable a key UI or a hosted gate, ignore it: the gate
in this repo already does that job, and two prompts for the same key is worse
than one.

## Changing the loader

`src/gate.lua`, near the top:

```lua
local LOADER_URL = "https://flowauth.net/v1/loaders/<HASH>.lua"
```

One line. It is the only place the project is named.

## What the menu does

**Visuals** — ESP box tinted by team, fill, health bar, health text, name,
distance, held tool, tracer, skeleton from every Motor6D joint, chams through
walls, visible-only raycast, range up to 3000, team check.

**Aim** — camera lock with configurable smoothing, FOV ring, target part,
velocity prediction, line of sight, team check, six hold keys.

**Hitbox** — resizes the target's part on your client. Appearance is Visible
(neon red, transparent 0.35), Invisible, or Original. Restores size, colour,
material, transparency and collision on demand.

## What is honest about it

- ESP, skeleton, chams and the FOV ring are client-side. They always work.
- Aim moves your own camera. Whether the shot lands is the game's call.
- Hitbox resize is client-side geometry. Your raycasts hit the bigger part; the
  server accepts it only if it trusts your hit report. Places that re-validate
  will ignore it.
- The menu fetches `ui/windui.lua` from this repo at startup. FlowAuth does not
  mirror it, so keep that path alive.
- The gate is a real gate only because FlowAuth is. The script behind it is
  never on the machine before the key passes.

## Layout

```
src/gate.lua                               key screen, hand this out
src/meridian.lua                           menu source, upload to FlowAuth
src/universal.lua                          previous name, kept for history
ui/windui.lua                              vendored WindUI (274 KB)
tools/pack.ps1                             strings encrypted, deflated, XORed, base64
tools/obfuscate.ps1                        stage 1 of pack.ps1
releases/gate/v<x.y.z>/gate.lua            generated, never edit by hand
releases/meridian/v<x.y.z>/meridian.lua    generated reference build
releases/manifest.json                     version, size, sha256
```

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\pack.ps1 `
    -In src\gate.lua -Out releases\gate\v1.0.0\gate.lua
```

Four stages: string literals XOR-encrypted with a per-build key and comments
stripped, then raw deflate, then XOR with a second per-build key, then base64
inside a loader that carries a full Lua inflate. 17 KB ships at 9.5 KB.
