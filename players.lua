Pride = Pride or {}
Pride.PlayersTab = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local selectedName = nil
local selectedUserId = nil
local viewerModel = nil
local viewerFrame = nil
local listConnections = {}

local function getTargetCharacter(name)
    local living = Workspace:FindFirstChild("Living")
    if living and living:FindFirstChild(name) then
        return living[name]
    end
    local p = Players:FindFirstChild(name)
    if p and p.Character then return p.Character end
    return nil
end

local function getTargetUserId(name)
    local p = Players:FindFirstChild(name)
    if p then return p.UserId end
    local ok, id = pcall(function() return Players:GetUserIdFromNameAsync(name) end)
    return ok and id or nil
end

local function buildPlayerList()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        table.insert(names, p.Name)
    end
    return names
end

local function show3DViewer(holder, name)
    if viewerModel then
        viewerModel:Destroy()
        viewerModel = nil
    end
    if not holder then return end
    if not viewerFrame or viewerFrame.Parent ~= holder then
        if viewerFrame then viewerFrame:Destroy() end
        local frame = Instance.new("ViewportFrame")
        frame.Size = UDim2.new(1, 0, 1, 0)
        frame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
        frame.BorderSizePixel = 0
        frame.Parent = holder
        viewerFrame = frame

        local cam = Instance.new("Camera")
        cam.Parent = frame
        frame.CurrentCamera = cam
        cam.CFrame = CFrame.new(Vector3.new(0, 2, -8), Vector3.new(0, 0, 0))
    end
    if not name then return end
    local char = getTargetCharacter(name)
    if not char then return end
    local clone = char:Clone()
    clone.Parent = viewerFrame

    for _, obj in ipairs(clone:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.Anchored = true
            obj.CanCollide = false
        end
    end

    local root = clone:FindFirstChild("HumanoidRootPart")
    if root then
        clone:PivotTo(CFrame.new(0, 0, 0))
    end
    viewerModel = clone
end

local function teleportToPlayer(name)
    local char = getTargetCharacter(name)
    if not char then
        if Pride.Notify then Pride.Notify("Players", "Player not found: " .. name, 3) end
        return
    end
    local targetRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("LowerTorso") or char.PrimaryPart
    if not targetRoot then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local lockConn
    lockConn = RunService.Heartbeat:Connect(function()
        if not myRoot.Parent then lockConn:Disconnect() return end
        local pos = targetRoot.Position + targetRoot.CFrame.LookVector * 5 + Vector3.new(0, 3, 0)
        myRoot.CFrame = CFrame.new(pos, targetRoot.Position)
        myRoot.Velocity = Vector3.zero
    end)
    task.delay(0.6, function()
        if lockConn then lockConn:Disconnect() end
    end)
    if Pride.Notify then Pride.Notify("Players", "Teleported to: " .. name, 3) end
end

local function observePlayer(name)
    local char = getTargetCharacter(name)
    if not char then return end
    local targetRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("LowerTorso") or char.PrimaryPart
    if not targetRoot then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not targetRoot.Parent then conn:Disconnect() return end
        local offset = Vector3.new(0, 8, -12)
        cam.CFrame = CFrame.new(targetRoot.Position + offset, targetRoot.Position)
    end)
    task.delay(5, function() if conn then conn:Disconnect() end end)
    if Pride.Notify then Pride.Notify("Players", "Observing: " .. name .. " (5s)", 3) end
end

local function flingPlayer(name)
    local char = getTargetCharacter(name)
    if not char then return end
    local targetRoot = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("LowerTorso") or char.PrimaryPart
    if not targetRoot then return end

    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local jack = LocalPlayer.Backpack:FindFirstChild("Jack-O-Ball")
    if not jack then
        if Pride.Notify then Pride.Notify("Players", "Jack-O-Ball not found in backpack", 3) end
        return
    end
    local hum = myChar:FindFirstChildOfClass("Humanoid")
    if hum then
        pcall(function() hum:EquipTool(jack) end)
    end

    local endTime = tick() + 5
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if tick() >= endTime then
            conn:Disconnect()
            return
        end
        if not targetRoot.Parent then conn:Disconnect() return end
        local dir = Vector3.new(
            math.random(-1, 1),
            math.random(0, 1),
            math.random(-1, 1)
        ).Unit
        targetRoot.Velocity = dir * 500
    end)
    if Pride.Notify then Pride.Notify("Players", "Flung: " .. name .. " (5s)", 3) end
end

function Pride.PlayersTab.Build(parentTab)
    if not parentTab then return end
    local section = parentTab:Section({ Title = "Players" })

    local names = buildPlayerList()
    local selected = names[1] or ""
    local dropdown = section:Dropdown({
        Title = "Select Player",
        Values = names,
        Default = selected,
        Callback = function(v)
            selectedName = v
            selectedUserId = getTargetUserId(v)
            show3DViewer(viewportHolder, v)
        end,
    })

    local viewportHolder = Instance.new("Frame")
    viewportHolder.Size = UDim2.new(1, 0, 0, 220)
    viewportHolder.BackgroundTransparency = 1
    viewportHolder.Parent = section

    if selected and selected ~= "" then
        selectedName = selected
        show3DViewer(viewportHolder, selected)
    end

    section:Button({
        Title = "Teleport To Player",
        Callback = function()
            if selectedName then teleportToPlayer(selectedName) end
        end,
    })

    section:Button({
        Title = "Observe Player (5s)",
        Callback = function()
            if selectedName then observePlayer(selectedName) end
        end,
    })

    section:Button({
        Title = "Fling Player (5s)",
        Callback = function()
            if selectedName then flingPlayer(selectedName) end
        end,
    })

    table.insert(listConnections, Players.PlayerAdded:Connect(function()
        task.wait(0.2)
        local newNames = buildPlayerList()
        pcall(function() dropdown:Refresh(newNames, true) end)
    end))
    table.insert(listConnections, Players.PlayerRemoving:Connect(function()
        task.wait(0.2)
        local newNames = buildPlayerList()
        pcall(function() dropdown:Refresh(newNames, true) end)
        if selectedName and not Players:FindFirstChild(selectedName) then
            selectedName = nil
            show3DViewer(viewportHolder, nil)
        end
    end))
end

function Pride.PlayersTab.Cleanup()
    if viewerModel then viewerModel:Destroy() viewerModel = nil end
    if viewerFrame then viewerFrame:Destroy() viewerFrame = nil end
    for _, c in ipairs(listConnections) do pcall(function() c:Disconnect() end) end
    listConnections = {}
end

return Pride.PlayersTab
