
-- HAVRIX 3D NEON INTRO
-- Roblox LocalScript

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "HAVRIX_INTRO"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local container = Instance.new("Frame")
container.Size = UDim2.fromScale(1, 1)
container.BackgroundTransparency = 1
container.Parent = gui

local text = Instance.new("TextLabel")
text.Size = UDim2.fromOffset(650, 150)
text.Position = UDim2.fromScale(0.5, 0.5)
text.AnchorPoint = Vector2.new(0.5, 0.5)
text.BackgroundTransparency = 1
text.Text = "HAVRIX"
text.TextColor3 = Color3.fromRGB(255, 255, 255)
text.TextStrokeColor3 = Color3.fromRGB(155, 40, 255)
text.TextStrokeTransparency = 0
text.Font = Enum.Font.GothamBlack
text.TextScaled = true
text.Rotation = -25
text.Parent = container

local glow = Instance.new("UIStroke")
glow.Thickness = 3
glow.Color = Color3.fromRGB(170, 50, 255)
glow.Parent = text

-- Bắt đầu từ xa
text.Size = UDim2.fromOffset(20, 10)
text.TextTransparency = 1
text.Position = UDim2.fromScale(0.5, 0.5)

-- Bay vào giữa và xoay
local intro = TweenService:Create(
    text,
    TweenInfo.new(
        1.5,
        Enum.EasingStyle.Back,
        Enum.EasingDirection.Out
    ),
    {
        Size = UDim2.fromOffset(650, 150),
        Rotation = 0,
        TextTransparency = 0
    }
)

intro:Play()

-- Neon pulse
task.spawn(function()
    while gui.Parent do
        TweenService:Create(
            glow,
            TweenInfo.new(0.45),
            {Thickness = 7}
        ):Play()
        task.wait(0.45)

        TweenService:Create(
            glow,
            TweenInfo.new(0.45),
            {Thickness = 3}
        ):Play()
        task.wait(0.45)
    end
end)

intro.Completed:Wait()
task.wait(1.5)

-- Xoay và bay biến mất
local outro = TweenService:Create(
    text,
    TweenInfo.new(
        0.9,
        Enum.EasingStyle.Quart,
        Enum.EasingDirection.In
    ),
    {
        Size = UDim2.fromOffset(900, 200),
        Rotation = 180,
        TextTransparency = 1
    }
)

outro:Play()
outro.Completed:Wait()

gui:Destroy()
