-- RIVALS merged -- one window, one config, one pinned engine loader
-- merged-3
--
-- Takes from PRISM v5.17.3: verified writes (backup -> write -> readback ->
-- rollback), strict value validation, staged pick queue.
-- Takes from the drawn GUI: crash trail, crash-aware safe-mode auto-apply,
-- 10-deep history, 5 loadouts, RSC1 share codes, conflict guard.
-- Adds: engine loaded local-first with a CRC32 pin (trust on first use).
-- Leaves out on purpose: Device spoof, writeLuaString sound preview,
-- avatar 3D apply.

local VERSION   = "merged-3"
local FILE      = "rivals_config.lua"
local BACKUP    = "rivals_config.backup.lua"
local SETTINGS  = "rivals_merged_settings.txt"
local HISTORY   = "rivals_merged_history.txt"
local CRUMB     = "rivals_merged_crash.txt"
local PINFILE   = "rivals_merged_engine_pin.txt"
local LOADOUT   = "rivals_merged_loadout_"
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

local PAD   = 12
local TITLE = 57
local TILE_W, TILE_H = 104, 60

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
local SLOT_LABELS = {All = "All", Primary = "Prim", Secondary = "Seco", Melee = "Melee", Utility = "Util", Other = "Other"}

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

if type(_G.__RIVALS_MERGED) == "table" and type(_G.__RIVALS_MERGED.stop) == "function" then
    pcall(_G.__RIVALS_MERGED.stop)
end
local TOKEN = {}
_G.__RIVALS_MERGED_TOKEN = TOKEN

-- ---------------------------------------------------------------------------
-- 1. colour
-- ---------------------------------------------------------------------------

local function hexColor(hex, fallback)
    hex = tostring(hex or ""):gsub("^#", "")
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not (r and g and b) then return fallback or Color3.fromRGB(86, 140, 255) end
    return Color3.fromRGB(r, g, b)
end

local function mixColor(a, b, t)
    t = math.max(0, math.min(1, t))
    return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
end

local function lighten(c, t) return mixColor(c, Color3.new(1, 1, 1), t) end

-- ---------------------------------------------------------------------------
-- 2. config model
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
-- 3. history, loadouts, share codes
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
-- 4. settings
-- ---------------------------------------------------------------------------

local Cfg = {
    toggle = 0xA1, accent = "568cff", autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true,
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
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "toggle=%d\npanic=%d\naccent=%s\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nmouseoffset=%d\n",
        Cfg.toggle, Cfg.panic or 0, Cfg.accent,
        Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0, Cfg.mouseOffset))
end

-- ---------------------------------------------------------------------------
-- 5. crash trail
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
-- 6. engine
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
    if not got then return body, "remote, unpinned (bit32 unavailable)" end
    got = hex8(got)
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == "string" and trim(pin):match("^(%x%x%x%x%x%x%x%x)") or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, "remote, pinned " .. got
    end
    if pin ~= got then
        return nil, "engine CRC changed: pinned " .. pin .. ", got " .. got
    end
    return body, "remote, pin " .. got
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
-- 7. catalog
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
                    if type(d) == "table" then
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
        setStatus(true, "%d weapons, %d skins loaded", #weapons, n)
    end)
end

-- ---------------------------------------------------------------------------
-- 8. drawing
-- ---------------------------------------------------------------------------

local FONT   = (Drawing.Fonts and (Drawing.Fonts.System or Drawing.Fonts.UI)) or 0
local FONT_B = (Drawing.Fonts and (Drawing.Fonts.SystemBold or Drawing.Fonts.System)) or FONT

local COL = {
    bg = Color3.fromRGB(14, 15, 20), panel = Color3.fromRGB(21, 23, 30),
    card = Color3.fromRGB(28, 31, 39), hot = Color3.fromRGB(37, 41, 52),
    line = Color3.fromRGB(45, 49, 61), text = Color3.fromRGB(228, 231, 238),
    dim = Color3.fromRGB(140, 146, 162), faint = Color3.fromRGB(88, 94, 110),
    good = Color3.fromRGB(86, 214, 124), bad = Color3.fromRGB(240, 94, 94),
    accent = Color3.fromRGB(86, 140, 255), accentHot = Color3.fromRGB(120, 165, 255),
    accentDim = Color3.fromRGB(38, 52, 84), onAccent = Color3.fromRGB(255, 255, 255),
}

