local AUDIO_ID = 0
local DURATION = 6

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local parent = gethui and gethui() or game:GetService("CoreGui")

local cyan = Color3.fromRGB(37, 244, 238)
local red = Color3.fromRGB(254, 44, 85)
local white = Color3.new(1, 1, 1)

local gui = Instance.new("ScreenGui")
gui.Name = "XpTeamVipLoading"
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local function new(className, props, target)
	local object = Instance.new(className)
	for key, value in pairs(props) do
		object[key] = value
	end
	object.Parent = target
	return object
end

local root = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(6, 6, 10), BorderSizePixel = 0}, gui)

local holder = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(360, 400), BackgroundTransparency = 1}, root)

RunService.RenderStepped:Wait()
local fit = math.min(root.AbsoluteSize.X / 380, root.AbsoluteSize.Y / 420)
local holderScale = new("UIScale", {Scale = 0}, holder)
TweenService:Create(holderScale, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Scale = fit}):Play()

local function text(content, y, height, size, color, z)
	return new("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = content, TextSize = size, TextColor3 = color, ZIndex = z or 1}, holder)
end

local ring = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 90), Size = UDim2.fromOffset(130, 130), BackgroundTransparency = 1}, holder)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
local ringStroke = new("UIStroke", {Thickness = 7, Color = white}, ring)
local ringGradient = new("UIGradient", {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, cyan), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 80, 255)), ColorSequenceKeypoint.new(1, red)})}, ringStroke)

local logo = text("XP", 90, 80, 52, white, 2)

local titleCyan = text("XP TEAM VIP", 205, 50, 42, cyan, 1)
local titleRed = text("XP TEAM VIP", 205, 50, 42, red, 2)
local title = text("XP TEAM VIP", 205, 50, 42, white, 3)

local caption = text("", 255, 30, 17, Color3.fromRGB(210, 210, 225))

local barBack = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 305), Size = UDim2.fromOffset(300, 10), BackgroundColor3 = Color3.fromRGB(35, 35, 48), BorderSizePixel = 0}, holder)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, barBack)
local barFill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = white, BorderSizePixel = 0}, barBack)
new("UICorner", {CornerRadius = UDim.new(1, 0)}, barFill)
new("UIGradient", {Color = ColorSequence.new(cyan, red)}, barFill)

local percent = text("0%", 335, 24, 16, white)
local footer = text("#XpTeamVip  •  #ScriptVip  •  #Delta", 380, 22, 13, Color3.fromRGB(130, 130, 150))

local flash = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10}, root)

local captions = {
	"🔥 SCRIPT VIP CHO DELTA",
	"⚡ MƯỢT • NHANH • GỌN",
	"💎 ĐẲNG CẤP XP TEAM",
	"🚀 SẴN SÀNG TRẢI NGHIỆM",
}

local sound
if AUDIO_ID ~= 0 then
	sound = new("Sound", {SoundId = "rbxassetid://" .. AUDIO_ID, Volume = 1}, SoundService)
	sound:Play()
end

local start = os.clock()
local elapsed = 0
local lastIndex = 0

while elapsed < DURATION do
	local progress = math.clamp(elapsed / (DURATION - 0.8), 0, 1)
	local index = math.min(math.floor(progress * #captions) + 1, #captions)

	if index ~= lastIndex then
		lastIndex = index
		caption.Text = captions[index]
		flash.BackgroundTransparency = 0.6
		TweenService:Create(flash, TweenInfo.new(0.25), {BackgroundTransparency = 1}):Play()
	end

	local glitch = (elapsed % 1.2) < 0.18
	local offset = glitch and math.random(4, 9) or 2
	local jump = glitch and math.random(-3, 3) or 0
	titleCyan.Position = UDim2.new(0.5, -offset, 0, 205 + jump)
	titleRed.Position = UDim2.new(0.5, offset, 0, 205 - jump)
	title.Position = UDim2.new(0.5, jump, 0, 205)

	ringGradient.Rotation = (elapsed * 360) % 360
	logo.Rotation = math.sin(elapsed * 4) * 6

	barFill.Size = UDim2.fromScale(progress, 1)
	percent.Text = progress < 1 and ("ĐANG TẢI " .. math.floor(progress * 100) .. "%") or "HOÀN TẤT ✔"

	local fade = math.clamp((elapsed - (DURATION - 0.5)) / 0.5, 0, 1)
	root.GroupTransparency = fade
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