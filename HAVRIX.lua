--[[
    HAVRIX UI V1.1 (Fixed Layout & Floating Toggle)
    PHANTOM NEON
    Designed for Delta Executor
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

-- Palette
local Purple = Color3.fromRGB(155, 45, 255)
local BrightPurple = Color3.fromRGB(190, 75, 255)
local Dark = Color3.fromRGB(10, 9, 17)
local Panel = Color3.fromRGB(19, 16, 29)
local Card = Color3.fromRGB(27, 23, 39)
local BorderColor = Color3.fromRGB(65, 35, 90)
local White = Color3.fromRGB(245, 240, 255)
local Gray = Color3.fromRGB(155, 145, 170)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HAVRIX_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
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
    return Create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function Stroke(parent, color, thickness, transparency)
    return Create("UIStroke", {
        Color = color,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    }, parent)
end

local function Tween(object, properties, duration, easingStyle, easingDirection)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.22,
            easingStyle or Enum.EasingStyle.Quart,
            easingDirection or Enum.EasingDirection.Out
        ),
        properties
    )
    animation:Play()
    return animation
end

local function MakeDraggable(handle, target, onClickCallback)
    local dragging = false
    local dragStart
    local startPos
    local moved = false
    local activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = target.Position
            activeInput = input

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not moved and onClickCallback then
                        onClickCallback()
                    end
                    activeInput = nil
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging or input ~= activeInput then
            return
        end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                moved = true
            end
            target.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Main Window
local BASE_WIDTH, BASE_HEIGHT = 650, 500
local WindowScale = 1

local Main = Create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.new(0, BASE_WIDTH, 0, BASE_HEIGHT),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    BackgroundColor3 = Dark,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, ScreenGui)

local MainScale = Create("UIScale", { Scale = 1 }, Main)
Corner(Main, 18)
Stroke(Main, Purple, 2, 0.1)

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
    Size = UDim2.new(1, -24, 0, 76),
    Position = UDim2.new(0, 12, 0, 12),
    BackgroundColor3 = Color3.fromRGB(18, 12, 30),
    BorderSizePixel = 0
}, Main)
Corner(Header, 14)
Stroke(Header, BorderColor, 1, 0.25)

local Logo = Create("TextLabel", {
    Size = UDim2.new(0.55, 0, 0, 40),
    Position = UDim2.new(0, 18, 0, 8),
    BackgroundTransparency = 1,
    Text = "♛ HAVRIX",
    TextColor3 = White,
    TextSize = 30,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, White),
        ColorSequenceKeypoint.new(0.55, BrightPurple),
        ColorSequenceKeypoint.new(1, Purple)
    })
}, Logo)

local Subtitle = Create("TextLabel", {
    Size = UDim2.new(0.65, 0, 0, 20),
    Position = UDim2.new(0, 20, 0, 48),
    BackgroundTransparency = 1,
    Text = "SCRIPT PREMIUM • POWER BY PASSION",
    TextColor3 = Gray,
    TextSize = 10,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd
}, Header)

local Controls = Create("Frame", {
    Size = UDim2.new(0, 172, 0, 38),
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    BackgroundTransparency = 1
}, Header)

local ControlsLayout = Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 6)
}, Controls)

local Version = Create("TextLabel", {
    Size = UDim2.new(0, 66, 0, 34),
    BackgroundColor3 = Card,
    Text = "◆ V1.1",
    TextColor3 = BrightPurple,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    LayoutOrder = 1
}, Controls)
Corner(Version, 9)
Stroke(Version, Purple, 1, 0.35)

local Minimize = Create("TextButton", {
    Size = UDim2.new(0, 34, 0, 34),
    BackgroundColor3 = Card,
    Text = "—",
    TextColor3 = White,
    TextSize = 19,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    LayoutOrder = 2
}, Controls)
Corner(Minimize, 10)
Stroke(Minimize, Purple, 1, 0.35)

local Close = Create("TextButton", {
    Size = UDim2.new(0, 34, 0, 34),
    BackgroundColor3 = Card,
    Text = "×",
    TextColor3 = BrightPurple,
    TextSize = 22,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    LayoutOrder = 3
}, Controls)
Corner(Close, 10)
Stroke(Close, Purple, 1, 0.35)

-- Body (Sidebar + Content)
local Body = Create("Frame", {
    Name = "Body",
    Size = UDim2.new(1, -24, 1, -132),
    Position = UDim2.new(0, 12, 0, 98),
    BackgroundTransparency = 1
}, Main)

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, 175, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0
}, Body)
Corner(Sidebar, 13)
Stroke(Sidebar, BorderColor, 1, 0.25)

local TabList = Create("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -12),
    Position = UDim2.new(0, 6, 0, 6),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Sidebar)

