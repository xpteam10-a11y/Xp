--[================================================================]--
--  ROBLOX LUAU CLEAN MODULAR CONTROL MENU SCRIPT                   --
--  Target: Delta Executor / Roblox Environment                    --
--[================================================================]--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Tránh tạo trùng lặp UI khi chạy lại script
if CoreGui:FindFirstChild("CleanControlMenu") then
    CoreGui.CleanControlMenu:Destroy()
end

-- =============================================================
-- PHẦN 1: GIAO DIỆN (UI SETUP)
-- =============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "CleanControlMenu"
ScreenGui.ResetOnSpawn = false
local success, err = pcall(function()
    ScreenGui.Parent = CoreGui
end)
if not success then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Main Frame (Menu)
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 320, 0, 400)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

-- Top Bar (Tiêu đề & Nút thu nhỏ)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 8)
TopBarCorner.Parent = TopBar

local TopBarFix = Instance.new("Frame")
TopBarFix.Size = UDim2.new(1, 0, 0, 5)
TopBarFix.Position = UDim2.new(0, 0, 1, -5)
TopBarFix.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
TopBarFix.BorderSizePixel = 0
TopBarFix.Parent = TopBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -40, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Control Menu - Delta"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 14
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TopBar

local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 25, 0, 25)
MinimizeBtn.Position = UDim2.new(1, -30, 0, 5)
MinimizeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
MinimizeBtn.Text = "-"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextSize = 16
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Parent = TopBar

local MinBtnCorner = Instance.new("UICorner")
MinBtnCorner.CornerRadius = UDim.new(0, 4)
MinBtnCorner.Parent = MinimizeBtn

-- Floating Icon (Nút mở lại khi thu nhỏ)
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "FloatingBtn"
FloatingBtn.Size = UDim2.new(0, 45, 0, 45)
FloatingBtn.Position = UDim2.new(0, 20, 0.5, -22)
FloatingBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
FloatingBtn.Text = "UI"
FloatingBtn.TextColor3 = Color3.fromRGB(0, 255, 128)
FloatingBtn.TextSize = 14
FloatingBtn.Font = Enum.Font.GothamBold
FloatingBtn.Visible = false
FloatingBtn.Parent = ScreenGui

local FloatCorner = Instance.new("UICorner")
FloatCorner.CornerRadius = UDim.new(0, 8)
FloatCorner.Parent = FloatingBtn

-- Container chứa các tính năng
local Container = Instance.new("ScrollingFrame")
Container.Name = "Container"
Container.Size = UDim2.new(1, -16, 1, -45)
Container.Position = UDim2.new(0, 8, 0, 40)
Container.BackgroundTransparency = 1
Container.BorderSizePixel = 0
Container.CanvasSize = UDim2.new(0, 0, 0, 320)
Container.ScrollBarThickness = 4
Container.Parent = MainFrame

-- Trạng thái tính năng
local states = {
    Fly = false,
    FlySpeed = 50,
    NoClip = false,
    FixLag = false,
    ESP = false
}

-- =============================================================
-- PHẦN 2: XỬ LÝ KÉO THẢ & THU NHỎ (DRAG & MINIMIZE LOGIC)
-- =============================================================
local dragging, dragInput, dragStart, startPos

TopBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

RunService.RenderStepped:Connect(function()
    if dragging and dragInput then
        local delta = dragInput.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Kéo thả cho Floating Icon khi thu nhỏ
local floatDragging, floatDragInput, floatDragStart, floatStartPos
FloatingBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatDragging = true
        floatDragStart = input.Position
        floatStartPos = FloatingBtn.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then floatDragging = false end
        end)
    end
end)

FloatingBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        floatDragInput = input
    end
end)

RunService.RenderStepped:Connect(function()
    if floatDragging and floatDragInput then
        local delta = floatDragInput.Position - floatDragStart
        FloatingBtn.Position = UDim2.new(floatStartPos.X.Scale, floatStartPos.X.Offset + delta.X, floatStartPos.Y.Scale, floatStartPos.Y.Offset + delta.Y)
    end
end)

MinimizeBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    FloatingBtn.Visible = true
end)

FloatingBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = true
    FloatingBtn.Visible = false
end)

