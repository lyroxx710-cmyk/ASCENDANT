# ASCENDANT

Cosmetics window for Roblox shooters. First module: RIVALS.

Writes `rivals_config.lua`, stages picks, and runs the game's changer engine
with a CRC pin. Client-side only — nobody else sees the result.

The window is [Fluent-modded](https://github.com/StyearX/Fluent-modded) by
StyearX, vendored at `ui/fluent.lua` so this repo never reaches into somebody
else's tree at run time. The skin browser is ours: no library ships a grid of
pictures, and a skin changer without pictures is a list of names.

## Layout

```
src/ASCENDANT.lua              clean source
ui/fluent.lua                  vendored Fluent-modded, single-file build
engine/main.lua                the changer engine, CRC pinned to 6432b2f1
tools/obfuscate.ps1            build: string encryption, comment strip, whole-file wrap
releases/manifest.json         version, size, sha256
releases/v<x.y.z>/             generated, never edit by hand
```

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\obfuscate.ps1 `
    -In src\ASCENDANT.lua -Out releases\v3.0.0\ASCENDANT.lua -Wrap
```

Three stages. Strings are XOR-encrypted with a per-build key. Comments go.
Then the whole file is cut into 8 KiB chunks, each byte reversed inside its
chunk and XORed with `(key + position * 7) mod 256`, written as decimal escapes.
No identifier, keyword or string survives in the shipped file — it is a byte
blob and a decoder. A build-time checksum refuses to run if any byte is edited.

## Publish

```bash
git tag v3.0.0
git push origin v3.0.0
```

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/latest/ASCENDANT.lua"))()
```

Right Shift shows and hides the window. Everything on disk:

```
rivals_config.lua              the engine's config, untouched format
rivals_config.backup.lua       previous save
ascendant_settings.txt         your toggles
ascendant_history.txt          last 10 configs
ascendant_crash.txt            which engine step died, if one did
ascendant_img/                 downloaded skin thumbnails
```
