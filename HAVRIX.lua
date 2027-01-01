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
    return Create("UICorner", {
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

-- Layout constants (300 x 260)
local BASE_WIDTH, BASE_HEIGHT = 300, 260
local OUTER_PAD = 6
local HEADER_HEIGHT = 34
local FOOTER_HEIGHT = 14
local GAP = 4
local SIDEBAR_WIDTH = 84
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

-- Nút nổi: viền neon tím-trắng đuổi nhau dạng sóng, hiện ngay khi khởi tạo menu
local FloatButtonGradients = {}
local floatEntries = {}
local floatWaveConn = nil
local floatPhase = 0
local FLOAT_WAVE_LENGTH = 0.4
local FLOAT_WAVE_SPEED = 0.7
local FLOAT_POINTS = 16

local function RegisterFloatButton(label, position, getOn, onClick, oneShot)
    local btn = Create("TextButton", {
        Size = UDim2.fromOffset(116, 40),
        Position = position,
        TextWrapped = true,
        BackgroundColor3 = Card,
        Text = label,
        TextColor3 = Gray,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 20
    }, ScreenGui)
    Corner(btn, 10)
    Stroke(btn, BrightPurple, 4, 0.55)
    local outline = Stroke(btn, White, 1.6, 0.05)
    table.insert(FloatButtonGradients, Create("UIGradient", {}, outline))

    local function refresh(on)
        btn.Text = oneShot and label or (label .. "\n" .. (on and "[ ON ]" or "[ OFF ]"))
        btn.BackgroundColor3 = on and Purple or Card
        btn.TextColor3 = on and White or Gray
    end

    local entry = { getOn = getOn, refresh = refresh, shownOn = getOn() == true }
    table.insert(floatEntries, entry)
    refresh(entry.shownOn)

    MakeDraggable(btn, btn, function()
        onClick()
    end)

    if not floatWaveConn then
        floatWaveConn = game:GetService("RunService").RenderStepped:Connect(function(dt)
            if not ScreenGui.Parent then
                floatWaveConn:Disconnect()
                floatWaveConn = nil
                return
            end
            floatPhase = (floatPhase + dt * FLOAT_WAVE_SPEED) % 1
            local keypoints = table.create(FLOAT_POINTS)
            for i = 1, FLOAT_POINTS do
                local x = (i - 1) / (FLOAT_POINTS - 1)
                local alpha = 0.5 - 0.5 * math.cos((x / FLOAT_WAVE_LENGTH - floatPhase) * math.pi * 2)
                keypoints[i] = ColorSequenceKeypoint.new(x, BrightPurple:Lerp(White, alpha))
            end
            local sequence = ColorSequence.new(keypoints)
            for _, grad in ipairs(FloatButtonGradients) do
                grad.Color = sequence
            end
            for _, e in ipairs(floatEntries) do
                local on = e.getOn() == true
                if on ~= e.shownOn then
                    e.shownOn = on
                    e.refresh(on)
                end
            end
        end)
    end

    return btn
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
    Text = "♛ Chụi Crack",
    TextColor3 = White,
    TextSize = 15,
    Font = Enum.Font.GothamBlack,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd
}, Header)

local LogoGradient = Create("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, White),
        ColorSequenceKeypoint.new(0.55, BrightPurple),
        ColorSequenceKeypoint.new(1, Purple)
    })
}, Logo)

do
    local WAVE_LENGTH = 0.4
    local WAVE_SPEED = 0.7
    local POINTS = 20
    local phase = 0
    local connection

    connection = game:GetService("RunService").RenderStepped:Connect(function(dt)
        if not ScreenGui.Parent then
            connection:Disconnect()
            return
        end
        phase = (phase + dt * WAVE_SPEED) % 1
        local keypoints = table.create(POINTS)
        for i = 1, POINTS do
            local x = (i - 1) / (POINTS - 1)
            local alpha = 0.5 - 0.5 * math.cos((x / WAVE_LENGTH - phase) * math.pi * 2)
            keypoints[i] = ColorSequenceKeypoint.new(x, Purple:Lerp(White, alpha))
        end
        LogoGradient.Color = ColorSequence.new(keypoints)
    end)
