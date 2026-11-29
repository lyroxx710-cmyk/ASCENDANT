-- built 2026-11-28 22:26 | key 130
__Q=130
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end











local VERSION   = __z("\239\231\240\229\231\230\175\177")
local FILE      = __z("\240\235\244\227\238\241\221\225\237\236\228\235\229\172\238\247\227")
local BACKUP    = __z("\240\235\244\227\238\241\221\225\237\236\228\235\229\172\224\227\225\233\247\242\172\238\247\227")
local SETTINGS  = __z("\240\235\244\227\238\241\221\239\231\240\229\231\230\221\241\231\246\246\235\236\229\241\172\246\250\246")
local HISTORY   = __z("\240\235\244\227\238\241\221\239\231\240\229\231\230\221\234\235\241\246\237\240\251\172\246\250\246")
local CRUMB     = __z("\240\235\244\227\238\241\221\239\231\240\229\231\230\221\225\240\227\241\234\172\246\250\246")
local PINFILE   = __z("\240\235\244\227\238\241\221\239\231\240\229\231\230\221\231\236\229\235\236\231\221\242\235\236\172\246\250\246")
local LOADOUT   = __z("\240\235\244\227\238\241\221\239\231\240\229\231\230\221\238\237\227\230\237\247\246\221")
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = __z("\175\175\194\194\162")
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    __z("\208\235\244\227\238\241\209\233\235\236\209\245\227\242\242\231\240\172\238\247\227"),
    __z("\245\237\240\233\241\242\227\225\231\173\208\235\244\227\238\241\209\233\235\236\209\245\227\242\242\231\240\172\238\247\227"),
    __z("\241\225\240\235\242\246\241\173\208\235\244\227\238\241\209\233\235\236\209\245\227\242\242\231\240\172\238\247\227"),
}
local ENGINE_URL = __z("\234\246\246\242\241\184\173\173\240\227\245\172\229\235\246\234\247\224\247\241\231\240\225\237\236\246\231\236\246\172\225\237\239\173\207\227\240\246\235\236\235\233\227\245\241\173\208\235\244\227\238\241\209\233\235\236\193\234\227\236\229\231\240\196\215\206\206\207\195\214\193\202\195\173\240\231\228\241\173\234\231\227\230\241\173\239\227\235\236\173\239\227\235\236\172\238\247\227")
local SITE       = __z("\234\246\246\242\241\184\173\173\239\227\240\246\235\236\235\233\227\245\241\172\229\235\246\234\247\224\172\235\237\173\240\235\244\227\238\241\175\241\233\235\236\241\173")

local ACCENTS = {__z("\183\180\186\225\228\228"),__z("\186\224\183\225\228\180"),__z("\231\225\182\186\187\187"),__z("\231\228\182\182\182\182"),__z("\228\187\181\177\179\180"),__z("\231\227\224\177\178\186"),__z("\176\176\225\183\183\231"),__z("\179\182\224\186\227\180"),__z("\178\180\224\180\230\182"),__z("\231\183\231\181\231\224")}

