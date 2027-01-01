-- Pride Hub init.lua — финальная версия
if _G.PrideHubUnload then
    pcall(_G.PrideHubUnload)
    _G.PrideHubUnload = nil
end
if _G.PrideWindow then
    pcall(function() _G.PrideWindow:Destroy() end)
    _G.PrideWindow = nil
end
if _G.PrideGui then
    pcall(function() _G.PrideGui:Destroy() end)
    _G.PrideGui = nil
end
if _G.VoidYBAFarm then
    pcall(function()
        if _G.VoidYBAFarm.cleanup then _G.VoidYBAFarm.cleanup() end
    end)
    _G.VoidYBAFarm = nil
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")
local CoreGui = game:GetService("CoreGui")
local Stats = game:GetService("Stats")
local Drawing = Drawing or {}

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

local BASE_URL = "https://raw.githubusercontent.com/VoidYBA/repozitoriy2/main/"

if game.PlaceId ~= 2809202155 then
    warn("[Pride Hub] Warning! You are injecting into a non-YBA game.")
end

local config = {
    Key = "C",
    AutoBlock_NPC = true,
    HideGuiKey = "K",
    FlyKey = "Z",
    Cooldown = 1.5,
    Enabled = false,
    RequireGloves = false,
    IdleEnabled = false,
    IdleTime = 3,
    IdleAnimId = "rbxassetid://104415085160740",
    SP_T_Enabled = false,
    OldSP_Enabled = false,
    OldBoxing_Enabled = false,
    Fly_Enabled = false,
    Fly_Speed = 0.5,
    Fly_NoClip = true,
    Invis_Enabled = false,
    SyncStand_Enabled = false,
    ESP_Enabled = false,
    ESP_ShowHP = true,
    ESP_ShowStand = true,
    ESP_ShowSpec = true,
    ESP_Chams = false,
    ESP_ChamsOutline = true,
    ESP_StunnedIndicator = true,
    ESP_Skeleton = false,
    HideNick_Enabled = false,
    HideNick_Text = "Pride Hub",
    Watermark_Enabled = true,
    AutoBarrage_Enabled = false,
    AutoBarrage_Dist = 3,
    AutoBarrage_Ping = 15,
    AutoBarrage_Time = 2,
    AutoBarrage_AutoAim = true,
    FOV_Enabled = false,
    AutoBlock_IgnoreFriends = false,
    AutoBlock_PingComp = false,
    AutoBlock_HoldMs = 500,
    FOV_Value = 70,
    AspectRatio_Enabled = false,
    AspectRatio_Value = 0.8,
    OldWater_Enabled = false,
    AutoBlock_Enabled = false,
    Tracker_Enabled = false,
    ItemESP_Enabled = false,
    SkyboxColor = "255, 255, 255",
    SFE_Enabled = false,
    SFE_Spam = false,
    SFE_Targets = {},
    InfJump_Enabled = false,
    LowHpSound_Enabled = false,
    BoostFPS_Enabled = false,
    Aim_Enabled = false,
    Aim_Predict = false,
    Aim_Bind = false,
    Aim_Mode = "Default",
    Aim_Key = "Q",
    Aim_Part = "HumanoidRootPart",
    SkinChanger_Enabled = true,
    SelfChams_Enabled = false,
    SelfChams_Color = "255, 0, 0",
    Trail_Enabled = false,
    Trail_Type = "Cosmic",
    Skybox_Preset = "None",
    FunnyRun_Enabled = false,
    AntiTimeStop_Enabled = false,
    BeachBoy_TriggerKey = "G",
    BeachBoy_AbilityKey = "E",
    BeachBoy_BurstCalls = 1000,
    BeachBoy_BurstCooldown = 0.15,
    BeachBoy_AutoTarget = true,
    BeachBoy_APTargets = {},
    BeachBoy_APEnabled = false,
}

local configPath = "PrideHub_V13_Config.json"

local function normalizeKey(k)
    if type(k) ~= "string" then return nil end
    k = k:gsub("%s+", "")
    if #k == 0 then return nil end
    return k:sub(1,1):upper() .. k:sub(2):lower()
end

local function saveConfig()
    if writefile then
        pcall(function()
            local toSave = {}
            for k, v in pairs(config) do
                if k ~= "SFE_Targets" then toSave[k] = v end
            end
            writefile(configPath, HttpService:JSONEncode(toSave))
        end)
    end
end

local function loadConfig()
    if isfile and isfile(configPath) then
        pcall(function()
            local decoded = HttpService:JSONDecode(readfile(configPath))
            for k, v in pairs(decoded) do
                if config[k] ~= nil then config[k] = v end
            end
            if config.FlyKey then config.FlyKey = normalizeKey(config.FlyKey) or "Z" end
            if config.Key then config.Key = normalizeKey(config.Key) or "C" end
            if config.HideGuiKey then config.HideGuiKey = normalizeKey(config.HideGuiKey) or "K" end
            if config.Aim_Key then config.Aim_Key = normalizeKey(config.Aim_Key) or "Q" end
        end)
    end
end
loadConfig()

local friendsList = {}
local friendsLoaded = false
local ignoreFriends = config.AutoBlock_IgnoreFriends or false

local function loadFriendsList()
    if friendsLoaded then return end
    task.spawn(function()
        pcall(function()
            local success, pages = pcall(function() return Players:GetFriendsAsync(player.UserId) end)
            if success and pages then
                while true do
                    for _, friend in ipairs(pages:GetCurrentPage()) do
                        friendsList[friend.Id] = true
                    end
                    if pages.IsFinished then break end
                    pages:AdvanceToNextPageAsync()
                end
            end
            friendsLoaded = true
        end)
    end)
end

if ignoreFriends and not friendsLoaded then loadFriendsList() end

local OldSP_StandAnimId = "rbxassetid://16093054803"
local OldSP_UserAnimId = "rbxassetid://16086513191"
local InvisAnimId = "rbxassetid://7189062263"
local SP_T_KEY = "T"
local DEFAULT_WALKSPEED = 16
local DEFAULT_JUMPPOWER = 50
local currentWeatherIndex = 1
local weatherValues = {"Sunny", "Rainy", "Foggy", "Snowy"}
local originalFOV = camera.FieldOfView
local OldBoxing_AnimId1 = "rbxassetid://11886827025"
local OldBoxing_AnimId2 = "rbxassetid://11886825775"
local OldBoxing_Replacement1 = "rbxassetid://4211804997"
local OldBoxing_Replacement2 = "rbxassetid://4095625816"
local oldBoxingTracks = {}
local lastDashTime = 0
local lastSPTTime = 0
local spTSpinning = false
local shuffleBlockUntil = 0
local oldSPTrack = nil
local oldSPStandTrack = nil
local invisTrack = nil
local idleTrack = nil
local idleTimer = 0
local idlePlaying = false
local connections = {}
local originalAutoRotate = true
local skyboxOriginalColor = nil
local infJumpConn = nil
local aspectConn = nil
local lowHpSoundPlayed = false
local trackers = {}
local itemESPObjects = {}
local aimActive = false
local aimTarget = nil
local originalAimCFrame = nil
local noclipEnabled = false
local noclipConnection = nil
local selfChamsConn = nil
local standPilotFogConn = nil
local standPilotFogActive = false
local trailConn = nil
local funnyRunConn = nil
local skyboxPreset = nil

local function getStandMorph()
    local living = Workspace:FindFirstChild("Living")
    if not living then return nil end
    local livingPlayer = living:FindFirstChild(player.Name)
    if not livingPlayer then return nil end
    return livingPlayer:FindFirstChild("StandMorph")
end

local function hasBoxingGloves()
    local character = player.Character
    if not character then return false end
    for _, tool in ipairs(character:GetChildren()) do
        if tool:IsA("Tool") then
            local name = tostring(tool.Name):lower()
            if name:find("boxing") or name:find("glove") then return true end
        end
    end
    return false
end

-- ===== Shuffle CD Card =====
local ShuffleCDGui = nil
local ShuffleCDCard = nil
local ShuffleCDTween = nil
local ShuffleCDPosConn = nil
local ShuffleCDToken = 0
local ShuffleCDActive = false

local function getHUD()
    local pg = player:FindFirstChild("PlayerGui")
    if not pg then return nil end
    return pg:FindFirstChild("HUD")
end

local function getHighestCooldownY()
    local hud = getHUD()
    if not hud then return math.huge end
    local cooldowns = hud:FindFirstChild("Cooldowns")
    if not cooldowns then return math.huge end
    local frame = cooldowns:FindFirstChild("Frame")
    if not frame then return math.huge end
    local highestY = math.huge
    for _, object in ipairs(frame:GetDescendants()) do
        if object:IsA("TextLabel") and object.Name == "SkillName" and object.Visible and object.Text ~= "CRACKED SHUFFLE" then
            local root = object
            while root.Parent and root.Parent ~= frame do
                root = root.Parent
            end
            if root.Parent == frame and root:IsA("GuiObject") and root.Visible then
                local y = root.AbsolutePosition.Y
                if y < highestY then highestY = y end
            end
        end
    end
    return highestY
end

local function updateShuffleCDPosition()
    if not ShuffleCDCard then return end
    local hud = getHUD()
    if not hud then return end
    local cooldowns = hud:FindFirstChild("Cooldowns")
    if not cooldowns then return end
    local template = cooldowns:FindFirstChild("Template")
    if not template then return end
    local highestY = getHighestCooldownY()
    if highestY == math.huge then
        ShuffleCDCard.Position = template.Position
        return
    end
    local targetY = highestY - 26.32
    ShuffleCDCard.Position = UDim2.fromOffset(template.AbsolutePosition.X, targetY)
end

local function createShuffleCD()
    ShuffleCDActive = true
    ShuffleCDToken = ShuffleCDToken + 1
    local token = ShuffleCDToken

    if ShuffleCDTween then ShuffleCDTween:Cancel() ShuffleCDTween = nil end
    if ShuffleCDCard then ShuffleCDCard:Destroy() ShuffleCDCard = nil end

    local hud = getHUD()
    if not hud then return end
    local cooldowns = hud:FindFirstChild("Cooldowns")
    if not cooldowns then return end
    local template = cooldowns:FindFirstChild("Template")
    if not template then return end

    if not ShuffleCDGui then
        ShuffleCDGui = Instance.new("ScreenGui")
        ShuffleCDGui.Name = "ShuffleCDGui"
        ShuffleCDGui.IgnoreGuiInset = true
        ShuffleCDGui.ResetOnSpawn = false
        ShuffleCDGui.DisplayOrder = hud.DisplayOrder + 1
        ShuffleCDGui.Parent = player:WaitForChild("PlayerGui")
    end

    local card = template:Clone()
    card.Name = "Shuffle_CD"
    card.Visible = true
    card.Parent = ShuffleCDGui
    ShuffleCDCard = card

    local skillName = card:FindFirstChild("SkillName")
    local cooldownText = card:FindFirstChild("CooldownText")
    local indicatorFrame = card:FindFirstChild("IndicatorFrame")
    local indicator = indicatorFrame and indicatorFrame:FindFirstChild("Indicator")

    local cd = math.max(0.1, tonumber(config.Cooldown) or 1.5)

    if skillName then skillName.Text = "MOVE STACKING SHUFFLE" end
    if cooldownText then cooldownText.Text = tostring(math.ceil(cd)) end

    card.Size = template.Size
    card.AnchorPoint = template.AnchorPoint
    updateShuffleCDPosition()

    if indicator then
        indicator.Size = UDim2.new(1, 0, 1, 0)
        ShuffleCDTween = TweenService:Create(indicator, TweenInfo.new(cd, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 1, 0) })
        ShuffleCDTween:Play()
    end

    if ShuffleCDPosConn then ShuffleCDPosConn:Disconnect() end
    ShuffleCDPosConn = RunService.RenderStepped:Connect(updateShuffleCDPosition)

    task.spawn(function()
        local startTime = os.clock()
        local lastSecond = math.ceil(cd)
        while os.clock() - startTime < cd do
            if token ~= ShuffleCDToken then return end
            local remaining = math.max(0, math.ceil(cd - (os.clock() - startTime)))
            if remaining ~= lastSecond then
                lastSecond = remaining
                if cooldownText then cooldownText.Text = tostring(remaining) end
            end
            task.wait(0.05)
        end
        if token == ShuffleCDToken then
            if ShuffleCDTween then ShuffleCDTween:Cancel() ShuffleCDTween = nil end
            if ShuffleCDPosConn then ShuffleCDPosConn:Disconnect() ShuffleCDPosConn = nil end
            if ShuffleCDCard then ShuffleCDCard:Destroy() ShuffleCDCard = nil end
            ShuffleCDActive = false
        end
    end)
end

