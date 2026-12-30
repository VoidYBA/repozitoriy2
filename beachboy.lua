Pride = Pride or {}
Pride.BeachBoy = {}

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local DrawingLib = Drawing or {}

local CONFIG = {
    TriggerKeyName = "G",
    AbilityKeyName = "E",
    BurstEnabled = true,
    AutoTargetEnabled = true,
    BurstCalls = 1000,
    BurstCooldown = 0.15,
    GatherWindow = 0.12,
    StaggerInterval = 0.22,
    MaxHoldPerCall = 62.0,
    SessionTimeout = 300.0,
    MaxDistance = 200,
    TargetPartPriority = {"UpperTorso", "Torso", "HumanoidRootPart", "Head"},
    InvisibleAnimationId = "rbxassetid://7189062263",
    InvisibleStartTime = 5,
}

if Pride.Config then
    if Pride.Config.BeachBoy_TriggerKey then CONFIG.TriggerKeyName = Pride.Config.BeachBoy_TriggerKey end
    if Pride.Config.BeachBoy_AbilityKey then CONFIG.AbilityKeyName = Pride.Config.BeachBoy_AbilityKey end
    if Pride.Config.BeachBoy_BurstCalls then CONFIG.BurstCalls = Pride.Config.BeachBoy_BurstCalls end
    if Pride.Config.BeachBoy_BurstCooldown then CONFIG.BurstCooldown = Pride.Config.BeachBoy_BurstCooldown end
    if Pride.Config.BeachBoy_AutoTarget ~= nil then CONFIG.AutoTargetEnabled = Pride.Config.BeachBoy_AutoTarget end
end

local enabled = false
local gHeld = false
local burstInProgress = false
local lastBurstTime = 0
local activeSession = nil
local sessionCounter = 0
local cachedCharacter = nil
local cachedRemoteEvent = nil
local cachedRemoteFunction = nil
local originalOnClientInvoke = {}

local invisibleActive = false
local invisibleTrack = nil
local invisibleAnimator = nil
local invisibleLoadHook = nil
local invisibleSteppedConn = nil

local connections = {}
local getCallbackFn = getcallbackvalue or getcallbackmember

local targetBox = nil
do
    if DrawingLib and DrawingLib.new then
        local ok, box = pcall(function()
            local b = DrawingLib.new("Square")
            b.Visible = false
            b.Color = Color3.fromRGB(255, 40, 40)
            b.Thickness = 2
            b.Size = Vector2.new(55, 55)
            b.Filled = false
            b.Transparency = 1
            b.ZIndex = 999
            return b
        end)
        if ok then targetBox = box end
    end
end

local function getTriggerKey()
    return Enum.KeyCode[CONFIG.TriggerKeyName] or Enum.KeyCode.G
end

local function getAbilityKey()
    return Enum.KeyCode[CONFIG.AbilityKeyName] or Enum.KeyCode.E
end

local function isAliveTarget(model)
    if not model or not model.Parent or model == LocalPlayer.Character then return false end
    if model:GetAttribute("Dead") then return false end
    local hum = model:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function getTargetPart(model)
    for _, partName in ipairs(CONFIG.TargetPartPriority) do
        local part = model:FindFirstChild(partName)
        if part and part:IsA("BasePart") then return part end
    end
    return model.PrimaryPart
end

local function findBestTarget()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil, nil end
    local myPos = myRoot.Position
    local bestModel, bestPart, bestDist = nil, nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            if char and isAliveTarget(char) then
                local part = getTargetPart(char)
                if part then
                    local tp = part.Position
                    local dx = tp.X - myPos.X
                    local dy = tp.Y - myPos.Y
                    local dz = tp.Z - myPos.Z
                    local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
                    if dist <= CONFIG.MaxDistance and dist < bestDist then
                        bestDist = dist
                        bestModel = char
                        bestPart = part
                    end
                end
            end
        end
    end
    return bestModel, bestPart
end

local function buildTargetResponse(targetPart)
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    local originPos = myRoot and myRoot.Position or (targetPart.Position - Vector3.new(0, 0, 5))
    local delta = targetPart.Position - originPos
    local dir
    if delta.Magnitude > 1e-4 then
        dir = delta.Unit
    else
        dir = Vector3.new(0, 0, -1)
    end
    local hitCFrame = CFrame.lookAt(targetPart.Position, targetPart.Position + dir)
    return targetPart, hitCFrame, dir
end

