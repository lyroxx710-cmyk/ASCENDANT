-- ASCENDANT -- RIVALS cosmetics
-- v2.0.0
--
-- Chrome drawn by Orvion (Instance-based, so the window is real UI: UICorner,
-- UIStroke, UIGradient, tweened). The skin picker is our own ScreenGui,
-- because no library ships a grid of thumbnails, and a skin changer without
-- pictures is a list of names.
--
-- Requires an executor that can run Orvion: Instance.new, gethui, and
-- getcustomasset for the thumbnails. Without getcustomasset the grid still
-- works, showing the skin's initial instead of its picture.

local VERSION   = "2.0.0"
local FILE      = "rivals_config.lua"
local BACKUP    = "rivals_config.backup.lua"
local SETTINGS  = "ascendant_settings.txt"
local HISTORY   = "ascendant_history.txt"
local CRUMB     = "ascendant_crash.txt"
local PINFILE   = "ascendant_engine_pin.txt"
local IMGDIR    = "ascendant_img"
local RIVALS_ID = 6035872082

local UI_URLS = {
    "https://raw.githubusercontent.com/KnullXDgt/Orvion-UI-Library/main/source.luau",
    "https://raw.githubusercontent.com/KnullXDgt/Orvion-UI-Library/main/main.lua",
}

local ENGINE_FILES = {
    "RivalsSkinSwapper.lua",
    "workspace/RivalsSkinSwapper.lua",
    "scripts/RivalsSkinSwapper.lua",
}
local ENGINE_URLS = {
    "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/engine/main.lua",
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

local function setStatus(ok, fmt, ...)
    local good, msg = pcall(string.format, fmt, ...)
    if not good then msg = tostring(fmt) end
    S.ok, S.status = ok and true or false, tostring(msg)
    log("%s", S.status)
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
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, "Config changed outside this window - reload first")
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
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "toggle=%d\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nimages=%d\n",
        Cfg.toggle, Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0, Cfg.images and 1 or 0))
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
-- look
-- ---------------------------------------------------------------------------

