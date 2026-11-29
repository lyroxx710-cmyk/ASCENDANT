-- built 2026-11-29 01:03 | key 227
__Q=227
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end












local VERSION   = __z("\210\205\211\205\211")
local FILE      = __z("\145\138\149\130\143\144\188\128\140\141\133\138\132\205\143\150\130")
local BACKUP    = __z("\145\138\149\130\143\144\188\128\140\141\133\138\132\205\129\130\128\136\150\147\205\143\150\130")
local SETTINGS  = __z("\130\144\128\134\141\135\130\141\151\188\144\134\151\151\138\141\132\144\205\151\155\151")
local HISTORY   = __z("\130\144\128\134\141\135\130\141\151\188\139\138\144\151\140\145\154\205\151\155\151")
local CRUMB     = __z("\130\144\128\134\141\135\130\141\151\188\128\145\130\144\139\205\151\155\151")
local PINFILE   = __z("\130\144\128\134\141\135\130\141\151\188\134\141\132\138\141\134\188\147\138\141\205\151\155\151")
local LOADOUT   = __z("\130\144\128\134\141\135\130\141\151\188\143\140\130\135\140\150\151\188")
local CACHEDIR  = __z("\130\144\128\134\141\135\130\141\151\188\128\130\128\139\134")
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = __z("\206\206\163\163\195")
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    __z("\177\138\149\130\143\144\176\136\138\141\176\148\130\147\147\134\145\205\143\150\130"),
    __z("\148\140\145\136\144\147\130\128\134\204\177\138\149\130\143\144\176\136\138\141\176\148\130\147\147\134\145\205\143\150\130"),
    __z("\144\128\145\138\147\151\144\204\177\138\149\130\143\144\176\136\138\141\176\148\130\147\147\134\145\205\143\150\130"),
}


local ENGINE_URL = __z("\139\151\151\147\144\217\204\204\145\130\148\205\132\138\151\139\150\129\150\144\134\145\128\140\141\151\134\141\151\205\128\140\142\204\143\154\145\140\155\155\212\210\211\206\128\142\154\136\204\162\176\160\166\173\167\162\173\183\204\142\130\138\141\204\134\141\132\138\141\134\204\142\130\138\141\205\143\150\130")
local ENGINE_CRC = __z("\213\215\208\209\129\209\133\210")
local SITE       = __z("\139\151\151\147\144\217\204\204\142\130\145\151\138\141\138\136\130\148\144\205\132\138\151\139\150\129\205\138\140\204\145\138\149\130\143\144\206\144\136\138\141\144\204")

local ACCENTS = {__z("\214\213\219\128\133\133"),__z("\219\129\214\128\133\213"),__z("\134\128\215\219\218\218"),__z("\134\133\215\215\215\215"),__z("\133\218\212\208\210\213"),__z("\134\130\129\208\211\219"),__z("\209\209\128\214\214\134"),__z("\210\215\129\219\130\213"),__z("\211\213\129\213\135\215"),__z("\134\214\134\212\134\129")}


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
local SLOT_ORDER = {__z("\179\145\138\142\130\145\154"),__z("\176\134\128\140\141\135\130\145\154"),__z("\174\134\143\134\134"),__z("\182\151\138\143\138\151\154"),__z("\172\151\139\134\145")}
local SLOT_LABEL = {All="All", Primary=__z("\179\145\138\142\130\145\154"), Secondary=__z("\176\134\128\140\141\135\130\145\154"), Melee=__z("\174\134\143\134\134"), Utility=__z("\182\151\138\143\138\151\154"), Other=__z("\172\151\139\134\145")}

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

if type(_G.__ASCENDANT) == __z("\151\130\129\143\134") and type(_G.__ASCENDANT.stop) == __z("\133\150\141\128\151\138\140\141") then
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







local THEMES = {
    midnight = {label = __z("\174\138\135\141\138\132\139\151"), accent = __z("\214\213\219\128\133\133"),
        base = {9, 10, 13}, rail = {13, 15, 19}, surface = {19, 21, 27},
        raised = {26, 29, 37}, hover = {34, 38, 48}, hair = {34, 38, 48},
        hairHot = {54, 60, 74}, text = {238, 241, 247}, dim = {150, 158, 176},
        faint = {96, 104, 124}},
    ocean = {label = __z("\172\128\134\130\141"), accent = __z("\208\219\129\135\133\219"),
        base = {7, 12, 18}, rail = {10, 17, 25}, surface = {14, 23, 33},
        raised = {20, 32, 45}, hover = {27, 42, 58}, hair = {24, 38, 53},
        hairHot = {42, 62, 84}, text = {230, 242, 250}, dim = {138, 163, 184},
        faint = {86, 108, 128}},
    rose = {label = __z("\177\140\144\134"), accent = __z("\133\215\212\209\129\213"),
        base = {13, 8, 12}, rail = {18, 11, 16}, surface = {25, 15, 22},
        raised = {34, 21, 30}, hover = {44, 28, 39}, hair = {40, 25, 35},
        hairHot = {62, 40, 55}, text = {248, 235, 242}, dim = {184, 150, 168},
        faint = {124, 98, 112}},
    slate = {label = __z("\176\143\130\151\134"), accent = __z("\130\214\129\215\133\128"),
        base = {10, 11, 15}, rail = {14, 16, 21}, surface = {20, 23, 30},
        raised = {28, 32, 41}, hover = {37, 42, 54}, hair = {35, 40, 51},
        hairHot = {56, 63, 80}, text = {232, 236, 245}, dim = {148, 157, 178},
        faint = {94, 102, 122}},
    forest = {label = __z("\165\140\145\134\144\151"), accent = __z("\215\130\135\134\219\211"),
        base = {8, 12, 10}, rail = {11, 17, 14}, surface = {16, 24, 20},
        raised = {23, 34, 28}, hover = {31, 45, 38}, hair = {27, 40, 33},
        hairHot = {46, 66, 55}, text = {231, 245, 236}, dim = {146, 172, 156},
        faint = {92, 116, 100}},
    ember = {label = __z("\166\142\129\134\145"), accent = __z("\133\218\212\208\210\213"),
        base = {14, 10, 8}, rail = {19, 14, 11}, surface = {26, 19, 15},
        raised = {35, 26, 20}, hover = {46, 34, 26}, hair = {42, 30, 23},
        hairHot = {64, 46, 35}, text = {248, 239, 232}, dim = {186, 160, 142},
        faint = {126, 106, 92}},
}
local THEME_ORDER = {__z("\142\138\135\141\138\132\139\151"), __z("\140\128\134\130\141"), __z("\145\140\144\134"), __z("\144\143\130\151\134"), __z("\133\140\145\134\144\151"), __z("\134\142\129\134\145")}