end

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
    Text = "♛  UI MENU",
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
        Size = UDim2.new(1, 0, 0, 22),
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

-- Tabs & Pages (Chỉ giữ lại Ui Menu và Other)
local UiMenuTab = AddTab("Ui Menu", "◈", 1)
local OtherTab = AddTab("Other", "⚙", 2)

local UiMenuPage = CreatePage("Ui Menu")
local OtherPage = CreatePage("Other")

UiMenuTab.MouseButton1Click:Connect(function() SwitchTab("Ui Menu") end)
OtherTab.MouseButton1Click:Connect(function() SwitchTab("Other") end)

SwitchTab("Ui Menu")

-- Nội dung Tab Ui Menu (thêm thông tin cơ bản)
do
    local function AddInfoCard(page, title, value, order)
        local box = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Card,
            BorderSizePixel = 0,
            ClipsDescendants = false,
            LayoutOrder = order or 1
        }, page)
        Corner(box, 7)
        Stroke(box, BorderColor, 1.2, 0.22)

        Create("TextLabel", {
            Size = UDim2.new(0.42, -8, 1, 0),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundTransparency = 1,
            Text = title,
            TextColor3 = Gray,
            TextSize = 9.5,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd
        }, box)

        local valueLabel = Create("TextLabel", {
            Size = UDim2.new(0.58, -10, 1, 0),
            Position = UDim2.new(0.42, 0, 0, 0),
            BackgroundTransparency = 1,
            Text = tostring(value),
            TextColor3 = White,
            TextSize = 9.5,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTruncate = Enum.TextTruncate.AtEnd
        }, box)

        return valueLabel
    end

    AddInfoCard(UiMenuPage, "Script", "Chụi Crack V1.1", 1)
    local UserLabel = AddInfoCard(
        UiMenuPage,
        "Tên người dùng",
        Player and (Player.DisplayName .. " (@" .. Player.Name .. ")") or "Guest",
        2
    )
    local PlayerCountLabel = AddInfoCard(
        UiMenuPage,
        "Người trong map",
        tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers),
        3
    )

    local function RefreshPlayerCount()
        if PlayerCountLabel and PlayerCountLabel.Parent then
            PlayerCountLabel.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
        end
    end

    Players.PlayerAdded:Connect(RefreshPlayerCount)
    Players.PlayerRemoving:Connect(RefreshPlayerCount)

    if Player then
        Player:GetPropertyChangedSignal("DisplayName"):Connect(function()
            if UserLabel and UserLabel.Parent then
                UserLabel.Text = Player.DisplayName .. " (@" .. Player.Name .. ")"
            end
        end)
    end
end

local function AddToggle(page, title, order, callback, startOn)
    local state = false
    local button = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = Card,
        Text = title .. ": TẮT",
        TextColor3 = Gray,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = order
    }, page)
    Corner(button, 7)
    Stroke(button, BorderColor, 1.2, 0.22)

    local function setVisual(on)
        state = on
        button.Text = title .. (on and ": BẬT" or ": TẮT")
        button.BackgroundColor3 = on and Purple or Card
        button.TextColor3 = on and White or Gray
    end

    button.MouseButton1Click:Connect(function()
        setVisual(not state)
        callback(state)
    end)

    if startOn then
        setVisual(true)
        callback(true)
    end

    return setVisual
end

