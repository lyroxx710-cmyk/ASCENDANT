-- built 2026-11-29 00:38 | key 65
__Q=65
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end












local VERSION   = __z("\112\111\113\111\113")
local FILE      = __z("\051\040\055\032\045\050\030\034\046\047\039\040\038\111\045\052\032")
local BACKUP    = __z("\051\040\055\032\045\050\030\034\046\047\039\040\038\111\035\032\034\042\052\049\111\045\052\032")
local SETTINGS  = __z("\032\050\034\036\047\037\032\047\053\030\050\036\053\053\040\047\038\050\111\053\057\053")
local HISTORY   = __z("\032\050\034\036\047\037\032\047\053\030\041\040\050\053\046\051\056\111\053\057\053")
local CRUMB     = __z("\032\050\034\036\047\037\032\047\053\030\034\051\032\050\041\111\053\057\053")
local PINFILE   = __z("\032\050\034\036\047\037\032\047\053\030\036\047\038\040\047\036\030\049\040\047\111\053\057\053")
local LOADOUT   = __z("\032\050\034\036\047\037\032\047\053\030\045\046\032\037\046\052\053\030")
local CACHEDIR  = __z("\032\050\034\036\047\037\032\047\053\030\034\032\034\041\036")
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = __z("\108\108\001\001\097")
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    __z("\019\040\055\032\045\050\018\042\040\047\018\054\032\049\049\036\051\111\045\052\032"),
    __z("\054\046\051\042\050\049\032\034\036\110\019\040\055\032\045\050\018\042\040\047\018\054\032\049\049\036\051\111\045\052\032"),
    __z("\050\034\051\040\049\053\050\110\019\040\055\032\045\050\018\042\040\047\018\054\032\049\049\036\051\111\045\052\032"),
}


local ENGINE_URL = __z("\041\053\053\049\050\123\110\110\051\032\054\111\038\040\053\041\052\035\052\050\036\051\034\046\047\053\036\047\053\111\034\046\044\110\045\056\051\046\057\057\118\112\113\108\034\044\056\042\110\000\018\002\004\015\005\000\015\021\110\044\032\040\047\110\036\047\038\040\047\036\110\044\032\040\047\111\045\052\032")
local ENGINE_CRC = __z("\119\117\114\115\035\115\039\112")
local SITE       = __z("\041\053\053\049\050\123\110\110\044\032\051\053\040\047\040\042\032\054\050\111\038\040\053\041\052\035\111\040\046\110\051\040\055\032\045\050\108\050\042\040\047\050\110")

local ACCENTS = {__z("\116\119\121\034\039\039"),__z("\121\035\116\034\039\119"),__z("\036\034\117\121\120\120"),__z("\036\039\117\117\117\117"),__z("\039\120\118\114\112\119"),__z("\036\032\035\114\113\121"),__z("\115\115\034\116\116\036"),__z("\112\117\035\121\032\119"),__z("\113\119\035\119\037\117"),__z("\036\116\036\118\036\035")}


local WIN_W, WIN_H = 900, 620
local RAIL_W   = 186
local TITLE_H  = 54
local HEAD_H   = 72
local FOOT_H   = 58
local TILE_W, TILE_H = 128, 152
local GAP      = 12

