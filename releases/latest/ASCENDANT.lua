-- built 2026-11-29 01:22 | key 177
__Q=177
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end












local VERSION   = __z("\131\159\129\159\129")
local FILE      = __z("\195\216\199\208\221\194\238\210\222\223\215\216\214\159\221\196\208")
local BACKUP    = __z("\195\216\199\208\221\194\238\210\222\223\215\216\214\159\211\208\210\218\196\193\159\221\196\208")
local SETTINGS  = __z("\208\194\210\212\223\213\208\223\197\238\194\212\197\197\216\223\214\194\159\197\201\197")
local HISTORY   = __z("\208\194\210\212\223\213\208\223\197\238\217\216\194\197\222\195\200\159\197\201\197")
local CRUMB     = __z("\208\194\210\212\223\213\208\223\197\238\210\195\208\194\217\159\197\201\197")
local PINFILE   = __z("\208\194\210\212\223\213\208\223\197\238\212\223\214\216\223\212\238\193\216\223\159\197\201\197")
local IMGDIR    = __z("\208\194\210\212\223\213\208\223\197\238\216\220\214")
local RIVALS_ID = 6035872082

local UI_URLS = {
    __z("\217\197\197\193\194\139\158\158\195\208\198\159\214\216\197\217\196\211\196\194\212\195\210\222\223\197\212\223\197\159\210\222\220\158\250\223\196\221\221\233\245\214\197\158\254\195\199\216\222\223\156\228\248\156\253\216\211\195\208\195\200\158\220\208\216\223\158\194\222\196\195\210\212\159\221\196\208\196"),
    __z("\217\197\197\193\194\139\158\158\195\208\198\159\214\216\197\217\196\211\196\194\212\195\210\222\223\197\212\223\197\159\210\222\220\158\250\223\196\221\221\233\245\214\197\158\254\195\199\216\222\223\156\228\248\156\253\216\211\195\208\195\200\158\220\208\216\223\158\220\208\216\223\159\221\196\208"),
}

