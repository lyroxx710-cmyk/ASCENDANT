# ETHERIUM

Cosmetics window for Roblox shooters. First module: RIVALS.

Writes `rivals_config.lua`, stages picks, and runs the game's changer engine
with a CRC pin. Client-side only — nobody else sees the result.

The interface is [Cascade](https://github.com/cascadeui/Cascade) by biggaboy212
(Luau, MIT), vendored at `ui/cascade.lua` so this repo never reaches into
somebody else's tree at run time. Cascade is built on macOS Sequoia: traffic-light
window controls, a translucent sidebar, native switches, pull-down menus and
SF Symbol iconography.

The skin browser is ours, registered as a Cascade component — so it inherits the
live theme, the accent colour and the corner language instead of carrying a
palette of its own.

## Layout

```
src/ETHERIUM.lua               clean source
ui/cascade.lua                 vendored Cascade v1.4.0, single-file build (MIT)
engine/main.lua                the changer engine, CRC pinned to 6432b2f1
tools/obfuscate.ps1            build: string encryption, comment strip, whole-file wrap
releases/manifest.json         version, size, sha256
releases/v<x.y.z>/             generated, never edit by hand
```

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\obfuscate.ps1 `
    -In src\ETHERIUM.lua -Out releases\v4.0.0\ETHERIUM.lua -Wrap
```

Three stages. Strings are XOR-encrypted with a per-build key. Comments go.
Then the whole file is cut into 8 KiB chunks, each byte reversed inside its
chunk and XORed with `(key + position * 7) mod 256`, written as decimal escapes.
No identifier, keyword or string survives in the shipped file — it is a byte
blob and a decoder. A build-time checksum refuses to run if any byte is edited.

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/latest/ETHERIUM.lua"))()
```

Right shift shows and hides the window. Everything on disk:

```
rivals_config.lua              the engine's config, untouched format
rivals_config.backup.lua       previous save
etherium_settings.txt          theme, accent, toggles
etherium_history.txt           last 10 configs
etherium_crash.txt             which engine step died, if one did
etherium_img/                  downloaded skin thumbnails
```

## Config format

Fixed by the engine, not by this window:

```
Weapon=Skin                   equip a skin
Weapon | Owned > Target       render one skin as another
[Skybox]                      one section per extra
Preset=galaxy
```

## Credits

- [Cascade](https://github.com/cascadeui/Cascade) — biggaboy212, MIT
- RIVALS skin catalog data — martinikaws.github.io/rivals-skins
