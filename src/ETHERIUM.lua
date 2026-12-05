-- ETHERIUM -- RIVALS cosmetics
-- v5.0.0
--
-- A rewrite of the Matcha drawn-window changer GUI as an ordinary Roblox UI.
--
-- What changed and why:
--
-- The old window was built out of Drawing objects because Matcha cannot create
-- Instances. Everything else followed from that: the mouse read through
-- ismouse1pressed, the keyboard through iskeypressed, input stolen back from
-- the game with setrobloxinput, and every pixel redrawn from a pool each frame.
-- None of that is needed on an executor that has Instance.new, and all of it
-- is a reason the script ran on exactly one executor.
--
-- This build uses WindUI (Footagesus/WindUI, MIT) for the chrome, and the
-- Roblox input services for input. The only Matcha-specific thing left is the
-- changer engine itself, which reads Instance.Address, and that is checked for
-- and reported instead of assumed.
--
-- Inventory ("you own" lists) used to be read by walking Luau's registry
-- through memory_read with hand-written struct offsets per Roblox build. That
-- is replaced by getgc/getupvalues, which most executors expose and which does
-- not break every time Roblox moves a field. Where neither is available the
-- lists simply show everything and say so.
--
-- The sound preview used to rewrite the game's own string constants in memory.
-- It now plays the asset through a SoundService instance, which is what a
-- preview should have been doing all along.
--
-- The config format is the engine's, not this window's, and is untouched:
--   Weapon=Skin                  equip a skin
--   Weapon | Owned > Target      render one owned skin as another
--   [Section]                    one section per extra

local VERSION  = "5.1.0"

local FILE     = "rivals_config.lua"
local BACKUP   = "rivals_config.backup.lua"
local SETTINGS = "etherium_settings.txt"
local HISTORY  = "etherium_history.txt"
local CRUMB    = "etherium_crash.txt"
local IMPORT   = "rivals_import.txt"
local LOADOUT  = "etherium_loadout_%d.lua"
local LOADOUTS = 5

local RIVALS_ID = 6035872082
local SITE      = "https://martinikaws.github.io/rivals-skins/"

local REPO = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"

local UI_URL = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"

local ENGINE_FILES = {
    "RivalsSkinSwapper.lua",
    "workspace/RivalsSkinSwapper.lua",
    "scripts/RivalsSkinSwapper.lua",
}
-- Two back ends. The memory one is the original, and needs memory_read plus
-- Instance.Address; the instance one needs neither and is the default
-- everywhere else. Picked at apply time by what the executor actually has.
local ENGINE_URLS = {
    REPO .. "engine/main.lua",
    "https://raw.githubusercontent.com/Martinikaws/RivalsSkinChangerFULLMATCHA/refs/heads/main/main.lua",
}
local ENGINE_CRC = "6432b2f1"

local INSTANCE_ENGINE_URLS = { REPO .. "engine/instance.lua" }
local INSTANCE_ENGINE_FILES = { "RivalsSkinInstance.lua", "workspace/RivalsSkinInstance.lua" }

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------

local cloneref = (rawget(getfenv(0), "cloneref")) or (rawget(getfenv(0), "clonereference")) or function(i) return i end

local Players       = cloneref(game:GetService("Players"))
local HttpService   = cloneref(game:GetService("HttpService"))
local SoundService  = cloneref(game:GetService("SoundService"))

local LocalPlayer = Players.LocalPlayer

-- ---------------------------------------------------------------------------
-- executor capabilities
--
-- Every optional function is looked up once, through the environment rather
-- than as a bare global, and every caller checks the result. A feature whose
-- function is missing is switched off and says which function it wanted.
-- ---------------------------------------------------------------------------

local env = getfenv(0)
local function host(name)
    local ok, fn = pcall(function() return env[name] end)
    if ok and type(fn) == "function" then return fn end
    return nil
end

local Host = {
    readfile    = host("readfile"),
    writefile   = host("writefile"),
    isfile      = host("isfile"),
    delfile     = host("delfile"),
    listfiles   = host("listfiles"),
    makefolder  = host("makefolder"),
    setclipboard= host("setclipboard") or host("toclipboard"),
    httpget     = host("httpget"),
    request     = host("request") or host("http_request"),
    getgc       = host("getgc"),
    getupvalues = host("getupvalues") or host("debug.getupvalues"),
    gethui      = host("gethui"),
    getgenv     = host("getgenv"),
}