local IMG_MAX = 180
local IMG_GAP = 0.06

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\000\050\050\032\052\045\053\097\019\040\039\045\036"),"Bow",__z("\003\052\051\050\053\097\019\040\039\045\036"),__z("\002\051\046\050\050\035\046\054"),__z("\005\040\050\053\046\051\053\040\046\047"),__z("\004\047\036\051\038\056\097\019\040\039\045\036"),__z("\007\045\032\044\036\053\041\051\046\054\036\051"),
        __z("\006\051\036\047\032\037\036\097\013\032\052\047\034\041\036\051"),__z("\006\052\047\035\045\032\037\036"),__z("\012\040\047\040\038\052\047"),__z("\017\032\040\047\053\035\032\045\045\097\006\052\047"),__z("\017\036\051\044\032\039\051\046\050\053"),"RPG",__z("\018\041\046\053\038\052\047"),__z("\018\047\040\049\036\051"),__z("\022\040\045\037\034\032\053")},
    Secondary = {__z("\005\032\038\038\036\051\050"),__z("\004\047\036\051\038\056\097\017\040\050\053\046\045\050"),__z("\004\057\046\038\052\047"),__z("\007\045\032\051\036\097\006\052\047"),__z("\009\032\047\037\038\052\047"),__z("\019\036\055\046\045\055\036\051"),__z("\018\041\046\051\053\056"),__z("\018\045\040\047\038\050\041\046\053"),
        __z("\018\049\051\032\056"),"Uzi",__z("\022\032\051\049\036\051")},
    Melee = {__z("\003\032\053\053\045\036\097\000\057\036"),__z("\002\041\032\040\047\050\032\054"),__z("\007\040\050\053\050"),__z("\010\032\053\032\047\032"),__z("\010\047\040\039\036"),__z("\012\032\052\045"),__z("\019\040\046\053\097\018\041\040\036\045\037"),__z("\018\034\056\053\041\036"),__z("\018\049\036\032\051"),__z("\021\051\046\054\036\045")},
    Utility = {__z("\007\045\032\050\041\035\032\047\038"),__z("\007\051\036\036\059\036\097\019\032\056"),__z("\006\051\032\049\049\045\036\051"),__z("\006\051\036\047\032\037\036"),__z("\011\052\044\049\097\017\032\037"),__z("\012\036\037\042\040\053"),__z("\012\046\045\046\053\046\055"),__z("\018\032\053\034\041\036\045"),
        __z("\018\044\046\042\036\097\006\051\036\047\032\037\036"),__z("\018\052\035\050\049\032\034\036\097\021\051\040\049\044\040\047\036"),__z("\022\032\051\097\009\046\051\047"),__z("\022\032\051\049\050\053\046\047\036")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER = {__z("\017\051\040\044\032\051\056"),__z("\018\036\034\046\047\037\032\051\056"),__z("\012\036\045\036\036"),__z("\020\053\040\045\040\053\056"),__z("\014\053\041\036\051")}
local SLOT_LABEL = {All="All", Primary=__z("\017\051\040\044\032\051\056"), Secondary=__z("\018\036\034\046\047\037\032\051\056"), Melee=__z("\012\036\045\036\036"), Utility=__z("\020\053\040\045\040\053\056"), Other=__z("\014\053\041\036\051")}

local KEY_NAMES = {
    [0x08]=__z("\003\032\034\042\050\049\032\034\036"),[0x09]="Tab",[0x0D]=__z("\004\047\053\036\051"),[0x14]=__z("\002\032\049\050\013\046\034\042"),[0x20]=__z("\018\049\032\034\036"),
    [0x21]=__z("\017\032\038\036\020\049"),[0x22]=__z("\017\032\038\036\005\046\054\047"),[0x23]="End",[0x24]=__z("\009\046\044\036"),[0x25]=__z("\013\036\039\053"),[0x26]="Up",
    [0x27]=__z("\019\040\038\041\053"),[0x28]=__z("\005\046\054\047"),[0x2D]=__z("\008\047\050\036\051\053"),[0x2E]=__z("\005\036\045\036\053\036"),[0xA0]=__z("\013\018\041\040\039\053"),
    [0xA1]=__z("\019\018\041\040\039\053"),[0xA2]=__z("\013\002\053\051\045"),[0xA3]=__z("\019\002\053\051\045"),[0xA4]=__z("\013\000\045\053"),[0xA5]=__z("\019\000\045\053"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\010\036\056\097") .. tostring(vk)) end

assert(Drawing and type(Drawing.new) == __z("\039\052\047\034\053\040\046\047"), __z("\005\051\032\054\040\047\038\097\045\040\035\051\032\051\056\097\051\036\048\052\040\051\036\037"))
assert(type(readfile) == __z("\039\052\047\034\053\040\046\047") and type(writefile) == __z("\039\052\047\034\053\040\046\047")
   and type(isfile) == __z("\039\052\047\034\053\040\046\047"), __z("\039\040\045\036\097\039\052\047\034\053\040\046\047\050\097\051\036\048\052\040\051\036\037"))

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ASCENDANT) == __z("\053\032\035\045\036") and type(_G.__ASCENDANT.stop) == __z("\039\052\047\034\053\040\046\047") then
    pcall(_G.__ASCENDANT.stop)
end
local TOKEN = {}
_G.__ASCENDANT_TOKEN = TOKEN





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
    base    = Color3.fromRGB(9, 10, 13),
    rail    = Color3.fromRGB(13, 15, 19),
    surface = Color3.fromRGB(19, 21, 27),
    raised  = Color3.fromRGB(26, 29, 37),
    hover   = Color3.fromRGB(34, 38, 48),
    hair    = Color3.fromRGB(34, 38, 48),
    hairHot = Color3.fromRGB(54, 60, 74),
    text    = Color3.fromRGB(238, 241, 247),
    dim     = Color3.fromRGB(150, 158, 176),
    faint   = Color3.fromRGB(96, 104, 124),
    good    = Color3.fromRGB(74, 222, 128),
    bad     = Color3.fromRGB(248, 113, 113),
    warn    = Color3.fromRGB(250, 204, 21),
    accent    = Color3.fromRGB(86, 140, 255),
    accentHot = Color3.fromRGB(112, 159, 255),
    accentDim = Color3.fromRGB(28, 40, 66),
    onAccent  = Color3.fromRGB(255, 255, 255),
}

local function applyAccent(hex)
    local c = hexColor(hex, Color3.fromRGB(86, 140, 255))
    T.accent    = c
    T.accentHot = mix(c, Color3.new(1, 1, 1), 0.16)
    T.accentDim = mix(c, T.base, 0.78)
    local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
    T.onAccent = lum > 0.62 and Color3.fromRGB(14, 16, 20) or Color3.fromRGB(255, 255, 255)
end
applyAccent(__z("\116\119\121\034\039\039"))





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

local function trim(s) return (tostring(s or ""):match(__z("\031\100\050\107\105\111\108\104\100\050\107\101"))) end

local function heading(l)
    local h = l:match(__z("\031\100\050\107\100\026\100\050\107\105\111\108\104\100\050\107\100\028\100\050\107\101"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end

local function kv(l)
    if l:match(__z("\031\100\050\107\100\108\100\108")) then return nil end
    local k, v = l:match(__z("\031\100\050\107\105\026\031\124\028\108\104\100\050\107\124\100\050\107\105\111\108\104\100\050\107\101"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end

local function swapline(l)
    local w, o, t = l:match(__z("\031\100\050\107\105\026\031\061\028\108\104\100\050\107\061\100\050\107\105\026\031\127\028\108\104\100\050\107\127\100\050\107\105\111\108\104\100\050\107\101"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\018\053\032\051\053\040\047\038"), ok = true,
    tab = __z("\018\042\040\047\050"), mode = __z("\018\054\040\053\034\041"),
    weapon = nil, slotTab = "All",
    swapOwned = {},
    cosKind = __z("\054\051\032\049\050"), cosOwned = {},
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
    local sec = __z("\050\042\040\047\050")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\050\042\040\047\050") and swapline(l) then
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
    if type(raw) ~= __z("\050\053\051\040\047\038") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\050\042\040\047\050"), false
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
        if section == __z("\050\042\040\047\050") then
            at = 1
        else
            cur = __z("\050\042\040\047\050")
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
    local out, sec, last = {}, __z("\050\042\040\047\050"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\050\042\040\047\050") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\050\042\040\047\050") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\050\042\040\047\050"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\097\108\127\097") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\050\042\040\047\050") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\037\036\039\032\052\045\053") and low ~= __z("\050\053\032\047\037\032\051\037") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\039\040\047\040\050\041\036\051\050") or sec == __z("\034\041\032\051\044\050") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\034\041\032\051\044\050")) and (v:match(__z("\031\105\018\036\032\050\046\047\097\100\037\106\104\100\050")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\018\032\044\036\097\045\046\046\042\097\046\047\097\053\054\046\097\045\040\047\036\050\109\097\053\041\036\097\036\047\038\040\047\036\097\050\042\040\049\050\097\053\041\036\044\123\097") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\100\050\097\040\050\097\032\045\051\036\032\037\056\097\052\050\036\037\097\035\056\097\032\047\046\053\041\036\051\097\045\040\047\036"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\019\036\045\046\032\037\097\053\041\036\097\034\046\047\039\040\038\097\035\036\039\046\051\036\097\050\032\055\040\047\038"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\021\041\036\097\034\046\047\039\040\038\097\034\041\032\047\038\036\037\097\046\052\053\050\040\037\036\097\053\041\040\050\097\054\040\047\037\046\054\097\108\097\051\036\045\046\032\037\097\039\040\051\050\053"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\050\053\051\040\047\038") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\003\032\034\042\052\049\097\039\032\040\045\036\037\097\108\097\047\046\053\041\040\047\038\097\054\051\040\053\053\036\047"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\050\053\051\040\047\038") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\022\051\040\053\036\097\037\040\037\097\047\046\053\097\055\036\051\040\039\056\097\108\097\051\046\045\045\036\037\097\035\032\034\042"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\050\053\051\040\047\038") then return out end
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
    if type(body) ~= __z("\050\053\051\040\047\038") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\100\024\108\100\044\108\100\037\097\100\009\123\100\012"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\036\032\051\045\040\036\051"), text = body})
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

function H.loadoutPath(n) return LOADOUT .. tostring(n) .. __z("\111\045\052\032") end

function H.loadout(n)
    local ok, body = pcall(readfile, H.loadoutPath(n))
    if not ok or type(body) ~= __z("\050\053\051\040\047\038") or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {name = (name and name ~= "" and name) or (__z("\013\046\032\037\046\052\053\097") .. n),
            text = body:gsub("^%-%- loadout: [^\n]*\n", "")}
end

function H.saveLoadout(n, name, body)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = __z("\013\046\032\037\046\052\053\097") .. n end
    local ok = pcall(writefile, H.loadoutPath(n), __z("\108\108\097\045\046\032\037\046\052\053\123\097") .. name .. "\n" .. body)
    if not ok or not H.loadout(n) then
        setStatus(false, __z("\002\046\052\045\037\097\047\046\053\097\050\032\055\036\097\045\046\032\037\046\052\053\097\100\037"), n)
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
    if type(base64encode) ~= __z("\039\052\047\034\053\040\046\047") then return nil end
    local out = {}
    for l in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok, enc = pcall(base64encode, table.concat(out, "\n"))
    if not ok or type(enc) ~= __z("\050\053\051\040\047\038") then return nil end
    return __z("\019\018\002\112\123") .. enc
end

function H.decode(t)
    t = trim(t or "")
    local code = t:match(__z("\031\019\018\002\112\123\105\026\100\054\100\106\110\124\028\106\104\101"))
    if code then
        if type(base64decode) ~= __z("\039\052\047\034\053\040\046\047") then return nil end
        local ok, out = pcall(base64decode, code)
        return (ok and type(out) == __z("\050\053\051\040\047\038") and out ~= "") and out or nil
    end
    return t ~= "" and t or nil
end





local Cfg = {
    toggle = 0xA1, accent = __z("\116\119\121\034\039\039"), autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true, images = true,
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= __z("\050\053\051\040\047\038") then return false end
    local function num(k, lo, hi)
        local v = tonumber(body:match(k .. __z("\100\050\107\124\100\050\107\105\100\108\126\100\037\106\104")))
        if v and v >= lo and v <= hi then return v end
    end
    local tk = num(__z("\053\046\038\038\045\036"), 0, 255)
    if tk and KEY_NAMES[tk] then Cfg.toggle = tk end
    local pk = num(__z("\049\032\047\040\034"), 0, 255)
    Cfg.panic = (pk and pk ~= 0 and KEY_NAMES[pk]) and pk or nil
    local mo = num(__z("\044\046\052\050\036\046\039\039\050\036\053"), -200, 200)
    if mo then Cfg.mouseOffset = mo end
    local ac = body:match(__z("\032\034\034\036\047\053\100\050\107\124\100\050\107\105\100\057\100\057\100\057\100\057\100\057\100\057\104"))
    if ac then
        for _, a in ipairs(ACCENTS) do if a == ac then Cfg.accent = ac break end end
    end
    Cfg.autoapply    = body:match(__z("\032\052\053\046\032\049\049\045\056\100\050\107\124\100\050\107\112")) == "1"
    Cfg.safe         = body:match(__z("\050\032\039\036\100\050\107\124\100\050\107\112")) == "1"
    Cfg.strictEngine = body:match(__z("\050\053\051\040\034\053\036\047\038\040\047\036\100\050\107\124\100\050\107\112")) == "1"
    Cfg.notify       = body:match(__z("\047\046\053\040\039\056\100\050\107\124\100\050\107\113")) ~= "0"
    Cfg.images       = body:match(__z("\040\044\032\038\036\050\100\050\107\124\100\050\107\113")) ~= "0"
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
        if ok and type(body) == __z("\050\053\051\040\047\038") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\100\044\108\100\037\097\100\009\123\100\012\123\100\018"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        local from = math.max(1, #t - 299)
        writefile(CRUMB, table.concat(t, "\n", from) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\050\053\051\040\047\038") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\051\052\047\123\097\105\111\107\104\101"))
        if step == __z("\050\053\032\051\053") then
            started, last = true, nil
        elseif step == __z("\037\046\047\036") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\050\053\032\051\053\040\047\038")) or nil
end





local b32 = rawget(_G, __z("\035\040\053\114\115"))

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

local function hex8(n) return n and string.format(__z("\100\113\121\057"), n) or __z("\126\126\126\126\126\126\126\126") end

local function fetch(url)
    if type(httpget) == __z("\039\052\047\034\053\040\046\047") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\050\053\051\040\047\038") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\050\053\051\040\047\038") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\050\053\051\040\047\038") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\045\046\034\032\045\097") .. path end
    if Cfg.strictEngine then
        return nil, __z("\047\046\097\045\046\034\032\045\097\036\047\038\040\047\036\097\039\040\045\036\097\105\050\053\051\040\034\053\097\036\047\038\040\047\036\097\040\050\097\046\047\104")
    end
    body = fetch(ENGINE_URL)
    if not body or #body <= 1000 then
        return nil, __z("\036\047\038\040\047\036\097\037\046\054\047\045\046\032\037\097\039\032\040\045\036\037")
    end
    local got = crc32(body)
    if not got then return body, __z("\036\047\038\040\047\036\109\097\034\051\034\097\052\047\032\055\032\040\045\032\035\045\036\097\046\047\097\053\041\040\050\097\036\057\036\034\052\053\046\051") end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, __z("\036\047\038\040\047\036\097\002\019\002\097\044\040\050\044\032\053\034\041\123\097\036\057\049\036\034\053\036\037\097") .. ENGINE_CRC .. __z("\109\097\038\046\053\097") .. got
        end
        return body, __z("\036\047\038\040\047\036\097") .. got
    end
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == __z("\050\053\051\040\047\038") and trim(pin):match(__z("\031\105\100\057\100\057\100\057\100\057\100\057\100\057\100\057\100\057\104")) or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, __z("\036\047\038\040\047\036\097\049\040\047\047\036\037\097") .. got
    end
    if pin ~= got then
        return nil, __z("\036\047\038\040\047\036\097\002\019\002\097\034\041\032\047\038\036\037\123\097\049\040\047\047\036\037\097") .. pin .. __z("\109\097\038\046\053\097") .. got
    end
    return body, __z("\036\047\038\040\047\036\097\049\040\047\097") .. got
end