local TabLayout = Create("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, TabList)

-- Content
local Content = Create("Frame", {
    Name = "Content",
    Size = UDim2.new(1, -187, 1, 0),
    Position = UDim2.new(0, 187, 0, 0),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Body)
Corner(Content, 13)
Stroke(Content, BorderColor, 1, 0.25)

local PageTitle = Create("TextLabel", {
    Size = UDim2.new(1, -28, 0, 36),
    Position = UDim2.new(0, 14, 0, 8),
    BackgroundTransparency = 1,
    Text = "♛  TRANG CHỦ",
    TextColor3 = BrightPurple,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Content)

local PageContainer = Create("Frame", {
    Size = UDim2.new(1, -20, 1, -54),
    Position = UDim2.new(0, 10, 0, 46),
    BackgroundTransparency = 1,
    ClipsDescendants = true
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
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false
    }, PageContainer)

    Create("UIPadding", {
        PaddingRight = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 6)
    }, page)

    Create("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = page
    return page
end

local function AddTab(name, symbol, order)
    local button = Create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Card,
        Text = "  " .. symbol .. "  " .. name,
        TextColor3 = Gray,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        LayoutOrder = order
    }, TabList)

    Corner(button, 10)
    local outline = Stroke(button, BorderColor, 1, 0.5)
    TabButtons[name] = { Button = button, Stroke = outline }
    return button, outline
end

local function SwitchTab(name)
    for pageName, page in pairs(Pages) do
        page.Visible = (pageName == name)
    end
    for tabName, data in pairs(TabButtons) do
        local selected = (tabName == name)
        Tween(data.Button, {
            BackgroundColor3 = selected and Purple or Card,
            TextColor3 = selected and White or Gray
        }, 0.18)
        Tween(data.Stroke, {
            Color = selected and BrightPurple or BorderColor,
            Transparency = selected and 0.1 or 0.5
        }, 0.18)
    end
    PageTitle.Text = "♛  " .. string.upper(name)
end

local function AddLabel(page, title, description)
    local box = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = Card,
        BorderSizePixel = 0
    }, page)
    Corner(box, 10)
    Stroke(box, BorderColor, 1, 0.35)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 26),
        Position = UDim2.new(0, 14, 0, 8),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20),
        Position = UDim2.new(0, 14, 0, 36),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Gray,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    return box
end

