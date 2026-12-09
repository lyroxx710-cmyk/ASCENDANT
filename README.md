# MERIDIAN

A glass cheat menu for any Roblox place. One file, no game pin, no config.

Chrome by [WindUI](https://github.com/Footagesus/WindUI), vendored at
`ui/windui.lua`. WindUI draws with frames and transparency only — no BlurEffect
in Lighting, no model in the Workspace — so hiding the window leaves nothing
behind.

**There is no key system in the script.** Authentication is
[FlowAuth](https://flowauth.net)'s job: the loader checks the key on their
server and only then sends this file to the executor. A gate inside the script
would be a second prompt for the same key.

## Load

While the source is served straight from this repo:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/meridian/v3.1.0/meridian.lua"))()
```

Once FlowAuth is set up, that URL is replaced by their loader and this one stops
being handed out.

## FlowAuth

1. `flowauth.net` → create a project.
2. Upload `src/meridian.lua` — the raw source, not the packed build. FlowAuth
   applies its own protection.
3. Generate keys in the dashboard. Set expiry, HWID lock, gateway.
4. Copy the loader and hand that out instead of the URL above.

The loader takes the key as an argument:

```lua
loadstring(game:HttpGet("https://flowauth.net/v1/loaders/HASH.lua"))("KEY_DO_USUARIO")
```

## What it does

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
- The script fetches `ui/windui.lua` from this repo at startup. If that URL is
  gone the window never appears. FlowAuth does not mirror it.

## Renaming

The name lives in one place. `src/meridian.lua`, near the top:

```lua
local BRAND = "MERIDIAN"
```

Change that string and the window title, the loading text, the settings folder
and every console line follow.

## Layout

```
src/meridian.lua                           source, goes into FlowAuth
src/universal.lua                          previous name, kept for history
ui/windui.lua                              vendored WindUI (274 KB)
tools/pack.ps1                             build: strings encrypted, deflated, XORed, base64
tools/obfuscate.ps1                        stage 1 of pack.ps1, usable on its own
releases/meridian/v<x.y.z>/meridian.lua    generated, never edit by hand
releases/manifest.json                     version, size, sha256
```

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\pack.ps1 `
    -In src\meridian.lua -Out releases\meridian\v3.1.0\meridian.lua
```

Four stages: string literals XOR-encrypted with a per-build key and comments
stripped, then raw deflate, then XOR with a second per-build key, then base64
inside a loader that carries a full Lua inflate. 40 KB of source ships at 16 KB.

The loader decrypts itself, so packing is about size and casual reading, not
secrecy. FlowAuth is what actually keeps the source off a reader's disk.
