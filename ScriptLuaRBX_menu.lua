local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local guiParent = (gethui and gethui()) or CoreGui

local oldGui = guiParent:FindFirstChild("SimpleToggleMenu")
if oldGui then
	oldGui:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SimpleToggleMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = guiParent

local TITLE_H = 30
local expandedSize = UDim2.fromOffset(300, 300)
local minimizedSize = UDim2.fromOffset(300, TITLE_H)
local isMinimized = false

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = expandedSize
main.Position = UDim2.new(0.5, -150, 0.5, -150)
main.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Active = true
main.Parent = screenGui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 8)

local titleBar = Instance.new("Frame")
titleBar.Name = "TitleBar"
titleBar.Size = UDim2.new(1, 0, 0, TITLE_H)
titleBar.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
titleBar.BorderSizePixel = 0
titleBar.Parent = main
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 8)

local titleText = Instance.new("TextLabel")
titleText.Name = "Title"
titleText.Size = UDim2.new(1, -40, 1, 0)
titleText.Position = UDim2.fromOffset(10, 0)
titleText.BackgroundTransparency = 1
titleText.Text = "Menu"
titleText.TextColor3 = Color3.fromRGB(255, 255, 255)
titleText.TextSize = 16
titleText.Font = Enum.Font.GothamBold
titleText.TextXAlignment = Enum.TextXAlignment.Left
titleText.Parent = titleBar

local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Name = "Minimize"
minimizeBtn.Size = UDim2.fromOffset(26, 26)
minimizeBtn.Position = UDim2.new(1, -30, 0, 2)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(65, 65, 65)
minimizeBtn.BorderSizePixel = 0
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.TextSize = 20
minimizeBtn.Font = Enum.Font.GothamBold
minimizeBtn.Parent = titleBar
Instance.new("UICorner", minimizeBtn).CornerRadius = UDim.new(0, 6)

local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Size = UDim2.new(1, -20, 1, -TITLE_H - 10)
content.Position = UDim2.new(0, 10, 0, TITLE_H + 5)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 4
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local ON_COLOR = Color3.fromRGB(46, 160, 67)
local OFF_COLOR = Color3.fromRGB(170, 45, 45)
local toggleCount = 0

local function noop() end

local function createToggle(name, default, callback)
	local state = default
	toggleCount += 1

	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = UDim2.new(1, 0, 0, 34)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.LayoutOrder = toggleCount
	button.Parent = content
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

	local function refresh()
		button.Text = name .. ": " .. (state and "ON" or "OFF")
		button.BackgroundColor3 = state and ON_COLOR or OFF_COLOR
	end

	button.MouseButton1Click:Connect(function()
		state = not state
		refresh()
		callback(state)
	end)

	refresh()
	return button
end

local function createSection(text)
	toggleCount += 1

	local label = Instance.new("TextLabel")
	label.Name = "Section_" .. text
	label.Size = UDim2.new(1, 0, 0, 22)
	label.BackgroundTransparency = 1
	label.Text = "— " .. text .. " —"
	label.TextColor3 = Color3.fromRGB(200, 200, 200)
	label.TextSize = 14
	label.Font = Enum.Font.GothamBold
	label.LayoutOrder = toggleCount
	label.Parent = content
	return label
end

local function createButton(name, callback)
	toggleCount += 1

	local button = Instance.new("TextButton")
	button.Name = name
	button.Size = UDim2.new(1, 0, 0, 34)
	button.BorderSizePixel = 0
	button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.Text = name
	button.LayoutOrder = toggleCount
	button.Parent = content
	Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)

	button.MouseButton1Click:Connect(callback)
	return button
end

local function createInput(name, default, callback)
	toggleCount += 1

	local row = Instance.new("Frame")
	row.Name = name
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	row.BorderSizePixel = 0
	row.LayoutOrder = toggleCount
	row.Parent = content
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, -8, 1, 0)
	label.Position = UDim2.fromOffset(8, 0)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextSize = 13
	label.Font = Enum.Font.GothamBold
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = row

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.4, -8, 0, 24)
	box.Position = UDim2.new(0.6, 0, 0.5, -12)
	box.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
	box.BorderSizePixel = 0
	box.Text = tostring(default)
	box.TextColor3 = Color3.fromRGB(255, 255, 255)
	box.TextSize = 13
	box.Font = Enum.Font.Gotham
	box.ClearTextOnFocus = false
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 4)

	box.FocusLost:Connect(function()
		local value = tonumber(box.Text)
		if value then
			callback(value)
		else
			box.Text = tostring(default)
		end
	end)
	return box
end

createSection("Main")
createButton("Teleport To Raft", noop)
createButton("Teleport To Closest Item", noop)
createButton("Teleport To Closest Crate", noop)
createButton("Teleport To Closest Gift", noop)
createButton("Teleport To Closest Shark", noop)
createSection("Auto Farm")
createToggle("Auto Farm Items", false, noop)
createInput("Item Delay", 1.5, noop)
createToggle("Auto Farm Crates", false, noop)
createInput("Crate Delay", 2, noop)
createToggle("Auto Farm Gifts", false, noop)
createInput("Gift Delay", 3, noop)
createToggle("Auto Kill Sharks", false, noop)
createButton("Refresh Lists & ESP", noop)
createSection("ESP")
createToggle("Item ESP", false, noop)
createToggle("Crate ESP", false, noop)
createToggle("Gift ESP", false, noop)
createToggle("Raft ESP", false, noop)
createToggle("Shark ESP", false, noop)
createSection("Player")
createInput("Walk Speed", 16, noop)
createInput("Jump Power", 50, noop)
createInput("Fly Speed", 50, noop)
createInput("Kill Aura Range", 50, noop)
createToggle("Fly", false, noop)
createToggle("Noclip", false, noop)
createToggle("Infinite Jump", false, noop)
createToggle("Godmode", false, noop)
createToggle("No Shark Damage", false, noop)
createToggle("Kill Aura", false, noop)
createToggle("Infinite Resources", false, noop)
createButton("Kill All Sharks", noop)
createSection("Misc")
createButton("Rejoin Server", noop)
createButton("Server Hop", noop)
createToggle("Fullbright", false, noop)

minimizeBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	content.Visible = not isMinimized
	main.Size = isMinimized and minimizedSize or expandedSize
	minimizeBtn.Text = isMinimized and "+" or "-"
end)

local dragging = false
local dragStart
local startPos

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = main.Position
		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)
