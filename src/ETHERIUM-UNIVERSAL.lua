-- ETHERIUM // UNIVERSAL
-- v1.0.0
--
-- One script, any place. No game pin, no config file, no engine.
-- Targets a real Roblox client: every datatype is expected to exist.
--
-- Chrome by Cascade (cascadeui/Cascade, MIT), vendored at ui/cascade.lua.
-- UIBlur and Dropshadow are on, so the sidebar is frosted glass over the game.
--
-- What is honest about this module:
--   ESP, skeleton, chams and the FOV ring are client-side. They always work.
--   Aim moves your own camera. Whether the shot lands is the game's call.
--   Hitbox resize is client-side geometry. Your raycasts hit the bigger part;
--     the server accepts it only if it trusts your hit report. Most places do,
--     some re-validate and will ignore it. That is their right, not a bug here.

local VERSION  = "1.0.0"
local SETTINGS = "etherium_uni.txt"

local REPO = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"

local UI_URLS = {
    REPO .. "ui/cascade.lua",
    "https://github.com/cascadeui/Cascade/releases/download/v1.4.0/dist.luau",
}

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local Workspace  = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local TOKEN = {}
_G.__ETHERIUM_UNI_TOKEN = TOKEN

if type(_G.__ETHERIUM_UNI) == "table" and type(_G.__ETHERIUM_UNI.stop) == "function" then
    pcall(_G.__ETHERIUM_UNI.stop)
end

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    print("[ETHERIUM] " .. (ok and msg or tostring(fmt)))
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

local Cfg = { theme = "Dark", accent = "Blue", hotkey = true }

local function loadSettings()
    if type(isfile) ~= "function" or not isfile(SETTINGS) then return end
    local ok, body = pcall(readfile, SETTINGS)
    if not ok or type(body) ~= "string" then return end
    local th = body:match("theme%s*=%s*([^\r\n]+)")
    if th and th:match("%S") then Cfg.theme = th:match("^%s*(.-)%s*$") end
    local ac = body:match("accent%s*=%s*([^\r\n]+)")
    if ac and ac:match("%S") then Cfg.accent = ac:match("^%s*(.-)%s*$") end
    Cfg.hotkey = body:match("hotkey%s*=%s*0") ~= "0"
end

local function saveSettings()
    if type(writefile) ~= "function" then return end
    pcall(writefile, SETTINGS, string.format("theme=%s\naccent=%s\nhotkey=%d\n",
        tostring(Cfg.theme):gsub("[\r\n]", " "),
        tostring(Cfg.accent):gsub("[\r\n]", " "),
        Cfg.hotkey and 1 or 0))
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
    invisible = true,
    part = "HumanoidRootPart",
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

-- Returns screen position and whether it is inside the viewport.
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

local DRAW  = {}   -- [player] = { key = Drawing }
local CHAMS = {}   -- [player] = Highlight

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
    for _, d in pairs(set) do
        if d then pcall(function() d.Visible = false end) end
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
        for _, d in pairs(set) do
            if d then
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
            h.Name = "EtheriumChams"
            h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            h.FillTransparency = 0.55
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
                    Transparency = 0.25,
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
            local hl = CHAMS[c.player]
            if hl then pcall(function() hl.Enabled = false end) end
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

local HITBOX = {}   -- [part] = { size, transparency, collide }

local function restoreHitboxes()
    -- No "if part.Parent" guard: a part that lost its parent is exactly the case
    -- that needs restoring, and writing to a destroyed instance is not an error
    -- in Roblox anyway. pcall covers the rest.
    for part, saved in pairs(HITBOX) do
        pcall(function()
            part.Size = saved.size
            part.Transparency = saved.transparency
            part.CanCollide = saved.collide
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
                }
            end

            local wanted = Vector3.new(Hitbox.size, Hitbox.size, Hitbox.size)
            pcall(function()
                if (target.Size - wanted).Magnitude > 0.01 then
                    target.Size = wanted
                end
                target.CanCollide = false
                if Hitbox.invisible then target.Transparency = 1 end
            end)
        end
    end
