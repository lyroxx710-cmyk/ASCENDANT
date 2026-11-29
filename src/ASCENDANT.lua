-- ASCENDANT -- RIVALS cosmetics
-- v3.0.0
--
-- Chrome by Fluent-modded (StyearX), vendored at ui/fluent.lua in this repo.
-- The window, tabs, sections, toggles, dropdowns, colour pickers and toasts are
-- the library's. The skin browser is ours: no library ships a grid of pictures,
-- and a skin changer without pictures is a list of names.
--
-- Needs an executor with Instance.new, gethui and getcustomasset. Without
-- getcustomasset the grid still works, showing the skin's initial instead of
-- its picture.

local VERSION   = "3.0.0"
local FILE      = "rivals_config.lua"
local BACKUP    = "rivals_config.backup.lua"
local SETTINGS  = "ascendant_settings.txt"
local HISTORY   = "ascendant_history.txt"
local CRUMB     = "ascendant_crash.txt"
local IMGDIR    = "ascendant_img"
local RIVALS_ID = 6035872082

-- Pinned to this repo. PRISM-RIVALS is the pre-rename name of the same repo and
-- stays in the list so a half-finished rename never breaks installs.
local REPO      = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"
local UI_URLS   = {
    REPO .. "ui/fluent.lua",
    "https://raw.githubusercontent.com/lyroxx710-cmyk/PRISM-RIVALS/main/ui/fluent.lua",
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

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ASCENDANT) == "table" and type(_G.__ASCENDANT.stop) == "function" then
    pcall(_G.__ASCENDANT.stop)
end
local TOKEN = {}
_G.__ASCENDANT_TOKEN = TOKEN

-- ---------------------------------------------------------------------------
-- text helpers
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

-- ---------------------------------------------------------------------------
-- state + config
-- ---------------------------------------------------------------------------

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = "Starting", ok = true,
    weapon = nil, mode = "Replace",
    swapOwned = {},
    cosKind = "wraps",
    log = {},
}

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    if not ok then msg = tostring(fmt) end
    S.log[#S.log + 1] = msg
    if #S.log > 200 then table.remove(S.log, 1) end
end

-- Set once the window exists; kept as an upvalue so setStatus can reach it
-- without dragging the palette declaration this far up the file.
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

-- What the engine actually cannot do is render one model for two different
-- lines: whichever line it reads last wins, silently. Targets are that scarce
-- side. "weapon = skin" produces skin; "weapon | owned > target" produces
-- target, and its owned side is an *input* -- it is allowed to be the very skin
-- another line produces, which is how you equip a skin and swap it at once.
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
            local w, o, t = swapline(l)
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
    -- A missing file and an empty file are the same thing here: both mean this
    -- is a first run, and S.base is "" for both. Comparing nil against "" would
    -- refuse to ever write the first config.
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

local Cfg = {
    toggle = 0xA1, autoapply = true, safe = false,
    strictEngine = false, notify = true, images = true,
    theme = "Deep Ocean",
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= "string" then return false end
    local v = tonumber(body:match("toggle%s*=%s*(%-?%d+)"))
    if v and KEY_NAMES[v] then Cfg.toggle = v end
    Cfg.autoapply    = body:match("autoapply%s*=%s*1") == "1"
    Cfg.safe         = body:match("safe%s*=%s*1") == "1"
    Cfg.strictEngine = body:match("strictengine%s*=%s*1") == "1"
    Cfg.notify       = body:match("notify%s*=%s*0") ~= "0"
    Cfg.images       = body:match("images%s*=%s*0") ~= "0"
    local th = body:match("theme%s*=%s*([^\r\n]+)")
    if th and trim(th) ~= "" then Cfg.theme = trim(th) end
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "toggle=%d\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nimages=%d\ntheme=%s\n",
        Cfg.toggle, Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0, Cfg.images and 1 or 0,
        tostring(Cfg.theme):gsub("[\r\n]", " ")))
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

local function applyConfig(panic, notifyFn)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, "Join a match and let the weapon models load")
        if notifyFn then notifyFn("Join a match first", "bad") end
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

local Cat = {weapons = {}, skins = {}, info = {}, order = {}, loaded = false}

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
        if not S.weapon or not skins[S.weapon] then S.weapon = weapons[1] end
        local n = 0
        for _, v in pairs(skins) do n = n + #v end
        setStatus(true, "%d weapons, %d skins", #weapons, n)
        if done then done(true) end
    end)
end

-- ---------------------------------------------------------------------------
-- thumbnails: file -> getcustomasset -> ImageLabel.Image
-- ---------------------------------------------------------------------------

local Thumbs = {cache = {}, failed = {}}

local function slugPath(src)
    return IMGDIR .. "/" .. tostring(src):gsub("[^%w%-_%.]", "_")
