--// HAVRIX | PHANTOM NEON - Intro cho Delta Executor
--// Thời lượng khoảng 11.8 giây, nhịp và bố cục theo video gốc.
--// Logo tùy chọn: đặt file "havrix_logo.png" vào thư mục workspace của Delta để hiện logo thật.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local GUI_NAME = "HavrixPhantomNeonIntro"

local COLORS = {
	BG = Color3.fromRGB(6, 7, 18),
	GLOW = Color3.fromRGB(120, 60, 230),
	CYAN = Color3.fromRGB(0, 235, 255),
	PURPLE = Color3.fromRGB(190, 110, 255),
	WHITE = Color3.fromRGB(255, 255, 255),
	TITLE = Color3.fromRGB(235, 225, 255),
	TAGLINE = Color3.fromRGB(150, 140, 190),
	DISC = Color3.fromRGB(22, 22, 34),
}

local STAR_COUNT = 110
local LETTERS = { "H", "A", "V", "R", "I", "X" }
local FLASH_ORDER = { 3, 2, 4, 6 }
local LOGO_SIZE = 340
local LETTER_START = 2.7
local SLOT_W, SLOT_H, SLOT_GAP = 104, 120, 14
local TOTAL_W = #LETTERS * SLOT_W + (#LETTERS - 1) * SLOT_GAP

local function getGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and typeof(hui) == "Instance" then
		return hui
	end
	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function new(className, props, parent)
	local obj = Instance.new(className)
	for key, value in pairs(props) do
		obj[key] = value
	end
	obj.Parent = parent
	return obj
end

local function addCorner(parent)
	new("UICorner", { CornerRadius = UDim.new(1, 0) }, parent)
end

local function addStroke(parent, color, thickness, transparency)
	return new("UIStroke", {
		Color = color,
		Thickness = thickness,
		Transparency = transparency or 0,
	}, parent)
end

local function addTicks(holder, count, radius, length, thickness, color)
	for i = 0, count - 1 do
		local angle = (i / count) * math.pi * 2
		new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5 + math.cos(angle) * radius, 0.5 + math.sin(angle) * radius),
			Size = UDim2.fromOffset(length, thickness),
			Rotation = math.deg(angle),
			BackgroundColor3 = color,
			BorderSizePixel = 0,
		}, holder)
	end
end

local function fadeTree(root, duration)
	local info = TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local function fadeObj(obj)
		local goal = {}
		if obj:IsA("Frame") then
			goal.BackgroundTransparency = 1
		elseif obj:IsA("TextLabel") then
			goal.BackgroundTransparency = 1
			goal.TextTransparency = 1
			goal.TextStrokeTransparency = 1
		elseif obj:IsA("ImageLabel") then
			goal.BackgroundTransparency = 1
			goal.ImageTransparency = 1
		elseif obj:IsA("UIStroke") then
			goal.Transparency = 1
		else
			return
		end
		TweenService:Create(obj, info, goal):Play()
	end
	fadeObj(root)
	for _, descendant in ipairs(root:GetDescendants()) do
		fadeObj(descendant)
	end
end

local function flashLetter(flash)
	TweenService:Create(flash, TweenInfo.new(0.06), { TextTransparency = 0.2 }):Play()
	task.delay(0.06, function()
		TweenService:Create(flash, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
	end)
end

-- Xóa intro cũ nếu chạy lại
local guiParent = getGuiParent()
local oldGui = guiParent:FindFirstChild(GUI_NAME)
if oldGui then
	oldGui:Destroy()
end

local screenGui = new("ScreenGui", {
	Name = GUI_NAME,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
if not pcall(function()
	screenGui.Parent = guiParent
end) or not screenGui.Parent then
	screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Nền
local bg = new("Frame", {
	Name = "Background",
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = COLORS.BG,
	BorderSizePixel = 0,
}, screenGui)

local glow = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.8, 0.9),
	BackgroundColor3 = COLORS.GLOW,
	BackgroundTransparency = 0.88,
	BorderSizePixel = 0,
}, bg)
addCorner(glow)

-- Sao trôi
local starLayer = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, bg)