local function applyAccent(hex)
    local c = hexColor(hex, Color3.fromRGB(86, 140, 255))
    COL.accent    = c
    COL.accentHot = lighten(c, 0.14)
    COL.accentDim = mixColor(c, Color3.fromRGB(12, 14, 20), 0.62)
    local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
    COL.onAccent = lum > 0.62 and Color3.fromRGB(18, 20, 26) or Color3.fromRGB(255, 255, 255)
end
applyAccent("568cff")

local POOL, CACHE, USED = {sq = {}, tx = {}}, {sq = {}, tx = {}}, {sq = 0, tx = 0}
local KINDS = {sq = "Square", tx = "Text"}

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

local function rect(x, y, w, h, color, z, radius)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, "Position", x, y)
    place(o, c, "Size", w, h)
    put(o, c, "Color", color or COL.card)
    put(o, c, "Filled", true)
    put(o, c, "Corner", radius or 0)
    put(o, c, "ZIndex", z or 1)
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
    put(o, c, "Color", color or COL.text)
    put(o, c, "ZIndex", z or 5)
    put(o, c, "Center", center and true or false)
    place(o, c, "Position", math.floor(x), math.floor(y))
    put(o, c, "Visible", true)
end

local function beginFrame() USED.sq, USED.tx = 0, 0 end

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
-- 9. input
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
-- 10. widgets
-- ---------------------------------------------------------------------------

local function textbox(id, x, y, w, h, hint)
    local on = focus == id
    rect(x, y, w, h, on and COL.hot or COL.card, 3, 5)
    rect(x, y + h - 1, w, 1, on and COL.accent or COL.line, 4)
    local v = S.inputs[id] or ""
    local shown = (v == "" and not on) and (hint or "") or (v .. (on and "|" or ""))
    text(fit(shown, w - 14, 12), x + 7, y + math.floor((h - 12) / 2),
        (v == "" and not on) and COL.faint or COL.text, 12, 5)
    if clicked(x, y, w, h) then focus = id end
    return v
end

local function button(x, y, w, h, label, primary, disabled)
    label = tostring(label or "")
    local hot = (not disabled) and over(x, y, w, h)
    rect(x, y, w, h, primary and (hot and COL.accentHot or COL.accent)
        or (hot and COL.hot or COL.card), 3, 5)
    if not primary then rect(x, y + h - 1, w, 1, COL.line, 4) end
    text(fit(label, w - 12, 12), x + w / 2, y + math.floor((h - 12) / 2),
        disabled and COL.faint or (primary and COL.onAccent or COL.text), 12, 6, primary, true)
    return (not disabled) and clicked(x, y, w, h)
end

local function seg(x, y, w, h, labels, at)
    if not labels or #labels == 0 then return nil end
    rect(x, y, w, h, COL.panel, 3, 6)
    local each, pick = w / #labels, nil
    for i, l in ipairs(labels) do
        l = tostring(l)
        local bx = x + (i - 1) * each
        if i == at then
            rect(bx + 2, y + 2, each - 4, h - 4, COL.card, 4, 4)
            rect(bx + each * 0.3, y + h - 3, each * 0.4, 1, COL.accent, 5)
        end
        local size = 12
        local room = each - 10
        while size > 8 and measure(l, size, i == at) > room do size = size - 1 end
        text(l, bx + each / 2, y + math.floor((h - size) / 2),
            i == at and COL.text or COL.dim, size, 6, i == at, true)
        if clicked(bx, y, each, h) then pick = i end
    end
    return pick
end

local function scroller(id, x, y, w, h, total, visible)
    local maxFirst = math.max(0, total - visible)
    local s = S.scroll[id] or {first = 0}
    S.scroll[id] = s
    if M.wheel ~= 0 and over(x, y, w, h) then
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
        local bx = x + w + 2
        local bh = math.max(18, h * visible / total)
        local by = y + (h - bh) * s.first / maxFirst
        rect(bx, y, 5, h, COL.card, 3, 3)
        rect(bx, by, 5, bh, COL.dim, 4, 3)
    end
    return s.first
end

local function resetScroll(id) S.scroll[id] = {first = 0} end

-- ---------------------------------------------------------------------------
-- 11. picks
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

