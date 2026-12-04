-- ETHERIUM // EB RECON
-- v1.0.0
--
-- Dumps everything this client can see about "EB" Exercito Brasileiro
-- (place 13132367906), then prints one short summary you can paste back.
--
-- Nothing here changes the game. It reads scripts the place already sent down,
-- enumerates the remotes it exposes, and indexes every string constant in every
-- live closure. That index is the feature list you are looking for.
--
-- Files land in a recon/ folder next to your other executor files.

local VERSION  = "1.0.0"
local OUT      = "recon"
local EB_PLACE = 13132367906

local MAX_SRC  = 4 * 1024 * 1024      -- per script
local MAX_ALL  = 96 * 1024 * 1024     -- total dump budget
local MAX_TBL  = 300                  -- tables per keyword
local SPY_SECS = 90

-- ---------------------------------------------------------------------------
-- plumbing
-- ---------------------------------------------------------------------------

local function envGet(name)
    -- Read the global directly. _G is the shared cross-script table, not the
    -- environment, so rawget(_G, name) is nil even when the global exists.
    if name == "getgc" then return type(getgc) == "function" and getgc or nil end
    if name == "decompile" then return type(decompile) == "function" and decompile or nil end
    if name == "getscriptbytecode" then return type(getscriptbytecode) == "function" and getscriptbytecode or nil end
    if name == "getloadedmodules" then return type(getloadedmodules) == "function" and getloadedmodules or nil end
    if name == "getnilinstances" then return type(getnilinstances) == "function" and getnilinstances or nil end
    if name == "getinstances" then return type(getinstances) == "function" and getinstances or nil end
    if name == "getgenv" then return type(getgenv) == "function" and getgenv or nil end
    if name == "getrawmetatable" then return type(getrawmetatable) == "function" and getrawmetatable or nil end
    if name == "hookmetamethod" then return type(hookmetamethod) == "function" and hookmetamethod or nil end
    if name == "getnamecallmethod" then return type(getnamecallmethod) == "function" and getnamecallmethod or nil end
    if name == "newcclosure" then return type(newcclosure) == "function" and newcclosure or nil end
    if name == "setreadonly" then return type(setreadonly) == "function" and setreadonly or nil end
    if name == "firetouchinterest" then return type(firetouchinterest) == "function" and firetouchinterest or nil end
    return nil
end

local function mkdir(p) pcall(makefolder, p) end
local function put(p, s)
    if type(writefile) ~= "function" then return false end
    local ok = pcall(writefile, p, s)
    if not ok then warn("[RECON] write failed: " .. p) end
    return ok
end
local function stamp()
    local ok, d = pcall(os.date, "%Y-%m-%d %H:%M:%S")
    return "recon " .. (ok and d or "?") .. "\n\n"
end