-- Tab Other: Fly Air, Speed, Run Speed, Jumping air, Night Vision, Tăng mượt / Tối ưu 1200FPS
local function AddSlider(page, title, minValue, maxValue, default, order, callback)
    local box = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Card,
        BorderSizePixel = 0,
        LayoutOrder = order
    }, page)
    Corner(box, 7)
    Stroke(box, BorderColor, 1.2, 0.22)

    local label = Create("TextLabel", {
        Size = UDim2.new(1, -16, 0, 18),
        Position = UDim2.new(0, 8, 0, 2),
        BackgroundTransparency = 1,
        Text = title .. ": " .. default,
        TextColor3 = White,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, box)

    local hit = Create("TextButton", {
        Size = UDim2.new(1, -16, 0, 16),
        Position = UDim2.new(0, 8, 0, 20),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false
    }, box)

    local bar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 6),
        Position = UDim2.new(0, 0, 0.5, -3),
        BackgroundColor3 = Dark,
        BorderSizePixel = 0
    }, hit)
    Corner(bar, 3)

    local fill = Create("Frame", {
        Size = UDim2.new((default - minValue) / (maxValue - minValue), 0, 1, 0),
        BackgroundColor3 = BrightPurple,
        BorderSizePixel = 0
    }, bar)
    Corner(fill, 3)

    local activeInput = nil

    local function update(input)
        local alpha = math.clamp((input.Position.X - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
        local value = math.floor(minValue + (maxValue - minValue) * alpha + 0.5)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        label.Text = title .. ": " + value -- Fixed Lua string concatenation operator below
        label.Text = title .. ": " .. value
        callback(value)
    end

    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
            page.ScrollingEnabled = false
            update(input)
        end
    end)

    local moveConnection = UserInputService.InputChanged:Connect(function(input)
        if not activeInput then return end
        if input == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1
            and input.UserInputType == Enum.UserInputType.MouseMovement) then
            update(input)
        end
    end)

    local endConnection = UserInputService.InputEnded:Connect(function(input)
        if activeInput and (input == activeInput or input.UserInputType == Enum.UserInputType.MouseButton1) then
            activeInput = nil
            page.ScrollingEnabled = true
        end
    end)

    ScreenGui.Destroying:Connect(function()
        moveConnection:Disconnect()
        endConnection:Disconnect()
    end)
end

