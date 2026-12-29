
-- HAVRIX NEON INTRO | DELTA
-- Duration: 10 seconds
-- Purple / White / Black
-- Local visual effects only

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local gui = Instance.new("ScreenGui")
gui.Name = "HAVRIX_INTRO"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local main = Instance.new("Frame")
main.Size = UDim2.fromScale(1,1)
main.BackgroundTransparency = 1
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.fromScale(0.8,0.22)
title.Position = UDim2.fromScale(0.1,0.39)
title.BackgroundTransparency = 1
title.Text = "HAVRIX"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextTransparency = 1
title.TextScaled = true
title.Font = Enum.Font.GothamBlack
title.Rotation = -90
title.Parent = main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(170,0,255)
stroke.Thickness = 3
stroke.Transparency = 1
stroke.Parent = title

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),
    ColorSequenceKeypoint.new(0.5,Color3.fromRGB(170,0,255)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(255,255,255))
})
gradient.Parent = title

-- Purple energy ring
local ring = Instance.new("Frame")
ring.AnchorPoint = Vector2.new(0.5,0.5)
ring.Position = UDim2.fromScale(0.5,0.5)
ring.Size = UDim2.fromScale(0.05,0.05)
ring.BackgroundTransparency = 1
ring.Parent = main

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(1,0)
corner.Parent = ring

local ringStroke = Instance.new("UIStroke")
ringStroke.Color = Color3.fromRGB(190,0,255)
ringStroke.Thickness = 4
ringStroke.Transparency = 0.1
ringStroke.Parent = ring

-- INTRO
TweenService:Create(ring,
    TweenInfo.new(1.5,Enum.EasingStyle.Exponential,Enum.EasingDirection.Out),
    {Size=UDim2.fromScale(0.9,0.9)}
):Play()

TweenService:Create(title,
    TweenInfo.new(1.5,Enum.EasingStyle.Back,Enum.EasingDirection.Out),
    {Rotation=0,TextTransparency=0}
):Play()

TweenService:Create(stroke,
    TweenInfo.new(1.5),
    {Transparency=0}
):Play()

-- Neon pulse and rotation
local running = true
task.spawn(function()
    while running and gui.Parent do
        TweenService:Create(stroke,
            TweenInfo.new(0.5,Enum.EasingStyle.Sine),
            {Thickness=6}
        ):Play()
        task.wait(0.5)
        TweenService:Create(stroke,
            TweenInfo.new(0.5,Enum.EasingStyle.Sine),
            {Thickness=2}
        ):Play()
        task.wait(0.5)
    end
end)

task.wait(6)

-- EXIT: rotate and disappear
local exit = TweenService:Create(title,
    TweenInfo.new(1.5,Enum.EasingStyle.Quint,Enum.EasingDirection.In),
    {Rotation=180,TextTransparency=1}
)

local exitStroke = TweenService:Create(stroke,
    TweenInfo.new(1.5),
    {Transparency=1}
)

local exitRing = TweenService:Create(ring,
    TweenInfo.new(1.5),
    {Size=UDim2.fromScale(1.3,1.3)}
)

exit:Play()
exitStroke:Play()
exitRing:Play()

task.wait(1.6)
running = false
gui:Destroy()
