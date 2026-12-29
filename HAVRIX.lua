--[[
    HAVRIX UI V1.1 (400x260 Fixed Borders, Tabs & Cards)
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
local BorderColor = Color3.fromRGB(115, 62, 165)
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
    return Create("UICner" == class and "UICorner" or "UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, parent)
end

local function Stroke(parent, color, thickness, transparency, mode)
    return Create("UIStroke", {
        Color = color,
        Thickness = thickness or 1.25,
        Transparency = transparency or 0.15,
        ApplyStrokeMode = mode or Enum.ApplyStrokeMode.Border
    }, parent)
end

local function Tween(object, properties, duration, easingStyle, easingDirection)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(
            duration or 0.2,
            easingStyle or Enum.EasingStyle.Quart,
            easingDirection or Enum.EasingDirection.Out
        ),
        properties
    )
    animation:Play()
    return animation
end

-- Layout constants (400 x 260)
local BASE_WIDTH, BASE_HEIGHT = 400, 260
local OUTER_PAD = 6
local HEADER_HEIGHT = 38
local FOOTER_HEIGHT = 16
local GAP = 5
local SIDEBAR_WIDTH = 104
local WindowScale = 1

-- Main outer frame (KHONG ClipsDescendants de giu vien ngoai)
local Main = Create("Frame", {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Size = UDim2.new(0, BASE_WIDTH, 0, BASE_HEIGHT),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ClipsDescendants = false
}, ScreenGui)

local MainScale = Create("UIScale", { Scale = 1 }, Main)
Corner(Main, 12)
local MainStroke = Stroke(Main, BrightPurple, 1.8, 0.08)

local MainBg = Create("Frame", {
    Name = "Background",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = Dark,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 1
}, Main)
Corner(MainBg, 12)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 16, 52)),
        ColorSequenceKeypoint.new(0.5, Dark),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 10, 34))
    }),
    Rotation = 35
}, MainBg)

local MainContent = Create("Frame", {
    Name = "ContentRoot",
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 2
}, Main)

local function ClampTargetPosition(target)
    local camera = workspace.CurrentCamera
    if not camera then return end
    local vp = camera.ViewportSize
    local w = BASE_WIDTH * WindowScale
    local h = BASE_HEIGHT * WindowScale

    if target == Main then
        local minX = w * 0.5 + 8
        local maxX = math.max(minX, vp.X - w * 0.5 - 8)
        local minY = h * 0.5 + 8
        local maxY = math.max(minY, vp.Y - h * 0.5 - 8)
        local x = math.clamp(target.Position.X.Offset + vp.X * target.Position.X.Scale, minX, maxX)
        local y = math.clamp(target.Position.Y.Offset + vp.Y * target.Position.Y.Scale, minY, maxY)
        target.AnchorPoint = Vector2.new(0.5, 0.5)
        target.Position = UDim2.new(0, x, 0, y)
    end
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
            ClampTargetPosition(target)
        end
    end)
end

-- Header
local Header = Create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, -OUTER_PAD * 2, 0, HEADER_HEIGHT),
    Position = UDim2.new(0, OUTER_PAD, 0, OUTER_PAD),
    BackgroundColor3 = Color3.fromRGB(18, 12, 30),
    BorderSizePixel = 0,
    ClipsDescendants = true
}, MainContent)
Corner(Header, 9)
Stroke(Header, BorderColor, 1.2, 0.2)

local Logo = Create("TextLabel", {
    Size = UDim2.new(1, -124, 0, 20),
    Position = UDim2.new(0, 9, 0, 3),
    BackgroundTransparency = 1,
    Text = "♛ HAVRIX",
    TextColor3 = White,
    TextSize = 15,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd
}, Header)

Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, White),
        ColorSequenceKeypoint.new(0.55, BrightPurple),
        ColorSequenceKeypoint.new(1, Purple)
    })
}, Logo)

local Subtitle = Create("TextLabel", {
    Size = UDim2.new(1, -124, 0, 12),
    Position = UDim2.new(0, 10, 0, 22),
    BackgroundTransparency = 1,
    Text = "SCRIPT PREMIUM • POWER BY PASSION",
    TextColor3 = Gray,
    TextSize = 7.5,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd
}, Header)

local Controls = Create("Frame", {
    Size = UDim2.new(0, 110, 0, 26),
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -6, 0.5, 0),
    BackgroundTransparency = 1
}, Header)

Create("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    HorizontalAlignment = Enum.HorizontalAlignment.Right,
    VerticalAlignment = Enum.VerticalAlignment.Center,
    Padding = UDim.new(0, 4)
}, Controls)

local Version = Create("TextLabel", {
    Size = UDim2.new(0, 44, 0, 22),
    BackgroundColor3 = Card,
    Text = "◆ V1.1",
    TextColor3 = BrightPurple,
    TextSize = 8,
    Font = Enum.Font.GothamBold,
    LayoutOrder = 1
}, Controls)
Corner(Version, 6)
Stroke(Version, Purple, 1.2, 0.2)