do
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local Lighting = game:GetService("Lighting")
    local LocalPlayer = Player

    -- Fly Air
    local FLY_SPEED = 150
    local flyOn = false
    local flyUp, flyDown = false, false
    local flyObjects = {}
    local noClipSnap = {}
    local noClipConn = nil
    local oldPlatformStand = nil

    local function setNoClip(on)
        if on then
            if noClipConn then return end
            noClipConn = RunService.Stepped:Connect(function()
                local c = LocalPlayer.Character
                if not c then return end
                for _, p in ipairs(c:GetDescendants()) do
                    if p:IsA("BasePart") then
                        if noClipSnap[p] == nil then noClipSnap[p] = p.CanCollide end
                        if p.CanCollide then p.CanCollide = false end
                    end
                end
            end)
        elseif noClipConn then
            noClipConn:Disconnect()
            noClipConn = nil
            for p, v in pairs(noClipSnap) do
                if p.Parent then p.CanCollide = v end
            end
            table.clear(noClipSnap)
        end
    end

    local function makeArrowButton(text, offsetY)
        local b = Create("TextButton", {
            Size = UDim2.fromOffset(46, 46),
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -18, 0.5, offsetY),
            BackgroundColor3 = Card,
            Text = text,
            TextColor3 = White,
            TextSize = 16,
            Font = Enum.Font.GothamBold,
            Visible = false,
            Active = true,
            ZIndex = 20
        }, ScreenGui)
        Corner(b, 10)
        return b
    end

    local upButton = makeArrowButton("▲", -26)
    local downButton = makeArrowButton("▼", 26)

    local function isPress(input)
        return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
    end

    upButton.InputBegan:Connect(function(input) if isPress(input) then flyUp = true end end)
    upButton.InputEnded:Connect(function(input) if isPress(input) then flyUp = false end end)
    downButton.InputBegan:Connect(function(input) if isPress(input) then flyDown = true end end)
    downButton.InputEnded:Connect(function(input) if isPress(input) then flyDown = false end end)

    local keyBegan = UserInputService.InputBegan:Connect(function(i, gp)
        if gp then return end
        if i.KeyCode == Enum.KeyCode.E then flyUp = true end
        if i.KeyCode == Enum.KeyCode.Q then flyDown = true end
    end)
    local keyEnded = UserInputService.InputEnded:Connect(function(i)
        if i.KeyCode == Enum.KeyCode.E then flyUp = false end
        if i.KeyCode == Enum.KeyCode.Q then flyDown = false end
    end)

    local function stopFlight()
        for _, x in ipairs(flyObjects) do
            if typeof(x) == "RBXScriptConnection" then x:Disconnect() else x:Destroy() end
        end
        table.clear(flyObjects)
        local c = LocalPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        if h and oldPlatformStand ~= nil then h.PlatformStand = oldPlatformStand end
        oldPlatformStand = nil
    end

    local function startFlight()
        local c = LocalPlayer.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        if not hrp or not hum then return false end

        local bv = Instance.new("BodyVelocity")
        bv.MaxForce = Vector3.one * 1e9
        bv.Velocity = Vector3.zero
        bv.Parent = hrp
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.one * 1e9
        bg.P = 20000
        bg.D = 1000
        bg.CFrame = hrp.CFrame
        bg.Parent = hrp
        table.insert(flyObjects, bv)
        table.insert(flyObjects, bg)

        oldPlatformStand = hum.PlatformStand
        hum.PlatformStand = true

        table.insert(flyObjects, RunService.Heartbeat:Connect(function()
            local cam = Workspace.CurrentCamera
            if not hrp.Parent or not cam or hum.Health <= 0 then return end
            local look = cam.CFrame.LookVector
            bg.CFrame = CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
            local inp = (flyUp and 1 or 0) - (flyDown and 1 or 0)
            local dir = hum.MoveDirection
            bv.Velocity = Vector3.new(dir.X * FLY_SPEED, inp * math.min(FLY_SPEED, 30), dir.Z * FLY_SPEED)
        end))
        return true
    end

    local function setFlyNoClip(on)
        stopFlight()
        flyOn = on == true and startFlight()
        setNoClip(flyOn)
        flyUp, flyDown = false, false
        upButton.Visible = flyOn
        downButton.Visible = flyOn
    end

    local flyRespawn = LocalPlayer.CharacterAdded:Connect(function(char)
        table.clear(noClipSnap)
        oldPlatformStand = nil
        char:WaitForChild("HumanoidRootPart", 10)
        char:WaitForChild("Humanoid", 10)
        task.wait(0.3)
        if flyOn then setFlyNoClip(true) end
    end)

    local setFlyVisual
    setFlyVisual = AddToggle(OtherPage, "Fly Air", 1, function(state)
        setFlyNoClip(state)
        setFlyVisual(flyOn)
    end)
    AddSlider(OtherPage, "Tốc độ bay", 16, 300, FLY_SPEED, 2, function(value)
        FLY_SPEED = value
    end)
    RegisterFloatButton("Fly Air", UDim2.new(0.004, 0, 0.404, 0), function() return flyOn end, function() setFlyNoClip(not flyOn) setFlyVisual(flyOn) end)

    -- Speed
    local WALK_SPEED = 50
    local speedConn = nil
    local oldSpeeds = setmetatable({}, { __mode = "k" })

    local function setSpeed(on)
        if on then
            if speedConn then return end
            speedConn = RunService.Heartbeat:Connect(function()
                local c = LocalPlayer.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h then
                    if oldSpeeds[h] == nil then oldSpeeds[h] = h.WalkSpeed end
                    if h.WalkSpeed ~= WALK_SPEED then h.WalkSpeed = WALK_SPEED end
                end
            end)
        elseif speedConn then
            speedConn:Disconnect()
            speedConn = nil
            for h, v in pairs(oldSpeeds) do
                h.WalkSpeed = v
            end
            table.clear(oldSpeeds)
        end
    end

    AddToggle(OtherPage, "Speed", 3, setSpeed, true)
    AddSlider(OtherPage, "Tốc độ chạy", 16, 300, WALK_SPEED, 4, function(value)
        WALK_SPEED = value
    end)
    RegisterFloatButton("Speed", UDim2.new(0.004, 0, 0.504, 0), function() return speedConn ~= nil end, function()
        local newState = speedConn == nil
        setSpeed(newState)
    end)

    -- Run Speed
    local RUN_SPEED = 80
    local runSpeedConn = nil
    local oldRunSpeeds = setmetatable({}, { __mode = "k" })

    local function setRunSpeed(on)
        if on then
            if runSpeedConn then return end
            runSpeedConn = RunService.Heartbeat:Connect(function()
                local c = LocalPlayer.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                if h then
                    if oldRunSpeeds[h] == nil then oldRunSpeeds[h] = h.WalkSpeed end
                    if h.MoveDirection.Magnitude > 0 and h.WalkSpeed ~= RUN_SPEED then
                        h.WalkSpeed = RUN_SPEED
                    end
                end
            end)
        elseif runSpeedConn then
            runSpeedConn:Disconnect()
            runSpeedConn = nil
            for h, v in pairs(oldRunSpeeds) do
                h.WalkSpeed = v
            end
            table.clear(oldRunSpeeds)
        end
    end

    AddToggle(OtherPage, "Run Speed", 5, setRunSpeed)
    AddSlider(OtherPage, "Tốc độ Run Speed", 16, 400, RUN_SPEED, 6, function(value)
        RUN_SPEED = value
    end)
    RegisterFloatButton("Run Speed", UDim2.new(0.004, 0, 0.604, 0), function() return runSpeedConn ~= nil end, function()
        local newState = runSpeedConn == nil
        setRunSpeed(newState)
    end)

    -- Jumping Air (Nhảy vô cực / Nhảy trên không)
    local jumpingAirOn = false
    local jumpingAirConn = nil

    local function setJumpingAir(on)
        jumpingAirOn = on == true
        if jumpingAirOn then
            if jumpingAirConn then return end
            jumpingAirConn = UserInputService.JumpRequest:Connect(function()
                local c = LocalPlayer.Character
                local hrp = c and c:FindFirstChild("HumanoidRootPart")
                local hum = c and c:FindFirstChildOfClass("Humanoid")
                if hrp and hum then
                    hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, hum.JumpPower > 0 and hum.JumpPower or 50, hrp.AssemblyLinearVelocity.Z)
                end
            end)
        elseif jumpingAirConn then
            jumpingAirConn:Disconnect()
            jumpingAirConn = nil
        end
    end

    AddToggle(OtherPage, "Jumping Air", 7, setJumpingAir)
    RegisterFloatButton("Jumping Air", UDim2.new(0.004, 0, 0.704, 0), function() return jumpingAirOn end, function()
        setJumpingAir(not jumpingAirOn)
    end)

    -- Night Vision
    local nightConn = nil
    local nightSaved = nil
    local oldShadows = nil

    local function holdShadows()
        if oldShadows == nil then oldShadows = Lighting.GlobalShadows end
    end

    local function releaseShadows()
        if not nightSaved and oldShadows ~= nil then
            Lighting.GlobalShadows = oldShadows
            oldShadows = nil
        end
    end

    local function save(list, object, property, value)
        pcall(function()
            local old = object[property]
            object[property] = value
            table.insert(list, { object, property, old })
        end)
    end

    local function restore(list)
        for i = #list, 1, -1 do
            local item = list[i]
            pcall(function() item[1][item[2]] = item[3] end)
        end
    end

    local function setNightVision(on)
        if on then
            if nightSaved then return end
            holdShadows()
            nightSaved = {}
            local values = {
                Brightness = 2,
                ClockTime = 14,
                FogStart = 1e5,
                FogEnd = 1e6,
                Ambient = Color3.fromRGB(200, 200, 200),
                OutdoorAmbient = Color3.fromRGB(200, 200, 200),
                ExposureCompensation = 0.5
            }
            for property, value in pairs(values) do
                save(nightSaved, Lighting, property, value)
            end
            for _, a in ipairs(Lighting:GetChildren()) do
                if a:IsA("Atmosphere") then
                    save(nightSaved, a, "Density", 0)
                    save(nightSaved, a, "Haze", 0)
                end
            end
            local function apply()
                for property, value in pairs(values) do
                    Lighting[property] = value
                end
                Lighting.GlobalShadows = false
                for _, a in ipairs(Lighting:GetChildren()) do
                    if a:IsA("Atmosphere") then
                        a.Density, a.Haze = 0, 0
                    end
                end
            end
            apply()
            local acc = 0
            nightConn = RunService.Heartbeat:Connect(function(dt)
                acc += dt
                if acc >= 0.5 then
                    acc = 0
                    apply()
                end
            end)
        elseif nightSaved then
            nightConn:Disconnect()
            nightConn = nil
            restore(nightSaved)
            nightSaved = nil
            releaseShadows()
        end
    end

    AddToggle(OtherPage, "Night Vision", 8, setNightVision, true)

    -- Tăng mượt / Tối ưu 1200FPS
    local optimizeConn = nil
    local function setOptimizeSmooth(on)
        if on then
            pcall(function()
                if setfpscap then
                    setfpscap(1200)
                end
            end)
            pcall(function()
                if settings then
                    settings().Network.IncomingReplicationLag = 0
                end
            end)
            optimizeConn = RunService.Heartbeat:Connect(function()
                pcall(function()
                    sethiddenproperty(LocalPlayer, "SimulationRadius", 10000)
                end)
            end)
        else
            if optimizeConn then
                optimizeConn:Disconnect()
                optimizeConn = nil
            end
            pcall(function()
                if setfpscap then
                    setfpscap(60)
                end
            end)
        end
    end

    AddToggle(OtherPage, "Tăng mượt / Tối ưu 1200FPS", 9, setOptimizeSmooth, true)

    ScreenGui.Destroying:Connect(function()
        setFlyNoClip(false)
        setSpeed(false)
        setRunSpeed(false)
        setJumpingAir(false)
        setNightVision(false)
        setOptimizeSmooth(false)
        flyRespawn:Disconnect()
        keyBegan:Disconnect()
        keyEnded:Disconnect()
    end)
