Pride = Pride or {}
Pride.StealSkin = {}

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local selectedNick = ""

local function getChar()
    return LocalPlayer.Character
end

local function removeExistingAccessories(char, accessoryType)
    for _, c in ipairs(char:GetChildren()) do
        if c:IsA("Accessory") and c.AccessoryType == accessoryType then
            c:Destroy()
        end
    end
end

local function applyAccessory(char, accessory)
    if not char or not accessory then return end
    local at = accessory.AccessoryType
    removeExistingAccessories(char, at)
    local cloned = accessory:Clone()
    cloned.Parent = char
    local handle = cloned:FindFirstChild("Handle")
    if handle then
        handle.Anchored = false
        handle.CanCollide = false
        handle.Massless = true
    end
end

local function applyPart(char, part)
    if not char or not part then return end
    if part:IsA("Shirt") or part:IsA("Pants") or part:IsA("ShirtGraphic") or part:IsA("BodyColors") then
        local old = char:FindFirstChildOfClass(part.ClassName)
        if old then old:Destroy() end
        part.Parent = char
    elseif part:IsA("Accessory") then
        applyAccessory(char, part)
    elseif part:IsA("CharacterMesh") then
        local old = char:FindFirstChildOfClass("CharacterMesh")
        if old then old:Destroy() end
        part.Parent = char
    end
end

function Pride.StealSkin.SetNick(nick)
    selectedNick = nick or ""
end

function Pride.StealSkin.Steal(nick)
    nick = nick or selectedNick
    if not nick or nick == "" then
        if Pride.Notify then Pride.Notify("Steal Skin", "Enter nickname", 3) end
        return
    end
    task.spawn(function()
        local ok, userId = pcall(function() return Players:GetUserIdFromNameAsync(nick) end)
        if not ok or not userId then
            if Pride.Notify then Pride.Notify("Steal Skin", "Player not found: " .. nick, 3) end
            return
        end
        local ok2, appearance = pcall(function() return Players:GetCharacterAppearanceAsync(userId) end)
        if not ok2 or not appearance then
            if Pride.Notify then Pride.Notify("Steal Skin", "Failed to load avatar", 3) end
            return
        end
        local char = getChar()
        if not char then
            if Pride.Notify then Pride.Notify("Steal Skin", "No character", 3) end
            return
        end
        if Pride.Notify then Pride.Notify("Steal Skin", "Copying skin: " .. nick, 3) end
        for _, part in ipairs(appearance:GetChildren()) do
            task.wait(0.15)
            local cloned = part:Clone()
            pcall(function() applyPart(char, cloned) end)
        end
        if Pride.Notify then Pride.Notify("Steal Skin", "Done: " .. nick, 3) end
    end)
end

function Pride.StealSkin.BuildGUI(parentTab)
    if not parentTab then return end
    local section = parentTab:Section({ Title = "Steal Skin" })
    local nickInput = ""
    section:Input({
        Title = "Nickname",
        Value = "",
        Placeholder = "Roblox nick",
        Callback = function(v)
            nickInput = v
            Pride.StealSkin.SetNick(v)
        end,
    })
    section:Button({
        Title = "Steal Skin",
        Callback = function()
            Pride.StealSkin.Steal(nickInput)
        end,
    })
end

function Pride.StealSkin.Cleanup()
    selectedNick = ""
end

return Pride.StealSkin
