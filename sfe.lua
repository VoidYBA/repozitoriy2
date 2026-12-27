Pride = Pride or {}
Pride.SFE = {}

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local enabled = false
local targets = {}
local tweenThread = nil

local function getTargetModel(name)
    local living = Workspace:FindFirstChild("Living")
    if living then
        local m = living:FindFirstChild(name)
        if m then return m end
    end
    local p = Players:FindFirstChild(name)
    if p and p.Character then return p.Character end
    return nil
end

local function getLowerTorso(model)
    if not model then return nil end
    return model:FindFirstChild("LowerTorso")
        or model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Torso")
end

local function createHitbox(model)
    if not model then return nil end
    local root = getLowerTorso(model)
    if not root then return nil end

    local sphere = Instance.new("Part")
    sphere.Name = "SFE_Hitbox"
    sphere.Shape = Enum.PartType.Ball
    sphere.Size = Vector3.new(3000, 3000, 3000)
    sphere.Transparency = 1
    sphere.CanCollide = false
    sphere.CanTouch = false
    sphere.CanQuery = false
    sphere.Massless = true
    sphere.Anchored = true
    sphere.Parent = Workspace

    return sphere
end

local function updateHitbox(model, sphere)
    if not model or not sphere or not sphere.Parent then return end
    local root = getLowerTorso(model)
    if not root then return end
    sphere.CFrame = CFrame.new(root.Position + Vector3.new(0, 10, 0))
end

local function startLoop()
    if tweenThread then return end
    tweenThread = task.spawn(function()
        while enabled do
            task.wait(0.05)
            for name, data in pairs(targets) do
                local model = getTargetModel(name)
                if model then
                    if not data.sphere or not data.sphere.Parent then
                        data.sphere = createHitbox(model)
                    end
                    if data.sphere then
                        updateHitbox(model, data.sphere)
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
    for _, data in pairs(targets) do
        if data.sphere then
            pcall(function() data.sphere:Destroy() end)
            data.sphere = nil
        end
    end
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
                data.sphere = createHitbox(model)
            end
        end
    end
end

function Pride.SFE.Spam()
    if not enabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local VIM = game:GetService("VirtualInputManager")
    local function press(k)
        pcall(function()
            VIM:SendKeyEvent(true, k, false, game)
        end)
        task.wait(0.05)
        pcall(function()
            VIM:SendKeyEvent(false, k, false, game)
        end)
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
