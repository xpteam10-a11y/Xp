local AUDIO_ID = 0

local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local parent = gethui and gethui() or game:GetService("CoreGui")

local white = Color3.new(1, 1, 1)

local gui = Instance.new("ScreenGui")
gui.Name = "XpTeamGalaxyIntro"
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

local root = new("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(4, 3, 14), BorderSizePixel = 0}, gui)

RunService.RenderStepped:Wait()

local vw, vh = root.AbsoluteSize.X, root.AbsoluteSize.Y
local cx, cy = vw / 2, vh / 2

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
		size = math.random(1, 4),
		phase = math.random() * 6,
	}
end

local size = math.min(vw * 0.8 / 4.6, vh * 0.28)
local letters = {}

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
		new("UIStroke", {Color = white, Thickness = 1.5, Transparency = 1}, letter.layers[1].label)
		table.insert(list, letter)
	end
	table.insert(letters, list)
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
			local z = x * math.sin(angle) + (depth - 1) * size * 0.035 * math.cos(angle)
			local f = 1 / (1 + z / (size * 7))
			local px = x * math.cos(angle) - (depth - 1) * size * 0.035 * math.sin(angle)
			local hidden = math.max(alpha, 1 - appear)
			layer.label.Position = UDim2.fromOffset(cx + px * f, cy + (rise + (depth - 1) * 2) * f)
			layer.scale.Scale = size * zoom * f / 100
			layer.label.TextColor3 = depth == 1 and color:Lerp(white, 0.3) or color:Lerp(Color3.new(0, 0, 0), depth * 0.11)
			layer.label.TextTransparency = hidden
			if depth == 1 then
				layer.label.UIStroke.Color = color
				layer.label.UIStroke.Transparency = math.max(hidden, 0.35)
			end
		end
	end
end

local holo = {}

local function addLine(x1, y1, x2, y2)
	for depth = 1, 4 do
		local line = circle(15 - depth, white, 1, root)
		table.insert(holo, {line = line, x1 = x1, y1 = y1, x2 = x2, y2 = y2, depth = depth})
	end
end

addLine(-0.62, -0.46, -0.08, 0.26)
addLine(-0.08, -0.46, -0.62, 0.26)
addLine(0.1, -0.28, 0.1, 0.48)

for i = 0, 17 do
	local a, b = math.rad(i * 20), math.rad((i + 1) * 20)
	addLine(0.34 + math.cos(a) * 0.24, -0.04 + math.sin(a) * 0.24, 0.34 + math.cos(b) * 0.24, -0.04 + math.sin(b) * 0.24)
end

local function drawHolo(p, time)
	local e = p * p * (3 - 2 * p)
	local spin, flip, roll = e * math.pi * 4, e * math.pi * 2, e * math.pi * 2
	local zoom = 1.6 * (1 - e * 0.94)

	local function project(x, y, z)
		x, z = x * math.cos(spin) - z * math.sin(spin), x * math.sin(spin) + z * math.cos(spin)
		y, z = y * math.cos(flip) - z * math.sin(flip), y * math.sin(flip) + z * math.cos(flip)
		x, y = x * math.cos(roll) - y * math.sin(roll), x * math.sin(roll) + y * math.cos(roll)
		local f = 1 / (1 + z / 4)
		return cx + x * size * zoom * f, cy + y * size * zoom * f
	end

	for _, part in ipairs(holo) do
		local z = (part.depth - 2.5) * 0.09
		local ax, ay = project(part.x1, part.y1, z)
		local bx, by = project(part.x2, part.y2, z)
		local dx, dy = bx - ax, by - ay
		local th = math.max(1.5, size * zoom * 0.07)
		local hue = math.floor(((part.x1 * 0.5 - time * 0.9) % 1) * 100) / 100
		part.line.Position = UDim2.fromOffset((ax + bx) / 2, (ay + by) / 2)
		part.line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + th, th)
		part.line.Rotation = math.deg(math.atan2(dy, dx))
		part.line.BackgroundColor3 = Color3.fromHSV(hue, 0.7, 1):Lerp(white, part.depth == 1 and 0.4 or 0)
		part.line.BackgroundTransparency = (part.depth - 1) * 0.22 + (math.random() < 0.05 and 0.2 or 0)
	end
end

local flash = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = white, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20}, root)

local sound
if AUDIO_ID ~= 0 then
	sound = new("Sound", {SoundId = "rbxassetid://" .. AUDIO_ID, Volume = 1}, SoundService)
	sound:Play()
end

local start = os.clock()
local elapsed = 0

while elapsed < 7 do
	local burst = 1 - (1 - math.clamp(elapsed, 0, 1)) ^ 4
	local reach = math.max(vw, vh) * 0.6

	for i, cloud in ipairs(nebula) do
		local d = i * reach * 0.11 * burst
		cloud.Size = UDim2.fromOffset(d, d * 0.55)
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
	elseif elapsed >= 3 and elapsed < 4 then
		drawWord(full, 2, 0, 1, 1)
		drawWord(short, elapsed - 2.7, 0, 1.5 + (elapsed - 3) * 0.08, 0)
	elseif elapsed >= 4 then
		drawWord(full, 2, 0, 1, 1)
		drawWord(short, 2, 0, 1, 1)
		drawHolo(math.clamp((elapsed - 4) / 3, 0, 1), elapsed)
	end

	local hit = elapsed >= 4 and 4 or elapsed >= 3 and 3 or 1
	flash.BackgroundTransparency = elapsed >= hit and math.clamp(0.3 + (elapsed - hit) * 3, 0, 1) or 1

	local fade = math.clamp((elapsed - 6.6) / 0.4, 0, 1)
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