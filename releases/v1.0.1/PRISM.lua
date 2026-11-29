-- built 2026-11-28 22:45 | key 227
__Q=227
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end







local VERSION   = __z("\210\205\211\205\210")
local FILE      = __z("\145\138\149\130\143\144\188\128\140\141\133\138\132\205\143\150\130")
local BACKUP    = __z("\145\138\149\130\143\144\188\128\140\141\133\138\132\205\129\130\128\136\150\147\205\143\150\130")
local SETTINGS  = __z("\147\145\138\144\142\188\144\134\151\151\138\141\132\144\205\151\155\151")
local HISTORY   = __z("\147\145\138\144\142\188\139\138\144\151\140\145\154\205\151\155\151")
local CRUMB     = __z("\147\145\138\144\142\188\128\145\130\144\139\205\151\155\151")
local PINFILE   = __z("\147\145\138\144\142\188\134\141\132\138\141\134\188\147\138\141\205\151\155\151")
local LOADOUT   = __z("\147\145\138\144\142\188\143\140\130\135\140\150\151\188")
local CACHEDIR  = __z("\147\145\138\144\142\188\128\130\128\139\134")
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = __z("\206\206\163\163\195")
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    __z("\177\138\149\130\143\144\176\136\138\141\176\148\130\147\147\134\145\205\143\150\130"),
    __z("\148\140\145\136\144\147\130\128\134\204\177\138\149\130\143\144\176\136\138\141\176\148\130\147\147\134\145\205\143\150\130"),
    __z("\144\128\145\138\147\151\144\204\177\138\149\130\143\144\176\136\138\141\176\148\130\147\147\134\145\205\143\150\130"),
}
local ENGINE_URL = __z("\139\151\151\147\144\217\204\204\145\130\148\205\132\138\151\139\150\129\150\144\134\145\128\140\141\151\134\141\151\205\128\140\142\204\174\130\145\151\138\141\138\136\130\148\144\204\177\138\149\130\143\144\176\136\138\141\160\139\130\141\132\134\145\165\182\175\175\174\162\183\160\171\162\204\145\134\133\144\204\139\134\130\135\144\204\142\130\138\141\204\142\130\138\141\205\143\150\130")
local SITE       = __z("\139\151\151\147\144\217\204\204\142\130\145\151\138\141\138\136\130\148\144\205\132\138\151\139\150\129\205\138\140\204\145\138\149\130\143\144\206\144\136\138\141\144\204")

local ACCENTS = {__z("\214\213\219\128\133\133"),__z("\219\129\214\128\133\213"),__z("\134\128\215\219\218\218"),__z("\134\133\215\215\215\215"),__z("\133\218\212\208\210\213"),__z("\134\130\129\208\211\219"),__z("\209\209\128\214\214\134"),__z("\210\215\129\219\130\213"),__z("\211\213\129\213\135\215"),__z("\134\214\134\212\134\129")}