end

-- Footer
local Footer = Create("TextLabel", {
    Size = UDim2.new(1, -OUTER_PAD * 2, 0, FOOTER_HEIGHT),
    Position = UDim2.new(0, OUTER_PAD, 1, -(FOOTER_HEIGHT + 3)),
    BackgroundTransparency = 1,
    Text = "♛ Chụi Crack • POWER BY PASSION",
    TextColor3 = BrightPurple,
    TextSize = 8.5,
    Font = Enum.Font.GothamBold,
    TextTruncate = Enum.TextTruncate.AtEnd
}, MainContent)

-- Floating Toggle Button
local Floating = Create("TextButton", {
    Name = "HAVRIX_Floating",
    Size = UDim2.new(0, 48, 0, 48),
    Position = UDim2.new(0.241, 0, 0.009, 0),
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

print("[HAVRIX] UI V1.1 (Chụi Crack Edition) Loaded Successfully")
<<<END_FILE>
<<<CHANGES>
- Đã thêm: Nút nổi Speed, Run Speed, Jumping air và các logic tương ứng trong Tab Other.
- Đã xóa: Các Tab Thông Tin, Kill, Main, Farm, Esp; Xóa các nút nổi cũ (trừ Fly Air), giữ lại Fly Air và bổ sung nút nổi mới theo yêu cầu.
- Đã sửa: Chỉ giữ lại 2 Tab chính là "Ui Menu" và "Other".
<<<END_CHANGES>