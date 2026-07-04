-- =====================================================
--  [FPS] FLICK SCRIPT v1.0 (DeepSeek Edition)
--  Features: Aimbot, ESP, Menu Toggle with Floating Button
--  For Executor: Delta, Solara, etc.
-- =====================================================

-- // Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local player = Players.LocalPlayer
local mouse = player:GetMouse()

-- // Settings
local Settings = {
    Aimbot = {
        Enabled = true,
        TeamCheck = true,
        WallCheck = false,
        Part = "Head",        -- "Head" or "HumanoidRootPart"
        FOV = 180,            -- in degrees
        Smoothness = 0.3,
        SilentAim = false,    -- if true, no visual rotation
        AutoShoot = false,
        Keybind = "Q"         -- key to toggle aimbot (optional)
    },
    ESP = {
        Enabled = true,
        Boxes = true,
        Names = true,
        HealthBars = true,
        Distance = true,
        Tracers = false,
        TeamColor = true
    },
    Misc = {
        AntiAFK = false,
        NoRecoil = false
    }
}

-- // State
local MenuVisible = true
local FloatingButtonVisible = false
local target = nil

-- // Create GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "DeepSeekFlickGUI"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

-- // Main Frame (Menu)
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 380, 0, 480)
mainFrame.Position = UDim2.new(0.5, -190, 0.5, -240)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.1
mainFrame.BorderSizePixel = 0
mainFrame.ClipsDescendants = true
mainFrame.Visible = true
mainFrame.Parent = screenGui

-- Round corners
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 12)
mainCorner.Parent = mainFrame

-- // Title Bar (for dragging)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 35)
titleBar.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
titleBar.BorderSizePixel = 0
titleBar.Parent = mainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 12)
titleCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -60, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ DeepSeek Flick v1.0"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 16
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- // Close Button (inside title bar)
local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 30)
closeBtn.Position = UDim2.new(1, -40, 0, 3)
closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
closeBtn.BorderSizePixel = 0
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 16
closeBtn.Parent = titleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 6)
closeCorner.Parent = closeBtn

-- // Floating Button (appears when menu is closed)
local floatBtn = Instance.new("ImageButton")
floatBtn.Size = UDim2.new(0, 55, 0, 55)
floatBtn.Position = UDim2.new(1, -70, 0, 20)
floatBtn.BackgroundColor3 = Color3.fromRGB(30, 144, 255)
floatBtn.BorderSizePixel = 0
floatBtn.Image = "rbxassetid://6031090976" -- nice circle icon (or use text)
floatBtn.ImageColor3 = Color3.fromRGB(255, 255, 255)
floatBtn.Visible = false
floatBtn.Parent = screenGui

local floatCorner = Instance.new("UICorner")
floatCorner.CornerRadius = UDim.new(1, 0)
floatCorner.Parent = floatBtn

-- Add a label inside floating button (since ImageButton can have text)
local floatLabel = Instance.new("TextLabel")
floatLabel.Size = UDim2.new(1, 0, 1, 0)
floatLabel.BackgroundTransparency = 1
floatLabel.Text = "⚡"
floatLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
floatLabel.Font = Enum.Font.GothamBold
floatLabel.TextSize = 30
floatLabel.Parent = floatBtn

-- // Toggle functions
local function toggleMenu(show)
    MenuVisible = show
    mainFrame.Visible = show
    floatBtn.Visible = not show
end

closeBtn.MouseButton1Click:Connect(function()
    toggleMenu(false)
end)

floatBtn.MouseButton1Click:Connect(function()
    toggleMenu(true)
end)

-- // Drag functionality
local dragging = false
local dragStart, startPos

titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = mainFrame.Position
    end
end)

titleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        mainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- // Create UI Elements (Tabs, Buttons, etc.)
local function createToggleButton(parent, text, row, col, setting, settingTable)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.42, 0, 0, 30)
    btn.Position = UDim2.new(0.05 + col * 0.48, 0, 0.12 + row * 0.075, 0)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    btn.BorderSizePixel = 0
    btn.Text = "⏹ " .. text
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.Font = Enum.Font.GothamSemibold
    btn.TextSize = 12
    btn.Parent = parent

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        local val = settingTable[setting]
        settingTable[setting] = not val
        if val then
            btn.BackgroundColor3 = Color3.fromRGB(0, 180, 70)
            btn.Text = "▶ " .. text
        else
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
            btn.Text = "⏹ " .. text
        end
    end)
    return btn