end

-- ---------------------------------------------------------------------------
-- Cascade
-- ---------------------------------------------------------------------------

local cascade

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
        warn("[ETHERIUM] Cascade download failed on both paths")
        return nil
    end

    local fn, cerr = loadstring(body, "cascade")
    if type(fn) ~= "function" then
        warn("[ETHERIUM] Cascade did not compile: " .. tostring(cerr))
        return nil
    end

    local ok, res = pcall(fn)
    if not ok then
        warn("[ETHERIUM] Cascade errored while running: " .. tostring(res))
        return nil
    end

    if type(res) ~= "table" or type(res.New) ~= "function" then
        warn("[ETHERIUM] Cascade returned " .. type(res) .. " with no New")
        return nil
    end

    return res
end

cascade = bootUI()
if not cascade then
    return
end

local Symbols = cascade.Symbols

local Themes  = {"Dark", "Light"}
local Accents = {"Blue", "Purple", "Pink", "Red", "Orange", "Yellow", "Green", "Graphite"}
local AimParts = {"Head", "HumanoidRootPart", "UpperTorso", "Torso"}
local HitboxParts = {"HumanoidRootPart", "Head"}

local function indexOf(list, value)
    for i, v in ipairs(list) do if v == value then return i end end
    return 1
end

local App, Window

local function notify(title, body, icon, duration)
    if not App then return end
    pcall(function()
        App:Notification({
            App = "ETHERIUM",
            AppIcon = Symbols.sparkles,
            Title = tostring(title),
            Subtitle = tostring(body),
            Icon = icon,
            Duration = duration or 3,
        })
    end)
end

