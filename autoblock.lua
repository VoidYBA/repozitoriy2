Pride = Pride or {}
Pride.AutoBlock = {}

local Stats = game:GetService("Stats")

Pride.AutoBlock.Timings = {
    ["4812642386"] = { delay = 462, hold = 500, radius = 60 },
    ["4096014941"] = { delay = 295, hold = 500, radius = 23 },
    ["4095625816"] = { delay = 205, hold = 500, radius = 23 },
    ["4139919881"] = { delay = 205, hold = 500, radius = 23 },
    ["4211804997"] = { delay = 258, hold = 500, radius = 19 },
    ["11886826413"] = { delay = 0, hold = 500, radius = 20 },
    ["10444683732"] = { delay = 76, hold = 500, radius = 35 },
    ["12733014191"] = { delay = 300, hold = 500, radius = 35 },
    ["5227558947"] = { delay = 424, hold = 500, radius = 23 },
    ["6049426097"] = { delay = 242, hold = 500, radius = 80 },
    ["6704817082"] = { delay = 212, hold = 500, radius = 23 },
    ["7250792726"] = { delay = 242, hold = 500, radius = 24 },
    ["6835249882"] = { delay = 205, hold = 500, radius = 25 },
    ["4608512208"] = { delay = 242, hold = 970, radius = 25 },
    ["4595562165"] = { delay = 205, hold = 500, radius = 25 },
    ["11886825775"] = { delay = 159, hold = 400, radius = 23 },
    ["4095589649"] = { delay = 0, hold = 500, radius = 28 },
    ["4095590714"] = { delay = 0, hold = 500, radius = 28 },
    ["4095591763"] = { delay = 0, hold = 500, radius = 18 },
    ["4095592767"] = { delay = 0, hold = 500, radius = 18 },
    ["4095593647"] = { delay = 0, hold = 500, radius = 18 },
    ["5227552992"] = { delay = 0, hold = 500, radius = 23 },
    ["15573643799"] = { delay = 200, hold = 500, radius = 25 },
    ["15573647320"] = { delay = 350, hold = 500, radius = 50 },
    ["9997935665"] = { delay = 500, hold = 500, radius = 60 },
    ["6835261066"] = { delay = 480, hold = 500, radius = 25 },
    ["6240821360"] = { delay = 0, hold = 500, radius = 25 },
    ["6835251541"] = { delay = 0, hold = 500, radius = 15 },
    ["6835253731"] = { delay = 0, hold = 500, radius = 15 },
    ["6835255763"] = { delay = 0, hold = 500, radius = 15 },
    ["6835257748"] = { delay = 0, hold = 500, radius = 15 },
    ["6835259549"] = { delay = 0, hold = 500, radius = 15 },
    ["6836280504"] = { delay = 200, hold = 500, radius = 80 },
    ["6869897553"] = { delay = 650, hold = 500, radius = 40 },
    ["6869896659"] = { delay = 390, hold = 500, radius = 25 },
    ["4073802828"] = { delay = 200, hold = 500, radius = 80 },
    ["6455260236"] = { delay = 500, hold = 500, radius = 70 },
    ["5303743107"] = { delay = 450, hold = 500, radius = 20 },
    ["4825999731"] = { delay = 400, hold = 500, radius = 60 },
    ["4879759800"] = { delay = 450, hold = 500, radius = 23 },
    ["4480558941"] = { delay = 100, hold = 500, radius = 23 },
    ["4480559082"] = { delay = 100, hold = 500, radius = 23 },
    ["4480559245"] = { delay = 100, hold = 500, radius = 23 },
    ["4480559418"] = { delay = 100, hold = 500, radius = 23 },
    ["4480559777"] = { delay = 100, hold = 500, radius = 23 },
    ["4480558748"] = { delay = 300, hold = 500, radius = 23 },
    ["4691787301"] = { delay = 200, hold = 500, radius = 80 },
    ["6651725175"] = { delay = 500, hold = 500, radius = 60 },
    ["5100003193"] = { delay = 400, hold = 500, radius = 23 },
    ["6048575522"] = { delay = 200, hold = 500, radius = 23 },
    ["10726617608"] = { delay = 400, hold = 500, radius = 80 },
    ["13899360363"] = { delay = 400, hold = 500, radius = 23 },
    ["13819662751"] = { delay = 350, hold = 500, radius = 30 },
    ["13819640221"] = { delay = 100, hold = 500, radius = 30 },
    ["13819639002"] = { delay = 300, hold = 500, radius = 30 },
    ["13819651365"] = { delay = 0, hold = 500, radius = 35 },
    ["13819649449"] = { delay = 650, hold = 500, radius = 35 },
    ["13819661705"] = { delay = 300, hold = 500, radius = 30 },
    ["13897749317"] = { delay = 400, hold = 500, radius = 30 },
    ["13819650372"] = { delay = 400, hold = 500, radius = 30 },
    ["13819648081"] = { delay = 0, hold = 500, radius = 30 },
    ["13819641343"] = { delay = 300, hold = 500, radius = 30 },
    ["13819637981"] = { delay = 300, hold = 500, radius = 30 },
    ["6696140087"] = { delay = 100, hold = 500, radius = 23 },
    ["6696140608"] = { delay = 100, hold = 500, radius = 23 },
    ["6696144393"] = { delay = 100, hold = 500, radius = 23 },
    ["6696144795"] = { delay = 100, hold = 500, radius = 23 },
    ["6704817374"] = { delay = 300, hold = 500, radius = 23 },
    ["5793968491"] = { delay = 200, hold = 500, radius = 24 },
    ["7189005773"] = { delay = 300, hold = 500, radius = 23 },
    ["7189003645"] = { delay = 500, hold = 500, radius = 23 },
    ["114045176898001"] = { delay = 600, hold = 500, radius = 56 },
    ["11835659609"] = { delay = 380, hold = 500, radius = 50 },
    ["80942004535945"] = { delay = 400, hold = 500, radius = 23 },
    ["140176415013134"] = { delay = 350, hold = 500, radius = 35 },
    ["12020102983"] = { delay = 300, hold = 500, radius = 23 },
    ["12733016318"] = { delay = 200, hold = 500, radius = 23 },
    ["12733022476"] = { delay = 500, hold = 500, radius = 90 },
    ["12733018380"] = { delay = 300, hold = 500, radius = 23 },
    ["10443024044"] = { delay = 500, hold = 500, radius = 40 },
    ["10443020851"] = { delay = 300, hold = 500, radius = 40 },
    ["10443021814"] = { delay = 300, hold = 500, radius = 23 },
    ["4133365890"] = { delay = 450, hold = 500, radius = 17 },
    ["4133371885"] = { delay = 0, hold = 500, radius = 15 },
    ["4133370717"] = { delay = 0, hold = 500, radius = 15 },
    ["4133369836"] = { delay = 0, hold = 500, radius = 15 },
    ["4133369016"] = { delay = 0, hold = 500, radius = 15 },
    ["4133367942"] = { delay = 0, hold = 500, radius = 15 },
    ["6780938176"] = { delay = 150, hold = 500, radius = 23 },
    ["6780928238"] = { delay = 600, hold = 500, radius = 70 },
    ["6780927892"] = { delay = 550, hold = 500, radius = 23 },
    ["12293318922"] = { delay = 300, hold = 500, radius = 23 },
    ["71368275190960"] = { delay = 200, hold = 500, radius = 16 },
    ["138325466900988"] = { delay = 500, hold = 500, radius = 16 },
    ["97955270526154"] = { delay = 0, hold = 500, radius = 16 },
    ["75219360361966"] = { delay = 300, hold = 500, radius = 50 },
    ["10726618090"] = { delay = 1200, hold = 500, radius = 60 },
    ["10726619714"] = { delay = 200, hold = 500, radius = 20 },
    ["70706217552888"] = { delay = 400, hold = 500, radius = 25 },
    ["118144231278908"] = { delay = 350, hold = 500, radius = 30 },
    ["5303988283"] = { delay = 400, hold = 500, radius = 20 },
    ["124500775323666"] = { delay = 0, hold = 500, radius = 30 },
    ["98740926401939"] = { delay = 300, hold = 500, radius = 20 },
    ["83378529435767"] = { delay = 600, hold = 500, radius = 50 },
    ["75371369107568"] = { delay = 150, hold = 500, radius = 25 },
    ["101280088140644"] = { delay = 200, hold = 500, radius = 20 },
    ["5248107852"] = { delay = 400, hold = 500, radius = 60 },
    ["5248128116"] = { delay = 400, hold = 500, radius = 60 },
    ["10726619267"] = { delay = 1400, hold = 500, radius = 60 },
    ["4133363765"] = { delay = 600, hold = 500, radius = 60 },
    ["105314776561082"] = { delay = 200, hold = 500, radius = 20 },
    ["99196384875527"] = { delay = 500, hold = 500, radius = 16 },
    ["12292886724"] = { delay = 500, hold = 500, radius = 50 },
    ["12292668429"] = { delay = 400, hold = 500, radius = 16 },
    ["12293320463"] = { delay = 600, hold = 500, radius = 40 },
    ["6105486059"] = { delay = 450, hold = 500, radius = 25 },
    ["5303792071"] = { delay = 200, hold = 500, radius = 40 },
    ["6216078473"] = { delay = 0, hold = 500, radius = 20 },
    ["6216079832"] = { delay = 200, hold = 500, radius = 20 },
    ["6216052429"] = { delay = 510, hold = 500, radius = 17 },
    ["6277192242"] = { delay = 200, hold = 500, radius = 45 },
    ["119227701023654"] = { delay = 200, hold = 500, radius = 80 },
    ["12472187035"] = { delay = 300, hold = 500, radius = 15 },
    ["12472188145"] = { delay = 300, hold = 500, radius = 30 },
    ["12472183894"] = { delay = 500, hold = 500, radius = 25 },
    ["9957254307"] = { delay = 0, hold = 500, radius = 60 },
}

