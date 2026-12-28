local AUDIO_ID = 0
local DURATION = 5

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Players = game:GetService("Players")
local parent = gethui and gethui() or game:GetService("CoreGui")

local gui = Instance.new("ScreenGui")
gui.Name = "XpTeamVipIntro"
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = parent

local background = Instance.new("Frame")
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(8, 8, 14)
background.BorderSizePixel = 0
background.Parent = gui

local function createText(text, posY, height)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.Position = UDim2.fromScale(0.5, posY)
	label.Size = UDim2.fromScale(0.8, height)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.Text = text
	label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Parent = background
	return label
end

local title = createText("XP TEAM VIP", 0.4, 0.18)
local subtitle = createText("SCRIPT VIP • UY TÍN • CHẤT LƯỢNG", 0.55, 0.05)

local scale = Instance.new("UIScale")
scale.Scale = 0
scale.Parent = title
TweenService:Create(scale, TweenInfo.new(0.7, Enum.EasingStyle.Back), {Scale = 1}):Play()

local bars = {}
for i = 1, 100 do
	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0, 1)
	bar.Position = UDim2.fromScale((i - 1) / 100, 1)
	bar.Size = UDim2.fromScale(0.008, 0.02)
	bar.BorderSizePixel = 0
	bar.Parent = background
	bars[i] = bar
end

local holoLayers = {}
for i = 8, 1, -1 do
	local layer = createText("XIN CHÀO, " .. Players.LocalPlayer.DisplayName, 0.17, 0.09)
	layer.TextColor3 = Color3.fromRGB(0, 255, 255):Lerp(Color3.fromRGB(0, 40, 120), (i - 1) / 7)
	layer.TextTransparency = 1
	layer.ZIndex = 10 - i
	holoLayers[i] = layer
end

local ring = Instance.new("Frame")
ring.AnchorPoint = Vector2.new(0.5, 0.5)
ring.Position = UDim2.fromScale(0.5, 0.26)
ring.Size = UDim2.fromScale(0.45, 0.035)
ring.BackgroundTransparency = 1
ring.Parent = background

local ringCorner = Instance.new("UICorner")
ringCorner.CornerRadius = UDim.new(1, 0)
ringCorner.Parent = ring

local ringStroke = Instance.new("UIStroke")
ringStroke.Color = Color3.fromRGB(0, 255, 255)
ringStroke.Thickness = 2
ringStroke.Parent = ring

local scanLine = Instance.new("Frame")
scanLine.AnchorPoint = Vector2.new(0.5, 0.5)
scanLine.Size = UDim2.new(0.6, 0, 0, 2)
scanLine.BackgroundColor3 = Color3.fromRGB(150, 255, 255)
scanLine.BorderSizePixel = 0
scanLine.ZIndex = 11
scanLine.Parent = background

local sound
if AUDIO_ID ~= 0 then
	sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. AUDIO_ID
	sound.Volume = 1
	sound.Parent = SoundService
	sound:Play()
end

local start = os.clock()
local elapsed = 0

while elapsed < DURATION do
	local loudness = 0.6
	if sound and sound.PlaybackLoudness > 0 then
		loudness = math.clamp(sound.PlaybackLoudness / 400, 0.2, 1)
	end

	local fade = math.clamp((elapsed - (DURATION - 0.6)) / 0.6, 0, 1)

	for i, bar in ipairs(bars) do
		local wave = math.abs(math.sin(elapsed * 6 + i * 0.2))
		bar.Size = UDim2.fromScale(0.008, 0.02 + wave * loudness * 0.28)
		bar.BackgroundColor3 = Color3.fromHSV((i / 100 - elapsed * 0.8) % 1, 1, 1)
		bar.BackgroundTransparency = fade
	end

	title.TextColor3 = Color3.fromHSV((elapsed * 0.6) % 1, 0.8, 1)
	title.TextTransparency = fade
	subtitle.TextTransparency = fade

	local appear = math.clamp(elapsed / 0.8, 0, 1)
	local sway = math.sin(elapsed * 2.5)
	local flicker = math.random() < 0.06 and 0.45 or 0

	for i, layer in ipairs(holoLayers) do
		local depth = i - 1
		local alpha = math.max(fade, 1 - appear, flicker)
		layer.Position = UDim2.new(0.5, depth * sway * 2, 0.17, depth * 1.2)
		layer.TextTransparency = i == 1 and alpha or 1 - (1 - alpha) * 0.55
	end

	ring.Size = UDim2.fromScale(0.45 * appear * (1 + math.sin(elapsed * 5) * 0.05), 0.035)
	ringStroke.Transparency = fade
	scanLine.Position = UDim2.fromScale(0.5, 0.12 + (elapsed * 0.9 % 1) * 0.14)
	scanLine.BackgroundTransparency = math.max(fade, 0.35)

	background.BackgroundTransparency = fade

	if sound then
		sound.Volume = 1 - fade
	end

	RunService.RenderStepped:Wait()
	elapsed = os.clock() - start
end

if sound then
	sound:Destroy()
end
gui:Destroy()