-- Rivals skin changer -- Instance back end
-- v1.0.0
--
-- The same engine, without memory.
--
-- engine/main.lua swaps models by rewriting Parent and NameContainer pointers
-- in process memory, 99 uses of Instance.Address, and gates itself at its line
-- 153 on memory_read. That is a Matcha workaround, not a requirement of the
-- job: findSkinModel already locates every model through the plain Instance
-- API, and copyName's own comment says the swap goes through memory because
-- Matcha's Name setter allocates a new string holder instead of sharing the
-- refcounted one, which frees a name like "Modules" out from under Roblox's
-- own UI on a rejoin.
--
-- Where inst.Name works normally that problem does not exist, so the whole
-- swapTwoWay + copyName + undo-file machinery is two assignments and a table
-- of what to put back. The ~900 lines of struct-offset discovery are gone,
-- because there are no offsets here.
--
-- Config format, section matching, line parsing, job ordering and the
-- one-model-one-line conflict rule are identical to main.lua; they were read
-- out of it rather than reinvented. docs/port-map.md records where.
--
-- Stage 1 covers the skins half: equips, owned-skin swaps, the viewmodel
-- ModuleScript shuffle, throwables, projectiles, spear tightropes and the misc
-- effect folders. The other sections of the config are parsed and counted, and
-- reported as not yet applied rather than silently ignored.

local VERSION = "1.0.0"
local RIVALS_GAME_ID = 6035872082

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local G = (type(getgenv) == "function") and getgenv() or _G

if tonumber(game.GameId) ~= RIVALS_GAME_ID then
    warn("[RSC instance] not RIVALS, nothing to do")
    return
end
if not game:IsLoaded() then game.Loaded:Wait() end

-- ---------------------------------------------------------------------------
-- asset folders, the same ones main.lua takes at its lines 242-247
-- ---------------------------------------------------------------------------

local PS = LP:WaitForChild("PlayerScripts", 30)
local A  = PS and PS:WaitForChild("Assets", 30)
local vm = A and A:WaitForChild("ViewModels", 30)
local wf = vm and vm:WaitForChild("Weapons", 30)
local mi = A and A:FindFirstChild("Misc")
local tf = A and A:FindFirstChild("Throwables")
local pf = A and A:FindFirstChild("Projectiles")
local stf = A and A:FindFirstChild("SpearTightropes")

local vmMods = PS and PS:FindFirstChild("Modules")
vmMods = vmMods and vmMods:FindFirstChild("ViewModels")

if not wf then
    warn("[RSC instance] ViewModels.Weapons never arrived - join a match")
    return
end

-- main.lua waits for the folders to stop growing before it touches anything.
local function waitForAssets()
    local lastWf, lastVm = -1, -1
    for _ = 1, 20 do
        local wfCount = #wf:GetChildren()
        local vmCount = 0
        for _, folder in ipairs(vm:GetChildren()) do
            vmCount = vmCount + 1 + #folder:GetChildren()
        end
        if wfCount == lastWf and vmCount == lastVm then break end
        lastWf, lastVm = wfCount, vmCount
        task.wait(0.3)
    end
end
waitForAssets()

-- ---------------------------------------------------------------------------
-- identity
--
-- The GUI used to key a run on wf.Address. There is no address here, so the
-- folder's identity is its debug id where the executor offers one and its
-- tostring otherwise; both are stable for the life of the folder and change
-- when the server does, which is all the key is for.
-- ---------------------------------------------------------------------------

local function folderKey(inst)
    if not inst then return nil end
    local ok, id = pcall(function() return inst:GetDebugId(16) end)
    if ok and type(id) == "string" and id ~= "" then return "dbg:" .. id end
    return "ref:" .. tostring(inst)
end

local WF_KEY = folderKey(wf)
local SERVER_KEY = tostring(game.JobId) .. ":" .. tostring(WF_KEY)

-- ---------------------------------------------------------------------------
-- undo
--
-- Every rename is recorded against the Instance itself. Re-running restores
-- the previous run before applying the new one, which is what main.lua's undo
-- file does across a Matcha restart; here the session table is enough, because
-- a rejoin rebuilds the folders anyway and nothing was written to disk.
-- ---------------------------------------------------------------------------

local Session = G.__RSC_INSTANCE_SESSION
if type(Session) ~= "table" or Session.key ~= SERVER_KEY then
    Session = { key = SERVER_KEY, renames = {}, moves = {} }
    G.__RSC_INSTANCE_SESSION = Session
end

