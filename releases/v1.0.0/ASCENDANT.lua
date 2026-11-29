-- built 2026-11-29 01:11 | key 187
__Q=187
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end












local VERSION   = __z("\138\149\139\149\139")
local FILE      = __z("\201\210\205\218\215\200\228\216\212\213\221\210\220\149\215\206\218")
local BACKUP    = __z("\201\210\205\218\215\200\228\216\212\213\221\210\220\149\217\218\216\208\206\203\149\215\206\218")
local SETTINGS  = __z("\218\200\216\222\213\223\218\213\207\228\200\222\207\207\210\213\220\200\149\207\195\207")
local HISTORY   = __z("\218\200\216\222\213\223\218\213\207\228\211\210\200\207\212\201\194\149\207\195\207")
local CRUMB     = __z("\218\200\216\222\213\223\218\213\207\228\216\201\218\200\211\149\207\195\207")
local PINFILE   = __z("\218\200\216\222\213\223\218\213\207\228\222\213\220\210\213\222\228\203\210\213\149\207\195\207")
local LOADOUT   = __z("\218\200\216\222\213\223\218\213\207\228\215\212\218\223\212\206\207\228")
local CACHEDIR  = __z("\218\200\216\222\213\223\218\213\207\228\216\218\216\211\222")
local LOADOUTS  = 5
local HISTORY_N = 10
local HSEP      = __z("\150\150\251\251\155")
local RIVALS_ID = 6035872082

local ENGINE_FILES = {
    __z("\233\210\205\218\215\200\232\208\210\213\232\204\218\203\203\222\201\149\215\206\218"),
    __z("\204\212\201\208\200\203\218\216\222\148\233\210\205\218\215\200\232\208\210\213\232\204\218\203\203\222\201\149\215\206\218"),
    __z("\200\216\201\210\203\207\200\148\233\210\205\218\215\200\232\208\210\213\232\204\218\203\203\222\201\149\215\206\218"),
}






local ENGINE_URLS = {
    __z("\211\207\207\203\200\129\148\148\201\218\204\149\220\210\207\211\206\217\206\200\222\201\216\212\213\207\222\213\207\149\216\212\214\148\215\194\201\212\195\195\140\138\139\150\216\214\194\208\148\250\232\248\254\245\255\250\245\239\148\214\218\210\213\148\222\213\220\210\213\222\148\214\218\210\213\149\215\206\218"),
    __z("\211\207\207\203\200\129\148\148\201\218\204\149\220\210\207\211\206\217\206\200\222\201\216\212\213\207\222\213\207\149\216\212\214\148\215\194\201\212\195\195\140\138\139\150\216\214\194\208\148\235\233\242\232\246\150\233\242\237\250\247\232\148\214\218\210\213\148\222\213\220\210\213\222\148\214\218\210\213\149\215\206\218"),
}
local ENGINE_CRC = __z("\141\143\136\137\217\137\221\138")
local SITE       = __z("\211\207\207\203\200\129\148\148\214\218\201\207\210\213\210\208\218\204\200\149\220\210\207\211\206\217\149\210\212\148\201\210\205\218\215\200\150\200\208\210\213\200\148")

