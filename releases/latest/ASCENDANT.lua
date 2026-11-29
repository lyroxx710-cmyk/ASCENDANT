-- built 2026-11-29 01:15 | key 52
__Q=52
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end












local VERSION   = __z("\006\026\004\026\004")
local FILE      = __z("\070\093\066\085\088\071\107\087\091\090\082\093\083\026\088\065\085")
local BACKUP    = __z("\070\093\066\085\088\071\107\087\091\090\082\093\083\026\086\085\087\095\065\068\026\088\065\085")
local SETTINGS  = __z("\085\071\087\081\090\080\085\090\064\107\071\081\064\064\093\090\083\071\026\064\076\064")
local HISTORY   = __z("\085\071\087\081\090\080\085\090\064\107\092\093\071\064\091\070\077\026\064\076\064")
local CRUMB     = __z("\085\071\087\081\090\080\085\090\064\107\087\070\085\071\092\026\064\076\064")
local PINFILE   = __z("\085\071\087\081\090\080\085\090\064\107\081\090\083\093\090\081\107\068\093\090\026\064\076\064")
local IMGDIR    = __z("\085\071\087\081\090\080\085\090\064\107\093\089\083")
local RIVALS_ID = 6035872082

local UI_URL = __z("\092\064\064\068\071\014\027\027\070\085\067\026\083\093\064\092\065\086\065\071\081\070\087\091\090\064\081\090\064\026\087\091\089\027\127\090\065\088\088\108\112\083\064\027\123\070\066\093\091\090\025\097\125\025\120\093\086\070\085\070\077\027\089\085\093\090\027\071\091\065\070\087\081\026\088\065\085\065")