local PAD   = 12
local TITLE = 57
local TILE_W, TILE_H = 104, 60

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\195\241\241\227\247\238\246\162\208\235\228\238\231"),"Bow",__z("\192\247\240\241\246\162\208\235\228\238\231"),__z("\193\240\237\241\241\224\237\245"),__z("\198\235\241\246\237\240\246\235\237\236"),__z("\199\236\231\240\229\251\162\208\235\228\238\231"),__z("\196\238\227\239\231\246\234\240\237\245\231\240"),
        __z("\197\240\231\236\227\230\231\162\206\227\247\236\225\234\231\240"),__z("\197\247\236\224\238\227\230\231"),__z("\207\235\236\235\229\247\236"),__z("\210\227\235\236\246\224\227\238\238\162\197\247\236"),__z("\210\231\240\239\227\228\240\237\241\246"),"RPG",__z("\209\234\237\246\229\247\236"),__z("\209\236\235\242\231\240"),__z("\213\235\238\230\225\227\246")},
    Secondary = {__z("\198\227\229\229\231\240\241"),__z("\199\236\231\240\229\251\162\210\235\241\246\237\238\241"),__z("\199\250\237\229\247\236"),__z("\196\238\227\240\231\162\197\247\236"),__z("\202\227\236\230\229\247\236"),__z("\208\231\244\237\238\244\231\240"),__z("\209\234\237\240\246\251"),__z("\209\238\235\236\229\241\234\237\246"),
        __z("\209\242\240\227\251"),"Uzi",__z("\213\227\240\242\231\240")},
    Melee = {__z("\192\227\246\246\238\231\162\195\250\231"),__z("\193\234\227\235\236\241\227\245"),__z("\196\235\241\246\241"),__z("\201\227\246\227\236\227"),__z("\201\236\235\228\231"),__z("\207\227\247\238"),__z("\208\235\237\246\162\209\234\235\231\238\230"),__z("\209\225\251\246\234\231"),__z("\209\242\231\227\240"),__z("\214\240\237\245\231\238")},
    Utility = {__z("\196\238\227\241\234\224\227\236\229"),__z("\196\240\231\231\248\231\162\208\227\251"),__z("\197\240\227\242\242\238\231\240"),__z("\197\240\231\236\227\230\231"),__z("\200\247\239\242\162\210\227\230"),__z("\207\231\230\233\235\246"),__z("\207\237\238\237\246\237\244"),__z("\209\227\246\225\234\231\238"),
        __z("\209\239\237\233\231\162\197\240\231\236\227\230\231"),__z("\209\247\224\241\242\227\225\231\162\214\240\235\242\239\235\236\231"),__z("\213\227\240\162\202\237\240\236"),__z("\213\227\240\242\241\246\237\236\231")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER  = {__z("\210\240\235\239\227\240\251"),__z("\209\231\225\237\236\230\227\240\251"),__z("\207\231\238\231\231"),__z("\215\246\235\238\235\246\251"),__z("\205\246\234\231\240")}
local SLOT_LABELS = {All = "All", Primary = __z("\210\240\235\239"), Secondary = __z("\209\231\225\237"), Melee = __z("\207\231\238\231\231"), Utility = __z("\215\246\235\238"), Other = __z("\205\246\234\231\240")}

local KEY_NAMES = {
    [0x08]=__z("\192\227\225\233\241\242\227\225\231"),[0x09]="Tab",[0x0D]=__z("\199\236\246\231\240"),[0x14]=__z("\193\227\242\241\206\237\225\233"),[0x20]=__z("\209\242\227\225\231"),
    [0x21]=__z("\210\227\229\231\215\242"),[0x22]=__z("\210\227\229\231\198\237\245\236"),[0x23]="End",[0x24]=__z("\202\237\239\231"),[0x25]=__z("\206\231\228\246"),[0x26]="Up",
    [0x27]=__z("\208\235\229\234\246"),[0x28]=__z("\198\237\245\236"),[0x2D]=__z("\203\236\241\231\240\246"),[0x2E]=__z("\198\231\238\231\246\231"),[0xA0]=__z("\206\209\234\235\228\246"),
    [0xA1]=__z("\208\209\234\235\228\246"),[0xA2]=__z("\206\193\246\240\238"),[0xA3]=__z("\208\193\246\240\238"),[0xA4]=__z("\206\195\238\246"),[0xA5]=__z("\208\195\238\246"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\201\231\251\162") .. tostring(vk)) end

assert(Drawing and type(Drawing.new) == __z("\228\247\236\225\246\235\237\236"), __z("\198\240\227\245\235\236\229\162\238\235\224\240\227\240\251\162\240\231\243\247\235\240\231\230"))
assert(type(readfile) == __z("\228\247\236\225\246\235\237\236") and type(writefile) == __z("\228\247\236\225\246\235\237\236")
   and type(isfile) == __z("\228\247\236\225\246\235\237\236"), __z("\228\235\238\231\162\228\247\236\225\246\235\237\236\241\162\240\231\243\247\235\240\231\230"))

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__RIVALS_MERGED) == __z("\246\227\224\238\231") and type(_G.__RIVALS_MERGED.stop) == __z("\228\247\236\225\246\235\237\236") then
    pcall(_G.__RIVALS_MERGED.stop)
end
local TOKEN = {}
_G.__RIVALS_MERGED_TOKEN = TOKEN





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

local function trim(s) return (tostring(s or ""):match(__z("\220\167\241\168\170\172\175\171\167\241\168\166"))) end

local function heading(l)
    local h = l:match(__z("\220\167\241\168\167\217\167\241\168\170\172\175\171\167\241\168\167\223\167\241\168\166"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end

local function kv(l)
    if l:match(__z("\220\167\241\168\167\175\167\175")) then return nil end
    local k, v = l:match(__z("\220\167\241\168\170\217\220\191\223\175\171\167\241\168\191\167\241\168\170\172\175\171\167\241\168\166"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end

local function swapline(l)
    local w, o, t = l:match(__z("\220\167\241\168\170\217\220\254\223\175\171\167\241\168\254\167\241\168\170\217\220\188\223\175\171\167\241\168\188\167\241\168\170\172\175\171\167\241\168\166"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\209\246\227\240\246\235\236\229\172\172\172"), ok = true,
    tab = __z("\209\233\235\236\241"), mode = __z("\209\245\235\246\225\234"),
    weapon = nil, slotTab = "All",
    swapOwned = {},
    cosKind = __z("\245\240\227\242\241"), cosOwned = {},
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
    local sec = __z("\241\233\235\236\241")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\241\233\235\236\241") and swapline(l) then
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
    if type(raw) ~= __z("\241\246\240\235\236\229") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\241\233\235\236\241"), false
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
        if section == __z("\241\233\235\236\241") then
            at = 1
        else
            cur = __z("\241\233\235\236\241")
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
    local out, sec, last = {}, __z("\241\233\235\236\241"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\241\233\235\236\241") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\241\233\235\236\241") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\241\233\235\236\241"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\162\175\188\162") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\241\233\235\236\241") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\230\231\228\227\247\238\246") and low ~= __z("\241\246\227\236\230\227\240\230") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\228\235\236\235\241\234\231\240\241") or sec == __z("\225\234\227\240\239\241") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\225\234\227\240\239\241")) and (v:match(__z("\220\170\209\231\227\241\237\236\162\167\230\169\171\167\241")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\209\227\239\231\162\238\237\237\233\162\237\236\162\246\245\237\162\238\235\236\231\241\174\162\246\234\231\162\231\236\229\235\236\231\162\241\233\235\242\241\162\246\234\231\239\184\162") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\167\241\162\235\241\162\227\238\240\231\227\230\251\162\247\241\231\230\162\224\251\162\227\236\237\246\234\231\240\162\238\235\236\231"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\208\231\238\237\227\230\162\246\234\231\162\225\237\236\228\235\229\162\224\231\228\237\240\231\162\241\227\244\235\236\229"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\214\234\231\162\225\237\236\228\235\229\162\225\234\227\236\229\231\230\162\237\247\246\241\235\230\231\162\246\234\235\241\162\245\235\236\230\237\245\162\175\162\208\231\238\237\227\230\162\228\235\240\241\246"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\241\246\240\235\236\229") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\192\227\225\233\247\242\162\228\227\235\238\231\230\162\175\162\236\237\246\234\235\236\229\162\245\240\235\246\246\231\236"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\241\246\240\235\236\229") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\213\240\235\246\231\162\230\235\230\162\236\237\246\162\244\231\240\235\228\251\162\175\162\240\237\238\238\231\230\162\224\227\225\233"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\241\246\240\235\236\229") then return out end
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
    if type(body) ~= __z("\241\246\240\235\236\229") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\167\219\175\167\239\175\167\230\162\167\202\184\167\207"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\231\227\240\238\235\231\240"), text = body})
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

function H.loadoutPath(n) return LOADOUT .. tostring(n) .. __z("\172\238\247\227") end

function H.loadout(n)
    local ok, body = pcall(readfile, H.loadoutPath(n))
    if not ok or type(body) ~= __z("\241\246\240\235\236\229") or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {name = (name and name ~= "" and name) or (__z("\206\237\227\230\237\247\246\162") .. n),
            text = body:gsub("^%-%- loadout: [^\n]*\n", "")}
end

function H.saveLoadout(n, name, body)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = __z("\206\237\227\230\237\247\246\162") .. n end
    local ok = pcall(writefile, H.loadoutPath(n), __z("\175\175\162\238\237\227\230\237\247\246\184\162") .. name .. "\n" .. body)
    if not ok or not H.loadout(n) then
        setStatus(false, __z("\193\237\247\238\230\162\236\237\246\162\241\227\244\231\162\238\237\227\230\237\247\246\162\167\230"), n)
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
    if type(base64encode) ~= __z("\228\247\236\225\246\235\237\236") then return nil end
    local out = {}
    for l in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok, enc = pcall(base64encode, table.concat(out, "\n"))
    if not ok or type(enc) ~= __z("\241\246\240\235\236\229") then return nil end
    return __z("\208\209\193\179\184") .. enc
end

function H.decode(t)
    t = trim(t or "")
    local code = t:match(__z("\220\208\209\193\179\184\170\217\167\245\167\169\173\191\223\169\171\166"))
    if code then
        if type(base64decode) ~= __z("\228\247\236\225\246\235\237\236") then return nil end
        local ok, out = pcall(base64decode, code)
        return (ok and type(out) == __z("\241\246\240\235\236\229") and out ~= "") and out or nil
    end
    return t ~= "" and t or nil
end





local Cfg = {
    toggle = 0xA1, accent = __z("\183\180\186\225\228\228"), autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true,
}

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= __z("\241\246\240\235\236\229") then return false end
    local function num(k, lo, hi)
        local v = tonumber(body:match(k .. __z("\167\241\168\191\167\241\168\170\167\175\189\167\230\169\171")))
        if v and v >= lo and v <= hi then return v end
    end
    local tk = num(__z("\246\237\229\229\238\231"), 0, 255)
    if tk and KEY_NAMES[tk] then Cfg.toggle = tk end
    local pk = num(__z("\242\227\236\235\225"), 0, 255)
    Cfg.panic = (pk and pk ~= 0 and KEY_NAMES[pk]) and pk or nil
    local mo = num(__z("\239\237\247\241\231\237\228\228\241\231\246"), -200, 200)
    if mo then Cfg.mouseOffset = mo end
    local ac = body:match(__z("\227\225\225\231\236\246\167\241\168\191\167\241\168\170\167\250\167\250\167\250\167\250\167\250\167\250\171"))
    if ac then
        for _, a in ipairs(ACCENTS) do if a == ac then Cfg.accent = ac break end end
    end
    Cfg.autoapply    = body:match(__z("\227\247\246\237\227\242\242\238\251\167\241\168\191\167\241\168\179")) == "1"
    Cfg.safe         = body:match(__z("\241\227\228\231\167\241\168\191\167\241\168\179")) == "1"
    Cfg.strictEngine = body:match(__z("\241\246\240\235\225\246\231\236\229\235\236\231\167\241\168\191\167\241\168\179")) == "1"
    Cfg.notify       = body:match(__z("\236\237\246\235\228\251\167\241\168\191\167\241\168\178")) ~= "0"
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
        if ok and type(body) == __z("\241\246\240\235\236\229") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\167\239\175\167\230\162\167\202\184\167\207\184\167\209"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        local from = math.max(1, #t - 299)
        writefile(CRUMB, table.concat(t, "\n", from) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\241\246\240\235\236\229") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\240\247\236\184\162\170\172\168\171\166"))
        if step == __z("\241\246\227\240\246") then
            started, last = true, nil
        elseif step == __z("\230\237\236\231") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\241\246\227\240\246\235\236\229")) or nil
end





local b32 = rawget(_G, __z("\224\235\246\177\176"))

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

local function hex8(n) return n and string.format(__z("\167\178\186\250"), n) or __z("\189\189\189\189\189\189\189\189") end

local function fetch(url)
    if type(httpget) == __z("\228\247\236\225\246\235\237\236") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\241\246\240\235\236\229") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\241\246\240\235\236\229") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\241\246\240\235\236\229") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\238\237\225\227\238\162") .. path end
    if Cfg.strictEngine then
        return nil, __z("\236\237\162\238\237\225\227\238\162\231\236\229\235\236\231\162\228\235\238\231\162\170\241\246\240\235\225\246\162\231\236\229\235\236\231\162\235\241\162\237\236\171")
    end
    body = fetch(ENGINE_URL)
    if not body or #body <= 1000 then
        return nil, __z("\231\236\229\235\236\231\162\230\237\245\236\238\237\227\230\162\228\227\235\238\231\230")
    end
    local got = crc32(body)
    if not got then return body, __z("\240\231\239\237\246\231\174\162\247\236\242\235\236\236\231\230\162\170\224\235\246\177\176\162\247\236\227\244\227\235\238\227\224\238\231\171") end
    got = hex8(got)
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == __z("\241\246\240\235\236\229") and trim(pin):match(__z("\220\170\167\250\167\250\167\250\167\250\167\250\167\250\167\250\167\250\171")) or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, __z("\240\231\239\237\246\231\174\162\242\235\236\236\231\230\162") .. got
    end
    if pin ~= got then
        return nil, __z("\231\236\229\235\236\231\162\193\208\193\162\225\234\227\236\229\231\230\184\162\242\235\236\236\231\230\162") .. pin .. __z("\174\162\229\237\246\162") .. got
    end
    return body, __z("\240\231\239\237\246\231\174\162\242\235\236\162") .. got
