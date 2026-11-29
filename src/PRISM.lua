-- PRISM -- RIVALS cosmetics window
-- v1.0.1
--
-- X unloads the script instead of hiding the window.
-- Skin tiles now show the site's thumbnails, with a bounded download queue
-- and a disk cache. Hover, selection and the open animation are interpolated.

local VERSION   = "1.0.1"
local FILE      = "rivals_config.lua"
local BACKUP    = "rivals_config.backup.lua"
local SETTINGS  = "prism_settings.txt"
local HISTORY   = "prism_history.txt"
local CRUMB     = "prism_crash.txt"
local PINFILE   = "prism_engine_pin.txt"
local LOADOUT   = "prism_loadout_"
local CACHEDIR  = "prism_cache"
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = "--@@ "
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    "RivalsSkinSwapper.lua",
    "workspace/RivalsSkinSwapper.lua",
    "scripts/RivalsSkinSwapper.lua",
}
local ENGINE_URL = "https://raw.githubusercontent.com/Martinikaws/RivalsSkinChangerFULLMATCHA/refs/heads/main/main.lua"
local SITE       = "https://martinikaws.github.io/rivals-skins/"

local ACCENTS = {"568cff","8b5cf6","ec4899","ef4444","f97316","eab308","22c55e","14b8a6","06b6d4","e5e7eb"}

local PAD, GAP = 14, 10
local TILE_W, TILE_H = 116, 118
local IMG_MAX = 180          -- pictures held in memory before the cache is trimmed
local IMG_DECODE_GAP = 0.06  -- seconds between image uploads to the GPU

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
local SLOT_ORDER  = {"Primary","Secondary","Melee","Utility","Other"}
local SLOT_LABELS = {All = "All", Primary = "Primary", Secondary = "Secondary",
                     Melee = "Melee", Utility = "Utility", Other = "Other"}

local KEY_NAMES = {
    [0x08]="Backspace",[0x09]="Tab",[0x0D]="Enter",[0x14]="CapsLock",[0x20]="Space",
    [0x21]="PageUp",[0x22]="PageDown",[0x23]="End",[0x24]="Home",[0x25]="Left",[0x26]="Up",
    [0x27]="Right",[0x28]="Down",[0x2D]="Insert",[0x2E]="Delete",[0xA0]="LShift",
    [0xA1]="RShift",[0xA2]="LCtrl",[0xA3]="RCtrl",[0xA4]="LAlt",[0xA5]="RAlt",
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or ("Key " .. tostring(vk)) end

assert(Drawing and type(Drawing.new) == "function", "Drawing library required")
assert(type(readfile) == "function" and type(writefile) == "function"
   and type(isfile) == "function", "file functions required")

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__PRISM) == "table" and type(_G.__PRISM.stop) == "function" then
    pcall(_G.__PRISM.stop)
end
local TOKEN = {}
_G.__PRISM_TOKEN = TOKEN

-- ---------------------------------------------------------------------------
-- colour
-- ---------------------------------------------------------------------------

local function hexColor(hex, fallback)
    hex = tostring(hex or ""):gsub("^#", "")
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not (r and g and b) then return fallback or Color3.fromRGB(86, 140, 255) end
    return Color3.fromRGB(r, g, b)
end

local function mix(a, b, t)
    t = math.max(0, math.min(1, t))
    return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

local T = {
    bg      = Color3.fromRGB(11, 12, 16),
    surf    = Color3.fromRGB(17, 19, 25),
    surf2   = Color3.fromRGB(23, 26, 34),
    surf3   = Color3.fromRGB(31, 35, 45),
    line    = Color3.fromRGB(38, 43, 54),
    lineHot = Color3.fromRGB(56, 63, 78),
    text    = Color3.fromRGB(232, 235, 242),
    dim     = Color3.fromRGB(147, 155, 175),
    faint   = Color3.fromRGB(92, 100, 122),
    good    = Color3.fromRGB(74, 222, 128),
    bad     = Color3.fromRGB(248, 113, 113),
    warn    = Color3.fromRGB(250, 204, 21),
    accent    = Color3.fromRGB(86, 140, 255),
    accentHot = Color3.fromRGB(110, 158, 255),
    accentDim = Color3.fromRGB(30, 42, 70),
    onAccent  = Color3.fromRGB(255, 255, 255),
}

local function applyAccent(hex)
    local c = hexColor(hex, Color3.fromRGB(86, 140, 255))
    T.accent    = c
    T.accentHot = mix(c, Color3.new(1, 1, 1), 0.16)
    T.accentDim = mix(c, T.bg, 0.78)
    local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
    T.onAccent = lum > 0.62 and Color3.fromRGB(16, 18, 24) or Color3.fromRGB(255, 255, 255)
end
applyAccent("568cff")

-- ---------------------------------------------------------------------------
-- config model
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
end

local function swapline(l)
    local w, o, t = l:match("^%s*([^|]-)%s*|%s*([^>]-)%s*>%s*(.-)%s*$")
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = "Starting...", ok = true,
    tab = "Skins", mode = "Switch",
    weapon = nil, slotTab = "All",
    swapOwned = {},
    cosKind = "wraps", cosOwned = {},
    queue = {},
    inputs = {}, scroll = {},
    log = {},
    closeRequested = false,
}

local history_push

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    if not ok then msg = tostring(fmt) end
    S.log[#S.log + 1] = msg
    if #S.log > 200 then table.remove(S.log, 1) end
end

local function setStatus(ok, fmt, ...)
    local good, msg = pcall(string.format, fmt, ...)
    if not good then msg = tostring(fmt) end
    S.ok, S.status = ok and true or false, tostring(msg)
    log("%s", S.status)
end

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
    local raw = isfile(FILE) and readfile(FILE) or ""
    if type(raw) ~= "string" then raw = "" end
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

local function clashes()
    local out, sec, seen = {}, "skins", {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. " -> " .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == "skins" then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= "default" and low ~= "standard" then claim("m:", k, v) end
                end
            end
        elseif sec == "finishers" or sec == "charms" then
            local k, v = kv(l)
            if k and v then
                local model = (sec == "charms") and (v:match("^(Season %d+)%s") or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return "Same look on two lines, the engine skips them: " .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, "%s is already used by another line", tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, "Reload the config before saving")
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, "The config changed outside this window - Reload first")
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == "string" then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, "Backup failed - nothing written")
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == "string" then pcall(writefile, FILE, cur) end
        setStatus(false, "Write did not verify - rolled back")
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end

-- ---------------------------------------------------------------------------
-- history, loadouts, share codes
-- ---------------------------------------------------------------------------

