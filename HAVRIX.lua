--[[
    HAVRIX UI V1.1
    PHANTOM NEON
    Designed for Delta Executor
    UI Scale: 50%
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local Player = Players.LocalPlayer

local ParentGui

pcall(function()
    ParentGui = gethui()
end)

if not ParentGui then
    ParentGui = CoreGui
end

local OldGui = ParentGui:FindFirstChild("HAVRIX_UI")

if OldGui then
    OldGui:Destroy()
end

local Purple = Color3.fromRGB(155, 45, 255)
local BrightPurple = Color3.fromRGB(190, 75, 255)
local Dark = Color3.fromRGB(10, 9, 17)
local Panel = Color3.fromRGB(19, 16, 29)
local Card = Color3.fromRGB(27, 23, 39)
local White = Color3.fromRGB(245, 240, 255)
local Gray = Color3.fromRGB(155, 145, 170)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HAVRIX_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

ScreenGui.Parent = ParentGui

local function Create(class, properties, parent)
    local object = Instance.new(class)

    for property, value in pairs(properties) do
        object[property] = value
    end

    object.Parent = parent

    return object
end

local function Corner(parent, radius)
    Create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color,
        Thickness = thickness,
        Transparency = transparency or 0
    }, parent)
end

local function Tween(object, properties, duration, easingStyle, easingDirection)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.25,
            easingStyle or Enum.EasingStyle.Quart,
            easingDirection or Enum.EasingDirection.Out
        ),
        properties
    )

    animation:Play()

    return animation
end

local Main = Create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.new(0, 900, 0, 520),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    BackgroundColor3 = Dark,
    BorderSizePixel = 0
}, ScreenGui)

local MainScale = Create("UIScale", {
    Scale = 1
}, Main)
local WindowScale = 1

Corner(Main, 18)

local MainStroke = Stroke(Main, Purple, 2)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(30, 15, 48)),
        ColorSequenceKeypoint.new(0.5, Dark),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 10, 32))
    }),
    Rotation = 35
}, Main)

-- Header

local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 90),
    BackgroundColor3 = Color3.fromRGB(18, 12, 30),
    BorderSizePixel = 0
}, Main)

Corner(Header, 18)

local Logo = Create("TextLabel", {
    Size = UDim2.new(0, 320, 0, 48),
    Position = UDim2.new(0, 22, 0, 8),
    BackgroundTransparency = 1,
    Text = "♛ HAVRIX",
    TextColor3 = White,
    TextSize = 38,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, White),
        ColorSequenceKeypoint.new(0.5, BrightPurple),
        ColorSequenceKeypoint.new(1, Purple)
    })
}, Logo)

local Subtitle = Create("TextLabel", {
    Size = UDim2.new(0, 350, 0, 22),
    Position = UDim2.new(0, 26, 0, 54),
    BackgroundTransparency = 1,
    Text = "SCRIPT PREMIUM • POWER BY PASSION",
    TextColor3 = Gray,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Version = Create("TextLabel", {
    Size = UDim2.new(0, 75, 0, 30),
    Position = UDim2.new(1, -205, 0, 30),
    BackgroundColor3 = Card,
    Text = "◆ V1.0",
    TextColor3 = BrightPurple,
    TextSize = 13,
    Font = Enum.Font.GothamBold
}, Header)

Corner(Version, 9)
Stroke(Version, Purple, 1)

-- Window buttons

local Minimize = Create("TextButton", {
    Size = UDim2.new(0, 38, 0, 38),
    Position = UDim2.new(1, -118, 0, 25),
    BackgroundColor3 = Card,
    Text = "—",
    TextColor3 = White,
    TextSize = 24,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Minimize, 10)
Stroke(Minimize, Purple, 1)

local Close = Create("TextButton", {
    Size = UDim2.new(0, 38, 0, 38),
    Position = UDim2.new(1, -65, 0, 25),
    BackgroundColor3 = Card,
    Text = "×",
    TextColor3 = BrightPurple,
    TextSize = 27,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, Header)

Corner(Close, 10)
Stroke(Close, Purple, 1)

-- Sidebar

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 220, 1, -105),
    Position = UDim2.new(0, 10, 0, 100),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0
}, Main)

Corner(Sidebar, 13)
Stroke(Sidebar, Color3.fromRGB(65, 35, 90), 1)

local TabList = Create("Frame", {
    Size = UDim2.new(1, -14, 1, -20),
    Position = UDim2.new(0, 7, 0, 10),
    BackgroundTransparency = 1
}, Sidebar)

Create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, TabList)

