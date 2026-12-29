-- HAVRIX | PHANTOM NEON - 15s Intro
-- Client-side visual intro only. No remote calls, combat, ESP, or game manipulation.
-- Compatible with Roblox client environments that support gethui() (Delta may vary by version).

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then return end

local parent
pcall(function()
    if typeof(gethui) == "function" then
        parent = gethui()
    end
end)
parent = parent or player:WaitForChild("PlayerGui")

local old = parent:FindFirstChild("HAVRIX_INTRO_15S")
if old then old:Destroy() end

local startedAt = os.clock()

local gui = Instance.new("ScreenGui")
gui.Name = "HAVRIX_INTRO_15S"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.DisplayOrder = 999
gui.Parent = parent

local function make(class, props, into)
    local obj = Instance.new(class)
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = into
    return obj
end

local bg = make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(5, 3, 12),
    BorderSizePixel = 0
}, gui)

local gradient = make("UIGradient", {
    Rotation = 25,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 3, 20)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(24, 5, 43)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 3, 12))
    })
}, bg)

local glow = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.48),
    Size = UDim2.fromScale(0.12, 0.12),
    BackgroundColor3 = Color3.fromRGB(153, 48, 255),
    BackgroundTransparency = 0.25,
    BorderSizePixel = 0
}, bg)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, glow)
make("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(1, 1)
    })
}, glow)

local ring = make("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.47),
    Size = UDim2.fromOffset(40, 40),
    BackgroundTransparency = 1
}, bg)
make("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
local ringStroke = make("UIStroke", {
    Color = Color3.fromRGB(190, 85, 255),
    Thickness = 3,
    Transparency = 0.05
}, ring)

local crest = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.36),
    Size = UDim2.fromScale(0.3, 0.2),
    BackgroundTransparency = 1,
    Text = "♛",
    TextColor3 = Color3.fromRGB(222, 190, 255),
    TextTransparency = 1,
    TextScaled = true,
    Font = Enum.Font.GothamBlack
}, bg)

local title = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.58),
    Size = UDim2.fromScale(0.8, 0.17),
    BackgroundTransparency = 1,
    Text = "HAVRIX",
    TextColor3 = Color3.fromRGB(245, 235, 255),
    TextTransparency = 1,
    TextScaled = true,
    Font = Enum.Font.GothamBlack
}, bg)
make("UIStroke", {Color = Color3.fromRGB(154, 48, 255), Thickness = 2, Transparency = 0.15}, title)
make("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(201, 139, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(125, 40, 255))
    })
}, title)

local subtitle = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.7),
    Size = UDim2.fromScale(0.7, 0.06),
    BackgroundTransparency = 1,
    Text = "P H A N T O M   N E O N",
    TextColor3 = Color3.fromRGB(205, 150, 255),
    TextTransparency = 1,
    TextScaled = true,
    Font = Enum.Font.GothamBold
}, bg)

local message = make("TextLabel", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.84),
    Size = UDim2.fromScale(0.8, 0.06),
    BackgroundTransparency = 1,
    Text = "POWER BY PASSION  •  JOIN THE LEGEND",
    TextColor3 = Color3.fromRGB(190, 165, 220),
    TextTransparency = 1,
    TextScaled = true,
    Font = Enum.Font.GothamMedium
}, bg)

local function tween(obj, duration, props, style, direction)
    local t = TweenService:Create(obj,
        TweenInfo.new(duration, style or Enum.EasingStyle.Quart,
            direction or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- 0-3s: energy core forms
tween(glow, 2.2, {Size = UDim2.fromScale(0.72, 0.72), BackgroundTransparency = 0.72})
tween(ring, 2.0, {Size = UDim2.fromScale(0.48, 0.48)}, Enum.EasingStyle.Back)
task.wait(1.0)

-- 3-6s: crest reveal
tween(crest, 1.3, {TextTransparency = 0, Position = UDim2.fromScale(0.5, 0.34)})
tween(ringStroke, 1.0, {Thickness = 5, Transparency = 0.12})
task.wait(1.8)

-- 6-10s: HAVRIX title reveal
tween(title, 1.4, {TextTransparency = 0, Position = UDim2.fromScale(0.5, 0.57)}, Enum.EasingStyle.Back)
task.wait(1.2)
tween(subtitle, 1.0, {TextTransparency = 0})
task.wait(1.0)

-- 10-13s: tagline and pulse
tween(message, 1.0, {TextTransparency = 0})
tween(glow, 1.0, {Size = UDim2.fromScale(0.9, 0.9), BackgroundTransparency = 0.82})
tween(ring, 1.0, {Size = UDim2.fromScale(0.56, 0.56)})
task.wait(2.0)

-- 13-15s: hold until the 15-second mark, then fade out cleanly
local remaining = 15 - (os.clock() - startedAt) - 0.9
if remaining > 0 then task.wait(remaining) end
for _, obj in ipairs({title, crest, subtitle, message}) do
    tween(obj, 0.8, {TextTransparency = 1})
end
tween(ringStroke, 0.8, {Transparency = 1})
tween(glow, 0.8, {BackgroundTransparency = 1})
tween(bg, 0.9, {BackgroundTransparency = 1})
task.wait(0.95)
gui:Destroy()