local ANIM_COOLDOWN = 1
local busy = false
local blockedAnims = {}
local lastTime = 0
local lastCleanup = 0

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

local function pressF(delayMs, holdMs)
    task.spawn(function()
        local waitMs = delayMs or 0
        local cfg = Pride.Config or {}
        if cfg.AutoBlock_PingComp then
            waitMs = waitMs - (getPing() / 2)
        end
        if waitMs < 0 then waitMs = 0 end
        if waitMs > 0 then task.wait(waitMs / 1000) end
        pcall(function()
            if VirtualInputManager then
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.F, false, game)
            else
                keypress(0x46)
            end
        end)
        task.wait((holdMs or 500) / 1000)
        pcall(function()
            if VirtualInputManager then
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.F, false, game)
            else
                keyrelease(0x46)
            end
        end)
        task.wait(0.05)
        busy = false
        lastTime = tick()
    end)
end

local function cleanupBlockedAnims(now)
    if now - lastCleanup < 5 then return end
    lastCleanup = now
    for key, t in pairs(blockedAnims) do
        if now - t > ANIM_COOLDOWN * 2 then
            blockedAnims[key] = nil
        end
    end
end

local function scanAnimator(animator, ownerKey, isFriendOwner, ignoreFriends, dist)
    if not animator or not animator.Parent then return false end
    local ok, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
    if not ok or not tracks then return false end
    local now = tick()
    for _, track in ipairs(tracks) do
        local id = ""
        pcall(function()
            if track.Animation then id = tostring(track.Animation.AnimationId) end
        end)
        if id ~= "" then
            id = id:gsub("rbxassetid://", "")
            local timing = Pride.AutoBlock.Timings[id]
            if timing then
                if isFriendOwner and ignoreFriends then return false end
                local radius = timing.radius or 23
                if not dist or dist <= radius then
                    local remaining = (track.Length or 0) - (track.TimePosition or 0)
                    if remaining > 0.05 then
                        local key = ownerKey .. "_" .. id
                        local last = blockedAnims[key]
                        if not last or (now - last) >= ANIM_COOLDOWN then
                            blockedAnims[key] = now
                            cleanupBlockedAnims(now)
                            busy = true
                            local holdMs = timing.hold or (Pride.Config and Pride.Config.AutoBlock_HoldMs) or 500
                            pressF(timing.delay, holdMs)
                            return true
                        end
                    end
                end
            end
        end
    end
    return false