local ENGINE_FILES = {
    __z("\227\216\199\208\221\194\226\218\216\223\226\198\208\193\193\212\195\159\221\196\208"),
    __z("\198\222\195\218\194\193\208\210\212\158\227\216\199\208\221\194\226\218\216\223\226\198\208\193\193\212\195\159\221\196\208"),
    __z("\194\210\195\216\193\197\194\158\227\216\199\208\221\194\226\218\216\223\226\198\208\193\193\212\195\159\221\196\208"),
}
local ENGINE_URLS = {
    __z("\217\197\197\193\194\139\158\158\195\208\198\159\214\216\197\217\196\211\196\194\212\195\210\222\223\197\212\223\197\159\210\222\220\158\221\200\195\222\201\201\134\128\129\156\210\220\200\218\158\240\226\242\244\255\245\240\255\229\158\220\208\216\223\158\212\223\214\216\223\212\158\220\208\216\223\159\221\196\208"),
    __z("\217\197\197\193\194\139\158\158\195\208\198\159\214\216\197\217\196\211\196\194\212\195\210\222\223\197\212\223\197\159\210\222\220\158\221\200\195\222\201\201\134\128\129\156\210\220\200\218\158\225\227\248\226\252\156\227\248\231\240\253\226\158\220\208\216\223\158\212\223\214\216\223\212\158\220\208\216\223\159\221\196\208"),
}
local ENGINE_CRC = __z("\135\133\130\131\211\131\215\128")
local SITE       = __z("\217\197\197\193\194\139\158\158\220\208\195\197\216\223\216\218\208\198\194\159\214\216\197\217\196\211\159\216\222\158\195\216\199\208\221\194\156\194\218\216\223\194\158")

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\240\194\194\208\196\221\197\145\227\216\215\221\212"),"Bow",__z("\243\196\195\194\197\145\227\216\215\221\212"),__z("\242\195\222\194\194\211\222\198"),__z("\245\216\194\197\222\195\197\216\222\223"),__z("\244\223\212\195\214\200\145\227\216\215\221\212"),__z("\247\221\208\220\212\197\217\195\222\198\212\195"),
        __z("\246\195\212\223\208\213\212\145\253\208\196\223\210\217\212\195"),__z("\246\196\223\211\221\208\213\212"),__z("\252\216\223\216\214\196\223"),__z("\225\208\216\223\197\211\208\221\221\145\246\196\223"),__z("\225\212\195\220\208\215\195\222\194\197"),"RPG",__z("\226\217\222\197\214\196\223"),__z("\226\223\216\193\212\195"),__z("\230\216\221\213\210\208\197")},
    Secondary = {__z("\245\208\214\214\212\195\194"),__z("\244\223\212\195\214\200\145\225\216\194\197\222\221\194"),__z("\244\201\222\214\196\223"),__z("\247\221\208\195\212\145\246\196\223"),__z("\249\208\223\213\214\196\223"),__z("\227\212\199\222\221\199\212\195"),__z("\226\217\222\195\197\200"),__z("\226\221\216\223\214\194\217\222\197"),
        __z("\226\193\195\208\200"),"Uzi",__z("\230\208\195\193\212\195")},
    Melee = {__z("\243\208\197\197\221\212\145\240\201\212"),__z("\242\217\208\216\223\194\208\198"),__z("\247\216\194\197\194"),__z("\250\208\197\208\223\208"),__z("\250\223\216\215\212"),__z("\252\208\196\221"),__z("\227\216\222\197\145\226\217\216\212\221\213"),__z("\226\210\200\197\217\212"),__z("\226\193\212\208\195"),__z("\229\195\222\198\212\221")},
    Utility = {__z("\247\221\208\194\217\211\208\223\214"),__z("\247\195\212\212\203\212\145\227\208\200"),__z("\246\195\208\193\193\221\212\195"),__z("\246\195\212\223\208\213\212"),__z("\251\196\220\193\145\225\208\213"),__z("\252\212\213\218\216\197"),__z("\252\222\221\222\197\222\199"),__z("\226\208\197\210\217\212\221"),
        __z("\226\220\222\218\212\145\246\195\212\223\208\213\212"),__z("\226\196\211\194\193\208\210\212\145\229\195\216\193\220\216\223\212"),__z("\230\208\195\145\249\222\195\223"),__z("\230\208\195\193\194\197\222\223\212")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER = {__z("\225\195\216\220\208\195\200"),__z("\226\212\210\222\223\213\208\195\200"),__z("\252\212\221\212\212"),__z("\228\197\216\221\216\197\200"),__z("\254\197\217\212\195")}

local KEY_NAMES = {
    [0x08]=__z("\243\208\210\218\194\193\208\210\212"),[0x09]="Tab",[0x0D]=__z("\244\223\197\212\195"),[0x14]=__z("\242\208\193\194\253\222\210\218"),[0x20]=__z("\226\193\208\210\212"),
    [0x21]=__z("\225\208\214\212\228\193"),[0x22]=__z("\225\208\214\212\245\222\198\223"),[0x23]="End",[0x24]=__z("\249\222\220\212"),[0x25]=__z("\253\212\215\197"),[0x26]="Up",
    [0x27]=__z("\227\216\214\217\197"),[0x28]=__z("\245\222\198\223"),[0x2D]=__z("\248\223\194\212\195\197"),[0x2E]=__z("\245\212\221\212\197\212"),[0xA0]=__z("\253\226\217\216\215\197"),
    [0xA1]=__z("\227\226\217\216\215\197"),[0xA2]=__z("\253\242\197\195\221"),[0xA3]=__z("\227\242\197\195\221"),[0xA4]=__z("\253\240\221\197"),[0xA5]=__z("\227\240\221\197"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\250\212\200\145") .. tostring(vk)) end

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ASCENDANT) == __z("\197\208\211\221\212") and type(_G.__ASCENDANT.stop) == __z("\215\196\223\210\197\216\222\223") then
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
local function trim(s) return (tostring(s or ""):match(__z("\239\148\194\155\153\159\156\152\148\194\155\149"))) end
local function heading(l)
    local h = l:match(__z("\239\148\194\155\148\234\148\194\155\153\159\156\152\148\194\155\148\236\148\194\155\149"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end
local function kv(l)
    if l:match(__z("\239\148\194\155\148\156\148\156")) then return nil end
    local k, v = l:match(__z("\239\148\194\155\153\234\239\140\236\156\152\148\194\155\140\148\194\155\153\159\156\152\148\194\155\149"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end
local function swapline(l)
    local w, o, t = l:match(__z("\239\148\194\155\153\234\239\205\236\156\152\148\194\155\205\148\194\155\153\234\239\143\236\156\152\148\194\155\143\148\194\155\153\159\156\152\148\194\155\149"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end





local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\226\197\208\195\197\216\223\214"), ok = true,
    weapon = nil, mode = __z("\227\212\193\221\208\210\212"),
    swapOwned = {},
    cosKind = __z("\198\195\208\193\194"),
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
    local sec = __z("\194\218\216\223\194")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\194\218\216\223\194") and swapline(l) then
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
    if type(raw) ~= __z("\194\197\195\216\223\214") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\194\218\216\223\194"), false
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
        if section == __z("\194\218\216\223\194") then
            at = 1
        else
            cur = __z("\194\218\216\223\194")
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
    local out, sec, last = {}, __z("\194\218\216\223\194"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\194\218\216\223\194") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\194\218\216\223\194") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\194\218\216\223\194"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\145\156\143\145") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\194\218\216\223\194") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\213\212\215\208\196\221\197") and low ~= __z("\194\197\208\223\213\208\195\213") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\215\216\223\216\194\217\212\195\194") or sec == __z("\210\217\208\195\220\194") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\210\217\208\195\220\194")) and (v:match(__z("\239\153\226\212\208\194\222\223\145\148\213\154\152\148\194")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\226\208\220\212\145\221\222\222\218\145\222\223\145\197\198\222\145\221\216\223\212\194\157\145\197\217\212\145\212\223\214\216\223\212\145\194\218\216\193\194\145\197\217\212\220\139\145") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\148\194\145\208\221\195\212\208\213\200\145\196\194\212\213\145\211\200\145\208\223\222\197\217\212\195\145\221\216\223\212"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\227\212\221\222\208\213\145\197\217\212\145\210\222\223\215\216\214\145\211\212\215\222\195\212\145\194\208\199\216\223\214"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\242\222\223\215\216\214\145\210\217\208\223\214\212\213\145\222\196\197\194\216\213\212\145\197\217\216\194\145\198\216\223\213\222\198\145\156\145\195\212\221\222\208\213\145\215\216\195\194\197"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\194\197\195\216\223\214") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\243\208\210\218\196\193\145\215\208\216\221\212\213\145\156\145\223\222\197\217\216\223\214\145\198\195\216\197\197\212\223"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\194\197\195\216\223\214") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\230\195\216\197\212\145\213\216\213\145\223\222\197\145\199\212\195\216\215\200\145\156\145\195\222\221\221\212\213\145\211\208\210\218"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {SEP = __z("\156\156\241\241\145"), max = 10}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\194\197\195\216\223\214") then return out end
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
    if type(body) ~= __z("\194\197\195\216\223\214") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\148\232\156\148\220\156\148\213\145\148\249\139\148\252"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\212\208\195\221\216\212\195"), text = body})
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
    if not ok or type(body) ~= __z("\194\197\195\216\223\214") then return false end
    local v = tonumber(body:match(__z("\197\222\214\214\221\212\148\194\155\140\148\194\155\153\148\156\142\148\213\154\152")))
    if v and KEY_NAMES[v] then Cfg.toggle = v end
    Cfg.autoapply    = body:match(__z("\208\196\197\222\208\193\193\221\200\148\194\155\140\148\194\155\128")) == "1"
    Cfg.safe         = body:match(__z("\194\208\215\212\148\194\155\140\148\194\155\128")) == "1"
    Cfg.strictEngine = body:match(__z("\194\197\195\216\210\197\212\223\214\216\223\212\148\194\155\140\148\194\155\128")) == "1"
    Cfg.notify       = body:match(__z("\223\222\197\216\215\200\148\194\155\140\148\194\155\129")) ~= "0"
    Cfg.images       = body:match(__z("\216\220\208\214\212\194\148\194\155\140\148\194\155\129")) ~= "0"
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
        if ok and type(body) == __z("\194\197\195\216\223\214") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\148\220\156\148\213\145\148\249\139\148\252\139\148\226"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        writefile(CRUMB, table.concat(t, "\n", math.max(1, #t - 299)) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\194\197\195\216\223\214") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\195\196\223\139\145\153\159\155\152\149"))
        if step == __z("\194\197\208\195\197") then
            started, last = true, nil
        elseif step == __z("\213\222\223\212") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\194\197\208\195\197\216\223\214")) or nil
end





local b32 = rawget(_G, __z("\211\216\197\130\131"))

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

local function hex8(n) return n and string.format(__z("\148\129\137\201"), n) or __z("\142\142\142\142\142\142\142\142") end

local function fetch(url)
    if type(httpget) == __z("\215\196\223\210\197\216\222\223") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\194\197\195\216\223\214") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\194\197\195\216\223\214") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\194\197\195\216\223\214") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\221\222\210\208\221\145") .. path end
    if Cfg.strictEngine then
        return nil, __z("\223\222\145\221\222\210\208\221\145\212\223\214\216\223\212\145\215\216\221\212\145\153\194\197\195\216\210\197\145\212\223\214\216\223\212\145\216\194\145\222\223\152")
    end
    for _, url in ipairs(ENGINE_URLS) do
        body = fetch(url)
        if body and #body > 1000 then break end
        body = nil
    end
    if not body then
        return nil, __z("\212\223\214\216\223\212\145\213\222\198\223\221\222\208\213\145\215\208\216\221\212\213\145\156\145\210\217\212\210\218\212\213\145") .. #ENGINE_URLS .. __z("\145\193\208\197\217\194")
    end
    local got = crc32(body)
    if not got then return body, __z("\212\223\214\216\223\212\157\145\210\195\210\145\196\223\208\199\208\216\221\208\211\221\212") end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, __z("\212\223\214\216\223\212\145\242\227\242\145\220\216\194\220\208\197\210\217\139\145\212\201\193\212\210\197\212\213\145") .. ENGINE_CRC .. __z("\157\145\214\222\197\145") .. got
        end
        return body, __z("\212\223\214\216\223\212\145") .. got
    end
    return body, __z("\212\223\214\216\223\212\145\196\223\193\216\223\223\212\213")
