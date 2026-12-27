local AUDIO_ID = 0
local DURATION = 5

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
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