local AUDIO_ID = 0

local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local Debris = game:GetService("Debris")
local parent = gethui and gethui() or game:GetService("CoreGui")

local gui = Instance.new("ScreenGui")
gui.Name = "XpTeamVipIntro"
gui.DisplayOrder = 999
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = parent

local background = Instance.new("Frame")
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(5, 5, 12)
background.BorderSizePixel = 0
background.Parent = gui

RunService.RenderStepped:Wait()

local vw, vh = background.AbsoluteSize.X, background.AbsoluteSize.Y
local cx, cy = vw / 2, vh / 2

local glyphs = {
	X = {w = 6, {0,0, 6,10}, {6,0, 0,10}},
	p = {w = 5, {0,4, 0,13}, {0,4, 4,4, 5,5.5, 5,8.5, 4,10, 0,10}},
	T = {w = 6, {0,0, 6,0}, {3,0, 3,10}},
	e = {w = 5, {0,7, 5,7, 5,5.5, 4,4, 1,4, 0,5.5, 0,8.5, 1,10, 5,10}},
	a = {w = 5, {0.5,4, 4,4, 5,5, 5,10}, {5,7, 1,7, 0,8, 0,9, 1,10, 4,10, 5,9}},
	m = {w = 7, {0,10, 0,4}, {0,5, 1,4, 2.5,4, 3.5,5, 3.5,10}, {3.5,5, 4.5,4, 6,4, 7,5, 7,10}},
	V = {w = 6, {0,0, 3,10, 6,0}},
	i = {w = 1, {0.5,4, 0.5,10}, {0.5,1.5, 0.5,2.3}},
}

local pieces = {}
local cursor = 0
local text = "Xp Team Vip"

for c = 1, #text do
	local glyph = glyphs[text:sub(c, c)]
	if glyph then
		for _, stroke in ipairs(glyph) do
			for k = 1, #stroke - 3, 2 do
				local x1, y1 = cursor + stroke[k], stroke[k + 1]
				local x2, y2 = cursor + stroke[k + 2], stroke[k + 3]
				local count = math.max(1, math.ceil(math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) / 1.6))
				for s = 1, count do
					local a, b = (s - 1) / count, s / count
					table.insert(pieces, {
						x1 = x1 + (x2 - x1) * a, y1 = y1 + (y2 - y1) * a,
						x2 = x1 + (x2 - x1) * b, y2 = y1 + (y2 - y1) * b,
					})
				end
			end
		end
		cursor = cursor + glyph.w + 1.5
	else
		cursor = cursor + 3
	end
end

local textWidth = cursor - 1.5
local unit = math.min(vw * 0.85 / textWidth, vh * 0.25 / 13)
local thickness = math.max(3, unit * 0.7)

local function newLine(zIndex)
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BorderSizePixel = 0
	line.BackgroundTransparency = 1
	line.ZIndex = zIndex
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = line
	line.Parent = background
	return line
end

local function setLine(line, x1, y1, x2, y2, th)
	local dx, dy = x2 - x1, y2 - y1
	line.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
	line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + th, th)
	line.Rotation = math.deg(math.atan2(dy, dx))
end

for _, piece in ipairs(pieces) do
	piece.back = newLine(2)
	piece.front = newLine(3)
end

local comet = newLine(5)
comet.BackgroundColor3 = Color3.new(1, 1, 1)

local glow = Instance.new("UIStroke")
glow.Color = Color3.fromRGB(0, 220, 255)
glow.Thickness = 5
glow.Transparency = 0.4
glow.Parent = comet

local function moveComet(x, y)
	setLine(comet, x, y, x, y, thickness * 2)
	comet.BackgroundTransparency = 0
end

local function project(x, y, depth, angle, zoom)
	local px = (x - textWidth / 2) * unit * zoom
	local py = (y - 6.5) * unit * zoom
	local rx = px * math.cos(angle) - depth * math.sin(angle)
	local rz = px * math.sin(angle) + depth * math.cos(angle)
	local distance = textWidth * unit * 1.5
	local f = distance / (distance + rz)
	return cx + rx * f, cy + py * f
