-- Executor Script - Anti-Aim Battles Edition (SHARP JITTER VERSION)
-- Works with ANY executor, FE compatible, everyone sees your spins!
-- Press F6 to toggle, GUI on screen, fully customizable

local player = game.Players.LocalPlayer
local mouse = player:GetMouse()
local runService = game:GetService("RunService")
local userInputService = game:GetService("UserInputService")

-- Settings
local settings = {
    pitch = "None",  -- "Up", "None", "Down"
    yaw = "Backwards", -- "AtTargets", "Backwards", "LocalView"
    yawJitter = 0,
    active = false
}

-- SHARP JITTER VARIABLES
local lastJitterUpdate = 0
local currentSharpJitter = 0
local jitterUpdateSpeed = 0.035  -- How fast it changes (lower = more spaz/sharp)

-- Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AntiAimBattles"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 300, 0, 380)
mainFrame.Position = UDim2.new(0.5, -150, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Make it draggable
local dragging = false
local dragInput
local dragStart
local startPos

mainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

userInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Title
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.Text = "🤪 ANTI-AIM BATTLES 🤪"
title.TextColor3 = Color3.fromRGB(255, 100, 100)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = mainFrame

-- Pitch Section
local pitchLabel = Instance.new("TextLabel")
pitchLabel.Size = UDim2.new(1, 0, 0, 25)
pitchLabel.Position = UDim2.new(0, 0, 0, 45)
pitchLabel.Text = "PITCH:"
pitchLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
pitchLabel.BackgroundTransparency = 1
pitchLabel.Font = Enum.Font.Gotham
pitchLabel.TextSize = 14
pitchLabel.Parent = mainFrame

local pitchButtons = Instance.new("Frame")
pitchButtons.Size = UDim2.new(1, 0, 0, 30)
pitchButtons.Position = UDim2.new(0, 0, 0, 70)
pitchButtons.BackgroundTransparency = 1
pitchButtons.Parent = mainFrame

local pitchOptions = {"Up", "None", "Down"}
for i, option in ipairs(pitchOptions) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, -5, 1, -5)
    btn.Position = UDim2.new((i-1) * 0.34, 0, 0, 0)
    btn.Text = option
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 12
    btn.BorderSizePixel = 0
    btn.Parent = pitchButtons
    
    btn.MouseButton1Click:Connect(function()
        settings.pitch = option
        for _, b in pairs(pitchButtons:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            end
        end
        btn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
    end)
    
    if option == "None" then
        btn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
    end
end

-- Yaw Section
local yawLabel = Instance.new("TextLabel")
yawLabel.Size = UDim2.new(1, 0, 0, 25)
yawLabel.Position = UDim2.new(0, 0, 0, 115)
yawLabel.Text = "YAW:"
yawLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
yawLabel.BackgroundTransparency = 1
yawLabel.Font = Enum.Font.Gotham
yawLabel.TextSize = 14
yawLabel.Parent = mainFrame

local yawButtons = Instance.new("Frame")
yawButtons.Size = UDim2.new(1, 0, 0, 30)
yawButtons.Position = UDim2.new(0, 0, 0, 140)
yawButtons.BackgroundTransparency = 1
yawButtons.Parent = mainFrame

local yawOptions = {"AtTargets", "Backwards", "LocalView"}
for i, option in ipairs(yawOptions) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.3, -5, 1, -5)
    btn.Position = UDim2.new((i-1) * 0.34, 0, 0, 0)
    btn.Text = option
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 11
    btn.BorderSizePixel = 0
    btn.Parent = yawButtons
    
    btn.MouseButton1Click:Connect(function()
        settings.yaw = option
        for _, b in pairs(yawButtons:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            end
        end
        btn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
    end)
    
    if option == "Backwards" then
        btn.BackgroundColor3 = Color3.fromRGB(100, 100, 150)
    end
end

-- Yaw Jitter Slider (unchanged)
local jitterLabel = Instance.new("TextLabel")
jitterLabel.Size = UDim2.new(1, 0, 0, 25)
jitterLabel.Position = UDim2.new(0, 0, 0, 180)
jitterLabel.Text = "YAW JITTER: 0°"
jitterLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
jitterLabel.BackgroundTransparency = 1
jitterLabel.Font = Enum.Font.Gotham
jitterLabel.TextSize = 14
jitterLabel.Parent = mainFrame

local slider = Instance.new("Frame")
slider.Size = UDim2.new(0.8, 0, 0, 4)
slider.Position = UDim2.new(0.1, 0, 0, 210)
slider.BackgroundColor3 = Color3.fromRGB(80, 80, 90)
slider.BorderSizePixel = 0
slider.Parent = mainFrame

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = slider

local knob = Instance.new("TextButton")
knob.Size = UDim2.new(0, 12, 0, 12)
knob.Position = UDim2.new(0.5, -6, 0.5, -6)
knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
knob.BorderSizePixel = 0
knob.Text = ""
knob.Parent = slider

local sliderDragging = false

knob.MouseButton1Down:Connect(function() sliderDragging = true end)
userInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then sliderDragging = false end
end)

