-- MERIDIAN -- a glass cheat menu for any Roblox place
-- v3.2.0
--
-- Authentication is FlowAuth. The block right below this header is flow_init:
-- FlowAuth cuts it out of the uploaded source, protects it separately, and runs
-- it before authentication. Whatever it returns is the key FlowAuth checks. The
-- rest of this file stays locked until that key is accepted.
--
-- That block is public, readable code by design. It holds the key panel and
-- nothing else -- no secrets, no paid logic, and no variables from the script
-- below it, because at the moment it runs none of them exist yet.
--
-- One script, any place. No game pin, no config file, no engine.
-- Targets a real Roblox client: every datatype is expected to exist.
--
-- Chrome by WindUI (Footagesus/WindUI). WindUI draws with frames and
-- transparency only -- it puts no BlurEffect in Lighting and no model in the
-- Workspace, so hiding the window leaves nothing behind. That was the bug in
-- the Cascade build: its acrylic was a real part in the world and it stayed
-- visible after the GUI was disabled.
--
-- What is honest about this module:
--   ESP, skeleton, chams and the FOV ring are client-side. They always work.
--   Aim moves your own camera. Whether the shot lands is the game's call.
--   Hitbox resize is client-side geometry. Your raycasts hit the bigger part;
--     the server accepts it only if it trusts your hit report.

-- ---------------------------------------------------------------------------
-- KEY PANEL (flow_init)
-- ---------------------------------------------------------------------------
-- Must stay the first statement in this file: FlowAuth looks for it there.
-- Comments and compiler directives may precede it, nothing else.
--
-- currentKey is whatever the loader was called with. A saved key returns
-- immediately and the panel never appears. Returning nil hands the decision
-- back to FlowAuth, which keeps the supplied key or falls back to script_key.