local starColors = { COLORS.WHITE, COLORS.CYAN, COLORS.PURPLE }
local starRecords = {}
for _ = 1, STAR_COUNT do
	local size = math.random(1, 3)
	local star = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = starColors[math.random(#starColors)],
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, starLayer)
	local record = {
		obj = star,
		x = math.random(),
		y = math.random(),
		speed = 0.012 + math.random() * 0.03,
		base = 0.2 + math.random() * 0.5,
	}
	star.Position = UDim2.fromScale(record.x, record.y)
	TweenService:Create(star, TweenInfo.new(0.6), { BackgroundTransparency = record.base }):Play()
	table.insert(starRecords, record)
end

-- Dòng chữ chào mừng
local title = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(1000, 60),
	BackgroundTransparency = 1,
	Text = "CHÀO MỪNG ĐẾN VỚI HAVRIX",
	Font = Enum.Font.GothamBold,
	TextSize = 40,
	TextColor3 = COLORS.TITLE,
	TextTransparency = 1,
	TextStrokeColor3 = COLORS.PURPLE,
	TextStrokeTransparency = 1,
}, screenGui)

-- Logo
local logo = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(LOGO_SIZE + 120, LOGO_SIZE + 120),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	Visible = false,
}, screenGui)

local ringOuter = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, logo)
addCorner(ringOuter)
addStroke(ringOuter, COLORS.PURPLE, 3)

local tickOuter = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.96, 0.96),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, logo)
addTicks(tickOuter, 36, 0.5, 14, 2, COLORS.CYAN)

local ringMid = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.84, 0.84),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, logo)
addCorner(ringMid)
addStroke(ringMid, COLORS.PURPLE, 1.5, 0.35)

local tickInner = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.8, 0.8),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
}, logo)
addTicks(tickInner, 12, 0.5, 26, 3, COLORS.PURPLE)

local disc = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.66, 0.66),
	BackgroundColor3 = COLORS.DISC,
	BorderSizePixel = 0,
}, logo)
addCorner(disc)
new("UIGradient", {
	Rotation = 90,
	Color = ColorSequence.new(Color3.fromRGB(70, 70, 88), Color3.fromRGB(16, 16, 26)),
}, disc)
addStroke(disc, COLORS.PURPLE, 2, 0.2)

local logoText = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.46),
	Size = UDim2.fromScale(0.9, 0.3),
	BackgroundTransparency = 1,
	Text = "HAVRIX",
	Font = Enum.Font.GothamBlack,
	TextSize = 46,
	TextColor3 = COLORS.WHITE,
	TextStrokeColor3 = Color3.fromRGB(60, 60, 80),
	TextStrokeTransparency = 0.3,
}, disc)

local logoSubText = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.68),
	Size = UDim2.fromScale(0.9, 0.12),
	BackgroundTransparency = 1,
	Text = "PHANTOM NEON",
	Font = Enum.Font.GothamBold,
	TextSize = 13,
	TextColor3 = COLORS.PURPLE,
}, disc)

local shine = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(-0.3, 0.5),
	Size = UDim2.fromScale(0.2, 1.6),
	Rotation = 25,
	BackgroundColor3 = COLORS.WHITE,
	BackgroundTransparency = 0.8,
	BorderSizePixel = 0,
}, logo)

-- Logo tùy chọn từ file trong workspace
local okAsset, logoAsset = pcall(function()
	if isfile and getcustomasset and isfile("havrix_logo.png") then
		return getcustomasset("havrix_logo.png")
	end
	return nil
end)
if okAsset and logoAsset then
	disc.Visible = false
	logoText.Visible = false
	logoSubText.Visible = false
	new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.9, 0.9),
		BackgroundTransparency = 1,
		Image = logoAsset,
		ScaleType = Enum.ScaleType.Fit,
	}, logo)
end

-- Chữ HAVRIX
local ENTER_INFO = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local wordLetters = {}
local startX = -TOTAL_W / 2 + SLOT_W / 2

for i, ch in ipairs(LETTERS) do
	local t = (i - 1) / (#LETTERS - 1)
	local color = COLORS.CYAN:Lerp(COLORS.PURPLE, t)
	local x = startX + (i - 1) * (SLOT_W + SLOT_GAP)

	local slot = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, x, 0.46, 40),
		Size = UDim2.fromOffset(SLOT_W, SLOT_H),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, screenGui)

	local label = new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = ch,
		Font = Enum.Font.GothamBlack,
		TextSize = 104,
		TextColor3 = color,
		TextTransparency = 1,
		TextStrokeColor3 = COLORS.PURPLE,
		TextStrokeTransparency = 1,
	}, slot)

	local flash = new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = ch,
		Font = Enum.Font.GothamBlack,
		TextSize = 104,
		TextColor3 = COLORS.WHITE,
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}, slot)

	wordLetters[i] = { slot = slot, label = label, flash = flash }

	task.delay(LETTER_START + (i - 1) * 0.12, function()
		TweenService:Create(slot, ENTER_INFO, { Position = UDim2.new(0.5, x, 0.46, 0) }):Play()
		TweenService:Create(label, TweenInfo.new(0.35), { TextTransparency = 0, TextStrokeTransparency = 0.5 }):Play()
		flashLetter(flash)
	end)