local function updateSlider(value)
    local percent = (value + 180) / 360
    sliderFill.Size = UDim2.new(percent, 0, 1, 0)
    knob.Position = UDim2.new(percent, -6, 0.5, -6)
    jitterLabel.Text = string.format("YAW JITTER: %.0f°", value)
    settings.yawJitter = value
end

userInputService.InputChanged:Connect(function(input)
    if sliderDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local sliderAbsPos = slider.AbsolutePosition
        local sliderWidth = slider.AbsoluteSize.X
        local mouseX = input.Position.X
        local percent = math.clamp((mouseX - sliderAbsPos.X) / sliderWidth, 0, 1)
        local newValue = -180 + (percent * 360)
        updateSlider(newValue)
    end
end)

updateSlider(0)

-- Activation Display
local activeLabel = Instance.new("TextLabel")
activeLabel.Size = UDim2.new(1, 0, 0, 40)
activeLabel.Position = UDim2.new(0, 0, 0, 240)
activeLabel.Text = "🔴 INACTIVE (Press F6)"
activeLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
activeLabel.BackgroundTransparency = 1
activeLabel.Font = Enum.Font.GothamBold
activeLabel.TextSize = 14
activeLabel.Parent = mainFrame

local psText = Instance.new("TextLabel")
psText.Size = UDim2.new(1, 0, 0, 50)
psText.Position = UDim2.new(0, 0, 0, 290)
psText.Text = "P.S. Press F6 to activate anti-aim!\nEveryone sees your silly spins!"
psText.TextColor3 = Color3.fromRGB(150, 150, 150)
psText.BackgroundTransparency = 1
psText.Font = Enum.Font.Gotham
psText.TextSize = 10
psText.Parent = mainFrame

-- Anti-Aim Logic
local function getNearestPlayer(rootPart)
    local closest = nil
    local closestDist = 1000
    for _, otherPlayer in pairs(game.Players:GetPlayers()) do
        if otherPlayer ~= player then
            local otherChar = otherPlayer.Character
            if otherChar and otherChar:FindFirstChild("HumanoidRootPart") then
                local dist = (otherChar.HumanoidRootPart.Position - rootPart.Position).Magnitude
                if dist < closestDist then
                    closestDist = dist
                    closest = otherPlayer
                end
            end
        end
    end
    return closest
end

-- Main loop with SHARP JITTER (no smooth sine wave!)
runService.RenderStepped:Connect(function()
    if not settings.active then return end
    
    local character = player.Character
    if not character then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local targetYaw = 0
    
    if settings.yaw == "Backwards" then
        targetYaw = 180
    elseif settings.yaw == "AtTargets" then
        local target = getNearestPlayer(rootPart)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            local targetPos = target.Character.HumanoidRootPart.Position
            local direction = (targetPos - rootPart.Position).Unit
            targetYaw = math.deg(math.atan2(direction.X, direction.Z))
        end
    elseif settings.yaw == "LocalView" then
        local camera = workspace.CurrentCamera
        targetYaw = camera.CFrame:toEulerAnglesXYZ()
    end
    
    -- SHARP JITTER - Random snap changes instead of smooth sine wave
    if settings.yawJitter ~= 0 then
        local now = tick()
        if now - lastJitterUpdate > jitterUpdateSpeed then
            lastJitterUpdate = now
            -- Random sharp angle within range (instant teleport-level snapping)
            currentSharpJitter = (math.random() * 2 - 1) * settings.yawJitter
        end
        targetYaw = targetYaw + currentSharpJitter
    end
    
    -- Pitch (limited to prevent flying, but kept at original values per your request)
    local targetPitch = 0
    if settings.pitch == "Up" then
        targetPitch = -90
    elseif settings.pitch == "Down" then
        targetPitch = 90
    end
    
    -- Apply CFrame (replicates to all players automatically!)
    rootPart.CFrame = CFrame.new(rootPart.Position) * CFrame.Angles(math.rad(targetPitch), math.rad(targetYaw), 0)
end)

-- Toggle on F6
userInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.F6 then
        settings.active = not settings.active
        if settings.active then
            activeLabel.Text = "🟢 ACTIVE! SPIN TO WIN! 🟢"
            activeLabel.TextColor3 = Color3.fromRGB(100, 255, 100)
            print("🤪 ANTI-AIM ACTIVATED - Get ready to spin! 🤪")
        else
            activeLabel.Text = "🔴 INACTIVE (Press F6)"
            activeLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
            print("Anti-Aim deactivated. You're boring now.")
        end
    end
end)

print("✅ Anti-Aim Battles script loaded! (SHARP JITTER EDITION)")
print("💡 Press F6 to toggle, drag the GUI anywhere, have fun spinning!")
print("⚡ Jitter is now SHARP and SNAPPY - no smooth wobbles!")