local function doShuffle()
    if tick() - lastDashTime < config.Cooldown then return end
    if config.RequireGloves and not hasBoxingGloves() then return end
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    lastDashTime = tick()
    shuffleBlockUntil = tick() + 0.15
    if _G.PrideCreateCooldown then
        _G.PrideCreateCooldown("Cracked Shuffle", config.Cooldown, config.Cooldown, false)
    end
    pcall(function()
        firesignal(ReplicatedStorage.ClientFX.OnClientEvent,
            "Boxing Shuffle",
            {
                Windup_Speed = 1,
                ExtraDashPower = 1.5,
                Windup_Duration = 0.3,
                Origin = hrp
            }
        )
    end)
    createShuffleCD()
end


local function doSpin()
    if not config.SP_T_Enabled then return end
    if spTSpinning then return end
    local hud = player.PlayerGui:FindFirstChild("HUD")
    if hud and hud:FindFirstChild("Cooldowns") and hud.Cooldowns:FindFirstChild("Frame") then
        local sfCD = hud.Cooldowns.Frame:FindFirstChild("STAR FINGER")
        if sfCD then
            local cdVal = sfCD:FindFirstChild("Cooldown")
            if cdVal and cdVal.Value > 0 then return end
        end
    end
    local character = player.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not hrp or not humanoid then return end
    spTSpinning = true
    lastSPTTime = tick()
    local originalAutoRotate = humanoid.AutoRotate
    humanoid.AutoRotate = false
    local startTime = tick()
    local spinConn
    spinConn = RunService.Heartbeat:Connect(function()
        if tick() - startTime >= 1.2 then
            spinConn:Disconnect()
            spTSpinning = false
            if humanoid and humanoid.Parent then humanoid.AutoRotate = originalAutoRotate end
            return
        end
        local hrpNow = character:FindFirstChild("HumanoidRootPart")
        if not hrpNow then spinConn:Disconnect() return end
        local pos = hrpNow.Position
        local currentYaw = math.atan2(-hrpNow.CFrame.LookVector.X, -hrpNow.CFrame.LookVector.Z)
        hrpNow.CFrame = CFrame.new(pos) * CFrame.Angles(0, currentYaw + math.rad(150), 0)
    end)
    table.insert(connections, spinConn)
end

local FlyState = { Keys = {W = 0, A = 0, S = 0, D = 0}, Connections = {} }
local KeyInfo = {
    W = {Operator = "+", Direction = "LookVector"},
    A = {Operator = "-", Direction = "RightVector"},
    S = {Operator = "-", Direction = "LookVector"},
    D = {Operator = "+", Direction = "RightVector"},
}

local function getCharacter() return player.Character or player.CharacterAdded:Wait() end
local function getHRP() local ch = getCharacter() return ch and ch:FindFirstChild("HumanoidRootPart") end
local function getHumanoid() local ch = getCharacter() return ch and ch:FindFirstChildWhichIsA("Humanoid") end
local function getHorse() return Workspace:FindFirstChild(player.Name .. "'s Horse") end
local function getMass(model) local mass = 0 for _, v in pairs(model:GetDescendants()) do if v:IsA("BasePart") then mass = mass + v:GetMass() end end return mass end
local function mathOp(op, a, b) if op == "-" then return a - b elseif op == "+" then return a + b end end

local function clearFlyConnections()
    for _, c in pairs(FlyState.Connections) do pcall(function() c:Disconnect() end) end
    FlyState.Connections = {}
end

local function enableFlyNoClip()
    local ch = player.Character
    if not ch then return end
    FlyState.NoClipConnection = RunService.Stepped:Connect(function()
        local char = player.Character
        if not char then return end
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = false end
        end
    end)
end

local function disableFlyNoClip()
    if FlyState.NoClipConnection then
        pcall(function() FlyState.NoClipConnection:Disconnect() end)
        FlyState.NoClipConnection = nil
    end
    local char = player.Character
    if char then
        for _, v in pairs(char:GetDescendants()) do
            if v:IsA("BasePart") then v.CanCollide = true end
        end
    end
end

local function enableFly()
    if FlyState.Enabled then return end
    FlyState.Enabled = true
    local hum = getHumanoid()
    if hum then
        FlyState.OriginalWalkSpeed = hum.WalkSpeed
        FlyState.OriginalJumpPower = hum.JumpPower
        FlyState.OriginalUseJumpPower = hum.UseJumpPower
    end
    for key in pairs(FlyState.Keys) do
        if UserInputService:IsKeyDown(Enum.KeyCode[key]) then FlyState.Keys[key] = 1 end
    end
    table.insert(FlyState.Connections, UserInputService.InputBegan:Connect(function(key, typing)
        if typing then return end
        local name = key.KeyCode.Name
        if FlyState.Keys[name] ~= nil then FlyState.Keys[name] = 1 end
    end))
    table.insert(FlyState.Connections, UserInputService.InputEnded:Connect(function(key, typing)
        if typing then return end
        local name = key.KeyCode.Name
        if FlyState.Keys[name] ~= nil then FlyState.Keys[name] = 0 end
    end))
    if config.Fly_NoClip then enableFlyNoClip() end
    table.insert(FlyState.Connections, RunService.RenderStepped:Connect(function()
        if not FlyState.Enabled then return end
        local char = player.Character
        local hum = getHumanoid()
        local hrp = getHRP()
        if not char or not hum or not hrp then return end
        local horse = getHorse()
        local onHorse = horse and horse:FindFirstChild("Seat") and horse.Seat.Occupant == hum
        if not onHorse then
            hum.WalkSpeed = 0
            hum.JumpPower = 0
            hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + Workspace.CurrentCamera.CFrame.LookVector)
            local mass = getMass(char)
            local velocity = Vector3.new(0, mass / Workspace.Gravity, 0)
            for key, pressed in pairs(FlyState.Keys) do
                if pressed ~= 0 then
                    velocity = mathOp(KeyInfo[key].Operator, velocity, hrp.CFrame[KeyInfo[key].Direction] * (config.Fly_Speed * 25) * mass)
                end
            end
            hrp.Velocity = velocity
        else
            local horseHum = horse:FindFirstChildWhichIsA("Humanoid")
            local primary = horse.PrimaryPart
            if horseHum then horseHum.WalkSpeed = 0 horseHum.JumpPower = 0 end
            local speedVal = horse:FindFirstChild("Speed")
            if speedVal then speedVal.Value = 0 end
            if primary then
                primary.CFrame = CFrame.new(primary.Position, primary.Position + Workspace.CurrentCamera.CFrame.LookVector)
                local mass = getMass(horse)
                local velocity = Vector3.new(0, mass / Workspace.Gravity, 0)
                for key, pressed in pairs(FlyState.Keys) do
                    if pressed ~= 0 then
                        velocity = mathOp(KeyInfo[key].Operator, velocity, primary.CFrame[KeyInfo[key].Direction] * (config.Fly_Speed * 25) * mass)
                    end
                end
                primary.Velocity = velocity
            end
        end
    end))
end

local function disableFly()
    if not FlyState.Enabled then return end
    FlyState.Enabled = false
    clearFlyConnections()
    disableFlyNoClip()
    local hum = getHumanoid()
    if hum then
        hum.WalkSpeed = FlyState.OriginalWalkSpeed or DEFAULT_WALKSPEED
        hum.JumpPower = FlyState.OriginalJumpPower or DEFAULT_JUMPPOWER
        if FlyState.OriginalUseJumpPower ~= nil then
            hum.UseJumpPower = FlyState.OriginalUseJumpPower
        else
            hum.UseJumpPower = true
        end
    end
end

