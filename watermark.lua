local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer

local CONFIG_FILE = "pride_watermark_config.json"
local config = {
    Enabled = true,
    Position = { X = 10, Y = 60 },
    Size = { X = 385, Y = 40 },
    Transparency = 0,
    TextColor = { R = 255, G = 255, B = 255 },
    AccentColor = { R = 140, G = 80, B = 255 },
    ShowFPS = true,
    ShowPing = true,
    ShowName = true,
}

if _G.PrideWatermarkCleanup then
    pcall(_G.PrideWatermarkCleanup)
    _G.PrideWatermarkCleanup = nil
end

if _G.PrideWatermark then
    pcall(function() _G.PrideWatermark:Destroy() end)
    _G.PrideWatermark = nil
end

if _G.PrideGui then
    pcall(function() _G.PrideGui:Destroy() end)
    _G.PrideGui = nil
end

pcall(function()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return end
    for _, child in ipairs(pg:GetChildren()) do
        if child:IsA("ScreenGui") and child.Name == "PrideWatermark" then
            child:Destroy()
        end
    end
end)

local gui = nil
local frame = nil
local nameLabel = nil
local pingLabel = nil
local fpsLabel = nil
local dot = nil
local dotStroke = nil
local pulseThread = nil
local fpsFrames = 0
local fpsLast = os.clock()
local updateThread = nil
local fpsConn = nil
local dragConn = nil
local inputEndConn = nil
local enabled = false

local function loadConfig()
    if not (isfile and isfile(CONFIG_FILE)) then return end
    pcall(function()
        local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if decoded.Enabled ~= nil then config.Enabled = decoded.Enabled end
        if decoded.ShowFPS ~= nil then config.ShowFPS = decoded.ShowFPS end
        if decoded.ShowPing ~= nil then config.ShowPing = decoded.ShowPing end
        if decoded.ShowName ~= nil then config.ShowName = decoded.ShowName end
    end)
end

local function saveConfig()
    if not writefile then return end
    pcall(function()
        writefile(CONFIG_FILE, HttpService:JSONEncode({
            Enabled = config.Enabled,
            ShowFPS = config.ShowFPS,
            ShowPing = config.ShowPing,
            ShowName = config.ShowName,
        }))
    end)
end

loadConfig()

local function getPing()
    local ping = 0
    pcall(function()
        local net = Stats and Stats.Network
        if net and net.ServerStatsItem then
            local item = net.ServerStatsItem["Data Ping"]
            if item then ping = tonumber(item:GetValue()) or 0 end
        end
    end)
    return ping
end

local function makeSeparator(parent, order)
    local sep = Instance.new("Frame")
    sep.Name = "Sep_" .. tostring(order)
    sep.Size = UDim2.new(0, 1, 0, 20)
    sep.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
    sep.BorderSizePixel = 0
    sep.LayoutOrder = order
    sep.AnchorPoint = Vector2.new(0, 0.5)
    sep.Position = UDim2.new(0, 0, 0.5, 0)
    sep.Parent = parent
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = sep
    return sep
end

local function makeLabel(parent, text, color, isBold, order)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Text = text
    l.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    l.Font = isBold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    l.TextSize = 15
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.TextYAlignment = Enum.TextYAlignment.Center
    l.Size = UDim2.new(0, 0, 1, 0)
    l.AutomaticSize = Enum.AutomaticSize.X
    l.LayoutOrder = order or 0
    l.Parent = parent
    return l
end