flow_init(function(currentKey)
    if type(currentKey) == "string" and currentKey ~= "" then
        return currentKey
    end

    -- One place to change the get-key link. Leave it empty and the button is
    -- not drawn. FlowAuth's own helper is tried first, then this.
    local GET_KEY_URL = ""
    local KEY_FILE    = "meridian_key.txt"
    local PENDING     = "meridian_key.pending.txt"

    local function saved()
        if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
        local ok, present = pcall(isfile, KEY_FILE)
        if not ok or not present then return nil end
        local ok2, body = pcall(readfile, KEY_FILE)
        if not ok2 or type(body) ~= "string" then return nil end
        local k = body:gsub("%s+", "")
        if #k < 4 or #k > 512 then return nil end
        return k
    end

    local stored = saved()
    if stored then return stored end

    local Players      = game:GetService("Players")
    local UIS          = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")

    local ACCENT = Color3.fromHex("#7aa2ff")
    local DANGER = Color3.fromHex("#ff6b6b")

    local function corner(inst, r)
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r)
        c.Parent = inst
    end

    local holder
    local okH, hui = pcall(function() return gethui and gethui() end)
    if okH and hui then holder = hui else
        holder = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "MeridianKey"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = holder

    local veil = Instance.new("Frame")
    veil.Size = UDim2.fromScale(1, 1)
    veil.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    veil.BackgroundTransparency = 1
    veil.BorderSizePixel = 0
    veil.ZIndex = 1
    veil.Parent = gui
    TweenService:Create(veil, TweenInfo.new(0.35), { BackgroundTransparency = 0.35 }):Play()

    local panel = Instance.new("Frame")
    panel.AnchorPoint = Vector2.new(0.5, 0.5)
    panel.Position = UDim2.fromScale(0.5, 0.5)
    panel.Size = UDim2.fromOffset(400, 276)
    panel.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
    panel.BackgroundTransparency = 0.06
    panel.BorderSizePixel = 0
    panel.ZIndex = 2
    panel.Parent = gui
    corner(panel, 16)

    local ps = Instance.new("UIStroke")
    ps.Color = Color3.fromRGB(255, 255, 255)
    ps.Transparency = 0.86
    ps.Thickness = 1
    ps.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    ps.Parent = panel

    local glow = Instance.new("Frame")
    glow.Size = UDim2.new(1, 0, 0, 96)
    glow.BackgroundColor3 = ACCENT
    glow.BackgroundTransparency = 0.93
    glow.BorderSizePixel = 0
    glow.ZIndex = 2
    glow.Parent = panel
    corner(glow, 16)
    local fade = Instance.new("UIGradient")
    fade.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.55),
        NumberSequenceKeypoint.new(1, 1),
    })
    fade.Rotation = 90
    fade.Parent = glow

    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(24, 22)
    title.Size = UDim2.new(1, -48, 0, 24)
    title.Font = Enum.Font.GothamBold
    title.Text = "MERIDIAN"
    title.TextSize = 19
    title.TextColor3 = Color3.fromRGB(240, 242, 248)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 3
    title.Parent = panel

    local sub = Instance.new("TextLabel")
    sub.BackgroundTransparency = 1
    sub.Position = UDim2.fromOffset(24, 48)
    sub.Size = UDim2.new(1, -48, 0, 16)
    sub.Font = Enum.Font.Gotham
    sub.Text = "Key required"
    sub.TextSize = 12
    sub.TextColor3 = Color3.fromRGB(122, 128, 145)
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.ZIndex = 3
    sub.Parent = panel

    local field = Instance.new("Frame")
    field.Position = UDim2.fromOffset(24, 92)
    field.Size = UDim2.new(1, -48, 0, 44)
    field.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
    field.BorderSizePixel = 0
    field.ZIndex = 3
    field.Parent = panel
    corner(field, 10)
    local fs = Instance.new("UIStroke")
    fs.Color = Color3.fromRGB(255, 255, 255)
    fs.Transparency = 0.9
    fs.Thickness = 1
    fs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    fs.Parent = field

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -28, 1, 0)
    box.Position = UDim2.fromOffset(14, 0)
    box.BackgroundTransparency = 1
    box.Font = Enum.Font.Gotham
    box.Text = ""
    box.PlaceholderText = "cole sua key aqui"
    box.PlaceholderColor3 = Color3.fromRGB(90, 95, 110)
    box.TextSize = 14
    box.TextColor3 = Color3.fromRGB(235, 238, 245)
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.ClearTextOnFocus = false
    box.ZIndex = 4
    box.Parent = field

    box.Focused:Connect(function()
        TweenService:Create(fs, TweenInfo.new(0.15), { Transparency = 0.35, Color = ACCENT }):Play()
    end)
    box.FocusLost:Connect(function()
        TweenService:Create(fs, TweenInfo.new(0.15), { Transparency = 0.9, Color = Color3.fromRGB(255, 255, 255) }):Play()
    end)

    local btn = Instance.new("TextButton")
    btn.Position = UDim2.fromOffset(24, 150)
    btn.Size = UDim2.new(1, -48, 0, 42)
    btn.BackgroundColor3 = ACCENT
    btn.BackgroundTransparency = 0.1
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = "Entrar"
    btn.TextSize = 14
    btn.TextColor3 = Color3.fromRGB(12, 14, 20)
    btn.AutoButtonColor = false
    btn.ZIndex = 3
    btn.Parent = panel
    corner(btn, 10)

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.1 }):Play()
    end)

    local status = Instance.new("TextLabel")
    status.BackgroundTransparency = 1
    status.Position = UDim2.fromOffset(24, 202)
    status.Size = UDim2.new(1, -48, 0, 34)
    status.Font = Enum.Font.Gotham
    status.Text = "Sua key e verificada no servidor da FlowAuth."
    status.TextSize = 12
    status.TextWrapped = true
    status.TextYAlignment = Enum.TextYAlignment.Top
    status.TextXAlignment = Enum.TextXAlignment.Left
    status.TextColor3 = Color3.fromRGB(122, 128, 145)
    status.ZIndex = 3
    status.Parent = panel

    -- get-key link: FlowAuth's helper first, then the constant above
    local link = GET_KEY_URL
    if link == "" then
        local env = (getgenv and getgenv()) or _G
        local f = type(env) == "table" and env.FlowAuth or nil
        if type(f) == "table" and type(f.GetKeyLink) == "function" then
            local okL, got = pcall(function() return f:GetKeyLink() end)
            if okL and type(got) == "string" then link = got end
        end
    end

    if link ~= "" then
        local get = Instance.new("TextButton")
        get.AnchorPoint = Vector2.new(1, 0)
        get.Position = UDim2.new(1, -24, 1, -42)
        get.Size = UDim2.fromOffset(120, 16)
        get.BackgroundTransparency = 1
        get.Font = Enum.Font.Gotham
        get.Text = "pegar uma key"
        get.TextSize = 11
        get.TextColor3 = Color3.fromRGB(120, 150, 220)
        get.TextXAlignment = Enum.TextXAlignment.Right
        get.AutoButtonColor = false
        get.ZIndex = 4
        get.Parent = panel
        get.MouseButton1Click:Connect(function()
            if type(setclipboard) == "function" then pcall(setclipboard, link) end
            get.Text = "link copiado"
            get.TextColor3 = Color3.fromRGB(126, 231, 135)
        end)
    end

    -- drag
    local dragging, dragStart, startPos = false, nil, nil
    panel.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = panel.Position
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + d.X,
            startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- entrance + fit
    TweenService:Create(panel, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { Size = UDim2.fromOffset(400, 296) }):Play()

    local scale = Instance.new("UIScale")
    scale.Parent = panel
    local function fit()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        scale.Scale = math.min(1, (vp.X - 40) / 400, (vp.Y - 40) / 296)
    end
    fit()
    pcall(function()
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
    end)

    -- submit: hand the key back to FlowAuth, which checks it next
    local answer = nil
    local function submit()
        if answer ~= nil then return end
        local key = box.Text:gsub("%s+", "")
        if #key < 4 then
            status.Text = "Key vazia. Cola a key que voce recebeu."
            status.TextColor3 = DANGER
            return
        end
        btn.Text = "Conferindo"
        btn.BackgroundTransparency = 0.45
        box.TextEditable = false
        status.Text = "Enviando pra FlowAuth..."
        status.TextColor3 = Color3.fromRGB(122, 128, 145)
        -- Pending, not trusted. This key has not been checked yet; if FlowAuth
        -- refuses it the run is cancelled and the file below never promotes it.
        -- Writing straight to KEY_FILE here would make a bad key stick, and the
        -- next run would auto-return it with no way to reach the panel again.
        if type(writefile) == "function" then pcall(writefile, PENDING, key) end
        task.wait(0.18)
        answer = key
    end

    btn.MouseButton1Click:Connect(submit)
    box.FocusLost:Connect(function(enter) if enter then submit() end end)

    -- FlowAuth takes over the moment this returns. Anything left on screen here
    -- would sit on top of the menu, so the gui goes before the return.
    while answer == nil do task.wait(0.05) end
    pcall(function() gui:Destroy() end)
    return answer