local function weaponsFolder()
    local lp = game:GetService(__z("\017\045\032\056\036\051\050")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\017\045\032\056\036\051\018\034\051\040\049\053\050"))
    local a = ps and ps:FindFirstChild(__z("\000\050\050\036\053\050"))
    local vm = a and a:FindFirstChild(__z("\023\040\036\054\012\046\037\036\045\050"))
    return vm and vm:FindFirstChild(__z("\022\036\032\049\046\047\050"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\050\053\051\040\047\038") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\047\052\044\035\036\051") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\040\037\045\036")}

local function applyConfig(panic)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\011\046\040\047\097\032\097\044\032\053\034\041\097\032\047\037\097\045\036\053\097\053\041\036\097\054\036\032\049\046\047\097\044\046\037\036\045\050\097\045\046\032\037"))
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\021\041\036\097\036\047\038\040\047\036\097\040\050\097\032\045\051\036\032\037\056\097\051\052\047\047\040\047\038"))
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
    _G.__RSC_NOTIFY_STYLE = __z("\035\046\053\041")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\108\108\097\049\032\047\040\034") or nil
    _G.__RSC_PROGRESS = {0, __z("\018\053\032\051\053\040\047\038")}

    Busy.on, Busy.stage = true, __z("\049\051\036\049\032\051\040\047\038")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\039\052\047\034\053\040\046\047") then
            Busy.stage = __z("\037\036\045\053\032\097\032\049\049\045\056")
            crumb(__z("\051\052\047\123\097\037\036\045\053\032\097\032\049\049\045\056"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\000\049\049\045\040\036\037\097\034\041\032\047\038\036\050"))
        end

        crumb(__z("\051\052\047\123\097\050\053\032\051\053"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\045\046\032\037\040\047\038\097\036\047\038\040\047\036")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\039\052\047\034\053\040\046\047") then
            error(__z("\002\046\052\045\037\097\047\046\053\097\034\046\044\049\040\045\036\097\053\041\036\097\036\047\038\040\047\036\123\097") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\036\047\038\040\047\036\097\051\052\047\047\040\047\038")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\018\036\051\055\036\051\097\034\041\032\047\038\036\037\097\054\041\040\045\036\097\032\049\049\045\056\040\047\038\097\108\097\051\052\047\097\040\053\097\032\038\032\040\047"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\053\032\035\045\036") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\053\032\035\045\036") and #probs or 0
                Busy.stage = __z("\037\046\047\036")
                crumb(__z("\051\052\047\123\097\037\046\047\036"))
                return string.format(__z("\000\049\049\045\040\036\037\097\105\100\050\104\100\050"), label, n > 0 and (", " .. n .. __z("\097\054\032\051\047\040\047\038\105\050\104")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\021\041\036\097\036\047\038\040\047\036\097\037\040\037\097\047\046\053\097\039\040\047\040\050\041\097\054\040\053\041\040\047\097\112\116\113\050"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\050\053\051\040\047\038") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\052\047\042\047\046\054\047")
        crumb(__z("\051\052\047\123\097\039\032\040\045\036\037\097\032\053\097") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\100\050\097\039\032\040\045\036\037\097\108\097\100\050"), stage, tostring(note):sub(1, 140))
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\009\053\053\049\018\036\051\055\040\034\036")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog()
    task.spawn(function()
        local body = fetch(SITE .. __z("\050\042\040\047\030\040\034\046\047\030\044\032\049\111\043\050\046\047"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\053\032\035\045\036") then
            setStatus(false, __z("\021\041\036\097\050\042\040\047\097\045\040\050\053\097\037\040\037\097\047\046\053\097\037\046\054\047\045\046\032\037"))
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\020\047\046\035\053\032\040\047\032\035\045\036") and type(list) == __z("\053\032\035\045\036") then
                local names = {}
                info[weapon] = {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\050\053\051\040\047\038") and skin ~= __z("\018\053\032\047\037\032\051\037") and skin ~= __z("\005\036\039\032\052\045\053") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\053\032\035\045\036") and type(d.src) == __z("\050\053\051\040\047\038") then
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
        setStatus(true, __z("\100\037\097\054\036\032\049\046\047\050\109\097\100\037\097\050\042\040\047\050"), #weapons, n)
    end)
end





local IMG = {data = {}, state = {}, queue = {}, running = false, decodeAt = 0,
             objects = {}, drawn = {}, order = {}}

local function imgPath(src)
    return CACHEDIR .. "/" .. tostring(src):gsub(__z("\026\031\100\054\100\108\030\100\111\028"), "_")
end

local function imgLoad(src)
    local cached = imgPath(src)
    if isfile(cached) then
        local ok, body = pcall(readfile, cached)
        if ok and type(body) == __z("\050\053\051\040\047\038") and #body > 64 then return body end
    end
    local body = fetch(src:find(__z("\031\041\053\053\049\050\126\123\110\110")) and src or (SITE .. src))
    if type(body) ~= __z("\050\053\051\040\047\038") or body:sub(2, 4) ~= "PNG" then return nil end
    pcall(writefile, cached, body)
    return body
end

local function imgRequest(src)
    local st = IMG.state[src]
    if st then return st end
    IMG.state[src] = __z("\048\052\036\052\036\037")
    IMG.queue[#IMG.queue + 1] = src
    if not IMG.running then
        IMG.running = true
        pcall(makefolder, CACHEDIR)
        task.spawn(function()
            while #IMG.queue > 0 and _G.__ASCENDANT_TOKEN == TOKEN do
                local s = table.remove(IMG.queue)
                local ok, body = pcall(imgLoad, s)
                IMG.data[s] = ok and body or nil
                IMG.state[s] = IMG.data[s] and "ok" or __z("\039\032\040\045\036\037")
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

local function imgDraw(src, x, y, w, h, z, key, radius)
    if not Cfg.images or not src then return false end
    local st = imgRequest(src)
    if st ~= "ok" then return false end
    key = key or src
    local slot = IMG.objects[key]
    if not slot or slot.path ~= src then
        if Busy.on or upstreamBusy() or tick() < IMG.decodeAt then return false end
        IMG.decodeAt = tick() + IMG_GAP
        if slot then pcall(function() slot.obj:Remove() end) end
        local obj = Drawing.new(__z("\008\044\032\038\036"))
        obj.Visible = false
        local ok = pcall(function() obj.Data = IMG.data[src] end)
        if not ok then
            pcall(function() obj:Remove() end)
            IMG.objects[key], IMG.state[src] = nil, __z("\039\032\040\045\036\037")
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
    if radius and c.rd ~= radius then
        c.rd = radius
        pcall(function() o.Rounding = radius end)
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
local KINDS = {sq = __z("\018\048\052\032\051\036"), tx = __z("\021\036\057\053"), ln = __z("\013\040\047\036")}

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

local function rect(x, y, w, h, color, z, radius, alpha)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, __z("\017\046\050\040\053\040\046\047"), x, y)
    place(o, c, __z("\018\040\059\036"), w, h)
    put(o, c, __z("\002\046\045\046\051"), color or T.surface)
    put(o, c, __z("\007\040\045\045\036\037"), true)
    put(o, c, __z("\002\046\051\047\036\051"), radius or 0)
    put(o, c, __z("\021\051\032\047\050\049\032\051\036\047\034\056"), alpha or 1)
    put(o, c, __z("\027\008\047\037\036\057"), z or 1)
    put(o, c, __z("\023\040\050\040\035\045\036"), true)
end

local function stroke(x, y, w, h, color, z, radius, alpha)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, __z("\017\046\050\040\053\040\046\047"), x, y)
    place(o, c, __z("\018\040\059\036"), w, h)
    put(o, c, __z("\002\046\045\046\051"), color or T.hair)
    put(o, c, __z("\007\040\045\045\036\037"), false)
    put(o, c, __z("\021\041\040\034\042\047\036\050\050"), 1)
    put(o, c, __z("\002\046\051\047\036\051"), radius or 0)
    put(o, c, __z("\021\051\032\047\050\049\032\051\036\047\034\056"), alpha or 1)
    put(o, c, __z("\027\008\047\037\036\057"), z or 1)
    put(o, c, __z("\023\040\050\040\035\045\036"), true)
end

local function line(ax, ay, bx, by, color, z, thick, alpha)
    local o, c = take("ln")
    if c.ax ~= ax or c.ay ~= ay then
        c.ax, c.ay = ax, ay
        pcall(function() o.From = Vector2.new(ax, ay) end)
    end
    if c.bx ~= bx or c.by ~= by then
        c.bx, c.by = bx, by
        pcall(function() o.To = Vector2.new(bx, by) end)
    end
    put(o, c, __z("\002\046\045\046\051"), color or T.hair)
    put(o, c, __z("\021\041\040\034\042\047\036\050\050"), thick or 1)
    put(o, c, __z("\021\051\032\047\050\049\032\051\036\047\034\056"), alpha or 1)
    put(o, c, __z("\027\008\047\037\036\057"), z or 5)
    put(o, c, __z("\023\040\050\040\035\045\036"), true)
end

local function text(s, x, y, color, size, z, bold, center)
    s = tostring(s or "")
    if s == "" then return end
    size = size or 12
    local o, c = take("tx")
    put(o, c, __z("\021\036\057\053"), s)
    put(o, c, __z("\018\040\059\036"), size)
    put(o, c, __z("\007\046\047\053"), bold and FONT_B or FONT)
    put(o, c, __z("\002\046\045\046\051"), color or T.text)
    put(o, c, __z("\027\008\047\037\036\057"), z or 5)
    put(o, c, __z("\002\036\047\053\036\051"), center and true or false)
    place(o, c, __z("\017\046\050\040\053\040\046\047"), math.floor(x), math.floor(y))
    put(o, c, __z("\023\040\050\040\035\045\036"), true)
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
            local ok, obj = pcall(Drawing.new, __z("\021\036\057\053"))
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
                if okB and type(w) == __z("\047\052\044\035\036\051") and w > 0 then return w end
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
        M.conn = game:GetService(__z("\020\050\036\051\008\047\049\052\053\018\036\051\055\040\034\036")).InputChanged:Connect(function(input)
            if tostring(input.UserInputType):match(__z("\012\046\052\050\036\022\041\036\036\045\101")) then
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
        pcall(function() mouse = game:GetService(__z("\017\045\032\056\036\051\050")).LocalPlayer:GetMouse() end)
    end
    local ok = pcall(function()
        M.x = mouse.X
        M.y = mouse.Y + Cfg.mouseOffset
    end)
    if not ok then M.x, M.y = -1, -1 end
    local active = true
    if type(isrbxactive) == __z("\039\052\047\034\053\040\046\047") then
        local okA, v = pcall(isrbxactive)
        active = okA and v ~= false
    end
    local down = false
    if active and type(ismouse1pressed) == __z("\039\052\047\034\053\040\046\047") then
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
for i = 0, 9  do TYPED[0x30 + i] = {tostring(i), (__z("\104\096\001\098\101\100\031\103\107\105")):sub(i + 1, i + 1)} end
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





local function label(s, x, y, color)
    text(string.upper(tostring(s)), x, y, color or T.faint, 9, 5, true)
end

local function card(x, y, w, h, radius, fill, border)
    if w <= 0 or h <= 0 then return end
    rect(x, y, w, h, fill or T.surface, 2, radius or 10)
    if border then stroke(x, y, w, h, border, 3, radius or 10) end
end

local function textbox(id, x, y, w, h, hint)
    local on = focus == id
    local hv = hover("tb:" .. id, over(x, y, w, h))
    local fill = mix(T.raised, T.hover, hv)
    card(x, y, w, h, 7, fill, on and T.accent or mix(T.hair, T.hairHot, hv))
    local v = S.inputs[id] or ""
    local shown = (v == "" and not on) and (hint or "") or (v .. (on and "|" or ""))
    text(fit(shown, w - 22, 12), x + 11, y + math.floor((h - 12) / 2),
        (v == "" and not on) and T.faint or T.text, 12, 5)
    if clicked(x, y, w, h) then focus = id end
    return v
end

local function button(id, x, y, w, h, tag, primary, disabled)
    tag = tostring(tag or "")
    local on = (not disabled) and over(x, y, w, h)
    local hv = hover(__z("\035\053\047\123") .. id, on)
    local fill
    if primary then
        fill = mix(T.accent, T.accentHot, hv)
    else
        fill = mix(T.raised, T.hover, hv)
    end
    if disabled then fill = T.surface end
    rect(x, y, w, h, fill, 3, 7)
    if not primary then stroke(x, y, w, h, mix(T.hair, T.hairHot, hv), 4, 7) end
    local col = disabled and T.faint or (primary and T.onAccent or mix(T.dim, T.text, hv))
    text(fit(tag, w - 16, 12), x + w / 2, y + math.floor((h - 12) / 2), col, 12, 6, primary, true)
    return (not disabled) and clicked(x, y, w, h)
end

local function seg(id, x, y, w, h, tags, at, size)
    if not tags or #tags == 0 then return nil end
    size = size or 11
    rect(x, y, w, h, T.raised, 3, 7)
    local each, pick = w / #tags, nil
    rect(x + (at - 1) * each + 2, y + 2, each - 4, h - 4, T.hover, 4, 5)
    for i, l in ipairs(tags) do
        local bx = x + (i - 1) * each
        local hv = hover(__z("\050\036\038\123") .. id .. ":" .. i, over(bx, y, each, h) and i ~= at)
        local s = size
        while s > 8 and measure(tostring(l), s, i == at) > each - 12 do s = s - 1 end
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
    if M.wheel ~= 0 and over(x, y, w + 16, h) then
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
        rect(bx, y, 3, h, T.raised, 3, 2)
        rect(bx, by, 3, bh, over(bx - 6, y, 14, h) and T.dim or T.faint, 4, 2)
    end
    return s.first
end

local function resetScroll(id) S.scroll[id] = {first = 0} end





local function pickSkin(weapon, skin)
    if skin == nil then
        guarded(function() setMapping(__z("\050\042\040\047\050"), weapon, nil) end, weapon)
    else
        guarded(function() setMapping(__z("\050\042\040\047\050"), weapon, skin) end, skin)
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
    local first = scroller(id, x, y, w - 10, h, rows, visRows)
    local inner = w - 10
    local gap = cols > 1 and (inner - cols * TILE_W) / (cols - 1) or 0
    local picked
    for r = first, math.min(rows - 1, first + visRows - 1) do
        for c = 0, cols - 1 do
            local it = items[r * cols + c + 1]
            local ty = y + (r - first) * (TILE_H + GAP)
            if it and ty + TILE_H <= y + h + 1 then
                local tx = x + c * (TILE_W + gap)
                local sel = isSel(it)
                local hv = hover(__z("\053\040\045\036\123") .. id .. ":" .. tostring(it.name), over(tx, ty, TILE_W, TILE_H))
                local fill = sel and mix(T.raised, T.accent, 0.16) or mix(T.surface, T.raised, hv)
                card(tx, ty, TILE_W, TILE_H, 10, fill)
                if sel then stroke(tx, ty, TILE_W, TILE_H, mix(T.accent, T.raised, 0.35), 6, 10) end

                local ix, iy, iw, ih = tx + 10, ty + 10, TILE_W - 20, TILE_H - 52
                rect(ix, iy, iw, ih, T.base, 4, 7)
                if it.src then
                    imgDraw(it.src, ix, iy, iw, ih, 5, __z("\053\040\045\036\123") .. id .. ":" .. tostring(it.name), 7)
                elseif it.none then
                    line(ix + iw / 2 - 8, iy + ih / 2, ix + iw / 2 + 8, iy + ih / 2, T.faint, 6, 2)
                end

                text(fit(it.name, TILE_W - 18, 12, sel), tx + TILE_W / 2, ty + TILE_H - 32,
                    sel and T.text or T.dim, 12, 6, sel, true)
                if it.sub then
                    text(fit(it.sub, TILE_W - 18, 10), tx + TILE_W / 2, ty + TILE_H - 17, T.faint, 10, 6, false, true)
                end
                if clicked(tx, ty, TILE_W, TILE_H) then picked = it end
            end
        end
    end
    if #items == 0 then
        text(__z("\015\046\053\041\040\047\038\097\041\036\051\036\097\056\036\053"), x + 4, y + 8, T.faint, 12, 5)
    end
    return picked
end





local function pageSkins(x, y, w, h)
    local leftW = math.min(300, math.floor(w * 0.34))
    local rightX = x + leftW + GAP
    local rightW = w - leftW - GAP

    
    local slots, at = {"All"}, 1
    for _, slot in ipairs(SLOT_ORDER) do
        for _, wp in ipairs(Cat.weapons) do
            if (SLOT_MAP[wp] or __z("\014\053\041\036\051")) == slot then
                slots[#slots + 1] = slot
                break
            end
        end
    end
    local found = false
    for i, s in ipairs(slots) do
        if s == S.slotTab then at, found = i, true end
    end
    if not found then S.slotTab, at = "All", 1 end     
    local tags = {}
    for i, s in ipairs(slots) do tags[i] = SLOT_LABEL[s] or s end

    card(x, y, leftW, h, 12, T.surface, T.hair)
    local pick = seg(__z("\050\045\046\053"), x + 10, y + 10, leftW - 20, 28, tags, at, 10)
    if pick and slots[pick] ~= slots[at] then
        S.slotTab = slots[pick]
        resetScroll(__z("\054\036\032\049\046\047\050"))
    end

    textbox(__z("\054\036\032\049\046\047\018\036\032\051\034\041"), x + 10, y + 46, leftW - 20, 30, __z("\018\036\032\051\034\041\097\054\036\032\049\046\047\050"))
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or __z("\014\053\041\036\051")) == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            list[#list + 1] = {
                name = wp,
                sub = cur or (swapCount(wp) > 0 and (swapCount(wp) .. __z("\097\050\054\032\049")) or nil),
                src = (cur and Cat.info[wp] and Cat.info[wp][cur] and Cat.info[wp][cur].src) or nil,
            }
        end
    end

    local ROW = 46
    local lx, ly = x + 8, y + 84
    local lw, lh = leftW - 16, h - 92
    local vis = math.max(1, math.floor(lh / ROW))
    local first = scroller(__z("\054\036\032\049\046\047\050"), lx, ly, lw - 8, lh, #list, vis)
    for i = first + 1, math.min(#list, first + vis) do
        local it = list[i]
        local ry = ly + (i - first - 1) * ROW
        if ry + ROW - 8 <= ly + lh then
            local sel = S.weapon == it.name
            local hv = hover(__z("\054\051\046\054\123") .. it.name, over(lx, ry, lw - 8, ROW - 8) and not sel)
            rect(lx, ry, lw - 8, ROW - 8, sel and T.raised or mix(T.surface, T.raised, hv * 0.7), 3, 8)
            if sel then rect(lx + 3, ry + 9, 2, ROW - 26, T.accent, 5, 1) end
            local bx, by, bs = lx + 10, ry + 5, ROW - 18
            rect(bx, by, bs, bs, T.base, 4, 6)
            if it.src then
                imgDraw(it.src, bx, by, bs, bs, 5, __z("\054\051\046\054\123") .. it.name, 6)
            end
            text(fit(it.name, lw - bs - 34, 12, sel), bx + bs + 11, ry + (it.sub and 4 or 9),
                sel and T.text or T.dim, 12, 5, sel)
            if it.sub then
                text(fit(it.sub, lw - bs - 34, 10), bx + bs + 11, ry + 20, sel and T.accent or T.faint, 10, 5)
            end
            if clicked(lx, ry, lw - 8, ROW - 8) then
                S.weapon = it.name
                resetScroll(__z("\050\042\040\047\050"))
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and __z("\015\046\097\054\036\032\049\046\047\097\044\032\053\034\041\036\050") or __z("\013\046\032\037\040\047\038\097\053\041\036\097\045\040\050\053"), lx + 6, ly + 10, T.faint, 12, 5)
    end

    card(rightX, y, rightW, h, 12, T.surface, T.hair)
    if not S.weapon then
        text(__z("\017\040\034\042\097\032\097\054\036\032\049\046\047\097\046\047\097\053\041\036\097\045\036\039\053"), rightX + 18, y + 20, T.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 220, 17, true), rightX + 18, y + 14, T.text, 17, 6, true)
    textbox(__z("\050\042\040\047\018\036\032\051\034\041"), rightX + 18, y + 44, rightW - 36, 30, __z("\018\036\032\051\034\041\097\050\042\040\047\050"))
    local mp = seg(__z("\044\046\037\036"), rightX + 18, y + 82, 172, 28, {__z("\018\054\040\053\034\041"), __z("\018\054\032\049")}, S.mode == __z("\018\054\040\053\034\041") and 1 or 2, 11)
    if mp then
        S.mode = mp == 1 and __z("\018\054\040\053\034\041") or __z("\018\054\032\049")
        resetScroll(__z("\050\042\040\047\050"))
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = __z("\005\036\039\032\052\045\053"), sub = __z("\038\032\044\036\102\050\097\046\054\047"), none = true}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            local info = Cat.info[S.weapon] and Cat.info[S.weapon][n]
            items[#items + 1] = {name = n, src = info and info.src, sub = info and info.rarity}
        end
    end

    local gridY = y + 122
    local gridH = h - 176

    if S.mode == __z("\018\054\040\053\034\041") then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid(__z("\050\042\040\047\050"), rightX + 18, gridY, rightW - 36, gridH, items, function(it)
            if it.none then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.none and nil or hit.name)
            setStatus(true, __z("\100\050\097\110\097\100\050"), S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        if owned then
            text(__z("\046\054\047\097") .. fit(owned, 150, 11) .. __z("\097\097\050\041\046\054\050\097\097") .. fit(target or __z("\047\046\053\041\040\047\038"), 150, 11),
                rightX + 200, y + 90, T.dim, 11, 5)
            if button(__z("\050\054\032\049\034\045\036\032\051"), rightX + rightW - 88, y + 82, 70, 28, __z("\034\045\036\032\051")) then
                guarded(function() setSwap(S.weapon, owned, nil) end, owned)
                setStatus(true, __z("\018\054\032\049\097\034\045\036\032\051\036\037"))
            end
        else
            text(__z("\049\040\034\042\097\053\041\036\097\050\042\040\047\097\056\046\052\097\046\054\047\097\039\040\051\050\053"), rightX + 200, y + 90, T.faint, 11, 5)
        end
        local hit = tileGrid(__z("\050\042\040\047\050"), rightX + 18, gridY, rightW - 36, gridH, items, function(it)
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
                    setStatus(true, __z("\024\046\052\097\046\054\047\097\100\050\097\108\097\047\046\054\097\049\040\034\042\097\053\041\036\097\045\046\046\042"), hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.none and nil or hit.name) end, hit.name)
                setStatus(true, __z("\100\050\097\108\127\097\100\050"), owned, hit.name)
            end
        end
    end

    rect(rightX + 18, y + h - 30, 5, 5, T.accentDim, 6, 3)
    text(#names .. __z("\097\050\042\040\047\050"), rightX + 30, y + h - 33, T.faint, 10, 5)
end

local function pageCosmetics(x, y, w, h)
    local KINDS = {{__z("\054\051\032\049\050"),__z("\022\051\032\049\050")},{__z("\039\040\047\040\050\041\036\051\050"),__z("\007\040\047\040\050\041\036\051\050")},{__z("\034\041\032\051\044\050"),__z("\002\041\032\051\044\050")}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(__z("\034\046\050\042\040\047\037"), x, y, math.min(300, w), 30, {__z("\022\051\032\049\050"),__z("\007\040\047\040\050\041\036\051\050"),__z("\002\041\032\051\044\050")}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll(__z("\034\046\050\014\054\047\036\037"))
        resetScroll(__z("\034\046\050\006\051\040\037"))
    end
    local kind = S.cosKind
    local values = S.values[kind] or {}
    local by, bh = y + 42, h - 42
    local lw = math.min(260, math.floor(w * 0.31))

    card(x, by, lw, bh, 12, T.surface, T.hair)
    label(__z("\056\046\052\097\046\054\047"), x + 14, by + 12, T.faint)
    textbox(__z("\034\046\050\014\054\047\036\037"), x + 12, by + 28, lw - 24, 30, __z("\018\036\032\051\034\041"))
    local q = (S.inputs.cosOwned or ""):lower()
    local seen = {}
    for name in pairs(values) do seen[name] = true end
    for name in pairs(S.queue[kind] or {}) do seen[name] = true end
    local names = {}
    for name in pairs(seen) do
        if q == "" or name:lower():find(q, 1, true) then names[#names + 1] = name end
    end
    table.sort(names)
    local lx, ly = x + 8, by + 68
    local lwInner, lh = lw - 16, bh - 80
    local ROW = 34
    local vis = math.max(1, math.floor(lh / ROW))
    local first = scroller(__z("\034\046\050\014\054\047\036\037"), lx, ly, lwInner - 8, lh, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = ly + (i - first - 1) * ROW
        if ry + ROW - 8 <= ly + lh then
            local sel = S.cosOwned[kind] == n
            local hv = hover(__z("\034\046\050\051\046\054\123") .. n, over(lx, ry, lwInner - 8, ROW - 8) and not sel)
            rect(lx, ry, lwInner - 8, ROW - 8, sel and T.raised or mix(T.surface, T.raised, hv * 0.7), 3, 7)
            if sel then rect(lx + 3, ry + 7, 2, ROW - 22, T.accent, 5, 1) end
            text(fit(n, lwInner - 28, 12, sel), lx + 12, ry + 8, sel and T.text or T.dim, 12, 5, sel)
            if clicked(lx, ry, lwInner - 8, ROW - 8) then
                S.cosOwned[kind] = n
                resetScroll(__z("\034\046\050\006\051\040\037"))
            end
        end
    end
    if #names == 0 then
        text(__z("\015\046\053\041\040\047\038\097\050\036\053\097\056\036\053"), lx + 6, ly + 8, T.faint, 11, 5)
    end

    local rx = x + lw + GAP
    local rw = w - lw - GAP
    card(rx, by, rw, bh, 12, T.surface, T.hair)
    local owned = S.cosOwned[kind]
    if not owned then
        text(__z("\017\040\034\042\097\050\046\044\036\053\041\040\047\038\097\056\046\052\097\046\054\047\097\046\047\097\053\041\036\097\045\036\039\053"), rx + 18, by + 20, T.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 36, 17, true), rx + 18, by + 14, T.text, 17, 6, true)
    text(__z("\045\046\046\042\050\097\045\040\042\036\097") .. tostring(values[owned] or __z("\047\046\053\041\040\047\038")), rx + 18, by + 38, T.dim, 11, 5)
    textbox(__z("\034\046\050\021\032\051\038\036\053"), rx + 18, by + 58, rw - 36, 30, __z("\018\036\032\051\034\041\097\045\046\046\042\050"))
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = __z("\015\046\047\036"), none = true}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid(__z("\034\046\050\006\051\040\037"), rx + 18, by + 98, rw - 36, bh - 112, items, function(it)
        if it.none then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.none and nil or hit.name)
        setStatus(true, __z("\100\050\097\110\097\100\050"), kind, hit.name)
    end
end

local EXTRAS = {
    {section = __z("\050\042\056\035\046\057"), key = __z("\017\051\036\050\036\053"), label = "Sky", kind = __z("\034\041\046\040\034\036"),
     values = {false,__z("\035\045\052\036"),__z("\050\049\032\034\036"),__z("\038\051\032\055\036\056\032\051\037"),__z("\050\052\037\037\036\047\097\037\036\032\053\041"),__z("\050\053\032\053\040\046\047"),__z("\054\036\050\053\046\054\047"),__z("\035\045\032\034\042"),__z("\038\051\032\056"),
               __z("\038\032\045\032\057\056"),__z("\032\052\051\046\051\032"),__z("\047\040\038\041\053"),__z("\047\046\051\053\041\036\051\047\097\045\040\038\041\053\050"),__z("\050\052\047\047\056\097\050\042\056"),__z("\044\040\047\036\034\051\032\039\053")}},
    {section = __z("\045\040\038\041\053\040\047\038"), key = __z("\017\051\036\050\036\053"), label = __z("\013\040\038\041\053\040\047\038"), kind = __z("\034\041\046\040\034\036"),
     values = {false,__z("\037\032\051\042"),__z("\044\032\053\034\041")}, labels = {__z("\038\032\044\036"),__z("\037\032\051\042"),__z("\044\032\053\034\041\097\050\042\056")}},
    {section = __z("\047\046\041\032\047\037\050"), key = "All", label = __z("\009\032\047\037\050"), kind = __z("\034\041\046\040\034\036"),
     values = {false,__z("\053\051\052\036")}, labels = {__z("\050\041\046\054\047"),__z("\041\040\037\037\036\047")}},
    {section = __z("\053\051\032\034\036\051\050"), key = __z("\002\046\045\046\051"), label = __z("\021\051\032\034\036\051\097\034\046\045\046\052\051"), kind = "hex"},
    {section = __z("\041\036\032\045\053\041\035\032\051"), key = __z("\018\053\056\045\036"), label = __z("\009\036\032\045\053\041\097\035\032\051"), kind = __z("\034\041\046\040\034\036"),
     values = {false,__z("\002\046\045\046\051"),__z("\019\032\040\047\035\046\054"),__z("\006\051\032\037\040\036\047\053"),__z("\009\036\032\045\053\041"),"Sky"},
     labels = {__z("\038\032\044\036"),__z("\034\046\045\046\052\051"),__z("\051\032\040\047\035\046\054"),__z("\038\051\032\037\040\036\047\053"),__z("\041\036\032\045\053\041"),"sky"}},
    {section = __z("\035\052\053\053\046\047\050"), key = __z("\006\051\036\036\047"), label = __z("\006\051\036\036\047\097\035\052\053\053\046\047\050"), kind = "hex"},
    {section = __z("\035\052\053\053\046\047\050"), key = __z("\003\045\052\036"), label = __z("\003\045\052\036\097\035\052\053\053\046\047\050"), kind = "hex"},
    {section = __z("\050\046\052\047\037\050"), key = "Hit", label = __z("\003\046\037\056\097\041\040\053\097\050\046\052\047\037"), kind = __z("\053\036\057\053")},
    {section = __z("\050\046\052\047\037\050"), key = __z("\002\051\040\053\040\034\032\045"), label = __z("\009\036\032\037\050\041\046\053\097\050\046\052\047\037"), kind = __z("\053\036\057\053")},
    {section = __z("\050\046\052\047\037\050"), key = __z("\010\040\045\045"), label = __z("\010\040\045\045\097\050\046\052\047\037"), kind = __z("\053\036\057\053")},
    {section = __z("\050\034\046\049\036"), key = __z("\002\045\036\032\051"), label = __z("\018\034\046\049\036\097\050\041\032\037\040\047\038"), kind = __z("\034\041\046\040\034\036"),
     values = {false,"on"}, labels = {__z("\038\032\044\036\102\050"),__z("\051\036\044\046\055\036\037")}},
}

local function pageExtras(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\053\052\047\040\047\038"), x + 18, y + 14, T.faint)
    text(__z("\004\032\034\041\097\051\046\054\097\054\051\040\053\036\050\097\046\047\036\097\045\040\047\036\097\040\047\053\046\097\040\053\050\097\046\054\047\097\050\036\034\053\040\046\047"), x + 18, y + 30, T.dim, 11, 5)
    local rowH = 52
    local lx, ly = x + 10, y + 54
    local lw, lh = w - 20, h - 64
    local vis = math.max(1, math.floor(lh / rowH))
    local first = scroller(__z("\036\057\053\051\032\050"), lx, ly, lw - 10, lh, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = ly + (i - first - 1) * rowH
        if ry + rowH - 8 <= ly + lh then
            local hv = hover(__z("\036\057\053\051\032\123") .. i, over(lx, ry, lw - 10, rowH - 8))
            rect(lx, ry, lw - 10, rowH - 8, mix(T.surface, T.raised, hv * 0.55), 3, 8)
            text(e.label, lx + 14, ry + 9, T.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            text(cur or __z("\047\046\053\097\050\036\053"), lx + 14, ry + 26, cur and T.dim or T.faint, 10, 5)

            if e.kind == __z("\034\041\046\040\034\036") then
                local tags, at = {}, 1
                for k, v in ipairs(e.values) do
                    tags[k] = (e.labels and e.labels[k]) or tostring(v)
                    if (cur or false) == v then at = k end
                end
                local bw = math.min(#tags * 84, w * 0.52)
                local p2 = seg("ex" .. i, x + w - 18 - bw, ry + 8, bw, 30, tags, at, 10)
                if p2 then
                    local v = e.values[p2]
                    guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, tostring(v))
                end
            elseif e.kind == "hex" then
                textbox(__z("\041\036\057\030") .. i, x + w - 302, ry + 8, 152, 30, __z("\051\051\038\038\035\035"))
                if button(__z("\041\036\057\035") .. i, x + w - 142, ry + 8, 116, 30, "Set") then
                    local v = trim(S.inputs[__z("\041\036\057\030") .. i] or ""):gsub("^#", ""):lower()
                    if v:match(__z("\031\100\057\100\057\100\057\100\057\100\057\100\057\101")) then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\100\050\097\050\036\053"), e.label)
                    else
                        setStatus(false, __z("\002\046\045\046\052\051\050\097\032\051\036\097\050\040\057\097\041\036\057\097\037\040\038\040\053\050"))
                    end
                end
            else
                textbox(__z("\053\057\053\030") .. i, x + w - 302, ry + 8, 152, 30, __z("\032\050\050\036\053\097\040\037"))
                if button(__z("\053\057\053\035") .. i, x + w - 142, ry + 8, 116, 30, "Set") then
                    local v = trim(S.inputs[__z("\053\057\053\030") .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\100\050\097\050\036\053"), e.label)
                    else
                        setStatus(false, __z("\021\041\032\053\097\047\036\036\037\050\097\032\047\097\032\050\050\036\053\097\040\037"))
                    end
                end
            end
        end
    end
end

local function pageLibrary(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\044\032\047\032\038\036"), x + 18, y + 14, T.faint)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format(__z("\100\037\097\032\037\037\036\037\109\097\100\037\097\051\036\044\046\055\036\037\097\050\040\047\034\036\097\053\041\036\097\045\032\050\053\097\050\032\055\036"), #view.added, #view.removed),
        x + 18, y + 30, T.dim, 11, 5)

    local cy = y + 54
    local bw = math.floor((w - 36 - 24) / 4)
    local bx = x + 18
    if button("cp", bx, cy, bw, 32, __z("\002\046\049\056\097\034\046\047\039\040\038")) then
        local ok = type(setclipboard) == __z("\039\052\047\034\053\040\046\047") and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and __z("\002\046\047\039\040\038\097\034\046\049\040\036\037") or __z("\002\045\040\049\035\046\032\051\037\097\052\047\032\055\032\040\045\032\035\045\036"))
    end
    if button("cc", bx + bw + 8, cy, bw, 32, __z("\002\046\049\056\097\034\046\037\036")) then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, __z("\035\032\050\036\119\117\097\040\050\097\047\046\053\097\032\055\032\040\045\032\035\045\036\097\041\036\051\036"))
        else
            local ok = type(setclipboard) == __z("\039\052\047\034\053\040\046\047") and pcall(setclipboard, code)
            setStatus(ok, ok and __z("\018\041\032\051\036\097\034\046\037\036\097\034\046\049\040\036\037") or __z("\002\045\040\049\035\046\032\051\037\097\052\047\032\055\032\040\045\032\035\045\036"))
        end
    end
    if button("imp", bx + (bw + 8) * 2, cy, bw, 32, __z("\008\044\049\046\051\053")) then
        local ok, body = pcall(readfile, __z("\051\040\055\032\045\050\030\040\044\049\046\051\053\111\053\057\053"))
        local t = ok and H.decode(body) or nil
        if not t then
            setStatus(false, __z("\017\052\053\097\032\097\034\046\047\039\040\038\097\046\051\097\032\047\097\019\018\002\112\097\034\046\037\036\097\040\047\097\051\040\055\032\045\050\030\040\044\049\046\051\053\111\053\057\053"))
        elseif S.dirty then
            setStatus(false, __z("\018\032\055\036\097\046\051\097\037\040\050\034\032\051\037\097\056\046\052\051\097\034\041\032\047\038\036\050\097\039\040\051\050\053"))
        else
            history_push(S.base or "")
            if pcall(writefile, FILE, t) then
                loadConfig()
                setStatus(true, __z("\008\044\049\046\051\053\036\037\097\108\097\053\041\036\097\046\045\037\097\034\046\047\039\040\038\097\040\050\097\040\047\097\053\041\036\097\041\040\050\053\046\051\056"))
            else
                setStatus(false, __z("\008\044\049\046\051\053\097\054\051\040\053\036\097\039\032\040\045\036\037"))
            end
        end
    end
    if button("sn", bx + (bw + 8) * 3, cy, bw, 32, __z("\018\032\055\036\097\047\046\054")) then
        if saveConfig() then setStatus(true, __z("\018\032\055\036\037\097\108\097\049\051\036\050\050\097\000\049\049\045\056")) end
    end

    cy = cy + 50
    label(__z("\045\046\032\037\046\052\053\050"), x + 18, cy, T.faint)
    cy = cy + 18
    local lw = math.floor((w - 36 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + 18 + (n - 1) * (lw + 8)
        local slot = list[n]
        card(sx, cy, lw, 62, 9, T.raised, T.hair)
        text(fit(slot and slot.name or (__z("\004\044\049\053\056\097") .. n), lw - 16, 11, slot and true or false),
            sx + 9, cy + 9, slot and T.text or T.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 22) / 2)
        if button("ls" .. n, sx + 9, cy + 30, half, 24, __z("\018\032\055\036")) then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and (__z("\018\032\055\036\037\097\032\050\097") .. name) or __z("\013\046\032\037\046\052\053\097\050\032\055\036\097\039\032\040\045\036\037"))
        end
        if button("lu" .. n, sx + 13 + half, cy + 30, half, 24, "Use", false, not slot) then
            if S.dirty then
                setStatus(false, __z("\018\032\055\036\097\046\051\097\037\040\050\034\032\051\037\097\056\046\052\051\097\034\041\032\047\038\036\050\097\039\040\051\050\053"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, slot.text)
                loadConfig()
                setStatus(true, __z("\018\054\040\053\034\041\036\037\097\053\046\097\100\050\097\108\097\049\051\036\050\050\097\000\049\049\045\056"), slot.name)
            end
        end
    end

    cy = cy + 78
    label(__z("\041\040\050\053\046\051\056"), x + 18, cy, T.faint)
    cy = cy + 18
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 34 > y + h - 10 or shown >= 4 then break end
        rect(x + 18, cy, w - 36, 30, T.raised, 3, 7)
        text(e.stamp, x + 30, cy + 9, T.dim, 11, 5)
        text((e.changes or 0) .. __z("\097\045\040\047\036\050\097\037\040\039\039\036\051"), x + 180, cy + 9, T.faint, 11, 5)
        if button("hb" .. shown, x + w - 130, cy + 3, 104, 24, __z("\017\052\053\097\035\032\034\042")) then
            if S.dirty then
                setStatus(false, __z("\018\032\055\036\097\046\051\097\037\040\050\034\032\051\037\097\056\046\052\051\097\034\041\032\047\038\036\050\097\039\040\051\050\053"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, __z("\019\036\050\053\046\051\036\037\097\108\097\049\051\036\050\050\097\000\049\049\045\056"))
            end
        end
        cy = cy + 34
        shown = shown + 1
    end
    if #view.list == 0 then
        text(__z("\015\046\053\041\040\047\038\097\056\036\053\097\108\097\040\053\097\039\040\045\045\050\097\032\050\097\056\046\052\097\050\032\055\036"), x + 30, cy + 9, T.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function pageSettings(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\050\056\050\053\036\044"), x + 18, y + 14, T.faint)
    local leftX = x + 18
    local rightEdge = x + w - 18
    local cy = y + 40
    local function row(title, hint)
        text(title, leftX, cy + 6, T.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 200, 10), leftX, cy + 23, T.faint, 10, 5)
    end
    local function advance() cy = cy + 46 end

    row(__z("\018\041\046\054\097\110\097\041\040\037\036\097\042\036\056"), BIND == __z("\053\046\038\038\045\036") and __z("\049\051\036\050\050\097\053\041\036\097\042\036\056\097\047\046\054\109\097\004\050\034\097\034\032\047\034\036\045\050") or __z("\034\045\040\034\042\109\097\053\041\036\047\097\049\051\036\050\050\097\032\097\042\036\056"))
    if button("k1", rightEdge - 172, cy, 172, 30, BIND == __z("\053\046\038\038\045\036") and __z("\017\051\036\050\050\097\032\097\042\036\056\111\111\111") or keyName(Cfg.toggle), BIND == __z("\053\046\038\038\045\036")) then
        BIND, BIND_HELD = __z("\053\046\038\038\045\036"), {}
    end
    advance()

    row(__z("\017\032\047\040\034\097\042\036\056"), __z("\051\052\047\050\097\053\041\036\097\036\047\038\040\047\036\097\046\047\097\032\047\097\036\044\049\053\056\097\034\046\047\039\040\038"))
    if button("k2", rightEdge - 172, cy, Cfg.panic and 90 or 172, 30,
        BIND == __z("\049\032\047\040\034") and __z("\017\051\036\050\050\097\032\097\042\036\056\111\111\111") or (Cfg.panic and keyName(Cfg.panic) or __z("\015\046\053\097\050\036\053")), BIND == __z("\049\032\047\040\034")) then
        BIND, BIND_HELD = __z("\049\032\047\040\034"), {}
    end
    if Cfg.panic and button("k2c", rightEdge - 74, cy, 74, 30, __z("\002\045\036\032\051")) then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row(__z("\000\052\053\046\108\032\049\049\045\056\097\046\047\097\043\046\040\047"), __z("\051\052\047\050\097\046\047\034\036\097\049\036\051\097\050\036\051\055\036\051\097\054\041\036\047\097\053\041\036\097\054\036\032\049\046\047\097\039\046\045\037\036\051\097\040\050\097\051\036\032\037\056"))
    local a = seg("s1", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.autoapply and 2 or 1)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row(__z("\018\032\039\036\097\044\046\037\036"), __z("\050\042\040\047\050\109\097\054\051\032\049\050\109\097\039\040\047\040\050\041\036\051\050\097\032\047\037\097\034\041\032\051\044\050\097\046\047\045\056"))
    local s2 = seg("s2", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.safe and 2 or 1)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row(__z("\018\053\051\040\034\053\097\036\047\038\040\047\036"), __z("\045\046\034\032\045\097\036\047\038\040\047\036\097\039\040\045\036\097\046\047\045\056\109\097\047\036\055\036\051\097\037\046\054\047\045\046\032\037\050"))
    local s3 = seg("s3", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.strictEngine and 2 or 1)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row(__z("\018\042\040\047\097\049\040\034\053\052\051\036\050"), __z("\046\039\039\097\050\032\055\036\050\097\035\032\047\037\054\040\037\053\041\097\032\047\037\097\044\036\044\046\051\056"))
    local s4 = seg("s4", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.images and 2 or 1)
    if s4 then Cfg.images = s4 == 2; saveSettings() end
    advance()

    row(__z("\015\046\053\040\039\040\034\032\053\040\046\047\050"), __z("\053\041\036\097\036\047\038\040\047\036\102\050\097\049\046\049\052\049\050"))
    local s5 = seg("s5", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.notify and 2 or 1)
    if s5 then Cfg.notify = s5 == 2; saveSettings() end
    advance()

    row(__z("\000\034\034\036\047\053"), __z("\035\052\053\053\046\047\050\109\097\041\040\038\041\045\040\038\041\053\050\109\097\053\041\036\097\050\036\045\036\034\053\036\037\097\051\046\054"))
    for i, hex in ipairs(ACCENTS) do
        local sx = rightEdge - 10 - (#ACCENTS - i) * 26 - 8
        rect(sx, cy + 8, 16, 16, hexColor(hex), 5, 8)
        if hex == Cfg.accent then stroke(sx - 2, cy + 6, 20, 20, T.text, 4, 10) end
        if over(sx - 5, cy + 3, 26, 26) then stroke(sx - 4, cy + 4, 24, 24, T.hairHot, 4, 12) end
        if clicked(sx - 5, cy + 3, 26, 26) then
            Cfg.accent = hex
            applyAccent(hex)
            saveSettings()
        end
    end
    advance()

    row(__z("\013\040\050\053\050"), __z("\037\046\054\047\045\046\032\037\097\053\041\036\097\054\036\032\049\046\047\097\032\047\037\097\050\042\040\047\097\045\040\050\053\097\032\038\032\040\047"))
    if button("rl", rightEdge - 172, cy, 172, 30, __z("\019\036\045\046\032\037\097\045\040\050\053\050")) then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row(__z("\002\051\032\050\041\097\053\051\032\040\045"), crashed and (__z("\045\032\050\053\097\051\052\047\097\050\053\046\049\049\036\037\097\032\053\097") .. crashed) or __z("\053\041\036\097\045\032\050\053\097\051\052\047\097\039\040\047\040\050\041\036\037"))
    if button("ct", rightEdge - 172, cy, 172, 30, __z("\002\045\036\032\051\097\053\051\032\040\045")) then
        pcall(writefile, CRUMB, "")
        setStatus(true, __z("\002\051\032\050\041\097\053\051\032\040\045\097\034\045\036\032\051\036\037"))
    end
    advance()

    row(__z("\002\045\046\050\036"), __z("\052\047\045\046\032\037\050\097\053\041\036\097\050\034\051\040\049\053\097\034\046\044\049\045\036\053\036\045\056"))
    if button("un", rightEdge - 172, cy, 172, 30, __z("\020\047\045\046\032\037")) then S.closeRequested = true end
end





local PAGES = {
    Skins = {pageSkins, __z("\018\042\040\047\050"), __z("\017\040\034\042\097\032\097\045\046\046\042\097\039\046\051\097\036\032\034\041\097\054\036\032\049\046\047")},
    Cosmetics = {pageCosmetics, __z("\002\046\050\044\036\053\040\034\050"), __z("\022\051\032\049\050\109\097\039\040\047\040\050\041\036\051\050\097\032\047\037\097\034\041\032\051\044\050")},
    Extras = {pageExtras, __z("\004\057\053\051\032\050"), __z("\018\042\056\109\097\045\040\038\041\053\040\047\038\109\097\050\046\052\047\037\050\097\032\047\037\097\036\039\039\036\034\053\050")},
    Library = {pageLibrary, __z("\013\040\035\051\032\051\056"), __z("\003\032\034\042\052\049\050\109\097\045\046\032\037\046\052\053\050\097\032\047\037\097\050\041\032\051\036\097\034\046\037\036\050")},
    Settings = {pageSettings, __z("\018\036\053\053\040\047\038\050"), __z("\010\036\056\050\109\097\036\047\038\040\047\036\097\032\047\037\097\040\047\053\036\051\039\032\034\036")},
}
local NAV = {
    {label = __z("\002\046\045\045\036\034\053\040\046\047"), items = {__z("\018\042\040\047\050"), __z("\002\046\050\044\036\053\040\034\050")}},
    {label = __z("\021\052\047\040\047\038"),     items = {__z("\004\057\053\051\032\050")}},
    {label = __z("\012\032\047\032\038\036"),     items = {__z("\013\040\035\051\032\051\056"), __z("\018\036\053\053\040\047\038\050")}},
}

local WIN = {x = 0, y = 0, w = WIN_W, h = WIN_H}

local function viewport()
    local ok, v = pcall(function() return workspace.CurrentCamera.ViewportSize end)
    if ok and v and v.X and v.Y then return v end
    return Vector2.new(1280, 720)
end

do
    local v = viewport()
    WIN.x = math.floor(math.max(10, (v.X - WIN_W) / 2))
    WIN.y = math.floor(math.max(20, (v.Y - WIN_H) / 2))
end

local OPEN, SHOWN = true, 0
local PAGE_ERR = nil

local function captureBind()
    for vk in pairs(KEY_NAMES) do
        local ok, down = pcall(iskeypressed, vk)
        down = ok and down == true
        if down and not BIND_HELD[vk] then
            local which = BIND
            BIND = nil
            if vk ~= 0x1B then
                if which == __z("\049\032\047\040\034") then Cfg.panic = vk else Cfg.toggle = vk end
                saveSettings()
                setStatus(true, __z("\100\050\097\035\046\052\047\037\097\053\046\097\100\050"),
                    which == __z("\049\032\047\040\034") and __z("\017\032\047\040\034\097\042\036\056") or __z("\018\041\046\054\110\041\040\037\036\097\042\036\056"), keyName(vk))
            end
            keys[vk] = true
            return
        end
        if not down then BIND_HELD[vk] = nil end
    end
end

local function drawClose(x, y)
    local w, h = 28, 24
    local hv = hover(__z("\034\045\046\050\036"), over(x, y, w, h), 22)
    rect(x, y, w, h, mix(T.raised, T.bad, hv * 0.9), 3, 6)
    local c = mix(T.dim, Color3.fromRGB(255, 255, 255), hv)
    line(x + 10, y + 7, x + 18, y + 17, c, 7, 2)
    line(x + 18, y + 7, x + 10, y + 17, c, 7, 2)
    if clicked(x, y, w, h) then S.closeRequested = true end
end

local function drawShell()
    local v = viewport()
    WIN.w = math.floor(math.max(760, math.min(WIN.w, v.X - 24)))
    WIN.h = math.floor(math.max(500, math.min(WIN.h, v.Y - 48)))
    local x, y, w, h = WIN.x, WIN.y, WIN.w, WIN.h

    if M.press and over(x + w - 22, y + h - 22, 22, 22) then
        WIN.resize = {M.x - w, M.y - h}
    end
    if WIN.resize then
        if M.down then
            WIN.w = math.floor(math.max(760, math.min(v.X - 24, M.x - WIN.resize[1])))
            WIN.h = math.floor(math.max(500, math.min(v.Y - 48, M.y - WIN.resize[2])))
            M.dragged = true
        else
            WIN.resize = nil
        end
    end

    if M.press and not WIN.resize and over(x, y, w - 80, TITLE_H) then
        WIN.drag = {M.x - x, M.y - y}
    end
    if not M.down then WIN.drag = nil end
    if WIN.drag then
        WIN.x = math.floor(math.max(0, math.min(v.X - 90, M.x - WIN.drag[1])))
        WIN.y = math.floor(math.max(0, math.min(v.Y - 54, M.y - WIN.drag[2])))
        x, y = WIN.x, WIN.y
        M.dragged = true
    end

    
    rect(x - 10, y - 6, w + 20, h + 22, T.base, 0, 20, 0.55)
    rect(x - 5, y - 3, w + 10, h + 12, T.base, 0, 18, 0.7)
    rect(x, y, w, h, T.base, 1, 14)
    stroke(x, y, w, h, T.hair, 2, 14)

    
    local accentDot = T.accent
    rect(x + 18, y + 19, 8, 8, accentDot, 6, 4)
    text(__z("\000\018\002\004\015\005\000\015\021"), x + 32, y + 15, T.text, 14, 6, true)
    text("v" .. VERSION, x + 32 + measure(__z("\000\018\002\004\015\005\000\015\021"), 14, true) + 10, y + 18, T.faint, 10, 6)
    drawClose(x + w - 42, y + 14)
    line(x, y + TITLE_H, x + w, y + TITLE_H, T.hair, 3, 1, 1)

    
    local railY = y + TITLE_H + 1
    local railH = h - TITLE_H - 1
    rect(x + 1, railY, RAIL_W, railH - 1, T.rail, 2, 0)
    line(x + RAIL_W, railY, x + RAIL_W, y + h - 1, T.hair, 3, 1)

    local ny = railY + 16
    for _, group in ipairs(NAV) do
        label(group.label, x + 18, ny, T.faint)
        ny = ny + 18
        for _, key in ipairs(group.items) do
            local page = PAGES[key]
            local title = page and page[2] or key
            local sel = S.tab == key
            local hv = hover(__z("\047\032\055\123") .. key, over(x + 8, ny, RAIL_W - 16, 32) and not sel)
            rect(x + 8, ny, RAIL_W - 16, 32,
                sel and T.raised or mix(T.rail, T.raised, hv * 0.8), 3, 7)
            if sel then
                rect(x + 8, ny + 8, 2, 16, T.accent, 5, 1)
                text(title, x + 20, ny + 9, T.text, 12, 6, true)
            else
                text(title, x + 20, ny + 9, mix(T.dim, T.text, hv * 0.6), 12, 6)
            end
            if clicked(x + 8, ny, RAIL_W - 16, 32) then
                S.tab, focus, PAGE_ERR = key, nil, nil
            end
            ny = ny + 36
        end
        ny = ny + 12
    end

    text(keyName(Cfg.toggle), x + 18, y + h - 26, T.faint, 10, 5)

    
    local cx = x + RAIL_W + 1
    local cw = w - RAIL_W - 1
    local page = PAGES[S.tab] or PAGES.Skins
    text(page[2], cx + 22, y + TITLE_H + 16, T.text, 19, 6, true)
    text(page[3], cx + 22, y + TITLE_H + 42, T.dim, 11, 5)

    local bodyY = y + TITLE_H + HEAD_H
    local bodyH = h - TITLE_H - HEAD_H - FOOT_H
    local okP, err = pcall(page[1], cx + 22, bodyY, cw - 44, bodyH)
    if not okP then
        PAGE_ERR = tostring(err)
        text(__z("\017\032\038\036\097\036\051\051\046\051\123\097") .. PAGE_ERR, cx + 26, bodyY + 8, T.bad, 11, 9)
    end

    
    local fy = y + h - FOOT_H
    line(cx, fy, x + w, fy, T.hair, 3, 1)
    rect(cx + 1, fy + 1, cw - 1, FOOT_H - 2, T.rail, 2, 0)

    local applyW, saveW = 118, 88
    local applyX = x + w - 22 - applyW
    local saveX = applyX - 8 - saveW

    local dot = Busy.on and T.warn or (S.ok and T.good or T.bad)
    rect(cx + 22, fy + 24, 7, 7, dot, 6, 4)
    local room = saveX - (cx + 22) - 26
    text(fit(S.status, room, 11), cx + 36, fy + 22, Busy.on and T.dim or (S.ok and T.dim or T.bad), 11, 5)

    if button(__z("\050\032\055\036"), saveX, fy + 14, saveW, 30, __z("\018\032\055\036"), false, not S.dirty) then
        if saveConfig() then setStatus(true, __z("\018\032\055\036\037\097\108\097\049\051\036\050\050\097\000\049\049\045\056")) end
    end
    if button(__z("\032\049\049\045\056"), applyX, fy + 14, applyW, 30, Busy.on and __z("\022\046\051\042\040\047\038") or __z("\000\049\049\045\056"), true, Busy.on) then
        task.spawn(function() applyConfig(false) end)
    end

    for i = 0, 2 do
        line(x + w - 6 - i * 5, y + h - 4, x + w - 4, y + h - 6 - i * 5, T.faint, 6, 1, 0.7)
    end
end





local ALIVE = true

local function releaseGrab()
    if WIN.grab then
        WIN.grab = false
        if type(setrobloxinput) == __z("\039\052\047\034\053\040\046\047") then pcall(setrobloxinput, true) end
    end
end

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    releaseGrab()
    if type(setrobloxinput) == __z("\039\052\047\034\053\040\046\047") then pcall(setrobloxinput, true) end
    if _G.__ASCENDANT_TOKEN == TOKEN then _G.__ASCENDANT_TOKEN = nil end
    print(__z("\026\000\018\002\004\015\005\000\015\021\028\097\052\047\045\046\032\037\036\037"))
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
        releaseGrab()
        M.wheel = 0
        return
    end

    if M.press and focus then focus = nil end
    if focus then typeInto(focus) end

    beginFrame()
    drawShell()
    endFrame()
    imgFlush()

    M.wheel = 0

    local grab = over(WIN.x, WIN.y, WIN.w, WIN.h) or focus ~= nil
    if grab ~= WIN.grab then
        WIN.grab = grab
        if type(setrobloxinput) == __z("\039\052\047\034\053\040\046\047") then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= __z("\050\053\051\040\047\038") or cur:find("%S") == nil then return false end
    if Cfg.strictEngine and not localEngine() then return false end
    return true
end

local function autoLoop()
    local candidate, since
    while ALIVE and _G.__ASCENDANT_TOKEN == TOKEN do
        if Cfg.autoapply and not Busy.on and not S.closeRequested and not upstreamBusy() then
            local ctx = applyContext()
            local key = ctx and ctx.key
            if key ~= candidate then candidate, since = key, tick() end
            if key and tick() - (since or tick()) > 2 and _G.__AscendantAuto ~= key then
                if autoReady() then
                    _G.__AscendantAuto = key
                    local crashed = crashedStep()
                    if crashed and not Cfg.safe then
                        Cfg.safe = true
                        saveSettings()
                        setStatus(false, "Last run stopped at \"%s\" - this one is skins only", crashed:sub(1, 48))
                    end
                    task.spawn(function()
                        if ALIVE then
                            if not applyConfig(false) then _G.__AscendantAuto = nil end
                        end
                    end)
                end
            end
        end
        task.wait(2)
    end
end

task.spawn(function()
    while ALIVE and _G.__ASCENDANT_TOKEN == TOKEN do
        local id = gameId()
        if id and id ~= RIVALS_ID then
            print(__z("\026\000\018\002\004\015\005\000\015\021\028\097\015\046\053\097\019\008\023\000\013\018\097\108\097\054\040\047\037\046\054\097\050\053\032\056\050\097\046\039\039"))
            break
        end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, __z("\020\008\123\097\100\050"), msg:sub(1, 130))
                print(__z("\026\000\018\002\004\015\005\000\015\021\028\097\020\008\123\097") .. msg)
            end
        end
        if not ALIVE then break end
        task.wait()
    end
    if ALIVE then stop() end
end)





pcall(loadSettings)
pcall(loadConfig)
applyAccent(Cfg.accent)

_G.__ASCENDANT = {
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

setStatus(true, __z("\019\036\032\037\056\097\108\097\100\037\097\034\046\047\039\040\038\097\045\040\047\036\050"), #S.lines)
loadCatalog()
autoLoop()

print(__z("\026\000\018\002\004\015\005\000\015\021\097") .. VERSION .. __z("\028\097\051\036\032\037\056\097\108\097") .. keyName(Cfg.toggle) .. __z("\097\053\046\038\038\045\036\050\097\053\041\036\097\054\040\047\037\046\054"))
