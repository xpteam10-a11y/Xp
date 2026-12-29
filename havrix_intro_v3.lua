-- HAVRIX Intro (bám theo video HAVRIX_intro_v3)
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local CYAN = Color3.fromRGB(0, 230, 255)
local PURPLE = Color3.fromRGB(170, 90, 255)

local function getParent()
    local ok, ui = pcall(function()
        return gethui and gethui()
    end)
    if ok and ui then
        return ui
    end
    local ok2, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok2 and core then
        return core
    end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function tween(obj, duration, props, style, direction)
    local info = TweenInfo.new(duration, style or Enum.EasingStyle.Quad, direction or Enum.EasingDirection.Out)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function newFrame(parent, props)
    local f = Instance.new("Frame")
    f.BorderSizePixel = 0
    for k, v in pairs(props) do
        f[k] = v
    end
    f.Parent = parent
    return f
end

local function newText(parent, props)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    for k, v in pairs(props) do
        l[k] = v
    end
    l.Parent = parent
    return l
end

local function addCorner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = radius or UDim.new(1, 0)
    c.Parent = obj
    return c
end

local function addGradient(obj, c1, c2)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(c1, c2)
    g.Parent = obj
    return g
end

local function playIntro(onFinish)
    local gui = Instance.new("ScreenGui")
    gui.Name = "HavrixIntro"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 9999
    gui.Parent = getParent()

    local root = Instance.new("CanvasGroup")
    root.Size = UDim2.fromScale(1, 1)
    root.BackgroundColor3 = Color3.fromRGB(8, 6, 16)
    root.BorderSizePixel = 0
    root.GroupTransparency = 1
    root.Parent = gui

    -- Bụi sao
    local rng = Random.new()
    for _ = 1, 70 do
        local x = rng:NextNumber()
        local y = rng:NextNumber()
        local size = rng:NextInteger(2, 4)
        local star = newFrame(root, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = rng:NextNumber() > 0.5 and Color3.fromRGB(200, 160, 255) or Color3.fromRGB(120, 255, 240),
            BackgroundTransparency = rng:NextNumber(0.2, 0.6),
        })
        addCorner(star)
        tween(star, 11, {Position = UDim2.fromScale(x, y - 0.12)}, Enum.EasingStyle.Linear)
    end

    -- Dòng chào mừng
    local welcome = newText(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(900, 50),
        Text = "CHÀO MỪNG ĐẾN VỚI HAVRIX",
        Font = Enum.Font.GothamBold,
        TextSize = 32,
        TextColor3 = Color3.fromRGB(235, 225, 255),
        TextTransparency = 1,
    })

    -- Logo (chữ HAVRIX) và vòng xoay
    local holder = newFrame(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.42),
        Size = UDim2.fromOffset(240, 240),
        BackgroundTransparency = 1,
    })

    local rings, strokes = {}, {}
    for i, size in ipairs({300, 340}) do
        local ring = newFrame(holder, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
        })
        addCorner(ring, UDim.new(0.18, 0))
        local stroke = Instance.new("UIStroke")
        stroke.Color = PURPLE
        stroke.Thickness = 3
        stroke.Transparency = 1
        stroke.Parent = ring
        rings[i] = ring
        strokes[i] = stroke
    end

    local logo = newText(holder, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(340, 120),
        Text = "HAVRIX",
        Font = Enum.Font.GothamBlack,
        TextSize = 1,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        TextTransparency = 0,
        ClipsDescendants = true,
    })
    addGradient(logo, CYAN, PURPLE)

    local sheen = newFrame(logo, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(-0.4, 0.5),
        Size = UDim2.fromOffset(60, 400),
        Rotation = 20,
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.8,
    })

    -- Chữ HAVRIX, mỗi chữ một màu gradient liên tục
    local container = newFrame(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.45),
        Size = UDim2.fromOffset(480, 80),
        BackgroundTransparency = 1,
    })

    local word = "HAVRIX"
    local letters = {}
    for i = 1, #word do
        local label = newText(container, {
            Position = UDim2.fromOffset((i - 1) * 78, 30),
            Size = UDim2.fromOffset(70, 80),
            Text = word:sub(i, i),
            Font = Enum.Font.GothamBlack,
            TextSize = 64,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextTransparency = 1,
        })
        addGradient(label, CYAN:Lerp(PURPLE, (i - 1) / #word), CYAN:Lerp(PURPLE, i / #word))
        letters[i] = label
    end

    -- Gạch chân
    local line = newFrame(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.53),
        Size = UDim2.fromOffset(0, 2),
        BackgroundColor3 = CYAN,
    })
    addGradient(line, CYAN, PURPLE)

    local subtitle = newText(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.58),
        Size = UDim2.fromOffset(600, 30),
        Text = "Chúc bạn chơi Menu Vui Vẻ",
        Font = Enum.Font.Gotham,
        TextSize = 22,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        TextTransparency = 1,
    })

    local tagline = newText(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.63),
        Size = UDim2.fromOffset(600, 24),
        Text = "SÁNG TẠO  •  KHÁC BIỆT  •  BỨT PHÁ",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(190, 160, 230),
        TextTransparency = 1,
    })

    -- 1. Hiện nền và dòng chào mừng
    tween(root, 0.8, {GroupTransparency = 0})
    task.wait(0.3)
    tween(welcome, 0.8, {TextTransparency = 0})
    task.wait(1.4)
    tween(welcome, 0.4, {TextTransparency = 1})
    task.wait(0.4)

    -- 2. Logo HAVRIX xuất hiện, vòng xoay, ánh sáng quét qua
    tween(logo, 0.8, {TextSize = 72}, Enum.EasingStyle.Back)
    tween(rings[1], 6, {Rotation = 90}, Enum.EasingStyle.Linear)
    tween(rings[2], 6, {Rotation = -90}, Enum.EasingStyle.Linear)
    tween(strokes[1], 0.8, {Transparency = 0.4})
    tween(strokes[2], 0.8, {Transparency = 0.6})
    task.wait(0.8)
    tween(sheen, 1.2, {Position = UDim2.fromScale(1.4, 0.5)}, Enum.EasingStyle.Linear)
    task.wait(1.6)

    -- 3. Logo mờ đi, chữ HAVRIX hiện từng chữ
    tween(logo, 0.6, {TextTransparency = 1})
    tween(sheen, 0.6, {BackgroundTransparency = 1})
    tween(strokes[1], 0.6, {Transparency = 1})
    tween(strokes[2], 0.6, {Transparency = 1})
    task.wait(0.6)
    for _, label in ipairs(letters) do
        tween(label, 0.3, {TextTransparency = 0, Position = UDim2.fromOffset(label.Position.X.Offset, 0)})
        task.wait(0.1)
    end

    -- 4. Gạch chân, dòng chào và tagline
    tween(line, 0.8, {Size = UDim2.fromOffset(380, 2)})
    task.wait(0.5)
    tween(subtitle, 0.6, {TextTransparency = 0})
    task.wait(0.4)
    tween(tagline, 0.6, {TextTransparency = 0.2})
    task.wait(3.5)

    -- 5. Thoát intro
    local out = tween(root, 0.8, {GroupTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    out.Completed:Wait()
    gui:Destroy()

    if typeof(onFinish) == "function" then
        onFinish()
    end
end

-- Gọi intro, xong thì mở menu.
-- Thay phần trong function bằng lệnh mở menu HAVRIX của bạn.
playIntro(function()
    -- Ví dụ: menuGui.Enabled = true
end)