-- Content

local Content = Create("Frame", {
    Name = "Content",
    Size = UDim2.new(1, -250, 1, -105),
    Position = UDim2.new(0, 240, 0, 100),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0
}, Main)

Corner(Content, 13)
Stroke(Content, Color3.fromRGB(65, 35, 90), 1)

local PageTitle = Create("TextLabel", {
    Size = UDim2.new(1, -30, 0, 35),
    Position = UDim2.new(0, 15, 0, 8),
    BackgroundTransparency = 1,
    Text = "♛  CHÀO MỪNG ĐẾN VỚI HAVRIX",
    TextColor3 = BrightPurple,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageContainer = Create("Frame", {
    Size = UDim2.new(1, -20, 1, -55),
    Position = UDim2.new(0, 10, 0, 45),
    BackgroundTransparency = 1
}, Content)

local Pages = {}
local TabButtons = {}

local function CreatePage(name)
    local page = Create("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false
    }, PageContainer)

    Create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = page

    return page
end

local function UpdateCanvas(page)
    local layout = page:FindFirstChildOfClass("UIListLayout")

    if layout then
        page.CanvasSize = UDim2.new(
            0, 0, 0, layout.AbsoluteContentSize.Y + 10
        )
    end
end

local function AddTab(name, symbol, order)
    local button = Create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 45),
        BackgroundColor3 = Card,
        Text = symbol .. "  " .. name,
        TextColor3 = Gray,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = order
    }, TabList)

    Corner(button, 10)

    local outline = Stroke(button, Card, 1)

    TabButtons[name] = button

    return button, outline
end

local function SwitchTab(name)
    for pageName, page in pairs(Pages) do
        page.Visible = pageName == name
    end

    for tabName, button in pairs(TabButtons) do
        local selected = tabName == name

        Tween(button, {
            BackgroundColor3 = selected and Purple or Card,
            TextColor3 = selected and White or Gray
        }, 0.2)
    end

    PageTitle.Text = "♛  " .. string.upper(name)
end