local function hookRemoteFunction(remoteFunc)
    if not remoteFunc then return end
    if originalOnClientInvoke[remoteFunc] then return end
    if not getCallbackFn then return end

    local deadline = os.clock() + 5
    local origCallback = nil
    while enabled and remoteFunc.Parent and os.clock() < deadline do
        local ok, cb = pcall(getCallbackFn, remoteFunc, "OnClientInvoke")
        if ok and type(cb) == "function" then
            origCallback = cb
            break
        end
        task.wait(0.05)
    end

    if not enabled or not remoteFunc.Parent or type(origCallback) ~= "function" then
        return
    end

    originalOnClientInvoke[remoteFunc] = origCallback

    remoteFunc.OnClientInvoke = function(action, params)
        if enabled and action == "ReturnMouseTarget" then
            if not gHeld then
                return origCallback(action, params)
            end

            local session = activeSession
            if session and (os.clock() - session.startTime) <= CONFIG.SessionTimeout then
                local now = os.clock()
                if not session.firstArrive then
                    session.firstArrive = now
                end
                session.seq = session.seq + 1
                local seq = session.seq

                local releaseAt = session.firstArrive + CONFIG.GatherWindow + (seq - 1) * CONFIG.StaggerInterval
                local waitTime = math.min(releaseAt - now, CONFIG.MaxHoldPerCall)
                if waitTime > 0 then
                    local endTime = now + waitTime
                    while os.clock() < endTime and enabled and gHeld do
                        task.wait(0.05)
                    end
                end

                if not enabled or not gHeld then
                    return origCallback(action, params)
                end

                if CONFIG.AutoTargetEnabled then
                    local tModel, tPart = session.targetModel, session.targetPart
                    if not (tModel and tPart and tPart.Parent and isAliveTarget(tModel)) then
                        tModel, tPart = findBestTarget()
                        session.targetModel = tModel
                        session.targetPart = tPart
                    end
                    if tPart and tPart.Parent then
                        return buildTargetResponse(tPart)
                    end
                end
            elseif CONFIG.AutoTargetEnabled then
                local _, tPart = findBestTarget()
                if tPart then
                    return buildTargetResponse(tPart)
                end
            end
        end

        return origCallback(action, params)
    end
end

local function onCharacterAdded(character)
    if not character then return end
    cachedCharacter = character
    cachedRemoteEvent = character:WaitForChild("RemoteEvent", 5)
    cachedRemoteFunction = character:WaitForChild("RemoteFunction", 5)

    if cachedRemoteFunction then
        task.spawn(hookRemoteFunction, cachedRemoteFunction)
    end

    if invisibleActive then
        task.defer(function()
            invisibleActive = false
            Pride.BeachBoy.ToggleInvisible()
        end)
    end
end

local function startBurst()
    if burstInProgress then return end
    if not enabled or not CONFIG.BurstEnabled then return end
    if not gHeld then return end

    local now = os.clock()
    if (now - lastBurstTime) < CONFIG.BurstCooldown then return end

    local char = LocalPlayer.Character
    if char and char ~= cachedCharacter then
        onCharacterAdded(char)
    end

    local remoteEvent = cachedRemoteEvent
    if not remoteEvent or not remoteEvent.Parent then return end

    local targetModel, targetPart = findBestTarget()
    if not targetPart then return end

    lastBurstTime = now
    sessionCounter = sessionCounter + 1

    local totalCalls = math.max(1, CONFIG.BurstCalls)

    activeSession = {
        id = sessionCounter,
        startTime = now,
        firstArrive = nil,
        seq = 0,
        targetModel = targetModel,
        targetPart = targetPart,
    }

    local payloadBegin = {
        Input = getAbilityKey(),
        HoldW = _G.HoldW,
        Hold_daS = _G.HoldS,
    }

    burstInProgress = true
    for i = 1, totalCalls do
        if not gHeld or not enabled then break end
        remoteEvent:FireServer("InputBegan", payloadBegin)
        if i % 50 == 0 then
            task.wait()
        end
    end
    burstInProgress = false

    task.defer(function()
        if enabled and remoteEvent.Parent then
            remoteEvent:FireServer("InputEnded", {
                Input = getAbilityKey(),
                HoldW = _G.HoldW,
                Hold_daS = _G.HoldS,
            })
        end
    end)
end

local function setNoClip(state)
    local char = LocalPlayer.Character
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            pcall(function() d.CanCollide = not state end)
        end
    end
end

local function installInvisibleHooks(animator)
    if not hookmetamethod or not newcclosure or not checkcaller then return end
    if invisibleLoadHook then return end
    pcall(function()
        local orig
        orig = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "LoadAnimation" and self == animator and not checkcaller() then
                local args = {...}
                local anim = args[1]
                if invisibleActive then
                    if anim and anim.AnimationId == CONFIG.InvisibleAnimationId then
                        return orig(self, ...)
                    else
                        return nil
                    end
                end
            end
            return orig(self, ...)
        end))
        invisibleLoadHook = orig
    end)