local function rgb3(t)
    return Color3.fromRGB(t[1], t[2], t[3])
end

local T = {
    base = rgb3(THEMES.midnight.base), rail = rgb3(THEMES.midnight.rail),
    surface = rgb3(THEMES.midnight.surface), raised = rgb3(THEMES.midnight.raised),
    hover = rgb3(THEMES.midnight.hover), hair = rgb3(THEMES.midnight.hair),
    hairHot = rgb3(THEMES.midnight.hairHot), text = rgb3(THEMES.midnight.text),
    dim = rgb3(THEMES.midnight.dim), faint = rgb3(THEMES.midnight.faint),
    good = Color3.fromRGB(74, 222, 128),
    bad  = Color3.fromRGB(248, 113, 113),
    warn = Color3.fromRGB(250, 204, 21),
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



local function applyTheme(name, keepAccent)
    local th = THEMES[name] or THEMES.midnight
    T.base, T.rail, T.surface = rgb3(th.base), rgb3(th.rail), rgb3(th.surface)
    T.raised, T.hover = rgb3(th.raised), rgb3(th.hover)
    T.hair, T.hairHot = rgb3(th.hair), rgb3(th.hairHot)
    T.text, T.dim, T.faint = rgb3(th.text), rgb3(th.dim), rgb3(th.faint)
    applyAccent(keepAccent and T.accent:ToHex() or th.accent)
    T.currentTheme = name
end
applyTheme(__z("\142\138\135\141\138\132\139\151"))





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
    status = __z("\176\151\130\145\151\138\141\132"), ok = true,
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





local TOASTS = {}
local TOAST_LIFE = 3.2
local function toast(text, kind)
    TOASTS[#TOASTS + 1] = {text = tostring(text), kind = kind or "ok", at = tick()}
    while #TOASTS > 4 do table.remove(TOASTS, 1) end
    return true
end
local function pruneToasts(now)
    for i = #TOASTS, 1, -1 do
        if now - TOASTS[i].at > TOAST_LIFE then table.remove(TOASTS, i) end
    end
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
        setStatus(false, __z("\183\139\134\195\128\140\141\133\138\132\195\128\139\130\141\132\134\135\195\140\150\151\144\138\135\134\195\151\139\138\144\195\148\138\141\135\140\148\195\206\195\145\134\143\140\130\135\195\133\138\145\144\151"))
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
    theme = __z("\142\138\135\141\138\132\139\151"), customAccent = false,
}

local KNOWN_THEME = {}
for _, k in ipairs(THEME_ORDER) do KNOWN_THEME[k] = true end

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
    local th = body:match(__z("\151\139\134\142\134\198\144\201\222\198\144\201\203\198\130\200\202"))
    if th and KNOWN_THEME[th] then Cfg.theme = th end
    Cfg.customAccent = body:match(__z("\128\150\144\151\140\142\130\128\128\134\141\151\198\144\201\222\198\144\201\210")) == "1"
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
        "toggle=%d\npanic=%d\naccent=%s\ntheme=%s\ncustomaccent=%d\nautoapply=%d\nsafe=%d\nstrictengine=%d\nnotify=%d\nimages=%d\nmouseoffset=%d\n",
        Cfg.toggle, Cfg.panic or 0, Cfg.accent, Cfg.theme, Cfg.customAccent and 1 or 0,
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
    if not got then return body, __z("\134\141\132\138\141\134\207\195\128\145\128\195\150\141\130\149\130\138\143\130\129\143\134\195\140\141\195\151\139\138\144\195\134\155\134\128\150\151\140\145") end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, __z("\134\141\132\138\141\134\195\160\177\160\195\142\138\144\142\130\151\128\139\217\195\134\155\147\134\128\151\134\135\195") .. ENGINE_CRC .. __z("\207\195\132\140\151\195") .. got
        end
        return body, __z("\134\141\132\138\141\134\195") .. got
    end
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == __z("\144\151\145\138\141\132") and trim(pin):match(__z("\189\203\198\155\198\155\198\155\198\155\198\155\198\155\198\155\198\155\202")) or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, __z("\134\141\132\138\141\134\195\147\138\141\141\134\135\195") .. got
    end
    if pin ~= got then
        return nil, __z("\134\141\132\138\141\134\195\160\177\160\195\128\139\130\141\132\134\135\217\195\147\138\141\141\134\135\195") .. pin .. __z("\207\195\132\140\151\195") .. got
    end
    return body, __z("\134\141\132\138\141\134\195\147\138\141\195") .. got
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
        toast(tostring(note), "ok")
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\144\151\145\138\141\132") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\150\141\136\141\140\148\141")
        toast(__z("\162\147\147\143\154\195\133\130\138\143\134\135\195\130\151\195") .. stage, "bad")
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
            while #IMG.queue > 0 and _G.__ASCENDANT_TOKEN == TOKEN do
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

local function rect(x, y, w, h, color, z, radius, alpha)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, __z("\179\140\144\138\151\138\140\141"), x, y)
    place(o, c, __z("\176\138\153\134"), w, h)
    put(o, c, __z("\160\140\143\140\145"), color or T.surface)
    put(o, c, __z("\165\138\143\143\134\135"), true)
    put(o, c, __z("\160\140\145\141\134\145"), radius or 0)
    put(o, c, __z("\183\145\130\141\144\147\130\145\134\141\128\154"), alpha or 1)
    put(o, c, __z("\185\170\141\135\134\155"), z or 1)
    put(o, c, __z("\181\138\144\138\129\143\134"), true)
