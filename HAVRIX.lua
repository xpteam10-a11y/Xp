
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
    Text = "♛ HAVRIX",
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
    Text = "♛  THÔNG TIN",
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

-- Tabs & Pages (Giữ Thông Tin + Tạo Kill, Main, Farm, Other, Esp)
local InfoTab = AddTab("Thông Tin", "ⓘ", 1)
local KillTab = AddTab("Kill", "⚔", 2)
local MainTab = AddTab("Main", "◈", 3)
local FarmTab = AddTab("Farm", "⚡", 4)
local OtherTab = AddTab("Other", "⚙", 6)
local EspTab = AddTab("Esp", "◎", 5)
local BringTab = AddTab("Tele Bring", "⇄", 7)

local InfoPage = CreatePage("Thông Tin")
local KillPage = CreatePage("Kill")
local MainPage = CreatePage("Main")
local FarmPage = CreatePage("Farm")
local OtherPage = CreatePage("Other")
local EspPage = CreatePage("Esp")
local BringPage = CreatePage("Tele Bring")

-- Nội dung Tab Thông Tin
AddInfoCard(InfoPage, "Script", "HAVRIX UI V1.1", 1)
local UserLabel = AddInfoCard(
    InfoPage,
    "Tên người dùng",
    Player and (Player.DisplayName .. " (@" .. Player.Name .. ")") or "Guest",
    2
)
local PlayerCountLabel = AddInfoCard(
    InfoPage,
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

InfoTab.MouseButton1Click:Connect(function() SwitchTab("Thông Tin") end)
KillTab.MouseButton1Click:Connect(function() SwitchTab("Kill") end)
MainTab.MouseButton1Click:Connect(function() SwitchTab("Main") end)
FarmTab.MouseButton1Click:Connect(function() SwitchTab("Farm") end)
OtherTab.MouseButton1Click:Connect(function() SwitchTab("Other") end)
EspTab.MouseButton1Click:Connect(function() SwitchTab("Esp") end)
BringTab.MouseButton1Click:Connect(function() SwitchTab("Tele Bring") end)

SwitchTab("Thông Tin")

-- Tab Kill: Kill Aura, Tele Kill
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

do
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Player

    local KILL_AURA_LOOP_DELAY = 0.1
    local killAuraRadius = 150
    local killAuraHitCounter = 1
    local killAuraMaxTargets = 5

    local function killAuraWeaponRemote()
        local names, seen = {}, {}
        local character = LocalPlayer.Character
        if character then
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Tool") then
                    local name = nil
                    if string.find(child.Name, "Spear", 1, true) then
                        name = "SpearHit"
                    elseif string.find(child.Name, "Sword", 1, true) or string.find(child.Name, "Scythe", 1, true) or string.find(child.Name, "Trident", 1, true) or string.find(child.Name, "Cutlass", 1, true) or string.find(child.Name, "Monk Staff", 1, true) or string.find(child.Name, "Mace", 1, true) then
                        name = "SwordHit"
                    elseif string.find(child.Name, "Axe", 1, true) then
                        name = "AxeHit"
                    end
                    if name and not seen[name] then
                        seen[name] = true
                        table.insert(names, name)
                    end
                end
            end
        end
        return names
    end

    local function killAuraStep()
        local character = LocalPlayer.Character
        local hrp = character and character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local remotes = {}
        local holdingSword = false
        for _, remoteName in ipairs(killAuraWeaponRemote()) do
            local remote = ReplicatedStorage:FindFirstChild(remoteName)
            if remote and remote:IsA("RemoteEvent") then
                table.insert(remotes, remote)
                if remoteName == "SwordHit" then holdingSword = true end
            end
        end
        local debris = Workspace:FindFirstChild("_Debris")
        local npcs = debris and debris:FindFirstChild("NPCs")
        if not (#remotes > 0 and npcs) then return end
        if holdingSword then
            for _, swordTool in ipairs(character:GetChildren()) do
                local swordRemote = swordTool:IsA("Tool") and swordTool:FindFirstChild("Remote")
                if swordRemote and swordRemote:IsA("RemoteEvent") and (string.find(swordTool.Name, "Sword", 1, true) or string.find(swordTool.Name, "Scythe", 1, true) or string.find(swordTool.Name, "Trident", 1, true) or string.find(swordTool.Name, "Cutlass", 1, true) or string.find(swordTool.Name, "Monk Staff", 1, true) or string.find(swordTool.Name, "Mace", 1, true)) then
                    pcall(function()
                        swordRemote:FireServer("Attack")
                    end)
                end
            end
        end
        local maxHits = killAuraMaxTargets
        local candidates = {}
        for _, mob in ipairs(npcs:GetChildren()) do
            if mob:IsA("Model") then
                local hum = mob:FindFirstChildOfClass("Humanoid")
                local part = mob:FindFirstChild("HumanoidRootPart") or mob:FindFirstChildWhichIsA("BasePart")
                if part and (not hum or hum.Health > 0) then
                    local dist = (part.Position - hrp.Position).Magnitude
                    if dist <= killAuraRadius then
                        table.insert(candidates, { mob = mob, hum = hum, dist = dist })
                    end
                end
            end
        end
        table.sort(candidates, function(a, b) return a.dist < b.dist end)
        local hitCount = 0
        for _, c in ipairs(candidates) do
            if hitCount >= maxHits then break end
            -- Mob có Humanoid dùng "npc_humanoid", mob còn lại dùng "npc_attribute" (quy tắc tạm, cần kiểm tra)
            local attackKind = c.hum and "npc_humanoid" or "npc_attribute"
            for _, hitRemote in ipairs(remotes) do
                local counter = killAuraHitCounter
                killAuraHitCounter += 1
                pcall(function()
                    hitRemote:FireServer(c.mob, attackKind, counter)
                end)
            end
            hitCount += 1
        end
    end

    local killAuraOn = false
    local killAuraSession = 0

    local function setKillAura(state)
        killAuraOn = state == true
        killAuraSession += 1
        if killAuraOn then
            local session = killAuraSession
            task.spawn(function()
                while killAuraOn and session == killAuraSession and ScreenGui.Parent do
                    pcall(killAuraStep)
                    task.wait(KILL_AURA_LOOP_DELAY)
                end
            end)
        end
    end

    AddToggle(KillPage, "Kill Aura", 1, setKillAura, true)
end

do
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function frtIsAlive(mob)
        if not (mob and mob.Parent) then return false end
        local hum = mob:FindFirstChildOfClass("Humanoid")
        return hum ~= nil and hum.Health > 0
    end

    local TELE_KILL_RANGE = 250
    local TELE_KILL_RADIUS = 15
    local TELE_KILL_SPEED = 2880
    local teleKillOn = false
    local teleKillSession = 0

    local function teleKillRoot(mob)
        return mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart or mob:FindFirstChildWhichIsA("BasePart")
    end

    local function teleKillNearest(originPos)
        local debris = Workspace:FindFirstChild("_Debris")
        local npcs = debris and debris:FindFirstChild("NPCs")
        if not npcs then return nil end
        local best, bestDist = nil, math.huge
        for _, mob in ipairs(npcs:GetDescendants()) do
            if mob:IsA("Model") and frtIsAlive(mob) then
                local root = teleKillRoot(mob)
                if root then
                    local d = (root.Position - originPos).Magnitude
                    if d <= TELE_KILL_RANGE and d < bestDist then
                        best, bestDist = mob, d
                    end
                end
            end
        end
        return best
    end

    local setTeleKillVisual

    local function setTeleKill(state)
        teleKillOn = state == true
        setTeleKillVisual(teleKillOn)
        if teleKillOn then
            teleKillSession += 1
            local session = teleKillSession
            task.spawn(function()
                local target = nil
                local angle = 0
                local last = os.clock()

                while teleKillOn and session == teleKillSession and ScreenGui.Parent do
                    local hrp = hrpOfMe()
                    if not hrp then
                        target = nil
                        task.wait(0.2)
                        continue
                    end
                    if not (target and frtIsAlive(target) and teleKillRoot(target)) then
                        target = teleKillNearest(hrp.Position)
                        if target then
                            local troot = teleKillRoot(target)
                            local back = -troot.CFrame.LookVector
                            angle = math.atan2(back.Z, back.X)
                            last = os.clock()
                        end
                    end
                    if target then
                        local root = teleKillRoot(target)
                        if root then
                            local now = os.clock()
                            local dt = math.min(now - last, 0.1)
                            last = now
                            angle += math.rad(TELE_KILL_SPEED) * dt
                            local center = root.Position
                            local pos = center + Vector3.new(math.cos(angle), 0, math.sin(angle)) * TELE_KILL_RADIUS
                            hrp.CFrame = CFrame.lookAt(pos, Vector3.new(center.X, pos.Y, center.Z))
                        end
                    end
                    last = os.clock()
                    task.wait(target and 0 or 0.2)
                end

                if session == teleKillSession then
                    teleKillOn = false
                    setTeleKillVisual(false)
                end
            end)
        end
    end

    setTeleKillVisual = AddToggle(KillPage, "Tele Kill", 2, setTeleKill)
end

-- Tab Esp: Esp Line, Esp Box, Esp Name, Esp Distance, Esp Xương, Esp Health, Esp Quantity, Esp Ray, Esp Hologram
do
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Player

    -- ESP 2D dùng Frame/TextLabel của Roblox (không cần Drawing API) nên luôn khả dụng
    local HAS_DRAWING = true

    local ESP_PURPLE = Color3.fromRGB(191, 64, 255)
    local ESP_BLACK = Color3.fromRGB(0, 0, 0)
    local ESP_DARK = Color3.fromRGB(15, 0, 25)
    local ESP_LOW = Color3.fromRGB(255, 70, 90)
    local ESP_RAY_LENGTH = 20
    local ESP_FEATURE_ORDER = { "Box", "Line", "Name", "Distance", "Health", "Skeleton", "Ray", "Hologram" }

    local ESP_SKELETON_R15 = {
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
        { "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
        { "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
    }
    local ESP_SKELETON_R6 = {
        { "Head", "Torso" },
        { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
        { "Torso", "Left Leg" }, { "Torso", "Right Leg" },
    }

    local BOX_CORNERS = {}
    for _, sx in ipairs({ -1, 1 }) do
        for _, sy in ipairs({ -1, 1 }) do
            for _, sz in ipairs({ -1, 1 }) do
                table.insert(BOX_CORNERS, Vector3.new(sx, sy, sz))
            end
        end
    end

    local BOX_EDGES = {}
    for i = 1, #BOX_CORNERS do
        for j = i + 1, #BOX_CORNERS do
            local a, b = BOX_CORNERS[i], BOX_CORNERS[j]
            local diff = (a.X ~= b.X and 1 or 0) + (a.Y ~= b.Y and 1 or 0) + (a.Z ~= b.Z and 1 or 0)
            if diff == 1 then
                table.insert(BOX_EDGES, { i, j })
            end
        end
    end

    local espToggles = {
        Line = false,
        Box = false,
        Name = false,
        Distance = false,
        Skeleton = false,
        Health = false,
        Quantity = false,
        Ray = false,
        Hologram = false,
    }
    local espRecords = {}
    local espQuantity = nil
    local espConnection = nil
    local espErrWarned = false

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    -- Lớp vẽ 2D bằng Frame/TextLabel, giữ API giống Drawing (Visible, From, To, Position, Size, Text...)
    local espRoot = nil
    local function getEspRoot()
        if espRoot and espRoot.Parent then
            return espRoot
        end
        espRoot = Instance.new("ScreenGui")
        espRoot.Name = "HAVRIX_ESP"
        espRoot.ResetOnSpawn = false
        espRoot.IgnoreGuiInset = true
        espRoot.DisplayOrder = 50
        espRoot.Parent = ParentGui
        return espRoot
    end

    local GuiDraw = {}
    local applyGuiDraw

    GuiDraw.__index = function(t, k)
        if k == "Remove" then
            return GuiDraw.Remove
        end
        return rawget(t, "_props")[k]
    end

    GuiDraw.__newindex = function(t, k, v)
        rawget(t, "_props")[k] = v
        applyGuiDraw(t)
    end

    GuiDraw.Remove = function(t)
        local inst = rawget(t, "_inst")
        if inst then
            pcall(function() inst:Destroy() end)
        end
        rawset(t, "_inst", nil)
    end

    applyGuiDraw = function(t)
        local inst = rawget(t, "_inst")
        if not inst then return end
        local p = rawget(t, "_props")
        local class = rawget(t, "_class")
        local color = p.Color or Color3.new(1, 1, 1)
        local opacity = p.Transparency or 1
        inst.ZIndex = p.ZIndex or 1
        inst.Visible = p.Visible == true

        if class == "Line" then
            local a = p.From or Vector2.zero
            local b = p.To or Vector2.zero
            local d = b - a
            inst.AnchorPoint = Vector2.new(0.5, 0.5)
            inst.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
            inst.Size = UDim2.fromOffset(d.Magnitude, p.Thickness or 1)
            inst.Rotation = math.deg(math.atan2(d.Y, d.X))
            inst.BackgroundColor3 = color
            inst.BackgroundTransparency = 1 - opacity
        elseif class == "Square" then
            local pos = p.Position or Vector2.zero
            local size = p.Size or Vector2.zero
            inst.AnchorPoint = Vector2.zero
            inst.Position = UDim2.fromOffset(pos.X, pos.Y)
            inst.Size = UDim2.fromOffset(size.X, size.Y)
            local stroke = inst:FindFirstChildOfClass("UIStroke")
            if p.Filled then
                inst.BackgroundColor3 = color
                inst.BackgroundTransparency = 1 - opacity
                if stroke then
                    stroke.Transparency = 1
                end
            else
                inst.BackgroundTransparency = 1
                if not stroke then
                    stroke = Instance.new("UIStroke")
                    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
                    stroke.Parent = inst
                end
                stroke.Color = color
                stroke.Thickness = p.Thickness or 1
                stroke.Transparency = 1 - opacity
            end
        else
            local pos = p.Position or Vector2.zero
            inst.Text = p.Text or ""
            inst.TextSize = p.Size or 13
            inst.TextColor3 = color
            inst.TextTransparency = 1 - opacity
            inst.AnchorPoint = p.Center and Vector2.new(0.5, 0) or Vector2.zero
            inst.Position = UDim2.fromOffset(pos.X, pos.Y)
            inst.TextXAlignment = p.Center and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
            inst.TextYAlignment = Enum.TextYAlignment.Top
            inst.TextStrokeTransparency = p.Outline and 0 or 1
            inst.TextStrokeColor3 = p.OutlineColor or Color3.new(0, 0, 0)
        end
    end

    local function makeDraw(class, props)
        local inst
        if class == "Text" then
            inst = Instance.new("TextLabel")
            inst.BackgroundTransparency = 1
            inst.Font = Enum.Font.GothamBold
            inst.Size = UDim2.fromOffset(600, 40)
        else
            inst = Instance.new("Frame")
            inst.BackgroundTransparency = 1
        end
        inst.BorderSizePixel = 0
        inst.Visible = false
        inst.Parent = getEspRoot()
        local t = setmetatable({ _class = class, _props = {}, _inst = inst }, GuiDraw)
        for k, v in pairs(props) do
            t._props[k] = v
        end
        applyGuiDraw(t)
        return t
    end

    -- Hai lớp neon: viền đen dày bên dưới, tím neon mảnh bên trên
    local function neonPair(class, thickness, extra)
        local outline, neon = {}, {}
        for k, v in pairs(extra or {}) do
            outline[k] = v
            neon[k] = v
        end
        outline.Color = ESP_BLACK
        outline.Thickness = thickness + 2.2
        outline.Transparency = 1
        outline.ZIndex = 1
        outline.Visible = false
        neon.Color = ESP_PURPLE
        neon.Thickness = thickness
        neon.Transparency = 1
        neon.ZIndex = 2
        neon.Visible = false
        return { makeDraw(class, outline), makeDraw(class, neon) }
    end

    local function neonText()
        return makeDraw("Text", {
            Text = "",
            Size = 13,
            Center = true,
            Outline = true,
            OutlineColor = ESP_BLACK,
            Color = ESP_PURPLE,
            Font = 2,
            Transparency = 1,
            ZIndex = 3,
            Visible = false,
        })
    end

    local function setPair(pair, props)
        for _, d in ipairs(pair) do
            for k, v in pairs(props) do
                d[k] = v
            end
        end
    end

    local function hidePair(pair)
        setPair(pair, { Visible = false })
    end

    local function hideAll(tbl)
        for _, d in pairs(tbl) do
            d.Visible = false
        end
    end

    local function destroyObjects(list)
        for _, obj in ipairs(list) do
            pcall(function()
                if typeof(obj) == "Instance" then
                    obj:Destroy()
                else
                    obj:Remove()
                end
            end)
        end
    end

    local function destroyFeature(rec, key)
        if rec.objs[key] then
            destroyObjects(rec.objs[key])
        end
        rec.objs[key] = nil
        rec.refs[key] = nil
    end

    local function destroyRecord(rec)
        for key in pairs(rec.objs) do
            destroyFeature(rec, key)
        end
    end

    local BUILD = {}

    BUILD.Box = function()
        local p = neonPair("Square", 1.3, { Filled = false })
        return p, p
    end

    BUILD.Line = function()
        local p = neonPair("Line", 1.4)
        return p, p
    end

    BUILD.Ray = function()
        local p = neonPair("Line", 1.4)
        return p, p
    end

    BUILD.Name = function()
        local t = neonText()
        return t, { t }
    end

    BUILD.Distance = function()
        local t = neonText()
        return t, { t }
    end

    BUILD.Health = function()
        local outline = makeDraw("Square", { Filled = false, Color = ESP_BLACK, Thickness = 2.5, ZIndex = 1, Visible = false })
        local bg = makeDraw("Square", { Filled = true, Color = ESP_DARK, ZIndex = 2, Visible = false })
        local fill = makeDraw("Square", { Filled = true, Color = ESP_PURPLE, ZIndex = 3, Visible = false })
        local refs = { outline = outline, bg = bg, fill = fill }
        return refs, { outline, bg, fill }
    end

    BUILD.Skeleton = function(rec)
        local list = {}
        if rec.model:FindFirstChild("UpperTorso") then
            list = ESP_SKELETON_R15
        elseif rec.model:FindFirstChild("Torso") then
            list = ESP_SKELETON_R6
        end
        local bones, objs = {}, {}
        for _, pair in ipairs(list) do
            local p = neonPair("Line", 1.2)
            table.insert(bones, { a = pair[1], b = pair[2], p = p })
            table.insert(objs, p[1])
            table.insert(objs, p[2])
        end
        return bones, objs
    end

    BUILD.Hologram = function(rec)
        local h = Instance.new("Highlight")
        h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        h.FillColor = ESP_PURPLE
        h.OutlineColor = ESP_PURPLE
        h.FillTransparency = 0.6
        h.Adornee = rec.model
        h.Parent = rec.model
        return h, { h }
    end

    local function computeBox(model, cam, vs)
        local ok, cf, size = pcall(model.GetBoundingBox, model)
        if not ok or not cf or not size then
            return nil
        end
        local camCF = cam.CFrame
        local NEAR = 0.1
        local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
        local function include(pc)
            local sp = cam:WorldToViewportPoint(camCF:PointToWorldSpace(pc))
            if sp.X < minX then minX = sp.X end
            if sp.X > maxX then maxX = sp.X end
            if sp.Y < minY then minY = sp.Y end
            if sp.Y > maxY then maxY = sp.Y end
        end
        -- Đổi 8 đỉnh sang không gian camera, cắt các cạnh tại mặt phẳng gần để box không biến mất khi sát mod
        local pts = {}
        for i, c in ipairs(BOX_CORNERS) do
            pts[i] = camCF:PointToObjectSpace(cf * Vector3.new(c.X * size.X / 2, c.Y * size.Y / 2, c.Z * size.Z / 2))
        end
        local anyFront = false
        for _, pc in ipairs(pts) do
            if pc.Z < -NEAR then
                anyFront = true
                include(pc)
            end
        end
        for _, e in ipairs(BOX_EDGES) do
            local a, b = pts[e[1]], pts[e[2]]
            local aFront, bFront = a.Z < -NEAR, b.Z < -NEAR
            if aFront ~= bFront then
                local t = (-NEAR - a.Z) / (b.Z - a.Z)
                include(a:Lerp(b, t))
                anyFront = true
            end
        end
        if not anyFront then
            return nil
        end
        if maxX < 0 or maxY < 0 or minX > vs.X or minY > vs.Y then
            return nil
        end
        return { minX = minX, minY = minY, maxX = maxX, maxY = maxY }
    end

    local function anchorPoint(rec, below)
        if rec.box then
            local y = below and (rec.box.maxY + 2) or (rec.box.minY - 14)
            return Vector2.new((rec.box.minX + rec.box.maxX) / 2, y)
        elseif rec.rootOn then
            local y = below and (rec.rootPos.Y + 4) or (rec.rootPos.Y - 14)
            return Vector2.new(rec.rootPos.X, y)
        end
        return nil
    end

    local UPDATE = {}

    UPDATE.Box = function(rec, refs)
        local box = rec.box
        if not box then
            hidePair(refs)
            return
        end
        setPair(refs, {
            Position = Vector2.new(box.minX, box.minY),
            Size = Vector2.new(box.maxX - box.minX, box.maxY - box.minY),
            Visible = true,
        })
    end

    UPDATE.Line = function(rec, refs, cam, vs)
        local ok, cf = pcall(rec.model.GetBoundingBox, rec.model)
        if ok and cf then
            local rp = cam:WorldToViewportPoint(cf.Position)
            if rp.Z > 0 then
                setPair(refs, {
                    From = Vector2.new(vs.X / 2, 0),
                    To = Vector2.new(rp.X, rp.Y),
                    Visible = true,
                })
                return
            end
        end
        hidePair(refs)
    end

    UPDATE.Ray = function(rec, refs, cam)
        local head = rec.model:FindFirstChild("Head")
        if head and head:IsA("BasePart") then
            local p1 = cam:WorldToViewportPoint(head.Position)
            local p2 = cam:WorldToViewportPoint(head.Position + head.CFrame.LookVector * ESP_RAY_LENGTH)
            if p1.Z > 0 and p2.Z > 0 then
                setPair(refs, {
                    From = Vector2.new(p1.X, p1.Y),
                    To = Vector2.new(p2.X, p2.Y),
                    Visible = true,
                })
                return
            end
        end
        hidePair(refs)
    end

    UPDATE.Name = function(rec, text)
        local anchor = anchorPoint(rec, false)
        if anchor then
            text.Text = rec.model.Name
            text.Position = anchor
            text.Visible = true
        else
            text.Visible = false
        end
    end

    UPDATE.Distance = function(rec, text)
        local anchor = anchorPoint(rec, true)
        if anchor then
            text.Text = string.format("%d studs", math.floor(rec.dist + 0.5))
            text.Position = anchor
            text.Visible = true
        else
            text.Visible = false
        end
    end

    UPDATE.Health = function(rec, refs)
        local hum = rec.humanoid
        local box = rec.box
        if not (box and hum and hum.MaxHealth > 0) then
            hideAll(refs)
            return
        end
        local ratio = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
        local h = box.maxY - box.minY
        local x = box.minX - 7
        refs.outline.Position = Vector2.new(x - 1, box.minY - 1)
        refs.outline.Size = Vector2.new(4, h + 2)
        refs.outline.Visible = true
        refs.bg.Position = Vector2.new(x, box.minY)
        refs.bg.Size = Vector2.new(3, h)
        refs.bg.Visible = true
        refs.fill.Position = Vector2.new(x, box.minY + h * (1 - ratio))
        refs.fill.Size = Vector2.new(3, h * ratio)
        refs.fill.Color = ratio < 0.3 and ESP_LOW or ESP_PURPLE
        refs.fill.Visible = true
    end

    UPDATE.Skeleton = function(rec, bones, cam)
        for _, bone in ipairs(bones) do
            local a = rec.model:FindFirstChild(bone.a)
            local b = rec.model:FindFirstChild(bone.b)
            local shown = false
            if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                local pa = cam:WorldToViewportPoint(a.Position)
                local pb = cam:WorldToViewportPoint(b.Position)
                if pa.Z > 0 and pb.Z > 0 then
                    setPair(bone.p, {
                        From = Vector2.new(pa.X, pa.Y),
                        To = Vector2.new(pb.X, pb.Y),
                        Visible = true,
                    })
                    shown = true
                end
            end
            if not shown then
                hidePair(bone.p)
            end
        end
    end

    UPDATE.Hologram = function() end

    local function updateRecord(rec, cam, vs, myRoot)
        local root = rec.root
        local rp = cam:WorldToViewportPoint(root.Position)
        rec.rootPos = rp
        rec.rootOn = rp.Z > 0 and rp.X >= 0 and rp.X <= vs.X and rp.Y >= 0 and rp.Y <= vs.Y
        rec.dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
        rec.box = nil
        if espToggles.Box or espToggles.Name or espToggles.Distance or espToggles.Health then
            rec.box = computeBox(rec.model, cam, vs)
        end
        for _, key in ipairs(ESP_FEATURE_ORDER) do
            local needsDrawing = key ~= "Hologram"
            if espToggles[key] and (HAS_DRAWING or not needsDrawing) then
                if not rec.refs[key] then
                    local refs, objs = BUILD[key](rec)
                    rec.refs[key] = refs
                    rec.objs[key] = objs
                end
                UPDATE[key](rec, rec.refs[key], cam, vs)
            elseif rec.refs[key] then
                destroyFeature(rec, key)
            end
        end
    end

    local function espStopAll()
        if espConnection then
            espConnection:Disconnect()
            espConnection = nil
        end
        for model, rec in pairs(espRecords) do
            destroyRecord(rec)
            espRecords[model] = nil
        end
        if espQuantity then
            pcall(function()
                espQuantity:Remove()
            end)
            espQuantity = nil
        end
        if espRoot then
            pcall(function()
                espRoot:Destroy()
            end)
            espRoot = nil
        end
    end

    local function espStep()
        local cam = Workspace.CurrentCamera
        local myRoot = hrpOfMe()
        local debris = Workspace:FindFirstChild("_Debris")
        local npcFolder = debris and debris:FindFirstChild("NPCs")
        local active = {}
        local quantity = 0
        local vs = cam and cam.ViewportSize

        if cam and npcFolder then
            for _, model in ipairs(npcFolder:GetDescendants()) do
                if model:IsA("Model") then
                    local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
                    local hum = model:FindFirstChildOfClass("Humanoid")
                    if root and root:IsA("BasePart") and (not hum or hum.Health > 0) then
                        local rec = espRecords[model]
                        if not rec then
                            rec = { model = model, objs = {}, refs = {} }
                            espRecords[model] = rec
                        end
                        rec.root = root
                        rec.humanoid = hum
                        active[model] = true
                        local ok, err = pcall(updateRecord, rec, cam, vs, myRoot)
                        if not ok and not espErrWarned then
                            espErrWarned = true
                            warn("[HAVRIX] ESP lỗi: " .. tostring(err))
                        end
                        if rec.rootOn then
                            quantity += 1
                        end
                    end
                end
            end
        end

        for model, rec in pairs(espRecords) do
            if not active[model] then
                destroyRecord(rec)
                espRecords[model] = nil
            end
        end

        if espToggles.Quantity and HAS_DRAWING and cam then
            if not espQuantity then
                espQuantity = neonText()
            end
            espQuantity.Text = "Mục tiêu trên màn hình: " .. quantity
            espQuantity.Position = Vector2.new(vs.X / 2, 30)
            espQuantity.Visible = true
        elseif espQuantity then
            pcall(function()
                espQuantity:Remove()
            end)
            espQuantity = nil
        end
    end

    local function espUpdate()
        local any = false
        for _, on in pairs(espToggles) do
            if on then
                any = true
                break
            end
        end
        if not any then
            espStopAll()
            return
        end
        if not espConnection then
            espConnection = RunService.RenderStepped:Connect(function()
                if not ScreenGui.Parent then
                    espStopAll()
                    return
                end
                local ok, err = pcall(espStep)
                if not ok and not espErrWarned then
                    espErrWarned = true
                    warn("[HAVRIX] ESP lỗi: " .. tostring(err))
                end
            end)
        end
    end

    local function espSet(key)
        return function(state)
            espToggles[key] = state == true
            espUpdate()
        end
    end

    AddToggle(EspPage, "Esp Line", 1, espSet("Line"), true)
    AddToggle(EspPage, "Esp Box", 2, espSet("Box"))
    AddToggle(EspPage, "Esp Name", 3, espSet("Name"))
    AddToggle(EspPage, "Esp Distance", 4, espSet("Distance"))
    AddToggle(EspPage, "Esp Xương", 5, espSet("Skeleton"), true)
    AddToggle(EspPage, "Esp Health", 6, espSet("Health"))
    AddToggle(EspPage, "Esp Quantity", 7, espSet("Quantity"), true)
    AddToggle(EspPage, "Esp Ray", 8, espSet("Ray"))
    AddToggle(EspPage, "Esp Hologram", 9, espSet("Hologram"), true)

    ScreenGui.Destroying:Connect(espStopAll)
end

-- Tab Other: Fly Air, Speed, Night Vision, Fix Lag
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

    -- Night Vision / Fix Lag
    local nightConn = nil
    local nightSaved = nil
    local lagSaved = nil
    local oldShadows = nil

    local function holdShadows()
        if oldShadows == nil then oldShadows = Lighting.GlobalShadows end
    end

    local function releaseShadows()
        if not nightSaved and not lagSaved and oldShadows ~= nil then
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

    local function setFixLag(on)
        if on then
            if lagSaved then return end
            holdShadows()
            lagSaved = {}
            Lighting.GlobalShadows = false
            for _, object in ipairs(Lighting:GetChildren()) do
                if object:IsA("PostEffect") then
                    save(lagSaved, object, "Enabled", false)
                end
            end
            for _, object in ipairs(Workspace:GetDescendants()) do
                if object:IsA("BasePart") and not object:IsA("Terrain") then
                    save(lagSaved, object, "Material", Enum.Material.SmoothPlastic)
                    save(lagSaved, object, "Reflectance", 0)
                    save(lagSaved, object, "CastShadow", false)
                elseif object:IsA("ParticleEmitter") or object:IsA("Trail") or object:IsA("Smoke")
                    or object:IsA("Fire") or object:IsA("Sparkles") then
                    save(lagSaved, object, "Enabled", false)
                end
            end
        elseif lagSaved then
            restore(lagSaved)
            lagSaved = nil
            releaseShadows()
        end
    end

    AddToggle(OtherPage, "Night Vision", 5, setNightVision, true)
    AddToggle(OtherPage, "Fix Lag", 6, setFixLag, true)

    ScreenGui.Destroying:Connect(function()
        setFlyNoClip(false)
        setSpeed(false)
        setNightVision(false)
        setFixLag(false)
        flyRespawn:Disconnect()
        keyBegan:Disconnect()
        keyEnded:Disconnect()
    end)
end

-- Tab Main: Tree Aura
do
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local TreeAuraCfg = { Radius = 100, Interval = 0, MaxTargets = 5 }
    local treeAuraOn = false
    local treeAuraRunning = false
    local treeAuraCounter = 1

    local function treeGetModels()
        local list = {}
        local debris = Workspace:FindFirstChild("_Debris")
        local islands = debris and debris:FindFirstChild("Islands")
        if not islands then return list end
        for _, obj in ipairs(islands:GetDescendants()) do
            if obj:IsA("Model") and obj.Parent and obj.Parent.Name == "Trees" then
                table.insert(list, obj)
            end
        end
        return list
    end

    local function treeGetRootPart(model)
        return model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart", true)
    end

    local function treeAuraStep()
        local hrp = hrpOfMe()
        local remote = ReplicatedStorage:FindFirstChild("AxeHit")
        if not (hrp and remote and remote:IsA("RemoteEvent")) then return end
        local candidates = {}
        for _, model in ipairs(treeGetModels()) do
            local root = treeGetRootPart(model)
            if root then
                local d = (root.Position - hrp.Position).Magnitude
                if d <= TreeAuraCfg.Radius then
                    table.insert(candidates, { m = model, d = d })
                end
            end
        end
        table.sort(candidates, function(a, b) return a.d < b.d end)
        for index, c in ipairs(candidates) do
            if not treeAuraOn or index > TreeAuraCfg.MaxTargets then break end
            local counter = treeAuraCounter
            treeAuraCounter += 1
            pcall(function()
                remote:FireServer(c.m, "tree", counter)
            end)
        end
    end

    local function setTreeAura(state)
        treeAuraOn = state == true
        if treeAuraOn and not treeAuraRunning then
            treeAuraRunning = true
            task.spawn(function()
                while treeAuraOn and ScreenGui.Parent do
                    pcall(treeAuraStep)
                    task.wait(TreeAuraCfg.Interval)
                end
                treeAuraRunning = false
            end)
        end
    end

    AddToggle(MainPage, "Tree Aura", 1, setTreeAura)
end

-- Tab Kill: FRT Trước Mặt
do
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local FRT_DISTANCE = 4
    local FRT_SPEED = 80
    local frtLastT = nil
    local frtOn = false
    local frtRunning = false

    local frtTarget = nil
    local frtMode = "Kéo"

    local function frtIsAlive(mob)
        if not (mob and mob.Parent) then return false end
        local hum = mob:FindFirstChildOfClass("Humanoid")
        return hum ~= nil and hum.Health > 0
    end

    local function frtNearestMob()
        local hrp = hrpOfMe()
        local debris = Workspace:FindFirstChild("_Debris")
        local npcs = debris and debris:FindFirstChild("NPCs")
        if not (hrp and npcs) then return nil end
        local best, bestDist = nil, math.huge
        for _, mob in ipairs(npcs:GetChildren()) do
            if mob:IsA("Model") and frtIsAlive(mob) then
                local root = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart or mob:FindFirstChildWhichIsA("BasePart")
                if root then
                    local d = (root.Position - hrp.Position).Magnitude
                    if d < bestDist then
                        best, bestDist = mob, d
                    end
                end
            end
        end
        return best
    end

    local function frtStep()
        if not (frtTarget and frtIsAlive(frtTarget)) then
            frtTarget = frtNearestMob()
            if not frtTarget then return end
        end
        local hrp = hrpOfMe()
        if not hrp then return end
        local look = hrp.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude < 0.01 then return end
        flat = flat.Unit
        local frontPos = hrp.Position + flat * FRT_DISTANCE
        local goal = CFrame.lookAt(frontPos, frontPos + flat)

        local now = os.clock()
        local dt = frtLastT and math.min(now - frtLastT, 0.1) or 0.03
        frtLastT = now

        pcall(function()
            local cf = frtTarget:GetPivot()
            local delta = goal.Position - cf.Position
            local dist = delta.Magnitude
            if dist <= 1.5 then return end
            local step = FRT_SPEED * dt
            local newPos = (frtMode == "Tele" or dist <= step) and goal.Position or (cf.Position + delta.Unit * step)
            frtTarget:PivotTo(CFrame.lookAt(newPos, newPos + flat))
        end)
    end

    local function setFrt(state)
        frtOn = state == true
        frtTarget = nil
        frtLastT = nil
        if frtOn and not frtRunning then
            frtRunning = true
            task.spawn(function()
                while frtOn and ScreenGui.Parent do
                    pcall(frtStep)
                    task.wait(0.03)
                end
                frtRunning = false
            end)
        end
    end

    AddToggle(KillPage, "FRT Trước Mặt", 3, setFrt)

    local modeButton = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = Card,
        Text = "Kiểu FRT: " .. frtMode,
        TextColor3 = White,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = 4
    }, KillPage)
    Corner(modeButton, 7)
    Stroke(modeButton, BorderColor, 1.2, 0.22)

    local overlay = Create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BackgroundTransparency = 0.45,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 10
    }, Main)
    Corner(overlay, 12)

    local window = Create("Frame", {
        Size = UDim2.new(0, 190, 0, 118),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = Panel,
        BorderSizePixel = 0,
        Active = true
    }, overlay)
    Corner(window, 9)
    Stroke(window, BrightPurple, 1.5, 0.1)

    Create("TextLabel", {
        Size = UDim2.new(1, -40, 0, 28),
        Position = UDim2.new(0, 10, 0, 2),
        BackgroundTransparency = 1,
        Text = "Chọn kiểu FRT",
        TextColor3 = BrightPurple,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, window)

    local closeWindow = Create("TextButton", {
        Size = UDim2.new(0, 22, 0, 22),
        Position = UDim2.new(1, -28, 0, 5),
        BackgroundColor3 = Card,
        Text = "×",
        TextColor3 = White,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, window)
    Corner(closeWindow, 6)

    local options = {}

    local function selectMode(mode)
        frtMode = mode
        frtLastT = nil
        modeButton.Text = "Kiểu FRT: " .. mode
        for name, button in pairs(options) do
            button.BackgroundColor3 = name == mode and Purple or Card
        end
        overlay.Visible = false
    end

    for order, mode in ipairs({ "Tele", "Kéo" }) do
        local option = Create("TextButton", {
            Size = UDim2.new(1, -20, 0, 34),
            Position = UDim2.new(0, 10, 0, 34 + (order - 1) * 40),
            BackgroundColor3 = Card,
            Text = mode,
            TextColor3 = White,
            TextSize = 11,
            Font = Enum.Font.GothamBold,
            AutoButtonColor = false
        }, window)
        Corner(option, 7)
        options[mode] = option
        option.MouseButton1Click:Connect(function()
            selectMode(mode)
        end)
    end

    selectMode(frtMode)

    modeButton.MouseButton1Click:Connect(function()
        overlay.Visible = true
    end)
    closeWindow.MouseButton1Click:Connect(function()
        overlay.Visible = false
    end)
end

-- Tab Kill: Humanoid 360%
do
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")

    local HUMANOID360_SPEED = 3600
    local humanoid360Conn = nil

    local function humanoid360Stop()
        if humanoid360Conn then
            humanoid360Conn:Disconnect()
            humanoid360Conn = nil
        end
    end

    local function humanoid360Step(dt)
        local debris = Workspace:FindFirstChild("_Debris")
        local npcs = debris and debris:FindFirstChild("NPCs")
        if not npcs then return end
        local step = math.rad(HUMANOID360_SPEED) * dt
        for _, obj in ipairs(npcs:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart", true) then
                pcall(function()
                    obj:PivotTo(obj:GetPivot() * CFrame.Angles(0, step, 0))
                end)
            end
        end
    end

    local function setHumanoid360(state)
        humanoid360Stop()
        if state == true then
            humanoid360Conn = RunService.Heartbeat:Connect(function(dt)
                if not ScreenGui.Parent then
                    humanoid360Stop()
                    return
                end
                pcall(humanoid360Step, math.min(dt, 0.1))
            end)
        end
    end

    AddToggle(KillPage, "Humanoid 360%", 5, setHumanoid360)
    AddSlider(KillPage, "Tốc độ xoay", 360, 7200, HUMANOID360_SPEED, 6, function(value)
        HUMANOID360_SPEED = value
    end)
end

-- Tab Kill: Head 180
do
    local Workspace = game:GetService("Workspace")
    local RunService = game:GetService("RunService")

    local HEAD180_SPEED = 2880
    local HEAD180_DEPTH = 1
    local HEAD180_RAY_INTERVAL = 0.25
    local HEAD180_RAY_LENGTH = 500
    local head180Conn = nil
    local head180Data = setmetatable({}, { __mode = "k" })

    local function head180Stop()
        if head180Conn then
            head180Conn:Disconnect()
            head180Conn = nil
        end
        for model, data in pairs(head180Data) do
            if model.Parent then
                pcall(function()
                    model:PivotTo(data.original)
                end)
            end
        end
        table.clear(head180Data)
    end

    local function head180Apply(obj, step, now, params)
        local data = head180Data[obj]
        local cf = obj:GetPivot()
        if not data then
            data = { original = cf, angle = 0, groundY = nil, nextRay = 0 }
            head180Data[obj] = data
        end
        if now >= data.nextRay then
            data.nextRay = now + HEAD180_RAY_INTERVAL
            local hit = Workspace:Raycast(cf.Position + Vector3.new(0, 3, 0), Vector3.new(0, -HEAD180_RAY_LENGTH, 0), params)
            if hit then
                data.groundY = hit.Position.Y
            end
        end
        if data.groundY == nil then
            data.groundY = cf.Position.Y
        end
        data.angle = (data.angle + step) % (math.pi * 2)
        local target = CFrame.new(cf.Position.X, data.groundY + HEAD180_DEPTH, cf.Position.Z)
            * CFrame.Angles(math.pi, 0, 0)
            * CFrame.Angles(0, data.angle, 0)
        obj:PivotTo(target)
    end

    local function head180Step(dt, now)
        local debris = Workspace:FindFirstChild("_Debris")
        local npcs = debris and debris:FindFirstChild("NPCs")
        if not npcs then return end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local exclude = { npcs }
        if Player.Character then
            table.insert(exclude, Player.Character)
        end
        params.FilterDescendantsInstances = exclude
        local step = math.rad(HEAD180_SPEED) * dt
        for _, obj in ipairs(npcs:GetDescendants()) do
            if obj:IsA("Model") and obj:FindFirstChildWhichIsA("BasePart", true) then
                pcall(head180Apply, obj, step, now, params)
            end
        end
    end

    local function setHead180(state)
        head180Stop()
        if state == true then
            head180Conn = RunService.Heartbeat:Connect(function(dt)
                if not ScreenGui.Parent then
                    head180Stop()
                    return
                end
                pcall(head180Step, math.min(dt, 0.1), os.clock())
            end)
        end
    end

    AddToggle(KillPage, "Head 180", 7, setHead180)
    AddSlider(KillPage, "Tốc độ xoáy", 360, 7200, HEAD180_SPEED, 8, function(value)
        HEAD180_SPEED = value
    end)
end

-- Tab Farm: Tele Farm Lửa, Tele Farm Nén
do
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getCFrameOf(inst)
        if not inst then return nil end
        if inst:IsA("Model") then
            local ok, cf = pcall(function() return inst:GetPivot() end)
            if ok then return cf end
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end

    local TeleFarmCfg = {
        Range = math.huge,
        Delay = 0.14,
        OffsetY = 3,
    }
    local TELE_FARM_ITEMS = {
        ["Bamboo"] = true,
        ["Chair"] = true,
        ["table"] = true,
        ["Wooden Pallete"] = true,
        ["Wooden Plank"] = true,
        ["Wooden"] = true,
        ["Log"] = true,
        ["Bench"] = true,
    }
    local teleFarmOn = false
    local teleFarmRunning = false

    local function teleFarmTo(cf)
        local hrp = hrpOfMe()
        if hrp and cf then
            pcall(function()
                hrp.CFrame = cf + Vector3.new(0, TeleFarmCfg.OffsetY, 0)
            end)
        end
    end

    local function teleFarmGetRemote(name)
        local events = ReplicatedStorage:FindFirstChild("Events")
        local gameplay = events and events:FindFirstChild("Gameplay")
        return gameplay and gameplay:FindFirstChild(name)
    end

    local function teleFarmStep()
        local hrp = hrpOfMe()
        if not hrp then return end
        local carryables = Workspace:FindFirstChild("_Carryables")
        local raft = Workspace:FindFirstChild("_Raft")
        if not (carryables and raft) then return end
        local pickRemote = teleFarmGetRemote("PickUpCarryable")
        local dropRemote = teleFarmGetRemote("DropCarryable")
        if not (pickRemote and dropRemote) then return end

        local origin = hrp.Position
        for _, item in ipairs(carryables:GetChildren()) do
            if not (teleFarmOn and ScreenGui.Parent) then break end
            if TELE_FARM_ITEMS[item.Name] then
                local itemCF = getCFrameOf(item)
                if itemCF and (itemCF.Position - (hrpOfMe() or hrp).Position).Magnitude <= TeleFarmCfg.Range then
                    teleFarmTo(itemCF)
                    task.wait(TeleFarmCfg.Delay)
                    local args = { item }
                    pcall(function()
                        pickRemote:FireServer(table.unpack(args))
                    end)
                    task.wait(TeleFarmCfg.Delay)

                    teleFarmTo(getCFrameOf(raft))
                    task.wait(TeleFarmCfg.Delay)
                    pcall(function()
                        dropRemote:FireServer()
                    end)
                    task.wait(TeleFarmCfg.Delay)
                end
            end
        end
    end

    local function setTeleFarm(state)
        teleFarmOn = (state == true)
        if teleFarmOn and not teleFarmRunning then
            teleFarmRunning = true
            task.spawn(function()
                while teleFarmOn and ScreenGui.Parent do
                    pcall(teleFarmStep)
                    task.wait(0.1)
                end
                teleFarmRunning = false
            end)
        end
    end

    local TeleFarmNenCfg = {
        Range = math.huge,
        Delay = 0.14,
    }
    local TELE_FARM_NEN_ITEMS = {
        "Bamboo",
        "Chair",
        "Table",
        "Wooden Pallete",
        "Wooden Plank",
        "Wooden",
        "Log",
        "Metal",
        "Sheet",
        "Barrel",
        "Military",
        "Shell",
        "Rusty",
        "Anchor",
        "Pipe",
        "Bench",
        "Steel",
        "Bar",
    }

    local function teleFarmNenMatch(name)
        if string.find(name, "Spear", 1, true) then return false end
        for _, keyword in ipairs(TELE_FARM_NEN_ITEMS) do
            if string.find(name, keyword, 1, true) then
                return true
            end
        end
        return false
    end
    local teleFarmNenOn = false
    local teleFarmNenRunning = false
    local teleFarmNenDone = setmetatable({}, { __mode = "k" })

    local nenPartTargetCache = nil
    local function teleFarmNenGetTargetCF()
        if not (nenPartTargetCache and nenPartTargetCache.Parent) then
            nenPartTargetCache = Workspace:FindFirstChild("PartTarget", true)
        end
        return getCFrameOf(nenPartTargetCache)
    end

    local function teleFarmNenWaitArrive()
        for _ = 1, 30 do
            local cf = teleFarmNenGetTargetCF()
            local hrp = hrpOfMe()
            if not (cf and hrp) then return end
            if (hrp.Position - cf.Position).Magnitude < 8 then return end
            teleFarmTo(cf)
            task.wait(0.05)
        end
    end

    local function teleFarmNenAtTarget(item)
        local targetCF = teleFarmNenGetTargetCF()
        if not targetCF then
            return teleFarmNenDone[item] == true
        end
        local itemCF = getCFrameOf(item)
        if not itemCF then return false end
        return (itemCF.Position - targetCF.Position).Magnitude < 20
    end

    local function teleFarmNenStep()
        local hrp = hrpOfMe()
        if not hrp then return end
        local carryables = Workspace:FindFirstChild("_Carryables")
        if not carryables then return end
        local pickRemote = teleFarmGetRemote("PickUpCarryable")
        local dropRemote = teleFarmGetRemote("DropCarryable")
        if not (pickRemote and dropRemote) then return end

        local origin = hrp.Position
        for _, item in ipairs(carryables:GetChildren()) do
            if not (teleFarmNenOn and ScreenGui.Parent) then break end
            if teleFarmNenMatch(item.Name) and not teleFarmNenAtTarget(item) then
                local itemCF = getCFrameOf(item)
                if itemCF and (itemCF.Position - (hrpOfMe() or hrp).Position).Magnitude <= TeleFarmNenCfg.Range then
                    teleFarmTo(itemCF)
                    task.wait(TeleFarmNenCfg.Delay)
                    local args = { item }
                    pcall(function()
                        pickRemote:FireServer(table.unpack(args))
                    end)
                    task.wait(TeleFarmNenCfg.Delay)

                    local targetCF = teleFarmNenGetTargetCF()
                    if not targetCF then
                        teleFarmNenDone[item] = true
                    end
                    if targetCF then
                        teleFarmTo(targetCF)
                        teleFarmNenWaitArrive()
                    end
                    task.wait(TeleFarmNenCfg.Delay)
                    pcall(function()
                        dropRemote:FireServer()
                    end)
                    task.wait(TeleFarmNenCfg.Delay)
                end
            end
        end
    end

    local function setTeleFarmNen(state)
        teleFarmNenOn = (state == true)
        if teleFarmNenOn then
            for k in pairs(teleFarmNenDone) do
                teleFarmNenDone[k] = nil
            end
        end
        if teleFarmNenOn and not teleFarmNenRunning then
            teleFarmNenRunning = true
            task.spawn(function()
                while teleFarmNenOn and ScreenGui.Parent do
                    pcall(teleFarmNenStep)
                    task.wait(0.1)
                end
                teleFarmNenRunning = false
            end)
        end
    end

    AddToggle(FarmPage, "Tele Farm Lửa", -2, setTeleFarm)
    RegisterFloatButton("Farm Lửa", UDim2.new(0.823, 0, 0.122, 0), function() return teleFarmOn end, function() setTeleFarm(not teleFarmOn) end)
    AddToggle(FarmPage, "Tele Farm Nén", -1, setTeleFarmNen)
    RegisterFloatButton("Farm Nén", UDim2.new(0.829, 0, 0.252, 0), function() return teleFarmNenOn end, function() setTeleFarmNen(not teleFarmNenOn) end)
end

-- Tab Farm: Tele Mở Rương, Auto Mở Rương
do
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getCFrameOf(inst)
        if not inst then return nil end
        if inst:IsA("Model") then
            local ok, cf = pcall(function() return inst:GetPivot() end)
            if ok then return cf end
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end

    local function teleFarmTo(cf)
        local hrp = hrpOfMe()
        if hrp and cf then
            pcall(function()
                hrp.CFrame = cf + Vector3.new(0, 3, 0)
            end)
        end
    end

    local autoChestOn = false
    local autoChestBusy = false
    local autoChestRun = 0
    local visitedChests = {}

    local function isChest(obj)
        return (obj:IsA("Model") or obj:IsA("BasePart")) and string.find(string.lower(obj.Name), "chest", 1, true) ~= nil
    end

    local function findNextChest()
        local hrp = hrpOfMe()
        if not hrp then return nil end
        local best, bestDist = nil, math.huge
        local crates = Workspace:FindFirstChild("_Crates")
        if not crates then return nil end
        for _, obj in ipairs(crates:GetChildren()) do
            if not visitedChests[obj] and isChest(obj) then
                local cf = getCFrameOf(obj)
                if cf then
                    local d = (cf.Position - hrp.Position).Magnitude
                    if d < bestDist then
                        best, bestDist = obj, d
                    end
                end
            end
        end
        return best, bestDist
    end

    local function openChest(chest, stillWanted)
        if autoChestBusy or not chest or not chest.Parent then return end
        autoChestBusy = true
        local ok, err = pcall(function()
            local prompt = chest:FindFirstChild("OpenCrate", true)
            if not (prompt and prompt:IsA("ProximityPrompt")) then
                visitedChests[chest] = true
                return
            end
            visitedChests[chest] = true
            teleFarmTo(getCFrameOf(prompt.Parent) or getCFrameOf(chest))
            task.wait(0.5)
            if not stillWanted() then return end
            prompt.HoldDuration = 0
            fireproximityprompt(prompt)
            task.wait(1)
        end)
        if not ok then warn("[HAVRIX] Mở rương lỗi: " .. tostring(err)) end
        autoChestBusy = false
    end

    local chestButton = Create("TextButton", {
        Name = "HAVRIX_Chest",
        Size = UDim2.new(0, 120, 0, 40),
        Position = UDim2.new(0.645, 0, 0.122, 0),
        BackgroundColor3 = Dark,
        Text = "Hiện Rương",
        TextColor3 = BrightPurple,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextTruncate = Enum.TextTruncate.AtEnd,
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 20
    }, ScreenGui)
    Corner(chestButton, 9)
    Stroke(chestButton, BrightPurple, 1.5, 0.05)

    local teleChestOn = false
    local teleChestRun = 0
    local currentChest = nil

    local function refreshChestButton()
        if autoChestBusy then return end
        local chest, dist = nil, nil
        if teleChestOn then chest, dist = findNextChest() end
        currentChest = chest
        chestButton.Visible = teleChestOn
        if chest then
            chestButton.Text = "Hiện Rương\n" .. chest.Name .. " (" .. math.floor(dist) .. ")"
        else
            chestButton.Text = "Hết Chest\nTele về"
        end
    end

    MakeDraggable(chestButton, chestButton, function()
        local chest = currentChest
        if not teleChestOn or autoChestBusy then return end
        if not chest then
            teleFarmTo(getCFrameOf(Workspace:FindFirstChild("_Raft")))
            return
        end
        if not chest.Parent then return end
        task.spawn(function()
            openChest(chest, function() return teleChestOn and ScreenGui.Parent ~= nil end)
            refreshChestButton()
        end)
    end)

    local function setTeleChest(state)
        teleChestOn = state == true
        teleChestRun += 1
        local run = teleChestRun
        if teleChestOn then
            task.spawn(function()
                while teleChestOn and run == teleChestRun and ScreenGui.Parent do
                    pcall(refreshChestButton)
                    task.wait(1)
                end
            end)
        else
            currentChest = nil
            chestButton.Visible = false
        end
    end

    AddToggle(FarmPage, "Tele Mở Rương", 1, setTeleChest)
    RegisterFloatButton("Tele Mở Rương", UDim2.new(0.702, 0, 0.003, 0), function() return teleChestOn end, function() setTeleChest(not teleChestOn) end)

    local function openChestRemote(chest)
        local prompt = chest:FindFirstChild("OpenCrate", true)
        if not (prompt and prompt:IsA("ProximityPrompt")) then return false end
        local ok, err = pcall(function()
            local oldDistance = prompt.MaxActivationDistance
            local oldSight = prompt.RequiresLineOfSight
            prompt.MaxActivationDistance = math.huge
            prompt.RequiresLineOfSight = false
            prompt.HoldDuration = 0
            fireproximityprompt(prompt)
            task.wait(0.2)
            prompt.MaxActivationDistance = oldDistance
            prompt.RequiresLineOfSight = oldSight
        end)
        if not ok then warn("[HAVRIX] Mở rương lỗi: " .. tostring(err)) end
        return true
    end

    local function setAutoChest(state)
        state = state == true
        if state == autoChestOn then return end
        autoChestOn = state
        autoChestRun += 1
        local run = autoChestRun
        if state then
            task.spawn(function()
                local opened = setmetatable({}, { __mode = "k" })
                local function running()
                    return autoChestOn and run == autoChestRun and ScreenGui.Parent ~= nil
                end
                while running() do
                    local crates = Workspace:FindFirstChild("_Crates")
                    if crates then
                        for _, chest in ipairs(crates:GetChildren()) do
                            if not running() then break end
                            if not opened[chest] and isChest(chest) and openChestRemote(chest) then
                                opened[chest] = true
                            end
                        end
                    end
                    task.wait(1)
                end
            end)
        end
    end

    AddToggle(FarmPage, "Auto Mở Rương", 2, setAutoChest)
end

-- Tab Farm: Farm Seashell
do
    local Workspace = game:GetService("Workspace")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getCFrameOf(inst)
        if not inst then return nil end
        if inst:IsA("Model") then
            local ok, cf = pcall(function() return inst:GetPivot() end)
            if ok then return cf end
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end

    local function teleFarmTo(cf)
        local hrp = hrpOfMe()
        if hrp and cf then
            pcall(function()
                hrp.CFrame = cf + Vector3.new(0, 3, 0)
            end)
        end
    end

    local seaShellRunning = false
    local SEASHELL_RANGE = 300

    local function seaShellRun()
        if seaShellRunning then return end
        local startHrp = hrpOfMe()
        if not startHrp then
            warn("[HAVRIX] Chưa có nhân vật")
            return
        end
        seaShellRunning = true
        local origin = startHrp.CFrame
        task.spawn(function()
            local visited = {}
            while ScreenGui.Parent do
                local hrp = hrpOfMe()
                if not hrp then break end
                local bestCF, bestD, bestObj = nil, SEASHELL_RANGE, nil
                for _, obj in ipairs(Workspace:GetDescendants()) do
                    if not visited[obj] and (obj:IsA("Model") or obj:IsA("BasePart"))
                        and string.find(string.lower(obj.Name), "seashell", 1, true) then
                        local cf = getCFrameOf(obj)
                        if cf then
                            local d = (cf.Position - hrp.Position).Magnitude
                            if d <= bestD then
                                bestD = d
                                bestCF = cf
                                bestObj = obj
                            end
                        end
                    end
                end
                if not bestObj then break end
                visited[bestObj] = true
                teleFarmTo(bestCF)
                task.wait(0.15)
            end
            local hrpEnd = hrpOfMe()
            if hrpEnd then
                pcall(function()
                    hrpEnd.CFrame = origin
                end)
            end
            seaShellRunning = false
        end)
    end

    local seaShellButton = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = Card,
        Text = "Farm Seashell",
        TextColor3 = White,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = 3
    }, FarmPage)
    Corner(seaShellButton, 7)
    Stroke(seaShellButton, BorderColor, 1.2, 0.22)

    seaShellButton.MouseButton1Click:Connect(seaShellRun)
    RegisterFloatButton("Seashell Click", UDim2.new(0.004, 0, 0.282, 0), function() return false end, seaShellRun, true)
end

-- Tab Farm: Auto Ăn, Auto Kho Quả - Thịt
do
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Player

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getCFrameOf(inst)
        if not inst then return nil end
        if inst:IsA("Model") then
            local ok, cf = pcall(function() return inst:GetPivot() end)
            if ok then return cf end
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end

    local function teleFarmGetRemote(name)
        local events = ReplicatedStorage:FindFirstChild("Events")
        local gameplay = events and events:FindFirstChild("Gameplay")
        return gameplay and gameplay:FindFirstChild(name)
    end

    local FRUIT_SET = { Mushroom = true, Blueberry = true, Watermelon = true }
    local AutoFruitCfg = { Range = 80 }
    local autoFruitFired = false

    local function autoFruitFindItem(carryables)
        local hrp = hrpOfMe()
        if not hrp then return nil end
        for _, obj in ipairs(carryables:GetDescendants()) do
            if FRUIT_SET[obj.Name] and (obj:IsA("Model") or obj:IsA("BasePart")) then
                local cf = getCFrameOf(obj)
                if cf and (cf.Position - hrp.Position).Magnitude <= AutoFruitCfg.Range then
                    return obj
                end
            end
        end
        return nil
    end

    local autoFruitOn = false
    local autoFruitSession = 0

    local function setAutoFruit(state)
        autoFruitOn = state == true
        autoFruitSession += 1
        if not autoFruitOn then return end
        local session = autoFruitSession
        task.spawn(function()
            while autoFruitOn and session == autoFruitSession and ScreenGui.Parent do
            pcall(function()
                autoFruitFired = false
                local carryables = Workspace:FindFirstChild("_Carryables")
                local events = ReplicatedStorage:FindFirstChild("Events")
                local gameplay = events and events:FindFirstChild("Gameplay")
                local interact = gameplay and gameplay:FindFirstChild("InteractCarryable")
                local fruit = carryables and autoFruitFindItem(carryables)
                if interact and fruit then
                    local args = {
                        [1] = fruit,
                    }
                    interact:FireServer(table.unpack(args))
                    autoFruitFired = true
                end
            end)
            task.wait(autoFruitFired and 0.15 or 0.3)
            end
        end)
    end

    local KhoQuaCfg = { Range = 50, Delay = 0.2 }
    local KHO_QUA_ITEMS = {
        ["Mushroom"] = true,
        ["Blueberry"] = true,
        ["Watermelon"] = true,
        ["Meat"] = true,
        ["Chicken Fillet"] = true,
        ["Chicken"] = true,
        ["Fillet"] = true,
        ["Steak"] = true,
        ["Coconut"] = true,
    }
    local khoQuaOn = false
    local khoQuaRunning = false

    local function khoQuaStep()
        local hrp = hrpOfMe()
        if not hrp then return end
        local carryables = Workspace:FindFirstChild("_Carryables")
        local pickRemote = teleFarmGetRemote("PickUpCarryable")
        if not (carryables and pickRemote) then return end

        local origin = hrp.Position
        for _, item in ipairs(carryables:GetChildren()) do
            if not (khoQuaOn and ScreenGui.Parent) then break end
            if KHO_QUA_ITEMS[item.Name] then
                local cf = getCFrameOf(item)
                if cf and (cf.Position - origin).Magnitude <= KhoQuaCfg.Range then
                    pcall(function()
                        pickRemote:FireServer(item, cf.Position)
                    end)
                    task.wait(KhoQuaCfg.Delay)
                end
            end
        end
    end

    local function setKhoQua(state)
        khoQuaOn = state and true or false
        if khoQuaOn and not khoQuaRunning then
            khoQuaRunning = true
            task.spawn(function()
                while khoQuaOn and ScreenGui.Parent do
                    pcall(khoQuaStep)
                    task.wait(0.1)
                end
                khoQuaRunning = false
            end)
        end
    end

    AddToggle(FarmPage, "Auto Ăn", 4, setAutoFruit, true)
    AddToggle(FarmPage, "Auto Kho Quả - Thịt", 5, setKhoQua)
end

-- Tab Farm: Auto Fish
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local FISH_CAST_DISTANCE = 15
    local FISH_CAST_DELAY = 5

    local autoFishOn = false
    local autoFishRunning = false

    local function autoFishGetCastPoint()
        local c = Player.Character
        local hrp = c and c:FindFirstChild("HumanoidRootPart")
        if not hrp then return nil end
        return hrp.Position + hrp.CFrame.LookVector * FISH_CAST_DISTANCE
    end

    local function autoFishGetCastRemote()
        local folder = ReplicatedStorage:FindFirstChild("FishingRodEvents")
        return folder and folder:FindFirstChild("CastRod")
    end

    local function setAutoFish(state)
        autoFishOn = (state == true)
        if autoFishOn and not autoFishRunning then
            autoFishRunning = true
            task.spawn(function()
                while autoFishOn and ScreenGui.Parent do
                    pcall(function()
                        local castPoint = autoFishGetCastPoint()
                        local castRemote = autoFishGetCastRemote()
                        if castPoint and castRemote then
                            castRemote:FireServer(castPoint)
                        end
                    end)
                    task.wait(FISH_CAST_DELAY)
                end
                autoFishRunning = false
            end)
        end
    end

    AddToggle(FarmPage, "Auto Fish", 6, setAutoFish)
end

-- Tab Tele Bring: Tele MedKit
do
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Player

    local BRING_NAME = "medkit"
    local BRING_TOOL_NAME = "Medkit"
    local BRING_TOOL_CLASS = "Tool"
    local BRING_DELAY = 1

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getCFrameOf(inst)
        if not inst then return nil end
        if inst:IsA("Model") then
            local ok, cf = pcall(function() return inst:GetPivot() end)
            if ok then return cf end
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end

    local function getNil(name, class)
        if not getnilinstances then return nil end
        for _, v in pairs(getnilinstances()) do
            if v.ClassName == class and v.Name == name then
                return v
            end
        end
    end

    local function findWorkspaceMedKit()
        local raft = Workspace:FindFirstChild("_Raft")
        local welded = raft and raft:FindFirstChild("WeldedCarryables")
        local direct = welded and welded:FindFirstChild("Medkit")
        if direct then
            return direct
        end
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart")) and string.lower(obj.Name) == BRING_NAME then
                return obj
            end
        end
    end

    local bringRunning = false

    local function teleBringDo(origin)
        local medkit = findWorkspaceMedKit()
        local tool = medkit or getNil(BRING_TOOL_NAME, BRING_TOOL_CLASS)
        if not tool then
            warn("[HAVRIX] Không tìm thấy MedKit")
            return
        end

        local target = tool
        local cf = getCFrameOf(target) or getCFrameOf(target:FindFirstChildWhichIsA("BasePart", true))
        if not cf then
            warn("[HAVRIX] Không xác định được vị trí MedKit")
            return
        end

        local hrp = hrpOfMe()
        if hrp then
            pcall(function()
                hrp.CFrame = cf + Vector3.new(0, 3, 0)
            end)
        end

        local args = { [1] = tool }
        pcall(function()
            ReplicatedStorage.Events.Gameplay.InteractCarryable:FireServer(unpack(args))
        end)

        task.wait(BRING_DELAY)

        local hrpEnd = hrpOfMe()
        if hrpEnd and origin then
            pcall(function()
                hrpEnd.CFrame = origin
            end)
        end
    end

    local function teleBringRun()
        if bringRunning then return end
        local hrp = hrpOfMe()
        if not hrp then
            warn("[HAVRIX] Chưa có nhân vật")
            return
        end
        bringRunning = true
        local origin = hrp.CFrame
        task.spawn(function()
            pcall(teleBringDo, origin)
            bringRunning = false
        end)
    end

    local teleBringButton = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = Card,
        Text = "Tele MedKit",
        TextColor3 = White,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = 1
    }, BringPage)
    Corner(teleBringButton, 7)
    Stroke(teleBringButton, BorderColor, 1.2, 0.22)

    teleBringButton.MouseButton1Click:Connect(teleBringRun)