local function setNoclip(state)
    noclipEnabled = state
    if state then
        if noclipConnection then noclipConnection:Disconnect() end
        noclipConnection = RunService.Stepped:Connect(function()
            if noclipEnabled and player.Character then
                for _, part in pairs(player.Character:GetDescendants()) do
                    if part:IsA("BasePart") then part.CanCollide = false end
                end
            end
        end)
    else
        if noclipConnection then
            noclipConnection:Disconnect()
            noclipConnection = nil
        end
        if player.Character then
            for _, part in pairs(player.Character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = true end
            end
        end
    end
end

Pride = Pride or {}
Pride.Config = config
Pride.Player = player
Pride.Players = Players
Pride.Workspace = Workspace
Pride.RunService = RunService
Pride.UserInputService = UserInputService
Pride.ReplicatedStorage = ReplicatedStorage
Pride.TweenService = TweenService
Pride.Lighting = Lighting
Pride.VirtualInputManager = VirtualInputManager
Pride.TeleportService = TeleportService
Pride.MarketplaceService = MarketplaceService
Pride.HttpService = HttpService
Pride.CoreGui = CoreGui
Pride.FriendsList = friendsList
Pride.Connections = connections
Pride.Camera = camera
Pride.Drawing = Drawing
Pride.SaveConfig = saveConfig
Pride.LoadConfig = loadConfig
Pride.NormalizeKey = normalizeKey
Pride.GetStandMorph = getStandMorph
Pride.HasBoxingGloves = hasBoxingGloves
Pride.DoShuffle = doShuffle
Pride.DoSpin = doSpin
Pride.EnableFly = enableFly
Pride.DisableFly = disableFly
Pride.GetCharacter = getCharacter
Pride.GetHRP = getHRP
Pride.GetHumanoid = getHumanoid
Pride.GetHorse = getHorse
Pride.GetMass = getMass
Pride.MathOp = mathOp
Pride.IsFriendsLoaded = function() return friendsLoaded end
Pride.LoadFriendsList = loadFriendsList
Pride.SetIgnoreFriends = function(v) ignoreFriends = v config.AutoBlock_IgnoreFriends = v saveConfig() end
Pride.GetIgnoreFriends = function() return ignoreFriends end
Pride.DEFAULT_WALKSPEED = DEFAULT_WALKSPEED
Pride.DEFAULT_JUMPPOWER = DEFAULT_JUMPPOWER
Pride.OldSP_StandAnimId = OldSP_StandAnimId
Pride.OldSP_UserAnimId = OldSP_UserAnimId
Pride.InvisAnimId = InvisAnimId
Pride.SP_T_KEY = SP_T_KEY
Pride.InvisTrack = function() return invisTrack end
Pride.SetInvisTrack = function(t) invisTrack = t end
Pride.IdleTrack = function() return idleTrack end
Pride.SetIdleTrack = function(t) idleTrack = t end
Pride.IdleTimer = function() return idleTimer end
Pride.SetIdleTimer = function(t) idleTimer = t end
Pride.IdlePlaying = function() return idlePlaying end
Pride.SetIdlePlaying = function(v) idlePlaying = v end
Pride.OldSPTrack = function() return oldSPTrack end
Pride.SetOldSPTrack = function(t) oldSPTrack = t end
Pride.OldSPStandTrack = function() return oldSPStandTrack end
Pride.SetOldSPStandTrack = function(t) oldSPStandTrack = t end
Pride.OldBoxingTracks = oldBoxingTracks
Pride.OldBoxing_Replacement1 = OldBoxing_Replacement1
Pride.OldBoxing_Replacement2 = OldBoxing_Replacement2
Pride.OldBoxing_AnimId1 = OldBoxing_AnimId1
Pride.OldBoxing_AnimId2 = OldBoxing_AnimId2
Pride.OriginalFOV = originalFOV
Pride.SkyboxOriginalColor = function() return skyboxOriginalColor end
Pride.SetSkyboxOriginalColor = function(c) skyboxOriginalColor = c end
Pride.AspectConn = function() return aspectConn end
Pride.SetAspectConn = function(c) aspectConn = c end
Pride.InfJumpConn = function() return infJumpConn end
Pride.SetInfJumpConn = function(c) infJumpConn = c end
Pride.Trackers = trackers
Pride.ItemESPObjects = itemESPObjects
Pride.LowHpSoundPlayed = function() return lowHpSoundPlayed end
Pride.SetLowHpSoundPlayed = function(v) lowHpSoundPlayed = v end
Pride.AimActive = function() return aimActive end
Pride.SetAimActive = function(v) aimActive = v end
Pride.AimTarget = function() return aimTarget end
Pride.SetAimTarget = function(v) aimTarget = v end
Pride.OriginalAimCFrame = function() return originalAimCFrame end
Pride.SetOriginalAimCFrame = function(c) originalAimCFrame = c end
Pride.LastDashTime = function() return lastDashTime end
Pride.SetLastDashTime = function(v) lastDashTime = v end
Pride.LastSPTTime = function() return lastSPTTime end
Pride.SetLastSPTTime = function(v) lastSPTTime = v end
Pride.SpTSpinning = function() return spTSpinning end
Pride.SetSpTSpinning = function(v) spTSpinning = v end
Pride.ShuffleBlockUntil = function() return shuffleBlockUntil end
Pride.SetShuffleBlockUntil = function(v) shuffleBlockUntil = v end
Pride.OriginalAutoRotate = function() return originalAutoRotate end
Pride.SetOriginalAutoRotate = function(v) originalAutoRotate = v end
Pride.CurrentWeatherIndex = function() return currentWeatherIndex end
Pride.SetCurrentWeatherIndex = function(v) currentWeatherIndex = v end
Pride.WeatherValues = weatherValues
Pride.FlyState = FlyState
Pride.ClearFlyConnections = clearFlyConnections
Pride.EnableFlyNoClip = enableFlyNoClip
Pride.DisableFlyNoClip = disableFlyNoClip
Pride.SetNoclip = setNoclip

Pride.Utils = {}

Pride.Utils.CountItem = function(name)
    local count = 0
    if player.Backpack then
        for _, tool in ipairs(player.Backpack:GetChildren()) do
            if tool.Name == name then count = count + 1 end
        end
    end
    if player.Character then
        for _, obj in ipairs(player.Character:GetChildren()) do
            if obj:IsA("Tool") and obj.Name == name then count = count + 1 end
        end
    end
    return count
end

Pride.Utils.SELL_ITEMS_DEFAULT = {
    "Gold Coin", "Rokakaka", "Pure Rokakaka", "Mysterious Arrow",
    "Diamond", "Ancient Scroll", "Caesar's Headband", "Stone Mask",
    "Rib Cage of The Saint's Corpse", "Quinton's Glove",
    "Zeppeli's Hat", "Lucky Arrow", "Lucky Stone Mask", "Clackers",
    "Steel Ball", "Dio's Diary"
}

local BaseMaxAmounts = {
    ["Gold Coin"] = 45, ["Rokakaka"] = 25, ["Pure Rokakaka"] = 10,
    ["Mysterious Arrow"] = 25, ["Diamond"] = 30, ["Ancient Scroll"] = 10,
    ["Caesar's Headband"] = 10, ["Stone Mask"] = 10,
    ["Rib Cage of The Saint's Corpse"] = 20, ["Quinton's Glove"] = 10,
    ["Zeppeli's Hat"] = 10, ["Lucky Arrow"] = 10, ["Lucky Stone Mask"] = 10,
    ["Clackers"] = 10, ["Steel Ball"] = 10, ["Dio's Diary"] = 10,
}

Pride.MaxItemAmounts = {}
for k, v in pairs(BaseMaxAmounts) do Pride.MaxItemAmounts[k] = v end

local has2xInventory = false
local GAMEPASS_2X_INVENTORY = 14597778
task.spawn(function()
    pcall(function()
        has2xInventory = MarketplaceService:UserOwnsGamePassAsync(player.UserId, GAMEPASS_2X_INVENTORY)
    end)
    if has2xInventory then
        for k, v in pairs(BaseMaxAmounts) do Pride.MaxItemAmounts[k] = v * 2 end
    end
    Pride.Has2xInventory = has2xInventory
end)
Pride.Has2xInventory = has2xInventory

Pride.Utils.GetMaxAmount = function(name) return Pride.MaxItemAmounts[name] or 0 end
Pride.Utils.IsItemFull = function(name)
    local cap = Pride.MaxItemAmounts[name]
    if not cap then return false end
    return Pride.Utils.CountItem(name) >= cap
end
Pride.Utils.GetItemPosition = function(item)
    if item:IsA("Model") then
        local mesh = item:FindFirstChildWhichIsA("MeshPart", true)
        if mesh then return mesh.Position end
        local primary = item.PrimaryPart
        if primary then return primary.Position end
        for _, d in ipairs(item:GetChildren()) do
            if d:IsA("BasePart") then return d.Position end
        end
    elseif item:IsA("BasePart") then
        return item.Position
    end
    return nil
end
Pride.Utils.GetItemProximityPrompt = function(item)
    if not item then return nil end
    if item:IsA("Model") then
        local mesh = item:FindFirstChildWhichIsA("MeshPart", true)
        if mesh then
            local prox = mesh:FindFirstChildWhichIsA("ProximityPrompt")
            if prox then return prox end
        end
        return item:FindFirstChildWhichIsA("ProximityPrompt", true)
    elseif item:IsA("BasePart") then
        return item:FindFirstChildWhichIsA("ProximityPrompt")
    end
    return nil
end
Pride.Utils.GetItemName = function(item)
    if not item then return "" end
    local prox = Pride.Utils.GetItemProximityPrompt(item)
    if prox and prox.ObjectText and prox.ObjectText ~= "" then return prox.ObjectText end
    return item.Name
end
Pride.Utils.IsItemAvailable = function(item)
    if not item or not item.Parent then return false end
    if item:IsA("Model") then
        for _, d in ipairs(item:GetChildren()) do
            if d:IsA("BasePart") and d.Transparency < 0.95 then return true end
        end
        return false
    elseif item:IsA("BasePart") then
        return item.Transparency < 0.95
    end
    return false
end
Pride.Utils.GetItemFolder = function()
    local spawns = workspace:FindFirstChild("Item_Spawns")
    if not spawns then return nil end
    return spawns:FindFirstChild("Items")
end
Pride.Utils.GetAllItems = function()
    local folder = Pride.Utils.GetItemFolder()
    if not folder then return {} end
    local items = {}
    for _, item in ipairs(folder:GetChildren()) do
        if Pride.Utils.IsItemAvailable(item) then
            local name = Pride.Utils.GetItemName(item)
            if Pride.AutoCollectItems[name] ~= false and not Pride.Utils.IsItemFull(name) then
                local pos = Pride.Utils.GetItemPosition(item)
                if pos then table.insert(items, {item = item, pos = pos, name = name}) end
            end
        end
    end
    return items
end

local AutofarmConfig = {
    FPSCap = 60, RenderDistance = 5, RemoveTrees = false, ServerHop = false,
    TPOffset = 10, TPSpeed = 1.0, TPCooldown = 0.15, AutoSell = false,
    WebhookURL = "", CameraInItem = false, ShowClock = true,
    OptLowGraphics = false, OptDisableShadows = false, OptRemoveParticles = false,
    OptRemoveWeather = false, AutoReconnect = false,
}

local AutoSellItems = {}
local AutoCollectItems = {}
for _, name in ipairs(Pride.Utils.SELL_ITEMS_DEFAULT) do
    AutoSellItems[name] = true
    AutoCollectItems[name] = true
end

Pride.AutoSellItems = AutoSellItems
Pride.AutoCollectItems = AutoCollectItems
Pride.AutoFarmConfig = AutofarmConfig

local AUTOFARM_CONFIG_FILE = "pride_autofarm_config.json"

local function loadAutofarmConfig()
    if isfile and isfile(AUTOFARM_CONFIG_FILE) then
        local ok, data = pcall(function() return HttpService:JSONDecode(readfile(AUTOFARM_CONFIG_FILE)) end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do
                if k ~= "AutoSellItems" and k ~= "AutoCollectItems" then AutofarmConfig[k] = v end
            end
            if type(data.AutoSellItems) == "table" then
                for k, v in pairs(data.AutoSellItems) do AutoSellItems[k] = v end
            end
            if type(data.AutoCollectItems) == "table" then
                for k, v in pairs(data.AutoCollectItems) do AutoCollectItems[k] = v end
            end
        end
    end
end

local function saveAutofarmConfig()
    if writefile then
        local out = {}
        for k, v in pairs(AutofarmConfig) do out[k] = v end
        out.AutoSellItems = AutoSellItems
        out.AutoCollectItems = AutoCollectItems
        pcall(function() writefile(AUTOFARM_CONFIG_FILE, HttpService:JSONEncode(out)) end)
    end
end
loadAutofarmConfig()
Pride.SaveAutofarmConfig = saveAutofarmConfig

local function loadModule(name)
    local url = BASE_URL .. name .. ".lua"
    local ok, res = pcall(function()
        local source = game:HttpGet(url)
        local fn = loadstring(source)
        if not fn then error("compile failed") end
        return fn()
    end)
    if not ok then
        warn("[Pride Hub] Failed to load module: " .. name .. " | " .. tostring(res))
        return nil
    end
    return res
end

local AIRFLOW_LIBRARY_URL = "https://raw.githubusercontent.com/VoidYBA/gulya/refs/heads/main/airflownewrep"
local libraryOk, AirflowLibrary = pcall(function()
    local source = game:HttpGet(AIRFLOW_LIBRARY_URL)
    assert(type(source) == "string" and #source > 0, "empty")
    local chunk, compileError = loadstring(source)
    assert(chunk, compileError or "compile error")
    return chunk()
end)

if not libraryOk or type(AirflowLibrary) ~= "table" then
    warn("[Pride Hub] Could not load the Airflow library: " .. tostring(AirflowLibrary))
    return
end

pcall(function() AirflowLibrary:PreloadIcons() end)

local Window = AirflowLibrary:CreateWindow({
    Name = "Pride Hub",
    Title = "Pride Hub",
    Theme = "NewYear",
    LoadingSubtitle = "script by Profi",
    Icon = "",
    Size = UDim2.fromOffset(800, 600),
    MinSize = Vector2.new(700, 500),
    MaxSize = Vector2.new(1400, 1000),
    ToggleUIKeybind = "RightControl",
    OpenButton = { Title = "Pride Hub", Icon = "" },
    KeepOnScreen = true,
    MaxNotifications = 4,
    Loading = {
        Enabled = true, Duration = 1.1, Title = "Pride Hub",
        Text = "Preparing Pride Hub",
        Steps = { "Loading components", "Building controls", "Ready" },
    },
    ConfigurationSaving = { Enabled = false },
    Parent = game:GetService("CoreGui"),
})
_G.PrideWindow = Window
Pride.Window = Window

Pride.Notify = function(title, content, duration)
    if Window and Window.Notify then
        pcall(function()
            Window:Notify({ Title = title, Content = content, Duration = duration or 3 })
        end)
    end
end

Pride.AutoBlock = loadModule("autoblock")
Pride.ESP = loadModule("esp")
Pride.Barrage = loadModule("barrage")
Pride.SFE = loadModule("sfe")
Pride.AutoFarm = loadModule("autofarm")
Pride.AutoSell = loadModule("autosell")
Pride.AutoBuy = loadModule("autobuy")
Pride.ThreeDOff = loadModule("3doff")
Pride.SkinChanger = loadModule("skinchanger")
Pride.Finishers = loadModule("finishers")
Pride.Emotes = loadModule("emotes")
Pride.StandPilot = loadModule("pilot")
Pride.TeleportSpots = loadModule("teleportspots")
Pride.PlayersTab = loadModule("players")
Pride.AntiTimeStop = loadModule("antitimestop")
if config.AntiTimeStop_Enabled and Pride.AntiTimeStop and Pride.AntiTimeStop.Start then
    pcall(function() Pride.AntiTimeStop.Start() end)
end

Pride.Watermark = loadModule("watermark")
Pride.BeachBoy = loadModule("beachboy")

if Pride.BeachBoy then
    if config.BeachBoy_IgnoreFriends ~= nil then
        pcall(function() Pride.BeachBoy.SetIgnoreFriends(config.BeachBoy_IgnoreFriends) end)
    end
    if type(config.BeachBoy_APTargets) == "table" and #config.BeachBoy_APTargets > 0 then
        pcall(function() Pride.BeachBoy.SetAutoPunishmentTargets(config.BeachBoy_APTargets) end)
    end
    if config.BeachBoy_APEnabled then
        pcall(function() Pride.BeachBoy.SetAutoPunishmentEnabled(true) end)
    end
end

if Pride.ESP then
    if Pride.ESP.Start then pcall(Pride.ESP.Start) end
    if Pride.ESP.Set then pcall(Pride.ESP.Set, config.ESP_Enabled) end
end

if config.Fly_Enabled then
    task.spawn(function()
        task.wait(0.5)
        if not FlyState.Enabled then enableFly() end
    end)
end

local PlayerTab = Window:Tab({ Title = "Player 🏃", Icon = "user" })
local PlayersTab = Window:Tab({ Title = "Players 👥", Icon = "users" })
local ModifiersTab = Window:Tab({ Title = "Modifiers ✨", Icon = "sparkles" })
local VisualsTab = Window:Tab({ Title = "Visuals 👁", Icon = "eye" })
local AutofarmTab = Window:Tab({ Title = "Autofarm 🌾", Icon = "leaf" })
local SkinChangerTab = Window:Tab({ Title = "Skin Changer 🎨", Icon = "palette" })
local TeleportTab = Window:Tab({ Title = "Teleport 🌀", Icon = "map-pin" })
local ExploitsTab = Window:Tab({ Title = "Exploits 💥", Icon = "bolt" })

-- ===== Self Chams =====
local function applySelfChams()
    if selfChamsConn then selfChamsConn:Disconnect() selfChamsConn = nil end
    if not config.SelfChams_Enabled then return end
    local col = config.SelfChams_Color or "255, 0, 0"
    local r, g, b = col:match("(%d+),%s*(%d+),%s*(%d+)")
    local color = Color3.fromRGB(tonumber(r) or 255, tonumber(g) or 0, tonumber(b) or 0)
    selfChamsConn = RunService.RenderStepped:Connect(function()
        local char = player.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Material = Enum.Material.ForceField
                part.Color = color
            end
        end
    end)
end

local function disableSelfChams()
    if selfChamsConn then selfChamsConn:Disconnect() selfChamsConn = nil end
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Material = Enum.Material.Plastic
            part.Color = Color3.fromRGB(255, 255, 255)
        end
    end
end

-- ===== Trail =====
local function applyTrail()
    pcall(function()
        if trailConn then trailConn:Disconnect() trailConn = nil end
        if not config.Trail_Enabled then return end
        local trailType = config.Trail_Type or "Cosmic"
        trailConn = RunService.RenderStepped:Connect(function()
            local char = player.Character
            if not char then return end
            local root = char:FindFirstChild("HumanoidRootPart")
            if not root then return end
            local trail = root:FindFirstChild("PrideTrail")
            if not trail then
                trail = Instance.new("Trail")
                trail.Name = "PrideTrail"
                local a0 = Instance.new("Attachment", root)
                local a1 = Instance.new("Attachment", root)
                a0.Position = Vector3.new(0, 0.5, 0)
                a1.Position = Vector3.new(0, -0.5, 0)
                trail.Attachment0 = a0
                trail.Attachment1 = a1
                trail.Parent = root
            end
            if trailType == "Cosmic" then
                trail.Color = ColorSequence.new(Color3.fromRGB(120, 80, 255), Color3.fromRGB(255, 100, 255))
            elseif trailType == "Rainbow" then
                local t = tick()
                local r = (math.sin(t) + 1) / 2
                local g = (math.sin(t + 2) + 1) / 2
                local b = (math.sin(t + 4) + 1) / 2
                trail.Color = ColorSequence.new(Color3.fromRGB(r*255, g*255, b*255))
            else
                trail.Color = ColorSequence.new(Color3.new(1, 1, 1))
            end
            trail.Transparency = NumberSequence.new(0, 1)
        end)
    end)
end

local function disableTrail()
    pcall(function()
        if trailConn then trailConn:Disconnect() trailConn = nil end
        local char = player.Character
        if char then
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                local trail = root:FindFirstChild("PrideTrail")
                if trail then trail:Destroy() end
            end
        end
    end)
end

-- ===== Sky Preset =====
local function applySkyPreset(preset)
    pcall(function()
        if skyboxPreset then pcall(function() skyboxPreset:Destroy() end) skyboxPreset = nil end
        if preset == "None" then
            Lighting.FogColor = Color3.fromRGB(192, 192, 192)
            Lighting.FogStart = 0
            Lighting.FogEnd = 1000
            Lighting.Ambient = Color3.fromRGB(70, 70, 70)
            return
        end
        local sky = Instance.new("Sky")
        sky.Parent = Lighting
        sky.SkyboxBk = "rbxassetid://159454299"
        sky.SkyboxDn = "rbxassetid://159454296"
        sky.SkyboxFt = "rbxassetid://159454293"
        sky.SkyboxLf = "rbxassetid://159454286"
        sky.SkyboxRt = "rbxassetid://159454300"
        sky.SkyboxUp = "rbxassetid://159454288"
        if preset == "Cosmic" then
            Lighting.FogColor = Color3.fromRGB(40, 20, 80)
            Lighting.FogStart = 0
            Lighting.FogEnd = 500
            Lighting.Ambient = Color3.fromRGB(80, 40, 140)
        elseif preset == "White" then
            Lighting.FogColor = Color3.new(1, 1, 1)
            Lighting.FogStart = 0
            Lighting.FogEnd = 1000
            Lighting.Ambient = Color3.new(1, 1, 1)
        elseif preset == "Red" then
            Lighting.FogColor = Color3.fromRGB(150, 20, 20)
            Lighting.FogStart = 0
            Lighting.FogEnd = 600
            Lighting.Ambient = Color3.fromRGB(150, 20, 20)
        elseif preset == "Dark" then
            Lighting.FogColor = Color3.new(0, 0, 0)
            Lighting.FogStart = 0
            Lighting.FogEnd = 300
            Lighting.Ambient = Color3.new(0, 0, 0)
            Lighting.OutdoorAmbient = Color3.new(0, 0, 0)
        end
        skyboxPreset = sky
    end)
end

-- ===== Autofarm fallback =====
if not Pride.AutoFarm then Pride.AutoFarm = { Start = function() end, Stop = function() end, IsEnabled = function() return false end } end
if not Pride.AutoSell then Pride.AutoSell = { Start = function() end, Stop = function() end } end
if not Pride.AutoBuy then Pride.AutoBuy = { Start = function() end, Stop = function() end } end

-- ===== Player sections =====
local PlayerSection1 = PlayerTab:Section({ Title = "Move Stacking Boxing Shuffle" })
PlayerSection1:Toggle({ Title = "Enable MS Shuffle", Value = config.Enabled, Callback = function(v) config.Enabled = v saveConfig() end })
PlayerSection1:Toggle({ Title = "Require Gloves", Value = config.RequireGloves, Callback = function(v) config.RequireGloves = v saveConfig() end })
PlayerSection1:Slider({ Title = "Cooldown", Min = 0.1, Max = 5, Step = 0.1, Default = config.Cooldown, Callback = function(v) config.Cooldown = v saveConfig() end })
PlayerSection1:Input({ Title = "Shuffle Keybind", Value = config.Key, Placeholder = "Key", Callback = function(v)
    config.Key = normalizeKey(v) or "C"
    saveConfig()
end })

local PlayerSection2 = PlayerTab:Section({ Title = "Fly" })
PlayerSection2:Toggle({ Title = "Enable Fly", Value = config.Fly_Enabled, Callback = function(v)
    config.Fly_Enabled = v
    if v then enableFly() else disableFly() end
    saveConfig()
end })
PlayerSection2:Input({ Title = "Fly Keybind", Value = config.FlyKey, Placeholder = "Key", Callback = function(v)
    config.FlyKey = normalizeKey(v) or "Z"
    saveConfig()
end })
PlayerSection2:Toggle({ Title = "Fly NoClip", Value = config.Fly_NoClip, Callback = function(v) config.Fly_NoClip = v saveConfig() end })
PlayerSection2:Slider({ Title = "Fly Speed", Min = 0.1, Max = 5, Step = 0.1, Default = config.Fly_Speed, Callback = function(v) config.Fly_Speed = v saveConfig() end })

local PlayerSection3 = PlayerTab:Section({ Title = "Instant Jump (No CD)" })
PlayerSection3:Toggle({ Title = "Enable Instant Jump", Value = config.InfJump_Enabled, Callback = function(v)
    config.InfJump_Enabled = v
    if v then
        if infJumpConn then infJumpConn:Disconnect() end
        infJumpConn = RunService.Heartbeat:Connect(function()
            local char = player.Character
            if char and config.InfJump_Enabled then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    hum.UseJumpPower = true
                    hum.JumpPower = 50
                end
            end
        end)
    else
        if infJumpConn then infJumpConn:Disconnect() infJumpConn = nil end
    end
    saveConfig()
end })

local PlayerSection4 = PlayerTab:Section({ Title = "Invisible" })
local INVIS_ANIM_ID = "rbxassetid://7189062263"
local INVIS_START_TIME = 5
local invisEnabled = false
local invisAnimTrack = nil
local invisAnimator = nil
local invisLoadHook = nil
local invisSteppedConn = nil

local function setInvisNoClip(state)
    local char = player.Character
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            pcall(function() d.CanCollide = not state end)
        end
    end
end

local function installInvisHook(animator)
    if not hookmetamethod or not newcclosure or not checkcaller then return end
    if invisLoadHook then return end
    pcall(function()
        local orig
        orig = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "LoadAnimation" and self == animator and not checkcaller() then
                local args = {...}
                local anim = args[1]
                if invisEnabled then
                    if anim and anim.AnimationId == INVIS_ANIM_ID then
                        return orig(self, ...)
                    else
                        return nil
                    end
                end
            end
            return orig(self, ...)
        end))
        invisLoadHook = orig
    end)
end

local function removeInvisHook()
    if invisLoadHook and hookmetamethod then
        pcall(function() hookmetamethod(game, "__namecall", invisLoadHook) end)
    end
    invisLoadHook = nil
end

local function ensureInvisTrack()
    local char = player.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    invisAnimator = animator

    if invisAnimTrack then
        pcall(function()
            if invisAnimTrack.IsPlaying then invisAnimTrack:Stop(0) end
        end)
        invisAnimTrack = nil
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = INVIS_ANIM_ID
    local ok, track = pcall(function() return animator:LoadAnimation(anim) end)
    if not ok or not track then return end

    track.Looped = false
    track.Priority = Enum.AnimationPriority.Action4

    local okPlay = pcall(function() track:Play(0) end)
    if not okPlay then return end

    task.wait()

    if track.Length > 0 then
        track.TimePosition = math.min(INVIS_START_TIME, track.Length)
    end

    invisAnimTrack = track
    if Pride.SetInvisTrack then pcall(Pride.SetInvisTrack, track) end
end

local function stopInvis()
    if not invisEnabled then return end
    invisEnabled = false
    if invisSteppedConn then
        pcall(function() invisSteppedConn:Disconnect() end)
        invisSteppedConn = nil
    end
    if invisAnimTrack then
        pcall(function()
            if invisAnimTrack.IsPlaying then invisAnimTrack:Stop(0) end
        end)
        invisAnimTrack = nil
        if Pride.SetInvisTrack then pcall(Pride.SetInvisTrack, nil) end
    end
    setInvisNoClip(false)
    removeInvisHook()
    invisAnimator = nil
end

local function startInvis()
    if invisEnabled then return end
    invisEnabled = true
    local char = player.Character
    if not char then return end
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not humanoid then return end
    local animator = humanoid:FindFirstChildOfClass("Animator")
    if not animator then
        animator = Instance.new("Animator")
        animator.Parent = humanoid
    end
    invisAnimator = animator

    setInvisNoClip(true)
    installInvisHook(animator)
    ensureInvisTrack()

    invisSteppedConn = RunService.Stepped:Connect(function()
        if not invisEnabled then return end
        if not invisAnimTrack or not invisAnimTrack.IsPlaying then
            ensureInvisTrack()
        end
        if invisAnimTrack and invisAnimTrack.Length > 0 then
            local tp = invisAnimTrack.TimePosition
            if tp < INVIS_START_TIME then
                pcall(function() invisAnimTrack.TimePosition = INVIS_START_TIME end)
            end
        end
        if invisAnimator and invisAnimTrack then
            local ok, tracks = pcall(function() return invisAnimator:GetPlayingAnimationTracks() end)
            if ok and tracks then
                for _, t in ipairs(tracks) do
                    if t ~= invisAnimTrack then
                        pcall(function() t:Stop(0) end)
                    end
                end
            end
        end
        setInvisNoClip(true)
    end)
end

PlayerSection4:Toggle({
    Title = "Enable Invis",
    Value = config.Invis_Enabled,
    Callback = function(v)
        config.Invis_Enabled = v
        if v then startInvis() else stopInvis() end
        saveConfig()
    end,
})

Pride.StopPlayerInvis = function()
    if invisEnabled then stopInvis() end
    config.Invis_Enabled = false
    if Pride.SaveConfig then pcall(Pride.SaveConfig) end
end

local PlayerSectionNoclip = PlayerTab:Section({ Title = "Noclip" })
PlayerSectionNoclip:Toggle({ Title = "Enable Noclip", Value = false, Callback = function(v) setNoclip(v) end })

if Pride.Watermark then Pride.Watermark.Build(VisualsTab) end

local PlayerSection5 = PlayerTab:Section({ Title = "Auto Barrage" })
PlayerSection5:Toggle({ Title = "Enable Auto Barrage", Value = config.AutoBarrage_Enabled, Callback = function(v) config.AutoBarrage_Enabled = v saveConfig() end })
PlayerSection5:Toggle({ Title = "Auto-Aim to Enemy", Value = config.AutoBarrage_AutoAim, Callback = function(v) config.AutoBarrage_AutoAim = v saveConfig() end })
PlayerSection5:Slider({ Title = "Distance (Studs)", Min = 1, Max = 7, Step = 1, Default = config.AutoBarrage_Dist, Callback = function(v) config.AutoBarrage_Dist = v saveConfig() end })
PlayerSection5:Slider({ Title = "Ping/Delay (ms)", Min = 0, Max = 100, Step = 1, Default = config.AutoBarrage_Ping, Callback = function(v) config.AutoBarrage_Ping = v saveConfig() end })
PlayerSection5:Slider({ Title = "Barrage Time (s)", Min = 0, Max = 6, Step = 0.1, Default = config.AutoBarrage_Time, Callback = function(v) config.AutoBarrage_Time = v saveConfig() end })

local PlayerSection6 = PlayerTab:Section({ Title = "Auto Block (F)" })
PlayerSection6:Toggle({ Title = "Enable Auto Block", Value = config.AutoBlock_Enabled, Callback = function(v) config.AutoBlock_Enabled = v saveConfig() end })
PlayerSection6:Toggle({ Title = "Ignore Friends", Value = ignoreFriends, Callback = function(v)
    ignoreFriends = v
    config.AutoBlock_IgnoreFriends = v
    if v and not friendsLoaded then loadFriendsList() end
    saveConfig()
end })
PlayerSection6:Toggle({ Title = "Auto Block on NPC", Value = config.AutoBlock_NPC, Callback = function(v) config.AutoBlock_NPC = v saveConfig() end })
PlayerSection6:Toggle({ Title = "Ping Compensation", Value = config.AutoBlock_PingComp or false, Callback = function(v)
    config.AutoBlock_PingComp = v
    saveConfig()
end })
PlayerSection6:Slider({ Title = "Hold F (ms)", Min = 100, Max = 1500, Step = 50, Default = config.AutoBlock_HoldMs or 500, Callback = function(v)
    if Pride.AutoBlock and Pride.AutoBlock.SetHoldMs then Pride.AutoBlock.SetHoldMs(v) end
    config.AutoBlock_HoldMs = v
    saveConfig()
end })

local PlayerSection8 = PlayerTab:Section({ Title = "Aim" })
PlayerSection8:Toggle({ Title = "Enable Aim", Value = config.Aim_Enabled, Callback = function(v) config.Aim_Enabled = v saveConfig() end })
PlayerSection8:Toggle({ Title = "Aim Bind", Value = config.Aim_Bind, Callback = function(v) config.Aim_Bind = v saveConfig() end })
PlayerSection8:Input({ Title = "Aim Keybind", Value = config.Aim_Key, Placeholder = "Key", Callback = function(v)
    config.Aim_Key = normalizeKey(v) or "Q"
    saveConfig()
end })
PlayerSection8:Toggle({ Title = "Predict", Value = config.Aim_Predict, Callback = function(v) config.Aim_Predict = v saveConfig() end })
PlayerSection8:Dropdown({ Title = "Aim Mode", Values = {"Default", "Silent"}, Default = config.Aim_Mode, Callback = function(v) config.Aim_Mode = v saveConfig() end })
PlayerSection8:Dropdown({ Title = "Aim Part", Values = {"HumanoidRootPart", "Head"}, Default = config.Aim_Part, Callback = function(v) config.Aim_Part = v saveConfig() end })

local PlayerSection7 = PlayerTab:Section({ Title = "Sticky Fingers Exploit" })
PlayerSection7:Toggle({ Title = "Enable SFE", Value = config.SFE_Enabled, Callback = function(v)
    config.SFE_Enabled = v
    if not v and Pride.SFE then Pride.SFE.Clear() end
    if v and Pride.SFE then Pride.SFE.Start() end
    saveConfig()
end })
PlayerSection7:Toggle({ Title = "Auto Spam T, Z, X", Value = config.SFE_Spam, Callback = function(v) config.SFE_Spam = v saveConfig() end })

local sfeSelected = {}
local sfePlayerList = PlayerSection7:Dropdown({
    Title = "Select Players",
    Values = {},
    Multi = true,
    Callback = function(selected)
        if type(selected) == "table" then
            sfeSelected = selected
        elseif type(selected) == "string" then
            sfeSelected = { selected }
        end
        if Pride.SFE then
            Pride.SFE.SetTargets(sfeSelected)
        end
    end,
})

local function refreshSfeDropdown()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then table.insert(names, p.Name) end
    end
    pcall(function() sfePlayerList:Refresh(names, true) end)
end
refreshSfeDropdown()
Players.PlayerAdded:Connect(refreshSfeDropdown)
Players.PlayerRemoving:Connect(function(p)
    if Pride.SFE then Pride.SFE.Targets[p] = nil end
    refreshSfeDropdown()
end)

local UnlockerSection = PlayerTab:Section({ Title = "Unlocker 🔓" })

if Pride.Finishers then
    UnlockerSection:Toggle({ Title = "Enable Finisher System", Value = true, Callback = function(v) Pride.Finishers.SetEnabled(v) end })
    UnlockerSection:Slider({ Title = "Finisher Cooldown (s)", Min = 0, Max = 30, Step = 0.5, Default = 4, Callback = function(v) Pride.Finishers.SetCooldown(v) end })
    UnlockerSection:Button({ Title = "Test Selected Finisher", Callback = function() Pride.Finishers.Test() end })
    local finisherDropdown = UnlockerSection:Dropdown({
        Title = "Selected Finisher", Values = {}, Default = nil,
        Callback = function(v) Pride.Finishers.SetSelected(v) end,
    })
    local function refreshFinishersDropdown()
        local names = Pride.Finishers.FinisherNames
        if #names == 0 then return end
        pcall(function() finisherDropdown:Refresh(names, true) end)
    end
    refreshFinishersDropdown()
end

if Pride.Emotes then
    UnlockerSection:Button({ Title = "Unlock All YBA Emotes", Callback = function() Pride.Emotes.UnlockAll() end })
    UnlockerSection:Button({ Title = "Hook Network (Emotes)", Callback = function() Pride.Emotes.HookNetwork() end })
end

if Pride.StandPilot then
    local StandPilotSection = PlayerTab:Section({ Title = "Stand Pilot" })
    StandPilotSection:Button({ Title = "Toggle Stand", Callback = function() Pride.StandPilot.ToggleStand() end })
    StandPilotSection:Toggle({ Title = "Stand Pilot", Value = false, Callback = function(enabled)
        Pride.StandPilot.SetEnabled(enabled)
        if enabled then
            standPilotFogActive = true
            if not standPilotFogConn then
                standPilotFogConn = RunService.Heartbeat:Connect(function()
                    if standPilotFogActive then
                        Lighting.FogEnd = 100000
                        Lighting.FogStart = 100000
                    end
                end)
            end
        else
            standPilotFogActive = false
            if standPilotFogConn then standPilotFogConn:Disconnect() standPilotFogConn = nil end
            Lighting.FogEnd = 1000
            Lighting.FogStart = 0
        end
    end })
    StandPilotSection:Slider({ Title = "Walk Speed", Min = 1, Max = 100, Step = 1, Default = 16, Callback = function(value) Pride.StandPilot.SetWalkSpeed(value) end })
    StandPilotSection:Slider({ Title = "Run Speed", Min = 1, Max = 150, Step = 1, Default = 44, Callback = function(value) Pride.StandPilot.SetRunSpeed(value) end })
    StandPilotSection:Toggle({ Title = "Inf Pilot Range", Value = false, Callback = function(enabled) Pride.StandPilot.SetInfiniteRange(enabled) end })
end

if Pride.TeleportSpots then
    local tpSection = TeleportTab:Section({ Title = "Teleport Spots" })
    for _, spot in ipairs(Pride.TeleportSpots.GetSpots()) do
        tpSection:Button({
            Title = spot.Name,
            Callback = function() Pride.TeleportSpots.TeleportTo(spot.Name) end,
        })
    end
end

if Pride.BeachBoy then
    pcall(function() Pride.BeachBoy.Build(ExploitsTab) end)
end

local SFEExploitSection = ExploitsTab:Section({ Title = "Sticky Fingers Exploit" })
SFEExploitSection:Toggle({ Title = "Enable SFE", Value = config.SFE_Enabled, Callback = function(v)
    config.SFE_Enabled = v
    if not v and Pride.SFE then Pride.SFE.Clear() end
    if v and Pride.SFE then Pride.SFE.Start() end
    saveConfig()
end })
SFEExploitSection:Toggle({ Title = "Auto Spam T, Z, X", Value = config.SFE_Spam, Callback = function(v) config.SFE_Spam = v saveConfig() end })

local sfeSelected = {}
local sfePlayerList = SFEExploitSection:Dropdown({
    Title = "Select Players",
    Values = {},
    Multi = true,
    Callback = function(selected)
        if type(selected) == "table" then
            sfeSelected = selected
        elseif type(selected) == "string" then
            sfeSelected = { selected }
        end
        if Pride.SFE then Pride.SFE.SetTargets(sfeSelected) end
    end,
})

local function refreshSfeDropdown()
    local names = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then table.insert(names, p.Name) end
    end
    pcall(function() sfePlayerList:Refresh(names, true) end)
end
refreshSfeDropdown()
Players.PlayerAdded:Connect(refreshSfeDropdown)
Players.PlayerRemoving:Connect(function(p)
    if Pride.SFE then Pride.SFE.Targets[p] = nil end
    refreshSfeDropdown()
end)

if Pride.PlayersTab then
    pcall(function() Pride.PlayersTab.Build(PlayersTab) end)
end

Pride.StealSkin = loadModule("stealskin")
if Pride.StealSkin and Pride.StealSkin.BuildGUI then
    Pride.StealSkin.BuildGUI(ModifiersTab)
end

-- ===== Autofarm =====
if not Pride.AutoFarm then
    Pride.AutoFarm = { Start = function() end, Stop = function() end, IsEnabled = function() return false end, RandomTP = true }
end
if not Pride.AutoSell then Pride.AutoSell = { Start = function() end, Stop = function() end, IsEnabled = function() return false end } end
if not Pride.AutoBuy then Pride.AutoBuy = { Start = function() end, Stop = function() end } end
if not Pride.Utils then Pride.Utils = {} end
if not Pride.Utils.SELL_ITEMS_DEFAULT then
    Pride.Utils.SELL_ITEMS_DEFAULT = { "Gold Coin", "Rokakaka", "Pure Rokakaka", "Mysterious Arrow", "Diamond", "Ancient Scroll" }
end

local AutofarmSection1 = AutofarmTab:Section({ Title = "Farm Controls" })
AutofarmSection1:Toggle({ Title = "Autofarm", Value = false, Callback = function(v)
    if not Pride.AutoFarm then return end
    if v then Pride.AutoFarm.Start() else Pride.AutoFarm.Stop() end
end })
AutofarmSection1:Toggle({ Title = "3D OFF (AFK Farm)", Value = false, Callback = function(v)
    if Pride.ThreeDOff then Pride.ThreeDOff.Set(v) end
end })
AutofarmSection1:Toggle({ Title = "Camera in Item", Value = AutofarmConfig.CameraInItem, Callback = function(v)
    AutofarmConfig.CameraInItem = v
    saveAutofarmConfig()
end })
AutofarmSection1:Toggle({ Title = "Random TP", Value = true, Callback = function(v)
    if Pride.AutoFarm then Pride.AutoFarm.RandomTP = v end
end })
AutofarmSection1:Toggle({ Title = "Auto Buy Lucky Arrow", Value = false, Callback = function(v)
    if not Pride.AutoBuy then return end
    if v then Pride.AutoBuy.Start() else Pride.AutoBuy.Stop() end
end })

local AutofarmSection2 = AutofarmTab:Section({ Title = "TP Settings" })
AutofarmSection2:Slider({ Title = "TP Cooldown (s)", Min = 0, Max = 1, Step = 0.01, Default = AutofarmConfig.TPCooldown or 0.15, Callback = function(v) AutofarmConfig.TPCooldown = v saveAutofarmConfig() end })
AutofarmSection2:Slider({ Title = "TP Offset", Min = 0, Max = 40, Step = 1, Default = AutofarmConfig.TPOffset, Callback = function(v) AutofarmConfig.TPOffset = v saveAutofarmConfig() end })
AutofarmSection2:Slider({ Title = "TP Speed (s)", Min = 0.8, Max = 1.2, Step = 0.01, Default = AutofarmConfig.TPSpeed, Callback = function(v) AutofarmConfig.TPSpeed = math.floor(v * 100) / 100 saveAutofarmConfig() end })
AutofarmSection2:Slider({
    Title = "Pickup Delay (s)",
    Min = 0,
    Max = 5,
    Step = 0.05,
    Default = AutofarmConfig.PickupDelay or 0.5,
    Callback = function(v)
        AutofarmConfig.PickupDelay = v
        saveAutofarmConfig()
    end,
})

local AutofarmSection4 = AutofarmTab:Section({ Title = "Auto Sell" })
AutofarmSection4:Toggle({ Title = "Auto Sell Loop", Value = AutofarmConfig.AutoSell, Callback = function(v)
    AutofarmConfig.AutoSell = v
    saveAutofarmConfig()
    if not Pride.AutoSell then return end
    if v then Pride.AutoSell.Start() else Pride.AutoSell.Stop() end
end })
AutofarmSection4:Input({ Title = "Webhook URL", Value = AutofarmConfig.WebhookURL or "", Placeholder = "https://discord.com/api/webhooks/...", Callback = function(text) AutofarmConfig.WebhookURL = text saveAutofarmConfig() end })
for _, itemName in ipairs(Pride.Utils.SELL_ITEMS_DEFAULT) do
    AutofarmSection4:Toggle({ Title = "Sell: " .. itemName, Value = AutoSellItems[itemName] ~= false, Callback = function(v) AutoSellItems[itemName] = v saveAutofarmConfig() end })
end

local AutofarmSection5 = AutofarmTab:Section({ Title = "Collect Items" })
AutofarmSection5:Button({ Title = "ALL ON", Callback = function()
    for _, itemName in ipairs(Pride.Utils.SELL_ITEMS_DEFAULT) do AutoCollectItems[itemName] = true end
    saveAutofarmConfig()
    Window:Notify({ Title = "Pride Hub", Content = "All collect items ON", Duration = 2 })
end })
AutofarmSection5:Button({ Title = "ALL OFF", Callback = function()
    for _, itemName in ipairs(Pride.Utils.SELL_ITEMS_DEFAULT) do AutoCollectItems[itemName] = false end
    saveAutofarmConfig()
    Window:Notify({ Title = "Pride Hub", Content = "All collect items OFF", Duration = 2 })
end })
for _, itemName in ipairs(Pride.Utils.SELL_ITEMS_DEFAULT) do
    AutofarmSection5:Toggle({ Title = "Collect: " .. itemName, Value = AutoCollectItems[itemName] ~= false, Callback = function(v) AutoCollectItems[itemName] = v saveAutofarmConfig() end })
end

-- ===== Old Boxing =====
local ModSection2 = ModifiersTab:Section({ Title = "OLD YBA" })
local oldBoxingEnabled = false
local oldBoxingThread = nil
local oldBoxingTracks = {}

local function stopOldBoxing()
    oldBoxingEnabled = false
    if oldBoxingThread then pcall(function() task.cancel(oldBoxingThread) end) oldBoxingThread = nil end
    for _, data in ipairs(oldBoxingTracks) do pcall(function() data.track:Stop() end) end
    oldBoxingTracks = {}
end

local function startOldBoxing()
    stopOldBoxing()
    oldBoxingEnabled = true
    oldBoxingThread = task.spawn(function()
        while oldBoxingEnabled do
            task.wait(0.25)
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local animator = hum:FindFirstChildOfClass("Animator")
                    if animator then
                        local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
                        if ok and tracks then
                            for _, track in ipairs(tracks) do
                                local id = ""
                                pcall(function()
                                    if track.Animation then id = tostring(track.Animation.AnimationId) end
                                end)
                                if id:find("11886827025") then
                                    pcall(function() track:Stop(0) end)
                                    local found = false
                                    for _, data in ipairs(oldBoxingTracks) do
                                        if data.id == OldBoxing_Replacement1 and data.track.IsPlaying then
                                            data.track:AdjustSpeed(0.85)
                                            found = true
                                            break
                                        end
                                    end
                                    if not found then
                                        local anim = Instance.new("Animation")
                                        anim.AnimationId = OldBoxing_Replacement1
                                        local newTrack = animator:LoadAnimation(anim)
                                        newTrack:Play()
                                        newTrack:AdjustSpeed(0.85)
                                        table.insert(oldBoxingTracks, {track = newTrack, id = OldBoxing_Replacement1})
                                    end
                                elseif id:find("11886825775") then
                                    pcall(function() track:Stop(0) end)
                                    local found = false
                                    for _, data in ipairs(oldBoxingTracks) do
                                        if data.id == OldBoxing_Replacement2 and data.track.IsPlaying then
                                            data.track:AdjustSpeed(0.85)
                                            found = true
                                            break
                                        end
                                    end
                                    if not found then
                                        local anim = Instance.new("Animation")
                                        anim.AnimationId = OldBoxing_Replacement2
                                        local newTrack = animator:LoadAnimation(anim)
                                        newTrack:Play()
                                        newTrack:AdjustSpeed(0.85)
                                        table.insert(oldBoxingTracks, {track = newTrack, id = OldBoxing_Replacement2})
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

ModSection2:Toggle({
    Title = "Old Boxing Move's",
    Value = config.OldBoxing_Enabled,
    Callback = function(v)
        config.OldBoxing_Enabled = v
        if v then startOldBoxing() else stopOldBoxing() end
        saveConfig()
    end,
})

-- ===== Old SP =====
local OLDSP_CHAR_ANIM = "rbxassetid://16086513191"
local OLDSP_STAND_ANIM = "rbxassetid://16093054803"
local YBA_IDLE_CHAR = "12798600931"
local YBA_IDLE_STAND = "12798600038"

local oldSPEnabled = false
local oldSPThread = nil
local oldSPTrack = nil
local oldSPStandTrack = nil

local function stopOldSP()
    oldSPEnabled = false
    if oldSPThread then pcall(function() task.cancel(oldSPThread) end) oldSPThread = nil end
    if oldSPTrack then pcall(function() oldSPTrack:Stop() end) oldSPTrack = nil end
    if oldSPStandTrack then pcall(function() oldSPStandTrack:Stop() end) oldSPStandTrack = nil end
end

local function startOldSP()
    stopOldSP()
    oldSPEnabled = true
    oldSPThread = task.spawn(function()
        while oldSPEnabled do
            task.wait(0.1)
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local animator = hum:FindFirstChildOfClass("Animator")
                    if animator then
                        local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
                        if ok and tracks then
                            for _, track in ipairs(tracks) do
                                local id = ""
                                pcall(function()
                                    if track.Animation then id = tostring(track.Animation.AnimationId) end
                                end)
                                if id:find(YBA_IDLE_CHAR) then
                                    pcall(function() track:Stop(0) end)
                                    if not oldSPTrack or not oldSPTrack.IsPlaying then
                                        local anim = Instance.new("Animation")
                                        anim.AnimationId = OLDSP_CHAR_ANIM
                                        oldSPTrack = animator:LoadAnimation(anim)
                                        oldSPTrack.Priority = Enum.AnimationPriority.Action
                                        oldSPTrack.Looped = true
                                        oldSPTrack:Play()
                                    end
                                end
                            end
                        end
                    end
                end
                local standMorph = getStandMorph()
                if standMorph then
                    local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                    if sHum then
                        local sAnimator = sHum:FindFirstChildOfClass("Animator")
                        if sAnimator then
                            local ok, tracks = pcall(function() return sAnimator:GetPlayingAnimationTracks() end)
                            if ok and tracks then
                                for _, track in ipairs(tracks) do
                                    local id = ""
                                    pcall(function()
                                        if track.Animation then id = tostring(track.Animation.AnimationId) end
                                    end)
                                    if id:find(YBA_IDLE_STAND) then
                                        pcall(function() track:Stop(0) end)
                                        if not oldSPStandTrack or not oldSPStandTrack.IsPlaying then
                                            local anim = Instance.new("Animation")
                                            anim.AnimationId = OLDSP_STAND_ANIM
                                            oldSPStandTrack = sAnimator:LoadAnimation(anim)
                                            oldSPStandTrack.Priority = Enum.AnimationPriority.Action
                                            oldSPStandTrack.Looped = true
                                            oldSPStandTrack:Play()
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

ModSection2:Toggle({
    Title = "Old SP Enabled",
    Value = config.OldSP_Enabled,
    Callback = function(v)
        config.OldSP_Enabled = v
        if v then startOldSP() else stopOldSP() end
        saveConfig()
    end,
})

if Pride.AntiTimeStop then
    local atsSection = ModifiersTab:Section({ Title = "Anti Time Stop" })
    atsSection:Toggle({
        Title = "Enable Anti Time Stop",
        Value = config.AntiTimeStop_Enabled or false,
        Callback = function(v)
            config.AntiTimeStop_Enabled = v
            if v then
                if Pride.AntiTimeStop.Start then pcall(Pride.AntiTimeStop.Start) end
            else
                if Pride.AntiTimeStop.Stop then pcall(Pride.AntiTimeStop.Stop) end
            end
            saveConfig()
        end,
    })
end

-- ===== Funny Run =====
local FunnyRunSection = ModifiersTab:Section({ Title = "Funny Run" })
local funnyRunEnabled = false
local funnyRunConn = nil
local funnyRunReplaced = {}

local function stopFunnyRun()
    if funnyRunConn then funnyRunConn:Disconnect() funnyRunConn = nil end
    funnyRunReplaced = {}
end

local function startFunnyRun()
    stopFunnyRun()
    funnyRunConn = RunService.Heartbeat:Connect(function()
        if not funnyRunEnabled then return end
        local char = player.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then return end
        local animator = hum:FindFirstChildOfClass("Animator")
        if not animator then return end
        local tracks = animator:GetPlayingAnimationTracks()
        for _, track in ipairs(tracks) do
            local id = ""
            pcall(function()
                if track.Animation then id = tostring(track.Animation.AnimationId) end
            end)
            if id ~= "" then
                local cleanId = id:gsub("rbxassetid://", "")
                if cleanId == "16030132755" then
                    pcall(function() track:Stop(0) end)
                    if not funnyRunReplaced[track] then
                        funnyRunReplaced[track] = true
                        local anim = Instance.new("Animation")
                        anim.AnimationId = "rbxassetid://72675755818011"
                        local newTrack
                        pcall(function()
                            newTrack = animator:LoadAnimation(anim)
                            newTrack.Priority = Enum.AnimationPriority.Action
                            newTrack.Looped = true
                            newTrack:Play()
                        end)
                        if newTrack then
                            newTrack.Stopped:Connect(function()
                                funnyRunReplaced[track] = nil
                            end)
                        end
                    end
                end
            end
        end
    end)
end

FunnyRunSection:Toggle({
    Title = "Enable Funny Run",
    Value = config.FunnyRun_Enabled,
    Callback = function(v)
        config.FunnyRun_Enabled = v
        funnyRunEnabled = v
        if v then startFunnyRun() else stopFunnyRun() end
        saveConfig()
    end,
})

local AutoSprintSection = ModifiersTab:Section({ Title = "Auto Sprint" })
local autoSprintThread = nil
local autoSprintEnabled = false

local function getCharacterRF()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("RemoteFunction")
end

local function isSprinting()
    local rf = getCharacterRF()
    if not rf then return false end
    local ok, res = pcall(function()
        return rf:InvokeServer("ReturnSprint")
    end)
    if ok and type(res) == "table" then
        return res.IsSprinting == true
    end
    return false
end

local function toggleSprinting()
    local rf = getCharacterRF()
    if not rf then return end
    pcall(function()
        rf:InvokeServer("ToggleSprinting")
    end)
end

local function startAutoSprint()
    if autoSprintEnabled then return end
    autoSprintEnabled = true
    autoSprintThread = task.spawn(function()
        while autoSprintEnabled do
            task.wait(0.1)
            if not autoSprintEnabled then break end
            local char = player.Character
            if not char then
                task.wait(0.5)
            else
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    local moving = hum.MoveDirection.Magnitude > 0.05
                    if moving then
                        if not isSprinting() then
                            toggleSprinting()
                        end
                    else
                        if isSprinting() then
                            toggleSprinting()
                        end
                    end
                end
            end
        end
    end)
end

local function stopAutoSprint()
    autoSprintEnabled = false
    if autoSprintThread then
        pcall(function() task.cancel(autoSprintThread) end)
        autoSprintThread = nil
    end
    if isSprinting() then
        toggleSprinting()
    end
end

AutoSprintSection:Toggle({
    Title = "Enable Auto Sprint",
    Value = false,
    Callback = function(v)
        if v then
            startAutoSprint()
        else
            stopAutoSprint()
        end
    end,
})

local SpeedSection = ModifiersTab:Section({ Title = "Speed Modifiers" })

local function getRemoteEvent()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChild("RemoteEvent")
end

local sprintCache = { value = false, time = 0 }

local function isSprintingCached()
    local now = tick()
    if now - sprintCache.time < 0.5 then
        return sprintCache.value
    end
    local rf = getCharacterRF()
    if not rf then
        sprintCache.value = false
        sprintCache.time = now
        return false
    end
    local ok, res = pcall(function()
        return rf:InvokeServer("ReturnSprint")
    end)
    if ok and type(res) == "table" then
        sprintCache.value = res.IsSprinting == true
    else
        sprintCache.value = false
    end
    sprintCache.time = now
    return sprintCache.value
end

local function isStunned()
    local char = player.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return false end
    local ok, tracks = pcall(function() return hum:GetPlayingAnimationTracks() end)
    if not ok or not tracks then return false end
    local stunIds = { ["12583470482"] = true, ["11887114574"] = true }
    for _, track in ipairs(tracks) do
        local id = ""
        pcall(function()
            if track.Animation then id = tostring(track.Animation.AnimationId) end
        end)
        for stunId, _ in pairs(stunIds) do
            if id:find(stunId) then return true end
        end
    end
    return false
end

local function applyWalkSpeed(speed)
    local char = player.Character
    if not char then return end
    local remoteEvent = char:FindFirstChild("RemoteEvent")
    local humanoid = char:FindFirstChildOfClass("Humanoid")
    if not remoteEvent or not humanoid then return end
    pcall(function()
        firesignal(remoteEvent.OnClientEvent, "UpdateHumanoid", {
            CameraSubject = humanoid,
            WalkSpeed = speed,
            JumpPower = 50,
            AutoRotate = true
        })
    end)
end

local sprintAnimId = "rbxassetid://4109943333"
local sprintAnimTrack = nil
local sprintAnimPlaying = false

local function stopSprintAnim()
    if sprintAnimTrack then
        pcall(function() sprintAnimTrack:Stop(0) end)
        sprintAnimTrack = nil
    end
    sprintAnimPlaying = false
end

local function playSprintAnim()
    if sprintAnimPlaying then return end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end
    local anim = Instance.new("Animation")
    anim.AnimationId = sprintAnimId
    local track = animator:LoadAnimation(anim)
    track.Priority = Enum.AnimationPriority.Action
    track.Looped = true
    track:Play()
    sprintAnimTrack = track
    sprintAnimPlaying = true
end

local noStunEnabled = false
local maxSpeedEnabled = false
local legitSpeedEnabled = false
local speedConn = nil

local function startSpeedLoop()
    if speedConn then return end
    speedConn = RunService.Heartbeat:Connect(function()
        if not (noStunEnabled or maxSpeedEnabled or legitSpeedEnabled) then
            if sprintAnimPlaying then stopSprintAnim() end
            return
        end
        local char = player.Character
        if not char then
            if sprintAnimPlaying then stopSprintAnim() end
            return
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if not hum then
            if sprintAnimPlaying then stopSprintAnim() end
            return
        end
        local sprinting = isSprintingCached()
        local stunned = isStunned()
        local speed = 16

        if noStunEnabled then
            if stunned then
                speed = 16
            else
                speed = sprinting and 32 or 16
            end
        end

        if maxSpeedEnabled then
            if stunned then
                speed = 16
            else
                speed = sprinting and 32 or 16
            end
        end

        if legitSpeedEnabled then
            if stunned then
                speed = 16
            else
                speed = sprinting and 46 or 20
            end
        end

        applyWalkSpeed(speed)

        local moving = hum.MoveDirection.Magnitude > 0.05
        if sprinting and moving and not stunned then
            playSprintAnim()
        else
            if sprintAnimPlaying then stopSprintAnim() end
        end
    end)
end

local function stopSpeedLoop()
    if speedConn then
        speedConn:Disconnect()
        speedConn = nil
    end
    applyWalkSpeed(16)
    if sprintAnimPlaying then stopSprintAnim() end
end

SpeedSection:Toggle({
    Title = "No Stun",
    Value = false,
    Callback = function(v)
        noStunEnabled = v
        if v or maxSpeedEnabled or legitSpeedEnabled then
            startSpeedLoop()
        else
            stopSpeedLoop()
        end
    end,
})

SpeedSection:Toggle({
    Title = "Max Speed",
    Value = false,
    Callback = function(v)
        maxSpeedEnabled = v
        if v or noStunEnabled or legitSpeedEnabled then
            startSpeedLoop()
        else
            stopSpeedLoop()
        end
    end,
})

SpeedSection:Toggle({
    Title = "Legit Speed",
    Value = false,
    Callback = function(v)
        legitSpeedEnabled = v
        if v or noStunEnabled or maxSpeedEnabled then
            startSpeedLoop()
        else
            stopSpeedLoop()
        end
    end,
})

-- ===== Visuals =====
local VisSection1 = VisualsTab:Section({ Title = "Player ESP" })
VisSection1:Toggle({ Title = "Enable ESP", Value = config.ESP_Enabled, Callback = function(v)
    config.ESP_Enabled = v
    if Pride.ESP and Pride.ESP.Set then Pride.ESP.Set(v) end
    saveConfig()
end })
VisSection1:Toggle({ Title = "Show HP", Value = config.ESP_ShowHP, Callback = function(v) config.ESP_ShowHP = v saveConfig() end })
VisSection1:Toggle({ Title = "Show Stand", Value = config.ESP_ShowStand, Callback = function(v) config.ESP_ShowStand = v saveConfig() end })
VisSection1:Toggle({ Title = "Show Spec", Value = config.ESP_ShowSpec, Callback = function(v) config.ESP_ShowSpec = v saveConfig() end })
VisSection1:Toggle({ Title = "Stunned Indicator", Value = config.ESP_StunnedIndicator, Callback = function(v) config.ESP_StunnedIndicator = v saveConfig() end })
VisSection1:Toggle({ Title = "Chams", Value = config.ESP_Chams, Callback = function(v) config.ESP_Chams = v saveConfig() end })
VisSection1:Toggle({ Title = "Chams Outline", Value = config.ESP_ChamsOutline, Callback = function(v) config.ESP_ChamsOutline = v saveConfig() end })
VisSection1:Toggle({ Title = "Skeleton ESP", Value = config.ESP_Skeleton, Callback = function(v) config.ESP_Skeleton = v saveConfig() end })
VisSection1:Toggle({ Title = "Enable Tracker", Value = config.Tracker_Enabled, Callback = function(v) config.Tracker_Enabled = v saveConfig() end })

local SelfChamsSection = VisualsTab:Section({ Title = "Self Chams" })
SelfChamsSection:Toggle({ Title = "Enable Self Chams", Value = config.SelfChams_Enabled, Callback = function(v)
    config.SelfChams_Enabled = v
    if v then applySelfChams() else disableSelfChams() end
    saveConfig()
end })
SelfChamsSection:Input({ Title = "Color (R,G,B)", Value = config.SelfChams_Color, Callback = function(text)
    config.SelfChams_Color = text
    if config.SelfChams_Enabled then applySelfChams() end
    saveConfig()
end })

local TrailSection = VisualsTab:Section({ Title = "Trail" })
TrailSection:Toggle({ Title = "Enable Trail", Value = config.Trail_Enabled, Callback = function(v)
    config.Trail_Enabled = v
    if v then applyTrail() else disableTrail() end
    saveConfig()
end })
TrailSection:Dropdown({
    Title = "Trail Type",
    Values = {"Cosmic", "Rainbow", "White"},
    Default = config.Trail_Type,
    Callback = function(v)
        config.Trail_Type = v
        if config.Trail_Enabled then applyTrail() end
        saveConfig()
    end,
})

local SkyPresetSection = VisualsTab:Section({ Title = "Sky Preset" })
SkyPresetSection:Dropdown({
    Title = "Sky Preset",
    Values = {"None", "Cosmic", "White", "Red", "Dark"},
    Default = config.Skybox_Preset,
    Callback = function(v)
        config.Skybox_Preset = v
        applySkyPreset(v)
        saveConfig()
    end,
})

local VisSection2 = VisualsTab:Section({ Title = "Hide Name" })
VisSection2:Toggle({ Title = "Enable Hide Name", Value = config.HideNick_Enabled, Callback = function(v)
    config.HideNick_Enabled = v
    if v then enableHideNick() else disableHideNick() end
    saveConfig()
end })
VisSection2:Input({ Title = "Replacement Text", Value = config.HideNick_Text, Callback = function(text) config.HideNick_Text = text saveConfig() end })

local VisSection3 = VisualsTab:Section({ Title = "Camera FOV" })
VisSection3:Toggle({ Title = "Enable FOV", Value = config.FOV_Enabled, Callback = function(v)
    config.FOV_Enabled = v
    if not v then camera.FieldOfView = originalFOV end
    saveConfig()
end })
VisSection3:Slider({ Title = "FOV Value", Min = 50, Max = 120, Step = 1, Default = config.FOV_Value, Callback = function(v)
    config.FOV_Value = v
    if config.FOV_Enabled then camera.FieldOfView = v end
    saveConfig()
end })

local VisSection4 = VisualsTab:Section({ Title = "Aspect Ratio" })
VisSection4:Toggle({ Title = "Enable Aspect Ratio", Value = config.AspectRatio_Enabled, Callback = function(v)
    config.AspectRatio_Enabled = v
    if aspectConn then aspectConn:Disconnect() aspectConn = nil end
    if v then
        aspectConn = RunService.RenderStepped:Connect(function()
            camera.CFrame = camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, config.AspectRatio_Value, 0, 0, 0, 1)
        end)
        table.insert(connections, aspectConn)
    end
    saveConfig()
end })
VisSection4:Slider({ Title = "Aspect Ratio Value", Min = 0.1, Max = 1, Step = 0.01, Default = config.AspectRatio_Value, Callback = function(v)
    config.AspectRatio_Value = v
    saveConfig()
end })

local VisSection6 = VisualsTab:Section({ Title = "Item ESP" })
VisSection6:Toggle({ Title = "Enable Item ESP", Value = config.ItemESP_Enabled, Callback = function(v) config.ItemESP_Enabled = v saveConfig() end })

local WatermarkGui = Instance.new("ScreenGui")
WatermarkGui.Name = "PrideWatermark"
WatermarkGui.ResetOnSpawn = false
WatermarkGui.Enabled = config.Watermark_Enabled
WatermarkGui.Parent = player:WaitForChild("PlayerGui")
_G.PrideGui = WatermarkGui

local WMFrame = Instance.new("Frame")
WMFrame.Size = UDim2.new(0, 320, 0, 34)
WMFrame.Position = UDim2.new(0, 10, 0, 10)
WMFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
WMFrame.BackgroundTransparency = 0.55
WMFrame.BorderSizePixel = 0
WMFrame.Parent = WatermarkGui
local wmCorner = Instance.new("UICorner")
wmCorner.CornerRadius = UDim.new(0, 6)
wmCorner.Parent = WMFrame

local WMText = Instance.new("TextLabel")
WMText.Size = UDim2.new(1, -12, 1, 0)
WMText.Position = UDim2.new(0, 8, 0, 0)
WMText.BackgroundTransparency = 1
WMText.Text = "Pride Hub " .. player.Name .. " | 0 ms | 0 FPS"
WMText.TextColor3 = Color3.fromRGB(255, 255, 255)
WMText.Font = Enum.Font.GothamMedium
WMText.TextSize = 16
WMText.TextXAlignment = Enum.TextXAlignment.Left
WMText.Parent = WMFrame

local BlockTimerGui = Instance.new("ScreenGui")
BlockTimerGui.Name = "PrideBlockTimer"
BlockTimerGui.ResetOnSpawn = false
BlockTimerGui.Parent = player:WaitForChild("PlayerGui")

local BTRect = Instance.new("Frame")
BTRect.Size = UDim2.new(0, 150, 0, 30)
BTRect.Position = UDim2.new(0.5, -75, 0, 35)
BTRect.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
BTRect.BackgroundTransparency = 0.5
BTRect.BorderSizePixel = 0
BTRect.Visible = false
BTRect.Parent = BlockTimerGui
local btCorner = Instance.new("UICorner")
btCorner.CornerRadius = UDim.new(0, 15)
btCorner.Parent = BTRect

local BTText = Instance.new("TextLabel")
BTText.Size = UDim2.new(1, 0, 1, 0)
BTText.BackgroundTransparency = 1
BTText.Text = "Barrage"
BTText.TextColor3 = Color3.new(1, 0.3, 0.3)
BTText.Font = Enum.Font.GothamBold
BTText.TextSize = 14
BTText.Parent = BTRect

if Pride.Barrage then Pride.Barrage.SetUI(BTText, BTRect) end

local VisSection9 = VisualsTab:Section({ Title = "Map" })
local oldWaterOriginalColor = Color3.fromRGB(0, 0, 0)
VisSection9:Toggle({ Title = "Old Water", Value = config.OldWater_Enabled, Callback = function(v)
    config.OldWater_Enabled = v
    local map = Workspace:FindFirstChild("Map")
    if map and map:FindFirstChild("IMPORTANT") and map.IMPORTANT:FindFirstChild("Ocean") then
        local ocean = map.IMPORTANT.Ocean
        if v then
            local wtm = ocean:FindFirstChild("WaterTextMaterial")
            if wtm then wtm:Destroy() end
            local oldColor = ocean.Color
            oldWaterOriginalColor = Color3.fromRGB(oldColor.R, oldColor.G, oldColor.B)
            ocean.Color = Color3.fromRGB(88, 177, 255)
        else
            ocean.Color = oldWaterOriginalColor
        end
    end
    saveConfig()
end })
VisSection9:Input({ Title = "Skybox Color", Value = config.SkyboxColor, Callback = function(text)
    config.SkyboxColor = text
    local r, g, b = text:match("(%d+),%s*(%d+),%s*(%d+)")
    if r and g and b then
        if not skyboxOriginalColor then skyboxOriginalColor = Lighting.FogColor end
        Lighting.Ambient = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
        Lighting.OutdoorAmbient = Color3.fromRGB(tonumber(r), tonumber(g), tonumber(b))
    end
    saveConfig()
end })
VisSection9:Button({ Title = "Delete Event Decore", Callback = function()
    local map = Workspace:FindFirstChild("Map")
    if map then
        local deleted = false
        local hallow = map:FindFirstChild("Halloween_Parts")
        if hallow then hallow:Destroy() deleted = true end
        local xmas = map:FindFirstChild("Christmas_Parts")
        if xmas then xmas:Destroy() deleted = true end
        Window:Notify({ Title = "Pride Hub", Content = deleted and "Deleted Decor!" or "NO EVENT NOW", Duration = 3 })
    end
end })
VisSection9:Button({ Title = "Change Weather", Callback = function()
    local weatherVal = Workspace:FindFirstChild("Weather")
    if weatherVal and weatherVal:IsA("StringValue") then
        currentWeatherIndex = currentWeatherIndex + 1
        if currentWeatherIndex > #weatherValues then currentWeatherIndex = 1 end
        weatherVal.Value = weatherValues[currentWeatherIndex]
    end
end })

local VisSection11 = VisualsTab:Section({ Title = "Boost FPS" })
VisSection11:Toggle({ Title = "Enable Boost FPS", Value = config.BoostFPS_Enabled, Callback = function(v)
    config.BoostFPS_Enabled = v
    if v then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.CastShadow = false
                if obj:IsA("MeshPart") then obj.TextureID = "" end
            end
            if obj:IsA("Decal") or obj:IsA("Texture") then obj.Texture = "" end
            if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then obj:Destroy() end
        end
    end
    saveConfig()
end })

if Pride.SkinChanger then
    local skinTabSection = SkinChangerTab:Section({ Title = "Skin Changer" })
    skinTabSection:Toggle({
        Title = "Enable Skin Changer",
        Value = config.SkinChanger_Enabled,
        Callback = function(v)
            config.SkinChanger_Enabled = v
            Pride.SkinChanger.SetActive(v)
            saveConfig()
        end,
    })
    local skinStandNames = Pride.SkinChanger.GetStandNames()
    local skinsByStand = Pride.SkinChanger.GetSkinsByStand()
    for _, standName in ipairs(skinStandNames) do
        local section = SkinChangerTab:Section({ Title = standName })
        local skins = skinsByStand[standName]
        if skins and #skins > 0 then
            for _, skin in ipairs(skins) do
                section:Button({
                    Title = skin.Name,
                    Callback = function() Pride.SkinChanger.Apply(skin.Name) end,
                })
            end
        end
    end
    local skinOrigBtn = SkinChangerTab:Section({ Title = "Reset" })
    skinOrigBtn:Button({ Title = "Original Stand (Off)", Callback = function() Pride.SkinChanger.Clear() end })
end

-- ===== Hide Nick =====
local function hideNick()
    local targetName = player.Name
    local replacement = config.HideNick_Text
    local function process(gui)
        if gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox") then
            if gui.Text == targetName then gui.Text = replacement end
        end
    end
    for _, gui in ipairs(player.PlayerGui:GetDescendants()) do process(gui) end
    for _, gui in ipairs(Workspace:GetDescendants()) do process(gui) end
end

local hideNickConn = nil
local function enableHideNick()
    if hideNickConn then return end
    hideNickConn = Workspace.DescendantAdded:Connect(function(obj)
        if config.HideNick_Enabled then
            task.wait()
            if config.HideNick_Enabled and obj and obj.Parent then
                if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                    if obj.Text == player.Name then obj.Text = config.HideNick_Text end
                end
            end
        end
    end)
end
local function disableHideNick()
    if hideNickConn then hideNickConn:Disconnect() hideNickConn = nil end
end
if config.HideNick_Enabled then enableHideNick() end

-- ===== FPS + watermark =====
task.spawn(function()
    while task.wait(2) do
        if config.HideNick_Enabled then hideNick() end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        local char = player.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
                if hum.Health / hum.MaxHealth < 0.2 and not lowHpSoundPlayed then
                    lowHpSoundPlayed = true
                    local s = Instance.new("Sound")
                    s.SoundId = "rbxassetid://91265646712549"
                    s.Volume = 1
                    s.Looped = false
                    s.Parent = Workspace
                    s:Play()
                    s.Ended:Connect(function() s:Destroy() end)
                elseif hum.Health / hum.MaxHealth >= 0.2 then
                    lowHpSoundPlayed = false
                end
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.1) do
        if Pride.Barrage then
            Pride.Barrage.Check()
            Pride.Barrage.UpdateUI()
        end
        if Pride.AutoBlock then Pride.AutoBlock.Check() end
        if config.SFE_Enabled and Pride.SFE then
            if Pride.SFE.Check then Pride.SFE.Check() end
            if config.SFE_Spam and Pride.SFE.Spam then Pride.SFE.Spam() end
        end
    end
end)

task.spawn(function()
    while task.wait(0.25) do
        if config.OldBoxing_Enabled then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                        local id = tostring(track.Animation.AnimationId)
                        local replacement = nil
                        local speed = 0.85
                        if id:find("11886827025") then replacement = OldBoxing_Replacement1
                        elseif id:find("11886825775") then replacement = OldBoxing_Replacement2 end
                        if replacement then
                            track:Stop(0)
                            local found = false
                            for _, data in ipairs(oldBoxingTracks) do
                                if data.id == replacement and data.track.IsPlaying then
                                    data.track:AdjustSpeed(speed)
                                    found = true
                                    break
                                end
                            end
                            if not found then
                                local anim = Instance.new("Animation")
                                anim.AnimationId = replacement
                                local newTrack = hum:LoadAnimation(anim)
                                newTrack:Play()
                                newTrack:AdjustSpeed(speed)
                                newTrack.Stopped:Connect(function()
                                    for i, data in ipairs(oldBoxingTracks) do
                                        if data.track == newTrack then
                                            table.remove(oldBoxingTracks, i)
                                            break
                                        end
                                    end
                                end)
                                table.insert(oldBoxingTracks, {track = newTrack, id = replacement})
                            end
                        end
                    end
                end
            end
        else
            if #oldBoxingTracks > 0 then
                for _, data in ipairs(oldBoxingTracks) do pcall(function() data.track:Stop() end) end
                oldBoxingTracks = {}
            end
        end
    end
end)

task.spawn(function()
    while task.wait(0.25) do
        if config.OldSP_Enabled then
            local char = player.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                    for _, track in ipairs(hum:GetPlayingAnimationTracks()) do
                        local id = tostring(track.Animation.AnimationId)
                        if id:find(OldSP_UserAnimId) then
                            if not oldSPTrack or not oldSPTrack.IsPlaying then
                                local anim = Instance.new("Animation")
                                anim.AnimationId = OldSP_UserAnimId
                                oldSPTrack = hum:LoadAnimation(anim)
                                oldSPTrack:Play()
                            end
                        end
                    end
                end
                local standMorph = getStandMorph()
                if standMorph then
                    local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                    if sHum then
                        for _, track in ipairs(sHum:GetPlayingAnimationTracks()) do
                            local id = tostring(track.Animation.AnimationId)
                            if id:find(OldSP_StandAnimId) then
                                if not oldSPStandTrack or not oldSPStandTrack.IsPlaying then
                                    local anim = Instance.new("Animation")
                                    anim.AnimationId = OldSP_StandAnimId
                                    oldSPStandTrack = sHum:LoadAnimation(anim)
                                    oldSPStandTrack:Play()
                                end
                            end
                        end
                    end
                end
            end
        else
            if oldSPTrack then pcall(function() oldSPTrack:Stop() end) oldSPTrack = nil end
            if oldSPStandTrack then pcall(function() oldSPStandTrack:Stop() end) oldSPStandTrack = nil end
        end
    end
end)

RunService.Heartbeat:Connect(function(dt)
    local char = player.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if config.Invis_Enabled and hum then
            if hum.WalkSpeed ~= 0 then hum.WalkSpeed = 0 end
        end
    end
end)

-- ===== Aim =====
local aimActive = false
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if config.Aim_Bind and input.KeyCode == Enum.KeyCode[normalizeKey(config.Aim_Key) or "Q"] then
        aimActive = true
    end
end)
UserInputService.InputEnded:Connect(function(input, gp)
    if config.Aim_Bind and input.KeyCode == Enum.KeyCode[normalizeKey(config.Aim_Key) or "Q"] then
        aimActive = false
    end
end)

