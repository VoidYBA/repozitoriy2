Pride = Pride or {}
Pride.SFE = {}

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local enabled = false
local targets = {}
local connections = {}
local tweenThread = nil

local function getMyRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart") or nil
end

local function getTargetModel(name)
    local living = Workspace:FindFirstChild("Living")
    if not living then return nil end
    local model = living:FindFirstChild(name)
    if model then return model end
    return Players:FindFirstChild(name) and Players[name].Character or nil
end

local function expandHitbox(model)
    if not model then return nil end
    local root = model:FindFirstChild("LowerTorso") or model:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local sphere = Instance.new("Part")
    sphere.Name = "SFE_Hitbox"
    sphere.Shape = Enum.PartType.Ball
    sphere.Size = Vector3.new(7000, 7000, 7000)
    sphere.Transparency = 1
    sphere.CanCollide = false
    sphere.Massless = true
    sphere.Anchored = true
    sphere.Parent = Workspace
    return sphere
end

local function teleportHitboxInFront(sphere)
    if not sphere then return end
    local myRoot = getMyRoot()
    if not myRoot then return end
    local cam = Workspace.CurrentCamera
    local dir = cam and cam.CFrame.LookVector or myRoot.CFrame.LookVector
    local flat = Vector3.new(dir.X, 0, dir.Z)
    if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
    sphere.CFrame = CFrame.new(myRoot.Position + flat.Unit * 20)
end

local function followTarget(model, sphere)
    if not model or not sphere then return end
    local root = model:FindFirstChild("LowerTorso") or model:FindFirstChild("HumanoidRootPart")
    if root then
        sphere.CFrame = CFrame.new(root.Position)
    end
end

local function startLoop()
    if tweenThread then return end
    tweenThread = task.spawn(function()
        while enabled do
            task.wait(0.1)
            for name, data in pairs(targets) do
                if data.sphere and data.sphere.Parent then
                    local model = getTargetModel(name)
                    if model then
                        followTarget(model, data.sphere)
                    end
                else
                    local model = getTargetModel(name)
                    if model then
                        data.sphere = expandHitbox(model)
                        if data.sphere then
                            teleportHitboxInFront(data.sphere)
                        end
                    end
                end
            end
        end
    end)
end

function Pride.SFE.Start()
    if enabled then return end
    enabled = true
    startLoop()
end

function Pride.SFE.Stop()
    if not enabled then return end
    enabled = false
    if tweenThread then
        pcall(function() task.cancel(tweenThread) end)
        tweenThread = nil
    end
    for _, data in pairs(targets) do
        if data.sphere then
            pcall(function() data.sphere:Destroy() end)
            data.sphere = nil
        end
    end
end

function Pride.SFE.SetTargets(list)
    targets = {}
    for _, name in ipairs(list or {}) do
        targets[name] = { sphere = nil }
    end
end

function Pride.SFE.Check()
    if not enabled then return end
    for name, data in pairs(targets) do
        if not data.sphere or not data.sphere.Parent then
            local model = getTargetModel(name)
            if model then
                data.sphere = expandHitbox(model)
                if data.sphere then
                    teleportHitboxInFront(data.sphere)
                end
            end
        end
    end
end

function Pride.SFE.Spam()
    if not enabled then return end
    -- спамит T/Z/X, как ты просил
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local VIM = game:GetService("VirtualInputManager")
    local function press(k)
        VIM:SendKeyEvent(true, k, false, game)
        task.wait(0.05)
        VIM:SendKeyEvent(false, k, false, game)
    end
    press(Enum.KeyCode.T)
    press(Enum.KeyCode.Z)
    press(Enum.KeyCode.X)
end

function Pride.SFE.Clear()
    Pride.SFE.Stop()
    targets = {}
end

function Pride.SFE.Cleanup()
    Pride.SFE.Clear()
end

return Pride.SFE
