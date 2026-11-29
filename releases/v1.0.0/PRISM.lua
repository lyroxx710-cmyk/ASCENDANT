-- built 2026-11-28 22:41 | key 47
__Q=47
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end











local VERSION   = __z("\030\001\031\001\031")
local FILE      = __z("\093\070\089\078\067\092\112\076\064\065\073\070\072\001\067\090\078")
local BACKUP    = __z("\093\070\089\078\067\092\112\076\064\065\073\070\072\001\077\078\076\068\090\095\001\067\090\078")
local SETTINGS  = __z("\095\093\070\092\066\112\092\074\091\091\070\065\072\092\001\091\087\091")
local HISTORY   = __z("\095\093\070\092\066\112\071\070\092\091\064\093\086\001\091\087\091")
local CRUMB     = __z("\095\093\070\092\066\112\076\093\078\092\071\001\091\087\091")
local PINFILE   = __z("\095\093\070\092\066\112\074\065\072\070\065\074\112\095\070\065\001\091\087\091")
local LOADOUT   = __z("\095\093\070\092\066\112\067\064\078\075\064\090\091\112")
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = __z("\002\002\111\111\015")
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    __z("\125\070\089\078\067\092\124\068\070\065\124\088\078\095\095\074\093\001\067\090\078"),
    __z("\088\064\093\068\092\095\078\076\074\000\125\070\089\078\067\092\124\068\070\065\124\088\078\095\095\074\093\001\067\090\078"),
    __z("\092\076\093\070\095\091\092\000\125\070\089\078\067\092\124\068\070\065\124\088\078\095\095\074\093\001\067\090\078"),
}
local ENGINE_URL = __z("\071\091\091\095\092\021\000\000\093\078\088\001\072\070\091\071\090\077\090\092\074\093\076\064\065\091\074\065\091\001\076\064\066\000\098\078\093\091\070\065\070\068\078\088\092\000\125\070\089\078\067\092\124\068\070\065\108\071\078\065\072\074\093\105\122\099\099\098\110\123\108\103\110\000\093\074\073\092\000\071\074\078\075\092\000\066\078\070\065\000\066\078\070\065\001\067\090\078")
local SITE       = __z("\071\091\091\095\092\021\000\000\066\078\093\091\070\065\070\068\078\088\092\001\072\070\091\071\090\077\001\070\064\000\093\070\089\078\067\092\002\092\068\070\065\092\000")

local ACCENTS = {__z("\026\025\023\076\073\073"),__z("\023\077\026\076\073\025"),__z("\074\076\027\023\022\022"),__z("\074\073\027\027\027\027"),__z("\073\022\024\028\030\025"),__z("\074\078\077\028\031\023"),__z("\029\029\076\026\026\074"),__z("\030\027\077\023\078\025"),__z("\031\025\077\025\075\027"),__z("\074\026\074\024\074\077")}

