# PRISM-RIVALS

Drawn cosmetics window for RIVALS. Writes `rivals_config.lua`, stages picks,
and runs the skin changer engine with a pinned CRC.

## Layout

```
src/PRISM.lua                  clean source, edit this
tools/obfuscate.ps1            build: string encryption + comment strip
releases/manifest.json         written by the workflow
releases/<tag>/PRISM.lua       generated, never edit by hand
.github/workflows/release.yml  build on tag
```

## Publish a version

```bash
git tag v5.17.1
git push origin v5.17.1
```

The workflow obfuscates, writes `releases/v5.17.1/PRISM.lua`, updates
`releases/manifest.json`, commits, and attaches the file to a release.

## Load

```lua
local BASE = "https://raw.githubusercontent.com/lyroxx710-cmyk/PRISM-RIVALS/main/"
```

Then use the manifest loader from `docs` / the release notes.

## Build locally

```powershell
.\tools\obfuscate.ps1 -In src\PRISM.lua -Out releases\v5.17.1\PRISM.lua
```

Requires PowerShell 7. `luau`, `lua` or `luajit` on PATH enables the syntax
check.

## What obfuscation does and does not do

It encrypts every short string literal so URLs, global names and config section
names do not appear in the published file. It does not touch code structure:
function names, control flow and local variable names remain visible.

That is tier 1. A VM obfuscator (Moonsec, Luraph) is the only thing that
resists `getscriptclosure` on the returned chunk.
