# UNIVERSAL

A glass cheat menu for any Roblox place. One file, no game pin, no config.

Built on [WindUI](https://github.com/Footagesus/WindUI), vendored at
`ui/windui.lua` so the script never depends on GitHub at runtime.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/universal/v2.1.0/universal.lua"))()
```

The floating pill opens and closes the window. It is draggable.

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

## Renaming

The name lives in one place. `src/universal.lua`, near the top:

```lua
local BRAND = "UNIVERSAL"
```

Change that string and the window title, the floating pill, the settings folder
and every console line follow.

## Layout

```
src/universal.lua                          source
ui/windui.lua                              vendored WindUI (274 KB)
tools/obfuscate.ps1                        build: string encryption, comment strip, whole-file wrap
releases/universal/v<x.y.z>/universal.lua  generated, never edit by hand
releases/manifest.json                     version, size, sha256
```

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\obfuscate.ps1 `
    -In src\universal.lua -Out releases\universal\v2.1.0\universal.lua -Wrap
```

Three stages: strings XOR-encrypted with a per-build key, comments stripped,
then the whole file cut into 8 KiB chunks with each byte reversed inside its
chunk and XORed with `(key + position * 7) mod 256`, written as decimal escapes.
A build-time checksum refuses to run if any byte is edited.