local function queueCount()
    local n = 0
    for _, set in pairs(S.queue) do for _ in pairs(set) do n = n + 1 end end
    return n
end

local function swapCount(weapon)
    local n = 0
    for _ in pairs(S.swaps[weapon] or {}) do n = n + 1 end
    return n
end

-- ---------------------------------------------------------------------------
-- 12. pages
-- ---------------------------------------------------------------------------

local TABS = {"Skins", "Cosmetics", "Extras", "Library", "Settings"}

local function tileGrid(id, x, y, w, h, items, isSel, cols)
    cols = cols or math.max(1, math.floor((w + 6) / (TILE_W + 6)))
    local visRows = math.max(1, math.floor((h + 6) / (TILE_H + 6)))
    local rows = math.max(1, math.ceil(#items / cols))
    local first = scroller(id, x, y, w - 8, h, rows, visRows)
    local inner = w - 8
    local gap = cols > 1 and (inner - cols * TILE_W) / (cols - 1) or 0
    local picked
    for r = first, math.min(rows - 1, first + visRows - 1) do
        for c = 0, cols - 1 do
            local it = items[r * cols + c + 1]
            local ty = y + (r - first) * (TILE_H + 6)
            if it and ty + TILE_H <= y + h then
                local tx = x + c * (TILE_W + gap)
                local sel = isSel(it)
                local hot = over(tx, ty, TILE_W, TILE_H)
                rect(tx, ty, TILE_W, TILE_H, hot and COL.hot or COL.card, 3, 6)
                if sel then
                    rect(tx, ty, TILE_W, 2, COL.accent, 6)
                    rect(tx, ty, 2, TILE_H, COL.accent, 6)
                end
                local name = fit(it.name, TILE_W - 14, 12, sel)
                local ny = it.sub and (ty + 16) or (ty + math.floor((TILE_H - 12) / 2))
                text(name, tx + TILE_W / 2, ny, sel and COL.text or COL.dim, 12, 5, sel, true)
                if it.sub then
                    text(fit(it.sub, TILE_W - 14, 10), tx + TILE_W / 2, ty + 32, COL.faint, 10, 5, false, true)
                end
                if clicked(tx, ty, TILE_W, TILE_H) then picked = it end
            end
        end
    end
    if #items == 0 then text("Nothing here yet.", x + 4, y + 6, COL.faint, 12, 5) end
    return picked
end

local function drawSkins(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)

    local leftW = math.min(300, math.floor(w * 0.38))
    local rightX = x + leftW + PAD
    local rightW = w - leftW - PAD * 2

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
    local pick = seg(x + PAD, y + PAD, leftW - PAD * 2, 26, labels, at)
    if pick and tabs[pick] ~= tabs[at] then
        S.slotTab = tabs[pick]
        resetScroll("weapons")
    end

    textbox("weaponSearch", x + PAD, y + 46, leftW - PAD * 2, 26, "Search weapons...")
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
            }
        end
    end

    local ROW = 34
    local listX, listY = x + PAD, y + 80
    local listW, listH = leftW - PAD * 2, h - 92
    local vis = math.max(1, math.floor(listH / ROW))
    local first = scroller("weapons", listX, listY, listW - 8, listH, #list, vis)
    for i = first + 1, math.min(#list, first + vis) do
        local it = list[i]
        local ry = listY + (i - first - 1) * ROW
        if ry + ROW - 4 <= listY + listH then
            local sel = S.weapon == it.name
            rect(listX, ry, listW - 8, ROW - 4, sel and COL.hot or COL.panel, 3, 5)
            if sel then rect(listX, ry + 5, 2, ROW - 14, COL.accent, 4) end
            local ty = it.sub and (ry + 4) or (ry + math.floor((ROW - 4 - 12) / 2))
            text(fit(it.name, listW - 26, 12, sel), listX + 10, ty, sel and COL.text or COL.dim, 12, 5, sel)
            if it.sub then
                text(fit(it.sub, listW - 26, 10), listX + 10, ry + 18, COL.faint, 10, 5)
            end
            if clicked(listX, ry, listW - 8, ROW - 4) then
                S.weapon = it.name
                resetScroll("skins")
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and "No weapon matches." or "Loading the list...",
            listX + 4, listY + 8, COL.faint, 12, 5)
    end

    rect(rightX, y, rightW, h, COL.card, 3, 8)
    if not S.weapon then
        text("Pick a weapon on the left.", rightX + 14, y + 16, COL.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 150, 14, true), rightX + 14, y + 12, COL.text, 14, 6, true)
    textbox("skinSearch", rightX + 14, y + 38, rightW - 28, 26, "Search skins...")
    local mp = seg(rightX + 14, y + 72, math.min(rightW - 28, 200), 26,
        {"Switch", "Swap"}, S.mode == "Switch" and 1 or 2)
    if mp then
        S.mode = mp == 1 and "Switch" or "Swap"
        resetScroll("skins")
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = "(default)", sub = "game's own"}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            items[#items + 1] = {name = n}
        end
    end

    if S.mode == "Switch" then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid("skins", rightX + 14, y + 108, rightW - 28, h - 160, items, function(it)
            if it.name == "(default)" then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.name == "(default)" and nil or hit.name)
            setStatus(true, "%s / %s", S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        local info = owned
            and ("you own " .. fit(owned, rightW - 200, 11) .. "  ->  " .. fit(target or "nothing", rightW - 200, 11))
            or "pick the skin you own first"
        text(info, rightX + 14, y + 106, COL.dim, 11, 5)
        if owned and button(rightX + rightW - 96, y + 102, 82, 20, "clear") then
            guarded(function() setSwap(S.weapon, owned, nil) end, owned)
            setStatus(true, "Swap cleared for %s", S.weapon)
        end
        local hit = tileGrid("skins", rightX + 14, y + 128, rightW - 28, h - 180, items, function(it)
            if owned then
                if it.name == "(default)" then return target == nil end
                return it.name == target
            end
            return false
        end)
        if hit then
            if not owned then
                if hit.name ~= "(default)" then
                    S.swapOwned[S.weapon] = hit.name
                    setStatus(true, "You own %s - now pick the look", hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.name == "(default)" and nil or hit.name) end, hit.name)
                setStatus(true, "%s -> %s", owned, hit.name)
            end
        end
    end
    text(#names .. " skins", rightX + 14, y + h - 20, COL.faint, 10, 5)
end

local function drawCosmetics(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    local KINDS = {{"wraps","Wraps"},{"finishers","Finishers"},{"charms","Charms"}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(x + PAD, y + PAD, math.min(260, w - PAD * 2), 26,
        {"Wraps","Finishers","Charms"}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll("cosOwned")
        resetScroll("cosGrid")
    end
    local kind = S.cosKind
    local lw = math.min(240, math.floor(w * 0.34))
    local values = S.values[kind] or {}

    rect(x + PAD, y + 48, lw, h - 60, COL.card, 3, 8)
    text("YOU OWN", x + PAD + 10, y + 56, COL.faint, 10, 5, true)
    textbox("cosOwned", x + PAD + 10, y + 72, lw - 20, 26, "Search...")
    local q = (S.inputs.cosOwned or ""):lower()
    local seen = {}
    for name in pairs(values) do seen[name] = true end
    for name in pairs(S.queue[kind] or {}) do seen[name] = true end
    local names = {}
    for name in pairs(seen) do
        if q == "" or name:lower():find(q, 1, true) then names[#names + 1] = name end
    end
    table.sort(names)
    local listX, listY = x + PAD + 10, y + 106
    local listW, listH = lw - 24, h - 142
    local vis = math.max(1, math.floor(listH / 26))
    local first = scroller("cosOwned", listX, listY, listW - 8, listH, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = listY + (i - first - 1) * 26
        if ry + 24 <= listY + listH then
            local sel = S.cosOwned[kind] == n
            rect(listX, ry, listW - 8, 24, sel and COL.hot or COL.panel, 3, 4)
            text(fit(n, listW - 22, 12, sel), listX + 8, ry + 6, sel and COL.text or COL.dim, 12, 5, sel)
            if clicked(listX, ry, listW - 8, 24) then
                S.cosOwned[kind] = n
                resetScroll("cosGrid")
            end
        end
    end
    if #names == 0 then
        text("Nothing set yet.", listX + 4, listY + 4, COL.faint, 11, 5)
    end

    local rx = x + PAD + lw + PAD
    local rw = w - lw - PAD * 3
    rect(rx, y + 48, rw, h - 60, COL.card, 3, 8)
    local owned = S.cosOwned[kind]
    if not owned then
        text("Pick something you own on the left.", rx + 14, y + 58, COL.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 28, 14, true), rx + 14, y + 58, COL.text, 14, 6, true)
    text("looks like " .. tostring(values[owned] or "nothing yet"), rx + 14, y + 78, COL.dim, 11, 5)
    textbox("cosTarget", rx + 14, y + 98, rw - 28, 26, "Search looks...")
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = "(none)"}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid("cosGrid", rx + 14, y + 132, rw - 28, h - 148, items, function(it)
        if it.name == "(none)" then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.name == "(none)" and nil or hit.name)
        setStatus(true, "%s / %s", kind, hit.name)
    end
end

local EXTRAS = {
    {section = "skybox", key = "Preset", label = "Sky", kind = "choice",
     values = {false,"blue","space","graveyard","sudden death","station","westown","black","gray",
               "galaxy","aurora","night","northern lights","sunny sky","minecraft"}},
    {section = "lighting", key = "Preset", label = "Lighting", kind = "choice",
     values = {false,"dark","match"}},
    {section = "nohands", key = "All", label = "Hands", kind = "choice",
     values = {false,"true"}, labels = {"shown","hidden"}},
    {section = "tracers", key = "Color", label = "Tracer colour", kind = "hex"},
    {section = "healthbar", key = "Style", label = "Health bar", kind = "choice",
     values = {false,"Color","Rainbow","Gradient","Health","Sky"}},
    {section = "buttons", key = "Green", label = "Green buttons", kind = "hex"},
    {section = "buttons", key = "Blue", label = "Blue buttons", kind = "hex"},
    {section = "sounds", key = "Hit", label = "Body hit sound", kind = "text"},
    {section = "sounds", key = "Critical", label = "Headshot sound", kind = "text"},
    {section = "sounds", key = "Kill", label = "Kill sound", kind = "text"},
    {section = "scope", key = "Clear", label = "Scope shading", kind = "choice",
     values = {false,"on"}, labels = {"game's","removed"}},
}

local function drawExtras(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text("Extras", x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    text("Each row writes one line into its own config section.",
        x + PAD + 4, y + 32, COL.dim, 11, 5)
    local rowH = 40
    local listX, listY = x + PAD + 4, y + 58
    local listW, listH = w - PAD * 2 - 8, h - 90
    local vis = math.max(1, math.floor(listH / rowH))
    local first = scroller("extras", listX, listY, listW, listH, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = listY + (i - first - 1) * rowH
        if ry + 36 <= listY + listH then
            text(e.label, listX, ry + 8, COL.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            if cur then text(cur, listX, ry + 22, COL.faint, 10, 5) end

            if e.kind == "choice" then
                local labels, at = {}, 1
                for k, v in ipairs(e.values) do
                    labels[k] = (e.labels and e.labels[k]) or tostring(v)
                    if (cur or false) == v then at = k end
                end
                local bw = math.min(#labels * 78, w * 0.52)
                local p2 = seg(x + w - PAD - 8 - bw, ry + 4, bw, 28, labels, at)
                if p2 then
                    local v = e.values[p2]
                    guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, tostring(v))
                end
            elseif e.kind == "hex" then
                textbox("hex_" .. i, x + w - 300, ry + 4, 150, 28, "rrggbb")
                if button(x + w - 142, ry + 4, 98, 28, "Set") then
                    local v = trim(S.inputs["hex_" .. i] or ""):gsub("^#", ""):lower()
                    if v:match("^%x%x%x%x%x%x$") then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, "%s set to #%s", e.label, v)
                    else
                        setStatus(false, "Colours are six hex digits, like ff66cc")
                    end
                end
            else
                textbox("txt_" .. i, x + w - 300, ry + 4, 150, 28, "asset id")
                if button(x + w - 142, ry + 4, 98, 28, "Set") then
                    local v = trim(S.inputs["txt_" .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, "%s set to %s", e.label, v)
                    else
                        setStatus(false, "That needs an asset id, digits only")
                    end
                end
            end
        end
    end
end

local function drawLibrary(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text("Library", x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format("%d added, %d removed since the last save", #view.added, #view.removed),
        x + PAD + 4, y + 32, COL.dim, 11, 5)

    local cy = y + 56
    local bw = math.floor((w - PAD * 2 - 8 - 24) / 4)
    local bx = x + PAD + 4
    if button(bx, cy, bw, 28, "Copy config") then
        local ok = type(setclipboard) == "function" and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and "Config copied" or "Clipboard unavailable")
    end
    if button(bx + bw + 8, cy, bw, 28, "Copy code") then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, "base64 is not available here")
        else
            local ok = type(setclipboard) == "function" and pcall(setclipboard, code)
            setStatus(ok, ok and "Share code copied" or "Clipboard unavailable")
        end
    end
    if button(bx + (bw + 8) * 2, cy, bw, 28, "Import") then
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
    if button(bx + (bw + 8) * 3, cy, bw, 28, "Save now") then
        if saveConfig() then setStatus(true, "Saved - press Apply") end
    end

    cy = cy + 42
    text("Loadouts", x + PAD + 4, cy, COL.text, 12, 6, true)
    cy = cy + 20
    local lw = math.floor((w - PAD * 2 - 8 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + PAD + 4 + (n - 1) * (lw + 8)
        local slot = list[n]
        rect(sx, cy, lw, 54, COL.card, 3, 6)
        text(fit(slot and slot.name or ("Empty " .. n), lw - 12, 11, slot and true or false),
            sx + 6, cy + 6, slot and COL.text or COL.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 18) / 2)
        if button(sx + 6, cy + 26, half, 22, "Save") then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and ("Saved as " .. name) or "Loadout save failed")
        end
        if button(sx + 12 + half, cy + 26, half, 22, "Use", false, not slot) then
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

    cy = cy + 70
    text("History", x + PAD + 4, cy, COL.text, 12, 6, true)
    cy = cy + 20
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 26 > y + h - 6 or shown >= 5 then break end
        text(e.stamp .. "  -  " .. (e.changes or 0) .. " lines differ",
            x + PAD + 6, cy + 6, COL.dim, 11, 5)
        if button(x + w - 166, cy, 146, 22, "Put back") then
            if S.dirty then
                setStatus(false, "Save or discard your changes first")
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, "Restored %s - press Apply", e.stamp)
            end
        end
        cy = cy + 26
        shown = shown + 1
    end
    if #view.list == 0 then
        text("Nothing yet - it fills as you save.", x + PAD + 6, cy + 6, COL.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function drawSettings(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text("Settings", x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    local leftX = x + PAD + 4
    local rightEdge = x + w - PAD - 8
    local cy = y + 44
    local function row(label, hint)
        text(label, leftX, cy + 6, COL.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 210, 10), leftX, cy + 22, COL.faint, 10, 5)
    end
    local function advance() cy = cy + 44 end

    row("Show / hide key", BIND == "toggle" and "Press the key now - Esc cancels" or "Click, then press a key")
    if button(rightEdge - 180, cy, 180, 28, BIND == "toggle" and "Press a key..." or keyName(Cfg.toggle), BIND == "toggle") then
        BIND, BIND_HELD = "toggle", {}
    end
    advance()

    row("Panic key", "Runs the engine on an empty config - puts the game's look back")
    if button(rightEdge - 180, cy, Cfg.panic and 96 or 180, 28,
        BIND == "panic" and "Press a key..." or (Cfg.panic and keyName(Cfg.panic) or "Not set"), BIND == "panic") then
        BIND, BIND_HELD = "panic", {}
    end
    if Cfg.panic and button(rightEdge - 78, cy, 78, 28, "Clear") then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row("Auto-apply on join", "Runs once per server when the weapon folder is ready")
    local a = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.autoapply and 2 or 1)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row("Safe mode", "Skins, wraps, finishers and charms only")
    local s2 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.safe and 2 or 1)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row("Strict engine", "Local engine file only - never downloads")
    local s3 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.strictEngine and 2 or 1)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row("Notifications", "The engine's popups")
    local s4 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.notify and 2 or 1)
    if s4 then Cfg.notify = s4 == 2; saveSettings() end
    advance()

    row("Accent", "Buttons and highlights")
    for i, hex in ipairs(ACCENTS) do
        local sx = rightEdge - 10 - (#ACCENTS - i) * 26 - 10
        rect(sx, cy + 6, 18, 18, hexColor(hex), 5, 9)
        if hex == Cfg.accent then rect(sx - 2, cy + 4, 22, 22, COL.text, 4, 10) end
        if clicked(sx - 4, cy + 2, 26, 26) then
            Cfg.accent = hex
            applyAccent(hex)
            saveSettings()
        end
    end
    advance()

    row("Lists", "Download the weapon and skin list again")
    if button(rightEdge - 180, cy, 180, 28, "Reload lists") then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row("Crash trail", crashed and ("last run stopped at: " .. crashed) or "the last run finished")
    if button(rightEdge - 180, cy, 180, 28, "Clear trail") then
        pcall(writefile, CRUMB, "")
        setStatus(true, "Crash trail cleared")
    end
    advance()

    row("Unload", "Removes the window until the script runs again")
    if button(rightEdge - 180, cy, 180, 28, "Unload") then S.unload = true end
end

-- ---------------------------------------------------------------------------
-- 13. window
-- ---------------------------------------------------------------------------

local WIN = {w = 780, h = 580}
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

local FOOT = {rightMargin = 16, applyW = 150, saveW = 96, gap = 8, hintW = 96}

local function drawWindow()
    local v = viewport()
    WIN.w = math.floor(math.max(640, math.min(WIN.w, v.X - 20)))
    WIN.h = math.floor(math.max(440, math.min(WIN.h, v.Y - 40)))
    local x, y, w, h = WIN.x, WIN.y, WIN.w, WIN.h

    if M.press and over(x + w - 18, y + h - 18, 18, 18) then
        WIN.resize = {M.x - w, M.y - h}
    end
    if WIN.resize then
        if M.down then
            WIN.w = math.floor(math.max(640, math.min(v.X - 20, M.x - WIN.resize[1])))
            WIN.h = math.floor(math.max(440, math.min(v.Y - 40, M.y - WIN.resize[2])))
            M.dragged = true
        else
            WIN.resize = nil
        end
    end

    if M.press and not WIN.resize and over(x, y, w - 60, 34) then
        WIN.drag = {M.x - x, M.y - y}
    end
    if not M.down then WIN.drag = nil end
    if WIN.drag then
        WIN.x = math.floor(math.max(0, math.min(v.X - 60, M.x - WIN.drag[1])))
        WIN.y = math.floor(math.max(0, math.min(v.Y - 40, M.y - WIN.drag[2])))
        x, y = WIN.x, WIN.y
        M.dragged = true
    end

    rect(x - 1, y - 1, w + 2, h + 2, COL.line, 0, 11)
    rect(x, y, w, h, COL.bg, 1, 10)
    text("Rivals", x + 16, y + 10, COL.text, 16, 6, true)
    text("merged", x + 16 + TITLE, y + 10, COL.accent, 16, 6, true)
    if button(x + w - 34, y + 8, 24, 22, "x") then OPEN = false end
    rect(x, y + 34, w, 1, COL.line, 2)

    local tw = (w - 24) / #TABS
    for i, name in ipairs(TABS) do
        local tx = x + 12 + (i - 1) * tw
        local sel = S.tab == name
        if sel then
            rect(tx + 2, y + 40, tw - 4, 26, COL.card, 2, 6)
            rect(tx + tw * 0.3, y + 64, tw * 0.4, 2, COL.accent, 5)
        end
        text(name, tx + tw / 2, y + 47, sel and COL.text or COL.dim, 12, 6, sel, true)
        if clicked(tx, y + 40, tw, 26) then
            S.tab, focus, PAGE_ERR = name, nil, nil
        end
    end

    local body = y + 74
    local bodyH = h - (body - y) - 46
    local page = PAGES[S.tab] or drawSkins
    local okP, err = pcall(page, x + 12, body, w - 24, bodyH)
    if not okP then
        PAGE_ERR = tostring(err)
        text("Page error: " .. PAGE_ERR, x + 20, body + 8, COL.bad, 11, 9)
    end

    local fy = y + h - 38
    rect(x, fy - 2, w, 1, COL.line, 2)

    local applyX = x + w - FOOT.rightMargin - FOOT.applyW
    local saveX  = applyX - FOOT.gap - FOOT.saveW
    local hintX  = saveX - FOOT.gap - FOOT.hintW
    local statusW = hintX - (x + 16) - 10

    text(fit(S.status, statusW, 12), x + 16, fy + 10, S.ok and COL.dim or COL.bad, 12, 5)
    text(keyName(Cfg.toggle) .. " hides", hintX, fy + 10, COL.faint, 11, 5)

    local staged = queueCount()
    local canSave = S.dirty or staged > 0
    if button(saveX, fy + 4, FOOT.saveW, 28,
        staged > 0 and ("Save " .. staged) or "Save", false, not canSave) then
        if saveConfig() then setStatus(true, "Saved - press Apply") end
    end
    if button(applyX, fy + 4, FOOT.applyW, 28, Busy.on and "Working..." or "Apply", true, Busy.on) then
        task.spawn(function() applyConfig(false) end)
    end

    for i = 0, 2 do
        rect(x + w - 6 - i * 5, y + h - 3, 4, 1, COL.faint, 6)
    end
end

-- ---------------------------------------------------------------------------
-- 14. loop
-- ---------------------------------------------------------------------------

local ALIVE = true

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    if type(setrobloxinput) == "function" then pcall(setrobloxinput, true) end
    if _G.__RIVALS_MERGED_TOKEN == TOKEN then _G.__RIVALS_MERGED_TOKEN = nil end
end

local function frame()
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

    if not OPEN then
        beginFrame()
        endFrame()
        return
    end

    if M.press and focus then focus = nil end
    if focus then typeInto(focus) end

    beginFrame()
    drawWindow()
    endFrame()

    M.wheel = 0

    local grab = over(WIN.x, WIN.y, WIN.w, WIN.h) or focus ~= nil
    if grab ~= WIN.grab then
        WIN.grab = grab
        if type(setrobloxinput) == "function" then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= "string" or cur:find("%S") == nil then return false, "no config" end
    if Cfg.strictEngine and not localEngine() then return false, "no local engine" end
    return true
end

local function autoLoop()
    local candidate, since
    while ALIVE and _G.__RIVALS_MERGED_TOKEN == TOKEN do
        if Cfg.autoapply and not Busy.on and not upstreamBusy() then
            local ctx = applyContext()
            local key = ctx and ctx.key
            if key ~= candidate then candidate, since = key, tick() end
            if key and tick() - (since or tick()) > 2 and _G.__RivalsMergedAuto ~= key then
                if autoReady() then
                    _G.__RivalsMergedAuto = key
                    local crashed = crashedStep()
                    if crashed and not Cfg.safe then
                        Cfg.safe = true
                        saveSettings()
                        setStatus(false, "Last run stopped at \"%s\" - this one is skins only", crashed:sub(1, 48))
                    end
                    task.spawn(function()
                        if not applyConfig(false) then _G.__RivalsMergedAuto = nil end
                    end)
                end
            end
        end
        task.wait(2)
    end
end

task.spawn(function()
    while ALIVE and _G.__RIVALS_MERGED_TOKEN == TOKEN do
        local id = gameId()
        if id and id ~= RIVALS_ID then
            print("[Rivals merged] Not RIVALS - window stays off")
            break
        end
        if S.unload then break end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, "UI: %s", msg:sub(1, 130))
                print("[Rivals merged] UI: " .. msg)
            end
        end
        task.wait()
    end
    stop()
end)

-- ---------------------------------------------------------------------------
-- 15. boot
-- ---------------------------------------------------------------------------

pcall(loadSettings)
pcall(loadConfig)
applyAccent(Cfg.accent)

_G.__RIVALS_MERGED = {
    stop = stop,
    state = S,
    config = FILE,
    apply = function() return applyConfig(false) end,
    panic = function() return applyConfig(true) end,
    crc = function(body) return hex8(crc32(body)) end,
    engineSource = engineSource,
    reload = loadConfig,
    catalog = loadCatalog,
    measure = measure,
    version = VERSION,
}

setStatus(true, "Ready - %d config lines", #S.lines)
loadCatalog()
autoLoop()

if type(notify) == "function" then
    pcall(notify, "loaded - " .. keyName(Cfg.toggle) .. " opens the window", "Rivals merged", 5)
end
print("[Rivals merged " .. VERSION .. "] ready - " .. keyName(Cfg.toggle) .. " toggles the window")