local function AddToggle(page, title, description, callback)
    local enabled = false

    local box = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 66),
        BackgroundColor3 = Card,
        BorderSizePixel = 0
    }, page)
    Corner(box, 10)
    Stroke(box, BorderColor, 1, 0.35)

    Create("TextLabel", {
        Size = UDim2.new(1, -86, 0, 26),
        Position = UDim2.new(0, 14, 0, 8),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    Create("TextLabel", {
        Size = UDim2.new(1, -86, 0, 20),
        Position = UDim2.new(0, 14, 0, 36),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Gray,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    local toggle = Create("TextButton", {
        Size = UDim2.new(0, 50, 0, 26),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(55, 50, 65),
        Text = "",
        AutoButtonColor = false
    }, box)
    Corner(toggle, 20)

    local circle = Create("Frame", {
        Size = UDim2.new(0, 20, 0, 20),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 3, 0.5, 0),
        BackgroundColor3 = White,
        BorderSizePixel = 0
    }, toggle)
    Corner(circle, 20)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        Tween(toggle, {
            BackgroundColor3 = enabled and Purple or Color3.fromRGB(55, 50, 65)
        }, 0.18)
        Tween(circle, {
            Position = enabled and UDim2.new(1, -23, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        }, 0.18)
        if callback then
            callback(enabled)
        end
    end)

    return box
end

-- Tabs & Pages
local HomeTab = AddTab("Trang Chủ", "⌂", 1)
local FeatureTab = AddTab("Tính Năng", "⚡", 2)
local SettingsTab = AddTab("Cài Đặt", "⚙", 3)
local InfoTab = AddTab("Thông Tin", "ⓘ", 4)
local SupportTab = AddTab("Ủng Hộ", "♥", 5)

local HomePage = CreatePage("Trang Chủ")
local FeaturePage = CreatePage("Tính Năng")
local SettingsPage = CreatePage("Cài Đặt")
local InfoPage = CreatePage("Thông Tin")
local SupportPage = CreatePage("Ủng Hộ")

AddLabel(HomePage, "WELCOME TO HAVRIX", "Script Premium • Power by Passion")
AddLabel(HomePage, "HAVRIX V1.1", "Giao diện Phantom Neon Dark Elite")
AddLabel(HomePage, "SYSTEM STATUS", "HAVRIX UI is ready!")

AddToggle(FeaturePage, "Auto Farm Tree", "Nút giao diện minh họa")
AddToggle(FeaturePage, "Auto Collect", "Nút giao diện minh họa")
AddToggle(FeaturePage, "Auto Sell", "Nút giao diện minh họa")
AddToggle(FeaturePage, "Teleport", "Nút giao diện minh họa")

AddLabel(SettingsPage, "GIAO DIỆN", "HAVRIX Phantom Neon")
AddToggle(SettingsPage, "Hiệu ứng Neon", "Công tắc giao diện minh họa")
AddToggle(SettingsPage, "Hiệu ứng chuyển động", "Công tắc giao diện minh họa")

AddLabel(InfoPage, "ABOUT HAVRIX", "Premium Script Interface")
AddLabel(InfoPage, "VERSION", "HAVRIX V1.1")
AddLabel(InfoPage, "DESIGN", "Phantom Neon • Dark Elite")
AddLabel(InfoPage, "AUTHOR", "HAVRIX Team")

AddLabel(SupportPage, "THANK YOU!", "Cảm ơn bạn đã sử dụng HAVRIX.")
AddLabel(SupportPage, "POWER BY PASSION", "HAVRIX • Premium UI")

HomeTab.MouseButton1Click:Connect(function() SwitchTab("Trang Chủ") end)
FeatureTab.MouseButton1Click:Connect(function() SwitchTab("Tính Năng") end)
SettingsTab.MouseButton1Click:Connect(function() SwitchTab("Cài Đặt") end)
InfoTab.MouseButton1Click:Connect(function() SwitchTab("Thông Tin") end)
SupportTab.MouseButton1Click:Connect(function() SwitchTab("Ủng Hộ") end)

SwitchTab("Trang Chủ")

-- Footer
local Footer = Create("TextLabel", {
    Size = UDim2.new(1, -24, 0, 26),
    Position = UDim2.new(0, 12, 1, -32),
    BackgroundTransparency = 1,
    Text = "♛ HAVRIX • POWER BY PASSION",
    TextColor3 = BrightPurple,
    TextSize = 12,
    Font = Enum.Font.GothamBold
}, Main)

-- Floating Toggle Button (Ẩn / Hiện Menu)
local Floating = Create("TextButton", {
    Name = "HAVRIX_Floating",
    Size = UDim2.new(0, 62, 0, 62),
    Position = UDim2.new(0, 24, 0.5, -31),
    BackgroundColor3 = Dark,
    Text = "♛\nH",
    TextColor3 = BrightPurple,
    TextSize = 19,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false,
    ZIndex = 20
}, ScreenGui)
Corner(Floating, 999)
Stroke(Floating, BrightPurple, 2.5, 0.05)

-- Drag Main by Header
MakeDraggable(Header, Main)

-- Toggle state
local Transitioning = false

local function SetMenuVisible(show)
    if Transitioning then
        return
    end
    Transitioning = true

    if not show then
        Tween(MainScale, { Scale = math.max(0.15, WindowScale * 0.5) }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.21, function()
            if not ScreenGui.Parent then return end
            Main.Visible = false
            MainScale.Scale = WindowScale

            Floating.Visible = true
            Floating.Size = UDim2.new(0, 0, 0, 0)
            Tween(Floating, { Size = UDim2.new(0, 62, 0, 62) }, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            task.delay(0.25, function() Transitioning = false end)
        end)
    else
        Tween(Floating, { Size = UDim2.new(0, 0, 0, 0) }, 0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.17, function()
            if not ScreenGui.Parent then return end
            Floating.Visible = false
            Floating.Size = UDim2.new(0, 62, 0, 62)

            Main.Visible = true
            MainScale.Scale = math.max(0.15, WindowScale * 0.5)
            Tween(MainScale, { Scale = WindowScale }, 0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            task.delay(0.27, function() Transitioning = false end)
        end)
    end
end

Minimize.MouseButton1Click:Connect(function()
    if Main.Visible then
        SetMenuVisible(false)
    end
end)

MakeDraggable(Floating, Floating, function()
    if Floating.Visible then
        SetMenuVisible(true)
    end
end)

Close.MouseButton1Click:Connect(function()
    if Transitioning then return end
    Transitioning = true
    Tween(MainScale, { Scale = 0.1 }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.22, function()
        ScreenGui:Destroy()
    end)
end)

-- Screen Adaptation
local function AdaptScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local vp = camera.ViewportSize
    local availW = math.max(1, vp.X - 28)
    local availH = math.max(1, vp.Y - 28)

    local fitScale = math.min(availW / BASE_WIDTH, availH / BASE_HEIGHT, 1.25)
    WindowScale = math.max(0.35, fitScale)

    Main.Size = UDim2.new(0, BASE_WIDTH, 0, BASE_HEIGHT)
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    if Main.Visible then
        MainScale.Scale = WindowScale
    end
end

AdaptScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(AdaptScreen)
end

print("[HAVRIX] UI V1.1 Fixed Loaded Successfully")