local function buildApp()
    App = cascade.New({
        Theme = cascade.Themes[Cfg.theme] or cascade.Themes.Dark,
        Accent = cascade.Accents[Cfg.accent] or cascade.Accents.Blue,
        WindowPill = true,
    })

    Window = App:Window({
        Title = "ETHERIUM",
        Subtitle = "Universal",
        Searching = true,
        Draggable = true,
        Resizable = true,
        Dropshadow = true,
        UIBlur = true,
        Size = UDim2.fromOffset(880, 640),
    })

    local function toggleRow(parent, title, subtitle, value, onChange, search)
        local row = parent:Row({ SearchIndex = search or title })
        row:Left():TitleStack({ Title = title, Subtitle = subtitle })
        row:Right():Toggle({
            Value = value,
            ValueChanged = function(_, v) onChange(v) end,
        })
    end

    local function sliderRow(parent, title, subtitle, min, max, value, onChange, search)
        local row = parent:Row({ SearchIndex = search or title })
        row:Left():TitleStack({ Title = title, Subtitle = subtitle })
        row:Right():Slider({
            Minimum = min,
            Maximum = max,
            Value = value,
            ValueChanged = function(_, v) onChange(math.floor(v)) end,
        })
    end

    local combat = Window:Section({ Title = "Combat" })

    -- Visuals --------------------------------------------------------------

    local visTab = combat:Tab({ Title = "Visuals", Icon = Symbols.personCropSquare, Selected = true })

    local espForm = visTab:PageSection({
        Title = "ESP",
        Subtitle = DrawingAPI and "Drawn with the Drawing API, no Instances in the tree"
            or "This executor has no Drawing API, overlays cannot run",
    }):Form()

    toggleRow(espForm, "Enabled", "Boxes, names and health over players", Esp.on, function(v)
        Esp.on = v
        if v and not DrawingAPI then
            Esp.on = false
            notify("No Drawing API", "This executor cannot draw overlays", Symbols.circle, 5)
            return
        end
        if not v then dropAll() end
    end, "esp enabled")

    toggleRow(espForm, "Team check", "Skip players on your own team", Esp.teamCheck, function(v)
        Esp.teamCheck = v
        dropAll()
    end, "esp team check")

    toggleRow(espForm, "Box", "Outline around the character, tinted by team", Esp.box,
        function(v) Esp.box = v end)

    toggleRow(espForm, "Fill", "Tinted panel inside the box", Esp.fill,
        function(v) Esp.fill = v end)

    toggleRow(espForm, "Health bar", "Vertical bar left of the box", Esp.healthBar,
        function(v) Esp.healthBar = v end)

    toggleRow(espForm, "Health text", "Exact numbers above the box", Esp.healthText,
        function(v) Esp.healthText = v end)

    toggleRow(espForm, "Name", "Display name above the box", Esp.name,
        function(v) Esp.name = v end)

    toggleRow(espForm, "Distance", "Metres below the box", Esp.distance,
        function(v) Esp.distance = v end)

    toggleRow(espForm, "Held tool", "Weapon or item in their hands", Esp.tool,
        function(v) Esp.tool = v end)

    toggleRow(espForm, "Tracer", "Line from your screen to each target", Esp.tracer,
        function(v) Esp.tracer = v end)

    toggleRow(espForm, "Skeleton", "Bones between every Motor6D joint", Esp.skeleton,
        function(v) Esp.skeleton = v end, "skeleton bones")

    toggleRow(espForm, "Chams", "Highlight through walls", Esp.chams, function(v)
        Esp.chams = v
        if not v then
            for plr in pairs(CHAMS) do dropChams(plr) end
        end
    end, "chams highlight")

    toggleRow(espForm, "Visible only", "Hide anyone behind cover", Esp.visibleOnly,
        function(v) Esp.visibleOnly = v end, "visible only wall")

    sliderRow(espForm, "Range", "Nothing further than this is drawn", 100, 3000,
        Esp.maxDistance, function(v) Esp.maxDistance = v end, "esp range")

    -- Aim ------------------------------------------------------------------

    local aimTab = combat:Tab({ Title = "Aim", Icon = Symbols.circle })

    local aimForm = aimTab:PageSection({
        Title = "Aimbot",
        Subtitle = "Moves your own camera. Whether the shot lands is the game's call.",
    }):Form()

    toggleRow(aimForm, "Enabled", "Hold the key below to lock on", Aim.on,
        function(v) Aim.on = v end, "aimbot aim enabled")

    toggleRow(aimForm, "Team check", "Never lock a teammate", Aim.teamCheck,
        function(v) Aim.teamCheck = v end, "aim team check")

    toggleRow(aimForm, "Line of sight", "Ignore players behind cover", Aim.visibleOnly,
        function(v) Aim.visibleOnly = v end, "line of sight wall")

    local keyRow = aimForm:Row({ SearchIndex = "aim key bind hold" })
    keyRow:Left():TitleStack({ Title = "Hold key", Subtitle = "Aim only while this is held" })
    keyRow:Right():PullDownButton({
        Label = Aim.key,
        Options = AimKeys,
        Value = indexOf(AimKeys, Aim.key),
        ValueChanged = function(_, i) Aim.key = AimKeys[i] or AimKeys[1] end,
    })

    local partRow = aimForm:Row({ SearchIndex = "target part bone" })
    partRow:Left():TitleStack({
        Title = "Target part",
        Subtitle = "Head drops faster, root is easier to hit",
    })
    partRow:Right():PullDownButton({
        Label = Aim.part,
        Options = AimParts,
        Value = indexOf(AimParts, Aim.part),
        ValueChanged = function(_, i) Aim.part = AimParts[i] or "Head" end,
    })

    sliderRow(aimForm, "Field of view", "Radius in pixels around the crosshair", 20, 900,
        Aim.fov, function(v) Aim.fov = v end, "fov field of view")

    sliderRow(aimForm, "Smoothing", "Higher is slower and harder to spot", 2, 100,
        math.floor(Aim.smooth * 100), function(v) Aim.smooth = v / 100 end, "smooth smoothing")

    sliderRow(aimForm, "Prediction", "Lead by their velocity, 0 is off", 0, 300,
        Aim.prediction, function(v) Aim.prediction = v end, "prediction lead")

    -- Hitbox ---------------------------------------------------------------

    local hbTab = combat:Tab({ Title = "Hitbox", Icon = Symbols.squareStack })

    local hbForm = hbTab:PageSection({
        Title = "Hitbox extender",
        Subtitle = "Resizes their part on your client. Your raycasts hit the bigger box.",
    }):Form()

    toggleRow(hbForm, "Enabled", "Every target gets a bigger part", Hitbox.on, function(v)
        Hitbox.on = v
        if not v then restoreHitboxes() end
    end, "hitbox extender")

    toggleRow(hbForm, "Team check", "Skip teammates", Hitbox.teamCheck,
        function(v) Hitbox.teamCheck = v end, "hitbox team check")

    local hbPartRow = hbForm:Row({ SearchIndex = "hitbox part" })
    hbPartRow:Left():TitleStack({ Title = "Which part", Subtitle = "Root is the usual choice" })
    hbPartRow:Right():PullDownButton({
        Label = Hitbox.part,
        Options = HitboxParts,
        Value = indexOf(HitboxParts, Hitbox.part),
        ValueChanged = function(_, i)
            restoreHitboxes()
            Hitbox.part = HitboxParts[i] or "HumanoidRootPart"
        end,
    })

    sliderRow(hbForm, "Size", "Studs, per side", 2, 20, Hitbox.size,
        function(v) Hitbox.size = v end, "hitbox size")

    toggleRow(hbForm, "Invisible", "Make the resized part transparent", Hitbox.invisible,
        function(v) Hitbox.invisible = v end, "hitbox invisible")

    local hbRestore = hbForm:Row()
    hbRestore:Left():TitleStack({
        Title = "Restore",
        Subtitle = "Puts every part back to its original size",
    })
    hbRestore:Right():Button({
        Label = "Restore",
        State = "Secondary",
        Pushed = function()
            restoreHitboxes()
            notify("Restored", "Every hitbox is back to original size", Symbols.checkmarkSeal, 3)
        end,
    })

    -- Settings -------------------------------------------------------------

    local sys = Window:Section({ Title = "System" })
    local setTab = sys:Tab({ Title = "Settings", Icon = Symbols.gearshape })

    local lookForm = setTab:PageSection({ Title = "Appearance" }):Form()

    local themeRow = lookForm:Row({ SearchIndex = "theme dark light" })
    themeRow:Left():TitleStack({ Title = "Theme", Subtitle = "Applies immediately" })
    themeRow:Right():PullDownButton({
        Label = Cfg.theme,
        Options = Themes,
        Value = indexOf(Themes, Cfg.theme),
        ValueChanged = function(_, i)
            Cfg.theme = Themes[i] or "Dark"
            App.Theme = cascade.Themes[Cfg.theme]
            saveSettings()
        end,
    })

    local accentRow = lookForm:Row({ SearchIndex = "accent colour glass" })
    accentRow:Left():TitleStack({ Title = "Accent", Subtitle = "Tints the glass and every switch" })
    accentRow:Right():PullDownButton({
        Label = Cfg.accent,
        Options = Accents,
        Value = indexOf(Accents, Cfg.accent),
        ValueChanged = function(_, i)
            Cfg.accent = Accents[i] or "Blue"
            App.Accent = cascade.Accents[Cfg.accent]
            saveSettings()
        end,
    })

    local glassRow = lookForm:Row({ SearchIndex = "blur glass transparency" })
    glassRow:Left():TitleStack({
        Title = "Blur",
        Subtitle = "Frosted glass behind the sidebar. Costs a little performance.",
    })
    glassRow:Right():Toggle({
        Value = true,
        ValueChanged = function(_, v) pcall(function() Window.UIBlur = v end) end,
    })

    local sessionForm = setTab:PageSection({ Title = "Session" }):Form()

    toggleRow(sessionForm, "Right Shift", "Shows and hides this window", Cfg.hotkey, function(v)
        Cfg.hotkey = v
        saveSettings()
    end, "hotkey right shift")

    local cleanRow = sessionForm:Row()
    cleanRow:Left():TitleStack({
        Title = "Clean up",
        Subtitle = "Restores hitboxes and removes every overlay",
    })
    cleanRow:Right():Button({
        Label = "Clean",
        State = "Secondary",
        Pushed = function()
            Esp.on, Aim.on, Hitbox.on = false, false, false
            restoreHitboxes()
            dropAll()
            notify("Clean", "Overlays gone, hitboxes restored", Symbols.checkmarkSeal, 3)
        end,
    })

    local unloadRow = sessionForm:Row()
    unloadRow:Left():TitleStack({ Title = "Unload", Subtitle = "Stops every loop and removes the window" })
    unloadRow:Right():Button({
        Label = "Unload",
        State = "Destructive",
        Pushed = function()
            if type(_G.__ETHERIUM_UNI) == "table" then _G.__ETHERIUM_UNI.stop() end
        end,
    })
