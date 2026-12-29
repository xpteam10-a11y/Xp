-- HAVRIX Intro (logo + hiệu ứng chuyển động, chạy trên Delta)
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local CYAN = Color3.fromRGB(0, 230, 255)
local PURPLE = Color3.fromRGB(170, 90, 255)
local WHITE = Color3.fromRGB(255, 255, 255)
local LOGO_FILE = "HAVRIX_logo.jpg"
local LOGO_B64 = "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"

-- Giải mã base64
local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64MAP = {}
for i = 1, #B64 do
    B64MAP[B64:sub(i, i)] = i - 1
end

local function decode(data)
    local out = {}
    local bits, nbits = 0, 0
    for c in data:gmatch(".") do
        local v = B64MAP[c]
        if v then
            bits = bit32.bor(bit32.lshift(bits, 6), v)
            nbits = nbits + 6
            if nbits >= 8 then
                nbits = nbits - 8
                out[#out + 1] = string.char(bit32.band(bit32.rshift(bits, nbits), 255))
                bits = bit32.band(bits, bit32.lshift(1, nbits) - 1)
            end
        end
    end
    return table.concat(out)
end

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

-- Lấy asset logo từ file đã ghi trong executor. Trả về nil nếu executor không hỗ trợ.
local function loadLogo()
    local ok, asset = pcall(function()
        if not (writefile and isfile and getcustomasset) then
            error("executor thiếu writefile/isfile/getcustomasset")
        end
        if not isfile(LOGO_FILE) then
            writefile(LOGO_FILE, decode(LOGO_B64))
        end
        return getcustomasset(LOGO_FILE)
    end)
    if ok then
        return asset
    end
    warn("HAVRIX logo: " .. tostring(asset))
    return nil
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

-- Gõ chữ từng ký tự (hỗ trợ tiếng Việt có dấu)
local function typewrite(label, text, speed)
    local shown = ""
    for _, cp in utf8.codes(text) do
        shown = shown .. utf8.char(cp)
        label.Text = shown
        task.wait(speed)
    end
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

    -- Bụi sao trôi
    local rng = Random.new()
    for _ = 1, 80 do
        local x = rng:NextNumber()
        local y = rng:NextNumber()
        local s = rng:NextInteger(2, 4)
        local star = newFrame(root, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromOffset(s, s),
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

    -- Vòng sáng xoay quanh logo
    local rings, strokes = {}, {}
    for i, size in ipairs({300, 340}) do
        pcall(function()
            local ring = newFrame(root, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.42),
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
        end)
    end

    -- Logo: ảnh nếu executor hỗ trợ, nếu không thì dùng chữ HAVRIX
    local asset = loadLogo()
    local logo
    if asset then
        logo = Instance.new("ImageLabel")
        logo.BackgroundTransparency = 1
        logo.Image = asset
        logo.ScaleType = Enum.ScaleType.Fit
        logo.Size = UDim2.fromOffset(240, 240)
        logo.ImageTransparency = 1
    else
        logo = newText(root, {
            Size = UDim2.fromOffset(400, 120),
            Text = "HAVRIX",
            Font = Enum.Font.GothamBlack,
            TextSize = 72,
            TextColor3 = WHITE,
            TextTransparency = 1,
        })
        addGradient(logo, CYAN, PURPLE)
    end
    logo.AnchorPoint = Vector2.new(0.5, 0.5)
    logo.Position = UDim2.fromScale(0.5, 0.42)
    logo.ClipsDescendants = true
    logo.Parent = root

    local scale = Instance.new("UIScale")
    scale.Scale = 0.6
    scale.Parent = logo

    -- Ánh sáng quét qua logo
    local sheen
    pcall(function()
        sheen = newFrame(logo, {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(-0.4, 0.5),
            Size = UDim2.fromOffset(50, 400),
            Rotation = 20,
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.8,
        })
    end)

    local function fadeLogo(duration, transparency)
        if logo:IsA("ImageLabel") then
            tween(logo, duration, {ImageTransparency = transparency})
        else
            tween(logo, duration, {TextTransparency = transparency})
        end
    end

    -- Quầng sáng tím phía sau chữ HAVRIX, nhấp nháy nhẹ
    local glow = newFrame(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.45),
        Size = UDim2.fromOffset(560, 140),
        BackgroundColor3 = PURPLE,
        BackgroundTransparency = 1,
    })
    addCorner(glow, UDim.new(0.5, 0))

    -- Chữ HAVRIX: từng chữ riêng để chạy sóng màu và sóng nhấp nhô
    local container = newFrame(root, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.45),
        Size = UDim2.fromOffset(480, 80),
        BackgroundTransparency = 1,
    })

    local word = "HAVRIX"
    local letters = {}
    for i = 1, #word do
        letters[i] = newText(container, {
            Position = UDim2.fromOffset((i - 1) * 78, 30),
            Size = UDim2.fromOffset(70, 80),
            Text = word:sub(i, i),
            Font = Enum.Font.GothamBlack,
            TextSize = 64,
            TextColor3 = WHITE,
            TextTransparency = 1,
        })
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
        Text = "",
        Font = Enum.Font.Gotham,
        TextSize = 22,
        TextColor3 = Color3.fromRGB(220, 220, 235),
        TextTransparency = 0,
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

    -- 2. Logo phóng to nảy ra, vòng sáng xoay, ánh sáng quét
    fadeLogo(0.8, 0)
    tween(scale, 0.8, {Scale = 1}, Enum.EasingStyle.Back)
    for i = 1, 2 do
        if rings[i] then
            tween(rings[i], 6, {Rotation = i == 1 and 90 or -90}, Enum.EasingStyle.Linear)
            tween(strokes[i], 0.8, {Transparency = i == 1 and 0.4 or 0.6})
        end
    end
    task.wait(0.8)
    if sheen then
        tween(sheen, 1.2, {Position = UDim2.fromScale(1.4, 0.5)}, Enum.EasingStyle.Linear)
    end
    task.wait(1.6)

    -- 3. Logo mờ đi
    fadeLogo(0.6, 1)
    if sheen then
        tween(sheen, 0.6, {BackgroundTransparency = 1})
    end
    for i = 1, 2 do
        if strokes[i] then
            tween(strokes[i], 0.6, {Transparency = 1})
        end
    end
    task.wait(0.6)

    -- 4. Chữ HAVRIX bay vào lần lượt, mượt
    tween(glow, 0.8, {BackgroundTransparency = 0.85})
    for _, label in ipairs(letters) do
        tween(label, 0.4, {TextTransparency = 0, Position = UDim2.fromOffset(label.Position.X.Offset, 0)}, Enum.EasingStyle.Back)
        task.wait(0.08)
    end
    task.wait(0.3)

    -- 5. Sóng màu tím chạy từ trái sang phải
    for _, label in ipairs(letters) do
        tween(label, 0.3, {TextColor3 = PURPLE})
        task.wait(0.08)
    end
    task.wait(0.3)

    -- 6. Sóng màu trắng chạy từ trái sang phải
    for _, label in ipairs(letters) do
        tween(label, 0.3, {TextColor3 = WHITE})
        task.wait(0.08)
    end
    task.wait(0.2)

    -- 7. Sóng nhấp nhô lặp liên tục, quầng sáng nhấp nháy nhẹ
    for i, label in ipairs(letters) do
        local x = label.Position.X.Offset
        TweenService:Create(
            label,
            TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, (i - 1) * 0.12),
            {Position = UDim2.fromOffset(x, -10)}
        ):Play()
    end
    TweenService:Create(
        glow,
        TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
        {BackgroundTransparency = 0.93}
    ):Play()

    -- 8. Gạch chân mở rộng, dòng chào gõ từng chữ, tagline hiện
    tween(line, 0.8, {Size = UDim2.fromOffset(380, 2)})
    task.wait(0.4)
    typewrite(subtitle, "Chúc bạn chơi Menu Vui Vẻ", 0.05)
    tween(tagline, 0.6, {TextTransparency = 0.2})
    task.wait(3)

    -- 9. Thoát intro
    tween(root, 0.8, {GroupTransparency = 1})
    task.wait(0.8)
    gui:Destroy()

    if typeof(onFinish) == "function" then
        onFinish()
    end
end

-- Chạy intro. Nếu có lỗi, thông báo sẽ hiện ở console.
local ok, err = pcall(playIntro, function()
    -- Mở menu HAVRIX ở đây, ví dụ: menuGui.Enabled = true
end)
if not ok then
    warn("HAVRIX intro lỗi: " .. tostring(err))
end