local function base64(text)
    local fn = host("base64encode") or host("base64_encode")
    if fn then
        local ok, out = pcall(fn, text)
        if ok and type(out) == "string" then return out end
    end
    local crypt = rawget(env, "crypt")
    if type(crypt) == "table" then
        local c = crypt.base64encode or crypt.base64_encode or (type(crypt.base64) == "table" and crypt.base64.encode)
        if type(c) == "function" then
            local ok, out = pcall(c, text)
            if ok and type(out) == "string" then return out end
        end
    end
    -- Plain Lua, so a share code works even where the executor has no crypto.
    local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    return ((text:gsub("...", function(chunk)
        local n = chunk:byte(1) * 65536 + chunk:byte(2) * 256 + chunk:byte(3)
        return alphabet:sub(math.floor(n / 262144) + 1, math.floor(n / 262144) + 1)
            .. alphabet:sub(math.floor(n / 4096) % 64 + 1, math.floor(n / 4096) % 64 + 1)
            .. alphabet:sub(math.floor(n / 64) % 64 + 1, math.floor(n / 64) % 64 + 1)
            .. alphabet:sub(n % 64 + 1, n % 64 + 1)
    end)) .. ({ "", "==", "=" })[#text % 3 + 1])
end

local function fileRead(path)
    if not (Host.isfile and Host.readfile) then return nil end
    local ok, exists = pcall(Host.isfile, path)
    if not ok or not exists then return nil end
    local good, body = pcall(Host.readfile, path)
    if good and type(body) == "string" then return body end
    return nil
end

local function fileWrite(path, body)
    if not Host.writefile then return false end
    local ok = pcall(Host.writefile, path, body)
    return ok == true
end

local function fileExists(path)
    if not Host.isfile then return false end
    local ok, exists = pcall(Host.isfile, path)
    return ok and exists == true
end

local function fetch(url)
    if Host.httpget then
        local ok, body = pcall(Host.httpget, url)
        if ok and type(body) == "string" and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    if Host.request then
        local good, res = pcall(Host.request, { Url = url, Method = "GET" })
        if good and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return res.Body
        end
    end
    return nil
end

local function copyToClipboard(text)
    if not Host.setclipboard then return false end
    return pcall(Host.setclipboard, text) == true
end

-- ---------------------------------------------------------------------------
-- previous run
-- ---------------------------------------------------------------------------

local G = Host.getgenv and Host.getgenv() or _G

if type(G.__ETHERIUM) == "table" and type(G.__ETHERIUM.stop) == "function" then
    pcall(G.__ETHERIUM.stop)
end
local TOKEN = {}
G.__ETHERIUM_TOKEN = TOKEN
local function running() return G.__ETHERIUM_TOKEN == TOKEN end

-- ---------------------------------------------------------------------------
-- text helpers
-- ---------------------------------------------------------------------------

local function trim(s) return (tostring(s or ""):match("^%s*(.-)%s*$")) end

local function splitLines(raw)
    raw = tostring(raw or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    if raw:sub(1, 3) == "\239\187\191" then raw = raw:sub(4) end
    local out = {}
    for line in (raw .. "\n"):gmatch("(.-)\n") do out[#out + 1] = line end
    while #out > 0 and out[#out] == "" do out[#out] = nil end
    return out
end

local function joinLines(list)
    if #list == 0 then return "" end
    return table.concat(list, "\n") .. "\n"
end

local function heading(line)
    local h = line:match("^%s*%[%s*(.-)%s*%]%s*$")
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end

local function keyValue(line)
    if line:match("^%s*%-%-") then return nil end
    local k, v = line:match("^%s*([^=]-)%s*=%s*(.-)%s*$")
    if k and trim(k) ~= "" then return trim(k), trim(v) end
    return nil
end

local function swapParts(line)
    local w, owned, target = line:match("^%s*([^|]-)%s*|%s*([^>]-)%s*>%s*(.-)%s*$")
    if w and owned and target then
        w, owned, target = trim(w), trim(owned), trim(target)
        if w ~= "" and owned ~= "" and target ~= "" then return w, owned, target end
    end
    return nil
end

local function titleCase(s)
    return (tostring(s):sub(1, 1):upper() .. tostring(s):sub(2))
end

-- ---------------------------------------------------------------------------
-- static lists
-- ---------------------------------------------------------------------------

local SLOT_ORDER = { "Primary", "Secondary", "Melee", "Utility", "Other" }

local WEAPON_SLOTS = {}
for slot, names in pairs({
    Primary = { "Assault Rifle", "Bow", "Burst Rifle", "Crossbow", "Distortion", "Energy Rifle",
        "Flamethrower", "Grenade Launcher", "Gunblade", "Minigun", "Paintball Gun", "Permafrost",
        "RPG", "Shotgun", "Sniper", "Wildcat" },
    Secondary = { "Daggers", "Energy Pistols", "Exogun", "Flare Gun", "Handgun", "Revolver",
        "Shorty", "Slingshot", "Spray", "Uzi", "Warper" },
    Melee = { "Battle Axe", "Chainsaw", "Fists", "Katana", "Knife", "Maul", "Riot Shield",
        "Scythe", "Spear", "Trowel" },
    Utility = { "Flashbang", "Freeze Ray", "Grappler", "Grenade", "Jump Pad", "Medkit", "Molotov",
        "Satchel", "Smoke Grenade", "Subspace Tripmine", "War Horn", "Warpstone" },
}) do
    for _, name in ipairs(names) do WEAPON_SLOTS[name] = slot end
end

local SKY_PRESETS = {
    "blue", "space", "graveyard", "sudden death", "station", "westown", "black", "gray",
    "galaxy", "blue nebula", "gold nebula", "aurora", "beautiful", "black hole", "blue sky",
    "broken sky", "castle grounds", "chill gray", "chill pink", "chroma key", "clear skies",
    "cyan", "dead star forest", "disaster", "elegant morning", "emo", "fade blue", "forest",
    "goodnight", "grimnight", "hades", "hazy", "jungle", "light blue", "light pink", "minecraft",
    "minecraft end", "moonlight", "neon sky", "neon sky 2", "nibiru", "night", "night sky moon",
    "northern lights", "oblivion", "orange", "overcast", "pandora", "peaceful morning",
    "pink sunrise", "pumpkin hill", "purple nebula", "red", "setting sun", "sfoth", "shiverfrost",
    "sky purple", "sky sunset", "space blue", "spooky", "sunny sky", "universe", "utter east",
    "whomp fortress", "winterness", "xen", "zen end",
}
for n = 1, 25 do SKY_PRESETS[#SKY_PRESETS + 1] = string.format("cloudy %02d", n) end
table.sort(SKY_PRESETS)

local SKY_FACES = {
    blue = "14147882761", space = "10196550367", graveyard = "135908632589654",
    ["sudden death"] = "84214501374682", station = "2108482231", westown = "12261809766",
}

local SOUND_LIBRARY = {
    { name = "Rivals", sounds = {
        { "Hitmarker tick", "13110130082" }, { "Headshot crack", "16537449730" },
        { "Elimination 1", "16530229616" }, { "Elimination 2", "16530229541" },
        { "Elimination 3", "16530229695" }, { "Target shatter", "14441658101" },
        { "RPG explosion", "13455969017" }, { "Equip click", "13158735106" },
        { "Landing", "16736552001" }, { "Jump", "16736552098" },
        { "Duel timer tick", "17826390328" }, { "Click", "177266782" },
    } },
    { name = "Roblox", sounds = {
        { "Classic hit", "12222046" }, { "Button", "12221967" }, { "Electronic ping", "12221990" },
        { "Glass break", "12222005" }, { "Kerplunk", "12222054" }, { "Fast click", "12221976" },
        { "Bright click", "15675059323" }, { "Cute pop", "15675055424" },
        { "Notification", "17208361335" }, { "Coin", "127645268874265" },
        { "Pinball bell", "16480570986" }, { "8-bit blip", "16480580213" },
        { "Metal click", "16480551554" }, { "Sparkle ding", "9126073001" },
        { "Cannon blast", "3149249837" },
    } },
    { name = "Hit sounds", sounds = {
        { "Undertale critical", "140181868959125" }, { "Hit sound", "139520673393967" },
        { "Undertale attack", "140721035016341" }, { "Fist hit", "140604838213617" },
        { "TF2 critical hit", "137392628136734" }, { "AvA punch", "138208560796742" },
        { "Rock hit", "82708037443413" }, { "Spear hit", "135278368445325" },
        { "Persona 5 hit", "140706017778464" }, { "Energy sword hit", "139503070303020" },
        { "Stone hit", "3581383408" }, { "8-bit impact", "109598434966968" },
        { "Minecraft hit", "73369656122118" }, { "Car hit", "1897654568" },
        { "Beam hit", "103134129110384" },
    } },
    { name = "Community", sounds = {
        { "CoD hitmarker", "138832207290954" }, { "Quake hitmarker", "1455817260" },
        { "GameSense hitmarker", "4817809188" }, { "Minecraft hitmarker", "127091812835195" },
        { "Minecraft bow ding", "135478009117226" }, { "MLG hitmarker", "121351852050830" },
        { "Head hitmarker", "17724154662" }, { "TF2 hitsound", "138901307926331" },
        { "osu! hitsound", "123941247147792" }, { "Bubble pop", "119697580657161" },
        { "CS:GO headshot", "133002449941130" }, { "Arsenal headshot", "18513634637" },
        { "Fortnite headshot", "2513174484" }, { "Rust headshot", "128633263668964" },
        { "Battlefield headshot", "70528023820006" }, { "PHIGHTING headshot", "138549196892842" },
        { "TF2 kill", "124543461907751" }, { "Among Us kill", "130456049552264" },
        { "MM2 knife kill", "97347330766907" }, { "Double kill", "116907610084760" },
    } },
    { name = "Kenney (CC0)", sounds = {
        { "Punch heavy", "107508753428253" }, { "Punch", "76122581259100" },
        { "Metal tap", "138075431083492" }, { "Metal clang", "133464625805308" },
        { "Glass tap", "138936753289661" }, { "Glass smash", "75898126734535" },
        { "Bell hit", "126126591991039" }, { "Plate tap", "117110797440641" },
        { "Tin hit", "135391446483517" }, { "Soft thud", "95039951320381" },
        { "Click", "127906824435990" }, { "Tick", "130702709867354" },
        { "Confirm", "112196335049721" }, { "Glass ding", "127490438798725" },
        { "Pluck", "72021613097471" }, { "Bong", "117732813936667" },
        { "Drop", "128207733490113" }, { "Glitch", "131159017045649" },
        { "Zap", "136683295906047" }, { "Power up", "105788477038167" },
        { "Small laser", "91301983822305" }, { "Retro laser", "118116613865507" },
        { "Explosion crunch", "82931503751689" },
    } },
}

local SOUND_SLOTS = {
    { key = "Hit",      label = "Body hit",  fallback = "13110130082" },
    { key = "Critical", label = "Headshot",  fallback = "16537449730" },
    { key = "Kill",     label = "Kill",      fallback = "16530229616" },
}

local RANKS = { "Archnemesis", "Nemesis", "Onyx 3", "Onyx 2", "Onyx 1", "Diamond 3", "Diamond 2",
    "Diamond 1", "Platinum 3", "Platinum 2", "Platinum 1", "Gold 3", "Gold 2", "Gold 1",
    "Silver 3", "Silver 2", "Silver 1", "Bronze 3", "Bronze 2", "Bronze 1", "Unranked" }

local _COLOR_SWATCHES = {
    { "Red", "ff2d2d" }, { "Orange", "ff7a00" }, { "Gold", "ffc400" }, { "Yellow", "ffee00" },
    { "Lime", "a6ff00" }, { "Green", "2dff5a" }, { "Mint", "00ffa6" }, { "Cyan", "00e5ff" },
    { "Blue", "2d6bff" }, { "Purple", "8a2dff" }, { "Pink", "ff4fd8" }, { "White", "ffffff" },
}

local SKY_FACE_KEYS = { { "FT", "Front" }, { "BK", "Back" }, { "LF", "Left" },
    { "RT", "Right" }, { "UP", "Up" }, { "DN", "Down" } }

-- ---------------------------------------------------------------------------
-- state
-- ---------------------------------------------------------------------------

local S = {
    lines = {}, base = "", clean = "", values = {}, swaps = {},
    readable = false, dirty = false,
    status = "Starting", ok = true,
    busy = false, stage = "idle",
    log = {},
}

local Cfg = {
    autoapply = true,
    safe = false,
    strictEngine = false,
    notify = "all",
    notifyStyle = "both",
    fps = false,
    ownedOnly = true,
    theme = "Dark",
}

local function logLine(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    if not ok then msg = tostring(fmt) end
    S.log[#S.log + 1] = msg
    if #S.log > 300 then table.remove(S.log, 1) end
end

local notify  -- set once the window exists
local setStatusLabel

local function setStatus(ok, fmt, ...)
    local good, msg = pcall(string.format, fmt, ...)
    if not good then msg = tostring(fmt) end
    S.ok, S.status = ok and true or false, tostring(msg)
    logLine("%s", S.status)
    if setStatusLabel then pcall(setStatusLabel, S.ok, S.status) end
end

-- ---------------------------------------------------------------------------
-- crash trail
-- ---------------------------------------------------------------------------

local function crumb(step)
    pcall(function()
        local body = fileRead(CRUMB) or ""
        local lines = {}
        for line in body:gmatch("[^\n]+") do lines[#lines + 1] = line end
        local okT, stamp = pcall(os.date, "%m-%d %H:%M:%S")
        lines[#lines + 1] = (okT and stamp or "?") .. "  "
            .. tostring(game.JobId):sub(1, 8) .. "  " .. tostring(step):sub(1, 150)
        fileWrite(CRUMB, table.concat(lines, "\n", math.max(1, #lines - 299)) .. "\n")
    end)
end

local function crashedStep()
    local body = fileRead(CRUMB)
    if not body then return nil end
    local started, last
    for line in body:gmatch("[^\r\n]+") do
        local step = line:match("run: (.*)$")
        if step == "start" then
            started, last = true, nil
        elseif step == "done" then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or "starting") or nil
end

-- ---------------------------------------------------------------------------
-- config model
-- ---------------------------------------------------------------------------

local function reindex()
    S.values, S.swaps = {}, {}
    local section = "skins"
    for _, line in ipairs(S.lines) do
        local h = heading(line)
        if h then
            section = h
        elseif section == "skins" and swapParts(line) then
            local w, owned, target = swapParts(line)
            S.swaps[w] = S.swaps[w] or {}
            S.swaps[w][owned] = target
        else
            local k, v = keyValue(line)
            if k then
                S.values[section] = S.values[section] or {}
                S.values[section][k] = v
            end
        end
    end
end

local function configText() return joinLines(S.lines) end
local function remark() S.dirty = configText() ~= S.clean end

local function loadConfig()
    local raw = fileRead(FILE) or ""
    S.lines, S.base = splitLines(raw), raw
    reindex()
    S.clean, S.dirty, S.readable = configText(), false, true
end

local function sectionValues(name) return S.values[name] or {} end

local function setMapping(section, key, value)
    if S.busy or not S.readable then return end
    local out, current, found = {}, "skins", false
    for _, line in ipairs(S.lines) do
        local h = heading(line)
        if h then current = h end
        local k = (not h) and keyValue(line) or nil
        if current == section and k == key then
            if not found and value ~= nil then out[#out + 1] = key .. "=" .. value end
            found = true
        else
            out[#out + 1] = line
        end
    end
    if not found and value ~= nil then
        local at
        if section == "skins" then
            at = 1
        else
            current = "skins"
            for i, line in ipairs(out) do
                local h = heading(line)
                if h then current = h end
                if current == section then at = i + 1 end
            end
            if not at then
                out[#out + 1] = ""
                out[#out + 1] = "[" .. titleCase(section) .. "]"
                at = #out + 1
            end
        end
        table.insert(out, at, key .. "=" .. value)
    end
    S.lines = out
    reindex()
    remark()
end

local function setSwap(weapon, owned, target)
    if S.busy or not S.readable then return end
    local out, section, lastSkin = {}, "skins", 0
    for _, line in ipairs(S.lines) do
        local h = heading(line)
        if h then section = h end
        local keep = true
        if section == "skins" and not h then
            local w, o = swapParts(line)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = line
            if section == "skins" and not h then lastSkin = #out end
        end
    end
    if target ~= nil then
        table.insert(out, lastSkin + 1, weapon .. " | " .. owned .. " > " .. target)
    end
    S.lines = out
    reindex()
    remark()
end

-- The engine trades two models per line, so one model can only be the target
-- of a single line: it silently keeps whichever it read last. These are the
-- lines it would drop.
local function clashes()
    local out, section, claimed = {}, "skins", {}
    local function claim(label, model)
        if model == nil then return end
        if claimed[model] then
            out[#out + 1] = label
        else
            claimed[model] = true
        end
    end
    local swaps = {}
    for _, line in ipairs(S.lines) do
        local h = heading(line)
        if h then
            section = h
        elseif section == "skins" then
            local w, o, t = swapParts(line)
            if w then
                swaps[#swaps + 1] = { w .. " | " .. o .. " > " .. t, t }
            else
                local k, v = keyValue(line)
                if k and v then
                    local low = v:lower()
                    if low ~= "default" and low ~= "standard" then claim(k .. " -> " .. v, v) end
                end
            end
        elseif section == "finishers" or section == "charms" then
            local k, v = keyValue(line)
            if k and v then
                local model = (section == "charms") and (v:match("^(Season %d+)%s") or v) or v
                claim(k .. " -> " .. v, model)
            end
        end
    end
    -- The engine applies the swap lines after the plain Weapon=Skin lines.
    for _, pair in ipairs(swaps) do claim(pair[1], pair[2]) end
    return out
end

local function clashMessage()
    local bad = clashes()
    if #bad == 0 then return nil end
    return "Two lines render the same model, the engine keeps one: " .. table.concat(bad, ", ")
end

-- Makes a change, then takes it back if it introduced a clash.
local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        reindex()
        remark()
        setStatus(false, "%s is already used by another line", tostring(what))
        if notify then notify("Conflict", S.status, "triangle-alert", 6) end
        return false
    end
    return true
end

-- ---------------------------------------------------------------------------
-- hands: [NoHands] holds Weapon=true lines, and All=true for every weapon,
-- which a Weapon=false line then carves an exception out of.
-- ---------------------------------------------------------------------------

local function handsHidden(weapon)
    local v = sectionValues("nohands")
    local own = v[weapon] and tostring(v[weapon]):lower()
    if own == "true" then return true end
    if own == "false" then return false end
    return tostring(v.All or ""):lower() == "true"
end

local function setHands(weapon, hidden)
    local all = tostring(sectionValues("nohands").All or ""):lower() == "true"
    if hidden == all then
        setMapping("nohands", weapon, nil)
    else
        setMapping("nohands", weapon, hidden and "true" or "false")
    end
end

-- ---------------------------------------------------------------------------
-- history, loadouts, share codes
-- ---------------------------------------------------------------------------

local H = { SEP = "--@@ ", max = 10 }

function H.list()
    local body = fileRead(HISTORY)
    local out = {}
    if not body then return out end
    local current
    for line in (body:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        if line:sub(1, #H.SEP) == H.SEP then
            current = { stamp = line:sub(#H.SEP + 1), body = {} }
            out[#out + 1] = current
        elseif current then
            current.body[#current.body + 1] = line
        end
    end
    for _, entry in ipairs(out) do
        while entry.body[#entry.body] == "" do entry.body[#entry.body] = nil end
        entry.text, entry.body = table.concat(entry.body, "\n"), nil
    end
    return out
end

function H.push(body)
    if type(body) ~= "string" or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, "%Y-%m-%d %H:%M")
    table.insert(list, 1, { stamp = (okT and stamp) or "earlier", text = body })
    local out = {}
    for i = 1, math.min(#list, H.max) do
        out[#out + 1] = H.SEP .. list[i].stamp .. "\n" .. list[i].text:gsub("\n+$", "")
    end
    fileWrite(HISTORY, table.concat(out, "\n") .. "\n")
end

-- Meaningful lines only, so comments and blank lines never read as a change.
local function meaningful(text)
    local set, order = {}, {}
    for line in ((text or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        line = trim(line)
        if line ~= "" and line:sub(1, 2) ~= "--" and not set[line] then
            set[line] = true
            order[#order + 1] = line
        end
    end
    return set, order
end

function H.diff(old, new)
    local a = meaningful(old)
    local b, bOrder = meaningful(new)
    local _, aOrder = meaningful(old)
    local added, removed = {}, {}
    for _, line in ipairs(bOrder) do if not a[line] then added[#added + 1] = line end end
    for _, line in ipairs(aOrder) do if not b[line] then removed[#removed + 1] = line end end
    return added, removed
end

function H.shareCode(text)
    local _, order = meaningful(text)
    return "RSC1:" .. base64(table.concat(order, "\n"))
end

function H.loadoutPath(n) return string.format(LOADOUT, n) end

function H.loadout(n)
    local body = fileRead(H.loadoutPath(n))
    if not body or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {
        name = (name and name ~= "") and name or ("Loadout " .. n),
        text = (body:gsub("^%-%- loadout: [^\n]*\n", "")),
    }
end

function H.saveLoadout(n, name, text)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = "Loadout " .. n end
    if not fileWrite(H.loadoutPath(n), "-- loadout: " .. name .. "\n" .. text) then
        return nil, "This executor cannot write files"
    end
    return name
end

function H.loadoutNames()
    local out = {}
    for n = 1, LOADOUTS do
        local slot = H.loadout(n)
        out[n] = string.format("%d. %s", n, slot and slot.name or "empty")
    end
    return out
end

-- ---------------------------------------------------------------------------
-- settings
-- ---------------------------------------------------------------------------

local function flag(body, key, default)
    local got = body:match(key .. "%s*=%s*([01])")
    if got == nil then return default end
    return got == "1"
end

local function loadSettings()
    local body = fileRead(SETTINGS)
    if not body then return false end
    Cfg.autoapply    = flag(body, "autoapply", Cfg.autoapply)
    Cfg.safe         = flag(body, "safe", Cfg.safe)
    Cfg.strictEngine = flag(body, "strictengine", Cfg.strictEngine)
    Cfg.fps          = flag(body, "fps", Cfg.fps)
    Cfg.ownedOnly    = flag(body, "ownedonly", Cfg.ownedOnly)
    local n = body:match("notify%s*=%s*(%a+)")
    if n == "all" or n == "errors" or n == "off" then Cfg.notify = n end
    local ns = body:match("notifystyle%s*=%s*(%a+)")
    if ns == "both" or ns == "matcha" or ns == "roblox" then Cfg.notifyStyle = ns end
    local th = body:match("theme%s*=%s*([^\r\n]+)")
    if th and trim(th) ~= "" then Cfg.theme = trim(th) end
    return true
end

local function saveSettings()
    fileWrite(SETTINGS, table.concat({
        "autoapply=" .. (Cfg.autoapply and 1 or 0),
        "safe=" .. (Cfg.safe and 1 or 0),
        "strictengine=" .. (Cfg.strictEngine and 1 or 0),
        "fps=" .. (Cfg.fps and 1 or 0),
        "ownedonly=" .. (Cfg.ownedOnly and 1 or 0),
        "notify=" .. tostring(Cfg.notify),
        "notifystyle=" .. tostring(Cfg.notifyStyle),
        "theme=" .. (tostring(Cfg.theme):gsub("[\r\n]", " ")),
    }, "\n") .. "\n")
end

-- ---------------------------------------------------------------------------
-- saving the config
-- ---------------------------------------------------------------------------

local function saveConfig()
    if not S.readable then
        setStatus(false, "Reload the config before saving")
        return false
    end
    if not Host.writefile then
        setStatus(false, "This executor has no writefile, the config cannot be saved")
        return false
    end
    -- A missing file and an empty file both mean a first run, and S.base is ""
    -- for both. Comparing nil against "" would refuse the first write forever.
    local current = fileRead(FILE) or ""
    if current ~= S.base then
        setStatus(false, "The config changed outside this window - reload first")
        return false
    end
    local body = configText()
    if current == body then
        S.clean, S.dirty = body, false
        return true
    end
    if current ~= "" then
        if not fileWrite(BACKUP, current) or fileRead(BACKUP) ~= current then
            setStatus(false, "Backup failed - nothing was written")
            return false
        end
        H.push(current)
    end
    if not fileWrite(FILE, body) or fileRead(FILE) ~= body then
        if current ~= "" then fileWrite(FILE, current) end
        setStatus(false, "The write did not verify - rolled back")
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end

-- ---------------------------------------------------------------------------
-- engine
-- ---------------------------------------------------------------------------

local CRC_TABLE

local function buildCrcTable()
    local function bxor(a, b)
        local r, bit = 0, 1
        while a > 0 or b > 0 do
            local x, y = a % 2, b % 2
            if x ~= y then r = r + bit end
            a = (a - x) / 2
            b = (b - y) / 2
            bit = bit * 2
        end
        return r
    end
    local t = {}
    for i = 0, 255 do
        local c = i
        for _ = 1, 8 do
            if c % 2 == 1 then c = bxor((c - 1) / 2, 0xEDB88320) else c = c / 2 end
        end
        t[i] = c
    end
    t.bxor = bxor
    return t
end

-- bit32 is missing on several executors. The arithmetic path is slower and
-- always there; both produce 6432b2f1 for the pinned engine.
local function crc32(s)
    local b32 = rawget(env, "bit32")
    if type(b32) == "table" then
        local crc = 0xFFFFFFFF
        for i = 1, #s do
            crc = b32.bxor(crc, s:byte(i))
            for _ = 1, 8 do
                local mask = b32.band(crc, 1) == 1 and 0xFFFFFFFF or 0
                crc = b32.bxor(b32.rshift(crc, 1), b32.band(0xEDB88320, mask))
            end
        end
        return b32.bnot(crc) % 0x100000000
    end
    CRC_TABLE = CRC_TABLE or buildCrcTable()
    local bxor = CRC_TABLE.bxor
    local crc = 0xFFFFFFFF
    for i = 1, #s do
        crc = bxor(CRC_TABLE[bxor(crc % 256, s:byte(i))], math.floor(crc / 256))
    end
    return bxor(crc, 0xFFFFFFFF)
end

-- engine/main.lua line 153 is:
--
--     if not pcall(memory_read, "int", game.Address) then
--         return
--     end
--
-- so on an executor without memory_read and Instance.Address the engine loads,
-- returns immediately and sets nothing. The old code then sat waiting 150
-- seconds for a state table that was never coming and blamed the timeout. This
-- is checked before anything is downloaded, and names the missing piece.
-- Which back end this executor can drive. The memory one wants memory_read
-- and Instance.Address; the instance one wants nothing beyond ordinary Roblox,
-- so there is always an answer now.
local function engineBackEnd()
    local hasMemory = type(rawget(env, "memory_read")) == "function"
    local okAddress, address = pcall(function() return game.Address end)
    if hasMemory and okAddress and address ~= nil then
        return "memory", "memory_read and Instance.Address are both here"
    end
    return "instance", hasMemory and "Instance.Address is missing, using the instance back end"
        or "no memory access, using the instance back end"
end

local function engineCanRun()
    return true, (select(2, engineBackEnd()))
end

local function localEngine()
    for _, path in ipairs(ENGINE_FILES) do
        local body = fileRead(path)
        if body and #body > 1000 then return body, path end
    end
    return nil
end

local function engineSource()
    local backEnd = engineBackEnd()

    if backEnd == "instance" then
        for _, path in ipairs(INSTANCE_ENGINE_FILES) do
            local body = fileRead(path)
            if body and #body > 1000 then return body, "local " .. path end
        end
        if Cfg.strictEngine then
            return nil, "no local instance engine file and strict engine is on"
        end
        for _, url in ipairs(INSTANCE_ENGINE_URLS) do
            local body = fetch(url)
            if body and #body > 1000 then return body, "instance back end" end
        end
        return nil, "the instance engine did not download"
    end

    local body, path = localEngine()
    if body then return body, "local " .. path end
    if Cfg.strictEngine then
        return nil, "no local engine file and strict engine is on"
    end
    for _, url in ipairs(ENGINE_URLS) do
        body = fetch(url)
        if body and #body > 1000 then break end
        body = nil
    end
    if not body then
        return nil, "the engine did not download - tried " .. #ENGINE_URLS .. " addresses"
    end
    -- The CRC pin guards the memory engine only; the instance one is this
    -- repo's own file and moves with the window.
    local got = string.format("%08x", crc32(body))
    if ENGINE_CRC ~= "" and got ~= ENGINE_CRC then
        return nil, "engine CRC mismatch: expected " .. ENGINE_CRC .. ", got " .. got
    end
    return body, "engine " .. got
end

local function weaponsFolder()
    local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
    local assets = scripts and scripts:FindFirstChild("Assets")
    local models = assets and assets:FindFirstChild("ViewModels")
    return models and models:FindFirstChild("Weapons") or nil
end

-- Instance.Address is an executor extension, not Roblox, and the engine does
-- pointer arithmetic on it. Each reason for not being able to run gets its own
-- sentence instead of all of them collapsing into "join a match".
local function applyContext()
    local ok, result, why = pcall(function()
        local id = tonumber(game.GameId)
        if id ~= RIVALS_ID then
            return nil, "This is not RIVALS - join the game first"
        end
        if not game:IsLoaded() then
            return nil, "The place is still loading"
        end
        local job = game.JobId
        if type(job) ~= "string" or job == "" then
            return nil, "No server id yet - give it a moment"
        end
        local folder = weaponsFolder()
        if not folder or #folder:GetChildren() == 0 then
            return nil, "Join a match and let the weapon models load"
        end
        -- The memory back end keys a run on wf.Address. The instance one has
        -- no address, so the folder's debug id stands in: stable for the life
        -- of the folder, new when the server is, which is all the key is for.
        local address = folder.Address
        if address == nil then
            local okId, debugId = pcall(function() return folder:GetDebugId(16) end)
            address = (okId and type(debugId) == "string" and debugId ~= "") and ("dbg:" .. debugId)
                or ("ref:" .. tostring(folder))
        end
        return { key = job .. ":" .. tostring(address), wf = address }, nil
    end)
    if not ok then return nil, "Could not read the weapon models: " .. tostring(result) end
    return result, why
end

local function upstreamBusy()
    local stamp = G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= "number" or tick() - stamp >= 180 then return false end
    local job = G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local function applyConfig(panic)
    local canRun, reason = engineCanRun()
    if not canRun then
        setStatus(false, "Cannot apply - %s", reason)
        if notify then notify("This executor cannot run the engine", reason, "triangle-alert", 10) end
        return false
    end
    local context, why = applyContext()
    if not context then
        why = why or "Join a match and let the weapon models load"
        setStatus(false, "%s", why)
        if notify then notify("Cannot apply", why, "triangle-alert", 6) end
        return false
    end
    if upstreamBusy() then
        setStatus(false, "The engine is already running")
        if notify then notify("Busy", "The engine is already running", "clock", 4) end
        return false
    end
    if not panic then
        if not saveConfig() then
            if notify then notify("Save failed", S.status, "triangle-alert", 6) end
            return false
        end
        local clash = clashMessage()
        if clash then
            setStatus(false, "%s", clash)
            if notify then notify("Conflict", clash, "triangle-alert", 7) end
            return false
        end
    end

    local body = panic and "-- panic\n" or configText()
    G.__RSC_SAFE = Cfg.safe or nil
    G.__RSC_FPS = Cfg.fps or nil
    G.__RSC_NOTIFY = Cfg.notify
    G.__RSC_NOTIFY_STYLE = Cfg.notifyStyle
    G.__RSC_CONFIG_OVERRIDE = panic and "-- panic" or nil
    G.__RSC_PROGRESS = { 0, "Starting" }

    S.busy, S.stage = true, "preparing"
    local ok, note = pcall(function()
        local previous = G.__RIVALS_SKIN_CHANGER_STATE
        if previous and previous.wfAddr == context.wf and previous.jobId == game.JobId
            and previous.deltaVersion == "4.1" and type(previous.applyChanges) == "function" then
            S.stage = "applying the difference"
            crumb("run: delta apply")
            G.__RSC_CONFIG_OVERRIDE = nil
            local done, message = pcall(previous.applyChanges, body)
            if not done then error(tostring(message), 0) end
            return tostring(message or "Applied the changes")
        end

        crumb("run: start")
        local source, label = engineSource()
        if not source then error(tostring(label), 0) end
        S.stage = "loading the engine"
        local fn, compileError = loadstring(source)
        if type(fn) ~= "function" then
            error("The engine did not compile: " .. tostring(compileError), 0)
        end
        S.stage = "engine running"
        local before = G.__RIVALS_SKIN_CHANGER_STATE
        local ran, runError = pcall(fn)
        if not ran then error(tostring(runError), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= context.key then
                error("The server changed while applying - run it again", 0)
            end
            local finished = G.__RIVALS_SKIN_CHANGER_STATE
            if type(finished) == "table" and finished ~= before
                and finished.wfAddr == context.wf and not upstreamBusy() then
                local problems = G.__RSC_PROBLEMS
                local count = type(problems) == "table" and #problems or 0
                S.stage = "done"
                crumb("run: done")
                return string.format("Applied (%s)%s", label,
                    count > 0 and (", " .. count .. " warning(s)") or "")
            end
            task.wait(0.3)
        end
        error("The engine did not finish within 150 seconds", 0)
    end)
    S.busy = false
    G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if notify then notify("Engine", tostring(note), "circle-check", 5) end
        if not panic then
            local current = fileRead(FILE)
            if current then S.base = current end
        end
    else
        local stage = S.stage or "unknown"
        crumb("run: failed at " .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, "%s failed - %s", stage, tostring(note):sub(1, 150))
        if notify then notify("Engine failed", stage .. ": " .. tostring(note):sub(1, 120), "triangle-alert", 8) end
    end
    return ok
end

local function runJob(label, fn)
    if S.busy then
        if notify then notify("Busy", "Something is already running", "clock", 3) end
        return
    end
    setStatus(true, "%s", label)
    task.spawn(function()
        local ok, err = pcall(fn)
        if not ok then
            setStatus(false, "%s", tostring(err):gsub("^.-:%d+: ", ""):sub(1, 150))
            if notify then notify("Error", S.status, "triangle-alert", 7) end
        end
    end)
end

-- ---------------------------------------------------------------------------
-- inventory
--
-- The old build walked Luau's registry with memory_read and per-build struct
-- offsets. getgc plus getupvalues finds the same table without caring where
-- Roblox moved its fields this week, and most executors have both.
-- ---------------------------------------------------------------------------

local Inventory = { data = nil, why = "not read yet" }

local function looksLikeInventory(t)
    if type(t) ~= "table" then return false end
    local count, good = 0, 0
    for key, value in pairs(t) do
        if type(key) ~= "string" then return false end
        count = count + 1
        if value == true or type(value) == "table" then good = good + 1 end
        if count > 400 then break end
    end
    return count >= 8 and good == count
end

local function readInventory()
    if not Host.getgc then
        Inventory.data, Inventory.why = nil, "this executor has no getgc"
        return false
    end
    local ok = pcall(function()
        local found
        for _, value in ipairs(Host.getgc(true)) do
            if type(value) == "table" and rawget(value, "CosmeticInventory") ~= nil then
                local inv = rawget(value, "CosmeticInventory")
                if looksLikeInventory(inv) then found = inv; break end
            end
        end
        if not found and Host.getupvalues then
            for _, value in ipairs(Host.getgc(true)) do
                if type(value) == "function" then
                    local good, ups = pcall(Host.getupvalues, value)
                    if good and type(ups) == "table" then
                        for _, up in pairs(ups) do
                            if type(up) == "table" then
                                local inv = rawget(up, "CosmeticInventory")
                                if looksLikeInventory(inv) then found = inv; break end
                            end
                        end
                    end
                end
                if found then break end
            end
        end
        if not found then return end
        local out = {}
        for name, value in pairs(found) do
            if value == true then
                out[name] = true
            elseif type(value) == "table" then
                local on = {}
                for weapon in pairs(value) do on[weapon] = true end
                out[name] = on
            end
        end
        Inventory.data = next(out) and out or nil
    end)
    if Inventory.data then
        local n = 0
        for _ in pairs(Inventory.data) do n = n + 1 end
        Inventory.why = n .. " items read"
        return true
    end
    Inventory.why = ok and "the inventory table was not found - join a match and try again"
        or "reading the inventory errored"
    return false
end

local function owns(name, weapon)
    local entry = Inventory.data and Inventory.data[name]
    if entry == true then return true end
    if type(entry) ~= "table" then return false end
    return weapon == nil or entry.IsUniversal == true or entry[weapon] == true
end

local function ownedFilterOn() return Cfg.ownedOnly and Inventory.data ~= nil end

-- ---------------------------------------------------------------------------
-- catalog
-- ---------------------------------------------------------------------------

local Cat = {
    weapons = {}, byName = {}, wraps = {}, finishers = {}, charms = {},
    skyFaces = {}, loaded = false, note = "not loaded",
}

local function decodeJson(body)
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    return ok and data or nil
end

local function jsArray(source, name)
    local encoded = source and source:match("window%." .. name .. "%s*=%s*(%b[])")
    return encoded and decodeJson(encoded) or nil
end

local function imageUrl(src)
    if type(src) ~= "string" or src == "" then return nil end
    if src:find("^https?://") then return src end
    return SITE .. src
end

local function loadCatalog()
    crumb("catalog: start")
    pcall(readInventory)

    local weapons, byName = {}, {}

    local map = decodeJson(fetch(SITE .. "skin_icon_map.json") or "")
    if type(map) == "table" then
        map.Unobtainable = nil
        for weapon, skins in pairs(map) do
            if type(skins) == "table" then
                local entry = { name = weapon, skins = {}, info = {} }
                for skin, data in pairs(skins) do
                    if type(data) == "table" then
                        entry.info[skin] = { src = data.src, rarity = data.rarity }
                    end
                    if type(skin) == "string" and skin ~= "Standard" and skin ~= "Default" then
                        entry.skins[#entry.skins + 1] = skin
                    end
                end
                table.sort(entry.skins)
                entry.icon = entry.info.Standard and entry.info.Standard.src
                byName[weapon] = entry
            end
        end
    end

    -- Weapons the game itself has models for, so a brand new one still lists.
    pcall(function()
        local folder = weaponsFolder()
        if not folder then return end
        for _, model in ipairs(folder:GetChildren()) do
            if model.Name ~= "Unobtainable" then
                byName[model.Name] = byName[model.Name]
                    or { name = model.Name, skins = {}, info = {} }
            end
        end
    end)

    -- Slots from the site's own weapon table, over the built-in list.
    local slots = {}
    for name, slot in pairs(WEAPON_SLOTS) do slots[name] = slot end
    pcall(function()
        local page = fetch(SITE)
        local encoded = page and page:match("const%s+OFFICIAL_WEAPON_DATA%s*=%s*(%b[])%s*;")
        for _, w in ipairs(encoded and decodeJson(encoded) or {}) do
            if type(w) == "table" and type(w.name) == "string" and type(w.category) == "string" then
                slots[w.name] = w.category
            end
        end
    end)

    for name, entry in pairs(byName) do
        entry.slot = slots[name] or "Other"
        weapons[#weapons + 1] = entry
    end
    table.sort(weapons, function(a, b) return a.name < b.name end)

    local wraps = {}
    local WRAP_RARITY = { "Common", "Rare", "Legendary", "Mythical", "Unique", "Genuine", "Unobtainable" }
    local wrapsJs = fetch(SITE .. "assets/wraps.js")
    for _, row in ipairs(jsArray(wrapsJs, "WRAPS") or {}) do
        if type(row) == "table" and type(row[1]) == "string" and not row[1]:find("MISSING_", 1, true) then
            local slug = row[1]:lower():gsub("[^a-z0-9]+", "-"):gsub("^%-+", ""):gsub("%-+$", "")
            wraps[#wraps + 1] = {
                name = row[1],
                rarity = WRAP_RARITY[(tonumber(row[2]) or 0) + 1],
                src = "assets/images/wrapicons/" .. slug .. ".png",
            }
        end
    end
    table.sort(wraps, function(a, b) return a.name < b.name end)

    local finishers, charms = {}, {}
    local cosJs = fetch(SITE .. "assets/cosmetics.js")
    for _, kind in ipairs({
        { list = finishers, key = "FINISHERS", dir = "assets/images/finishers/" },
        { list = charms,    key = "CHARMS",    dir = "assets/images/charms/" },
    }) do
        for _, row in ipairs(jsArray(cosJs, kind.key) or {}) do
            if type(row) == "table" and type(row[1]) == "string"
                and not row[1]:find("MISSING_", 1, true) then
                kind.list[#kind.list + 1] = {
                    name = row[1],
                    rarity = row[2],
                    src = (type(row[3]) == "string" and row[3] ~= "") and (kind.dir .. row[3]) or nil,
                }
            end
        end
        table.sort(kind.list, function(a, b) return a.name < b.name end)
    end

    local skyFaces = {}
    for name, face in pairs(SKY_FACES) do skyFaces[name] = face end
    local skies = decodeJson(fetch(SITE .. "assets/skyboxes.json") or "")
    if type(skies) == "table" and type(skies.skyboxes) == "table" then
        for _, sky in ipairs(skies.skyboxes) do
            if type(sky) == "table" and type(sky.name) == "string"
                and type(sky.faces) == "table" and sky.faces.ft then
                skyFaces[sky.name:lower()] = tostring(sky.faces.ft)
            end
        end
    end

    Cat.weapons, Cat.byName = weapons, byName
    Cat.wraps, Cat.finishers, Cat.charms = wraps, finishers, charms
    Cat.skyFaces = skyFaces
    Cat.loaded = #weapons > 0

    local skinCount = 0
    for _, entry in ipairs(weapons) do skinCount = skinCount + #entry.skins end
    Cat.note = string.format("%d weapons, %d skins, %d wraps, %d finishers, %d charms",
        #weapons, skinCount, #wraps, #finishers, #charms)
    crumb("catalog: " .. Cat.note)
    return Cat.loaded
end

local function weaponEntry(name) return Cat.byName[name] end

local function weaponsInSlot(slot)
    local out = {}
    for _, entry in ipairs(Cat.weapons) do
        if slot == "All" or (entry.slot or "Other") == slot then out[#out + 1] = entry.name end
    end
    table.sort(out)
    return out
end

local function skinNames(weapon, includeDefault, onlyOwned)
    local entry = weaponEntry(weapon)
    local out = {}
    if includeDefault then out[1] = "Default" end
    for _, skin in ipairs(entry and entry.skins or {}) do
        if not onlyOwned or owns(skin, weapon) or (S.swaps[weapon] or {})[skin] ~= nil then
            out[#out + 1] = skin
        end
    end
    return out
end

local function cosmeticNames(list, onlyOwned, values)
    local out = {}
    for _, item in ipairs(list) do
        if not onlyOwned or owns(item.name) or (values and values[item.name] ~= nil) then
            out[#out + 1] = item.name
        end
    end
    return out
end

local function cosmeticInfo(list, name)
    for _, item in ipairs(list) do if item.name == name then return item end end
    return nil
end

-- ---------------------------------------------------------------------------
-- sound preview
--
-- The old build patched the game's own equip-sound string constants in memory
-- and waited for the player to switch weapons. A Sound instance plays the same
-- asset immediately and works wherever Instance.new does.
-- ---------------------------------------------------------------------------

local previewSound

local function playPreview(id)
    local digits = tostring(id or ""):match("(%d+)")
    if not digits then return false, "That slot is muted - there is nothing to play" end
    if previewSound then
        pcall(function() previewSound:Destroy() end)
        previewSound = nil
    end
    local ok, err = pcall(function()
        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://" .. digits
        sound.Volume = 1
        sound.Parent = SoundService
        previewSound = sound
        sound:Play()
        task.delay(6, function()
            if previewSound == sound then previewSound = nil end
            pcall(function() sound:Destroy() end)
        end)
    end)
    if not ok then return false, "Could not play it: " .. tostring(err) end
    return true, "Playing " .. digits
end

-- ---------------------------------------------------------------------------
-- diagnostics
-- ---------------------------------------------------------------------------

local function diagnose()
    local out = {}
    local function add(level, what, tip)
        out[#out + 1] = string.format("[%s] %s%s", level, what, tip and ("  -  " .. tip) or "")
    end

    local context, why = applyContext()
    if context then
        add("ok", "In RIVALS with the weapon models loaded")
    else
        add("fail", why or "Cannot reach the weapon models", "Join a match and wait a few seconds")
    end

    local missing = {}
    for _, name in ipairs({ "readfile", "writefile", "isfile" }) do
        if not Host[name] then missing[#missing + 1] = name end
    end
    if #missing == 0 then
        add("ok", "The executor has the file functions this window needs")
    else
        add("fail", "Missing: " .. table.concat(missing, ", "), "Config saving and history will not work")
    end

    local optional = {}
    for _, name in ipairs({ "setclipboard", "getgc", "listfiles", "delfile" }) do
        if not Host[name] then optional[#optional + 1] = name end
    end
    if #optional > 0 then
        add("warn", "Not available: " .. table.concat(optional, ", "), "Only extras use these")
    end

    add(Inventory.data and "ok" or "warn",
        Inventory.data and ("Inventory read - " .. Inventory.why)
            or ("Inventory not read - " .. Inventory.why),
        not Inventory.data and "The lists show everything instead" or nil)

    add(Cat.loaded and "ok" or "warn",
        Cat.loaded and ("Site lists loaded - " .. Cat.note) or "The site's lists did not load",
        not Cat.loaded and "Check your connection, then Reload lists" or nil)

    if not S.readable then
        add("fail", "The config could not be read", "Press Reload config")
    else
        local bad = clashes()
        if #bad > 0 then
            add("warn", "Lines that share a model: " .. table.concat(bad, ", "):sub(1, 110),
                "The engine keeps one of them - change the other")
        else
            add("ok", "Config readable with no clashing lines")
        end

        local unknown = {}
        for weapon, skin in pairs(sectionValues("skins")) do
            local entry = weaponEntry(weapon)
            if Cat.loaded and skin:lower() ~= "default"
                and (not entry or not entry.info[skin]) then
                unknown[#unknown + 1] = weapon .. "=" .. skin
            end
        end
        if #unknown > 0 then
            table.sort(unknown)
            add("warn", "Names not in the lists: " .. table.concat(unknown, ", "):sub(1, 110),
                "Check the spelling, or reload the lists")
        end
    end

    local crashed = crashedStep()
    add(crashed and "warn" or "ok",
        crashed and ("The last run stopped at \"" .. crashed:sub(1, 50) .. "\"")
            or "The last engine run finished",
        crashed and "If it keeps happening, copy the log for whoever is helping you" or nil)

    for _, path in ipairs(ENGINE_FILES) do
        if fileExists(path) then
            add("warn", "A local engine copy is used instead of the published one (" .. path .. ")",
                "Delete it unless you are testing")
            break
        end
    end

    return out
end

local function supportDump()
    local out = {
        "ETHERIUM " .. VERSION .. " - support output",
        "Place " .. tostring(game.PlaceId) .. "  Game " .. tostring(game.GameId)
            .. "  Job " .. tostring(game.JobId):sub(1, 8),
        "Settings: safe=" .. tostring(Cfg.safe) .. " fps=" .. tostring(Cfg.fps)
            .. " autoapply=" .. tostring(Cfg.autoapply) .. " strict=" .. tostring(Cfg.strictEngine),
        "",
        "--- checks",
    }
    for _, line in ipairs(diagnose()) do out[#out + 1] = line end
    out[#out + 1] = ""
    out[#out + 1] = "--- window log"
    for _, line in ipairs(S.log) do out[#out + 1] = line end
    local engineLog = G.__RSC_LOG
    if type(engineLog) == "table" and #engineLog > 0 then
        out[#out + 1] = ""
        out[#out + 1] = "--- engine log"
        for _, line in ipairs(engineLog) do out[#out + 1] = tostring(line) end
    end
    local trail = fileRead(CRUMB)
    if trail then
        out[#out + 1] = ""
        out[#out + 1] = "--- crash trail"
        out[#out + 1] = trail:sub(-4000)
    end
    return table.concat(out, "\n")
end

-- ---------------------------------------------------------------------------
-- the window
-- ---------------------------------------------------------------------------

loadSettings()
loadConfig()

local WindUI
do
    local body = fetch(UI_URL)
    if type(body) ~= "string" or #body < 50000 then
        warn("[ETHERIUM] WindUI did not download from " .. UI_URL)
        return
    end
    local fn, compileError = loadstring(body)
    if type(fn) ~= "function" then
        warn("[ETHERIUM] WindUI did not compile: " .. tostring(compileError))
        return
    end
    local ok, result = pcall(fn)
    if not ok or type(result) ~= "table" or type(result.CreateWindow) ~= "function" then
        warn("[ETHERIUM] WindUI did not load: " .. tostring(result))
        return
    end
    WindUI = result
end

function notify(title, content, icon, duration)
    pcall(function()
        WindUI:Notify({
            Title = tostring(title),
            Content = tostring(content),
            Icon = icon or "info",
            Duration = duration or 4,
        })
    end)
end

local Window = WindUI:CreateWindow({
    Title = "ETHERIUM",
    Author = "RIVALS cosmetics  |  v" .. VERSION,
    Folder = "Etherium",
    Icon = "sparkles",
    Size = UDim2.fromOffset(880, 620),
    Theme = Cfg.theme,
    NewElements = true,
    HideSearchBar = false,
    Topbar = { Height = 44, ButtonsType = "Mac" },
    OpenButton = {
        Title = "ETHERIUM",
        Enabled = true,
        Draggable = true,
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 2,
    },
})

pcall(function()
    Window:Tag({ Title = "v" .. VERSION, Icon = "tag", Color = Color3.fromHex("#4f7cff") })
end)

-- Sidebar groups --------------------------------------------------------------

local GroupLibrary = Window:Section({ Title = "Library", Opened = true })
local GroupWorld   = Window:Section({ Title = "World and HUD", Opened = true })
local GroupSystem  = Window:Section({ Title = "System", Opened = true })

-- ---------------------------------------------------------------------------
-- Skins
-- ---------------------------------------------------------------------------

local SkinsTab = GroupLibrary:Tab({
    Title = "Skins",
    Desc = "What each weapon looks like",
    Icon = "swords",
})

local skinState = {
    slot = "Primary",
    weapon = nil,
    mode = "Switch",
    owned = nil,
}

local weaponDropdown, skinDropdown, swapOwnedDropdown, swapTargetDropdown
local skinPreviewSection, skinPreviewImage, skinSummary

local function currentSkin(weapon) return sectionValues("skins")[weapon] end

local function swapCount(weapon)
    local n = 0
    for _ in pairs(S.swaps[weapon] or {}) do n = n + 1 end
    return n
end

local function skinArt(weapon, skin)
    local entry = weaponEntry(weapon)
    if not entry then return nil end
    local info = skin and entry.info[skin]
    return imageUrl(info and info.src or entry.icon)
end

-- WindUI's Image element has no setter, so the preview is rebuilt. Destroying
-- the old one first is what keeps them from stacking up.
local function showPreview(weapon, skin)
    if not skinPreviewSection then return end
    if skinPreviewImage then
        pcall(function() skinPreviewImage:Destroy() end)
        skinPreviewImage = nil
    end
    local url = skinArt(weapon, skin)
    if not url then return end
    local ok, image = pcall(function()
        return skinPreviewSection:Image({ Image = url, AspectRatio = "1:1", Radius = 10 })
    end)
    if ok then skinPreviewImage = image end
end

local function refreshSkinSummary()
    if not skinSummary then return end
    local weapon = skinState.weapon
    if not weapon then
        pcall(function() skinSummary:SetDesc("No weapon selected yet.") end)
        return
    end
    local entry = weaponEntry(weapon)
    local swaps = swapCount(weapon)
    local line = string.format("%s  -  skin: %s  -  %d swap%s  -  %d listed  -  hands %s",
        weapon,
        currentSkin(weapon) or "the game's own",
        swaps, swaps == 1 and "" or "s",
        entry and #entry.skins or 0,
        handsHidden(weapon) and "hidden" or "shown")
    pcall(function() skinSummary:SetDesc(line) end)
end

local function ownedSkinNames()
    local out, seen = {}, {}
    for _, map in pairs(S.swaps) do
        for owned in pairs(map) do
            if not seen[owned] then
                seen[owned] = true
                out[#out + 1] = owned
            end
        end
    end
    for _, skin in pairs(sectionValues("skins")) do
        if not seen[skin] then
            seen[skin] = true
            out[#out + 1] = skin
        end
    end
    for _, name in ipairs(skinNames(skinState.weapon, false, ownedFilterOn())) do
        if not seen[name] then
            seen[name] = true
            out[#out + 1] = name
        end
    end
    table.sort(out)
    if #out == 0 then out = { "Default" } end
    return out
end

local function refreshSkinLists()
    local weapon = skinState.weapon
    pcall(function()
        if skinDropdown then
            skinDropdown:Refresh(skinNames(weapon, true, false))
        end
    end)
    pcall(function()
        if swapOwnedDropdown then swapOwnedDropdown:Refresh(ownedSkinNames()) end
    end)
    pcall(function()
        if swapTargetDropdown then swapTargetDropdown:Refresh(skinNames(weapon, false, false)) end
    end)
    refreshSkinSummary()
    showPreview(weapon, currentSkin(weapon))
end

local function selectWeapon(name)
    skinState.weapon = name
    skinState.owned = nil
    refreshSkinLists()
end

SkinsTab:Dropdown({
    Title = "Loadout slot",
    Desc = "Groups the weapon list the way the game does",
    Values = SLOT_ORDER,
    Value = 1,
    Callback = function(slot)
        skinState.slot = slot
        local list = weaponsInSlot(slot)
        pcall(function()
            if weaponDropdown then weaponDropdown:Refresh(list) end
        end)
        if #list > 0 then
            selectWeapon(list[1])
            pcall(function() weaponDropdown:Select(1) end)
        else
            selectWeapon(nil)
        end
    end,
})

weaponDropdown = SkinsTab:Dropdown({
    Title = "Weapon",
    Desc = "The weapon whose look you are changing",
    Values = weaponsInSlot("Primary"),
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(name) selectWeapon(name) end,
})

skinSummary = SkinsTab:Paragraph({
    Title = "Right now",
    Desc = "Loading the skin list...",
})

skinPreviewSection = SkinsTab:Section({ Title = "Preview" })

SkinsTab:Section({ Title = "Equip a skin" })

skinDropdown = SkinsTab:Dropdown({
    Title = "Skin",
    Desc = "Default removes this weapon's line. Works whether or not you own the skin.",
    Values = { "Default" },
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(skin)
        local weapon = skinState.weapon
        if not weapon then return end
        if skin == "Default" then
            guarded(function() setMapping("skins", weapon, nil) end, weapon)
            setStatus(true, "%s back to the game's own look", weapon)
        else
            if not guarded(function() setMapping("skins", weapon, skin) end, skin) then return end
            setStatus(true, "%s is now %s", weapon, skin)
        end
        refreshSkinSummary()
        showPreview(weapon, currentSkin(weapon))
    end,
})

-- Picking a skin only edits the config in memory. The old Matcha window had a
-- Save & Apply button pinned to the footer of every page, so that was never
-- felt; putting it on an Engine tab of its own meant you could choose a skin,
-- close the window and have nothing happen, with nothing saying so. The button
-- belongs where the choice is made.
SkinsTab:Button({
    Title = "Save and apply",
    Desc = "Nothing reaches the game until you press this",
    Icon = "play",
    Callback = function()
        runJob("Applying...", function() applyConfig(false) end)
    end,
})

SkinsTab:Toggle({
    Title = "Hide your hands with this weapon",
    Desc = "Your own first-person arms. Only you see it.",
    Value = false,
    Callback = function(hidden)
        local weapon = skinState.weapon
        if not weapon then return end
        setHands(weapon, hidden)
        refreshSkinSummary()
    end,
})

SkinsTab:Section({ Title = "Swaps" })

SkinsTab:Paragraph({
    Title = "What a swap is",
    Desc = "Makes a skin you already own render as another one. Written as "
        .. "Weapon | Owned > Target, and the owned side has to be a skin you have.",
})

swapOwnedDropdown = SkinsTab:Dropdown({
    Title = "Skin you own",
    Values = { "Default" },
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(name) skinState.owned = name end,
})

swapTargetDropdown = SkinsTab:Dropdown({
    Title = "Should look like",
    Values = { "Default" },
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(name) skinState.target = name end,
})

SkinsTab:Button({
    Title = "Add the swap",
    Icon = "plus",
    Callback = function()
        local weapon, owned, target = skinState.weapon, skinState.owned, skinState.target
        if not weapon then
            notify("No weapon", "Pick a weapon first", "triangle-alert", 4)
            return
        end
        if not owned or not target then
            notify("Incomplete", "Pick both skins first", "triangle-alert", 4)
            return
        end
        if owned == target then
            notify("Same skin", "A swap needs two different skins", "triangle-alert", 4)
            return
        end
        if not guarded(function() setSwap(weapon, owned, target) end, target) then return end
        setStatus(true, "%s | %s > %s", weapon, owned, target)
        notify("Swap added", weapon .. ": " .. owned .. " > " .. target, "circle-check", 4)
        refreshSkinLists()
    end,
})

SkinsTab:Button({
    Title = "Clear this weapon's swaps",
    Icon = "eraser",
    Callback = function()
        local weapon = skinState.weapon
        if not weapon or not S.swaps[weapon] then
            notify("Nothing to clear", "This weapon has no swaps", "info", 3)
            return
        end
        for owned in pairs(S.swaps[weapon]) do setSwap(weapon, owned, nil) end
        setStatus(true, "Cleared the swaps on %s", weapon)
        refreshSkinLists()
    end,
})

SkinsTab:Button({
    Title = "Check for conflicts",
    Icon = "search",
    Callback = function()
        local clash = clashMessage()
        if clash then
            notify("Conflict", clash, "triangle-alert", 8)
        else
            notify("All clear", "Every line renders a different model", "circle-check", 4)
        end
    end,
})

-- ---------------------------------------------------------------------------
-- Cosmetics
-- ---------------------------------------------------------------------------

local CosmeticsTab = GroupLibrary:Tab({
    Title = "Cosmetics",
    Desc = "Wraps, finishers and charms",
    Icon = "shirt",
})

local COS_KINDS = {
    { label = "Wraps", key = "wraps", section = "wraps" },
    { label = "Finishers", key = "finishers", section = "finishers" },
    { label = "Charms", key = "charms", section = "charms" },
}

local cosState = { kind = COS_KINDS[1], owned = nil, target = nil, rank = RANKS[1] }
local cosOwnedDropdown, cosTargetDropdown, cosSummary, cosPreviewSection, cosPreviewImage

local function cosList() return Cat[cosState.kind.key] or {} end

local function showCosPreview(name)
    if not cosPreviewSection then return end
    if cosPreviewImage then
        pcall(function() cosPreviewImage:Destroy() end)
        cosPreviewImage = nil
    end
    local item = name and cosmeticInfo(cosList(), name)
    local url = item and imageUrl(item.src)
    if not url then return end
    local ok, image = pcall(function()
        return cosPreviewSection:Image({ Image = url, AspectRatio = "1:1", Radius = 10 })
    end)
    if ok then cosPreviewImage = image end
end

local function refreshCosSummary()
    if not cosSummary then return end
    local values = sectionValues(cosState.kind.section)
    local set = 0
    for _ in pairs(values) do set = set + 1 end
    local owned = cosState.owned
    local line = string.format("%d %s set out of %d listed.%s",
        set, cosState.kind.label:lower(), #cosList(),
        owned and ("  " .. owned .. " looks like " .. (values[owned] or "itself") .. ".") or "")
    pcall(function() cosSummary:SetDesc(line) end)
end

local function refreshCosLists()
    local values = sectionValues(cosState.kind.section)
    pcall(function()
        if cosOwnedDropdown then
            cosOwnedDropdown:Refresh(cosmeticNames(cosList(), ownedFilterOn(), values))
        end
    end)
    local targets = cosmeticNames(cosList(), false)
    table.insert(targets, 1, "None")
    pcall(function()
        if cosTargetDropdown then cosTargetDropdown:Refresh(targets) end
    end)
    refreshCosSummary()
    showCosPreview(cosState.target)
end

CosmeticsTab:Dropdown({
    Title = "Kind",
    Values = { "Wraps", "Finishers", "Charms" },
    Value = 1,
    Callback = function(label)
        for _, kind in ipairs(COS_KINDS) do
            if kind.label == label then cosState.kind = kind end
        end
        cosState.owned, cosState.target = nil, nil
        refreshCosLists()
    end,
})

cosSummary = CosmeticsTab:Paragraph({ Title = "Right now", Desc = "Loading..." })

cosPreviewSection = CosmeticsTab:Section({ Title = "Preview" })

cosOwnedDropdown = CosmeticsTab:Dropdown({
    Title = "One you own",
    Desc = "The item you actually have",
    Values = { "Loading..." },
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(name)
        cosState.owned = name
        refreshCosSummary()
    end,
})

cosTargetDropdown = CosmeticsTab:Dropdown({
    Title = "Should look like",
    Values = { "None" },
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(name)
        cosState.target = name
        showCosPreview(name)
    end,
})

CosmeticsTab:Dropdown({
    Title = "Charm rank",
    Desc = "Season charms hold every rank, so one has to be named",
    Values = RANKS,
    Value = 1,
    Callback = function(rank) cosState.rank = rank end,
})

CosmeticsTab:Button({
    Title = "Apply this pairing",
    Icon = "check",
    Callback = function()
        local owned, target = cosState.owned, cosState.target
        local section = cosState.kind.section
        if not owned or owned == "Loading..." then
            notify("Nothing picked", "Choose one you own first", "triangle-alert", 4)
            return
        end
        if not target or target == "None" then
            setMapping(section, owned, nil)
            setStatus(true, "%s renders as itself again", owned)
            refreshCosLists()
            return
        end
        local value = target
        if cosState.kind.key == "charms" and target:match("^Season %d+$") then
            value = target .. " " .. (cosState.rank or RANKS[1])
        end
        if not guarded(function() setMapping(section, owned, value) end, value) then return end
        setStatus(true, "%s looks like %s", owned, value)
        notify(cosState.kind.label, owned .. " > " .. value, "circle-check", 4)
        refreshCosLists()
    end,
})

CosmeticsTab:Button({
    Title = "Clear every pairing of this kind",
    Icon = "eraser",
    Callback = function()
        local section = cosState.kind.section
        local names = {}
        for key in pairs(sectionValues(section)) do names[#names + 1] = key end
        for _, key in ipairs(names) do setMapping(section, key, nil) end
        setStatus(true, "Cleared %d %s", #names, cosState.kind.label:lower())
        refreshCosLists()
    end,
})

-- ---------------------------------------------------------------------------
-- Sky and lighting
-- ---------------------------------------------------------------------------

local SkyTab = GroupWorld:Tab({ Title = "Sky", Desc = "Skybox and lighting", Icon = "cloud" })

local skyPreviewSection, skyPreviewImage

local function showSkyPreview(name)
    if not skyPreviewSection then return end
    if skyPreviewImage then
        pcall(function() skyPreviewImage:Destroy() end)
        skyPreviewImage = nil
    end
    local face = name and Cat.skyFaces[tostring(name):lower()]
    if not face then return end
    local ok, image = pcall(function()
        return skyPreviewSection:Image({
            Image = SITE .. "assets/images/skies/" .. face .. ".png",
            AspectRatio = "16:9",
            Radius = 10,
        })
    end)
    if ok then skyPreviewImage = image end
end

skyPreviewSection = SkyTab:Section({ Title = "Preview" })

do
    local values = { "The game's own" }
    for _, name in ipairs(SKY_PRESETS) do values[#values + 1] = name end
    SkyTab:Dropdown({
        Title = "Skybox",
        Desc = "Shows on the next map load",
        Values = values,
        Value = 1,
        SearchBarEnabled = true,
        Callback = function(name)
            -- Per-face ids would win over the preset, so they go first.
            for _, key in ipairs({ "All", "BK", "DN", "FT", "LF", "RT", "UP", "Force" }) do
                setMapping("skybox", key, nil)
            end
            if name == "The game's own" then
                setMapping("skybox", "Preset", nil)
                showSkyPreview(nil)
            else
                setMapping("skybox", "Preset", name)
                showSkyPreview(name)
            end
            setStatus(true, "Sky: %s", name)
        end,
    })
end

SkyTab:Dropdown({
    Title = "Lighting",
    Values = { "Normal", "Dark", "Match the sky" },
    Value = 1,
    Callback = function(choice)
        local value = (choice == "Dark" and "dark") or (choice == "Match the sky" and "match") or nil
        setMapping("lighting", "Preset", value)
        setStatus(true, "Lighting: %s", choice)
    end,
})

SkyTab:Slider({
    Title = "Brightness",
    Desc = "Over the preset. Leave at 0 to follow the game.",
    Step = 1,
    Value = { Min = 0, Max = 600, Default = 0 },
    Callback = function(v)
        if v == 0 then
            setMapping("lighting", "Brightness", nil)
        else
            setMapping("lighting", "Brightness", string.format("%.2f", v / 100))
        end
    end,
})

SkyTab:Slider({
    Title = "Exposure",
    Desc = "300 is the game's own. Below darkens, above brightens.",
    Step = 1,
    Value = { Min = 0, Max = 600, Default = 300 },
    Callback = function(v)
        if v == 300 then
            setMapping("lighting", "Exposure", nil)
        else
            setMapping("lighting", "Exposure", string.format("%.2f", (v - 300) / 100))
        end
    end,
})

SkyTab:Colorpicker({
    Title = "Ambient",
    Desc = "Lights the shadowed areas",
    Default = Color3.fromHex("#4c5058"),
    Callback = function(color)
        setMapping("lighting", "Ambient", (color:ToHex():lower()))
    end,
})

SkyTab:Colorpicker({
    Title = "Outdoor ambient",
    Desc = "Lights the open areas",
    Default = Color3.fromHex("#8c96a8"),
    Callback = function(color)
        setMapping("lighting", "Outdoor", (color:ToHex():lower()))
    end,
})

SkyTab:Button({
    Title = "Put the lighting back to the game's own",
    Icon = "rotate-ccw",
    Callback = function()
        for _, key in ipairs({ "Brightness", "Exposure", "Ambient", "Outdoor" }) do
            setMapping("lighting", key, nil)
        end
        setStatus(true, "Lighting reset")
    end,
})

SkyTab:Section({ Title = "Your own sky" })

SkyTab:Paragraph({
    Title = "Image ids",
    Desc = "The number in a Roblox image's link. One for all six faces, or one per face. "
        .. "An image the game cannot load crashes Roblox on the next map load, so ids "
        .. "that are not from the changer's own skies are refused unless you force them.",
})

local skyInputs = {}

skyInputs.All = SkyTab:Input({
    Title = "All six faces",
    Placeholder = "10196550367",
    Callback = function(v) skyInputs.AllValue = trim(v) end,
})

for _, face in ipairs(SKY_FACE_KEYS) do
    skyInputs[face[1]] = SkyTab:Input({
        Title = face[2],
        Placeholder = "Image id",
        Callback = function(v) skyInputs[face[1] .. "Value"] = trim(v) end,
    })
end

local skyForce = false

SkyTab:Toggle({
    Title = "Force the ids through the safety check",
    Desc = "Only use public images you know load",
    Value = false,
    Callback = function(v) skyForce = v end,
})

SkyTab:Button({
    Title = "Use these ids",
    Icon = "image",
    Callback = function()
        local function digits(key)
            local raw = skyInputs[key .. "Value"]
            if raw == nil or raw == "" then return nil, false end
            local id = raw:match("^(%d+)$")
            return id, id == nil
        end
        local all, allBad = digits("All")
        local faces, bad = {}, allBad
        for _, face in ipairs(SKY_FACE_KEYS) do
            local id, wrong = digits(face[1])
            faces[face[1]] = id
            bad = bad or wrong
        end
        if bad then
            notify("Bad id", "Use only the number from the image's link", "triangle-alert", 5)
            return
        end
        if not all and not next(faces) then
            notify("Nothing to use", "Type an image id first", "triangle-alert", 4)
            return
        end
        for _, key in ipairs({ "Preset", "All", "BK", "DN", "FT", "LF", "RT", "UP", "Force" }) do
            setMapping("skybox", key, nil)
        end
        if all then setMapping("skybox", "All", all) end
        for _, face in ipairs(SKY_FACE_KEYS) do
            if faces[face[1]] then setMapping("skybox", face[1], faces[face[1]]) end
        end
        if skyForce then setMapping("skybox", "Force", "yes") end
        setStatus(true, "Your own sky is set - it shows on the next map load")
    end,
})

SkyTab:Button({
    Title = "Clear your own sky",
    Icon = "eraser",
    Callback = function()
        for _, key in ipairs({ "All", "BK", "DN", "FT", "LF", "RT", "UP", "Force" }) do
            setMapping("skybox", key, nil)
        end
        setStatus(true, "Custom sky cleared")
    end,
})

-- ---------------------------------------------------------------------------
-- Tracers
-- ---------------------------------------------------------------------------

local TracerTab = GroupWorld:Tab({ Title = "Tracers", Desc = "The colour of your shots", Icon = "zap" })

local tracerGun = "All guns"

local tracerGunDropdown = TracerTab:Dropdown({
    Title = "Gun",
    Desc = "All guns sets the default, one gun overrides it",
    Values = { "All guns" },
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(name) tracerGun = name end,
})

local function tracerKey()
    return tracerGun == "All guns" and "Color" or tracerGun
end

TracerTab:Dropdown({
    Title = "Style",
    Values = { "The game's own", "Rainbow", "Match the sky", "Match the wrap" },
    Value = 1,
    Callback = function(choice)
        local value = (choice == "Rainbow" and "rainbow")
            or (choice == "Match the sky" and "sky")
            or (choice == "Match the wrap" and "wrap")
            or nil
        setMapping("tracers", tracerKey(), value)
        setStatus(true, "Tracers on %s: %s", tracerGun, choice)
    end,
})

TracerTab:Colorpicker({
    Title = "Solid colour",
    Default = Color3.fromHex("#ff4fd8"),
    Callback = function(color)
        setMapping("tracers", tracerKey(), (color:ToHex():lower()))
        setStatus(true, "Tracers on %s: #%s", tracerGun, color:ToHex():lower())
    end,
})

TracerTab:Slider({
    Title = "Speed",
    Desc = "100 is the game's own. Low is slow, like the Keyper.",
    Step = 5,
    Value = { Min = 5, Max = 200, Default = 100 },
    Callback = function(v)
        local key = tracerGun == "All guns" and "Speed" or (tracerGun .. " Speed")
        if tracerGun == "All guns" and v == 100 then
            setMapping("tracers", key, nil)
        else
            setMapping("tracers", key, tostring(v))
        end
    end,
})

TracerTab:Toggle({
    Title = "Keyper tracer",
    Desc = "Adds a wrap-matched tracer the moment the Keyper is equipped",
    Value = false,
    Callback = function(v) setMapping("tracers", "KeyperTracer", v and "true" or nil) end,
})

TracerTab:Toggle({
    Title = "Energy Pistols tracers",
    Desc = "The game draws none for them. Not recommended under 50% speed.",
    Value = false,
    Callback = function(v) setMapping("tracers", "EnergyPistolsTracers", v and "true" or nil) end,
})

TracerTab:Button({
    Title = "Clear this gun's tracer",
    Icon = "eraser",
    Callback = function()
        setMapping("tracers", tracerKey(), nil)
        setMapping("tracers", tracerGun == "All guns" and "Speed" or (tracerGun .. " Speed"), nil)
        setStatus(true, "Tracer cleared on %s", tracerGun)
    end,
})

-- ---------------------------------------------------------------------------
-- Health bar and buttons
-- ---------------------------------------------------------------------------

local HudTab = GroupWorld:Tab({ Title = "HUD", Desc = "Health bar, buttons, scope", Icon = "heart-pulse" })

HudTab:Section({ Title = "Health bar" })

HudTab:Dropdown({
    Title = "Style",
    Values = { "The game's own", "Color", "Rainbow", "Gradient", "By health", "Match the sky" },
    Value = 1,
    Callback = function(choice)
        local map = {
            ["The game's own"] = nil, Color = "Color", Rainbow = "Rainbow",
            Gradient = "Gradient", ["By health"] = "Health", ["Match the sky"] = "Sky",
        }
        setMapping("healthbar", "Style", map[choice])
        setStatus(true, "Health bar: %s", choice)
    end,
})

HudTab:Colorpicker({
    Title = "Colour (Color style)",
    Default = Color3.fromHex("#9933ff"),
    Callback = function(c) setMapping("healthbar", "Color", (c:ToHex():lower())) end,
})

HudTab:Colorpicker({
    Title = "Gradient colour 1",
    Default = Color3.fromHex("#ff2bd6"),
    Callback = function(c) setMapping("healthbar", "Color1", (c:ToHex():lower())) end,
})

HudTab:Colorpicker({
    Title = "Gradient colour 2",
    Default = Color3.fromHex("#3b5bff"),
    Callback = function(c) setMapping("healthbar", "Color2", (c:ToHex():lower())) end,
})

HudTab:Slider({
    Title = "Animation speed",
    Desc = "0 holds a gradient still",
    Step = 10,
    Value = { Min = 0, Max = 300, Default = 100 },
    Callback = function(v)
        setMapping("healthbar", "Speed", v ~= 100 and tostring(v) or nil)
    end,
})

HudTab:Toggle({
    Title = "Shine",
    Value = false,
    Callback = function(v) setMapping("healthbar", "Shine", v and "on" or nil) end,
})

HudTab:Toggle({
    Title = "Pulse at low health",
    Value = false,
    Callback = function(v) setMapping("healthbar", "Pulse", v and "on" or nil) end,
})

HudTab:Button({
    Title = "Clear the health bar",
    Icon = "eraser",
    Callback = function()
        for _, key in ipairs({ "Style", "Color", "Color1", "Color2", "Full", "Mid", "Low",
            "Speed", "Shine", "Pulse", "Background" }) do
            setMapping("healthbar", key, nil)
        end
        setStatus(true, "Health bar back to the game's own")
    end,
})

HudTab:Section({ Title = "Menu buttons" })

local BUTTON_KINDS = {
    { key = "Green", label = "Green buttons", desc = "Play, prices, confirm" },
    { key = "Blue", label = "Blue buttons", desc = "View and info" },
    { key = "Yellow", label = "Yellow buttons", desc = "Buy and free" },
    { key = "Gold", label = "Gold buttons", desc = "Party leader and similar" },
}

for _, kind in ipairs(BUTTON_KINDS) do
    HudTab:Colorpicker({
        Title = kind.label,
        Desc = kind.desc,
        Default = Color3.fromHex("#74df32"),
        Callback = function(color)
            setMapping("buttons", kind.key, (color:ToHex():lower()))
        end,
    })
end

HudTab:Button({
    Title = "Clear the button colours",
    Icon = "eraser",
    Callback = function()
        for _, kind in ipairs(BUTTON_KINDS) do setMapping("buttons", kind.key, nil) end
        setStatus(true, "Buttons back to the game's own")
    end,
})

HudTab:Section({ Title = "Scope" })

HudTab:Toggle({
    Title = "Remove the scope shading",
    Desc = "Drops the dark vignette and black ring on the Sniper and Crossbow. The reticle stays.",
    Value = false,
    Callback = function(v)
        setMapping("scope", "Clear", v and "on" or nil)
        setStatus(true, "Scope shading: %s", v and "removed" or "the game's own")
    end,
})

HudTab:Section({ Title = "Theme" })

HudTab:Dropdown({
    Title = "One look for buttons, health bar and tracers",
    Desc = "What you set in their own tabs wins over this",
    Values = { "None", "Neon", "Pastel", "Monochrome", "Sunset", "Ocean", "Halloween", "Christmas" },
    Value = 1,
    Callback = function(choice)
        setMapping("theme", "Preset", choice ~= "None" and choice:lower() or nil)
        setStatus(true, "Theme: %s", choice)
    end,
})

HudTab:Dropdown({
    Title = "Follow",
    Values = { "Nothing", "Time of day", "Skin rarity", "Wrap in hand" },
    Value = 1,
    Callback = function(choice)
        local map = { ["Time of day"] = "time", ["Skin rarity"] = "rarity", ["Wrap in hand"] = "wrap" }
        setMapping("theme", "Follow", map[choice])
    end,
})

-- ---------------------------------------------------------------------------
-- Sounds
-- ---------------------------------------------------------------------------

local SoundTab = GroupWorld:Tab({ Title = "Sounds", Desc = "Hit, headshot and kill", Icon = "volume-2" })

local soundState = { slot = SOUND_SLOTS[1], group = SOUND_LIBRARY[1], pick = nil }
local soundDropdown, soundSummary

local function soundNames(group)
    local out = { "The game's own", "Mute" }
    for _, pair in ipairs(group.sounds) do out[#out + 1] = pair[1] end
    return out
end

local function soundIdFor(group, label)
    for _, pair in ipairs(group.sounds) do
        if pair[1] == label then return pair[2] end
    end
    return nil
end

local function refreshSoundSummary()
    if not soundSummary then return end
    local values = sectionValues("sounds")
    local lines = {}
    for _, slot in ipairs(SOUND_SLOTS) do
        lines[#lines + 1] = slot.label .. ": " .. (values[slot.key] or "the game's own")
    end
    pcall(function() soundSummary:SetDesc(table.concat(lines, "   |   ")) end)
end

SoundTab:Dropdown({
    Title = "Which sound",
    Values = { SOUND_SLOTS[1].label, SOUND_SLOTS[2].label, SOUND_SLOTS[3].label },
    Value = 1,
    Callback = function(label)
        for _, slot in ipairs(SOUND_SLOTS) do
            if slot.label == label then soundState.slot = slot end
        end
    end,
})

do
    local groups = {}
    for _, group in ipairs(SOUND_LIBRARY) do groups[#groups + 1] = group.name end
    SoundTab:Dropdown({
        Title = "Library",
        Values = groups,
        Value = 1,
        Callback = function(name)
            for _, group in ipairs(SOUND_LIBRARY) do
                if group.name == name then soundState.group = group end
            end
            pcall(function()
                if soundDropdown then soundDropdown:Refresh(soundNames(soundState.group)) end
            end)
        end,
    })
end

soundDropdown = SoundTab:Dropdown({
    Title = "Sound",
    Values = soundNames(SOUND_LIBRARY[1]),
    Value = 1,
    SearchBarEnabled = true,
    Callback = function(label)
        soundState.pick = label
        local slot = soundState.slot
        if label == "The game's own" then
            setMapping("sounds", slot.key, nil)
        elseif label == "Mute" then
            setMapping("sounds", slot.key, "none")
        else
            local id = soundIdFor(soundState.group, label)
            if id then setMapping("sounds", slot.key, id) end
        end
        setStatus(true, "%s: %s", slot.label, label)
        refreshSoundSummary()
    end,
})

soundSummary = SoundTab:Paragraph({ Title = "Right now", Desc = "..." })

SoundTab:Input({
    Title = "Custom asset id",
    Placeholder = "13110130082",
    Callback = function(v)
        local id = tostring(v or ""):gsub("%D", "")
        if id == "" then return end
        setMapping("sounds", soundState.slot.key, id)
        setStatus(true, "%s: %s", soundState.slot.label, id)
        refreshSoundSummary()
    end,
})

SoundTab:Button({
    Title = "Play the current one",
    Icon = "play",
    Callback = function()
        local slot = soundState.slot
        local id = sectionValues("sounds")[slot.key]
        if id == "none" then
            notify("Muted", "That slot is set to Mute", "volume-x", 3)
            return
        end
        local ok, message = playPreview(id or slot.fallback)
        notify(ok and "Preview" or "Preview failed", message, ok and "volume-2" or "triangle-alert", 4)
    end,
})

-- ---------------------------------------------------------------------------
-- Spoof
-- ---------------------------------------------------------------------------

local SpoofTab = GroupWorld:Tab({ Title = "Spoof", Desc = "Your name and card, as you see them", Icon = "user" })

SpoofTab:Paragraph({
    Title = "Who sees this",
    Desc = "Only you, with one exception: the device icon is sent to the server, so everyone "
        .. "sees that one. Leave a field empty to keep the real value.",
})

local SPOOF_TEXT = {
    { key = "Name", title = "Display name" },
    { key = "Username", title = "@Username", desc = "No longer than your real one" },
    { key = "Level", title = "Level", numeric = true },
    { key = "Streak", title = "Win streak", numeric = true },
    { key = "ELO", title = "ELO", numeric = true },
    { key = "Wins", title = "Casual wins", numeric = true },
    { key = "WinRate", title = "Casual win rate %" },
    { key = "RankedWins", title = "Ranked wins", numeric = true },
    { key = "RankedWinRate", title = "Ranked win rate %" },
    { key = "Avatar", title = "Card picture: user id", numeric = true, desc = "Shows their avatar" },
    { key = "Picture", title = "Card picture: decal or image id", numeric = true },
}

for _, field in ipairs(SPOOF_TEXT) do
    SpoofTab:Input({
        Title = field.title,
        Desc = field.desc,
        Placeholder = "real",
        Callback = function(raw)
            local value = trim(raw)
            if value == "" then
                setMapping("spoof", field.key, nil)
                return
            end
            if field.numeric and not value:match("^%d+$") then
                notify("Numbers only", field.title .. " takes digits", "triangle-alert", 4)
                return
            end
            setMapping("spoof", field.key, value)
            setStatus(true, "%s set", field.title)
        end,
    })
end

SpoofTab:Dropdown({
    Title = "Name effect",
    Values = { "Real", "None", "Prime", "Contraband" },
    Value = 1,
    Callback = function(choice)
        local map = { None = "none", Prime = "prime", Contraband = "contraband" }
        setMapping("spoof", "Effect", map[choice])
    end,
})

for _, badge in ipairs({
    { key = "Influencer", title = "Influencer badge" },
    { key = "Employee", title = "Roblox employee badge" },
    { key = "Trustworthy", title = "Trustworthy badge" },
}) do
    SpoofTab:Dropdown({
        Title = badge.title,
        Values = { "Real", "On", "Off" },
        Value = 1,
        Callback = function(choice)
            local map = { On = "true", Off = "false" }
            setMapping("spoof", badge.key, map[choice])
        end,
    })
end

SpoofTab:Dropdown({
    Title = "Device icon",
    Desc = "This one the server is told, so everyone sees it",
    Values = { "Real", "PC", "Mobile", "Controller", "VR" },
    Value = 1,
    Callback = function(choice)
        local map = { PC = "MouseKeyboard", Mobile = "Touch", Controller = "Gamepad", VR = "VR" }
        setMapping("spoof", "Device", map[choice])
        if map[choice] then
            notify("Device icon", "This one is sent to the server, unlike the rest of this page",
                "triangle-alert", 6)
        end
    end,
})

SpoofTab:Button({
    Title = "Turn all of it off",
    Icon = "eraser",
    Callback = function()
        local keys = {}
        for key in pairs(sectionValues("spoof")) do keys[#keys + 1] = key end
        for _, key in ipairs(keys) do setMapping("spoof", key, nil) end
        setStatus(true, "Spoof cleared (%d field(s))", #keys)
    end,
})

-- ---------------------------------------------------------------------------
-- Engine tab
-- ---------------------------------------------------------------------------

local EngineTab = GroupSystem:Tab({ Title = "Engine", Desc = "Save, apply, recover", Icon = "cpu" })

local engineStatus = EngineTab:Paragraph({ Title = "Status", Desc = S.status })

function setStatusLabel(ok, message)
    pcall(function()
        engineStatus:SetDesc((ok and "" or "! ") .. tostring(message))
    end)
end

EngineTab:Button({
    Title = "Save and apply",
    Desc = "Writes the config, then runs the engine in this match",
    Icon = "play",
    Callback = function()
        runJob("Applying...", function() applyConfig(false) end)
    end,
})

EngineTab:Button({
    Title = "Save only",
    Desc = "Writes rivals_config.lua and keeps one backup",
    Icon = "save",
    Callback = function()
        if saveConfig() then
            setStatus(true, "Config written")
            notify("Saved", "rivals_config.lua written", "circle-check", 3)
        else
            notify("Save failed", S.status, "triangle-alert", 6)
        end
    end,
})

EngineTab:Button({
    Title = "Put the game's own look back",
    Desc = "Runs the engine on an empty config. Your file is untouched.",
    Icon = "rotate-ccw",
    Callback = function()
        runJob("Restoring...", function() applyConfig(true) end)
    end,
})

EngineTab:Section({ Title = "Recovery" })

EngineTab:Button({
    Title = "Undo the last save",
    Icon = "undo",
    Callback = function()
        local body = fileRead(BACKUP)
        if not body or body == "" then
            notify("Nothing to undo", "There is no backup yet", "info", 3)
            return
        end
        if S.dirty then
            notify("Unsaved changes", "Save or reload before undoing", "triangle-alert", 4)
            return
        end
        H.push(S.base or "")
        fileWrite(FILE, body)
        loadConfig()
        refreshSkinLists()
        refreshCosLists()
        setStatus(true, "The previous config is back")
    end,
})

EngineTab:Button({
    Title = "Reload the config from disk",
    Icon = "refresh-cw",
    Callback = function()
        loadConfig()
        refreshSkinLists()
        refreshCosLists()
        refreshSoundSummary()
        setStatus(true, "Config reloaded - %d line(s)", #S.lines)
    end,
})

EngineTab:Button({
    Title = "Reload the skin lists",
    Icon = "download",
    Callback = function()
        runJob("Downloading the lists...", function()
            local ok = loadCatalog()
            pcall(function()
                if weaponDropdown then weaponDropdown:Refresh(weaponsInSlot(skinState.slot)) end
                if tracerGunDropdown then
                    local guns = { "All guns" }
                    for _, entry in ipairs(Cat.weapons) do guns[#guns + 1] = entry.name end
                    tracerGunDropdown:Refresh(guns)
                end
            end)
            refreshSkinLists()
            refreshCosLists()
            setStatus(ok, "%s", Cat.note)
            notify(ok and "Lists loaded" or "Lists failed", Cat.note, ok and "circle-check" or "triangle-alert", 5)
        end)
    end,
})

EngineTab:Section({ Title = "Share" })

EngineTab:Button({
    Title = "Copy the saved config",
    Icon = "clipboard",
    Callback = function()
        local ok = copyToClipboard(S.base or "")
        notify(ok and "Copied" or "No clipboard",
            ok and "Your saved config is on the clipboard" or "This executor has no setclipboard",
            ok and "circle-check" or "triangle-alert", 4)
    end,
})

EngineTab:Button({
    Title = "Copy a share code",
    Icon = "share-2",
    Callback = function()
        local ok = copyToClipboard(H.shareCode(S.base or ""))
        notify(ok and "Copied" or "No clipboard",
            ok and "Paste it in the site's import box" or "This executor has no setclipboard",
            ok and "circle-check" or "triangle-alert", 4)
    end,
})

EngineTab:Button({
    Title = "Import " .. IMPORT,
    Desc = "A config or a share code in that file replaces yours",
    Icon = "upload",
    Callback = function()
        runJob("Importing...", function()
            local body = fileRead(IMPORT)
            if not body then error("Put a config or a share code in " .. IMPORT .. " first", 0) end
            local text = trim(body)
            local code = text:match("^RSC1:([%w%+/=]+)$")
            if code then
                local decode = host("base64decode") or host("base64_decode")
                if not decode then error("This executor cannot decode a share code", 0) end
                local ok, out = pcall(decode, code)
                if not ok or type(out) ~= "string" then error("That share code did not decode", 0) end
                text = out
            end
            if text == "" then error(IMPORT .. " is empty", 0) end
            H.push(S.base or "")
            fileWrite(FILE, text)
            loadConfig()
            refreshSkinLists()
            refreshCosLists()
            setStatus(true, "Imported - your old config went to the history")
        end)
    end,
})

-- ---------------------------------------------------------------------------
-- Loadouts
-- ---------------------------------------------------------------------------

local LoadoutTab = GroupSystem:Tab({ Title = "Loadouts", Desc = "Five saved configs", Icon = "layers" })

local loadoutSlot, loadoutName = 1, ""
local loadoutDropdown

LoadoutTab:Paragraph({
    Title = "How these work",
    Desc = "A loadout is a whole config kept in its own file. Saving copies what is on disk "
        .. "into a slot; using one replaces your config with it and applies the difference.",
})

loadoutDropdown = LoadoutTab:Dropdown({
    Title = "Slot",
    Values = H.loadoutNames(),
    Value = 1,
    Callback = function(label)
        loadoutSlot = tonumber(tostring(label):match("^(%d+)")) or 1
    end,
})

LoadoutTab:Input({
    Title = "Name for the next save",
    Placeholder = "Rage, legit, pink...",
    Callback = function(v) loadoutName = trim(v) end,
})

LoadoutTab:Button({
    Title = "Save the current config into this slot",
    Icon = "save",
    Callback = function()
        local slot = H.loadout(loadoutSlot)
        local name, err = H.saveLoadout(loadoutSlot, loadoutName ~= "" and loadoutName
            or (slot and slot.name), S.base or "")
        if not name then
            notify("Save failed", tostring(err), "triangle-alert", 5)
            return
        end
        pcall(function() loadoutDropdown:Refresh(H.loadoutNames()) end)
        setStatus(true, "Saved the config as \"%s\"", name)
        notify("Loadout saved", name, "circle-check", 4)
    end,
})

LoadoutTab:Button({
    Title = "Use this slot",
    Desc = "Replaces your config and applies it",
    Icon = "play",
    Callback = function()
        runJob("Switching loadout...", function()
            local slot = H.loadout(loadoutSlot)
            if not slot then error("Slot " .. loadoutSlot .. " is empty", 0) end
            H.push(S.base or "")
            fileWrite(FILE, slot.text)
            loadConfig()
            refreshSkinLists()
            refreshCosLists()
            setStatus(true, "Switched to %s", slot.name)
            applyConfig(false)
        end)
    end,
})

LoadoutTab:Button({
    Title = "Delete this slot",
    Icon = "trash-2",
    Callback = function()
        if not Host.delfile then
            notify("Not possible", "This executor has no delfile", "triangle-alert", 4)
            return
        end
        pcall(Host.delfile, H.loadoutPath(loadoutSlot))
        pcall(function() loadoutDropdown:Refresh(H.loadoutNames()) end)
        setStatus(true, "Slot %d cleared", loadoutSlot)
    end,
})

LoadoutTab:Section({ Title = "History" })

local historyParagraph = LoadoutTab:Paragraph({ Title = "Earlier saves", Desc = "..." })
local historyDropdown
local historyPick = 1

local function historyLabels()
    local list = H.list()
    local out = {}
    for i, entry in ipairs(list) do
        local added, removed = H.diff(entry.text, S.base or "")
        out[i] = string.format("%d. %s  (%d differ)", i, entry.stamp, #added + #removed)
    end
    if #out == 0 then out = { "nothing saved yet" } end
    return out
end

local function refreshHistory()
    pcall(function()
        if historyDropdown then historyDropdown:Refresh(historyLabels()) end
    end)
    local added, removed = H.diff(S.base or "", S.readable and configText() or (S.base or ""))
    local text
    if #added + #removed == 0 then
        text = "Nothing unsaved - the file matches what you see."
    else
        local parts = {}
        for i = 1, math.min(4, #added) do parts[#parts + 1] = "+ " .. added[i] end
        for i = 1, math.min(4, #removed) do parts[#parts + 1] = "- " .. removed[i] end
        text = string.format("%d added, %d removed.\n%s", #added, #removed, table.concat(parts, "\n"))
    end
    pcall(function() historyParagraph:SetDesc(text) end)
end

historyDropdown = LoadoutTab:Dropdown({
    Title = "Earlier config",
    Values = historyLabels(),
    Value = 1,
    Callback = function(label)
        historyPick = tonumber(tostring(label):match("^(%d+)")) or 1
    end,
})

LoadoutTab:Button({
    Title = "Put the chosen one back",
    Icon = "undo",
    Callback = function()
        runJob("Restoring...", function()
            local list = H.list()
            local entry = list[historyPick]
            if not entry then error("There is nothing at that position", 0) end
            H.push(S.base or "")
            fileWrite(FILE, entry.text)
            loadConfig()
            refreshSkinLists()
            refreshCosLists()
            refreshHistory()
            setStatus(true, "Restored the config from %s - Save and apply to use it", entry.stamp)
        end)
    end,
})

LoadoutTab:Button({
    Title = "Refresh this page",
    Icon = "refresh-cw",
    Callback = refreshHistory,
})

-- ---------------------------------------------------------------------------
-- Settings
-- ---------------------------------------------------------------------------

local SettingsTab = GroupSystem:Tab({ Title = "Settings", Desc = "Behaviour and checks", Icon = "settings" })

SettingsTab:Toggle({
    Title = "Apply when you join",
    Desc = "Runs your saved config once per server, as soon as the models load",
    Value = Cfg.autoapply,
    Callback = function(v) Cfg.autoapply = v; saveSettings() end,
})

SettingsTab:Toggle({
    Title = "Safe mode",
    Desc = "Applies skins, wraps, finishers and charms only - no world, sound, HUD or spoof",
    Value = Cfg.safe,
    Callback = function(v) Cfg.safe = v; saveSettings() end,
})

SettingsTab:Toggle({
    Title = "Easier on the frame rate",
    Desc = "The engine's live effects update less often",
    Value = Cfg.fps,
    Callback = function(v) Cfg.fps = v; saveSettings() end,
})

SettingsTab:Toggle({
    Title = "Local engine file only",
    Desc = "Never downloads the engine",
    Value = Cfg.strictEngine,
    Callback = function(v) Cfg.strictEngine = v; saveSettings() end,
})

SettingsTab:Toggle({
    Title = "Lists show only what you own",
    Desc = "Off shows everything. Needs an executor with getgc to know what you own.",
    Value = Cfg.ownedOnly,
    Callback = function(v)
        Cfg.ownedOnly = v
        saveSettings()
        refreshSkinLists()
        refreshCosLists()
    end,
})

SettingsTab:Dropdown({
    Title = "Engine notifications",
    Values = { "All", "Errors only", "Off" },
    Value = 1,
    Callback = function(choice)
        Cfg.notify = (choice == "Errors only" and "errors") or (choice == "Off" and "off") or "all"
        saveSettings()
    end,
})

do
    local themes = { "Dark" }
    local ok, list = pcall(function() return WindUI:GetThemes() end)
    if ok and type(list) == "table" then
        themes = {}
        for name in pairs(list) do themes[#themes + 1] = tostring(name) end
        table.sort(themes)
    end
    if #themes == 0 then themes = { "Dark" } end
    SettingsTab:Dropdown({
        Title = "Window theme",
        Values = themes,
        Value = 1,
        Callback = function(name)
            local good = pcall(function() WindUI:SetTheme(name) end)
            if good then
                Cfg.theme = name
                saveSettings()
            else
                notify("Theme", "That theme did not load", "triangle-alert", 4)
            end
        end,
    })
end

SettingsTab:Keybind({
    Title = "Show and hide the window",
    Value = "RightShift",
    Callback = function(key)
        pcall(function() Window:SetToggleKey(Enum.KeyCode[key]) end)
    end,
})

SettingsTab:Section({ Title = "Checks" })

local checkParagraph = SettingsTab:Paragraph({
    Title = "Nothing checked yet",
    Desc = "Press Run the checks.",
})

SettingsTab:Button({
    Title = "Run the checks",
    Icon = "stethoscope",
    Callback = function()
        local lines = diagnose()
        local failed = 0
        for _, line in ipairs(lines) do
            if line:sub(1, 6) == "[fail]" then failed = failed + 1 end
        end
        pcall(function()
            checkParagraph:SetTitle(failed == 0 and "Everything that matters is in place"
                or (failed .. " problem(s) found"))
            checkParagraph:SetDesc(table.concat(lines, "\n"))
        end)
    end,
})

SettingsTab:Button({
    Title = "Copy the output for support",
    Icon = "clipboard",
    Callback = function()
        local ok = copyToClipboard(supportDump())
        notify(ok and "Copied" or "No clipboard",
            ok and "Paste it to whoever is helping you" or "This executor has no setclipboard",
            ok and "circle-check" or "triangle-alert", 4)
    end,
})

SettingsTab:Button({
    Title = "Read the inventory again",
    Desc = "What you own, for the owned-only lists",
    Icon = "package",
    Callback = function()
        runJob("Reading the inventory...", function()
            local ok = readInventory()
            refreshSkinLists()
            refreshCosLists()
            setStatus(ok, "Inventory: %s", Inventory.why)
            notify(ok and "Inventory read" or "Inventory not read", Inventory.why,
                ok and "circle-check" or "triangle-alert", 5)
        end)
    end,
})

SettingsTab:Section({ Title = "About" })

SettingsTab:Paragraph({
    Title = "ETHERIUM " .. VERSION,
    Desc = "Skin changer engine by Martini. This window is a rewrite of the Matcha drawn GUI "
        .. "as an ordinary Roblox interface, so it runs on any executor with Instance.new.\n"
        .. "Interface: WindUI by Footagesus (MIT).\n"
        .. "Catalog data: martinikaws.github.io/rivals-skins",
})

SettingsTab:Button({
    Title = "Unload",
    Desc = "Closes the window and stops every loop",
    Icon = "power",
    Callback = function()
        if type(G.__ETHERIUM) == "table" and G.__ETHERIUM.stop then G.__ETHERIUM.stop() end
    end,
})

-- ---------------------------------------------------------------------------
-- start
-- ---------------------------------------------------------------------------

local function unload()
    if G.__ETHERIUM_TOKEN == TOKEN then G.__ETHERIUM_TOKEN = nil end
    if previewSound then
        pcall(function() previewSound:Destroy() end)
        previewSound = nil
    end
    pcall(function() Window:Destroy() end)
    G.__ETHERIUM = nil
    print("[ETHERIUM] unloaded")
end

G.__ETHERIUM = {
    stop = unload,
    version = VERSION,
    state = S,
    settings = Cfg,
    catalog = Cat,
    inventory = Inventory,
    apply = function() runJob("Applying...", function() applyConfig(false) end) end,
    panic = function() runJob("Restoring...", function() applyConfig(true) end) end,
    reload = loadConfig,
    diagnose = diagnose,
    support = supportDump,
    window = Window,
}

setStatus(true, "Ready - %d config line(s)", #S.lines)
refreshHistory()
refreshSoundSummary()

task.spawn(function()
    local ok = loadCatalog()
    if not running() then return end
    pcall(function()
        if weaponDropdown then weaponDropdown:Refresh(weaponsInSlot(skinState.slot)) end
        local guns = { "All guns" }
        for _, entry in ipairs(Cat.weapons) do guns[#guns + 1] = entry.name end
        if tracerGunDropdown then tracerGunDropdown:Refresh(guns) end
    end)
    local first = weaponsInSlot(skinState.slot)[1]
    if first then selectWeapon(first) end
    refreshCosLists()
    setStatus(ok, "%s", Cat.note)
    notify(ok and "Ready" or "Lists offline", Cat.note, ok and "circle-check" or "triangle-alert", 6)

    -- Say up front whether the engine can run here at all. Finding that out by
    -- picking a skin, pressing apply and waiting is the worst way to learn it.
    local canRun, reason = engineCanRun()
    if not canRun then
        setStatus(false, "The window works, but this executor cannot run the engine - %s", reason)
        notify("Skins will not apply here", reason
            .. ". Everything else on this window still works: the config is written and "
            .. "an executor that has memory access will apply it.", "triangle-alert", 14)
    end
end)

-- Apply once per server, as soon as the weapon models are there.
task.spawn(function()
    while running() do
        if Cfg.autoapply and not S.busy and not upstreamBusy() then
            local context = applyContext()
            if context and G.__ETHERIUM_AUTO ~= context.key then
                G.__ETHERIUM_AUTO = context.key
                local crashed = crashedStep()
                if crashed and not Cfg.safe then
                    Cfg.safe = true
                    saveSettings()
                    notify("Recovered", "The last run stopped at \"" .. crashed:sub(1, 40)
                        .. "\" - this one is skins only", "triangle-alert", 8)
                end
                local body = fileRead(FILE)
                if body and body:find("%S") then
                    crumb("auto-apply")
                    runJob("Applying on join...", function() applyConfig(false) end)
                end
            end
        end
        task.wait(2)
    end
end)

print("[ETHERIUM " .. VERSION .. "] ready")
