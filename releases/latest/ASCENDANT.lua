-- built 2026-11-29 01:20 | key 22
__Q=22
function __z(x)local t={}for i=1,#x do t[i]=string.char(bit32.bxor(string.byte(x,i),__Q))end return table.concat(t)end












local VERSION   = __z("\036\056\038\056\038")
local FILE      = __z("\100\127\096\119\122\101\073\117\121\120\112\127\113\056\122\099\119")
local BACKUP    = __z("\100\127\096\119\122\101\073\117\121\120\112\127\113\056\116\119\117\125\099\102\056\122\099\119")
local SETTINGS  = __z("\119\101\117\115\120\114\119\120\098\073\101\115\098\098\127\120\113\101\056\098\110\098")
local HISTORY   = __z("\119\101\117\115\120\114\119\120\098\073\126\127\101\098\121\100\111\056\098\110\098")
local CRUMB     = __z("\119\101\117\115\120\114\119\120\098\073\117\100\119\101\126\056\098\110\098")
local PINFILE   = __z("\119\101\117\115\120\114\119\120\098\073\115\120\113\127\120\115\073\102\127\120\056\098\110\098")
local IMGDIR    = __z("\119\101\117\115\120\114\119\120\098\073\127\123\113")
local RIVALS_ID = 6035872082

local UI_URL = __z("\126\098\098\102\101\044\057\057\100\119\097\056\113\127\098\126\099\116\099\101\115\100\117\121\120\098\115\120\098\056\117\121\123\057\093\120\099\122\122\078\082\113\098\057\089\100\096\127\121\120\059\067\095\059\090\127\116\100\119\100\111\057\123\119\127\120\057\101\121\099\100\117\115\056\122\099\119\099")

local ENGINE_FILES = {
    __z("\068\127\096\119\122\101\069\125\127\120\069\097\119\102\102\115\100\056\122\099\119"),
    __z("\097\121\100\125\101\102\119\117\115\057\068\127\096\119\122\101\069\125\127\120\069\097\119\102\102\115\100\056\122\099\119"),
    __z("\101\117\100\127\102\098\101\057\068\127\096\119\122\101\069\125\127\120\069\097\119\102\102\115\100\056\122\099\119"),
}
local ENGINE_URLS = {
    __z("\126\098\098\102\101\044\057\057\100\119\097\056\113\127\098\126\099\116\099\101\115\100\117\121\120\098\115\120\098\056\117\121\123\057\122\111\100\121\110\110\033\039\038\059\117\123\111\125\057\087\069\085\083\088\082\087\088\066\057\123\119\127\120\057\115\120\113\127\120\115\057\123\119\127\120\056\122\099\119"),
    __z("\126\098\098\102\101\044\057\057\100\119\097\056\113\127\098\126\099\116\099\101\115\100\117\121\120\098\115\120\098\056\117\121\123\057\122\111\100\121\110\110\033\039\038\059\117\123\111\125\057\070\068\095\069\091\059\068\095\064\087\090\069\057\123\119\127\120\057\115\120\113\127\120\115\057\123\119\127\120\056\122\099\119"),
}
local ENGINE_CRC = __z("\032\034\037\036\116\036\112\039")
local SITE       = __z("\126\098\098\102\101\044\057\057\123\119\100\098\127\120\127\125\119\097\101\056\113\127\098\126\099\116\056\127\121\057\100\127\096\119\122\101\059\101\125\127\120\101\057")

local SLOT_MAP = {}
for slot, names in pairs({
    Primary = {__z("\087\101\101\119\099\122\098\054\068\127\112\122\115"),"Bow",__z("\084\099\100\101\098\054\068\127\112\122\115"),__z("\085\100\121\101\101\116\121\097"),__z("\082\127\101\098\121\100\098\127\121\120"),__z("\083\120\115\100\113\111\054\068\127\112\122\115"),__z("\080\122\119\123\115\098\126\100\121\097\115\100"),
        __z("\081\100\115\120\119\114\115\054\090\119\099\120\117\126\115\100"),__z("\081\099\120\116\122\119\114\115"),__z("\091\127\120\127\113\099\120"),__z("\070\119\127\120\098\116\119\122\122\054\081\099\120"),__z("\070\115\100\123\119\112\100\121\101\098"),"RPG",__z("\069\126\121\098\113\099\120"),__z("\069\120\127\102\115\100"),__z("\065\127\122\114\117\119\098")},
    Secondary = {__z("\082\119\113\113\115\100\101"),__z("\083\120\115\100\113\111\054\070\127\101\098\121\122\101"),__z("\083\110\121\113\099\120"),__z("\080\122\119\100\115\054\081\099\120"),__z("\094\119\120\114\113\099\120"),__z("\068\115\096\121\122\096\115\100"),__z("\069\126\121\100\098\111"),__z("\069\122\127\120\113\101\126\121\098"),
        __z("\069\102\100\119\111"),"Uzi",__z("\065\119\100\102\115\100")},
    Melee = {__z("\084\119\098\098\122\115\054\087\110\115"),__z("\085\126\119\127\120\101\119\097"),__z("\080\127\101\098\101"),__z("\093\119\098\119\120\119"),__z("\093\120\127\112\115"),__z("\091\119\099\122"),__z("\068\127\121\098\054\069\126\127\115\122\114"),__z("\069\117\111\098\126\115"),__z("\069\102\115\119\100"),__z("\066\100\121\097\115\122")},
    Utility = {__z("\080\122\119\101\126\116\119\120\113"),__z("\080\100\115\115\108\115\054\068\119\111"),__z("\081\100\119\102\102\122\115\100"),__z("\081\100\115\120\119\114\115"),__z("\092\099\123\102\054\070\119\114"),__z("\091\115\114\125\127\098"),__z("\091\121\122\121\098\121\096"),__z("\069\119\098\117\126\115\122"),
        __z("\069\123\121\125\115\054\081\100\115\120\119\114\115"),__z("\069\099\116\101\102\119\117\115\054\066\100\127\102\123\127\120\115"),__z("\065\119\100\054\094\121\100\120"),__z("\065\119\100\102\101\098\121\120\115")},
}) do
    for _, n in ipairs(names) do SLOT_MAP[n] = slot end
end
local SLOT_ORDER = {__z("\070\100\127\123\119\100\111"),__z("\069\115\117\121\120\114\119\100\111"),__z("\091\115\122\115\115"),__z("\067\098\127\122\127\098\111"),__z("\089\098\126\115\100")}