local function buildGui()
    if gui and gui.Parent then return end
    gui = Instance.new("ScreenGui")
    gui.Name = "PrideWatermark"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999
    gui.Enabled = false
    gui.Parent = player:WaitForChild("PlayerGui")
    _G.PrideWatermark = gui

    frame = Instance.new("Frame")
    frame.Name = "WatermarkFrame"
    frame.Size = UDim2.new(0, config.Size.X, 0, config.Size.Y)
    frame.Position = UDim2.new(0, config.Position.X, 0, config.Position.Y)
    frame.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
    frame.BackgroundTransparency = config.Transparency
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ClipsDescendants = false
    frame.Parent = gui

    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 10)
    frameCorner.Parent = frame

    local frameStroke = Instance.new("UIStroke")
    frameStroke.Color = Color3.fromRGB(65, 65, 95)
    frameStroke.Thickness = 1
    frameStroke.Transparency = 0.1
    frameStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    frameStroke.Parent = frame

    local gradient = Instance.new("UIGradient")
    gradient.Rotation = 0
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 16, 24)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(22, 16, 34)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 14, 20)),
    })
    gradient.Parent = frame

    local accent = Instance.new("Frame")
    accent.Name = "Accent"
    accent.Size = UDim2.new(0, 4, 1, 0)
    accent.Position = UDim2.new(0, 0, 0, 0)
    accent.BackgroundColor3 = Color3.fromRGB(config.AccentColor.R, config.AccentColor.G, config.AccentColor.B)
    accent.BorderSizePixel = 0
    accent.Parent = frame
    local accentCorner = Instance.new("UICorner")
    accentCorner.CornerRadius = UDim.new(0, 4)
    accentCorner.Parent = accent

    local accentGradient = Instance.new("UIGradient")
    accentGradient.Rotation = 90
    accentGradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(180, 100, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 100, 220)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 90, 255)),
    })
    accentGradient.Parent = accent

    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(1, -20, 1, 0)
    container.Position = UDim2.new(0, 16, 0, 0)
    container.BackgroundTransparency = 1
    container.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.FillDirection = Enum.FillDirection.Horizontal
    layout.VerticalAlignment = Enum.VerticalAlignment.Center
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Left
    layout.Padding = UDim.new(0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = container

    dot = Instance.new("Frame")
    dot.Name = "StatusDot"
    dot.Size = UDim2.new(0, 10, 0, 10)
    dot.BackgroundColor3 = Color3.fromRGB(90, 255, 160)
    dot.BorderSizePixel = 0
    dot.LayoutOrder = 1
    dot.Parent = container
    local dotCorner = Instance.new("UICorner")
    dotCorner.CornerRadius = UDim.new(1, 0)
    dotCorner.Parent = dot

    dotStroke = Instance.new("UIStroke")
    dotStroke.Color = Color3.fromRGB(90, 255, 160)
    dotStroke.Thickness = 2
    dotStroke.Transparency = 0.3
    dotStroke.Parent = dot

    nameLabel = makeLabel(container, "Pride Hub", Color3.fromRGB(255, 255, 255), true, 2)
    makeSeparator(container, 3)
    pingLabel = makeLabel(container, "0 ms", Color3.fromRGB(190, 190, 210), false, 4)
    makeSeparator(container, 5)
    fpsLabel = makeLabel(container, "0 FPS", Color3.fromRGB(190, 190, 210), false, 6)

    local dragging = false
    local dragStart = nil
    local startPos = nil

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            if dragConn then
                pcall(function() dragConn:Disconnect() end)
                dragConn = nil
            end
            dragConn = UserInputService.InputChanged:Connect(function(inp)
                if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                    local delta = inp.Position - dragStart
                    frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                end
            end)
            if inputEndConn then
                pcall(function() inputEndConn:Disconnect() end)
                inputEndConn = nil
            end
            inputEndConn = UserInputService.InputEnded:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                    if dragConn then
                        pcall(function() dragConn:Disconnect() end)
                        dragConn = nil
                    end
                end
            end)
        end
    end)
end

