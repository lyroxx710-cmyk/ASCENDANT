-- ASCENDANT HUB -- universal
-- v1.0.0
--
-- Um hub que roda em qualquer jogo: nada aqui depende de offset, de struct ou
-- de build. Tudo passa pela API do Roblox, e cada funcao de executor e
-- procurada uma vez na tabela Host e checada por quem usa. Feature sem a
-- funcao que ela precisa fica desligada e diz qual faltou.
--
-- Decisoes de arquitetura:
--
-- O fly anda por Humanoid.MoveDirection em vez de ler teclas, porque
-- MoveDirection e escrito pelo control module do jogo e vale igual para o
-- analogico do celular e para WASD. O vertical sai da camera: com "seguir a
-- camera" ligado, empurrar pra frente olhando pra baixo desce, que e o unico
-- jeito de ter vertical no mobile sem inventar um segundo botao.
--
-- O ESP e Highlight + BillboardGui, instancias do engine, sem Drawing. Executor
-- de celular quase nunca tem a biblioteca Drawing, e o circulo do aimbot pelo
-- mesmo motivo e um Frame com UICorner, nao Drawing.new("Circle").
--
-- O aimbot mexe so na CFrame da camera. Nao emite input, nao chama
-- mousemoverel, nao toca em sensibilidade. Interpolacao e latencia de rede nao
-- sao modeladas: a mira vai na posicao que o cliente ja tem, que e a posicao
-- interpolada, nao a real do servidor.
--
-- O estado vive em uma tabela State unica, salva em JSON. Os loops sao
-- reaplicadores idempotentes: rodar de novo depois de respawn chega no mesmo
-- lugar, entao nao existe tratamento especial de morte.

local VERSION = "1.0.0"

local INVITE_CODE = "ojailbreaks"
local INVITE_URL  = "https://discord.gg/" .. INVITE_CODE

local SELF_URL = "https://raw.githubusercontent.com/lyroxx710-cmyk/ASCENDANT/main/src/ASCENDANT-HUB.lua"
local UI_URL   = "https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"

local SETTINGS_FILE = "ascendant_hub.json"

local GRAVITY_DEFAULT = 196.2
local FOV_DEFAULT     = 70

-- ---------------------------------------------------------------------------
-- services
-- ---------------------------------------------------------------------------

local cloneref = (rawget(getfenv(0), "cloneref")) or (rawget(getfenv(0), "clonereference")) or function(i) return i end

