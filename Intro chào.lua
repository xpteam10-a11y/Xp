local AUDIO_ID = 0

local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local parent = gethui and gethui() or game:GetService("CoreGui")

local white = Color3.new(1, 1, 1)

local features = {
	"Kill Aura",
	"Auto Eat",
	"Auto Rowing",
	"Auto Gun",
	"Esp Line",
	"Esp Hologram",
	"Speed",
	"Jumping Air",
	"Night Vision",
}

local gui = Instance.new("ScreenGui")
gui.Name = "XpTeamIntroFeatures"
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

local function circle(z, color, alpha, target)
	local frame = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = color, BackgroundTransparency = alpha, BorderSizePixel = 0, ZIndex = z}, target)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, frame)
	return frame
end

local root = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(22, 10, 52), BorderSizePixel = 0}, gui)
new("Frame", {Position = UDim2.new(-1, 0, -1, 0), Size = UDim2.new(3, 0, 3, 0), BackgroundColor3 = Color3.fromRGB(22, 10, 52), BorderSizePixel = 0, ZIndex = 0}, root)

RunService.RenderStepped:Wait()

local vw, vh = root.AbsoluteSize.X, root.AbsoluteSize.Y
local cx, cy = vw / 2, vh / 2
local diag = math.sqrt(vw * vw + vh * vh)
local unit = math.clamp(math.min(vw, vh) / 400, 0.6, 3)

local nebula = {}
for i = 1, 14 do
	local cloud = circle(1, Color3.fromHSV(0.62 + i / 14 * 0.22, 0.8, 1), 0.975, root)
	cloud.Position = UDim2.fromOffset(cx, cy)
	nebula[i] = cloud
end

local stars = {}
for i = 1, 160 do
	local radius = math.random() ^ 0.7
	stars[i] = {
		dot = circle(2, Color3.fromHSV(0.5 + math.random() * 0.35, math.random() * 0.6, 1), 0, root),
		radius = radius,
		angle = (i % 3) * math.pi * 2 / 3 + radius * 5 + (math.random() - 0.5) * 0.7,
		size = math.max(1, math.floor(math.random(1, 4) * unit + 0.5)),
		phase = math.random() * 6,
	}
end

local size = math.min(vw * 0.8 / 4.6, vh * 0.28)

local function addWord(word, widths)
	local total = 0
	for _, width in ipairs(widths) do
		total = total + width
	end
	local cursor = -total / 2
	local list = {}
	for i = 1, #word do
		local letter = {offset = cursor + widths[i] / 2, index = i, layers = {}}
		cursor = cursor + widths[i]
		for depth = 6, 1, -1 do
			local label = new("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(130, 130), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = word:sub(i, i), TextSize = 100, TextTransparency = 1, ZIndex = 10 - depth}, root)
			letter.layers[depth] = {label = label, scale = new("UIScale", {}, label)}
		end
		table.insert(list, letter)
	end
	return list
end

local full = addWord("Xp Team", {0.75, 0.65, 0.35, 0.65, 0.6, 0.6, 0.95})
local short = addWord("Xp", {0.75, 0.65})

local function drawWord(list, time, angle, zoom, alpha)
	for _, letter in ipairs(list) do
		local appear = math.clamp((time - letter.index * 0.07) / 0.4, 0, 1)
		local hue = math.floor(((letter.offset * 0.18 - time * 0.9) % 1) * 100) / 100
		local color = Color3.fromHSV(hue, 0.75, 1)
		local x = letter.offset * size * zoom
		local rise = (1 - appear) ^ 2 * size
		for depth, layer in ipairs(letter.layers) do
			local thick = (depth - 1) * size * 0.035
			local z = x * math.sin(angle) + thick * math.cos(angle)
			local f = 1 / (1 + z / (size * 7))
			local px = x * math.cos(angle) - thick * math.sin(angle)
			layer.label.Position = UDim2.fromOffset(cx + px * f, cy + (rise + (depth - 1) * 2) * f)
			layer.scale.Scale = size * zoom * f / 100
			layer.label.TextColor3 = depth == 1 and color:Lerp(white, 0.3) or color:Lerp(Color3.new(0, 0, 0), depth * 0.11)
			layer.label.TextTransparency = math.max(alpha, 1 - appear)
		end
	end
end

local panel = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 370), BackgroundTransparency = 1, Visible = false, ZIndex = 12}, root)
new("UIScale", {Scale = math.min(vw / 330, vh / 400)}, panel)

local header = new("TextLabel", {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Font = Enum.Font.GothamBlack, Text = "XP TEAM VIP", TextSize = 28, TextColor3 = white}, panel)