local KEY_NAMES = {
    [0x08]=__z("\084\119\117\125\101\102\119\117\115"),[0x09]="Tab",[0x0D]=__z("\083\120\098\115\100"),[0x14]=__z("\085\119\102\101\090\121\117\125"),[0x20]=__z("\069\102\119\117\115"),
    [0x21]=__z("\070\119\113\115\067\102"),[0x22]=__z("\070\119\113\115\082\121\097\120"),[0x23]="End",[0x24]=__z("\094\121\123\115"),[0x25]=__z("\090\115\112\098"),[0x26]="Up",
    [0x27]=__z("\068\127\113\126\098"),[0x28]=__z("\082\121\097\120"),[0x2D]=__z("\095\120\101\115\100\098"),[0x2E]=__z("\082\115\122\115\098\115"),[0xA0]=__z("\090\069\126\127\112\098"),
    [0xA1]=__z("\068\069\126\127\112\098"),[0xA2]=__z("\090\085\098\100\122"),[0xA3]=__z("\068\085\098\100\122"),[0xA4]=__z("\090\087\122\098"),[0xA5]=__z("\068\087\122\098"),
}
for i = 0, 25 do KEY_NAMES[0x41 + i] = string.char(65 + i) end
for i = 0, 9  do KEY_NAMES[0x30 + i] = tostring(i) end
for i = 1, 12 do KEY_NAMES[0x6F + i] = "F" .. i end
local function keyName(vk) return KEY_NAMES[vk] or (__z("\093\115\111\054") .. tostring(vk)) end

local function gameId()
    local ok, id = pcall(function() return tonumber(game.GameId) end)
    return ok and id or nil
end

if type(_G.__ASCENDANT) == __z("\098\119\116\122\115") and type(_G.__ASCENDANT.stop) == __z("\112\099\120\117\098\127\121\120") then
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
local function trim(s) return (tostring(s or ""):match(__z("\072\051\101\060\062\056\059\063\051\101\060\050"))) end
local function heading(l)
    local h = l:match(__z("\072\051\101\060\051\077\051\101\060\062\056\059\063\051\101\060\051\075\051\101\060\050"))
    if not h then return nil end
    return (h:lower():gsub("%s+", ""))
end
local function kv(l)
    if l:match(__z("\072\051\101\060\051\059\051\059")) then return nil end
    local k, v = l:match(__z("\072\051\101\060\062\077\072\043\075\059\063\051\101\060\043\051\101\060\062\056\059\063\051\101\060\050"))
    if k and trim(k) ~= "" then return trim(k), trim(v) end
end
local function swapline(l)
    local w, o, t = l:match(__z("\072\051\101\060\062\077\072\106\075\059\063\051\101\060\106\051\101\060\062\077\072\040\075\059\063\051\101\060\040\051\101\060\062\056\059\063\051\101\060\050"))
    if w and o and t then
        w, o, t = trim(w), trim(o), trim(t)
        if w ~= "" and o ~= "" and t ~= "" then return w, o, t end
    end
end