local ACCENTS = {__z("\142\141\131\216\221\221"),__z("\131\217\142\216\221\141"),__z("\222\216\143\131\130\130"),__z("\222\221\143\143\143\143"),__z("\221\130\140\136\138\141"),__z("\222\218\217\136\139\131"),__z("\137\137\216\142\142\222"),__z("\138\143\217\131\218\141"),__z("\139\141\217\141\223\143"),__z("\222\142\222\140\222\217")}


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
    Primary = {__z("\250\200\200\218\206\215\207\155\233\210\221\215\222"),"Bow",__z("\249\206\201\200\207\155\233\210\221\215\222"),__z("\248\201\212\200\200\217\212\204"),__z("\255\210\200\207\212\201\207\210\212\213"),__z("\254\213\222\201\220\194\155\233\210\221\215\222"),__z("\253\215\218\214\222\207\211\201\212\204\222\201"),
        __z("\252\201\222\213\218\223\222\155\247\218\206\213\216\211\222\201"),__z("\252\206\213\217\215\218\223\222"),__z("\246\210\213\210\220\206\213"),__z("\235\218\210\213\207\217\218\215\215\155\252\206\213"),__z("\235\222\201\214\218\221\201\212\200\207"),"RPG",__z("\232\211\212\207\220\206\213"),__z("\232\213\210\203\222\201"),__z("\236\210\215\223\216\218\207")},
    Secondary = {__z("\255\218\220\220\222\201\200"),__z("\254\213\222\201\220\194\155\235\210\200\207\212\215\200"),__z("\254\195\212\220\206\213"),__z("\253\215\218\201\222\155\252\206\213"),__z("\243\218\213\223\220\206\213"),__z("\233\222\205\212\215\205\222\201"),__z("\232\211\212\201\207\194"),__z("\232\215\210\213\220\200\211\212\207"),
        __z("\232\203\201\218\194"),"Uzi",__z("\236\218\201\203\222\201")},
    Melee = {__z("\249\218\207\207\215\222\155\250\195\222"),__z("\248\211\218\210\213\200\218\204"),__z("\253\210\200\207\200"),__z("\240\218\207\218\213\218"),__z("\240\213\210\221\222"),__z("\246\218\206\215"),__z("\233\210\212\207\155\232\211\210\222\215\223"),__z("\232\216\194\207\211\222"),__z("\232\203\222\218\201"),__z("\239\201\212\204\222\215")},
    Utility = {__z("\253\215\218\200\211\217\218\213\220"),__z("\253\201\222\222\193\222\155\233\218\194"),__z("\252\201\218\203\203\215\222\201"),__z("\252\201\222\213\218\223\222"),__z("\241\206\214\203\155\235\218\223"),__z("\246\222\223\208\210\207"),__z("\246\212\215\212\207\212\205"),__z("\232\218\207\216\211\222\215"),
        __z("\232\214\212\208\222\155\252\201\222\213\218\223\222"),__z("\232\206\217\200\203\218\216\222\155\239\201\210\203\214\210\213\222"),__z("\236\218\201\155\243\212\201\213"),__z("\236\218\201\203\200\207\212\213\222")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER = {__z("\235\201\210\214\218\201\194"),__z("\232\222\216\212\213\223\218\201\194"),__z("\246\222\215\222\222"),__z("\238\207\210\215\210\207\194"),__z("\244\207\211\222\201")}
local SLOT_LABEL = {All="All", Primary=__z("\235\201\210\214\218\201\194"), Secondary=__z("\232\222\216\212\213\223\218\201\194"), Melee=__z("\246\222\215\222\222"), Utility=__z("\238\207\210\215\210\207\194"), Other=__z("\244\207\211\222\201")}

local KEY_NAMES = {
    [0x08]=__z("\249\218\216\208\200\203\218\216\222"),[0x09]="Tab",[0x0D]=__z("\254\213\207\222\201"),[0x14]=__z("\248\218\203\200\247\212\216\208"),[0x20]=__z("\232\203\218\216\222"),
    [0x21]=__z("\235\218\220\222\238\203"),[0x22]=__z("\235\218\220\222\255\212\204\213"),[0x23]="End",[0x24]=__z("\243\212\214\222"),[0x25]=__z("\247\222\221\207"),[0x26]="Up",
    [0x27]=__z("\233\210\220\211\207"),[0x28]=__z("\255\212\204\213"),[0x2D]=__z("\242\213\200\222\201\207"),[0x2E]=__z("\255\222\215\222\207\222"),[0xA0]=__z("\247\232\211\210\221\207"),
    [0xA1]=__z("\233\232\211\210\221\207"),[0xA2]=__z("\247\248\207\201\215"),[0xA3]=__z("\233\248\207\201\215"),[0xA4]=__z("\247\250\215\207"),[0xA5]=__z("\233\250\215\207"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\240\222\194\155") .. tostring(vk)) end

assert(Drawing and type(Drawing.new) == __z("\221\206\213\216\207\210\212\213"), __z("\255\201\218\204\210\213\220\155\215\210\217\201\218\201\194\155\201\222\202\206\210\201\222\223"))
assert(type(readfile) == __z("\221\206\213\216\207\210\212\213") and type(writefile) == __z("\221\206\213\216\207\210\212\213")
   and type(isfile) == __z("\221\206\213\216\207\210\212\213"), __z("\221\210\215\222\155\221\206\213\216\207\210\212\213\200\155\201\222\202\206\210\201\222\223"))

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ASCENDANT) == __z("\207\218\217\215\222") and type(_G.__ASCENDANT.stop) == __z("\221\206\213\216\207\210\212\213") then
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
    midnight = {label = __z("\246\210\223\213\210\220\211\207"), accent = __z("\142\141\131\216\221\221"),
        base = {9, 10, 13}, rail = {13, 15, 19}, surface = {19, 21, 27},
        raised = {26, 29, 37}, hover = {34, 38, 48}, hair = {34, 38, 48},
        hairHot = {54, 60, 74}, text = {238, 241, 247}, dim = {150, 158, 176},
        faint = {96, 104, 124}},
    ocean = {label = __z("\244\216\222\218\213"), accent = __z("\136\131\217\223\221\131"),
        base = {7, 12, 18}, rail = {10, 17, 25}, surface = {14, 23, 33},
        raised = {20, 32, 45}, hover = {27, 42, 58}, hair = {24, 38, 53},
        hairHot = {42, 62, 84}, text = {230, 242, 250}, dim = {138, 163, 184},
        faint = {86, 108, 128}},
    rose = {label = __z("\233\212\200\222"), accent = __z("\221\143\140\137\217\141"),
        base = {13, 8, 12}, rail = {18, 11, 16}, surface = {25, 15, 22},
        raised = {34, 21, 30}, hover = {44, 28, 39}, hair = {40, 25, 35},
        hairHot = {62, 40, 55}, text = {248, 235, 242}, dim = {184, 150, 168},
        faint = {124, 98, 112}},
    slate = {label = __z("\232\215\218\207\222"), accent = __z("\218\142\217\143\221\216"),
        base = {10, 11, 15}, rail = {14, 16, 21}, surface = {20, 23, 30},
        raised = {28, 32, 41}, hover = {37, 42, 54}, hair = {35, 40, 51},
        hairHot = {56, 63, 80}, text = {232, 236, 245}, dim = {148, 157, 178},
        faint = {94, 102, 122}},
    forest = {label = __z("\253\212\201\222\200\207"), accent = __z("\143\218\223\222\131\139"),
        base = {8, 12, 10}, rail = {11, 17, 14}, surface = {16, 24, 20},
        raised = {23, 34, 28}, hover = {31, 45, 38}, hair = {27, 40, 33},
        hairHot = {46, 66, 55}, text = {231, 245, 236}, dim = {146, 172, 156},
        faint = {92, 116, 100}},
    ember = {label = __z("\254\214\217\222\201"), accent = __z("\221\130\140\136\138\141"),
        base = {14, 10, 8}, rail = {19, 14, 11}, surface = {26, 19, 15},
        raised = {35, 26, 20}, hover = {46, 34, 26}, hair = {42, 30, 23},
        hairHot = {64, 46, 35}, text = {248, 239, 232}, dim = {186, 160, 142},
        faint = {126, 106, 92}},
}
local THEME_ORDER = {__z("\214\210\223\213\210\220\211\207"), __z("\212\216\222\218\213"), __z("\201\212\200\222"), __z("\200\215\218\207\222"), __z("\221\212\201\222\200\207"), __z("\222\214\217\222\201")}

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
applyTheme(__z("\214\210\223\213\210\220\211\207"))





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

local function trim(s) return (tostring(s or ""):match(__z("\229\158\200\145\147\149\150\146\158\200\145\159"))) end

local function heading(l)
    local h = l:match(__z("\229\158\200\145\158\224\158\200\145\147\149\150\146\158\200\145\158\230\158\200\145\159"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end

local function kv(l)
    if l:match(__z("\229\158\200\145\158\150\158\150")) then return nil end
    local k, v = l:match(__z("\229\158\200\145\147\224\229\134\230\150\146\158\200\145\134\158\200\145\147\149\150\146\158\200\145\159"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end

local function swapline(l)
    local w, o, t = l:match(__z("\229\158\200\145\147\224\229\199\230\150\146\158\200\145\199\158\200\145\147\224\229\133\230\150\146\158\200\145\133\158\200\145\147\149\150\146\158\200\145\159"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end

local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\232\207\218\201\207\210\213\220"), ok = true,
    tab = __z("\232\208\210\213\200"), mode = __z("\232\204\210\207\216\211"),
    weapon = nil, slotTab = "All",
    swapOwned = {},
    cosKind = __z("\204\201\218\203\200"), cosOwned = {},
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
    local sec = __z("\200\208\210\213\200")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\200\208\210\213\200") and swapline(l) then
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
    if type(raw) ~= __z("\200\207\201\210\213\220") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\200\208\210\213\200"), false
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
        if section == __z("\200\208\210\213\200") then
            at = 1
        else
            cur = __z("\200\208\210\213\200")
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
    local out, sec, last = {}, __z("\200\208\210\213\200"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\200\208\210\213\200") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\200\208\210\213\200") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\200\208\210\213\200"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\155\150\133\155") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\200\208\210\213\200") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\223\222\221\218\206\215\207") and low ~= __z("\200\207\218\213\223\218\201\223") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\221\210\213\210\200\211\222\201\200") or sec == __z("\216\211\218\201\214\200") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\216\211\218\201\214\200")) and (v:match(__z("\229\147\232\222\218\200\212\213\155\158\223\144\146\158\200")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\232\218\214\222\155\215\212\212\208\155\212\213\155\207\204\212\155\215\210\213\222\200\151\155\207\211\222\155\222\213\220\210\213\222\155\200\208\210\203\200\155\207\211\222\214\129\155") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\158\200\155\210\200\155\218\215\201\222\218\223\194\155\206\200\222\223\155\217\194\155\218\213\212\207\211\222\201\155\215\210\213\222"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\233\222\215\212\218\223\155\207\211\222\155\216\212\213\221\210\220\155\217\222\221\212\201\222\155\200\218\205\210\213\220"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\239\211\222\155\216\212\213\221\210\220\155\216\211\218\213\220\222\223\155\212\206\207\200\210\223\222\155\207\211\210\200\155\204\210\213\223\212\204\155\150\155\201\222\215\212\218\223\155\221\210\201\200\207"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\200\207\201\210\213\220") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\249\218\216\208\206\203\155\221\218\210\215\222\223\155\150\155\213\212\207\211\210\213\220\155\204\201\210\207\207\222\213"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\200\207\201\210\213\220") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\236\201\210\207\222\155\223\210\223\155\213\212\207\155\205\222\201\210\221\194\155\150\155\201\212\215\215\222\223\155\217\218\216\208"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\200\207\201\210\213\220") then return out end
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
    if type(body) ~= __z("\200\207\201\210\213\220") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\158\226\150\158\214\150\158\223\155\158\243\129\158\246"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\222\218\201\215\210\222\201"), text = body})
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

function H.loadoutPath(n) return LOADOUT .. tostring(n) .. __z("\149\215\206\218") end

function H.loadout(n)
    local ok, body = pcall(readfile, H.loadoutPath(n))
    if not ok or type(body) ~= __z("\200\207\201\210\213\220") or body == "" then return nil end
    local name = body:match("^%-%- loadout: ([^\r\n]*)")
    return {name = (name and name ~= "" and name) or (__z("\247\212\218\223\212\206\207\155") .. n),
            text = body:gsub("^%-%- loadout: [^\n]*\n", "")}
end

function H.saveLoadout(n, name, body)
    name = tostring(name or ""):gsub("[\r\n]", ""):sub(1, 24)
    if name == "" then name = __z("\247\212\218\223\212\206\207\155") .. n end
    local ok = pcall(writefile, H.loadoutPath(n), __z("\150\150\155\215\212\218\223\212\206\207\129\155") .. name .. "\n" .. body)
    if not ok or not H.loadout(n) then
        setStatus(false, __z("\248\212\206\215\223\155\213\212\207\155\200\218\205\222\155\215\212\218\223\212\206\207\155\158\223"), n)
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
    if type(base64encode) ~= __z("\221\206\213\216\207\210\212\213") then return nil end
    local out = {}
    for l in ((body or ""):gsub("\r", "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok, enc = pcall(base64encode, table.concat(out, "\n"))
    if not ok or type(enc) ~= __z("\200\207\201\210\213\220") then return nil end
    return __z("\233\232\248\138\129") .. enc
end

function H.decode(t)
    t = trim(t or "")
    local code = t:match(__z("\229\233\232\248\138\129\147\224\158\204\158\144\148\134\230\144\146\159"))
    if code then
        if type(base64decode) ~= __z("\221\206\213\216\207\210\212\213") then return nil end
        local ok, out = pcall(base64decode, code)
        return (ok and type(out) == __z("\200\207\201\210\213\220") and out ~= "") and out or nil
    end
    return t ~= "" and t or nil
end





local Cfg = {
    toggle = 0xA1, accent = __z("\142\141\131\216\221\221"), autoapply = true,
    safe = false, panic = nil, mouseOffset = 0,
    strictEngine = false, notify = true, images = true,
    theme = __z("\214\210\223\213\210\220\211\207"), customAccent = false,
}

local KNOWN_THEME = {}
for _, k in ipairs(THEME_ORDER) do KNOWN_THEME[k] = true end

local function loadSettings()
    if not isfile(SETTINGS) then return false end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= __z("\200\207\201\210\213\220") then return false end
    local function num(k, lo, hi)
        local v = tonumber(body:match(k .. __z("\158\200\145\134\158\200\145\147\158\150\132\158\223\144\146")))
        if v and v >= lo and v <= hi then return v end
    end
    local tk = num(__z("\207\212\220\220\215\222"), 0, 255)
    if tk and KEY_NAMES[tk] then Cfg.toggle = tk end
    local pk = num(__z("\203\218\213\210\216"), 0, 255)
    Cfg.panic = (pk and pk ~= 0 and KEY_NAMES[pk]) and pk or nil
    local mo = num(__z("\214\212\206\200\222\212\221\221\200\222\207"), -200, 200)
    if mo then Cfg.mouseOffset = mo end
    local th = body:match(__z("\207\211\222\214\222\158\200\145\134\158\200\145\147\158\218\144\146"))
    if th and KNOWN_THEME[th] then Cfg.theme = th end
    Cfg.customAccent = body:match(__z("\216\206\200\207\212\214\218\216\216\222\213\207\158\200\145\134\158\200\145\138")) == "1"
    local ac = body:match(__z("\218\216\216\222\213\207\158\200\145\134\158\200\145\147\158\195\158\195\158\195\158\195\158\195\158\195\146"))
    if ac then
        for _, a in ipairs(ACCENTS) do if a == ac then Cfg.accent = ac break end end
    end
    Cfg.autoapply    = body:match(__z("\218\206\207\212\218\203\203\215\194\158\200\145\134\158\200\145\138")) == "1"
    Cfg.safe         = body:match(__z("\200\218\221\222\158\200\145\134\158\200\145\138")) == "1"
    Cfg.strictEngine = body:match(__z("\200\207\201\210\216\207\222\213\220\210\213\222\158\200\145\134\158\200\145\138")) == "1"
    Cfg.notify       = body:match(__z("\213\212\207\210\221\194\158\200\145\134\158\200\145\139")) ~= "0"
    Cfg.images       = body:match(__z("\210\214\218\220\222\200\158\200\145\134\158\200\145\139")) ~= "0"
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
        if ok and type(body) == __z("\200\207\201\210\213\220") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\158\214\150\158\223\155\158\243\129\158\246\129\158\232"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        local from = math.max(1, #t - 299)
        writefile(CRUMB, table.concat(t, "\n", from) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\200\207\201\210\213\220") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\201\206\213\129\155\147\149\145\146\159"))
        if step == __z("\200\207\218\201\207") then
            started, last = true, nil
        elseif step == __z("\223\212\213\222") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\200\207\218\201\207\210\213\220")) or nil
end





local b32 = rawget(_G, __z("\217\210\207\136\137"))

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

local function hex8(n) return n and string.format(__z("\158\139\131\195"), n) or __z("\132\132\132\132\132\132\132\132") end

local function fetch(url)
    if type(httpget) == __z("\221\206\213\216\207\210\212\213") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\200\207\201\210\213\220") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\200\207\201\210\213\220") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\200\207\201\210\213\220") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\215\212\216\218\215\155") .. path end
    if Cfg.strictEngine then
        return nil, __z("\213\212\155\215\212\216\218\215\155\222\213\220\210\213\222\155\221\210\215\222\155\147\200\207\201\210\216\207\155\222\213\220\210\213\222\155\210\200\155\212\213\146")
    end
    for _, url in ipairs(ENGINE_URLS) do
        body = fetch(url)
        if body and #body > 1000 then break end
        body = nil
    end
    if not body then
        return nil, __z("\222\213\220\210\213\222\155\223\212\204\213\215\212\218\223\155\221\218\210\215\222\223\155\150\155\216\211\222\216\208\222\223\155") .. #ENGINE_URLS .. __z("\155\203\218\207\211\200")
    end
    local got = crc32(body)
    if not got then return body, __z("\222\213\220\210\213\222\151\155\216\201\216\155\206\213\218\205\218\210\215\218\217\215\222\155\212\213\155\207\211\210\200\155\222\195\222\216\206\207\212\201") end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, __z("\222\213\220\210\213\222\155\248\233\248\155\214\210\200\214\218\207\216\211\129\155\222\195\203\222\216\207\222\223\155") .. ENGINE_CRC .. __z("\151\155\220\212\207\155") .. got
        end
        return body, __z("\222\213\220\210\213\222\155") .. got
    end
    local pin = isfile(PINFILE) and readfile(PINFILE) or nil
    pin = type(pin) == __z("\200\207\201\210\213\220") and trim(pin):match(__z("\229\147\158\195\158\195\158\195\158\195\158\195\158\195\158\195\158\195\146")) or nil
    if not pin then
        pcall(writefile, PINFILE, got .. "\n")
        return body, __z("\222\213\220\210\213\222\155\203\210\213\213\222\223\155") .. got
    end
    if pin ~= got then
        return nil, __z("\222\213\220\210\213\222\155\248\233\248\155\216\211\218\213\220\222\223\129\155\203\210\213\213\222\223\155") .. pin .. __z("\151\155\220\212\207\155") .. got
    end
    return body, __z("\222\213\220\210\213\222\155\203\210\213\155") .. got
end

local function weaponsFolder()
    local lp = game:GetService(__z("\235\215\218\194\222\201\200")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\235\215\218\194\222\201\232\216\201\210\203\207\200"))
    local a = ps and ps:FindFirstChild(__z("\250\200\200\222\207\200"))
    local vm = a and a:FindFirstChild(__z("\237\210\222\204\246\212\223\222\215\200"))
    return vm and vm:FindFirstChild(__z("\236\222\218\203\212\213\200"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\200\207\201\210\213\220") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\213\206\214\217\222\201") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\210\223\215\222")}

local function applyConfig(panic)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\241\212\210\213\155\218\155\214\218\207\216\211\155\218\213\223\155\215\222\207\155\207\211\222\155\204\222\218\203\212\213\155\214\212\223\222\215\200\155\215\212\218\223"))
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\239\211\222\155\222\213\220\210\213\222\155\210\200\155\218\215\201\222\218\223\194\155\201\206\213\213\210\213\220"))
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
    _G.__RSC_NOTIFY_STYLE = __z("\217\212\207\211")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\150\150\155\203\218\213\210\216") or nil
    _G.__RSC_PROGRESS = {0, __z("\232\207\218\201\207\210\213\220")}

    Busy.on, Busy.stage = true, __z("\203\201\222\203\218\201\210\213\220")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\221\206\213\216\207\210\212\213") then
            Busy.stage = __z("\223\222\215\207\218\155\218\203\203\215\194")
            crumb(__z("\201\206\213\129\155\223\222\215\207\218\155\218\203\203\215\194"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\250\203\203\215\210\222\223\155\216\211\218\213\220\222\200"))
        end

        crumb(__z("\201\206\213\129\155\200\207\218\201\207"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\215\212\218\223\210\213\220\155\222\213\220\210\213\222")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\221\206\213\216\207\210\212\213") then
            error(__z("\248\212\206\215\223\155\213\212\207\155\216\212\214\203\210\215\222\155\207\211\222\155\222\213\220\210\213\222\129\155") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\222\213\220\210\213\222\155\201\206\213\213\210\213\220")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\232\222\201\205\222\201\155\216\211\218\213\220\222\223\155\204\211\210\215\222\155\218\203\203\215\194\210\213\220\155\150\155\201\206\213\155\210\207\155\218\220\218\210\213"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\207\218\217\215\222") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\207\218\217\215\222") and #probs or 0
                Busy.stage = __z("\223\212\213\222")
                crumb(__z("\201\206\213\129\155\223\212\213\222"))
                return string.format(__z("\250\203\203\215\210\222\223\155\147\158\200\146\158\200"), label, n > 0 and (", " .. n .. __z("\155\204\218\201\213\210\213\220\147\200\146")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\239\211\222\155\222\213\220\210\213\222\155\223\210\223\155\213\212\207\155\221\210\213\210\200\211\155\204\210\207\211\210\213\155\138\142\139\200"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        toast(tostring(note), "ok")
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\200\207\201\210\213\220") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\206\213\208\213\212\204\213")
        toast(__z("\250\203\203\215\194\155\221\218\210\215\222\223\155\218\207\155") .. stage, "bad")
        crumb(__z("\201\206\213\129\155\221\218\210\215\222\223\155\218\207\155") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\158\200\155\221\218\210\215\222\223\155\150\155\158\200"), stage, tostring(note):sub(1, 140))
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\243\207\207\203\232\222\201\205\210\216\222")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog()
    task.spawn(function()
        local body = fetch(SITE .. __z("\200\208\210\213\228\210\216\212\213\228\214\218\203\149\209\200\212\213"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\207\218\217\215\222") then
            setStatus(false, __z("\239\211\222\155\200\208\210\213\155\215\210\200\207\155\223\210\223\155\213\212\207\155\223\212\204\213\215\212\218\223"))
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\238\213\212\217\207\218\210\213\218\217\215\222") and type(list) == __z("\207\218\217\215\222") then
                local names = {}
                info[weapon] = {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\200\207\201\210\213\220") and skin ~= __z("\232\207\218\213\223\218\201\223") and skin ~= __z("\255\222\221\218\206\215\207") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\207\218\217\215\222") and type(d.src) == __z("\200\207\201\210\213\220") then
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
        setStatus(true, __z("\158\223\155\204\222\218\203\212\213\200\151\155\158\223\155\200\208\210\213\200"), #weapons, n)
    end)
end





local IMG = {data = {}, state = {}, queue = {}, running = false, decodeAt = 0,
             objects = {}, drawn = {}, order = {}}

local function imgPath(src)
    return CACHEDIR .. "/" .. tostring(src):gsub(__z("\224\229\158\204\158\150\228\158\149\230"), "_")
end

local function imgLoad(src)
    local cached = imgPath(src)
    if isfile(cached) then
        local ok, body = pcall(readfile, cached)
        if ok and type(body) == __z("\200\207\201\210\213\220") and #body > 64 then return body end
    end
    local body = fetch(src:find(__z("\229\211\207\207\203\200\132\129\148\148")) and src or (SITE .. src))
    if type(body) ~= __z("\200\207\201\210\213\220") or body:sub(2, 4) ~= "PNG" then return nil end
    pcall(writefile, cached, body)
    return body
end

local function imgRequest(src)
    local st = IMG.state[src]
    if st then return st end
    IMG.state[src] = __z("\202\206\222\206\222\223")
    IMG.queue[#IMG.queue + 1] = src
    if not IMG.running then
        IMG.running = true
        pcall(makefolder, CACHEDIR)
        task.spawn(function()
            while #IMG.queue > 0 and _G.__ASCENDANT_TOKEN == TOKEN do
                local s = table.remove(IMG.queue)
                local ok, body = pcall(imgLoad, s)
                IMG.data[s] = ok and body or nil
                IMG.state[s] = IMG.data[s] and "ok" or __z("\221\218\210\215\222\223")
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
        local obj = Drawing.new(__z("\242\214\218\220\222"))
        obj.Visible = false
        local ok = pcall(function() obj.Data = IMG.data[src] end)
        if not ok then
            pcall(function() obj:Remove() end)
            IMG.objects[key], IMG.state[src] = nil, __z("\221\218\210\215\222\223")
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
local KINDS = {sq = __z("\232\202\206\218\201\222"), tx = __z("\239\222\195\207"), ln = __z("\247\210\213\222")}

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
    place(o, c, __z("\235\212\200\210\207\210\212\213"), x, y)
    place(o, c, __z("\232\210\193\222"), w, h)
    put(o, c, __z("\248\212\215\212\201"), color or T.surface)
    put(o, c, __z("\253\210\215\215\222\223"), true)
    put(o, c, __z("\248\212\201\213\222\201"), radius or 0)
    put(o, c, __z("\239\201\218\213\200\203\218\201\222\213\216\194"), alpha or 1)
    put(o, c, __z("\225\242\213\223\222\195"), z or 1)
    put(o, c, __z("\237\210\200\210\217\215\222"), true)
end

local function stroke(x, y, w, h, color, z, radius, alpha)
    if w <= 0 or h <= 0 then return end
    local o, c = take("sq")
    place(o, c, __z("\235\212\200\210\207\210\212\213"), x, y)
    place(o, c, __z("\232\210\193\222"), w, h)
    put(o, c, __z("\248\212\215\212\201"), color or T.hair)
    put(o, c, __z("\253\210\215\215\222\223"), false)
    put(o, c, __z("\239\211\210\216\208\213\222\200\200"), 1)
    put(o, c, __z("\248\212\201\213\222\201"), radius or 0)
    put(o, c, __z("\239\201\218\213\200\203\218\201\222\213\216\194"), alpha or 1)
    put(o, c, __z("\225\242\213\223\222\195"), z or 1)
    put(o, c, __z("\237\210\200\210\217\215\222"), true)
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
    put(o, c, __z("\248\212\215\212\201"), color or T.hair)
    put(o, c, __z("\239\211\210\216\208\213\222\200\200"), thick or 1)
    put(o, c, __z("\239\201\218\213\200\203\218\201\222\213\216\194"), alpha or 1)
    put(o, c, __z("\225\242\213\223\222\195"), z or 5)
    put(o, c, __z("\237\210\200\210\217\215\222"), true)
end

local function text(s, x, y, color, size, z, bold, center)
    s = tostring(s or "")
    if s == "" then return end
    size = size or 12
    local o, c = take("tx")
    put(o, c, __z("\239\222\195\207"), s)
    put(o, c, __z("\232\210\193\222"), size)
    put(o, c, __z("\253\212\213\207"), bold and FONT_B or FONT)
    put(o, c, __z("\248\212\215\212\201"), color or T.text)
    put(o, c, __z("\225\242\213\223\222\195"), z or 5)
    put(o, c, __z("\248\222\213\207\222\201"), center and true or false)
    place(o, c, __z("\235\212\200\210\207\210\212\213"), math.floor(x), math.floor(y))
    put(o, c, __z("\237\210\200\210\217\215\222"), true)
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
            local ok, obj = pcall(Drawing.new, __z("\239\222\195\207"))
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
                if okB and type(w) == __z("\213\206\214\217\222\201") and w > 0 then return w end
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
        M.conn = game:GetService(__z("\238\200\222\201\242\213\203\206\207\232\222\201\205\210\216\222")).InputChanged:Connect(function(input)
            if tostring(input.UserInputType):match(__z("\246\212\206\200\222\236\211\222\222\215\159")) then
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
        pcall(function() mouse = game:GetService(__z("\235\215\218\194\222\201\200")).LocalPlayer:GetMouse() end)
    end
    local ok = pcall(function()
        M.x = mouse.X
        M.y = mouse.Y + Cfg.mouseOffset
    end)
    if not ok then M.x, M.y = -1, -1 end
    local active = true
    if type(isrbxactive) == __z("\221\206\213\216\207\210\212\213") then
        local okA, v = pcall(isrbxactive)
        active = okA and v ~= false
    end
    local down = false
    if active and type(ismouse1pressed) == __z("\221\206\213\216\207\210\212\213") then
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
for i = 0, 9  do TYPED[0x30 + i] = {tostring(i), (__z("\146\154\251\152\159\158\229\157\145\147")):sub(i + 1, i + 1)} end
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
    local hv = hover(__z("\217\207\213\129") .. id, on)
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
        local hv = hover(__z("\200\222\220\129") .. id .. ":" .. i, over(bx, y, each, h) and i ~= at)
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
        guarded(function() setMapping(__z("\200\208\210\213\200"), weapon, nil) end, weapon)
    else
        guarded(function() setMapping(__z("\200\208\210\213\200"), weapon, skin) end, skin)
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
                local hv = hover(__z("\207\210\215\222\129") .. id .. ":" .. tostring(it.name), over(tx, ty, TILE_W, TILE_H))
                local fill = sel and mix(T.raised, T.accent, 0.16) or mix(T.surface, T.raised, hv)
                card(tx, ty, TILE_W, TILE_H, 10, fill)
                if sel then stroke(tx, ty, TILE_W, TILE_H, mix(T.accent, T.raised, 0.35), 6, 10) end

                local ix, iy, iw, ih = tx + 10, ty + 10, TILE_W - 20, TILE_H - 52
                rect(ix, iy, iw, ih, T.base, 4, 7)
                if it.src then
                    imgDraw(it.src, ix, iy, iw, ih, 5, __z("\207\210\215\222\129") .. id .. ":" .. tostring(it.name), 7)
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
        text(__z("\245\212\207\211\210\213\220\155\211\222\201\222\155\194\222\207"), x + 4, y + 8, T.faint, 12, 5)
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
            if (SLOT_MAP[wp] or __z("\244\207\211\222\201")) == slot then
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
    local pick = seg(__z("\200\215\212\207"), x + 10, y + 10, leftW - 20, 28, tags, at, 10)
    if pick and slots[pick] ~= slots[at] then
        S.slotTab = slots[pick]
        resetScroll(__z("\204\222\218\203\212\213\200"))
    end

    textbox(__z("\204\222\218\203\212\213\232\222\218\201\216\211"), x + 10, y + 46, leftW - 20, 30, __z("\232\222\218\201\216\211\155\204\222\218\203\212\213\200"))
    local q = (S.inputs.weaponSearch or ""):lower()
    local list = {}
    for _, wp in ipairs(Cat.weapons) do
        if (S.slotTab == "All" or (SLOT_MAP[wp] or __z("\244\207\211\222\201")) == S.slotTab)
           and (q == "" or wp:lower():find(q, 1, true)) then
            local cur = (S.values.skins or {})[wp]
            list[#list + 1] = {
                name = wp,
                sub = cur or (swapCount(wp) > 0 and (swapCount(wp) .. __z("\155\200\204\218\203")) or nil),
                src = (cur and Cat.info[wp] and Cat.info[wp][cur] and Cat.info[wp][cur].src) or nil,
            }
        end
    end

    local ROW = 46
    local lx, ly = x + 8, y + 84
    local lw, lh = leftW - 16, h - 92
    local vis = math.max(1, math.floor(lh / ROW))
    local first = scroller(__z("\204\222\218\203\212\213\200"), lx, ly, lw - 8, lh, #list, vis)
    for i = first + 1, math.min(#list, first + vis) do
        local it = list[i]
        local ry = ly + (i - first - 1) * ROW
        if ry + ROW - 8 <= ly + lh then
            local sel = S.weapon == it.name
            local hv = hover(__z("\204\201\212\204\129") .. it.name, over(lx, ry, lw - 8, ROW - 8) and not sel)
            rect(lx, ry, lw - 8, ROW - 8, sel and T.raised or mix(T.surface, T.raised, hv * 0.7), 3, 8)
            if sel then rect(lx + 3, ry + 9, 2, ROW - 26, T.accent, 5, 1) end
            local bx, by, bs = lx + 10, ry + 5, ROW - 18
            rect(bx, by, bs, bs, T.base, 4, 6)
            if it.src then
                imgDraw(it.src, bx, by, bs, bs, 5, __z("\204\201\212\204\129") .. it.name, 6)
            end
            text(fit(it.name, lw - bs - 34, 12, sel), bx + bs + 11, ry + (it.sub and 4 or 9),
                sel and T.text or T.dim, 12, 5, sel)
            if it.sub then
                text(fit(it.sub, lw - bs - 34, 10), bx + bs + 11, ry + 20, sel and T.accent or T.faint, 10, 5)
            end
            if clicked(lx, ry, lw - 8, ROW - 8) then
                S.weapon = it.name
                resetScroll(__z("\200\208\210\213\200"))
            end
        end
    end
    if #list == 0 then
        text(Cat.loaded and __z("\245\212\155\204\222\218\203\212\213\155\214\218\207\216\211\222\200") or __z("\247\212\218\223\210\213\220\155\207\211\222\155\215\210\200\207"), lx + 6, ly + 10, T.faint, 12, 5)
    end

    card(rightX, y, rightW, h, 12, T.surface, T.hair)
    if not S.weapon then
        text(__z("\235\210\216\208\155\218\155\204\222\218\203\212\213\155\212\213\155\207\211\222\155\215\222\221\207"), rightX + 18, y + 20, T.dim, 12, 5)
        return
    end
    text(fit(S.weapon, rightW - 220, 17, true), rightX + 18, y + 14, T.text, 17, 6, true)
    textbox(__z("\200\208\210\213\232\222\218\201\216\211"), rightX + 18, y + 44, rightW - 36, 30, __z("\232\222\218\201\216\211\155\200\208\210\213\200"))
    local mp = seg(__z("\214\212\223\222"), rightX + 18, y + 82, 172, 28, {__z("\232\204\210\207\216\211"), __z("\232\204\218\203")}, S.mode == __z("\232\204\210\207\216\211") and 1 or 2, 11)
    if mp then
        S.mode = mp == 1 and __z("\232\204\210\207\216\211") or __z("\232\204\218\203")
        resetScroll(__z("\200\208\210\213\200"))
    end

    local names = Cat.skins[S.weapon] or {}
    local sq = (S.inputs.skinSearch or ""):lower()
    local items = {{name = __z("\255\222\221\218\206\215\207"), sub = __z("\220\218\214\222\156\200\155\212\204\213"), none = true}}
    for _, n in ipairs(names) do
        if sq == "" or n:lower():find(sq, 1, true) then
            local info = Cat.info[S.weapon] and Cat.info[S.weapon][n]
            items[#items + 1] = {name = n, src = info and info.src, sub = info and info.rarity}
        end
    end

    local gridY = y + 122
    local gridH = h - 176

    if S.mode == __z("\232\204\210\207\216\211") then
        local cur = (S.values.skins or {})[S.weapon]
        local hit = tileGrid(__z("\200\208\210\213\200"), rightX + 18, gridY, rightW - 36, gridH, items, function(it)
            if it.none then return cur == nil end
            return it.name == cur
        end)
        if hit then
            pickSkin(S.weapon, hit.none and nil or hit.name)
            setStatus(true, __z("\158\200\155\148\155\158\200"), S.weapon, hit.name)
        end
    else
        local owned = S.swapOwned[S.weapon]
        local target = owned and (S.swaps[S.weapon] or {})[owned]
        if owned then
            text(__z("\212\204\213\155") .. fit(owned, 150, 11) .. __z("\155\155\200\211\212\204\200\155\155") .. fit(target or __z("\213\212\207\211\210\213\220"), 150, 11),
                rightX + 200, y + 90, T.dim, 11, 5)
            if button(__z("\200\204\218\203\216\215\222\218\201"), rightX + rightW - 88, y + 82, 70, 28, __z("\216\215\222\218\201")) then
                guarded(function() setSwap(S.weapon, owned, nil) end, owned)
                setStatus(true, __z("\232\204\218\203\155\216\215\222\218\201\222\223"))
            end
        else
            text(__z("\203\210\216\208\155\207\211\222\155\200\208\210\213\155\194\212\206\155\212\204\213\155\221\210\201\200\207"), rightX + 200, y + 90, T.faint, 11, 5)
        end
        local hit = tileGrid(__z("\200\208\210\213\200"), rightX + 18, gridY, rightW - 36, gridH, items, function(it)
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
                    setStatus(true, __z("\226\212\206\155\212\204\213\155\158\200\155\150\155\213\212\204\155\203\210\216\208\155\207\211\222\155\215\212\212\208"), hit.name)
                end
            else
                guarded(function() setSwap(S.weapon, owned, hit.none and nil or hit.name) end, hit.name)
                setStatus(true, __z("\158\200\155\150\133\155\158\200"), owned, hit.name)
            end
        end
    end

    rect(rightX + 18, y + h - 30, 5, 5, T.accentDim, 6, 3)
    text(#names .. __z("\155\200\208\210\213\200"), rightX + 30, y + h - 33, T.faint, 10, 5)
end

local function pageCosmetics(x, y, w, h)
    local KINDS = {{__z("\204\201\218\203\200"),__z("\236\201\218\203\200")},{__z("\221\210\213\210\200\211\222\201\200"),__z("\253\210\213\210\200\211\222\201\200")},{__z("\216\211\218\201\214\200"),__z("\248\211\218\201\214\200")}}
    local ki = 1
    for i, k in ipairs(KINDS) do if k[1] == S.cosKind then ki = i end end
    local p = seg(__z("\216\212\200\208\210\213\223"), x, y, math.min(300, w), 30, {__z("\236\201\218\203\200"),__z("\253\210\213\210\200\211\222\201\200"),__z("\248\211\218\201\214\200")}, ki)
    if p and p ~= ki then
        S.cosKind = KINDS[p][1]
        resetScroll(__z("\216\212\200\244\204\213\222\223"))
        resetScroll(__z("\216\212\200\252\201\210\223"))
    end
    local kind = S.cosKind
    local values = S.values[kind] or {}
    local by, bh = y + 42, h - 42
    local lw = math.min(260, math.floor(w * 0.31))

    card(x, by, lw, bh, 12, T.surface, T.hair)
    label(__z("\194\212\206\155\212\204\213"), x + 14, by + 12, T.faint)
    textbox(__z("\216\212\200\244\204\213\222\223"), x + 12, by + 28, lw - 24, 30, __z("\232\222\218\201\216\211"))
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
    local first = scroller(__z("\216\212\200\244\204\213\222\223"), lx, ly, lwInner - 8, lh, #names, vis)
    for i = first + 1, math.min(#names, first + vis) do
        local n = names[i]
        local ry = ly + (i - first - 1) * ROW
        if ry + ROW - 8 <= ly + lh then
            local sel = S.cosOwned[kind] == n
            local hv = hover(__z("\216\212\200\201\212\204\129") .. n, over(lx, ry, lwInner - 8, ROW - 8) and not sel)
            rect(lx, ry, lwInner - 8, ROW - 8, sel and T.raised or mix(T.surface, T.raised, hv * 0.7), 3, 7)
            if sel then rect(lx + 3, ry + 7, 2, ROW - 22, T.accent, 5, 1) end
            text(fit(n, lwInner - 28, 12, sel), lx + 12, ry + 8, sel and T.text or T.dim, 12, 5, sel)
            if clicked(lx, ry, lwInner - 8, ROW - 8) then
                S.cosOwned[kind] = n
                resetScroll(__z("\216\212\200\252\201\210\223"))
            end
        end
    end
    if #names == 0 then
        text(__z("\245\212\207\211\210\213\220\155\200\222\207\155\194\222\207"), lx + 6, ly + 8, T.faint, 11, 5)
    end

    local rx = x + lw + GAP
    local rw = w - lw - GAP
    card(rx, by, rw, bh, 12, T.surface, T.hair)
    local owned = S.cosOwned[kind]
    if not owned then
        text(__z("\235\210\216\208\155\200\212\214\222\207\211\210\213\220\155\194\212\206\155\212\204\213\155\212\213\155\207\211\222\155\215\222\221\207"), rx + 18, by + 20, T.dim, 12, 5)
        return
    end
    text(fit(owned, rw - 36, 17, true), rx + 18, by + 14, T.text, 17, 6, true)
    text(__z("\215\212\212\208\200\155\215\210\208\222\155") .. tostring(values[owned] or __z("\213\212\207\211\210\213\220")), rx + 18, by + 38, T.dim, 11, 5)
    textbox(__z("\216\212\200\239\218\201\220\222\207"), rx + 18, by + 58, rw - 36, 30, __z("\232\222\218\201\216\211\155\215\212\212\208\200"))
    local tq = (S.inputs.cosTarget or ""):lower()
    local items = {{name = __z("\245\212\213\222"), none = true}}
    local pool = {}
    for name in pairs(seen) do
        if name ~= owned and (tq == "" or name:lower():find(tq, 1, true)) then
            pool[#pool + 1] = name
        end
    end
    table.sort(pool)
    for _, n in ipairs(pool) do items[#items + 1] = {name = n} end
    local hit = tileGrid(__z("\216\212\200\252\201\210\223"), rx + 18, by + 98, rw - 36, bh - 112, items, function(it)
        if it.none then return values[owned] == nil end
        return it.name == values[owned]
    end)
    if hit then
        pickCos(kind, owned, hit.none and nil or hit.name)
        setStatus(true, __z("\158\200\155\148\155\158\200"), kind, hit.name)
    end
end

local colorField

local EXTRAS = {
    {section = __z("\200\208\194\217\212\195"), key = __z("\235\201\222\200\222\207"), label = "Sky", kind = __z("\216\211\212\210\216\222"),
     values = {false,__z("\217\215\206\222"),__z("\200\203\218\216\222"),__z("\220\201\218\205\222\194\218\201\223"),__z("\200\206\223\223\222\213\155\223\222\218\207\211"),__z("\200\207\218\207\210\212\213"),__z("\204\222\200\207\212\204\213"),__z("\217\215\218\216\208"),__z("\220\201\218\194"),
               __z("\220\218\215\218\195\194"),__z("\218\206\201\212\201\218"),__z("\213\210\220\211\207"),__z("\213\212\201\207\211\222\201\213\155\215\210\220\211\207\200"),__z("\200\206\213\213\194\155\200\208\194"),__z("\214\210\213\222\216\201\218\221\207")}},
    {section = __z("\215\210\220\211\207\210\213\220"), key = __z("\235\201\222\200\222\207"), label = __z("\247\210\220\211\207\210\213\220"), kind = __z("\216\211\212\210\216\222"),
     values = {false,__z("\223\218\201\208"),__z("\214\218\207\216\211")}, labels = {__z("\220\218\214\222"),__z("\223\218\201\208"),__z("\214\218\207\216\211\155\200\208\194")}},
    {section = __z("\213\212\211\218\213\223\200"), key = "All", label = __z("\243\218\213\223\200"), kind = __z("\216\211\212\210\216\222"),
     values = {false,__z("\207\201\206\222")}, labels = {__z("\200\211\212\204\213"),__z("\211\210\223\223\222\213")}},
    {section = __z("\207\201\218\216\222\201\200"), key = __z("\248\212\215\212\201"), label = __z("\239\201\218\216\222\201\155\216\212\215\212\206\201"), kind = "hex"},
    {section = __z("\211\222\218\215\207\211\217\218\201"), key = __z("\232\207\194\215\222"), label = __z("\243\222\218\215\207\211\155\217\218\201"), kind = __z("\216\211\212\210\216\222"),
     values = {false,__z("\248\212\215\212\201"),__z("\233\218\210\213\217\212\204"),__z("\252\201\218\223\210\222\213\207"),__z("\243\222\218\215\207\211"),"Sky"},
     labels = {__z("\220\218\214\222"),__z("\216\212\215\212\206\201"),__z("\201\218\210\213\217\212\204"),__z("\220\201\218\223\210\222\213\207"),__z("\211\222\218\215\207\211"),"sky"}},
    {section = __z("\217\206\207\207\212\213\200"), key = __z("\252\201\222\222\213"), label = __z("\252\201\222\222\213\155\217\206\207\207\212\213\200"), kind = "hex"},
    {section = __z("\217\206\207\207\212\213\200"), key = __z("\249\215\206\222"), label = __z("\249\215\206\222\155\217\206\207\207\212\213\200"), kind = "hex"},
    {section = __z("\200\212\206\213\223\200"), key = "Hit", label = __z("\249\212\223\194\155\211\210\207\155\200\212\206\213\223"), kind = __z("\207\222\195\207")},
    {section = __z("\200\212\206\213\223\200"), key = __z("\248\201\210\207\210\216\218\215"), label = __z("\243\222\218\223\200\211\212\207\155\200\212\206\213\223"), kind = __z("\207\222\195\207")},
    {section = __z("\200\212\206\213\223\200"), key = __z("\240\210\215\215"), label = __z("\240\210\215\215\155\200\212\206\213\223"), kind = __z("\207\222\195\207")},
    {section = __z("\200\216\212\203\222"), key = __z("\248\215\222\218\201"), label = __z("\232\216\212\203\222\155\200\211\218\223\210\213\220"), kind = __z("\216\211\212\210\216\222"),
     values = {false,"on"}, labels = {__z("\220\218\214\222\156\200"),__z("\201\222\214\212\205\222\223")}},
}

local function pageExtras(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\207\206\213\210\213\220"), x + 18, y + 14, T.faint)
    text(__z("\254\218\216\211\155\201\212\204\155\204\201\210\207\222\200\155\212\213\222\155\215\210\213\222\155\210\213\207\212\155\210\207\200\155\212\204\213\155\200\222\216\207\210\212\213"), x + 18, y + 30, T.dim, 11, 5)
    local rowH = 52
    local lx, ly = x + 10, y + 54
    local lw, lh = w - 20, h - 64
    local vis = math.max(1, math.floor(lh / rowH))
    local first = scroller(__z("\222\195\207\201\218\200"), lx, ly, lw - 10, lh, #EXTRAS, vis)
    for i = first + 1, math.min(#EXTRAS, first + vis) do
        local e = EXTRAS[i]
        local ry = ly + (i - first - 1) * rowH
        if ry + rowH - 8 <= ly + lh then
            local hv = hover(__z("\222\195\207\201\218\129") .. i, over(lx, ry, lw - 10, rowH - 8))
            rect(lx, ry, lw - 10, rowH - 8, mix(T.surface, T.raised, hv * 0.55), 3, 8)
            text(e.label, lx + 14, ry + 9, T.text, 12, 5)
            local cur = (S.values[e.section] or {})[e.key]
            text(cur or __z("\213\212\207\155\200\222\207"), lx + 14, ry + 26, cur and T.dim or T.faint, 10, 5)

            if e.kind == __z("\216\211\212\210\216\222") then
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
                colorField(__z("\211\222\195\216\221") .. i, x + w - 302, ry + 8, 276, cur, function(v)
                    guarded(function() setMapping(e.section, e.key, v) end, v)
                    setStatus(true, __z("\158\200\155\200\222\207\155\207\212\155\152\158\200"), e.label, v)
                end)
            else
                textbox(__z("\207\195\207\228") .. i, x + w - 302, ry + 8, 152, 30, __z("\218\200\200\222\207\155\210\223"))
                if button(__z("\207\195\207\217") .. i, x + w - 142, ry + 8, 116, 30, "Set") then
                    local v = trim(S.inputs[__z("\207\195\207\228") .. i] or ""):gsub("%D", "")
                    if v ~= "" then
                        guarded(function() setMapping(e.section, e.key, v) end, v)
                        setStatus(true, __z("\158\200\155\200\222\207"), e.label)
                    else
                        setStatus(false, __z("\239\211\218\207\155\213\222\222\223\200\155\218\213\155\218\200\200\222\207\155\210\223"))
                    end
                end
            end
        end
    end
end

local function pageLibrary(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\214\218\213\218\220\222"), x + 18, y + 14, T.faint)
    local view = H.view(S.base or "", S.readable and text() or (S.base or ""))
    text(string.format(__z("\158\223\155\218\223\223\222\223\151\155\158\223\155\201\222\214\212\205\222\223\155\200\210\213\216\222\155\207\211\222\155\215\218\200\207\155\200\218\205\222"), #view.added, #view.removed),
        x + 18, y + 30, T.dim, 11, 5)

    local cy = y + 54
    local bw = math.floor((w - 36 - 24) / 4)
    local bx = x + 18
    if button("cp", bx, cy, bw, 32, __z("\248\212\203\194\155\216\212\213\221\210\220")) then
        local ok = type(setclipboard) == __z("\221\206\213\216\207\210\212\213") and pcall(setclipboard, S.base or "")
        setStatus(ok, ok and __z("\248\212\213\221\210\220\155\216\212\203\210\222\223") or __z("\248\215\210\203\217\212\218\201\223\155\206\213\218\205\218\210\215\218\217\215\222"))
    end
    if button("cc", bx + bw + 8, cy, bw, 32, __z("\248\212\203\194\155\216\212\223\222")) then
        local code = H.code(S.base or "")
        if not code then
            setStatus(false, __z("\217\218\200\222\141\143\155\210\200\155\213\212\207\155\218\205\218\210\215\218\217\215\222\155\211\222\201\222"))
        else
            local ok = type(setclipboard) == __z("\221\206\213\216\207\210\212\213") and pcall(setclipboard, code)
            setStatus(ok, ok and __z("\232\211\218\201\222\155\216\212\223\222\155\216\212\203\210\222\223") or __z("\248\215\210\203\217\212\218\201\223\155\206\213\218\205\218\210\215\218\217\215\222"))
        end
    end
    if button("imp", bx + (bw + 8) * 2, cy, bw, 32, __z("\242\214\203\212\201\207")) then
        local ok, body = pcall(readfile, __z("\201\210\205\218\215\200\228\210\214\203\212\201\207\149\207\195\207"))
        local t = ok and H.decode(body) or nil
        if not t then
            setStatus(false, __z("\235\206\207\155\218\155\216\212\213\221\210\220\155\212\201\155\218\213\155\233\232\248\138\155\216\212\223\222\155\210\213\155\201\210\205\218\215\200\228\210\214\203\212\201\207\149\207\195\207"))
        elseif S.dirty then
            setStatus(false, __z("\232\218\205\222\155\212\201\155\223\210\200\216\218\201\223\155\194\212\206\201\155\216\211\218\213\220\222\200\155\221\210\201\200\207"))
        else
            history_push(S.base or "")
            if pcall(writefile, FILE, t) then
                loadConfig()
                setStatus(true, __z("\242\214\203\212\201\207\222\223\155\150\155\207\211\222\155\212\215\223\155\216\212\213\221\210\220\155\210\200\155\210\213\155\207\211\222\155\211\210\200\207\212\201\194"))
            else
                setStatus(false, __z("\242\214\203\212\201\207\155\204\201\210\207\222\155\221\218\210\215\222\223"))
            end
        end
    end
    if button("sn", bx + (bw + 8) * 3, cy, bw, 32, __z("\232\218\205\222\155\213\212\204")) then
        if saveConfig() then setStatus(true, __z("\232\218\205\222\223\155\150\155\203\201\222\200\200\155\250\203\203\215\194")); toast(__z("\248\212\213\221\210\220\155\204\201\210\207\207\222\213")) end
    end

    cy = cy + 50
    label(__z("\215\212\218\223\212\206\207\200"), x + 18, cy, T.faint)
    cy = cy + 18
    local lw = math.floor((w - 36 - (LOADOUTS - 1) * 8) / LOADOUTS)
    local list = H.loadouts()
    for n = 1, LOADOUTS do
        local sx = x + 18 + (n - 1) * (lw + 8)
        local slot = list[n]
        card(sx, cy, lw, 62, 9, T.raised, T.hair)
        text(fit(slot and slot.name or (__z("\254\214\203\207\194\155") .. n), lw - 16, 11, slot and true or false),
            sx + 9, cy + 9, slot and T.text or T.faint, 11, 5, slot ~= false)
        local half = math.floor((lw - 22) / 2)
        if button("ls" .. n, sx + 9, cy + 30, half, 24, __z("\232\218\205\222")) then
            local name = H.saveLoadout(n, slot and slot.name or nil, S.base or "")
            setStatus(name ~= nil, name and (__z("\232\218\205\222\223\155\218\200\155") .. name) or __z("\247\212\218\223\212\206\207\155\200\218\205\222\155\221\218\210\215\222\223"))
        end
        if button("lu" .. n, sx + 13 + half, cy + 30, half, 24, "Use", false, not slot) then
            if S.dirty then
                setStatus(false, __z("\232\218\205\222\155\212\201\155\223\210\200\216\218\201\223\155\194\212\206\201\155\216\211\218\213\220\222\200\155\221\210\201\200\207"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, slot.text)
                loadConfig()
                setStatus(true, __z("\232\204\210\207\216\211\222\223\155\207\212\155\158\200\155\150\155\203\201\222\200\200\155\250\203\203\215\194"), slot.name)
            end
        end
    end

    cy = cy + 78
    label(__z("\211\210\200\207\212\201\194"), x + 18, cy, T.faint)
    cy = cy + 18
    local shown = 0
    for _, e in ipairs(view.list) do
        if cy + 34 > y + h - 10 or shown >= 4 then break end
        rect(x + 18, cy, w - 36, 30, T.raised, 3, 7)
        text(e.stamp, x + 30, cy + 9, T.dim, 11, 5)
        text((e.changes or 0) .. __z("\155\215\210\213\222\200\155\223\210\221\221\222\201"), x + 180, cy + 9, T.faint, 11, 5)
        if button("hb" .. shown, x + w - 130, cy + 3, 104, 24, __z("\235\206\207\155\217\218\216\208")) then
            if S.dirty then
                setStatus(false, __z("\232\218\205\222\155\212\201\155\223\210\200\216\218\201\223\155\194\212\206\201\155\216\211\218\213\220\222\200\155\221\210\201\200\207"))
            else
                history_push(S.base or "")
                pcall(writefile, FILE, e.text)
                loadConfig()
                setStatus(true, __z("\233\222\200\207\212\201\222\223\155\150\155\203\201\222\200\200\155\250\203\203\215\194"))
            end
        end
        cy = cy + 34
        shown = shown + 1
    end
    if #view.list == 0 then
        text(__z("\245\212\207\211\210\213\220\155\194\222\207\155\150\155\210\207\155\221\210\215\215\200\155\218\200\155\194\212\206\155\200\218\205\222"), x + 30, cy + 9, T.faint, 11, 5)
    end
end

local BIND, BIND_HELD = nil, {}

local function pageSettings(x, y, w, h)
    card(x, y, w, h, 12, T.surface, T.hair)
    label(__z("\200\194\200\207\222\214"), x + 18, y + 14, T.faint)
    local leftX = x + 18
    local rightEdge = x + w - 18
    local cy = y + 40
    local function row(title, hint)
        text(title, leftX, cy + 6, T.text, 12, 5, true)
        text(fit(hint, rightEdge - leftX - 200, 10), leftX, cy + 23, T.faint, 10, 5)
    end
    local function advance() cy = cy + 46 end

    row(__z("\232\211\212\204\155\148\155\211\210\223\222\155\208\222\194"), BIND == __z("\207\212\220\220\215\222") and __z("\203\201\222\200\200\155\207\211\222\155\208\222\194\155\213\212\204\151\155\254\200\216\155\216\218\213\216\222\215\200") or __z("\216\215\210\216\208\151\155\207\211\222\213\155\203\201\222\200\200\155\218\155\208\222\194"))
    if button("k1", rightEdge - 172, cy, 172, 30, BIND == __z("\207\212\220\220\215\222") and __z("\235\201\222\200\200\155\218\155\208\222\194\149\149\149") or keyName(Cfg.toggle), BIND == __z("\207\212\220\220\215\222")) then
        BIND, BIND_HELD = __z("\207\212\220\220\215\222"), {}
    end
    advance()

    row(__z("\235\218\213\210\216\155\208\222\194"), __z("\201\206\213\200\155\207\211\222\155\222\213\220\210\213\222\155\212\213\155\218\213\155\222\214\203\207\194\155\216\212\213\221\210\220"))
    if button("k2", rightEdge - 172, cy, Cfg.panic and 90 or 172, 30,
        BIND == __z("\203\218\213\210\216") and __z("\235\201\222\200\200\155\218\155\208\222\194\149\149\149") or (Cfg.panic and keyName(Cfg.panic) or __z("\245\212\207\155\200\222\207")), BIND == __z("\203\218\213\210\216")) then
        BIND, BIND_HELD = __z("\203\218\213\210\216"), {}
    end
    if Cfg.panic and button("k2c", rightEdge - 74, cy, 74, 30, __z("\248\215\222\218\201")) then
        Cfg.panic = nil
        saveSettings()
    end
    advance()

    row(__z("\250\206\207\212\150\218\203\203\215\194\155\212\213\155\209\212\210\213"), __z("\201\206\213\200\155\212\213\216\222\155\203\222\201\155\200\222\201\205\222\201\155\204\211\222\213\155\207\211\222\155\204\222\218\203\212\213\155\221\212\215\223\222\201\155\210\200\155\201\222\218\223\194"))
    local a = seg("s1", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.autoapply and 2 or 1)
    if a then Cfg.autoapply = a == 2; saveSettings() end
    advance()

    row(__z("\232\218\221\222\155\214\212\223\222"), __z("\200\208\210\213\200\151\155\204\201\218\203\200\151\155\221\210\213\210\200\211\222\201\200\155\218\213\223\155\216\211\218\201\214\200\155\212\213\215\194"))
    local s2 = seg("s2", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.safe and 2 or 1)
    if s2 then Cfg.safe = s2 == 2; saveSettings() end
    advance()

    row(__z("\232\207\201\210\216\207\155\222\213\220\210\213\222"), __z("\215\212\216\218\215\155\222\213\220\210\213\222\155\221\210\215\222\155\212\213\215\194\151\155\213\222\205\222\201\155\223\212\204\213\215\212\218\223\200"))
    local s3 = seg("s3", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.strictEngine and 2 or 1)
    if s3 then Cfg.strictEngine = s3 == 2; saveSettings() end
    advance()

    row(__z("\232\208\210\213\155\203\210\216\207\206\201\222\200"), __z("\212\221\221\155\200\218\205\222\200\155\217\218\213\223\204\210\223\207\211\155\218\213\223\155\214\222\214\212\201\194"))
    local s4 = seg("s4", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.images and 2 or 1)
    if s4 then Cfg.images = s4 == 2; saveSettings() end
    advance()

    row(__z("\245\212\207\210\221\210\216\218\207\210\212\213\200"), __z("\207\211\222\155\222\213\220\210\213\222\156\200\155\203\212\203\206\203\200"))
    local s5 = seg("s5", rightEdge - 144, cy, 144, 30, {"Off","On"}, Cfg.notify and 2 or 1)
    if s5 then Cfg.notify = s5 == 2; saveSettings() end
    advance()

    row(__z("\239\211\222\214\222"), __z("\207\211\222\155\204\211\212\215\222\155\204\210\213\223\212\204\129\155\200\206\201\221\218\216\222\200\151\155\217\212\201\223\222\201\200\155\218\213\223\155\207\194\203\222"))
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
            toast(__z("\239\211\222\214\222\129\155") .. th.label)
        end
    end
    advance()

    row(__z("\250\216\216\222\213\207"), Cfg.customAccent and __z("\194\212\206\201\155\212\204\213\155\216\212\215\212\206\201\155\147\212\205\222\201\201\210\223\222\200\155\207\211\222\155\207\211\222\214\222\146") or __z("\207\211\222\155\207\211\222\214\222\156\200\155\216\212\215\212\206\201"))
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

    row(__z("\247\210\200\207\200"), __z("\223\212\204\213\215\212\218\223\155\207\211\222\155\204\222\218\203\212\213\155\218\213\223\155\200\208\210\213\155\215\210\200\207\155\218\220\218\210\213"))
    if button("rl", rightEdge - 172, cy, 172, 30, __z("\233\222\215\212\218\223\155\215\210\200\207\200")) then loadCatalog() end
    advance()

    local crashed = crashedStep()
    row(__z("\248\201\218\200\211\155\207\201\218\210\215"), crashed and (__z("\215\218\200\207\155\201\206\213\155\200\207\212\203\203\222\223\155\218\207\155") .. crashed) or __z("\207\211\222\155\215\218\200\207\155\201\206\213\155\221\210\213\210\200\211\222\223"))
    if button("ct", rightEdge - 172, cy, 172, 30, __z("\248\215\222\218\201\155\207\201\218\210\215")) then
        pcall(writefile, CRUMB, "")
        setStatus(true, __z("\248\201\218\200\211\155\207\201\218\210\215\155\216\215\222\218\201\222\223"))
    end
    advance()

    row(__z("\248\215\212\200\222"), __z("\206\213\215\212\218\223\200\155\207\211\222\155\200\216\201\210\203\207\155\216\212\214\203\215\222\207\222\215\194"))
    if button("un", rightEdge - 172, cy, 172, 30, __z("\238\213\215\212\218\223")) then S.closeRequested = true end
end





local PAGES = {
    Skins = {pageSkins, __z("\232\208\210\213\200"), __z("\235\210\216\208\155\218\155\215\212\212\208\155\221\212\201\155\222\218\216\211\155\204\222\218\203\212\213")},
    Cosmetics = {pageCosmetics, __z("\248\212\200\214\222\207\210\216\200"), __z("\236\201\218\203\200\151\155\221\210\213\210\200\211\222\201\200\155\218\213\223\155\216\211\218\201\214\200")},
    Extras = {pageExtras, __z("\254\195\207\201\218\200"), __z("\232\208\194\151\155\215\210\220\211\207\210\213\220\151\155\200\212\206\213\223\200\155\218\213\223\155\222\221\221\222\216\207\200")},
    Library = {pageLibrary, __z("\247\210\217\201\218\201\194"), __z("\249\218\216\208\206\203\200\151\155\215\212\218\223\212\206\207\200\155\218\213\223\155\200\211\218\201\222\155\216\212\223\222\200")},
    Settings = {pageSettings, __z("\232\222\207\207\210\213\220\200"), __z("\240\222\194\200\151\155\222\213\220\210\213\222\155\218\213\223\155\210\213\207\222\201\221\218\216\222")},
}
local NAV = {
    {label = __z("\248\212\215\215\222\216\207\210\212\213"), items = {__z("\232\208\210\213\200"), __z("\248\212\200\214\222\207\210\216\200")}},
    {label = __z("\239\206\213\210\213\220"),     items = {__z("\254\195\207\201\218\200")}},
    {label = __z("\246\218\213\218\220\222"),     items = {__z("\247\210\217\201\218\201\194"), __z("\232\222\207\207\210\213\220\200")}},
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
                if which == __z("\203\218\213\210\216") then Cfg.panic = vk else Cfg.toggle = vk end
                saveSettings()
                setStatus(true, __z("\158\200\155\217\212\206\213\223\155\207\212\155\158\200"),
                    which == __z("\203\218\213\210\216") and __z("\235\218\213\210\216\155\208\222\194") or __z("\232\211\212\204\148\211\210\223\222\155\208\222\194"), keyName(vk))
            end
            keys[vk] = true
            return
        end
        if not down then BIND_HELD[vk] = nil end
    end
end

local function drawClose(x, y)
    local w, h = 28, 24
    local hv = hover(__z("\216\215\212\200\222"), over(x, y, w, h), 22)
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
            rect(x, y, 3, th, t.kind == "bad" and T.bad or (t.kind == __z("\204\218\201\213") and T.warn or T.good), 41, 2, a)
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
    text("#" .. tostring(hex or __z("\150\150\150\150\150\150")), x + 30, y + 9, T.dim, 11, 5)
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

    if button(__z("\216\221\212\208\129") .. id, px + 10, py + 148, 104, 26, "Use", true) then
        if S.picker.onPick then S.picker.onPick(hexNow) end
        S.picker = nil
    end
    if button(__z("\216\221\213\212\129") .. id, px + 122, py + 148, 104, 26, __z("\248\218\213\216\222\215")) then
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
    text(__z("\250\232\248\254\245\255\250\245\239"), x + 32, y + 15, T.text, 14, 6, true)
    text("v" .. VERSION, x + 32 + measure(__z("\250\232\248\254\245\255\250\245\239"), 14, true) + 10, y + 18, T.faint, 10, 6)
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
            local hv = hover(__z("\213\218\205\129") .. key, over(x + 8, ny, RAIL_W - 16, 32) and not sel)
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
        text(__z("\235\218\220\222\155\222\201\201\212\201\129\155") .. PAGE_ERR, cx + 26, bodyY + 8, T.bad, 11, 9)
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

    if button(__z("\200\218\205\222"), saveX, fy + 14, saveW, 30, __z("\232\218\205\222"), false, not S.dirty) then
        if saveConfig() then setStatus(true, __z("\232\218\205\222\223\155\150\155\203\201\222\200\200\155\250\203\203\215\194")); toast(__z("\248\212\213\221\210\220\155\204\201\210\207\207\222\213")) end
    end
    if button(__z("\218\203\203\215\194"), applyX, fy + 14, applyW, 30, Busy.on and __z("\236\212\201\208\210\213\220") or __z("\250\203\203\215\194"), true, Busy.on) then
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
        if type(setrobloxinput) == __z("\221\206\213\216\207\210\212\213") then pcall(setrobloxinput, true) end
    end
end

local function stop()
    ALIVE = false
    if M.conn then pcall(function() M.conn:Disconnect() end) end
    pcall(wipe)
    releaseGrab()
    if type(setrobloxinput) == __z("\221\206\213\216\207\210\212\213") then pcall(setrobloxinput, true) end
    if _G.__ASCENDANT_TOKEN == TOKEN then _G.__ASCENDANT_TOKEN = nil end
    print(__z("\224\250\232\248\254\245\255\250\245\239\230\155\206\213\215\212\218\223\222\223"))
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
        if type(setrobloxinput) == __z("\221\206\213\216\207\210\212\213") then pcall(setrobloxinput, not grab) end
    end
end

local function autoReady()
    local cur = isfile(FILE) and readfile(FILE) or nil
    if type(cur) ~= __z("\200\207\201\210\213\220") or cur:find("%S") == nil then return false end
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
            print(__z("\224\250\232\248\254\245\255\250\245\239\230\155\245\212\207\155\233\242\237\250\247\232\155\150\155\204\210\213\223\212\204\155\200\207\218\194\200\155\212\221\221"))
            break
        end
        local ok, err = pcall(frame)
        if not ok then
            local msg = tostring(err)
            if msg ~= S.lastErr then
                S.lastErr = msg
                setStatus(false, __z("\238\242\129\155\158\200"), msg:sub(1, 130))
                print(__z("\224\250\232\248\254\245\255\250\245\239\230\155\238\242\129\155") .. msg)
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

setStatus(true, __z("\233\222\218\223\194\155\150\155\158\223\155\216\212\213\221\210\220\155\215\210\213\222\200"), #S.lines)
loadCatalog()
autoLoop()

print(__z("\224\250\232\248\254\245\255\250\245\239\155") .. VERSION .. __z("\230\155\201\222\218\223\194\155\150\155") .. keyName(Cfg.toggle) .. __z("\155\207\212\220\220\215\222\200\155\207\211\222\155\204\210\213\223\212\204"))
