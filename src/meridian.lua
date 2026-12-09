-- MERIDIAN -- a glass-adjacent cheat menu for any Roblox place
-- v3.0.2
--
-- Chrome by Rayfield (Sirius Software). Rayfield ships a key system with the
-- window, the get-key button, attempt limiting and a saved key on disk, which
-- is the whole reason this build exists: the WindUI version had no gate.
--
-- Key handling. Rayfield's GrabKeyFromSite calls game:HttpGet on each entry
-- with no pcall, so a dead URL kills the script before the window exists. This
-- fetches the key itself, tolerantly, and hands Rayfield a plain list: the
-- remote key when it arrives, the fallback key always.
--
-- What is honest about this module:
--   ESP, skeleton, chams and the FOV ring are client-side. They always work.
--   Aim moves your own camera. Whether the shot lands is the game's call.
--   Hitbox resize is client-side geometry. Your raycasts hit the bigger part;
--     the server accepts it only if it trusts your hit report.

-- ---------------------------------------------------------------------------
-- NAME
-- ---------------------------------------------------------------------------
-- One string. Window title, loading screen, key window and console follow.

local BRAND    = "MERIDIAN"
local VERSION  = "3.0.2"
local SETTINGS = "meridian_settings.txt"

local REPO = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"

local UI_URLS = {
    REPO .. "ui/rayfield.lua",
    "https://sirius.menu/rayfield",
}

-- The key file holds one key. Edit it in the repo and everyone on the old key
-- loses access on their next run -- that is what rotation means.
local KEY_URL     = REPO .. "keys.txt"
local FALLBACK_KEY = "MERIDIAN-DEV"

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Workspace  = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

-- Re-execute guard. The handle carries stop() and nothing else: exposing the
-- feature tables here would hand anyone at the executor a live index of every
-- field name in the script without unpacking it. The token guards against an
-- older copy's stop() clearing a newer copy's handle.
local TOKEN = {}

if type(_G.__mrd) == "table" and type(_G.__mrd.stop) == "function" then
    pcall(_G.__mrd.stop)
end

_G.__mrdToken = TOKEN

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    print("[" .. BRAND .. "] " .. (ok and msg or tostring(fmt)))
end

-- Drawing is a plain global. rawget(_G, "Drawing") is wrong: _G is the shared
-- cross-script table, not the environment.
local DrawingAPI = Drawing
if DrawingAPI == nil and type(getgenv) == "function" then
    local ok, g = pcall(getgenv)
    if ok and type(g) == "table" then DrawingAPI = g.Drawing end
end

-- ---------------------------------------------------------------------------
-- settings
-- ---------------------------------------------------------------------------

local Cfg = { theme = "Default" }

local function loadSettings()
    if type(isfile) ~= "function" or not isfile(SETTINGS) then return end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= "string" then return end
    local th = body:match("theme%s*=%s*([^\r\n]+)")
    if th and th:match("%S") then Cfg.theme = th:match("^%s*(.-)%s*$") end
end

local function saveSettings()
    if type(writefile) ~= "function" then return end
    pcall(writefile, SETTINGS, "theme=" .. tostring(Cfg.theme):gsub("[\r\n]", " ") .. "\n")
end

pcall(loadSettings)

-- ---------------------------------------------------------------------------
-- feature state
-- ---------------------------------------------------------------------------

local Esp = {
    on = false, teamCheck = true,
    box = true, fill = false,
    name = true, distance = true,
    healthBar = true, healthText = false,
    tool = false, tracer = false,
    skeleton = false, chams = false,
    visibleOnly = false,
    maxDistance = 900,
}

local Aim = {
    on = false, teamCheck = true,
    fov = 220,
    smooth = 0.22,
    part = "Head",
    visibleOnly = false,
    prediction = 0,
    key = "Right mouse",
}

local Hitbox = {
    on = false, teamCheck = true,
    size = 6,
    look = "Visible",
    part = "HumanoidRootPart",
    color = Color3.fromRGB(255, 70, 70),
}

-- ---------------------------------------------------------------------------
-- target selection
-- ---------------------------------------------------------------------------

local function alive(hum)
    return hum ~= nil and hum.Parent ~= nil and hum.Health > 0
end

local function characterOf(player)
    local char = player and player.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("Torso")
        or char:FindFirstChild("UpperTorso")
    if not (hum and root) then return nil end
    return char, hum, root
end

local function sameTeam(player, check)
    if not check then return false end
    local me = LocalPlayer.Team
    return me ~= nil and player.Team == me
end