local P = {
    bg      = Color3.fromRGB(12, 13, 17),
    panel   = Color3.fromRGB(20, 22, 28),
    card    = Color3.fromRGB(27, 30, 38),
    hover   = Color3.fromRGB(36, 40, 51),
    line    = Color3.fromRGB(42, 47, 58),
    text    = Color3.fromRGB(236, 239, 245),
    dim     = Color3.fromRGB(148, 156, 174),
    faint   = Color3.fromRGB(94, 102, 122),
    accent  = Color3.fromRGB(108, 156, 255),
    good    = Color3.fromRGB(80, 214, 130),
    bad     = Color3.fromRGB(244, 108, 108),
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
local function label(parent, txt, size, color, bold, x, y)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Font = bold and FONTB or FONT
    l.Text = txt
    l.TextSize = size or 13
    l.TextColor3 = color or P.text
    setp(l, "TextXAlignment", Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left)
    setp(l, "TextYAlignment", Enum and Enum.TextYAlignment and Enum.TextYAlignment.Center)
    l.Size = UDim2.new(1, -(x or 0), 0, y or 18)
    setp(l, "TextTruncate", Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
    l.Parent = parent
    return l
end

-- ---------------------------------------------------------------------------
-- the skin picker: our own ScreenGui, opened from the window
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

local function buildCards(grid, items, chosen, onPick)
    for _, child in ipairs(grid:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for _, it in ipairs(items) do
        local card = Instance.new("Frame")
        card.Size = UDim2.fromOffset(124, 144)
        card.BackgroundColor3 = (it.name == chosen) and P.hover or P.card
        card.BorderSizePixel = 0
        card.Parent = grid
        corner(card, 9)
        stroke(card, (it.name == chosen) and P.accent or P.line, (it.name == chosen) and 2 or 1)

        local pic = Instance.new("ImageLabel")
        pic.Size = UDim2.new(1, -16, 0, 96)
        pic.Position = UDim2.fromOffset(8, 8)
        pic.BackgroundColor3 = P.bg
        pic.BorderSizePixel = 0
        setp(pic, "ScaleType", Enum and Enum.ScaleType and Enum.ScaleType.Fit)
        pic.Image = thumbFor(it.src) or ""
        pic.Parent = card
        corner(pic, 6)

        if pic.Image == "" then
            local letter = Instance.new("TextLabel")
            letter.BackgroundTransparency = 1
            letter.Font = FONTB
            letter.Text = string.sub(it.name, 1, 1)
            letter.TextSize = 30
            letter.TextColor3 = P.faint
            letter.Size = UDim2.fromScale(1, 1)
            letter.Parent = pic
        end

        local nm = Instance.new("TextLabel")
        nm.BackgroundTransparency = 1
        nm.Font = FONT
        nm.Text = it.name
        nm.TextSize = 12
        nm.TextColor3 = (it.name == chosen) and P.text or P.dim
        setp(nm, "TextTruncate", Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
        nm.Size = UDim2.new(1, -16, 0, 16)
        nm.Position = UDim2.new(0, 8, 0, 108)
        nm.Parent = card

        if it.rarity then
            local r = Instance.new("TextLabel")
            r.BackgroundTransparency = 1
            r.Font = FONT
            r.Text = it.rarity
            r.TextSize = 10
            r.TextColor3 = P.faint
            setp(r, "TextTruncate", Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
            r.Size = UDim2.new(1, -16, 0, 14)
            r.Position = UDim2.new(0, 8, 0, 124)
            r.Parent = card
        end

        local btn = Instance.new("TextButton")
        btn.BackgroundTransparency = 1
        btn.Text = ""
        btn.Size = UDim2.fromScale(1, 1)
        btn.Parent = card
        btn.MouseButton1Click:Connect(function()
            if onPick then onPick(it) end
        end)
    end
end

local function openPicker(title, items, chosen, onPick)
    closePicker()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AscendantPicker"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    local parent = (type(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    gui.Parent = parent
    Picker.gui, Picker.open = gui, true

    local shade = Instance.new("TextButton")
    shade.BackgroundColor3 = Color3.new(0, 0, 0)
    shade.BackgroundTransparency = 0.45
    shade.BorderSizePixel = 0
    shade.Text = ""
    shade.Size = UDim2.fromScale(1, 1)
    shade.Parent = gui
    shade.MouseButton1Click:Connect(closePicker)

    local win = Instance.new("Frame")
    win.Size = UDim2.fromOffset(760, 520)
    win.Position = UDim2.fromScale(0.5, 0.5)
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.BackgroundColor3 = P.panel
    win.BorderSizePixel = 0
    win.Parent = gui
    corner(win, 14)
    stroke(win, P.line, 1)

    local head = Instance.new("Frame")
    head.BackgroundTransparency = 1
    head.Size = UDim2.new(1, -40, 0, 44)
    head.Position = UDim2.fromOffset(20, 12)
    head.Parent = win
    label(head, title, 16, P.text, true, 0, 26)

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
    search.Size = UDim2.fromOffset(220, 32)
    search.Position = UDim2.new(1, -240, 0, 18)
    search.Parent = head
    corner(search, 7)
    stroke(search, P.line, 1)
    padding(search, 8)

    local close = Instance.new("TextButton")
    close.BackgroundColor3 = P.card
    close.BorderSizePixel = 0
    close.Font = FONTB
    close.Text = "x"
    close.TextColor3 = P.dim
    close.TextSize = 14
    close.Size = UDim2.fromOffset(28, 28)
    close.Position = UDim2.new(1, -60, 0, 19)
    close.Parent = head
    corner(close, 6)
    close.MouseButton1Click:Connect(closePicker)

    local scroll = Instance.new("ScrollingFrame")
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = P.line
    scroll.CanvasSize = UDim2.new()
    setp(scroll, "AutomaticCanvasSize", Enum and Enum.AutomaticSize and Enum.AutomaticSize.Y)
    scroll.Size = UDim2.new(1, -40, 1, -84)
    scroll.Position = UDim2.fromOffset(20, 64)
    scroll.Parent = win

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.fromOffset(124, 144)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    setp(grid, "SortOrder", Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder)
    grid.Parent = scroll

    local pool = items
    buildCards(scroll, pool, chosen, function(it)
        if onPick then onPick(it) end
        closePicker()
    end)

    search:GetPropertyChangedSignal("Text"):Connect(function()
        local q = string.lower(search.Text)
        local filtered = {}
        for _, it in ipairs(items) do
            if q == "" or string.find(string.lower(it.name), q, 1, true) then
                filtered[#filtered + 1] = it
            end
        end
        buildCards(scroll, filtered, chosen, function(it)
            if onPick then onPick(it) end
            closePicker()
        end)
    end)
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
    local out = {}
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
-- UI
-- ---------------------------------------------------------------------------

local UI = nil

-- Each step reports what it actually got, so a failure here names itself
-- instead of ending in "nil".
local function boot()
    local body, used
    for _, url in ipairs(UI_URLS) do
        local ok, got = pcall(function() return game:HttpGet(url) end)
        if ok and type(got) == "string" and #got > 2000 then
            body, used = got, url
            break
        end
    end
    if not body then
        warn("[ASCENDANT] UI download failed on all " .. #UI_URLS .. " paths")
        return false
    end
    warn("[ASCENDANT] UI source: " .. #body .. " bytes from " .. used)

    local fn, cerr = loadstring(body)
    if type(fn) ~= "function" then
        warn("[ASCENDANT] UI did not compile: " .. tostring(cerr))
        local head = body:sub(1, 80):gsub("%s+", " ")
        warn("[ASCENDANT] source starts with: " .. head)
        return false
    end
    local ok, res = pcall(fn)
    if not ok then
        warn("[ASCENDANT] UI errored while running: " .. tostring(res))
        return false
    end
    if type(res) ~= "table" then
        warn("[ASCENDANT] UI returned " .. type(res) .. ", expected a table")
        return false
    end
    UI = res
    return true
end

if typeof(notify) == "function" then
    pcall(notify, "ASCENDANT loading - join RIVALS first", "ASCENDANT", 5)
end

pcall(loadSettings)
pcall(loadConfig)

if not boot() then
    return
end

local Window = UI:CreateWindow({
    Title = "ASCENDANT",
    Center = true,
    Draggable = true,
    Resizable = true,
    ToggleButton = true,
    ConfigFolder = "ASCENDANT",
})

local function toast(msg, kind)
    local ok = pcall(function()
        UI:Notify({
            Title = kind == "bad" and "ASCENDANT - error" or "ASCENDANT",
            Content = tostring(msg),
            Delay = kind == "bad" and 5 or 3,
            Color = kind == "bad" and P.bad or (kind == "warn" and Color3.fromRGB(250, 204, 21) or P.good),
        })
    end)
    if not ok then
        setStatus(kind ~= "bad", "%s", tostring(msg))
    end
end

local function doApply(panic)
    task.spawn(function()
        local ok, err = pcall(applyConfig, panic, toast)
        if not ok then
            setStatus(false, "%s", tostring(err))
            toast(tostring(err), "bad")
        end
    end)
end

-- Skins ---------------------------------------------------------------------

local SkinTab = Window:CreateTab("Skins")

if SkinTab.CreateSection then SkinTab:CreateSection("Weapon") end
local weaponHolder = {}
local currentSlot = "Primary"
local weaponList = weaponsInSlot(currentSlot)

local weaponDrop
weaponDrop = Window:AddDropdown(SkinTab, "Weapon", "Pick the weapon whose skin you want to change", weaponList, false, S.weapon or weaponList[1], function(value)
    S.weapon = value
end)

local slotDrop = Window:AddDropdown(SkinTab, "Slot", "Group the weapon list by loadout slot", SLOT_ORDER, false, currentSlot, function(value)
    currentSlot = value
    if weaponDrop and weaponDrop.Update then
        pcall(function() weaponDrop:Update(weaponsInSlot(value)) end)
    end
end)

Window:AddButton(SkinTab, "Choose skin", "Opens the grid with pictures", function()
    if not S.weapon then return end
    if not Cat.loaded then toast("Lists still loading", "warn") return end
    openPicker(S.when or ("Skin for " .. S.weapon), skinItems(S.weapon), currentSkin(S.weapon), function(it)
        guarded(function() setMapping("skins", S.weapon, it.name) end, it.name)
        toast(S.weapon .. " -> " .. it.name, "ok")
    end)
end)

Window:AddButton(SkinTab, "Default skin", "Back to the game's own model for this weapon", function()
    if not S.weapon then return end
    guarded(function() setMapping("skins", S.weapon, nil) end, S.weapon)
    toast(S.weapon .. " restored", "ok")
end)

Window:AddButton(SkinTab, "Show setup", "What is set right now", function()
    local n = 0
    local parts = {}
    for w, v in pairs(S.values.skins or {}) do
        n = n + 1
        if n <= 6 then parts[#parts + 1] = w .. "=" .. v end
    end
    toast(n == 0 and "Nothing set yet" or (n .. " weapons: " .. table.concat(parts, ", ")), "ok")
end)

-- Cosmetics -----------------------------------------------------------------

local CosTab = Window:CreateTab("Cosmetics")
Window:AddParagraph(CosTab, "Wraps, finishers and charms",
    "Pick one you own, then what it should look like. Saved as Owned=Target.")

Window:AddButton(CosTab, "Choose wrap", "Wraps you own", function()
    local names = {}
    for n in pairs(S.values.wraps or {}) do names[#names + 1] = n end
    table.sort(names)
    if #names == 0 then toast("No wraps set - add one from the config first", "warn") return end
    openPicker("Wrap", (function()
        local out = {}
        for _, n in ipairs(names) do out[#out + 1] = {name = n} end
        return out
    end)(), nil, function(it)
        toast("Selected " .. it.name, "ok")
    end)
end)

-- Extras --------------------------------------------------------------------

local ExTab = Window:CreateTab("Extras")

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

for _, e in ipairs(EXTRAS) do
    Window:AddDropdown(ExTab, e.label, "Writes [" .. e.section .. "] " .. e.key, e.options, false,
        (S.values[e.section] or {})[e.key] or e.options[1], function(choice)
            local v = choice
            if e.values then
                local idx = 1
                for i, o in ipairs(e.options) do if o == choice then idx = i end end
                v = e.values[idx]
            elseif choice == "(game)" or choice == "game's" then
                v = nil
            end
            guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, choice)
            toast(e.label .. ": " .. choice, "ok")
        end)
end

Window:AddColorPicker(ExTab, "Tracer colour", "Hex for [Tracers] Color", Color3.fromRGB(255, 102, 204), function(c)
    local hex = string.lower(c:ToHex())
    guarded(function() setMapping("tracers", "Color", hex) end, hex)
    toast("Tracers #" .. hex, "ok")
end)

Window:AddInput(ExTab, "Hit sound", "Asset id for [Sounds] Hit", "e.g. 13110130082", function(v)
    v = tostring(v or ""):gsub("%D", "")
    if v ~= "" then
        guarded(function() setMapping("sounds", "Hit", v) end, v)
        toast("Hit sound " .. v, "ok")
    end
end)

-- Library -------------------------------------------------------------------

local LibTab = Window:CreateTab("Library")

Window:AddButton(LibTab, "Save config", "Write rivals_config.lua", function()
    if saveConfig() then toast("Config written", "ok") else toast(S.status, "bad") end
end)

Window:AddButton(LibTab, "Apply", "Run the engine with the saved config", function()
    doApply(false)
end)

Window:AddButton(LibTab, "Restore game look", "Runs the engine on an empty config", function()
    doApply(true)
end)

Window:AddButton(LibTab, "Undo last save", "Puts the previous config back", function()
    local ok, body = pcall(readfile, BACKUP)
    if not ok or type(body) ~= "string" or body == "" then
        toast("No backup yet", "warn")
        return
    end
    if S.dirty then toast("Save or discard your changes first", "warn") return end
    history_push(S.base or "")
    pcall(writefile, FILE, body)
    loadConfig()
    toast("Backup restored", "ok")
end)

Window:AddButton(LibTab, "Copy share code", "RSC1 base64 of the saved config", function()
    if type(base64encode) ~= "function" then toast("base64 unavailable", "bad") return end
    local out = {}
    for l in ((S.base or "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok = pcall(setclipboard, "RSC1:" .. base64encode(table.concat(out, "\n")))
    toast(ok and "Share code copied" or "Clipboard unavailable", ok and "ok" or "bad")
end)

Window:AddParagraph(LibTab, "Status", "The engine line below is the last result.")

-- Settings ------------------------------------------------------------------

local SetTab = Window:CreateTab("Settings")

Window:AddToggle(SetTab, "Auto-apply on join", "Runs once per server when the weapons load", Cfg.autoapply, function(v)
    Cfg.autoapply = v
    saveSettings()
end)

Window:AddToggle(SetTab, "Safe mode", "Skins, wraps, finishers and charms only", Cfg.safe, function(v)
    Cfg.safe = v
    saveSettings()
end)

Window:AddToggle(SetTab, "Strict engine", "Local engine file only, never downloads", Cfg.strictEngine, function(v)
    Cfg.strictEngine = v
    saveSettings()
end)

Window:AddToggle(SetTab, "Thumbnails", "Off saves bandwidth and memory", Cfg.images, function(v)
    Cfg.images = v
    saveSettings()
end)

pcall(function()
    local kc = Enum and Enum.KeyCode and Enum.KeyCode.RightShift
    Window:AddKeybind(SetTab, "Show / hide", "Toggles the window", kc, function() end)
end)

Window:AddButton(SetTab, "Reload lists", "Download the weapon and skin list again", function()
    toast("Reloading lists...", "ok")
    loadCatalog(function(ok2) toast(ok2 and "Lists loaded" or "Lists failed", ok2 and "ok" or "bad") end)
end)

Window:AddButton(SetTab, "Reload config", "Re-read rivals_config.lua", function()
    loadConfig()
    toast("Config reloaded", "ok")
end)

Window:AddButton(SetTab, "Unload", "Shut ASCENDANT down", function()
    if type(_G.__ASCENDANT) == "table" and _G.__ASCENDANT.stop then
        _G.__ASCENDANT.stop()
    end
end)

-- first load ----------------------------------------------------------------

loadCatalog(function(ok)
    if ok then toast(#Cat.weapons .. " weapons, " .. #Cat.skins .. " skins", "ok") end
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
                    toast("Last run stopped at " .. crashed:sub(1, 40) .. " - skins only", "warn")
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
    pcall(function() if UI and UI.Destroy then UI:Destroy() end end)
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
}

setStatus(true, "Ready - %d config lines", #S.lines)
toast("Loaded. Right Shift toggles the window.", "ok")
print("[ASCENDANT " .. VERSION .. "] ready")