RunService.RenderStepped:Connect(function()
    if not config.Aim_Enabled then return end
    if config.Aim_Bind and not aimActive then return end
    local myChar = player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local best, bestDist = nil, math.huge
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local hrp = p.Character:FindFirstChild(config.Aim_Part or "HumanoidRootPart")
            if hrp then
                local d = (hrp.Position - myRoot.Position).Magnitude
                if d < bestDist then best, bestDist = hrp, d end
            end
        end
    end
    if best then
        camera.CFrame = CFrame.new(camera.CFrame.Position, best.Position)
    end
end)

local function bindKeyHandler()
    UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end

        local shuffleWanted = normalizeKey(config.Key) or "C"
        if input.KeyCode == Enum.KeyCode[shuffleWanted] then
            doShuffle()
            return
        end

        local flyWanted = normalizeKey(config.FlyKey) or "Z"
        if input.KeyCode == Enum.KeyCode[flyWanted] then
            if FlyState.Enabled then
                disableFly()
                config.Fly_Enabled = false
            else
                enableFly()
                config.Fly_Enabled = true
            end
            saveConfig()
            return
        end

        local spinWanted = normalizeKey(SP_T_KEY) or "T"
        if input.KeyCode == Enum.KeyCode[spinWanted] then
            doSpin()
            return
        end
    end)
