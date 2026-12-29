--[[
    HAVRIX INTRO V3 (Roblox / Delta Luau Port)
    Chuyển từ kịch bản intro HAVRIX sang GUI animation chạy trực tiếp trong game
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

local ParentGui
pcall(function()
    ParentGui = gethui()
end)
if not ParentGui then
    ParentGui = CoreGui
end

local OldIntro = ParentGui:FindFirstChild("HAVRIX_Intro_V3")
if OldIntro then
    OldIntro:Destroy()
end

-- Cấu hình thời gian & màu (khớp tinh thần bản v3)
local CONFIG = {
    Duration = 7.2,
    ParticleCount = 48,
    LogoAssetId = "", -- Tuỳ chọn: điền "rbxassetid://..." nếu muốn hiện logo tròn ở giữa
    Cyan = Color3.fromRGB(0, 229, 255),
    Purple = Color3.fromRGB(168, 85, 247),
    BrightPurple = Color3.fromRGB(232, 140, 255),
    DarkBg = Color3.fromRGB(5, 6, 18),
    AccentBg = Color3.fromRGB(25, 24, 73),
    White = Color3.fromRGB(235, 240, 255),
    AutoOpenMainUI = true
}

local function Create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local function Clamp01(x)
    return math.clamp(x, 0, 1)
end

local function EaseOutCubic(x)
    x = Clamp01(x)
    return 1 - (1 - x) ^ 3
end

local ScreenGui = Create("ScreenGui", {
    Name = "HAVRIX_Intro_V3",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
    Parent = ParentGui
})

local Root = Create("Frame", {
    Name = "Root",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = CONFIG.DarkBg,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, CONFIG.AccentBg),
        ColorSequenceKeypoint.new(0.5, CONFIG.DarkBg),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 30))
    }),
    Rotation = 35
}, Root)

-- Lớp hạt sáng (particles)
local ParticleLayer = Create("Frame", {
    Name = "Particles",
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    ZIndex = 2
}, Root)

local rng = Random.new(7)
local particles = {}
for i = 1, CONFIG.ParticleCount do
    local sz = rng:NextNumber(4, 11)
    local dot = Create("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(sz, sz),
        Position = UDim2.fromScale(rng:NextNumber(0.05, 0.95), rng:NextNumber(0.05, 0.95)),
        BackgroundColor3 = (i % 2 == 0) and CONFIG.Cyan or CONFIG.Purple,
        BorderSizePixel = 0,
        BackgroundTransparency = 1,
        ZIndex = 2
    }, ParticleLayer)

    Create("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)

    table.insert(particles, {
        Frame = dot,
        Angle = rng:NextNumber(0, math.pi * 2),
        RadiusX = rng:NextNumber(0.18, 0.42),
        RadiusY = rng:NextNumber(0.14, 0.34),
        Speed = rng:NextNumber(0.5, 1.4),
        Phase = rng:NextNumber(0, math.pi * 2),
        StartScale = rng:NextNumber(0.05, 0.95),
        StartY = rng:NextNumber(0.1, 0.9)
    })
end

-- Vòng năng lượng & Logo tuỳ chọn
local Ring = Create("Frame", {
    Name = "EnergyRing",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.46),
    Size = UDim2.fromOffset(10, 10),
    BackgroundTransparency = 1,
    ZIndex = 3
}, Root)
Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Ring)

local RingStroke = Create("UIStroke", {
    Color = CONFIG.BrightPurple,
    Thickness = 3,
    Transparency = 1
}, Ring)

local LogoImg = Create("ImageLabel", {
    Name = "LogoImage",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.44),
    Size = UDim2.fromOffset(140, 140),
    BackgroundTransparency = 1,
    Image = CONFIG.LogoAssetId,
    ImageTransparency = 1,
    Visible = CONFIG.LogoAssetId ~= "",
    ZIndex = 4
}, Root)
Create("UICorner", { CornerRadius = UDim.new(1, 0) }, LogoImg)