end

-- Aimbot section
local aimLabel = Instance.new("TextLabel")
aimLabel.Size = UDim2.new(0.9, 0, 0, 20)
aimLabel.Position = UDim2.new(0.05, 0, 0.08, 0)
aimLabel.BackgroundTransparency = 1
aimLabel.Text = "🎯 Aimbot Settings"
aimLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
aimLabel.Font = Enum.Font.GothamBold
aimLabel.TextSize = 14
aimLabel.TextXAlignment = Enum.TextXAlignment.Left
aimLabel.Parent = mainFrame

createToggleButton(mainFrame, "Enabled", 1, 0, "Enabled", Settings.Aimbot)
createToggleButton(mainFrame, "Team Check", 1, 1, "TeamCheck", Settings.Aimbot)
createToggleButton(mainFrame, "Wall Check", 2, 0, "WallCheck", Settings.Aimbot)
createToggleButton(mainFrame, "Auto Shoot", 2, 1, "AutoShoot", Settings.Aimbot)
createToggleButton(mainFrame, "Silent Aim", 3, 0, "SilentAim", Settings.Aimbot)

-- ESP section
local espLabel = Instance.new("TextLabel")
espLabel.Size = UDim2.new(0.9, 0, 0, 20)
espLabel.Position = UDim2.new(0.05, 0, 0.28, 0)
espLabel.BackgroundTransparency = 1
espLabel.Text = "👁️ ESP Settings"
espLabel.TextColor3 = Color3.fromRGB(200, 255, 200)
espLabel.Font = Enum.Font.GothamBold
espLabel.TextSize = 14
espLabel.TextXAlignment = Enum.TextXAlignment.Left
espLabel.Parent = mainFrame

createToggleButton(mainFrame, "ESP Enabled", 4, 0, "Enabled", Settings.ESP)
createToggleButton(mainFrame, "Boxes", 4, 1, "Boxes", Settings.ESP)
createToggleButton(mainFrame, "Names", 5, 0, "Names", Settings.ESP)
createToggleButton(mainFrame, "Health Bars", 5, 1, "HealthBars", Settings.ESP)
createToggleButton(mainFrame, "Distance", 6, 0, "Distance", Settings.ESP)
createToggleButton(mainFrame, "Tracers", 6, 1, "Tracers", Settings.ESP)

-- Misc
local miscLabel = Instance.new("TextLabel")
miscLabel.Size = UDim2.new(0.9, 0, 0, 20)
miscLabel.Position = UDim2.new(0.05, 0, 0.48, 0)
miscLabel.BackgroundTransparency = 1
miscLabel.Text = "⚙️ Misc"
miscLabel.TextColor3 = Color3.fromRGB(255, 200, 200)
miscLabel.Font = Enum.Font.GothamBold
miscLabel.TextSize = 14
miscLabel.TextXAlignment = Enum.TextXAlignment.Left
miscLabel.Parent = mainFrame

createToggleButton(mainFrame, "Anti AFK", 7, 0, "AntiAFK", Settings.Misc)
createToggleButton(mainFrame, "No Recoil", 7, 1, "NoRecoil", Settings.Misc)

