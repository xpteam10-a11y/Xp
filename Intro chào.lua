local AUDIO_ID = 0

local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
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
background.BackgroundColor3 = Color3.new(1, 1, 1)
background.BorderSizePixel = 0
background.Parent = gui

local gradient = Instance.new("UIGradient")
gradient.Rotation = 90
gradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(2, 2, 8)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(14, 10, 36)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(2, 2, 8)),
})
gradient.Parent = background

RunService.RenderStepped:Wait()

local vw, vh = background.AbsoluteSize.X, background.AbsoluteSize.Y
local cx, cy = vw / 2, vh / 2

local function arc(x, y, rx, ry, from, to)
	local points = {}
	local steps = math.ceil(math.abs(to - from) / 20)
	for i = 0, steps do
		local a = math.rad(from + (to - from) * i / steps)
		table.insert(points, {x + math.cos(a) * rx, y + math.sin(a) * ry})
	end
	return points
end

local function path(...)
	local points = {}
	for _, part in ipairs({...}) do
		if type(part[1]) == "table" then
			for _, point in ipairs(part) do
				table.insert(points, point)
			end
		else
			table.insert(points, part)
		end
	end
	return points
end

local glyphs = {
	X = {w = 7, path({0,0}, {7,10}), path({7,0}, {0,10})},
	p = {w = 5.6, path({0,4}, {0,14}), arc(2.8, 7, 2.8, 3, 180, 540)},
	T = {w = 7, path({0,0}, {7,0}), path({3.5,0}, {3.5,10})},
	e = {w = 6, path({0,7}, arc(3, 7, 3, 3, 0, -320))},
	a = {w = 5.6, arc(2.8, 7, 2.8, 3, 0, 360), path({5.6,4}, {5.6,10})},
	m = {w = 8, path({0,4}, {0,10}), path(arc(2, 6, 2, 2, 180, 360), {4,10}), path(arc(6, 6, 2, 2, 180, 360), {8,10})},
	V = {w = 7, path({0,0}, {3.5,10}, {7,0})},
	i = {w = 0, path({0,4}, {0,10}), path({0,1.3}, {0,1.5})},
}

local pieces = {}
local cursor = 0
local text = "Xp Team Vip"

for c = 1, #text do
	local glyph = glyphs[text:sub(c, c)]
	if glyph then
		for _, stroke in ipairs(glyph) do
			for k = 1, #stroke - 1 do
				local x1, y1 = cursor + stroke[k][1], stroke[k][2]
				local x2, y2 = cursor + stroke[k + 1][1], stroke[k + 1][2]
				local count = math.max(1, math.ceil(math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) / 1.8))
				for s = 1, count do
					local a, b = (s - 1) / count, s / count
					table.insert(pieces, {
						x1 = x1 + (x2 - x1) * a, y1 = y1 + (y2 - y1) * a,
						x2 = x1 + (x2 - x1) * b, y2 = y1 + (y2 - y1) * b,
					})
				end
			end
		end
		cursor = cursor + glyph.w + 2.2
	else
		cursor = cursor + 3
	end
end

local textWidth = cursor - 2.2
local unit = math.min(vw * 0.85 / textWidth, vh * 0.3 / 14)
local thickness = math.max(3, unit * 0.9)

local function newLayer(className, zIndex, alpha)
	local layer = Instance.new(className)
	layer.Size = UDim2.fromScale(1, 1)
	layer.BackgroundTransparency = 1
	layer.ZIndex = zIndex
	if className == "CanvasGroup" then
		layer.GroupTransparency = alpha
	end
	layer.Parent = gui
	return layer
end

local backLayer = newLayer("Frame", 2)
local midLayer = newLayer("Frame", 3)
local outerGlow = newLayer("CanvasGroup", 4, 0.86)
local innerGlow = newLayer("CanvasGroup", 5, 0.65)
local frontLayer = newLayer("Frame", 6)
local cometLayer = newLayer("Frame", 7)

local function newLine(container)
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.BorderSizePixel = 0
	line.BackgroundTransparency = 1
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = line
	line.Parent = container
	return line
end

local function setLine(line, x1, y1, x2, y2, th, color, alpha)
	local dx, dy = x2 - x1, y2 - y1
	line.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
	line.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + th, th)
	line.Rotation = math.deg(math.atan2(dy, dx))
	line.BackgroundColor3 = color
	line.BackgroundTransparency = alpha
end

for _, piece in ipairs(pieces) do
	piece.back = newLine(backLayer)
	piece.mid = newLine(midLayer)
	piece.outer = newLine(outerGlow)
	piece.inner = newLine(innerGlow)
	piece.front = newLine(frontLayer)
end

