-- MERIDIAN GATE -- asks for a FlowAuth key, then hands it to the loader
-- v1.0.0
--
-- How FlowAuth works, from its own loader: the loader file holds a single-use
-- launch ticket, downloads the runtime, and calls runtime(credential) where
-- credential is whatever you passed to the loader chunk. The key check lives
-- inside that runtime, on their side. Nothing on the client can say whether a
-- key is valid, so this gate does not try: it collects the key, calls the
-- loader with it, and reports what comes back.
--
-- FlowAuth's runtime is delivered only after the check passes, so a rejected
-- key ends in an error out of the loader call. That error is caught here and
-- shown on the panel. A valid key runs MERIDIAN and this panel disappears.
--
-- The loader is fetched fresh on every attempt. The launch ticket inside it is
-- single-use, so reusing a downloaded copy fails with launch_ticket_rejected.

-- ---------------------------------------------------------------------------
-- CONFIG
-- ---------------------------------------------------------------------------

local BRAND   = "MERIDIAN"
local VERSION = "1.0.0"

-- The loader hash FlowAuth gave you for the project. One place to change it.
local LOADER_URL = "https://flowauth.net/v1/loaders/edeccac31b607c1763fee99b16f3b036.lua"

-- Saved key, so the panel only appears once per machine.
local KEY_FILE = "meridian_key.txt"

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local UIS          = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local function log(fmt, ...)
    local ok, msg = pcall(string.format, fmt, ...)
    print("[" .. BRAND .. "] " .. (ok and msg or tostring(fmt)))
end

local ACCENT = Color3.fromHex("#7aa2ff")
local DANGER = Color3.fromHex("#ff6b6b")
local OKCOL  = Color3.fromHex("#7ee787")

-- ---------------------------------------------------------------------------
-- storage
-- ---------------------------------------------------------------------------

local function readKey()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return nil end
    local ok, present = pcall(isfile, KEY_FILE)
    if not ok or not present then return nil end
    local ok2, body = pcall(readfile, KEY_FILE)
    if not ok2 or type(body) ~= "string" then return nil end
    local key = body:gsub("%s+", "")
    if #key < 4 or #key > 128 then return nil end
    return key
end

local function writeKey(key)
    if type(writefile) ~= "function" then return end
    pcall(writefile, KEY_FILE, key)
end

local function forgetKey()
    if type(delfile) == "function" then pcall(delfile, KEY_FILE) end
end

-- ---------------------------------------------------------------------------
-- ui helpers
-- ---------------------------------------------------------------------------

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function stroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Transparency = transparency or 0.85
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function pad(parent, all)
    local p = Instance.new("UIPadding")
    p.PaddingTop = UDim.new(0, all)
    p.PaddingBottom = UDim.new(0, all)
    p.PaddingLeft = UDim.new(0, all)
    p.PaddingRight = UDim.new(0, all)
    p.Parent = parent
    return p
end

-- ---------------------------------------------------------------------------
-- the panel
-- ---------------------------------------------------------------------------

local Gate = {}
Gate.state = "idle"       -- idle | checking | denied
Gate.dots = 0

local function makeGui()
    local holder
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then
        holder = hui
    else
        holder = LocalPlayer:WaitForChild("PlayerGui")
    end

    local gui = Instance.new("ScreenGui")
    gui.Name = "MeridianGate"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = holder
    return gui
end

