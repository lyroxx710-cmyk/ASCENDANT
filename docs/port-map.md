# Porting the engine off Matcha

`engine/main.lua`, 7173 lines, 99 uses of `Instance.Address`, 0 uses of
`Instance.new`. This is the map of what it does, why each part reaches for
memory, and what each becomes on an executor that can create and edit
Instances.

## The finding that makes this possible

The memory writing is not there for stealth and not because the work needs
memory. It is there because of Matcha.

`findSkinModel` (line 1513) already locates every model with the plain
Instance API — `vm:FindFirstChild(folder)`, `:GetChildren()`, `.Name`. The
models are ordinary Instances sitting in
`PlayerScripts.Assets.ViewModels.<folder>`. Nothing is hidden.

The swap then goes through memory, and `copyName` (line 1590) says why in its
own comment: Matcha's `Name` setter allocates a new string holder, and the
engine needs the *same* refcounted holder shared between two objects, or
destroying a renamed object on rejoin frees a name like `"Modules"` that
Roblox's own UI is still using — no top bar, no chat, no player list.

That problem does not exist where `inst.Name = "x"` works normally. So on a
good executor the whole `swapTwoWay` + `copyName` + undo-file machinery
collapses into two assignments, and the result the player sees is identical.

The engine gates itself on this at line 153:

```lua
if not pcall(memory_read, "int", game.Address) then
    return
end
```

which is why it loads and silently does nothing anywhere else.

## Feature map

| # | Engine part | Lines | Why memory | Instance equivalent |
|---|---|---|---|---|
| 1 | `swapTwoWay`, `copyName`, `findSlotAddress` | 1590, 1693 | Matcha's Name setter breaks the shared string holder | `model.Name = weapon`, `model.Parent = folder` |
| 2 | `findSkinModel`, `fixViewModelRoots`, `rigSkinModel` + 6 per-weapon rig fixes | 698, 1513, 1744–1856 | none, already Instance API | unchanged |
| 3 | Viewmodel ModuleScript shuffling in `applySkinSwapper` | 3196–3756 | same Name problem | same algorithm, `.Name` / `.Parent` |
| 4 | `moduleTable`, `findDictionaries`, `walkNodes`, `tableFields` — reading the game's Lua tables | 2386–2919 | Matcha has no `getgc` | `getgc(true)` / `getupvalues`, or `require` the ModuleScript |
| 5 | `writeLuaString`, `collectSoundStrings`, `applySounds`, `hookSound`, `startVolumeWatcher` | 4340–4530 | patching Lua string constants | write the table field directly once you hold the table |
| 6 | `writeImage`, `replaceStandardIcon`, `fastSyncGui` | 653, 3756, 3776 | no Instance writes in Matcha | `ImageLabel.Image = id` |
| 7 | `applySkybox`, `applyLighting`, `applyPostEffects` | 4097, 5280, 5559 | no Instance creation in Matcha | plain `Lighting` API, `Sky` / `Atmosphere` / effects |
| 8 | `startSpoof`, `patchGlyphs`, `glyphMap`, `writeStdString`, `shownText` | 4530–5280 | rewriting rendered text in memory | `TextLabel.Text = ...` |
| 9 | `applyTracersEffect`, `applyNoHandsEffect` | 5611, 5959 | property writes | property writes through the API |
| 10 | `applyCustomWraps`, `syncSkinData`, `readWrapPairs`, `applyCosmetics`, `showOnlyVariant` | 2932–3087, 3946, 6135–6912 | mixture of 1 and 4 | combination of the two above |
| 11 | `Delta.*` snapshot / plan / restore / prepare, `loadUndo` / `saveUndo` | 518, 1570, 6912–7037 | undo of raw memory writes | undo of Instance moves: keep the originals parked, put them back |
| 12 | `verifyOffsets`, `checkImgOffset`, struct offset discovery | 436, 672 | finding struct layout per Roblox build | **deleted** — nothing to find |

Section 12 is the one part that disappears instead of being ported. Roughly
900 lines of the engine exist only to work out where Roblox moved its struct
fields this week. On the Instance path there are no offsets.

## Shape of the port

Two back ends behind one interface, chosen at load:

- **instance** — any executor with `Instance.new` and writable properties.
  The default where it is available, because it does not break when Roblox
  changes a struct.
- **memory** — the current engine, used when `memory_read` and
  `Instance.Address` are both there and the instance path is refused.

The config format, the feature set and what the player sees stay identical.
The engine is not made worse for good executors: on the instance path the
offset hunting, the undo file and the string-holder bookkeeping are all gone,
which is less code and fewer ways to fail.

## The config contract, read out of the engine

This is the whole surface the port has to honour. Taken from the section
dispatch at `engine/main.lua:3345` and `parseConfigLine` at 2357.

A header is `[Something]`. The name is lowered and matched by **substring**,
in this order, first match wins:

| Test on the lowered header | Section |
|---|---|
| `customwrap<N>` (N is one digit) | customwrap, slot N |
| contains `health` | healthbar |
| contains `button` | buttons |
| contains `wrap` | wraps |
| contains `sky` | skybox |
| contains `light` | lighting |
| contains `finisher` | finishers |
| contains `charm` | charms |
| contains `sound` | sounds |
| contains `spoof` | spoof |
| contains `tracer` | tracers |
| contains `hand` | nohands |
| exactly `scope` | scope |
| contains `skin` | skins |
| anything else | other, ignored |

Before any header the section is **skins**.

Line parsing:

- A line is dropped when it is empty, starts with `--` or `#`, or is exactly
  `return {` or `}`.
- The separator is the first `=` **or** `:`.
- A trailing `,` or `;` is stripped from the value.
- Both sides are then unwrapped of `["..."]`, `['...']`, `[...]`, and of
  surrounding `"` or `'`, then trimmed.
- In **skins**, a line matching `W | Owned > Target` is a swap, and is only
  kept when all three are non-empty and `Owned ~= Target`.
- In **finishers** and **charms** a pair is only kept when `owned ~= target`.
- Every other section lowercases the key and keeps the value as written.

Ordering the engine depends on: plain `Weapon=Skin` jobs are queued first and
the `W | Owned > Target` swaps are appended after them, so the swaps resolve
last. The port has to keep that order or a config that equips and swaps the
same skin stops working.

Conflict rule: one model can only be the target of one line. The engine marks
both sides of every applied pair in `touched` and skips a later line that
reuses either, recording it in `skippedConflicts`.

## Order of work

1. Core: config parsing, skin equips, skin swaps, the ModuleScript shuffle,
   undo. This is what makes a picked skin show up.
2. Cosmetics: wraps, finishers, charms, custom wraps.
3. World: skybox, lighting, post effects.
4. HUD and audio: sounds, tracers, no hands, health bar, buttons, scope.
5. Spoof: name, card, glyphs.

Each stage is runnable on its own; the later ones gate themselves off and say
so until they land.