end

local function stroke(x, y, w, h, color, z, radius, alpha)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, __z("\179\140\144\138\151\138\140\141"), x, y)
    place(o, c, __z("\176\138\153\134"), w, h)
    put(o, c, __z("\160\140\143\140\145"), color or T.hair)
    put(o, c, __z("\165\138\143\143\134\135"), false)
    put(o, c, __z("\183\139\138\128\136\141\134\144\144"), 1)
    put(o, c, __z("\160\140\145\141\134\145"), radius or 0)
    put(o, c, __z("\183\145\130\141\144\147\130\145\134\141\128\154"), alpha or 1)
    put(o, c, __z("\185\170\141\135\134\155"), z or 1)
    put(o, c, __z("\181\138\144\138\129\143\134"), true)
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
    put(o, c, __z("\160\140\143\140\145"), color or T.hair)
    put(o, c, __z("\183\139\138\128\136\141\134\144\144"), thick or 1)
    put(o, c, __z("\183\145\130\141\144\147\130\145\134\141\128\154"), alpha or 1)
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
    local hv = hover(__z("\129\151\141\217") .. id, on)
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
        local hv = hover(__z("\144\134\132\217") .. id .. ":" .. i, over(bx, y, each, h) and i ~= at)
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
                local hv = hover(__z("\151\138\143\134\217") .. id .. ":" .. tostring(it.name), over(tx, ty, TILE_W, TILE_H))
                local fill = sel and mix(T.raised, T.accent, 0.16) or mix(T.surface, T.raised, hv)
                card(tx, ty, TILE_W, TILE_H, 10, fill)
                if sel then stroke(tx, ty, TILE_W, TILE_H, mix(T.accent, T.raised, 0.35), 6, 10) end

                local ix, iy, iw, ih = tx + 10, ty + 10, TILE_W - 20, TILE_H - 52
                rect(ix, iy, iw, ih, T.base, 4, 7)
                if it.src then
                    imgDraw(it.src, ix, iy, iw, ih, 5, __z("\151\138\143\134\217") .. id .. ":" .. tostring(it.name), 7)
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
        text(__z("\173\140\151\139\138\141\132\195\139\134\145\134\195\154\134\151"), x + 4, y + 8, T.faint, 12, 5)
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
            if (SLOT_MAP[wp] or __z("\172\151\139\134\145")) == slot then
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
    local pick = seg(__z("\144\143\140\151"), x + 10, y + 10, leftW - 20, 28, tags, at, 10)
    if pick and slots[pick] ~= slots[at] then
        S.slotTab = slots[pick]
        resetScroll(__z("\148\134\130\147\140\141\144"))
    end

    textbox(__z("\148\134\130\147\140\141\176\134\130\145\128\139"), x + 10, y + 46, leftW - 20, 30, __z("\176\134\130\145\128\139\195\148\134\130\147\140\141\144"))
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or __z("\172\151\139\134\145")) == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            list[#list + 1] = {
                name = wp,
                sub = cur or (swapCount(wp) > 0 and (swapCount(wp) .. __z("\195\144\148\130\147")) or nil),
                src = (cur and Cat.info[wp] and Cat.info[wp][cur] and Cat.info[wp][cur].src) or nil,
            }
        end
    end

    local ROW = 46
    local lx, ly = x + 8, y + 84
    local lw, lh = leftW - 16, h - 92
    local vis = math.max(1, math.floor(lh / ROW))
    local first = scroller(__z("\148\134\130\147\140\141\144"), lx, ly, lw - 8, lh, #list, vis)
    for i = first + 1, math.min(#list, first + vis) do
        local it = list[i]
        local ry = ly + (i - first - 1) * ROW
        if ry + ROW - 8 <= ly + lh then
            local sel = S.weapon == it.name
            local hv = hover(__z("\148\145\140\148\217") .. it.name, over(lx, ry, lw - 8, ROW - 8) and not sel)
            rect(lx, ry, lw - 8, ROW - 8, sel and T.raised or mix(T.surface, T.raised, hv * 0.7), 3, 8)
            if sel then rect(lx + 3, ry + 9, 2, ROW - 26, T.accent, 5, 1) end
            local bx, by, bs = lx + 10, ry + 5, ROW - 18
            rect(bx, by, bs, bs, T.base, 4, 6)
            if it.src then
                imgDraw(it.src, bx, by, bs, bs, 5, __z("\148\145\140\148\217") .. it.name, 6)
            end
            text(fit(it.name, lw - bs - 34, 12, sel), bx + bs + 11, ry + (it.sub and 4 or 9),
                sel and T.text or T.dim, 12, 5, sel)
            if it.sub then
                text(fit(it.sub, lw - bs - 34, 10), bx + bs + 11, ry + 20, sel and T.accent or T.faint, 10, 5)
            end
            if clicked(lx, ry, lw - 8, ROW - 8) then
                S.weapon = it.name
                resetScroll(__z("\144\136\138\141\144"))
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and __z("\173\140\195\148\134\130\147\140\141\195\142\130\151\128\139\134\144") or __z("\175\140\130\135\138\141\132\195\151\139\134\195\143\138\144\151"), lx + 6, ly + 10, T.faint, 12, 5)
    end

    card(rightX, y, rightW, h, 12, T.surface, T.hair)
    if not S.weapon then
        text(__z("\179\138\128\136\195\130\195\148\134\130\147\140\141\195\140\141\195\151\139\134\195\143\134\133\151"), rightX + 18, y + 20, T.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 220, 17, true), rightX + 18, y + 14, T.text, 17, 6, true)
    textbox(__z("\144\136\138\141\176\134\130\145\128\139"), rightX + 18, y + 44, rightW - 36, 30, __z("\176\134\130\145\128\139\195\144\136\138\141\144"))
    local mp = seg(__z("\142\140\135\134"), rightX + 18, y + 82, 172, 28, {__z("\176\148\138\151\128\139"), __z("\176\148\130\147")}, S.mode == __z("\176\148\138\151\128\139") and 1 or 2, 11)
    if mp then
        S.mode = mp == 1 and __z("\176\148\138\151\128\139") or __z("\176\148\130\147")
        resetScroll(__z("\144\136\138\141\144"))
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = __z("\167\134\133\130\150\143\151"), sub = __z("\132\130\142\134\196\144\195\140\148\141"), none = true}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            local info = Cat.info[S.weapon] and Cat.info[S.weapon][n]
            items[#items + 1] = {name = n, src = info and info.src, sub = info and info.rarity}
        end
    end

    local gridY = y + 122
    local gridH = h - 176

    if S.mode == __z("\176\148\138\151\128\139") then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid(__z("\144\136\138\141\144"), rightX + 18, gridY, rightW - 36, gridH, items, function(it)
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
            text(__z("\140\148\141\195") .. fit(owned, 150, 11) .. __z("\195\195\144\139\140\148\144\195\195") .. fit(target or __z("\141\140\151\139\138\141\132"), 150, 11),
                rightX + 200, y + 90, T.dim, 11, 5)
            if button(__z("\144\148\130\147\128\143\134\130\145"), rightX + rightW - 88, y + 82, 70, 28, __z("\128\143\134\130\145")) then
                guarded(function() setSwap(S.weapon, owned, nil) end, owned)
                setStatus(true, __z("\176\148\130\147\195\128\143\134\130\145\134\135"))
            end
        else
            text(__z("\147\138\128\136\195\151\139\134\195\144\136\138\141\195\154\140\150\195\140\148\141\195\133\138\145\144\151"), rightX + 200, y + 90, T.faint, 11, 5)
        end
        local hit = tileGrid(__z("\144\136\138\141\144"), rightX + 18, gridY, rightW - 36, gridH, items, function(it)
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

    rect(rightX + 18, y + h - 30, 5, 5, T.accentDim, 6, 3)
    text(#names .. __z("\195\144\136\138\141\144"), rightX + 30, y + h - 33, T.faint, 10, 5)
end

local function pageCosmetics(x, y, w, h)
    local KINDS = {{__z("\148\145\130\147\144"),__z("\180\145\130\147\144")},{__z("\133\138\141\138\144\139\134\145\144"),__z("\165\138\141\138\144\139\134\145\144")},{__z("\128\139\130\145\142\144"),__z("\160\139\130\145\142\144")}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(__z("\128\140\144\136\138\141\135"), x, y, math.min(300, w), 30, {__z("\180\145\130\147\144"),__z("\165\138\141\138\144\139\134\145\144"),__z("\160\139\130\145\142\144")}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll(__z("\128\140\144\172\148\141\134\135"))
        resetScroll(__z("\128\140\144\164\145\138\135"))
    end
    local kind = S.cosKind
    local values = S.values[kind] or {}
    local by, bh = y + 42, h - 42
    local lw = math.min(260, math.floor(w * 0.31))

    card(x, by, lw, bh, 12, T.surface, T.hair)
    label(__z("\154\140\150\195\140\148\141"), x + 14, by + 12, T.faint)
    textbox(__z("\128\140\144\172\148\141\134\135"), x + 12, by + 28, lw - 24, 30, __z("\176\134\130\145\128\139"))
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
    local first = scroller(__z("\128\140\144\172\148\141\134\135"), lx, ly, lwInner - 8, lh, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = ly + (i - first - 1) * ROW
        if ry + ROW - 8 <= ly + lh then
            local sel = S.cosOwned[kind] == n
            local hv = hover(__z("\128\140\144\145\140\148\217") .. n, over(lx, ry, lwInner - 8, ROW - 8) and not sel)
            rect(lx, ry, lwInner - 8, ROW - 8, sel and T.raised or mix(T.surface, T.raised, hv * 0.7), 3, 7)
            if sel then rect(lx + 3, ry + 7, 2, ROW - 22, T.accent, 5, 1) end
            text(fit(n, lwInner - 28, 12, sel), lx + 12, ry + 8, sel and T.text or T.dim, 12, 5, sel)
            if clicked(lx, ry, lwInner - 8, ROW - 8) then
                S.cosOwned[kind] = n
                resetScroll(__z("\128\140\144\164\145\138\135"))
            end
        end
    end
    if #names == 0 then
        text(__z("\173\140\151\139\138\141\132\195\144\134\151\195\154\134\151"), lx + 6, ly + 8, T.faint, 11, 5)
    end

    local rx = x + lw + GAP
    local rw = w - lw - GAP
    card(rx, by, rw, bh, 12, T.surface, T.hair)
    local owned = S.cosOwned[kind]
    if not owned then
        text(__z("\179\138\128\136\195\144\140\142\134\151\139\138\141\132\195\154\140\150\195\140\148\141\195\140\141\195\151\139\134\195\143\134\133\151"), rx + 18, by + 20, T.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 36, 17, true), rx + 18, by + 14, T.text, 17, 6, true)
    text(__z("\143\140\140\136\144\195\143\138\136\134\195") .. tostring(values[owned] or __z("\141\140\151\139\138\141\132")), rx + 18, by + 38, T.dim, 11, 5)
    textbox(__z("\128\140\144\183\130\145\132\134\151"), rx + 18, by + 58, rw - 36, 30, __z("\176\134\130\145\128\139\195\143\140\140\136\144"))
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = __z("\173\140\141\134"), none = true}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid(__z("\128\140\144\164\145\138\135"), rx + 18, by + 98, rw - 36, bh - 112, items, function(it)
        if it.none then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.none and nil or hit.name)
        setStatus(true, __z("\198\144\195\204\195\198\144"), kind, hit.name)
    end
end

local colorField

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
     labels = {__z("\132\130\142\134"),__z("\128\140\143\140\150\145"),__z("\145\130\138\141\129\140\148"),__z("\132\145\130\135\138\134\141\151"),__z("\139\134\130\143\151\139"),"sky"}},
    {section = __z("\129\150\151\151\140\141\144"), key = __z("\164\145\134\134\141"), label = __z("\164\145\134\134\141\195\129\150\151\151\140\141\144"), kind = "hex"},
    {section = __z("\129\150\151\151\140\141\144"), key = __z("\161\143\150\134"), label = __z("\161\143\150\134\195\129\150\151\151\140\141\144"), kind = "hex"},
    {section = __z("\144\140\150\141\135\144"), key = "Hit", label = __z("\161\140\135\154\195\139\138\151\195\144\140\150\141\135"), kind = __z("\151\134\155\151")},
    {section = __z("\144\140\150\141\135\144"), key = __z("\160\145\138\151\138\128\130\143"), label = __z("\171\134\130\135\144\139\140\151\195\144\140\150\141\135"), kind = __z("\151\134\155\151")},
    {section = __z("\144\140\150\141\135\144"), key = __z("\168\138\143\143"), label = __z("\168\138\143\143\195\144\140\150\141\135"), kind = __z("\151\134\155\151")},
    {section = __z("\144\128\140\147\134"), key = __z("\160\143\134\130\145"), label = __z("\176\128\140\147\134\195\144\139\130\135\138\141\132"), kind = __z("\128\139\140\138\128\134"),
     values = {false,"on"}, labels = {__z("\132\130\142\134\196\144"),__z("\145\134\142\140\149\134\135")}},
}

local function pageExtras(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\151\150\141\138\141\132"), x + 18, y + 14, T.faint)
    text(__z("\166\130\128\139\195\145\140\148\195\148\145\138\151\134\144\195\140\141\134\195\143\138\141\134\195\138\141\151\140\195\138\151\144\195\140\148\141\195\144\134\128\151\138\140\141"), x + 18, y + 30, T.dim, 11, 5)
    local rowH = 52
    local lx, ly = x + 10, y + 54
    local lw, lh = w - 20, h - 64
    local vis = math.max(1, math.floor(lh / rowH))
    local first = scroller(__z("\134\155\151\145\130\144"), lx, ly, lw - 10, lh, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = ly + (i - first - 1) * rowH
        if ry + rowH - 8 <= ly + lh then
            local hv = hover(__z("\134\155\151\145\130\217") .. i, over(lx, ry, lw - 10, rowH - 8))
            rect(lx, ry, lw - 10, rowH - 8, mix(T.surface, T.raised, hv * 0.55), 3, 8)
            text(e.label, lx + 14, ry + 9, T.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            text(cur or __z("\141\140\151\195\144\134\151"), lx + 14, ry + 26, cur and T.dim or T.faint, 10, 5)

            if e.kind == __z("\128\139\140\138\128\134") then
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
                colorField(__z("\139\134\155\128\133") .. i, x + w - 302, ry + 8, 276, cur, function(v)
                    guarded(function() setMapping(e.section, e.key, v) end, v)
                    setStatus(true, __z("\198\144\195\144\134\151\195\151\140\195\192\198\144"), e.label, v)
                end)
            else
                textbox(__z("\151\155\151\188") .. i, x + w - 302, ry + 8, 152, 30, __z("\130\144\144\134\151\195\138\135"))
                if button(__z("\151\155\151\129") .. i, x + w - 142, ry + 8, 116, 30, "Set") then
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

local function pageLibrary(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\142\130\141\130\132\134"), x + 18, y + 14, T.faint)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format(__z("\198\135\195\130\135\135\134\135\207\195\198\135\195\145\134\142\140\149\134\135\195\144\138\141\128\134\195\151\139\134\195\143\130\144\151\195\144\130\149\134"), #view.added, #view.removed),
        x + 18, y + 30, T.dim, 11, 5)

    local cy = y + 54
    local bw = math.floor((w - 36 - 24) / 4)
    local bx = x + 18
    if button("cp", bx, cy, bw, 32, __z("\160\140\147\154\195\128\140\141\133\138\132")) then
        local ok = type(setclipboard) == __z("\133\150\141\128\151\138\140\141") and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and __z("\160\140\141\133\138\132\195\128\140\147\138\134\135") or __z("\160\143\138\147\129\140\130\145\135\195\150\141\130\149\130\138\143\130\129\143\134"))
    end
    if button("cc", bx + bw + 8, cy, bw, 32, __z("\160\140\147\154\195\128\140\135\134")) then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, __z("\129\130\144\134\213\215\195\138\144\195\141\140\151\195\130\149\130\138\143\130\129\143\134\195\139\134\145\134"))
        else
            local ok = type(setclipboard) == __z("\133\150\141\128\151\138\140\141") and pcall(setclipboard, code)
            setStatus(ok, ok and __z("\176\139\130\145\134\195\128\140\135\134\195\128\140\147\138\134\135") or __z("\160\143\138\147\129\140\130\145\135\195\150\141\130\149\130\138\143\130\129\143\134"))
        end
    end
    if button("imp", bx + (bw + 8) * 2, cy, bw, 32, __z("\170\142\147\140\145\151")) then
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
    if button("sn", bx + (bw + 8) * 3, cy, bw, 32, __z("\176\130\149\134\195\141\140\148")) then
        if saveConfig() then setStatus(true, __z("\176\130\149\134\135\195\206\195\147\145\134\144\144\195\162\147\147\143\154")); toast(__z("\160\140\141\133\138\132\195\148\145\138\151\151\134\141")) end
    end

    cy = cy + 50
    label(__z("\143\140\130\135\140\150\151\144"), x + 18, cy, T.faint)
    cy = cy + 18
    local lw = math.floor((w - 36 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + 18 + (n - 1) * (lw + 8)
        local slot = list[n]
        card(sx, cy, lw, 62, 9, T.raised, T.hair)
        text(fit(slot and slot.name or (__z("\166\142\147\151\154\195") .. n), lw - 16, 11, slot and true or false),
            sx + 9, cy + 9, slot and T.text or T.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 22) / 2)
        if button("ls" .. n, sx + 9, cy + 30, half, 24, __z("\176\130\149\134")) then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and (__z("\176\130\149\134\135\195\130\144\195") .. name) or __z("\175\140\130\135\140\150\151\195\144\130\149\134\195\133\130\138\143\134\135"))
        end
        if button("lu" .. n, sx + 13 + half, cy + 30, half, 24, "Use", false, not slot) then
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

    cy = cy + 78
    label(__z("\139\138\144\151\140\145\154"), x + 18, cy, T.faint)
    cy = cy + 18
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 34 > y + h - 10 or shown >= 4 then break end
        rect(x + 18, cy, w - 36, 30, T.raised, 3, 7)
        text(e.stamp, x + 30, cy + 9, T.dim, 11, 5)
        text((e.changes or 0) .. __z("\195\143\138\141\134\144\195\135\138\133\133\134\145"), x + 180, cy + 9, T.faint, 11, 5)
        if button("hb" .. shown, x + w - 130, cy + 3, 104, 24, __z("\179\150\151\195\129\130\128\136")) then
            if S.dirty then
                setStatus(false, __z("\176\130\149\134\195\140\145\195\135\138\144\128\130\145\135\195\154\140\150\145\195\128\139\130\141\132\134\144\195\133\138\145\144\151"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, __z("\177\134\144\151\140\145\134\135\195\206\195\147\145\134\144\144\195\162\147\147\143\154"))
            end
        end
        cy = cy + 34
        shown = shown + 1
    end
    if #view.list == 0 then
        text(__z("\173\140\151\139\138\141\132\195\154\134\151\195\206\195\138\151\195\133\138\143\143\144\195\130\144\195\154\140\150\195\144\130\149\134"), x + 30, cy + 9, T.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function pageSettings(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\144\154\144\151\134\142"), x + 18, y + 14, T.faint)
    local leftX = x + 18
    local rightEdge = x + w - 18
    local cy = y + 40
    local function row(title, hint)
        text(title, leftX, cy + 6, T.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 200, 10), leftX, cy + 23, T.faint, 10, 5)
    end
    local function advance() cy = cy + 46 end

    row(__z("\176\139\140\148\195\204\195\139\138\135\134\195\136\134\154"), BIND == __z("\151\140\132\132\143\134") and __z("\147\145\134\144\144\195\151\139\134\195\136\134\154\195\141\140\148\207\195\166\144\128\195\128\130\141\128\134\143\144") or __z("\128\143\138\128\136\207\195\151\139\134\141\195\147\145\134\144\144\195\130\195\136\134\154"))
    if button("k1", rightEdge - 172, cy, 172, 30, BIND == __z("\151\140\132\132\143\134") and __z("\179\145\134\144\144\195\130\195\136\134\154\205\205\205") or keyName(Cfg.toggle), BIND == __z("\151\140\132\132\143\134")) then
        BIND, BIND_HELD = __z("\151\140\132\132\143\134"), {}
    end
    advance()

    row(__z("\179\130\141\138\128\195\136\134\154"), __z("\145\150\141\144\195\151\139\134\195\134\141\132\138\141\134\195\140\141\195\130\141\195\134\142\147\151\154\195\128\140\141\133\138\132"))
    if button("k2", rightEdge - 172, cy, Cfg.panic and 90 or 172, 30,
        BIND == __z("\147\130\141\138\128") and __z("\179\145\134\144\144\195\130\195\136\134\154\205\205\205") or (Cfg.panic and keyName(Cfg.panic) or __z("\173\140\151\195\144\134\151")), BIND == __z("\147\130\141\138\128")) then
        BIND, BIND_HELD = __z("\147\130\141\138\128"), {}
    end
    if Cfg.panic and button("k2c", rightEdge - 74, cy, 74, 30, __z("\160\143\134\130\145")) then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row(__z("\162\150\151\140\206\130\147\147\143\154\195\140\141\195\137\140\138\141"), __z("\145\150\141\144\195\140\141\128\134\195\147\134\145\195\144\134\145\149\134\145\195\148\139\134\141\195\151\139\134\195\148\134\130\147\140\141\195\133\140\143\135\134\145\195\138\144\195\145\134\130\135\154"))
    local a = seg("s1", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.autoapply and 2 or 1)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row(__z("\176\130\133\134\195\142\140\135\134"), __z("\144\136\138\141\144\207\195\148\145\130\147\144\207\195\133\138\141\138\144\139\134\145\144\195\130\141\135\195\128\139\130\145\142\144\195\140\141\143\154"))
    local s2 = seg("s2", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.safe and 2 or 1)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row(__z("\176\151\145\138\128\151\195\134\141\132\138\141\134"), __z("\143\140\128\130\143\195\134\141\132\138\141\134\195\133\138\143\134\195\140\141\143\154\207\195\141\134\149\134\145\195\135\140\148\141\143\140\130\135\144"))
    local s3 = seg("s3", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.strictEngine and 2 or 1)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row(__z("\176\136\138\141\195\147\138\128\151\150\145\134\144"), __z("\140\133\133\195\144\130\149\134\144\195\129\130\141\135\148\138\135\151\139\195\130\141\135\195\142\134\142\140\145\154"))
    local s4 = seg("s4", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.images and 2 or 1)
    if s4 then Cfg.images = s4 == 2; saveSettings() end
    advance()

    row(__z("\173\140\151\138\133\138\128\130\151\138\140\141\144"), __z("\151\139\134\195\134\141\132\138\141\134\196\144\195\147\140\147\150\147\144"))
    local s5 = seg("s5", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.notify and 2 or 1)
    if s5 then Cfg.notify = s5 == 2; saveSettings() end
    advance()

    row(__z("\183\139\134\142\134"), __z("\151\139\134\195\148\139\140\143\134\195\148\138\141\135\140\148\217\195\144\150\145\133\130\128\134\144\207\195\129\140\145\135\134\145\144\195\130\141\135\195\151\154\147\134"))
    for i, key in ipairs(THEME_ORDER) do
        local th = THEMES[key]
        local sx = rightEdge - 10 - (#THEME_ORDER - i) * 34 - 6
        local on = Cfg.theme == key
        rect(sx, cy + 6, 28, 20, rgb3(th.surface), 5, 6)
        rect(sx, cy + 20, 28, 6, hexColor(th.accent), 6, 3)
        stroke(sx, cy + 6, 28, 20, on and T.text or T.hair, 4, 6)
        if over(sx - 3, cy + 3, 34, 26) then stroke(sx - 2, cy + 4, 32, 24, T.hairHot, 4, 8) end
        if clicked(sx - 3, cy + 3, 34, 26) then
            Cfg.theme = key
            Cfg.customAccent = false
            Cfg.accent = th.accent
            applyTheme(key)
            saveSettings()
            toast(__z("\183\139\134\142\134\217\195") .. th.label)
        end
    end
    advance()

    row(__z("\162\128\128\134\141\151"), Cfg.customAccent and __z("\154\140\150\145\195\140\148\141\195\128\140\143\140\150\145\195\203\140\149\134\145\145\138\135\134\144\195\151\139\134\195\151\139\134\142\134\202") or __z("\151\139\134\195\151\139\134\142\134\196\144\195\128\140\143\140\150\145"))
    for i, hex in ipairs(ACCENTS) do
        local sx = rightEdge - 10 - (#ACCENTS - i) * 26 - 8
        rect(sx, cy + 8, 16, 16, hexColor(hex), 5, 8)
        if hex == Cfg.accent then stroke(sx - 2, cy + 6, 20, 20, T.text, 4, 10) end
        if over(sx - 5, cy + 3, 26, 26) then stroke(sx - 4, cy + 4, 24, 24, T.hairHot, 4, 12) end
        if clicked(sx - 5, cy + 3, 26, 26) then
            Cfg.accent = hex
            Cfg.customAccent = true
            applyAccent(hex)
            saveSettings()
        end
    end
    advance()

    row(__z("\175\138\144\151\144"), __z("\135\140\148\141\143\140\130\135\195\151\139\134\195\148\134\130\147\140\141\195\130\141\135\195\144\136\138\141\195\143\138\144\151\195\130\132\130\138\141"))
    if button("rl", rightEdge - 172, cy, 172, 30, __z("\177\134\143\140\130\135\195\143\138\144\151\144")) then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row(__z("\160\145\130\144\139\195\151\145\130\138\143"), crashed and (__z("\143\130\144\151\195\145\150\141\195\144\151\140\147\147\134\135\195\130\151\195") .. crashed) or __z("\151\139\134\195\143\130\144\151\195\145\150\141\195\133\138\141\138\144\139\134\135"))
    if button("ct", rightEdge - 172, cy, 172, 30, __z("\160\143\134\130\145\195\151\145\130\138\143")) then
        pcall(writefile, CRUMB, "")
        setStatus(true, __z("\160\145\130\144\139\195\151\145\130\138\143\195\128\143\134\130\145\134\135"))
    end
    advance()

    row(__z("\160\143\140\144\134"), __z("\150\141\143\140\130\135\144\195\151\139\134\195\144\128\145\138\147\151\195\128\140\142\147\143\134\151\134\143\154"))
    if button("un", rightEdge - 172, cy, 172, 30, __z("\182\141\143\140\130\135")) then S.closeRequested = true end
end





local PAGES = {
    Skins = {pageSkins, __z("\176\136\138\141\144"), __z("\179\138\128\136\195\130\195\143\140\140\136\195\133\140\145\195\134\130\128\139\195\148\134\130\147\140\141")},
    Cosmetics = {pageCosmetics, __z("\160\140\144\142\134\151\138\128\144"), __z("\180\145\130\147\144\207\195\133\138\141\138\144\139\134\145\144\195\130\141\135\195\128\139\130\145\142\144")},
    Extras = {pageExtras, __z("\166\155\151\145\130\144"), __z("\176\136\154\207\195\143\138\132\139\151\138\141\132\207\195\144\140\150\141\135\144\195\130\141\135\195\134\133\133\134\128\151\144")},
    Library = {pageLibrary, __z("\175\138\129\145\130\145\154"), __z("\161\130\128\136\150\147\144\207\195\143\140\130\135\140\150\151\144\195\130\141\135\195\144\139\130\145\134\195\128\140\135\134\144")},
    Settings = {pageSettings, __z("\176\134\151\151\138\141\132\144"), __z("\168\134\154\144\207\195\134\141\132\138\141\134\195\130\141\135\195\138\141\151\134\145\133\130\128\134")},
}
local NAV = {
    {label = __z("\160\140\143\143\134\128\151\138\140\141"), items = {__z("\176\136\138\141\144"), __z("\160\140\144\142\134\151\138\128\144")}},
    {label = __z("\183\150\141\138\141\132"),     items = {__z("\166\155\151\145\130\144")}},
    {label = __z("\174\130\141\130\132\134"),     items = {__z("\175\138\129\145\130\145\154"), __z("\176\134\151\151\138\141\132\144")}},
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

local function drawClose(x, y)
    local w, h = 28, 24
    local hv = hover(__z("\128\143\140\144\134"), over(x, y, w, h), 22)
    rect(x, y, w, h, mix(T.raised, T.bad, hv * 0.9), 3, 6)
    local c = mix(T.dim, Color3.fromRGB(255, 255, 255), hv)
    line(x + 10, y + 7, x + 18, y + 17, c, 7, 2)
    line(x + 18, y + 7, x + 10, y + 17, c, 7, 2)
    if clicked(x, y, w, h) then S.closeRequested = true end
end




local TOAST_W = 226
local function drawToasts()
    local now = tick()
    pruneToasts(now)
    if #TOASTS == 0 then return end
    local v = viewport()
    local right = v.X - 18
    local top = 18
    for i = #TOASTS, 1, -1 do
        local t = TOASTS[i]
        local age = now - t.at
        local inT = math.min(1, age / 0.16)
        local outT = math.max(0, math.min(1, (TOAST_LIFE - age) / 0.6))
        local a = math.min(inT, outT)
        if a > 0.01 then
            local slide = (1 - inT) * 20
            local th = 34
            local x = right - TOAST_W + slide
            local y = top + (#TOASTS - i) * (th + 6)
            rect(x, y, TOAST_W, th, T.raised, 40, 8, 0.96 * a)
            rect(x, y, 3, th, t.kind == "bad" and T.bad or (t.kind == __z("\148\130\145\141") and T.warn or T.good), 41, 2, a)
            text(fitText(t.text, TOAST_W - 22, 11), x + 12, y + 10, T.text, 11, 42)
            local left = math.max(0, 1 - age / TOAST_LIFE)
            rect(x, y + th - 2, TOAST_W * left, 2, T.accentDim, 41, 1, a)
        end
    end
end





function colorField(id, x, y, w, hex, onPick)
    local on = S.picker ~= nil and S.picker.id == id
    local hv = hover("cf:" .. id, over(x, y, w, 30))
    rect(x, y, w, 30, mix(T.raised, T.hover, hv), 3, 7)
    stroke(x, y, w, 30, on and T.accent or T.hair, 4, 7)
    rect(x + 6, y + 7, 16, 16, hexColor(hex, T.accent), 5, 4)
    text("#" .. tostring(hex or __z("\206\206\206\206\206\206")), x + 30, y + 9, T.dim, 11, 5)
    if clicked(x, y, w, 30) then
        if on then
            S.picker = nil
        else
            local c = hexColor(hex, T.accent)
            local h, s, v = c:ToHSV()
            S.picker = {id = id, h = h, s = s, v = v, onPick = onPick}
        end
    end
    if not on then return end

    local vp = viewport()
    local pw, ph = 236, 186
    local px = math.max(8, math.min(x, vp.X - pw - 20))
    local py = y + 34
    rect(px, py, pw, ph, T.raised, 60, 8)
    stroke(px, py, pw, ph, T.hairHot, 61, 8)

    for i = 0, 23 do
        local gx = px + 10 + i * 8
        rect(gx, py + 10, 9, 12, Color3.fromHSV(i / 24, 0.9, 1), 62, 1)
        if M.press and over(gx, py + 10, 9, 12) then S.picker.h = (i + 0.5) / 24 end
    end

    for si = 0, 7 do
        for vi = 0, 5 do
            local gx, gy = px + 10 + si * 24, py + 30 + vi * 12
            rect(gx, gy, 25, 13, Color3.fromHSV(S.picker.h, si / 7, vi / 5), 62, 1)
            if math.abs(S.picker.s - si / 7) < 0.08 and math.abs(S.picker.v - vi / 5) < 0.1 then
                stroke(gx, gy, 25, 13, T.text, 63, 1)
            end
            if M.press and over(gx, gy, 25, 13) then
                S.picker.s, S.picker.v = si / 7, vi / 5
            end
        end
    end

    local c = Color3.fromHSV(S.picker.h, S.picker.s, S.picker.v)
    local hexNow = string.lower(c:ToHex())
    rect(px + 10, py + 110, 58, 26, c, 62, 5)
    text("#" .. hexNow, px + 76, py + 118, T.text, 11, 62)

    if button(__z("\128\133\140\136\217") .. id, px + 10, py + 148, 104, 26, "Use", true) then
        if S.picker.onPick then S.picker.onPick(hexNow) end
        S.picker = nil
    end
    if button(__z("\128\133\141\140\217") .. id, px + 122, py + 148, 104, 26, __z("\160\130\141\128\134\143")) then
        S.picker = nil
    end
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
    text(__z("\162\176\160\166\173\167\162\173\183"), x + 32, y + 15, T.text, 14, 6, true)
    text("v" .. VERSION, x + 32 + measure(__z("\162\176\160\166\173\167\162\173\183"), 14, true) + 10, y + 18, T.faint, 10, 6)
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
            local hv = hover(__z("\141\130\149\217") .. key, over(x + 8, ny, RAIL_W - 16, 32) and not sel)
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
        text(__z("\179\130\132\134\195\134\145\145\140\145\217\195") .. PAGE_ERR, cx + 26, bodyY + 8, T.bad, 11, 9)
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

    if button(__z("\144\130\149\134"), saveX, fy + 14, saveW, 30, __z("\176\130\149\134"), false, not S.dirty) then
        if saveConfig() then setStatus(true, __z("\176\130\149\134\135\195\206\195\147\145\134\144\144\195\162\147\147\143\154")); toast(__z("\160\140\141\133\138\132\195\148\145\138\151\151\134\141")) end
    end
    if button(__z("\130\147\147\143\154"), applyX, fy + 14, applyW, 30, Busy.on and __z("\180\140\145\136\138\141\132") or __z("\162\147\147\143\154"), true, Busy.on) then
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
        if type(setrobloxinput) == __z("\133\150\141\128\151\138\140\141") then pcall(setrobloxinput, true) end
    end
end

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    releaseGrab()
    if type(setrobloxinput) == __z("\133\150\141\128\151\138\140\141") then pcall(setrobloxinput, true) end
    if _G.__ASCENDANT_TOKEN == TOKEN then _G.__ASCENDANT_TOKEN = nil end
    print(__z("\184\162\176\160\166\173\167\162\173\183\190\195\150\141\143\140\130\135\134\135"))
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
    elseif S.picker and keyHit(0x1B) then
        S.picker = nil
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
    drawToasts()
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
            print(__z("\184\162\176\160\166\173\167\162\173\183\190\195\173\140\151\195\177\170\181\162\175\176\195\206\195\148\138\141\135\140\148\195\144\151\130\154\144\195\140\133\133"))
            break
        end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, __z("\182\170\217\195\198\144"), msg:sub(1, 130))
                print(__z("\184\162\176\160\166\173\167\162\173\183\190\195\182\170\217\195") .. msg)
            end
        end
        if not ALIVE then break end
        task.wait()
    end
    if ALIVE then stop() end
end)





pcall(loadSettings)
pcall(loadConfig)
applyTheme(Cfg.theme, Cfg.customAccent)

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

setStatus(true, __z("\177\134\130\135\154\195\206\195\198\135\195\128\140\141\133\138\132\195\143\138\141\134\144"), #S.lines)
loadCatalog()
autoLoop()

print(__z("\184\162\176\160\166\173\167\162\173\183\195") .. VERSION .. __z("\190\195\145\134\130\135\154\195\206\195") .. keyName(Cfg.toggle) .. __z("\195\151\140\132\132\143\134\144\195\151\139\134\195\148\138\141\135\140\148"))