end

local function drawText(angle, zoom, getColor, alpha)
	for i, piece in ipairs(pieces) do
		local color = getColor(i)
		local ax, ay = project(piece.x1, piece.y1, 0, angle, zoom)
		local bx, by = project(piece.x2, piece.y2, 0, angle, zoom)
		setLine(piece.front, ax, ay, bx, by, thickness)
		piece.front.BackgroundColor3 = color
		piece.front.BackgroundTransparency = alpha

		ax, ay = project(piece.x1, piece.y1, unit * 2.5, angle, zoom)
		bx, by = project(piece.x2, piece.y2, unit * 2.5, angle, zoom)
		setLine(piece.back, ax, ay, bx, by, thickness)
		piece.back.BackgroundColor3 = color:Lerp(Color3.new(0, 0, 0), 0.5)
		piece.back.BackgroundTransparency = math.max(alpha, 0.55)
	end
end

local function animate(duration, update)
	local start = os.clock()
	local elapsed = 0
	while elapsed < duration do
		update(elapsed / duration, elapsed)
		RunService.RenderStepped:Wait()
		elapsed = os.clock() - start
	end
	update(1, duration)
end

local function chase(t)
	return function(i)
		local step = math.floor(i - t * 90) % 100
		return Color3.fromHSV(step / 100, 1, 1)
	end
end

local sound
if AUDIO_ID ~= 0 then
	sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://" .. AUDIO_ID
	sound.Volume = 1
	sound.Parent = SoundService
	sound:Play()
end

local startRadius = math.sqrt(cx * cx + cy * cy)
local startAngle = math.atan2(-cy, -cx)
local lastX, lastY = 0, 0

animate(2, function(p, t)
	local radius = startRadius * (1 - p) ^ 2
	local angle = startAngle + p * math.pi * 6
	local squash = 1 - (1 - math.min(vh / vw, 1)) * math.min(p * 6, 1)
	local x = cx + math.cos(angle) * radius
	local y = cy + math.sin(angle) * radius * squash

	local trail = newLine(4)
	setLine(trail, lastX, lastY, x, y, thickness * 1.5)
	trail.BackgroundColor3 = Color3.fromHSV((t * 0.5) % 1, 0.6, 1)
	trail.BackgroundTransparency = 0.35
	TweenService:Create(trail, TweenInfo.new(1), {BackgroundTransparency = 1}):Play()
	Debris:AddItem(trail, 1)

	moveComet(x, y)
	lastX, lastY = x, y
end)

local written = 0

animate(2.5, function(p)
	local target = math.floor(p * #pieces)
	while written < target do
		written = written + 1
		local piece = pieces[written]
		local ax, ay = project(piece.x1, piece.y1, 0, 0, 1)
		local bx, by = project(piece.x2, piece.y2, 0, 0, 1)
		setLine(piece.front, ax, ay, bx, by, thickness)
		piece.front.BackgroundColor3 = Color3.fromRGB(150, 230, 255)
		piece.front.BackgroundTransparency = 0.6
		moveComet(bx, by)
	end
end)

comet:Destroy()

animate(3, function(p)
	local flicker = math.random() < 0.08 and 0.5 or 0.1
	drawText(p * math.pi * 6, 1, function()
		return Color3.fromRGB(0, 255, 255)
	end, flicker)
end)

animate(4, function(p, t)
	drawText(p * math.pi * 10, 1, chase(t), 0)
end)

animate(2, function(p, t)
	local zoom = 1 + math.sin(math.min(t / 0.5, 1) * math.pi) * 0.15
	local fade = math.clamp((t - 1.6) / 0.4, 0, 1)
	drawText(0, zoom, chase(t), fade)
	background.BackgroundTransparency = fade
	if sound then
		sound.Volume = 1 - fade
	end
end)

if sound then
	sound:Destroy()
end
gui:Destroy()