end)

-- ---------------------------------------------------------------------------
-- KEY PROMOTION
-- ---------------------------------------------------------------------------
-- Reached only when FlowAuth accepted the key: everything above the flow_init
-- block is cut out and runs before the check, everything below runs after it.
-- So a pending key surviving to here is a key that worked. Promote it.

local TRUSTED_KEY = "meridian_key.txt"
local PENDING_KEY = "meridian_key.pending.txt"

local function promoteKey()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    local ok, present = pcall(isfile, PENDING_KEY)
    if not ok or not present then return end
    local ok2, body = pcall(readfile, PENDING_KEY)
    if not ok2 or type(body) ~= "string" then return end
    local key = body:gsub("%s+", "")
    if #key < 4 or #key > 512 then return end
    if type(writefile) == "function" then pcall(writefile, TRUSTED_KEY, key) end
    if type(delfile) == "function" then pcall(delfile, PENDING_KEY) end
end

pcall(promoteKey)

-- ---------------------------------------------------------------------------
-- NAME
-- ---------------------------------------------------------------------------
-- Change this one string and the window title, the floating pill, the settings
-- folder and every console line follow. Nothing else in the file hardcodes it.

local BRAND    = "MERIDIAN"

local VERSION  = "3.2.0"
local SETTINGS = "meridian_settings.txt"