end

local function removeInvisibleHooks()
    if invisibleLoadHook and hookmetamethod then
        pcall(function() hookmetamethod(game, "__namecall", invisibleLoadHook) end)
    end
    invisibleLoadHook = nil
end

local function ensureInvisibleTrack()
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    invisibleAnimator = animator

    if invisibleTrack then
        pcall(function()
            if invisibleTrack.IsPlaying then invisibleTrack:Stop(0) end
        end)
        invisibleTrack = nil
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = CONFIG.InvisibleAnimationId

    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if not ok or not track then return end

    track.Looped = false
    track.Priority = Enum.AnimationPriority.Action4

    local okPlay = pcall(function() track:Play(0) end)
    if not okPlay then return end

    task.wait()

    if track.Length > 0 then
        track.TimePosition = math.min(CONFIG.InvisibleStartTime, track.Length)
    end

    invisibleTrack = track
end

function Pride.BeachBoy.ToggleInvisible()
    if invisibleActive then
        invisibleActive = false

        if invisibleSteppedConn then
            pcall(function() invisibleSteppedConn:Disconnect() end)
            invisibleSteppedConn = nil
        end

        if invisibleTrack then
            pcall(function()
                if invisibleTrack.IsPlaying then invisibleTrack:Stop(0) end
            end)
            invisibleTrack = nil
        end

        setNoClip(false)
        removeInvisibleHooks()
        invisibleAnimator = nil
    else
        invisibleActive = true

        local char = LocalPlayer.Character
        if not char then return end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if not humanoid then return end
        local animator = humanoid:FindFirstChildOfClass("Animator")
        if not animator then
            animator = Instance.new("Animator")
            animator.Parent = humanoid
        end
        invisibleAnimator = animator

        setNoClip(true)
        installInvisibleHooks(animator)
        ensureInvisibleTrack()

        invisibleSteppedConn = RunService.Stepped:Connect(function()
            if not invisibleActive then return end
            if not invisibleTrack or not invisibleTrack.IsPlaying then
                ensureInvisibleTrack()
            end

            if invisibleTrack and invisibleTrack.Length > 0 then
                local tp = invisibleTrack.TimePosition
                if tp < CONFIG.InvisibleStartTime then
                    pcall(function() invisibleTrack.TimePosition = CONFIG.InvisibleStartTime end)
                end
            end

            if invisibleAnimator and invisibleTrack then
                local ok, tracks = pcall(function() return invisibleAnimator:GetPlayingAnimationTracks() end)
                if ok and tracks then
                    for _, t in ipairs(tracks) do
                        if t ~= invisibleTrack then
                            pcall(function() t:Stop(0) end)
                        end
                    end
                end
            end

            setNoClip(true)
        end)
    end
end

function Pride.BeachBoy.IsInvisible()
    return invisibleActive
end

function Pride.BeachBoy.Start()
    if enabled then return end
    enabled = true

    table.insert(connections, UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not enabled then return end
        if input.KeyCode == getTriggerKey() then
            if not gHeld then
                gHeld = true
                task.spawn(startBurst)
            end
        end
    end))

    table.insert(connections, UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == getTriggerKey() then
            gHeld = false
            activeSession = nil
            burstInProgress = false
        end
    end))

    if LocalPlayer.Character then
        onCharacterAdded(LocalPlayer.Character)
    end
    table.insert(connections, LocalPlayer.CharacterAdded:Connect(onCharacterAdded))

    if targetBox then
        table.insert(connections, RunService.RenderStepped:Connect(function()
            if not enabled then
                if targetBox.Visible then targetBox.Visible = false end
                return
            end
            local _, nearestPart = findBestTarget()
            if nearestPart then
                local model = nearestPart.Parent
                local head = model and model:FindFirstChild("Head")
                local anchor = head or nearestPart
                local pos = anchor.Position + Vector3.new(0, 2.5, 0)
                local screenPos, onScreen = Workspace.CurrentCamera:WorldToViewportPoint(pos)
                if onScreen then
                    targetBox.Visible = true
                    targetBox.Position = Vector2.new(screenPos.X - 27.5, screenPos.Y - 27.5)
                else
                    targetBox.Visible = false
                end
            else
                targetBox.Visible = false
            end
        end))
    end

    if Pride.Notify then Pride.Notify("BeachBoy", "Enabled", 2) end
end