end

local function weaponsFolder()
    local lp = game:GetService(__z("\225\221\208\200\212\195\194")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\225\221\208\200\212\195\226\210\195\216\193\197\194"))
    local a = ps and ps:FindFirstChild(__z("\240\194\194\212\197\194"))
    local vm = a and a:FindFirstChild(__z("\231\216\212\198\252\222\213\212\221\194"))
    return vm and vm:FindFirstChild(__z("\230\212\208\193\222\223\194"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\194\197\195\216\223\214") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\223\196\220\211\212\195") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\216\213\221\212")}

local function applyConfig(panic, notifyFn)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\251\222\216\223\145\208\145\220\208\197\210\217\145\208\223\213\145\221\212\197\145\197\217\212\145\198\212\208\193\222\223\145\220\222\213\212\221\194\145\221\222\208\213"))
        if notifyFn then notifyFn(__z("\251\222\216\223\145\208\145\220\208\197\210\217\145\215\216\195\194\197"), "bad") end
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\229\217\212\145\212\223\214\216\223\212\145\216\194\145\208\221\195\212\208\213\200\145\195\196\223\223\216\223\214"))
        if notifyFn then notifyFn(__z("\244\223\214\216\223\212\145\211\196\194\200"), __z("\198\208\195\223")) end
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
            if notifyFn then notifyFn(__z("\229\198\222\145\221\216\223\212\194\145\194\217\208\195\212\145\208\145\221\222\222\218"), "bad") end
            return false
        end
    end

    local body = panic and "-- panic\n" or text()
    _G.__RSC_SAFE = Cfg.safe or nil
    _G.__RSC_NOTIFY = Cfg.notify and "all" or "off"
    _G.__RSC_NOTIFY_STYLE = __z("\211\222\197\217")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\156\156\145\193\208\223\216\210") or nil
    _G.__RSC_PROGRESS = {0, __z("\226\197\208\195\197\216\223\214")}

    Busy.on, Busy.stage = true, __z("\193\195\212\193\208\195\216\223\214")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\215\196\223\210\197\216\222\223") then
            Busy.stage = __z("\213\212\221\197\208\145\208\193\193\221\200")
            crumb(__z("\195\196\223\139\145\213\212\221\197\208\145\208\193\193\221\200"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\240\193\193\221\216\212\213\145\210\217\208\223\214\212\194"))
        end

        crumb(__z("\195\196\223\139\145\194\197\208\195\197"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\221\222\208\213\216\223\214\145\212\223\214\216\223\212")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\215\196\223\210\197\216\222\223") then
            error(__z("\242\222\196\221\213\145\223\222\197\145\210\222\220\193\216\221\212\145\197\217\212\145\212\223\214\216\223\212\139\145") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\212\223\214\216\223\212\145\195\196\223\223\216\223\214")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\226\212\195\199\212\195\145\210\217\208\223\214\212\213\145\198\217\216\221\212\145\208\193\193\221\200\216\223\214\145\156\145\195\196\223\145\216\197\145\208\214\208\216\223"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\197\208\211\221\212") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\197\208\211\221\212") and #probs or 0
                Busy.stage = __z("\213\222\223\212")
                crumb(__z("\195\196\223\139\145\213\222\223\212"))
                return string.format(__z("\240\193\193\221\216\212\213\145\153\148\194\152\148\194"), label, n > 0 and (", " .. n .. __z("\145\198\208\195\223\216\223\214\153\194\152")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\229\217\212\145\212\223\214\216\223\212\145\213\216\213\145\223\222\197\145\215\216\223\216\194\217\145\198\216\197\217\216\223\145\128\132\129\194"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if notifyFn then notifyFn(tostring(note), "ok") end
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\194\197\195\216\223\214") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\196\223\218\223\222\198\223")
        crumb(__z("\195\196\223\139\145\215\208\216\221\212\213\145\208\197\145") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\148\194\145\215\208\216\221\212\213\145\156\145\148\194"), stage, tostring(note):sub(1, 140))
        if notifyFn then notifyFn(stage .. __z("\145\215\208\216\221\212\213"), "bad") end
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, order = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\249\197\197\193\226\212\195\199\216\210\212")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog(done)
    task.spawn(function()
        local body = fetch(SITE .. __z("\194\218\216\223\238\216\210\222\223\238\220\208\193\159\219\194\222\223"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\197\208\211\221\212") then
            setStatus(false, __z("\229\217\212\145\194\218\216\223\145\221\216\194\197\145\213\216\213\145\223\222\197\145\213\222\198\223\221\222\208\213"))
            if done then done(false) end
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\228\223\222\211\197\208\216\223\208\211\221\212") and type(list) == __z("\197\208\211\221\212") then
                local names, inf = {}, {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\194\197\195\216\223\214") and skin ~= __z("\226\197\208\223\213\208\195\213") and skin ~= __z("\245\212\215\208\196\221\197") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\197\208\211\221\212") and type(d.src) == __z("\194\197\195\216\223\214") then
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
        setStatus(true, __z("\148\213\145\198\212\208\193\222\223\194\157\145\148\213\145\194\218\216\223\194"), #weapons, n)
        if done then done(true) end
    end)
end





local Thumbs = {cache = {}, failed = {}}

local function slugPath(src)
    return IMGDIR .. "/" .. tostring(src):gsub(__z("\234\239\148\198\148\156\238\148\159\236"), "_")
end

local function thumbFor(src)
    if not src or not Cfg.images then return nil end
    if Thumbs.cache[src] then return Thumbs.cache[src] end
    if Thumbs.failed[src] then return nil end
    if type(getcustomasset) ~= __z("\215\196\223\210\197\216\222\223") then Thumbs.failed[src] = true return nil end
    local path = slugPath(src)
    if not (isfile(path) and #(readfile(path) or "") > 64) then
        local body = fetch(src:find(__z("\239\217\197\197\193\194\142\139\158\158")) and src or (SITE .. src))
        if type(body) ~= __z("\194\197\195\216\223\214") or body:sub(2, 4) ~= "PNG" then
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
    if not ok or type(id) ~= __z("\194\197\195\216\223\214") then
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
local function setp(obj, prop, value)
    if value == nil then return end
    pcall(function() obj[prop] = value end)
end



local function pickFont(names)
    for _, n in ipairs(names) do
        local ok, v = pcall(function() return Enum.Font[n] end)
        if ok and v then return v end
    end
    return nil
end
local FONT  = pickFont({__z("\246\222\197\217\208\220\252\212\213\216\196\220"), __z("\246\222\197\217\208\220"), __z("\226\222\196\195\210\212\226\208\223\194"), __z("\226\222\196\195\210\212\226\208\223\194\227\212\214\196\221\208\195")})
local FONTB = pickFont({__z("\246\222\197\217\208\220\243\222\221\213"), __z("\246\222\197\217\208\220"), __z("\226\222\196\195\210\212\226\208\223\194\243\222\221\213"), __z("\226\222\196\195\210\212\226\208\223\194")})

local function corner(parent, r)
    local c = Instance.new(__z("\228\248\242\222\195\223\212\195"))
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end
local function stroke(parent, color, thick, transparency)
    local s = Instance.new(__z("\228\248\226\197\195\222\218\212"))
    s.Color = color or P.line
    s.Thickness = thick or 1
    s.Transparency = transparency or 0
    setp(s, __z("\240\193\193\221\200\226\197\195\222\218\212\252\222\213\212"), Enum and Enum.ApplyStrokeMode and Enum.ApplyStrokeMode.Border)
    s.Parent = parent
    return s
end
local function padding(parent, n)
    local p = Instance.new(__z("\228\248\225\208\213\213\216\223\214"))
    p.PaddingLeft = UDim.new(0, n)
    p.PaddingRight = UDim.new(0, n)
    p.PaddingTop = UDim.new(0, n)
    p.PaddingBottom = UDim.new(0, n)
    p.Parent = parent
    return p
end
local function label(parent, txt, size, color, bold, x, y)
    local l = Instance.new(__z("\229\212\201\197\253\208\211\212\221"))
    l.BackgroundTransparency = 1
    l.Font = bold and FONTB or FONT
    l.Text = txt
    l.TextSize = size or 13
    l.TextColor3 = color or P.text
    setp(l, __z("\229\212\201\197\233\240\221\216\214\223\220\212\223\197"), Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left)
    setp(l, __z("\229\212\201\197\232\240\221\216\214\223\220\212\223\197"), Enum and Enum.TextYAlignment and Enum.TextYAlignment.Center)
    l.Size = UDim2.new(1, -(x or 0), 0, y or 18)
    setp(l, __z("\229\212\201\197\229\195\196\223\210\208\197\212"), Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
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
        if child:IsA(__z("\247\195\208\220\212")) then child:Destroy() end
    end
    for _, it in ipairs(items) do
        local card = Instance.new(__z("\247\195\208\220\212"))
        card.Size = UDim2.fromOffset(124, 144)
        card.BackgroundColor3 = (it.name == chosen) and P.hover or P.card
        card.BorderSizePixel = 0
        card.Parent = grid
        corner(card, 9)
        stroke(card, (it.name == chosen) and P.accent or P.line, (it.name == chosen) and 2 or 1)

        local pic = Instance.new(__z("\248\220\208\214\212\253\208\211\212\221"))
        pic.Size = UDim2.new(1, -16, 0, 96)
        pic.Position = UDim2.fromOffset(8, 8)
        pic.BackgroundColor3 = P.bg
        pic.BorderSizePixel = 0
        setp(pic, __z("\226\210\208\221\212\229\200\193\212"), Enum and Enum.ScaleType and Enum.ScaleType.Fit)
        pic.Image = thumbFor(it.src) or ""
        pic.Parent = card
        corner(pic, 6)

        if pic.Image == "" then
            local letter = Instance.new(__z("\229\212\201\197\253\208\211\212\221"))
            letter.BackgroundTransparency = 1
            letter.Font = FONTB
            letter.Text = string.sub(it.name, 1, 1)
            letter.TextSize = 30
            letter.TextColor3 = P.faint
            letter.Size = UDim2.fromScale(1, 1)
            letter.Parent = pic
        end

        local nm = Instance.new(__z("\229\212\201\197\253\208\211\212\221"))
        nm.BackgroundTransparency = 1
        nm.Font = FONT
        nm.Text = it.name
        nm.TextSize = 12
        nm.TextColor3 = (it.name == chosen) and P.text or P.dim
        setp(nm, __z("\229\212\201\197\229\195\196\223\210\208\197\212"), Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
        nm.Size = UDim2.new(1, -16, 0, 16)
        nm.Position = UDim2.new(0, 8, 0, 108)
        nm.Parent = card

        if it.rarity then
            local r = Instance.new(__z("\229\212\201\197\253\208\211\212\221"))
            r.BackgroundTransparency = 1
            r.Font = FONT
            r.Text = it.rarity
            r.TextSize = 10
            r.TextColor3 = P.faint
            setp(r, __z("\229\212\201\197\229\195\196\223\210\208\197\212"), Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
            r.Size = UDim2.new(1, -16, 0, 14)
            r.Position = UDim2.new(0, 8, 0, 124)
            r.Parent = card
        end

        local btn = Instance.new(__z("\229\212\201\197\243\196\197\197\222\223"))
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
    local gui = Instance.new(__z("\226\210\195\212\212\223\246\196\216"))
    gui.Name = __z("\240\194\210\212\223\213\208\223\197\225\216\210\218\212\195")
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    local parent = (type(gethui) == __z("\215\196\223\210\197\216\222\223") and gethui()) or game:GetService(__z("\242\222\195\212\246\196\216"))
    gui.Parent = parent
    Picker.gui, Picker.open = gui, true

    local shade = Instance.new(__z("\229\212\201\197\243\196\197\197\222\223"))
    shade.BackgroundColor3 = Color3.new(0, 0, 0)
    shade.BackgroundTransparency = 0.45
    shade.BorderSizePixel = 0
    shade.Text = ""
    shade.Size = UDim2.fromScale(1, 1)
    shade.Parent = gui
    shade.MouseButton1Click:Connect(closePicker)

    local win = Instance.new(__z("\247\195\208\220\212"))
    win.Size = UDim2.fromOffset(760, 520)
    win.Position = UDim2.fromScale(0.5, 0.5)
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.BackgroundColor3 = P.panel
    win.BorderSizePixel = 0
    win.Parent = gui
    corner(win, 14)
    stroke(win, P.line, 1)

    local head = Instance.new(__z("\247\195\208\220\212"))
    head.BackgroundTransparency = 1
    head.Size = UDim2.new(1, -40, 0, 44)
    head.Position = UDim2.fromOffset(20, 12)
    head.Parent = win
    label(head, title, 16, P.text, true, 0, 26)

    local search = Instance.new(__z("\229\212\201\197\243\222\201"))
    search.BackgroundColor3 = P.card
    search.BorderSizePixel = 0
    search.Font = FONT
    search.PlaceholderText = __z("\226\212\208\195\210\217\145\194\218\216\223\194")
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

    local close = Instance.new(__z("\229\212\201\197\243\196\197\197\222\223"))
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

    local scroll = Instance.new(__z("\226\210\195\222\221\221\216\223\214\247\195\208\220\212"))
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = P.line
    scroll.CanvasSize = UDim2.new()
    setp(scroll, __z("\240\196\197\222\220\208\197\216\210\242\208\223\199\208\194\226\216\203\212"), Enum and Enum.AutomaticSize and Enum.AutomaticSize.Y)
    scroll.Size = UDim2.new(1, -40, 1, -84)
    scroll.Position = UDim2.fromOffset(20, 64)
    scroll.Parent = win

    local grid = Instance.new(__z("\228\248\246\195\216\213\253\208\200\222\196\197"))
    grid.CellSize = UDim2.fromOffset(124, 144)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    setp(grid, __z("\226\222\195\197\254\195\213\212\195"), Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder)
    grid.Parent = scroll

    local pool = items
    buildCards(scroll, pool, chosen, function(it)
        if onPick then onPick(it) end
        closePicker()
    end)

    search:GetPropertyChangedSignal(__z("\229\212\201\197")):Connect(function()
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
        if slot == "All" or (SLOT_MAP[w] or __z("\254\197\217\212\195")) == slot then out[#out + 1] = w end
    end
    return out
end





local UI = nil



local function boot()
    local body, used
    for _, url in ipairs(UI_URLS) do
        local ok, got = pcall(function() return game:HttpGet(url) end)
        if ok and type(got) == __z("\194\197\195\216\223\214") and #got > 2000 then
            body, used = got, url
            break
        end
    end
    if not body then
        warn(__z("\234\240\226\242\244\255\245\240\255\229\236\145\228\248\145\213\222\198\223\221\222\208\213\145\215\208\216\221\212\213\145\222\223\145\208\221\221\145") .. #UI_URLS .. __z("\145\193\208\197\217\194"))
        return false
    end
    warn(__z("\234\240\226\242\244\255\245\240\255\229\236\145\228\248\145\194\222\196\195\210\212\139\145") .. #body .. __z("\145\211\200\197\212\194\145\215\195\222\220\145") .. used)

    local fn, cerr = loadstring(body)
    if type(fn) ~= __z("\215\196\223\210\197\216\222\223") then
        warn(__z("\234\240\226\242\244\255\245\240\255\229\236\145\228\248\145\213\216\213\145\223\222\197\145\210\222\220\193\216\221\212\139\145") .. tostring(cerr))
        local head = body:sub(1, 80):gsub("%s+", " ")
        warn(__z("\234\240\226\242\244\255\245\240\255\229\236\145\194\222\196\195\210\212\145\194\197\208\195\197\194\145\198\216\197\217\139\145") .. head)
        return false
    end
    local ok, res = pcall(fn)
    if not ok then
        warn(__z("\234\240\226\242\244\255\245\240\255\229\236\145\228\248\145\212\195\195\222\195\212\213\145\198\217\216\221\212\145\195\196\223\223\216\223\214\139\145") .. tostring(res))
        return false
    end
    if type(res) ~= __z("\197\208\211\221\212") then
        warn(__z("\234\240\226\242\244\255\245\240\255\229\236\145\228\248\145\195\212\197\196\195\223\212\213\145") .. type(res) .. __z("\157\145\212\201\193\212\210\197\212\213\145\208\145\197\208\211\221\212"))
        return false
    end
    UI = res
    return true
end

if typeof(notify) == __z("\215\196\223\210\197\216\222\223") then
    pcall(notify, __z("\240\226\242\244\255\245\240\255\229\145\221\222\208\213\216\223\214\145\156\145\219\222\216\223\145\227\248\231\240\253\226\145\215\216\195\194\197"), __z("\240\226\242\244\255\245\240\255\229"), 5)
end

pcall(loadSettings)
pcall(loadConfig)

if not boot() then
    return
end

local Window = UI:CreateWindow({
    Title = __z("\240\226\242\244\255\245\240\255\229"),
    Center = true,
    Draggable = true,
    Resizable = true,
    ToggleButton = true,
    ConfigFolder = __z("\240\226\242\244\255\245\240\255\229"),
})

local function toast(msg, kind)
    local ok = pcall(function()
        UI:Notify({
            Title = kind == "bad" and __z("\240\226\242\244\255\245\240\255\229\145\156\145\212\195\195\222\195") or __z("\240\226\242\244\255\245\240\255\229"),
            Content = tostring(msg),
            Delay = kind == "bad" and 5 or 3,
            Color = kind == "bad" and P.bad or (kind == __z("\198\208\195\223") and Color3.fromRGB(250, 204, 21) or P.good),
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



local SkinTab = Window:CreateTab(__z("\226\218\216\223\194"))

if SkinTab.CreateSection then SkinTab:CreateSection(__z("\230\212\208\193\222\223")) end
local weaponHolder = {}
local currentSlot = __z("\225\195\216\220\208\195\200")
local weaponList = weaponsInSlot(currentSlot)

local weaponDrop
weaponDrop = Window:AddDropdown(SkinTab, __z("\230\212\208\193\222\223"), __z("\225\216\210\218\145\197\217\212\145\198\212\208\193\222\223\145\198\217\222\194\212\145\194\218\216\223\145\200\222\196\145\198\208\223\197\145\197\222\145\210\217\208\223\214\212"), weaponList, false, S.weapon or weaponList[1], function(value)
    S.weapon = value
end)

local slotDrop = Window:AddDropdown(SkinTab, __z("\226\221\222\197"), __z("\246\195\222\196\193\145\197\217\212\145\198\212\208\193\222\223\145\221\216\194\197\145\211\200\145\221\222\208\213\222\196\197\145\194\221\222\197"), SLOT_ORDER, false, currentSlot, function(value)
    currentSlot = value
    if weaponDrop and weaponDrop.Update then
        pcall(function() weaponDrop:Update(weaponsInSlot(value)) end)
    end
end)

Window:AddButton(SkinTab, __z("\242\217\222\222\194\212\145\194\218\216\223"), __z("\254\193\212\223\194\145\197\217\212\145\214\195\216\213\145\198\216\197\217\145\193\216\210\197\196\195\212\194"), function()
    if not S.weapon then return end
    if not Cat.loaded then toast(__z("\253\216\194\197\194\145\194\197\216\221\221\145\221\222\208\213\216\223\214"), __z("\198\208\195\223")) return end
    openPicker(S.when or (__z("\226\218\216\223\145\215\222\195\145") .. S.weapon), skinItems(S.weapon), currentSkin(S.weapon), function(it)
        guarded(function() setMapping(__z("\194\218\216\223\194"), S.weapon, it.name) end, it.name)
        toast(S.weapon .. __z("\145\156\143\145") .. it.name, "ok")
    end)
end)

Window:AddButton(SkinTab, __z("\245\212\215\208\196\221\197\145\194\218\216\223"), __z("\243\208\210\218\145\197\222\145\197\217\212\145\214\208\220\212\150\194\145\222\198\223\145\220\222\213\212\221\145\215\222\195\145\197\217\216\194\145\198\212\208\193\222\223"), function()
    if not S.weapon then return end
    guarded(function() setMapping(__z("\194\218\216\223\194"), S.weapon, nil) end, S.weapon)
    toast(S.weapon .. __z("\145\195\212\194\197\222\195\212\213"), "ok")
end)

Window:AddButton(SkinTab, __z("\226\217\222\198\145\194\212\197\196\193"), __z("\230\217\208\197\145\216\194\145\194\212\197\145\195\216\214\217\197\145\223\222\198"), function()
    local n = 0
    local parts = {}
    for w, v in pairs(S.values.skins or {}) do
        n = n + 1
        if n <= 6 then parts[#parts + 1] = w .. "=" .. v end
    end
    toast(n == 0 and __z("\255\222\197\217\216\223\214\145\194\212\197\145\200\212\197") or (n .. __z("\145\198\212\208\193\222\223\194\139\145") .. table.concat(parts, ", ")), "ok")
end)



local CosTab = Window:CreateTab(__z("\242\222\194\220\212\197\216\210\194"))
Window:AddParagraph(CosTab, __z("\230\195\208\193\194\157\145\215\216\223\216\194\217\212\195\194\145\208\223\213\145\210\217\208\195\220\194"),
    __z("\225\216\210\218\145\222\223\212\145\200\222\196\145\222\198\223\157\145\197\217\212\223\145\198\217\208\197\145\216\197\145\194\217\222\196\221\213\145\221\222\222\218\145\221\216\218\212\159\145\226\208\199\212\213\145\208\194\145\254\198\223\212\213\140\229\208\195\214\212\197\159"))

Window:AddButton(CosTab, __z("\242\217\222\222\194\212\145\198\195\208\193"), __z("\230\195\208\193\194\145\200\222\196\145\222\198\223"), function()
    local names = {}
    for n in pairs(S.values.wraps or {}) do names[#names + 1] = n end
    table.sort(names)
    if #names == 0 then toast(__z("\255\222\145\198\195\208\193\194\145\194\212\197\145\156\145\208\213\213\145\222\223\212\145\215\195\222\220\145\197\217\212\145\210\222\223\215\216\214\145\215\216\195\194\197"), __z("\198\208\195\223")) return end
    openPicker(__z("\230\195\208\193"), (function()
        local out = {}
        for _, n in ipairs(names) do out[#out + 1] = {name = n} end
        return out
    end)(), nil, function(it)
        toast(__z("\226\212\221\212\210\197\212\213\145") .. it.name, "ok")
    end)
end)



local ExTab = Window:CreateTab(__z("\244\201\197\195\208\194"))

local EXTRAS = {
    {section = __z("\194\218\200\211\222\201"), key = __z("\225\195\212\194\212\197"), label = "Sky", options = {__z("\153\214\208\220\212\152"), __z("\211\221\196\212"), __z("\194\193\208\210\212"), __z("\214\195\208\199\212\200\208\195\213"),
        __z("\194\196\213\213\212\223\145\213\212\208\197\217"), __z("\194\197\208\197\216\222\223"), __z("\198\212\194\197\222\198\223"), __z("\211\221\208\210\218"), __z("\214\195\208\200"), __z("\214\208\221\208\201\200"), __z("\208\196\195\222\195\208"), __z("\223\216\214\217\197"),
        __z("\223\222\195\197\217\212\195\223\145\221\216\214\217\197\194"), __z("\194\196\223\223\200\145\194\218\200"), __z("\220\216\223\212\210\195\208\215\197")}},
    {section = __z("\221\216\214\217\197\216\223\214"), key = __z("\225\195\212\194\212\197"), label = __z("\253\216\214\217\197\216\223\214"), options = {__z("\153\214\208\220\212\152"), __z("\213\208\195\218"), __z("\220\208\197\210\217")}},
    {section = __z("\223\222\217\208\223\213\194"), key = "All", label = __z("\249\208\223\213\194"), options = {__z("\194\217\222\198\223"), __z("\217\216\213\213\212\223")}, values = {false, __z("\197\195\196\212")}},
    {section = __z("\217\212\208\221\197\217\211\208\195"), key = __z("\226\197\200\221\212"), label = __z("\249\212\208\221\197\217\145\211\208\195"),
     options = {__z("\153\214\208\220\212\152"), __z("\242\222\221\222\195"), __z("\227\208\216\223\211\222\198"), __z("\246\195\208\213\216\212\223\197"), __z("\249\212\208\221\197\217"), "Sky"}},
    {section = __z("\194\210\222\193\212"), key = __z("\242\221\212\208\195"), label = __z("\226\210\222\193\212\145\194\217\208\213\216\223\214"), options = {__z("\214\208\220\212\150\194"), __z("\195\212\220\222\199\212\213")}, values = {false, "on"}},
}

for _, e in ipairs(EXTRAS) do
    Window:AddDropdown(ExTab, e.label, __z("\230\195\216\197\212\194\145\234") .. e.section .. "] " .. e.key, e.options, false,
        (S.values[e.section] or {})[e.key] or e.options[1], function(choice)
            local v = choice
            if e.values then
                local idx = 1
                for i, o in ipairs(e.options) do if o == choice then idx = i end end
                v = e.values[idx]
            elseif choice == __z("\153\214\208\220\212\152") or choice == __z("\214\208\220\212\150\194") then
                v = nil
            end
            guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, choice)
            toast(e.label .. ": " .. choice, "ok")
        end)
end

Window:AddColorPicker(ExTab, __z("\229\195\208\210\212\195\145\210\222\221\222\196\195"), __z("\249\212\201\145\215\222\195\145\234\229\195\208\210\212\195\194\236\145\242\222\221\222\195"), Color3.fromRGB(255, 102, 204), function(c)
    local hex = string.lower(c:ToHex())
    guarded(function() setMapping(__z("\197\195\208\210\212\195\194"), __z("\242\222\221\222\195"), hex) end, hex)
    toast(__z("\229\195\208\210\212\195\194\145\146") .. hex, "ok")
end)

Window:AddInput(ExTab, __z("\249\216\197\145\194\222\196\223\213"), __z("\240\194\194\212\197\145\216\213\145\215\222\195\145\234\226\222\196\223\213\194\236\145\249\216\197"), __z("\212\159\214\159\145\128\130\128\128\129\128\130\129\129\137\131"), function(v)
    v = tostring(v or ""):gsub("%D", "")
    if v ~= "" then
        guarded(function() setMapping(__z("\194\222\196\223\213\194"), "Hit", v) end, v)
        toast(__z("\249\216\197\145\194\222\196\223\213\145") .. v, "ok")
    end
end)



local LibTab = Window:CreateTab(__z("\253\216\211\195\208\195\200"))

Window:AddButton(LibTab, __z("\226\208\199\212\145\210\222\223\215\216\214"), __z("\230\195\216\197\212\145\195\216\199\208\221\194\238\210\222\223\215\216\214\159\221\196\208"), function()
    if saveConfig() then toast(__z("\242\222\223\215\216\214\145\198\195\216\197\197\212\223"), "ok") else toast(S.status, "bad") end
end)

Window:AddButton(LibTab, __z("\240\193\193\221\200"), __z("\227\196\223\145\197\217\212\145\212\223\214\216\223\212\145\198\216\197\217\145\197\217\212\145\194\208\199\212\213\145\210\222\223\215\216\214"), function()
    doApply(false)
end)

Window:AddButton(LibTab, __z("\227\212\194\197\222\195\212\145\214\208\220\212\145\221\222\222\218"), __z("\227\196\223\194\145\197\217\212\145\212\223\214\216\223\212\145\222\223\145\208\223\145\212\220\193\197\200\145\210\222\223\215\216\214"), function()
    doApply(true)
end)

Window:AddButton(LibTab, __z("\228\223\213\222\145\221\208\194\197\145\194\208\199\212"), __z("\225\196\197\194\145\197\217\212\145\193\195\212\199\216\222\196\194\145\210\222\223\215\216\214\145\211\208\210\218"), function()
    local ok, body = pcall(readfile, BACKUP)
    if not ok or type(body) ~= __z("\194\197\195\216\223\214") or body == "" then
        toast(__z("\255\222\145\211\208\210\218\196\193\145\200\212\197"), __z("\198\208\195\223"))
        return
    end
    if S.dirty then toast(__z("\226\208\199\212\145\222\195\145\213\216\194\210\208\195\213\145\200\222\196\195\145\210\217\208\223\214\212\194\145\215\216\195\194\197"), __z("\198\208\195\223")) return end
    history_push(S.base or "")
    pcall(writefile, FILE, body)
    loadConfig()
    toast(__z("\243\208\210\218\196\193\145\195\212\194\197\222\195\212\213"), "ok")
end)

Window:AddButton(LibTab, __z("\242\222\193\200\145\194\217\208\195\212\145\210\222\213\212"), __z("\227\226\242\128\145\211\208\194\212\135\133\145\222\215\145\197\217\212\145\194\208\199\212\213\145\210\222\223\215\216\214"), function()
    if type(base64encode) ~= __z("\215\196\223\210\197\216\222\223") then toast(__z("\211\208\194\212\135\133\145\196\223\208\199\208\216\221\208\211\221\212"), "bad") return end
    local out = {}
    for l in ((S.base or "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok = pcall(setclipboard, __z("\227\226\242\128\139") .. base64encode(table.concat(out, "\n")))
    toast(ok and __z("\226\217\208\195\212\145\210\222\213\212\145\210\222\193\216\212\213") or __z("\242\221\216\193\211\222\208\195\213\145\196\223\208\199\208\216\221\208\211\221\212"), ok and "ok" or "bad")
end)

Window:AddParagraph(LibTab, __z("\226\197\208\197\196\194"), __z("\229\217\212\145\212\223\214\216\223\212\145\221\216\223\212\145\211\212\221\222\198\145\216\194\145\197\217\212\145\221\208\194\197\145\195\212\194\196\221\197\159"))



local SetTab = Window:CreateTab(__z("\226\212\197\197\216\223\214\194"))

Window:AddToggle(SetTab, __z("\240\196\197\222\156\208\193\193\221\200\145\222\223\145\219\222\216\223"), __z("\227\196\223\194\145\222\223\210\212\145\193\212\195\145\194\212\195\199\212\195\145\198\217\212\223\145\197\217\212\145\198\212\208\193\222\223\194\145\221\222\208\213"), Cfg.autoapply, function(v)
    Cfg.autoapply = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\226\208\215\212\145\220\222\213\212"), __z("\226\218\216\223\194\157\145\198\195\208\193\194\157\145\215\216\223\216\194\217\212\195\194\145\208\223\213\145\210\217\208\195\220\194\145\222\223\221\200"), Cfg.safe, function(v)
    Cfg.safe = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\226\197\195\216\210\197\145\212\223\214\216\223\212"), __z("\253\222\210\208\221\145\212\223\214\216\223\212\145\215\216\221\212\145\222\223\221\200\157\145\223\212\199\212\195\145\213\222\198\223\221\222\208\213\194"), Cfg.strictEngine, function(v)
    Cfg.strictEngine = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\229\217\196\220\211\223\208\216\221\194"), __z("\254\215\215\145\194\208\199\212\194\145\211\208\223\213\198\216\213\197\217\145\208\223\213\145\220\212\220\222\195\200"), Cfg.images, function(v)
    Cfg.images = v
    saveSettings()
end)

pcall(function()
    local kc = Enum and Enum.KeyCode and Enum.KeyCode.RightShift
    Window:AddKeybind(SetTab, __z("\226\217\222\198\145\158\145\217\216\213\212"), __z("\229\222\214\214\221\212\194\145\197\217\212\145\198\216\223\213\222\198"), kc, function() end)
end)

Window:AddButton(SetTab, __z("\227\212\221\222\208\213\145\221\216\194\197\194"), __z("\245\222\198\223\221\222\208\213\145\197\217\212\145\198\212\208\193\222\223\145\208\223\213\145\194\218\216\223\145\221\216\194\197\145\208\214\208\216\223"), function()
    toast(__z("\227\212\221\222\208\213\216\223\214\145\221\216\194\197\194\159\159\159"), "ok")
    loadCatalog(function(ok2) toast(ok2 and __z("\253\216\194\197\194\145\221\222\208\213\212\213") or __z("\253\216\194\197\194\145\215\208\216\221\212\213"), ok2 and "ok" or "bad") end)
end)

Window:AddButton(SetTab, __z("\227\212\221\222\208\213\145\210\222\223\215\216\214"), __z("\227\212\156\195\212\208\213\145\195\216\199\208\221\194\238\210\222\223\215\216\214\159\221\196\208"), function()
    loadConfig()
    toast(__z("\242\222\223\215\216\214\145\195\212\221\222\208\213\212\213"), "ok")
end)

Window:AddButton(SetTab, __z("\228\223\221\222\208\213"), __z("\226\217\196\197\145\240\226\242\244\255\245\240\255\229\145\213\222\198\223"), function()
    if type(_G.__ASCENDANT) == __z("\197\208\211\221\212") and _G.__ASCENDANT.stop then
        _G.__ASCENDANT.stop()
    end
end)



loadCatalog(function(ok)
    if ok then toast(#Cat.weapons .. __z("\145\198\212\208\193\222\223\194\157\145") .. #Cat.skins .. __z("\145\194\218\216\223\194"), "ok") end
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
                    toast(__z("\253\208\194\197\145\195\196\223\145\194\197\222\193\193\212\213\145\208\197\145") .. crashed:sub(1, 40) .. __z("\145\156\145\194\218\216\223\194\145\222\223\221\200"), __z("\198\208\195\223"))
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
    print(__z("\234\240\226\242\244\255\245\240\255\229\236\145\196\223\221\222\208\213\212\213"))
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

setStatus(true, __z("\227\212\208\213\200\145\156\145\148\213\145\210\222\223\215\216\214\145\221\216\223\212\194"), #S.lines)
toast(__z("\253\222\208\213\212\213\159\145\227\216\214\217\197\145\226\217\216\215\197\145\197\222\214\214\221\212\194\145\197\217\212\145\198\216\223\213\222\198\159"), "ok")
print(__z("\234\240\226\242\244\255\245\240\255\229\145") .. VERSION .. __z("\236\145\195\212\208\213\200"))