local Minimize = Create("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    BackgroundColor3 = Card,
    Text = "—",
    TextColor3 = White,
    TextSize = 13,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    LayoutOrder = 2
}, Controls)
Corner(Minimize, 6)
Stroke(Minimize, Purple, 1.2, 0.2)

local Close = Create("TextButton", {
    Size = UDim2.new(0, 26, 0, 26),
    BackgroundColor3 = Card,
    Text = "×",
    TextColor3 = BrightPurple,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    LayoutOrder = 3
}, Controls)
Corner(Close, 6)
Stroke(Close, Purple, 1.2, 0.2)

-- Body (Sidebar + Content)
local BODY_TOP = OUTER_PAD + HEADER_HEIGHT + GAP
local BODY_HEIGHT = BASE_HEIGHT - BODY_TOP - FOOTER_HEIGHT - GAP - OUTER_PAD

local Body = Create("Frame", {
    Name = "Body",
    Size = UDim2.new(1, -OUTER_PAD * 2, 0, BODY_HEIGHT),
    Position = UDim2.new(0, OUTER_PAD, 0, BODY_TOP),
    BackgroundTransparency = 1,
    ClipsDescendants = false
}, MainContent)

local Sidebar = Create("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, SIDEBAR_WIDTH, 1, 0),
    Position = UDim2.new(0, 0, 0, 0),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Body)
Corner(Sidebar, 9)
Stroke(Sidebar, BorderColor, 1.2, 0.2)

local TabList = Create("ScrollingFrame", {
    Size = UDim2.new(1, -4, 1, -4),
    Position = UDim2.new(0, 2, 0, 2),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    ScrollBarImageColor3 = Purple,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, Sidebar)

Create("UIPadding", {
    PaddingTop = UDim.new(0, 2),
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 2),
    PaddingRight = UDim.new(0, 4)
}, TabList)

Create("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder
}, TabList)

-- Content
local CONTENT_WIDTH = BASE_WIDTH - (OUTER_PAD * 2) - SIDEBAR_WIDTH - GAP

local Content = Create("Frame", {
    Name = "Content",
    Size = UDim2.new(0, CONTENT_WIDTH, 1, 0),
    Position = UDim2.new(0, SIDEBAR_WIDTH + GAP, 0, 0),
    BackgroundColor3 = Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true
}, Body)
Corner(Content, 9)
Stroke(Content, BorderColor, 1.2, 0.2)

local PageTitle = Create("TextLabel", {
    Size = UDim2.new(1, -14, 0, 20),
    Position = UDim2.new(0, 7, 0, 3),
    BackgroundTransparency = 1,
    Text = "♛  TRANG CHỦ",
    TextColor3 = BrightPurple,
    TextSize = 10.5,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd
}, Content)

local PageContainer = Create("Frame", {
    Size = UDim2.new(1, -8, 1, -24),
    Position = UDim2.new(0, 4, 0, 22),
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
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Purple,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ElasticBehavior = Enum.ElasticBehavior.WhenScrollable,
        Visible = false
    }, PageContainer)

    Create("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 4),
        PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 5)
    }, page)

    Create("UIListLayout", {
        Padding = UDim.new(0, 4),
        SortOrder = Enum.SortOrder.LayoutOrder
    }, page)

    Pages[name] = page
    return page
end

local function AddTab(name, symbol, order)
    local button = Create("TextButton", {
        Name = name,
        Size = UDim2.new(1, 0, 0, 27),
        BackgroundColor3 = Card,
        Text = "  " .. symbol .. " " .. name,
        TextColor3 = Gray,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        LayoutOrder = order
    }, TabList)

    Corner(button, 7)
    local outline = Stroke(button, BorderColor, 1.2, 0.25)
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
        }, 0.16)
        Tween(data.Stroke, {
            Color = selected and BrightPurple or BorderColor,
            Thickness = selected and 1.5 or 1.2,
            Transparency = selected and 0.05 or 0.25
        }, 0.16)
    end
    PageTitle.Text = "♛  " .. string.upper(name)
end

