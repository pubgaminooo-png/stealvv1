-- Steal a Brainrot Script
-- Features: Auto Farm, Auto Steal, Teleport, ESP, Auto Collect

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Configuration
local Settings = {
    AutoFarm = false,
    AutoSteal = false,
    AutoCollect = false,
    ESP = false,
    TeleportSpeed = 50,
    FarmRange = 100,
    StealRange = 50
}

-- UI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "StealBrainrotGUI"
ScreenGui.Parent = game.CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
Title.Text = "Steal a Brainrot Script"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Toggle Buttons
local function CreateToggle(name, y, callback)
    local Toggle = Instance.new("TextButton")
    Toggle.Size = UDim2.new(1, -20, 0, 35)
    Toggle.Position = UDim2.new(0, 10, 0, y)
    Toggle.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    Toggle.Text = name .. ": OFF"
    Toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    Toggle.TextSize = 14
    Toggle.Font = Enum.Font.Gotham
    Toggle.Parent = MainFrame
    
    local enabled = false
    Toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        Toggle.Text = name .. ": " .. (enabled and "ON" or "OFF")
        Toggle.BackgroundColor3 = enabled and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(60, 60, 60)
        callback(enabled)
    end)
end

CreateToggle("Auto Farm", 50, function(state) Settings.AutoFarm = state end)
CreateToggle("Auto Steal", 90, function(state) Settings.AutoSteal = state end)
CreateToggle("Auto Collect", 130, function(state) Settings.AutoCollect = state end)
CreateToggle("ESP", 170, function(state) Settings.ESP = state end)

-- Teleport Function
local function TeleportTo(position)
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local distance = (hrp.Position - position).Magnitude
        local time = distance / Settings.TeleportSpeed
        
        local tween = TweenService:Create(hrp, TweenInfo.new(time), {CFrame = CFrame.new(position)})
        tween:Play()
    end
end

-- Find Brainrot Items
local function FindBrainrots()
    local brainrots = {}
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj.Name:lower():find("brainrot") then
            if obj:FindFirstChild("HumanoidRootPart") or obj.PrimaryPart then
                table.insert(brainrots, obj)
            end
        end
    end
    return brainrots
end

-- Find Players with Brainrots
local function FindPlayersWithBrainrots()
    local targets = {}
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local distance = (LocalPlayer.Character.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
            if distance <= Settings.StealRange then
                table.insert(targets, player)
            end
        end
    end
    return targets
end

-- Auto Farm Loop
RunService.Heartbeat:Connect(function()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    
    -- Auto Farm
    if Settings.AutoFarm then
        local brainrots = FindBrainrots()
        local closest = nil
        local closestDist = math.huge
        
        for _, brainrot in pairs(brainrots) do
            local pos = brainrot:FindFirstChild("HumanoidRootPart") and brainrot.HumanoidRootPart.Position or brainrot.PrimaryPart.Position
            local dist = (LocalPlayer.Character.HumanoidRootPart.Position - pos).Magnitude
            
            if dist < closestDist and dist <= Settings.FarmRange then
                closest = brainrot
                closestDist = dist
            end
        end
        
        if closest then
            local pos = closest:FindFirstChild("HumanoidRootPart") and closest.HumanoidRootPart.Position or closest.PrimaryPart.Position
            TeleportTo(pos)
        end
    end
    
    -- Auto Steal
    if Settings.AutoSteal then
        local targets = FindPlayersWithBrainrots()
        if #targets > 0 then
            local target = targets[math.random(1, #targets)]
            TeleportTo(target.Character.HumanoidRootPart.Position)
        end
    end
    
    -- Auto Collect
    if Settings.AutoCollect then
        for _, obj in pairs(workspace:GetDescendants()) do
            if obj:IsA("Part") or obj:IsA("MeshPart") then
                if obj.Name:lower():find("collect") or obj.Name:lower():find("item") then
                    local dist = (LocalPlayer.Character.HumanoidRootPart.Position - obj.Position).Magnitude
                    if dist <= Settings.FarmRange then
                        TeleportTo(obj.Position)
                        break
                    end
                end
            end
        end
    end
end)

-- ESP Function
local espObjects = {}

local function CreateESP(player)
    if player == LocalPlayer then return end
    
    local highlight = Instance.new("Highlight")
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 0)
    highlight.FillTransparency = 0.5
    highlight.Parent = player.Character
    
    local billboard = Instance.new("BillboardGui")
    billboard.Size = UDim2.new(0, 100, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = player.Character.Head
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = player.Name
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextSize = 14
    label.Font = Enum.Font.GothamBold
    label.Parent = billboard
    
    espObjects[player] = {highlight, billboard}
end

local function RemoveESP(player)
    if espObjects[player] then
        for _, obj in pairs(espObjects[player]) do
            obj:Destroy()
        end
        espObjects[player] = nil
    end
end

-- ESP Update Loop
RunService.Heartbeat:Connect(function()
    if Settings.ESP then
        for _, player in pairs(Players:GetPlayers()) do
            if player.Character and not espObjects[player] then
                CreateESP(player)
            end
        end
    else
        for player, _ in pairs(espObjects) do
            RemoveESP(player)
        end
    end
end)

-- Player Added/Removed
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        wait(1)
        if Settings.ESP then
            CreateESP(player)
        end
    end)
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

-- Initialize ESP for existing players
for _, player in pairs(Players:GetPlayers()) do
    if player.Character then
        CreateESP(player)
    end
end

print("Steal a Brainrot Script Loaded!")
print("Features: Auto Farm, Auto Steal, Auto Collect, ESP")
