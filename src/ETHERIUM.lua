-- ETHERIUM -- RIVALS cosmetics
-- v4.0.4
--
-- Chrome by Cascade (cascadeui/Cascade, MIT), vendored at ui/cascade.lua.
-- Cascade is a macOS Sequoia interface library: traffic-light window controls,
-- translucent sidebar, native switches, pull-down menus, SF Symbol iconography.
-- The skin browser is a registered Cascade component, so it inherits the theme,
-- the accent colour and the corner radii instead of carrying its own palette.
--
-- The payload is the same engine as before, pinned by CRC:
--   Engine | Owned > Target   and   Weapon = Skin
-- Changing that format breaks the thing that actually applies the skins.

local VERSION  = "4.1.1"
local FILE     = "rivals_config.lua"
local BACKUP   = "rivals_config.backup.lua"
local SETTINGS = "etherium_settings.txt"
local HISTORY  = "etherium_history.txt"
local CRUMB    = "etherium_crash.txt"
local IMGDIR   = "etherium_img"

local RIVALS_ID = 6035872082

-- ---------------------------------------------------------------------------
-- datatype stand-ins
-- ---------------------------------------------------------------------------
-- Some sandboxes hand you Instance and game but strip the value types. The
-- Cascade build touches ColorSequence and NumberSequence while it is still
-- defining its themes, so the window dies on line one of the first theme.
--
-- These are injected as leading locals in the Cascade source itself. That was
-- not the first choice: setfenv and getgenv are the clean routes and Matcha has
-- neither. A local declared at the top of a chunk is in scope for the whole
-- chunk, so the body resolves the stand-in without touching any environment.
-- Nothing here runs on a real Roblox client, where every type is present.

if typeof == nil then typeof = function(v) return type(v) end end
if warn == nil then warn = function(...) print(...) end end
if task == nil then
    task = {
        spawn = function(f, ...) return coroutine.resume(coroutine.create(f), ...) end,
        defer = function(f, ...) return coroutine.resume(coroutine.create(f), ...) end,
        delay = function(_, f, ...) return coroutine.resume(coroutine.create(f), ...) end,
        wait  = function() end,
    }
end

local SHIM_ORDER = {
    "ColorSequenceKeypoint", "ColorSequence",
    "NumberSequenceKeypoint", "NumberSequence",
    "NumberRange", "Rect", "TweenInfo", "Font", "Vector3", "CFrame",
}

local SHIM_SRC = {
    ColorSequenceKeypoint = "local ColorSequenceKeypoint = {new = function(t, c) "
        .. "return {Time = t or 0, Value = c} end}",

    ColorSequence = "local ColorSequence = {new = function(v) "
        .. "if type(v) == 'table' and v.Keypoints then return v end "
        .. "if type(v) ~= 'table' then v = {{Time = 0, Value = v}, {Time = 1, Value = v}} end "
        .. "return {Keypoints = v} end}",

    NumberSequenceKeypoint = "local NumberSequenceKeypoint = {new = function(t, v, e) "
        .. "return {Time = t or 0, Value = v or 0, Envelope = e or 0} end}",

    NumberSequence = "local NumberSequence = {new = function(v) "
        .. "if type(v) == 'table' and v.Keypoints then return v end "
        .. "if type(v) ~= 'table' then v = {{Time = 0, Value = v}, {Time = 1, Value = v}} end "
        .. "return {Keypoints = v} end}",

    NumberRange = "local NumberRange = {new = function(a, b) return {Min = a, Max = b or a} end}",

    Rect = "local Rect = {new = function(x1, y1, x2, y2) "
        .. "return {Min = {X = x1 or 0, Y = y1 or 0}, Max = {X = x2 or 0, Y = y2 or 0}} end}",

    TweenInfo = "local TweenInfo = {new = function(...) return {...} end}",

    Font = "local Font = {new = function(family, weight) "
        .. "return {Family = family, Weight = weight} end}",

    Vector3 = "local Vector3 = {new = function(x, y, z) "
        .. "return {X = x or 0, Y = y or 0, Z = z or 0} end}",

    CFrame = "local CFrame = {new = function(...) return {...} end, "
        .. "Angles = function(x, y, z) return {X = x or 0, Y = y or 0, Z = z or 0} end}",
}

-- Present in this script but absent in the Cascade chunk: only then is a
-- stand-in worth injecting.
local function missingIn(name)
    if name == "ColorSequenceKeypoint" then return ColorSequenceKeypoint == nil end
    if name == "ColorSequence" then return ColorSequence == nil end
    if name == "NumberSequenceKeypoint" then return NumberSequenceKeypoint == nil end
    if name == "NumberSequence" then return NumberSequence == nil end
    if name == "NumberRange" then return NumberRange == nil end
    if name == "Rect" then return Rect == nil end
    if name == "TweenInfo" then return TweenInfo == nil end
    if name == "Font" then return Font == nil end
    if name == "Vector3" then return Vector3 == nil end
    if name == "CFrame" then return CFrame == nil end
    return false
end

local shimLines, shimNames = {}, {}