local function build()
    local gui = makeGui()
    Gate.gui = gui

    -- dim the game behind the panel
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
    panel.Size = UDim2.fromOffset(400, 296)
    panel.BackgroundColor3 = Color3.fromRGB(14, 16, 22)
    panel.BackgroundTransparency = 1
    panel.BorderSizePixel = 0
    panel.ZIndex = 2
    panel.Parent = gui
    Gate.panel = panel
    corner(panel, 16)
    stroke(panel, Color3.fromRGB(255, 255, 255), 0.86, 1)

    -- a soft top glow, no blur: a gradient on the header strip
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

    -- title
    local title = Instance.new("TextLabel")
    title.BackgroundTransparency = 1
    title.Position = UDim2.fromOffset(24, 22)
    title.Size = UDim2.new(1, -48, 0, 24)
    title.Font = Enum.Font.GothamBold
    title.Text = BRAND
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
    sub.Text = "Key required  |  v" .. VERSION
    sub.TextSize = 12
    sub.TextColor3 = Color3.fromRGB(122, 128, 145)
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.ZIndex = 3
    sub.Parent = panel

    -- key field
    local field = Instance.new("Frame")
    field.Position = UDim2.fromOffset(24, 92)
    field.Size = UDim2.new(1, -48, 0, 44)
    field.BackgroundColor3 = Color3.fromRGB(24, 27, 36)
    field.BackgroundTransparency = 0
    field.BorderSizePixel = 0
    field.ZIndex = 3
    field.Parent = panel
    corner(field, 10)
    local fieldStroke = stroke(field, Color3.fromRGB(255, 255, 255), 0.9, 1)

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
    Gate.box = box

    box.Focused:Connect(function()
        TweenService:Create(fieldStroke, TweenInfo.new(0.15), { Transparency = 0.35, Color = ACCENT }):Play()
    end)
    box.FocusLost:Connect(function(enter)
        TweenService:Create(fieldStroke, TweenInfo.new(0.15), { Transparency = 0.9, Color = Color3.fromRGB(255, 255, 255) }):Play()
        if enter then Gate.submit() end
    end)

    -- button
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
    Gate.btn = btn

    btn.MouseEnter:Connect(function()
        if Gate.state == "checking" then return end
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0 }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.1 }):Play()
    end)
    btn.MouseButton1Click:Connect(function() Gate.submit() end)

    -- status line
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
    Gate.status = status

    -- footer
    local foot = Instance.new("TextLabel")
    foot.BackgroundTransparency = 1
    foot.Position = UDim2.new(0, 24, 1, -42)
    foot.Size = UDim2.new(1, -48, 0, 16)
    foot.Font = Enum.Font.Gotham
    foot.Text = "Entrar sem key  \226\128\162  esquecer key salva"
    foot.TextSize = 11
    foot.TextColor3 = Color3.fromRGB(84, 90, 106)
    foot.TextXAlignment = Enum.TextXAlignment.Left
    foot.ZIndex = 3
    foot.Parent = panel

    local skip = Instance.new("TextButton")
    skip.AnchorPoint = Vector2.new(1, 0)
    skip.Position = UDim2.new(1, -24, 1, -42)
    skip.Size = UDim2.fromOffset(120, 16)
    skip.BackgroundTransparency = 1
    skip.Font = Enum.Font.Gotham
    skip.Text = "esquecer key"
    skip.TextSize = 11
    skip.TextColor3 = Color3.fromRGB(84, 90, 106)
    skip.TextXAlignment = Enum.TextXAlignment.Right
    skip.AutoButtonColor = false
    skip.ZIndex = 4
    skip.Parent = panel

    skip.MouseEnter:Connect(function() skip.TextColor3 = Color3.fromRGB(150, 156, 172) end)
    skip.MouseLeave:Connect(function() skip.TextColor3 = Color3.fromRGB(84, 90, 106) end)
    skip.MouseButton1Click:Connect(function()
        forgetKey()
        box.Text = ""
        Gate.say("Key salva apagada.", Color3.fromRGB(122, 128, 145))
    end)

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
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)

    -- entrance
    panel.Size = UDim2.fromOffset(400, 276)
    TweenService:Create(panel, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        { BackgroundTransparency = 0.06, Size = UDim2.fromOffset(400, 296) }):Play()

    -- small screens: shrink rather than clip. Scale only -- animating Size as
    -- well would apply the two together and the panel would come out tiny.
    local ui = Instance.new("UIScale")
    ui.Parent = panel
    Gate.scale = ui

    local function fit()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        ui.Scale = math.min(1, (vp.X - 40) / 400, (vp.Y - 40) / 296)
    end
    fit()
    pcall(function()
        workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
    end)
end

function Gate.say(text, color)
    if not Gate.status then return end
    Gate.status.Text = text
    Gate.status.TextColor3 = color or Color3.fromRGB(122, 128, 145)
end

function Gate.spin(on)
    if not Gate.btn then return end
    Gate.state = on and "checking" or "idle"
    Gate.btn.Text = on and "Verificando" or "Entrar"
    Gate.box.TextEditable = not on
    if on then
        Gate.btn.BackgroundTransparency = 0.45
    else
        TweenService:Create(Gate.btn, TweenInfo.new(0.15), { BackgroundTransparency = 0.1 }):Play()
    end
end

-- ---------------------------------------------------------------------------
-- the FlowAuth hand off
-- ---------------------------------------------------------------------------

