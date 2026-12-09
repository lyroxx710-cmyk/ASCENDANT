# MERIDIAN

A glass cheat menu for any Roblox place, delivered through
[FlowAuth](https://flowauth.net).

One file: `src/meridian.lua`. Upload it to FlowAuth, publish, hand out the
loader FlowAuth gives you. There is no public build in this repo on purpose — a
URL that served the menu without a key would make the whole setup pointless.

## How the key screen works

The first statement in `src/meridian.lua` is a `flow_init` block. Per FlowAuth's
In-script API docs:

> `flow_init` runs before FlowAuth checks the key, so you can show your own key
> box and return what the player typed. It must be the first statement, or
> follow `flow_preinit` immediately. FlowAuth cuts it out, protects it
> separately and runs it before authentication; the rest of your script stays
> locked until the key is accepted.

So the panel is not a separate gate script and there is no second prompt. The
flow is:

```
loader runs -> flow_init panel asks for the key -> returns it
            -> FlowAuth checks it server side
            -> accepted: the rest of meridian.lua runs
            -> rejected: the run is cancelled
```

The block receives `currentKey`, which is whatever the loader was called with.
A key already passed there, or a key saved in `meridian_key.txt`, returns
immediately and the panel never appears.

### Why there are two key files

`flow_init` runs before the check, so it cannot know whether the key it just
collected is valid. Writing it straight to `meridian_key.txt` would make a bad
key stick: the next run would auto-return it and the panel would never appear
again, leaving no way to fix it.

So the panel writes `meridian_key.pending.txt`. Only the code below the
`flow_init` block promotes pending to trusted, and that code runs solely after
FlowAuth accepts the key. A refused run leaves the pending file alone and the
panel comes back next time.

### The block is public

FlowAuth serves `flow_init` as readable code, before any check. Anyone can read
it. That is why it holds the key panel and nothing else: no secrets, no paid
logic, and no variables from the rest of the file, because at that moment none
of them exist.

## What FlowAuth gives the script after authentication

Set as globals before the script starts, names matching Luarmor:

| variable | value |
|---|---|
| `LRM_KeyTier` | `"premium"`, `"free"`, or `"keyless"` |
| `LRM_IsUserPremium` | `true` for any valid key |
| `LRM_SecondsLeft` | seconds until expiry, `math.huge` for lifetime |
| `LRM_UserNote` | the key's note |
| `LRM_LinkedDiscordID` | Discord ID the key was redeemed by, or `"0"` |
| `LRM_TotalExecutions` | recent successful runs with this key |
| `LRM_ScriptName`, `LRM_ScriptVersion` | script name and publish version |

The Settings tab reads all of these. They cannot be faked: in a FlowAuth-obfuscated
script they come from a signed server answer.

## Setting it up

1. **flowauth.net** → create the project.
2. Upload `src/meridian.lua` — raw source. FlowAuth applies its own protection.
3. Publish, copy the loader from the script's card.
4. Create keys in the dashboard.
5. Hand out the loader.

Letting FlowAuth show its own key prompt instead of this one: delete the
`flow_init` block. Everything below it still works.

## Config

Two things to change, both at the top of `src/meridian.lua`:

```lua
local GET_KEY_URL = ""              -- your /reward/<project-hash> link, or leave ""
local KEYSETTINGS = ...             -- not present
```

`GET_KEY_URL` empty means the "pegar uma key" button is not drawn. FlowAuth's
`FlowAuth:GetKeyLink()` is tried first and this is the fallback.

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
- `src/meridian.lua` only runs through FlowAuth. Loaded raw it dies on line 38:
  `flow_init` does not exist outside their runtime.

## Layout

```
src/meridian.lua          the upload. flow_init panel + menu
ui/windui.lua             vendored WindUI (274 KB)
releases/manifest.json    upload target, version, size
releases/universal/       pre-FlowAuth builds, kept for history
tools/pack.ps1            packer, unused while FlowAuth is the delivery path
tools/obfuscate.ps1       stage 1 of pack.ps1
```