local function addShim(name, src)
    shimLines[#shimLines + 1] = src
    shimNames[#shimNames + 1] = name
end

for _, name in ipairs(SHIM_ORDER) do
    if missingIn(name) then addShim(name, SHIM_SRC[name]) end
end

-- Some sandboxes ship Enum as a hollow shell: Enum itself is non-nil, but a
-- category is missing, or the category exists with no members. Cascade builds
-- a TweenInfo from Enum.EasingStyle.Exponential before it renders anything, so
-- a single gap there stops the whole window. The proxy hands back the real
-- member when it exists and a name stub when it does not.
local enumBroken = false
do
    if Enum == nil then
        enumBroken = true
    else
        local ok, style = pcall(function() return Enum.EasingStyle end)
        if not ok or style == nil then
            enumBroken = true
        else
            local ok2, exp = pcall(function() return Enum.EasingStyle.Exponential end)
            if not ok2 or exp == nil then enumBroken = true end
        end
    end
end

if enumBroken then
    addShim("Enum",
        "local Enum = (function(real) "
        .. "local function member(c) return setmetatable({}, {__index = function(_, k) "
        .. "local v = nil "
        .. "if c then local ok, got = pcall(function() return c[k] end) if ok then v = got end end "
        .. "if v ~= nil then return v end "
        .. "return {Name = tostring(k), Value = 0} end}) end "
        .. "return setmetatable({}, {__index = function(_, cat) "
        .. "local c = nil "
        .. "if real then local ok, got = pcall(function() return real[cat] end) if ok then c = got end end "
        .. "return member(c) end}) end)(Enum)")
end

local SHIM_PRELUDE = #shimLines > 0 and (table.concat(shimLines, "\n") .. "\n") or ""

-- This chunk reads Enum too, so the same hollow-Enum problem would land on my
-- own skin grid. Shadow the global with a cached proxy: real members pass
-- through untouched, absent ones come back as name stubs. On a real client
-- nothing is ever missing, so behaviour is identical.
local Enum = (function(real)
    local categories, members = {}, {}
    return setmetatable({}, {
        __index = function(_, cat)
            local cached = categories[cat]
            if cached then return cached end

            local source = nil
            if real then
                local ok, got = pcall(function() return real[cat] end)
                if ok then source = got end
            end

            local memberCache = {}
            members[cat] = memberCache

            local proxy = setmetatable({}, {
                __index = function(_, key)
                    local hit = memberCache[key]
                    if hit ~= nil then return hit end

                    local value = nil
                    if source then
                        local ok, got = pcall(function() return source[key] end)
                        if ok then value = got end
                    end
                    if value == nil then value = {Name = tostring(key), Value = 0} end

                    memberCache[key] = value
                    return value
                end,
            })

            categories[cat] = proxy
            return proxy
        end,
    })
end)(Enum)

local function capabilities()
    local function mark(label, v) return label .. (v ~= nil and "=yes" or "=no") end
    return table.concat({
        mark("Instance", Instance), mark("game", game), mark("Enum", Enum),
        mark("Color3", Color3), mark("UDim2", UDim2), mark("task", task),
        mark("setfenv", setfenv), mark("getfenv", getfenv), mark("getgenv", getgenv),
        mark("getcustomasset", getcustomasset), mark("gethui", gethui),
    }, " ")
end



local REPO = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"

-- Cascade is 539 KB. Own repo first so a GitHub outage or a repository move
-- never strands the installer, upstream release second.
local UI_URLS = {
    REPO .. "ui/cascade.lua",
    "https://github.com/cascadeui/Cascade/releases/download/v1.4.0/dist.luau",
}

local ENGINE_FILES = {
    "RivalsSkinSwapper.lua",
    "workspace/RivalsSkinSwapper.lua",
    "scripts/RivalsSkinSwapper.lua",
}
local ENGINE_URLS = {
    REPO .. "engine/main.lua",
    "https://raw.githubusercontent.com/lyroxx710-cmyk/PRISM-RIVALS/main/engine/main.lua",
}
local ENGINE_CRC = "6432b2f1"
local SITE       = "https://martinikaws.github.io/rivals-skins/"

-- ---------------------------------------------------------------------------
-- slots
-- ---------------------------------------------------------------------------

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {"Assault Rifle","Bow","Burst Rifle","Crossbow","Distortion","Energy Rifle","Flamethrower",
        "Grenade Launcher","Gunblade","Minigun","Paintball Gun","Permafrost","RPG","Shotgun","Sniper","Wildcat"},
    Secondary = {"Daggers","Energy Pistols","Exogun","Flare Gun","Handgun","Revolver","Shorty","Slingshot",
        "Spray","Uzi","Warper"},
    Melee = {"Battle Axe","Chainsaw","Fists","Katana","Knife","Maul","Riot Shield","Scythe","Spear","Trowel"},
    Utility = {"Flashbang","Freeze Ray","Grappler","Grenade","Jump Pad","Medkit","Molotov","Satchel",
        "Smoke Grenade","Subspace Tripmine","War Horn","Warpstone"},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER = {"Primary","Secondary","Melee","Utility","Other"}

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ETHERIUM) == "table" and type(_G.__ETHERIUM.stop) == "function" then
    pcall(_G.__ETHERIUM.stop)
end
local TOKEN = {}
_G.__ETHERIUM_TOKEN = TOKEN

-- ---------------------------------------------------------------------------
-- text
-- ---------------------------------------------------------------------------

local function lines(s)
    s = tostring(s or ""):gsub("\r\n", "\n"):gsub("\r", "\n")
    if s:sub(1, 3) == "\239\187\191" then s = s:sub(4) end
    local t = {}
    for l in (s .. "\n"):gmatch("(.-)\n") do t[#t + 1] = l end
    while #t > 0 and t[#t] == "" do t[#t] = nil end
    return t
end
local function joined(t)
    if #t == 0 then return "" end
    return table.concat(t, "\n") .. "\n"
end
local function trim(s) return (tostring(s or ""):match("^%s*(.-)%s*$")) end
local function heading(l)
    local h = l:match("^%s*%[%s*(.-)%s*%]%s*$")
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end
local function kv(l)
    if l:match("^%s*%-%-") then return nil end
    local k, v = l:match("^%s*([^=]-)%s*=%s*(.-)%s*$")
    if k and trim(k) ~= "" then return trim(k), trim(v) end
    return nil
end
local function swapline(l)
    local w, o, t = l:match("^%s*([^|]-)%s*|%s*([^>]-)%s*>%s*(.-)%s*$")
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
    return nil
end

-- ---------------------------------------------------------------------------
-- state
-- ---------------------------------------------------------------------------

-- clean has to exist from the start: retext compares text() against it, and a
-- nil there made the config read as dirty before it had even been loaded.
local S = {
    lines = {}, base = "", clean = "", values = {}, swaps = {},
    readable = false, dirty = false,
    status = "Starting", ok = true,
    weapon = nil,
    log = {},
}

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    if not ok then msg = tostring(fmt) end
    S.log[#S.log + 1] = msg
    if #S.log > 200 then table.remove(S.log, 1) end
end

-- The status strip is a Cascade Label built later; kept as an upvalue so
-- setStatus can reach it without dragging the UI section this far up.
local onStatus

local function setStatus(ok, fmt, ...)
    local good, msg = pcall(string.format, fmt, ...)
    if not good then msg = tostring(fmt) end
    S.ok, S.status = ok and true or false, tostring(msg)
    log("%s", S.status)
    if onStatus then pcall(onStatus, S.ok, S.status) end
end

local history_push

local function index()
    S.values, S.swaps = {}, {}
    local sec = "skins"
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == "skins" and swapline(l) then
            local w, o, t = swapline(l)
            S.swaps[w] = S.swaps[w] or {}
            S.swaps[w][o] = t
        else
            local k, v = kv(l)
            if k then
                S.values[sec] = S.values[sec] or {}
                S.values[sec][k] = v
            end
        end
    end
end

local function text() return joined(S.lines) end
local function retext() S.dirty = text() ~= S.clean end

local function loadConfig()
    -- readfile throws on a locked or unreadable file. Unwrapped, that killed
    -- the whole script before the window ever appeared.
    local raw = ""
    if isfile(FILE) then
        local ok, body = pcall(readfile, FILE)
        if ok and type(body) == "string" then raw = body end
    end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, "skins", false
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then cur = h end
        local k = (not h) and kv(l) or nil
        if cur == section and k == key then
            if not found and value ~= nil then out[#out + 1] = key .. "=" .. value end
            found = true
        else
            out[#out + 1] = l
        end
    end
    if not found and value ~= nil then
        local at = nil
        if section == "skins" then
            at = 1
        else
            cur = "skins"
            for i, l in ipairs(out) do
                local h = heading(l)
                if h then cur = h end
                if cur == section then at = i + 1 end
            end
            if not at then
                out[#out + 1] = ""
                out[#out + 1] = "[" .. section:sub(1, 1):upper() .. section:sub(2) .. "]"
                at = #out + 1
            end
        end
        table.insert(out, at, key .. "=" .. value)
    end
    S.lines = out
    index()
    retext()
end

local function setSwap(weapon, owned, target)
    local out, sec, last = {}, "skins", 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == "skins" and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == "skins" and not h then last = #out end
        end
    end
    if target ~= nil then
        table.insert(out, last + 1, weapon .. " | " .. owned .. " > " .. target)
    end
    S.lines = out
    index()
    retext()
end

-- The engine cannot render one model for two different lines: whichever line it
-- reads last wins, silently. Targets are that scarce side. A swap's owned skin
-- is an *input* and may legitimately equal another line's target -- that is how
-- you equip a skin and swap it at the same time.
local function clashes()
    local out, sec, seen = {}, "skins", {}
    local function claim(target)
        local key = "m:" .. tostring(target)
        if seen[key] then
            out[#out + 1] = tostring(target)
        else
            seen[key] = true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == "skins" then
            local w, _, t = swapline(l)
            if w then
                claim(t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= "default" and low ~= "standard" then claim(v) end
                end
            end
        elseif sec == "finishers" or sec == "charms" then
            local k, v = kv(l)
            if k and v then
                local model = (sec == "charms") and (v:match("^(Season %d+)%s") or v) or v
                claim(model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return "Two lines render the same model, the engine keeps one: " .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, "%s already used by another line", tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, "Reload the config before saving")
        return false
    end
    -- A missing file and an empty file both mean a first run, and S.base is ""
    -- for both. Comparing nil against "" would refuse the first write forever.
    local cur
    if isfile(FILE) then cur = readfile(FILE) end
    if type(cur) ~= "string" then cur = "" end
    if cur ~= S.base then
        setStatus(false, "Config changed outside this window - reload first")
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if cur ~= "" then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, "Backup failed - nothing written")
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if cur ~= "" then pcall(writefile, FILE, cur) end
        setStatus(false, "Write did not verify - rolled back")
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end

-- ---------------------------------------------------------------------------
-- history
-- ---------------------------------------------------------------------------

local H = {SEP = "--@@ ", max = 10}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= "string" then return out end
    local cur
    for l in (body:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        if l:sub(1, #H.SEP) == H.SEP then
            cur = {stamp = l:sub(#H.SEP + 1), body = {}}
            out[#out + 1] = cur
        elseif cur then
            cur.body[#cur.body + 1] = l
        end
    end
    for _, e in ipairs(out) do
        while e.body[#e.body] == "" do e.body[#e.body] = nil end
        e.text, e.body = table.concat(e.body, "\n"), nil
    end
    return out
end

function history_push(body)
    if type(body) ~= "string" or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, "%Y-%m-%d %H:%M")
    table.insert(list, 1, {stamp = (okT and stamp) or "earlier", text = body})
    local out = {}
    for i = 1, math.min(#list, H.max) do
        out[#out + 1] = H.SEP .. list[i].stamp .. "\n" .. list[i].text:gsub("\n+$", "")
    end
    pcall(writefile, HISTORY, table.concat(out, "\n") .. "\n")
end

-- ---------------------------------------------------------------------------
-- settings
-- ---------------------------------------------------------------------------

local Themes  = {"Dark", "Light"}
local Accents = {"Blue", "Purple", "Pink", "Red", "Orange", "Yellow", "Green", "Graphite"}

local Cfg = {
    autoapply = true, safe = false, strictEngine = false,
    notify = true, images = true,
    theme = "Dark", accent = "Blue",
}

-- The pattern has to capture the digit. Without the capture, match returns the
-- whole matched text ("autoapply=1"), which never equals "1", so every one of
-- these came back false on load and the saved toggles were thrown away on every
-- launch. A missing key keeps the default instead of forcing one.
local function flag(body, key, default)
    local got = body:match(key .. "%s*=%s*([01])")
    if got == nil then return default end
    return got == "1"
end

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= "string" then return false end
    Cfg.autoapply    = flag(body, "autoapply", Cfg.autoapply)
    Cfg.safe         = flag(body, "safe", Cfg.safe)
    Cfg.strictEngine = flag(body, "strictengine", Cfg.strictEngine)
    Cfg.notify       = flag(body, "notify", Cfg.notify)
    Cfg.images       = flag(body, "images", Cfg.images)
    local th = body:match("theme%s*=%s*([^\r\n]+)")
    if th and trim(th) ~= "" then Cfg.theme = trim(th) end
    local ac = body:match("accent%s*=%s*([^\r\n]+)")
    if ac and trim(ac) ~= "" then Cfg.accent = trim(ac) end
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "autoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nimages=%d\ntheme=%s\naccent=%s\n",
        Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0, Cfg.images and 1 or 0,
        -- gsub returns the string AND a count. Unparenthesised in the last
        -- argument slot it expands to both, so format was handed one argument
        -- more than its pattern has slots.
        (tostring(Cfg.theme):gsub("[\r\n]", " ")),
        (tostring(Cfg.accent):gsub("[\r\n]", " "))))
end

-- ---------------------------------------------------------------------------
-- crash trail
-- ---------------------------------------------------------------------------

local function crumb(step)
    pcall(function()
        local ok, body = pcall(readfile, CRUMB)
        local t = {}
        if ok and type(body) == "string" then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, "%m-%d %H:%M:%S")
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        writefile(CRUMB, table.concat(t, "\n", math.max(1, #t - 299)) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= "string" then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match("run: (.*)$")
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
-- engine
-- ---------------------------------------------------------------------------

-- Same trap: _G is the shared table, not the environment. bit32 is a plain
-- global, so read it as one.
--
-- And several executors ship no bit32 at all. The old code gave up there and
-- reported "crc unavailable", which meant the CRC pin -- the one thing standing
-- between the installer and a swapped engine -- was never actually checked on
-- those builds. The arithmetic fallback below is slower and always available;
-- it produces 6432b2f1 for the pinned engine, same as the bit32 path.
local b32 = bit32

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
            if c % 2 == 1 then
                c = bxor((c - 1) / 2, 0xEDB88320)
            else
                c = c / 2
            end
        end
        t[i] = c
    end
    t.bxor = bxor
    return t
end

local function crc32(s)
    if b32 then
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

local function hex8(n) return n and string.format("%08x", n) or "????????" end

local function fetch(url)
    if type(httpget) == "function" then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == "string" and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == "string" and #body > 1000 then return body, p end
        end
    end
    return nil
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, "local " .. path end
    if Cfg.strictEngine then
        return nil, "no local engine file (strict engine is on)"
    end
    for _, url in ipairs(ENGINE_URLS) do
        body = fetch(url)
        if body and #body > 1000 then break end
        body = nil
    end
    if not body then
        return nil, "engine download failed - checked " .. #ENGINE_URLS .. " paths"
    end
    local got = crc32(body)
    if not got then return body, "engine, crc unavailable" end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, "engine CRC mismatch: expected " .. ENGINE_CRC .. ", got " .. got
        end
        return body, "engine " .. got
    end
    return body, "engine unpinned"
end

local function weaponsFolder()
    local lp = game:GetService("Players").LocalPlayer
    local ps = lp and lp:FindFirstChild("PlayerScripts")
    local a = ps and ps:FindFirstChild("Assets")
    local vm = a and a:FindFirstChild("ViewModels")
    return vm and vm:FindFirstChild("Weapons")
end

-- Instance.Address is an executor extension, not Roblox. The engine does
-- pointer arithmetic on it, so where it is missing nothing downstream can work.
-- The old code folded every failure into one nil and the window said "Join a
-- match and let the weapon models load" forever, including on executors that
-- were never going to run this engine. Each cause now has its own sentence.
local function applyContext()
    local ok, res, why = pcall(function()
        if gameId() ~= RIVALS_ID then
            return nil, "This is not RIVALS - join the game first"
        end
        if not game:IsLoaded() then
            return nil, "The place is still loading"
        end
        local job = game.JobId
        if type(job) ~= "string" or job == "" then
            return nil, "No server id yet - wait a moment"
        end
        local wf = weaponsFolder()
        if not wf then
            return nil, "Join a match and let the weapon models load"
        end
        local addr = wf.Address
        if addr == nil then
            return nil, "This executor does not expose Instance.Address, which the engine needs"
        end
        return {key = job .. ":" .. tostring(addr), wf = addr}, nil
    end)
    if not ok then return nil, "Could not read the weapon models: " .. tostring(res) end
    return res, why
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= "number" or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = "idle"}

local function applyConfig(panic, notifyFn)
    local ctx, why = applyContext()
    if not ctx then
        why = why or "Join a match and let the weapon models load"
        setStatus(false, "%s", why)
        if notifyFn then notifyFn(why, "bad") end
        return false
    end
    if upstreamBusy() then
        setStatus(false, "The engine is already running")
        if notifyFn then notifyFn("Engine busy", "warn") end
        return false
    end
    if not panic then
        if not saveConfig() then
            if notifyFn then notifyFn(S.status, "bad") end
            return false
        end
        local c = clashMsg()
        if c then
            setStatus(false, "%s", c)
            if notifyFn then notifyFn("Two lines share a look", "bad") end
            return false
        end
    end

    local body = panic and "-- panic\n" or text()
    _G.__RSC_SAFE = Cfg.safe or nil
    _G.__RSC_NOTIFY = Cfg.notify and "all" or "off"
    _G.__RSC_NOTIFY_STYLE = "both"
    _G.__RSC_CONFIG_OVERRIDE = panic and "-- panic" or nil
    _G.__RSC_PROGRESS = {0, "Starting"}

    Busy.on, Busy.stage = true, "preparing"
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == "function" then
            Busy.stage = "delta apply"
            crumb("run: delta apply")
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or "Applied changes")
        end

        crumb("run: start")
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = "loading engine"
        local fn, cerr = loadstring(src)
        if type(fn) ~= "function" then
            error("Could not compile the engine: " .. tostring(cerr), 0)
        end
        Busy.stage = "engine running"
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error("Server changed while applying - run it again", 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == "table" and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == "table" and #probs or 0
                Busy.stage = "done"
                crumb("run: done")
                return string.format("Applied (%s)%s", label, n > 0 and (", " .. n .. " warning(s)") or "")
            end
            task.wait(0.3)
        end
        error("The engine did not finish within 150s", 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if notifyFn then notifyFn(tostring(note), "ok") end
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == "string" then S.base = cur end
        end
    else
        local stage = Busy.stage or "unknown"
        crumb("run: failed at " .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, "%s failed - %s", stage, tostring(note):sub(1, 140))
        if notifyFn then notifyFn(stage .. " failed", "bad") end
    end
    return ok
end

-- ---------------------------------------------------------------------------
-- catalog
-- ---------------------------------------------------------------------------

local Cat = {weapons = {}, skins = {}, info = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog(done)
    task.spawn(function()
        local body = fetch(SITE .. "skin_icon_map.json")
        local map = body and decodeJson(body)
        if type(map) ~= "table" then
            Cat.weapons, Cat.skins, Cat.info, Cat.loaded = {}, {}, {}, false
            setStatus(false, "The skin list did not download")
            if done then done(false) end
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= "Unobtainable" and type(list) == "table" then
                local names, inf = {}, {}
                for skin, d in pairs(list) do
                    if type(skin) == "string" and skin ~= "Standard" and skin ~= "Default" then
                        names[#names + 1] = skin
                    end
                    if type(d) == "table" and type(d.src) == "string" then
                        inf[skin] = {src = d.src, rarity = d.rarity}
                    end
                end
                table.sort(names)
                weapons[#weapons + 1] = weapon
                skins[weapon] = names
                info[weapon] = inf
            end
        end
        table.sort(weapons)
        Cat.weapons, Cat.skins, Cat.info, Cat.loaded = weapons, skins, info, true
        local n = 0
        for _, v in pairs(skins) do n = n + #v end
        setStatus(true, "%d weapons, %d skins", #weapons, n)
        if done then done(true) end
    end)
end

-- ---------------------------------------------------------------------------
-- thumbnails
-- ---------------------------------------------------------------------------

-- failed is for a picture that will never work: no src, not an image, no
-- getcustomasset at all. tries counts the other kind, where the executor
-- answers "Failed to publish asset file" for one file and succeeds for the
-- next with the same bytes on disk. Marking that permanent, which is what the
-- old code did, blanked those skins for the rest of the session.
local Thumbs = {cache = {}, failed = {}, tries = {}}
local THUMB_TRIES = 4

local function slugPath(src)
    return IMGDIR .. "/" .. tostring(src):gsub("[^%w%-_%.]", "_")
end

local function thumbFor(src)
    if not src or not Cfg.images then return nil end
    if Thumbs.cache[src] then return Thumbs.cache[src] end
    if Thumbs.failed[src] then return nil end
    if type(getcustomasset) ~= "function" then
        Thumbs.failed[src] = true
        return nil
    end
    local path = slugPath(src)
    if not (isfile(path) and #(readfile(path) or "") > 64) then
        local body = fetch(src:find("^https?://") and src or (SITE .. src))
        -- getcustomasset takes PNG and JPEG. Checking only for PNG blanked
        -- every JPEG thumbnail the catalog serves.
        local isPng  = type(body) == "string" and body:sub(2, 4) == "PNG"
        local isJpeg = type(body) == "string" and body:sub(1, 2) == "\255\216"
        if not (isPng or isJpeg) then
            Thumbs.failed[src] = true
            return nil
        end
        pcall(makefolder, IMGDIR)
        if not pcall(writefile, path, body) then
            Thumbs.failed[src] = true
            return nil
        end
    end
    local ok, id = pcall(getcustomasset, path)
    if not ok or type(id) ~= "string" then
        local n = (Thumbs.tries[src] or 0) + 1
        Thumbs.tries[src] = n
        if n >= THUMB_TRIES then Thumbs.failed[src] = true end
        return nil
    end
    Thumbs.cache[src] = id
    return id
end

-- ---------------------------------------------------------------------------
-- helpers over the catalog
-- ---------------------------------------------------------------------------

local function currentSkin(weapon) return (S.values.skins or {})[weapon] end
local function weaponsInSlot(slot)
    local out = {}
    for _, w in ipairs(Cat.weapons) do
        if (SLOT_MAP[w] or "Other") == slot then out[#out + 1] = w end
    end
    return out
end
local function skinItems(weapon)
    local out = {{name = "Default", special = true}}
    for _, n in ipairs(Cat.skins[weapon] or {}) do
        local info = Cat.info[weapon] and Cat.info[weapon][n]
        out[#out + 1] = {name = n, src = info and info.src, rarity = info and info.rarity}
    end
    return out
end
local function catalogTotals()
    local total = 0
    for _, list in pairs(Cat.skins) do total = total + #list end
    return #Cat.weapons, total
end
local function indexOf(list, value)
    for i, v in ipairs(list) do if v == value then return i end end
    return 1
end

-- ---------------------------------------------------------------------------
-- Cascade
-- ---------------------------------------------------------------------------

local cascade

local function bootUI()
    local body, via
    for _, url in ipairs(UI_URLS) do
        local got = fetch(url)
        if type(got) == "string" and #got > 50000 then
            body, via = got, url
            break
        end
    end
    if not body then
        warn("[ETHERIUM] Cascade download failed on both paths")
        return nil
    end

    local fn, cerr = loadstring(SHIM_PRELUDE .. body, "cascade")
    if type(fn) ~= "function" then
        warn("[ETHERIUM] Cascade did not compile: " .. tostring(cerr))
        warn("[ETHERIUM] environment: " .. capabilities())
        return nil
    end

    local ok, res = pcall(fn)
    if not ok then
        warn("[ETHERIUM] Cascade errored while running: " .. tostring(res))
        warn("[ETHERIUM] environment: " .. capabilities())
        return nil
    end

    if type(res) ~= "table" or type(res.New) ~= "function" then
        warn("[ETHERIUM] Cascade returned " .. type(res) .. " with no New")
        warn("[ETHERIUM] source " .. #body .. " bytes from " .. tostring(via))
        warn("[ETHERIUM] stand-ins: " ..
            (#shimNames > 0 and table.concat(shimNames, ", ") or "none needed"))
        warn("[ETHERIUM] environment: " .. capabilities())
        return nil
    end

    if #shimNames > 0 then
        warn("[ETHERIUM] stand-ins injected: " .. table.concat(shimNames, ", "))
    end
    return res
end

pcall(loadSettings)
pcall(loadConfig)

cascade = bootUI()
if not cascade then
    return
end

local create = cascade.Creator.Create
local Symbols = cascade.Symbols

-- Theme colours arrive as { ColorState, TransparencyState }. Reading through a
-- pcall because a renamed key upstream should leave a sane default, not a dead
-- window.
local function tone(pair, fallback)
    local ok, v = pcall(function() return pair[1].Value end)
    if ok and typeof(v) == "Color3" then return v end
    return fallback
end
local function alpha(pair, fallback)
    local ok, v = pcall(function() return pair[2].Value end)
    if ok and type(v) == "number" then return v end
    return fallback
end

-- ---------------------------------------------------------------------------
-- the skin browser -- a registered Cascade component, so it inherits the live
-- theme, the accent and the corner language instead of carrying a palette.
-- ---------------------------------------------------------------------------

local RARITY = {
    {"godly",    Color3.fromRGB(255, 126,  60)},
    {"exotic",   Color3.fromRGB( 80, 228, 228)},
    {"mythic",   Color3.fromRGB(255,  96, 152)},
    {"legend",   Color3.fromRGB(255, 192,  72)},
    {"epic",     Color3.fromRGB(178, 112, 255)},
    {"rare",     Color3.fromRGB( 96, 152, 255)},
    {"uncommon", Color3.fromRGB( 92, 202, 124)},
    {"limited",  Color3.fromRGB(255, 160,  92)},
}
local function tintFor(rarity)
    if type(rarity) ~= "string" then return nil end
    local low = rarity:lower()
    for _, p in ipairs(RARITY) do
        if low:find(p[1], 1, true) then return p[2] end
    end
    return nil
end

local function asInstance(v)
    if typeof(v) == "Instance" then return v end
    if type(v) == "table" then
        local ok, i = pcall(function() return v.__instance end)
        if ok and typeof(i) == "Instance" then return i end
        ok, i = pcall(function() return v.Container end)
        if ok and typeof(i) == "Instance" then return i end
    end
    return nil
end

cascade.RegisterComponent("SkinGrid", function(self, properties)
    properties = properties or {}
    local theme = self.Theme.Controls
    local T = self.Theme.Text

    local parent = asInstance(properties.Parent)
        or asInstance(self.__container)
        or asInstance(self.__instance)
    if not parent then
        warn("[ETHERIUM] SkinGrid has no parent")
        return nil
    end

    local cardW, cardH, gap = 128, 158, 10

    local scroll = create("ScrollingFrame")({
        Name = "SkinGrid",
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        CanvasSize = UDim2.fromScale(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, properties.Height or 356),
        Parent = parent,

        create("UIGridLayout")({
            Name = "Grid",
            CellSize = UDim2.fromOffset(cardW, cardH),
            CellPadding = UDim2.fromOffset(gap, gap),
            SortOrder = Enum.SortOrder.LayoutOrder,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
        }),

        create("UIPadding")({
            Name = "Edges",
            PaddingTop = UDim.new(0, 2),
            PaddingBottom = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 6),
        }),

        __dynamicKeys = {
            ScrollBarImageColor3 = T.Tertiary[1],
        },
    })

    -- create() hands back a Cascade wrapper, not the Instance. Passing the
    -- wrapper as Parent makes Create assign through it and Roblox answers
    -- "The Parent property of SkinGrid is locked" - the card is dropped and
    -- nothing says so, because the error dies inside Cascade's own xpcall.
    -- Children get parented to the Instance.
    local scrollInst = scroll.__instance

    local cards = {}
    local renderId = 0

    local function clear()
        for _, c in ipairs(cards) do
            if c and c.Destroy then pcall(function() c:Destroy() end) end
        end
        cards = {}
    end

    local api = {
        __instance = scroll.__instance,
        Cards = cards,
    }

    -- A single centred line where the grid would be. Used while the catalog is
    -- still downloading and when a weapon has nothing listed, because an empty
    -- bordered box tells the reader nothing at all.
    function api.Message(text)
        renderId = renderId + 1
        clear()
        local label = create("TextLabel")({
            Name = "GridMessage",
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(cardW * 3 + gap * 2, 40),
            Text = tostring(text),
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = scrollInst,
            __dynamicKeys = {
                TextColor3 = T.Secondary[1],
                TextTransparency = T.Secondary[2],
            },
        })
        cards[#cards + 1] = label
        api.Cards = cards
    end

    function api.Render(items, selected, onPick)
        renderId = renderId + 1
        local myRender = renderId
        clear()

        if not items or #items == 0 then
            api.Message("Nothing to show here yet")
            return
        end

        -- Every picture this grid wants, collected while the cards are built
        -- and fetched afterwards on their own thread. thumbFor downloads over
        -- HTTP; calling it inline meant one blocking download per card, forty
        -- of them in a row on the thread that was drawing the window, which is
        -- what wedged the client when a tab was opened.
        local pending = {}
        local view = tone(theme.View, Color3.fromRGB(31, 31, 33))
        local viewA = alpha(theme.View, 0)
        local border = tone(theme.ViewBorder, Color3.fromRGB(255, 255, 255))
        local borderA = alpha(theme.ViewBorder, 0.95)
        local accent = tone(theme.Selection, Color3.fromRGB(0, 122, 255))

        for i, it in ipairs(items or {}) do
            local chosen = (it.name == selected)

            local body = create("TextButton")({
                Name = it.name,
                AutoButtonColor = false,
                BackgroundColor3 = view,
                BackgroundTransparency = viewA,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = i,
                Size = UDim2.fromOffset(cardW, cardH),
                Text = "",
                Selectable = false,
                -- Without this the card is built and immediately orphaned.
                -- Every skin grid in every release so far has been empty for
                -- exactly this reason.
                Parent = scrollInst,

                create("UICorner")({ CornerRadius = UDim.new(0, 10) }),

                create("UIStroke")({
                    Name = "Edge",
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    Color = chosen and accent or border,
                    Thickness = chosen and 2 or 1,
                    Transparency = chosen and 0 or borderA,
                }),

                create("Frame")({
                    Name = "Well",
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundTransparency = 0.62,
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(8, 8),
                    Size = UDim2.new(1, -16, 0, 106),

                    create("UICorner")({ CornerRadius = UDim.new(0, 8) }),

                    create("ImageLabel")({
                        Name = "Art",
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        ScaleType = Enum.ScaleType.Fit,
                        Size = UDim2.new(1, -8, 1, -8),
                        Position = UDim2.fromOffset(4, 4),
                        Image = "",

                        create("TextLabel")({
                            Name = "Glyph",
                            BackgroundTransparency = 1,
                            Size = UDim2.fromScale(1, 1),
                            Text = it.special and "–" or string.upper(string.sub(it.name, 1, 1)),
                            TextSize = it.special and 28 or 30,
                            __dynamicKeys = {
                                TextColor3 = T.Tertiary[1],
                                TextTransparency = T.Tertiary[2],
                            },
                        }),
                    }),
                }),

                create("TextLabel")({
                    Name = "Name",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 9, 0, 120),
                    Size = UDim2.new(1, -18, 0, 16),
                    Text = it.name,
                    TextSize = 12,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    __dynamicKeys = chosen and {
                        TextColor3 = T.Primary[1],
                        TextTransparency = T.Primary[2],
                    } or {
                        TextColor3 = T.Secondary[1],
                        TextTransparency = T.Secondary[2],
                    },
                }),

                create("TextLabel")({
                    Name = "Rarity",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 9, 0, 137),
                    Size = UDim2.new(1, -18, 0, 14),
                    Text = it.rarity or "",
                    TextSize = 10,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextColor3 = tintFor(it.rarity) or tone(T.Tertiary, Color3.fromRGB(140, 140, 140)),
                    TextTransparency = alpha(T.Tertiary, 0.6),
                }),
            })

            if not it.special and it.src then
                local well = body.__instance:FindFirstChild("Well")
                local art  = well and well:FindFirstChild("Art")
                if art then pending[#pending + 1] = {art = art, src = it.src} end
            end

            local edge = body.__instance:FindFirstChild("Edge")

            body.MouseEnter:Connect(function()
                if not chosen then
                    body.BackgroundTransparency = math.max(0, viewA - 0.12)
                    if edge then edge.Color = tone(T.Secondary, Color3.fromRGB(200, 200, 200)) end
                end
            end)
            body.MouseLeave:Connect(function()
                if not chosen then
                    body.BackgroundTransparency = viewA
                    if edge then edge.Color = border end
                end
            end)
            body.Activated:Connect(function()
                if onPick then onPick(it) end
            end)

            cards[#cards + 1] = body
        end

        api.Cards = cards

        -- The letter placeholder is already on screen; pictures land on top of
        -- it as they arrive. A newer Render bumps renderId and this loop stops,
        -- so switching weapons does not leave an old download writing into a
        -- card that has been destroyed.
        if #pending > 0 and Cfg.images then
            task.spawn(function()
                -- Two passes with a pause in between. getcustomasset refuses
                -- some files when it is called in a tight loop and takes the
                -- same bytes happily a moment later, so the leftovers get a
                -- second run rather than staying blank.
                local leftover = {}
                for _, job in ipairs(pending) do
                    if renderId ~= myRender then return end
                    local id = thumbFor(job.src)
                    if renderId ~= myRender then return end
                    if id and job.art and job.art.Parent then
                        pcall(function() job.art.Image = id end)
                    elseif not id then
                        leftover[#leftover + 1] = job
                    end
                    task.wait(0.05)
                end

                while #leftover > 0 do
                    task.wait(1)
                    if renderId ~= myRender then return end
                    local again = {}
                    for _, job in ipairs(leftover) do
                        if renderId ~= myRender then return end
                        local id = thumbFor(job.src)
                        if id and job.art and job.art.Parent then
                            pcall(function() job.art.Image = id end)
                        elseif not id and not Thumbs.failed[job.src] then
                            again[#again + 1] = job
                        end
                        task.wait(0.08)
                    end
                    leftover = again
                end
            end)
        end
    end

    return api
end)

-- ---------------------------------------------------------------------------
-- app
-- ---------------------------------------------------------------------------

local App, Window

local function resolveTheme()
    local t = cascade.Themes[Cfg.theme]
    if not t then
        t = cascade.Themes.Dark
        Cfg.theme = "Dark"
    end
    return t
end
local function resolveAccent()
    local a = cascade.Accents[Cfg.accent]
    if not a then
        a = cascade.Accents.Blue
        Cfg.accent = "Blue"
    end
    return a
end

local function notify(title, body, icon, duration)
    if not App then return end
    pcall(function()
        App:Notification({
            App = "ETHERIUM",
            AppIcon = Symbols.sparkles,
            Title = tostring(title),
            Subtitle = tostring(body),
            Icon = icon,
            Duration = duration or 4,
        })
    end)
end

local function doApply(panic)
    task.spawn(function()
        notify("Applying", panic and "Restoring the game's own look" or "Saving and running the engine",
               Symbols.cpu, 3)
        local ok, err = pcall(applyConfig, panic, function(msg, kind)
            notify(kind == "bad" and "Error" or "Engine", msg,
                   kind == "bad" and Symbols.circle or Symbols.checkmarkSeal, kind == "bad" and 6 or 4)
        end)
        if not ok then
            setStatus(false, "%s", tostring(err))
            notify("Error", tostring(err), Symbols.circle, 6)
        end
    end)
end

-- One slot page: weapon picker on top, picture grid under it.
local function addSlotPage(tab, slot)
    local list = weaponsInSlot(slot)

    local formWeapon = tab:PageSection({ Title = "Weapon" }):Form()

    local weaponRow = formWeapon:Row({ SearchIndex = slot .. " weapon" })
    weaponRow:Left():TitleStack({
        Title = "Weapon",
        Subtitle = #list == 0 and ("No " .. slot:lower() .. " weapons in the list")
            or ("Pick the weapon whose skin you want to change"),
    })

    local grid

    local function showSkin(weapon)
        if not grid then return end
        if not Cat.loaded then
            grid.Message("Loading the skin list...")
            return
        end
        if not weapon then
            grid.Message("No weapon selected")
            return
        end
        local items = skinItems(weapon)
        if #items <= 1 then
            grid.Message("No skins listed for " .. tostring(weapon))
            return
        end
        grid.Render(items, currentSkin(weapon), function(it)
            local ok = guarded(function()
                if it.special then
                    setMapping("skins", weapon, nil)
                else
                    setMapping("skins", weapon, it.name)
                end
            end, it.special and weapon or it.name)

            if not ok then
                notify("Conflict", S.status, Symbols.circle, 6)
                return
            end
            notify(weapon, it.special and "back to the game default" or ("now " .. it.name),
                   Symbols.checkmarkSeal, 3)
            showSkin(weapon)
        end)
    end

    local current = list[1]
    if current then S.weapon = current end

    if #list > 0 then
        weaponRow:Right():PullDownButton({
            Label = current,
            Options = list,
            Value = 1,
            ValueChanged = function(_, i)
                current = list[i] or list[1]
                S.weapon = current
                showSkin(current)
            end,
        })
    end

    local formGrid = tab:PageSection({ Title = "Skins" }):Form()
    grid = formGrid:SkinGrid({ Height = 358 })
    showSkin(current)

    local formActions = tab:PageSection({ Title = "Actions" }):Form()

    local actionRow = formActions:Row()
    actionRow:Left():TitleStack({
        Title = "Game default",
        Subtitle = "Drops this weapon's skin line",
    })
    actionRow:Right():Button({
        Label = "Remove skin",
        State = "Secondary",
        Pushed = function()
            if not current then return end
            guarded(function() setMapping("skins", current, nil) end, current)
            notify(current, "back to the game default", Symbols.arrowClockwise, 3)
            showSkin(current)
        end,
    })
end

local function buildApp()
    App = cascade.New({
        Theme = resolveTheme(),
        Accent = resolveAccent(),
        WindowPill = true,
    })

    Window = App:Window({
        Title = "ETHERIUM",
        Subtitle = "RIVALS cosmetics",
        Searching = true,
        Draggable = true,
        Resizable = true,
        Dropshadow = true,
        UIBlur = true,
        Size = UDim2.fromOffset(880, 640),
    })

    -- Library --------------------------------------------------------------

    local lib = Window:Section({ Title = "Library" })

    -- Symbols.circle on every sub-tab read as an unfinished placeholder, which
    -- is what it was. Each slot gets its own glyph.
    local SLOT_ICON = {
        Primary   = Symbols.scope,
        Secondary = Symbols.bolt,
        Melee     = Symbols.shield,
        Utility   = Symbols.bag,
        Other     = Symbols.ellipsis,
    }

    local skinsTab = lib:Tab({ Title = "Skins", Icon = Symbols.tshirt, Selected = true })
    for _, slot in ipairs(SLOT_ORDER) do
        if slot == "Primary" then
            -- Primary lives on the parent page: opening Skins lands on it.
            addSlotPage(skinsTab, slot)
        elseif not Cat.loaded or #weaponsInSlot(slot) > 0 then
            local sub = skinsTab:Tab({ Title = slot, Icon = SLOT_ICON[slot] or Symbols.circle })
            addSlotPage(sub, slot)
        end
    end

    -- Loadout --------------------------------------------------------------

    local loadTab = lib:Tab({ Title = "Loadout", Icon = Symbols.squareStack })

    local swapTargets = function()
        local out = {}
        for _, w in ipairs(Cat.weapons) do
            for _, n in ipairs(Cat.skins[w] or {}) do
                if not table.find(out, n) then out[#out + 1] = n end
            end
        end
        table.sort(out)
        if #out == 0 then out = {"Default"} end
        return out
    end

    local function ownedSkins()
        local out, seen = {}, {}
        for _, map in pairs(S.swaps) do
            for owned in pairs(map) do
                if not seen[owned] then
                    seen[owned] = true
                    out[#out + 1] = owned
                end
            end
        end
        for _, v in pairs(S.values.skins or {}) do
            if not seen[v] then
                seen[v] = true
                out[#out + 1] = v
            end
        end
        table.sort(out)
        if #out == 0 then out = {"Default"} end
        return out
    end

    local owned = ownedSkins()
    local targets = swapTargets()

    -- These three used to be read off the Skins tab. S.weapon was assigned once
    -- per slot page while the window was being built, so it always ended up as
    -- the last page's first weapon and a swap landed on a gun the user had
    -- never looked at. This tab now names its own weapon and nothing else
    -- decides it.
    local allWeapons = {}
    for _, w in ipairs(Cat.weapons) do allWeapons[#allWeapons + 1] = w end
    if #allWeapons == 0 then allWeapons = {"(skin list offline)"} end

    local swapWeapon = allWeapons[1]
    local ownedName  = owned[1]
    local targetName = targets[1]

    local formSwap = loadTab:PageSection({ Title = "Skin swaps" }):Form()

    formSwap:Row():Left():TitleStack({
        Title = "What a swap is",
        Subtitle = "Makes a skin you own render as another. Saved as  Weapon | Owned > Target.",
    })

    local swapRowWeapon = formSwap:Row({ SearchIndex = "swap weapon" })
    swapRowWeapon:Left():TitleStack({ Title = "Weapon", Subtitle = "The gun this swap is written for" })
    swapRowWeapon:Right():PullDownButton({
        Label = swapWeapon,
        Options = allWeapons,
        Value = 1,
        ValueChanged = function(_, i) swapWeapon = allWeapons[i] or allWeapons[1] end,
    })

    local swapRowOwned = formSwap:Row({ SearchIndex = "owned skin" })
    swapRowOwned:Left():TitleStack({ Title = "Skin you own", Subtitle = "The one you actually have" })
    local ownedPick = swapRowOwned:Right():PullDownButton({
        Label = owned[1],
        Options = owned,
        Value = 1,
        ValueChanged = function(_, i) ownedName = owned[i] or owned[1] end,
    })

    local swapRowTarget = formSwap:Row({ SearchIndex = "target skin" })
    swapRowTarget:Left():TitleStack({ Title = "Should look like", Subtitle = "The model the engine renders" })
    local targetPick = swapRowTarget:Right():PullDownButton({
        Label = targets[1],
        Options = targets,
        Value = 1,
        ValueChanged = function(_, i) targetName = targets[i] or targets[1] end,
    })

    local formSwapDo = loadTab:PageSection({ Title = "Apply a swap" }):Form()

    local addRow = formSwapDo:Row()
    addRow:Left():TitleStack({
        Title = "Add swap",
        Subtitle = "Appends the line to the config for the weapon named above",
    })
    addRow:Right():Button({
        Label = "Add",
        Pushed = function()
            local w = swapWeapon
            if not w or not Cat.skins[w] then
                notify("No weapon", "Pick a weapon for this swap", Symbols.circle, 4)
                return
            end
            local a = ownedName or owned[1]
            local b = targetName or targets[1]
            if not a or not b then
                notify("Incomplete", "Pick both skins first", Symbols.circle, 4)
                return
            end
            if not guarded(function() setSwap(w, a, b) end, b) then
                notify("Conflict", S.status, Symbols.circle, 6)
                return
            end
            notify(w, a .. " > " .. b, Symbols.checkmarkSeal, 3)
        end,
    })

    local clearRow = formSwapDo:Row()
    clearRow:Left():TitleStack({ Title = "Clear", Subtitle = "Remove every swap line for this weapon" })
    clearRow:Right():Button({
        Label = "Clear swaps",
        State = "Secondary",
        Pushed = function()
            local w = swapWeapon
            if not w or not S.swaps[w] then
                notify("Nothing to clear", "No swaps on " .. tostring(w), Symbols.circle, 3)
                return
            end
            for name in pairs(S.swaps[w]) do setSwap(w, name, nil) end
            notify("Cleared", w, Symbols.arrowClockwise, 3)
        end,
    })

    -- Both lists are snapshots taken while the window was built. Equipping a
    -- skin on the Skins tab changes what you own, and the swap pickers never
    -- heard about it until a full reload.
    local refreshRow = formSwapDo:Row()
    refreshRow:Left():TitleStack({
        Title = "Refresh lists",
        Subtitle = "Rebuild the two pickers from the config as it stands now",
    })
    refreshRow:Right():Button({
        Label = "Refresh",
        State = "Secondary",
        Pushed = function()
            owned = ownedSkins()
            targets = swapTargets()
            ownedName = owned[1]
            targetName = targets[1]
            pcall(function()
                ownedPick.Options = owned
                ownedPick.Value = 1
                ownedPick.Label = owned[1]
                targetPick.Options = targets
                targetPick.Value = 1
                targetPick.Label = targets[1]
            end)
            notify("Refreshed", #owned .. " owned, " .. #targets .. " targets",
                   Symbols.checkmarkSeal, 3)
        end,
    })

    local clashRow = formSwapDo:Row()
    clashRow:Left():TitleStack({ Title = "Conflicts", Subtitle = "Lines that render the same model" })
    clashRow:Right():Button({
        Label = "Check",
        State = "Secondary",
        Pushed = function()
            local c = clashMsg()
            if c then
                notify("Conflict", c, Symbols.circle, 6)
            else
                notify("No conflicts", "Every line renders a different model", Symbols.checkmarkSeal, 3)
            end
        end,
    })

    -- Extras ---------------------------------------------------------------

    local exTab = lib:Tab({ Title = "Extras", Icon = Symbols.sparkles })

    local EXTRAS = {
        {section = "skybox", key = "Preset", label = "Sky", icon = Symbols.sparkles,
         options = {"(game)", "blue", "space", "graveyard", "sudden death", "station", "westown",
            "black", "gray", "galaxy", "aurora", "night", "northern lights", "sunny sky", "minecraft"}},
        {section = "lighting", key = "Preset", label = "Lighting", icon = Symbols.sparkles,
         options = {"(game)", "dark", "match"}},
        {section = "nohands", key = "All", label = "Hands", icon = Symbols.circle,
         options = {"shown", "hidden"}, values = {false, "true"}},
        {section = "healthbar", key = "Style", label = "Health bar", icon = Symbols.circle,
         options = {"(game)", "Color", "Rainbow", "Gradient", "Health", "Sky"}},
        {section = "scope", key = "Clear", label = "Scope shading", icon = Symbols.circle,
         options = {"game's", "removed"}, values = {false, "on"}},
    }

    local formWorld = exTab:PageSection({ Title = "World and HUD" }):Form()

    for _, e in ipairs(EXTRAS) do
        local stored = (S.values[e.section] or {})[e.key]
        local currentIndex = 1
        if stored then
            for i, opt in ipairs(e.options) do
                if e.values then
                    if tostring(e.values[i]) == stored then currentIndex = i end
                elseif opt == stored then
                    currentIndex = i
                end
            end
        end

        local row = formWorld:Row({ SearchIndex = e.label })
        row:Left():TitleStack({ Title = e.label, Subtitle = "Writes [" .. e.section .. "] " .. e.key })
        row:Right():PullDownButton({
            Label = e.options[currentIndex],
            Options = e.options,
            Value = currentIndex,
            ValueChanged = function(_, i)
                local choice = e.options[i] or e.options[1]
                local v = choice
                if e.values then
                    v = e.values[i]
                elseif choice == "(game)" or choice == "game's" then
                    v = nil
                end
                guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, choice)
                notify(e.label, choice, e.icon, 3)
            end,
        })
    end

    -- Tracer colour: three channels and a live swatch. Cascade has no colour
    -- picker, and a hex box is not something you want to type in a game.
    local traceHex = (S.values.tracers or {}).Color or "ff66cc"
    local function hexToColor(h)
        local ok, c = pcall(Color3.fromHex, tostring(h))
        if ok and typeof(c) == "Color3" then return c end
        return Color3.fromRGB(255, 102, 204)
    end
    local tracer = hexToColor(traceHex)
    local function colorToHex(c)
        return string.lower(c:ToHex())
    end

    local formMarks = exTab:PageSection({
        Title = "Your own",
        Subtitle = "Colour and sound the engine will use",
    }):Form()

    local swatchRow = formMarks:Row()
    swatchRow:Left():TitleStack({ Title = "Tracer colour", Subtitle = "Writes [Tracers] Color" })
    local swatch = swatchRow:Right():ImageSurface({
        Image = "",
        SurfaceColor = tracer,
        Gradient = false,
        Size = UDim2.fromOffset(44, 26),
    })

    local function pushTracer(c)
        tracer = c
        local hex = colorToHex(c)
        pcall(function() swatch.SurfaceColor = c end)
        guarded(function() setMapping("tracers", "Color", hex) end, hex)
    end

    local channelRows = {}
    for _, ch in ipairs({{"Red", 1}, {"Green", 2}, {"Blue", 3}}) do
        local row = formMarks:Row({ SearchIndex = ch[1] .. " channel" })
        row:Left():TitleStack({ Title = ch[1], Subtitle = "Tracer " .. ch[1]:lower() .. " channel" })
        local value = ({tracer.R, tracer.G, tracer.B})[ch[2]]
        local slider
        slider = row:Right():Slider({
            Minimum = 0,
            Maximum = 255,
            Value = math.floor(value * 255 + 0.5),
            ValueChanged = function(_, v)
                local cur = {math.floor(tracer.R * 255 + 0.5), math.floor(tracer.G * 255 + 0.5),
                             math.floor(tracer.B * 255 + 0.5)}
                cur[ch[2]] = math.floor(v + 0.5)
                pushTracer(Color3.fromRGB(cur[1], cur[2], cur[3]))
            end,
        })
        channelRows[#channelRows + 1] = slider
    end

    local soundRow = formMarks:Row({ SearchIndex = "hit sound" })
    soundRow:Left():TitleStack({ Title = "Hit sound", Subtitle = "Asset id for [Sounds] Hit" })
    soundRow:Right():TextField({
        Placeholder = "13110130082",
        Value = (S.values.sounds or {}).Hit or "",
        TextChanged = function(_, v)
            local id = tostring(v or ""):gsub("%D", "")
            if id ~= "" then
                guarded(function() setMapping("sounds", "Hit", id) end, id)
            end
        end,
    })

    -- Engine ---------------------------------------------------------------

    local engTab = lib:Tab({ Title = "Engine", Icon = Symbols.cpu })

    local formRun = engTab:PageSection({ Title = "Run" }):Form()

    local statusRow = formRun:Row()
    local statusLabel = statusRow:Left():TitleStack({ Title = "Status", Subtitle = S.status })
    onStatus = function(ok, msg)
        pcall(function() statusLabel.Subtitle = (ok and "" or "! ") .. tostring(msg) end)
    end

    local applyRow = formRun:Row()
    applyRow:Left():TitleStack({
        Title = "Apply",
        Subtitle = "Saves the config and runs the engine in the current match",
    })
    applyRow:Right():Button({ Label = "Apply", Pushed = function() doApply(false) end })

    local saveRow = formRun:Row()
    saveRow:Left():TitleStack({ Title = "Save", Subtitle = "Writes rivals_config.lua, keeps one backup" })
    saveRow:Right():Button({
        Label = "Save config",
        State = "Secondary",
        Pushed = function()
            if saveConfig() then
                notify("Saved", "rivals_config.lua written", Symbols.checkmarkSeal, 3)
            else
                notify("Save failed", S.status, Symbols.circle, 6)
            end
        end,
    })

    local restoreRow = formRun:Row()
    restoreRow:Left():TitleStack({
        Title = "Restore",
        Subtitle = "Runs the engine on an empty config, undoing every line",
    })
    restoreRow:Right():Button({
        Label = "Game look",
        State = "Secondary",
        Pushed = function() doApply(true) end,
    })

    local formRecover = engTab:PageSection({ Title = "Recovery" }):Form()

    local undoRow = formRecover:Row()
    undoRow:Left():TitleStack({ Title = "Undo last save", Subtitle = "Puts the previous config back" })
    undoRow:Right():Button({
        Label = "Undo",
        State = "Secondary",
        Pushed = function()
            local ok, body = pcall(readfile, BACKUP)
            if not ok or type(body) ~= "string" or body == "" then
                notify("Nothing to undo", "No backup on disk yet", Symbols.circle, 3)
                return
            end
            if S.dirty then
                notify("Unsaved changes", "Save or reload before undoing", Symbols.circle, 4)
                return
            end
            history_push(S.base or "")
            pcall(writefile, FILE, body)
            loadConfig()
            onStatus(true, S.status)
            notify("Restored", "Previous config is back", Symbols.arrowClockwise, 3)
        end,
    })

    local shareRow = formRecover:Row()
    shareRow:Left():TitleStack({ Title = "Share code", Subtitle = "RSC1 base64 of the saved config" })
    shareRow:Right():Button({
        Label = "Copy",
        State = "Secondary",
        Pushed = function()
            if type(base64encode) ~= "function" or type(setclipboard) ~= "function" then
                notify("Clipboard", "This executor has no clipboard", Symbols.circle, 4)
                return
            end
            local out = {}
            for l in ((S.base or "") .. "\n"):gmatch("(.-)\n") do
                l = trim(l)
                if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
            end
            local ok = pcall(setclipboard, "RSC1:" .. base64encode(table.concat(out, "\n")))
            notify(ok and "Copied" or "Failed", "RSC1 share code", Symbols.checkmarkSeal, 3)
        end,
    })

    local reloadRow = formRecover:Row()
    reloadRow:Left():TitleStack({ Title = "Reload config", Subtitle = "Re-read rivals_config.lua from disk" })
    reloadRow:Right():Button({
        Label = "Reload",
        State = "Secondary",
        Pushed = function()
            loadConfig()
            notify("Reloaded", S.status, Symbols.checkmarkSeal, 3)
        end,
    })

    -- Settings -------------------------------------------------------------

    local sys = Window:Section({ Title = "System" })
    local setTab = sys:Tab({ Title = "Settings", Icon = Symbols.gearshape })

    local formBehaviour = setTab:PageSection({ Title = "Behaviour" }):Form()

    local function toggleRow(parent, title, subtitle, value, onChange, search)
        local row = parent:Row({ SearchIndex = search or title })
        row:Left():TitleStack({ Title = title, Subtitle = subtitle })
        row:Right():Toggle({
            Value = value,
            ValueChanged = function(_, v)
                onChange(v)
                saveSettings()
            end,
        })
    end

    toggleRow(formBehaviour, "Apply on join",
        "Runs once per server, as soon as the weapon models load", Cfg.autoapply,
        function(v) Cfg.autoapply = v end, "auto apply")

    toggleRow(formBehaviour, "Safe mode",
        "Skins, wraps, finishers and charms only", Cfg.safe,
        function(v) Cfg.safe = v end, "safe mode")

    toggleRow(formBehaviour, "Strict engine",
        "Local engine file only, never downloads", Cfg.strictEngine,
        function(v) Cfg.strictEngine = v end, "strict engine")

    local formLook = setTab:PageSection({ Title = "Appearance" }):Form()

    local themeRow = formLook:Row({ SearchIndex = "theme dark light" })
    themeRow:Left():TitleStack({ Title = "Theme", Subtitle = "Applies to the window immediately" })
    themeRow:Right():PullDownButton({
        Label = Cfg.theme,
        Options = Themes,
        Value = indexOf(Themes, Cfg.theme),
        ValueChanged = function(_, i)
            Cfg.theme = Themes[i] or "Dark"
            App.Theme = cascade.Themes[Cfg.theme]
            saveSettings()
        end,
    })

    local accentRow = formLook:Row({ SearchIndex = "accent colour" })
    accentRow:Left():TitleStack({ Title = "Accent", Subtitle = "The colour of every switch and selection" })
    accentRow:Right():PullDownButton({
        Label = Cfg.accent,
        Options = Accents,
        Value = indexOf(Accents, Cfg.accent),
        ValueChanged = function(_, i)
            Cfg.accent = Accents[i] or "Blue"
            App.Accent = cascade.Accents[Cfg.accent]
            saveSettings()
        end,
    })

    toggleRow(formLook, "Thumbnails",
        "Off saves bandwidth and memory, cards show initials", Cfg.images,
        function(v)
            Cfg.images = v
            if not v then notify("Pictures off", "Cards show initials until you reopen", Symbols.circle, 3) end
        end, "thumbnails pictures")

    local formMaint = setTab:PageSection({ Title = "Maintenance" }):Form()

    local reloadListsRow = formMaint:Row()
    reloadListsRow:Left():TitleStack({
        Title = "Reload lists",
        Subtitle = "Downloads the weapon and skin list again and rebuilds the window",
    })
    reloadListsRow:Right():Button({
        Label = "Reload",
        State = "Secondary",
        Pushed = function()
            notify("Reloading", "Downloading the skin list", Symbols.circle, 3)
            loadCatalog(function(ok)
                if not ok then
                    notify("Failed", "The skin list did not download", Symbols.circle, 6)
                    return
                end
                pcall(function() App:Destroy() end)
                App, Window, onStatus = nil, nil, nil
                -- buildApp sets onStatus and calls it on its last line. If it
                -- throws, onStatus is still nil and the old unguarded call
                -- threw a second time on top of the first.
                local built, err = pcall(buildApp)
                if not built then
                    warn("[ETHERIUM] rebuild failed: " .. tostring(err))
                    print("[ETHERIUM] rebuild failed: " .. tostring(err))
                end
            end)
        end,
    })

    local unloadRow = formMaint:Row()
    unloadRow:Left():TitleStack({ Title = "Unload", Subtitle = "Shut ETHERIUM down" })
    unloadRow:Right():Button({
        Label = "Unload",
        State = "Destructive",
        Pushed = function()
            if type(_G.__ETHERIUM) == "table" and _G.__ETHERIUM.stop then
                _G.__ETHERIUM.stop()
            end
        end,
    })

    onStatus(true, S.status)
end

-- ---------------------------------------------------------------------------
-- start
-- ---------------------------------------------------------------------------

-- There used to be a `typeof(notify) == "function"` probe here, meant to reach
-- the executor's own toast. By this line `notify` is this file's own local, so
-- it always matched and was always called with the wrong arguments, before App
-- existed. It did nothing and read like it did something.

-- The window used to wait for the skin list before it existed at all, so the
-- first thing the user saw was nothing, for as long as the download took. It
-- opens first now, with "Loading the skin list..." where the grid goes, and is
-- rebuilt once the catalog lands and the weapon lists have something in them.
local function openWindow(why)
    local built, err = pcall(buildApp)
    if not built then
        warn("[ETHERIUM] the window failed to build (" .. why .. "): " .. tostring(err))
        print("[ETHERIUM] the window failed to build (" .. why .. "): " .. tostring(err))
        print("[ETHERIUM] environment: " .. capabilities())
        return false
    end
    return true
end

if not openWindow("first open") then return end

notify("Loading", "Downloading the skin list", Symbols.arrowClockwise, 3)

loadCatalog(function(ok)
    pcall(function() if App then App:Destroy() end end)
    App, Window, onStatus = nil, nil, nil
    if not openWindow("after the catalog") then return end

    local w, s = catalogTotals()
    if ok then
        notify("Ready", w .. " weapons, " .. s .. " skins. Right Shift toggles the window.",
               Symbols.checkmarkSeal, 5)
    else
        notify("Skin list offline", "The window still works, but the browser is empty",
               Symbols.circle, 6)
    end
end)

task.spawn(function()
    while _G.__ETHERIUM_TOKEN == TOKEN do
        if Cfg.autoapply and not Busy.on and not upstreamBusy() then
            local ctx = applyContext()
            if ctx and _G.__RivalsMergedAuto ~= ctx.key then
                _G.__RivalsMergedAuto = ctx.key
                local crashed = crashedStep()
                if crashed then
                    Cfg.safe = true
                    saveSettings()
                    notify("Recovered", "Last run stopped at " .. crashed:sub(1, 40) .. " - skins only",
                           Symbols.circle, 6)
                end
                if isfile(FILE) and (readfile(FILE) or ""):find("%S") then
                    doApply(false)
                end
            end
        end
        task.wait(2)
    end
end)

local function stop()
    if _G.__ETHERIUM_TOKEN == TOKEN then _G.__ETHERIUM_TOKEN = nil end
    pcall(function() if App then App:Destroy() end end)
    App, Window = nil, nil
    print("[ETHERIUM] unloaded")
end

_G.__ETHERIUM = {
    stop = stop,
    state = S,
    version = VERSION,
    config = FILE,
    apply = function() doApply(false) end,
    panic = function() doApply(true) end,
    reload = loadConfig,
    catalog = loadCatalog,
    ui = cascade,
}

setStatus(true, "Ready - %d config lines", #S.lines)
print("[ETHERIUM " .. VERSION .. "] ready")