function Pride.BeachBoy.Stop()
    if not enabled then return end
    enabled = false
    gHeld = false
    burstInProgress = false
    activeSession = nil

    if invisibleActive then
        Pride.BeachBoy.ToggleInvisible()
    end

    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    connections = {}

    for rf, orig in pairs(originalOnClientInvoke) do
        if rf and rf.Parent then
            pcall(function() rf.OnClientInvoke = orig end)
        end
    end
    originalOnClientInvoke = {}

    if targetBox then
        pcall(function() targetBox.Visible = false end)
    end

    if Pride.Notify then Pride.Notify("BeachBoy", "Disabled", 2) end
end

function Pride.BeachBoy.IsEnabled()
    return enabled
end

function Pride.BeachBoy.SetTriggerKey(k)
    if type(k) ~= "string" then return end
    CONFIG.TriggerKeyName = k:upper()
    if Pride.Config then Pride.Config.BeachBoy_TriggerKey = CONFIG.TriggerKeyName end
    if Pride.SaveConfig then pcall(Pride.SaveConfig) end
end

function Pride.BeachBoy.SetAbilityKey(k)
    if type(k) ~= "string" then return end
    CONFIG.AbilityKeyName = k:upper()
    if Pride.Config then Pride.Config.BeachBoy_AbilityKey = CONFIG.AbilityKeyName end
    if Pride.SaveConfig then pcall(Pride.SaveConfig) end
end

function Pride.BeachBoy.SetBurstCalls(n)
    CONFIG.BurstCalls = math.clamp(tonumber(n) or 1000, 1, 5000)
    if Pride.Config then Pride.Config.BeachBoy_BurstCalls = CONFIG.BurstCalls end
    if Pride.SaveConfig then pcall(Pride.SaveConfig) end
end

function Pride.BeachBoy.SetBurstCooldown(s)
    CONFIG.BurstCooldown = math.clamp(tonumber(s) or 0.15, 0, 5)
    if Pride.Config then Pride.Config.BeachBoy_BurstCooldown = CONFIG.BurstCooldown end
    if Pride.SaveConfig then pcall(Pride.SaveConfig) end
end

function Pride.BeachBoy.SetAutoTarget(b)
    CONFIG.AutoTargetEnabled = b == true
    if Pride.Config then Pride.Config.BeachBoy_AutoTarget = CONFIG.AutoTargetEnabled end
    if Pride.SaveConfig then pcall(Pride.SaveConfig) end
end

function Pride.BeachBoy.GetConfig()
    return {
        TriggerKey = CONFIG.TriggerKeyName,
        AbilityKey = CONFIG.AbilityKeyName,
        BurstCalls = CONFIG.BurstCalls,
        BurstCooldown = CONFIG.BurstCooldown,
        AutoTarget = CONFIG.AutoTargetEnabled,
        Invisible = invisibleActive,
    }
end

function Pride.BeachBoy.Cleanup()
    Pride.BeachBoy.Stop()
end

function Pride.BeachBoy.Build(parentTab)
    if not parentTab then return end
    local section = parentTab:Section({ Title = "Beach Boy Exploit" })

    section:Toggle({
        Title = "Enable Beach Boy",
        Value = false,
        Callback = function(v)
            if v then Pride.BeachBoy.Start() else Pride.BeachBoy.Stop() end
        end,
    })

    section:Input({
        Title = "Trigger Key (hold)",
        Value = CONFIG.TriggerKeyName,
        Placeholder = "G",
        Callback = function(v)
            Pride.BeachBoy.SetTriggerKey(v)
        end,
    })

    section:Input({
        Title = "Ability Key",
        Value = CONFIG.AbilityKeyName,
        Placeholder = "E",
        Callback = function(v)
            Pride.BeachBoy.SetAbilityKey(v)
        end,
    })

    section:Slider({
        Title = "Burst Calls",
        Min = 1,
        Max = 5000,
        Step = 10,
        Default = CONFIG.BurstCalls,
        Callback = function(v)
            Pride.BeachBoy.SetBurstCalls(v)
        end,
    })

    section:Slider({
        Title = "Burst Cooldown (s)",
        Min = 0,
        Max = 5,
        Step = 0.05,
        Default = CONFIG.BurstCooldown,
        Callback = function(v)
            Pride.BeachBoy.SetBurstCooldown(v)
        end,
    })

    section:Toggle({
        Title = "Auto Target",
        Value = CONFIG.AutoTargetEnabled,
        Callback = function(v)
            Pride.BeachBoy.SetAutoTarget(v)
        end,
    })

    local invisBtn
    invisBtn = section:Button({
        Title = "Invisible: OFF",
        Callback = function()
            Pride.BeachBoy.ToggleInvisible()
            invisBtn:SetTitle(invisibleActive and "Invisible: ON" or "Invisible: OFF")
        end,
    })
end

return Pride.BeachBoy