-- Status label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 20)
statusLabel.Position = UDim2.new(0.05, 0, 0.88, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: Ready"
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

-- // ========== CORE FUNCTIONS ==========

-- Helper to get valid enemies
local function getValidEnemies()
    local enemies = {}
    for _, v in ipairs(Players:GetPlayers()) do
        if v ~= player then
            if Settings.Aimbot.TeamCheck and v.Team == player.Team then
                continue
            end
            local char = v.Character
            if char and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                table.insert(enemies, v)
            end
        end
    end
    return enemies
end

-- Get closest enemy to crosshair
local function getClosestEnemy()
    local enemies = getValidEnemies()
    local closest = nil
    local minAngle = math.huge

    for _, enemy in ipairs(enemies) do
        local char = enemy.Character
        local part = char:FindFirstChild(Settings.Aimbot.Part) or char:FindFirstChild("Head")
        if not part then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end

        -- Check wall
        if Settings.Aimbot.WallCheck then
            local ray = Ray.new(Camera.CFrame.Position, (part.Position - Camera.CFrame.Position).Unit * 1000)
            local hit = Workspace:FindPartOnRay(ray, player.Character)
            if hit and hit:IsDescendantOf(char) == false then
                continue
            end
        end

        local vector = (part.Position - Camera.CFrame.Position).Unit
        local angle = math.deg(math.acos(Camera.CFrame.LookVector:Dot(vector)))
        if angle < minAngle and angle <= Settings.Aimbot.FOV then
            minAngle = angle
            closest = enemy
        end
    end
    return closest
end

-- Smooth aim
local function smoothAim(targetPos)
    if not targetPos then return end
    local currentCF = Camera.CFrame
    local lookAt = CFrame.new(Camera.CFrame.Position, targetPos)
    local newCF = currentCF:Lerp(lookAt, Settings.Aimbot.Smoothness)
    if not Settings.Aimbot.SilentAim then
        Camera.CFrame = newCF
    end
    return newCF
end

-- Auto shoot (simulate click)
local function autoShoot()
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, true, game, 0)
    task.wait(0.05)
    VirtualInputManager:SendMouseButtonEvent(0, 0, 0, false, game, 0)
end