end

task.spawn(function()
    task.wait(1)
    bindKeyHandler()
end)

_G.PrideHubUnload = function()
    if Pride.SkinChanger then pcall(Pride.SkinChanger.Cleanup) end
    if Pride.Finishers then pcall(Pride.Finishers.Cleanup) end
    if Pride.BeachBoy and Pride.BeachBoy.SetAutoPunishmentEnabled then
        pcall(function() Pride.BeachBoy.SetAutoPunishmentEnabled(false) end)
    end
    if Pride.BeachBoy then pcall(Pride.BeachBoy.Cleanup) end
    if Pride.Emotes then pcall(Pride.Emotes.Cleanup) end
    if Pride.AutoFarm then pcall(Pride.AutoFarm.Cleanup) end
    if Pride.AutoSell then pcall(Pride.AutoSell.Cleanup) end
    if Pride.AutoBuy then pcall(Pride.AutoBuy.Cleanup) end
    if Pride.ThreeDOff then pcall(Pride.ThreeDOff.Cleanup) end
    if Pride.StandPilot then pcall(Pride.StandPilot.Cleanup) end
    if Pride.TeleportSpots then pcall(Pride.TeleportSpots.Cleanup) end
    if speedConn then pcall(function() speedConn:Disconnect() end) speedConn = nil end
    if sprintAnimTrack then pcall(function() sprintAnimTrack:Stop(0) end) sprintAnimTrack = nil end
    if Pride.PlayersTab then pcall(Pride.PlayersTab.Cleanup) end
    if Pride.AntiTimeStop then pcall(Pride.AntiTimeStop.Stop) end
    if FlyState.Enabled then disableFly() end
    if Pride.StealSkin then pcall(Pride.StealSkin.Cleanup) end
    setNoclip(false)
    if selfChamsConn then selfChamsConn:Disconnect() selfChamsConn = nil end
    if standPilotFogConn then standPilotFogConn:Disconnect() standPilotFogConn = nil end
    if trailConn then trailConn:Disconnect() trailConn = nil end
    if funnyRunConn then funnyRunConn:Disconnect() funnyRunConn = nil end
    if skyboxPreset then pcall(function() skyboxPreset:Destroy() end) end
    for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
    connections = {}
end

return Pride