local function candidates(teamCheck)
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and not sameTeam(plr, teamCheck) then
            local char, hum, root = characterOf(plr)
            if char and alive(hum) then
                out[#out + 1] = {player = plr, char = char, hum = hum, root = root}
            end
        end
    end
    return out
end

local function project(pos)
    local ok, sp, visible = pcall(function()
        return Camera:WorldToViewportPoint(pos)
    end)
    -- typeof, not type: type() reports "userdata" for a Vector3, so a type()
    -- check here silently disables every overlay.
    if not ok or typeof(sp) ~= "Vector3" or sp.Z <= 0 then return nil, false end
    return Vector2.new(sp.X, sp.Y), visible
end

local function clearOfWalls(char, part)
    local clear = true
    pcall(function()
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = { LocalPlayer.Character }
        local hit = Workspace:Raycast(Camera.CFrame.Position,
            part.Position - Camera.CFrame.Position, params)
        if hit and not hit.Instance:IsDescendantOf(char) then clear = false end
    end)
    return clear
end

local function teamColor(plr)
    local ok, team = pcall(function() return plr.Team end)
    if ok and team then
        local ok2, c = pcall(function() return team.TeamColor.Color end)
        if ok2 and typeof(c) == "Color3" then return c end
    end
    return Color3.fromRGB(255, 255, 255)
end

-- ---------------------------------------------------------------------------
-- drawing pool
-- ---------------------------------------------------------------------------
-- A set holds one Drawing per key, plus a "bones" key that holds an ARRAY of
-- Drawings. That array is the reason an earlier build leaked: iterating the
-- set called :Remove() on a table, pcall swallowed the error, and the skeleton
-- lines stayed on screen forever. Both helpers below handle it by name.

local DRAW  = {}
local CHAMS = {}

local function newDrawing(kind, props)
    if not DrawingAPI then return nil end
    local ok, obj = pcall(DrawingAPI.new, kind)
    if not ok or not obj then return nil end
    for k, v in pairs(props or {}) do pcall(function() obj[k] = v end) end
    pcall(function() obj.Visible = false end)
    return obj
end

local function setOf(plr)
    local set = DRAW[plr]
    if not set then
        set = {}
        DRAW[plr] = set
    end
    return set
end

local function ensure(plr, key, kind, props)
    local set = setOf(plr)
    local d = set[key]
    if d then return d end
    d = newDrawing(kind, props)
    set[key] = d
    return d
end

local function hideSet(set)
    for key, d in pairs(set) do
        if key == "bones" then
            for _, line in ipairs(d) do pcall(function() line.Visible = false end) end
        elseif type(d) == "table" then
            pcall(function() d.Visible = false end)
        end
    end
end

local function dropChams(plr)
    local hl = CHAMS[plr]
    if hl then
        pcall(function() hl:Destroy() end)
        CHAMS[plr] = nil
    end
end

local function dropPlayer(plr)
    local set = DRAW[plr]
    if set then
        for key, d in pairs(set) do
            if key == "bones" then
                for _, line in ipairs(d) do
                    pcall(function() line.Visible = false end)
                    pcall(function() line:Remove() end)
                end
            elseif type(d) == "table" then
                pcall(function() d.Visible = false end)
                pcall(function() d:Remove() end)
            end
        end
        DRAW[plr] = nil
    end
    dropChams(plr)
end

local function dropAll()
    for plr in pairs(DRAW) do dropPlayer(plr) end
    for plr in pairs(CHAMS) do dropChams(plr) end
    DRAW, CHAMS = {}, {}
end

-- ---------------------------------------------------------------------------
-- ESP
-- ---------------------------------------------------------------------------

local function updateChams(c)
    if not Esp.chams then
        dropChams(c.player)
        return
    end

    local hl = CHAMS[c.player]
    if not hl then
        local ok, made = pcall(function()
            local h = Instance.new("Highlight")
            h.Name = "MeridianChams"
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.FillTransparency = 0.6
            h.OutlineTransparency = 0
            h.Parent = c.char
            return h
        end)
        if ok and made then
            hl = made
            CHAMS[c.player] = hl
        end
    end

    if hl then
        local col = teamColor(c.player)
        pcall(function()
            hl.FillColor = col
            hl.OutlineColor = col
            hl.Enabled = true
        end)
    end
end

local function drawSkeleton(c, set)
    local bones = set.bones
    if not bones then
        bones = {}
        set.bones = bones
    end

    local n = 0
    for _, joint in ipairs(c.char:GetDescendants()) do
        if joint:IsA("Motor6D") and joint.Part0 and joint.Part1 then
            n = n + 1
            local a = project(joint.Part0.Position)
            local b = project(joint.Part1.Position)

            local line = bones[n]
            if not line then
                line = newDrawing("Line", {
                    Thickness = 1,
                    Color = Color3.fromRGB(255, 255, 255),
                    Transparency = 0.3,
                })
                bones[n] = line
            end

            if line then
                if a and b then
                    pcall(function()
                        line.From = a
                        line.To = b
                        line.Visible = true
                    end)
                else
                    pcall(function() line.Visible = false end)
                end
            end
        end
    end

    for i = n + 1, #bones do
        pcall(function() bones[i].Visible = false end)
    end
end

local function updateEsp()
    local camPos = Camera.CFrame.Position

    for _, c in ipairs(candidates(Esp.teamCheck)) do
        local set = setOf(c.player)
        local head = c.char:FindFirstChild("Head")
        local topPos = head and head.Position or c.root.Position
        local bottomPos = c.root.Position - Vector3.new(0, 2.6, 0)

        local a, onA = project(topPos)
        local b = project(bottomPos)
        local dist = (camPos - c.root.Position).Magnitude

        local skip = not a or not b or not onA or dist > Esp.maxDistance
        if not skip and Esp.visibleOnly then
            skip = not clearOfWalls(c.char, c.root)
        end

        if skip then
            hideSet(set)
            if not Esp.chams then
                dropChams(c.player)
            else
                local hl = CHAMS[c.player]
                if hl then pcall(function() hl.Enabled = false end) end
            end
            continue
        end

        local height = math.abs(b.Y - a.Y)
        local width = height * 0.62
        local x = a.X - width / 2
        local y = a.Y
        local col = teamColor(c.player)

        if Esp.box then
            local outline = ensure(c.player, "boxOutline", "Square", {
                Color = Color3.fromRGB(0, 0, 0), Thickness = 3, Filled = false,
            })
            local box = ensure(c.player, "box", "Square", {
                Color = col, Thickness = 1.6, Filled = false,
            })
            if outline then
                pcall(function()
                    outline.Size = Vector2.new(width, height)
                    outline.Position = Vector2.new(x, y)
                    outline.Visible = true
                end)
            end
            if box then
                pcall(function()
                    box.Size = Vector2.new(width, height)
                    box.Position = Vector2.new(x, y)
                    box.Color = col
                    box.Visible = true
                end)
            end
        else
            if set.box then pcall(function() set.box.Visible = false end) end
            if set.boxOutline then pcall(function() set.boxOutline.Visible = false end) end
        end

        if Esp.fill then
            local fill = ensure(c.player, "fill", "Square", {Filled = true, Thickness = 1})
            if fill then
                pcall(function()
                    fill.Size = Vector2.new(width, height)
                    fill.Position = Vector2.new(x, y)
                    fill.Color = col
                    fill.Transparency = 0.82
                    fill.Visible = true
                end)
            end
        elseif set.fill then
            pcall(function() set.fill.Visible = false end)
        end

        if Esp.healthBar then
            local hp = math.clamp(c.hum.Health / math.max(c.hum.MaxHealth, 1), 0, 1)
            local back = ensure(c.player, "hpBack", "Square", {
                Filled = true, Thickness = 1, Color = Color3.fromRGB(0, 0, 0),
            })
            local front = ensure(c.player, "hpFront", "Square", {Filled = true, Thickness = 1})
            if back and front then
                pcall(function()
                    back.Size = Vector2.new(2, height)
                    back.Position = Vector2.new(x - 5, y)
                    back.Visible = true
                    front.Size = Vector2.new(2, height * hp)
                    front.Position = Vector2.new(x - 5, y + (height - height * hp))
                    front.Color = Color3.fromRGB(
                        math.floor(255 * (1 - hp) + 90 * hp),
                        math.floor(60 + 160 * hp),
                        90)
                    front.Visible = true
                end)
            end
        else
            if set.hpBack then pcall(function() set.hpBack.Visible = false end) end
            if set.hpFront then pcall(function() set.hpFront.Visible = false end) end
        end

        if Esp.name then
            local nm = ensure(c.player, "name", "Text", {
                Size = 13, Center = true, Outline = true,
                OutlineColor = Color3.fromRGB(0, 0, 0),
                Color = Color3.fromRGB(255, 255, 255),
            })
            if nm then
                pcall(function()
                    nm.Text = c.player.DisplayName
                    nm.Position = Vector2.new(a.X, y - 17)
                    nm.Visible = true
                end)
            end
        elseif set.name then
            pcall(function() set.name.Visible = false end)
        end

        if Esp.healthText then
            local ht = ensure(c.player, "hpText", "Text", {
                Size = 11, Center = true, Outline = true,
                OutlineColor = Color3.fromRGB(0, 0, 0),
                Color = Color3.fromRGB(200, 255, 200),
            })
            if ht then
                pcall(function()
                    ht.Text = math.floor(c.hum.Health) .. "/" .. math.floor(c.hum.MaxHealth)
                    ht.Position = Vector2.new(a.X, y - 30)
                    ht.Visible = true
                end)
            end
        elseif set.hpText then
            pcall(function() set.hpText.Visible = false end)
        end

        if Esp.distance then
            local dt = ensure(c.player, "dist", "Text", {
                Size = 12, Center = true, Outline = true,
                OutlineColor = Color3.fromRGB(0, 0, 0),
                Color = Color3.fromRGB(190, 190, 190),
            })
            if dt then
                pcall(function()
                    dt.Text = math.floor(dist) .. "m"
                    dt.Position = Vector2.new(a.X, y + height + 3)
                    dt.Visible = true
                end)
            end
        elseif set.dist then
            pcall(function() set.dist.Visible = false end)
        end

        if Esp.tool then
            local tl = ensure(c.player, "tool", "Text", {
                Size = 11, Center = true, Outline = true,
                OutlineColor = Color3.fromRGB(0, 0, 0),
                Color = Color3.fromRGB(220, 220, 160),
            })
            if tl then
                local held = "unarmed"
                pcall(function()
                    local tool = c.char:FindFirstChildOfClass("Tool")
                    if not tool and c.player.Backpack then
                        tool = c.player.Backpack:FindFirstChildOfClass("Tool")
                    end
                    if tool then held = tool.Name end
                end)
                pcall(function()
                    tl.Text = held
                    tl.Position = Vector2.new(a.X, y + height + 17)
                    tl.Visible = true
                end)
            end
        elseif set.tool then
            pcall(function() set.tool.Visible = false end)
        end

        if Esp.tracer then
            local tr = ensure(c.player, "tracer", "Line", {
                Thickness = 1, Transparency = 0.4, Color = col,
            })
            if tr then
                pcall(function()
                    tr.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    tr.To = Vector2.new(a.X, y + height)
                    tr.Color = col
                    tr.Visible = true
                end)
            end
        elseif set.tracer then
            pcall(function() set.tracer.Visible = false end)
        end

        if Esp.skeleton then
            drawSkeleton(c, set)
        elseif set.bones then
            for _, line in ipairs(set.bones) do
                pcall(function() line.Visible = false end)
            end
        end

        updateChams(c)
    end
end

-- ---------------------------------------------------------------------------
-- aim
-- ---------------------------------------------------------------------------

local AimKeys = {"Right mouse", "Left alt", "E", "Q", "Shift", "Caps lock"}
local AimKeyMap = {
    ["Right mouse"] = Enum.UserInputType.MouseButton2,
    ["Left alt"]    = Enum.KeyCode.LeftAlt,
    ["E"]           = Enum.KeyCode.E,
    ["Q"]           = Enum.KeyCode.Q,
    ["Shift"]       = Enum.KeyCode.LeftShift,
    ["Caps lock"]   = Enum.KeyCode.CapsLock,
}

local function aimHeld()
    local input = AimKeyMap[Aim.key]
    if not input then return false end
    local ok, down = pcall(function() return UIS:IsKeyDown(input) end)
    if ok and down then return true end
    local ok2, down2 = pcall(function() return UIS:IsMouseButtonPressed(input) end)
    return ok2 and down2 == true
end

local function bestTarget()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestScore = nil, Aim.fov

    for _, c in ipairs(candidates(Aim.teamCheck)) do
        local part = c.char:FindFirstChild(Aim.part) or c.root
        local screen, visible = project(part.Position)
        if screen and visible then
            local d = (screen - center).Magnitude
            if d < bestScore then
                if not Aim.visibleOnly or clearOfWalls(c.char, part) then
                    bestScore = d
                    best = part
                end
            end
        end
    end

    return best
end

local function updateAim()
    if not Aim.on or not aimHeld() then return end

    local part = bestTarget()
    if not part then return end

    local goalPos = part.Position
    if Aim.prediction > 0 then
        local ok, vel = pcall(function() return part.AssemblyLinearVelocity end)
        if ok and typeof(vel) == "Vector3" then
            goalPos = goalPos + vel * (Aim.prediction / 100)
        end
    end

    local goal = CFrame.new(Camera.CFrame.Position, goalPos)
    Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(Aim.smooth, 0.02, 1))