local rows = {}
for i, name in ipairs(features) do
	local row = new("CanvasGroup", {Position = UDim2.fromOffset(0, 46 + (i - 1) * 36), Size = UDim2.fromOffset(300, 30), BackgroundColor3 = Color3.fromRGB(20, 18, 45), BorderSizePixel = 0, GroupTransparency = 1}, panel)
	new("UICorner", {CornerRadius = UDim.new(0, 8)}, row)
	local stroke = new("UIStroke", {Color = white, Thickness = 2, Transparency = 1}, row)
	local gradient = new("UIGradient", {}, stroke)
	local label = new("TextLabel", {Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -70, 1, 0), BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = name, TextSize = 16, TextColor3 = white, TextXAlignment = Enum.TextXAlignment.Left}, row)
	local track = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(42, 20), BackgroundColor3 = Color3.fromRGB(70, 70, 90), BorderSizePixel = 0}, row)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
	local knob = circle(2, white, 0, track)
	knob.Position = UDim2.new(0, 10, 0.5, 0)
	knob.Size = UDim2.fromOffset(16, 16)
	rows[i] = {frame = row, label = label, track = track, knob = knob, stroke = stroke, gradient = gradient}
end

local flash = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20}, root)

local sound
if AUDIO_ID ~= 0 then
	sound = new("Sound", {SoundId = "rbxassetid://" .. AUDIO_ID, Volume = 1}, SoundService)
	sound:Play()
end

local start = os.clock()
local elapsed = 0

while elapsed < 9 do
	local burst = 0.2 + 0.8 * (1 - (1 - math.clamp(elapsed, 0, 1)) ^ 4)
	local reach = diag * 0.9

	for i, cloud in ipairs(nebula) do
		local d = i * reach * 0.11 * burst
		cloud.Size = UDim2.fromOffset(d, d)
		cloud.Rotation = -15 + elapsed * 4
	end

	for _, star in ipairs(stars) do
		local angle = star.angle + elapsed * (1.2 - star.radius * 0.7)
		local r = star.radius * reach * burst
		star.dot.Position = UDim2.fromOffset(cx + math.cos(angle) * r, cy + math.sin(angle) * r * 0.55)
		star.dot.Size = UDim2.fromOffset(star.size, star.size)
		star.dot.BackgroundTransparency = 0.1 + math.abs(math.sin(elapsed * 4 + star.phase)) * 0.6
	end

	if elapsed >= 1 and elapsed < 3 then
		local p = math.clamp((elapsed - 1) / 1.4, 0, 1)
		local spin = (1 - p) ^ 3 * math.pi * 2 + math.sin(elapsed * 3) * 0.15
		drawWord(full, elapsed - 1, spin, 1, math.clamp((elapsed - 2.8) / 0.2, 0, 1))
	elseif elapsed >= 3 then
		drawWord(full, 2, 0, 1, 1)
		drawWord(short, elapsed - 2.7, 0, 1.5 + (elapsed - 3) * 0.08, math.clamp((elapsed - 3.6) / 0.4, 0, 1))
	end

	if elapsed >= 4 then
		panel.Visible = true
		header.TextColor3 = Color3.fromHSV((elapsed * 0.7) % 1, 0.7, 1)
		for i, row in ipairs(rows) do
			local appear = math.clamp((elapsed - 4 - (i - 1) * 0.2) / 0.3, 0, 1)
			local color = Color3.fromHSV(math.floor(((i / 9 - elapsed * 0.8) % 1) * 100) / 100, 0.75, 1)
			row.frame.Position = UDim2.fromOffset((1 - appear) ^ 2 * 120, 46 + (i - 1) * 36)
			row.frame.GroupTransparency = 1 - appear
			row.label.TextColor3 = color:Lerp(white, 0.5)

			local slide = math.clamp((elapsed - 6 - (i - 1) * 0.2) / 0.25, 0, 1)
			slide = slide * slide * (3 - 2 * slide)
			row.knob.Position = UDim2.new(0, 10 + 22 * slide, 0.5, 0)
			row.track.BackgroundColor3 = Color3.fromRGB(70, 70, 90):Lerp(color, slide)

			local keys = {}
			for k = 0, 10 do
				local hue = math.floor(((k / 10 + i / 9 - elapsed * 0.9) % 1) * 100) / 100
				keys[k + 1] = ColorSequenceKeypoint.new(k / 10, Color3.fromHSV(hue, 1, 1))
			end
			row.gradient.Color = ColorSequence.new(keys)
			row.stroke.Transparency = 1 - appear
		end
	end

	local hit = elapsed >= 3 and 3 or 1
	flash.BackgroundTransparency = elapsed >= hit and math.clamp(0.3 + (elapsed - hit) * 3, 0, 1) or 1

	local fade = math.clamp((elapsed - 8.5) / 0.5, 0, 1)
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