local REPO = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/"

local UI_URLS = {
    -- Official WindUI release first: the script must not depend on a repo I
    -- stop maintaining. The mirror below is only a fallback for the day GitHub
    -- moves the release asset.
    "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua",
    REPO .. "ui/windui.lua",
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

local Cfg = { theme = "Dark" }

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
    look = "Visible",          -- Visible | Invisible | Original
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
-- Drawings. That array is the reason the old build leaked: iterating the set
-- called :Remove() on a table, pcall swallowed the error, and the skeleton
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
    -- No pruning here. Dropping entries on part.Parent == nil looks tidy and is
    -- wrong: a part can be parentless for a frame, and losing the entry means
    -- the next pass records the ALREADY RESIZED size as the original, so the
    -- restore puts back the big box. Dead parts are harmless -- restoreHitboxes
    -- pcalls every write.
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
-- WindUI
-- ---------------------------------------------------------------------------

local WindUI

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
        warn("[" .. BRAND .. "] WindUI download failed on both paths")
        return nil
    end

    local fn, cerr = loadstring(body, "windui")
    if type(fn) ~= "function" then
        warn("[" .. BRAND .. "] WindUI did not compile: " .. tostring(cerr))
        return nil
    end

    local ok, res = pcall(fn)
    if not ok then
        warn("[" .. BRAND .. "] WindUI errored while running: " .. tostring(res))
        return nil
    end

    if type(res) ~= "table" or type(res.CreateWindow) ~= "function" then
        warn("[" .. BRAND .. "] WindUI returned " .. type(res) .. " with no CreateWindow")
        return nil
    end

    return res
end

WindUI = bootUI()
if not WindUI then
    return
end

local AimParts    = {"Head", "HumanoidRootPart", "UpperTorso", "Torso"}
local HitboxParts = {"HumanoidRootPart", "Head"}

local Window
local UI = {}     -- refs to the master toggles, so Clean and Unload can flip them

local function notify(title, content, icon, duration)
    if not WindUI then return end
    pcall(function()
        WindUI:Notify({
            Title = tostring(title),
            Content = tostring(content),
            Icon = icon or "info",
            Duration = duration or 4,
        })
    end)
end

local function buildApp()
    -- A saved theme name that WindUI no longer ships would break the window on
    -- the next launch, so the first attempt is guarded and falls back to Dark.
    local okBuild, built = pcall(function()
        return WindUI:CreateWindow({
            Title = BRAND,
            Author = "meridian  |  v" .. VERSION,
            Folder = BRAND,
            Icon = "zap",
            Size = UDim2.fromOffset(820, 580),
            Theme = Cfg.theme,
            NewElements = true,
            HideSearchBar = false,
            Topbar = { Height = 44, ButtonsType = "Mac" },
            OpenButton = {
                Title = BRAND,
                Enabled = true,
                Draggable = true,
                CornerRadius = UDim.new(1, 0),
                StrokeThickness = 2,
            },
        })
    end)

    if not okBuild or not built then
        warn("[" .. BRAND .. "] theme " .. tostring(Cfg.theme) .. " refused, retrying on Dark")
        Cfg.theme = "Dark"
        saveSettings()
        Window = WindUI:CreateWindow({
            Title = BRAND,
            Author = "meridian  |  v" .. VERSION,
            Folder = BRAND,
            Icon = "zap",
            Size = UDim2.fromOffset(820, 580),
            Theme = "Dark",
            NewElements = true,
            HideSearchBar = false,
            Topbar = { Height = 44, ButtonsType = "Mac" },
            OpenButton = {
                Title = BRAND,
                Enabled = true,
                Draggable = true,
                CornerRadius = UDim.new(1, 0),
                StrokeThickness = 2,
            },
        })
    else
        Window = built
    end

    pcall(function()
        Window:Tag({ Title = "v" .. VERSION, Icon = "tag", Color = Color3.fromHex("#7aa2ff") })
    end)

    local combat = Window:Section({ Title = "Combat", Opened = true })
    local sys    = Window:Section({ Title = "System", Opened = true })

    -- Visuals --------------------------------------------------------------

    local visTab = combat:Tab({
        Title = "Visuals",
        Desc = "ESP, skeleton, chams",
        Icon = "eye",
    })

    visTab:Section({ Title = "ESP" })

    UI.espOn = visTab:Toggle({
        Title = "Enabled",
        Desc = DrawingAPI and "Drawn with the Drawing API, no Instances in the tree"
            or "This executor has no Drawing API, overlays cannot run",
        Value = Esp.on,
        Callback = function(v)
            Esp.on = v
            if v and not DrawingAPI then
                Esp.on = false
                notify("No Drawing API", "This executor cannot draw overlays", "alert-circle", 5)
                return
            end
            if not v then dropAll() end
        end,
    })

    visTab:Toggle({
        Title = "Team check",
        Desc = "Skip players on your own team",
        Value = Esp.teamCheck,
        Callback = function(v)
            Esp.teamCheck = v
            dropAll()
        end,
    })

    visTab:Toggle({
        Title = "Box", Desc = "Outline around the character, tinted by team",
        Value = Esp.box, Callback = function(v) Esp.box = v end,
    })

    visTab:Toggle({
        Title = "Fill", Desc = "Tinted panel inside the box",
        Value = Esp.fill, Callback = function(v) Esp.fill = v end,
    })

    visTab:Toggle({
        Title = "Health bar", Desc = "Vertical bar left of the box",
        Value = Esp.healthBar, Callback = function(v) Esp.healthBar = v end,
    })

    visTab:Toggle({
        Title = "Health text", Desc = "Exact numbers above the box",
        Value = Esp.healthText, Callback = function(v) Esp.healthText = v end,
    })

    visTab:Toggle({
        Title = "Name", Desc = "Display name above the box",
        Value = Esp.name, Callback = function(v) Esp.name = v end,
    })

    visTab:Toggle({
        Title = "Distance", Desc = "Metres below the box",
        Value = Esp.distance, Callback = function(v) Esp.distance = v end,
    })

    visTab:Toggle({
        Title = "Held tool", Desc = "Weapon or item in their hands",
        Value = Esp.tool, Callback = function(v) Esp.tool = v end,
    })

    visTab:Toggle({
        Title = "Tracer", Desc = "Line from your screen to each target",
        Value = Esp.tracer, Callback = function(v) Esp.tracer = v end,
    })

    visTab:Toggle({
        Title = "Skeleton", Desc = "Bones between every Motor6D joint",
        Value = Esp.skeleton, Callback = function(v) Esp.skeleton = v end,
    })

    visTab:Toggle({
        Title = "Chams", Desc = "Highlight through walls",
        Value = Esp.chams,
        Callback = function(v)
            Esp.chams = v
            if not v then
                for plr in pairs(CHAMS) do dropChams(plr) end
            end
        end,
    })

    visTab:Toggle({
        Title = "Visible only", Desc = "Hide anyone behind cover",
        Value = Esp.visibleOnly, Callback = function(v) Esp.visibleOnly = v end,
    })

    visTab:Slider({
        Title = "Range", Desc = "Nothing further than this is drawn",
        Step = 50,
        Value = { Min = 100, Max = 3000, Default = Esp.maxDistance },
        Callback = function(v) Esp.maxDistance = v end,
    })

    -- Aim ------------------------------------------------------------------

    local aimTab = combat:Tab({
        Title = "Aim",
        Desc = "Camera aim with smoothing",
        Icon = "crosshair",
    })

    aimTab:Paragraph({
        Title = "What this aim does",
        Desc = "Moves only your camera CFrame. It does not emit input and does not model "
            .. "interpolation or latency: the aim goes to where your client has the target, "
            .. "not where the server does.",
    })

    aimTab:Section({ Title = "Behaviour" })

    UI.aimOn = aimTab:Toggle({
        Title = "Enabled", Desc = "Hold the key below to lock on",
        Value = Aim.on, Callback = function(v) Aim.on = v end,
    })

    aimTab:Toggle({
        Title = "Team check", Desc = "Never lock a teammate",
        Value = Aim.teamCheck, Callback = function(v) Aim.teamCheck = v end,
    })

    aimTab:Toggle({
        Title = "Line of sight", Desc = "Ignore players behind cover",
        Value = Aim.visibleOnly, Callback = function(v) Aim.visibleOnly = v end,
    })

    aimTab:Dropdown({
        Title = "Hold key", Desc = "Aim only while this is held",
        Values = AimKeys, Value = Aim.key,
        Callback = function(choice) Aim.key = choice end,
    })

    aimTab:Dropdown({
        Title = "Target part", Desc = "Head drops faster, root is easier to hit",
        Values = AimParts, Value = Aim.part,
        Callback = function(choice) Aim.part = choice end,
    })

    aimTab:Section({ Title = "Tuning" })

    aimTab:Slider({
        Title = "Field of view", Desc = "Radius in pixels around the crosshair",
        Step = 10,
        Value = { Min = 20, Max = 900, Default = Aim.fov },
        Callback = function(v) Aim.fov = v end,
    })

    aimTab:Slider({
        Title = "Smoothing", Desc = "Higher is slower and harder to spot",
        Step = 1,
        Value = { Min = 2, Max = 100, Default = math.floor(Aim.smooth * 100) },
        Callback = function(v) Aim.smooth = v / 100 end,
    })

    aimTab:Slider({
        Title = "Prediction", Desc = "Lead by their velocity, 0 is off",
        Step = 5,
        Value = { Min = 0, Max = 300, Default = Aim.prediction },
        Callback = function(v) Aim.prediction = v end,
    })

    -- Hitbox ---------------------------------------------------------------

    local hbTab = combat:Tab({
        Title = "Hitbox",
        Desc = "Resizes their part on your client",
        Icon = "box",
    })

    hbTab:Paragraph({
        Title = "What this does",
        Desc = "Sets the target's part size on your client. Your raycasts hit the bigger box. "
            .. "The server accepts it only if it trusts your hit report; places that re-validate "
            .. "will ignore it.",
    })

    UI.hitboxOn = hbTab:Toggle({
        Title = "Enabled", Desc = "Every target gets a bigger part",
        Value = Hitbox.on,
        Callback = function(v)
            Hitbox.on = v
            if not v then restoreHitboxes() end
        end,
    })

    hbTab:Toggle({
        Title = "Team check", Desc = "Skip teammates",
        Value = Hitbox.teamCheck, Callback = function(v) Hitbox.teamCheck = v end,
    })

    hbTab:Dropdown({
        Title = "Which part", Desc = "Root is the usual choice",
        Values = HitboxParts, Value = Hitbox.part,
        Callback = function(choice)
            restoreHitboxes()
            Hitbox.part = choice
        end,
    })

    hbTab:Slider({
        Title = "Size", Desc = "Studs, per side",
        Step = 1,
        Value = { Min = 2, Max = 20, Default = Hitbox.size },
        Callback = function(v) Hitbox.size = v end,
    })

    UI.hitboxLook = hbTab:Dropdown({
        Title = "Appearance",
        Desc = "Visible paints the box neon red, Invisible hides it, Original leaves it alone",
        Values = {"Visible", "Invisible", "Original"},
        Value = Hitbox.look,
        Callback = function(choice)
            Hitbox.look = choice
            if Hitbox.on then pcall(applyHitboxes) end
        end,
    })

    hbTab:Button({
        Title = "Restore hitboxes", Icon = "rotate-ccw",
        Callback = function()
            restoreHitboxes()
            notify("Restored", "Every hitbox is back to original size", "check", 3)
        end,
    })

    -- Settings -------------------------------------------------------------

    local setTab = sys:Tab({
        Title = "Settings",
        Desc = "Theme and cleanup",
        Icon = "settings",
    })

    setTab:Dropdown({
        Title = "Theme", Desc = "WindUI themes",
        Values = {"Dark", "Light", "Blue", "Green", "Red", "Purple", "Pink", "Orange", "Gray"},
        Value = Cfg.theme,
        Callback = function(choice)
            Cfg.theme = choice
            pcall(function() WindUI:SetTheme(choice) end)
            saveSettings()
        end,
    })

    -- What FlowAuth says about the key this session is running on. These come
    -- from a signed server answer, so reading them here is safe; a caller
    -- writing getgenv().LRM_KeyTier gets a copy nobody reads.
    setTab:Section({ Title = "Licence" })

    local function humanise(seconds)
        if type(seconds) ~= "number" then return "desconhecido" end
        if seconds == math.huge or seconds > 315360000 then return "lifetime" end
        if seconds <= 0 then return "expirada" end
        local d = math.floor(seconds / 86400)
        local h = math.floor((seconds % 86400) / 3600)
        local m = math.floor((seconds % 3600) / 60)
        if d > 0 then return d .. "d " .. h .. "h" end
        if h > 0 then return h .. "h " .. m .. "m" end
        return m .. "m"
    end

    setTab:Paragraph({
        Title = "FlowAuth",
        Desc = "Tier: " .. tostring(LRM_KeyTier or "?")
            .. "   |   Expira em: " .. humanise(LRM_SecondsLeft)
            .. "   |   Execucoes: " .. tostring(LRM_TotalExecutions or "?")
            .. "\nNota da key: " .. tostring(LRM_UserNote or "?"),
    })

    setTab:Button({
        Title = "Copiar info da key", Icon = "copy",
        Callback = function()
            local text = table.concat({
                "script: " .. tostring(LRM_ScriptName or BRAND),
                "version: " .. tostring(LRM_ScriptVersion or VERSION),
                "tier: " .. tostring(LRM_KeyTier or "?"),
                "premium: " .. tostring(LRM_IsUserPremium),
                "expira em: " .. humanise(LRM_SecondsLeft),
                "execucoes: " .. tostring(LRM_TotalExecutions or "?"),
                "discord: " .. tostring(LRM_LinkedDiscordID or "?"),
                "nota: " .. tostring(LRM_UserNote or "?"),
            }, "\n")
            if type(setclipboard) == "function" then pcall(setclipboard, text) end
            notify("Copiado", "Info da key no clipboard", "check", 3)
        end,
    })

    setTab:Section({ Title = "Session" })

    setTab:Button({
        Title = "Clean everything", Icon = "trash-2",
        Callback = function()
            Esp.on, Aim.on, Hitbox.on = false, false, false
            restoreHitboxes()
            dropAll()
            -- The feature flags are off, but the switches would still read "on"
            -- without this. Flip them so the window tells the truth.
            for _, ref in ipairs({UI.espOn, UI.aimOn, UI.hitboxOn}) do
                pcall(function() ref:SetValue(false) end)
            end
            notify("Clean", "Overlays gone, hitboxes restored", "check", 3)
        end,
    })

    setTab:Button({
        Title = "Unload", Icon = "power",
        Callback = function()
            if type(_G.__mrd) == "table" then _G.__mrd.stop() end
        end,
    })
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

buildApp()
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
    pcall(function() if Window and Window.Destroy then Window:Destroy() end end)
    Window, UI = nil, {}
    log("unloaded")
end

-- stop() and version only. Handing out the feature tables here would let anyone
-- at the executor read every field name in the script without unpacking it.
_G.__mrd = {
    stop = stop,
    version = VERSION,
}

notify("Ready", #Players:GetPlayers() .. " players online. Use the " .. BRAND .. " pill to open.",
       "check", 5)
log("ready - " .. VERSION)
