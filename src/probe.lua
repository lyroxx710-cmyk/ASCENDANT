-- MERIDIAN -- FlowAuth handoff probe
--
-- Isolates where "argument #1 expects a string, but table was passed" comes
-- from. Run this, read the output, and the layer is named for you.
--
--   loader type   function  -> the loader downloaded and compiled
--   calling with  string    -> we hand FlowAuth a string
--   ok / error              -> whether the runtime accepted it
--
-- If it says "calling with string" and still errors inside FlowAuthRuntime,
-- the table is produced on FlowAuth's side, not ours.

local LOADER_URL = "https://flowauth.net/v1/loaders/edeccac31b607c1763fee99b16f3b036.lua"
local KEY = "COLE_SUA_KEY_AQUI"

local function line(label, value)
    print("[PROBE] " .. label .. ": " .. tostring(value))
end

line("fetching", LOADER_URL)

local okFetch, source = pcall(function() return game:HttpGet(LOADER_URL) end)
line("fetch ok", okFetch)
if not okFetch or type(source) ~= "string" then
    line("fetch body type", type(source))
    line("result", "download failed, nothing to probe")
    return
end
line("body bytes", #source)

local chunk, cerr = loadstring(source)
line("loader type", type(chunk))
if type(chunk) ~= "function" then
    line("compile error", cerr)
    return
end

local key = tostring(KEY):gsub("%s+", "")
line("key length", #key)
line("key type", type(key))

if key == "COLE_SUA_KEY_AQUI" then
    line("result", "PUT YOUR REAL KEY IN THE KEY VARIABLE FIRST")
    return
end

-- One argument, guaranteed to be a string.
line("calling with", type(key))

local okRun, result = pcall(chunk, key)

line("ok", okRun)
line("result type", type(result))
line("result", tostring(result))
