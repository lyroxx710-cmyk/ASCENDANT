# ASCENDANT

Cosmetics window for Roblox shooters. First module: RIVALS.

Writes `rivals_config.lua`, stages picks, and runs the game's changer engine
with a CRC pin. Client-side only — nobody else sees the result.

## Layout

```
src/ASCENDANT.lua              clean source
tools/obfuscate.ps1            build: string encryption + comment strip
releases/manifest.json         version, size, sha256
releases/v<x.y.z>/             generated, never edit by hand
```

## Publish

```bash
git tag v1.0.0
git push origin v1.0.0
```

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/releases/latest/ASCENDANT.lua"))()
```