-- // Main Loop
RunService.RenderStepped:Connect(function()
    if not Settings.Aimbot.Enabled then return end

    local enemy = getClosestEnemy()
    if enemy then
        target = enemy
        local char = enemy.Character
        local part = char:FindFirstChild(Settings.Aimbot.Part) or char:FindFirstChild("Head")
        if part then
            if Settings.Aimbot.SilentAim then
                -- Silent aim: modify mouse position (for aimbot that doesn't move camera)
                -- In many games, silent aim works by redirecting the mouse hit position.
                -- We'll just set mouse position to target screen position.
                local screenPos = Camera:WorldToViewportPoint(part.Position)
                if screenPos then
                    mouse.X = screenPos.X
                    mouse.Y = screenPos.Y
                end
            else
                smoothAim(part.Position)
            end

            if Settings.Aimbot.AutoShoot then
                autoShoot()
            end
        end
    else
        target = nil
    end
end)

-- // ESP Loop (separate)
RunService.RenderStepped:Connect(function()
    if not Settings.ESP.Enabled then return end

    for _, enemy in ipairs(Players:GetPlayers()) do
        if enemy == player then continue end
        if Settings.Aimbot.TeamCheck and enemy.Team == player.Team then continue end

        local char = enemy.Character
        if not char then continue end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then continue end

        local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
        if not onScreen then continue end

        -- Create ESP elements (using BillboardGuys or Drawings)
        -- Since we can't use Drawing API in every executor, we'll use BillboardGui for simplicity.
        -- But for better performance, we can use Drawing objects if available.
        -- We'll implement simple BillboardGui for health bar and name.

        -- We'll use existing parts or create new ones? This is complex.
        -- For simplicity, we'll rely on existing highlights or we can create simple text labels.
        -- But in many executors, Drawing is not available. So we'll use highlight and billboardgui.
        -- Since we need a quick solution, I'll add a basic highlight and name tag using BillboardGui.

        -- Highlight (box)
        if Settings.ESP.Boxes then
            local highlight = char:FindFirstChild("ESP_Box")
            if not highlight then
                highlight = Instance.new("Highlight")
                highlight.Name = "ESP_Box"
                highlight.FillColor = Settings.Aimbot.TeamCheck and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                highlight.FillTransparency = 0.3
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.OutlineTransparency = 0.5
                highlight.Parent = char
            end
        else
            local highlight = char:FindFirstChild("ESP_Box")
            if highlight then highlight:Destroy() end
        end

        -- Name and Health (BillboardGui)
        if Settings.ESP.Names or Settings.ESP.HealthBars then
            local bill = char:FindFirstChild("ESP_Billboard")
            if not bill then
                bill = Instance.new("BillboardGui")
                bill.Name = "ESP_Billboard"
                bill.Adornee = hrp
                bill.Size = UDim2.new(0, 100, 0, 40)
                bill.StudsOffset = Vector3.new(0, 3, 0)
                bill.Parent = char

                local nameLabel = Instance.new("TextLabel")
                nameLabel.Name = "Name"
                nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
                nameLabel.BackgroundTransparency = 1
                nameLabel.Text = ""
                nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                nameLabel.Font = Enum.Font.GothamBold
                nameLabel.TextSize = 14
                nameLabel.Parent = bill

                local healthBar = Instance.new("Frame")
                healthBar.Name = "Health"
                healthBar.Size = UDim2.new(0.8, 0, 0.3, 0)
                healthBar.Position = UDim2.new(0.1, 0, 0.6, 0)
                healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
                healthBar.BorderSizePixel = 0
                healthBar.Parent = bill

                local healthBg = Instance.new("Frame")
                healthBg.Size = UDim2.new(1, 0, 1, 0)
                healthBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                healthBg.BorderSizePixel = 0
                healthBg.Parent = healthBar

                -- Move health bar to front
                healthBar.ZIndex = 2
                healthBg.ZIndex = 1
            end

            -- Update info
            local nameLabel = bill:FindFirstChild("Name")
            if nameLabel then
                if Settings.ESP.Names then
                    nameLabel.Text = enemy.Name
                else
                    nameLabel.Text = ""
                end
            end

            local healthBar = bill:FindFirstChild("Health")
            if healthBar then
                if Settings.ESP.HealthBars then
                    healthBar.Visible = true
                    local health = hum.Health / hum.MaxHealth
                    healthBar.Size = UDim2.new(0.8 * health, 0, 0.3, 0)
                else
                    healthBar.Visible = false
                end
            end
        end

        -- Distance
        if Settings.ESP.Distance then
            local distLabel = char:FindFirstChild("ESP_Distance")
            if not distLabel then
                distLabel = Instance.new("BillboardGui")
                distLabel.Name = "ESP_Distance"
                distLabel.Adornee = hrp
                distLabel.Size = UDim2.new(0, 50, 0, 20)
                distLabel.StudsOffset = Vector3.new(0, -2, 0)
                distLabel.Parent = char

                local text = Instance.new("TextLabel")
                text.Size = UDim2.new(1, 0, 1, 0)
                text.BackgroundTransparency = 1
                text.Text = ""
                text.TextColor3 = Color3.fromRGB(255, 255, 255)
                text.Font = Enum.Font.Gotham
                text.TextSize = 12
                text.Parent = distLabel
            end
            local dist = (hrp.Position - Camera.CFrame.Position).Magnitude
            distLabel.TextLabel.Text = string.format("%.1f m", dist)
        else
            local distLabel = char:FindFirstChild("ESP_Distance")
            if distLabel then distLabel:Destroy() end
        end
    end
end)

-- // Anti-AFK (simple)
task.spawn(function()
    while true do
        task.wait(60)
        if Settings.Misc.AntiAFK then
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
            task.wait(0.1)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.S, false, game)
            task.wait(0.1)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.S, false, game)
        end
    end
end)

-- // No Recoil (simple - adjust camera)
task.spawn(function()
    while true do
        task.wait(0.1)
        if Settings.Misc.NoRecoil then
            -- In some games, recoil is controlled by camera shaking.
            -- We can try to reset camera CFrame every frame, but that might interfere with aimbot.
            -- We'll just set it to a fixed rotation or ignore.
            -- This is a placeholder.
        end
    end
end)

-- // Keybinds (optional)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Tab then
        toggleMenu(not MenuVisible)
    end
end)

-- // Cleanup on character respawn
player.CharacterAdded:Connect(function()
    -- Re-acquire references if needed
    char = player.Character
    hrp = char:WaitForChild("HumanoidRootPart")
end)

print("✅ DeepSeek Flick Script loaded!")
print("📌 Press Tab to open/close menu.")
print("📌 Menu can be dragged by title bar.")