-- Cụm chữ HAVRIX + vệt sáng quét
local TitleGroup = Create("Frame", {
    Name = "TitleGroup",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.48),
    Size = UDim2.fromOffset(640, 150),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 5
}, Root)

local BrandLabel = Create("TextLabel", {
    Name = "Brand",
    Size = UDim2.fromScale(1, 0.72),
    Position = UDim2.fromScale(0, 0.1),
    BackgroundTransparency = 1,
    Text = "H A V R I X",
    TextColor3 = CONFIG.White,
    TextScaled = true,
    Font = Enum.Font.GothamBlack,
    TextTransparency = 1,
    ZIndex = 5
}, TitleGroup)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, CONFIG.Cyan),
        ColorSequenceKeypoint.new(0.55, CONFIG.BrightPurple),
        ColorSequenceKeypoint.new(1, CONFIG.Purple)
    })
}, BrandLabel)

local Underline = Create("Frame", {
    Name = "Underline",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.92),
    Size = UDim2.fromOffset(0, 4),
    BackgroundColor3 = CONFIG.Cyan,
    BorderSizePixel = 0,
    ZIndex = 6
}, TitleGroup)
Create("UICorner", { CornerRadius = UDim.new(1, 0) }, Underline)

local Sweep = Create("Frame", {
    Name = "Sweep",
    Size = UDim2.new(0, 90, 1.4, 0),
    Position = UDim2.new(-0.25, 0, -0.2, 0),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
    Rotation = 18,
    ZIndex = 7
}, TitleGroup)

Create("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(1, 1)
    })
}, Sweep)

-- Dòng chào & Slogan
local WelcomeLabel = Create("TextLabel", {
    Name = "Welcome",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.65),
    Size = UDim2.new(0.9, 0, 0, 42),
    BackgroundTransparency = 1,
    Text = "CHÀO MỪNG ĐẾN VỚI HAVRIX",
    TextColor3 = CONFIG.White,
    TextScaled = true,
    Font = Enum.Font.GothamBold,
    TextTransparency = 1,
    ZIndex = 6
}, Root)

local SubLabel = Create("TextLabel", {
    Name = "Subtitle",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.75),
    Size = UDim2.new(0.9, 0, 0, 28),
    BackgroundTransparency = 1,
    Text = "Chúc bạn chơi Menu Vui Vẻ",
    TextColor3 = CONFIG.BrightPurple,
    TextScaled = true,
    Font = Enum.Font.GothamMedium,
    TextTransparency = 1,
    ZIndex = 6
}, Root)

local TaglineLabel = Create("TextLabel", {
    Name = "Tagline",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.84),
    Size = UDim2.new(0.9, 0, 0, 22),
    BackgroundTransparency = 1,
    Text = "SÁNG TẠO  •  KHÁC BIỆT  •  BỨT PHÁ",
    TextColor3 = CONFIG.Cyan,
    TextScaled = true,
    Font = Enum.Font.GothamBold,
    TextTransparency = 1,
    ZIndex = 6
}, Root)

-- Flash & Fade overlay
local Flash = Create("Frame", {
    Name = "Flash",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(215, 180, 255),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ZIndex = 20
}, Root)

local Fade = Create("Frame", {
    Name = "Fade",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.new(0, 0, 0),
    BackgroundTransparency = 0,
    BorderSizePixel = 0,
    ZIndex = 30
}, Root)

-- Nút Skip
local SkipBtn = Create("TextButton", {
    Name = "Skip",
    AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -18, 0, 18),
    Size = UDim2.fromOffset(84, 30),
    BackgroundColor3 = Color3.fromRGB(20, 16, 36),
    Text = "BỎ QUA",
    TextColor3 = CONFIG.White,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 40
}, Root)
Create("UICorner", { CornerRadius = UDim.new(0, 8) }, SkipBtn)
Create("UIStroke", { Color = CONFIG.Purple, Thickness = 1.2 }, SkipBtn)