end

local FovRing

local function updateFovRing()
    if not DrawingAPI then return end
    if not FovRing then
        FovRing = newDrawing("Circle", {
            Thickness = 1,
            Transparency = 0.55,
            Color = Color3.fromRGB(255, 255, 255),
            Filled = false,
        })
    end
    if not FovRing then return end

    if Aim.on then
        pcall(function()
            FovRing.Position = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
            FovRing.Radius = Aim.fov
            FovRing.Visible = true
        end)
    else
        pcall(function() FovRing.Visible = false end)
    end
end

-- ---------------------------------------------------------------------------
-- hitbox
-- ---------------------------------------------------------------------------

local HITBOX = {}

local function restoreHitboxes()
    -- No "if part.Parent" guard: a part that lost its parent is exactly the
    -- case that needs restoring, and writing to a destroyed instance is not an
    -- error in Roblox anyway. pcall covers the rest.
    for part, saved in pairs(HITBOX) do
        pcall(function()
            part.Size = saved.size
            part.Transparency = saved.transparency
            part.CanCollide = saved.collide
            part.Color = saved.color
            part.Material = saved.material
        end)
    end
    HITBOX = {}
end

local function applyHitboxes()
    for _, c in ipairs(candidates(Hitbox.teamCheck)) do
        local target
        if Hitbox.part == "Head" then
            target = c.char:FindFirstChild("Head")
        else
            target = c.char:FindFirstChild("HumanoidRootPart") or c.char:FindFirstChild("Torso")
        end

        if target and target:IsA("BasePart") then
            if not HITBOX[target] then
                HITBOX[target] = {
                    size = target.Size,
                    transparency = target.Transparency,
                    collide = target.CanCollide,
                    color = target.Color,
                    material = target.Material,
                }
            end

            local wanted = Vector3.new(Hitbox.size, Hitbox.size, Hitbox.size)
            pcall(function()
                if (target.Size - wanted).Magnitude > 0.01 then
                    target.Size = wanted
                end
                target.CanCollide = false

                if Hitbox.look == "Invisible" then
                    target.Transparency = 1
                elseif Hitbox.look == "Visible" then
                    target.Transparency = 0.35
                    target.Color = Hitbox.color
                    target.Material = Enum.Material.Neon
                else
                    local saved = HITBOX[target]
                    target.Transparency = saved.transparency
                    target.Color = saved.color
                    target.Material = saved.material
                end
            end)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Rayfield