local function project(x, y, depth, angle, zoom)
	local px = (x - textWidth / 2) * unit * zoom
	local py = (y - 7) * unit * zoom
	local rx = px * math.cos(angle) - depth * math.sin(angle)
	local rz = px * math.sin(angle) + depth * math.cos(angle)
	local distance = textWidth * unit * 1.4
	local f = distance / (distance + rz)
	return cx + rx * f, cy + py * f, f
end

local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)

local function drawPiece(line, piece, depth, angle, zoom, width, color, alpha)
	local ax, ay, af = project(piece.x1, piece.y1, depth, angle, zoom)
	local bx, by, bf = project(piece.x2, piece.y2, depth, angle, zoom)
	setLine(line, ax, ay, bx, by, width * zoom * (af + bf) / 2, color, alpha)
end

local function drawText(angle, zoom, getColor, alpha)
	local facing = math.cos(angle) >= 0
	frontLayer.ZIndex = facing and 6 or 2
	backLayer.ZIndex = facing and 2 or 6
	local depth = unit * 1.2

	for _, piece in ipairs(pieces) do
		local color = getColor(piece)
		drawPiece(piece.back, piece, depth, angle, zoom, thickness, color:Lerp(black, 0.65), alpha)
		drawPiece(piece.mid, piece, 0, angle, zoom, thickness, color:Lerp(black, 0.4), alpha)
		drawPiece(piece.outer, piece, -depth, angle, zoom, thickness * 3.4, color, alpha)
		drawPiece(piece.inner, piece, -depth, angle, zoom, thickness * 2, color, alpha)
		drawPiece(piece.front, piece, -depth, angle, zoom, thickness, color:Lerp(white, 0.35), alpha)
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

local function ease(p)
	return p * p * (3 - 2 * p)
end

local function chase(t)
	return function(piece)
		local hue = (piece.x1 / textWidth - t * 0.7) % 1
		return Color3.fromHSV(math.floor(hue * 100) / 100, 0.85, 1)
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

local function vortex(time)
	local p = math.clamp(time / 2, 0, 1)
	local radius = startRadius * (1 - p) ^ 1.6
	local angle = startAngle + p * math.pi * 6
	local squash = 1 - 0.45 * math.min(p * 5, 1)
	return cx + math.cos(angle) * radius, cy + math.sin(angle) * radius * squash
end

local tail = {}
for i = 1, 80 do
	tail[i] = {glow = newLine(innerGlow), core = newLine(cometLayer)}
end

animate(3, function(_, t)
	for i, part in ipairs(tail) do
		local age = (i - 1) / 80
		local ax, ay = vortex(t - age)
		local bx, by = vortex(t - age - 1 / 80)
		local color = Color3.fromHSV((0.52 + age * 0.35) % 1, 0.8, 1)
		local size = thickness * (1.6 - age * 1.4)
		local alpha = (t - age > 2) and 1 or age
		setLine(part.glow, ax, ay, bx, by, size * 3, color, alpha)
		setLine(part.core, ax, ay, bx, by, size, color:Lerp(white, 1 - age), alpha)
	end
end)

for _, part in ipairs(tail) do
	part.glow:Destroy()
	part.core:Destroy()
end

local pen = newLine(cometLayer)
local penGlow = newLine(innerGlow)
local penColor = Color3.fromRGB(80, 220, 255)

animate(2.5, function(p)
	local head = math.floor(p * (#pieces + 14))
	for i = 1, math.min(head, #pieces) do
		local piece = pieces[i]
		local heat = math.clamp(1 - (head - i) / 14, 0, 1)
		local color = penColor:Lerp(white, heat)
		drawPiece(piece.front, piece, 0, 0, 1, thickness, color, 0.6 * (1 - heat))
		drawPiece(piece.inner, piece, 0, 0, 1, thickness * 2.4, penColor, 0.6 * (1 - heat))
	end
	if head >= 1 and head <= #pieces then
		local x, y = project(pieces[head].x2, pieces[head].y2, 0, 0, 1)
		setLine(pen, x, y, x, y, thickness * 2.2, white, 0)
		setLine(penGlow, x, y, x, y, thickness * 6, penColor, 0)
	else
		pen.BackgroundTransparency = 1
		penGlow.BackgroundTransparency = 1
	end
end)

pen:Destroy()
penGlow:Destroy()

animate(3, function(p, t)
	local scan = (t * 1.5 % 1) * 14
	local flicker = math.random() < 0.05 and 0.35 or 0
	drawText(ease(p) * math.pi * 6, 1, function(piece)
		local light = math.clamp(1 - math.abs(piece.y1 - scan) / 2.5, 0, 1)
		return Color3.fromRGB(0, 190, 255):Lerp(white, light)
	end, flicker)
end)

animate(4, function(p, t)
	drawText(ease(p) * math.pi * 10, 1, chase(t), 0)
end)

animate(2, function(_, t)
	local zoom = 1 + math.sin(math.min(t / 0.5, 1) * math.pi) * 0.12
	local fade = math.clamp((t - 1.5) / 0.5, 0, 1)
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