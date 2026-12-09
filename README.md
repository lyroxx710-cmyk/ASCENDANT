# MERIDIAN

A cheat menu for any Roblox place. One file, no game pin, no config.

Chrome by [Rayfield](https://sirius.menu/rayfield), vendored at `ui/rayfield.lua`.
Rayfield ships a key gate — a window that opens before the menu, a text field,
five attempts, and the accepted key saved to disk — which is why this build uses
it over WindUI.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/meridian/v3.0.0/meridian.lua"))()
```

A key window opens first. Paste a key from `keys.txt` and the menu follows. The
key is saved, so it only asks once per executor.

## Keys

`keys.txt` holds one key per line. Lines starting with `#` are ignored.

- **Add a key** — append a line, commit. It works on the next run.
- **Revoke a key** — delete the line, commit. The saved copy on a user's disk is
  checked against the live list, so a deleted key stops working.
- **Fallback** — `MERIDIAN-DEV` is baked into the script and always accepted.
  Remove `FALLBACK_KEY` from `src/meridian.lua` before selling anything.

The list is fetched from the repo at startup. If the fetch fails the fallback
still works, so a GitHub outage does not lock everyone out.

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
- The key gate is a client-side check against a list downloaded at startup.
  Someone who unpacks the build can read the list. It stops casual sharing, not
  a determined reader. For that, put the source behind FlowAuth, which never
  ships the script until the server says yes.
- Rayfield reports usage to sirius-software-ltd unless `RAYFIELD_ANALYTICS` is
  false. This script sets it false before the library loads, so nothing is sent.

## Renaming

The name lives in one place. `src/meridian.lua`, near the top:

```lua
local BRAND = "MERIDIAN"
```

Change that string and the window title, the loading screen, the key window and
every console line follow.

## Layout

```
src/meridian.lua                           source
ui/rayfield.lua                            vendored Rayfield (190 KB)
keys.txt                                   accepted keys, one per line
tools/pack.ps1                             build: strings encrypted, deflated, XORed, base64
tools/obfuscate.ps1                        stage 1 of pack.ps1, usable on its own
releases/meridian/v<x.y.z>/meridian.lua    generated, never edit by hand
releases/manifest.json                     version, size, sha256
```

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\pack.ps1 `
    -In src\meridian.lua -Out releases\meridian\v3.0.0\meridian.lua
```

Four stages: string literals XOR-encrypted with a per-build key and comments
stripped, then raw deflate, then XOR with a second per-build key, then base64
inside a loader that carries a full Lua inflate. 40 KB of source ships at 16 KB.

The loader decrypts itself, so packing is about size and casual reading, not
secrecy. Obfuscation that actually resists a reader is FlowAuth's job.