-- ---------------------------------------------------------------------------

local Rayfield

local function fetch(url)
    if type(httpget) == "function" then
        local ok, body = pcall(httpget, url)
        if ok and type(body) == "string" and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    return nil
end

local function bootUI()
    local body
    for _, url in ipairs(UI_URLS) do
        local got = fetch(url)
        if type(got) == "string" and #got > 50000 then body = got break end
    end
    if not body then
        warn("[" .. BRAND .. "] Rayfield download failed on both paths")
        return nil
    end

    local fn, cerr = loadstring(body, "rayfield")
    if type(fn) ~= "function" then
        warn("[" .. BRAND .. "] Rayfield did not compile: " .. tostring(cerr))
        return nil
    end

    local ok, res = pcall(fn)
    if not ok then
        warn("[" .. BRAND .. "] Rayfield errored while running: " .. tostring(res))
        return nil
    end

    if type(res) ~= "table" or type(res.CreateWindow) ~= "function" then
        warn("[" .. BRAND .. "] Rayfield returned " .. type(res) .. " with no CreateWindow")
        return nil
    end

    return res
end

-- Rayfield's GrabKeyFromSite calls HttpGet with no pcall, so a dead URL kills
-- the script before the key window. Fetch here instead, tolerantly, and hand
-- Rayfield a plain list: every key in the file, plus the fallback.
--
-- keys.txt is one key per line. Lines starting with # are comments. Anything
-- shorter than 4 characters or longer than 128 is dropped rather than accepted,
-- because a truncated download that yields "" would otherwise match an empty
-- input box.
local function acceptedKeys()
    local keys = { FALLBACK_KEY }
    local body = fetch(KEY_URL)
    if type(body) ~= "string" then
        log("key file unreachable, fallback only")
        return keys
    end

    local seen, n = { [FALLBACK_KEY] = true }, 0
    for line in body:gmatch("[^\r\n]+") do
        local key = line:gsub("%s+", "")
        if not key:match("^#") and #key >= 4 and #key <= 128 and not seen[key] then
            seen[key] = true
            keys[#keys + 1] = key
            n = n + 1
        end
    end
    log("%d keys loaded from file", n)
    return keys
end

-- Rayfield phones two things home when a window is created: a reporter that
-- posts to sirius-software-ltd.workers.dev and an SIA client that counts which
-- elements people touch. Both are gated on getgenv().RAYFIELD_ANALYTICS, so
-- setting it false before the library loads kills them at the source. Do not
-- use DISABLE_RAYFIELD_REQUESTS here: that also stops the Lucide icon sheet
-- from downloading, and every tab icon comes from it.
pcall(function()
    local env = getgenv()
    if type(env) == "table" then env.RAYFIELD_ANALYTICS = false end
end)

Rayfield = bootUI()
if not Rayfield then
    return
end

local AimParts    = {"Head", "HumanoidRootPart", "UpperTorso", "Torso"}
local HitboxParts = {"HumanoidRootPart", "Head"}

local Window
local UI = {}   -- element handles, so Clean can flip the switches the flags own

local function notify(title, content, duration)
    pcall(function()
        Rayfield:Notify({
            Title = tostring(title),
            Content = tostring(content),
            Duration = duration or 4,
        })
    end)
end

local function buildApp()
    -- CreateWindow blocks until the key gate resolves. It returns nil when the
    -- player closes the key window or the gate is torn down, and it raises when
    -- game:GetObjects cannot pull the key UI asset. Both mean "no window", so
    -- the call is guarded and the nil is checked before any tab is built.
    local okWindow, made = pcall(function()
        return Rayfield:CreateWindow({
            Name = BRAND,
            LoadingTitle = BRAND,
            LoadingSubtitle = "v" .. VERSION,
            Theme = Cfg.theme,
            Icon = "zap",
            DisableBuildWarnings = true,
            KeySystem = true,
            KeySettings = {
                Title = BRAND,
                Subtitle = "Key required",
                Note = "Paste your key below. One key per user.",
                FileName = "MeridianKey",
                SaveKey = true,
                GrabKeyFromSite = false,
                Key = acceptedKeys(),
                MaxAttempts = 5,
            },
            ConfigurationSaving = { Enabled = false },
            Discord = { Enabled = false },
        })
    end)

    if not okWindow then
        warn("[" .. BRAND .. "] key gate failed: " .. tostring(made))
        return false
    end
    if not made then
        log("key gate closed without a window")
        return false
    end
    Window = made

    -- Visuals --------------------------------------------------------------

    local visTab = Window:CreateTab("Visuals", "eye")

    visTab:CreateSection("ESP")

    UI.espOn = visTab:CreateToggle({
        Name = "Enabled",
        CurrentValue = Esp.on,
        Flag = "esp_on",
        Callback = function(v)
            Esp.on = v
            if v and not DrawingAPI then
                Esp.on = false
                notify("No Drawing API", "This executor cannot draw overlays", 5)
                return
            end
            if not v then dropAll() end
        end,
    })

    visTab:CreateToggle({
        Name = "Team check",
        CurrentValue = Esp.teamCheck,
        Flag = "esp_team",
        Callback = function(v)
            Esp.teamCheck = v
            dropAll()
        end,
    })

    visTab:CreateToggle({
        Name = "Box", CurrentValue = Esp.box, Flag = "esp_box",
        Callback = function(v) Esp.box = v end,
    })

    visTab:CreateToggle({
        Name = "Fill", CurrentValue = Esp.fill, Flag = "esp_fill",
        Callback = function(v) Esp.fill = v end,
    })

    visTab:CreateToggle({
        Name = "Health bar", CurrentValue = Esp.healthBar, Flag = "esp_hpbar",
        Callback = function(v) Esp.healthBar = v end,
    })

    visTab:CreateToggle({
        Name = "Health text", CurrentValue = Esp.healthText, Flag = "esp_hptext",
        Callback = function(v) Esp.healthText = v end,
    })

    visTab:CreateToggle({
        Name = "Name", CurrentValue = Esp.name, Flag = "esp_name",
        Callback = function(v) Esp.name = v end,
    })

    visTab:CreateToggle({
        Name = "Distance", CurrentValue = Esp.distance, Flag = "esp_dist",
        Callback = function(v) Esp.distance = v end,
    })

    visTab:CreateToggle({
        Name = "Held tool", CurrentValue = Esp.tool, Flag = "esp_tool",
        Callback = function(v) Esp.tool = v end,
    })

    visTab:CreateToggle({
        Name = "Tracer", CurrentValue = Esp.tracer, Flag = "esp_tracer",
        Callback = function(v) Esp.tracer = v end,
    })

    visTab:CreateToggle({
        Name = "Skeleton", CurrentValue = Esp.skeleton, Flag = "esp_bones",
        Callback = function(v) Esp.skeleton = v end,
    })

    visTab:CreateToggle({
        Name = "Chams", CurrentValue = Esp.chams, Flag = "esp_chams",
        Callback = function(v)
            Esp.chams = v
            if not v then
                for plr in pairs(CHAMS) do dropChams(plr) end
            end
        end,
    })

    visTab:CreateToggle({
        Name = "Visible only", CurrentValue = Esp.visibleOnly, Flag = "esp_los",
        Callback = function(v) Esp.visibleOnly = v end,
    })

    visTab:CreateSlider({
        Name = "Range",
        Range = {100, 3000},
        Increment = 50,
        Suffix = "studs",
        CurrentValue = Esp.maxDistance,
        Flag = "esp_range",
        Callback = function(v) Esp.maxDistance = v end,
    })

    -- Aim ------------------------------------------------------------------

    local aimTab = Window:CreateTab("Aim", "crosshair")

    aimTab:CreateParagraph({
        Title = "What this aim does",
        Content = "Moves only your camera CFrame. It does not emit input and does not model "
            .. "interpolation or latency: the aim goes to where your client has the target, "
            .. "not where the server does.",
    })

    aimTab:CreateSection("Behaviour")

    UI.aimOn = aimTab:CreateToggle({
        Name = "Enabled", CurrentValue = Aim.on, Flag = "aim_on",
        Callback = function(v) Aim.on = v end,
    })

    aimTab:CreateToggle({
        Name = "Team check", CurrentValue = Aim.teamCheck, Flag = "aim_team",
        Callback = function(v) Aim.teamCheck = v end,
    })

    aimTab:CreateToggle({
        Name = "Line of sight", CurrentValue = Aim.visibleOnly, Flag = "aim_los",
        Callback = function(v) Aim.visibleOnly = v end,
    })

    aimTab:CreateDropdown({
        Name = "Hold key",
        Options = AimKeys,
        CurrentOption = Aim.key,
        Flag = "aim_key",
        Callback = function(choice) Aim.key = choice end,
    })

    aimTab:CreateDropdown({
        Name = "Target part",
        Options = AimParts,
        CurrentOption = Aim.part,
        Flag = "aim_part",
        Callback = function(choice) Aim.part = choice end,
    })

    aimTab:CreateSection("Tuning")

    aimTab:CreateSlider({
        Name = "Field of view",
        Range = {20, 900},
        Increment = 10,
        Suffix = "px",
        CurrentValue = Aim.fov,
        Flag = "aim_fov",
        Callback = function(v) Aim.fov = v end,
    })

    aimTab:CreateSlider({
        Name = "Smoothing",
        Range = {2, 100},
        Increment = 1,
        CurrentValue = math.floor(Aim.smooth * 100),
        Flag = "aim_smooth",
        Callback = function(v) Aim.smooth = v / 100 end,
    })

    aimTab:CreateSlider({
        Name = "Prediction",
        Range = {0, 300},
        Increment = 5,
        CurrentValue = Aim.prediction,
        Flag = "aim_pred",
        Callback = function(v) Aim.prediction = v end,
    })

    -- Hitbox ---------------------------------------------------------------

    local hbTab = Window:CreateTab("Hitbox", "box")

    hbTab:CreateParagraph({
        Title = "What this does",
        Content = "Sets the target's part size on your client. Your raycasts hit the bigger box. "
            .. "The server accepts it only if it trusts your hit report; places that re-validate "
            .. "will ignore it.",
    })

    hbTab:CreateSection("Settings")

    UI.hitboxOn = hbTab:CreateToggle({
        Name = "Enabled", CurrentValue = Hitbox.on, Flag = "hb_on",
        Callback = function(v)
            Hitbox.on = v
            if not v then restoreHitboxes() end
        end,
    })

    hbTab:CreateToggle({
        Name = "Team check", CurrentValue = Hitbox.teamCheck, Flag = "hb_team",
        Callback = function(v) Hitbox.teamCheck = v end,
    })

    hbTab:CreateDropdown({
        Name = "Which part",
        Options = HitboxParts,
        CurrentOption = Hitbox.part,
        Flag = "hb_part",
        Callback = function(choice)
            restoreHitboxes()
            Hitbox.part = choice
        end,
    })

    hbTab:CreateSlider({
        Name = "Size",
        Range = {2, 20},
        Increment = 1,
        Suffix = "studs",
        CurrentValue = Hitbox.size,
        Flag = "hb_size",
        Callback = function(v) Hitbox.size = v end,
    })

    hbTab:CreateDropdown({
        Name = "Appearance",
        Options = {"Visible", "Invisible", "Original"},
        CurrentOption = Hitbox.look,
        Flag = "hb_look",
        Callback = function(choice)
            Hitbox.look = choice
            if Hitbox.on then pcall(applyHitboxes) end
        end,
    })

    hbTab:CreateButton({
        Name = "Restore hitboxes",
        Callback = function()
            restoreHitboxes()
            notify("Restored", "Every hitbox is back to original size", 3)
        end,
    })

    -- Settings -------------------------------------------------------------

    local setTab = Window:CreateTab("Settings", "settings")

    setTab:CreateSection("Theme")

    -- The exact set Rayfield ships. Anything else falls through ChangeTheme's
    -- pcall and shows an "Unable to Change Theme" notice instead of a theme.
    local THEMES = {
        "Default", "Ocean", "AmberGlow", "Light",
        "Amethyst", "Green", "Bloom", "DarkBlue", "Serenity",
    }

    for _, themeName in ipairs(THEMES) do
        setTab:CreateButton({
            Name = themeName,
            Callback = function()
                -- ModifyTheme is a dot function on the window table, not a
                -- method: a colon call passes Window as the theme name.
                local ok = pcall(Window.ModifyTheme, themeName)
                if ok then
                    Cfg.theme = themeName
                    saveSettings()
                else
                    notify("Theme failed", themeName .. " is not available", 3)
                end
            end,
        })
    end

    setTab:CreateSection("Session")

    setTab:CreateButton({
        Name = "Clean everything",
        Callback = function()
            Esp.on, Aim.on, Hitbox.on = false, false, false
            restoreHitboxes()
            dropAll()
            -- The flags are off; without this the switches still read "on" and
            -- the window lies about what the script is doing.
            for _, ref in ipairs({UI.espOn, UI.aimOn, UI.hitboxOn}) do
                if type(ref) == "table" and type(ref.Set) == "function" then
                    pcall(function() ref:Set(false) end)
                end
            end
            notify("Clean", "Overlays gone, hitboxes restored", 3)
        end,
    })

    setTab:CreateButton({
        Name = "Unload",
        Callback = function()
            if type(_G.__mrd) == "table" then _G.__mrd.stop() end
        end,
    })

    return true
end

-- ---------------------------------------------------------------------------
-- loops
-- ---------------------------------------------------------------------------

local connections = {}
local characterConnections = {}

local function bind(service, signal, fn)
    local ok, conn = pcall(function() return service[signal]:Connect(fn) end)
    if ok and conn then connections[#connections + 1] = conn end
end

local function frame()
    if Esp.on and DrawingAPI then
        local ok, err = pcall(updateEsp)
        if not ok then
            warn("[" .. BRAND .. "] esp stopped: " .. tostring(err))
            Esp.on = false
        end
    end
    if Aim.on then pcall(updateAim) end
    pcall(updateFovRing)
end

local function tick()
    if Hitbox.on then pcall(applyHitboxes) end
end

local function watchPlayers()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            pcall(function()
                local conn = plr.CharacterAdded:Connect(function() dropPlayer(plr) end)
                if conn then characterConnections[#characterConnections + 1] = conn end
            end)
        end
    end
    pcall(function()
        local conn = Players.PlayerRemoving:Connect(function(plr) dropPlayer(plr) end)
        if conn then characterConnections[#characterConnections + 1] = conn end
    end)
end

-- ---------------------------------------------------------------------------
-- start
-- ---------------------------------------------------------------------------

-- buildApp yields inside the key gate, so a run that never passes the gate
-- must stop here rather than fall through to loops with no window to drive.
if not buildApp() then
    log("no window, exiting")
    return
end

pcall(watchPlayers)

bind(RunService, "RenderStepped", frame)
bind(RunService, "Stepped", tick)

local function stop()
    if _G.__mrdToken == TOKEN then
        _G.__mrdToken = nil
        _G.__mrd = nil
    end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    for _, conn in ipairs(characterConnections) do pcall(function() conn:Disconnect() end) end
    connections, characterConnections = {}, {}
    pcall(dropAll)
    pcall(restoreHitboxes)
    if FovRing then pcall(function() FovRing:Remove() end) FovRing = nil end
    -- RayfieldLibrary:Destroy() is the only teardown that removes the ScreenGui
    -- and disconnects the hide hotkey. The window table returned by CreateWindow
    -- has no Destroy of its own, so checking Window.Destroy quietly did nothing
    -- and a re-execute left the old interface sitting on screen.
    if Rayfield and type(Rayfield.Destroy) == "function" then
        pcall(Rayfield.Destroy, Rayfield)
    end
    Window = nil
    UI = {}
    log("unloaded")
end

_G.__mrd = {
    stop = stop,
    version = VERSION,
}

notify("Ready", #Players:GetPlayers() .. " players online", 5)
log("ready - " .. VERSION)