end

-- Tab Tele Bring: Tele Súng Hoả Mai
do
    local Workspace = game:GetService("Workspace")
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local LocalPlayer = Player

    local GUN_NAME = "flintlock"
    local GUN_TOOL_NAME = "Flintlock"
    local GUN_TOOL_CLASS = "Tool"
    local GUN_DELAY = 1

    local function hrpOfMe()
        local c = LocalPlayer.Character
        return c and c:FindFirstChild("HumanoidRootPart")
    end

    local function getCFrameOf(inst)
        if not inst then return nil end
        if inst:IsA("Model") then
            local ok, cf = pcall(function() return inst:GetPivot() end)
            if ok then return cf end
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end

    local function getNil(name, class)
        if not getnilinstances then return nil end
        for _, v in pairs(getnilinstances()) do
            if v.ClassName == class and v.Name == name then
                return v
            end
        end
    end

    local function findCarryablesGun()
        local carryables = Workspace:FindFirstChild("_Carryables")
        if not carryables then return nil end
        local direct = carryables:FindFirstChild(GUN_TOOL_NAME)
        if direct then
            return direct
        end
        for _, obj in ipairs(carryables:GetDescendants()) do
            if (obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Tool")) and string.lower(obj.Name) == GUN_NAME then
                return obj
            end
        end
    end

    local gunRunning = false

    local function gunDo(origin)
        local gun = findCarryablesGun() or getNil(GUN_TOOL_NAME, GUN_TOOL_CLASS)
        if not gun then
            warn("[HAVRIX] Không tìm thấy Súng Hoả Mai")
            return
        end

        local cf = getCFrameOf(gun) or getCFrameOf(gun:FindFirstChildWhichIsA("BasePart", true))
        if not cf then
            warn("[HAVRIX] Không xác định được vị trí Súng Hoả Mai")
            return
        end

        local hrp = hrpOfMe()
        if hrp then
            pcall(function()
                hrp.CFrame = cf + Vector3.new(0, 3, 0)
            end)
        end

        local args = { [1] = gun }
        pcall(function()
            ReplicatedStorage.Events.Gameplay.InteractCarryable:FireServer(unpack(args))
        end)

        task.wait(GUN_DELAY)

        local hrpEnd = hrpOfMe()
        if hrpEnd and origin then
            pcall(function()
                hrpEnd.CFrame = origin
            end)
        end
    end

    local function gunRun()
        if gunRunning then return end
        local hrp = hrpOfMe()
        if not hrp then
            warn("[HAVRIX] Chưa có nhân vật")
            return
        end
        gunRunning = true
        local origin = hrp.CFrame
        task.spawn(function()
            pcall(gunDo, origin)
            gunRunning = false
        end)
    end

    local gunButton = Create("TextButton", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundColor3 = Card,
        Text = "Tele Súng Hoả Mai",
        TextColor3 = White,
        TextSize = 9.5,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        LayoutOrder = 2
    }, BringPage)
    Corner(gunButton, 7)
    Stroke(gunButton, BorderColor, 1.2, 0.22)

    gunButton.MouseButton1Click:Connect(gunRun)