end

local function thumbFor(src)
    if not src or not Cfg.images then return nil end
    if Thumbs.cache[src] then return Thumbs.cache[src] end
    if Thumbs.failed[src] then return nil end
    if type(getcustomasset) ~= "function" then Thumbs.failed[src] = true return nil end
    local path = slugPath(src)
    if not (isfile(path) and #(readfile(path) or "") > 64) then
        local body = fetch(src:find("^https?://") and src or (SITE .. src))
        if type(body) ~= "string" or body:sub(2, 4) ~= "PNG" then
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
        Thumbs.failed[src] = true
        return nil
    end
    Thumbs.cache[src] = id
    return id
end

-- ---------------------------------------------------------------------------
-- look -- the browser is a separate ScreenGui over the Fluent window, so it
-- carries its own neutrals instead of borrowing the active theme. Same greys
-- under every theme, and no dependency on internals the library may move.
-- ---------------------------------------------------------------------------

local P = {
    bg      = Color3.fromRGB(11, 12, 16),
    panel   = Color3.fromRGB(18, 19, 24),
    card    = Color3.fromRGB(25, 27, 33),
    hover   = Color3.fromRGB(34, 37, 45),
    line    = Color3.fromRGB(44, 48, 58),
    text    = Color3.fromRGB(240, 242, 248),
    dim     = Color3.fromRGB(154, 161, 178),
    faint   = Color3.fromRGB(96, 104, 122),
    accent  = Color3.fromRGB(120, 170, 255),
    good    = Color3.fromRGB(86, 218, 138),
    bad     = Color3.fromRGB(246, 112, 112),
    warn    = Color3.fromRGB(250, 200, 72),
}

local function setp(obj, prop, value)
    if value == nil then return end
    pcall(function() obj[prop] = value end)
end

-- Fonts: GothamMedium is missing in some executor builds, so each name is
-- tried in turn and a missing one simply leaves the default font.
local function pickFont(names)
    for _, n in ipairs(names) do
        local ok, v = pcall(function() return Enum.Font[n] end)
        if ok and v then return v end
    end
    return nil
end
local FONT  = pickFont({"GothamMedium", "Gotham", "SourceSans", "SourceSansRegular"})
local FONTB = pickFont({"GothamBold", "Gotham", "SourceSansBold", "SourceSans"})

local function corner(parent, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end
local function stroke(parent, color, thick, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or P.line
    s.Thickness = thick or 1
    s.Transparency = transparency or 0
    setp(s, "ApplyStrokeMode", Enum and Enum.ApplyStrokeMode and Enum.ApplyStrokeMode.Border)
    s.Parent = parent
    return s
end
local function padding(parent, n)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, n)
    p.PaddingRight = UDim.new(0, n)
    p.PaddingTop = UDim.new(0, n)
    p.PaddingBottom = UDim.new(0, n)
    p.Parent = parent
    return p
end

-- Rarity tint by substring, because the catalog spells them inconsistently and
-- a table of exact names would silently miss half of them.
local RARITY_TINT = {
    {"godly",     Color3.fromRGB(255, 126,  60)},
    {"exotic",    Color3.fromRGB( 80, 228, 228)},
    {"mythic",    Color3.fromRGB(255,  96, 152)},
    {"legend",    Color3.fromRGB(255, 192,  72)},
    {"epic",      Color3.fromRGB(178, 112, 255)},
    {"rare",      Color3.fromRGB( 96, 152, 255)},
    {"uncommon",  Color3.fromRGB( 92, 202, 124)},
    {"limited",   Color3.fromRGB(255, 160,  92)},
}
local function tintFor(rarity)
    if type(rarity) ~= "string" then return P.faint end
    local low = rarity:lower()
    for _, pair in ipairs(RARITY_TINT) do
        if low:find(pair[1], 1, true) then return pair[2] end
    end
    return P.faint
end

-- ---------------------------------------------------------------------------
-- the skin browser
-- ---------------------------------------------------------------------------

local Picker = {gui = nil, open = false}

local function closePicker()
    if Picker.gui then
        Picker.gui:Destroy()
        Picker.gui = nil
    end
    Picker.open = false
    if Picker.onClose then Picker.onClose() end
end

local function card(hit, it, chosen, onPick)
    local sel = (it.name == chosen)
    local body = Instance.new("Frame")
    body.Size = UDim2.fromOffset(132, 156)
    body.BackgroundColor3 = sel and P.hover or P.card
    body.BorderSizePixel = 0
    body.Parent = hit
    corner(body, 10)
    local edge = stroke(body, sel and P.accent or P.line, sel and 2 or 1)

    local pic = Instance.new("ImageLabel")
    pic.Size = UDim2.new(1, -16, 0, 104)
    pic.Position = UDim2.fromOffset(8, 8)
    pic.BackgroundColor3 = P.bg
    pic.BorderSizePixel = 0
    setp(pic, "ScaleType", Enum and Enum.ScaleType and Enum.ScaleType.Fit)
    pic.Image = it.special and "" or (thumbFor(it.src) or "")
    pic.Parent = body
    corner(pic, 7)

    if pic.Image == "" then
        local letter = Instance.new("TextLabel")
        letter.BackgroundTransparency = 1
        letter.Font = FONTB
        letter.Text = it.special and "~" or string.upper(string.sub(it.name, 1, 1))
        letter.TextSize = it.special and 26 or 32
        letter.TextColor3 = it.special and P.faint or P.faint
        letter.Size = UDim2.fromScale(1, 1)
        letter.Parent = pic
    end

    local nm = Instance.new("TextLabel")
    nm.BackgroundTransparency = 1
    nm.Font = FONT
    nm.Text = it.name
    nm.TextSize = 12
    nm.TextColor3 = sel and P.text or P.dim
    setp(nm, "TextTruncate", Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
    nm.Size = UDim2.new(1, -16, 0, 16)
    nm.Position = UDim2.new(0, 8, 0, 116)
    nm.Parent = body

    if it.rarity and not it.special then
        local r = Instance.new("TextLabel")
        r.BackgroundTransparency = 1
        r.Font = FONT
        r.Text = it.rarity
        r.TextSize = 10
        r.TextColor3 = tintFor(it.rarity)
        setp(r, "TextTruncate", Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
        r.Size = UDim2.new(1, -16, 0, 14)
        r.Position = UDim2.new(0, 8, 0, 133)
        r.Parent = body
    end

    local btn = Instance.new("TextButton")
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Size = UDim2.fromScale(1, 1)
    btn.Parent = body
    btn.MouseEnter:Connect(function()
        if not sel then
            body.BackgroundColor3 = P.hover
            edge.Color = P.faint
        end
    end)
    btn.MouseLeave:Connect(function()
        if not sel then
            body.BackgroundColor3 = P.card
            edge.Color = P.line
        end
    end)
    btn.MouseButton1Click:Connect(function()
        if onPick then onPick(it) end
    end)
end

local function fillGrid(grid, items, chosen, onPick)
    for _, child in ipairs(grid:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for _, it in ipairs(items) do
        card(grid, it, chosen, onPick)
    end
end

local function openPicker(title, items, chosen, onPick)
    closePicker()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AscendantPicker"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9999
    local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    gui.Parent = parent
    Picker.gui, Picker.open = gui, true

    local shade = Instance.new("TextButton")
    shade.BackgroundColor3 = Color3.new(0, 0, 0)
    shade.BackgroundTransparency = 0.5
    shade.BorderSizePixel = 0
    shade.Text = ""
    shade.Size = UDim2.fromScale(1, 1)
    shade.Parent = gui
    shade.MouseButton1Click:Connect(closePicker)

    local win = Instance.new("Frame")
    win.Size = UDim2.fromOffset(792, 552)
    win.Position = UDim2.fromScale(0.5, 0.5)
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.BackgroundColor3 = P.panel
    win.BorderSizePixel = 0
    win.Parent = gui
    corner(win, 16)
    stroke(win, P.line, 1)

    local head = Instance.new("Frame")
    head.BackgroundTransparency = 1
    head.Size = UDim2.new(1, -40, 0, 40)
    head.Position = UDim2.fromOffset(20, 16)
    head.Parent = win

    local titleLbl = Instance.new("TextLabel")
    titleLbl.BackgroundTransparency = 1
    titleLbl.Font = FONTB
    titleLbl.Text = title
    titleLbl.TextSize = 17
    titleLbl.TextColor3 = P.text
    setp(titleLbl, "TextXAlignment", Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left)
    setp(titleLbl, "TextTruncate", Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
    titleLbl.Size = UDim2.new(1, -330, 1, 0)
    titleLbl.Parent = head

    local count = Instance.new("TextLabel")
    count.BackgroundTransparency = 1
    count.Font = FONT
    count.Text = ""
    count.TextSize = 12
    count.TextColor3 = P.faint
    setp(count, "TextXAlignment", Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left)
    count.Size = UDim2.new(1, -330, 1, 0)
    count.Position = UDim2.fromOffset(0, 18)
    count.Parent = head

    local search = Instance.new("TextBox")
    search.BackgroundColor3 = P.card
    search.BorderSizePixel = 0
    search.Font = FONT
    search.PlaceholderText = "Search skins"
    search.PlaceholderColor3 = P.faint
    search.Text = ""
    search.TextColor3 = P.text
    search.TextSize = 13
    search.ClearTextOnFocus = false
    search.Size = UDim2.fromOffset(230, 34)
    search.Position = UDim2.new(1, -296, 0.5, 0)
    search.AnchorPoint = Vector2.new(0, 0.5)
    search.Parent = head
    corner(search, 8)
    stroke(search, P.line, 1)
    padding(search, 9)

    local close = Instance.new("TextButton")
    close.BackgroundColor3 = P.card
    close.BorderSizePixel = 0
    close.Font = FONTB
    close.Text = "x"
    close.TextColor3 = P.dim
    close.TextSize = 14
    close.Size = UDim2.fromOffset(34, 34)
    close.Position = UDim2.new(1, -46, 0.5, 0)
    close.AnchorPoint = Vector2.new(0, 0.5)
    close.Parent = head
    corner(close, 8)
    stroke(close, P.line, 1)
    close.MouseButton1Click:Connect(closePicker)

    local scroll = Instance.new("ScrollingFrame")
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = P.line
    scroll.CanvasSize = UDim2.new()
    setp(scroll, "AutomaticCanvasSize", Enum and Enum.AutomaticSize and Enum.AutomaticSize.Y)
    scroll.Size = UDim2.new(1, -40, 1, -96)
    scroll.Position = UDim2.fromOffset(20, 80)
    scroll.Parent = win

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(132, 156)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    setp(grid, "SortOrder", Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder)
    grid.Parent = scroll

    local function refresh(q)
        q = string.lower(tostring(q or ""))
        local list = {}
        for _, it in ipairs(items) do
            if q == "" or string.find(string.lower(it.name), q, 1, true) then
                list[#list + 1] = it
            end
        end
        count.Text = #list .. " of " .. #items
        fillGrid(scroll, list, chosen, function(it)
            if onPick then onPick(it) end
            closePicker()
        end)
    end

    refresh("")
    search:GetPropertyChangedSignal("Text"):Connect(function() refresh(search.Text) end)
end

-- Cat.skins is keyed by weapon name, so # on it is always 0. Count it.
local function catalogTotals()
    local total = 0
    for _, list in pairs(Cat.skins) do total = total + #list end
    return #Cat.weapons, total
end

-- ---------------------------------------------------------------------------
-- helpers used by the pages
-- ---------------------------------------------------------------------------

local function currentSkin(weapon) return (S.values.skins or {})[weapon] end
local function swapCount(weapon)
    local n = 0
    for _ in pairs(S.swaps[weapon] or {}) do n = n + 1 end
    return n
end
local function skinItems(weapon)
    local out = {{name = "Default", special = true}}
    for _, n in ipairs(Cat.skins[weapon] or {}) do
        local info = Cat.info[weapon] and Cat.info[weapon][n]
        out[#out + 1] = {name = n, src = info and info.src, rarity = info and info.rarity}
    end
    return out
end
local function weaponsInSlot(slot)
    local out = {}
    for _, w in ipairs(Cat.weapons) do
        if slot == "All" or (SLOT_MAP[w] or "Other") == slot then out[#out + 1] = w end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- UI -- Fluent-modded
-- ---------------------------------------------------------------------------

-- The library ships as a single file: a mini module-tree builder that ends by
-- returning the MainModule table. loadstring(...)() is the whole load.
local Fluent

local function bootUI()
    local body, used
    for _, url in ipairs(UI_URLS) do
        local ok, got = pcall(function() return game:HttpGet(url) end)
        if ok and type(got) == "string" and #got > 20000 then
            body, used = got, url
            break
        end
    end
    if not body then
        warn("[ASCENDANT] UI download failed on all " .. #UI_URLS .. " paths")
        return false
    end
    local fn, cerr = loadstring(body)
    if type(fn) ~= "function" then
        warn("[ASCENDANT] UI did not compile: " .. tostring(cerr))
        return false
    end
    local ok, res = pcall(fn)
    if not ok then
        warn("[ASCENDANT] UI errored while building: " .. tostring(res))
        return false
    end
    if type(res) ~= "table" or type(res.CreateWindow) ~= "function" then
        warn("[ASCENDANT] UI returned " .. type(res) .. ", no CreateWindow")
        return false
    end
    Fluent = res
    return true
end

if typeof(notify) == "function" then
    pcall(notify, "ASCENDANT loading - join RIVALS first", "ASCENDANT", 5)
end

pcall(loadSettings)
pcall(loadConfig)

if not bootUI() then
    return
end

local function makeWindow(acrylic)
    return Fluent:CreateWindow({
        Title      = "ASCENDANT",
        SubTitle   = "RIVALS cosmetics",
        Version    = VERSION,
        TabWidth   = 152,
        Size       = UDim2.fromOffset(724, 620),
        Acrylic    = acrylic,
        Theme      = Cfg.theme,
        MinimizeKey = Enum.KeyCode.RightShift,
        Search     = { Search = true },
        Tags       = { { Text = "RIVALS", Color = Color3.fromRGB(120, 170, 255) } },
    })
end

-- Acrylic needs a blur model in Workspace; some executors refuse the model
-- insert and the whole window dies with it. Retry once without it.
local Win = makeWindow(true)
if not Win then
    Win = makeWindow(false)
end

local function notify(msg, kind)
    local ok = pcall(function()
        Fluent:Notify({
            Title = kind == "bad" and "ASCENDANT - error" or (kind == "warn" and "ASCENDANT - notice" or "ASCENDANT"),
            Content = tostring(msg),
            Duration = kind == "bad" and 6 or 4,
        })
    end)
    if not ok then
        setStatus(kind ~= "bad", "%s", tostring(msg))
    end
end

local function doApply(panic)
    task.spawn(function()
        notify(panic and "Restoring the game's own look..." or "Applying...", "warn")
        local ok, err = pcall(applyConfig, panic, notify)
        if not ok then
            setStatus(false, "%s", tostring(err))
            notify(tostring(err), "bad")
        end
    end)
end

-- Skins ---------------------------------------------------------------------

local SkinTab = Win:AddTab({ Title = "Skins", Icon = "swords" })

-- A one-line status strip under the controls. Built by hand instead of through
-- AddParagraph because that element fixes its frame at 52 px, and a long skin
-- name clips inside it.
local function statusStrip(parent, height, order)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, height or 54)
    f.BackgroundColor3 = P.card
    f.BackgroundTransparency = 0.3
    f.BorderSizePixel = 0
    f.LayoutOrder = order or 900
    f.Parent = parent
    corner(f, 6)
    stroke(f, P.line, 1, 0.55)

    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Font = FONT
    t.Text = ""
    t.TextSize = 12
    t.TextWrapped = true
    t.TextColor3 = P.dim
    setp(t, "TextXAlignment", Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left)
    setp(t, "TextYAlignment", Enum and Enum.TextYAlignment and Enum.TextYAlignment.Center)
    t.Size = UDim2.new(1, -20, 1, -12)
    t.Position = UDim2.fromOffset(10, 6)
    t.Parent = f
    return t
end

local skinSummary
local function refreshSkinSummary()
    if not skinSummary then return end
    local w = S.weapon
    if not w then
        skinSummary.Text = "No weapon selected."
        return
    end
    local cur = currentSkin(w)
    local swaps = swapCount(w)
    skinSummary.Text = string.format(
        "%s   |   skin: %s   |   %d swap%s   |   %d listed",
        tostring(w), tostring(cur or "game default"),
        swaps, swaps == 1 and "" or "s", #(Cat.skins[w] or {}))
end

local SecPick = SkinTab:AddSection("Pick a weapon", "target")

-- slotDrop's callback fires while weaponDrop is still nil on the very first
-- value, so the weapon drop is assigned after and guarded here.
local weaponDrop

local slotDrop = SecPick:AddDropdown("asc_slot", {
    Title = "Slot",
    Description = "Group the weapon list by loadout slot",
    Values = SLOT_ORDER,
    Default = "Primary",
    Callback = function(value)
        local list = weaponsInSlot(value)
        if weaponDrop then
            pcall(function()
                weaponDrop:SetValues(list)
                if #list > 0 then weaponDrop:SetValue(list[1]) end
            end)
        end
        S.weapon = list[1] or S.weapon
        refreshSkinSummary()
    end,
})

weaponDrop = SecPick:AddDropdown("asc_weapon", {
    Title = "Weapon",
    Description = "The weapon whose skin you want to change",
    Values = weaponsInSlot("Primary"),
    Default = (weaponsInSlot("Primary")[1]) or "Assault Rifle",
    Callback = function(v)
        S.weapon = v
        refreshSkinSummary()
    end,
})

S.weapon = weaponsInSlot("Primary")[1]

local function browseSkins()
    if not S.weapon then notify("Pick a weapon first", "warn") return end
    if not Cat.loaded then notify("The skin list is still downloading", "warn") return end
    openPicker("Skins for " .. S.weapon, skinItems(S.weapon), currentSkin(S.weapon), function(it)
        if it.special then
            guarded(function() setMapping("skins", S.weapon, nil) end, S.weapon)
            notify(S.weapon .. " back to the game default", "ok")
        else
            if not guarded(function() setMapping("skins", S.weapon, it.name) end, it.name) then
                notify(S.status, "bad")
                return
            end
            notify(S.weapon .. " -> " .. it.name, "ok")
        end
        refreshSkinSummary()
    end)
end

SecPick:AddButton({
    Title = "Browse skins",
    Description = "Opens the grid with pictures",
    Callback = browseSkins,
})

SecPick:AddButton({
    Title = "Game default",
    Description = "Removes this weapon's skin line",
    Callback = function()
        if not S.weapon then return end
        guarded(function() setMapping("skins", S.weapon, nil) end, S.weapon)
        notify(S.weapon .. " restored", "ok")
        refreshSkinSummary()
    end,
})

local SecNow = SkinTab:AddSection("Right now", "list")
skinSummary = statusStrip(SecNow.Container, 54)
refreshSkinSummary()

-- Loadout -------------------------------------------------------------------

local LoadTab = Win:AddTab({ Title = "Loadout", Icon = "layers" })

local SecSwap = LoadTab:AddSection("Skin swaps", "repeat")

SecSwap:AddParagraph(nil, {
    Title = "Swaps",
    Content = "Makes a skin you own render as another. Saved as  Weapon | Owned > Target.",
})

local function swapTargets()
    local out = {}
    for _, n in ipairs(Cat.skins[S.weapon] or {}) do out[#out + 1] = n end
    if #out == 0 then
        for _, w in ipairs(Cat.weapons) do
            for _, n in ipairs(Cat.skins[w] or {}) do
                if not table.find(out, n) then out[#out + 1] = n end
            end
        end
        table.sort(out)
    end
    if #out == 0 then out = {"Default"} end
    return out
end

local function ownedSkins()
    local out, seen = {}, {}
    for w, map in pairs(S.swaps) do
        for owned in pairs(map) do
            if not seen[owned] then
                seen[owned] = true
                out[#out + 1] = owned
            end
        end
    end
    for w, v in pairs(S.values.skins or {}) do
        if not seen[v] then seen[v] = true out[#out + 1] = v end
    end
    table.sort(out)
    return out
end

local ownedDrop = SecSwap:AddDropdown("asc_owned", {
    Title = "Skin you own",
    Description = "Skins already named in this config, plus this weapon's list",
    Values = (function()
        local out = ownedSkins()
        for _, n in ipairs(Cat.skins[S.weapon] or {}) do
            if not table.find(out, n) then out[#out + 1] = n end
        end
        table.sort(out)
        if #out == 0 then out = {"Default"} end
        return out
    end)(),
    Default = "Default",
})

local targetDrop = SecSwap:AddDropdown("asc_target", {
    Title = "Should look like",
    Description = "The skin the game will render",
    Values = swapTargets(),
    Default = swapTargets()[1],
})

SecSwap:AddButton({
    Title = "Add swap",
    Description = "Appends the line to the config",
    Callback = function()
        local owned = ownedDrop.Value
        local target = targetDrop.Value
        if not owned or not target then notify("Pick both skins first", "warn") return end
        if not S.weapon then notify("Pick a weapon on the Skins tab", "warn") return end
        if not guarded(function() setSwap(S.weapon, owned, target) end, target) then
            notify(S.status, "bad")
            return
        end
        notify(S.weapon .. " | " .. owned .. " > " .. target, "ok")
        refreshSkinSummary()
    end,
})

SecSwap:AddButton({
    Title = "Clear this weapon's swaps",
    Description = "Removes every swap line for the selected weapon",
    Callback = function()
        if not S.weapon then return end
        local map = S.swaps[S.weapon]
        if not map then notify("Nothing to clear", "warn") return end
        for owned in pairs(map) do setSwap(S.weapon, owned, nil) end
        notify("Cleared " .. S.weapon .. " swaps", "ok")
        refreshSkinSummary()
    end,
})

SecSwap:AddButton({
    Title = "Show clashes",
    Description = "Lines that map two skins onto the same look",
    Callback = function()
        local c = clashMsg()
        notify(c or "No clashes", c and "bad" or "ok")
    end,
})

-- Extras --------------------------------------------------------------------

local ExTab = Win:AddTab({ Title = "Extras", Icon = "sparkles" })

local EXTRAS = {
    {section = "skybox", key = "Preset", label = "Sky", options = {"(game)", "blue", "space", "graveyard",
        "sudden death", "station", "westown", "black", "gray", "galaxy", "aurora", "night",
        "northern lights", "sunny sky", "minecraft"}},
    {section = "lighting", key = "Preset", label = "Lighting", options = {"(game)", "dark", "match"}},
    {section = "nohands", key = "All", label = "Hands", options = {"shown", "hidden"}, values = {false, "true"}},
    {section = "healthbar", key = "Style", label = "Health bar",
     options = {"(game)", "Color", "Rainbow", "Gradient", "Health", "Sky"}},
    {section = "scope", key = "Clear", label = "Scope shading", options = {"game's", "removed"}, values = {false, "on"}},
}

local SecEx = ExTab:AddSection("World and HUD", "palette")

for _, e in ipairs(EXTRAS) do
    SecEx:AddDropdown("asc_ex_" .. e.section, {
        Title = e.label,
        Description = "Writes [" .. e.section .. "] " .. e.key,
        Values = e.options,
        Default = (S.values[e.section] or {})[e.key] or e.options[1],
        Callback = function(choice)
            local v = choice
            if e.values then
                local idx = 1
                for i, o in ipairs(e.options) do if o == choice then idx = i end end
                v = e.values[idx]
            elseif choice == "(game)" or choice == "game's" then
                v = nil
            end
            guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, choice)
            notify(e.label .. ": " .. tostring(choice), "ok")
        end,
    })
end

local SecLook = ExTab:AddSection("Your own", "brush")

SecLook:AddColorPicker("asc_tracer", {
    Title = "Tracer colour",
    Description = "Writes [Tracers] Color",
    Default = Color3.fromRGB(255, 102, 204),
    Callback = function(c)
        local hex = string.lower(c:ToHex())
        guarded(function() setMapping("tracers", "Color", hex) end, hex)
        notify("Tracers #" .. hex, "ok")
    end,
})

SecLook:AddInput("asc_hitsound", {
    Title = "Hit sound",
    Description = "Asset id for [Sounds] Hit",
    Placeholder = "e.g. 13110130082",
    Callback = function(v)
        v = tostring(v or ""):gsub("%D", "")
        if v ~= "" then
            guarded(function() setMapping("sounds", "Hit", v) end, v)
            notify("Hit sound " .. v, "ok")
        end
    end,
})

-- Engine --------------------------------------------------------------------

local EngTab = Win:AddTab({ Title = "Engine", Icon = "cpu" })

local SecRun = EngTab:AddSection("Run", "play")

local engineStatus = statusStrip(SecRun.Container, 44, 0)
onStatus = function(ok, msg)
    engineStatus.Text = (ok and "" or "! ") .. tostring(msg)
    engineStatus.TextColor3 = ok and P.good or P.bad
end
onStatus(S.ok, S.status)

SecRun:AddButton({
    Title = "Apply",
    Description = "Saves the config and runs the engine",
    Callback = function() doApply(false) end,
})

SecRun:AddButton({
    Title = "Save config",
    Description = "Writes rivals_config.lua, keeps one backup",
    Callback = function()
        if saveConfig() then notify("Config written", "ok") else notify(S.status, "bad") end
    end,
})

SecRun:AddButton({
    Title = "Restore the game's look",
    Description = "Runs the engine on an empty config",
    Callback = function() doApply(true) end,
})

local SecSafe = EngTab:AddSection("Recovery", "shield")

SecSafe:AddButton({
    Title = "Undo last save",
    Description = "Puts the previous config back",
    Callback = function()
        local ok, body = pcall(readfile, BACKUP)
        if not ok or type(body) ~= "string" or body == "" then
            notify("No backup yet", "warn")
            return
        end
        if S.dirty then notify("Save or discard your changes first", "warn") return end
        history_push(S.base or "")
        pcall(writefile, FILE, body)
        loadConfig()
        notify("Backup restored", "ok")
    end,
})

SecSafe:AddButton({
    Title = "Copy share code",
    Description = "RSC1 base64 of the saved config",
    Callback = function()
        if type(base64encode) ~= "function" then notify("base64 unavailable", "bad") return end
        local out = {}
        for l in ((S.base or "") .. "\n"):gmatch("(.-)\n") do
            l = trim(l)
            if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
        end
        local ok = pcall(setclipboard, "RSC1:" .. base64encode(table.concat(out, "\n")))
        notify(ok and "Share code copied" or "Clipboard unavailable", ok and "ok" or "bad")
    end,
})

SecSafe:AddButton({
    Title = "Reload config",
    Description = "Re-read rivals_config.lua from disk",
    Callback = function()
        loadConfig()
        refreshSkinSummary()
        notify("Config reloaded", "ok")
    end,
})

-- Settings ------------------------------------------------------------------

local SetTab = Win:AddTab({ Title = "Settings", Icon = "settings" })

local SecBehaviour = SetTab:AddSection("Behaviour", "toggle-left")

SecBehaviour:AddToggle("asc_autoapply", {
    Title = "Apply on join",
    Description = "Runs once per server, as soon as the weapon models load",
    Default = Cfg.autoapply,
    Callback = function(v) Cfg.autoapply = v saveSettings() end,
})

SecBehaviour:AddToggle("asc_safe", {
    Title = "Safe mode",
    Description = "Skins, wraps, finishers and charms only",
    Default = Cfg.safe,
    Callback = function(v) Cfg.safe = v saveSettings() end,
})

SecBehaviour:AddToggle("asc_strict", {
    Title = "Strict engine",
    Description = "Local engine file only, never downloads",
    Default = Cfg.strictEngine,
    Callback = function(v) Cfg.strictEngine = v saveSettings() end,
})

local SecPerf = SetTab:AddSection("Performance", "gauge")

SecPerf:AddToggle("asc_thumbs", {
    Title = "Thumbnails",
    Description = "Off saves bandwidth and memory",
    Default = Cfg.images,
    Callback = function(v)
        Cfg.images = v
        saveSettings()
        if not v then notify("Pictures off - cards show initials", "warn") end
    end,
})

local SecTheme = SetTab:AddSection("Look", "drop")

-- The library keys themes by display name and keeps them in Fluent.Themes, but
-- that table is built lazily, so the list is filtered against SetTheme itself.
local THEME_CANDIDATES = {
    "Deep Ocean", "Galaxy Purple", "Midnight Blue", "Neon Purple", "Neon Cyber",
    "Royal Blue", "Blood Red", "AMOLED", "Charcoal", "Ash Gray", "Pearl White", "RGB",
}
local themeList = {}
do
    local live = Fluent.Themes
    if type(live) == "table" and #live > 0 then
        for _, n in ipairs(live) do
            if type(n) == "string" and not table.find(themeList, n) then themeList[#themeList + 1] = n end
        end
    end
    for _, n in ipairs(THEME_CANDIDATES) do
        if not table.find(themeList, n) then themeList[#themeList + 1] = n end
    end
end

SecTheme:AddDropdown("asc_theme", {
    Title = "Theme",
    Description = "Applies to the window immediately",
    Values = themeList,
    Default = table.find(themeList, Cfg.theme) and Cfg.theme or themeList[1],
    Callback = function(name)
        local ok = pcall(function() Fluent:SetTheme(name) end)
        if ok then
            Cfg.theme = name
            saveSettings()
        else
            notify("That theme did not load", "bad")
        end
    end,
})

SecTheme:AddParagraph(nil, {
    Title = "Window key",
    Content = "Right Shift shows and hides the window.",
})

local SecMisc = SetTab:AddSection("Maintenance", "wrench")

SecMisc:AddButton({
    Title = "Reload lists",
    Description = "Download the weapon and skin list again",
    Callback = function()
        notify("Reloading lists...", "warn")
        loadCatalog(function(ok)
            notify(ok and (#Cat.weapons .. " weapons loaded") or "The list did not download",
                   ok and "ok" or "bad")
            if ok then
                pcall(function() weaponDrop:SetValues(weaponsInSlot(slotDrop.Value or "Primary")) end)
                refreshSkinSummary()
            end
        end)
    end,
})

SecMisc:AddButton({
    Title = "Unload",
    Description = "Shut ASCENDANT down",
    Callback = function()
        if type(_G.__ASCENDANT) == "table" and _G.__ASCENDANT.stop then
            _G.__ASCENDANT.stop()
        end
    end,
})

-- first load ----------------------------------------------------------------

loadCatalog(function(ok)
    if not ok then return end
    pcall(function()
        weaponDrop:SetValues(weaponsInSlot(slotDrop.Value or "Primary"))
        if S.weapon then weaponDrop:SetValue(S.weapon) end
    end)
    refreshSkinSummary()
    local weapons, skins = catalogTotals()
    notify(weapons .. " weapons, " .. skins .. " skins", "ok")
end)

task.spawn(function()
    while _G.__ASCENDANT_TOKEN == TOKEN do
        if Cfg.autoapply and not Busy.on and not upstreamBusy() then
            local ctx = applyContext()
            if ctx and _G.__RivalsMergedAuto ~= ctx.key then
                _G.__RivalsMergedAuto = ctx.key
                local crashed = crashedStep()
                if crashed then
                    Cfg.safe = true
                    saveSettings()
                    notify("Last run stopped at " .. crashed:sub(1, 40) .. " - skins only", "warn")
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
    if _G.__ASCENDANT_TOKEN == TOKEN then _G.__ASCENDANT_TOKEN = nil end
    pcall(closePicker)
    pcall(function() Fluent:Destroy() end)
    print("[ASCENDANT] unloaded")
end

_G.__ASCENDANT = {
    stop = stop,
    state = S,
    version = VERSION,
    config = FILE,
    apply = function() doApply(false) end,
    panic = function() doApply(true) end,
    reload = loadConfig,
    catalog = loadCatalog,
    ui = Fluent,
}

setStatus(true, "Ready - %d config lines", #S.lines)
notify("Loaded. Right Shift shows and hides the window.", "ok")
print("[ASCENDANT " .. VERSION .. "] ready")