end

-- ---------------------------------------------------------------------------
-- loops
-- ---------------------------------------------------------------------------

local connections = {}

local function bind(service, signal, fn)
    local ok, conn = pcall(function() return service[signal]:Connect(fn) end)
    if ok and conn then connections[#connections + 1] = conn end
end

local function frame()
    if Esp.on and DrawingAPI then
        local ok, err = pcall(updateEsp)
        if not ok then
            warn("[ETHERIUM] esp stopped: " .. tostring(err))
            Esp.on = false
        end
    end
    if Aim.on then pcall(updateAim) end
    pcall(updateFovRing)
end

local function tick()
    if Hitbox.on then pcall(applyHitboxes) end
end

local hotkeyWasDown = false

local function hotkey()
    if not Cfg.hotkey or not App then return end
    local ok, down = pcall(function() return UIS:IsKeyDown(Enum.KeyCode.RightShift) end)
    if ok and down and not hotkeyWasDown then
        pcall(function() App.Enabled = not App.Enabled end)
    end
    hotkeyWasDown = ok and down == true
end

local function watchPlayers()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            pcall(function()
                plr.CharacterAdded:Connect(function() dropPlayer(plr) end)
            end)
        end
    end
    pcall(function()
        Players.PlayerRemoving:Connect(function(plr) dropPlayer(plr) end)
    end)
end

-- ---------------------------------------------------------------------------
-- start
-- ---------------------------------------------------------------------------

buildApp()
pcall(watchPlayers)

bind(RunService, "Heartbeat", hotkey)
bind(RunService, "RenderStepped", frame)
bind(RunService, "Stepped", tick)

local function stop()
    if _G.__ETHERIUM_UNI_TOKEN == TOKEN then _G.__ETHERIUM_UNI_TOKEN = nil end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    connections = {}
    pcall(dropAll)
    pcall(restoreHitboxes)
    if FovRing then pcall(function() FovRing:Remove() end) FovRing = nil end
    pcall(function() if App then App:Destroy() end end)
    App, Window = nil, nil
    log("unloaded")
end

_G.__ETHERIUM_UNI = {
    stop = stop,
    version = VERSION,
    esp = Esp,
    aim = Aim,
    hitbox = Hitbox,
    ui = cascade,
}

notify("Ready", "Right Shift toggles the window. " .. #Players:GetPlayers() .. " players online.",
       Symbols.checkmarkSeal, 5)
log("ready - " .. VERSION)
