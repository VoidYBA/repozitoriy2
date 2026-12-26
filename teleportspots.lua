Pride = Pride or {}
Pride.TeleportSpots = {}

if type(hookmetamethod) == "function" and type(newcclosure) == "function" then
    pcall(function()
        if not _G.VoidYBA_TPHookInstalled then
            _G.VoidYBA_TPHookInstalled = true
            local original
            original = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
                local args = {...}
                local method = getnamecallmethod()
                if method == "InvokeServer" and args[1] == "idklolbrah2de" then
                    return "  ___XP DE KEY"
                end
                return original(self, ...)
            end))
        end
    end)
end

Pride.TeleportSpots.SPOTS = {
    { Name = "Pizzeria",        Pos = Vector3.new(117, 6, 72) },
    { Name = "Boxing Spot",     Pos = Vector3.new(292, 0, 105) },
    { Name = "Hamon Merchant",  Pos = Vector3.new(412, 8, -283) },
    { Name = "Merchant's Keep", Pos = Vector3.new(-678, -26, -333) },
    { Name = "Train Station",   Pos = Vector3.new(-266, -5, 6) },
    { Name = "Parking Lot",     Pos = Vector3.new(-45, 0, -766) },
    { Name = "Arcade",          Pos = Vector3.new(267, 2, -262) },
    { Name = "Prison Bridge",   Pos = Vector3.new(580, 0, -70) },
    { Name = "Save Spot",       Pos = Vector3.new(-355, -34, 91) },
    { Name = "The Tallest Peak",Pos = Vector3.new(-226, 284, 359) },
    { Name = "Jotaro Part 3",   Pos = Vector3.new(265, -26, 537) },
    { Name = "Jotaro Part 6",   Pos = Vector3.new(770, -43, 126) },
    { Name = "Dio Over Heaven", Pos = Vector3.new(8514, -479, 8155) },
}

local lockConnection = nil
local lockedPosition = nil
local lastTPTime = 0

local function getPlayer()
    return Pride.Player or game:GetService("Players").LocalPlayer
end

local function getRunService()
    return Pride.RunService or game:GetService("RunService")
end

local function getWorkspace()
    return Pride.Workspace or game:GetService("Workspace")
end

local function getMyHRP()
    local player = getPlayer()
    local char = player and player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function lockToPosition(position)
    local RunService = getRunService()
    local cooldown = 0.15
    local now = tick()
    local elapsed = now - lastTPTime
    if elapsed < cooldown then
        task.wait(cooldown - elapsed)
    end
    lastTPTime = tick()
    lockedPosition = Vector3.new(position.X, position.Y, position.Z)
    if lockConnection then lockConnection:Disconnect() end
    lockConnection = RunService.Heartbeat:Connect(function()
        if not lockedPosition then return end
        local hrp = getMyHRP()
        if not hrp then return end
        local cam = getWorkspace().CurrentCamera
        local flatDir = Vector3.new(0, 0, -1)
        if cam then
            local look = cam.CFrame.LookVector
            local flat = Vector3.new(look.X, 0, look.Z)
            if flat.Magnitude > 0.01 then flatDir = flat.Unit end
        end
        hrp.CFrame = CFrame.new(lockedPosition, lockedPosition + flatDir)
        hrp.Velocity = Vector3.zero
    end)
    task.delay(0.5, function()
        if lockConnection then
            lockConnection:Disconnect()
            lockConnection = nil
        end
        lockedPosition = nil
    end)
end

function Pride.TeleportSpots.TeleportTo(name)
    for _, spot in ipairs(Pride.TeleportSpots.SPOTS) do
        if spot.Name == name then
            lockToPosition(spot.Pos)
            if Pride.Notify then
                Pride.Notify("Teleport", "Teleported to: " .. name, 3)
            end
            return true
        end
    end
    if Pride.Notify then
        Pride.Notify("Teleport", "Spot not found: " .. tostring(name), 3)
    end
    return false
end

function Pride.TeleportSpots.TeleportToPos(pos)
    if type(pos) ~= "Vector3" then return false end
    lockToPosition(pos)
    return true
end

function Pride.TeleportSpots.GetSpots()
    return Pride.TeleportSpots.SPOTS
end

function Pride.TeleportSpots.GetSpotNames()
    local names = {}
    for _, spot in ipairs(Pride.TeleportSpots.SPOTS) do
        table.insert(names, spot.Name)
    end
    return names
end

function Pride.TeleportSpots.Cleanup()
    if lockConnection then
        pcall(function() lockConnection:Disconnect() end)
        lockConnection = nil
    end
    lockedPosition = nil
end

return Pride.TeleportSpots