local ENGINE_FILES = {
    __z("\102\093\066\085\088\071\103\095\093\090\103\067\085\068\068\081\070\026\088\065\085"),
    __z("\067\091\070\095\071\068\085\087\081\027\102\093\066\085\088\071\103\095\093\090\103\067\085\068\068\081\070\026\088\065\085"),
    __z("\071\087\070\093\068\064\071\027\102\093\066\085\088\071\103\095\093\090\103\067\085\068\068\081\070\026\088\065\085"),
}
local ENGINE_URLS = {
    __z("\092\064\064\068\071\014\027\027\070\085\067\026\083\093\064\092\065\086\065\071\081\070\087\091\090\064\081\090\064\026\087\091\089\027\088\077\070\091\076\076\003\005\004\025\087\089\077\095\027\117\103\119\113\122\112\117\122\096\027\089\085\093\090\027\081\090\083\093\090\081\027\089\085\093\090\026\088\065\085"),
    __z("\092\064\064\068\071\014\027\027\070\085\067\026\083\093\064\092\065\086\065\071\081\070\087\091\090\064\081\090\064\026\087\091\089\027\088\077\070\091\076\076\003\005\004\025\087\089\077\095\027\100\102\125\103\121\025\102\125\098\117\120\103\027\089\085\093\090\027\081\090\083\093\090\081\027\089\085\093\090\026\088\065\085"),
}
local ENGINE_CRC = __z("\002\000\007\006\086\006\082\005")
local SITE       = __z("\092\064\064\068\071\014\027\027\089\085\070\064\093\090\093\095\085\067\071\026\083\093\064\092\065\086\026\093\091\027\070\093\066\085\088\071\025\071\095\093\090\071\027")

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\117\071\071\085\065\088\064\020\102\093\082\088\081"),"Bow",__z("\118\065\070\071\064\020\102\093\082\088\081"),__z("\119\070\091\071\071\086\091\067"),__z("\112\093\071\064\091\070\064\093\091\090"),__z("\113\090\081\070\083\077\020\102\093\082\088\081"),__z("\114\088\085\089\081\064\092\070\091\067\081\070"),
        __z("\115\070\081\090\085\080\081\020\120\085\065\090\087\092\081\070"),__z("\115\065\090\086\088\085\080\081"),__z("\121\093\090\093\083\065\090"),__z("\100\085\093\090\064\086\085\088\088\020\115\065\090"),__z("\100\081\070\089\085\082\070\091\071\064"),"RPG",__z("\103\092\091\064\083\065\090"),__z("\103\090\093\068\081\070"),__z("\099\093\088\080\087\085\064")},
    Secondary = {__z("\112\085\083\083\081\070\071"),__z("\113\090\081\070\083\077\020\100\093\071\064\091\088\071"),__z("\113\076\091\083\065\090"),__z("\114\088\085\070\081\020\115\065\090"),__z("\124\085\090\080\083\065\090"),__z("\102\081\066\091\088\066\081\070"),__z("\103\092\091\070\064\077"),__z("\103\088\093\090\083\071\092\091\064"),
        __z("\103\068\070\085\077"),"Uzi",__z("\099\085\070\068\081\070")},
    Melee = {__z("\118\085\064\064\088\081\020\117\076\081"),__z("\119\092\085\093\090\071\085\067"),__z("\114\093\071\064\071"),__z("\127\085\064\085\090\085"),__z("\127\090\093\082\081"),__z("\121\085\065\088"),__z("\102\093\091\064\020\103\092\093\081\088\080"),__z("\103\087\077\064\092\081"),__z("\103\068\081\085\070"),__z("\096\070\091\067\081\088")},
    Utility = {__z("\114\088\085\071\092\086\085\090\083"),__z("\114\070\081\081\078\081\020\102\085\077"),__z("\115\070\085\068\068\088\081\070"),__z("\115\070\081\090\085\080\081"),__z("\126\065\089\068\020\100\085\080"),__z("\121\081\080\095\093\064"),__z("\121\091\088\091\064\091\066"),__z("\103\085\064\087\092\081\088"),
        __z("\103\089\091\095\081\020\115\070\081\090\085\080\081"),__z("\103\065\086\071\068\085\087\081\020\096\070\093\068\089\093\090\081"),__z("\099\085\070\020\124\091\070\090"),__z("\099\085\070\068\071\064\091\090\081")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER = {__z("\100\070\093\089\085\070\077"),__z("\103\081\087\091\090\080\085\070\077"),__z("\121\081\088\081\081"),__z("\097\064\093\088\093\064\077"),__z("\123\064\092\081\070")}

local KEY_NAMES = {
    [0x08]=__z("\118\085\087\095\071\068\085\087\081"),[0x09]="Tab",[0x0D]=__z("\113\090\064\081\070"),[0x14]=__z("\119\085\068\071\120\091\087\095"),[0x20]=__z("\103\068\085\087\081"),
    [0x21]=__z("\100\085\083\081\097\068"),[0x22]=__z("\100\085\083\081\112\091\067\090"),[0x23]="End",[0x24]=__z("\124\091\089\081"),[0x25]=__z("\120\081\082\064"),[0x26]="Up",
    [0x27]=__z("\102\093\083\092\064"),[0x28]=__z("\112\091\067\090"),[0x2D]=__z("\125\090\071\081\070\064"),[0x2E]=__z("\112\081\088\081\064\081"),[0xA0]=__z("\120\103\092\093\082\064"),
    [0xA1]=__z("\102\103\092\093\082\064"),[0xA2]=__z("\120\119\064\070\088"),[0xA3]=__z("\102\119\064\070\088"),[0xA4]=__z("\120\117\088\064"),[0xA5]=__z("\102\117\088\064"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\127\081\077\020") .. tostring(vk)) end

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ASCENDANT) == __z("\064\085\086\088\081") and type(_G.__ASCENDANT.stop) == __z("\082\065\090\087\064\093\091\090") then
    pcall(_G.__ASCENDANT.stop)
end
local TOKEN = {}
_G.__ASCENDANT_TOKEN = TOKEN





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
local function trim(s) return (tostring(s or ""):match(__z("\106\017\071\030\028\026\025\029\017\071\030\016"))) end
local function heading(l)
    local h = l:match(__z("\106\017\071\030\017\111\017\071\030\028\026\025\029\017\071\030\017\105\017\071\030\016"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end
local function kv(l)
    if l:match(__z("\106\017\071\030\017\025\017\025")) then return nil end
    local k, v = l:match(__z("\106\017\071\030\028\111\106\009\105\025\029\017\071\030\009\017\071\030\028\026\025\029\017\071\030\016"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end
local function swapline(l)
    local w, o, t = l:match(__z("\106\017\071\030\028\111\106\072\105\025\029\017\071\030\072\017\071\030\028\111\106\010\105\025\029\017\071\030\010\017\071\030\028\026\025\029\017\071\030\016"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end





local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\103\064\085\070\064\093\090\083"), ok = true,
    weapon = nil, mode = __z("\102\081\068\088\085\087\081"),
    swapOwned = {},
    cosKind = __z("\067\070\085\068\071"),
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
    local sec = __z("\071\095\093\090\071")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\071\095\093\090\071") and swapline(l) then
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
    if type(raw) ~= __z("\071\064\070\093\090\083") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\071\095\093\090\071"), false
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
        if section == __z("\071\095\093\090\071") then
            at = 1
        else
            cur = __z("\071\095\093\090\071")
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
    local out, sec, last = {}, __z("\071\095\093\090\071"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\071\095\093\090\071") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\071\095\093\090\071") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\071\095\093\090\071"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\020\025\010\020") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\071\095\093\090\071") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\080\081\082\085\065\088\064") and low ~= __z("\071\064\085\090\080\085\070\080") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\082\093\090\093\071\092\081\070\071") or sec == __z("\087\092\085\070\089\071") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\087\092\085\070\089\071")) and (v:match(__z("\106\028\103\081\085\071\091\090\020\017\080\031\029\017\071")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\103\085\089\081\020\088\091\091\095\020\091\090\020\064\067\091\020\088\093\090\081\071\024\020\064\092\081\020\081\090\083\093\090\081\020\071\095\093\068\071\020\064\092\081\089\014\020") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\017\071\020\085\088\070\081\085\080\077\020\065\071\081\080\020\086\077\020\085\090\091\064\092\081\070\020\088\093\090\081"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\102\081\088\091\085\080\020\064\092\081\020\087\091\090\082\093\083\020\086\081\082\091\070\081\020\071\085\066\093\090\083"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\119\091\090\082\093\083\020\087\092\085\090\083\081\080\020\091\065\064\071\093\080\081\020\064\092\093\071\020\067\093\090\080\091\067\020\025\020\070\081\088\091\085\080\020\082\093\070\071\064"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\071\064\070\093\090\083") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\118\085\087\095\065\068\020\082\085\093\088\081\080\020\025\020\090\091\064\092\093\090\083\020\067\070\093\064\064\081\090"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\071\064\070\093\090\083") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\099\070\093\064\081\020\080\093\080\020\090\091\064\020\066\081\070\093\082\077\020\025\020\070\091\088\088\081\080\020\086\085\087\095"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {SEP = __z("\025\025\116\116\020"), max = 10}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\071\064\070\093\090\083") then return out end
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
    if type(body) ~= __z("\071\064\070\093\090\083") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\017\109\025\017\089\025\017\080\020\017\124\014\017\121"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\081\085\070\088\093\081\070"), text = body})
    local out = {}
    for i = 1, math.min(#list, H.max) do
        out[#out + 1] = H.SEP .. list[i].stamp .. "\n" .. list[i].text:gsub("\n+$", "")
    end
    pcall(writefile, HISTORY, table.concat(out, "\n") .. "\n")
end





local Cfg = {
    toggle = 0xA1, autoapply = true, safe = false,
    strictEngine = false, notify = true, images = true,
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= __z("\071\064\070\093\090\083") then return false end
    local v = tonumber(body:match(__z("\064\091\083\083\088\081\017\071\030\009\017\071\030\028\017\025\011\017\080\031\029")))
    if v and KEY_NAMES[v] then Cfg.toggle = v end
    Cfg.autoapply    = body:match(__z("\085\065\064\091\085\068\068\088\077\017\071\030\009\017\071\030\005")) == "1"
    Cfg.safe         = body:match(__z("\071\085\082\081\017\071\030\009\017\071\030\005")) == "1"
    Cfg.strictEngine = body:match(__z("\071\064\070\093\087\064\081\090\083\093\090\081\017\071\030\009\017\071\030\005")) == "1"
    Cfg.notify       = body:match(__z("\090\091\064\093\082\077\017\071\030\009\017\071\030\004")) ~= "0"
    Cfg.images       = body:match(__z("\093\089\085\083\081\071\017\071\030\009\017\071\030\004")) ~= "0"
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "toggle=%d\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nimages=%d\n",
        Cfg.toggle, Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0, Cfg.images and 1 or 0))
end





local function crumb(step)
    pcall(function()
        local ok, body = pcall(readfile, CRUMB)
        local t = {}
        if ok and type(body) == __z("\071\064\070\093\090\083") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\017\089\025\017\080\020\017\124\014\017\121\014\017\103"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        writefile(CRUMB, table.concat(t, "\n", math.max(1, #t - 299)) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\071\064\070\093\090\083") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\070\065\090\014\020\028\026\030\029\016"))
        if step == __z("\071\064\085\070\064") then
            started, last = true, nil
        elseif step == __z("\080\091\090\081") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\071\064\085\070\064\093\090\083")) or nil
end





local b32 = rawget(_G, __z("\086\093\064\007\006"))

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

local function hex8(n) return n and string.format(__z("\017\004\012\076"), n) or __z("\011\011\011\011\011\011\011\011") end

local function fetch(url)
    if type(httpget) == __z("\082\065\090\087\064\093\091\090") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\071\064\070\093\090\083") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\071\064\070\093\090\083") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\071\064\070\093\090\083") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\088\091\087\085\088\020") .. path end
    if Cfg.strictEngine then
        return nil, __z("\090\091\020\088\091\087\085\088\020\081\090\083\093\090\081\020\082\093\088\081\020\028\071\064\070\093\087\064\020\081\090\083\093\090\081\020\093\071\020\091\090\029")
    end
    for _, url in ipairs(ENGINE_URLS) do
        body = fetch(url)
        if body and #body > 1000 then break end
        body = nil
    end
    if not body then
        return nil, __z("\081\090\083\093\090\081\020\080\091\067\090\088\091\085\080\020\082\085\093\088\081\080\020\025\020\087\092\081\087\095\081\080\020") .. #ENGINE_URLS .. __z("\020\068\085\064\092\071")
    end
    local got = crc32(body)
    if not got then return body, __z("\081\090\083\093\090\081\024\020\087\070\087\020\065\090\085\066\085\093\088\085\086\088\081") end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, __z("\081\090\083\093\090\081\020\119\102\119\020\089\093\071\089\085\064\087\092\014\020\081\076\068\081\087\064\081\080\020") .. ENGINE_CRC .. __z("\024\020\083\091\064\020") .. got
        end
        return body, __z("\081\090\083\093\090\081\020") .. got
    end
    return body, __z("\081\090\083\093\090\081\020\065\090\068\093\090\090\081\080")
end

local function weaponsFolder()
    local lp = game:GetService(__z("\100\088\085\077\081\070\071")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\100\088\085\077\081\070\103\087\070\093\068\064\071"))
    local a = ps and ps:FindFirstChild(__z("\117\071\071\081\064\071"))
    local vm = a and a:FindFirstChild(__z("\098\093\081\067\121\091\080\081\088\071"))
    return vm and vm:FindFirstChild(__z("\099\081\085\068\091\090\071"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\071\064\070\093\090\083") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\090\065\089\086\081\070") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\093\080\088\081")}

local function applyConfig(panic, notifyFn)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\126\091\093\090\020\085\020\089\085\064\087\092\020\085\090\080\020\088\081\064\020\064\092\081\020\067\081\085\068\091\090\020\089\091\080\081\088\071\020\088\091\085\080"))
        if notifyFn then notifyFn(__z("\126\091\093\090\020\085\020\089\085\064\087\092\020\082\093\070\071\064"), "bad") end
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\096\092\081\020\081\090\083\093\090\081\020\093\071\020\085\088\070\081\085\080\077\020\070\065\090\090\093\090\083"))
        if notifyFn then notifyFn(__z("\113\090\083\093\090\081\020\086\065\071\077"), __z("\067\085\070\090")) end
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
            if notifyFn then notifyFn(__z("\096\067\091\020\088\093\090\081\071\020\071\092\085\070\081\020\085\020\088\091\091\095"), "bad") end
            return false
        end
    end

    local body = panic and "-- panic\n" or text()
    _G.__RSC_SAFE = Cfg.safe or nil
    _G.__RSC_NOTIFY = Cfg.notify and "all" or "off"
    _G.__RSC_NOTIFY_STYLE = __z("\086\091\064\092")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\025\025\020\068\085\090\093\087") or nil
    _G.__RSC_PROGRESS = {0, __z("\103\064\085\070\064\093\090\083")}

    Busy.on, Busy.stage = true, __z("\068\070\081\068\085\070\093\090\083")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\082\065\090\087\064\093\091\090") then
            Busy.stage = __z("\080\081\088\064\085\020\085\068\068\088\077")
            crumb(__z("\070\065\090\014\020\080\081\088\064\085\020\085\068\068\088\077"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\117\068\068\088\093\081\080\020\087\092\085\090\083\081\071"))
        end

        crumb(__z("\070\065\090\014\020\071\064\085\070\064"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\088\091\085\080\093\090\083\020\081\090\083\093\090\081")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\082\065\090\087\064\093\091\090") then
            error(__z("\119\091\065\088\080\020\090\091\064\020\087\091\089\068\093\088\081\020\064\092\081\020\081\090\083\093\090\081\014\020") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\081\090\083\093\090\081\020\070\065\090\090\093\090\083")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\103\081\070\066\081\070\020\087\092\085\090\083\081\080\020\067\092\093\088\081\020\085\068\068\088\077\093\090\083\020\025\020\070\065\090\020\093\064\020\085\083\085\093\090"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\064\085\086\088\081") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\064\085\086\088\081") and #probs or 0
                Busy.stage = __z("\080\091\090\081")
                crumb(__z("\070\065\090\014\020\080\091\090\081"))
                return string.format(__z("\117\068\068\088\093\081\080\020\028\017\071\029\017\071"), label, n > 0 and (", " .. n .. __z("\020\067\085\070\090\093\090\083\028\071\029")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\096\092\081\020\081\090\083\093\090\081\020\080\093\080\020\090\091\064\020\082\093\090\093\071\092\020\067\093\064\092\093\090\020\005\001\004\071"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if notifyFn then notifyFn(tostring(note), "ok") end
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\071\064\070\093\090\083") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\065\090\095\090\091\067\090")
        crumb(__z("\070\065\090\014\020\082\085\093\088\081\080\020\085\064\020") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\017\071\020\082\085\093\088\081\080\020\025\020\017\071"), stage, tostring(note):sub(1, 140))
        if notifyFn then notifyFn(stage .. __z("\020\082\085\093\088\081\080"), "bad") end
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, order = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\124\064\064\068\103\081\070\066\093\087\081")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog(done)
    task.spawn(function()
        local body = fetch(SITE .. __z("\071\095\093\090\107\093\087\091\090\107\089\085\068\026\094\071\091\090"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\064\085\086\088\081") then
            setStatus(false, __z("\096\092\081\020\071\095\093\090\020\088\093\071\064\020\080\093\080\020\090\091\064\020\080\091\067\090\088\091\085\080"))
            if done then done(false) end
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\097\090\091\086\064\085\093\090\085\086\088\081") and type(list) == __z("\064\085\086\088\081") then
                local names, inf = {}, {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\071\064\070\093\090\083") and skin ~= __z("\103\064\085\090\080\085\070\080") and skin ~= __z("\112\081\082\085\065\088\064") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\064\085\086\088\081") and type(d.src) == __z("\071\064\070\093\090\083") then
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
        setStatus(true, __z("\017\080\020\067\081\085\068\091\090\071\024\020\017\080\020\071\095\093\090\071"), #weapons, n)
        if done then done(true) end
    end)
end





local Thumbs = {cache = {}, failed = {}}

local function slugPath(src)
    return IMGDIR .. "/" .. tostring(src):gsub(__z("\111\106\017\067\017\025\107\017\026\105"), "_")
end

local function thumbFor(src)
    if not src or not Cfg.images then return nil end
    if Thumbs.cache[src] then return Thumbs.cache[src] end
    if Thumbs.failed[src] then return nil end
    if type(getcustomasset) ~= __z("\082\065\090\087\064\093\091\090") then Thumbs.failed[src] = true return nil end
    local path = slugPath(src)
    if not (isfile(path) and #(readfile(path) or "") > 64) then
        local body = fetch(src:find(__z("\106\092\064\064\068\071\011\014\027\027")) and src or (SITE .. src))
        if type(body) ~= __z("\071\064\070\093\090\083") or body:sub(2, 4) ~= "PNG" then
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
    if not ok or type(id) ~= __z("\071\064\070\093\090\083") then
        Thumbs.failed[src] = true
        return nil
    end
    Thumbs.cache[src] = id
    return id
end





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
local FONT = Enum.Font.GothamMedium
local FONTB = Enum.Font.GothamBold

local function corner(parent, r)
    local c = Instance.new(__z("\097\125\119\091\070\090\081\070"))
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end
local function stroke(parent, color, thick, transparency)
    local s = Instance.new(__z("\097\125\103\064\070\091\095\081"))
    s.Color = color or P.line
    s.Thickness = thick or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end
local function padding(parent, n)
    local p = Instance.new(__z("\097\125\100\085\080\080\093\090\083"))
    p.PaddingLeft = UDim.new(0, n)
    p.PaddingRight = UDim.new(0, n)
    p.PaddingTop = UDim.new(0, n)
    p.PaddingBottom = UDim.new(0, n)
    p.Parent = parent
    return p
end
local function label(parent, txt, size, color, bold, x, y)
    local l = Instance.new(__z("\096\081\076\064\120\085\086\081\088"))
    l.BackgroundTransparency = 1
    l.Font = bold and FONTB or FONT
    l.Text = txt
    l.TextSize = size or 13
    l.TextColor3 = color or P.text
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Size = UDim2.new(1, -(x or 0), 0, y or 18)
    l.TextTruncate = Enum.TextTruncate.AtEnd
    l.Parent = parent
    return l
end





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
        if child:IsA(__z("\114\070\085\089\081")) then child:Destroy() end
    end
    for _, it in ipairs(items) do
        local card = Instance.new(__z("\114\070\085\089\081"))
        card.Size = UDim2.fromOffset(124, 144)
        card.BackgroundColor3 = (it.name == chosen) and P.hover or P.card
        card.BorderSizePixel = 0
        card.Parent = grid
        corner(card, 9)
        stroke(card, (it.name == chosen) and P.accent or P.line, (it.name == chosen) and 2 or 1)

        local pic = Instance.new(__z("\125\089\085\083\081\120\085\086\081\088"))
        pic.Size = UDim2.new(1, -16, 0, 96)
        pic.Position = UDim2.fromOffset(8, 8)
        pic.BackgroundColor3 = P.bg
        pic.BorderSizePixel = 0
        pic.ScaleType = Enum.ScaleType.Fit
        pic.Image = thumbFor(it.src) or ""
        pic.Parent = card
        corner(pic, 6)

        if pic.Image == "" then
            local letter = Instance.new(__z("\096\081\076\064\120\085\086\081\088"))
            letter.BackgroundTransparency = 1
            letter.Font = FONTB
            letter.Text = string.sub(it.name, 1, 1)
            letter.TextSize = 30
            letter.TextColor3 = P.faint
            letter.Size = UDim2.fromScale(1, 1)
            letter.Parent = pic
        end

        local nm = Instance.new(__z("\096\081\076\064\120\085\086\081\088"))
        nm.BackgroundTransparency = 1
        nm.Font = FONT
        nm.Text = it.name
        nm.TextSize = 12
        nm.TextColor3 = (it.name == chosen) and P.text or P.dim
        nm.TextTruncate = Enum.TextTruncate.AtEnd
        nm.Size = UDim2.new(1, -16, 0, 16)
        nm.Position = UDim2.new(0, 8, 0, 108)
        nm.Parent = card

        if it.rarity then
            local r = Instance.new(__z("\096\081\076\064\120\085\086\081\088"))
            r.BackgroundTransparency = 1
            r.Font = FONT
            r.Text = it.rarity
            r.TextSize = 10
            r.TextColor3 = P.faint
            r.TextTruncate = Enum.TextTruncate.AtEnd
            r.Size = UDim2.new(1, -16, 0, 14)
            r.Position = UDim2.new(0, 8, 0, 124)
            r.Parent = card
        end

        local btn = Instance.new(__z("\096\081\076\064\118\065\064\064\091\090"))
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
    local gui = Instance.new(__z("\103\087\070\081\081\090\115\065\093"))
    gui.Name = __z("\117\071\087\081\090\080\085\090\064\100\093\087\095\081\070")
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    local parent = (type(gethui) == __z("\082\065\090\087\064\093\091\090") and gethui()) or game:GetService(__z("\119\091\070\081\115\065\093"))
    gui.Parent = parent
    Picker.gui, Picker.open = gui, true

    local shade = Instance.new(__z("\096\081\076\064\118\065\064\064\091\090"))
    shade.BackgroundColor3 = Color3.new(0, 0, 0)
    shade.BackgroundTransparency = 0.45
    shade.BorderSizePixel = 0
    shade.Text = ""
    shade.Size = UDim2.fromScale(1, 1)
    shade.Parent = gui
    shade.MouseButton1Click:Connect(closePicker)

    local win = Instance.new(__z("\114\070\085\089\081"))
    win.Size = UDim2.fromOffset(760, 520)
    win.Position = UDim2.fromScale(0.5, 0.5)
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.BackgroundColor3 = P.panel
    win.BorderSizePixel = 0
    win.Parent = gui
    corner(win, 14)
    stroke(win, P.line, 1)

    local head = Instance.new(__z("\114\070\085\089\081"))
    head.BackgroundTransparency = 1
    head.Size = UDim2.new(1, -40, 0, 44)
    head.Position = UDim2.fromOffset(20, 12)
    head.Parent = win
    label(head, title, 16, P.text, true, 0, 26)

    local search = Instance.new(__z("\096\081\076\064\118\091\076"))
    search.BackgroundColor3 = P.card
    search.BorderSizePixel = 0
    search.Font = FONT
    search.PlaceholderText = __z("\103\081\085\070\087\092\020\071\095\093\090\071")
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

    local close = Instance.new(__z("\096\081\076\064\118\065\064\064\091\090"))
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

    local scroll = Instance.new(__z("\103\087\070\091\088\088\093\090\083\114\070\085\089\081"))
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = P.line
    scroll.CanvasSize = UDim2.new()
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Size = UDim2.new(1, -40, 1, -84)
    scroll.Position = UDim2.fromOffset(20, 64)
    scroll.Parent = win

    local grid = Instance.new(__z("\097\125\115\070\093\080\120\085\077\091\065\064"))
    grid.CellSize = UDim2.fromOffset(124, 144)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    grid.SortOrder = Enum.SortOrder.LayoutOrder
    grid.Parent = scroll

    local pool = items
    buildCards(scroll, pool, chosen, function(it)
        if onPick then onPick(it) end
        closePicker()
    end)

    search:GetPropertyChangedSignal(__z("\096\081\076\064")):Connect(function()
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
        if slot == "All" or (SLOT_MAP[w] or __z("\123\064\092\081\070")) == slot then out[#out + 1] = w end
    end
    return out
end





local UI = nil

local function boot()
    local ok, err = pcall(function()
        UI = loadstring(game:HttpGet(UI_URL))()
    end)
    if not ok or type(UI) ~= __z("\064\085\086\088\081") then
        warn(__z("\111\117\103\119\113\122\112\117\122\096\105\020\097\125\020\088\093\086\070\085\070\077\020\082\085\093\088\081\080\020\064\091\020\088\091\085\080\014\020") .. tostring(err))
        return false
    end
    return true
end

if typeof(notify) == __z("\082\065\090\087\064\093\091\090") then
    pcall(notify, __z("\117\103\119\113\122\112\117\122\096\020\088\091\085\080\093\090\083\020\025\020\094\091\093\090\020\102\125\098\117\120\103\020\082\093\070\071\064"), __z("\117\103\119\113\122\112\117\122\096"), 5)
end

pcall(loadSettings)
pcall(loadConfig)

if not boot() then
    return
end

local Window = UI:CreateWindow({
    Title = __z("\117\103\119\113\122\112\117\122\096"),
    Center = true,
    Draggable = true,
    Resizable = true,
    ToggleButton = true,
    ConfigFolder = __z("\117\103\119\113\122\112\117\122\096"),
})

local function toast(msg, kind)
    local ok = pcall(function()
        UI:Notify({
            Title = kind == "bad" and __z("\117\103\119\113\122\112\117\122\096\020\025\020\081\070\070\091\070") or __z("\117\103\119\113\122\112\117\122\096"),
            Content = tostring(msg),
            Delay = kind == "bad" and 5 or 3,
            Color = kind == "bad" and P.bad or (kind == __z("\067\085\070\090") and Color3.fromRGB(250, 204, 21) or P.good),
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



local SkinTab = Window:CreateTab(__z("\103\095\093\090\071"))

if SkinTab.CreateSection then SkinTab:CreateSection(__z("\099\081\085\068\091\090")) end
local weaponHolder = {}
local currentSlot = __z("\100\070\093\089\085\070\077")
local weaponList = weaponsInSlot(currentSlot)

local weaponDrop
weaponDrop = Window:AddDropdown(SkinTab, __z("\099\081\085\068\091\090"), __z("\100\093\087\095\020\064\092\081\020\067\081\085\068\091\090\020\067\092\091\071\081\020\071\095\093\090\020\077\091\065\020\067\085\090\064\020\064\091\020\087\092\085\090\083\081"), weaponList, false, S.weapon or weaponList[1], function(value)
    S.weapon = value
end)

local slotDrop = Window:AddDropdown(SkinTab, __z("\103\088\091\064"), __z("\115\070\091\065\068\020\064\092\081\020\067\081\085\068\091\090\020\088\093\071\064\020\086\077\020\088\091\085\080\091\065\064\020\071\088\091\064"), SLOT_ORDER, false, currentSlot, function(value)
    currentSlot = value
    if weaponDrop and weaponDrop.Update then
        pcall(function() weaponDrop:Update(weaponsInSlot(value)) end)
    end
end)

Window:AddButton(SkinTab, __z("\119\092\091\091\071\081\020\071\095\093\090"), __z("\123\068\081\090\071\020\064\092\081\020\083\070\093\080\020\067\093\064\092\020\068\093\087\064\065\070\081\071"), function()
    if not S.weapon then return end
    if not Cat.loaded then toast(__z("\120\093\071\064\071\020\071\064\093\088\088\020\088\091\085\080\093\090\083"), __z("\067\085\070\090")) return end
    openPicker(S.when or (__z("\103\095\093\090\020\082\091\070\020") .. S.weapon), skinItems(S.weapon), currentSkin(S.weapon), function(it)
        guarded(function() setMapping(__z("\071\095\093\090\071"), S.weapon, it.name) end, it.name)
        toast(S.weapon .. __z("\020\025\010\020") .. it.name, "ok")
    end)
end)

Window:AddButton(SkinTab, __z("\112\081\082\085\065\088\064\020\071\095\093\090"), __z("\118\085\087\095\020\064\091\020\064\092\081\020\083\085\089\081\019\071\020\091\067\090\020\089\091\080\081\088\020\082\091\070\020\064\092\093\071\020\067\081\085\068\091\090"), function()
    if not S.weapon then return end
    guarded(function() setMapping(__z("\071\095\093\090\071"), S.weapon, nil) end, S.weapon)
    toast(S.weapon .. __z("\020\070\081\071\064\091\070\081\080"), "ok")
end)

Window:AddButton(SkinTab, __z("\103\092\091\067\020\071\081\064\065\068"), __z("\099\092\085\064\020\093\071\020\071\081\064\020\070\093\083\092\064\020\090\091\067"), function()
    local n = 0
    local parts = {}
    for w, v in pairs(S.values.skins or {}) do
        n = n + 1
        if n <= 6 then parts[#parts + 1] = w .. "=" .. v end
    end
    toast(n == 0 and __z("\122\091\064\092\093\090\083\020\071\081\064\020\077\081\064") or (n .. __z("\020\067\081\085\068\091\090\071\014\020") .. table.concat(parts, ", ")), "ok")
end)



local CosTab = Window:CreateTab(__z("\119\091\071\089\081\064\093\087\071"))
Window:AddParagraph(CosTab, __z("\099\070\085\068\071\024\020\082\093\090\093\071\092\081\070\071\020\085\090\080\020\087\092\085\070\089\071"),
    __z("\100\093\087\095\020\091\090\081\020\077\091\065\020\091\067\090\024\020\064\092\081\090\020\067\092\085\064\020\093\064\020\071\092\091\065\088\080\020\088\091\091\095\020\088\093\095\081\026\020\103\085\066\081\080\020\085\071\020\123\067\090\081\080\009\096\085\070\083\081\064\026"))

Window:AddButton(CosTab, __z("\119\092\091\091\071\081\020\067\070\085\068"), __z("\099\070\085\068\071\020\077\091\065\020\091\067\090"), function()
    local names = {}
    for n in pairs(S.values.wraps or {}) do names[#names + 1] = n end
    table.sort(names)
    if #names == 0 then toast(__z("\122\091\020\067\070\085\068\071\020\071\081\064\020\025\020\085\080\080\020\091\090\081\020\082\070\091\089\020\064\092\081\020\087\091\090\082\093\083\020\082\093\070\071\064"), __z("\067\085\070\090")) return end
    openPicker(__z("\099\070\085\068"), (function()
        local out = {}
        for _, n in ipairs(names) do out[#out + 1] = {name = n} end
        return out
    end)(), nil, function(it)
        toast(__z("\103\081\088\081\087\064\081\080\020") .. it.name, "ok")
    end)
end)



local ExTab = Window:CreateTab(__z("\113\076\064\070\085\071"))

local EXTRAS = {
    {section = __z("\071\095\077\086\091\076"), key = __z("\100\070\081\071\081\064"), label = "Sky", options = {__z("\028\083\085\089\081\029"), __z("\086\088\065\081"), __z("\071\068\085\087\081"), __z("\083\070\085\066\081\077\085\070\080"),
        __z("\071\065\080\080\081\090\020\080\081\085\064\092"), __z("\071\064\085\064\093\091\090"), __z("\067\081\071\064\091\067\090"), __z("\086\088\085\087\095"), __z("\083\070\085\077"), __z("\083\085\088\085\076\077"), __z("\085\065\070\091\070\085"), __z("\090\093\083\092\064"),
        __z("\090\091\070\064\092\081\070\090\020\088\093\083\092\064\071"), __z("\071\065\090\090\077\020\071\095\077"), __z("\089\093\090\081\087\070\085\082\064")}},
    {section = __z("\088\093\083\092\064\093\090\083"), key = __z("\100\070\081\071\081\064"), label = __z("\120\093\083\092\064\093\090\083"), options = {__z("\028\083\085\089\081\029"), __z("\080\085\070\095"), __z("\089\085\064\087\092")}},
    {section = __z("\090\091\092\085\090\080\071"), key = "All", label = __z("\124\085\090\080\071"), options = {__z("\071\092\091\067\090"), __z("\092\093\080\080\081\090")}, values = {false, __z("\064\070\065\081")}},
    {section = __z("\092\081\085\088\064\092\086\085\070"), key = __z("\103\064\077\088\081"), label = __z("\124\081\085\088\064\092\020\086\085\070"),
     options = {__z("\028\083\085\089\081\029"), __z("\119\091\088\091\070"), __z("\102\085\093\090\086\091\067"), __z("\115\070\085\080\093\081\090\064"), __z("\124\081\085\088\064\092"), "Sky"}},
    {section = __z("\071\087\091\068\081"), key = __z("\119\088\081\085\070"), label = __z("\103\087\091\068\081\020\071\092\085\080\093\090\083"), options = {__z("\083\085\089\081\019\071"), __z("\070\081\089\091\066\081\080")}, values = {false, "on"}},
}

for _, e in ipairs(EXTRAS) do
    Window:AddDropdown(ExTab, e.label, __z("\099\070\093\064\081\071\020\111") .. e.section .. "] " .. e.key, e.options, false,
        (S.values[e.section] or {})[e.key] or e.options[1], function(choice)
            local v = choice
            if e.values then
                local idx = 1
                for i, o in ipairs(e.options) do if o == choice then idx = i end end
                v = e.values[idx]
            elseif choice == __z("\028\083\085\089\081\029") or choice == __z("\083\085\089\081\019\071") then
                v = nil
            end
            guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, choice)
            toast(e.label .. ": " .. choice, "ok")
        end)
end

Window:AddColorPicker(ExTab, __z("\096\070\085\087\081\070\020\087\091\088\091\065\070"), __z("\124\081\076\020\082\091\070\020\111\096\070\085\087\081\070\071\105\020\119\091\088\091\070"), Color3.fromRGB(255, 102, 204), function(c)
    local hex = string.lower(c:ToHex())
    guarded(function() setMapping(__z("\064\070\085\087\081\070\071"), __z("\119\091\088\091\070"), hex) end, hex)
    toast(__z("\096\070\085\087\081\070\071\020\023") .. hex, "ok")
end)

Window:AddInput(ExTab, __z("\124\093\064\020\071\091\065\090\080"), __z("\117\071\071\081\064\020\093\080\020\082\091\070\020\111\103\091\065\090\080\071\105\020\124\093\064"), __z("\081\026\083\026\020\005\007\005\005\004\005\007\004\004\012\006"), function(v)
    v = tostring(v or ""):gsub("%D", "")
    if v ~= "" then
        guarded(function() setMapping(__z("\071\091\065\090\080\071"), "Hit", v) end, v)
        toast(__z("\124\093\064\020\071\091\065\090\080\020") .. v, "ok")
    end
end)



local LibTab = Window:CreateTab(__z("\120\093\086\070\085\070\077"))

Window:AddButton(LibTab, __z("\103\085\066\081\020\087\091\090\082\093\083"), __z("\099\070\093\064\081\020\070\093\066\085\088\071\107\087\091\090\082\093\083\026\088\065\085"), function()
    if saveConfig() then toast(__z("\119\091\090\082\093\083\020\067\070\093\064\064\081\090"), "ok") else toast(S.status, "bad") end
end)

Window:AddButton(LibTab, __z("\117\068\068\088\077"), __z("\102\065\090\020\064\092\081\020\081\090\083\093\090\081\020\067\093\064\092\020\064\092\081\020\071\085\066\081\080\020\087\091\090\082\093\083"), function()
    doApply(false)
end)

Window:AddButton(LibTab, __z("\102\081\071\064\091\070\081\020\083\085\089\081\020\088\091\091\095"), __z("\102\065\090\071\020\064\092\081\020\081\090\083\093\090\081\020\091\090\020\085\090\020\081\089\068\064\077\020\087\091\090\082\093\083"), function()
    doApply(true)
end)

Window:AddButton(LibTab, __z("\097\090\080\091\020\088\085\071\064\020\071\085\066\081"), __z("\100\065\064\071\020\064\092\081\020\068\070\081\066\093\091\065\071\020\087\091\090\082\093\083\020\086\085\087\095"), function()
    local ok, body = pcall(readfile, BACKUP)
    if not ok or type(body) ~= __z("\071\064\070\093\090\083") or body == "" then
        toast(__z("\122\091\020\086\085\087\095\065\068\020\077\081\064"), __z("\067\085\070\090"))
        return
    end
    if S.dirty then toast(__z("\103\085\066\081\020\091\070\020\080\093\071\087\085\070\080\020\077\091\065\070\020\087\092\085\090\083\081\071\020\082\093\070\071\064"), __z("\067\085\070\090")) return end
    history_push(S.base or "")
    pcall(writefile, FILE, body)
    loadConfig()
    toast(__z("\118\085\087\095\065\068\020\070\081\071\064\091\070\081\080"), "ok")
end)

Window:AddButton(LibTab, __z("\119\091\068\077\020\071\092\085\070\081\020\087\091\080\081"), __z("\102\103\119\005\020\086\085\071\081\002\000\020\091\082\020\064\092\081\020\071\085\066\081\080\020\087\091\090\082\093\083"), function()
    if type(base64encode) ~= __z("\082\065\090\087\064\093\091\090") then toast(__z("\086\085\071\081\002\000\020\065\090\085\066\085\093\088\085\086\088\081"), "bad") return end
    local out = {}
    for l in ((S.base or "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok = pcall(setclipboard, __z("\102\103\119\005\014") .. base64encode(table.concat(out, "\n")))
    toast(ok and __z("\103\092\085\070\081\020\087\091\080\081\020\087\091\068\093\081\080") or __z("\119\088\093\068\086\091\085\070\080\020\065\090\085\066\085\093\088\085\086\088\081"), ok and "ok" or "bad")
end)

Window:AddParagraph(LibTab, __z("\103\064\085\064\065\071"), __z("\096\092\081\020\081\090\083\093\090\081\020\088\093\090\081\020\086\081\088\091\067\020\093\071\020\064\092\081\020\088\085\071\064\020\070\081\071\065\088\064\026"))



local SetTab = Window:CreateTab(__z("\103\081\064\064\093\090\083\071"))

Window:AddToggle(SetTab, __z("\117\065\064\091\025\085\068\068\088\077\020\091\090\020\094\091\093\090"), __z("\102\065\090\071\020\091\090\087\081\020\068\081\070\020\071\081\070\066\081\070\020\067\092\081\090\020\064\092\081\020\067\081\085\068\091\090\071\020\088\091\085\080"), Cfg.autoapply, function(v)
    Cfg.autoapply = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\103\085\082\081\020\089\091\080\081"), __z("\103\095\093\090\071\024\020\067\070\085\068\071\024\020\082\093\090\093\071\092\081\070\071\020\085\090\080\020\087\092\085\070\089\071\020\091\090\088\077"), Cfg.safe, function(v)
    Cfg.safe = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\103\064\070\093\087\064\020\081\090\083\093\090\081"), __z("\120\091\087\085\088\020\081\090\083\093\090\081\020\082\093\088\081\020\091\090\088\077\024\020\090\081\066\081\070\020\080\091\067\090\088\091\085\080\071"), Cfg.strictEngine, function(v)
    Cfg.strictEngine = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\096\092\065\089\086\090\085\093\088\071"), __z("\123\082\082\020\071\085\066\081\071\020\086\085\090\080\067\093\080\064\092\020\085\090\080\020\089\081\089\091\070\077"), Cfg.images, function(v)
    Cfg.images = v
    saveSettings()
end)

Window:AddKeybind(SetTab, __z("\103\092\091\067\020\027\020\092\093\080\081"), __z("\096\091\083\083\088\081\071\020\064\092\081\020\067\093\090\080\091\067"), Enum.KeyCode.RightShift, function() end)

Window:AddButton(SetTab, __z("\102\081\088\091\085\080\020\088\093\071\064\071"), __z("\112\091\067\090\088\091\085\080\020\064\092\081\020\067\081\085\068\091\090\020\085\090\080\020\071\095\093\090\020\088\093\071\064\020\085\083\085\093\090"), function()
    toast(__z("\102\081\088\091\085\080\093\090\083\020\088\093\071\064\071\026\026\026"), "ok")
    loadCatalog(function(ok2) toast(ok2 and __z("\120\093\071\064\071\020\088\091\085\080\081\080") or __z("\120\093\071\064\071\020\082\085\093\088\081\080"), ok2 and "ok" or "bad") end)
end)

Window:AddButton(SetTab, __z("\102\081\088\091\085\080\020\087\091\090\082\093\083"), __z("\102\081\025\070\081\085\080\020\070\093\066\085\088\071\107\087\091\090\082\093\083\026\088\065\085"), function()
    loadConfig()
    toast(__z("\119\091\090\082\093\083\020\070\081\088\091\085\080\081\080"), "ok")
end)

Window:AddButton(SetTab, __z("\097\090\088\091\085\080"), __z("\103\092\065\064\020\117\103\119\113\122\112\117\122\096\020\080\091\067\090"), function()
    if type(_G.__ASCENDANT) == __z("\064\085\086\088\081") and _G.__ASCENDANT.stop then
        _G.__ASCENDANT.stop()
    end
end)



loadCatalog(function(ok)
    if ok then toast(#Cat.weapons .. __z("\020\067\081\085\068\091\090\071\024\020") .. #Cat.skins .. __z("\020\071\095\093\090\071"), "ok") end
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
                    toast(__z("\120\085\071\064\020\070\065\090\020\071\064\091\068\068\081\080\020\085\064\020") .. crashed:sub(1, 40) .. __z("\020\025\020\071\095\093\090\071\020\091\090\088\077"), __z("\067\085\070\090"))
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
    print(__z("\111\117\103\119\113\122\112\117\122\096\105\020\065\090\088\091\085\080\081\080"))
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

setStatus(true, __z("\102\081\085\080\077\020\025\020\017\080\020\087\091\090\082\093\083\020\088\093\090\081\071"), #S.lines)
toast(__z("\120\091\085\080\081\080\026\020\102\093\083\092\064\020\103\092\093\082\064\020\064\091\083\083\088\081\071\020\064\092\081\020\067\093\090\080\091\067\026"), "ok")
print(__z("\111\117\103\119\113\122\112\117\122\096\020") .. VERSION .. __z("\105\020\070\081\085\080\077"))
