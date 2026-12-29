Pride = Pride or {}
Pride.Watermark = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer

local gui = nil
local frame = nil
local label = nil
local fpsFrames = 0
local fpsLast = os.clock()
local updateThread = nil
local fpsConn = nil
local enabled = false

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

local function buildGui()
    if gui and gui.Parent then return end
    gui = Instance.new("ScreenGui")
    gui.Name = "PrideWatermark"
    gui.ResetOnSpawn = false
    gui.Enabled = false
    gui.Parent = player:WaitForChild("PlayerGui")
    _G.PrideWatermark = gui

    frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 34)
    frame.Position = UDim2.new(0, 10, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.55
    frame.BorderSizePixel = 0
    frame.Parent = gui
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame

    label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -12, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = "Pride Hub " .. player.Name .. " | 0 ms | 0 FPS"
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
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
    updateThread = task.spawn(function()
        while enabled do
            task.wait(2)
            if enabled and label then
                local now = os.clock()
                local fps = math.floor(fpsFrames / math.max(now - fpsLast, 0.001))
                fpsFrames = 0
                fpsLast = now
                local ping = getPing()
                label.Text = string.format("Pride Hub %s | %d ms | %d FPS", player.Name, math.floor(ping), fps)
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
end

function Pride.Watermark.SetEnabled(state)
    enabled = state == true
    if gui then gui.Enabled = enabled end
    if enabled then
        startLoop()
    else
        stopLoop()
    end
    if Pride.Config then
        Pride.Config.Watermark_Enabled = enabled
        if Pride.SaveConfig then Pride.SaveConfig() end
    end
end

function Pride.Watermark.IsEnabled()
    return enabled
end

function Pride.Watermark.Build(parentTab)
    buildGui()
    local initialState = Pride.Config and Pride.Config.Watermark_Enabled or false
    if initialState then
        enabled = true
        gui.Enabled = true
        startLoop()
    end
    if not parentTab then return end
    local section = parentTab:Section({ Title = "Watermark" })
    section:Toggle({
        Title = "Enable Watermark",
        Value = initialState,
        Callback = function(v)
            Pride.Watermark.SetEnabled(v)
        end,
    })
end

function Pride.Watermark.Cleanup()
    stopLoop()
    enabled = false
    if gui then
        pcall(function() gui:Destroy() end)
        gui = nil
        frame = nil
        label = nil
    end
    if _G.PrideWatermark then _G.PrideWatermark = nil end
end

return Pride.Watermark
