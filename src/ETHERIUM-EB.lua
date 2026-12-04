-- ETHERIUM // EB
-- v1.0.0
--
-- Module two of the ETHERIUM framework. Target: "EB" Exercito Brasileiro,
-- place 13132367906 (group 32006599, tevez_segundo).
--
-- Chrome by Cascade (cascadeui/Cascade, MIT), vendored at ui/cascade.lua.
-- This module has no engine and no config file: a roleplay place has no
-- cosmetic payload to write, so everything here is client-side and instant.
--
-- What is honest about this module:
--   ESP and drawing are client-side. They always work.
--   Aim moves your own camera. Whether the hit lands is the game's call.
--   Walk speed, jump and noclip are client-side physics. Server checks, where
--   they exist, will pull you back. That is the game's right, not a bug here.

local VERSION   = "1.0.0"
local SETTINGS  = "etherium_eb.txt"
local EB_PLACE  = 13132367906
local EB_GROUP  = 32006599

local REPO = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"

local UI_URLS = {
    REPO .. "ui/cascade.lua",
    "https://github.com/cascadeui/Cascade/releases/download/v1.4.0/dist.luau",
}

-- ---------------------------------------------------------------------------
-- datatype stand-ins
-- ---------------------------------------------------------------------------
-- Same problem ETHERIUM hit on Matcha: Instance and game are there, the value
-- types are not, and Cascade builds ColorSequence gradients while it is still
-- defining its themes. Injection is textual, as leading locals, so no
-- setfenv/getgenv is required.

if typeof == nil then typeof = function(v) return type(v) end end
if warn == nil then warn = function(...) print(...) end end
if task == nil then
    task = {
        spawn = function(f, ...) return coroutine.resume(coroutine.create(f), ...) end,
        defer = function(f, ...) return coroutine.resume(coroutine.create(f), ...) end,
        delay = function(_, f, ...) return coroutine.resume(coroutine.create(f), ...) end,
        wait  = function() end,
    }
end

local SHIM_ORDER = {
    "ColorSequenceKeypoint", "ColorSequence",
    "NumberSequenceKeypoint", "NumberSequence",
    "NumberRange", "Rect", "TweenInfo", "Font", "Vector3", "CFrame",
}

local SHIM_SRC = {
    ColorSequenceKeypoint = "local ColorSequenceKeypoint = {new = function(t, c) "
        .. "return {Time = t or 0, Value = c} end}",
    ColorSequence = "local ColorSequence = {new = function(v) "
        .. "if type(v) == 'table' and v.Keypoints then return v end "
        .. "if type(v) ~= 'table' then v = {{Time = 0, Value = v}, {Time = 1, Value = v}} end "
        .. "return {Keypoints = v} end}",
    NumberSequenceKeypoint = "local NumberSequenceKeypoint = {new = function(t, v, e) "
        .. "return {Time = t or 0, Value = v or 0, Envelope = e or 0} end}",
    NumberSequence = "local NumberSequence = {new = function(v) "
        .. "if type(v) == 'table' and v.Keypoints then return v end "
        .. "if type(v) ~= 'table' then v = {{Time = 0, Value = v}, {Time = 1, Value = v}} end "
        .. "return {Keypoints = v} end}",
    NumberRange = "local NumberRange = {new = function(a, b) return {Min = a, Max = b or a} end}",
    Rect = "local Rect = {new = function(x1, y1, x2, y2) "
        .. "return {Min = {X = x1 or 0, Y = y1 or 0}, Max = {X = x2 or 0, Y = y2 or 0}} end}",
    TweenInfo = "local TweenInfo = {new = function(...) return {...} end}",
    Font = "local Font = {new = function(family, weight) return {Family = family, Weight = weight} end}",
    Vector3 = "local Vector3 = {new = function(x, y, z) return {X = x or 0, Y = y or 0, Z = z or 0} end}",
    CFrame = "local CFrame = {new = function(...) return {...} end, "
        .. "Angles = function(x, y, z) return {X = x or 0, Y = y or 0, Z = z or 0} end}",
}

local function missingIn(name)
    if name == "ColorSequenceKeypoint" then return ColorSequenceKeypoint == nil end
    if name == "ColorSequence" then return ColorSequence == nil end
    if name == "NumberSequenceKeypoint" then return NumberSequenceKeypoint == nil end
    if name == "NumberSequence" then return NumberSequence == nil end
    if name == "NumberRange" then return NumberRange == nil end
    if name == "Rect" then return Rect == nil end
    if name == "TweenInfo" then return TweenInfo == nil end
    if name == "Font" then return Font == nil end
    if name == "Vector3" then return Vector3 == nil end
    if name == "CFrame" then return CFrame == nil end
    return false