local function show(v, depth)
    depth = depth or 0
    local t = type(v)
    if t == "string" then
        if #v > 160 then return ("%q.."):format(v:sub(1, 160)) end
        return ("%q"):format(v)
    elseif t == "number" then
        return (v == math.floor(v)) and tostring(v) or string.format("%.4f", v)
    elseif t == "boolean" or t == "nil" then
        return tostring(v)
    elseif typeof(v) == "Instance" then
        local ok, n = pcall(function() return v:GetFullName() end)
        return ok and n or "<instance>"
    elseif t == "function" then
        local ok, n = pcall(function() return debug.info(v, "n") end)
        return "<fn " .. (ok and tostring(n) or "?") .. ">"
    elseif t == "table" then
        if depth >= 2 then return "{...}" end
        local parts, n = {}, 0
        pcall(function()
            for k, x in next, v do
                n = n + 1
                if n > 10 then parts[#parts + 1] = "..." break end
                parts[#parts + 1] = tostring(k) .. "=" .. show(x, depth + 1)
            end
        end)
        return "{" .. table.concat(parts, ", ") .. "}"
    end
    return "<" .. t .. ">"
end

-- ---------------------------------------------------------------------------
-- 1. scripts
-- ---------------------------------------------------------------------------

local function allScripts()
    local out, seen = {}, {}
    local function take(s)
        if seen[s] then return end
        seen[s] = true
        out[#out + 1] = s
    end

    pcall(function()
        for _, d in ipairs(game:GetDescendants()) do
            if d:IsA("BaseScript") then take(d) end
        end
    end)

    -- Scripts parented to nil still hold the place's logic and are invisible to
    -- GetDescendants. This is where a lot of the interesting modules live.
    for _, name in ipairs({"getnilinstances", "getinstances"}) do
        local f = envGet(name)
        if f then
            local ok, list = pcall(f)
            if ok and type(list) == "table" then
                for _, d in ipairs(list) do
                    if typeof(d) == "Instance" and d:IsA("BaseScript") then take(d) end
                end
            end
        end
    end
    return out
end

local function safeName(s)
    local n = select(2, pcall(function() return s:GetFullName() end)) or "script"
    n = tostring(n):gsub("[^%w%-_./]", "_")
    if #n > 140 then n = n:sub(-140) end
    return n
end

-- ---------------------------------------------------------------------------
-- 2. string constants -- the fastest feature index there is
-- ---------------------------------------------------------------------------

local function dumpStrings()
    local getgc = envGet("getgc")
    if not getgc then return 0, nil end

    local seen, closures = {}, 0
    local gc = getgc(false)
    for i, v in ipairs(gc) do
        if type(v) == "function" then
            local ok, consts = pcall(debug.getconstants, v)
            if ok and type(consts) == "table" then
                for _, c in ipairs(consts) do
                    if type(c) == "string" and #c >= 3 and #c < 200 then seen[c] = true end
                end
            end
            closures = closures + 1
        end
        if i % 5000 == 0 then task.wait() end
    end

    local out = {}
    for s in next, seen do out[#out + 1] = s end
    table.sort(out)

    mkdir(OUT)
    put(OUT .. "/strings.txt", stamp() .. table.concat(out, "\n") .. "\n")
    return #out, out
end

-- ---------------------------------------------------------------------------
-- 3. remotes
-- ---------------------------------------------------------------------------

local function dumpRemotes()
    local out = {}
    pcall(function()
        for _, d in ipairs(game:GetDescendants()) do
            if d:IsA("RemoteEvent") or d:IsA("RemoteFunction")
               or d:IsA("UnreliableRemoteEvent") or d:IsA("BindableEvent") then
                local ok, n = pcall(function() return d:GetFullName() end)
                out[#out + 1] = {name = ok and n or "?", class = d.ClassName}
            end
        end
    end)
    table.sort(out, function(a, b) return a.name < b.name end)

    mkdir(OUT)
    local lines = {stamp(), ("%d remotes\n"):format(#out)}
    for _, r in ipairs(out) do
        lines[#lines + 1] = ("%-22s %s"):format(r.class, r.name)
    end
    put(OUT .. "/remotes.txt", table.concat(lines, "\n"))
    return out
end

-- ---------------------------------------------------------------------------
-- 4. dump the scripts
-- ---------------------------------------------------------------------------

local function dumpScripts()
    local decompile = envGet("decompile")
    local bytecode  = envGet("getscriptbytecode")
    local list = allScripts()
    mkdir(OUT)
    mkdir(OUT .. "/scripts")

    local wrote, bytes = 0, 0
    for i, s in ipairs(list) do
        local ext, body
        if decompile then
            local ok, src = pcall(decompile, s)
            if ok and type(src) == "string" and #src > 0 then ext, body = "lua", src end
        end
        if not body and bytecode then
            local ok, bc = pcall(bytecode, s)
            if ok and type(bc) == "string" and #bc > 0 then ext, body = "luac", bc end
        end

        if body and #body <= MAX_SRC and bytes + #body <= MAX_ALL then
            bytes = bytes + #body
            if put(OUT .. "/scripts/" .. safeName(s) .. "." .. ext, body) then
                wrote = wrote + 1
            end
        end
        if i % 20 == 0 then task.wait() end
    end
    return #list, wrote
end

-- ---------------------------------------------------------------------------
-- 5. GC tables by keyword -- the config and state tables
-- ---------------------------------------------------------------------------

local function scanTables(keyword, limit)
    local getgc = envGet("getgc")
    if not getgc then return 0 end
    keyword = tostring(keyword or ""):lower()
    limit = limit or MAX_TBL

    local hits, seen = {}, {}
    for _, v in ipairs(getgc(true)) do
        if type(v) == "table" and not seen[v] then
            seen[v] = true

            local count = 0
            pcall(function() for _ in next, v do count = count + 1 if count > 200 then break end end end)

            if count > 0 then
                local matched = false
                pcall(function()
                    local n = 0
                    for k, x in next, v do
                        n = n + 1
                        if n > 200 then break end
                        if tostring(k):lower():find(keyword, 1, true) then matched = true break end
                        if type(x) == "string" and x:lower():find(keyword, 1, true) then matched = true break end
                    end
                end)

                if matched then
                    local keys = {}
                    pcall(function()
                        local n = 0
                        for k in next, v do
                            n = n + 1
                            if n > 40 then keys[#keys + 1] = "..." break end
                            keys[#keys + 1] = tostring(k)
                        end
                    end)
                    table.sort(keys)
                    hits[#hits + 1] = {keys = keys, n = count}
                    if #hits >= limit then break end
                end
            end
        end
    end

    mkdir(OUT)
    local lines = {stamp(), ("%d tables matching %q\n"):format(#hits, keyword)}
    for i, h in ipairs(hits) do
        lines[#lines + 1] = ("--- [%d] %d keys"):format(i, h.n)
        lines[#lines + 1] = table.concat(h.keys, ", ")
        lines[#lines + 1] = ""
    end
    put(OUT .. "/tables_" .. keyword:gsub("%W", "_") .. ".txt", table.concat(lines, "\n"))
    return #hits
end

-- ---------------------------------------------------------------------------
-- 6. loaded modules -- the game's own data model, keys already resolved
-- ---------------------------------------------------------------------------

local function dumpModules()
    local f = envGet("getloadedmodules")
    if not f then return 0, 0 end
    local ok, list = pcall(f)
    if not ok or type(list) ~= "table" then return 0, 0 end

    mkdir(OUT)
    local lines = {stamp(), ("%d loaded modules\n"):format(#list)}
    local good = 0

    for _, m in ipairs(list) do
        if typeof(m) == "Instance" and m:IsA("ModuleScript") then
            local ok2, res = pcall(require, m)
            if ok2 and type(res) == "table" then
                good = good + 1
                local name = select(2, pcall(function() return m:GetFullName() end))
                lines[#lines + 1] = "--- " .. tostring(name)
                local keys = {}
                pcall(function()
                    for k, v in next, res do
                        if type(k) == "string" then keys[#keys + 1] = k .. " (" .. typeof(v) .. ")" end
                    end
                end)
                table.sort(keys)
                lines[#lines + 1] = table.concat(keys, "\n")
                lines[#lines + 1] = ""
            end
        end
    end

    put(OUT .. "/modules.txt", table.concat(lines, "\n"))
    return good, #list
end

-- ---------------------------------------------------------------------------
-- 7. remote spy -- what a real client actually sends
-- ---------------------------------------------------------------------------

local Spy = {on = false, log = {}, restore = nil}

local function stopSpy()
    if Spy.restore then pcall(Spy.restore) Spy.restore = nil end
    Spy.on = false
end

local function startSpy()
    if Spy.on then return true end
    local rawmt = envGet("getrawmetatable")
    local method = envGet("getnamecallmethod")
    local setro = envGet("setreadonly")
    local nc = envGet("newcclosure")
    if not (rawmt and method) then return false end

    local mt = rawmt(game)
    if not mt then return false end
    local original = mt.__namecall
    if type(original) ~= "function" then return false end

    if setro then pcall(setro, mt, false) end

    local function record(self, args)
        if #Spy.log > 4000 then return end
        local name = select(2, pcall(function() return self:GetFullName() end))
        local parts = {}
        for i = 1, math.min(#args, 6) do parts[#parts + 1] = show(args[i]) end
        Spy.log[#Spy.log + 1] = ("%s.%s(%s)"):format(tostring(name), method(),
            table.concat(parts, ", "))
    end

    local function hook(self, ...)
        local m = method()
        if m == "FireServer" or m == "InvokeServer" then
            pcall(record, self, table.pack(...))
        end
        return original(self, ...)
    end

    local wrapped = nc and nc(hook) or hook
    mt.__namecall = wrapped
    if setro then pcall(setro, mt, true) end

    Spy.restore = function()
        if setro then pcall(setro, mt, false) end
        mt.__namecall = original
        if setro then pcall(setro, mt, true) end
    end
    Spy.on = true
    return true
end

local function dumpSpy()
    stopSpy()
    if #Spy.log == 0 then return 0 end
    mkdir(OUT)
    put(OUT .. "/remote_calls.txt", stamp() .. table.concat(Spy.log, "\n") .. "\n")
    return #Spy.log
end

-- ---------------------------------------------------------------------------
-- run
-- ---------------------------------------------------------------------------

local report = {}


local function main()
    local place = tostring(game.PlaceId)
    print(("[RECON %s] place %s"):format(VERSION, place))
    if tonumber(place) ~= EB_PLACE then
        print("[RECON] this is not EB, running anyway")
    end
    mkdir(OUT)

    local totalScripts, wrote = dumpScripts()

    local remotes = dumpRemotes() or {}
    local strings, list = dumpStrings()
    local modulesGood, modulesAll = dumpModules()

    local keywordHits = {}
    for _, kw in ipairs({"weapon", "gun", "rank", "patente", "vehicle", "carro",
                         "money", "dinheiro", "team", "equipe", "arrest", "prisao",
                         "damage", "dano", "health", "vida", "spawn", "teleport"}) do
        local n = scanTables(kw, 60) or 0
        if n > 0 then keywordHits[#keywordHits + 1] = kw .. " " .. n end
    end

    -- a short, readable index of the strings that look like features
    local interesting = {}
    if list then
        for _, s in ipairs(list) do
            local low = s:lower()
            if #s >= 4 and #s <= 40 and s:match("^[%a][%w_ ]+$") then
                if low:find("rank") or low:find("patente") or low:find("promov")
                   or low:find("arma") or low:find("weapon") or low:find("gun")
                   or low:find("veic") or low:find("carro") or low:find("vehicle")
                   or low:find("dinheiro") or low:find("money") or low:find("cash")
                   or low:find("pris") or low:find("arrest") or low:find("algem")
                   or low:find("trein") or low:find("form") or low:find("march")
                   or low:find("divis") or low:find("farda") or low:find("uniform")
                   or low:find("admin") or low:find("kick") or low:find("ban") then
                    interesting[#interesting + 1] = s
                end
            end
        end
    end
    if #interesting > 0 then
        put(OUT .. "/features.txt", stamp() .. table.concat(interesting, "\n") .. "\n")
    end

    print("")
    print("================ EB RECON ================")
    print(("place      %s"):format(place))
    print(("scripts    %d found, %d written"):format(totalScripts or 0, wrote or 0))
    print(("remotes    %d"):format(#remotes))
    print(("strings    %s"):format(strings or "no getgc"))
    print(("modules    %d of %d returned a table"):format(modulesGood or 0, modulesAll or 0))
    print(("keywords   %s"):format(#keywordHits > 0 and table.concat(keywordHits, ", ") or "none"))
    print(("features   %d candidate names"):format(#interesting))
    print("")
    print("files in " .. OUT .. "/")
    print("  inventory is implicit: scripts/ has one file per script")
    print("  remotes.txt      every remote the client can see")
    print("  strings.txt      every string constant, sorted")
    print("  features.txt     the ones that look like systems")
    print("  modules.txt      keys of every loaded ModuleScript return")
    print("  tables_*.txt     GC tables matching a keyword")
    print("")
    if #remotes > 0 then
        print("first 15 remotes:")
        for i = 1, math.min(15, #remotes) do
            print("  " .. remotes[i].name)
        end
        print("")
    end
    if #interesting > 0 then
        print("first 30 feature names:")
        for i = 1, math.min(30, #interesting) do
            print("  " .. interesting[i])
        end
    end
    print("==========================================")
    print("")
    print("paste the block above and I can build the next module from it.")

    report.spy = startSpy()
    if report.spy then
        print(("[RECON] spy ON for %ds - go play a round, then run RECON.stop()"):format(SPY_SECS))
        task.delay(SPY_SECS, function()
            if Spy.on then
                local n = dumpSpy()
                print(("[RECON] spy stopped on its own, %d calls written"):format(n or 0))
            end
        end)
    else
        print("[RECON] this executor has no namecall hook, spy skipped")
    end
end

_G.RECON = {
    run = main,
    stop = function()
        local n = dumpSpy()
        print(("[RECON] stopped, %d remote calls written to %s/remote_calls.txt"):format(n or 0, OUT))
    end,
    dump = main,
    version = VERSION,
}

task.spawn(function()
    if not game:IsLoaded() then game.Loaded:Wait() end
    local ok, err = pcall(main)
    if not ok then
        warn("[RECON] failed: " .. tostring(err))
    end
end)