local function AddLabel(page, title, description)
    local box = Create("Frame", {
        Size = UDim2.new(1, -5, 0, 65),
        BackgroundColor3 = Card,
        BorderSizePixel = 0
    }, page)

    Corner(box, 10)
    Stroke(box, Color3.fromRGB(60, 35, 80), 1)

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 27),
        Position = UDim2.new(0, 12, 0, 5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    Create("TextLabel", {
        Size = UDim2.new(1, -20, 0, 23),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Gray,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    return box
end

local function AddToggle(page, title, description)
    local enabled = false

    local box = Create("Frame", {
        Size = UDim2.new(1, -5, 0, 65),
        BackgroundColor3 = Card,
        BorderSizePixel = 0
    }, page)

    Corner(box, 10)
    Stroke(box, Color3.fromRGB(60, 35, 80), 1)

    Create("TextLabel", {
        Size = UDim2.new(1, -75, 0, 25),
        Position = UDim2.new(0, 12, 0, 6),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    Create("TextLabel", {
        Size = UDim2.new(1, -75, 0, 22),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Gray,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    local toggle = Create("TextButton", {
        Size = UDim2.new(0, 48, 0, 25),
        Position = UDim2.new(1, -60, 0.5, -12),
        BackgroundColor3 = Color3.fromRGB(55, 50, 65),
        Text = "",
        AutoButtonColor = false
    }, box)

    Corner(toggle, 20)

    local circle = Create("Frame", {
        Size = UDim2.new(0, 19, 0, 19),
        Position = UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = White,
        BorderSizePixel = 0
    }, toggle)

    Corner(circle, 20)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled

        Tween(toggle, {
            BackgroundColor3 = enabled and Purple
                or Color3.fromRGB(55, 50, 65)
        }, 0.2)

        Tween(circle, {
            Position = enabled
                and UDim2.new(1, -22, 0.5, -9)
                or UDim2.new(0, 3, 0.5, -9)
        }, 0.2)
    end)

    return box
end

-- Create tabs

local HomeTab = AddTab("Trang Chủ", "⌂", 1)
local FeatureTab = AddTab("Tính Năng", "⚡", 2)
local SettingsTab = AddTab("Cài Đặt", "⚙", 3)
local InfoTab = AddTab("Thông Tin", "ⓘ", 4)
local SupportTab = AddTab("Ủng Hộ", "♥", 5)

-- Create pages

local HomePage = CreatePage("Trang Chủ")
local FeaturePage = CreatePage("Tính Năng")
local SettingsPage = CreatePage("Cài Đặt")
local InfoPage = CreatePage("Thông Tin")
local SupportPage = CreatePage("Ủng Hộ")

-- Home

AddLabel(
    HomePage,
    "WELCOME TO HAVRIX",
    "Script Premium • Power by Passion"
)

AddLabel(
    HomePage,
    "HAVRIX V1.0",
    "Giao diện Phantom Neon Dark Elite"
)

AddLabel(
    HomePage,
    "SYSTEM STATUS",
    "HAVRIX UI is ready!"
)

-- Features: UI demonstration only

AddToggle(
    FeaturePage,
    "Auto Farm Tree",
    "Nút giao diện minh họa"
)

AddToggle(
    FeaturePage,
    "Auto Collect",
    "Nút giao diện minh họa"
)

AddToggle(
    FeaturePage,
    "Auto Sell",
    "Nút giao diện minh họa"
)

AddToggle(
    FeaturePage,
    "Teleport",
    "Nút giao diện minh họa"
)

-- Settings

AddLabel(
    SettingsPage,
    "GIAO DIỆN",
    "HAVRIX Phantom Neon"
)

AddToggle(
    SettingsPage,
    "Hiệu ứng Neon",
    "Công tắc giao diện minh họa"
)

AddToggle(
    SettingsPage,
    "Hiệu ứng chuyển động",
    "Công tắc giao diện minh họa"
)

-- Information

AddLabel(
    InfoPage,
    "ABOUT HAVRIX",
    "Premium Script Interface"
)

AddLabel(
    InfoPage,
    "VERSION",
    "HAVRIX V1.0"
)

AddLabel(
    InfoPage,
    "DESIGN",
    "Phantom Neon • Dark Elite"
)

AddLabel(
    InfoPage,
    "AUTHOR",
    "HAVRIX Team"
)

-- Support

AddLabel(
    SupportPage,
    "THANK YOU!",
    "Cảm ơn bạn đã sử dụng HAVRIX."
)

AddLabel(
    SupportPage,
    "POWER BY PASSION",
    "HAVRIX • Premium UI"
)

-- Connect tabs

HomeTab.MouseButton1Click:Connect(function()
    SwitchTab("Trang Chủ")
end)

FeatureTab.MouseButton1Click:Connect(function()
    SwitchTab("Tính Năng")
end)

SettingsTab.MouseButton1Click:Connect(function()
    SwitchTab("Cài Đặt")
end)

InfoTab.MouseButton1Click:Connect(function()
    SwitchTab("Thông Tin")
end)

SupportTab.MouseButton1Click:Connect(function()
    SwitchTab("Ủng Hộ")
end)

for _, page in pairs(Pages) do
    UpdateCanvas(page)
end

SwitchTab("Trang Chủ")

-- Footer

local Footer = Create("TextLabel", {
    Size = UDim2.new(0, 240, 0, 25),
    Position = UDim2.new(0, 255, 1, -30),
    BackgroundTransparency = 1,
    Text = "♛ HAVRIX • POWER BY PASSION",
    TextColor3 = BrightPurple,
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, Main)

-- Drag system

local Dragging = false
local DragInput
local DragStart
local StartPosition

local function UpdateDrag(input)
    local delta = input.Position - DragStart

    Main.Position = UDim2.new(
        StartPosition.X.Scale,
        StartPosition.X.Offset + delta.X,
        StartPosition.Y.Scale,
        StartPosition.Y.Offset + delta.Y
    )
end

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        Dragging = true
        DragStart = input.Position
        StartPosition = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                Dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        DragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == DragInput and Dragging then
        UpdateDrag(input)
    end
end)

-- Floating button

local Floating = Create("TextButton", {
    Name = "HAVRIX_Floating",
    Size = UDim2.new(0, 58, 0, 58),
    Position = UDim2.new(0, 25, 0.5, -29),
    BackgroundColor3 = Dark,
    Text = "♛\nH",
    TextColor3 = BrightPurple,
    TextSize = 21,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false
}, ScreenGui)

Corner(Floating, 50)
Stroke(Floating, Purple, 2)

-- Minimize

local MenuTransitioning = false

Minimize.MouseButton1Click:Connect(function()
    if MenuTransitioning or not Main.Visible then
        return
    end

    MenuTransitioning = true

    Tween(MainScale, {
        Scale = 0.42
    }, 0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

    Tween(Main, {
        BackgroundTransparency = 1
    }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

    task.delay(0.24, function()
        if not ScreenGui.Parent then
            return
        end

        Main.Visible = false
        Main.BackgroundTransparency = 0
        MainScale.Scale = WindowScale

        Floating.Visible = true
        Floating.Size = UDim2.new(0, 0, 0, 0)
        Floating.BackgroundTransparency = 1
        Floating.TextTransparency = 1

        Tween(Floating, {
            Size = UDim2.new(0, 58, 0, 58),
            BackgroundTransparency = 0,
            TextTransparency = 0
        }, 0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

        task.delay(0.29, function()
            MenuTransitioning = false
        end)
    end)
end)

-- Restore

Floating.MouseButton1Click:Connect(function()
    if MenuTransitioning or not Floating.Visible then
        return
    end

    MenuTransitioning = true

    Tween(Floating, {
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1,
        TextTransparency = 1
    }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

    task.delay(0.18, function()
        if not ScreenGui.Parent then
            return
        end

        Floating.Visible = false
        Floating.Size = UDim2.new(0, 58, 0, 58)
        Floating.BackgroundTransparency = 0
        Floating.TextTransparency = 0

        Main.Visible = true
        MainScale.Scale = 0.42
        Main.BackgroundTransparency = 1

        Tween(MainScale, {
            Scale = 0.6
        }, 0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

        Tween(Main, {
            BackgroundTransparency = 0
        }, 0.27, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        task.delay(0.33, function()
            MenuTransitioning = false
        end)
    end)
end)

-- Maximize

local Maximized = false

local Maximize = Create("TextButton", {
    Size = UDim2.new(0, 38, 0, 38),
    Position = UDim2.new(1, -65, 0, 25),
    BackgroundColor3 = Card,
    Text = "□",
    TextColor3 = BrightPurple,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Visible = false
}, Header)

-- Close

Close.MouseButton1Click:Connect(function()
    if MenuTransitioning or not Main.Visible then
        return
    end

    MenuTransitioning = true

    Tween(MainScale, {
        Scale = 0.4
    }, 0.23, Enum.EasingStyle.Quart, Enum.EasingDirection.In)

    Tween(Main, {
        BackgroundTransparency = 1
    }, 0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

    task.delay(0.25, function()
        ScreenGui:Destroy()
    end)
end)

-- Screen size adaptation
-- Keep the reference design proportions and scale the whole window to fit.
-- This prevents the header, tabs, content and footer from being clipped on
-- short screens while preserving the wide desktop-style layout.

local Camera = workspace.CurrentCamera

local function AdaptScreen()
    Camera = workspace.CurrentCamera
    if not Camera then
        return
    end

    local viewport = Camera.ViewportSize
    local availableWidth = math.max(1, viewport.X - 24)
    local availableHeight = math.max(1, viewport.Y - 24)

    local widthScale = availableWidth / 900
    local heightScale = availableHeight / 520
    local fitScale = math.min(widthScale, heightScale, 1.4)

    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.Size = UDim2.new(0, 900, 0, 520)
    WindowScale = math.max(0.3, fitScale)
    MainScale.Scale = WindowScale
end

AdaptScreen()

if Camera then
    Camera:GetPropertyChangedSignal("ViewportSize"):Connect(AdaptScreen)
end

print("[HAVRIX] UI V1.1 Loaded Successfully")