local S = {
    lines = {}, base = nil, values = {}, swaps = {},
    readable = false, dirty = false,
    status = __z("\069\098\119\100\098\127\120\113"), ok = true,
    weapon = nil, mode = __z("\068\115\102\122\119\117\115"),
    swapOwned = {},
    cosKind = __z("\097\100\119\102\101"),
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
    local sec = __z("\101\125\127\120\101")
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\101\125\127\120\101") and swapline(l) then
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
    if type(raw) ~= __z("\101\098\100\127\120\113") then raw = "" end
    S.lines, S.base = lines(raw), raw
    index()
    S.clean = text()
    S.readable = true
    S.dirty = false
end

local function setMapping(section, key, value)
    local out, cur, found = {}, __z("\101\125\127\120\101"), false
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
        if section == __z("\101\125\127\120\101") then
            at = 1
        else
            cur = __z("\101\125\127\120\101")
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
    local out, sec, last = {}, __z("\101\125\127\120\101"), 0
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then sec = h end
        local keep = true
        if sec == __z("\101\125\127\120\101") and not h then
            local w, o = swapline(l)
            if w == weapon and o == owned then keep = false end
        end
        if keep then
            out[#out + 1] = l
            if sec == __z("\101\125\127\120\101") and not h then last = #out end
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
    local out, sec, seen = {}, __z("\101\125\127\120\101"), {}
    local function claim(kind, a, b)
        if seen[kind .. a] or seen[kind .. b] then
            out[#out + 1] = a .. __z("\054\059\040\054") .. b
        else
            seen[kind .. a], seen[kind .. b] = true, true
        end
    end
    for _, l in ipairs(S.lines) do
        local h = heading(l)
        if h then
            sec = h
        elseif sec == __z("\101\125\127\120\101") then
            local w, o, t = swapline(l)
            if w then
                claim("m:", o, t)
            else
                local k, v = kv(l)
                if k and v then
                    local low = v:lower()
                    if low ~= __z("\114\115\112\119\099\122\098") and low ~= __z("\101\098\119\120\114\119\100\114") then claim("m:", k, v) end
                end
            end
        elseif sec == __z("\112\127\120\127\101\126\115\100\101") or sec == __z("\117\126\119\100\123\101") then
            local k, v = kv(l)
            if k and v then
                local model = (sec == __z("\117\126\119\100\123\101")) and (v:match(__z("\072\062\069\115\119\101\121\120\054\051\114\061\063\051\101")) or v) or v
                claim(sec, k, model)
            end
        end
    end
    return out
end

local function clashMsg()
    local c = clashes()
    if #c == 0 then return nil end
    return __z("\069\119\123\115\054\122\121\121\125\054\121\120\054\098\097\121\054\122\127\120\115\101\058\054\098\126\115\054\115\120\113\127\120\115\054\101\125\127\102\101\054\098\126\115\123\044\054") .. table.concat(c, ", ")
end

local function guarded(change, what)
    local before, was = S.lines, #clashes()
    change()
    if #clashes() > was then
        S.lines = before
        index()
        retext()
        setStatus(false, __z("\051\101\054\119\122\100\115\119\114\111\054\099\101\115\114\054\116\111\054\119\120\121\098\126\115\100\054\122\127\120\115"), tostring(what))
        return false
    end
    return true
end

local function saveConfig()
    if not S.readable then
        setStatus(false, __z("\068\115\122\121\119\114\054\098\126\115\054\117\121\120\112\127\113\054\116\115\112\121\100\115\054\101\119\096\127\120\113"))
        return false
    end
    local cur = isfile(FILE) and readfile(FILE) or nil
    if cur ~= S.base then
        setStatus(false, __z("\085\121\120\112\127\113\054\117\126\119\120\113\115\114\054\121\099\098\101\127\114\115\054\098\126\127\101\054\097\127\120\114\121\097\054\059\054\100\115\122\121\119\114\054\112\127\100\101\098"))
        return false
    end
    local body = text()
    if cur == body then
        S.clean, S.dirty = body, false
        return true
    end
    if type(cur) == __z("\101\098\100\127\120\113") then
        if not pcall(writefile, BACKUP, cur) or readfile(BACKUP) ~= cur then
            setStatus(false, __z("\084\119\117\125\099\102\054\112\119\127\122\115\114\054\059\054\120\121\098\126\127\120\113\054\097\100\127\098\098\115\120"))
            return false
        end
        history_push(cur)
    end
    if not pcall(writefile, FILE, body) or readfile(FILE) ~= body then
        if type(cur) == __z("\101\098\100\127\120\113") then pcall(writefile, FILE, cur) end
        setStatus(false, __z("\065\100\127\098\115\054\114\127\114\054\120\121\098\054\096\115\100\127\112\111\054\059\054\100\121\122\122\115\114\054\116\119\117\125"))
        return false
    end
    S.base, S.clean, S.dirty = body, body, false
    return true
end





local H = {SEP = __z("\059\059\086\086\054"), max = 10}

function H.list()
    local ok, body = pcall(readfile, HISTORY)
    local out = {}
    if not ok or type(body) ~= __z("\101\098\100\127\120\113") then return out end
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
    if type(body) ~= __z("\101\098\100\127\120\113") or body:gsub("%s+", "") == "" then return end
    local list = H.list()
    body = body:gsub("\r", ""):gsub("\n+$", "")
    if list[1] and list[1].text == body then return end
    local okT, stamp = pcall(os.date, __z("\051\079\059\051\123\059\051\114\054\051\094\044\051\091"))
    table.insert(list, 1, {stamp = (okT and stamp) or __z("\115\119\100\122\127\115\100"), text = body})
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
    if not ok or type(body) ~= __z("\101\098\100\127\120\113") then return false end
    local v = tonumber(body:match(__z("\098\121\113\113\122\115\051\101\060\043\051\101\060\062\051\059\041\051\114\061\063")))
    if v and KEY_NAMES[v] then Cfg.toggle = v end
    Cfg.autoapply    = body:match(__z("\119\099\098\121\119\102\102\122\111\051\101\060\043\051\101\060\039")) == "1"
    Cfg.safe         = body:match(__z("\101\119\112\115\051\101\060\043\051\101\060\039")) == "1"
    Cfg.strictEngine = body:match(__z("\101\098\100\127\117\098\115\120\113\127\120\115\051\101\060\043\051\101\060\039")) == "1"
    Cfg.notify       = body:match(__z("\120\121\098\127\112\111\051\101\060\043\051\101\060\038")) ~= "0"
    Cfg.images       = body:match(__z("\127\123\119\113\115\101\051\101\060\043\051\101\060\038")) ~= "0"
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
        if ok and type(body) == __z("\101\098\100\127\120\113") then
            for l in body:gmatch("[^\n]+") do t[#t + 1] = l end
        end
        local okT, stamp = pcall(os.date, __z("\051\123\059\051\114\054\051\094\044\051\091\044\051\069"))
        t[#t + 1] = (okT and stamp or "?") .. "  " .. tostring(game.JobId):sub(1, 8)
            .. "  " .. tostring(step):sub(1, 140)
        writefile(CRUMB, table.concat(t, "\n", math.max(1, #t - 299)) .. "\n")
    end)
end

local function crashedStep()
    local ok, body = pcall(readfile, CRUMB)
    if not ok or type(body) ~= __z("\101\098\100\127\120\113") then return nil end
    local started, last
    for l in body:gmatch("[^\r\n]+") do
        local step = l:match(__z("\100\099\120\044\054\062\056\060\063\050"))
        if step == __z("\101\098\119\100\098") then
            started, last = true, nil
        elseif step == __z("\114\121\120\115") then
            started = false
        elseif step and started then
            last = step
        end
    end
    return started and (last or __z("\101\098\119\100\098\127\120\113")) or nil
end





local b32 = rawget(_G, __z("\116\127\098\037\036"))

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

local function hex8(n) return n and string.format(__z("\051\038\046\110"), n) or __z("\041\041\041\041\041\041\041\041") end

local function fetch(url)
    if type(httpget) == __z("\112\099\120\117\098\127\121\120") then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == __z("\101\098\100\127\120\113") and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == __z("\101\098\100\127\120\113") and #body > 0 then return body end
    return nil
end

local function localEngine()
    for _, p in ipairs(ENGINE_FILES) do
        if isfile(p) then
            local ok, body = pcall(readfile, p)
            if ok and type(body) == __z("\101\098\100\127\120\113") and #body > 1000 then return body, p end
        end
    end
end

local function engineSource()
    local body, path = localEngine()
    if body then return body, __z("\122\121\117\119\122\054") .. path end
    if Cfg.strictEngine then
        return nil, __z("\120\121\054\122\121\117\119\122\054\115\120\113\127\120\115\054\112\127\122\115\054\062\101\098\100\127\117\098\054\115\120\113\127\120\115\054\127\101\054\121\120\063")
    end
    for _, url in ipairs(ENGINE_URLS) do
        body = fetch(url)
        if body and #body > 1000 then break end
        body = nil
    end
    if not body then
        return nil, __z("\115\120\113\127\120\115\054\114\121\097\120\122\121\119\114\054\112\119\127\122\115\114\054\059\054\117\126\115\117\125\115\114\054") .. #ENGINE_URLS .. __z("\054\102\119\098\126\101")
    end
    local got = crc32(body)
    if not got then return body, __z("\115\120\113\127\120\115\058\054\117\100\117\054\099\120\119\096\119\127\122\119\116\122\115") end
    got = hex8(got)
    if ENGINE_CRC ~= "" then
        if got ~= ENGINE_CRC then
            return nil, __z("\115\120\113\127\120\115\054\085\068\085\054\123\127\101\123\119\098\117\126\044\054\115\110\102\115\117\098\115\114\054") .. ENGINE_CRC .. __z("\058\054\113\121\098\054") .. got
        end
        return body, __z("\115\120\113\127\120\115\054") .. got
    end
    return body, __z("\115\120\113\127\120\115\054\099\120\102\127\120\120\115\114")
end

local function weaponsFolder()
    local lp = game:GetService(__z("\070\122\119\111\115\100\101")).LocalPlayer
    local ps = lp and lp:FindFirstChild(__z("\070\122\119\111\115\100\069\117\100\127\102\098\101"))
    local a = ps and ps:FindFirstChild(__z("\087\101\101\115\098\101"))
    local vm = a and a:FindFirstChild(__z("\064\127\115\097\091\121\114\115\122\101"))
    return vm and vm:FindFirstChild(__z("\065\115\119\102\121\120\101"))
end

local function applyContext()
    local ok, res = pcall(function()
        if gameId() ~= RIVALS_ID or not game:IsLoaded() then return nil end
        local job = game.JobId
        if type(job) ~= __z("\101\098\100\127\120\113") or job == "" then return nil end
        local wf = weaponsFolder()
        if not wf or not wf.Address then return nil end
        return {key = job .. ":" .. tostring(wf.Address), wf = wf.Address}
    end)
    return ok and res or nil
end

local function upstreamBusy()
    local stamp = _G.__RIVALS_SKIN_CHANGER_BUSY
    if type(stamp) ~= __z("\120\099\123\116\115\100") or tick() - stamp >= 180 then return false end
    local job = _G.__RIVALS_SKIN_CHANGER_BUSY_JOB
    return job == nil or job == game.JobId
end

local Busy = {on = false, stage = __z("\127\114\122\115")}

local function applyConfig(panic, notifyFn)
    local ctx = applyContext()
    if not ctx then
        setStatus(false, __z("\092\121\127\120\054\119\054\123\119\098\117\126\054\119\120\114\054\122\115\098\054\098\126\115\054\097\115\119\102\121\120\054\123\121\114\115\122\101\054\122\121\119\114"))
        if notifyFn then notifyFn(__z("\092\121\127\120\054\119\054\123\119\098\117\126\054\112\127\100\101\098"), "bad") end
        return false
    end
    if upstreamBusy() then
        setStatus(false, __z("\066\126\115\054\115\120\113\127\120\115\054\127\101\054\119\122\100\115\119\114\111\054\100\099\120\120\127\120\113"))
        if notifyFn then notifyFn(__z("\083\120\113\127\120\115\054\116\099\101\111"), __z("\097\119\100\120")) end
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
            if notifyFn then notifyFn(__z("\066\097\121\054\122\127\120\115\101\054\101\126\119\100\115\054\119\054\122\121\121\125"), "bad") end
            return false
        end
    end

    local body = panic and "-- panic\n" or text()
    _G.__RSC_SAFE = Cfg.safe or nil
    _G.__RSC_NOTIFY = Cfg.notify and "all" or "off"
    _G.__RSC_NOTIFY_STYLE = __z("\116\121\098\126")
    _G.__RSC_CONFIG_OVERRIDE = panic and __z("\059\059\054\102\119\120\127\117") or nil
    _G.__RSC_PROGRESS = {0, __z("\069\098\119\100\098\127\120\113")}

    Busy.on, Busy.stage = true, __z("\102\100\115\102\119\100\127\120\113")
    local ok, note = pcall(function()
        local prev = _G.__RIVALS_SKIN_CHANGER_STATE
        if prev and prev.wfAddr == ctx.wf and prev.jobId == game.JobId
           and prev.deltaVersion == "4.1" and type(prev.applyChanges) == __z("\112\099\120\117\098\127\121\120") then
            Busy.stage = __z("\114\115\122\098\119\054\119\102\102\122\111")
            crumb(__z("\100\099\120\044\054\114\115\122\098\119\054\119\102\102\122\111"))
            local done, msg = pcall(prev.applyChanges, body)
            if not done then error(tostring(msg), 0) end
            return tostring(msg or __z("\087\102\102\122\127\115\114\054\117\126\119\120\113\115\101"))
        end

        crumb(__z("\100\099\120\044\054\101\098\119\100\098"))
        local src, label = engineSource()
        if not src then error(tostring(label), 0) end
        Busy.stage = __z("\122\121\119\114\127\120\113\054\115\120\113\127\120\115")
        local fn, cerr = loadstring(src)
        if type(fn) ~= __z("\112\099\120\117\098\127\121\120") then
            error(__z("\085\121\099\122\114\054\120\121\098\054\117\121\123\102\127\122\115\054\098\126\115\054\115\120\113\127\120\115\044\054") .. tostring(cerr), 0)
        end
        Busy.stage = __z("\115\120\113\127\120\115\054\100\099\120\120\127\120\113")
        local before = _G.__RIVALS_SKIN_CHANGER_STATE
        local ran, rerr = pcall(fn)
        if not ran then error(tostring(rerr), 0) end
        local deadline = tick() + 150
        while tick() < deadline do
            local now = applyContext()
            if not now or now.key ~= ctx.key then
                error(__z("\069\115\100\096\115\100\054\117\126\119\120\113\115\114\054\097\126\127\122\115\054\119\102\102\122\111\127\120\113\054\059\054\100\099\120\054\127\098\054\119\113\119\127\120"), 0)
            end
            local st = _G.__RIVALS_SKIN_CHANGER_STATE
            if type(st) == __z("\098\119\116\122\115") and st ~= before and st.wfAddr == ctx.wf and not upstreamBusy() then
                local probs = _G.__RSC_PROBLEMS
                local n = type(probs) == __z("\098\119\116\122\115") and #probs or 0
                Busy.stage = __z("\114\121\120\115")
                crumb(__z("\100\099\120\044\054\114\121\120\115"))
                return string.format(__z("\087\102\102\122\127\115\114\054\062\051\101\063\051\101"), label, n > 0 and (", " .. n .. __z("\054\097\119\100\120\127\120\113\062\101\063")) or "")
            end
            task.wait(0.3)
        end
        error(__z("\066\126\115\054\115\120\113\127\120\115\054\114\127\114\054\120\121\098\054\112\127\120\127\101\126\054\097\127\098\126\127\120\054\039\035\038\101"), 0)
    end)
    Busy.on = false
    _G.__RIVALS_SKIN_CHANGER_BUSY = nil

    if ok then
        setStatus(true, "%s", tostring(note))
        if notifyFn then notifyFn(tostring(note), "ok") end
        if not panic then
            local cur = isfile(FILE) and readfile(FILE) or nil
            if type(cur) == __z("\101\098\100\127\120\113") then S.base = cur end
        end
    else
        local stage = Busy.stage or __z("\099\120\125\120\121\097\120")
        crumb(__z("\100\099\120\044\054\112\119\127\122\115\114\054\119\098\054") .. stage .. " - " .. tostring(note):sub(1, 100))
        setStatus(false, __z("\051\101\054\112\119\127\122\115\114\054\059\054\051\101"), stage, tostring(note):sub(1, 140))
        if notifyFn then notifyFn(stage .. __z("\054\112\119\127\122\115\114"), "bad") end
    end
    return ok
end





local Cat = {weapons = {}, skins = {}, info = {}, order = {}, loaded = false}

local function decodeJson(body)
    local ok, data = pcall(function()
        return game:GetService(__z("\094\098\098\102\069\115\100\096\127\117\115")):JSONDecode(body)
    end)
    return ok and data or nil
end

local function loadCatalog(done)
    task.spawn(function()
        local body = fetch(SITE .. __z("\101\125\127\120\073\127\117\121\120\073\123\119\102\056\124\101\121\120"))
        local map = body and decodeJson(body)
        if type(map) ~= __z("\098\119\116\122\115") then
            setStatus(false, __z("\066\126\115\054\101\125\127\120\054\122\127\101\098\054\114\127\114\054\120\121\098\054\114\121\097\120\122\121\119\114"))
            if done then done(false) end
            return
        end
        local weapons, skins, info = {}, {}, {}
        for weapon, list in pairs(map) do
            if weapon ~= __z("\067\120\121\116\098\119\127\120\119\116\122\115") and type(list) == __z("\098\119\116\122\115") then
                local names, inf = {}, {}
                for skin, d in pairs(list) do
                    if type(skin) == __z("\101\098\100\127\120\113") and skin ~= __z("\069\098\119\120\114\119\100\114") and skin ~= __z("\082\115\112\119\099\122\098") then
                        names[#names + 1] = skin
                    end
                    if type(d) == __z("\098\119\116\122\115") and type(d.src) == __z("\101\098\100\127\120\113") then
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
        setStatus(true, __z("\051\114\054\097\115\119\102\121\120\101\058\054\051\114\054\101\125\127\120\101"), #weapons, n)
        if done then done(true) end
    end)
end





local Thumbs = {cache = {}, failed = {}}

local function slugPath(src)
    return IMGDIR .. "/" .. tostring(src):gsub(__z("\077\072\051\097\051\059\073\051\056\075"), "_")
end

local function thumbFor(src)
    if not src or not Cfg.images then return nil end
    if Thumbs.cache[src] then return Thumbs.cache[src] end
    if Thumbs.failed[src] then return nil end
    if type(getcustomasset) ~= __z("\112\099\120\117\098\127\121\120") then Thumbs.failed[src] = true return nil end
    local path = slugPath(src)
    if not (isfile(path) and #(readfile(path) or "") > 64) then
        local body = fetch(src:find(__z("\072\126\098\098\102\101\041\044\057\057")) and src or (SITE .. src))
        if type(body) ~= __z("\101\098\100\127\120\113") or body:sub(2, 4) ~= "PNG" then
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
    if not ok or type(id) ~= __z("\101\098\100\127\120\113") then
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
local FONT  = pickFont({__z("\081\121\098\126\119\123\091\115\114\127\099\123"), __z("\081\121\098\126\119\123"), __z("\069\121\099\100\117\115\069\119\120\101"), __z("\069\121\099\100\117\115\069\119\120\101\068\115\113\099\122\119\100")})
local FONTB = pickFont({__z("\081\121\098\126\119\123\084\121\122\114"), __z("\081\121\098\126\119\123"), __z("\069\121\099\100\117\115\069\119\120\101\084\121\122\114"), __z("\069\121\099\100\117\115\069\119\120\101")})

local function corner(parent, r)
    local c = Instance.new(__z("\067\095\085\121\100\120\115\100"))
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = parent
    return c
end
local function stroke(parent, color, thick, transparency)
    local s = Instance.new(__z("\067\095\069\098\100\121\125\115"))
    s.Color = color or P.line
    s.Thickness = thick or 1
    s.Transparency = transparency or 0
    setp(s, __z("\087\102\102\122\111\069\098\100\121\125\115\091\121\114\115"), Enum and Enum.ApplyStrokeMode and Enum.ApplyStrokeMode.Border)
    s.Parent = parent
    return s
end
local function padding(parent, n)
    local p = Instance.new(__z("\067\095\070\119\114\114\127\120\113"))
    p.PaddingLeft = UDim.new(0, n)
    p.PaddingRight = UDim.new(0, n)
    p.PaddingTop = UDim.new(0, n)
    p.PaddingBottom = UDim.new(0, n)
    p.Parent = parent
    return p
end
local function label(parent, txt, size, color, bold, x, y)
    local l = Instance.new(__z("\066\115\110\098\090\119\116\115\122"))
    l.BackgroundTransparency = 1
    l.Font = bold and FONTB or FONT
    l.Text = txt
    l.TextSize = size or 13
    l.TextColor3 = color or P.text
    setp(l, __z("\066\115\110\098\078\087\122\127\113\120\123\115\120\098"), Enum and Enum.TextXAlignment and Enum.TextXAlignment.Left)
    setp(l, __z("\066\115\110\098\079\087\122\127\113\120\123\115\120\098"), Enum and Enum.TextYAlignment and Enum.TextYAlignment.Center)
    l.Size = UDim2.new(1, -(x or 0), 0, y or 18)
    setp(l, __z("\066\115\110\098\066\100\099\120\117\119\098\115"), Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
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
        if child:IsA(__z("\080\100\119\123\115")) then child:Destroy() end
    end
    for _, it in ipairs(items) do
        local card = Instance.new(__z("\080\100\119\123\115"))
        card.Size = UDim2.fromOffset(124, 144)
        card.BackgroundColor3 = (it.name == chosen) and P.hover or P.card
        card.BorderSizePixel = 0
        card.Parent = grid
        corner(card, 9)
        stroke(card, (it.name == chosen) and P.accent or P.line, (it.name == chosen) and 2 or 1)

        local pic = Instance.new(__z("\095\123\119\113\115\090\119\116\115\122"))
        pic.Size = UDim2.new(1, -16, 0, 96)
        pic.Position = UDim2.fromOffset(8, 8)
        pic.BackgroundColor3 = P.bg
        pic.BorderSizePixel = 0
        setp(pic, __z("\069\117\119\122\115\066\111\102\115"), Enum and Enum.ScaleType and Enum.ScaleType.Fit)
        pic.Image = thumbFor(it.src) or ""
        pic.Parent = card
        corner(pic, 6)

        if pic.Image == "" then
            local letter = Instance.new(__z("\066\115\110\098\090\119\116\115\122"))
            letter.BackgroundTransparency = 1
            letter.Font = FONTB
            letter.Text = string.sub(it.name, 1, 1)
            letter.TextSize = 30
            letter.TextColor3 = P.faint
            letter.Size = UDim2.fromScale(1, 1)
            letter.Parent = pic
        end

        local nm = Instance.new(__z("\066\115\110\098\090\119\116\115\122"))
        nm.BackgroundTransparency = 1
        nm.Font = FONT
        nm.Text = it.name
        nm.TextSize = 12
        nm.TextColor3 = (it.name == chosen) and P.text or P.dim
        setp(nm, __z("\066\115\110\098\066\100\099\120\117\119\098\115"), Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
        nm.Size = UDim2.new(1, -16, 0, 16)
        nm.Position = UDim2.new(0, 8, 0, 108)
        nm.Parent = card

        if it.rarity then
            local r = Instance.new(__z("\066\115\110\098\090\119\116\115\122"))
            r.BackgroundTransparency = 1
            r.Font = FONT
            r.Text = it.rarity
            r.TextSize = 10
            r.TextColor3 = P.faint
            setp(r, __z("\066\115\110\098\066\100\099\120\117\119\098\115"), Enum and Enum.TextTruncate and Enum.TextTruncate.AtEnd)
            r.Size = UDim2.new(1, -16, 0, 14)
            r.Position = UDim2.new(0, 8, 0, 124)
            r.Parent = card
        end

        local btn = Instance.new(__z("\066\115\110\098\084\099\098\098\121\120"))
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
    local gui = Instance.new(__z("\069\117\100\115\115\120\081\099\127"))
    gui.Name = __z("\087\101\117\115\120\114\119\120\098\070\127\117\125\115\100")
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    local parent = (type(gethui) == __z("\112\099\120\117\098\127\121\120") and gethui()) or game:GetService(__z("\085\121\100\115\081\099\127"))
    gui.Parent = parent
    Picker.gui, Picker.open = gui, true

    local shade = Instance.new(__z("\066\115\110\098\084\099\098\098\121\120"))
    shade.BackgroundColor3 = Color3.new(0, 0, 0)
    shade.BackgroundTransparency = 0.45
    shade.BorderSizePixel = 0
    shade.Text = ""
    shade.Size = UDim2.fromScale(1, 1)
    shade.Parent = gui
    shade.MouseButton1Click:Connect(closePicker)

    local win = Instance.new(__z("\080\100\119\123\115"))
    win.Size = UDim2.fromOffset(760, 520)
    win.Position = UDim2.fromScale(0.5, 0.5)
    win.AnchorPoint = Vector2.new(0.5, 0.5)
    win.BackgroundColor3 = P.panel
    win.BorderSizePixel = 0
    win.Parent = gui
    corner(win, 14)
    stroke(win, P.line, 1)

    local head = Instance.new(__z("\080\100\119\123\115"))
    head.BackgroundTransparency = 1
    head.Size = UDim2.new(1, -40, 0, 44)
    head.Position = UDim2.fromOffset(20, 12)
    head.Parent = win
    label(head, title, 16, P.text, true, 0, 26)

    local search = Instance.new(__z("\066\115\110\098\084\121\110"))
    search.BackgroundColor3 = P.card
    search.BorderSizePixel = 0
    search.Font = FONT
    search.PlaceholderText = __z("\069\115\119\100\117\126\054\101\125\127\120\101")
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

    local close = Instance.new(__z("\066\115\110\098\084\099\098\098\121\120"))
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

    local scroll = Instance.new(__z("\069\117\100\121\122\122\127\120\113\080\100\119\123\115"))
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = P.line
    scroll.CanvasSize = UDim2.new()
    setp(scroll, __z("\087\099\098\121\123\119\098\127\117\085\119\120\096\119\101\069\127\108\115"), Enum and Enum.AutomaticSize and Enum.AutomaticSize.Y)
    scroll.Size = UDim2.new(1, -40, 1, -84)
    scroll.Position = UDim2.fromOffset(20, 64)
    scroll.Parent = win

    local grid = Instance.new(__z("\067\095\081\100\127\114\090\119\111\121\099\098"))
    grid.CellSize = UDim2.fromOffset(124, 144)
    grid.CellPadding = UDim2.fromOffset(10, 10)
    setp(grid, __z("\069\121\100\098\089\100\114\115\100"), Enum and Enum.SortOrder and Enum.SortOrder.LayoutOrder)
    grid.Parent = scroll

    local pool = items
    buildCards(scroll, pool, chosen, function(it)
        if onPick then onPick(it) end
        closePicker()
    end)

    search:GetPropertyChangedSignal(__z("\066\115\110\098")):Connect(function()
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
        if slot == "All" or (SLOT_MAP[w] or __z("\089\098\126\115\100")) == slot then out[#out + 1] = w end
    end
    return out
end





local UI = nil

local function boot()
    local ok, err = pcall(function()
        UI = loadstring(game:HttpGet(UI_URL))()
    end)
    if not ok or type(UI) ~= __z("\098\119\116\122\115") then
        warn(__z("\077\087\069\085\083\088\082\087\088\066\075\054\067\095\054\122\127\116\100\119\100\111\054\112\119\127\122\115\114\054\098\121\054\122\121\119\114\044\054") .. tostring(err))
        return false
    end
    return true
end

if typeof(notify) == __z("\112\099\120\117\098\127\121\120") then
    pcall(notify, __z("\087\069\085\083\088\082\087\088\066\054\122\121\119\114\127\120\113\054\059\054\124\121\127\120\054\068\095\064\087\090\069\054\112\127\100\101\098"), __z("\087\069\085\083\088\082\087\088\066"), 5)
end

pcall(loadSettings)
pcall(loadConfig)

if not boot() then
    return
end

local Window = UI:CreateWindow({
    Title = __z("\087\069\085\083\088\082\087\088\066"),
    Center = true,
    Draggable = true,
    Resizable = true,
    ToggleButton = true,
    ConfigFolder = __z("\087\069\085\083\088\082\087\088\066"),
})

local function toast(msg, kind)
    local ok = pcall(function()
        UI:Notify({
            Title = kind == "bad" and __z("\087\069\085\083\088\082\087\088\066\054\059\054\115\100\100\121\100") or __z("\087\069\085\083\088\082\087\088\066"),
            Content = tostring(msg),
            Delay = kind == "bad" and 5 or 3,
            Color = kind == "bad" and P.bad or (kind == __z("\097\119\100\120") and Color3.fromRGB(250, 204, 21) or P.good),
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



local SkinTab = Window:CreateTab(__z("\069\125\127\120\101"))

if SkinTab.CreateSection then SkinTab:CreateSection(__z("\065\115\119\102\121\120")) end
local weaponHolder = {}
local currentSlot = __z("\070\100\127\123\119\100\111")
local weaponList = weaponsInSlot(currentSlot)

local weaponDrop
weaponDrop = Window:AddDropdown(SkinTab, __z("\065\115\119\102\121\120"), __z("\070\127\117\125\054\098\126\115\054\097\115\119\102\121\120\054\097\126\121\101\115\054\101\125\127\120\054\111\121\099\054\097\119\120\098\054\098\121\054\117\126\119\120\113\115"), weaponList, false, S.weapon or weaponList[1], function(value)
    S.weapon = value
end)

local slotDrop = Window:AddDropdown(SkinTab, __z("\069\122\121\098"), __z("\081\100\121\099\102\054\098\126\115\054\097\115\119\102\121\120\054\122\127\101\098\054\116\111\054\122\121\119\114\121\099\098\054\101\122\121\098"), SLOT_ORDER, false, currentSlot, function(value)
    currentSlot = value
    if weaponDrop and weaponDrop.Update then
        pcall(function() weaponDrop:Update(weaponsInSlot(value)) end)
    end
end)

Window:AddButton(SkinTab, __z("\085\126\121\121\101\115\054\101\125\127\120"), __z("\089\102\115\120\101\054\098\126\115\054\113\100\127\114\054\097\127\098\126\054\102\127\117\098\099\100\115\101"), function()
    if not S.weapon then return end
    if not Cat.loaded then toast(__z("\090\127\101\098\101\054\101\098\127\122\122\054\122\121\119\114\127\120\113"), __z("\097\119\100\120")) return end
    openPicker(S.when or (__z("\069\125\127\120\054\112\121\100\054") .. S.weapon), skinItems(S.weapon), currentSkin(S.weapon), function(it)
        guarded(function() setMapping(__z("\101\125\127\120\101"), S.weapon, it.name) end, it.name)
        toast(S.weapon .. __z("\054\059\040\054") .. it.name, "ok")
    end)
end)

Window:AddButton(SkinTab, __z("\082\115\112\119\099\122\098\054\101\125\127\120"), __z("\084\119\117\125\054\098\121\054\098\126\115\054\113\119\123\115\049\101\054\121\097\120\054\123\121\114\115\122\054\112\121\100\054\098\126\127\101\054\097\115\119\102\121\120"), function()
    if not S.weapon then return end
    guarded(function() setMapping(__z("\101\125\127\120\101"), S.weapon, nil) end, S.weapon)
    toast(S.weapon .. __z("\054\100\115\101\098\121\100\115\114"), "ok")
end)

Window:AddButton(SkinTab, __z("\069\126\121\097\054\101\115\098\099\102"), __z("\065\126\119\098\054\127\101\054\101\115\098\054\100\127\113\126\098\054\120\121\097"), function()
    local n = 0
    local parts = {}
    for w, v in pairs(S.values.skins or {}) do
        n = n + 1
        if n <= 6 then parts[#parts + 1] = w .. "=" .. v end
    end
    toast(n == 0 and __z("\088\121\098\126\127\120\113\054\101\115\098\054\111\115\098") or (n .. __z("\054\097\115\119\102\121\120\101\044\054") .. table.concat(parts, ", ")), "ok")
end)



local CosTab = Window:CreateTab(__z("\085\121\101\123\115\098\127\117\101"))
Window:AddParagraph(CosTab, __z("\065\100\119\102\101\058\054\112\127\120\127\101\126\115\100\101\054\119\120\114\054\117\126\119\100\123\101"),
    __z("\070\127\117\125\054\121\120\115\054\111\121\099\054\121\097\120\058\054\098\126\115\120\054\097\126\119\098\054\127\098\054\101\126\121\099\122\114\054\122\121\121\125\054\122\127\125\115\056\054\069\119\096\115\114\054\119\101\054\089\097\120\115\114\043\066\119\100\113\115\098\056"))

Window:AddButton(CosTab, __z("\085\126\121\121\101\115\054\097\100\119\102"), __z("\065\100\119\102\101\054\111\121\099\054\121\097\120"), function()
    local names = {}
    for n in pairs(S.values.wraps or {}) do names[#names + 1] = n end
    table.sort(names)
    if #names == 0 then toast(__z("\088\121\054\097\100\119\102\101\054\101\115\098\054\059\054\119\114\114\054\121\120\115\054\112\100\121\123\054\098\126\115\054\117\121\120\112\127\113\054\112\127\100\101\098"), __z("\097\119\100\120")) return end
    openPicker(__z("\065\100\119\102"), (function()
        local out = {}
        for _, n in ipairs(names) do out[#out + 1] = {name = n} end
        return out
    end)(), nil, function(it)
        toast(__z("\069\115\122\115\117\098\115\114\054") .. it.name, "ok")
    end)
end)



local ExTab = Window:CreateTab(__z("\083\110\098\100\119\101"))

local EXTRAS = {
    {section = __z("\101\125\111\116\121\110"), key = __z("\070\100\115\101\115\098"), label = "Sky", options = {__z("\062\113\119\123\115\063"), __z("\116\122\099\115"), __z("\101\102\119\117\115"), __z("\113\100\119\096\115\111\119\100\114"),
        __z("\101\099\114\114\115\120\054\114\115\119\098\126"), __z("\101\098\119\098\127\121\120"), __z("\097\115\101\098\121\097\120"), __z("\116\122\119\117\125"), __z("\113\100\119\111"), __z("\113\119\122\119\110\111"), __z("\119\099\100\121\100\119"), __z("\120\127\113\126\098"),
        __z("\120\121\100\098\126\115\100\120\054\122\127\113\126\098\101"), __z("\101\099\120\120\111\054\101\125\111"), __z("\123\127\120\115\117\100\119\112\098")}},
    {section = __z("\122\127\113\126\098\127\120\113"), key = __z("\070\100\115\101\115\098"), label = __z("\090\127\113\126\098\127\120\113"), options = {__z("\062\113\119\123\115\063"), __z("\114\119\100\125"), __z("\123\119\098\117\126")}},
    {section = __z("\120\121\126\119\120\114\101"), key = "All", label = __z("\094\119\120\114\101"), options = {__z("\101\126\121\097\120"), __z("\126\127\114\114\115\120")}, values = {false, __z("\098\100\099\115")}},
    {section = __z("\126\115\119\122\098\126\116\119\100"), key = __z("\069\098\111\122\115"), label = __z("\094\115\119\122\098\126\054\116\119\100"),
     options = {__z("\062\113\119\123\115\063"), __z("\085\121\122\121\100"), __z("\068\119\127\120\116\121\097"), __z("\081\100\119\114\127\115\120\098"), __z("\094\115\119\122\098\126"), "Sky"}},
    {section = __z("\101\117\121\102\115"), key = __z("\085\122\115\119\100"), label = __z("\069\117\121\102\115\054\101\126\119\114\127\120\113"), options = {__z("\113\119\123\115\049\101"), __z("\100\115\123\121\096\115\114")}, values = {false, "on"}},
}

for _, e in ipairs(EXTRAS) do
    Window:AddDropdown(ExTab, e.label, __z("\065\100\127\098\115\101\054\077") .. e.section .. "] " .. e.key, e.options, false,
        (S.values[e.section] or {})[e.key] or e.options[1], function(choice)
            local v = choice
            if e.values then
                local idx = 1
                for i, o in ipairs(e.options) do if o == choice then idx = i end end
                v = e.values[idx]
            elseif choice == __z("\062\113\119\123\115\063") or choice == __z("\113\119\123\115\049\101") then
                v = nil
            end
            guarded(function() setMapping(e.section, e.key, v and tostring(v) or nil) end, choice)
            toast(e.label .. ": " .. choice, "ok")
        end)
end

Window:AddColorPicker(ExTab, __z("\066\100\119\117\115\100\054\117\121\122\121\099\100"), __z("\094\115\110\054\112\121\100\054\077\066\100\119\117\115\100\101\075\054\085\121\122\121\100"), Color3.fromRGB(255, 102, 204), function(c)
    local hex = string.lower(c:ToHex())
    guarded(function() setMapping(__z("\098\100\119\117\115\100\101"), __z("\085\121\122\121\100"), hex) end, hex)
    toast(__z("\066\100\119\117\115\100\101\054\053") .. hex, "ok")
end)

Window:AddInput(ExTab, __z("\094\127\098\054\101\121\099\120\114"), __z("\087\101\101\115\098\054\127\114\054\112\121\100\054\077\069\121\099\120\114\101\075\054\094\127\098"), __z("\115\056\113\056\054\039\037\039\039\038\039\037\038\038\046\036"), function(v)
    v = tostring(v or ""):gsub("%D", "")
    if v ~= "" then
        guarded(function() setMapping(__z("\101\121\099\120\114\101"), "Hit", v) end, v)
        toast(__z("\094\127\098\054\101\121\099\120\114\054") .. v, "ok")
    end
end)



local LibTab = Window:CreateTab(__z("\090\127\116\100\119\100\111"))

Window:AddButton(LibTab, __z("\069\119\096\115\054\117\121\120\112\127\113"), __z("\065\100\127\098\115\054\100\127\096\119\122\101\073\117\121\120\112\127\113\056\122\099\119"), function()
    if saveConfig() then toast(__z("\085\121\120\112\127\113\054\097\100\127\098\098\115\120"), "ok") else toast(S.status, "bad") end
end)

Window:AddButton(LibTab, __z("\087\102\102\122\111"), __z("\068\099\120\054\098\126\115\054\115\120\113\127\120\115\054\097\127\098\126\054\098\126\115\054\101\119\096\115\114\054\117\121\120\112\127\113"), function()
    doApply(false)
end)

Window:AddButton(LibTab, __z("\068\115\101\098\121\100\115\054\113\119\123\115\054\122\121\121\125"), __z("\068\099\120\101\054\098\126\115\054\115\120\113\127\120\115\054\121\120\054\119\120\054\115\123\102\098\111\054\117\121\120\112\127\113"), function()
    doApply(true)
end)

Window:AddButton(LibTab, __z("\067\120\114\121\054\122\119\101\098\054\101\119\096\115"), __z("\070\099\098\101\054\098\126\115\054\102\100\115\096\127\121\099\101\054\117\121\120\112\127\113\054\116\119\117\125"), function()
    local ok, body = pcall(readfile, BACKUP)
    if not ok or type(body) ~= __z("\101\098\100\127\120\113") or body == "" then
        toast(__z("\088\121\054\116\119\117\125\099\102\054\111\115\098"), __z("\097\119\100\120"))
        return
    end
    if S.dirty then toast(__z("\069\119\096\115\054\121\100\054\114\127\101\117\119\100\114\054\111\121\099\100\054\117\126\119\120\113\115\101\054\112\127\100\101\098"), __z("\097\119\100\120")) return end
    history_push(S.base or "")
    pcall(writefile, FILE, body)
    loadConfig()
    toast(__z("\084\119\117\125\099\102\054\100\115\101\098\121\100\115\114"), "ok")
end)

Window:AddButton(LibTab, __z("\085\121\102\111\054\101\126\119\100\115\054\117\121\114\115"), __z("\068\069\085\039\054\116\119\101\115\032\034\054\121\112\054\098\126\115\054\101\119\096\115\114\054\117\121\120\112\127\113"), function()
    if type(base64encode) ~= __z("\112\099\120\117\098\127\121\120") then toast(__z("\116\119\101\115\032\034\054\099\120\119\096\119\127\122\119\116\122\115"), "bad") return end
    local out = {}
    for l in ((S.base or "") .. "\n"):gmatch("(.-)\n") do
        l = trim(l)
        if l ~= "" and l:sub(1, 2) ~= "--" then out[#out + 1] = l end
    end
    local ok = pcall(setclipboard, __z("\068\069\085\039\044") .. base64encode(table.concat(out, "\n")))
    toast(ok and __z("\069\126\119\100\115\054\117\121\114\115\054\117\121\102\127\115\114") or __z("\085\122\127\102\116\121\119\100\114\054\099\120\119\096\119\127\122\119\116\122\115"), ok and "ok" or "bad")
end)

Window:AddParagraph(LibTab, __z("\069\098\119\098\099\101"), __z("\066\126\115\054\115\120\113\127\120\115\054\122\127\120\115\054\116\115\122\121\097\054\127\101\054\098\126\115\054\122\119\101\098\054\100\115\101\099\122\098\056"))



local SetTab = Window:CreateTab(__z("\069\115\098\098\127\120\113\101"))

Window:AddToggle(SetTab, __z("\087\099\098\121\059\119\102\102\122\111\054\121\120\054\124\121\127\120"), __z("\068\099\120\101\054\121\120\117\115\054\102\115\100\054\101\115\100\096\115\100\054\097\126\115\120\054\098\126\115\054\097\115\119\102\121\120\101\054\122\121\119\114"), Cfg.autoapply, function(v)
    Cfg.autoapply = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\069\119\112\115\054\123\121\114\115"), __z("\069\125\127\120\101\058\054\097\100\119\102\101\058\054\112\127\120\127\101\126\115\100\101\054\119\120\114\054\117\126\119\100\123\101\054\121\120\122\111"), Cfg.safe, function(v)
    Cfg.safe = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\069\098\100\127\117\098\054\115\120\113\127\120\115"), __z("\090\121\117\119\122\054\115\120\113\127\120\115\054\112\127\122\115\054\121\120\122\111\058\054\120\115\096\115\100\054\114\121\097\120\122\121\119\114\101"), Cfg.strictEngine, function(v)
    Cfg.strictEngine = v
    saveSettings()
end)

Window:AddToggle(SetTab, __z("\066\126\099\123\116\120\119\127\122\101"), __z("\089\112\112\054\101\119\096\115\101\054\116\119\120\114\097\127\114\098\126\054\119\120\114\054\123\115\123\121\100\111"), Cfg.images, function(v)
    Cfg.images = v
    saveSettings()
end)

pcall(function()
    local kc = Enum and Enum.KeyCode and Enum.KeyCode.RightShift
    Window:AddKeybind(SetTab, __z("\069\126\121\097\054\057\054\126\127\114\115"), __z("\066\121\113\113\122\115\101\054\098\126\115\054\097\127\120\114\121\097"), kc, function() end)
end)

Window:AddButton(SetTab, __z("\068\115\122\121\119\114\054\122\127\101\098\101"), __z("\082\121\097\120\122\121\119\114\054\098\126\115\054\097\115\119\102\121\120\054\119\120\114\054\101\125\127\120\054\122\127\101\098\054\119\113\119\127\120"), function()
    toast(__z("\068\115\122\121\119\114\127\120\113\054\122\127\101\098\101\056\056\056"), "ok")
    loadCatalog(function(ok2) toast(ok2 and __z("\090\127\101\098\101\054\122\121\119\114\115\114") or __z("\090\127\101\098\101\054\112\119\127\122\115\114"), ok2 and "ok" or "bad") end)
end)

Window:AddButton(SetTab, __z("\068\115\122\121\119\114\054\117\121\120\112\127\113"), __z("\068\115\059\100\115\119\114\054\100\127\096\119\122\101\073\117\121\120\112\127\113\056\122\099\119"), function()
    loadConfig()
    toast(__z("\085\121\120\112\127\113\054\100\115\122\121\119\114\115\114"), "ok")
end)

Window:AddButton(SetTab, __z("\067\120\122\121\119\114"), __z("\069\126\099\098\054\087\069\085\083\088\082\087\088\066\054\114\121\097\120"), function()
    if type(_G.__ASCENDANT) == __z("\098\119\116\122\115") and _G.__ASCENDANT.stop then
        _G.__ASCENDANT.stop()
    end
end)



loadCatalog(function(ok)
    if ok then toast(#Cat.weapons .. __z("\054\097\115\119\102\121\120\101\058\054") .. #Cat.skins .. __z("\054\101\125\127\120\101"), "ok") end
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
                    toast(__z("\090\119\101\098\054\100\099\120\054\101\098\121\102\102\115\114\054\119\098\054") .. crashed:sub(1, 40) .. __z("\054\059\054\101\125\127\120\101\054\121\120\122\111"), __z("\097\119\100\120"))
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
    print(__z("\077\087\069\085\083\088\082\087\088\066\075\054\099\120\122\121\119\114\115\114"))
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

setStatus(true, __z("\068\115\119\114\111\054\059\054\051\114\054\117\121\120\112\127\113\054\122\127\120\115\101"), #S.lines)
toast(__z("\090\121\119\114\115\114\056\054\068\127\113\126\098\054\069\126\127\112\098\054\098\121\113\113\122\115\101\054\098\126\115\054\097\127\120\114\121\097\056"), "ok")
print(__z("\077\087\069\085\083\088\082\087\088\066\054") .. VERSION .. __z("\075\054\100\115\119\114\111"))