end

function Pride.AutoBlock.Check()
    local config = Pride.Config
    if not config or not config.AutoBlock_Enabled then return end
    if busy then return end
    local player = Pride.Player
    local Players = Pride.Players
    local Workspace = Pride.Workspace
    local char = player.Character
    if not char then return end
    local myHrp = char:FindFirstChild("HumanoidRootPart")
    if not myHrp then return end
    local ignoreFriends = config.AutoBlock_IgnoreFriends or false
    local friendsList = Pride.FriendsList or {}

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local skip = false
            if ignoreFriends and friendsList[p.UserId] then skip = true end
            if not skip then
                local tHrp = p.Character:FindFirstChild("HumanoidRootPart")
                if tHrp then
                    local dist = (tHrp.Position - myHrp.Position).Magnitude
                    local tHum = p.Character:FindFirstChildOfClass("Humanoid")
                    if tHum then
                        local animator = tHum:FindFirstChildOfClass("Animator")
                        if animator and scanAnimator(animator, tostring(p.UserId), false, ignoreFriends, dist) then return end
                    end
                    local standMorph = p.Character:FindFirstChild("StandMorph")
                    if not standMorph then
                        local living = Workspace:FindFirstChild("Living")
                        if living and living:FindFirstChild(p.Name) then
                            standMorph = living[p.Name]:FindFirstChild("StandMorph")
                        end
                    end
                    if standMorph then
                        local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                        if sHum then
                            local sAnimator = sHum:FindFirstChildOfClass("Animator")
                            if sAnimator and scanAnimator(sAnimator, tostring(p.UserId) .. "_stand", false, ignoreFriends, dist) then return end
                        end
                    end
                end
            end
        end
    end

    if config.AutoBlock_NPC then
        local living = Workspace:FindFirstChild("Living")
        if living then
            for _, npc in ipairs(living:GetChildren()) do
                if npc:IsA("Model") and npc.Name ~= player.Name then
                    if not Players:FindFirstChild(npc.Name) then
                        local npcHrp = npc:FindFirstChild("HumanoidRootPart")
                        if npcHrp then
                            local dist = (npcHrp.Position - myHrp.Position).Magnitude
                            local npcHum = npc:FindFirstChildOfClass("Humanoid")
                            if npcHum then
                                local animator = npcHum:FindFirstChildOfClass("Animator")
                                if animator and scanAnimator(animator, "npc_" .. npc.Name, false, ignoreFriends, dist) then return end
                            end
                            local standMorph = npc:FindFirstChild("StandMorph")
                            if standMorph then
                                local sHum = standMorph:FindFirstChildOfClass("Humanoid")
                                if sHum then
                                    local sAnimator = sHum:FindFirstChildOfClass("Animator")
                                    if sAnimator and scanAnimator(sAnimator, "npc_stand_" .. npc.Name, false, ignoreFriends, dist) then return end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

function Pride.AutoBlock.Reset()
    busy = false
    blockedAnims = {}
    lastTime = 0
end

function Pride.AutoBlock.GetPing()
    return getPing()
end

function Pride.AutoBlock.SetHoldMs(v)
    local ms = tonumber(v) or 500
    for _, t in pairs(Pride.AutoBlock.Timings) do
        t.hold = ms
    end
end

return Pride.AutoBlock
