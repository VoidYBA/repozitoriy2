Pride = Pride or {}
Pride.PlayersTab = {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local selectedName = nil
local selectedUserId = nil

local function getTargetCharacter(name)
    local living = Workspace:FindFirstChild("Living")
    if living and living:FindFirstChild(name) then return living[name] end
    local p = Players:FindFirstChild(name)
    if p and p.Character then return p.Character end
    return nil
end

local function getTargetRoot(char)
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
        or char:FindFirstChild("LowerTorso")
        or char:FindFirstChild("UpperTorso")
        or char:FindFirstChild("Torso")
        or char.PrimaryPart
end

local function teleportToPlayer(name)
    local char = getTargetCharacter(name)
    if not char then
        if Pride.Notify then Pride.Notify("Players", "Player not found: " .. name, 3) end
        return
    end
    local targetRoot = getTargetRoot(char)
    if not targetRoot then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    local lockConn
    lockConn = RunService.Heartbeat:Connect(function()
        if not myRoot.Parent then lockConn:Disconnect() return end
        if not targetRoot.Parent then lockConn:Disconnect() return end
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
    local targetRoot = getTargetRoot(char)
    if not targetRoot then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local conn
    conn = RunService.RenderStepped:Connect(function()
        if not targetRoot.Parent then conn:Disconnect() return end
        cam.CFrame = CFrame.new(targetRoot.Position + Vector3.new(0, 8, -12), targetRoot.Position)
    end)
    task.delay(5, function() if conn then conn:Disconnect() end end)
    if Pride.Notify then Pride.Notify("Players", "Observing: " .. name .. " (5s)", 3) end
end

local function flingPlayer(name)
    local char = getTargetCharacter(name)
    if not char then return end
    local targetRoot = getTargetRoot(char)
    if not targetRoot then return end
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local jack = LocalPlayer.Backpack:FindFirstChild("Jack-O-Ball")
    if not jack then
        if Pride.Notify then Pride.Notify("Players", "Jack-O-Ball not found", 3) end
        return
    end
    local hum = myChar:FindFirstChildOfClass("Humanoid")
    if hum then pcall(function() hum:EquipTool(jack) end) end

    local endTime = tick() + 5
    local conn
    conn = RunService.Heartbeat:Connect(function()
        if tick() >= endTime then conn:Disconnect() return end
        if not targetRoot.Parent then conn:Disconnect() return end
        local dir = Vector3.new(math.random(-1, 1), math.random(0, 1), math.random(-1, 1)).Unit
        targetRoot.Velocity = dir * 500
    end)
    if Pride.Notify then Pride.Notify("Players", "Flung: " .. name .. " (5s)", 3) end
end

function Pride.PlayersTab.Build(parentTab)
    if not parentTab then return end
    local section = parentTab:Section({ Title = "Players" })

    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do table.insert(names, p.Name) end
    selectedName = names[1] or ""

    local dropdown = section:Dropdown({
        Title = "Select Player",
        Values = names,
        Default = selectedName,
        Callback = function(v)
            selectedName = v
            local p = Players:FindFirstChild(v)
            selectedUserId = p and p.UserId or nil
        end,
    })

    local viewer = nil
    pcall(function()
        viewer = parentTab:Viewer({
            Name = "3D Player Preview",
            Desc = "Selected player model",
            Height = 240,
            Float = false,
            Players = true,
            ShowTargetDropdown = true,
            ShowPresets = false,
            AutoRotate = false,
        })
    end)
    if viewer and selectedName ~= "" then
        pcall(function()
            if viewer.SetPlayer then
                viewer:SetPlayer(selectedName)
            elseif viewer.TargetPlayer ~= nil then
                viewer.TargetPlayer = selectedName
            end
        end)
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
        Title = "Fling Player (Jack-O-Ball, 5s)",
        Callback = function()
            if selectedName then flingPlayer(selectedName) end
        end,
    })

    local function refresh()
        local newNames = {}
        for _, p in ipairs(Players:GetPlayers()) do table.insert(newNames, p.Name) end
        pcall(function() dropdown:Refresh(newNames, true) end)
    end
    Players.PlayerAdded:Connect(refresh)
    Players.PlayerRemoving:Connect(refresh)
end

function Pride.PlayersTab.Cleanup()
end

return Pride.PlayersTab