local Players          = cloneref(game:GetService("Players"))
local RunService       = cloneref(game:GetService("RunService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local Lighting         = cloneref(game:GetService("Lighting"))
local TeleportService  = cloneref(game:GetService("TeleportService"))
local HttpService      = cloneref(game:GetService("HttpService"))
local Workspace        = cloneref(game:GetService("Workspace"))
local CoreGui          = cloneref(game:GetService("CoreGui"))

local LocalPlayer = Players.LocalPlayer

local function camera() return Workspace.CurrentCamera end

local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

-- ---------------------------------------------------------------------------
-- capacidades do executor
-- ---------------------------------------------------------------------------

local env = getfenv(0)

local function host(name)
    local ok, fn = pcall(function() return env[name] end)
    if ok and type(fn) == "function" then return fn end
    return nil
end

local Host = {
    readfile          = host("readfile"),
    writefile         = host("writefile"),
    isfile            = host("isfile"),
    delfile           = host("delfile"),
    setclipboard      = host("setclipboard") or host("toclipboard"),
    request           = host("request") or host("http_request"),
    httpget           = host("httpget"),
    setfpscap         = host("setfpscap"),
    gethui            = host("gethui"),
    getgenv           = host("getgenv"),
    queue_on_teleport = host("queue_on_teleport") or host("queueonteleport"),
}

local function fetch(url)
    if Host.httpget then
        local ok, body = pcall(Host.httpget, game, url)
        if ok and type(body) == "string" and #body > 0 then return body end
    end
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then return body end
    local ok2, body2 = pcall(function() return game:HttpGetAsync(url) end)
    if ok2 and type(body2) == "string" and #body2 > 0 then return body2 end
    return nil
end

local function fileRead(path)
    if not (Host.isfile and Host.readfile) then return nil end
    local ok, exists = pcall(Host.isfile, path)
    if not ok or not exists then return nil end
    local read, body = pcall(Host.readfile, path)
    if read and type(body) == "string" then return body end
    return nil
end

local function fileWrite(path, body)
    if not Host.writefile then return false end
    return (pcall(Host.writefile, path, body))
end

-- ---------------------------------------------------------------------------
-- estado
-- ---------------------------------------------------------------------------

local State = {
    walkspeed        = 16,
    walkspeedOn      = false,
    jumppower        = 50,
    jumppowerOn      = false,
    infjump          = false,
    fly              = false,
    flySpeed         = 60,
    flyCamera        = true,
    noclip           = false,
    gravity          = GRAVITY_DEFAULT,
    gravityOn        = false,
    antiafk          = false,
    clicktp          = false,
    clicktpKey       = "LeftControl",

    esp              = false,
    espBox           = true,
    espName          = true,
    espDistance      = true,
    espHealth        = true,
    espTeamCheck     = true,
    espRange         = 2000,
    espFill          = 40,

    fullbright       = false,
    nofog            = false,
    fov              = FOV_DEFAULT,
    fovOn            = false,

    aim              = false,
    aimKey           = "C",
    aimHold          = not IS_MOBILE,
    aimRadius        = 120,
    aimSmooth        = 25,
    aimPart          = "Cabeca",
    aimTeamCheck     = true,
    aimVisible       = false,
    aimCircle        = true,

    hitbox           = false,
    hitboxSize       = 8,
    hitboxVisible    = 30,

    fpscap           = 60,
    fpscapOn         = false,
}

local Saved = {
    lighting = nil,
    fov      = nil,
    gravity  = nil,
    hitbox   = {},
}

local Conn = {}
local notify

local function trackConnection(name, connection)
    if Conn[name] then pcall(function() Conn[name]:Disconnect() end) end
    Conn[name] = connection
end

local function dropConnection(name)
    if Conn[name] then
        pcall(function() Conn[name]:Disconnect() end)
        Conn[name] = nil
    end
end

-- Exclude trocou de nome: builds antigas do engine so tem Blacklist. Uma
-- resolucao, no load, em vez de um pcall por raycast.
local RAYCAST_EXCLUDE = (function()
    local ok, items = pcall(function() return Enum.RaycastFilterType:GetEnumItems() end)
    if ok and type(items) == "table" then
        for _, item in ipairs(items) do
            if item.Name == "Exclude" or item.Name == "Blacklist" then return item end
        end
    end
    return nil
end)()

local function excludeParams(list)
    local params = RaycastParams.new()
    if RAYCAST_EXCLUDE then params.FilterType = RAYCAST_EXCLUDE end
    params.FilterDescendantsInstances = list
    return params
end

local function clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end

local function keyCode(name)
    local ok, code = pcall(function() return Enum.KeyCode[name] end)
    if ok and code then return code end
    return nil
end

-- ---------------------------------------------------------------------------
-- config
-- ---------------------------------------------------------------------------

local function saveSettings()
    local ok, body = pcall(function() return HttpService:JSONEncode(State) end)
    if not ok then return false end
    return fileWrite(SETTINGS_FILE, body)
end

local function loadSettings()
    local body = fileRead(SETTINGS_FILE)
    if not body then return false end
    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" then return false end
    for key, value in pairs(data) do
        if State[key] ~= nil and type(State[key]) == type(value) then
            State[key] = value
        end
    end
    return true
end

-- ---------------------------------------------------------------------------
-- personagem
-- ---------------------------------------------------------------------------

local function character()
    local char = LocalPlayer.Character
    if char and char.Parent then return char end
    return nil
end

local function humanoid()
    local char = character()
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then return hum end
    return nil
end

local function rootPart()
    local char = character()
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end

local function alive()
    return humanoid() ~= nil and rootPart() ~= nil
end

local function playerRoot(player)
    local char = player.Character
    if not char or not char.Parent then return nil end
    return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end

local function playerHumanoid(player)
    local char = player.Character
    if not char or not char.Parent then return nil end
    return char:FindFirstChildOfClass("Humanoid")
end

local function livePlayer(player)
    if player == LocalPlayer then return false end
    local hum = playerHumanoid(player)
    return hum ~= nil and hum.Health > 0
end

local function sameTeam(player)
    if not LocalPlayer.Team then return false end
    return player.Team == LocalPlayer.Team
end

local function aimTarget(player)
    local char = player.Character
    if not char then return nil end
    if State.aimPart == "Cabeca" then
        return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    elseif State.aimPart == "Tronco" then
        return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
            or char:FindFirstChild("HumanoidRootPart")
    end
    return char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
end

local function uiParent()
    if Host.gethui then
        local ok, holder = pcall(Host.gethui)
        if ok and holder then return holder end
    end
    local ok, holder = pcall(function()
        local _ = CoreGui.Name
        return CoreGui
    end)
    if ok and holder then return holder end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ---------------------------------------------------------------------------
-- movimento
-- ---------------------------------------------------------------------------

local function applyWalkspeed()
    local hum = humanoid()
    if not hum then return end
    if State.walkspeedOn then
        if hum.WalkSpeed ~= State.walkspeed then hum.WalkSpeed = State.walkspeed end
    end
end

local function applyJumppower()
    local hum = humanoid()
    if not hum then return end
    if not State.jumppowerOn then return end
    if hum.UseJumpPower then
        if hum.JumpPower ~= State.jumppower then hum.JumpPower = State.jumppower end
    else
        local height = State.jumppower * 0.15
        if hum.JumpHeight ~= height then hum.JumpHeight = height end
    end
end

local function restoreMovement()
    local hum = humanoid()
    if not hum then return end
    pcall(function()
        hum.WalkSpeed = 16
        if hum.UseJumpPower then hum.JumpPower = 50 else hum.JumpHeight = 7.2 end
    end)
end

local function movementLoop()
    if State.walkspeedOn or State.jumppowerOn then
        trackConnection("movement", RunService.Heartbeat:Connect(function()
            applyWalkspeed()
            applyJumppower()
        end))
    else
        dropConnection("movement")
        restoreMovement()
    end
end

local function infiniteJump(on)
    if on then
        trackConnection("infjump", UserInputService.JumpRequest:Connect(function()
            local hum = humanoid()
            if hum then
                pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
            end
        end))
    else
        dropConnection("infjump")
    end
end

local flyVelocity

local function flyStop()
    dropConnection("fly")
    if flyVelocity then
        pcall(function() flyVelocity:Destroy() end)
        flyVelocity = nil
    end
    local hum = humanoid()
    if hum then pcall(function() hum.PlatformStand = false end) end
end

local function flyEnsureVelocity()
    local root = rootPart()
    if not root then return nil end
    if flyVelocity and flyVelocity.Parent == root then return flyVelocity end
    if flyVelocity then pcall(function() flyVelocity:Destroy() end) end
    local bv = Instance.new("BodyVelocity")
    bv.Name = "ASCENDANT_Fly"
    bv.MaxForce = Vector3.new(1, 1, 1) * 9e9
    bv.P = 5000
    bv.Velocity = Vector3.zero
    bv.Parent = root
    flyVelocity = bv
    return bv
end

local function flyStart()
    trackConnection("fly", RunService.RenderStepped:Connect(function()
        if not State.fly then return end
        local hum = humanoid()
        local root = rootPart()
        local cam = camera()
        if not (hum and root and cam) then return end

        local bv = flyEnsureVelocity()
        if not bv then return end

        local move = hum.MoveDirection
        local look = cam.CFrame.LookVector
        local right = cam.CFrame.RightVector

        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit else flatLook = Vector3.new(0, 0, -1) end
        local flatRight = Vector3.new(right.X, 0, right.Z)
        if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit else flatRight = Vector3.new(1, 0, 0) end

        local forwardAmount = move:Dot(flatLook)
        local rightAmount = move:Dot(flatRight)

        local direction
        if State.flyCamera then
            direction = (look * forwardAmount) + (right * rightAmount)
        else
            direction = (flatLook * forwardAmount) + (flatRight * rightAmount)
        end

        local vertical = 0
        if hum.Jump then vertical = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vertical = 1 end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then vertical = -1 end
        direction = direction + Vector3.new(0, vertical, 0)

        if direction.Magnitude > 0.001 then
            bv.Velocity = direction.Unit * State.flySpeed
        else
            bv.Velocity = Vector3.zero
        end
    end))
end

local function noclipLoop(on)
    if on then
        trackConnection("noclip", RunService.Stepped:Connect(function()
            local char = character()
            if not char then return end
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end))
    else
        dropConnection("noclip")
        local char = character()
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    pcall(function() part.CanCollide = true end)
                end
            end
        end
    end
end

local function applyGravity()
    if State.gravityOn then
        if Saved.gravity == nil then Saved.gravity = Workspace.Gravity end
        Workspace.Gravity = State.gravity
    else
        Workspace.Gravity = Saved.gravity or GRAVITY_DEFAULT
        Saved.gravity = nil
    end
end

local function antiAfk(on)
    if on then
        local ok, virtual = pcall(function() return cloneref(game:GetService("VirtualUser")) end)
        if not ok or not virtual then
            notify("Anti-AFK", "VirtualUser nao esta acessivel neste executor", "alert-triangle")
            return false
        end
        trackConnection("antiafk", LocalPlayer.Idled:Connect(function()
            pcall(function()
                virtual:CaptureController()
                virtual:ClickButton2(Vector2.new())
            end)
        end))
        return true
    end
    dropConnection("antiafk")
    return true
end

local function teleportTo(position)
    local root = rootPart()
    if not root then return false end
    local ok = pcall(function()
        root.CFrame = CFrame.new(position + Vector3.new(0, 3.5, 0))
    end)
    return ok
end

local function clickTeleport(on)
    if on then
        trackConnection("clicktp", UserInputService.InputBegan:Connect(function(input, processed)
            if processed or not State.clicktp then return end
            local isClick = input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
            if not isClick then return end

            if not IS_MOBILE then
                local code = keyCode(State.clicktpKey)
                if code and not UserInputService:IsKeyDown(code) then return end
            end

            local cam = camera()
            if not cam then return end
            local ray = cam:ViewportPointToRay(input.Position.X, input.Position.Y)
            local result = Workspace:Raycast(ray.Origin, ray.Direction * 5000,
                excludeParams({ character() }))
            if result then
                teleportTo(result.Position)
            end
        end))
    else
        dropConnection("clicktp")
    end
end

-- ---------------------------------------------------------------------------
-- mundo
-- ---------------------------------------------------------------------------

local function saveLighting()
    if Saved.lighting then return end
    local atmosphere = Lighting:FindFirstChildOfClass("Atmosphere")
    Saved.lighting = {
        Ambient              = Lighting.Ambient,
        OutdoorAmbient       = Lighting.OutdoorAmbient,
        Brightness           = Lighting.Brightness,
        ClockTime            = Lighting.ClockTime,
        GlobalShadows        = Lighting.GlobalShadows,
        FogEnd               = Lighting.FogEnd,
        FogStart             = Lighting.FogStart,
        ExposureCompensation = Lighting.ExposureCompensation,
        atmosphere           = atmosphere,
        density              = atmosphere and atmosphere.Density or nil,
        haze                 = atmosphere and atmosphere.Haze or nil,
    }
end

local function applyFullbright()
    if State.fullbright then
        saveLighting()
        trackConnection("fullbright", RunService.Heartbeat:Connect(function()
            Lighting.Ambient = Color3.fromRGB(178, 178, 178)
            Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
            Lighting.Brightness = 2
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
        end))
    else
        dropConnection("fullbright")
        local saved = Saved.lighting
        if saved then
            pcall(function()
                Lighting.Ambient = saved.Ambient
                Lighting.OutdoorAmbient = saved.OutdoorAmbient
                Lighting.Brightness = saved.Brightness
                Lighting.ClockTime = saved.ClockTime
                Lighting.GlobalShadows = saved.GlobalShadows
            end)
        end
    end
end

local function applyFog()
    if State.nofog then
        saveLighting()
        local saved = Saved.lighting
        pcall(function()
            Lighting.FogEnd = 1e6
            Lighting.FogStart = 1e6
            if saved and saved.atmosphere and saved.atmosphere.Parent then
                saved.atmosphere.Density = 0
                saved.atmosphere.Haze = 0
            end
        end)
    else
        local saved = Saved.lighting
        if saved then
            pcall(function()
                Lighting.FogEnd = saved.FogEnd
                Lighting.FogStart = saved.FogStart
                if saved.atmosphere and saved.atmosphere.Parent then
                    if saved.density then saved.atmosphere.Density = saved.density end
                    if saved.haze then saved.atmosphere.Haze = saved.haze end
                end
            end)
        end
    end
end

local function applyFov()
    local cam = camera()
    if not cam then return end
    if State.fovOn then
        if Saved.fov == nil then Saved.fov = cam.FieldOfView end
        trackConnection("fov", RunService.RenderStepped:Connect(function()
            local c = camera()
            if c and c.FieldOfView ~= State.fov then c.FieldOfView = State.fov end
        end))
    else
        dropConnection("fov")
        pcall(function() cam.FieldOfView = Saved.fov or FOV_DEFAULT end)
        Saved.fov = nil
    end
end

-- ---------------------------------------------------------------------------
-- ESP
-- ---------------------------------------------------------------------------

local espFolder
local espEntries = {}

local function espClear(player)
    local entry = espEntries[player]
    if not entry then return end
    pcall(function() if entry.highlight then entry.highlight:Destroy() end end)
    pcall(function() if entry.billboard then entry.billboard:Destroy() end end)
    espEntries[player] = nil
end

local function espClearAll()
    for player in pairs(espEntries) do espClear(player) end
    if espFolder then
        pcall(function() espFolder:Destroy() end)
        espFolder = nil
    end
end

local function espEnsureFolder()
    if espFolder and espFolder.Parent then return espFolder end
    local folder = Instance.new("Folder")
    folder.Name = "ASCENDANT_ESP"
    folder.Parent = uiParent()
    espFolder = folder
    return folder
end

local function espBuild(player)
    local folder = espEnsureFolder()
    local entry = { }

    local highlight = Instance.new("Highlight")
    highlight.Name = "box_" .. player.Name
    highlight.FillColor = Color3.fromRGB(255, 79, 216)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.FillTransparency = 1 - (State.espFill / 100)
    highlight.OutlineTransparency = 0
    highlight.Enabled = false
    highlight.Parent = folder
    entry.highlight = highlight

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "tag_" .. player.Name
    billboard.Size = UDim2.fromOffset(220, 46)
    billboard.StudsOffsetWorldSpace = Vector3.new(0, 2.6, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = math.huge
    billboard.Enabled = false
    billboard.Parent = folder

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 13
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0.4
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.RichText = false
    label.Text = player.Name
    label.Parent = billboard
    entry.label = label
    entry.billboard = billboard

    espEntries[player] = entry
    return entry
end

local function espUpdate()
    local cam = camera()
    if not cam then return end
    local origin = cam.CFrame.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local entry = espEntries[player] or espBuild(player)
            local char = player.Character
            local hum = playerHumanoid(player)
            local root = playerRoot(player)
            local head = char and (char:FindFirstChild("Head") or root)

            local show = char ~= nil and hum ~= nil and hum.Health > 0 and root ~= nil
            if show and State.espTeamCheck and sameTeam(player) then show = false end

            local distance = 0
            if show and root then
                distance = (origin - root.Position).Magnitude
                if distance > State.espRange then show = false end
            end

            if show then
                entry.highlight.Adornee = char
                entry.highlight.FillTransparency = 1 - (State.espFill / 100)
                entry.highlight.Enabled = State.espBox

                entry.billboard.Adornee = head
                entry.billboard.Enabled = State.espName or State.espDistance or State.espHealth

                local lines = {}
                if State.espName then lines[#lines + 1] = player.Name end
                local detail = {}
                if State.espHealth then
                    detail[#detail + 1] = string.format("%d hp", math.floor(hum.Health + 0.5))
                end
                if State.espDistance then
                    detail[#detail + 1] = string.format("%dm", math.floor(distance + 0.5))
                end
                if #detail > 0 then lines[#lines + 1] = table.concat(detail, "  |  ") end
                entry.label.Text = table.concat(lines, "\n")
            else
                entry.highlight.Enabled = false
                entry.billboard.Enabled = false
            end
        end
    end
end

local function espSet(on)
    if on then
        espEnsureFolder()
        trackConnection("esp", RunService.Heartbeat:Connect(espUpdate))
    else
        dropConnection("esp")
        espClearAll()
    end
end

-- ---------------------------------------------------------------------------
-- aimbot
-- ---------------------------------------------------------------------------

local circleGui, circleFrame

local function circleDestroy()
    if circleGui then
        pcall(function() circleGui:Destroy() end)
        circleGui = nil
        circleFrame = nil
    end
end

local function circleEnsure()
    if circleGui and circleGui.Parent then return circleFrame end
    local gui = Instance.new("ScreenGui")
    gui.Name = "ASCENDANT_FOV"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 10
    gui.Parent = uiParent()

    local frame = Instance.new("Frame")
    frame.AnchorPoint = Vector2.new(0.5, 0.5)
    frame.Position = UDim2.fromScale(0.5, 0.5)
    frame.Size = UDim2.fromOffset(State.aimRadius * 2, State.aimRadius * 2)
    frame.BackgroundTransparency = 1
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = frame

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 1.5
    stroke.Color = Color3.fromRGB(255, 79, 216)
    stroke.Transparency = 0.25
    stroke.Parent = frame

    circleGui = gui
    circleFrame = frame
    return frame
end

local function circleRefresh()
    if not State.aimCircle then
        circleDestroy()
        return
    end
    local frame = circleEnsure()
    if frame then
        frame.Size = UDim2.fromOffset(State.aimRadius * 2, State.aimRadius * 2)
    end
end

local function visibleFrom(origin, part, char)
    local direction = part.Position - origin
    if direction.Magnitude < 0.01 then return true end
    local result = Workspace:Raycast(origin, direction, excludeParams({ character(), char }))
    return result == nil
end

local function pickTarget()
    local cam = camera()
    if not cam then return nil end
    local center = cam.ViewportSize / 2
    local origin = cam.CFrame.Position

    local best, bestDistance = nil, State.aimRadius

    for _, player in ipairs(Players:GetPlayers()) do
        if livePlayer(player) then
            local skip = State.aimTeamCheck and sameTeam(player)
            if not skip then
                local part = aimTarget(player)
                if part then
                    local point, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen and point.Z > 0 then
                        local offset = (Vector2.new(point.X, point.Y) - center).Magnitude
                        if offset < bestDistance then
                            if (not State.aimVisible) or visibleFrom(origin, part, player.Character) then
                                best = part
                                bestDistance = offset
                            end
                        end
                    end
                end
            end
        end
    end

    return best
end

local function aimActive()
    if not State.aim then return false end
    if UserInputService:GetFocusedTextBox() then return false end
    if not State.aimHold then return true end
    local code = keyCode(State.aimKey)
    if not code then return true end
    return UserInputService:IsKeyDown(code)
end

local function aimStep()
    circleRefresh()
    if not aimActive() then return end
    local cam = camera()
    if not cam then return end

    local part = pickTarget()
    if not part or not part.Parent then return end

    local alpha = clamp(State.aimSmooth / 100, 0.01, 1)
    local goal = CFrame.new(cam.CFrame.Position, part.Position)
    cam.CFrame = cam.CFrame:Lerp(goal, alpha)
end

local function aimSet(on)
    if on then
        circleRefresh()
        trackConnection("aim", RunService.RenderStepped:Connect(aimStep))
    else
        dropConnection("aim")
        circleDestroy()
    end
end

-- ---------------------------------------------------------------------------
-- hitbox
-- ---------------------------------------------------------------------------

local function hitboxRemember(part)
    if Saved.hitbox[part] then return end
    Saved.hitbox[part] = {
        Size         = part.Size,
        Transparency = part.Transparency,
        CanCollide   = part.CanCollide,
        Massless     = part.Massless,
    }
end

local function hitboxRestore()
    for part, original in pairs(Saved.hitbox) do
        if part and part.Parent then
            pcall(function()
                part.Size = original.Size
                part.Transparency = original.Transparency
                part.CanCollide = original.CanCollide
                part.Massless = original.Massless
            end)
        end
    end
    Saved.hitbox = {}
end

local function hitboxStep()
    local size = State.hitboxSize
    local transparency = 1 - (State.hitboxVisible / 100)
    for _, player in ipairs(Players:GetPlayers()) do
        if livePlayer(player) then
            local skip = State.aimTeamCheck and sameTeam(player)
            if not skip then
                local root = playerRoot(player)
                if root then
                    hitboxRemember(root)
                    pcall(function()
                        root.Size = Vector3.new(size, size, size)
                        root.Transparency = transparency
                        root.CanCollide = false
                        root.Massless = true
                    end)
                end
            end
        end
    end
end

local function hitboxSet(on)
    if on then
        trackConnection("hitbox", RunService.Heartbeat:Connect(hitboxStep))
    else
        dropConnection("hitbox")
        hitboxRestore()
    end
end

-- ---------------------------------------------------------------------------
-- jogadores
-- ---------------------------------------------------------------------------

local spectating = nil

local function spectateStop()
    spectating = nil
    local cam = camera()
    local hum = humanoid()
    if cam and hum then
        pcall(function() cam.CameraSubject = hum end)
    end
end

local function spectateStart(player)
    local hum = playerHumanoid(player)
    local cam = camera()
    if not (hum and cam) then return false end
    local ok = pcall(function() cam.CameraSubject = hum end)
    if ok then spectating = player end
    return ok
end

local function teleportToPlayer(player)
    local target = playerRoot(player)
    if not target then return false end
    return teleportTo(target.Position + Vector3.new(0, 0, 3))
end

-- ---------------------------------------------------------------------------
-- servidor
-- ---------------------------------------------------------------------------

local function requeueSelf()
    if not Host.queue_on_teleport then return end
    pcall(Host.queue_on_teleport,
        string.format('loadstring(game:HttpGet(%q))()', SELF_URL))
end

local function rejoin()
    requeueSelf()
    local ok = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
    if ok then return true end
    return (pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end))
end

local function serverHop()
    local url = string.format(
        "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Desc&limit=100&excludeFullGames=true",
        game.PlaceId)

    local body = fetch(url)
    if not body then
        return false, "a lista de servidores nao respondeu"
    end

    local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not ok or type(data) ~= "table" or type(data.data) ~= "table" then
        return false, "a lista de servidores veio em formato desconhecido"
    end

    local options = {}
    for _, server in ipairs(data.data) do
        if type(server) == "table" and type(server.id) == "string" and server.id ~= game.JobId then
            local playing = tonumber(server.playing) or 0
            local max = tonumber(server.maxPlayers) or 0
            if max == 0 or playing < max then
                options[#options + 1] = server.id
            end
        end
    end

    if #options == 0 then
        return false, "nenhum servidor diferente com vaga"
    end

    local pick = options[math.random(1, #options)]
    requeueSelf()
    local jumped = pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, pick, LocalPlayer)
    end)
    if not jumped then return false, "o teleporte foi recusado" end
    return true, pick
end

local function applyFpsCap()
    if not Host.setfpscap then
        return false, "o executor nao tem setfpscap"
    end
    local value = State.fpscapOn and State.fpscap or 0
    local ok = pcall(Host.setfpscap, value)
    if not ok then return false, "setfpscap recusou o valor" end
    return true, value
end

-- ---------------------------------------------------------------------------
-- discord
-- ---------------------------------------------------------------------------

local function copyInvite()
    if not Host.setclipboard then return false end
    return (pcall(Host.setclipboard, INVITE_URL))
end

local function discordJoin()
    if not Host.request then
        return false, "o executor nao tem request, copia o convite"
    end
    local payload = HttpService:JSONEncode({
        cmd = "INVITE_BROWSER",
        args = { code = INVITE_CODE },
        nonce = HttpService:GenerateGUID(false),
    })
    for port = 6463, 6472 do
        local ok, response = pcall(Host.request, {
            Url = string.format("http://127.0.0.1:%d/rpc?v=1", port),
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json",
                ["Origin"] = "https://discord.com",
            },
            Body = payload,
        })
        if ok and type(response) == "table" then
            local code = tonumber(response.StatusCode) or 0
            if code >= 200 and code < 300 then
                return true, port
            end
        end
    end
    return false, "o Discord nao respondeu em 6463-6472"
end

-- ---------------------------------------------------------------------------
-- limpeza
-- ---------------------------------------------------------------------------

local function shutdown()
    for name in pairs(Conn) do dropConnection(name) end

    State.fly = false
    flyStop()

    State.noclip = false
    noclipLoop(false)

    State.esp = false
    espClearAll()

    State.aim = false
    circleDestroy()

    State.hitbox = false
    hitboxRestore()

    State.fullbright = false
    applyFullbright()

    State.nofog = false
    applyFog()

    State.fovOn = false
    applyFov()

    State.gravityOn = false
    applyGravity()

    restoreMovement()
    spectateStop()

    if Host.getgenv then
        local ok, genv = pcall(Host.getgenv)
        if ok and type(genv) == "table" then genv.ASCENDANT_HUB = nil end
    end
end

if Host.getgenv then
    local ok, genv = pcall(Host.getgenv)
    if ok and type(genv) == "table" then
        local previous = genv.ASCENDANT_HUB
        if type(previous) == "table" and type(previous.shutdown) == "function" then
            pcall(previous.shutdown)
        end
        genv.ASCENDANT_HUB = { version = VERSION, shutdown = shutdown }
    end
end

-- ---------------------------------------------------------------------------
-- a janela
-- ---------------------------------------------------------------------------

loadSettings()

local WindUI
do
    local body = fetch(UI_URL)
    if type(body) ~= "string" or #body < 50000 then
        warn("[ASCENDANT] WindUI nao baixou de " .. UI_URL)
        return
    end
    local fn, compileError = loadstring(body)
    if type(fn) ~= "function" then
        warn("[ASCENDANT] WindUI nao compilou: " .. tostring(compileError))
        return
    end
    local ok, result = pcall(fn)
    if not ok or type(result) ~= "table" or type(result.CreateWindow) ~= "function" then
        warn("[ASCENDANT] WindUI nao carregou: " .. tostring(result))
        return
    end
    WindUI = result
end

function notify(title, content, icon, duration)
    pcall(function()
        WindUI:Notify({
            Title = tostring(title),
            Content = tostring(content),
            Icon = icon or "info",
            Duration = duration or 4,
        })
    end)
end

local Window = WindUI:CreateWindow({
    Title = "ASCENDANT  |  discord.gg/" .. INVITE_CODE,
    Author = "hub universal  |  v" .. VERSION,
    Folder = "Ascendant",
    Icon = "zap",
    Size = IS_MOBILE and UDim2.fromOffset(560, 380) or UDim2.fromOffset(820, 560),
    Theme = "Dark",
    NewElements = true,
    HideSearchBar = false,
    Topbar = { Height = 44, ButtonsType = "Mac" },
    OpenButton = {
        Title = "ASCENDANT",
        Enabled = true,
        Draggable = true,
        CornerRadius = UDim.new(1, 0),
        StrokeThickness = 2,
    },
})

pcall(function()
    Window:Tag({ Title = "v" .. VERSION, Icon = "tag", Color = Color3.fromHex("#ff4fd8") })
end)

pcall(function()
    Window:Tag({ Title = "discord.gg/" .. INVITE_CODE, Icon = "message-circle", Color = Color3.fromHex("#5865f2") })
end)

local GroupPlayer = Window:Section({ Title = "Jogador", Opened = true })
local GroupVisual = Window:Section({ Title = "Visual", Opened = true })
local GroupCombat = Window:Section({ Title = "Combate", Opened = true })
local GroupServer = Window:Section({ Title = "Servidor", Opened = true })
local GroupHub    = Window:Section({ Title = "Hub", Opened = true })

local UIRef = {}

-- Movimento ------------------------------------------------------------------

local MoveTab = GroupPlayer:Tab({
    Title = "Movimento",
    Desc = "Velocidade, pulo, fly, noclip",
    Icon = "footprints",
})

MoveTab:Section({ Title = "Velocidade e pulo" })

UIRef.walkspeedOn = MoveTab:Toggle({
    Title = "Velocidade",
    Desc = "Reaplica a cada frame, entao reset do jogo nao ganha",
    Value = State.walkspeedOn,
    Callback = function(v)
        State.walkspeedOn = v
        movementLoop()
    end,
})

UIRef.walkspeed = MoveTab:Slider({
    Title = "Valor da velocidade",
    Desc = "16 e o padrao do Roblox",
    Step = 1,
    Value = { Min = 16, Max = 500, Default = State.walkspeed },
    Callback = function(v)
        State.walkspeed = v
        applyWalkspeed()
    end,
})

UIRef.jumppowerOn = MoveTab:Toggle({
    Title = "Forca do pulo",
    Desc = "Cobre UseJumpPower e JumpHeight",
    Value = State.jumppowerOn,
    Callback = function(v)
        State.jumppowerOn = v
        movementLoop()
    end,
})

UIRef.jumppower = MoveTab:Slider({
    Title = "Valor do pulo",
    Desc = "50 e o padrao do Roblox",
    Step = 1,
    Value = { Min = 50, Max = 500, Default = State.jumppower },
    Callback = function(v)
        State.jumppower = v
        applyJumppower()
    end,
})

UIRef.infjump = MoveTab:Toggle({
    Title = "Pulo infinito",
    Desc = "Cada JumpRequest volta o humanoid pro estado Jumping",
    Value = State.infjump,
    Callback = function(v)
        State.infjump = v
        infiniteJump(v)
    end,
})

MoveTab:Section({ Title = "Fly" })

UIRef.fly = MoveTab:Toggle({
    Title = "Fly",
    Desc = "Anda pelo analogico no celular e por WASD no PC",
    Value = State.fly,
    Callback = function(v)
        State.fly = v
        if v then flyStart() else flyStop() end
    end,
})

UIRef.flySpeed = MoveTab:Slider({
    Title = "Velocidade do fly",
    Desc = "Studs por segundo",
    Step = 1,
    Value = { Min = 10, Max = 400, Default = State.flySpeed },
    Callback = function(v) State.flySpeed = v end,
})

UIRef.flyCamera = MoveTab:Toggle({
    Title = "Seguir a camera",
    Desc = "Ligado: olhar pra baixo e empurrar pra frente desce. Unico vertical do celular",
    Value = State.flyCamera,
    Callback = function(v) State.flyCamera = v end,
})

MoveTab:Section({ Title = "Fisica" })

UIRef.noclip = MoveTab:Toggle({
    Title = "Noclip",
    Desc = "Desliga a colisao do personagem a cada Stepped",
    Value = State.noclip,
    Callback = function(v)
        State.noclip = v
        noclipLoop(v)
    end,
})

UIRef.gravityOn = MoveTab:Toggle({
    Title = "Gravidade propria",
    Desc = "Vale para o Workspace inteiro, no cliente",
    Value = State.gravityOn,
    Callback = function(v)
        State.gravityOn = v
        applyGravity()
    end,
})

UIRef.gravity = MoveTab:Slider({
    Title = "Valor da gravidade",
    Desc = "196.2 e o padrao do Roblox",
    Step = 1,
    Value = { Min = 0, Max = 400, Default = math.floor(State.gravity + 0.5) },
    Callback = function(v)
        State.gravity = v
        if State.gravityOn then Workspace.Gravity = v end
    end,
})

MoveTab:Section({ Title = "Utilidades" })

UIRef.clicktp = MoveTab:Toggle({
    Title = "Click TP",
    Desc = IS_MOBILE and "Toque na tela teleporta" or "Clique com a tecla abaixo apertada",
    Value = State.clicktp,
    Callback = function(v)
        State.clicktp = v
        clickTeleport(v)
    end,
})

MoveTab:Keybind({
    Title = "Tecla do Click TP",
    Value = State.clicktpKey,
    Callback = function(key)
        State.clicktpKey = tostring(key)
        notify("Click TP", "Tecla agora e " .. tostring(key), "mouse-pointer-click")
    end,
})

UIRef.antiafk = MoveTab:Toggle({
    Title = "Anti-AFK",
    Desc = "Responde o Idled pelo VirtualUser",
    Value = State.antiafk,
    Callback = function(v)
        State.antiafk = v
        antiAfk(v)
    end,
})

-- ESP ------------------------------------------------------------------------

local EspTab = GroupVisual:Tab({
    Title = "ESP",
    Desc = "Highlight e placa por jogador",
    Icon = "eye",
})

UIRef.esp = EspTab:Toggle({
    Title = "ESP",
    Desc = "Highlight no corpo, BillboardGui na cabeca",
    Value = State.esp,
    Callback = function(v)
        State.esp = v
        espSet(v)
    end,
})

UIRef.espBox = EspTab:Toggle({
    Title = "Contorno",
    Value = State.espBox,
    Callback = function(v) State.espBox = v end,
})

UIRef.espName = EspTab:Toggle({
    Title = "Nome",
    Value = State.espName,
    Callback = function(v) State.espName = v end,
})

UIRef.espHealth = EspTab:Toggle({
    Title = "Vida",
    Value = State.espHealth,
    Callback = function(v) State.espHealth = v end,
})

UIRef.espDistance = EspTab:Toggle({
    Title = "Distancia",
    Value = State.espDistance,
    Callback = function(v) State.espDistance = v end,
})

UIRef.espTeamCheck = EspTab:Toggle({
    Title = "Ignorar o proprio time",
    Desc = "Sem times no jogo, nao muda nada",
    Value = State.espTeamCheck,
    Callback = function(v) State.espTeamCheck = v end,
})

UIRef.espRange = EspTab:Slider({
    Title = "Alcance",
    Desc = "Studs. Acima disso o jogador nao aparece",
    Step = 50,
    Value = { Min = 100, Max = 5000, Default = State.espRange },
    Callback = function(v) State.espRange = v end,
})

UIRef.espFill = EspTab:Slider({
    Title = "Preenchimento",
    Desc = "Opacidade do Highlight, em porcento",
    Step = 5,
    Value = { Min = 0, Max = 100, Default = State.espFill },
    Callback = function(v) State.espFill = v end,
})

-- Mundo ----------------------------------------------------------------------

local WorldTab = GroupVisual:Tab({
    Title = "Mundo",
    Desc = "Luz, nevoa, FOV",
    Icon = "sun",
})

UIRef.fullbright = WorldTab:Toggle({
    Title = "Fullbright",
    Desc = "Guarda a iluminacao original e devolve ao desligar",
    Value = State.fullbright,
    Callback = function(v)
        State.fullbright = v
        applyFullbright()
    end,
})

UIRef.nofog = WorldTab:Toggle({
    Title = "Sem nevoa",
    Desc = "FogEnd no teto e Atmosphere zerada, se houver",
    Value = State.nofog,
    Callback = function(v)
        State.nofog = v
        applyFog()
    end,
})

UIRef.fovOn = WorldTab:Toggle({
    Title = "FOV propria",
    Desc = "Reaplica a cada frame, porque muito jogo reescreve a FOV",
    Value = State.fovOn,
    Callback = function(v)
        State.fovOn = v
        applyFov()
    end,
})

UIRef.fov = WorldTab:Slider({
    Title = "Valor da FOV",
    Desc = "70 e o padrao do Roblox",
    Step = 1,
    Value = { Min = 30, Max = 120, Default = State.fov },
    Callback = function(v)
        State.fov = v
        if State.fovOn then
            local cam = camera()
            if cam then cam.FieldOfView = v end
        end
    end,
})

-- Aimbot ---------------------------------------------------------------------

local AimTab = GroupCombat:Tab({
    Title = "Aimbot",
    Desc = "Camera, circulo e hitbox",
    Icon = "crosshair",
})

AimTab:Paragraph({
    Title = "O que esse aimbot e",
    Desc = "Mexe so na CFrame da camera. Nao emite input e nao modela interpolacao nem latencia: "
        .. "a mira vai na posicao que o cliente tem, nao na do servidor. Suavizacao sem calibragem.",
})

UIRef.aim = AimTab:Toggle({
    Title = "Aimbot",
    Value = State.aim,
    Callback = function(v)
        State.aim = v
        aimSet(v)
    end,
})

UIRef.aimHold = AimTab:Toggle({
    Title = "So com a tecla apertada",
    Desc = IS_MOBILE and "No celular sem teclado, deixe desligado" or "Desligado: mira sempre que estiver ligado",
    Value = State.aimHold,
    Callback = function(v) State.aimHold = v end,
})

AimTab:Keybind({
    Title = "Tecla do aimbot",
    Value = State.aimKey,
    Callback = function(key)
        State.aimKey = tostring(key)
        notify("Aimbot", "Tecla agora e " .. tostring(key), "crosshair")
    end,
})

UIRef.aimRadius = AimTab:Slider({
    Title = "Raio",
    Desc = "Pixels do centro da tela",
    Step = 5,
    Value = { Min = 20, Max = 600, Default = State.aimRadius },
    Callback = function(v)
        State.aimRadius = v
        circleRefresh()
    end,
})

UIRef.aimSmooth = AimTab:Slider({
    Title = "Suavizacao",
    Desc = "Alpha do Lerp em porcento. 100 e instantaneo",
    Step = 1,
    Value = { Min = 1, Max = 100, Default = State.aimSmooth },
    Callback = function(v) State.aimSmooth = v end,
})

UIRef.aimPart = AimTab:Dropdown({
    Title = "Parte",
    Values = { "Cabeca", "Tronco", "Root" },
    Value = State.aimPart,
    Callback = function(choice) State.aimPart = choice end,
})

UIRef.aimTeamCheck = AimTab:Toggle({
    Title = "Ignorar o proprio time",
    Value = State.aimTeamCheck,
    Callback = function(v) State.aimTeamCheck = v end,
})

UIRef.aimVisible = AimTab:Toggle({
    Title = "So quem esta visivel",
    Desc = "Raycast da camera ate a parte. Custa por alvo por frame",
    Value = State.aimVisible,
    Callback = function(v) State.aimVisible = v end,
})

UIRef.aimCircle = AimTab:Toggle({
    Title = "Mostrar o circulo",
    Value = State.aimCircle,
    Callback = function(v)
        State.aimCircle = v
        circleRefresh()
    end,
})

AimTab:Section({ Title = "Hitbox" })

UIRef.hitbox = AimTab:Toggle({
    Title = "Expandir hitbox",
    Desc = "Cresce o HumanoidRootPart dos outros, no cliente. Guarda o tamanho original",
    Value = State.hitbox,
    Callback = function(v)
        State.hitbox = v
        hitboxSet(v)
    end,
})

UIRef.hitboxSize = AimTab:Slider({
    Title = "Tamanho",
    Desc = "Studs por lado. O root normal tem 2",
    Step = 1,
    Value = { Min = 2, Max = 40, Default = State.hitboxSize },
    Callback = function(v) State.hitboxSize = v end,
})

UIRef.hitboxVisible = AimTab:Slider({
    Title = "Visibilidade",
    Desc = "Porcento. 0 deixa o bloco invisivel",
    Step = 5,
    Value = { Min = 0, Max = 100, Default = State.hitboxVisible },
    Callback = function(v) State.hitboxVisible = v end,
})

-- Jogadores ------------------------------------------------------------------

local PlayerTab = GroupServer:Tab({
    Title = "Jogadores",
    Desc = "Teleporte e camera",
    Icon = "users",
})

local selectedPlayer = nil
local playerDropdown

local function playerNames()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then names[#names + 1] = player.Name end
    end
    table.sort(names)
    return names
end

local function playerByName(name)
    for _, player in ipairs(Players:GetPlayers()) do
        if player.Name == name then return player end
    end
    return nil
end

playerDropdown = PlayerTab:Dropdown({
    Title = "Jogador",
    Values = playerNames(),
    Value = nil,
    Callback = function(choice) selectedPlayer = choice end,
})

PlayerTab:Button({
    Title = "Atualizar a lista",
    Icon = "refresh-cw",
    Callback = function()
        pcall(function() playerDropdown:Refresh(playerNames()) end)
        notify("Jogadores", #playerNames() .. " na lista", "users")
    end,
})

PlayerTab:Button({
    Title = "Teleportar pro jogador",
    Icon = "move-3d",
    Callback = function()
        local player = selectedPlayer and playerByName(selectedPlayer)
        if not player then
            notify("Teleporte", "Escolha um jogador da lista", "alert-triangle")
            return
        end
        if not alive() then
            notify("Teleporte", "Seu personagem nao esta vivo", "alert-triangle")
            return
        end
        if teleportToPlayer(player) then
            notify("Teleporte", "Em cima de " .. player.Name, "move-3d")
        else
            notify("Teleporte", player.Name .. " nao tem corpo carregado", "alert-triangle")
        end
    end,
})

PlayerTab:Button({
    Title = "Assistir o jogador",
    Icon = "video",
    Callback = function()
        local player = selectedPlayer and playerByName(selectedPlayer)
        if not player then
            notify("Camera", "Escolha um jogador da lista", "alert-triangle")
            return
        end
        if spectateStart(player) then
            notify("Camera", "Assistindo " .. player.Name, "video")
        else
            notify("Camera", player.Name .. " nao tem humanoid carregado", "alert-triangle")
        end
    end,
})

PlayerTab:Button({
    Title = "Voltar pra minha camera",
    Icon = "video-off",
    Callback = function()
        spectateStop()
        notify("Camera", "De volta em voce", "video-off")
    end,
})

trackConnection("playerAdded", Players.PlayerAdded:Connect(function()
    pcall(function() playerDropdown:Refresh(playerNames()) end)
end))

trackConnection("playerRemoving", Players.PlayerRemoving:Connect(function(player)
    espClear(player)
    if spectating == player then spectateStop() end
    pcall(function() playerDropdown:Refresh(playerNames()) end)
end))

-- Servidor -------------------------------------------------------------------

local ServerTab = GroupServer:Tab({
    Title = "Servidor",
    Desc = "Rejoin, hop, FPS",
    Icon = "server",
})

ServerTab:Paragraph({
    Title = "Servidor atual",
    Desc = string.format("PlaceId %d  |  JobId %s", game.PlaceId, tostring(game.JobId)),
})

ServerTab:Button({
    Title = "Rejoin",
    Icon = "rotate-ccw",
    Callback = function()
        notify("Rejoin", "Voltando pro mesmo servidor", "rotate-ccw")
        if not rejoin() then
            notify("Rejoin", "O teleporte foi recusado", "alert-triangle")
        end
    end,
})

ServerTab:Button({
    Title = "Server hop",
    Icon = "shuffle",
    Callback = function()
        local ok, detail = serverHop()
        if ok then
            notify("Server hop", "Indo pro servidor " .. tostring(detail):sub(1, 8), "shuffle")
        else
            notify("Server hop", tostring(detail), "alert-triangle")
        end
    end,
})

ServerTab:Section({ Title = "FPS" })

UIRef.fpscapOn = ServerTab:Toggle({
    Title = "Travar o FPS",
    Desc = Host.setfpscap and "setfpscap existe neste executor" or "este executor nao tem setfpscap",
    Value = State.fpscapOn,
    Callback = function(v)
        State.fpscapOn = v
        local ok, detail = applyFpsCap()
        if not ok then
            notify("FPS", tostring(detail), "alert-triangle")
        else
            notify("FPS", detail == 0 and "Destravado" or ("Travado em " .. detail), "gauge")
        end
    end,
})

UIRef.fpscap = ServerTab:Slider({
    Title = "Valor do FPS",
    Step = 5,
    Value = { Min = 5, Max = 360, Default = State.fpscap },
    Callback = function(v)
        State.fpscap = v
        if State.fpscapOn then applyFpsCap() end
    end,
})

-- Discord --------------------------------------------------------------------

local DiscordTab = GroupHub:Tab({
    Title = "Discord",
    Desc = "O convite da casa",
    Icon = "message-circle",
})

DiscordTab:Paragraph({
    Title = INVITE_URL,
    Desc = "Scripts novos, pedidos e os builds que nao estao publicados saem por la.",
})

DiscordTab:Button({
    Title = "Copiar o convite",
    Icon = "clipboard",
    Callback = function()
        if copyInvite() then
            notify("Discord", "Convite copiado", "clipboard-check")
        else
            notify("Discord", "Sem setclipboard: " .. INVITE_URL, "alert-triangle")
        end
    end,
})

DiscordTab:Button({
    Title = "Entrar pelo app",
    Icon = "log-in",
    Callback = function()
        local ok, detail = discordJoin()
        if ok then
            notify("Discord", "O app abriu o convite na porta " .. tostring(detail), "log-in")
        else
            copyInvite()
            notify("Discord", tostring(detail), "alert-triangle", 6)
        end
    end,
})

-- Config ---------------------------------------------------------------------

local ConfigTab = GroupHub:Tab({
    Title = "Config",
    Desc = "Salvar, carregar, fechar",
    Icon = "settings",
})

local function applyAll()
    movementLoop()
    infiniteJump(State.infjump)
    if State.fly then flyStart() else flyStop() end
    noclipLoop(State.noclip)
    applyGravity()
    antiAfk(State.antiafk)
    clickTeleport(State.clicktp)
    espSet(State.esp)
    applyFullbright()
    applyFog()
    applyFov()
    aimSet(State.aim)
    hitboxSet(State.hitbox)
    applyFpsCap()
end

local function pushToUI()
    local toggles = {
        "walkspeedOn", "jumppowerOn", "infjump", "fly", "flyCamera", "noclip",
        "gravityOn", "antiafk", "clicktp", "esp", "espBox", "espName",
        "espHealth", "espDistance", "espTeamCheck", "fullbright", "nofog",
        "fovOn", "aim", "aimHold", "aimTeamCheck", "aimVisible", "aimCircle",
        "hitbox", "fpscapOn",
    }
    for _, key in ipairs(toggles) do
        local element = UIRef[key]
        if element then pcall(function() element:Set(State[key]) end) end
    end
    local sliders = {
        "walkspeed", "jumppower", "flySpeed", "gravity", "espRange", "espFill",
        "fov", "aimRadius", "aimSmooth", "hitboxSize", "hitboxVisible", "fpscap",
    }
    for _, key in ipairs(sliders) do
        local element = UIRef[key]
        if element then pcall(function() element:Set(State[key]) end) end
    end
    if UIRef.aimPart then
        pcall(function() UIRef.aimPart:Select(State.aimPart) end)
    end
end

ConfigTab:Paragraph({
    Title = "Onde o arquivo fica",
    Desc = Host.writefile and SETTINGS_FILE or "este executor nao tem writefile, nada e salvo",
})

ConfigTab:Button({
    Title = "Salvar",
    Icon = "save",
    Callback = function()
        if saveSettings() then
            notify("Config", "Salvo em " .. SETTINGS_FILE, "save")
        else
            notify("Config", "Nao foi possivel escrever o arquivo", "alert-triangle")
        end
    end,
})

ConfigTab:Button({
    Title = "Carregar",
    Icon = "folder-open",
    Callback = function()
        if loadSettings() then
            pushToUI()
            applyAll()
            notify("Config", "Carregado de " .. SETTINGS_FILE, "folder-open")
        else
            notify("Config", "Nenhum arquivo salvo encontrado", "alert-triangle")
        end
    end,
})

ConfigTab:Button({
    Title = "Voltar tudo ao padrao",
    Icon = "eraser",
    Callback = function()
        State.walkspeedOn = false
        State.walkspeed = 16
        State.jumppowerOn = false
        State.jumppower = 50
        State.infjump = false
        State.fly = false
        State.flySpeed = 60
        State.flyCamera = true
        State.noclip = false
        State.gravityOn = false
        State.gravity = GRAVITY_DEFAULT
        State.antiafk = false
        State.clicktp = false
        State.esp = false
        State.espBox = true
        State.espName = true
        State.espHealth = true
        State.espDistance = true
        State.espTeamCheck = true
        State.espRange = 2000
        State.espFill = 40
        State.fullbright = false
        State.nofog = false
        State.fovOn = false
        State.fov = FOV_DEFAULT
        State.aim = false
        State.aimHold = not IS_MOBILE
        State.aimRadius = 120
        State.aimSmooth = 25
        State.aimPart = "Cabeca"
        State.aimTeamCheck = true
        State.aimVisible = false
        State.aimCircle = true
        State.hitbox = false
        State.hitboxSize = 8
        State.hitboxVisible = 30
        State.fpscapOn = false
        State.fpscap = 60
        pushToUI()
        applyAll()
        notify("Config", "Tudo no padrao", "eraser")
    end,
})

ConfigTab:Section({ Title = "Janela" })

ConfigTab:Keybind({
    Title = "Mostrar e esconder",
    Value = "RightShift",
    Callback = function(key)
        local code = keyCode(tostring(key))
        if code then
            pcall(function() Window:SetToggleKey(code) end)
        end
    end,
})

ConfigTab:Button({
    Title = "Fechar o hub",
    Icon = "power",
    Callback = function()
        shutdown()
        pcall(function() Window:Destroy() end)
    end,
})

ConfigTab:Section({ Title = "O que o executor tem" })

do
    local lines = {}
    local wanted = {
        { "writefile", Host.writefile },
        { "readfile", Host.readfile },
        { "setclipboard", Host.setclipboard },
        { "request", Host.request },
        { "setfpscap", Host.setfpscap },
        { "gethui", Host.gethui },
        { "queue_on_teleport", Host.queue_on_teleport },
    }
    for _, item in ipairs(wanted) do
        lines[#lines + 1] = string.format("%s %s", item[2] and "[ok]" or "[falta]", item[1])
    end
    ConfigTab:Paragraph({
        Title = IS_MOBILE and "Celular" or "PC",
        Desc = table.concat(lines, "\n"),
    })
end

-- ---------------------------------------------------------------------------
-- abertura
-- ---------------------------------------------------------------------------

pcall(function()
    Window:OnDestroy(function() shutdown() end)
end)

applyAll()
pushToUI()

do
    local shown = pcall(function()
        Window:Dialog({
            Title = "ASCENDANT",
            Content = "Hub universal v" .. VERSION .. ".\n\nScripts novos, pedidos e os builds que nao estao "
                .. "publicados saem no Discord da casa:\n\n" .. INVITE_URL,
            Icon = "zap",
            Buttons = {
                {
                    Title = "Entrar",
                    Icon = "log-in",
                    Variant = "Primary",
                    Callback = function()
                        local ok, detail = discordJoin()
                        if not ok then
                            copyInvite()
                            notify("Discord", tostring(detail), "alert-triangle", 6)
                        end
                    end,
                },
                {
                    Title = "Copiar o convite",
                    Icon = "clipboard",
                    Callback = function()
                        if copyInvite() then
                            notify("Discord", "Convite copiado", "clipboard-check")
                        else
                            notify("Discord", INVITE_URL, "clipboard", 8)
                        end
                    end,
                },
                {
                    Title = "Fechar",
                    Variant = "Tertiary",
                    Callback = function() end,
                },
            },
        })
    end)
    if not shown then
        notify("ASCENDANT", "v" .. VERSION .. "  |  " .. INVITE_URL, "zap", 8)
    end
end

notify("ASCENDANT", "Hub carregado. " .. (IS_MOBILE and "Botao flutuante abre." or "RightShift abre e fecha."), "zap", 6)