local function updateLabels()
    if not (nameLabel and pingLabel and fpsLabel) then return end
    local now = os.clock()
    local fps = math.floor(fpsFrames / math.max(now - fpsLast, 0.001))
    fpsFrames = 0
    fpsLast = now
    local ping = getPing()

    nameLabel.Visible = config.ShowName
    pingLabel.Visible = config.ShowPing
    fpsLabel.Visible = config.ShowFPS

    if config.ShowName then
        nameLabel.Text = "Pride Hub · " .. player.Name
    end
    if config.ShowPing then
        local pingColor = Color3.fromRGB(190, 190, 210)
        if math.floor(ping) > 150 then
            pingColor = Color3.fromRGB(255, 120, 120)
        elseif math.floor(ping) > 80 then
            pingColor = Color3.fromRGB(255, 210, 100)
        else
            pingColor = Color3.fromRGB(140, 255, 180)
        end
        pingLabel.Text = string.format("%d ms", math.floor(ping))
        pingLabel.TextColor3 = pingColor
    end
    if config.ShowFPS then
        local fpsColor = Color3.fromRGB(190, 190, 210)
        if fps < 30 then
            fpsColor = Color3.fromRGB(255, 120, 120)
        elseif fps < 50 then
            fpsColor = Color3.fromRGB(255, 210, 100)
        else
            fpsColor = Color3.fromRGB(140, 255, 180)
        end
        fpsLabel.Text = string.format("%d FPS", fps)
        fpsLabel.TextColor3 = fpsColor
    end
end

local function startPulse()
    if pulseThread then return end
    pulseThread = task.spawn(function()
        local t = 0
        while enabled do
            t = t + 0.08
            if dotStroke then
                local v = (math.sin(t) + 1) / 2
                dotStroke.Transparency = 0.2 + v * 0.5
                dotStroke.Thickness = 1 + v * 2
            end
            task.wait(0.05)
        end
    end)
end

local function startLoop()
    if updateThread then return end
    fpsFrames = 0
    fpsLast = os.clock()
    if fpsConn then
        pcall(function() fpsConn:Disconnect() end)
        fpsConn = nil
    end
    fpsConn = RunService.RenderStepped:Connect(function()
        fpsFrames = fpsFrames + 1
    end)
    startPulse()
    updateThread = task.spawn(function()
        task.wait(0.2)
        if enabled then
            pcall(updateLabels)
        end
        while enabled do
            task.wait(7)
            if enabled then
                pcall(updateLabels)
            end
        end
    end)
end

local function stopLoop()
    if fpsConn then
        pcall(function() fpsConn:Disconnect() end)
        fpsConn = nil
    end
    if updateThread then
        pcall(function() task.cancel(updateThread) end)
        updateThread = nil
    end
    if pulseThread then
        pcall(function() task.cancel(pulseThread) end)
        pulseThread = nil
    end
end

local function setEnabled(state)
    enabled = state == true
    config.Enabled = enabled
    if not gui then buildGui() end
    if gui then gui.Enabled = enabled end
    if enabled then
        startLoop()
    else
        stopLoop()
    end
    saveConfig()
end

local function cleanup()
    stopLoop()
    enabled = false
    if dragConn then
        pcall(function() dragConn:Disconnect() end)
        dragConn = nil
    end
    if inputEndConn then
        pcall(function() inputEndConn:Disconnect() end)
        inputEndConn = nil
    end
    if gui then
        pcall(function() gui:Destroy() end)
        gui = nil
        frame = nil
        nameLabel = nil
        pingLabel = nil
        fpsLabel = nil
        dot = nil
        dotStroke = nil
    end
    pcall(function()
        local pg = player:FindFirstChild("PlayerGui")
        if pg then
            for _, child in ipairs(pg:GetChildren()) do
                if child:IsA("ScreenGui") and child.Name == "PrideWatermark" then
                    child:Destroy()
                end
            end
        end
    end)
    if _G.PrideWatermark then _G.PrideWatermark = nil end
end

_G.PrideWatermarkCleanup = cleanup

buildGui()

if config.Enabled then
    setEnabled(true)
end

Pride = Pride or {}
Pride.Watermark = {
    SetEnabled = setEnabled,
    IsEnabled = function() return enabled end,
    Cleanup = cleanup,
    Build = function()
        buildGui()
        if config.Enabled then setEnabled(true) end
    end,
}

return Pride.Watermark