end

-- Tab Main: Auto Bắn, Cầm Lên Tay All Súng
do
    local Workspace = game:GetService("Workspace")

    local GUN_NAMES = { "Snowball Launcher", "Crossbow", "Flintlock", "Ghost Blaster", "Bone Rifle", "Rifle", "Blunderbuss", "Shinobi Magic Scroll" }

    local autoGunOn = false
    local autoGunSession = 0

    local function autoGunStep()
        local character = Player.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        local backpack = Player:FindFirstChild("Backpack")
        if not (hum and hum.Health > 0 and backpack) then return end
        for _, name in ipairs(GUN_NAMES) do
            local tool = backpack:FindFirstChild(name)
            if tool then tool.Parent = character end
        end
    end

    local function setAutoGun(state)
        autoGunOn = state == true
        autoGunSession += 1
        if autoGunOn then
            local session = autoGunSession
            task.spawn(function()
                while autoGunOn and session == autoGunSession and ScreenGui.Parent do
                    pcall(autoGunStep)
                    task.wait(0.2)
                end
            end)
        end
    end

    local autoShootOn = false
    local autoShootSession = 0
    local autoShootCounter = 1

    local function autoShootValidate(model)
        if not model or not model.Parent or not model:IsA("Model") then return nil end
        if model == Player.Character or Players:GetPlayerFromCharacter(model) then return nil end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health <= 0 then return nil end
        local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
        if not root then return nil end
        return hum, root
    end

    local function autoShootTarget()
        local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        local debris = Workspace:FindFirstChild("_Debris")
        local npcs = debris and debris:FindFirstChild("NPCs")
        if not (hrp and npcs) then return nil end
        local bestRoot, bestDist = nil, math.huge
        local losParams = RaycastParams.new()
        losParams.FilterType = Enum.RaycastFilterType.Exclude
        losParams.FilterDescendantsInstances = { Player.Character, npcs }
        losParams.RespectCanCollide = true
        for _, model in ipairs(npcs:GetDescendants()) do
            if model:IsA("Model") and (model:FindFirstChildOfClass("Humanoid") or model.Parent == npcs) then
                local _, root = autoShootValidate(model)
                if root then
                    local dist = (root.Position - hrp.Position).Magnitude
                    if dist < bestDist and not Workspace:Raycast(hrp.Position, root.Position - hrp.Position, losParams) then
                        bestRoot, bestDist = root, dist
                    end
                end
            end
        end
        return bestRoot
    end

    local function autoShootTracer(fromPos, toPos)
        local delta = toPos - fromPos
        local dist = delta.Magnitude
        if dist < 0.1 then return end
        local tracer = Instance.new("Part")
        tracer.Name = "XpTracer"
        tracer.Anchored = true
        tracer.CanCollide = false
        tracer.CanQuery = false
        tracer.CanTouch = false
        tracer.CastShadow = false
        tracer.Material = Enum.Material.Neon
        tracer.Color = Color3.fromRGB(255, 220, 90)
        tracer.Size = Vector3.new(0.12, 0.12, dist)
        tracer.CFrame = CFrame.lookAt(fromPos + delta * 0.5, toPos)
        tracer.Parent = Workspace
        task.delay(0.12, function()
            if tracer.Parent then tracer:Destroy() end
        end)
    end

    local function autoShootStep()
        local character = Player.Character
        local hum = character and character:FindFirstChildOfClass("Humanoid")
        if not (hum and hum.Health > 0) then return end

        local weapons = {}
        for _, name in ipairs(GUN_NAMES) do
            local tool = character:FindFirstChild(name)
            if tool then table.insert(weapons, tool) end
        end

        local target = #weapons > 0 and autoShootTarget()
        if not target then return end
        local myHrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
        local muzzle = myHrp and (myHrp.Position + Vector3.new(0, 1.5, 0))
        for _, weapon in ipairs(weapons) do
            local remote = weapon:FindFirstChild("MouseEvent")
            if weapon.Name == "Shinobi Magic Scroll" then
                local spellRemote = weapon:FindFirstChild("Remote")
                local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
                if spellRemote and hrp then
                    local args = {
                        [1] = "CastSpell",
                        [2] = (target.Position - hrp.Position).Unit,
                    }
                    pcall(function()
                        spellRemote:FireServer(table.unpack(args))
                    end)
                    if muzzle then autoShootTracer(muzzle, target.Position) end
                end
            elseif remote then
                local args = {
                    [1] = target.Position,
                    [2] = autoShootCounter,
                }
                autoShootCounter += 1
                pcall(function()
                    remote:FireServer(table.unpack(args))
                end)
                if muzzle then autoShootTracer(muzzle, target.Position) end
            end
        end
    end

    local function setAutoShoot(state)
        autoShootOn = state == true
        autoShootSession += 1
        if autoShootOn then
            local session = autoShootSession
            task.spawn(function()
                while autoShootOn and session == autoShootSession and ScreenGui.Parent do
                    pcall(autoShootStep)
                    task.wait()
                end
            end)
        end
    end

    AddToggle(MainPage, "Auto Bắn", 6, setAutoShoot, true)
    AddToggle(MainPage, "Cầm Lên Tay All Súng", 7, setAutoGun)
    RegisterFloatButton("Cầm Lên Tay All Súng", UDim2.new(0.004, 0, 0.165, 0), function() return autoGunOn end, function() setAutoGun(not autoGunOn) end)
end

-- Tab Main: Auto Chèo
do
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local autoRowOn = false
    local autoRowSession = 0

    local function autoRowStep()
        local character = Player.Character
        local oar = character and character:FindFirstChild("Oar")
        if oar then
            ReplicatedStorage.Events.Gameplay.RowBoat:FireServer()
            oar.RemoteEvent:FireServer()
        end
    end

    local function setAutoRow(state)
        autoRowOn = state == true
        autoRowSession += 1
        if autoRowOn then
            local session = autoRowSession
            task.spawn(function()
                while autoRowOn and session == autoRowSession and ScreenGui.Parent do
                    pcall(autoRowStep)
                    task.wait(0.1)
                end
            end)
        end
    end

    AddToggle(MainPage, "Auto Chèo", 8, setAutoRow, true)
end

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

print("[HAVRIX] UI V1.1 (400x260 Info Ready) Loaded Successfully")