local function AddLabel(page, title, description)
    local box = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Card,
        BorderSizePixel = 0,
        ClipsDescendants = false
    }, page)
    Corner(box, 7)
    Stroke(box, BorderColor, 1.2, 0.22)

    Create("TextLabel", {
        Size = UDim2.new(1, -14, 0, 15),
        Position = UDim2.new(0, 7, 0, 4),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    Create("TextLabel", {
        Size = UDim2.new(1, -14, 0, 13),
        Position = UDim2.new(0, 7, 0, 20),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Gray,
        TextSize = 8.5,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    return box
end

local function AddToggle(page, title, description, callback)
    local enabled = false

    local box = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = Card,
        BorderSizePixel = 0,
        ClipsDescendants = false
    }, page)
    Corner(box, 7)
    Stroke(box, BorderColor, 1.2, 0.22)

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 15),
        Position = UDim2.new(0, 7, 0, 4),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = White,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 13),
        Position = UDim2.new(0, 7, 0, 20),
        BackgroundTransparency = 1,
        Text = description,
        TextColor3 = Gray,
        TextSize = 8.5,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, box)

    local toggle = Create("TextButton", {
        Size = UDim2.new(0, 38, 0, 18),
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -7, 0.5, 0),
        BackgroundColor3 = Color3.fromRGB(55, 50, 65),
        Text = "",
        AutoButtonColor = false
    }, box)
    Corner(toggle, 999)
    Stroke(toggle, BrightPurple, 1, 0.35)

    local circle = Create("Frame", {
        Size = UDim2.new(0, 12, 0, 12),
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 3, 0.5, 0),
        BackgroundColor3 = White,
        BorderSizePixel = 0
    }, toggle)
    Corner(circle, 999)

    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        Tween(toggle, {
            BackgroundColor3 = enabled and Purple or Color3.fromRGB(55, 50, 65)
        }, 0.16)
        Tween(circle, {
            Position = enabled and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
        }, 0.16)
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
    Size = UDim2.new(1, -OUTER_PAD * 2, 0, FOOTER_HEIGHT),
    Position = UDim2.new(0, OUTER_PAD, 1, -(FOOTER_HEIGHT + 3)),
    BackgroundTransparency = 1,
    Text = "♛ HAVRIX • POWER BY PASSION",
    TextColor3 = BrightPurple,
    TextSize = 8.5,
    Font = Enum.Font.GothamBold,
    TextTruncate = Enum.TextTruncate.AtEnd
}, MainContent)

-- Floating Toggle Button
local Floating = Create("TextButton", {
    Name = "HAVRIX_Floating",
    Size = UDim2.new(0, 48, 0, 48),
    Position = UDim2.new(0, 16, 0.5, -24),
    BackgroundColor3 = Dark,
    Text = "♛\nH",
    TextColor3 = BrightPurple,
    TextSize = 14,
    Font = Enum.Font.GothamBlack,
    Visible = false,
    AutoButtonColor = false,
    ZIndex = 20
}, ScreenGui)
Corner(Floating, 999)
Stroke(Floating, BrightPurple, 2, 0.05)

MakeDraggable(Header, Main)

local Transitioning = false

local function SetMenuVisible(show)
    if Transitioning then return end
    Transitioning = true

    if not show then
        Tween(MainScale, { Scale = math.max(0.15, WindowScale * 0.5) }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.19, function()
            if not ScreenGui.Parent then return end
            Main.Visible = false
            MainScale.Scale = WindowScale

            Floating.Visible = true
            Floating.Size = UDim2.new(0, 0, 0, 0)
            Tween(Floating, { Size = UDim2.new(0, 48, 0, 48) }, 0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            task.delay(0.23, function() Transitioning = false end)
        end)
    else
        Tween(Floating, { Size = UDim2.new(0, 0, 0, 0) }, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        task.delay(0.16, function()
            if not ScreenGui.Parent then return end
            Floating.Visible = false
            Floating.Size = UDim2.new(0, 48, 0, 48)

            Main.Visible = true
            MainScale.Scale = math.max(0.15, WindowScale * 0.5)
            Tween(MainScale, { Scale = WindowScale }, 0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            task.delay(0.25, function() Transitioning = false end)
        end)
    end
end

Minimize.MouseButton1Click:Connect(function()
    if Main.Visible then SetMenuVisible(false) end
end)

MakeDraggable(Floating, Floating, function()
    if Floating.Visible then SetMenuVisible(true) end
end)

Close.MouseButton1Click:Connect(function()
    if Transitioning then return end
    Transitioning = true
    Tween(MainScale, { Scale = 0.1 }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.2, function()
        ScreenGui:Destroy()
    end)
end)

local function AdaptScreen()
    local camera = workspace.CurrentCamera
    if not camera then return end

    local vp = camera.ViewportSize
    local availW = math.max(1, vp.X - 24)
    local availH = math.max(1, vp.Y - 24)

    local fitScale = math.min(availW / BASE_WIDTH, availH / BASE_HEIGHT, 1.45)
    WindowScale = math.clamp(fitScale, 0.35, 1.45)

    Main.Size = UDim2.new(0, BASE_WIDTH, 0, BASE_HEIGHT)
    if Main.Position.X.Scale ~= 0 or Main.Position.Y.Scale ~= 0 then
        Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    end
    if Main.Visible then
        MainScale.Scale = WindowScale
    end
    ClampTargetPosition(Main)
end

AdaptScreen()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(AdaptScreen)
end

print("[HAVRIX] UI V1.1 (400x260 Fixed Borders) Loaded Successfully")