local PAD   = 12
local TITLE = 57
local TILE_W, TILE_H = 104, 60

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\110\092\092\078\090\067\091\015\125\070\073\067\074"),"Bow",__z("\109\090\093\092\091\015\125\070\073\067\074"),__z("\108\093\064\092\092\077\064\088"),__z("\107\070\092\091\064\093\091\070\064\065"),__z("\106\065\074\093\072\086\015\125\070\073\067\074"),__z("\105\067\078\066\074\091\071\093\064\088\074\093"),
        __z("\104\093\074\065\078\075\074\015\099\078\090\065\076\071\074\093"),__z("\104\090\065\077\067\078\075\074"),__z("\098\070\065\070\072\090\065"),__z("\127\078\070\065\091\077\078\067\067\015\104\090\065"),__z("\127\074\093\066\078\073\093\064\092\091"),"RPG",__z("\124\071\064\091\072\090\065"),__z("\124\065\070\095\074\093"),__z("\120\070\067\075\076\078\091")},
    Secondary = {__z("\107\078\072\072\074\093\092"),__z("\106\065\074\093\072\086\015\127\070\092\091\064\067\092"),__z("\106\087\064\072\090\065"),__z("\105\067\078\093\074\015\104\090\065"),__z("\103\078\065\075\072\090\065"),__z("\125\074\089\064\067\089\074\093"),__z("\124\071\064\093\091\086"),__z("\124\067\070\065\072\092\071\064\091"),
        __z("\124\095\093\078\086"),"Uzi",__z("\120\078\093\095\074\093")},
    Melee = {__z("\109\078\091\091\067\074\015\110\087\074"),__z("\108\071\078\070\065\092\078\088"),__z("\105\070\092\091\092"),__z("\100\078\091\078\065\078"),__z("\100\065\070\073\074"),__z("\098\078\090\067"),__z("\125\070\064\091\015\124\071\070\074\067\075"),__z("\124\076\086\091\071\074"),__z("\124\095\074\078\093"),__z("\123\093\064\088\074\067")},
    Utility = {__z("\105\067\078\092\071\077\078\065\072"),__z("\105\093\074\074\085\074\015\125\078\086"),__z("\104\093\078\095\095\067\074\093"),__z("\104\093\074\065\078\075\074"),__z("\101\090\066\095\015\127\078\075"),__z("\098\074\075\068\070\091"),__z("\098\064\067\064\091\064\089"),__z("\124\078\091\076\071\074\067"),
        __z("\124\066\064\068\074\015\104\093\074\065\078\075\074"),__z("\124\090\077\092\095\078\076\074\015\123\093\070\095\066\070\065\074"),__z("\120\078\093\015\103\064\093\065"),__z("\120\078\093\095\092\091\064\065\074")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER  = {__z("\127\093\070\066\078\093\086"),__z("\124\074\076\064\065\075\078\093\086"),__z("\098\074\067\074\074"),__z("\122\091\070\067\070\091\086"),__z("\096\091\071\074\093")}
local SLOT_LABELS = {All = "All", Primary = __z("\127\093\070\066"), Secondary = __z("\124\074\076\064"), Melee = __z("\098\074\067\074\074"), Utility = __z("\122\091\070\067"), Other = __z("\096\091\071\074\093")}

local KEY_NAMES = {
    [0x08]=__z("\109\078\076\068\092\095\078\076\074"),[0x09]="Tab",[0x0D]=__z("\106\065\091\074\093"),[0x14]=__z("\108\078\095\092\099\064\076\068"),[0x20]=__z("\124\095\078\076\074"),
    [0x21]=__z("\127\078\072\074\122\095"),[0x22]=__z("\127\078\072\074\107\064\088\065"),[0x23]="End",[0x24]=__z("\103\064\066\074"),[0x25]=__z("\099\074\073\091"),[0x26]="Up",
    [0x27]=__z("\125\070\072\071\091"),[0x28]=__z("\107\064\088\065"),[0x2D]=__z("\102\065\092\074\093\091"),[0x2E]=__z("\107\074\067\074\091\074"),[0xA0]=__z("\099\124\071\070\073\091"),
    [0xA1]=__z("\125\124\071\070\073\091"),[0xA2]=__z("\099\108\091\093\067"),[0xA3]=__z("\125\108\091\093\067"),[0xA4]=__z("\099\110\067\091"),[0xA5]=__z("\125\110\067\091"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\100\074\086\015") .. tostring(vk)) end

assert(Drawing and type(Drawing.new) == __z("\073\090\065\076\091\070\064\065"), __z("\107\093\078\088\070\065\072\015\067\070\077\093\078\093\086\015\093\074\094\090\070\093\074\075"))
assert(type(readfile) == __z("\073\090\065\076\091\070\064\065") and type(writefile) == __z("\073\090\065\076\091\070\064\065")
   and type(isfile) == __z("\073\090\065\076\091\070\064\065"), __z("\073\070\067\074\015\073\090\065\076\091\070\064\065\092\015\093\074\094\090\070\093\074\075"))

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__PRISM) == __z("\091\078\077\067\074") and type(_G.__PRISM.stop) == __z("\073\090\065\076\091\070\064\065") then
    pcall(_G.__PRISM.stop)
end
local TOKEN = {}
_G.__PRISM_TOKEN = TOKEN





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

local function trim(s) return (tostring(s or ""):match(__z("\113\010\092\005\007\001\002\006\010\092\005\011"))) end

local function heading(l)
    local h = l:match(__z("\113\010\092\005\010\116\010\092\005\007\001\002\006\010\092\005\010\114\010\092\005\011"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end

local function kv(l)
    if l:match(__z("\113\010\092\005\010\002\010\002")) then return nil end
    local k, v = l:match(__z("\113\010\092\005\007\116\113\018\114\002\006\010\092\005\018\010\092\005\007\001\002\006\010\092\005\011"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end

local function swapline(l)
    local w, o, t = l:match(__z("\113\010\092\005\007\116\113\083\114\002\006\010\092\005\083\010\092\005\007\116\113\017\114\002\006\010\092\005\017\010\092\005\007\001\002\006\010\092\005\011"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\124\091\078\093\091\070\065\072\001\001\001"), ok = true,
    tab = __z("\124\068\070\065\092"), mode = __z("\124\088\070\091\076\071"),
    weapon = nil, slotTab = "All",
    swapOwned = {},
    cosKind = __z("\088\093\078\095\092"), cosOwned = {},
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
    local sec = __z("\092\068\070\065\092")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\092\068\070\065\092") and swapline(l) then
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
    if type(raw) ~= __z("\092\091\093\070\065\072") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\092\068\070\065\092"), false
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
        if section == __z("\092\068\070\065\092") then
            at = 1
        else
            cur = __z("\092\068\070\065\092")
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
    local out, sec, last = {}, __z("\092\068\070\065\092"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\092\068\070\065\092") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\092\068\070\065\092") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\092\068\070\065\092"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\015\002\017\015") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\092\068\070\065\092") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\075\074\073\078\090\067\091") and low ~= __z("\092\091\078\065\075\078\093\075") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\073\070\065\070\092\071\074\093\092") or sec == __z("\076\071\078\093\066\092") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\076\071\078\093\066\092")) and (v:match(__z("\113\007\124\074\078\092\064\065\015\010\075\004\006\010\092")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\124\078\066\074\015\067\064\064\068\015\064\065\015\091\088\064\015\067\070\065\074\092\003\015\091\071\074\015\074\065\072\070\065\074\015\092\068\070\095\092\015\091\071\074\066\021\015") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\010\092\015\070\092\015\078\067\093\074\078\075\086\015\090\092\074\075\015\077\086\015\078\065\064\091\071\074\093\015\067\070\065\074"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\125\074\067\064\078\075\015\091\071\074\015\076\064\065\073\070\072\015\077\074\073\064\093\074\015\092\078\089\070\065\072"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\123\071\074\015\076\064\065\073\070\072\015\076\071\078\065\072\074\075\015\064\090\091\092\070\075\074\015\091\071\070\092\015\088\070\065\075\064\088\015\002\015\125\074\067\064\078\075\015\073\070\093\092\091"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\092\091\093\070\065\072") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\109\078\076\068\090\095\015\073\078\070\067\074\075\015\002\015\065\064\091\071\070\065\072\015\088\093\070\091\091\074\065"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\092\091\093\070\065\072") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\120\093\070\091\074\015\075\070\075\015\065\064\091\015\089\074\093\070\073\086\015\002\015\093\064\067\067\074\075\015\077\078\076\068"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\092\091\093\070\065\072") then return out end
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
    if type(body) ~= __z("\092\091\093\070\065\072") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\010\118\002\010\066\002\010\075\015\010\103\021\010\098"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\074\078\093\067\070\074\093"), text = body})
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

function H.loadoutPath(n) return LOADOUT .. tostring(n) .. __z("\001\067\090\078") end

function H.loadout(n)
    local ok, body = pcall(readfile, H.loadoutPath(n))
    if not ok or type(body) ~= __z("\092\091\093\070\065\072") or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {name = (name and name ~= "" and name) or (__z("\099\064\078\075\064\090\091\015") .. n),
            text = body:gsub("^%-%- loadout: [^\n]*\n", "")}
end

function H.saveLoadout(n, name, body)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = __z("\099\064\078\075\064\090\091\015") .. n end
    local ok = pcall(writefile, H.loadoutPath(n), __z("\002\002\015\067\064\078\075\064\090\091\021\015") .. name .. "\n" .. body)
    if not ok or not H.loadout(n) then
        setStatus(false, __z("\108\064\090\067\075\015\065\064\091\015\092\078\089\074\015\067\064\078\075\064\090\091\015\010\075"), n)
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
    if type(base64encode) ~= __z("\073\090\065\076\091\070\064\065") then return nil end
    local out = {}
    for l in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok, enc = pcall(base64encode, table.concat(out, "\n"))
    if not ok or type(enc) ~= __z("\092\091\093\070\065\072") then return nil end
    return __z("\125\124\108\030\021") .. enc
end

function H.decode(t)
    t = trim(t or "")
    local code = t:match(__z("\113\125\124\108\030\021\007\116\010\088\010\004\000\018\114\004\006\011"))
    if code then
        if type(base64decode) ~= __z("\073\090\065\076\091\070\064\065") then return nil end
        local ok, out = pcall(base64decode, code)
        return (ok and type(out) == __z("\092\091\093\070\065\072") and out ~= "") and out or nil
    end
    return t ~= "" and t or nil
end





local Cfg = {
    toggle = 0xA1, accent = __z("\026\025\023\076\073\073"), autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true,
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= __z("\092\091\093\070\065\072") then return false end
    local function num(k, lo, hi)
        local v = tonumber(body:match(k .. __z("\010\092\005\018\010\092\005\007\010\002\016\010\075\004\006")))
        if v and v >= lo and v <= hi then return v end
    end
    local tk = num(__z("\091\064\072\072\067\074"), 0, 255)
    if tk and KEY_NAMES[tk] then Cfg.toggle = tk end
    local pk = num(__z("\095\078\065\070\076"), 0, 255)
    Cfg.panic = (pk and pk ~= 0 and KEY_NAMES[pk]) and pk or nil
    local mo = num(__z("\066\064\090\092\074\064\073\073\092\074\091"), -200, 200)
    if mo then Cfg.mouseOffset = mo end
    local ac = body:match(__z("\078\076\076\074\065\091\010\092\005\018\010\092\005\007\010\087\010\087\010\087\010\087\010\087\010\087\006"))
    if ac then
        for _, a in ipairs(ACCENTS) do if a == ac then Cfg.accent = ac break end end
    end
    Cfg.autoapply    = body:match(__z("\078\090\091\064\078\095\095\067\086\010\092\005\018\010\092\005\030")) == "1"
    Cfg.safe         = body:match(__z("\092\078\073\074\010\092\005\018\010\092\005\030")) == "1"
    Cfg.strictEngine = body:match(__z("\092\091\093\070\076\091\074\065\072\070\065\074\010\092\005\018\010\092\005\030")) == "1"
    Cfg.notify       = body:match(__z("\065\064\091\070\073\086\010\092\005\018\010\092\005\031")) ~= "0"
    return true
end

local function saveSettings()
    pcall(writefile, SETTINGS, string.format(
        "toggle=%d\npanic=%d\naccent=%s\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nmouseoffset=%d\n",
        Cfg.toggle, Cfg.panic or 0, Cfg.accent,
        Cfg.autoapply and 1 or 0, Cfg.safe and 1 or 0,
        Cfg.strictEngine and 1 or 0, Cfg.notify and 1 or 0, Cfg.mouseOffset))
end





local function crumb(step)
    pcall(function()
        local ok, body = pcall(readfile, CRUMB)
        local t = {}
        if ok and type(body) == __z("\092\091\093\070\065\072") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\010\066\002\010\075\015\010\103\021\010\098\021\010\124"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        local from = math.max(1, #t - 299)
        writefile(CRUMB, table.concat(t, "\n", from) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\092\091\093\070\065\072") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\093\090\065\021\015\007\001\005\006\011"))
        if step == __z("\092\091\078\093\091") then
            started, last = true, nil
        elseif step == __z("\075\064\065\074") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\092\091\078\093\091\070\065\072")) or nil
end





local b32 = rawget(_G, __z("\077\070\091\028\029"))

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

local function hex8(n) return n and string.format(__z("\010\031\023\087"), n) or __z("\016\016\016\016\016\016\016\016") end

local function fetch(url)
    if type(httpget) == __z("\073\090\065\076\091\070\064\065") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\092\091\093\070\065\072") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\092\091\093\070\065\072") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\092\091\093\070\065\072") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\067\064\076\078\067\015") .. path end
    if Cfg.strictEngine then
        return nil, __z("\065\064\015\067\064\076\078\067\015\074\065\072\070\065\074\015\073\070\067\074\015\007\092\091\093\070\076\091\015\074\065\072\070\065\074\015\070\092\015\064\065\006")
    end
    body = fetch(ENGINE_URL)
    if not body or #body <= 1000 then
        return nil, __z("\074\065\072\070\065\074\015\075\064\088\065\067\064\078\075\015\073\078\070\067\074\075")
    end
    local got = crc32(body)
    if not got then return body, __z("\093\074\066\064\091\074\003\015\090\065\095\070\065\065\074\075\015\007\077\070\091\028\029\015\090\065\078\089\078\070\067\078\077\067\074\006") end
    got = hex8(got)
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == __z("\092\091\093\070\065\072") and trim(pin):match(__z("\113\007\010\087\010\087\010\087\010\087\010\087\010\087\010\087\010\087\006")) or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, __z("\093\074\066\064\091\074\003\015\095\070\065\065\074\075\015") .. got
    end
    if pin ~= got then
        return nil, __z("\074\065\072\070\065\074\015\108\125\108\015\076\071\078\065\072\074\075\021\015\095\070\065\065\074\075\015") .. pin .. __z("\003\015\072\064\091\015") .. got
    end
    return body, __z("\093\074\066\064\091\074\003\015\095\070\065\015") .. got
end

local function weaponsFolder()
    local lp = game:GetService(__z("\127\067\078\086\074\093\092")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\127\067\078\086\074\093\124\076\093\070\095\091\092"))
    local a = ps and ps:FindFirstChild(__z("\110\092\092\074\091\092"))
    local vm = a and a:FindFirstChild(__z("\121\070\074\088\098\064\075\074\067\092"))
    return vm and vm:FindFirstChild(__z("\120\074\078\095\064\065\092"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\092\091\093\070\065\072") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\065\090\066\077\074\093") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\070\075\067\074")}

local function applyConfig(panic)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\101\064\070\065\015\078\015\066\078\091\076\071\015\078\065\075\015\067\074\091\015\091\071\074\015\088\074\078\095\064\065\015\066\064\075\074\067\092\015\067\064\078\075"))
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\123\071\074\015\074\065\072\070\065\074\015\070\092\015\078\067\093\074\078\075\086\015\093\090\065\065\070\065\072"))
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
    _G.__RSC_NOTIFY_STYLE = __z("\077\064\091\071")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\002\002\015\095\078\065\070\076") or nil
    _G.__RSC_PROGRESS = {0, __z("\124\091\078\093\091\070\065\072")}

    Busy.on, Busy.stage = true, __z("\095\093\074\095\078\093\070\065\072")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\073\090\065\076\091\070\064\065") then
            Busy.stage = __z("\075\074\067\091\078\015\078\095\095\067\086")
            crumb(__z("\093\090\065\021\015\075\074\067\091\078\015\078\095\095\067\086"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\110\095\095\067\070\074\075\015\076\071\078\065\072\074\092"))
        end

        crumb(__z("\093\090\065\021\015\092\091\078\093\091"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\067\064\078\075\070\065\072\015\074\065\072\070\065\074")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\073\090\065\076\091\070\064\065") then
            error(__z("\108\064\090\067\075\015\065\064\091\015\076\064\066\095\070\067\074\015\091\071\074\015\074\065\072\070\065\074\021\015") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\074\065\072\070\065\074\015\093\090\065\065\070\065\072")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\124\074\093\089\074\093\015\076\071\078\065\072\074\075\015\088\071\070\067\074\015\078\095\095\067\086\070\065\072\015\002\015\093\090\065\015\070\091\015\078\072\078\070\065"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\091\078\077\067\074") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\091\078\077\067\074") and #probs or 0
                Busy.stage = __z("\075\064\065\074")
                crumb(__z("\093\090\065\021\015\075\064\065\074"))
                return string.format(__z("\110\095\095\067\070\074\075\015\007\010\092\006\010\092"), label, n > 0 and (", " .. n .. __z("\015\088\078\093\065\070\065\072\007\092\006")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\123\071\074\015\074\065\072\070\065\074\015\075\070\075\015\065\064\091\015\073\070\065\070\092\071\015\088\070\091\071\070\065\015\030\026\031\092"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\092\091\093\070\065\072") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\090\065\068\065\064\088\065")
        crumb(__z("\093\090\065\021\015\073\078\070\067\074\075\015\078\091\015") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\010\092\015\073\078\070\067\074\075\015\002\015\010\092"), stage, tostring(note):sub(1, 140))
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\103\091\091\095\124\074\093\089\070\076\074")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog()
    task.spawn(function()
        local body = fetch(SITE .. __z("\092\068\070\065\112\070\076\064\065\112\066\078\095\001\069\092\064\065"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\091\078\077\067\074") then
            setStatus(false, __z("\123\071\074\015\092\068\070\065\015\067\070\092\091\015\075\070\075\015\065\064\091\015\075\064\088\065\067\064\078\075"))
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\122\065\064\077\091\078\070\065\078\077\067\074") and type(list) == __z("\091\078\077\067\074") then
                local names = {}
                info[weapon] = {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\092\091\093\070\065\072") and skin ~= __z("\124\091\078\065\075\078\093\075") and skin ~= __z("\107\074\073\078\090\067\091") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\091\078\077\067\074") then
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
        setStatus(true, __z("\010\075\015\088\074\078\095\064\065\092\003\015\010\075\015\092\068\070\065\092\015\067\064\078\075\074\075"), #weapons, n)
    end)
end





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
applyAccent(__z("\026\025\023\076\073\073"))

local POOL, CACHE, USED = {sq = {}, tx = {}}, {sq = {}, tx = {}}, {sq = 0, tx = 0}
local KINDS = {sq = __z("\124\094\090\078\093\074"), tx = __z("\123\074\087\091")}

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
    place(o, c, __z("\127\064\092\070\091\070\064\065"), x, y)
    place(o, c, __z("\124\070\085\074"), w, h)
    put(o, c, __z("\108\064\067\064\093"), color or COL.card)
    put(o, c, __z("\105\070\067\067\074\075"), true)
    put(o, c, __z("\108\064\093\065\074\093"), radius or 0)
    put(o, c, __z("\117\102\065\075\074\087"), z or 1)
    put(o, c, __z("\121\070\092\070\077\067\074"), true)
end

local function text(s, x, y, color, size, z, bold, center)
    s = tostring(s or "")
    if s == "" then return end
    size = size or 12
    local o, c = take("tx")
    put(o, c, __z("\123\074\087\091"), s)
    put(o, c, __z("\124\070\085\074"), size)
    put(o, c, __z("\105\064\065\091"), bold and FONT_B or FONT)
    put(o, c, __z("\108\064\067\064\093"), color or COL.text)
    put(o, c, __z("\117\102\065\075\074\087"), z or 5)
    put(o, c, __z("\108\074\065\091\074\093"), center and true or false)
    place(o, c, __z("\127\064\092\070\091\070\064\065"), math.floor(x), math.floor(y))
    put(o, c, __z("\121\070\092\070\077\067\074"), true)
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
            local ok, obj = pcall(Drawing.new, __z("\123\074\087\091"))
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
                if okB and type(w) == __z("\065\090\066\077\074\093") and w > 0 then return w end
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





local M = {x = -1, y = -1, down = false, press = false, release = false,
           px = 0, py = 0, dragged = false, took = false, wheel = 0}
local mouse, mouseAt = nil, 0
local keys, focus, backspaceAt = {}, nil, 0

do
    pcall(function()
        M.conn = game:GetService(__z("\122\092\074\093\102\065\095\090\091\124\074\093\089\070\076\074")).InputChanged:Connect(function(input)
            if tostring(input.UserInputType):match(__z("\098\064\090\092\074\120\071\074\074\067\011")) then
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
        pcall(function() mouse = game:GetService(__z("\127\067\078\086\074\093\092")).LocalPlayer:GetMouse() end)
    end
    local ok = pcall(function()
        M.x = mouse.X
        M.y = mouse.Y + Cfg.mouseOffset
    end)
    if not ok then M.x, M.y = -1, -1 end
    local active = true
    if type(isrbxactive) == __z("\073\090\065\076\091\070\064\065") then
        local okA, v = pcall(isrbxactive)
        active = okA and v ~= false
    end
    local down = false
    if active and type(ismouse1pressed) == __z("\073\090\065\076\091\070\064\065") then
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
for i = 0, 9  do TYPED[0x30 + i] = {tostring(i), (__z("\006\014\111\012\011\010\113\009\005\007")):sub(i + 1, i + 1)} end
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





local function pickSkin(weapon, skin)
    if skin == nil then
        guarded(function() setMapping(__z("\092\068\070\065\092"), weapon, nil) end, weapon)
    else
        guarded(function() setMapping(__z("\092\068\070\065\092"), weapon, skin) end, skin)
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





local TABS = {__z("\124\068\070\065\092"), __z("\108\064\092\066\074\091\070\076\092"), __z("\106\087\091\093\078\092"), __z("\099\070\077\093\078\093\086"), __z("\124\074\091\091\070\065\072\092")}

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
    if #items == 0 then text(__z("\097\064\091\071\070\065\072\015\071\074\093\074\015\086\074\091\001"), x + 4, y + 6, COL.faint, 12, 5) end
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
            if (SLOT_MAP[wp] or __z("\096\091\071\074\093")) == slot then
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
        resetScroll(__z("\088\074\078\095\064\065\092"))
    end

    textbox(__z("\088\074\078\095\064\065\124\074\078\093\076\071"), x + PAD, y + 46, leftW - PAD * 2, 26, __z("\124\074\078\093\076\071\015\088\074\078\095\064\065\092\001\001\001"))
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or __z("\096\091\071\074\093")) == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            local n = swapCount(wp)
            list[#list + 1] = {
                name = wp,
                sub = cur or (n > 0 and (n .. (n == 1 and __z("\015\092\088\078\095") or __z("\015\092\088\078\095\092"))) or nil),
            }
        end
    end

    local ROW = 34
    local listX, listY = x + PAD, y + 80
    local listW, listH = leftW - PAD * 2, h - 92
    local vis = math.max(1, math.floor(listH / ROW))
    local first = scroller(__z("\088\074\078\095\064\065\092"), listX, listY, listW - 8, listH, #list, vis)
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
                resetScroll(__z("\092\068\070\065\092"))
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and __z("\097\064\015\088\074\078\095\064\065\015\066\078\091\076\071\074\092\001") or __z("\099\064\078\075\070\065\072\015\091\071\074\015\067\070\092\091\001\001\001"),
            listX + 4, listY + 8, COL.faint, 12, 5)
    end

    rect(rightX, y, rightW, h, COL.card, 3, 8)
    if not S.weapon then
        text(__z("\127\070\076\068\015\078\015\088\074\078\095\064\065\015\064\065\015\091\071\074\015\067\074\073\091\001"), rightX + 14, y + 16, COL.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 150, 14, true), rightX + 14, y + 12, COL.text, 14, 6, true)
    textbox(__z("\092\068\070\065\124\074\078\093\076\071"), rightX + 14, y + 38, rightW - 28, 26, __z("\124\074\078\093\076\071\015\092\068\070\065\092\001\001\001"))
    local mp = seg(rightX + 14, y + 72, math.min(rightW - 28, 200), 26,
        {__z("\124\088\070\091\076\071"), __z("\124\088\078\095")}, S.mode == __z("\124\088\070\091\076\071") and 1 or 2)
    if mp then
        S.mode = mp == 1 and __z("\124\088\070\091\076\071") or __z("\124\088\078\095")
        resetScroll(__z("\092\068\070\065\092"))
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = __z("\007\075\074\073\078\090\067\091\006"), sub = __z("\072\078\066\074\008\092\015\064\088\065")}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            items[#items + 1] = {name = n}
        end
    end

    if S.mode == __z("\124\088\070\091\076\071") then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid(__z("\092\068\070\065\092"), rightX + 14, y + 108, rightW - 28, h - 160, items, function(it)
            if it.name == __z("\007\075\074\073\078\090\067\091\006") then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.name == __z("\007\075\074\073\078\090\067\091\006") and nil or hit.name)
            setStatus(true, __z("\010\092\015\000\015\010\092"), S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        local info = owned
            and (__z("\086\064\090\015\064\088\065\015") .. fit(owned, rightW - 200, 11) .. __z("\015\015\002\017\015\015") .. fit(target or __z("\065\064\091\071\070\065\072"), rightW - 200, 11))
            or __z("\095\070\076\068\015\091\071\074\015\092\068\070\065\015\086\064\090\015\064\088\065\015\073\070\093\092\091")
        text(info, rightX + 14, y + 106, COL.dim, 11, 5)
        if owned and button(rightX + rightW - 96, y + 102, 82, 20, __z("\076\067\074\078\093")) then
            guarded(function() setSwap(S.weapon, owned, nil) end, owned)
            setStatus(true, __z("\124\088\078\095\015\076\067\074\078\093\074\075\015\073\064\093\015\010\092"), S.weapon)
        end
        local hit = tileGrid(__z("\092\068\070\065\092"), rightX + 14, y + 128, rightW - 28, h - 180, items, function(it)
            if owned then
                if it.name == __z("\007\075\074\073\078\090\067\091\006") then return target == nil end
                return it.name == target
            end
            return false
        end)
        if hit then
            if not owned then
                if hit.name ~= __z("\007\075\074\073\078\090\067\091\006") then
                    S.swapOwned[S.weapon] = hit.name
                    setStatus(true, __z("\118\064\090\015\064\088\065\015\010\092\015\002\015\065\064\088\015\095\070\076\068\015\091\071\074\015\067\064\064\068"), hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.name == __z("\007\075\074\073\078\090\067\091\006") and nil or hit.name) end, hit.name)
                setStatus(true, __z("\010\092\015\002\017\015\010\092"), owned, hit.name)
            end
        end
    end
    text(#names .. __z("\015\092\068\070\065\092"), rightX + 14, y + h - 20, COL.faint, 10, 5)
end

local function drawCosmetics(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    local KINDS = {{__z("\088\093\078\095\092"),__z("\120\093\078\095\092")},{__z("\073\070\065\070\092\071\074\093\092"),__z("\105\070\065\070\092\071\074\093\092")},{__z("\076\071\078\093\066\092"),__z("\108\071\078\093\066\092")}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(x + PAD, y + PAD, math.min(260, w - PAD * 2), 26,
        {__z("\120\093\078\095\092"),__z("\105\070\065\070\092\071\074\093\092"),__z("\108\071\078\093\066\092")}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll(__z("\076\064\092\096\088\065\074\075"))
        resetScroll(__z("\076\064\092\104\093\070\075"))
    end
    local kind = S.cosKind
    local lw = math.min(240, math.floor(w * 0.34))
    local values = S.values[kind] or {}

    rect(x + PAD, y + 48, lw, h - 60, COL.card, 3, 8)
    text(__z("\118\096\122\015\096\120\097"), x + PAD + 10, y + 56, COL.faint, 10, 5, true)
    textbox(__z("\076\064\092\096\088\065\074\075"), x + PAD + 10, y + 72, lw - 20, 26, __z("\124\074\078\093\076\071\001\001\001"))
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
    local first = scroller(__z("\076\064\092\096\088\065\074\075"), listX, listY, listW - 8, listH, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = listY + (i - first - 1) * 26
        if ry + 24 <= listY + listH then
            local sel = S.cosOwned[kind] == n
            rect(listX, ry, listW - 8, 24, sel and COL.hot or COL.panel, 3, 4)
            text(fit(n, listW - 22, 12, sel), listX + 8, ry + 6, sel and COL.text or COL.dim, 12, 5, sel)
            if clicked(listX, ry, listW - 8, 24) then
                S.cosOwned[kind] = n
                resetScroll(__z("\076\064\092\104\093\070\075"))
            end
        end
    end
    if #names == 0 then
        text(__z("\097\064\091\071\070\065\072\015\092\074\091\015\086\074\091\001"), listX + 4, listY + 4, COL.faint, 11, 5)
    end

    local rx = x + PAD + lw + PAD
    local rw = w - lw - PAD * 3
    rect(rx, y + 48, rw, h - 60, COL.card, 3, 8)
    local owned = S.cosOwned[kind]
    if not owned then
        text(__z("\127\070\076\068\015\092\064\066\074\091\071\070\065\072\015\086\064\090\015\064\088\065\015\064\065\015\091\071\074\015\067\074\073\091\001"), rx + 14, y + 58, COL.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 28, 14, true), rx + 14, y + 58, COL.text, 14, 6, true)
    text(__z("\067\064\064\068\092\015\067\070\068\074\015") .. tostring(values[owned] or __z("\065\064\091\071\070\065\072\015\086\074\091")), rx + 14, y + 78, COL.dim, 11, 5)
    textbox(__z("\076\064\092\123\078\093\072\074\091"), rx + 14, y + 98, rw - 28, 26, __z("\124\074\078\093\076\071\015\067\064\064\068\092\001\001\001"))
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = __z("\007\065\064\065\074\006")}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid(__z("\076\064\092\104\093\070\075"), rx + 14, y + 132, rw - 28, h - 148, items, function(it)
        if it.name == __z("\007\065\064\065\074\006") then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.name == __z("\007\065\064\065\074\006") and nil or hit.name)
        setStatus(true, __z("\010\092\015\000\015\010\092"), kind, hit.name)
    end
end

local EXTRAS = {
    {section = __z("\092\068\086\077\064\087"), key = __z("\127\093\074\092\074\091"), label = "Sky", kind = __z("\076\071\064\070\076\074"),
     values = {false,__z("\077\067\090\074"),__z("\092\095\078\076\074"),__z("\072\093\078\089\074\086\078\093\075"),__z("\092\090\075\075\074\065\015\075\074\078\091\071"),__z("\092\091\078\091\070\064\065"),__z("\088\074\092\091\064\088\065"),__z("\077\067\078\076\068"),__z("\072\093\078\086"),
               __z("\072\078\067\078\087\086"),__z("\078\090\093\064\093\078"),__z("\065\070\072\071\091"),__z("\065\064\093\091\071\074\093\065\015\067\070\072\071\091\092"),__z("\092\090\065\065\086\015\092\068\086"),__z("\066\070\065\074\076\093\078\073\091")}},
    {section = __z("\067\070\072\071\091\070\065\072"), key = __z("\127\093\074\092\074\091"), label = __z("\099\070\072\071\091\070\065\072"), kind = __z("\076\071\064\070\076\074"),
     values = {false,__z("\075\078\093\068"),__z("\066\078\091\076\071")}},
    {section = __z("\065\064\071\078\065\075\092"), key = "All", label = __z("\103\078\065\075\092"), kind = __z("\076\071\064\070\076\074"),
     values = {false,__z("\091\093\090\074")}, labels = {__z("\092\071\064\088\065"),__z("\071\070\075\075\074\065")}},
    {section = __z("\091\093\078\076\074\093\092"), key = __z("\108\064\067\064\093"), label = __z("\123\093\078\076\074\093\015\076\064\067\064\090\093"), kind = "hex"},
    {section = __z("\071\074\078\067\091\071\077\078\093"), key = __z("\124\091\086\067\074"), label = __z("\103\074\078\067\091\071\015\077\078\093"), kind = __z("\076\071\064\070\076\074"),
     values = {false,__z("\108\064\067\064\093"),__z("\125\078\070\065\077\064\088"),__z("\104\093\078\075\070\074\065\091"),__z("\103\074\078\067\091\071"),"Sky"}},
    {section = __z("\077\090\091\091\064\065\092"), key = __z("\104\093\074\074\065"), label = __z("\104\093\074\074\065\015\077\090\091\091\064\065\092"), kind = "hex"},
    {section = __z("\077\090\091\091\064\065\092"), key = __z("\109\067\090\074"), label = __z("\109\067\090\074\015\077\090\091\091\064\065\092"), kind = "hex"},
    {section = __z("\092\064\090\065\075\092"), key = "Hit", label = __z("\109\064\075\086\015\071\070\091\015\092\064\090\065\075"), kind = __z("\091\074\087\091")},
    {section = __z("\092\064\090\065\075\092"), key = __z("\108\093\070\091\070\076\078\067"), label = __z("\103\074\078\075\092\071\064\091\015\092\064\090\065\075"), kind = __z("\091\074\087\091")},
    {section = __z("\092\064\090\065\075\092"), key = __z("\100\070\067\067"), label = __z("\100\070\067\067\015\092\064\090\065\075"), kind = __z("\091\074\087\091")},
    {section = __z("\092\076\064\095\074"), key = __z("\108\067\074\078\093"), label = __z("\124\076\064\095\074\015\092\071\078\075\070\065\072"), kind = __z("\076\071\064\070\076\074"),
     values = {false,"on"}, labels = {__z("\072\078\066\074\008\092"),__z("\093\074\066\064\089\074\075")}},
}

local function drawExtras(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text(__z("\106\087\091\093\078\092"), x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    text(__z("\106\078\076\071\015\093\064\088\015\088\093\070\091\074\092\015\064\065\074\015\067\070\065\074\015\070\065\091\064\015\070\091\092\015\064\088\065\015\076\064\065\073\070\072\015\092\074\076\091\070\064\065\001"),
        x + PAD + 4, y + 32, COL.dim, 11, 5)
    local rowH = 40
    local listX, listY = x + PAD + 4, y + 58
    local listW, listH = w - PAD * 2 - 8, h - 90
    local vis = math.max(1, math.floor(listH / rowH))
    local first = scroller(__z("\074\087\091\093\078\092"), listX, listY, listW, listH, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = listY + (i - first - 1) * rowH
        if ry + 36 <= listY + listH then
            text(e.label, listX, ry + 8, COL.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            if cur then text(cur, listX, ry + 22, COL.faint, 10, 5) end

            if e.kind == __z("\076\071\064\070\076\074") then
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
                textbox(__z("\071\074\087\112") .. i, x + w - 300, ry + 4, 150, 28, __z("\093\093\072\072\077\077"))
                if button(x + w - 142, ry + 4, 98, 28, "Set") then
                    local v = trim(S.inputs[__z("\071\074\087\112") .. i] or ""):gsub("^#", ""):lower()
                    if v:match(__z("\113\010\087\010\087\010\087\010\087\010\087\010\087\011")) then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\010\092\015\092\074\091\015\091\064\015\012\010\092"), e.label, v)
                    else
                        setStatus(false, __z("\108\064\067\064\090\093\092\015\078\093\074\015\092\070\087\015\071\074\087\015\075\070\072\070\091\092\003\015\067\070\068\074\015\073\073\025\025\076\076"))
                    end
                end
            else
                textbox(__z("\091\087\091\112") .. i, x + w - 300, ry + 4, 150, 28, __z("\078\092\092\074\091\015\070\075"))
                if button(x + w - 142, ry + 4, 98, 28, "Set") then
                    local v = trim(S.inputs[__z("\091\087\091\112") .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\010\092\015\092\074\091\015\091\064\015\010\092"), e.label, v)
                    else
                        setStatus(false, __z("\123\071\078\091\015\065\074\074\075\092\015\078\065\015\078\092\092\074\091\015\070\075\003\015\075\070\072\070\091\092\015\064\065\067\086"))
                    end
                end
            end
        end
    end
end

local function drawLibrary(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text(__z("\099\070\077\093\078\093\086"), x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format(__z("\010\075\015\078\075\075\074\075\003\015\010\075\015\093\074\066\064\089\074\075\015\092\070\065\076\074\015\091\071\074\015\067\078\092\091\015\092\078\089\074"), #view.added, #view.removed),
        x + PAD + 4, y + 32, COL.dim, 11, 5)

    local cy = y + 56
    local bw = math.floor((w - PAD * 2 - 8 - 24) / 4)
    local bx = x + PAD + 4
    if button(bx, cy, bw, 28, __z("\108\064\095\086\015\076\064\065\073\070\072")) then
        local ok = type(setclipboard) == __z("\073\090\065\076\091\070\064\065") and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and __z("\108\064\065\073\070\072\015\076\064\095\070\074\075") or __z("\108\067\070\095\077\064\078\093\075\015\090\065\078\089\078\070\067\078\077\067\074"))
    end
    if button(bx + bw + 8, cy, bw, 28, __z("\108\064\095\086\015\076\064\075\074")) then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, __z("\077\078\092\074\025\027\015\070\092\015\065\064\091\015\078\089\078\070\067\078\077\067\074\015\071\074\093\074"))
        else
            local ok = type(setclipboard) == __z("\073\090\065\076\091\070\064\065") and pcall(setclipboard, code)
            setStatus(ok, ok and __z("\124\071\078\093\074\015\076\064\075\074\015\076\064\095\070\074\075") or __z("\108\067\070\095\077\064\078\093\075\015\090\065\078\089\078\070\067\078\077\067\074"))
        end
    end
    if button(bx + (bw + 8) * 2, cy, bw, 28, __z("\102\066\095\064\093\091")) then
        local ok, body = pcall(readfile, __z("\093\070\089\078\067\092\112\070\066\095\064\093\091\001\091\087\091"))
        local t = ok and H.decode(body) or nil
        if not t then
            setStatus(false, __z("\127\090\091\015\078\015\076\064\065\073\070\072\015\064\093\015\078\065\015\125\124\108\030\015\076\064\075\074\015\070\065\015\093\070\089\078\067\092\112\070\066\095\064\093\091\001\091\087\091"))
        elseif S.dirty then
            setStatus(false, __z("\124\078\089\074\015\064\093\015\075\070\092\076\078\093\075\015\086\064\090\093\015\076\071\078\065\072\074\092\015\073\070\093\092\091"))
        else
            history_push(S.base or "")
            if pcall(writefile, FILE, t) then
                loadConfig()
                setStatus(true, __z("\102\066\095\064\093\091\074\075\015\002\015\091\071\074\015\064\067\075\015\076\064\065\073\070\072\015\070\092\015\070\065\015\091\071\074\015\071\070\092\091\064\093\086"))
            else
                setStatus(false, __z("\102\066\095\064\093\091\015\088\093\070\091\074\015\073\078\070\067\074\075"))
            end
        end
    end
    if button(bx + (bw + 8) * 3, cy, bw, 28, __z("\124\078\089\074\015\065\064\088")) then
        if saveConfig() then setStatus(true, __z("\124\078\089\074\075\015\002\015\095\093\074\092\092\015\110\095\095\067\086")) end
    end

    cy = cy + 42
    text(__z("\099\064\078\075\064\090\091\092"), x + PAD + 4, cy, COL.text, 12, 6, true)
    cy = cy + 20
    local lw = math.floor((w - PAD * 2 - 8 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + PAD + 4 + (n - 1) * (lw + 8)
        local slot = list[n]
        rect(sx, cy, lw, 54, COL.card, 3, 6)
        text(fit(slot and slot.name or (__z("\106\066\095\091\086\015") .. n), lw - 12, 11, slot and true or false),
            sx + 6, cy + 6, slot and COL.text or COL.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 18) / 2)
        if button(sx + 6, cy + 26, half, 22, __z("\124\078\089\074")) then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and (__z("\124\078\089\074\075\015\078\092\015") .. name) or __z("\099\064\078\075\064\090\091\015\092\078\089\074\015\073\078\070\067\074\075"))
        end
        if button(sx + 12 + half, cy + 26, half, 22, "Use", false, not slot) then
            if S.dirty then
                setStatus(false, __z("\124\078\089\074\015\064\093\015\075\070\092\076\078\093\075\015\086\064\090\093\015\076\071\078\065\072\074\092\015\073\070\093\092\091"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, slot.text)
                loadConfig()
                setStatus(true, __z("\124\088\070\091\076\071\074\075\015\091\064\015\010\092\015\002\015\095\093\074\092\092\015\110\095\095\067\086"), slot.name)
            end
        end
    end

    cy = cy + 70
    text(__z("\103\070\092\091\064\093\086"), x + PAD + 4, cy, COL.text, 12, 6, true)
    cy = cy + 20
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 26 > y + h - 6 or shown >= 5 then break end
        text(e.stamp .. __z("\015\015\002\015\015") .. (e.changes or 0) .. __z("\015\067\070\065\074\092\015\075\070\073\073\074\093"),
            x + PAD + 6, cy + 6, COL.dim, 11, 5)
        if button(x + w - 166, cy, 146, 22, __z("\127\090\091\015\077\078\076\068")) then
            if S.dirty then
                setStatus(false, __z("\124\078\089\074\015\064\093\015\075\070\092\076\078\093\075\015\086\064\090\093\015\076\071\078\065\072\074\092\015\073\070\093\092\091"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, __z("\125\074\092\091\064\093\074\075\015\010\092\015\002\015\095\093\074\092\092\015\110\095\095\067\086"), e.stamp)
            end
        end
        cy = cy + 26
        shown = shown + 1
    end
    if #view.list == 0 then
        text(__z("\097\064\091\071\070\065\072\015\086\074\091\015\002\015\070\091\015\073\070\067\067\092\015\078\092\015\086\064\090\015\092\078\089\074\001"), x + PAD + 6, cy + 6, COL.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function drawSettings(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text(__z("\124\074\091\091\070\065\072\092"), x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    local leftX = x + PAD + 4
    local rightEdge = x + w - PAD - 8
    local cy = y + 44
    local function row(label, hint)
        text(label, leftX, cy + 6, COL.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 210, 10), leftX, cy + 22, COL.faint, 10, 5)
    end
    local function advance() cy = cy + 44 end

    row(__z("\124\071\064\088\015\000\015\071\070\075\074\015\068\074\086"), BIND == __z("\091\064\072\072\067\074") and __z("\127\093\074\092\092\015\091\071\074\015\068\074\086\015\065\064\088\015\002\015\106\092\076\015\076\078\065\076\074\067\092") or __z("\108\067\070\076\068\003\015\091\071\074\065\015\095\093\074\092\092\015\078\015\068\074\086"))
    if button(rightEdge - 180, cy, 180, 28, BIND == __z("\091\064\072\072\067\074") and __z("\127\093\074\092\092\015\078\015\068\074\086\001\001\001") or keyName(Cfg.toggle), BIND == __z("\091\064\072\072\067\074")) then
        BIND, BIND_HELD = __z("\091\064\072\072\067\074"), {}
    end
    advance()

    row(__z("\127\078\065\070\076\015\068\074\086"), __z("\125\090\065\092\015\091\071\074\015\074\065\072\070\065\074\015\064\065\015\078\065\015\074\066\095\091\086\015\076\064\065\073\070\072\015\002\015\095\090\091\092\015\091\071\074\015\072\078\066\074\008\092\015\067\064\064\068\015\077\078\076\068"))
    if button(rightEdge - 180, cy, Cfg.panic and 96 or 180, 28,
        BIND == __z("\095\078\065\070\076") and __z("\127\093\074\092\092\015\078\015\068\074\086\001\001\001") or (Cfg.panic and keyName(Cfg.panic) or __z("\097\064\091\015\092\074\091")), BIND == __z("\095\078\065\070\076")) then
        BIND, BIND_HELD = __z("\095\078\065\070\076"), {}
    end
    if Cfg.panic and button(rightEdge - 78, cy, 78, 28, __z("\108\067\074\078\093")) then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row(__z("\110\090\091\064\002\078\095\095\067\086\015\064\065\015\069\064\070\065"), __z("\125\090\065\092\015\064\065\076\074\015\095\074\093\015\092\074\093\089\074\093\015\088\071\074\065\015\091\071\074\015\088\074\078\095\064\065\015\073\064\067\075\074\093\015\070\092\015\093\074\078\075\086"))
    local a = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.autoapply and 2 or 1)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row(__z("\124\078\073\074\015\066\064\075\074"), __z("\124\068\070\065\092\003\015\088\093\078\095\092\003\015\073\070\065\070\092\071\074\093\092\015\078\065\075\015\076\071\078\093\066\092\015\064\065\067\086"))
    local s2 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.safe and 2 or 1)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row(__z("\124\091\093\070\076\091\015\074\065\072\070\065\074"), __z("\099\064\076\078\067\015\074\065\072\070\065\074\015\073\070\067\074\015\064\065\067\086\015\002\015\065\074\089\074\093\015\075\064\088\065\067\064\078\075\092"))
    local s3 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.strictEngine and 2 or 1)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row(__z("\097\064\091\070\073\070\076\078\091\070\064\065\092"), __z("\123\071\074\015\074\065\072\070\065\074\008\092\015\095\064\095\090\095\092"))
    local s4 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.notify and 2 or 1)
    if s4 then Cfg.notify = s4 == 2; saveSettings() end
    advance()

    row(__z("\110\076\076\074\065\091"), __z("\109\090\091\091\064\065\092\015\078\065\075\015\071\070\072\071\067\070\072\071\091\092"))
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

    row(__z("\099\070\092\091\092"), __z("\107\064\088\065\067\064\078\075\015\091\071\074\015\088\074\078\095\064\065\015\078\065\075\015\092\068\070\065\015\067\070\092\091\015\078\072\078\070\065"))
    if button(rightEdge - 180, cy, 180, 28, __z("\125\074\067\064\078\075\015\067\070\092\091\092")) then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row(__z("\108\093\078\092\071\015\091\093\078\070\067"), crashed and (__z("\067\078\092\091\015\093\090\065\015\092\091\064\095\095\074\075\015\078\091\021\015") .. crashed) or __z("\091\071\074\015\067\078\092\091\015\093\090\065\015\073\070\065\070\092\071\074\075"))
    if button(rightEdge - 180, cy, 180, 28, __z("\108\067\074\078\093\015\091\093\078\070\067")) then
        pcall(writefile, CRUMB, "")
        setStatus(true, __z("\108\093\078\092\071\015\091\093\078\070\067\015\076\067\074\078\093\074\075"))
    end
    advance()

    row(__z("\122\065\067\064\078\075"), __z("\125\074\066\064\089\074\092\015\091\071\074\015\088\070\065\075\064\088\015\090\065\091\070\067\015\091\071\074\015\092\076\093\070\095\091\015\093\090\065\092\015\078\072\078\070\065"))
    if button(rightEdge - 180, cy, 180, 28, __z("\122\065\067\064\078\075")) then S.unload = true end
end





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
                if which == __z("\095\078\065\070\076") then Cfg.panic = vk else Cfg.toggle = vk end
                saveSettings()
                setStatus(true, __z("\010\092\015\077\064\090\065\075\015\091\064\015\010\092"),
                    which == __z("\095\078\065\070\076") and __z("\127\078\065\070\076\015\068\074\086") or __z("\124\071\064\088\000\071\070\075\074\015\068\074\086"), keyName(vk))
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
    text(__z("\127\125\102\124\098"), x + 16, y + 10, COL.accent, 16, 6, true)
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
        text(__z("\127\078\072\074\015\074\093\093\064\093\021\015") .. PAGE_ERR, x + 20, body + 8, COL.bad, 11, 9)
    end

    local fy = y + h - 38
    rect(x, fy - 2, w, 1, COL.line, 2)

    local applyX = x + w - FOOT.rightMargin - FOOT.applyW
    local saveX  = applyX - FOOT.gap - FOOT.saveW
    local hintX  = saveX - FOOT.gap - FOOT.hintW
    local statusW = hintX - (x + 16) - 10

    text(fit(S.status, statusW, 12), x + 16, fy + 10, S.ok and COL.dim or COL.bad, 12, 5)
    text(keyName(Cfg.toggle) .. __z("\015\071\070\075\074\092"), hintX, fy + 10, COL.faint, 11, 5)

    local staged = queueCount()
    local canSave = S.dirty or staged > 0
    if button(saveX, fy + 4, FOOT.saveW, 28,
        staged > 0 and (__z("\124\078\089\074\015") .. staged) or __z("\124\078\089\074"), false, not canSave) then
        if saveConfig() then setStatus(true, __z("\124\078\089\074\075\015\002\015\095\093\074\092\092\015\110\095\095\067\086")) end
    end
    if button(applyX, fy + 4, FOOT.applyW, 28, Busy.on and __z("\120\064\093\068\070\065\072\001\001\001") or __z("\110\095\095\067\086"), true, Busy.on) then
        task.spawn(function() applyConfig(false) end)
    end

    for i = 0, 2 do
        rect(x + w - 6 - i * 5, y + h - 3, 4, 1, COL.faint, 6)
    end
end





local ALIVE = true

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    if type(setrobloxinput) == __z("\073\090\065\076\091\070\064\065") then pcall(setrobloxinput, true) end
    if _G.__PRISM_TOKEN == TOKEN then _G.__PRISM_TOKEN = nil end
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
        if type(setrobloxinput) == __z("\073\090\065\076\091\070\064\065") then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= __z("\092\091\093\070\065\072") or cur:find("%S") == nil then return false, __z("\065\064\015\076\064\065\073\070\072") end
    if Cfg.strictEngine and not localEngine() then return false, __z("\065\064\015\067\064\076\078\067\015\074\065\072\070\065\074") end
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
            print(__z("\116\127\125\102\124\098\114\015\097\064\091\015\125\102\121\110\099\124\015\002\015\088\070\065\075\064\088\015\092\091\078\086\092\015\064\073\073"))
            break
        end
        if S.unload then break end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, __z("\122\102\021\015\010\092"), msg:sub(1, 130))
                print(__z("\116\127\125\102\124\098\114\015\122\102\021\015") .. msg)
            end
        end
        task.wait()
    end
    stop()
end)





pcall(loadSettings)
pcall(loadConfig)
applyAccent(Cfg.accent)

_G.__PRISM = {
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

setStatus(true, __z("\125\074\078\075\086\015\002\015\010\075\015\076\064\065\073\070\072\015\067\070\065\074\092"), #S.lines)
loadCatalog()
autoLoop()

if type(notify) == __z("\073\090\065\076\091\070\064\065") then
    pcall(notify, __z("\067\064\078\075\074\075\015\002\015") .. keyName(Cfg.toggle) .. __z("\015\064\095\074\065\092\015\091\071\074\015\088\070\065\075\064\088"), __z("\127\125\102\124\098"), 5)
end
print(__z("\116\127\125\102\124\098\015") .. VERSION .. __z("\114\015\093\074\078\075\086\015\002\015") .. keyName(Cfg.toggle) .. __z("\015\091\064\072\072\067\074\092\015\091\071\074\015\088\070\065\075\064\088"))