local H = {}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= "string" then return out end
    local cur
    for l in (body:gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        if l:sub(1, #HSEP) == HSEP then
            cur = {stamp = l:sub(#HSEP + 1), body = {}}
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
    for i = 1, math.min(#list, HISTORY_N) do
        out[#out + 1] = HSEP .. list[i].stamp .. "\n" .. list[i].text:gsub("\n+$", "")
    end
    H.cache, H.lcache = nil, nil
    pcall(writefile, HISTORY, table.concat(out, "\n") .. "\n")
end

function H.diff(a, b)
    local function set(t)
        local m, order = {}, {}
        for l in ((t or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
            l = trim(l)
            if l ~= "" and l:sub(1, 2) ~= "--" and not m[l] then
                m[l] = true
                order[#order + 1] = l
            end
        end
        return m, order
    end
    local ma, oa = set(a)
    local mb, ob = set(b)
    local added, removed = {}, {}
    for _, l in ipairs(ob) do if not ma[l] then added[#added + 1] = l end end
    for _, l in ipairs(oa) do if not mb[l] then removed[#removed + 1] = l end end
    return added, removed
end

function H.view(saved, now)
    local v = H.cache
    if v and v.saved == saved and v.now == now and tick() - v.at < 0.5 then return v end
    local list = H.list()
    for _, e in ipairs(list) do
        local a, r = H.diff(e.text, saved)
        e.changes = #a + #r
    end
    local added, removed = H.diff(saved, now)
    v = {saved = saved, now = now, at = tick(), list = list, added = added, removed = removed}
    H.cache = v
    return v
end

function H.loadoutPath(n) return LOADOUT .. tostring(n) .. ".lua" end

function H.loadout(n)
    local ok, body = pcall(readfile, H.loadoutPath(n))
    if not ok or type(body) ~= "string" or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {name = (name and name ~= "" and name) or ("Loadout " .. n),
            text = body:gsub("^%-%- loadout: [^\n]*\n", "")}
end

function H.saveLoadout(n, name, body)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = "Loadout " .. n end
    local ok = pcall(writefile, H.loadoutPath(n), "-- loadout: " .. name .. "\n" .. body)
    if not ok or not H.loadout(n) then
        setStatus(false, "Could not save loadout %d", n)
        return nil
    end
    H.lcache = nil
    return name
end

function H.loadouts()
    local c = H.lcache
    if c and tick() - c.at < 1 then return c.list end
    local list = {}
    for n = 1, LOADOUTS do list[n] = H.loadout(n) or false end
    H.lcache = {at = tick(), list = list}
    return list
end

function H.code(body)
    if type(base64encode) ~= "function" then return nil end
    local out = {}
    for l in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok, enc = pcall(base64encode, table.concat(out, "\n"))
    if not ok or type(enc) ~= "string" then return nil end
    return "RSC1:" .. enc
end

function H.decode(t)
    t = trim(t or "")
    local code = t:match("^RSC1:([%w%+/=]+)$")
    if code then
        if type(base64decode) ~= "function" then return nil end
        local ok, out = pcall(base64decode, code)
        return (ok and type(out) == "string" and out ~= "") and out or nil
    end
    return t ~= "" and t or nil
end

-- ---------------------------------------------------------------------------
-- settings
-- ---------------------------------------------------------------------------

local Cfg = {
    toggle = 0xA1, accent = "568cff", autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true, images = true,
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= "string" then return false end
    local function num(k, lo, hi)
        local v = tonumber(body:match(k .. "%s*=%s*(%-?%d+)"))
        if v and v >= lo and v <= hi then return v end
    end
    local tk = num("toggle", 0, 255)
    if tk and KEY_NAMES[tk] then Cfg.toggle = tk end
    local pk = num("panic", 0, 255)
    Cfg.panic = (pk and pk ~= 0 and KEY_NAMES[pk]) and pk or nil
    local mo = num("mouseoffset", -200, 200)
    if mo then Cfg.mouseOffset = mo end
    local ac = body:match("accent%s*=%s*(%x%x%x%x%x%x)")
    if ac then
        for _, a in ipairs(ACCENTS) do if a == ac then Cfg.accent = ac break end end
    end
    Cfg.autoapply    = body:match("autoapply%s*=%s*1") == "1"
    Cfg.safe         = body:match("safe%s*=%s*1") == "1"
    Cfg.strictEngine = body:match("strictengine%s*=%s*1") == "1"
    Cfg.notify       = body:match("notify%s*=%s*0") ~= "0"
    Cfg.images       = body:match("images%s*=%s*0") ~= "0"
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "toggle=%d\npanic=%d\naccent=%s\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nimages=%d\nmouseoffset=%d\n",
        Cfg.toggle, Cfg.panic or 0, Cfg.accent,
        Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0,
        Cfg.images and 1 or 0, Cfg.mouseOffset))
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
        local from = math.max(1, #t - 299)
        writefile(CRUMB, table.concat(t, "\n", from) .. "\n")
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

local b32 = rawget(_G, "bit32")

local function crc32(s)
    if not b32 then return nil end
    local crc = 0xFFFFFFFF
    for i = 1, #s do
        crc = b32.bxor(crc, s:byte(i))
        for _ = 1, 8 do
            local mask = b32.band(crc, 1) == 1 and 0xFFFFFFFF or 0
            crc = b32.bxor(b32.rshift(crc, 1), b32.band(0xEDB88320, mask))
        end
    end
    return b32.bnot(crc)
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
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, "local " .. path end
    if Cfg.strictEngine then
        return nil, "no local engine file (strict engine is on)"
    end
    body = fetch(ENGINE_URL)
    if not body or #body <= 1000 then
        return nil, "engine download failed"
    end
    local got = crc32(body)
    if not got then return body, "remote, unpinned" end
    got = hex8(got)
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == "string" and trim(pin):match("^(%x%x%x%x%x%x%x%x)") or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, "pinned " .. got
    end
    if pin ~= got then
        return nil, "engine CRC changed: pinned " .. pin .. ", got " .. got
    end
    return body, "pin " .. got
end

local function weaponsFolder()
    local lp = game:GetService("Players").LocalPlayer
    local ps = lp and lp:FindFirstChild("PlayerScripts")
    local a = ps and ps:FindFirstChild("Assets")
    local vm = a and a:FindFirstChild("ViewModels")
    return vm and vm:FindFirstChild("Weapons")
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= "string" or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= "number" or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = "idle"}

local function applyConfig(panic)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, "Join a match and let the weapon models load")
        return false
    end
    if upstreamBusy() then
        setStatus(false, "The engine is already running")
        return false
    end
    if not panic then
        if not saveConfig() then return false end
        local c = clashMsg()
        if c then
            setStatus(false, "%s", c)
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
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == "string" then S.base = cur end
        end
    else
        local stage = Busy.stage or "unknown"
        crumb("run: failed at " .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, "%s failed - %s", stage, tostring(note):sub(1, 140))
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

local function loadCatalog()
    task.spawn(function()
        local body = fetch(SITE .. "skin_icon_map.json")
        local map = body and decodeJson(body)
        if type(map) ~= "table" then
            setStatus(false, "The skin list did not download")
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= "Unobtainable" and type(list) == "table" then
                local names = {}
                info[weapon] = {}
                for skin, d in pairs(list) do
                    if type(skin) == "string" and skin ~= "Standard" and skin ~= "Default" then
                        names[#names + 1] = skin
                    end
                    if type(d) == "table" and type(d.src) == "string" then
                        info[weapon][skin] = {src = d.src, rarity = d.rarity}
                    end
                end
                table.sort(names)
                weapons[#weapons + 1] = weapon
                skins[weapon] = names
            end
        end
        table.sort(weapons)
        Cat.weapons, Cat.skins, Cat.info, Cat.loaded = weapons, skins, info, true
        if not S.weapon or not skins[S.weapon] then S.weapon = weapons[1] end
        local n = 0
        for _, v in pairs(skins) do n = n + #v end
        setStatus(true, "%d weapons, %d skins", #weapons, n)
    end)
end

-- ---------------------------------------------------------------------------
-- images
-- ---------------------------------------------------------------------------

local IMG = {data = {}, state = {}, queue = {}, running = false, decodeAt = 0,
             objects = {}, drawn = {}, order = {}}

local function imgPath(src)
    return CACHEDIR .. "/" .. tostring(src):gsub("[^%w%-_%.]", "_")
end

local function imgLoad(src)
    local cached = imgPath(src)
    if isfile(cached) then
        local ok, body = pcall(readfile, cached)
        if ok and type(body) == "string" and #body > 64 then return body end
    end
    local body = fetch(src:find("^https?://") and src or (SITE .. src))
    if type(body) ~= "string" or body:sub(2, 4) ~= "PNG" then return nil end
    pcall(writefile, cached, body)
    return body
end

local function imgRequest(src)
    local st = IMG.state[src]
    if st then return st end
    IMG.state[src] = "queued"
    IMG.queue[#IMG.queue + 1] = src
    if not IMG.running then
        IMG.running = true
        pcall(makefolder, CACHEDIR)
        task.spawn(function()
            while #IMG.queue > 0 and _G.__PRISM_TOKEN == TOKEN do
                local s = table.remove(IMG.queue)   -- newest first
                local ok, body = pcall(imgLoad, s)
                IMG.data[s] = ok and body or nil
                IMG.state[s] = IMG.data[s] and "ok" or "failed"
                if IMG.data[s] then
                    IMG.order[#IMG.order + 1] = s
                    while #IMG.order > IMG_MAX do
                        local old = table.remove(IMG.order, 1)
                        IMG.data[old], IMG.state[old] = nil, nil
                    end
                end
                task.wait(0.02)
            end
            IMG.running = false
        end)
    end
    return IMG.state[src]
end

local function imgDraw(src, x, y, w, h, z, key)
    if not Cfg.images or not src then return false end
    local st = imgRequest(src)
    if st ~= "ok" then return false end
    key = key or src
    local slot = IMG.objects[key]
    if not slot or slot.path ~= src then
        if Busy.on or upstreamBusy() or tick() < IMG.decodeAt then return false end
        IMG.decodeAt = tick() + IMG_DECODE_GAP
        if slot then pcall(function() slot.obj:Remove() end) end
        local obj = Drawing.new("Image")
        obj.Visible = false
        local ok = pcall(function() obj.Data = IMG.data[src] end)
        if not ok then
            pcall(function() obj:Remove() end)
            IMG.objects[key], IMG.state[src] = nil, "failed"
            return false
        end
        slot = {obj = obj, cache = {}, path = src}
        IMG.objects[key] = slot
    end
    local o, c = slot.obj, slot.cache
    if c.px ~= x or c.py ~= y then
        c.px, c.py = x, y
        pcall(function() o.Position = Vector2.new(x, y) end)
    end
    if c.pw ~= w or c.ph ~= h then
        c.pw, c.ph = w, h
        pcall(function() o.Size = Vector2.new(w, h) end)
    end
    if c.z ~= z then c.z = z; pcall(function() o.ZIndex = z end) end
    if not c.Visible then c.Visible = true; pcall(function() o.Visible = true end) end
    IMG.drawn[key] = slot
    return true
end

local function imgFlush()
    for key, slot in pairs(IMG.objects) do
        if not IMG.drawn[key] and slot.cache.Visible then
            slot.cache.Visible = false
            pcall(function() slot.obj.Visible = false end)
        end
    end
    IMG.drawn = {}
end

local function imgWipe()
    for _, slot in pairs(IMG.objects) do
        pcall(function() slot.obj.Visible = false; slot.obj:Remove() end)
    end
    IMG.objects, IMG.drawn = {}, {}
end

-- ---------------------------------------------------------------------------
-- drawing
-- ---------------------------------------------------------------------------

local FONT   = (Drawing.Fonts and (Drawing.Fonts.System or Drawing.Fonts.UI)) or 0
local FONT_B = (Drawing.Fonts and (Drawing.Fonts.SystemBold or Drawing.Fonts.System)) or FONT

local POOL, CACHE, USED = {sq = {}, tx = {}, ln = {}}, {sq = {}, tx = {}, ln = {}}, {sq = 0, tx = 0, ln = 0}
local KINDS = {sq = "Square", tx = "Text", ln = "Line"}

local function take(kind)
    local i = USED[kind] + 1
    USED[kind] = i
    local o = POOL[kind][i]
    if not o then
        o = Drawing.new(KINDS[kind])
        POOL[kind][i] = o
        CACHE[kind][i] = {}
        if kind == "tx" then pcall(function() o.Outline = false end) end
    end
    return o, CACHE[kind][i]
end

local function put(o, c, k, v)
    if c[k] ~= v then
        c[k] = v
        pcall(function() o[k] = v end)
    end
end

local function place(o, c, k, x, y)
    if c[k .. "x"] ~= x or c[k .. "y"] ~= y then
        c[k .. "x"], c[k .. "y"] = x, y
        pcall(function() o[k] = Vector2.new(x, y) end)
    end
end

local function place2(o, c, ax, ay, bx, by)
    if c.ax ~= ax or c.ay ~= ay then
        c.ax, c.ay = ax, ay
        pcall(function() o.From = Vector2.new(ax, ay) end)
    end
    if c.bx ~= bx or c.by ~= by then
        c.bx, c.by = bx, by
        pcall(function() o.To = Vector2.new(bx, by) end)
    end
end

local function rect(x, y, w, h, color, z, radius)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, "Position", x, y)
    place(o, c, "Size", w, h)
    put(o, c, "Color", color or T.surf2)
    put(o, c, "Filled", true)
    put(o, c, "Corner", radius or 0)
    put(o, c, "ZIndex", z or 1)
    put(o, c, "Visible", true)
end

local function stroke(x, y, w, h, color, z, radius, thick)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, "Position", x, y)
    place(o, c, "Size", w, h)
    put(o, c, "Color", color or T.line)
    put(o, c, "Filled", false)
    put(o, c, "Thickness", thick or 1)
    put(o, c, "Corner", radius or 0)
    put(o, c, "ZIndex", z or 1)
    put(o, c, "Visible", true)
end

local function line(ax, ay, bx, by, color, z, thick)
    local o, c = take("ln")
    place2(o, c, ax, ay, bx, by)
    put(o, c, "Color", color or T.line)
    put(o, c, "Thickness", thick or 1)
    put(o, c, "ZIndex", z or 5)
    put(o, c, "Visible", true)
end

local function text(s, x, y, color, size, z, bold, center)
    s = tostring(s or "")
    if s == "" then return end
    size = size or 12
    local o, c = take("tx")
    put(o, c, "Text", s)
    put(o, c, "Size", size)
    put(o, c, "Font", bold and FONT_B or FONT)
    put(o, c, "Color", color or T.text)
    put(o, c, "ZIndex", z or 5)
    put(o, c, "Center", center and true or false)
    place(o, c, "Position", math.floor(x), math.floor(y))
    put(o, c, "Visible", true)
end

local FRAME_DT = 0.016
local HOVER = {}

local function hover(id, on, speed)
    local v = HOVER[id] or 0
    v = v + ((on and 1 or 0) - v) * math.min(1, FRAME_DT * (speed or 16))
    HOVER[id] = v
    return v
end

local function beginFrame()
    USED.sq, USED.tx, USED.ln = 0, 0, 0
end

local function endFrame()
    for kind, list in pairs(POOL) do
        for i = USED[kind] + 1, #list do
            local c = CACHE[kind][i]
            if c and c.Visible ~= false then
                c.Visible = false
                pcall(function() list[i].Visible = false end)
            end
        end
    end
end

local Measurer = nil

local function wipe()
    for kind, list in pairs(POOL) do
        for _, o in ipairs(list) do pcall(function() o.Visible = false; o:Remove() end) end
        POOL[kind], CACHE[kind], USED[kind] = {}, {}, 0
    end
    imgWipe()
    if Measurer then pcall(function() Measurer:Remove() end) Measurer = nil end
end

do
    local cache, n = {}, 0
    local function bounds(s, size, bold)
        if not Measurer then
            local ok, obj = pcall(Drawing.new, "Text")
            if ok and obj then
                Measurer = obj
                pcall(function() Measurer.Visible = false; Measurer.Outline = false end)
            end
        end
        if Measurer then
            local ok = pcall(function()
                Measurer.Size = size
                Measurer.Font = bold and FONT_B or FONT
                Measurer.Text = s
            end)
            if ok then
                local okB, w = pcall(function() return Measurer.TextBounds.X end)
                if okB and type(w) == "number" and w > 0 then return w end
            end
        end
        return #s * size * (bold and 0.63 or 0.56) + 2
    end
    function measure(s, size, bold)
        s = tostring(s)
        size = size or 12
        local k = size .. (bold and "b" or "-") .. "\1" .. s
        local hit = cache[k]
        if hit then return hit end
        local w = math.max(1, bounds(s, size, bold))
        if n > 4000 then cache, n = {}, 0 end
        cache[k], n = w, n + 1
        return w
    end
end

local function fit(s, room, size, bold)
    s = tostring(s)
    if room <= 10 then return "" end
    if measure(s, size, bold) <= room then return s end
    local lo, hi = 0, #s
    while lo < hi do
        local mid = math.floor((lo + hi + 1) / 2)
        if measure(s:sub(1, mid) .. "..", size, bold) <= room then lo = mid else hi = mid - 1 end
    end
    return s:sub(1, math.max(1, lo)) .. ".."
end

-- ---------------------------------------------------------------------------
-- input
-- ---------------------------------------------------------------------------

local M = {x = -1, y = -1, down = false, press = false, release = false,
           px = 0, py = 0, dragged = false, took = false, wheel = 0}
local mouse, mouseAt = nil, 0
local keys, focus, backspaceAt = {}, nil, 0

do
    pcall(function()
        M.conn = game:GetService("UserInputService").InputChanged:Connect(function(input)
            if tostring(input.UserInputType):match("MouseWheel$") then
                local z = tonumber(input.Position.Z)
                if z then M.wheel = math.max(-20, math.min(20, M.wheel + z)) end
            end
        end)
    end)
end

local function keyHit(vk)
    local ok, down = pcall(iskeypressed, vk)
    down = ok and down == true
    local was = keys[vk]
    keys[vk] = down
    return down and not was, down
end

local function readInput()
    if not mouse or tick() - mouseAt > 2 then
        mouseAt = tick()
        pcall(function() mouse = game:GetService("Players").LocalPlayer:GetMouse() end)
    end
    local ok = pcall(function()
        M.x = mouse.X
        M.y = mouse.Y + Cfg.mouseOffset
    end)
    if not ok then M.x, M.y = -1, -1 end
    local active = true
    if type(isrbxactive) == "function" then
        local okA, v = pcall(isrbxactive)
        active = okA and v ~= false
    end
    local down = false
    if active and type(ismouse1pressed) == "function" then
        local okD, v = pcall(ismouse1pressed)
        down = okD and v == true
    end
    M.press = down and not M.down
    M.release = M.down and not down
    M.down = down
    if M.press then M.px, M.py, M.dragged = M.x, M.y, false end
    if M.down and (math.abs(M.x - M.px) > 5 or math.abs(M.y - M.py) > 5) then M.dragged = true end
    M.took = false
end

local function over(x, y, w, h)
    return M.x >= x and M.x < x + w and M.y >= y and M.y < y + h
end

local function clicked(x, y, w, h)
    if M.took or not M.release or M.dragged then return false end
    if over(x, y, w, h) and M.px >= x and M.px < x + w and M.py >= y and M.py < y + h then
        M.took = true
        return true
    end
    return false
end

local TYPED = {}
for i = 0, 25 do TYPED[0x41 + i] = {string.char(97 + i), string.char(65 + i)} end
for i = 0, 9  do TYPED[0x30 + i] = {tostring(i), (")!@#$%^&*("):sub(i + 1, i + 1)} end
TYPED[0x20] = {" ", " "}
TYPED[0xBE] = {".", ">"}
TYPED[0xBD] = {"-", "_"}

local function typeInto(id)
    local v = S.inputs[id] or ""
    local shift = select(2, keyHit(0x10))
    for vk, chars in pairs(TYPED) do
        if keyHit(vk) then v = v .. chars[shift and 2 or 1] end
    end
    local hit, held = keyHit(0x08)
    if hit then
        v, backspaceAt = v:sub(1, -2), tick() + 0.45
    elseif held and tick() > backspaceAt then
        v, backspaceAt = v:sub(1, -2), tick() + 0.04
    end
    if keyHit(0x0D) or keyHit(0x1B) then focus = nil end
    S.inputs[id] = v
end

-- ---------------------------------------------------------------------------
-- widgets
-- ---------------------------------------------------------------------------

local function card(x, y, w, h, radius, fill, borderColor)
    if w <= 0 or h <= 0 then return end
    rect(x, y, w, h, fill or T.surf, 2, radius or 8)
    if borderColor then stroke(x, y, w, h, borderColor, 3, radius or 8) end
end

local function textbox(id, x, y, w, h, hint)
    local on = focus == id
    local hv = hover("tb:" .. id, over(x, y, w, h))
    card(x, y, w, h, 6, mix(T.surf2, T.surf3, hv), on and T.accent or mix(T.line, T.lineHot, hv))
    local v = S.inputs[id] or ""
    local shown = (v == "" and not on) and (hint or "") or (v .. (on and "|" or ""))
    text(fit(shown, w - 20, 12), x + 10, y + math.floor((h - 12) / 2),
        (v == "" and not on) and T.faint or T.text, 12, 5)
    if clicked(x, y, w, h) then focus = id end
    return v
end

local function button(id, x, y, w, h, label, primary, disabled)
    label = tostring(label or "")
    local on = (not disabled) and over(x, y, w, h)
    local hv = hover("btn:" .. id, on)
    local fill
    if primary then
        fill = mix(T.accent, T.accentHot, hv)
    else
        fill = mix(T.surf2, T.surf3, hv)
    end
    if disabled then fill = T.surf end
    card(x, y, w, h, 6, fill, primary and nil or mix(T.line, T.lineHot, hv))
    local col = disabled and T.faint or (primary and T.onAccent or mix(T.dim, T.text, hv))
    text(fit(label, w - 14, 12), x + w / 2, y + math.floor((h - 12) / 2), col, 12, 6, primary, true)
    return (not disabled) and clicked(x, y, w, h)
end

local function seg(id, x, y, w, h, labels, at, size)
    if not labels or #labels == 0 then return nil end
    size = size or 12
    rect(x, y, w, h, T.surf, 3, 7)
    local each, pick = w / #labels, nil
    local selX = x + (at - 1) * each
    rect(selX + 2, y + 2, each - 4, h - 4, T.surf3, 4, 6)
    for i, l in ipairs(labels) do
        local bx = x + (i - 1) * each
        local on = over(bx, y, each, h)
        local hv = hover("seg:" .. id .. ":" .. i, on and i ~= at)
        local s = size
        while s > 9 and measure(tostring(l), s, i == at) > each - 12 do s = s - 1 end
        text(tostring(l), bx + each / 2, y + math.floor((h - s) / 2),
            i == at and T.text or mix(T.faint, T.dim, hv), s, 6, i == at, true)
        if clicked(bx, y, each, h) then pick = i end
    end
    return pick
end

local function scroller(id, x, y, w, h, total, visible)
    local maxFirst = math.max(0, total - visible)
    local s = S.scroll[id] or {first = 0}
    S.scroll[id] = s
    if M.wheel ~= 0 and over(x, y, w + 14, h) then
        s.first = math.floor(s.first - M.wheel * 3)
        M.wheel = 0
    end
    if over(x, y, w, h) then
        if keyHit(0x22) then s.first = s.first + math.max(1, visible) end
        if keyHit(0x21) then s.first = s.first - math.max(1, visible) end
    end
    if M.press and over(x, y, w, h) then s.grab, s.at = M.y, s.first end
    if not M.down then s.grab = nil end
    if s.grab and M.dragged then
        local rowH = h / math.max(1, visible)
        s.first = s.at - math.floor((M.y - s.grab) / rowH + 0.5)
    end
    s.first = math.max(0, math.min(maxFirst, s.first))
    if maxFirst > 0 then
        local bx = x + w + 6
        local bh = math.max(20, h * visible / total)
        local by = y + (h - bh) * s.first / maxFirst
        rect(bx, y, 4, h, T.surf, 3, 2)
        rect(bx, by, 4, bh, over(bx - 4, y, 12, h) and T.dim or T.faint, 4, 2)
    end
    return s.first
end

local function resetScroll(id) S.scroll[id] = {first = 0} end

-- ---------------------------------------------------------------------------
-- picks
-- ---------------------------------------------------------------------------

local function pickSkin(weapon, skin)
    if skin == nil then
        guarded(function() setMapping("skins", weapon, nil) end, weapon)
    else
        guarded(function() setMapping("skins", weapon, skin) end, skin)
    end
end

local function pickCos(kind, owned, target)
    if owned == nil then return end
    if target == nil then
        guarded(function() setMapping(kind, owned, nil) end, owned)
    else
        guarded(function() setMapping(kind, owned, target) end, target)
    end
end

local function swapCount(weapon)
    local n = 0
    for _ in pairs(S.swaps[weapon] or {}) do n = n + 1 end
    return n
end

-- ---------------------------------------------------------------------------
-- tiles
-- ---------------------------------------------------------------------------

local function tileGrid(id, x, y, w, h, items, isSel, cols)
    cols = cols or math.max(2, math.floor((w + GAP) / (TILE_W + GAP)))
    local visRows = math.max(1, math.floor((h + GAP) / (TILE_H + GAP)))
    local rows = math.max(1, math.ceil(#items / cols))
    local first = scroller(id, x, y, w, h, rows, visRows)
    local gap = cols > 1 and (w - cols * TILE_W) / (cols - 1) or 0
    local picked
    for r = first, math.min(rows - 1, first + visRows - 1) do
        for c = 0, cols - 1 do
            local it = items[r * cols + c + 1]
            local ty = y + (r - first) * (TILE_H + GAP)
            if it and ty + TILE_H <= y + h + 1 then
                local tx = x + c * (TILE_W + gap)
                local sel = isSel(it)
                local on = over(tx, ty, TILE_W, TILE_H)
                local hv = hover("tile:" .. id .. ":" .. tostring(it.name), on)
                local fill = sel and mix(T.surf3, T.accentDim, 0.55) or mix(T.surf2, T.surf3, hv)
                card(tx, ty, TILE_W, TILE_H, 8, fill)
                if sel then stroke(tx, ty, TILE_W, TILE_H, T.accent, 6, 8) end

                local ix, iy, iw, ih = tx + 8, ty + 8, TILE_W - 16, TILE_H - 42
                rect(ix, iy, iw, ih, T.surf, 4, 6)
                if it.src and imgDraw(it.src, ix, iy, iw, ih, 4, "tile:" .. id .. ":" .. tostring(it.name)) then
                    -- picture is up
                elseif it.none then
                    line(ix + iw / 2 - 9, iy + ih / 2, ix + iw / 2 + 9, iy + ih / 2, T.faint, 6, 2)
                else
                    text("...", ix + iw / 2, iy + ih / 2 - 6, T.faint, 12, 6, false, true)
                end

                text(fit(it.name, TILE_W - 16, 12, sel), tx + TILE_W / 2, ty + TILE_H - 28,
                    sel and T.text or T.dim, 12, 6, sel, true)
                if it.sub then
                    text(fit(it.sub, TILE_W - 16, 10), tx + TILE_W / 2, ty + TILE_H - 14, T.faint, 10, 6, false, true)
                end
                if clicked(tx, ty, TILE_W, TILE_H) then picked = it end
            end
        end
    end
    if #items == 0 then
        text("Nothing here yet", x + 4, y + 8, T.faint, 12, 5)
    end
    return picked
end

-- ---------------------------------------------------------------------------
-- pages
-- ---------------------------------------------------------------------------

local TABS = {"Skins", "Cosmetics", "Extras", "Library", "Settings"}

local function drawSkins(x, y, w, h)
    local leftW = math.min(300, math.floor(w * 0.36))
    local rightX = x + leftW + GAP
    local rightW = w - leftW - GAP

    card(x, y, leftW, h, 10, T.surf)

    local tabs, at = {"All"}, 1
    for _, slot in ipairs(SLOT_ORDER) do
        for _, wp in ipairs(Cat.weapons) do
            if (SLOT_MAP[wp] or "Other") == slot then
                tabs[#tabs + 1] = slot
                break
            end
        end
    end
    local labels = {}
    for i, t in ipairs(tabs) do
        labels[i] = SLOT_LABELS[t] or t
        if t == S.slotTab then at = i end
    end
    local pick = seg("slot", x + 10, y + 10, leftW - 20, 26, labels, at, 11)
    if pick and tabs[pick] ~= tabs[at] then
        S.slotTab = tabs[pick]
        resetScroll("weapons")
    end

    textbox("weaponSearch", x + 10, y + 44, leftW - 20, 28, "Search weapons...")
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or "Other") == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            local n = swapCount(wp)
            list[#list + 1] = {
                name = wp,
                sub = cur or (n > 0 and (n .. (n == 1 and " swap" or " swaps")) or nil),
                src = (cur and Cat.info[wp] and Cat.info[wp][cur] and Cat.info[wp][cur].src) or nil,
            }
        end
    end

    local ROW = 42
    local listX, listY = x + 8, y + 80
    local listW, listH = leftW - 16, h - 92
    local vis = math.max(1, math.floor(listH / ROW))
    local first = scroller("weapons", listX, listY, listW - 6, listH, #list, vis)
    for i = first + 1, math.min(#list, first + vis) do
        local it = list[i]
        local ry = listY + (i - first - 1) * ROW
        if ry + ROW - 6 <= listY + listH then
            local sel = S.weapon == it.name
            local on = over(listX, ry, listW - 6, ROW - 6)
            local hv = hover("wrow:" .. it.name, on and not sel)
            rect(listX, ry, listW - 6, ROW - 6, sel and T.surf3 or mix(T.surf, T.surf2, hv), 3, 7)
            if sel then rect(listX, ry + 8, 2, ROW - 22, T.accent, 5, 1) end
            local bx, by, bs = listX + 8, ry + 6, ROW - 18
            rect(bx, by, bs, bs, T.surf, 4, 5)
            if not (it.src and imgDraw(it.src, bx, by, bs, bs, 4, "wrow:" .. it.name)) then
                text(string.sub(it.name, 1, 1), bx + bs / 2, by + bs / 2 - 6, T.faint, 11, 6, true, true)
            end
            text(fit(it.name, listW - bs - 30, 12, sel), bx + bs + 10, ry + (it.sub and 6 or 9),
                sel and T.text or T.dim, 12, 5, sel)
            if it.sub then
                text(fit(it.sub, listW - bs - 30, 10), bx + bs + 10, ry + 20, sel and T.accent or T.faint, 10, 5)
            end
            if clicked(listX, ry, listW - 6, ROW - 6) then
                S.weapon = it.name
                resetScroll("skins")
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and "No weapon matches" or "Loading...", listX + 6, listY + 10, T.faint, 12, 5)
    end

    card(rightX, y, rightW, h, 10, T.surf)
    if not S.weapon then
        text("Pick a weapon on the left", rightX + 16, y + 18, T.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 170, 15, true), rightX + 16, y + 14, T.text, 15, 6, true)
    textbox("skinSearch", rightX + 16, y + 40, rightW - 32, 28, "Search skins...")
    local mp = seg("mode", rightX + 16, y + 76, 180, 26, {"Switch", "Swap"}, S.mode == "Switch" and 1 or 2, 11)
    if mp then
        S.mode = mp == 1 and "Switch" or "Swap"
        resetScroll("skins")
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = "(default)", sub = "game's own", none = true}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            local info = Cat.info[S.weapon] and Cat.info[S.weapon][n]
            items[#items + 1] = {name = n, src = info and info.src, sub = info and info.rarity}
        end
    end

    if S.mode == "Switch" then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid("skins", rightX + 16, y + 112, rightW - 32, h - 164, items, function(it)
            if it.none then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.none and nil or hit.name)
            setStatus(true, "%s / %s", S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        if owned then
            text("own " .. fit(owned, 160, 11) .. "  shows  " .. fit(target or "nothing", 160, 11),
                rightX + 208, y + 82, T.dim, 11, 5)
            if button("swapclear", rightX + rightW - 90, y + 76, 74, 26, "clear") then
                guarded(function() setSwap(S.weapon, owned, nil) end, owned)
                setStatus(true, "Swap cleared")
            end
        else
            text("pick the skin you own first", rightX + 208, y + 82, T.faint, 11, 5)
        end
        local hit = tileGrid("skins", rightX + 16, y + 112, rightW - 32, h - 164, items, function(it)
            if owned then
                if it.none then return target == nil end
                return it.name == target
            end
            return false
        end)
        if hit then
            if not owned then
                if not hit.none then
                    S.swapOwned[S.weapon] = hit.name
                    setStatus(true, "You own %s - now pick the look", hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.none and nil or hit.name) end, hit.name)
                setStatus(true, "%s -> %s", owned, hit.name)
            end
        end
    end

    local total = #names
    rect(rightX + 16, y + h - 30, 6, 6, T.accentDim, 6, 3)
    text(total .. " skins", rightX + 28, y + h - 32, T.faint, 11, 5)
end

local function drawCosmetics(x, y, w, h)
    local KINDS = {{"wraps","Wraps"},{"finishers","Finishers"},{"charms","Charms"}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg("coskind", x, y, math.min(280, w), 28, {"Wraps","Finishers","Charms"}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll("cosOwned")
        resetScroll("cosGrid")
    end
    local kind = S.cosKind
    local values = S.values[kind] or {}
    local bodyY, bodyH = y + 38, h - 38
    local lw = math.min(250, math.floor(w * 0.32))

    card(x, bodyY, lw, bodyH, 10, T.surf)
    text("YOU OWN", x + 14, bodyY + 12, T.faint, 10, 5, true)
    textbox("cosOwned", x + 12, bodyY + 28, lw - 24, 28, "Search...")
    local q = (S.inputs.cosOwned or ""):lower()
    local seen = {}
    for name in pairs(values) do seen[name] = true end
    for name in pairs(S.queue[kind] or {}) do seen[name] = true end
    local names = {}
    for name in pairs(seen) do
        if q == "" or name:lower():find(q, 1, true) then names[#names + 1] = name end
    end
    table.sort(names)
    local listX, listY = x + 8, bodyY + 64
    local listW, listH = lw - 16, bodyH - 76
    local ROW = 32
    local vis = math.max(1, math.floor(listH / ROW))
    local first = scroller("cosOwned", listX, listY, listW - 6, listH, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = listY + (i - first - 1) * ROW
        if ry + ROW - 6 <= listY + listH then
            local sel = S.cosOwned[kind] == n
            local on = over(listX, ry, listW - 6, ROW - 6)
            local hv = hover("cosrow:" .. n, on and not sel)
            rect(listX, ry, listW - 6, ROW - 6, sel and T.surf3 or mix(T.surf, T.surf2, hv), 3, 6)
            if sel then rect(listX, ry + 6, 2, ROW - 18, T.accent, 5, 1) end
            text(fit(n, listW - 26, 12, sel), listX + 12, ry + 7, sel and T.text or T.dim, 12, 5, sel)
            if clicked(listX, ry, listW - 6, ROW - 6) then
                S.cosOwned[kind] = n
                resetScroll("cosGrid")
            end
        end
    end
    if #names == 0 then
        text("Nothing set yet", listX + 6, listY + 8, T.faint, 11, 5)
    end

    local rx = x + lw + GAP
    local rw = w - lw - GAP
    card(rx, bodyY, rw, bodyH, 10, T.surf)
    local owned = S.cosOwned[kind]
    if not owned then
        text("Pick something you own on the left", rx + 16, bodyY + 16, T.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 32, 15, true), rx + 16, bodyY + 12, T.text, 15, 6, true)
    text("looks like " .. tostring(values[owned] or "nothing yet"), rx + 16, bodyY + 34, T.dim, 11, 5)
    textbox("cosTarget", rx + 16, bodyY + 54, rw - 32, 28, "Search looks...")
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = "(none)", none = true}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid("cosGrid", rx + 16, bodyY + 90, rw - 32, bodyH - 102, items, function(it)
        if it.none then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.none and nil or hit.name)
        setStatus(true, "%s / %s", kind, hit.name)
    end
end

local EXTRAS = {
    {section = "skybox", key = "Preset", label = "Sky", kind = "choice",
     values = {false,"blue","space","graveyard","sudden death","station","westown","black","gray",
               "galaxy","aurora","night","northern lights","sunny sky","minecraft"}},
    {section = "lighting", key = "Preset", label = "Lighting", kind = "choice",
     values = {false,"dark","match"}, labels = {"game","dark","match sky"}},
    {section = "nohands", key = "All", label = "Hands", kind = "choice",
     values = {false,"true"}, labels = {"shown","hidden"}},
    {section = "tracers", key = "Color", label = "Tracer colour", kind = "hex"},
    {section = "healthbar", key = "Style", label = "Health bar", kind = "choice",
     values = {false,"Color","Rainbow","Gradient","Health","Sky"},
     labels = {"game","colour","rainbow","gradient","by health","match sky"}},
    {section = "buttons", key = "Green", label = "Green buttons", kind = "hex"},
    {section = "buttons", key = "Blue", label = "Blue buttons", kind = "hex"},
    {section = "sounds", key = "Hit", label = "Body hit sound", kind = "text"},
    {section = "sounds", key = "Critical", label = "Headshot sound", kind = "text"},
    {section = "sounds", key = "Kill", label = "Kill sound", kind = "text"},
    {section = "scope", key = "Clear", label = "Scope shading", kind = "choice",
     values = {false,"on"}, labels = {"game's","removed"}},
}

local function drawExtras(x, y, w, h)
    card(x, y, w, h, 10, T.surf)
    text("Extras", x + 16, y + 12, T.text, 15, 6, true)
    text("Each row writes one line into its own section of the config",
        x + 16, y + 34, T.faint, 11, 5)
    local rowH = 46
    local listX, listY = x + 8, y + 58
    local listW, listH = w - 16, h - 68
    local vis = math.max(1, math.floor(listH / rowH))
    local first = scroller("extras", listX, listY, listW - 8, listH, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = listY + (i - first - 1) * rowH
        if ry + rowH - 6 <= listY + listH then
            local hv = hover("extra:" .. i, over(listX, ry, listW - 8, rowH - 6))
            rect(listX, ry, listW - 8, rowH - 6, mix(T.surf, T.surf2, hv * 0.6), 3, 7)
            text(e.label, listX + 12, ry + 8, T.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            text(cur and ("= " .. cur) or "not set", listX + 12, ry + 24, T.faint, 10, 5)

            if e.kind == "choice" then
                local labels, at = {}, 1
                for k, v in ipairs(e.values) do
                    labels[k] = (e.labels and e.labels[k]) or tostring(v)
                    if (cur or false) == v then at = k end
                end
                local bw = math.min(#labels * 82, w * 0.5)
                local p2 = seg("ex" .. i, x + w - 16 - bw, ry + 8, bw, 28, labels, at, 11)
                if p2 then
                    local v = e.values[p2]
                    guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, tostring(v))
                end
            elseif e.kind == "hex" then
                textbox("hex_" .. i, x + w - 296, ry + 8, 150, 28, "rrggbb")
                if button("hexb" .. i, x + w - 138, ry + 8, 112, 28, "Set") then
                    local v = trim(S.inputs["hex_" .. i] or ""):gsub("^#", ""):lower()
                    if v:match("^%x%x%x%x%x%x$") then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, "%s set", e.label)
                    else
                        setStatus(false, "Colours are six hex digits")
                    end
                end
            else
                textbox("txt_" .. i, x + w - 296, ry + 8, 150, 28, "asset id")
                if button("txtb" .. i, x + w - 138, ry + 8, 112, 28, "Set") then
                    local v = trim(S.inputs["txt_" .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, "%s set", e.label)
                    else
                        setStatus(false, "That needs an asset id")
                    end
                end
            end
        end
    end
end

local function drawLibrary(x, y, w, h)
    card(x, y, w, h, 10, T.surf)
    text("Library", x + 16, y + 12, T.text, 15, 6, true)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format("%d added, %d removed since the last save", #view.added, #view.removed),
        x + 16, y + 34, T.faint, 11, 5)

    local cy = y + 58
    local bw = math.floor((w - 32 - 24) / 4)
    local bx = x + 16
    if button("cp", bx, cy, bw, 30, "Copy config") then
        local ok = type(setclipboard) == "function" and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and "Config copied" or "Clipboard unavailable")
    end
    if button("cc", bx + bw + 8, cy, bw, 30, "Copy code") then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, "base64 is not available here")
        else
            local ok = type(setclipboard) == "function" and pcall(setclipboard, code)
            setStatus(ok, ok and "Share code copied" or "Clipboard unavailable")
        end
    end
    if button("imp", bx + (bw + 8) * 2, cy, bw, 30, "Import") then
        local ok, body = pcall(readfile, "rivals_import.txt")
        local t = ok and H.decode(body) or nil
        if not t then
            setStatus(false, "Put a config or an RSC1 code in rivals_import.txt")
        elseif S.dirty then
            setStatus(false, "Save or discard your changes first")
        else
            history_push(S.base or "")
            if pcall(writefile, FILE, t) then
                loadConfig()
                setStatus(true, "Imported - the old config is in the history")
            else
                setStatus(false, "Import write failed")
            end
        end
    end
    if button("sn", bx + (bw + 8) * 3, cy, bw, 30, "Save now") then
        if saveConfig() then setStatus(true, "Saved - press Apply") end
    end

    cy = cy + 48
    text("Loadouts", x + 16, cy, T.text, 12, 6, true)
    cy = cy + 22
    local lw = math.floor((w - 32 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + 16 + (n - 1) * (lw + 8)
        local slot = list[n]
        card(sx, cy, lw, 60, 8, T.surf2, T.line)
        text(fit(slot and slot.name or ("Empty " .. n), lw - 14, 11, slot and true or false),
            sx + 8, cy + 8, slot and T.text or T.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 20) / 2)
        if button("ls" .. n, sx + 8, cy + 28, half, 24, "Save") then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and ("Saved as " .. name) or "Loadout save failed")
        end
        if button("lu" .. n, sx + 12 + half, cy + 28, half, 24, "Use", false, not slot) then
            if S.dirty then
                setStatus(false, "Save or discard your changes first")
            else
                history_push(S.base or "")
                pcall(writefile, FILE, slot.text)
                loadConfig()
                setStatus(true, "Switched to %s - press Apply", slot.name)
            end
        end
    end

    cy = cy + 76
    text("History", x + 16, cy, T.text, 12, 6, true)
    cy = cy + 22
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 30 > y + h - 8 or shown >= 5 then break end
        rect(x + 16, cy, w - 32, 28, T.surf2, 3, 6)
        text(e.stamp, x + 26, cy + 8, T.dim, 11, 5)
        text((e.changes or 0) .. " lines differ", x + 190, cy + 8, T.faint, 11, 5)
        if button("hb" .. shown, x + w - 132, cy + 3, 108, 22, "Put back") then
            if S.dirty then
                setStatus(false, "Save or discard your changes first")
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, "Restored - press Apply")
            end
        end
        cy = cy + 32
        shown = shown + 1
    end
    if #view.list == 0 then
        text("Nothing yet - it fills as you save", x + 26, cy + 8, T.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function drawSettings(x, y, w, h)
    card(x, y, w, h, 10, T.surf)
    text("Settings", x + 16, y + 12, T.text, 15, 6, true)
    local leftX = x + 16
    local rightEdge = x + w - 16
    local cy = y + 44
    local function row(label, hint)
        text(label, leftX, cy + 6, T.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 210, 10), leftX, cy + 22, T.faint, 10, 5)
    end
    local function advance() cy = cy + 44 end

    row("Show / hide key", BIND == "toggle" and "press the key now, Esc cancels" or "click, then press a key")
    if button("k1", rightEdge - 180, cy, 180, 28, BIND == "toggle" and "Press a key..." or keyName(Cfg.toggle), BIND == "toggle") then
        BIND, BIND_HELD = "toggle", {}
    end
    advance()

    row("Panic key", "runs the engine on an empty config - puts the game's look back")
    if button("k2", rightEdge - 180, cy, Cfg.panic and 96 or 180, 28,
        BIND == "panic" and "Press a key..." or (Cfg.panic and keyName(Cfg.panic) or "Not set"), BIND == "panic") then
        BIND, BIND_HELD = "panic", {}
    end
    if Cfg.panic and button("k2c", rightEdge - 78, cy, 78, 28, "Clear") then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row("Auto-apply on join", "runs once per server when the weapon folder is ready")
    local a = seg("s1", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.autoapply and 2 or 1, 11)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row("Safe mode", "skins, wraps, finishers and charms only")
    local s2 = seg("s2", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.safe and 2 or 1, 11)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row("Strict engine", "local engine file only, never downloads")
    local s3 = seg("s3", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.strictEngine and 2 or 1, 11)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row("Skin pictures", "off saves bandwidth and a little memory")
    local s4 = seg("s4", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.images and 2 or 1, 11)
    if s4 then Cfg.images = s4 == 2; saveSettings() end
    advance()

    row("Notifications", "the engine's popups")
    local s5 = seg("s5", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.notify and 2 or 1, 11)
    if s5 then Cfg.notify = s5 == 2; saveSettings() end
    advance()

    row("Accent", "buttons, highlights and the selected row")
    for i, hex in ipairs(ACCENTS) do
        local sx = rightEdge - 12 - (#ACCENTS - i) * 26 - 8
        local on = over(sx - 4, cy + 2, 26, 26)
        rect(sx, cy + 6, 18, 18, hexColor(hex), 5, 9)
        if hex == Cfg.accent then stroke(sx - 2, cy + 4, 22, 22, T.text, 4, 10, 2) end
        if on then stroke(sx - 3, cy + 3, 24, 24, T.lineHot, 4, 10) end
        if clicked(sx - 4, cy + 2, 26, 26) then
            Cfg.accent = hex
            applyAccent(hex)
            saveSettings()
        end
    end
    advance()

    row("Lists", "download the weapon and skin list again")
    if button("rl", rightEdge - 180, cy, 180, 28, "Reload lists") then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row("Crash trail", crashed and ("last run stopped at: " .. crashed) or "the last run finished")
    if button("ct", rightEdge - 180, cy, 180, 28, "Clear trail") then
        pcall(writefile, CRUMB, "")
        setStatus(true, "Crash trail cleared")
    end
    advance()

    row("Close", "unloads the script completely - " .. keyName(Cfg.toggle) .. " will not bring it back")
    if button("un", rightEdge - 180, cy, 180, 28, "Unload") then S.closeRequested = true end
end

-- ---------------------------------------------------------------------------
-- window
-- ---------------------------------------------------------------------------

local WIN = {w = 820, h = 600}
local PAGES = {
    Skins = drawSkins, Cosmetics = drawCosmetics, Extras = drawExtras,
    Library = drawLibrary, Settings = drawSettings,
}

local function viewport()
    local ok, v = pcall(function() return workspace.CurrentCamera.ViewportSize end)
    if ok and v and v.X and v.Y then return v end
    return Vector2.new(1280, 720)
end

do
    local v = viewport()
    WIN.x = math.floor(math.max(10, (v.X - WIN.w) / 2))
    WIN.y = math.floor(math.max(20, (v.Y - WIN.h) / 2))
end

local OPEN, PAGE_ERR = true, nil
local SHOWN = 0

local function captureBind()
    for vk in pairs(KEY_NAMES) do
        local ok, down = pcall(iskeypressed, vk)
        down = ok and down == true
        if down and not BIND_HELD[vk] then
            local which = BIND
            BIND = nil
            if vk ~= 0x1B then
                if which == "panic" then Cfg.panic = vk else Cfg.toggle = vk end
                saveSettings()
                setStatus(true, "%s bound to %s",
                    which == "panic" and "Panic key" or "Show/hide key", keyName(vk))
            end
            keys[vk] = true
            return
        end
        if not down then BIND_HELD[vk] = nil end
    end
end

local function drawCloseButton(x, y)
    local w, h = 30, 26
    local on = over(x, y, w, h)
    local hv = hover("close", on, 22)
    rect(x, y, w, h, mix(T.surf2, T.bad, hv * 0.85), 3, 6)
    local c = mix(T.dim, Color3.fromRGB(255, 255, 255), hv)
    line(x + 10, y + 8, x + 20, y + 18, c, 7, 2)
    line(x + 20, y + 8, x + 10, y + 18, c, 7, 2)
    if clicked(x, y, w, h) then S.closeRequested = true end
end

local function drawWindow(alpha, slide)
    local v = viewport()
    WIN.w = math.floor(math.max(680, math.min(WIN.w, v.X - 24)))
    WIN.h = math.floor(math.max(460, math.min(WIN.h, v.Y - 48)))
    local x, y, w, h = WIN.x, WIN.y + math.floor(slide or 0), WIN.w, WIN.h

    if M.press and over(x + w - 20, y + h - 20, 20, 20) then
        WIN.resize = {M.x - w, M.y - h}
    end
    if WIN.resize then
        if M.down then
            WIN.w = math.floor(math.max(680, math.min(v.X - 24, M.x - WIN.resize[1])))
            WIN.h = math.floor(math.max(460, math.min(v.Y - 48, M.y - WIN.resize[2])))
            M.dragged = true
        else
            WIN.resize = nil
        end
    end

    if M.press and not WIN.resize and over(x, y, w - 70, 44) then
        WIN.drag = {M.x - x, M.y - y}
    end
    if not M.down then WIN.drag = nil end
    if WIN.drag then
        WIN.x = math.floor(math.max(0, math.min(v.X - 80, M.x - WIN.drag[1])))
        WIN.y = math.floor(math.max(0, math.min(v.Y - 44, M.y - WIN.drag[2])))
        x, y = WIN.x, WIN.y
        M.dragged = true
    end

    -- shadow, body, top accent hairline
    rect(x - 2, y - 2, w + 4, h + 4, mix(T.bg, Color3.new(0, 0, 0), 0.5), 0, 13)
    rect(x, y, w, h, T.bg, 1, 12)
    stroke(x, y, w, h, T.line, 2, 12)
    rect(x, y + 1, w, 2, mix(T.accent, T.bg, 0.55), 3, 1)

    -- title bar
    text("PRISM", x + 18, y + 12, T.text, 17, 6, true)
    local bw = measure("PRISM", 17, true)
    rect(x + 18 + bw + 9, y + 16, 5, 5, T.accent, 6, 3)
    text("RIVALS", x + 18 + bw + 21, y + 15, T.faint, 10, 6, true)
    text("v" .. VERSION, x + w - 118, y + 16, T.faint, 10, 6)
    drawCloseButton(x + w - 44, y + 9)

    -- tabs
    local tw = (w - 32) / #TABS
    local ty = y + 40
    for i, name in ipairs(TABS) do
        local tx = x + 16 + (i - 1) * tw
        local sel = S.tab == name
        local on = over(tx, ty, tw, 34)
        local hv = hover("tab:" .. name, on and not sel)
        text(name, tx + tw / 2, ty + 10, sel and T.text or mix(T.faint, T.dim, hv), 12, 6, sel, true)
        if sel then
            local uw = math.min(tw - 24, measure(name, 12, true) + 24)
            rect(tx + (tw - uw) / 2, ty + 28, uw, 2, T.accent, 6, 1)
        end
        if clicked(tx, ty, tw, 34) then
            S.tab, focus, PAGE_ERR = name, nil, nil
        end
    end
    line(x + 16, ty + 34, x + w - 16, ty + 34, T.line, 3, 1)

    -- body
    local bodyX, bodyY = x + 16, ty + 46
    local bodyW, bodyH = w - 32, h - (bodyY - y) - 56
    local page = PAGES[S.tab] or drawSkins
    local okP, err = pcall(page, bodyX, bodyY, bodyW, bodyH)
    if not okP then
        PAGE_ERR = tostring(err)
        text("Page error: " .. PAGE_ERR, bodyX + 8, bodyY + 8, T.bad, 11, 9)
    end

    -- footer
    local fy = y + h - 46
    line(x + 16, fy, x + w - 16, fy, T.line, 3, 1)

    local applyW, saveW = 128, 92
    local applyX = x + w - 16 - applyW
    local saveX = applyX - 8 - saveW
    local pillW = 46

    -- status pill: a dot plus the message, coloured by result
    local dotCol = S.ok and T.good or T.bad
    rect(x + 16, fy + 14, 7, 7, dotCol, 6, 4)
    text(fit(S.status, saveX - (x + 16) - 30, 11), x + 30, fy + 12, S.ok and T.dim or T.bad, 11, 5)
    text(keyName(Cfg.toggle), saveX - 62, fy + 12, T.faint, 10, 5)

    local canSave = S.dirty or #S.lines > 0
    if button("save", saveX, fy + 8, saveW, 30, "Save", false, not canSave) then
        if saveConfig() then setStatus(true, "Saved - press Apply") end
    end
    if button("apply", applyX, fy + 8, applyW, 30, Busy.on and "Working..." or "Apply", true, Busy.on) then
        task.spawn(function() applyConfig(false) end)
    end

    -- resize grip
    for i = 0, 2 do
        local g = T.faint
        line(x + w - 6 - i * 5, y + h - 4, x + w - 4, y + h - 6 - i * 5, g, 6, 1)
    end
end

-- ---------------------------------------------------------------------------
-- loop
-- ---------------------------------------------------------------------------

local ALIVE = true
local FADE = 1

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    if type(setrobloxinput) == "function" then pcall(setrobloxinput, true) end
    if _G.__PRISM_TOKEN == TOKEN then _G.__PRISM_TOKEN = nil end
    print("[PRISM] unloaded")
end

local function frame()
    local now = tick()
    FRAME_DT = math.min(0.06, now - (S.lastFrame or now))
    if FRAME_DT <= 0 then FRAME_DT = 0.016 end
    S.lastFrame = now

    readInput()

    if BIND then
        captureBind()
        if M.press then BIND = nil end
    elseif keyHit(Cfg.toggle) then
        OPEN = not OPEN
        focus = nil
    elseif Cfg.panic and keyHit(Cfg.panic) and not Busy.on then
        task.spawn(function() applyConfig(true) end)
    end

    if S.closeRequested then
        stop()
        return
    end

    local target = OPEN and 1 or 0
    SHOWN = SHOWN + (target - SHOWN) * math.min(1, FRAME_DT * 18)
    if math.abs(target - SHOWN) < 0.004 then SHOWN = target end

    if SHOWN <= 0.001 then
        beginFrame()
        endFrame()
        imgFlush()
        return
    end

    if M.press and focus then focus = nil end
    if focus then typeInto(focus) end

    local slide = (1 - SHOWN) * 26
    FADE = SHOWN

    beginFrame()
    drawWindow(SHOWN, slide)
    endFrame()
    imgFlush()

    M.wheel = 0

    local grab = over(WIN.x, WIN.y, WIN.w, WIN.h) or focus ~= nil
    if grab ~= WIN.grab then
        WIN.grab = grab
        if type(setrobloxinput) == "function" then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= "string" or cur:find("%S") == nil then return false end
    if Cfg.strictEngine and not localEngine() then return false end
    return true
end

local function autoLoop()
    local candidate, since
    while ALIVE and _G.__PRISM_TOKEN == TOKEN do
        if Cfg.autoapply and not Busy.on and not upstreamBusy() then
            local ctx = applyContext()
            local key = ctx and ctx.key
            if key ~= candidate then candidate, since = key, tick() end
            if key and tick() - (since or tick()) > 2 and _G.__PrismAuto ~= key then
                if autoReady() then
                    _G.__PrismAuto = key
                    local crashed = crashedStep()
                    if crashed and not Cfg.safe then
                        Cfg.safe = true
                        saveSettings()
                        setStatus(false, "Last run stopped at \"%s\" - this one is skins only", crashed:sub(1, 48))
                    end
                    task.spawn(function()
                        if not applyConfig(false) then _G.__PrismAuto = nil end
                    end)
                end
            end
        end
        task.wait(2)
    end
end

task.spawn(function()
    while ALIVE and _G.__PRISM_TOKEN == TOKEN do
        local id = gameId()
        if id and id ~= RIVALS_ID then
            print("[PRISM] Not RIVALS - window stays off")
            break
        end
        if S.unload then break end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, "UI: %s", msg:sub(1, 130))
                print("[PRISM] UI: " .. msg)
            end
        end
        task.wait()
    end
    if ALIVE then stop() end
end)

-- ---------------------------------------------------------------------------
-- boot
-- ---------------------------------------------------------------------------

pcall(loadSettings)
pcall(loadConfig)
applyAccent(Cfg.accent)

_G.__PRISM = {
    stop = stop,
    state = S,
    config = FILE,
    version = VERSION,
    apply = function() return applyConfig(false) end,
    panic = function() return applyConfig(true) end,
    crc = function(body) return hex8(crc32(body)) end,
    engineSource = engineSource,
    reload = loadConfig,
    catalog = loadCatalog,
    measure = measure,
}

setStatus(true, "Ready - %d config lines", #S.lines)
loadCatalog()
autoLoop()

print("[PRISM " .. VERSION .. "] ready - " .. keyName(Cfg.toggle) .. " toggles the window")