end

local function weaponsFolder()
    local lp = game:GetService(__z("\210\238\227\251\231\240\241")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\210\238\227\251\231\240\209\225\240\235\242\246\241"))
    local a = ps and ps:FindFirstChild(__z("\195\241\241\231\246\241"))
    local vm = a and a:FindFirstChild(__z("\212\235\231\245\207\237\230\231\238\241"))
    return vm and vm:FindFirstChild(__z("\213\231\227\242\237\236\241"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\241\246\240\235\236\229") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\236\247\239\224\231\240") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\235\230\238\231")}

local function applyConfig(panic)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\200\237\235\236\162\227\162\239\227\246\225\234\162\227\236\230\162\238\231\246\162\246\234\231\162\245\231\227\242\237\236\162\239\237\230\231\238\241\162\238\237\227\230"))
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\214\234\231\162\231\236\229\235\236\231\162\235\241\162\227\238\240\231\227\230\251\162\240\247\236\236\235\236\229"))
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
    _G.__RSC_NOTIFY_STYLE = __z("\224\237\246\234")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\175\175\162\242\227\236\235\225") or nil
    _G.__RSC_PROGRESS = {0, __z("\209\246\227\240\246\235\236\229")}

    Busy.on, Busy.stage = true, __z("\242\240\231\242\227\240\235\236\229")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\228\247\236\225\246\235\237\236") then
            Busy.stage = __z("\230\231\238\246\227\162\227\242\242\238\251")
            crumb(__z("\240\247\236\184\162\230\231\238\246\227\162\227\242\242\238\251"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\195\242\242\238\235\231\230\162\225\234\227\236\229\231\241"))
        end

        crumb(__z("\240\247\236\184\162\241\246\227\240\246"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\238\237\227\230\235\236\229\162\231\236\229\235\236\231")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\228\247\236\225\246\235\237\236") then
            error(__z("\193\237\247\238\230\162\236\237\246\162\225\237\239\242\235\238\231\162\246\234\231\162\231\236\229\235\236\231\184\162") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\231\236\229\235\236\231\162\240\247\236\236\235\236\229")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\209\231\240\244\231\240\162\225\234\227\236\229\231\230\162\245\234\235\238\231\162\227\242\242\238\251\235\236\229\162\175\162\240\247\236\162\235\246\162\227\229\227\235\236"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\246\227\224\238\231") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\246\227\224\238\231") and #probs or 0
                Busy.stage = __z("\230\237\236\231")
                crumb(__z("\240\247\236\184\162\230\237\236\231"))
                return string.format(__z("\195\242\242\238\235\231\230\162\170\167\241\171\167\241"), label, n > 0 and (", " .. n .. __z("\162\245\227\240\236\235\236\229\170\241\171")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\214\234\231\162\231\236\229\235\236\231\162\230\235\230\162\236\237\246\162\228\235\236\235\241\234\162\245\235\246\234\235\236\162\179\183\178\241"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\241\246\240\235\236\229") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\247\236\233\236\237\245\236")
        crumb(__z("\240\247\236\184\162\228\227\235\238\231\230\162\227\246\162") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\167\241\162\228\227\235\238\231\230\162\175\162\167\241"), stage, tostring(note):sub(1, 140))
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\202\246\246\242\209\231\240\244\235\225\231")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog()
    task.spawn(function()
        local body = fetch(SITE .. __z("\241\233\235\236\221\235\225\237\236\221\239\227\242\172\232\241\237\236"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\246\227\224\238\231") then
            setStatus(false, __z("\214\234\231\162\241\233\235\236\162\238\235\241\246\162\230\235\230\162\236\237\246\162\230\237\245\236\238\237\227\230"))
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\215\236\237\224\246\227\235\236\227\224\238\231") and type(list) == __z("\246\227\224\238\231") then
                local names = {}
                info[weapon] = {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\241\246\240\235\236\229") and skin ~= __z("\209\246\227\236\230\227\240\230") and skin ~= __z("\198\231\228\227\247\238\246") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\246\227\224\238\231") then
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
        setStatus(true, __z("\167\230\162\245\231\227\242\237\236\241\174\162\167\230\162\241\233\235\236\241\162\238\237\227\230\231\230"), #weapons, n)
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
applyAccent(__z("\183\180\186\225\228\228"))

local POOL, CACHE, USED = {sq = {}, tx = {}}, {sq = {}, tx = {}}, {sq = 0, tx = 0}
local KINDS = {sq = __z("\209\243\247\227\240\231"), tx = __z("\214\231\250\246")}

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
    place(o, c, __z("\210\237\241\235\246\235\237\236"), x, y)
    place(o, c, __z("\209\235\248\231"), w, h)
    put(o, c, __z("\193\237\238\237\240"), color or COL.card)
    put(o, c, __z("\196\235\238\238\231\230"), true)
    put(o, c, __z("\193\237\240\236\231\240"), radius or 0)
    put(o, c, __z("\216\203\236\230\231\250"), z or 1)
    put(o, c, __z("\212\235\241\235\224\238\231"), true)
end

local function text(s, x, y, color, size, z, bold, center)
    s = tostring(s or "")
    if s == "" then return end
    size = size or 12
    local o, c = take("tx")
    put(o, c, __z("\214\231\250\246"), s)
    put(o, c, __z("\209\235\248\231"), size)
    put(o, c, __z("\196\237\236\246"), bold and FONT_B or FONT)
    put(o, c, __z("\193\237\238\237\240"), color or COL.text)
    put(o, c, __z("\216\203\236\230\231\250"), z or 5)
    put(o, c, __z("\193\231\236\246\231\240"), center and true or false)
    place(o, c, __z("\210\237\241\235\246\235\237\236"), math.floor(x), math.floor(y))
    put(o, c, __z("\212\235\241\235\224\238\231"), true)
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
            local ok, obj = pcall(Drawing.new, __z("\214\231\250\246"))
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
                if okB and type(w) == __z("\236\247\239\224\231\240") and w > 0 then return w end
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
        M.conn = game:GetService(__z("\215\241\231\240\203\236\242\247\246\209\231\240\244\235\225\231")).InputChanged:Connect(function(input)
            if tostring(input.UserInputType):match(__z("\207\237\247\241\231\213\234\231\231\238\166")) then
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
        pcall(function() mouse = game:GetService(__z("\210\238\227\251\231\240\241")).LocalPlayer:GetMouse() end)
    end
    local ok = pcall(function()
        M.x = mouse.X
        M.y = mouse.Y + Cfg.mouseOffset
    end)
    if not ok then M.x, M.y = -1, -1 end
    local active = true
    if type(isrbxactive) == __z("\228\247\236\225\246\235\237\236") then
        local okA, v = pcall(isrbxactive)
        active = okA and v ~= false
    end
    local down = false
    if active and type(ismouse1pressed) == __z("\228\247\236\225\246\235\237\236") then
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
for i = 0, 9  do TYPED[0x30 + i] = {tostring(i), (__z("\171\163\194\161\166\167\220\164\168\170")):sub(i + 1, i + 1)} end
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
        guarded(function() setMapping(__z("\241\233\235\236\241"), weapon, nil) end, weapon)
    else
        guarded(function() setMapping(__z("\241\233\235\236\241"), weapon, skin) end, skin)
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





local TABS = {__z("\209\233\235\236\241"), __z("\193\237\241\239\231\246\235\225\241"), __z("\199\250\246\240\227\241"), __z("\206\235\224\240\227\240\251"), __z("\209\231\246\246\235\236\229\241")}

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
    if #items == 0 then text(__z("\204\237\246\234\235\236\229\162\234\231\240\231\162\251\231\246\172"), x + 4, y + 6, COL.faint, 12, 5) end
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
            if (SLOT_MAP[wp] or __z("\205\246\234\231\240")) == slot then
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
        resetScroll(__z("\245\231\227\242\237\236\241"))
    end

    textbox(__z("\245\231\227\242\237\236\209\231\227\240\225\234"), x + PAD, y + 46, leftW - PAD * 2, 26, __z("\209\231\227\240\225\234\162\245\231\227\242\237\236\241\172\172\172"))
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or __z("\205\246\234\231\240")) == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            local n = swapCount(wp)
            list[#list + 1] = {
                name = wp,
                sub = cur or (n > 0 and (n .. (n == 1 and __z("\162\241\245\227\242") or __z("\162\241\245\227\242\241"))) or nil),
            }
        end
    end

    local ROW = 34
    local listX, listY = x + PAD, y + 80
    local listW, listH = leftW - PAD * 2, h - 92
    local vis = math.max(1, math.floor(listH / ROW))
    local first = scroller(__z("\245\231\227\242\237\236\241"), listX, listY, listW - 8, listH, #list, vis)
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
                resetScroll(__z("\241\233\235\236\241"))
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and __z("\204\237\162\245\231\227\242\237\236\162\239\227\246\225\234\231\241\172") or __z("\206\237\227\230\235\236\229\162\246\234\231\162\238\235\241\246\172\172\172"),
            listX + 4, listY + 8, COL.faint, 12, 5)
    end

    rect(rightX, y, rightW, h, COL.card, 3, 8)
    if not S.weapon then
        text(__z("\210\235\225\233\162\227\162\245\231\227\242\237\236\162\237\236\162\246\234\231\162\238\231\228\246\172"), rightX + 14, y + 16, COL.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 150, 14, true), rightX + 14, y + 12, COL.text, 14, 6, true)
    textbox(__z("\241\233\235\236\209\231\227\240\225\234"), rightX + 14, y + 38, rightW - 28, 26, __z("\209\231\227\240\225\234\162\241\233\235\236\241\172\172\172"))
    local mp = seg(rightX + 14, y + 72, math.min(rightW - 28, 200), 26,
        {__z("\209\245\235\246\225\234"), __z("\209\245\227\242")}, S.mode == __z("\209\245\235\246\225\234") and 1 or 2)
    if mp then
        S.mode = mp == 1 and __z("\209\245\235\246\225\234") or __z("\209\245\227\242")
        resetScroll(__z("\241\233\235\236\241"))
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = __z("\170\230\231\228\227\247\238\246\171"), sub = __z("\229\227\239\231\165\241\162\237\245\236")}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            items[#items + 1] = {name = n}
        end
    end

    if S.mode == __z("\209\245\235\246\225\234") then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid(__z("\241\233\235\236\241"), rightX + 14, y + 108, rightW - 28, h - 160, items, function(it)
            if it.name == __z("\170\230\231\228\227\247\238\246\171") then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.name == __z("\170\230\231\228\227\247\238\246\171") and nil or hit.name)
            setStatus(true, __z("\167\241\162\173\162\167\241"), S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        local info = owned
            and (__z("\251\237\247\162\237\245\236\162") .. fit(owned, rightW - 200, 11) .. __z("\162\162\175\188\162\162") .. fit(target or __z("\236\237\246\234\235\236\229"), rightW - 200, 11))
            or __z("\242\235\225\233\162\246\234\231\162\241\233\235\236\162\251\237\247\162\237\245\236\162\228\235\240\241\246")
        text(info, rightX + 14, y + 106, COL.dim, 11, 5)
        if owned and button(rightX + rightW - 96, y + 102, 82, 20, __z("\225\238\231\227\240")) then
            guarded(function() setSwap(S.weapon, owned, nil) end, owned)
            setStatus(true, __z("\209\245\227\242\162\225\238\231\227\240\231\230\162\228\237\240\162\167\241"), S.weapon)
        end
        local hit = tileGrid(__z("\241\233\235\236\241"), rightX + 14, y + 128, rightW - 28, h - 180, items, function(it)
            if owned then
                if it.name == __z("\170\230\231\228\227\247\238\246\171") then return target == nil end
                return it.name == target
            end
            return false
        end)
        if hit then
            if not owned then
                if hit.name ~= __z("\170\230\231\228\227\247\238\246\171") then
                    S.swapOwned[S.weapon] = hit.name
                    setStatus(true, __z("\219\237\247\162\237\245\236\162\167\241\162\175\162\236\237\245\162\242\235\225\233\162\246\234\231\162\238\237\237\233"), hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.name == __z("\170\230\231\228\227\247\238\246\171") and nil or hit.name) end, hit.name)
                setStatus(true, __z("\167\241\162\175\188\162\167\241"), owned, hit.name)
            end
        end
    end
    text(#names .. __z("\162\241\233\235\236\241"), rightX + 14, y + h - 20, COL.faint, 10, 5)
end

local function drawCosmetics(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    local KINDS = {{__z("\245\240\227\242\241"),__z("\213\240\227\242\241")},{__z("\228\235\236\235\241\234\231\240\241"),__z("\196\235\236\235\241\234\231\240\241")},{__z("\225\234\227\240\239\241"),__z("\193\234\227\240\239\241")}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(x + PAD, y + PAD, math.min(260, w - PAD * 2), 26,
        {__z("\213\240\227\242\241"),__z("\196\235\236\235\241\234\231\240\241"),__z("\193\234\227\240\239\241")}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll(__z("\225\237\241\205\245\236\231\230"))
        resetScroll(__z("\225\237\241\197\240\235\230"))
    end
    local kind = S.cosKind
    local lw = math.min(240, math.floor(w * 0.34))
    local values = S.values[kind] or {}

    rect(x + PAD, y + 48, lw, h - 60, COL.card, 3, 8)
    text(__z("\219\205\215\162\205\213\204"), x + PAD + 10, y + 56, COL.faint, 10, 5, true)
    textbox(__z("\225\237\241\205\245\236\231\230"), x + PAD + 10, y + 72, lw - 20, 26, __z("\209\231\227\240\225\234\172\172\172"))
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
    local first = scroller(__z("\225\237\241\205\245\236\231\230"), listX, listY, listW - 8, listH, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = listY + (i - first - 1) * 26
        if ry + 24 <= listY + listH then
            local sel = S.cosOwned[kind] == n
            rect(listX, ry, listW - 8, 24, sel and COL.hot or COL.panel, 3, 4)
            text(fit(n, listW - 22, 12, sel), listX + 8, ry + 6, sel and COL.text or COL.dim, 12, 5, sel)
            if clicked(listX, ry, listW - 8, 24) then
                S.cosOwned[kind] = n
                resetScroll(__z("\225\237\241\197\240\235\230"))
            end
        end
    end
    if #names == 0 then
        text(__z("\204\237\246\234\235\236\229\162\241\231\246\162\251\231\246\172"), listX + 4, listY + 4, COL.faint, 11, 5)
    end

    local rx = x + PAD + lw + PAD
    local rw = w - lw - PAD * 3
    rect(rx, y + 48, rw, h - 60, COL.card, 3, 8)
    local owned = S.cosOwned[kind]
    if not owned then
        text(__z("\210\235\225\233\162\241\237\239\231\246\234\235\236\229\162\251\237\247\162\237\245\236\162\237\236\162\246\234\231\162\238\231\228\246\172"), rx + 14, y + 58, COL.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 28, 14, true), rx + 14, y + 58, COL.text, 14, 6, true)
    text(__z("\238\237\237\233\241\162\238\235\233\231\162") .. tostring(values[owned] or __z("\236\237\246\234\235\236\229\162\251\231\246")), rx + 14, y + 78, COL.dim, 11, 5)
    textbox(__z("\225\237\241\214\227\240\229\231\246"), rx + 14, y + 98, rw - 28, 26, __z("\209\231\227\240\225\234\162\238\237\237\233\241\172\172\172"))
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = __z("\170\236\237\236\231\171")}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid(__z("\225\237\241\197\240\235\230"), rx + 14, y + 132, rw - 28, h - 148, items, function(it)
        if it.name == __z("\170\236\237\236\231\171") then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.name == __z("\170\236\237\236\231\171") and nil or hit.name)
        setStatus(true, __z("\167\241\162\173\162\167\241"), kind, hit.name)
    end
end

local EXTRAS = {
    {section = __z("\241\233\251\224\237\250"), key = __z("\210\240\231\241\231\246"), label = "Sky", kind = __z("\225\234\237\235\225\231"),
     values = {false,__z("\224\238\247\231"),__z("\241\242\227\225\231"),__z("\229\240\227\244\231\251\227\240\230"),__z("\241\247\230\230\231\236\162\230\231\227\246\234"),__z("\241\246\227\246\235\237\236"),__z("\245\231\241\246\237\245\236"),__z("\224\238\227\225\233"),__z("\229\240\227\251"),
               __z("\229\227\238\227\250\251"),__z("\227\247\240\237\240\227"),__z("\236\235\229\234\246"),__z("\236\237\240\246\234\231\240\236\162\238\235\229\234\246\241"),__z("\241\247\236\236\251\162\241\233\251"),__z("\239\235\236\231\225\240\227\228\246")}},
    {section = __z("\238\235\229\234\246\235\236\229"), key = __z("\210\240\231\241\231\246"), label = __z("\206\235\229\234\246\235\236\229"), kind = __z("\225\234\237\235\225\231"),
     values = {false,__z("\230\227\240\233"),__z("\239\227\246\225\234")}},
    {section = __z("\236\237\234\227\236\230\241"), key = "All", label = __z("\202\227\236\230\241"), kind = __z("\225\234\237\235\225\231"),
     values = {false,__z("\246\240\247\231")}, labels = {__z("\241\234\237\245\236"),__z("\234\235\230\230\231\236")}},
    {section = __z("\246\240\227\225\231\240\241"), key = __z("\193\237\238\237\240"), label = __z("\214\240\227\225\231\240\162\225\237\238\237\247\240"), kind = "hex"},
    {section = __z("\234\231\227\238\246\234\224\227\240"), key = __z("\209\246\251\238\231"), label = __z("\202\231\227\238\246\234\162\224\227\240"), kind = __z("\225\234\237\235\225\231"),
     values = {false,__z("\193\237\238\237\240"),__z("\208\227\235\236\224\237\245"),__z("\197\240\227\230\235\231\236\246"),__z("\202\231\227\238\246\234"),"Sky"}},
    {section = __z("\224\247\246\246\237\236\241"), key = __z("\197\240\231\231\236"), label = __z("\197\240\231\231\236\162\224\247\246\246\237\236\241"), kind = "hex"},
    {section = __z("\224\247\246\246\237\236\241"), key = __z("\192\238\247\231"), label = __z("\192\238\247\231\162\224\247\246\246\237\236\241"), kind = "hex"},
    {section = __z("\241\237\247\236\230\241"), key = "Hit", label = __z("\192\237\230\251\162\234\235\246\162\241\237\247\236\230"), kind = __z("\246\231\250\246")},
    {section = __z("\241\237\247\236\230\241"), key = __z("\193\240\235\246\235\225\227\238"), label = __z("\202\231\227\230\241\234\237\246\162\241\237\247\236\230"), kind = __z("\246\231\250\246")},
    {section = __z("\241\237\247\236\230\241"), key = __z("\201\235\238\238"), label = __z("\201\235\238\238\162\241\237\247\236\230"), kind = __z("\246\231\250\246")},
    {section = __z("\241\225\237\242\231"), key = __z("\193\238\231\227\240"), label = __z("\209\225\237\242\231\162\241\234\227\230\235\236\229"), kind = __z("\225\234\237\235\225\231"),
     values = {false,"on"}, labels = {__z("\229\227\239\231\165\241"),__z("\240\231\239\237\244\231\230")}},
}

local function drawExtras(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text(__z("\199\250\246\240\227\241"), x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    text(__z("\199\227\225\234\162\240\237\245\162\245\240\235\246\231\241\162\237\236\231\162\238\235\236\231\162\235\236\246\237\162\235\246\241\162\237\245\236\162\225\237\236\228\235\229\162\241\231\225\246\235\237\236\172"),
        x + PAD + 4, y + 32, COL.dim, 11, 5)
    local rowH = 40
    local listX, listY = x + PAD + 4, y + 58
    local listW, listH = w - PAD * 2 - 8, h - 90
    local vis = math.max(1, math.floor(listH / rowH))
    local first = scroller(__z("\231\250\246\240\227\241"), listX, listY, listW, listH, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = listY + (i - first - 1) * rowH
        if ry + 36 <= listY + listH then
            text(e.label, listX, ry + 8, COL.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            if cur then text(cur, listX, ry + 22, COL.faint, 10, 5) end

            if e.kind == __z("\225\234\237\235\225\231") then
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
                textbox(__z("\234\231\250\221") .. i, x + w - 300, ry + 4, 150, 28, __z("\240\240\229\229\224\224"))
                if button(x + w - 142, ry + 4, 98, 28, "Set") then
                    local v = trim(S.inputs[__z("\234\231\250\221") .. i] or ""):gsub("^#", ""):lower()
                    if v:match(__z("\220\167\250\167\250\167\250\167\250\167\250\167\250\166")) then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\167\241\162\241\231\246\162\246\237\162\161\167\241"), e.label, v)
                    else
                        setStatus(false, __z("\193\237\238\237\247\240\241\162\227\240\231\162\241\235\250\162\234\231\250\162\230\235\229\235\246\241\174\162\238\235\233\231\162\228\228\180\180\225\225"))
                    end
                end
            else
                textbox(__z("\246\250\246\221") .. i, x + w - 300, ry + 4, 150, 28, __z("\227\241\241\231\246\162\235\230"))
                if button(x + w - 142, ry + 4, 98, 28, "Set") then
                    local v = trim(S.inputs[__z("\246\250\246\221") .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\167\241\162\241\231\246\162\246\237\162\167\241"), e.label, v)
                    else
                        setStatus(false, __z("\214\234\227\246\162\236\231\231\230\241\162\227\236\162\227\241\241\231\246\162\235\230\174\162\230\235\229\235\246\241\162\237\236\238\251"))
                    end
                end
            end
        end
    end
end

local function drawLibrary(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text(__z("\206\235\224\240\227\240\251"), x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format(__z("\167\230\162\227\230\230\231\230\174\162\167\230\162\240\231\239\237\244\231\230\162\241\235\236\225\231\162\246\234\231\162\238\227\241\246\162\241\227\244\231"), #view.added, #view.removed),
        x + PAD + 4, y + 32, COL.dim, 11, 5)

    local cy = y + 56
    local bw = math.floor((w - PAD * 2 - 8 - 24) / 4)
    local bx = x + PAD + 4
    if button(bx, cy, bw, 28, __z("\193\237\242\251\162\225\237\236\228\235\229")) then
        local ok = type(setclipboard) == __z("\228\247\236\225\246\235\237\236") and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and __z("\193\237\236\228\235\229\162\225\237\242\235\231\230") or __z("\193\238\235\242\224\237\227\240\230\162\247\236\227\244\227\235\238\227\224\238\231"))
    end
    if button(bx + bw + 8, cy, bw, 28, __z("\193\237\242\251\162\225\237\230\231")) then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, __z("\224\227\241\231\180\182\162\235\241\162\236\237\246\162\227\244\227\235\238\227\224\238\231\162\234\231\240\231"))
        else
            local ok = type(setclipboard) == __z("\228\247\236\225\246\235\237\236") and pcall(setclipboard, code)
            setStatus(ok, ok and __z("\209\234\227\240\231\162\225\237\230\231\162\225\237\242\235\231\230") or __z("\193\238\235\242\224\237\227\240\230\162\247\236\227\244\227\235\238\227\224\238\231"))
        end
    end
    if button(bx + (bw + 8) * 2, cy, bw, 28, __z("\203\239\242\237\240\246")) then
        local ok, body = pcall(readfile, __z("\240\235\244\227\238\241\221\235\239\242\237\240\246\172\246\250\246"))
        local t = ok and H.decode(body) or nil
        if not t then
            setStatus(false, __z("\210\247\246\162\227\162\225\237\236\228\235\229\162\237\240\162\227\236\162\208\209\193\179\162\225\237\230\231\162\235\236\162\240\235\244\227\238\241\221\235\239\242\237\240\246\172\246\250\246"))
        elseif S.dirty then
            setStatus(false, __z("\209\227\244\231\162\237\240\162\230\235\241\225\227\240\230\162\251\237\247\240\162\225\234\227\236\229\231\241\162\228\235\240\241\246"))
        else
            history_push(S.base or "")
            if pcall(writefile, FILE, t) then
                loadConfig()
                setStatus(true, __z("\203\239\242\237\240\246\231\230\162\175\162\246\234\231\162\237\238\230\162\225\237\236\228\235\229\162\235\241\162\235\236\162\246\234\231\162\234\235\241\246\237\240\251"))
            else
                setStatus(false, __z("\203\239\242\237\240\246\162\245\240\235\246\231\162\228\227\235\238\231\230"))
            end
        end
    end
    if button(bx + (bw + 8) * 3, cy, bw, 28, __z("\209\227\244\231\162\236\237\245")) then
        if saveConfig() then setStatus(true, __z("\209\227\244\231\230\162\175\162\242\240\231\241\241\162\195\242\242\238\251")) end
    end

    cy = cy + 42
    text(__z("\206\237\227\230\237\247\246\241"), x + PAD + 4, cy, COL.text, 12, 6, true)
    cy = cy + 20
    local lw = math.floor((w - PAD * 2 - 8 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + PAD + 4 + (n - 1) * (lw + 8)
        local slot = list[n]
        rect(sx, cy, lw, 54, COL.card, 3, 6)
        text(fit(slot and slot.name or (__z("\199\239\242\246\251\162") .. n), lw - 12, 11, slot and true or false),
            sx + 6, cy + 6, slot and COL.text or COL.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 18) / 2)
        if button(sx + 6, cy + 26, half, 22, __z("\209\227\244\231")) then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and (__z("\209\227\244\231\230\162\227\241\162") .. name) or __z("\206\237\227\230\237\247\246\162\241\227\244\231\162\228\227\235\238\231\230"))
        end
        if button(sx + 12 + half, cy + 26, half, 22, "Use", false, not slot) then
            if S.dirty then
                setStatus(false, __z("\209\227\244\231\162\237\240\162\230\235\241\225\227\240\230\162\251\237\247\240\162\225\234\227\236\229\231\241\162\228\235\240\241\246"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, slot.text)
                loadConfig()
                setStatus(true, __z("\209\245\235\246\225\234\231\230\162\246\237\162\167\241\162\175\162\242\240\231\241\241\162\195\242\242\238\251"), slot.name)
            end
        end
    end

    cy = cy + 70
    text(__z("\202\235\241\246\237\240\251"), x + PAD + 4, cy, COL.text, 12, 6, true)
    cy = cy + 20
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 26 > y + h - 6 or shown >= 5 then break end
        text(e.stamp .. __z("\162\162\175\162\162") .. (e.changes or 0) .. __z("\162\238\235\236\231\241\162\230\235\228\228\231\240"),
            x + PAD + 6, cy + 6, COL.dim, 11, 5)
        if button(x + w - 166, cy, 146, 22, __z("\210\247\246\162\224\227\225\233")) then
            if S.dirty then
                setStatus(false, __z("\209\227\244\231\162\237\240\162\230\235\241\225\227\240\230\162\251\237\247\240\162\225\234\227\236\229\231\241\162\228\235\240\241\246"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, __z("\208\231\241\246\237\240\231\230\162\167\241\162\175\162\242\240\231\241\241\162\195\242\242\238\251"), e.stamp)
            end
        end
        cy = cy + 26
        shown = shown + 1
    end
    if #view.list == 0 then
        text(__z("\204\237\246\234\235\236\229\162\251\231\246\162\175\162\235\246\162\228\235\238\238\241\162\227\241\162\251\237\247\162\241\227\244\231\172"), x + PAD + 6, cy + 6, COL.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function drawSettings(x, y, w, h)
    rect(x, y, w, h, COL.panel, 2, 8)
    text(__z("\209\231\246\246\235\236\229\241"), x + PAD + 4, y + PAD, COL.text, 15, 6, true)
    local leftX = x + PAD + 4
    local rightEdge = x + w - PAD - 8
    local cy = y + 44
    local function row(label, hint)
        text(label, leftX, cy + 6, COL.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 210, 10), leftX, cy + 22, COL.faint, 10, 5)
    end
    local function advance() cy = cy + 44 end

    row(__z("\209\234\237\245\162\173\162\234\235\230\231\162\233\231\251"), BIND == __z("\246\237\229\229\238\231") and __z("\210\240\231\241\241\162\246\234\231\162\233\231\251\162\236\237\245\162\175\162\199\241\225\162\225\227\236\225\231\238\241") or __z("\193\238\235\225\233\174\162\246\234\231\236\162\242\240\231\241\241\162\227\162\233\231\251"))
    if button(rightEdge - 180, cy, 180, 28, BIND == __z("\246\237\229\229\238\231") and __z("\210\240\231\241\241\162\227\162\233\231\251\172\172\172") or keyName(Cfg.toggle), BIND == __z("\246\237\229\229\238\231")) then
        BIND, BIND_HELD = __z("\246\237\229\229\238\231"), {}
    end
    advance()

    row(__z("\210\227\236\235\225\162\233\231\251"), __z("\208\247\236\241\162\246\234\231\162\231\236\229\235\236\231\162\237\236\162\227\236\162\231\239\242\246\251\162\225\237\236\228\235\229\162\175\162\242\247\246\241\162\246\234\231\162\229\227\239\231\165\241\162\238\237\237\233\162\224\227\225\233"))
    if button(rightEdge - 180, cy, Cfg.panic and 96 or 180, 28,
        BIND == __z("\242\227\236\235\225") and __z("\210\240\231\241\241\162\227\162\233\231\251\172\172\172") or (Cfg.panic and keyName(Cfg.panic) or __z("\204\237\246\162\241\231\246")), BIND == __z("\242\227\236\235\225")) then
        BIND, BIND_HELD = __z("\242\227\236\235\225"), {}
    end
    if Cfg.panic and button(rightEdge - 78, cy, 78, 28, __z("\193\238\231\227\240")) then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row(__z("\195\247\246\237\175\227\242\242\238\251\162\237\236\162\232\237\235\236"), __z("\208\247\236\241\162\237\236\225\231\162\242\231\240\162\241\231\240\244\231\240\162\245\234\231\236\162\246\234\231\162\245\231\227\242\237\236\162\228\237\238\230\231\240\162\235\241\162\240\231\227\230\251"))
    local a = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.autoapply and 2 or 1)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row(__z("\209\227\228\231\162\239\237\230\231"), __z("\209\233\235\236\241\174\162\245\240\227\242\241\174\162\228\235\236\235\241\234\231\240\241\162\227\236\230\162\225\234\227\240\239\241\162\237\236\238\251"))
    local s2 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.safe and 2 or 1)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row(__z("\209\246\240\235\225\246\162\231\236\229\235\236\231"), __z("\206\237\225\227\238\162\231\236\229\235\236\231\162\228\235\238\231\162\237\236\238\251\162\175\162\236\231\244\231\240\162\230\237\245\236\238\237\227\230\241"))
    local s3 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.strictEngine and 2 or 1)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row(__z("\204\237\246\235\228\235\225\227\246\235\237\236\241"), __z("\214\234\231\162\231\236\229\235\236\231\165\241\162\242\237\242\247\242\241"))
    local s4 = seg(rightEdge - 180, cy, 180, 28, {"Off","On"}, Cfg.notify and 2 or 1)
    if s4 then Cfg.notify = s4 == 2; saveSettings() end
    advance()

    row(__z("\195\225\225\231\236\246"), __z("\192\247\246\246\237\236\241\162\227\236\230\162\234\235\229\234\238\235\229\234\246\241"))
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

    row(__z("\206\235\241\246\241"), __z("\198\237\245\236\238\237\227\230\162\246\234\231\162\245\231\227\242\237\236\162\227\236\230\162\241\233\235\236\162\238\235\241\246\162\227\229\227\235\236"))
    if button(rightEdge - 180, cy, 180, 28, __z("\208\231\238\237\227\230\162\238\235\241\246\241")) then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row(__z("\193\240\227\241\234\162\246\240\227\235\238"), crashed and (__z("\238\227\241\246\162\240\247\236\162\241\246\237\242\242\231\230\162\227\246\184\162") .. crashed) or __z("\246\234\231\162\238\227\241\246\162\240\247\236\162\228\235\236\235\241\234\231\230"))
    if button(rightEdge - 180, cy, 180, 28, __z("\193\238\231\227\240\162\246\240\227\235\238")) then
        pcall(writefile, CRUMB, "")
        setStatus(true, __z("\193\240\227\241\234\162\246\240\227\235\238\162\225\238\231\227\240\231\230"))
    end
    advance()

    row(__z("\215\236\238\237\227\230"), __z("\208\231\239\237\244\231\241\162\246\234\231\162\245\235\236\230\237\245\162\247\236\246\235\238\162\246\234\231\162\241\225\240\235\242\246\162\240\247\236\241\162\227\229\227\235\236"))
    if button(rightEdge - 180, cy, 180, 28, __z("\215\236\238\237\227\230")) then S.unload = true end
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
                if which == __z("\242\227\236\235\225") then Cfg.panic = vk else Cfg.toggle = vk end
                saveSettings()
                setStatus(true, __z("\167\241\162\224\237\247\236\230\162\246\237\162\167\241"),
                    which == __z("\242\227\236\235\225") and __z("\210\227\236\235\225\162\233\231\251") or __z("\209\234\237\245\173\234\235\230\231\162\233\231\251"), keyName(vk))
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
    text(__z("\208\235\244\227\238\241"), x + 16, y + 10, COL.text, 16, 6, true)
    text(__z("\239\231\240\229\231\230"), x + 16 + TITLE, y + 10, COL.accent, 16, 6, true)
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
        text(__z("\210\227\229\231\162\231\240\240\237\240\184\162") .. PAGE_ERR, x + 20, body + 8, COL.bad, 11, 9)
    end

    local fy = y + h - 38
    rect(x, fy - 2, w, 1, COL.line, 2)

    local applyX = x + w - FOOT.rightMargin - FOOT.applyW
    local saveX  = applyX - FOOT.gap - FOOT.saveW
    local hintX  = saveX - FOOT.gap - FOOT.hintW
    local statusW = hintX - (x + 16) - 10

    text(fit(S.status, statusW, 12), x + 16, fy + 10, S.ok and COL.dim or COL.bad, 12, 5)
    text(keyName(Cfg.toggle) .. __z("\162\234\235\230\231\241"), hintX, fy + 10, COL.faint, 11, 5)

    local staged = queueCount()
    local canSave = S.dirty or staged > 0
    if button(saveX, fy + 4, FOOT.saveW, 28,
        staged > 0 and (__z("\209\227\244\231\162") .. staged) or __z("\209\227\244\231"), false, not canSave) then
        if saveConfig() then setStatus(true, __z("\209\227\244\231\230\162\175\162\242\240\231\241\241\162\195\242\242\238\251")) end
    end
    if button(applyX, fy + 4, FOOT.applyW, 28, Busy.on and __z("\213\237\240\233\235\236\229\172\172\172") or __z("\195\242\242\238\251"), true, Busy.on) then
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
    if type(setrobloxinput) == __z("\228\247\236\225\246\235\237\236") then pcall(setrobloxinput, true) end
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
        if type(setrobloxinput) == __z("\228\247\236\225\246\235\237\236") then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= __z("\241\246\240\235\236\229") or cur:find("%S") == nil then return false, __z("\236\237\162\225\237\236\228\235\229") end
    if Cfg.strictEngine and not localEngine() then return false, __z("\236\237\162\238\237\225\227\238\162\231\236\229\235\236\231") end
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
            print(__z("\217\208\235\244\227\238\241\162\239\231\240\229\231\230\223\162\204\237\246\162\208\203\212\195\206\209\162\175\162\245\235\236\230\237\245\162\241\246\227\251\241\162\237\228\228"))
            break
        end
        if S.unload then break end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, __z("\215\203\184\162\167\241"), msg:sub(1, 130))
                print(__z("\217\208\235\244\227\238\241\162\239\231\240\229\231\230\223\162\215\203\184\162") .. msg)
            end
        end
        task.wait()
    end
    stop()
end)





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

setStatus(true, __z("\208\231\227\230\251\162\175\162\167\230\162\225\237\236\228\235\229\162\238\235\236\231\241"), #S.lines)
loadCatalog()
autoLoop()

if type(notify) == __z("\228\247\236\225\246\235\237\236") then
    pcall(notify, __z("\238\237\227\230\231\230\162\175\162") .. keyName(Cfg.toggle) .. __z("\162\237\242\231\236\241\162\246\234\231\162\245\235\236\230\237\245"), __z("\208\235\244\227\238\241\162\239\231\240\229\231\230"), 5)
end
print(__z("\217\208\235\244\227\238\241\162\239\231\240\229\231\230\162") .. VERSION .. __z("\223\162\240\231\227\230\251\162\175\162") .. keyName(Cfg.toggle) .. __z("\162\246\237\229\229\238\231\241\162\246\234\231\162\245\235\236\230\237\245"))