local function fetchLoader()
    local ok, body = pcall(function() return game:HttpGet(LOADER_URL) end)
    if not ok or type(body) ~= "string" then
        return nil, "nao deu pra baixar o loader da FlowAuth"
    end
    -- A missing project answers with JSON, not Lua. Anything under a kilobyte
    -- is not the loader either: it ships with a launch ticket compressed in.
    if #body < 1000 or body:sub(1, 1) == "{" then
        return nil, "loader invalido (" .. #body .. " bytes)"
    end
    local chunk, cerr = loadstring(body)
    if type(chunk) ~= "function" then
        return nil, "loader nao compilou: " .. tostring(cerr)
    end
    return chunk
end

function Gate.submit()
    if Gate.state == "checking" then return end

    local key = Gate.box and Gate.box.Text or ""
    key = key:gsub("%s+", "")
    if #key < 4 then
        Gate.say("Key vazia. Cola a key que voce recebeu.", DANGER)
        return
    end

    Gate.spin(true)
    Gate.failure = nil
    Gate.say("Baixando o loader...", Color3.fromRGB(122, 128, 145))

    -- The loader blocks for seconds while it pulls the runtime, so it runs in
    -- its own thread and the panel keeps animating on the render loop.
    task.spawn(function()
        local chunk, why = fetchLoader()
        if not chunk then
            Gate.failure = why
            return
        end

        Gate.say("Key enviada pra FlowAuth...", Color3.fromRGB(122, 128, 145))

        -- The key goes in as the loader's vararg. FlowAuth reads it as
        -- `credential` and hands it to the runtime, which decides.
        --
        -- Do not assume this ever returns. On success the runtime goes on to
        -- run the payload, so the call can stay open for the whole session.
        -- The main thread watches for _G.__mrd instead of waiting on this.
        local ok, result = pcall(chunk, key)
        if not ok then
            -- Everything the runtime raises lands here: expired key, HWID
            -- lock, wrong project, a banned user, a failed download.
            local text = tostring(result)
            text = text:gsub("^.-:%d+:%s*", "")
            if #text > 150 then text = text:sub(1, 150) .. "..." end
            Gate.failure = "Key recusada: " .. text
        end
        -- Returning with ok == true proves nothing: see the poll below.
    end)

    task.spawn(function()
        local deadline = os.clock() + 45
        while os.clock() < deadline do
            if Gate.failure then
                Gate.spin(false)
                Gate.say(Gate.failure, DANGER)
                Gate.shake()
                return
            end
            -- MERIDIAN publishes its handle right after its window is built,
            -- which is the only reliable "it actually ran" signal we have.
            if type(_G.__mrd) == "table" and type(_G.__mrd.stop) == "function" then
                writeKey(key)
                Gate.say("Key aceita. Abrindo o " .. BRAND .. "...", OKCOL)
                task.wait(0.3)
                if Gate.spinConn then pcall(function() Gate.spinConn:Disconnect() end) end
                Gate.spinConn = nil
                if Gate.gui then pcall(function() Gate.gui:Destroy() end) end
                Gate.gui = nil
                log("gate passed")
                return
            end
            task.wait(0.15)
        end
        -- No error and no handle: FlowAuth answered neither way. Put the panel
        -- back instead of leaving a spinner that never ends.
        Gate.spin(false)
        Gate.say("FlowAuth nao respondeu em 45s. Tenta de novo.", DANGER)
    end)
end

function Gate.shake()
    if not Gate.panel then return end
    local base = Gate.panel.Position
    for i = 1, 3 do
        local d = (i % 2 == 1) and 8 or -8
        TweenService:Create(Gate.panel, TweenInfo.new(0.05), { Position = base + UDim2.fromOffset(d, 0) }):Play()
        task.wait(0.05)
    end
    TweenService:Create(Gate.panel, TweenInfo.new(0.08), { Position = base }):Play()
end

-- ---------------------------------------------------------------------------
-- run
-- ---------------------------------------------------------------------------

build()

-- animate the dots on the button while the check is in flight
Gate.spinConn = RunService.RenderStepped:Connect(function()
    if Gate.state ~= "checking" or not Gate.btn then return end
    Gate.dots = Gate.dots + 1
    if Gate.dots % 18 == 0 then
        Gate.btn.Text = "Verificando" .. string.rep(".", (Gate.dots // 18) % 4)
    end
end)

log("gate ready - " .. VERSION)

-- A saved key is tried once on launch. If it fails the panel is already on
-- screen with the box empty, so there is nothing else to do here.
local saved = readKey()
if saved then
    if Gate.box then Gate.box.Text = saved end
    Gate.say("Key salva encontrada. Conferindo...", Color3.fromRGB(122, 128, 145))
    task.defer(function() Gate.submit() end)
end