end

local shimLines, shimNames = {}, {}

local function addShim(name, src)
    shimLines[#shimLines + 1] = src
    shimNames[#shimNames + 1] = name
end

for _, name in ipairs(SHIM_ORDER) do
    if missingIn(name) then addShim(name, SHIM_SRC[name]) end
end

local enumBroken = false
do
    if Enum == nil then
        enumBroken = true
    else
        local ok, style = pcall(function() return Enum.EasingStyle end)
        if not ok or style == nil then
            enumBroken = true
        else
            local ok2, exp = pcall(function() return Enum.EasingStyle.Exponential end)
            if not ok2 or exp == nil then enumBroken = true end
        end
    end
end

if enumBroken then
    addShim("Enum",
        "local Enum = (function(real) "
        .. "local function member(c) return setmetatable({}, {__index = function(_, k) "
        .. "local v = nil "
        .. "if c then local ok, got = pcall(function() return c[k] end) if ok then v = got end end "
        .. "if v ~= nil then return v end "
        .. "return {Name = tostring(k), Value = 0} end}) end "
        .. "return setmetatable({}, {__index = function(_, cat) "
        .. "local c = nil "
        .. "if real then local ok, got = pcall(function() return real[cat] end) if ok then c = got end end "
        .. "return member(c) end}) end)(Enum)")
end

local SHIM_PRELUDE = #shimLines > 0 and (table.concat(shimLines, "\n") .. "\n") or ""

local Enum = (function(real)
    local categories, members = {}, {}
    return setmetatable({}, {
        __index = function(_, cat)
            local cached = categories[cat]
            if cached then return cached end

            local source = nil
            if real then
                local ok, got = pcall(function() return real[cat] end)
                if ok then source = got end
            end

            local memberCache = {}
            members[cat] = memberCache

            local proxy = setmetatable({}, {
                __index = function(_, key)
                    local hit = memberCache[key]
                    if hit ~= nil then return hit end

                    local value = nil
                    if source then
                        local ok, got = pcall(function() return source[key] end)
                        if ok then value = got end
                    end
                    if value == nil then value = {Name = tostring(key), Value = 0} end

                    memberCache[key] = value
                    return value
                end,
            })

            categories[cat] = proxy
            return proxy
        end,
    })
end)(Enum)

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting   = game:GetService("Lighting")
local UIS        = game:GetService("UserInputService")
local Workspace  = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera      = Workspace.CurrentCamera

local TOKEN = {}
_G.__ETHERIUM_EB_TOKEN = TOKEN

if type(_G.__ETHERIUM_EB) == "table" and type(_G.__ETHERIUM_EB.stop) == "function" then
    pcall(_G.__ETHERIUM_EB.stop)
end

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    print("[ETHERIUM EB] " .. (ok and msg or tostring(fmt)))
end

-- ---------------------------------------------------------------------------
-- settings
-- ---------------------------------------------------------------------------

local Cfg = {
    theme = "Dark",
    accent = "Blue",
    hotkey = true,          -- right shift toggles the window
}

local function loadSettings()
    if not isfile(SETTINGS) then return end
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
-- target selection
-- ---------------------------------------------------------------------------

local TeamCheck = true

local function alive(hum)
    return hum and hum.Parent and hum.Health > 0
end

local function characterOf(player)
    local char = player and player.Character
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
    if not (hum and root) then return nil end
    return char, hum, root
end

local function sameTeam(player)
    if not TeamCheck then return false end
    local me = LocalPlayer.Team
    return me ~= nil and player.Team == me
end

local function candidates()
    local out = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and not sameTeam(plr) then
            local char, hum, root = characterOf(plr)
            if char and alive(hum) then
                out[#out + 1] = {player = plr, char = char, hum = hum, root = root}
            end
        end
    end
    return out
end

-- ---------------------------------------------------------------------------
-- ESP -- Drawing, with a Billboard fallback for executors that lack it
-- ---------------------------------------------------------------------------

-- `rawget(_G, "Drawing")` is wrong here: _G is the shared cross-script table,
-- not the environment, and an executor's globals do not live in it. Read the
-- global directly; a missing one is simply nil.
local DrawingAPI = Drawing
if DrawingAPI == nil and type(getgenv) == "function" then
    local ok, g = pcall(getgenv)
    if ok and type(g) == "table" then DrawingAPI = g.Drawing end
end

local ESP = {
    on = false,
    box = true, name = true, distance = true, health = true,
    maxDistance = 900,
}

local drawings = {}

local function newDrawing(kind, props)
    local obj = DrawingAPI.new(kind)
    for k, v in pairs(props) do pcall(function() obj[k] = v end) end
    pcall(function() obj.Visible = false end)
    return obj
end

local function ensureDrawings(plr)
    local set = drawings[plr]
    if set then return set end

    set = {}
    if ESP.box then
        set.box = newDrawing("Square", {
            Color = Color3.fromRGB(255, 255, 255),
            Thickness = 1.6,
            Filled = false,
        })
        set.outline = newDrawing("Square", {
            Color = Color3.fromRGB(0, 0, 0),
            Thickness = 3.2,
            Filled = false,
        })
    end
    if ESP.health then
        set.healthBack = newDrawing("Square", {
            Color = Color3.fromRGB(0, 0, 0),
            Thickness = 1,
            Filled = true,
        })
        set.healthFill = newDrawing("Square", {
            Color = Color3.fromRGB(90, 220, 120),
            Thickness = 1,
            Filled = true,
        })
    end
    if ESP.name then
        set.name = newDrawing("Text", {
            Color = Color3.fromRGB(255, 255, 255),
            Size = 13,
            Center = true,
            Outline = true,
            OutlineColor = Color3.fromRGB(0, 0, 0),
        })
    end
    if ESP.distance then
        set.distance = newDrawing("Text", {
            Color = Color3.fromRGB(190, 190, 190),
            Size = 12,
            Center = true,
            Outline = true,
            OutlineColor = Color3.fromRGB(0, 0, 0),
        })
    end

    drawings[plr] = set
    return set
end

local function hideDrawings(set)
    if not set then return end
    for _, d in pairs(set) do pcall(function() d.Visible = false end) end
end

local function clearDrawings(plr)
    local set = drawings[plr]
    if not set then return end
    for _, d in pairs(set) do
        pcall(function() d.Visible = false end)
        pcall(function() d:Remove() end)
    end
    drawings[plr] = nil
end

local function clearAllDrawings()
    for plr in pairs(drawings) do clearDrawings(plr) end
    drawings = {}
end

local function viewportOf(pos)
    local ok, sp, onScreen = pcall(function()
        return Camera:WorldToViewportPoint(pos)
    end)
    -- typeof, not type: type() reports "userdata" for a Vector3, so a type()
    -- check here silently disabled ESP entirely.
    if not ok or typeof(sp) ~= "Vector3" or sp.Z <= 0 then return nil end
    return Vector2.new(sp.X, sp.Y), onScreen
end

local function updateEsp()
    for _, c in ipairs(candidates()) do
        local set = ensureDrawings(c.player)
        local head = c.char:FindFirstChild("Head")
        local top = head and head.Position or c.root.Position
        local bottom = c.root.Position - Vector3.new(0, 2.6, 0)

        local a = viewportOf(top)
        local b = viewportOf(bottom)
        local flat = (Camera.CFrame.Position - c.root.Position).Magnitude > ESP.maxDistance

        if not a or not b or flat then
            hideDrawings(set)
            continue
        end

        local height = math.abs(b.Y - a.Y)
        local width = height * 0.62
        local x = a.X - width / 2
        local y = a.Y

        pcall(function()
            if set.outline then
                set.outline.Size = Vector2.new(width, height)
                set.outline.Position = Vector2.new(x, y)
                set.outline.Visible = true
            end
            if set.box then
                set.box.Size = Vector2.new(width, height)
                set.box.Position = Vector2.new(x, y)
                set.box.Color = c.player.Team and c.player.Team.TeamColor.Color
                    or Color3.fromRGB(255, 255, 255)
                set.box.Visible = true
            end
            if set.healthBack and set.healthFill then
                local hp = math.clamp(c.hum.Health / math.max(c.hum.MaxHealth, 1), 0, 1)
                set.healthBack.Size = Vector2.new(2, height)
                set.healthBack.Position = Vector2.new(x - 5, y)
                set.healthBack.Visible = true
                set.healthFill.Size = Vector2.new(2, height * hp)
                set.healthFill.Position = Vector2.new(x - 5, y + (height - height * hp))
                set.healthFill.Color = Color3.fromRGB(
                    math.floor(255 * (1 - hp) + 90 * hp),
                    math.floor(60 + 160 * hp),
                    90)
                set.healthFill.Visible = true
            end
            if set.name then
                set.name.Text = c.player.DisplayName
                set.name.Position = Vector2.new(a.X, y - 17)
                set.name.Visible = true
            end
            if set.distance then
                set.distance.Text = math.floor((Camera.CFrame.Position - c.root.Position).Magnitude) .. "m"
                set.distance.Position = Vector2.new(a.X, y + height + 3)
                set.distance.Visible = true
            end
        end)
    end
end

-- ---------------------------------------------------------------------------
-- movement
-- ---------------------------------------------------------------------------

local Move = {
    speed = 16,
    speedOn = false,
    jump = 50,
    jumpOn = false,
    noclip = false,
    fly = false,
    flySpeed = 60,
}

local flyBody, flyGyro

local function humanoid()
    local _, hum = characterOf(LocalPlayer)
    return hum
end

local function applySpeed()
    local hum = humanoid()
    if not hum then return end
    pcall(function() hum.WalkSpeed = Move.speedOn and Move.speed or 16 end)
end

local function applyJump()
    local hum = humanoid()
    if not hum then return end
    pcall(function()
        hum.UseJumpPower = true
        hum.JumpPower = Move.jumpOn and Move.jump or 50
    end)
end

local function setNoclip(on)
    Move.noclip = on
    if on then return end
    local _, _, root = characterOf(LocalPlayer)
    if root then pcall(function() root.CanCollide = true end) end
end

local function stopFly()
    Move.fly = false
    if flyBody then pcall(function() flyBody:Destroy() end) flyBody = nil end
    if flyGyro then pcall(function() flyGyro:Destroy() end) flyGyro = nil end
end

local function startFly()
    local _, hum, root = characterOf(LocalPlayer)
    if not root then return false end

    stopFly()
    Move.fly = true

    local made = pcall(function()
        local body = Instance.new("BodyVelocity")
        body.Name = "EtheriumFly"
        body.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        body.Velocity = Vector3.new(0, 0, 0)
        body.Parent = root
        flyBody = body

        local gyro = Instance.new("BodyGyro")
        gyro.Name = "EtheriumFlyGyro"
        gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
        gyro.P = 1200
        gyro.Parent = root
        flyGyro = gyro
    end)
    if not made or not flyBody then
        stopFly()
        return false
    end

    pcall(function() hum.PlatformStand = true end)
    return true
end

-- ---------------------------------------------------------------------------
-- combat
-- ---------------------------------------------------------------------------

local Aim = {
    on = false,
    fov = 220,
    smooth = 0.22,
    part = "Head",
    visibleOnly = false,
}

local function bestTarget()
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local best, bestScore = nil, Aim.fov

    for _, c in ipairs(candidates()) do
        local part = c.char:FindFirstChild(Aim.part) or c.root
        local screen = viewportOf(part.Position)
        if screen then
            local d = (screen - center).Magnitude
            if d < bestScore then
                if Aim.visibleOnly then
                    local clear = true
                    pcall(function()
                        local params = RaycastParams.new()
                        params.FilterType = Enum.RaycastFilterType.Exclude
                        params.FilterDescendantsInstances = { LocalPlayer.Character }
                        local hit = Workspace:Raycast(Camera.CFrame.Position,
                            part.Position - Camera.CFrame.Position, params)
                        if hit and not hit.Instance:IsDescendantOf(c.char) then clear = false end
                    end)
                    if not clear then continue end
                end
                bestScore = d
                best = part
            end
        end
    end

    return best
end

local function updateAim()
    if not Aim.on then return end
    local part = bestTarget()
    if not part then return end

    local goal = CFrame.new(Camera.CFrame.Position, part.Position)
    Camera.CFrame = Camera.CFrame:Lerp(goal, math.clamp(Aim.smooth, 0.02, 1))

    pcall(function()
        local hum = humanoid()
        if hum then hum.AutoRotate = false end
    end)
end

-- ---------------------------------------------------------------------------
-- world
-- ---------------------------------------------------------------------------

local World = {bright = false}

local savedLighting = nil

local function setBright(on)
    World.bright = on
    if on then
        if not savedLighting then
            savedLighting = {
                Brightness = Lighting.Brightness,
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                FogEnd = Lighting.FogEnd,
            }
        end
        pcall(function()
            Lighting.Brightness = 4
            Lighting.Ambient = Color3.fromRGB(180, 180, 180)
            Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
            Lighting.FogEnd = 1e6
        end)
    elseif savedLighting then
        pcall(function()
            Lighting.Brightness = savedLighting.Brightness
            Lighting.Ambient = savedLighting.Ambient
            Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
            Lighting.FogEnd = savedLighting.FogEnd
        end)
        savedLighting = nil
    end
end

-- ---------------------------------------------------------------------------
-- teleport
-- ---------------------------------------------------------------------------

local function teleportTo(position)
    local _, _, root = characterOf(LocalPlayer)
    if not root then return false end
    pcall(function() root.CFrame = CFrame.new(position + Vector3.new(0, 3, 0)) end)
    return true
end

local function teleportToPlayer(name)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and (plr.Name == name or plr.DisplayName == name) then
            local _, _, root = characterOf(plr)
            if root then return teleportTo(root.Position) end
        end
    end
    return false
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

local function capabilities()
    local function mark(label, v) return label .. (v ~= nil and "=yes" or "=no") end
    return table.concat({
        mark("Instance", Instance), mark("game", game), mark("Enum", Enum),
        mark("Color3", Color3), mark("Drawing", DrawingAPI), mark("RaycastParams", RaycastParams),
        mark("setfenv", setfenv), mark("getgenv", getgenv), mark("getcustomasset", getcustomasset),
    }, " ")
end

local function bootUI()
    local body
    for _, url in ipairs(UI_URLS) do
        local got = fetch(url)
        if type(got) == "string" and #got > 50000 then body = got break end
    end
    if not body then
        warn("[ETHERIUM EB] Cascade download failed on both paths")
        return nil
    end

    local fn, cerr = loadstring(SHIM_PRELUDE .. body, "cascade")
    if type(fn) ~= "function" then
        warn("[ETHERIUM EB] Cascade did not compile: " .. tostring(cerr))
        warn("[ETHERIUM EB] environment: " .. capabilities())
        return nil
    end

    local ok, res = pcall(fn)
    if not ok then
        warn("[ETHERIUM EB] Cascade errored while running: " .. tostring(res))
        warn("[ETHERIUM EB] environment: " .. capabilities())
        return nil
    end

    if type(res) ~= "table" or type(res.New) ~= "function" then
        warn("[ETHERIUM EB] Cascade returned " .. type(res) .. " with no New")
        warn("[ETHERIUM EB] stand-ins: " ..
            (#shimNames > 0 and table.concat(shimNames, ", ") or "none needed"))
        warn("[ETHERIUM EB] environment: " .. capabilities())
        return nil
    end

    if #shimNames > 0 then
        warn("[ETHERIUM EB] stand-ins injected: " .. table.concat(shimNames, ", "))
    end
    return res
end

local placeOk = pcall(function() return game.PlaceId == EB_PLACE end) and game.PlaceId == EB_PLACE
if not placeOk then
    warn(("[ETHERIUM EB] this place is %s, designed for %d - most features will idle")
        :format(tostring(game.PlaceId), EB_PLACE))
end

cascade = bootUI()
if not cascade then
    return
end

local Symbols = cascade.Symbols

-- ---------------------------------------------------------------------------
-- app
-- ---------------------------------------------------------------------------

local Themes  = {"Dark", "Light"}
local Accents = {"Blue", "Purple", "Pink", "Red", "Orange", "Yellow", "Green", "Graphite"}

local function indexOf(list, value)
    for i, v in ipairs(list) do if v == value then return i end end
    return 1
end

local App, Window

local function notify(title, body, icon, duration)
    if not App then return end
    pcall(function()
        App:Notification({
            App = "ETHERIUM EB",
            AppIcon = Symbols.personCropSquare,
            Title = tostring(title),
            Subtitle = tostring(body),
            Icon = icon,
            Duration = duration or 3,
        })
    end)
end

local function buildApp()
    local theme = cascade.Themes[Cfg.theme] or cascade.Themes.Dark
    local accent = cascade.Accents[Cfg.accent] or cascade.Accents.Blue

    App = cascade.New({ Theme = theme, Accent = accent, WindowPill = true })

    Window = App:Window({
        Title = "ETHERIUM",
        Subtitle = "EB - Exercito Brasileiro",
        Searching = true,
        Draggable = true,
        Resizable = true,
        Dropshadow = true,
        UIBlur = true,
        Size = UDim2.fromOffset(860, 620),
    })

    local main = Window:Section({ Title = "Combat" })

    -- Players --------------------------------------------------------------

    local espTab = main:Tab({ Title = "Players", Icon = Symbols.personCropSquare, Selected = true })

    local function toggleRow(parent, title, subtitle, value, onChange, search)
        local row = parent:Row({ SearchIndex = search or title })
        row:Left():TitleStack({ Title = title, Subtitle = subtitle })
        row:Right():Toggle({
            Value = value,
            ValueChanged = function(_, v) onChange(v) end,
        })
    end

    local espForm = espTab:PageSection({
        Title = "ESP",
        Subtitle = DrawingAPI and "Drawn over every player in range"
            or "This executor has no Drawing API, ESP cannot run",
    }):Form()

    toggleRow(espForm, "Enabled", "Boxes, names and health over players", ESP.on, function(v)
        ESP.on = v
        if v then
            if not DrawingAPI then
                ESP.on = false
                notify("No Drawing API", "This executor cannot draw overlays", Symbols.circle, 5)
                return
            end
            notify("ESP on", "Hold the angle, they glow", Symbols.checkmarkSeal, 2)
        else
            clearAllDrawings()
        end
    end, "esp enabled")

    toggleRow(espForm, "Team check", "Skip players on your own team", TeamCheck, function(v)
        TeamCheck = v
        clearAllDrawings()
    end, "team check")

    toggleRow(espForm, "Box", "Outline around the character", ESP.box, function(v)
        ESP.box = v
        clearAllDrawings()
    end)

    toggleRow(espForm, "Health bar", "Vertical bar on the left of the box", ESP.health, function(v)
        ESP.health = v
        clearAllDrawings()
    end)

    toggleRow(espForm, "Name", "Display name above the box", ESP.name, function(v)
        ESP.name = v
        clearAllDrawings()
    end)

    toggleRow(espForm, "Distance", "Metres below the box", ESP.distance, function(v)
        ESP.distance = v
        clearAllDrawings()
    end)

    local rangeRow = espForm:Row({ SearchIndex = "esp range distance" })
    rangeRow:Left():TitleStack({ Title = "Range", Subtitle = "Nothing further than this is drawn" })
    rangeRow:Right():Slider({
        Minimum = 100,
        Maximum = 2000,
        Value = ESP.maxDistance,
        ValueChanged = function(_, v)
            ESP.maxDistance = math.floor(v)
        end,
    })

    -- Movement -------------------------------------------------------------

    local moveTab = main:Tab({ Title = "Movement", Icon = Symbols.bolt })

    local speedForm = moveTab:PageSection({ Title = "Speed" }):Form()

    toggleRow(speedForm, "Walk speed", "Client-side, the server may pull you back", Move.speedOn,
        function(v)
            Move.speedOn = v
            applySpeed()
        end, "walkspeed speed")

    local speedRow = speedForm:Row({ SearchIndex = "speed value" })
    speedRow:Left():TitleStack({ Title = "Studs per second", Subtitle = "16 is the game's default" })
    speedRow:Right():Slider({
        Minimum = 16,
        Maximum = 220,
        Value = Move.speed,
        ValueChanged = function(_, v)
            Move.speed = math.floor(v)
            applySpeed()
        end,
    })

    local jumpForm = moveTab:PageSection({ Title = "Jump" }):Form()

    toggleRow(jumpForm, "Jump power", "Higher than the game allows", Move.jumpOn, function(v)
        Move.jumpOn = v
        applyJump()
    end, "jump power")

    local jumpRow = jumpForm:Row({ SearchIndex = "jump value" })
    jumpRow:Left():TitleStack({ Title = "Power", Subtitle = "50 is the game's default" })
    jumpRow:Right():Slider({
        Minimum = 50,
        Maximum = 400,
        Value = Move.jump,
        ValueChanged = function(_, v)
            Move.jump = math.floor(v)
            applyJump()
        end,
    })

    local clipForm = moveTab:PageSection({ Title = "Clip and flight" }):Form()

    toggleRow(clipForm, "Noclip", "Walks through walls, client-side only", Move.noclip, function(v)
        setNoclip(v)
    end, "noclip")

    toggleRow(clipForm, "Fly", "WASD moves you, space up, ctrl down", Move.fly, function(v)
        if v then
            if startFly() then
                notify("Fly on", "Space rises, Control drops", Symbols.bolt, 3)
            else
                notify("Fly failed", "No character to attach to", Symbols.circle, 4)
            end
        else
            stopFly()
        end
    end, "fly")

    local flyRow = clipForm:Row({ SearchIndex = "fly speed" })
    flyRow:Left():TitleStack({ Title = "Flight speed", Subtitle = "How fast Fly carries you" })
    flyRow:Right():Slider({
        Minimum = 20,
        Maximum = 300,
        Value = Move.flySpeed,
        ValueChanged = function(_, v) Move.flySpeed = math.floor(v) end,
    })

    -- Combat ---------------------------------------------------------------

    local aimTab = main:Tab({ Title = "Combat", Icon = Symbols.circle })

    local aimForm = aimTab:PageSection({
        Title = "Camera aim",
        Subtitle = "Moves your own camera. Whether the shot lands is the game's call.",
    }):Form()

    toggleRow(aimForm, "Enabled", "Locks the camera toward the closest target", Aim.on, function(v)
        Aim.on = v
        if not v then
            pcall(function()
                local hum = humanoid()
                if hum then hum.AutoRotate = true end
            end)
        end
    end, "aimbot aim enabled")

    toggleRow(aimForm, "Line of sight", "Ignore players behind cover", Aim.visibleOnly, function(v)
        Aim.visibleOnly = v
    end, "line of sight wall check")

    local fovRow = aimForm:Row({ SearchIndex = "fov field of view" })
    fovRow:Left():TitleStack({ Title = "Field of view", Subtitle = "Pixels from the centre of the screen" })
    fovRow:Right():Slider({
        Minimum = 20,
        Maximum = 800,
        Value = Aim.fov,
        ValueChanged = function(_, v) Aim.fov = math.floor(v) end,
    })

    local smoothRow = aimForm:Row({ SearchIndex = "smoothness" })
    smoothRow:Left():TitleStack({ Title = "Smoothing", Subtitle = "Lower is snappier and easier to spot" })
    smoothRow:Right():Slider({
        Minimum = 2,
        Maximum = 100,
        Value = math.floor(Aim.smooth * 100),
        ValueChanged = function(_, v) Aim.smooth = v / 100 end,
    })

    -- Teleport -------------------------------------------------------------

    local tpTab = main:Tab({ Title = "Teleport", Icon = Symbols.arrowTriangle2Circlepath })

    local tpForm = tpTab:PageSection({ Title = "To a player" }):Form()

    local names = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then names[#names + 1] = plr.Name end
    end
    table.sort(names)

    local chosen = names[1] or ""

    local pickRow = tpForm:Row({ SearchIndex = "teleport player" })
    pickRow:Left():TitleStack({ Title = "Player", Subtitle = #names .. " online" })

    local targetPick
    if #names > 0 then
        targetPick = pickRow:Right():PullDownButton({
            Label = chosen,
            Options = names,
            Value = 1,
            ValueChanged = function(_, i) chosen = names[i] or names[1] end,
        })
    end

    local goRow = tpForm:Row()
    goRow:Left():TitleStack({ Title = "Go", Subtitle = "Drops you next to them" })
    goRow:Right():Button({
        Label = "Teleport",
        Pushed = function()
            if not chosen or chosen == "" then
                notify("No player", "Nobody else is in the server", Symbols.circle, 4)
                return
            end
            if teleportToPlayer(chosen) then
                notify("Moved", "Next to " .. chosen, Symbols.checkmarkSeal, 3)
            else
                notify("Teleport failed", "That player has no character", Symbols.circle, 4)
            end
        end,
    })

    local spawnForm = tpTab:PageSection({ Title = "To a place" }):Form()

    local spawnRow = spawnForm:Row()
    spawnRow:Left():TitleStack({ Title = "Spawn", Subtitle = "Back to where you joined" })
    spawnRow:Right():Button({
        Label = "Go",
        State = "Secondary",
        Pushed = function()
            local ok, pos = pcall(function()
                return Workspace:FindFirstChildOfClass("SpawnLocation").Position
            end)
            if ok and pos and teleportTo(pos) then
                notify("Spawn", "Back to the start", Symbols.checkmarkSeal, 3)
            else
                notify("No spawn", "This place has no SpawnLocation", Symbols.circle, 4)
            end
        end,
    })

    local listRow = spawnForm:Row()
    listRow:Left():TitleStack({ Title = "Refresh players", Subtitle = "Rebuild the list after joins" })
    listRow:Right():Button({
        Label = "Refresh",
        State = "Secondary",
        Pushed = function()
            if not targetPick then
                notify("Empty", "Nobody to list", Symbols.circle, 3)
                return
            end
            local fresh = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then fresh[#fresh + 1] = plr.Name end
            end
            table.sort(fresh)
            pcall(function() targetPick.Options = fresh end)
            notify("Refreshed", #fresh .. " players", Symbols.checkmarkSeal, 2)
        end,
    })

    -- World ----------------------------------------------------------------

    local worldTab = main:Tab({ Title = "World", Icon = Symbols.sparkles })

    local worldForm = worldTab:PageSection({ Title = "Lighting" }):Form()

    toggleRow(worldForm, "Fullbright", "Raises ambient light and lifts the fog", World.bright, function(v)
        setBright(v)
    end, "fullbright")

    local infoRow = worldForm:Row()
    infoRow:Left():TitleStack({
        Title = "Place",
        Subtitle = tostring(game.PlaceId) .. "  |  " .. tostring(#Players:GetPlayers()) .. " players",
    })

    -- Settings -------------------------------------------------------------

    local sys = Window:Section({ Title = "System" })
    local setTab = sys:Tab({ Title = "Settings", Icon = Symbols.gearshape })

    local lookForm = setTab:PageSection({ Title = "Appearance" }):Form()

    local themeRow = lookForm:Row({ SearchIndex = "theme" })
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

    local accentRow = lookForm:Row({ SearchIndex = "accent colour" })
    accentRow:Left():TitleStack({ Title = "Accent", Subtitle = "Every switch and selection" })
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

    local miscForm = setTab:PageSection({ Title = "Session" }):Form()

    toggleRow(miscForm, "Right Shift", "Shows and hides this window", Cfg.hotkey, function(v)
        Cfg.hotkey = v
        saveSettings()
    end, "hotkey right shift")

    local unloadRow = miscForm:Row()
    unloadRow:Left():TitleStack({ Title = "Unload", Subtitle = "Stops every loop and removes the window" })
    unloadRow:Right():Button({
        Label = "Unload",
        State = "Destructive",
        Pushed = function()
            if type(_G.__ETHERIUM_EB) == "table" then _G.__ETHERIUM_EB.stop() end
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

local function flow()
    -- ESP runs on Heartbeat at render cadence; Camera aim on RenderStepped so it
    -- wins the frame against the game's own camera update.
    if ESP.on and DrawingAPI then
        pcall(updateEsp)
    end
    if Aim.on then
        pcall(updateAim)
    end
end

local function movementTick()
    if Move.noclip then
        local char = characterOf(LocalPlayer)
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    pcall(function() part.CanCollide = false end)
                end
            end
        end
    end

    if Move.fly and flyBody then
        local ok, _, _, root = pcall(characterOf, LocalPlayer)
        if ok and root then
            local dir = Vector3.new(0, 0, 0)
            local cam = Camera.CFrame
            if UIS:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.LookVector end
            if UIS:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.RightVector end
            if UIS:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0, 1, 0) end
            if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0, 1, 0) end
            pcall(function()
                flyBody.Velocity = dir.Magnitude > 0 and dir.Unit * Move.flySpeed or Vector3.new(0, 0, 0)
                if flyGyro then flyGyro.CFrame = cam end
            end)
        end
    end
end

local hotkeyWasDown = false

local function hotkeyTick()
    if not Cfg.hotkey or not App then return end
    local down = UIS:IsKeyDown(Enum.KeyCode.RightShift)
    if down and not hotkeyWasDown then
        pcall(function() App.Enabled = not App.Enabled end)
    end
    hotkeyWasDown = down
end

local function refreshPlayers()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            plr.CharacterAdded:Connect(function()
                clearDrawings(plr)
            end)
        end
    end
    Players.PlayerRemoving:Connect(function(plr) clearDrawings(plr) end)
end

-- ---------------------------------------------------------------------------
-- start
-- ---------------------------------------------------------------------------

buildApp()
pcall(refreshPlayers)

bind(RunService, "Heartbeat", function()
    if not App then return end
    hotkeyTick()
end)

bind(RunService, "RenderStepped", flow)
bind(RunService, "Stepped", movementTick)

local function stop()
    if _G.__ETHERIUM_EB_TOKEN == TOKEN then _G.__ETHERIUM_EB_TOKEN = nil end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    connections = {}
    pcall(clearAllDrawings)
    pcall(stopFly)
    pcall(setNoclip, false)
    pcall(setBright, false)
    pcall(function() if App then App:Destroy() end end)
    App, Window = nil, nil
    log("unloaded")
end

_G.__ETHERIUM_EB = {
    stop = stop,
    version = VERSION,
    place = EB_PLACE,
    group = EB_GROUP,
    esp = ESP,
    move = Move,
    aim = Aim,
    world = World,
    ui = cascade,
}

notify("Ready", "Right Shift toggles the window. " .. #Players:GetPlayers() .. " players online.",
       Symbols.checkmarkSeal, 5)
log("ready - " .. VERSION)