end

-- Gạch chân
local underline = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.new(0.5, 0, 0.46, 72),
	Size = UDim2.fromOffset(0, 2),
	BackgroundColor3 = COLORS.WHITE,
	BorderSizePixel = 0,
}, screenGui)
new("UIGradient", {
	Color = ColorSequence.new(COLORS.CYAN, COLORS.PURPLE),
}, underline)

-- Dòng phụ và tagline
local subtitle = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.46, 100),
	Size = UDim2.fromOffset(900, 30),
	BackgroundTransparency = 1,
	Text = "Chúc bạn chơi Menu Vui Vẻ",
	Font = Enum.Font.GothamMedium,
	TextSize = 22,
	TextColor3 = COLORS.WHITE,
	TextTransparency = 1,
}, screenGui)

local tagline = new("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0.46, 136),
	Size = UDim2.fromOffset(900, 20),
	BackgroundTransparency = 1,
	Text = "SÁNG TẠO  •  KHÁC BIỆT  •  BỨT PHÁ",
	Font = Enum.Font.GothamBold,
	TextSize = 14,
	TextColor3 = COLORS.TAGLINE,
	TextTransparency = 1,
}, screenGui)

-- Vòng xoay và sao trôi
local spinConn = RunService.Heartbeat:Connect(function(dt)
	if logo.Visible then
		tickOuter.Rotation = tickOuter.Rotation + 40 * dt
		tickInner.Rotation = tickInner.Rotation - 65 * dt
	end
end)

local starConn = RunService.Heartbeat:Connect(function(dt)
	for _, record in ipairs(starRecords) do
		record.y -= record.speed * dt
		if record.y < -0.02 then
			record.y = 1.02
			record.x = math.random()
		end
		record.obj.Position = UDim2.fromScale(record.x, record.y)
	end
end)

-- Timeline (giây)
task.delay(0.25, function()
	TweenService:Create(title, TweenInfo.new(0.4), {
		TextTransparency = 0,
		TextStrokeTransparency = 0.35,
	}):Play()
end)

task.delay(1.0, function()
	logo.Visible = true
	TweenService:Create(logo, TweenInfo.new(1.1, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(LOGO_SIZE, LOGO_SIZE),
	}):Play()
end)

task.delay(1.05, function()
	fadeTree(title, 0.35)
end)

task.delay(1.7, function()
	TweenService:Create(shine, TweenInfo.new(0.6, Enum.EasingStyle.Quad), {
		Position = UDim2.fromScale(1.3, 0.5),
	}):Play()
end)

task.delay(2.5, function()
	fadeTree(logo, 0.4)
end)

task.delay(2.95, function()
	logo.Visible = false
end)

task.delay(3.6, function()
	TweenService:Create(underline, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromOffset(TOTAL_W, 2),
	}):Play()
end)

task.delay(4.6, function()
	TweenService:Create(subtitle, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
end)

task.delay(5.0, function()
	TweenService:Create(tagline, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
end)

for step, index in ipairs(FLASH_ORDER) do
	task.delay(5.8 + (step - 1) * 0.35, function()
		flashLetter(wordLetters[index].flash)
	end)
end

task.delay(10.3, function()
	local info = TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	for _, letter in ipairs(wordLetters) do
		TweenService:Create(letter.label, info, { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	end
	TweenService:Create(underline, info, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(subtitle, info, { TextTransparency = 1 }):Play()
	TweenService:Create(tagline, info, { TextTransparency = 1 }):Play()
	TweenService:Create(glow, info, { BackgroundTransparency = 1 }):Play()
	TweenService:Create(bg, info, { BackgroundTransparency = 1 }):Play()
	fadeTree(starLayer, 1.1)
end)

task.delay(11.6, function()
	spinConn:Disconnect()
	starConn:Disconnect()
	screenGui:Destroy()
end)