-- Hàm tạo UI Toggle chuẩn hóa
local function CreateToggle(name, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 35)
    btn.Position = UDim2.new(0, 0, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    btn.Text = "  " .. name .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(200, 200, 200)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamMedium
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = Container

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    local active = false
    btn.MouseButton1Click:Connect(function()
        active = not active
        btn.TextColor3 = active and Color3.fromRGB(0, 255, 128) or Color3.fromRGB(200, 200, 200)
        btn.BackgroundColor3 = active and Color3.fromRGB(45, 55, 45) or Color3.fromRGB(35, 35, 35)
        btn.Text = "  " .. name .. ": " .. (active and "ON" or "OFF")
        callback(active)
    end)
    return btn
end

-- =============================================================
-- PHẦN 3: LOGIC CHỨC NĂNG (FEATURE LOGIC & CLEANUP)
-- =============================================================

-- 1. Fly Air
local flyConnection
CreateToggle("Fly Air", 0, function(active)
    states.Fly = active
    local character = LocalPlayer.Character
    if not character then return end
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChild("Humanoid")
    
    if states.Fly then
        if humanoidRootPart and humanoid then
            humanoid.PlatformStand = true
            local bg = Instance.new("BodyGyro", humanoidRootPart)
            bg.Name = "SafeFlyGyro"
            bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
            bg.CFrame = humanoidRootPart.CFrame
            
            local bv = Instance.new("BodyVelocity", humanoidRootPart)
            bv.Name = "SafeFlyVelocity"
            bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
            bv.Velocity = Vector3.new(0, 0, 0)
            
            flyConnection = RunService.RenderStepped:Connect(function()
                if not states.Fly or not humanoidRootPart.Parent then return end
                local camCFrame = Camera.CFrame
                local moveDir = Vector3.new(0, 0, 0)
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 1, 0) end
                
                if moveDir.Magnitude > 0 then
                    bv.Velocity = moveDir.Unit * states.FlySpeed
                else
                    bv.Velocity = Vector3.new(0, 0.1, 0)
                end
                bg.CFrame = camCFrame
            end)
        end
    else
        if flyConnection then flyConnection:Disconnect() end
        if humanoidRootPart then
            if humanoidRootPart:FindFirstChild("SafeFlyGyro") then humanoidRootPart.SafeFlyGyro:Destroy() end
            if humanoidRootPart:FindFirstChild("SafeFlyVelocity") then humanoidRootPart.SafeFlyVelocity:Destroy() end
        end
        if humanoid then humanoid.PlatformStand = false end
    end
end)

-- Slider tốc độ Fly
local speedLabel = Instance.new("TextLabel")
speedLabel.Size = UDim2.new(1, 0, 0, 20)
speedLabel.Position = UDim2.new(0, 0, 0, 42)
speedLabel.BackgroundTransparency = 1
speedLabel.Text = "Fly Speed: 50"
speedLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
speedLabel.TextSize = 12
speedLabel.Font = Enum.Font.Gotham
speedLabel.TextXAlignment = Enum.TextXAlignment.Left
speedLabel.Parent = Container

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(1, 0, 0, 28)
speedBox.Position = UDim2.new(0, 0, 0, 64)
speedBox.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
speedBox.Text = "50"
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.TextSize = 13
speedBox.Font = Enum.Font.Gotham
speedBox.Parent = Container

local sbCorner = Instance.new("UICorner")
sbCorner.CornerRadius = UDim.new(0, 6)
sbCorner.Parent = speedBox

speedBox.FocusLost:Connect(function()
    local val = tonumber(speedBox.Text)
    if val then
        states.FlySpeed = math.clamp(val, 10, 500)
        speedBox.Text = tostring(states.FlySpeed)
        speedLabel.Text = "Fly Speed: " .. states.FlySpeed
    else
        speedBox.Text = tostring(states.FlySpeed)
    end
end)

-- 2. No Clip
local noclipConnection
CreateToggle("No Clip", 102, function(active)
    states.NoClip = active
    if states.NoClip then
        noclipConnection = RunService.Stepped:Connect(function()
            local character = LocalPlayer.Character
            if character then
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if noclipConnection then noclipConnection:Disconnect() end
        local character = LocalPlayer.Character
        if character then
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
end)

-- 3. Fix Lag Optimizer
CreateToggle("Fix Lag Optimizer", 147, function(active)
    states.FixLag = active
    if states.FixLag then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Fire") or obj:IsA("Smoke") then
                obj.Enabled = false
            end
        end
        local lighting = game:GetService("Lighting")
        for _, fx in ipairs(lighting:GetChildren()) do
            if fx:IsA("PostEffect") then
                fx.Enabled = false
            end
        end
    end
end)

-- 4. ESP Line Player
local espTracers = {}
local function RemoveTracer(player)
    if espTracers[player] then
        espTracers[player]:Remove()
        espTracers[player] = nil
    end
end

CreateToggle("ESP Line Player", 192, function(active)
    states.ESP = active
    if not states.ESP then
        for player, _ in pairs(espTracers) do
            RemoveTracer(player)
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if not states.ESP then return end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            if not espTracers[player] then
                local line = Drawing.new("Line")
                line.Visible = false
                line.Color = Color3.fromRGB(255, 0, 0)
                line.Thickness = 1.5
                line.Transparency = 1
                espTracers[player] = line
            end
            
            local tracer = espTracers[player]
            local char = player.Character
            if char and char:FindFirstChild("HumanoidRootPart") and char:FindFirstChild("Humanoid") and char.Humanoid.Health > 0 then
                local rootPart = char.HumanoidRootPart
                local vector, onScreen = Camera:WorldToViewportPoint(rootPart.Position)
                if onScreen then
                    tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    tracer.To = Vector2.new(vector.X, vector.Y)
                    tracer.Visible = true
                else
                    tracer.Visible = false
                end
            else
                tracer.Visible = false
            end
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    RemoveTracer(player)
end)

-- Dọn dẹp toàn bộ khi hủy ScreenGui
ScreenGui.AncestryChanged:Connect(function(_, parent)
    if not parent then
        if flyConnection then flyConnection:Disconnect() end
        if noclipConnection then noclipConnection:Disconnect() end
        for player, _ in pairs(espTracers) do
            RemoveTracer(player)
        end
    end
end)