local function recordName(inst)
    for _, entry in ipairs(Session.renames) do
        if entry.inst == inst then return end
    end
    Session.renames[#Session.renames + 1] = { inst = inst, name = inst.Name }
end

local function recordMove(inst)
    for _, entry in ipairs(Session.moves) do
        if entry.inst == inst then return end
    end
    Session.moves[#Session.moves + 1] = { inst = inst, parent = inst.Parent }
end

local function restoreSession()
    local restored = 0
    for i = #Session.moves, 1, -1 do
        local entry = Session.moves[i]
        local ok = pcall(function()
            if entry.inst and entry.inst.Parent ~= entry.parent then
                entry.inst.Parent = entry.parent
            end
        end)
        if ok then restored = restored + 1 end
    end
    for i = #Session.renames, 1, -1 do
        local entry = Session.renames[i]
        local ok = pcall(function()
            if entry.inst and entry.inst.Name ~= entry.name then
                entry.inst.Name = entry.name
            end
        end)
        if ok then restored = restored + 1 end
    end
    Session.renames, Session.moves = {}, {}
    return restored
end

-- ---------------------------------------------------------------------------
-- the two primitives
--
-- swapTwoWay in main.lua exchanges two objects' names and their slots in the
-- parent's children array. Both live in the same folder here, so exchanging
-- the names is the whole of it: the game looks these up by name.
-- ---------------------------------------------------------------------------

local function takeName(target, name)
    if not target or type(name) ~= "string" or name == "" then return false end
    if target.Name == name then return true end
    recordName(target)
    local ok = pcall(function() target.Name = name end)
    return ok
end

local function swapNames(a, b)
    if not a or not b or a == b then return false end
    local nameA, nameB = a.Name, b.Name
    if nameA == nameB then return false end
    recordName(a)
    recordName(b)
    local ok = pcall(function()
        a.Name = nameB
        b.Name = nameA
    end)
    return ok
end

-- A name already taken by something else in the same folder would win the
-- lookup, so it is pushed aside first.
local function clearName(folder, name, keep)
    if not folder then return end
    for _, child in ipairs(folder:GetChildren()) do
        if child ~= keep and child.Name == name then
            recordName(child)
            pcall(function() child.Name = name .. " (parked)" end)
        end
    end
end

-- --------------------------------------------------------------------------
-- data tables, lifted verbatim from engine/main.lua (1374, 1888, 1987)
-- --------------------------------------------------------------------------

local EXACT_SKIN_MAP = {
    ["AKEY-47"] = {folder = "Bundles", name = "AKEY-47"},
    ["Key Bow"] = {folder = "Bundles", name = "Key Bow"},
    ["Key Spray"] = {folder = "Bundles", name = "Key Spray"},
    ["Keylisong"] = {folder = "Bundles", name = "Keylisong"},
    ["Keynade"] = {folder = "Bundles", name = "Keynade"},
    ["Keynais"] = {folder = "Bundles", name = "Keynais"},
    ["Keyper"] = {folder = "Bundles", name = "Keyper"},
    ["Keyst Rifle"] = {folder = "Bundles", name = "Keyst Rifle"},
    ["Keythe"] = {folder = "Bundles", name = "Keythe"},
    ["Keythrower"] = {folder = "Bundles", name = "Keythrower"},
    ["Keyttle Axe"] = {folder = "Bundles", name = "Keyttle Axe"},
    ["RPKEY"] = {folder = "Bundles", name = "RPKEY"},
    ["Keyshot"] = {folder = "Bundles", name = "Keyshot"},
    ["Keyblade"] = {folder = "Bundles", name = "Keyblade"},
    ["Keyvolver"] = {folder = "Bundles", name = "Keyvolver"},
    ["Shotkey"] = {folder = "Bundles", name = "Shotkey"},
    ["Keyzi"] = {folder = "Bundles", name = "Keyzi"},
    ["Keytana"] = {folder = "Bundles", name = "Keytana"},
    ["Pot o' Keys"] = {folder = "Bundles", name = "Pot o' Keys"},
    ["Cuddle Bomb"] = {folder = "Bundles", name = "Cuddle Bomb"},
    ["Ban Hammer"] = {folder = "Bundles", name = "Ban Hammer"},
    ["10B Visits"] = {folder = "Bundles", name = "10B Visits"},
    ["Arch Crossbow"] = {folder = "Seasons", name = "Arch Crossbow"},
    ["Arch Katana"] = {folder = "Seasons", name = "Arch Katana"},
    ["Arch Uzi"] = {folder = "Seasons", name = "Arch Uzi"},
    ["Arch Molotov"] = {folder = "Seasons", name = "Arch Molotov"},
    ["Handsaws"] = {folder = "Skin Case 2", name = "Handsaws"},
    ["Void Pistols"] = {folder = "Skin Case 2", name = "Void Pistols"},
    ["Laptop"] = {folder = "Skin Case 2", name = "Laptop"},
    ["Camera"] = {folder = "Skin Case 2", name = "Camera"},
    ["Uranium Launcher"] = {folder = "Skin Case 2", name = "Uranium Launcher"},
    ["AUG"] = {folder = "Skin Case 2", name = "AUG"},
    ["Void Rifle"] = {folder = "Skin Case 3", name = "Void Rifle"},
    ["Event Horizon"] = {folder = "Skin Case 3", name = "Event Horizon"},
    ["Fighter Jet"] = {folder = "Skin Case 3", name = "Fighter Jet"},
    ["Balloon Shorty"] = {folder = "Skin Case 3", name = "Balloon Shorty"},
    ["Masterpiece"] = {folder = "Skin Case 3", name = "Masterpiece"},
    ["Paintbrush"] = {folder = "Skin Case 3", name = "Paintbrush"},
    ["Shady Chicken Sandwich"] = {folder = "Skin Case 3", name = "Shady Chicken Sandwich"},
    ["Banana Flare"] = {folder = "Skin Case 3", name = "Banana Flare"},
    ["Squid Flare"] = {folder = "Skin Case 3", name = "Banana Flare"},
    ["Boneclaw Revolver"] = {folder = "Spooky Skin Case", name = "Boneclaw Revolver"},
    ["Boneclaw Horn"] = {folder = "Spooky Skin Case", name = "Boneclaw Horn"},
    ["Brain Gun"] = {folder = "Spooky Skin Case", name = "Brain Gun"},
    ["Warpeye"] = {folder = "Spooky Skin Case", name = "Warpeye"},
    ["Warpbone"] = {folder = "Spooky Skin Case", name = "Warpbone"},
    ["Warpstar"] = {folder = "Spooky Skin Case", name = "Warpstar"},
    ["Bat Bow"] = {folder = "Spooky Skin Case", name = "Bat Bow"},
    ["Bat Daggers"] = {folder = "Spooky Skin Case", name = "Bat Daggers"},
    ["Bat Scythe"] = {folder = "Spooky Skin Case", name = "Bat Scythe"},
    ["Blobsaw"] = {folder = "Spooky Skin Case", name = "Blobsaw"},
    ["Candy Bag"] = {folder = "Spooky Skin Case", name = "Candy Bag"},
    ["Candy Bucket"] = {folder = "Spooky Skin Case", name = "Bucket Of Candy"},
    ["Bucket Of Candy"] = {folder = "Spooky Skin Case", name = "Bucket Of Candy"},
    ["Jack O'Launcher"] = {folder = "Spooky Skin Case", name = "Jack O'Launcher"},
    ["Jack O'Thrower"] = {folder = "Spooky Skin Case", name = "Jack O'Thrower"},
    ["Pumpkin Carver"] = {folder = "Spooky Skin Case", name = "Pumpkin Carver"},
    ["Pumpkin Claws"] = {folder = "Spooky Skin Case", name = "Pumpkin Claws"},
    ["Pumpkin Handgun"] = {folder = "Spooky Skin Case", name = "Pumpkin Handgun"},
    ["Pumpkin Minigun"] = {folder = "Spooky Skin Case", name = "Pumpkin Minigun"},
    ["Scythe of Death"] = {folder = "Spooky Skin Case", name = "Scythe of Death"},
    ["Soul Grenade"] = {folder = "Spooky Skin Case", name = "Soul Grenade"},
    ["Soul Pistols"] = {folder = "Spooky Skin Case", name = "Soul Pistols"},
    ["Soul Rifle"] = {folder = "Spooky Skin Case", name = "Soul Rifle"},
    ["Spider Ray"] = {folder = "Spooky Skin Case", name = "Spider Ray"},
    ["Spider Web"] = {folder = "Spooky Skin Case", name = "Spider Web"},
    ["Tombstone Shield"] = {folder = "Spooky Skin Case", name = "Tombstone Shield"},
    ["Vexed Candle"] = {folder = "Spooky Skin Case", name = "Vexed Candle"},
    ["Vexed Flare Gun"] = {folder = "Spooky Skin Case", name = "Vexed Flare Gun"},
    ["Air Horn"] = {folder = "Community Skin Case", name = "Air Horn"},
    ["Anchor"] = {folder = "Community Skin Case", name = "Anchor"},
    ["Balance"] = {folder = "Community Skin Case", name = "Balance"},
    ["Banana"] = {folder = "Community Skin Case", name = "Banana"},
    ["Bongos"] = {folder = "Community Skin Case", name = "Bongos"},
    ["Boombox"] = {folder = "Community Skin Case", name = "Boombox"},
    ["Broken Hearts"] = {folder = "Community Skin Case", name = "Broken Hearts"},
    ["Bubbler"] = {folder = "Community Skin Case", name = "Bubbler"},
    ["Cardboard Gun"] = {folder = "Community Skin Case", name = "Cardboard Gun"},
    ["Cupcake Launcher"] = {folder = "Community Skin Case", name = "Cupcake Launcher"},
    ["Donut Gun"] = {folder = "Community Skin Case", name = "Donut Gun"},
    ["Double Bass"] = {folder = "Community Skin Case", name = "Double Bass"},
    ["Dragon Hammer"] = {folder = "Community Skin Case", name = "Dragon Hammer"},
    ["Eyeball"] = {folder = "Community Skin Case", name = "Eyeball"},
    ["Frying Pan"] = {folder = "Community Skin Case", name = "Frying Pan"},
    ["Genie Lamp"] = {folder = "Community Skin Case", name = "Genie Lamp"},
    ["Giggle Grenade"] = {folder = "Community Skin Case", name = "Giggle Grenade"},
    ["Giggle Gun"] = {folder = "Community Skin Case", name = "Giggle Gun"},
    ["Glove Knife"] = {folder = "Community Skin Case", name = "Glove Knife"},
    ["Guitar"] = {folder = "Community Skin Case", name = "Guitar"},
    ["Hotel Bell"] = {folder = "Community Skin Case", name = "Hotel Bell"},
    ["Hourglass"] = {folder = "Community Skin Case", name = "Hourglass"},
    ["Katana"] = {folder = "Community Skin Case", name = "Katana"},
    ["Light Fifty"] = {folder = "Community Skin Case", name = "Light Fifty"},
    ["Lightning Bolt"] = {folder = "Community Skin Case", name = "Lightning Bolt"},
    ["Lollipop Hammer"] = {folder = "Community Skin Case", name = "Lollipop Hammer"},
    ["Magic Wand"] = {folder = "Community Skin Case", name = "Magic Wand"},
    ["Maracas"] = {folder = "Community Skin Case", name = "Maracas"},
    ["Megaphone"] = {folder = "Community Skin Case", name = "Megaphone"},
    ["Money Gun"] = {folder = "Community Skin Case", name = "Money Gun"},
    ["Nail Gun"] = {folder = "Community Skin Case", name = "Nail Gun"},
    ["Paper Planes"] = {folder = "Community Skin Case", name = "Paper Planes"},
    ["Pencil Launcher"] = {folder = "Community Skin Case", name = "Pencil Launcher"},
    ["Pencil"] = {folder = "Community Skin Case", name = "Pencil"},
    ["Peppergun"] = {folder = "Community Skin Case", name = "Peppergun"},
    ["Pinata Bat"] = {folder = "Community Skin Case", name = "Pinata Bat"},
    ["Pizza Box"] = {folder = "Community Skin Case", name = "Pizza Box"},
    ["Plunger"] = {folder = "Community Skin Case", name = "Plunger"},
    ["Police Baton"] = {folder = "Community Skin Case", name = "Police Baton"},
    ["Poseidon's Trident"] = {folder = "Community Skin Case", name = "Poseidon's Trident"},
    ["Prismatic Hammer"] = {folder = "Community Skin Case", name = "Prismatic Hammer"},
    ["Record Player"] = {folder = "Community Skin Case", name = "Record Player"},
    ["Rubber Mallet"] = {folder = "Community Skin Case", name = "Rubber Mallet"},
    ["Saxophone"] = {folder = "Community Skin Case", name = "Saxophone"},
    ["Shuriken"] = {folder = "Community Skin Case", name = "Shurikens"},
    ["Shurikens"] = {folder = "Community Skin Case", name = "Shurikens"},
    ["Silly Guitar"] = {folder = "Community Skin Case", name = "Silly Guitar"},
    ["Spatula"] = {folder = "Community Skin Case", name = "Spatula"},
    ["Spray Bottle"] = {folder = "Community Skin Case", name = "Spray Bottle"},
    ["Spring"] = {folder = "Community Skin Case", name = "Spring"},
    ["Street Sign"] = {folder = "Community Skin Case", name = "Street Sign"},
    ["Studio Light"] = {folder = "Community Skin Case", name = "Studio Light"},
    ["Subspace Tripmine"] = {folder = "Community Skin Case", name = "Subspace Tripmine"},
    ["Swordfish"] = {folder = "Community Skin Case", name = "Swordfish"},
    ["Tape Measure"] = {folder = "Community Skin Case", name = "Tape Measure"},
    ["The Ban Hammer"] = {folder = "Community Skin Case", name = "The Ban Hammer"},
    ["Toaster"] = {folder = "Community Skin Case", name = "Toaster"},
    ["Torch"] = {folder = "Community Skin Case", name = "Torch"},
    ["Toy Hammer"] = {folder = "Community Skin Case", name = "Toy Hammer"},
    ["Traffic Cone"] = {folder = "Community Skin Case", name = "Traffic Cone"},
    ["Trampoline"] = {folder = "Community Skin Case", name = "Trampoline"},
    ["Trophy Knife"] = {folder = "Community Skin Case", name = "Trophy Knife"},
    ["Trumpet"] = {folder = "Community Skin Case", name = "Trumpet"},
    ["Violin Crossbow"] = {folder = "Community Skin Case", name = "Violin Crossbow"},
    ["War Horn"] = {folder = "Community Skin Case", name = "War Horn"},
    ["Wrench"] = {folder = "Community Skin Case", name = "Wrench"}
}

local MISC_SPECIAL_MAP = {
    ["Arch Molotov"] = { BurningEffects = "Arch Molotov", MolotovExplosionEffects = "Arch Molotov", FireHitboxes = "Arch Molotov" },
    ["Ship In A Bottle"] = { BurningEffects = "Ship In A Bottle", MolotovExplosionEffects = "Ship In A Bottle", FireHitboxes = "Ship In A Bottle" },
    ["Coffee"] = { BurningEffects = "Coffee", MolotovExplosionEffects = "Coffee", FireHitboxes = "Coffee" },
    ["Vexed Candle"] = { BurningEffects = "Vexed Candle", MolotovExplosionEffects = "Vexed Candle", FireHitboxes = "Vexed Candle" },
    ["Lava Lamp"] = { MolotovExplosionEffects = "Lava Lamp", FireHitboxes = "Lava Lamp" },
    ["Hot Coals"] = { FireHitboxes = "Hot Coals" },
    ["Arch Katana"] = { DeflectHitEffects = "Arch Katana", DeflectActiveEffects = "Arch Katana" },
    ["Pixel Katana"] = { DeflectActiveEffects = "Pixel Katana" },
    ["Keytana"] = { DeflectHitEffects = "Keytana", DeflectActiveEffects = "Keytana" },
    ["Crystal Katana"] = { DeflectHitEffects = "Crystal Katana", DeflectActiveEffects = "Crystal Katana" },
    ["New Year Katana"] = { DeflectHitEffects = "New Year Katana", DeflectActiveEffects = "New Year Katana" },
    ["Stellar Katana"] = { DeflectHitEffects = "Stellar Katana", DeflectActiveEffects = "Stellar Katana" },
    ["Evil Trident"] = { DeflectHitEffects = "Evil Trident", DeflectActiveEffects = "Evil Trident" },
    ["Saber"] = { DeflectHitEffects = "Saber", DeflectActiveEffects = "Saber" },
    ["Lightning Bolt"] = { DeflectHitEffects = "Lightning Bolt", DeflectActiveEffects = "Lightning Bolt" },
    ["Riptide Katana"] = { DeflectHitEffects = "Riptide Katana", DeflectActiveEffects = "Riptide Katana" },
    ["Keythrower"] = { BurningEffects = "Keythrower", FlamethrowerFlames = "Keythrower", FlamethrowerAirblasts = "Keythrower" },
    ["Pixel Flamethrower"] = { BurningEffects = "Pixel Flamethrower", FlamethrowerFlames = "Pixel Flamethrower", FlamethrowerAirblasts = "Pixel Flamethrower" },
    ["Jack O'Thrower"] = { BurningEffects = "Jack O'Thrower", FlamethrowerFlames = "Jack O'Thrower" },
    ["Snowblower"] = { BurningEffects = "Snowblower", FlamethrowerFlames = "Snowblower" },
    ["Rainbowthrower"] = { BurningEffects = "Rainbowthrower", FlamethrowerFlames = "Rainbowthrower" },
    ["Glitterthrower"] = { BurningEffects = "Glitterthrower", FlamethrowerFlames = "Glitterthrower" },
    ["Extinguisher"] = { BurningEffects = "Extinguisher", FlamethrowerFlames = "Extinguisher" },
    ["Bubblethrower"] = { BurningEffects = "Bubblethrower", FlamethrowerFlames = "Bubblethrower" },
    ["Temporal Ray"] = { FreezeEffects = "Temporal" },
    ["Bubble Ray"] = { FreezeEffects = "Bubble" },
    ["Spider Ray"] = { FreezeEffects = "Cocoon" },
    ["Wrapped Freeze Ray"] = { FreezeEffects = "Wrapped" },
    ["Gum Ray"] = { FreezeEffects = "Gum" },
    ["Snowglobe"] = { SmokeClouds = "Snowglobe" },
    ["Emoji Cloud"] = { SmokeClouds = "Emoji Cloud" },
    ["Balance"] = { SmokeClouds = "Balance" },
    ["Eyeball"] = { SmokeClouds = "Eyeball" },
    ["Hourglass"] = { SmokeClouds = "Hourglass" },
    ["Beach Ball"] = { SmokeClouds = "Beach Ball" },
    ["Trampoline"] = { JumpPads = "Trampoline" },
    ["Bounce House"] = { JumpPads = "Bounce House" },
    ["Shady Chicken Sandwich"] = { JumpPads = "Shady Chicken Sandwich" },
    ["Glorious Jump Pad"] = { JumpPads = "Glorious Jump Pad" },
    ["Spider Web"] = { JumpPads = "Spider Web" },
    ["Jolly Man"] = { JumpPads = "Jolly Man" },
    ["Flamingo Floatie"] = { JumpPads = "Flamingo Floatie" },
    ["Electropunk Warper"] = { Portals = "Electropunk Warper" },
    ["Experiment W4"] = { Portals = "Experiment W4" },
    ["Glitter Warper"] = { Portals = "Glitter Warper" },
    ["Frost Warper"] = { Portals = "Frost Warper" },
    ["Arcane Warper"] = { Portals = "Arcane Warper" },
    ["Hotel Bell"] = { Portals = "Hotel Bell" },
    ["Bubbler"] = { Portals = "Bubbler" },
    ["Experiment D15"] = { Vortexes = "Distortion" },
    ["Cyber Distortion"] = { Vortexes = "Cyber Distortion" },
    ["Sleighstortion"] = { Vortexes = "Sleighstortion" },
    ["Magma Distortion"] = { Vortexes = "Magma Distortion" },
    ["Plasma Distortion"] = { Vortexes = "Plasma Distortion" },
    ["Bubble Distortion"] = { Vortexes = "Bubble Distortion" },
    ["Teleport Disc"] = { BlipEffects = "Teleport Disc" },
    ["Warpeye"] = { BlipEffects = "Warpeye" },
    ["Electropunk Warpstone"] = { BlipEffects = "Electropunk Warpstone" },
    ["Warpstar"] = { BlipEffects = "Warpstar" },
    ["Warpbone"] = { BlipEffects = "Warpbone" },
    ["Cyber Warpstone"] = { BlipEffects = "Cyber Warpstone" },
    ["Wondergun"] = { MuzzleFlashes = "Wondergun" },
    ["Singularity"] = { MuzzleFlashes = "Singularity" },
    ["Midnight Festive Exogun"] = { MuzzleFlashes = "Midnight Festive Exogun" },
    ["Repulsor"] = { MuzzleFlashes = "Repulsor" }
}

local _SCOPE_RETICLES = {  -- stage 4 (scope) reads this
    Sniper = {
        blur = "rbxassetid://13466088854",
        circle = "rbxassetid://13466076605"
    },
    ["Pixel Sniper"] = {
        blur = "rbxassetid://18171031143",
        circle = "rbxassetid://18171045114"
    },
    Keyper = {
        blur = "rbxassetid://129335242148588",
        circle = "rbxassetid://81498448678518"
    }
}

-- ---------------------------------------------------------------------------
-- finding a skin model -- main.lua:1513, unchanged, it was already pure API
-- ---------------------------------------------------------------------------

local function findSkinModel(skinName)
    local direct = EXACT_SKIN_MAP[skinName]
    if direct and vm then
        local folder = vm:FindFirstChild(direct.folder)
        if folder then
            local inst = folder:FindFirstChild(direct.name)
            if inst then return inst end
            for _, child in ipairs(folder:GetChildren()) do
                if child.Name:lower() == direct.name:lower() then return child end
            end
        end
    end

    if not vm then return nil end
    local wanted = skinName:lower()
    for _, folder in ipairs(vm:GetChildren()) do
        if folder.ClassName == "Folder" and folder.Name ~= "Weapons" then
            local inst = folder:FindFirstChild(skinName)
            if inst then return inst end
            for _, child in ipairs(folder:GetChildren()) do
                if child.Name:lower() == wanted then return child end
            end
        end
    end

    local norm = wanted:gsub("[%s%-%'%.]+", "")
    for _, folder in ipairs(vm:GetChildren()) do
        if folder.ClassName == "Folder" and folder.Name ~= "Weapons" then
            for _, child in ipairs(folder:GetChildren()) do
                if child.Name:lower():gsub("[%s%-%'%.]+", "") == norm then return child end
            end
        end
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- config -- the contract read out of main.lua:2350 and 3345
-- ---------------------------------------------------------------------------

local function parseSkinSwapLine(rawLine)
    local l = rawLine:gsub("\r", "")
    if l:match("^%s*%-%-") then return nil end
    local w, o, t = l:match("^%s*([^|]-)%s*|%s*([^>]-)%s*>%s*(.-)%s*$")
    if w and o and t and #w > 0 and #o > 0 and #t > 0 and o ~= t then return w, o, t end
    return nil
end

local function parseConfigLine(rawLine)
    local l = rawLine:gsub("\r", ""):gsub("\n", ""):match("^%s*(.-)%s*$")
    if not l or #l == 0 or l:sub(1, 2) == "--" or l:sub(1, 1) == "#"
        or l == "return {" or l == "}" then
        return nil, nil
    end
    local sep = l:find("=") or l:find(":")
    if not sep then return nil, nil end
    local k = l:sub(1, sep - 1):match("^%s*(.-)%s*$")
    local v = l:sub(sep + 1):match("^%s*(.-)%s*$")
    if not k or not v then return nil, nil end
    v = v:gsub("[,;]+$", ""):match("^%s*(.-)%s*$")
    k = k:gsub('^%["', ""):gsub('"%]$', ""):gsub("^%['", ""):gsub("'%]$", "")
         :gsub("^%[", ""):gsub("%]$", "")
    k = k:gsub('^"', ""):gsub('"$', ""):gsub("^'", ""):gsub("'$", ""):match("^%s*(.-)%s*$")
    v = v:gsub('^"', ""):gsub('"$', ""):gsub("^'", ""):gsub("'$", ""):match("^%s*(.-)%s*$")
    if k and v and #k > 0 and #v > 0 then return k, v end
    return nil, nil
end

-- The header test, in main.lua's order: first match wins.
local function sectionOf(header)
    local h = header:lower()
    if h:match("^customwrap%s*%d$") then return "customwrap" end
    if h:find("health") then return "healthbar" end
    if h:find("button") then return "buttons" end
    if h:find("wrap") then return "wraps" end
    if h:find("sky") then return "skybox" end
    if h:find("light") then return "lighting" end
    if h:find("finisher") then return "finishers" end
    if h:find("charm") then return "charms" end
    if h:find("sound") then return "sounds" end
    if h:find("spoof") then return "spoof" end
    if h:find("tracer") then return "tracers" end
    if h:find("hand") then return "nohands" end
    if h == "scope" then return "scope" end
    if h:find("skin") then return "skins" end
    return "other"
end

local CONFIG_PATHS = {
    "rivals_config.lua",
    "workspace/rivals_config.lua",
    "rivals_config.lua.txt",
    "rivals_config.txt",
    "workspace/rivals_config.txt",
    "Rivals_Config.lua",
    "rivals_config",
}

local function readConfig()
    local override = G.__RSC_CONFIG_OVERRIDE
    G.__RSC_CONFIG_OVERRIDE = nil
    if type(override) == "string" then return override, "the GUI" end

    if type(isfile) ~= "function" or type(readfile) ~= "function" then
        return nil, "this executor has no isfile/readfile"
    end
    for _, path in ipairs(CONFIG_PATHS) do
        local ok, exists = pcall(isfile, path)
        if ok and exists then
            local good, body = pcall(readfile, path)
            if good and type(body) == "string" then
                if body:sub(1, 3) == "\239\187\191" then body = body:sub(4) end
                return body, path
            end
        end
    end
    return nil, "rivals_config.lua was not found in the workspace folder"
end

-- Returns the skin jobs in main.lua's order -- plain Weapon=Skin lines first,
-- then the owned swaps -- plus a count of the lines belonging to the sections
-- stage 1 does not apply yet.
local function parseConfig(text)
    local jobs, swapJobs = {}, {}
    local pending = {}
    local section = "skins"

    for rawLine in (text .. "\n"):gmatch("(.-)\n") do
        local header = rawLine:gsub("\r", ""):match("^%s*%[%s*(.-)%s*%]%s*$")
        if header then
            section = sectionOf(header)
        elseif section == "skins" then
            local weapon, skin = parseConfigLine(rawLine)
            if weapon and skin then
                jobs[#jobs + 1] = { weapon, skin, weapon }
            else
                local w, owned, target = parseSkinSwapLine(rawLine)
                if w then swapJobs[#swapJobs + 1] = { w, target, owned } end
            end
        elseif section ~= "other" then
            local k, v = parseConfigLine(rawLine)
            if k and v then pending[section] = (pending[section] or 0) + 1 end
        end
    end

    for _, job in ipairs(swapJobs) do jobs[#jobs + 1] = job end
    return jobs, pending
end

-- ---------------------------------------------------------------------------
-- applying one job
-- ---------------------------------------------------------------------------

local report

local function applyJob(weaponName, skinTarget, srcName, touched)
    local skinLower = skinTarget:lower()
    local isSkin = skinLower ~= "default" and skinLower ~= "standard"
    if not isSkin then return "default" end

    if touched[skinTarget] or touched[srcName] then
        report.conflicts[#report.conflicts + 1] = srcName .. " -> " .. skinTarget
            .. " (" .. (touched[skinTarget] or touched[srcName]) .. " already uses it)"
        return "conflict"
    end

    local ownedSwap = srcName ~= weaponName

    local defModel = ownedSwap and findSkinModel(srcName) or wf:FindFirstChild(weaponName)
    if not defModel then
        for _ = 1, 6 do
            task.wait(0.3)
            defModel = ownedSwap and findSkinModel(srcName) or wf:FindFirstChild(weaponName)
            if defModel then break end
        end
    end
    if not defModel then
        report.missingWeapons[#report.missingWeapons + 1] = srcName
        return "missing-weapon"
    end

    local skinModel = findSkinModel(skinTarget)
    if not skinModel then
        for _ = 1, 6 do
            task.wait(0.3)
            skinModel = findSkinModel(skinTarget)
            if skinModel then break end
        end
    end
    if not skinModel then
        report.missingSkins[#report.missingSkins + 1] = skinTarget
        return "missing-skin"
    end
    if skinModel == defModel then return "same" end

    local line = srcName .. " -> " .. skinTarget
    touched[skinTarget], touched[srcName] = line, line

    -- 1. the held model. The skin model moves into Weapons under the weapon's
    --    name; the real one is parked beside it under the skin's name, which
    --    is exactly the exchange swapTwoWay performed through memory.
    local heldName = ownedSwap and srcName or weaponName
    recordMove(skinModel)
    recordMove(defModel)
    clearName(wf, heldName, skinModel)
    local okHeld = pcall(function()
        local defParent = defModel.Parent
        local skinParent = skinModel.Parent
        recordName(defModel)
        recordName(skinModel)
        defModel.Name = skinTarget
        skinModel.Name = heldName
        defModel.Parent = skinParent
        skinModel.Parent = defParent
    end)
    if not okHeld then
        report.failed[#report.failed + 1] = line .. " (the held model would not move)"
        return "failed"
    end
    report.swapped = report.swapped + 1

    -- 2. the viewmodel ModuleScript, so the skin's own script drives it.
    if vmMods then
        local baseMod = vmMods:FindFirstChild("Base" .. (weaponName:gsub(" ", "")))
        local defMod = baseMod and baseMod:FindFirstChild(srcName)
        local skinMod = baseMod and baseMod:FindFirstChild(skinTarget)
        if defMod and skinMod then
            swapNames(defMod, skinMod)
        elseif baseMod and skinMod then
            clearName(baseMod, srcName, skinMod)
            takeName(skinMod, srcName)
        else
            -- No Base<Weapon> folder: the family script itself is the base
            -- class every skin script requires by name, so the two cannot
            -- simply trade. The skin script takes the weapon's name and the
            -- family script is parked, which is what moveAhead arranged.
            local fam = vmMods:FindFirstChild(weaponName)
            local sm = fam and fam:FindFirstChild(skinTarget)
            if sm then
                clearName(fam, weaponName, sm)
                if takeName(sm, weaponName) then
                    report.scripts[#report.scripts + 1] = weaponName .. " <- " .. skinTarget
                end
            end
        end
    end

    -- 3. thrown, fired and stuck copies: a grenade in flight, an arrow, the
    --    thrown spear and its rope. The game picks these by skin name too.
    for _, folder in ipairs({ tf, pf, stf }) do
        if folder then
            local ts = folder:FindFirstChild(skinTarget)
            if ts then
                local tb = folder:FindFirstChild(srcName)
                if tb then
                    swapNames(tb, ts)
                else
                    clearName(folder, srcName, ts)
                    takeName(ts, srcName)
                end
            end
        end
    end

    -- 4. the misc effect folders: muzzle flashes, flames, deflects. The owned
    --    item takes the target's entry, and a variant named after the owned
    --    item ("Hyperlaser Guns Red") is pushed aside so it cannot win.
    if mi then
        local special = MISC_SPECIAL_MAP[skinTarget]
        if special then
            for folderName, itemName in pairs(special) do
                local folder = mi:FindFirstChild(folderName)
                if folder then
                    local weaponItem = folder:FindFirstChild(srcName)
                        or (not ownedSwap and folder:FindFirstChild("Default")) or nil
                    local skinItem = folder:FindFirstChild(itemName)
                    if skinItem and weaponItem then
                        swapNames(weaponItem, skinItem)
                    elseif skinItem then
                        clearName(folder, srcName, skinItem)
                        takeName(skinItem, srcName)
                    end
                end
            end
        end
        for _, folder in ipairs(mi:GetChildren()) do
            if folder.ClassName == "Folder" and not (special and special[folder.Name]) then
                local skinItem = folder:FindFirstChild(skinTarget)
                if skinItem then
                    local weaponItem = folder:FindFirstChild(srcName)
                    if weaponItem then
                        swapNames(weaponItem, skinItem)
                    else
                        clearName(folder, srcName, skinItem)
                        takeName(skinItem, srcName)
                    end
                    local prefix = srcName .. " "
                    for _, child in ipairs(folder:GetChildren()) do
                        if child ~= skinItem and child.Name:sub(1, #prefix) == prefix then
                            recordName(child)
                            pcall(function() child.Name = "~" .. child.Name end)
                        end
                    end
                end
            end
        end
    end

    return "ok"
end

-- ---------------------------------------------------------------------------
-- a run
-- ---------------------------------------------------------------------------

local function run(overrideText)
    report = {
        swapped = 0, conflicts = {}, missingWeapons = {}, missingSkins = {},
        failed = {}, scripts = {}, pending = {},
    }

    if overrideText ~= nil then G.__RSC_CONFIG_OVERRIDE = overrideText end
    local text, from = readConfig()
    if not text then return false, tostring(from) end

    local restored = restoreSession()

    if text:gsub("%s+", "") == "" or text:match("^%s*%-%-%s*panic") then
        G.__RIVALS_SKIN_CHANGER_STATE = {
            wfAddr = WF_KEY, jobId = game.JobId, deltaVersion = "4.1",
            applyChanges = run, engine = "instance", version = VERSION,
        }
        return true, string.format("The game's own look is back (%d change(s) undone)", restored)
    end

    local jobs, pending = parseConfig(text)
    report.pending = pending

    local touched = {}
    for _, job in ipairs(jobs) do
        local ok, err = pcall(applyJob, job[1], job[2], job[3], touched)
        if not ok then
            report.failed[#report.failed + 1] = tostring(job[3]) .. " -> " .. tostring(job[2])
                .. " (" .. tostring(err):sub(1, 80) .. ")"
        end
    end

    local problems = {}
    for _, line in ipairs(report.conflicts) do problems[#problems + 1] = "conflict: " .. line end
    for _, name in ipairs(report.missingWeapons) do problems[#problems + 1] = "no weapon model: " .. name end
    for _, name in ipairs(report.missingSkins) do problems[#problems + 1] = "no skin model: " .. name end
    for _, line in ipairs(report.failed) do problems[#problems + 1] = "failed: " .. line end

    local notApplied = {}
    for section, count in pairs(report.pending) do
        notApplied[#notApplied + 1] = section .. " (" .. count .. ")"
    end
    table.sort(notApplied)
    if #notApplied > 0 then
        problems[#problems + 1] = "not applied by this back end yet: " .. table.concat(notApplied, ", ")
    end

    G.__RSC_PROBLEMS = problems
    G.__RSC_LAST_REPORT = report
    G.__RIVALS_SKIN_CHANGER_STATE = {
        wfAddr = WF_KEY, jobId = game.JobId, deltaVersion = "4.1",
        applyChanges = run, engine = "instance", version = VERSION,
    }

    local message = string.format("%d skin(s) applied from %s", report.swapped, tostring(from))
    if restored > 0 then message = message .. string.format(", %d undone first", restored) end
    if #report.scripts > 0 then message = message .. string.format(", %d script(s) moved", #report.scripts) end
    if #problems > 0 then message = message .. string.format(", %d note(s)", #problems) end
    return true, message
end

-- ---------------------------------------------------------------------------
-- go
-- ---------------------------------------------------------------------------

G.__RIVALS_SKIN_CHANGER_BUSY = tick()
G.__RIVALS_SKIN_CHANGER_BUSY_JOB = game.JobId

local ok, done, message = pcall(run)

G.__RIVALS_SKIN_CHANGER_BUSY = nil

if not ok then
    warn("[RSC instance] " .. tostring(done))
    G.__RSC_PROBLEMS = { tostring(done) }
elseif not done then
    warn("[RSC instance] " .. tostring(message))
    G.__RSC_PROBLEMS = { tostring(message) }
else
    print("[RSC instance " .. VERSION .. "] " .. tostring(message))
    for _, line in ipairs(G.__RSC_PROBLEMS or {}) do print("[RSC instance]   " .. line) end
end

G.__RSC_INSTANCE_ENGINE = {
    version = VERSION,
    run = run,
    undo = restoreSession,
    findSkinModel = findSkinModel,
    report = function() return G.__RSC_LAST_REPORT end,
}

return G.__RSC_INSTANCE_ENGINE
