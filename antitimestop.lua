Pride = Pride or {}
Pride.AntiTimeStop = {}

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

local TARGET_ANIM_ID = "4139325504"
local SCAN_INTERVAL = 0.1
local DETECT_DELAY = 1.30
local RETURN_DELAY = 2.00
local LIFT_STUDS = 1000
local SMOOTH_DURATION = 0.25
local SCAN_RADIUS = 500

local enabled = false
local scanThread = nil
local triggerBusy = false
local lockConnection = nil
local lockedPosition = nil
local savedPosition = nil
local smoothConn = nil

function Pride.AntiTimeStop.SetSmooth(state)
    Pride.AntiTimeStop.SmoothTP = state == true
end

Pride.AntiTimeStop.SmoothTP = true

local function getPlayer()
    return Pride.Player or game:GetService("Players").LocalPlayer
end

local function getWorkspace()
    return Pride.Workspace or game:GetService("Workspace")
end

local function getRunService()
    return Pride.RunService or game:GetService("RunService")
end

local function getMyHRP()
    local player = getPlayer()
    local char = player and player.Character
    if not char then return nil end
    return char:FindFirstChild("HumanoidRootPart")
end

local function stopSmooth()
    if smoothConn then
        pcall(function() smoothConn:Disconnect() end)
        smoothConn = nil
    end
end

local function smoothToPosition(targetPos, duration, onDone)
    stopSmooth()
    local hrp = getMyHRP()
    if not hrp then
        if onDone then onDone() end
        return
    end
    local startPos = hrp.Position
    local startTime = tick()
    local RunService = getRunService()
    smoothConn = RunService.Heartbeat:Connect(function()
        local now = tick()
        local t = math.clamp((now - startTime) / duration, 0, 1)
        local currentHrp = getMyHRP()
        if not currentHrp then
            stopSmooth()
            if onDone then onDone() end
            return
        end
        local pos = startPos:Lerp(targetPos, t)
        currentHrp.CFrame = CFrame.new(pos, pos + currentHrp.CFrame.LookVector)
        currentHrp.Velocity = Vector3.zero
        if t >= 1 then
            stopSmooth()
            if onDone then onDone() end
        end
    end)
end

local function lockToPosition(position)
    local RunService = getRunService()
    lockedPosition = position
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
end

local function unlockPosition()
    lockedPosition = nil
    if lockConnection then
        lockConnection:Disconnect()
        lockConnection = nil
    end
end

local function teleportTo(targetPos, onDone)
    if Pride.AntiTimeStop.SmoothTP then
        smoothToPosition(targetPos, SMOOTH_DURATION, onDone)
    else
        lockToPosition(targetPos)
        if onDone then onDone() end
    end
end

local function hasTargetAnim(standMorph)
    local hum = standMorph:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return false end
    local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
    if not ok or not tracks then return false end
    for _, track in ipairs(tracks) do
        local id = ""
        pcall(function()
            if track.Animation then id = tostring(track.Animation.AnimationId) end
        end)
        if id:find(TARGET_ANIM_ID, 1, true) then
            local remaining = (track.Length or 0) - (track.TimePosition or 0)
            if remaining > 0.05 then
                return true
            end
        end
    end
    return false
end

local function scanForTarget()
    local Workspace = getWorkspace()
    local player = getPlayer()
    local living = Workspace:FindFirstChild("Living")
    if not living then return false end
    local myName = player and player.Name or ""
    local myHrp = getMyHRP()
    if not myHrp then return false end
    local myPos = myHrp.Position
    for _, model in ipairs(living:GetChildren()) do
        if model:IsA("Model") and model.Name ~= myName then
            local standMorph = model:FindFirstChild("StandMorph")
            if standMorph and standMorph:IsA("Model") then
                local standHrp = standMorph:FindFirstChild("HumanoidRootPart")
                if standHrp then
                    local dist = (standHrp.Position - myPos).Magnitude
                    if dist <= SCAN_RADIUS then
                        if hasTargetAnim(standMorph) then
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

local function triggerTeleport()
    if triggerBusy then return end
    triggerBusy = true

    local hrp = getMyHRP()
    if not hrp then
        triggerBusy = false
        return
    end
    savedPosition = hrp.Position

    task.delay(DETECT_DELAY, function()
        if not enabled then
            triggerBusy = false
            return
        end
        local currentHrp = getMyHRP()
        if not currentHrp then
            triggerBusy = false
            return
        end
        local liftPos = savedPosition + Vector3.new(0, LIFT_STUDS, 0)
        teleportTo(liftPos, function()
            task.delay(RETURN_DELAY, function()
                if not enabled then
                    stopSmooth()
                    unlockPosition()
                    triggerBusy = false
                    return
                end
                if savedPosition then
                    teleportTo(savedPosition, function()
                        task.delay(0.15, function()
                            stopSmooth()
                            unlockPosition()
                            savedPosition = nil
                            triggerBusy = false
                        end)
                    end)
                else
                    stopSmooth()
                    unlockPosition()
                    triggerBusy = false
                end
            end)
        end)
    end)
end

local function scanLoop()
    while enabled do
        task.wait(SCAN_INTERVAL)
        if enabled and not triggerBusy then
            local detected = false
            pcall(function() detected = scanForTarget() end)
            if detected then
                triggerTeleport()
            end
        end
    end
end

function Pride.AntiTimeStop.Start()
    if enabled then return end
    enabled = true
    triggerBusy = false
    scanThread = task.spawn(scanLoop)
    if Pride.Notify then Pride.Notify("AntiTimeStop", "Enabled", 2) end
end

function Pride.AntiTimeStop.Stop()
    if not enabled then return end
    enabled = false
    stopSmooth()
    unlockPosition()
    savedPosition = nil
    triggerBusy = false
    if scanThread then
        pcall(function() task.cancel(scanThread) end)
        scanThread = nil
    end
    if Pride.Notify then Pride.Notify("AntiTimeStop", "Disabled", 2) end
end

function Pride.AntiTimeStop.IsEnabled()
    return enabled
end

function Pride.AntiTimeStop.Cleanup()
    Pride.AntiTimeStop.Stop()
end

return Pride.AntiTimeStop