local PAD, GAP = 14, 10
local TILE_W, TILE_H = 116, 118
local IMG_MAX = 180          
local IMG_DECODE_GAP = 0.06  

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\162\144\144\130\150\143\151\195\177\138\133\143\134"),"Bow",__z("\161\150\145\144\151\195\177\138\133\143\134"),__z("\160\145\140\144\144\129\140\148"),__z("\167\138\144\151\140\145\151\138\140\141"),__z("\166\141\134\145\132\154\195\177\138\133\143\134"),__z("\165\143\130\142\134\151\139\145\140\148\134\145"),
        __z("\164\145\134\141\130\135\134\195\175\130\150\141\128\139\134\145"),__z("\164\150\141\129\143\130\135\134"),__z("\174\138\141\138\132\150\141"),__z("\179\130\138\141\151\129\130\143\143\195\164\150\141"),__z("\179\134\145\142\130\133\145\140\144\151"),"RPG",__z("\176\139\140\151\132\150\141"),__z("\176\141\138\147\134\145"),__z("\180\138\143\135\128\130\151")},
    Secondary = {__z("\167\130\132\132\134\145\144"),__z("\166\141\134\145\132\154\195\179\138\144\151\140\143\144"),__z("\166\155\140\132\150\141"),__z("\165\143\130\145\134\195\164\150\141"),__z("\171\130\141\135\132\150\141"),__z("\177\134\149\140\143\149\134\145"),__z("\176\139\140\145\151\154"),__z("\176\143\138\141\132\144\139\140\151"),
        __z("\176\147\145\130\154"),"Uzi",__z("\180\130\145\147\134\145")},
    Melee = {__z("\161\130\151\151\143\134\195\162\155\134"),__z("\160\139\130\138\141\144\130\148"),__z("\165\138\144\151\144"),__z("\168\130\151\130\141\130"),__z("\168\141\138\133\134"),__z("\174\130\150\143"),__z("\177\138\140\151\195\176\139\138\134\143\135"),__z("\176\128\154\151\139\134"),__z("\176\147\134\130\145"),__z("\183\145\140\148\134\143")},
    Utility = {__z("\165\143\130\144\139\129\130\141\132"),__z("\165\145\134\134\153\134\195\177\130\154"),__z("\164\145\130\147\147\143\134\145"),__z("\164\145\134\141\130\135\134"),__z("\169\150\142\147\195\179\130\135"),__z("\174\134\135\136\138\151"),__z("\174\140\143\140\151\140\149"),__z("\176\130\151\128\139\134\143"),
        __z("\176\142\140\136\134\195\164\145\134\141\130\135\134"),__z("\176\150\129\144\147\130\128\134\195\183\145\138\147\142\138\141\134"),__z("\180\130\145\195\171\140\145\141"),__z("\180\130\145\147\144\151\140\141\134")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER  = {__z("\179\145\138\142\130\145\154"),__z("\176\134\128\140\141\135\130\145\154"),__z("\174\134\143\134\134"),__z("\182\151\138\143\138\151\154"),__z("\172\151\139\134\145")}
local SLOT_LABELS = {All = "All", Primary = __z("\179\145\138\142\130\145\154"), Secondary = __z("\176\134\128\140\141\135\130\145\154"),
                     Melee = __z("\174\134\143\134\134"), Utility = __z("\182\151\138\143\138\151\154"), Other = __z("\172\151\139\134\145")}

local KEY_NAMES = {
    [0x08]=__z("\161\130\128\136\144\147\130\128\134"),[0x09]="Tab",[0x0D]=__z("\166\141\151\134\145"),[0x14]=__z("\160\130\147\144\175\140\128\136"),[0x20]=__z("\176\147\130\128\134"),
    [0x21]=__z("\179\130\132\134\182\147"),[0x22]=__z("\179\130\132\134\167\140\148\141"),[0x23]="End",[0x24]=__z("\171\140\142\134"),[0x25]=__z("\175\134\133\151"),[0x26]="Up",
    [0x27]=__z("\177\138\132\139\151"),[0x28]=__z("\167\140\148\141"),[0x2D]=__z("\170\141\144\134\145\151"),[0x2E]=__z("\167\134\143\134\151\134"),[0xA0]=__z("\175\176\139\138\133\151"),
    [0xA1]=__z("\177\176\139\138\133\151"),[0xA2]=__z("\175\160\151\145\143"),[0xA3]=__z("\177\160\151\145\143"),[0xA4]=__z("\175\162\143\151"),[0xA5]=__z("\177\162\143\151"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\168\134\154\195") .. tostring(vk)) end

assert(Drawing and type(Drawing.new) == __z("\133\150\141\128\151\138\140\141"), __z("\167\145\130\148\138\141\132\195\143\138\129\145\130\145\154\195\145\134\146\150\138\145\134\135"))
assert(type(readfile) == __z("\133\150\141\128\151\138\140\141") and type(writefile) == __z("\133\150\141\128\151\138\140\141")
   and type(isfile) == __z("\133\150\141\128\151\138\140\141"), __z("\133\138\143\134\195\133\150\141\128\151\138\140\141\144\195\145\134\146\150\138\145\134\135"))

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__PRISM) == __z("\151\130\129\143\134") and type(_G.__PRISM.stop) == __z("\133\150\141\128\151\138\140\141") then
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
applyAccent(__z("\214\213\219\128\133\133"))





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

local function trim(s) return (tostring(s or ""):match(__z("\189\198\144\201\203\205\206\202\198\144\201\199"))) end

local function heading(l)
    local h = l:match(__z("\189\198\144\201\198\184\198\144\201\203\205\206\202\198\144\201\198\190\198\144\201\199"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end

local function kv(l)
    if l:match(__z("\189\198\144\201\198\206\198\206")) then return nil end
    local k, v = l:match(__z("\189\198\144\201\203\184\189\222\190\206\202\198\144\201\222\198\144\201\203\205\206\202\198\144\201\199"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end

local function swapline(l)
    local w, o, t = l:match(__z("\189\198\144\201\203\184\189\159\190\206\202\198\144\201\159\198\144\201\203\184\189\221\190\206\202\198\144\201\221\198\144\201\203\205\206\202\198\144\201\199"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\176\151\130\145\151\138\141\132\205\205\205"), ok = true,
    tab = __z("\176\136\138\141\144"), mode = __z("\176\148\138\151\128\139"),
    weapon = nil, slotTab = "All",
    swapOwned = {},
    cosKind = __z("\148\145\130\147\144"), cosOwned = {},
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
    local sec = __z("\144\136\138\141\144")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\144\136\138\141\144") and swapline(l) then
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
    if type(raw) ~= __z("\144\151\145\138\141\132") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\144\136\138\141\144"), false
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
        if section == __z("\144\136\138\141\144") then
            at = 1
        else
            cur = __z("\144\136\138\141\144")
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
    local out, sec, last = {}, __z("\144\136\138\141\144"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\144\136\138\141\144") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\144\136\138\141\144") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\144\136\138\141\144"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\195\206\221\195") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\144\136\138\141\144") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\135\134\133\130\150\143\151") and low ~= __z("\144\151\130\141\135\130\145\135") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\133\138\141\138\144\139\134\145\144") or sec == __z("\128\139\130\145\142\144") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\128\139\130\145\142\144")) and (v:match(__z("\189\203\176\134\130\144\140\141\195\198\135\200\202\198\144")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\176\130\142\134\195\143\140\140\136\195\140\141\195\151\148\140\195\143\138\141\134\144\207\195\151\139\134\195\134\141\132\138\141\134\195\144\136\138\147\144\195\151\139\134\142\217\195") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\198\144\195\138\144\195\130\143\145\134\130\135\154\195\150\144\134\135\195\129\154\195\130\141\140\151\139\134\145\195\143\138\141\134"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\177\134\143\140\130\135\195\151\139\134\195\128\140\141\133\138\132\195\129\134\133\140\145\134\195\144\130\149\138\141\132"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\183\139\134\195\128\140\141\133\138\132\195\128\139\130\141\132\134\135\195\140\150\151\144\138\135\134\195\151\139\138\144\195\148\138\141\135\140\148\195\206\195\177\134\143\140\130\135\195\133\138\145\144\151"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\144\151\145\138\141\132") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\161\130\128\136\150\147\195\133\130\138\143\134\135\195\206\195\141\140\151\139\138\141\132\195\148\145\138\151\151\134\141"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\144\151\145\138\141\132") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\180\145\138\151\134\195\135\138\135\195\141\140\151\195\149\134\145\138\133\154\195\206\195\145\140\143\143\134\135\195\129\130\128\136"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\144\151\145\138\141\132") then return out end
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
    if type(body) ~= __z("\144\151\145\138\141\132") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\198\186\206\198\142\206\198\135\195\198\171\217\198\174"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\134\130\145\143\138\134\145"), text = body})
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

function H.loadoutPath(n) return LOADOUT .. tostring(n) .. __z("\205\143\150\130") end

function H.loadout(n)
    local ok, body = pcall(readfile, H.loadoutPath(n))
    if not ok or type(body) ~= __z("\144\151\145\138\141\132") or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {name = (name and name ~= "" and name) or (__z("\175\140\130\135\140\150\151\195") .. n),
            text = body:gsub("^%-%- loadout: [^\n]*\n", "")}
end

function H.saveLoadout(n, name, body)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = __z("\175\140\130\135\140\150\151\195") .. n end
    local ok = pcall(writefile, H.loadoutPath(n), __z("\206\206\195\143\140\130\135\140\150\151\217\195") .. name .. "\n" .. body)
    if not ok or not H.loadout(n) then
        setStatus(false, __z("\160\140\150\143\135\195\141\140\151\195\144\130\149\134\195\143\140\130\135\140\150\151\195\198\135"), n)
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
    if type(base64encode) ~= __z("\133\150\141\128\151\138\140\141") then return nil end
    local out = {}
    for l in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok, enc = pcall(base64encode, table.concat(out, "\n"))
    if not ok or type(enc) ~= __z("\144\151\145\138\141\132") then return nil end
    return __z("\177\176\160\210\217") .. enc
end

function H.decode(t)
    t = trim(t or "")
    local code = t:match(__z("\189\177\176\160\210\217\203\184\198\148\198\200\204\222\190\200\202\199"))
    if code then
        if type(base64decode) ~= __z("\133\150\141\128\151\138\140\141") then return nil end
        local ok, out = pcall(base64decode, code)
        return (ok and type(out) == __z("\144\151\145\138\141\132") and out ~= "") and out or nil
    end
    return t ~= "" and t or nil
end





local Cfg = {
    toggle = 0xA1, accent = __z("\214\213\219\128\133\133"), autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true, images = true,
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= __z("\144\151\145\138\141\132") then return false end
    local function num(k, lo, hi)
        local v = tonumber(body:match(k .. __z("\198\144\201\222\198\144\201\203\198\206\220\198\135\200\202")))
        if v and v >= lo and v <= hi then return v end
    end
    local tk = num(__z("\151\140\132\132\143\134"), 0, 255)
    if tk and KEY_NAMES[tk] then Cfg.toggle = tk end
    local pk = num(__z("\147\130\141\138\128"), 0, 255)
    Cfg.panic = (pk and pk ~= 0 and KEY_NAMES[pk]) and pk or nil
    local mo = num(__z("\142\140\150\144\134\140\133\133\144\134\151"), -200, 200)
    if mo then Cfg.mouseOffset = mo end
    local ac = body:match(__z("\130\128\128\134\141\151\198\144\201\222\198\144\201\203\198\155\198\155\198\155\198\155\198\155\198\155\202"))
    if ac then
        for _, a in ipairs(ACCENTS) do if a == ac then Cfg.accent = ac break end end
    end
    Cfg.autoapply    = body:match(__z("\130\150\151\140\130\147\147\143\154\198\144\201\222\198\144\201\210")) == "1"
    Cfg.safe         = body:match(__z("\144\130\133\134\198\144\201\222\198\144\201\210")) == "1"
    Cfg.strictEngine = body:match(__z("\144\151\145\138\128\151\134\141\132\138\141\134\198\144\201\222\198\144\201\210")) == "1"
    Cfg.notify       = body:match(__z("\141\140\151\138\133\154\198\144\201\222\198\144\201\211")) ~= "0"
    Cfg.images       = body:match(__z("\138\142\130\132\134\144\198\144\201\222\198\144\201\211")) ~= "0"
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





local function crumb(step)
    pcall(function()
        local ok, body = pcall(readfile, CRUMB)
        local t = {}
        if ok and type(body) == __z("\144\151\145\138\141\132") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\198\142\206\198\135\195\198\171\217\198\174\217\198\176"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        local from = math.max(1, #t - 299)
        writefile(CRUMB, table.concat(t, "\n", from) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\144\151\145\138\141\132") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\145\150\141\217\195\203\205\201\202\199"))
        if step == __z("\144\151\130\145\151") then
            started, last = true, nil
        elseif step == __z("\135\140\141\134") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\144\151\130\145\151\138\141\132")) or nil
end





local b32 = rawget(_G, __z("\129\138\151\208\209"))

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

local function hex8(n) return n and string.format(__z("\198\211\219\155"), n) or __z("\220\220\220\220\220\220\220\220") end

local function fetch(url)
    if type(httpget) == __z("\133\150\141\128\151\138\140\141") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\144\151\145\138\141\132") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\144\151\145\138\141\132") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\144\151\145\138\141\132") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\143\140\128\130\143\195") .. path end
    if Cfg.strictEngine then
        return nil, __z("\141\140\195\143\140\128\130\143\195\134\141\132\138\141\134\195\133\138\143\134\195\203\144\151\145\138\128\151\195\134\141\132\138\141\134\195\138\144\195\140\141\202")
    end
    body = fetch(ENGINE_URL)
    if not body or #body <= 1000 then
        return nil, __z("\134\141\132\138\141\134\195\135\140\148\141\143\140\130\135\195\133\130\138\143\134\135")
    end
    local got = crc32(body)
    if not got then return body, __z("\145\134\142\140\151\134\207\195\150\141\147\138\141\141\134\135") end
    got = hex8(got)
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == __z("\144\151\145\138\141\132") and trim(pin):match(__z("\189\203\198\155\198\155\198\155\198\155\198\155\198\155\198\155\198\155\202")) or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, __z("\147\138\141\141\134\135\195") .. got
    end
    if pin ~= got then
        return nil, __z("\134\141\132\138\141\134\195\160\177\160\195\128\139\130\141\132\134\135\217\195\147\138\141\141\134\135\195") .. pin .. __z("\207\195\132\140\151\195") .. got
    end
    return body, __z("\147\138\141\195") .. got
end

local function weaponsFolder()
    local lp = game:GetService(__z("\179\143\130\154\134\145\144")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\179\143\130\154\134\145\176\128\145\138\147\151\144"))
    local a = ps and ps:FindFirstChild(__z("\162\144\144\134\151\144"))
    local vm = a and a:FindFirstChild(__z("\181\138\134\148\174\140\135\134\143\144"))
    return vm and vm:FindFirstChild(__z("\180\134\130\147\140\141\144"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\144\151\145\138\141\132") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\141\150\142\129\134\145") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\138\135\143\134")}

local function applyConfig(panic)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\169\140\138\141\195\130\195\142\130\151\128\139\195\130\141\135\195\143\134\151\195\151\139\134\195\148\134\130\147\140\141\195\142\140\135\134\143\144\195\143\140\130\135"))
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\183\139\134\195\134\141\132\138\141\134\195\138\144\195\130\143\145\134\130\135\154\195\145\150\141\141\138\141\132"))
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
    _G.__RSC_NOTIFY_STYLE = __z("\129\140\151\139")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\206\206\195\147\130\141\138\128") or nil
    _G.__RSC_PROGRESS = {0, __z("\176\151\130\145\151\138\141\132")}

    Busy.on, Busy.stage = true, __z("\147\145\134\147\130\145\138\141\132")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\133\150\141\128\151\138\140\141") then
            Busy.stage = __z("\135\134\143\151\130\195\130\147\147\143\154")
            crumb(__z("\145\150\141\217\195\135\134\143\151\130\195\130\147\147\143\154"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\162\147\147\143\138\134\135\195\128\139\130\141\132\134\144"))
        end

        crumb(__z("\145\150\141\217\195\144\151\130\145\151"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\143\140\130\135\138\141\132\195\134\141\132\138\141\134")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\133\150\141\128\151\138\140\141") then
            error(__z("\160\140\150\143\135\195\141\140\151\195\128\140\142\147\138\143\134\195\151\139\134\195\134\141\132\138\141\134\217\195") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\134\141\132\138\141\134\195\145\150\141\141\138\141\132")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\176\134\145\149\134\145\195\128\139\130\141\132\134\135\195\148\139\138\143\134\195\130\147\147\143\154\138\141\132\195\206\195\145\150\141\195\138\151\195\130\132\130\138\141"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\151\130\129\143\134") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\151\130\129\143\134") and #probs or 0
                Busy.stage = __z("\135\140\141\134")
                crumb(__z("\145\150\141\217\195\135\140\141\134"))
                return string.format(__z("\162\147\147\143\138\134\135\195\203\198\144\202\198\144"), label, n > 0 and (", " .. n .. __z("\195\148\130\145\141\138\141\132\203\144\202")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\183\139\134\195\134\141\132\138\141\134\195\135\138\135\195\141\140\151\195\133\138\141\138\144\139\195\148\138\151\139\138\141\195\210\214\211\144"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\144\151\145\138\141\132") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\150\141\136\141\140\148\141")
        crumb(__z("\145\150\141\217\195\133\130\138\143\134\135\195\130\151\195") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\198\144\195\133\130\138\143\134\135\195\206\195\198\144"), stage, tostring(note):sub(1, 140))
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\171\151\151\147\176\134\145\149\138\128\134")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog()
    task.spawn(function()
        local body = fetch(SITE .. __z("\144\136\138\141\188\138\128\140\141\188\142\130\147\205\137\144\140\141"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\151\130\129\143\134") then
            setStatus(false, __z("\183\139\134\195\144\136\138\141\195\143\138\144\151\195\135\138\135\195\141\140\151\195\135\140\148\141\143\140\130\135"))
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\182\141\140\129\151\130\138\141\130\129\143\134") and type(list) == __z("\151\130\129\143\134") then
                local names = {}
                info[weapon] = {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\144\151\145\138\141\132") and skin ~= __z("\176\151\130\141\135\130\145\135") and skin ~= __z("\167\134\133\130\150\143\151") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\151\130\129\143\134") and type(d.src) == __z("\144\151\145\138\141\132") then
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
        setStatus(true, __z("\198\135\195\148\134\130\147\140\141\144\207\195\198\135\195\144\136\138\141\144"), #weapons, n)
    end)
end





local IMG = {data = {}, state = {}, queue = {}, running = false, decodeAt = 0,
             objects = {}, drawn = {}, order = {}}

local function imgPath(src)
    return CACHEDIR .. "/" .. tostring(src):gsub(__z("\184\189\198\148\198\206\188\198\205\190"), "_")
end

local function imgLoad(src)
    local cached = imgPath(src)
    if isfile(cached) then
        local ok, body = pcall(readfile, cached)
        if ok and type(body) == __z("\144\151\145\138\141\132") and #body > 64 then return body end
    end
    local body = fetch(src:find(__z("\189\139\151\151\147\144\220\217\204\204")) and src or (SITE .. src))
    if type(body) ~= __z("\144\151\145\138\141\132") or body:sub(2, 4) ~= "PNG" then return nil end
    pcall(writefile, cached, body)
    return body
end

local function imgRequest(src)
    local st = IMG.state[src]
    if st then return st end
    IMG.state[src] = __z("\146\150\134\150\134\135")
    IMG.queue[#IMG.queue + 1] = src
    if not IMG.running then
        IMG.running = true
        pcall(makefolder, CACHEDIR)
        task.spawn(function()
            while #IMG.queue > 0 and _G.__PRISM_TOKEN == TOKEN do
                local s = table.remove(IMG.queue)   
                local ok, body = pcall(imgLoad, s)
                IMG.data[s] = ok and body or nil
                IMG.state[s] = IMG.data[s] and "ok" or __z("\133\130\138\143\134\135")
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
        local obj = Drawing.new(__z("\170\142\130\132\134"))
        obj.Visible = false
        local ok = pcall(function() obj.Data = IMG.data[src] end)
        if not ok then
            pcall(function() obj:Remove() end)
            IMG.objects[key], IMG.state[src] = nil, __z("\133\130\138\143\134\135")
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





local FONT   = (Drawing.Fonts and (Drawing.Fonts.System or Drawing.Fonts.UI)) or 0
local FONT_B = (Drawing.Fonts and (Drawing.Fonts.SystemBold or Drawing.Fonts.System)) or FONT

local POOL, CACHE, USED = {sq = {}, tx = {}, ln = {}}, {sq = {}, tx = {}, ln = {}}, {sq = 0, tx = 0, ln = 0}
local KINDS = {sq = __z("\176\146\150\130\145\134"), tx = __z("\183\134\155\151"), ln = __z("\175\138\141\134")}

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
    place(o, c, __z("\179\140\144\138\151\138\140\141"), x, y)
    place(o, c, __z("\176\138\153\134"), w, h)
    put(o, c, __z("\160\140\143\140\145"), color or T.surf2)
    put(o, c, __z("\165\138\143\143\134\135"), true)
    put(o, c, __z("\160\140\145\141\134\145"), radius or 0)
    put(o, c, __z("\185\170\141\135\134\155"), z or 1)
    put(o, c, __z("\181\138\144\138\129\143\134"), true)
end

local function stroke(x, y, w, h, color, z, radius, thick)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, __z("\179\140\144\138\151\138\140\141"), x, y)
    place(o, c, __z("\176\138\153\134"), w, h)
    put(o, c, __z("\160\140\143\140\145"), color or T.line)
    put(o, c, __z("\165\138\143\143\134\135"), false)
    put(o, c, __z("\183\139\138\128\136\141\134\144\144"), thick or 1)
    put(o, c, __z("\160\140\145\141\134\145"), radius or 0)
    put(o, c, __z("\185\170\141\135\134\155"), z or 1)
    put(o, c, __z("\181\138\144\138\129\143\134"), true)
end

local function line(ax, ay, bx, by, color, z, thick)
    local o, c = take("ln")
    place2(o, c, ax, ay, bx, by)
    put(o, c, __z("\160\140\143\140\145"), color or T.line)
    put(o, c, __z("\183\139\138\128\136\141\134\144\144"), thick or 1)
    put(o, c, __z("\185\170\141\135\134\155"), z or 5)
    put(o, c, __z("\181\138\144\138\129\143\134"), true)
end

local function text(s, x, y, color, size, z, bold, center)
    s = tostring(s or "")
    if s == "" then return end
    size = size or 12
    local o, c = take("tx")
    put(o, c, __z("\183\134\155\151"), s)
    put(o, c, __z("\176\138\153\134"), size)
    put(o, c, __z("\165\140\141\151"), bold and FONT_B or FONT)
    put(o, c, __z("\160\140\143\140\145"), color or T.text)
    put(o, c, __z("\185\170\141\135\134\155"), z or 5)
    put(o, c, __z("\160\134\141\151\134\145"), center and true or false)
    place(o, c, __z("\179\140\144\138\151\138\140\141"), math.floor(x), math.floor(y))
    put(o, c, __z("\181\138\144\138\129\143\134"), true)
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
            local ok, obj = pcall(Drawing.new, __z("\183\134\155\151"))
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
                if okB and type(w) == __z("\141\150\142\129\134\145") and w > 0 then return w end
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
        M.conn = game:GetService(__z("\182\144\134\145\170\141\147\150\151\176\134\145\149\138\128\134")).InputChanged:Connect(function(input)
            if tostring(input.UserInputType):match(__z("\174\140\150\144\134\180\139\134\134\143\199")) then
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
        pcall(function() mouse = game:GetService(__z("\179\143\130\154\134\145\144")).LocalPlayer:GetMouse() end)
    end
    local ok = pcall(function()
        M.x = mouse.X
        M.y = mouse.Y + Cfg.mouseOffset
    end)
    if not ok then M.x, M.y = -1, -1 end
    local active = true
    if type(isrbxactive) == __z("\133\150\141\128\151\138\140\141") then
        local okA, v = pcall(isrbxactive)
        active = okA and v ~= false
    end
    local down = false
    if active and type(ismouse1pressed) == __z("\133\150\141\128\151\138\140\141") then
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
for i = 0, 9  do TYPED[0x30 + i] = {tostring(i), (__z("\202\194\163\192\199\198\189\197\201\203")):sub(i + 1, i + 1)} end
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
    local hv = hover(__z("\129\151\141\217") .. id, on)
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
        local hv = hover(__z("\144\134\132\217") .. id .. ":" .. i, on and i ~= at)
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





local function pickSkin(weapon, skin)
    if skin == nil then
        guarded(function() setMapping(__z("\144\136\138\141\144"), weapon, nil) end, weapon)
    else
        guarded(function() setMapping(__z("\144\136\138\141\144"), weapon, skin) end, skin)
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
                local hv = hover(__z("\151\138\143\134\217") .. id .. ":" .. tostring(it.name), on)
                local fill = sel and mix(T.surf3, T.accentDim, 0.55) or mix(T.surf2, T.surf3, hv)
                card(tx, ty, TILE_W, TILE_H, 8, fill)
                if sel then stroke(tx, ty, TILE_W, TILE_H, T.accent, 6, 8) end

                local ix, iy, iw, ih = tx + 8, ty + 8, TILE_W - 16, TILE_H - 42
                rect(ix, iy, iw, ih, T.surf, 4, 6)
                if it.src and imgDraw(it.src, ix, iy, iw, ih, 4, __z("\151\138\143\134\217") .. id .. ":" .. tostring(it.name)) then
                    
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
        text(__z("\173\140\151\139\138\141\132\195\139\134\145\134\195\154\134\151"), x + 4, y + 8, T.faint, 12, 5)
    end
    return picked
end





local TABS = {__z("\176\136\138\141\144"), __z("\160\140\144\142\134\151\138\128\144"), __z("\166\155\151\145\130\144"), __z("\175\138\129\145\130\145\154"), __z("\176\134\151\151\138\141\132\144")}

local function drawSkins(x, y, w, h)
    local leftW = math.min(300, math.floor(w * 0.36))
    local rightX = x + leftW + GAP
    local rightW = w - leftW - GAP

    card(x, y, leftW, h, 10, T.surf)

    local tabs, at = {"All"}, 1
    for _, slot in ipairs(SLOT_ORDER) do
        for _, wp in ipairs(Cat.weapons) do
            if (SLOT_MAP[wp] or __z("\172\151\139\134\145")) == slot then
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
    local pick = seg(__z("\144\143\140\151"), x + 10, y + 10, leftW - 20, 26, labels, at, 11)
    if pick and tabs[pick] ~= tabs[at] then
        S.slotTab = tabs[pick]
        resetScroll(__z("\148\134\130\147\140\141\144"))
    end

    textbox(__z("\148\134\130\147\140\141\176\134\130\145\128\139"), x + 10, y + 44, leftW - 20, 28, __z("\176\134\130\145\128\139\195\148\134\130\147\140\141\144\205\205\205"))
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or __z("\172\151\139\134\145")) == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            local n = swapCount(wp)
            list[#list + 1] = {
                name = wp,
                sub = cur or (n > 0 and (n .. (n == 1 and __z("\195\144\148\130\147") or __z("\195\144\148\130\147\144"))) or nil),
                src = (cur and Cat.info[wp] and Cat.info[wp][cur] and Cat.info[wp][cur].src) or nil,
            }
        end
    end

    local ROW = 42
    local listX, listY = x + 8, y + 80
    local listW, listH = leftW - 16, h - 92
    local vis = math.max(1, math.floor(listH / ROW))
    local first = scroller(__z("\148\134\130\147\140\141\144"), listX, listY, listW - 6, listH, #list, vis)
    for i = first + 1, math.min(#list, first + vis) do
        local it = list[i]
        local ry = listY + (i - first - 1) * ROW
        if ry + ROW - 6 <= listY + listH then
            local sel = S.weapon == it.name
            local on = over(listX, ry, listW - 6, ROW - 6)
            local hv = hover(__z("\148\145\140\148\217") .. it.name, on and not sel)
            rect(listX, ry, listW - 6, ROW - 6, sel and T.surf3 or mix(T.surf, T.surf2, hv), 3, 7)
            if sel then rect(listX, ry + 8, 2, ROW - 22, T.accent, 5, 1) end
            local bx, by, bs = listX + 8, ry + 6, ROW - 18
            rect(bx, by, bs, bs, T.surf, 4, 5)
            if not (it.src and imgDraw(it.src, bx, by, bs, bs, 4, __z("\148\145\140\148\217") .. it.name)) then
                text(string.sub(it.name, 1, 1), bx + bs / 2, by + bs / 2 - 6, T.faint, 11, 6, true, true)
            end
            text(fit(it.name, listW - bs - 30, 12, sel), bx + bs + 10, ry + (it.sub and 6 or 9),
                sel and T.text or T.dim, 12, 5, sel)
            if it.sub then
                text(fit(it.sub, listW - bs - 30, 10), bx + bs + 10, ry + 20, sel and T.accent or T.faint, 10, 5)
            end
            if clicked(listX, ry, listW - 6, ROW - 6) then
                S.weapon = it.name
                resetScroll(__z("\144\136\138\141\144"))
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and __z("\173\140\195\148\134\130\147\140\141\195\142\130\151\128\139\134\144") or __z("\175\140\130\135\138\141\132\205\205\205"), listX + 6, listY + 10, T.faint, 12, 5)
    end

    card(rightX, y, rightW, h, 10, T.surf)
    if not S.weapon then
        text(__z("\179\138\128\136\195\130\195\148\134\130\147\140\141\195\140\141\195\151\139\134\195\143\134\133\151"), rightX + 16, y + 18, T.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 170, 15, true), rightX + 16, y + 14, T.text, 15, 6, true)
    textbox(__z("\144\136\138\141\176\134\130\145\128\139"), rightX + 16, y + 40, rightW - 32, 28, __z("\176\134\130\145\128\139\195\144\136\138\141\144\205\205\205"))
    local mp = seg(__z("\142\140\135\134"), rightX + 16, y + 76, 180, 26, {__z("\176\148\138\151\128\139"), __z("\176\148\130\147")}, S.mode == __z("\176\148\138\151\128\139") and 1 or 2, 11)
    if mp then
        S.mode = mp == 1 and __z("\176\148\138\151\128\139") or __z("\176\148\130\147")
        resetScroll(__z("\144\136\138\141\144"))
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = __z("\203\135\134\133\130\150\143\151\202"), sub = __z("\132\130\142\134\196\144\195\140\148\141"), none = true}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            local info = Cat.info[S.weapon] and Cat.info[S.weapon][n]
            items[#items + 1] = {name = n, src = info and info.src, sub = info and info.rarity}
        end
    end

    if S.mode == __z("\176\148\138\151\128\139") then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid(__z("\144\136\138\141\144"), rightX + 16, y + 112, rightW - 32, h - 164, items, function(it)
            if it.none then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.none and nil or hit.name)
            setStatus(true, __z("\198\144\195\204\195\198\144"), S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        if owned then
            text(__z("\140\148\141\195") .. fit(owned, 160, 11) .. __z("\195\195\144\139\140\148\144\195\195") .. fit(target or __z("\141\140\151\139\138\141\132"), 160, 11),
                rightX + 208, y + 82, T.dim, 11, 5)
            if button(__z("\144\148\130\147\128\143\134\130\145"), rightX + rightW - 90, y + 76, 74, 26, __z("\128\143\134\130\145")) then
                guarded(function() setSwap(S.weapon, owned, nil) end, owned)
                setStatus(true, __z("\176\148\130\147\195\128\143\134\130\145\134\135"))
            end
        else
            text(__z("\147\138\128\136\195\151\139\134\195\144\136\138\141\195\154\140\150\195\140\148\141\195\133\138\145\144\151"), rightX + 208, y + 82, T.faint, 11, 5)
        end
        local hit = tileGrid(__z("\144\136\138\141\144"), rightX + 16, y + 112, rightW - 32, h - 164, items, function(it)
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
                    setStatus(true, __z("\186\140\150\195\140\148\141\195\198\144\195\206\195\141\140\148\195\147\138\128\136\195\151\139\134\195\143\140\140\136"), hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.none and nil or hit.name) end, hit.name)
                setStatus(true, __z("\198\144\195\206\221\195\198\144"), owned, hit.name)
            end
        end
    end

    local total = #names
    rect(rightX + 16, y + h - 30, 6, 6, T.accentDim, 6, 3)
    text(total .. __z("\195\144\136\138\141\144"), rightX + 28, y + h - 32, T.faint, 11, 5)
end

local function drawCosmetics(x, y, w, h)
    local KINDS = {{__z("\148\145\130\147\144"),__z("\180\145\130\147\144")},{__z("\133\138\141\138\144\139\134\145\144"),__z("\165\138\141\138\144\139\134\145\144")},{__z("\128\139\130\145\142\144"),__z("\160\139\130\145\142\144")}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(__z("\128\140\144\136\138\141\135"), x, y, math.min(280, w), 28, {__z("\180\145\130\147\144"),__z("\165\138\141\138\144\139\134\145\144"),__z("\160\139\130\145\142\144")}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll(__z("\128\140\144\172\148\141\134\135"))
        resetScroll(__z("\128\140\144\164\145\138\135"))
    end
    local kind = S.cosKind
    local values = S.values[kind] or {}
    local bodyY, bodyH = y + 38, h - 38
    local lw = math.min(250, math.floor(w * 0.32))

    card(x, bodyY, lw, bodyH, 10, T.surf)
    text(__z("\186\172\182\195\172\180\173"), x + 14, bodyY + 12, T.faint, 10, 5, true)
    textbox(__z("\128\140\144\172\148\141\134\135"), x + 12, bodyY + 28, lw - 24, 28, __z("\176\134\130\145\128\139\205\205\205"))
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
    local first = scroller(__z("\128\140\144\172\148\141\134\135"), listX, listY, listW - 6, listH, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = listY + (i - first - 1) * ROW
        if ry + ROW - 6 <= listY + listH then
            local sel = S.cosOwned[kind] == n
            local on = over(listX, ry, listW - 6, ROW - 6)
            local hv = hover(__z("\128\140\144\145\140\148\217") .. n, on and not sel)
            rect(listX, ry, listW - 6, ROW - 6, sel and T.surf3 or mix(T.surf, T.surf2, hv), 3, 6)
            if sel then rect(listX, ry + 6, 2, ROW - 18, T.accent, 5, 1) end
            text(fit(n, listW - 26, 12, sel), listX + 12, ry + 7, sel and T.text or T.dim, 12, 5, sel)
            if clicked(listX, ry, listW - 6, ROW - 6) then
                S.cosOwned[kind] = n
                resetScroll(__z("\128\140\144\164\145\138\135"))
            end
        end
    end
    if #names == 0 then
        text(__z("\173\140\151\139\138\141\132\195\144\134\151\195\154\134\151"), listX + 6, listY + 8, T.faint, 11, 5)
    end

    local rx = x + lw + GAP
    local rw = w - lw - GAP
    card(rx, bodyY, rw, bodyH, 10, T.surf)
    local owned = S.cosOwned[kind]
    if not owned then
        text(__z("\179\138\128\136\195\144\140\142\134\151\139\138\141\132\195\154\140\150\195\140\148\141\195\140\141\195\151\139\134\195\143\134\133\151"), rx + 16, bodyY + 16, T.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 32, 15, true), rx + 16, bodyY + 12, T.text, 15, 6, true)
    text(__z("\143\140\140\136\144\195\143\138\136\134\195") .. tostring(values[owned] or __z("\141\140\151\139\138\141\132\195\154\134\151")), rx + 16, bodyY + 34, T.dim, 11, 5)
    textbox(__z("\128\140\144\183\130\145\132\134\151"), rx + 16, bodyY + 54, rw - 32, 28, __z("\176\134\130\145\128\139\195\143\140\140\136\144\205\205\205"))
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = __z("\203\141\140\141\134\202"), none = true}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid(__z("\128\140\144\164\145\138\135"), rx + 16, bodyY + 90, rw - 32, bodyH - 102, items, function(it)
        if it.none then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.none and nil or hit.name)
        setStatus(true, __z("\198\144\195\204\195\198\144"), kind, hit.name)
    end
end

local EXTRAS = {
    {section = __z("\144\136\154\129\140\155"), key = __z("\179\145\134\144\134\151"), label = "Sky", kind = __z("\128\139\140\138\128\134"),
     values = {false,__z("\129\143\150\134"),__z("\144\147\130\128\134"),__z("\132\145\130\149\134\154\130\145\135"),__z("\144\150\135\135\134\141\195\135\134\130\151\139"),__z("\144\151\130\151\138\140\141"),__z("\148\134\144\151\140\148\141"),__z("\129\143\130\128\136"),__z("\132\145\130\154"),
               __z("\132\130\143\130\155\154"),__z("\130\150\145\140\145\130"),__z("\141\138\132\139\151"),__z("\141\140\145\151\139\134\145\141\195\143\138\132\139\151\144"),__z("\144\150\141\141\154\195\144\136\154"),__z("\142\138\141\134\128\145\130\133\151")}},
    {section = __z("\143\138\132\139\151\138\141\132"), key = __z("\179\145\134\144\134\151"), label = __z("\175\138\132\139\151\138\141\132"), kind = __z("\128\139\140\138\128\134"),
     values = {false,__z("\135\130\145\136"),__z("\142\130\151\128\139")}, labels = {__z("\132\130\142\134"),__z("\135\130\145\136"),__z("\142\130\151\128\139\195\144\136\154")}},
    {section = __z("\141\140\139\130\141\135\144"), key = "All", label = __z("\171\130\141\135\144"), kind = __z("\128\139\140\138\128\134"),
     values = {false,__z("\151\145\150\134")}, labels = {__z("\144\139\140\148\141"),__z("\139\138\135\135\134\141")}},
    {section = __z("\151\145\130\128\134\145\144"), key = __z("\160\140\143\140\145"), label = __z("\183\145\130\128\134\145\195\128\140\143\140\150\145"), kind = "hex"},
    {section = __z("\139\134\130\143\151\139\129\130\145"), key = __z("\176\151\154\143\134"), label = __z("\171\134\130\143\151\139\195\129\130\145"), kind = __z("\128\139\140\138\128\134"),
     values = {false,__z("\160\140\143\140\145"),__z("\177\130\138\141\129\140\148"),__z("\164\145\130\135\138\134\141\151"),__z("\171\134\130\143\151\139"),"Sky"},
     labels = {__z("\132\130\142\134"),__z("\128\140\143\140\150\145"),__z("\145\130\138\141\129\140\148"),__z("\132\145\130\135\138\134\141\151"),__z("\129\154\195\139\134\130\143\151\139"),__z("\142\130\151\128\139\195\144\136\154")}},
    {section = __z("\129\150\151\151\140\141\144"), key = __z("\164\145\134\134\141"), label = __z("\164\145\134\134\141\195\129\150\151\151\140\141\144"), kind = "hex"},
    {section = __z("\129\150\151\151\140\141\144"), key = __z("\161\143\150\134"), label = __z("\161\143\150\134\195\129\150\151\151\140\141\144"), kind = "hex"},
    {section = __z("\144\140\150\141\135\144"), key = "Hit", label = __z("\161\140\135\154\195\139\138\151\195\144\140\150\141\135"), kind = __z("\151\134\155\151")},
    {section = __z("\144\140\150\141\135\144"), key = __z("\160\145\138\151\138\128\130\143"), label = __z("\171\134\130\135\144\139\140\151\195\144\140\150\141\135"), kind = __z("\151\134\155\151")},
    {section = __z("\144\140\150\141\135\144"), key = __z("\168\138\143\143"), label = __z("\168\138\143\143\195\144\140\150\141\135"), kind = __z("\151\134\155\151")},
    {section = __z("\144\128\140\147\134"), key = __z("\160\143\134\130\145"), label = __z("\176\128\140\147\134\195\144\139\130\135\138\141\132"), kind = __z("\128\139\140\138\128\134"),
     values = {false,"on"}, labels = {__z("\132\130\142\134\196\144"),__z("\145\134\142\140\149\134\135")}},
}

local function drawExtras(x, y, w, h)
    card(x, y, w, h, 10, T.surf)
    text(__z("\166\155\151\145\130\144"), x + 16, y + 12, T.text, 15, 6, true)
    text(__z("\166\130\128\139\195\145\140\148\195\148\145\138\151\134\144\195\140\141\134\195\143\138\141\134\195\138\141\151\140\195\138\151\144\195\140\148\141\195\144\134\128\151\138\140\141\195\140\133\195\151\139\134\195\128\140\141\133\138\132"),
        x + 16, y + 34, T.faint, 11, 5)
    local rowH = 46
    local listX, listY = x + 8, y + 58
    local listW, listH = w - 16, h - 68
    local vis = math.max(1, math.floor(listH / rowH))
    local first = scroller(__z("\134\155\151\145\130\144"), listX, listY, listW - 8, listH, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = listY + (i - first - 1) * rowH
        if ry + rowH - 6 <= listY + listH then
            local hv = hover(__z("\134\155\151\145\130\217") .. i, over(listX, ry, listW - 8, rowH - 6))
            rect(listX, ry, listW - 8, rowH - 6, mix(T.surf, T.surf2, hv * 0.6), 3, 7)
            text(e.label, listX + 12, ry + 8, T.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            text(cur and ("= " .. cur) or __z("\141\140\151\195\144\134\151"), listX + 12, ry + 24, T.faint, 10, 5)

            if e.kind == __z("\128\139\140\138\128\134") then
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
                textbox(__z("\139\134\155\188") .. i, x + w - 296, ry + 8, 150, 28, __z("\145\145\132\132\129\129"))
                if button(__z("\139\134\155\129") .. i, x + w - 138, ry + 8, 112, 28, "Set") then
                    local v = trim(S.inputs[__z("\139\134\155\188") .. i] or ""):gsub("^#", ""):lower()
                    if v:match(__z("\189\198\155\198\155\198\155\198\155\198\155\198\155\199")) then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\198\144\195\144\134\151"), e.label)
                    else
                        setStatus(false, __z("\160\140\143\140\150\145\144\195\130\145\134\195\144\138\155\195\139\134\155\195\135\138\132\138\151\144"))
                    end
                end
            else
                textbox(__z("\151\155\151\188") .. i, x + w - 296, ry + 8, 150, 28, __z("\130\144\144\134\151\195\138\135"))
                if button(__z("\151\155\151\129") .. i, x + w - 138, ry + 8, 112, 28, "Set") then
                    local v = trim(S.inputs[__z("\151\155\151\188") .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\198\144\195\144\134\151"), e.label)
                    else
                        setStatus(false, __z("\183\139\130\151\195\141\134\134\135\144\195\130\141\195\130\144\144\134\151\195\138\135"))
                    end
                end
            end
        end
    end
end

local function drawLibrary(x, y, w, h)
    card(x, y, w, h, 10, T.surf)
    text(__z("\175\138\129\145\130\145\154"), x + 16, y + 12, T.text, 15, 6, true)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format(__z("\198\135\195\130\135\135\134\135\207\195\198\135\195\145\134\142\140\149\134\135\195\144\138\141\128\134\195\151\139\134\195\143\130\144\151\195\144\130\149\134"), #view.added, #view.removed),
        x + 16, y + 34, T.faint, 11, 5)

    local cy = y + 58
    local bw = math.floor((w - 32 - 24) / 4)
    local bx = x + 16
    if button("cp", bx, cy, bw, 30, __z("\160\140\147\154\195\128\140\141\133\138\132")) then
        local ok = type(setclipboard) == __z("\133\150\141\128\151\138\140\141") and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and __z("\160\140\141\133\138\132\195\128\140\147\138\134\135") or __z("\160\143\138\147\129\140\130\145\135\195\150\141\130\149\130\138\143\130\129\143\134"))
    end
    if button("cc", bx + bw + 8, cy, bw, 30, __z("\160\140\147\154\195\128\140\135\134")) then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, __z("\129\130\144\134\213\215\195\138\144\195\141\140\151\195\130\149\130\138\143\130\129\143\134\195\139\134\145\134"))
        else
            local ok = type(setclipboard) == __z("\133\150\141\128\151\138\140\141") and pcall(setclipboard, code)
            setStatus(ok, ok and __z("\176\139\130\145\134\195\128\140\135\134\195\128\140\147\138\134\135") or __z("\160\143\138\147\129\140\130\145\135\195\150\141\130\149\130\138\143\130\129\143\134"))
        end
    end
    if button("imp", bx + (bw + 8) * 2, cy, bw, 30, __z("\170\142\147\140\145\151")) then
        local ok, body = pcall(readfile, __z("\145\138\149\130\143\144\188\138\142\147\140\145\151\205\151\155\151"))
        local t = ok and H.decode(body) or nil
        if not t then
            setStatus(false, __z("\179\150\151\195\130\195\128\140\141\133\138\132\195\140\145\195\130\141\195\177\176\160\210\195\128\140\135\134\195\138\141\195\145\138\149\130\143\144\188\138\142\147\140\145\151\205\151\155\151"))
        elseif S.dirty then
            setStatus(false, __z("\176\130\149\134\195\140\145\195\135\138\144\128\130\145\135\195\154\140\150\145\195\128\139\130\141\132\134\144\195\133\138\145\144\151"))
        else
            history_push(S.base or "")
            if pcall(writefile, FILE, t) then
                loadConfig()
                setStatus(true, __z("\170\142\147\140\145\151\134\135\195\206\195\151\139\134\195\140\143\135\195\128\140\141\133\138\132\195\138\144\195\138\141\195\151\139\134\195\139\138\144\151\140\145\154"))
            else
                setStatus(false, __z("\170\142\147\140\145\151\195\148\145\138\151\134\195\133\130\138\143\134\135"))
            end
        end
    end
    if button("sn", bx + (bw + 8) * 3, cy, bw, 30, __z("\176\130\149\134\195\141\140\148")) then
        if saveConfig() then setStatus(true, __z("\176\130\149\134\135\195\206\195\147\145\134\144\144\195\162\147\147\143\154")) end
    end

    cy = cy + 48
    text(__z("\175\140\130\135\140\150\151\144"), x + 16, cy, T.text, 12, 6, true)
    cy = cy + 22
    local lw = math.floor((w - 32 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + 16 + (n - 1) * (lw + 8)
        local slot = list[n]
        card(sx, cy, lw, 60, 8, T.surf2, T.line)
        text(fit(slot and slot.name or (__z("\166\142\147\151\154\195") .. n), lw - 14, 11, slot and true or false),
            sx + 8, cy + 8, slot and T.text or T.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 20) / 2)
        if button("ls" .. n, sx + 8, cy + 28, half, 24, __z("\176\130\149\134")) then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and (__z("\176\130\149\134\135\195\130\144\195") .. name) or __z("\175\140\130\135\140\150\151\195\144\130\149\134\195\133\130\138\143\134\135"))
        end
        if button("lu" .. n, sx + 12 + half, cy + 28, half, 24, "Use", false, not slot) then
            if S.dirty then
                setStatus(false, __z("\176\130\149\134\195\140\145\195\135\138\144\128\130\145\135\195\154\140\150\145\195\128\139\130\141\132\134\144\195\133\138\145\144\151"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, slot.text)
                loadConfig()
                setStatus(true, __z("\176\148\138\151\128\139\134\135\195\151\140\195\198\144\195\206\195\147\145\134\144\144\195\162\147\147\143\154"), slot.name)
            end
        end
    end

    cy = cy + 76
    text(__z("\171\138\144\151\140\145\154"), x + 16, cy, T.text, 12, 6, true)
    cy = cy + 22
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 30 > y + h - 8 or shown >= 5 then break end
        rect(x + 16, cy, w - 32, 28, T.surf2, 3, 6)
        text(e.stamp, x + 26, cy + 8, T.dim, 11, 5)
        text((e.changes or 0) .. __z("\195\143\138\141\134\144\195\135\138\133\133\134\145"), x + 190, cy + 8, T.faint, 11, 5)
        if button("hb" .. shown, x + w - 132, cy + 3, 108, 22, __z("\179\150\151\195\129\130\128\136")) then
            if S.dirty then
                setStatus(false, __z("\176\130\149\134\195\140\145\195\135\138\144\128\130\145\135\195\154\140\150\145\195\128\139\130\141\132\134\144\195\133\138\145\144\151"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, __z("\177\134\144\151\140\145\134\135\195\206\195\147\145\134\144\144\195\162\147\147\143\154"))
            end
        end
        cy = cy + 32
        shown = shown + 1
    end
    if #view.list == 0 then
        text(__z("\173\140\151\139\138\141\132\195\154\134\151\195\206\195\138\151\195\133\138\143\143\144\195\130\144\195\154\140\150\195\144\130\149\134"), x + 26, cy + 8, T.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function drawSettings(x, y, w, h)
    card(x, y, w, h, 10, T.surf)
    text(__z("\176\134\151\151\138\141\132\144"), x + 16, y + 12, T.text, 15, 6, true)
    local leftX = x + 16
    local rightEdge = x + w - 16
    local cy = y + 44
    local function row(label, hint)
        text(label, leftX, cy + 6, T.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 210, 10), leftX, cy + 22, T.faint, 10, 5)
    end
    local function advance() cy = cy + 44 end

    row(__z("\176\139\140\148\195\204\195\139\138\135\134\195\136\134\154"), BIND == __z("\151\140\132\132\143\134") and __z("\147\145\134\144\144\195\151\139\134\195\136\134\154\195\141\140\148\207\195\166\144\128\195\128\130\141\128\134\143\144") or __z("\128\143\138\128\136\207\195\151\139\134\141\195\147\145\134\144\144\195\130\195\136\134\154"))
    if button("k1", rightEdge - 180, cy, 180, 28, BIND == __z("\151\140\132\132\143\134") and __z("\179\145\134\144\144\195\130\195\136\134\154\205\205\205") or keyName(Cfg.toggle), BIND == __z("\151\140\132\132\143\134")) then
        BIND, BIND_HELD = __z("\151\140\132\132\143\134"), {}
    end
    advance()

    row(__z("\179\130\141\138\128\195\136\134\154"), __z("\145\150\141\144\195\151\139\134\195\134\141\132\138\141\134\195\140\141\195\130\141\195\134\142\147\151\154\195\128\140\141\133\138\132\195\206\195\147\150\151\144\195\151\139\134\195\132\130\142\134\196\144\195\143\140\140\136\195\129\130\128\136"))
    if button("k2", rightEdge - 180, cy, Cfg.panic and 96 or 180, 28,
        BIND == __z("\147\130\141\138\128") and __z("\179\145\134\144\144\195\130\195\136\134\154\205\205\205") or (Cfg.panic and keyName(Cfg.panic) or __z("\173\140\151\195\144\134\151")), BIND == __z("\147\130\141\138\128")) then
        BIND, BIND_HELD = __z("\147\130\141\138\128"), {}
    end
    if Cfg.panic and button("k2c", rightEdge - 78, cy, 78, 28, __z("\160\143\134\130\145")) then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row(__z("\162\150\151\140\206\130\147\147\143\154\195\140\141\195\137\140\138\141"), __z("\145\150\141\144\195\140\141\128\134\195\147\134\145\195\144\134\145\149\134\145\195\148\139\134\141\195\151\139\134\195\148\134\130\147\140\141\195\133\140\143\135\134\145\195\138\144\195\145\134\130\135\154"))
    local a = seg("s1", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.autoapply and 2 or 1, 11)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row(__z("\176\130\133\134\195\142\140\135\134"), __z("\144\136\138\141\144\207\195\148\145\130\147\144\207\195\133\138\141\138\144\139\134\145\144\195\130\141\135\195\128\139\130\145\142\144\195\140\141\143\154"))
    local s2 = seg("s2", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.safe and 2 or 1, 11)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row(__z("\176\151\145\138\128\151\195\134\141\132\138\141\134"), __z("\143\140\128\130\143\195\134\141\132\138\141\134\195\133\138\143\134\195\140\141\143\154\207\195\141\134\149\134\145\195\135\140\148\141\143\140\130\135\144"))
    local s3 = seg("s3", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.strictEngine and 2 or 1, 11)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row(__z("\176\136\138\141\195\147\138\128\151\150\145\134\144"), __z("\140\133\133\195\144\130\149\134\144\195\129\130\141\135\148\138\135\151\139\195\130\141\135\195\130\195\143\138\151\151\143\134\195\142\134\142\140\145\154"))
    local s4 = seg("s4", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.images and 2 or 1, 11)
    if s4 then Cfg.images = s4 == 2; saveSettings() end
    advance()

    row(__z("\173\140\151\138\133\138\128\130\151\138\140\141\144"), __z("\151\139\134\195\134\141\132\138\141\134\196\144\195\147\140\147\150\147\144"))
    local s5 = seg("s5", rightEdge - 150, cy, 150, 28, {"Off","On"}, Cfg.notify and 2 or 1, 11)
    if s5 then Cfg.notify = s5 == 2; saveSettings() end
    advance()

    row(__z("\162\128\128\134\141\151"), __z("\129\150\151\151\140\141\144\207\195\139\138\132\139\143\138\132\139\151\144\195\130\141\135\195\151\139\134\195\144\134\143\134\128\151\134\135\195\145\140\148"))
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

    row(__z("\175\138\144\151\144"), __z("\135\140\148\141\143\140\130\135\195\151\139\134\195\148\134\130\147\140\141\195\130\141\135\195\144\136\138\141\195\143\138\144\151\195\130\132\130\138\141"))
    if button("rl", rightEdge - 180, cy, 180, 28, __z("\177\134\143\140\130\135\195\143\138\144\151\144")) then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row(__z("\160\145\130\144\139\195\151\145\130\138\143"), crashed and (__z("\143\130\144\151\195\145\150\141\195\144\151\140\147\147\134\135\195\130\151\217\195") .. crashed) or __z("\151\139\134\195\143\130\144\151\195\145\150\141\195\133\138\141\138\144\139\134\135"))
    if button("ct", rightEdge - 180, cy, 180, 28, __z("\160\143\134\130\145\195\151\145\130\138\143")) then
        pcall(writefile, CRUMB, "")
        setStatus(true, __z("\160\145\130\144\139\195\151\145\130\138\143\195\128\143\134\130\145\134\135"))
    end
    advance()

    row(__z("\160\143\140\144\134"), __z("\150\141\143\140\130\135\144\195\151\139\134\195\144\128\145\138\147\151\195\128\140\142\147\143\134\151\134\143\154\195\206\195") .. keyName(Cfg.toggle) .. __z("\195\148\138\143\143\195\141\140\151\195\129\145\138\141\132\195\138\151\195\129\130\128\136"))
    if button("un", rightEdge - 180, cy, 180, 28, __z("\182\141\143\140\130\135")) then S.closeRequested = true end
end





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
                if which == __z("\147\130\141\138\128") then Cfg.panic = vk else Cfg.toggle = vk end
                saveSettings()
                setStatus(true, __z("\198\144\195\129\140\150\141\135\195\151\140\195\198\144"),
                    which == __z("\147\130\141\138\128") and __z("\179\130\141\138\128\195\136\134\154") or __z("\176\139\140\148\204\139\138\135\134\195\136\134\154"), keyName(vk))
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
    local hv = hover(__z("\128\143\140\144\134"), on, 22)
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

    
    rect(x - 2, y - 2, w + 4, h + 4, mix(T.bg, Color3.new(0, 0, 0), 0.5), 0, 13)
    rect(x, y, w, h, T.bg, 1, 12)
    stroke(x, y, w, h, T.line, 2, 12)
    rect(x, y + 1, w, 2, mix(T.accent, T.bg, 0.55), 3, 1)

    
    text(__z("\179\177\170\176\174"), x + 18, y + 12, T.text, 17, 6, true)
    local bw = measure(__z("\179\177\170\176\174"), 17, true)
    rect(x + 18 + bw + 9, y + 16, 5, 5, T.accent, 6, 3)
    text(__z("\177\170\181\162\175\176"), x + 18 + bw + 21, y + 15, T.faint, 10, 6, true)
    text("v" .. VERSION, x + w - 118, y + 16, T.faint, 10, 6)
    drawCloseButton(x + w - 44, y + 9)

    
    local tw = (w - 32) / #TABS
    local ty = y + 40
    for i, name in ipairs(TABS) do
        local tx = x + 16 + (i - 1) * tw
        local sel = S.tab == name
        local on = over(tx, ty, tw, 34)
        local hv = hover(__z("\151\130\129\217") .. name, on and not sel)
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

    
    local bodyX, bodyY = x + 16, ty + 46
    local bodyW, bodyH = w - 32, h - (bodyY - y) - 56
    local page = PAGES[S.tab] or drawSkins
    local okP, err = pcall(page, bodyX, bodyY, bodyW, bodyH)
    if not okP then
        PAGE_ERR = tostring(err)
        text(__z("\179\130\132\134\195\134\145\145\140\145\217\195") .. PAGE_ERR, bodyX + 8, bodyY + 8, T.bad, 11, 9)
    end

    
    local fy = y + h - 46
    line(x + 16, fy, x + w - 16, fy, T.line, 3, 1)

    local applyW, saveW = 128, 92
    local applyX = x + w - 16 - applyW
    local saveX = applyX - 8 - saveW
    local pillW = 46

    
    local dotCol = S.ok and T.good or T.bad
    rect(x + 16, fy + 14, 7, 7, dotCol, 6, 4)
    text(fit(S.status, saveX - (x + 16) - 30, 11), x + 30, fy + 12, S.ok and T.dim or T.bad, 11, 5)
    text(keyName(Cfg.toggle), saveX - 62, fy + 12, T.faint, 10, 5)

    local canSave = S.dirty or #S.lines > 0
    if button(__z("\144\130\149\134"), saveX, fy + 8, saveW, 30, __z("\176\130\149\134"), false, not canSave) then
        if saveConfig() then setStatus(true, __z("\176\130\149\134\135\195\206\195\147\145\134\144\144\195\162\147\147\143\154")) end
    end
    if button(__z("\130\147\147\143\154"), applyX, fy + 8, applyW, 30, Busy.on and __z("\180\140\145\136\138\141\132\205\205\205") or __z("\162\147\147\143\154"), true, Busy.on) then
        task.spawn(function() applyConfig(false) end)
    end

    
    for i = 0, 2 do
        local g = T.faint
        line(x + w - 6 - i * 5, y + h - 4, x + w - 4, y + h - 6 - i * 5, g, 6, 1)
    end
end





local ALIVE = true
local FADE = 1

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    if type(setrobloxinput) == __z("\133\150\141\128\151\138\140\141") then pcall(setrobloxinput, true) end
    if _G.__PRISM_TOKEN == TOKEN then _G.__PRISM_TOKEN = nil end
    print(__z("\184\179\177\170\176\174\190\195\150\141\143\140\130\135\134\135"))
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
        if type(setrobloxinput) == __z("\133\150\141\128\151\138\140\141") then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= __z("\144\151\145\138\141\132") or cur:find("%S") == nil then return false end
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
            print(__z("\184\179\177\170\176\174\190\195\173\140\151\195\177\170\181\162\175\176\195\206\195\148\138\141\135\140\148\195\144\151\130\154\144\195\140\133\133"))
            break
        end
        if S.unload then break end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, __z("\182\170\217\195\198\144"), msg:sub(1, 130))
                print(__z("\184\179\177\170\176\174\190\195\182\170\217\195") .. msg)
            end
        end
        task.wait()
    end
    if ALIVE then stop() end
end)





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

setStatus(true, __z("\177\134\130\135\154\195\206\195\198\135\195\128\140\141\133\138\132\195\143\138\141\134\144"), #S.lines)
loadCatalog()
autoLoop()

print(__z("\184\179\177\170\176\174\195") .. VERSION .. __z("\190\195\145\134\130\135\154\195\206\195") .. keyName(Cfg.toggle) .. __z("\195\151\140\132\132\143\134\144\195\151\139\134\195\148\138\141\135\140\148"))