local finished = false
local renderConn

local function FinishIntro()
    if finished then return end
    finished = true
    if renderConn then
        renderConn:Disconnect()
        renderConn = nil
    end

    local outTween = TweenService:Create(Fade, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0
    })
    outTween:Play()
    outTween.Completed:Wait()

    if CONFIG.AutoOpenMainUI then
        local mainGui = ParentGui:FindFirstChild("HAVRIX_UI")
        if mainGui then
            local mainFrame = mainGui:FindFirstChild("Main")
            if mainFrame then
                mainFrame.Visible = true
            end
        end
    end

    ScreenGui:Destroy()
end

SkipBtn.MouseButton1Click:Connect(FinishIntro)

-- Fade in đầu
TweenService:Create(Fade, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
    BackgroundTransparency = 1
}):Play()

-- Animation timeline
local elapsed = 0
renderConn = RunService.RenderStepped:Connect(function(dt)
    if finished then return end
    elapsed += dt
    local t = elapsed

    -- Hạt gom về vòng rồi trôi nhẹ
    local gather = EaseOutCubic(t / 2.0)
    for i, p in ipairs(particles) do
        local targetX = 0.5 + math.cos(p.Angle + t * 0.25 * p.Speed) * p.RadiusX
        local targetY = 0.48 + math.sin(p.Angle + t * 0.25 * p.Speed) * p.RadiusY
        local x = p.StartScale * (1 - gather) + targetX * gather
        local y = p.StartY * (1 - gather) + targetY * gather
        p.Frame.Position = UDim2.fromScale(x, y)
        local twinkle = 0.25 + 0.55 * (0.5 + 0.5 * math.sin(t * 3.2 + p.Phase))
        p.Frame.BackgroundTransparency = 1 - twinkle * Clamp01(t / 0.6)
    end

    -- Vòng năng lượng mở rộng
    local ringP = EaseOutCubic((t - 0.6) / 1.4)
    if ringP > 0 then
        local rSize = 24 + ringP * 260
        Ring.Size = UDim2.fromOffset(rSize, rSize)
        RingStroke.Transparency = Clamp01(ringP * 0.92)
    end

    -- Chữ HAVRIX hiện lên
    local brandP = EaseOutCubic((t - 1.0) / 0.85)
    BrandLabel.TextTransparency = 1 - brandP
    BrandLabel.Position = UDim2.fromScale(0, 0.1 + (1 - brandP) * 0.22)
    LogoImg.ImageTransparency = 1 - brandP

    -- Gạch chân chạy ngang
    local lineP = EaseOutCubic((t - 2.0) / 0.7)
    Underline.Size = UDim2.fromOffset(math.floor(420 * lineP), 4)

    -- Flash nhẹ tại t ≈ 2.2s
    local flashAmp = math.exp(-((t - 2.2) / 0.14) ^ 2) * 0.45
    Flash.BackgroundTransparency = 1 - flashAmp

    -- Vệt sáng quét qua chữ
    local sweepP = Clamp01((t - 3.3) / 1.0)
    Sweep.Position = UDim2.new(-0.25 + sweepP * 1.45, 0, -0.2, 0)

    -- Câu chào & tagline
    local wP = EaseOutCubic((t - 2.5) / 0.7)
    WelcomeLabel.TextTransparency = 1 - wP
    WelcomeLabel.Position = UDim2.fromScale(0.5, 0.65 + (1 - wP) * 0.05)

    local sP = EaseOutCubic((t - 3.2) / 0.7)
    SubLabel.TextTransparency = 1 - sP
    SubLabel.Position = UDim2.fromScale(0.5, 0.75 + (1 - sP) * 0.04)

    local tagP = EaseOutCubic((t - 4.0) / 0.75)
    TaglineLabel.TextTransparency = 1 - tagP * 0.88

    if t >= CONFIG.Duration then
        FinishIntro()
    end
end)
