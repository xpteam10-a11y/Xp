local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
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

local WalkSpeedValue = 16
local JumpPowerValue = 50
local FlySpeedValue = 50
local KillAuraRange = 50
local ItemDelay = 1.5
local CrateDelay = 2
local GiftDelay = 3

local AutoItemFarm = false
local AutoCrateFarm = false
local AutoGiftFarm = false
local AutoKillSharks = false

local ItemESP = false
local CrateESP = false
local GiftESP = false
local RaftESP = false
local SharkESP = false

local Godmode = false
local KillAura = false
local InfJump = false
local NoSharkDamage = false
local InfResources = false
local GodModeAura = false
local flying = false
local noclipping = false
local clipConn
local espConn

local function getCharacter()
	return player.Character or player.CharacterAdded:Wait()
end

local function getHRP()
	local char = player.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function teleportToInstance(inst)
	if not inst or not inst.Parent then return end
	local character = getCharacter()
	local offset = CFrame.new(0, 5, 0)
	if inst:IsA("Model") then
		character:PivotTo(inst:GetPivot() * offset)
	elseif inst:IsA("BasePart") then
		character:PivotTo(inst.CFrame * offset)
	end
end

local function getRaft()
	return workspace:FindFirstChild("_Raft")
end

local function teleportToRaft()
	local raft = getRaft()
	if raft then
		teleportToInstance(raft)
	end
end

local function getCarryables()
	local list = {}
	local folder = workspace:FindFirstChild("_Carryables")
	if folder then
		for _, m in ipairs(folder:GetChildren()) do
			if m:IsA("Model") then
				table.insert(list, m)
			end
		end
	end
	return list
end

local function getCrates()
	local list = {}
	local folder = workspace:FindFirstChild("_Crates")
	if folder then
		for _, inst in ipairs(folder:GetChildren()) do
			if inst:IsA("Model") or inst:IsA("BasePart") then
				table.insert(list, inst)
			end
		end
	end
	return list
end

local function getGifts()
	local list = {}
	local debris = workspace:FindFirstChild("_Debris")
	local islands = debris and debris:FindFirstChild("Islands")
	if islands then
		for _, gift in ipairs(islands:GetDescendants()) do
			if gift:IsA("Model") and gift.Name:match("^Gift") then
				table.insert(list, gift)
			end
		end
	end
	return list
end

local function getSharks()
	local list = {}
	local folder = workspace:FindFirstChild("_Sharks")
	if folder then
		for _, s in ipairs(folder:GetChildren()) do
			if s:IsA("Model") then
				table.insert(list, s)
			end
		end
	end
	return list
end

local function getPivotPos(inst)
	if inst:IsA("BasePart") then
		return inst.Position
	end
	return inst:GetPivot().Position
end

local function findClosest(list)
	local hrp = getHRP()
	if not hrp then return nil end
	local closest, minDist = nil, math.huge
	for _, inst in ipairs(list) do
		if inst.Parent then
			local dist = (hrp.Position - getPivotPos(inst)).Magnitude
			if dist < minDist then
				minDist = dist
				closest = inst
			end
		end
	end
	return closest
end

local function getClosestCarryable()
	return findClosest(getCarryables())
end

local function getClosestCrate()
	return findClosest(getCrates())
end

local function getClosestGift()
	return findClosest(getGifts())
end

local function getClosestShark()
	return findClosest(getSharks())
end

local espfolder = Instance.new("Folder")
espfolder.Name = "LuaRBX_ESP"
espfolder.Parent = CoreGui

local ITEM_COLOR = Color3.fromRGB(0, 255, 0)
local CRATE_COLOR = Color3.fromRGB(0, 162, 255)
local GIFT_COLOR = Color3.fromRGB(163, 53, 238)
local RAFT_COLOR = Color3.fromRGB(255, 255, 0)
local SHARK_COLOR = Color3.fromRGB(255, 0, 0)

local function getESPPart(inst)
	if inst:IsA("BasePart") then
		return inst
	end
	return inst.PrimaryPart or inst:FindFirstChildOfClass("BasePart")
end

local function addESP(name, part, color)
	local bb = Instance.new("BillboardGui")
	bb.Name = name
	bb.Adornee = part
	bb.Parent = espfolder
	bb.Size = UDim2.new(0, 200, 0, 50)
	bb.StudsOffset = Vector3.new(0, 3, 0)
	bb.AlwaysOnTop = true
	local tl = Instance.new("TextLabel", bb)
	tl.Name = "TextLabel"
	tl.BackgroundTransparency = 1
	tl.Size = UDim2.new(1, 0, 1, 0)
	tl.TextScaled = true
	tl.Font = Enum.Font.SourceSansBold
	tl.TextColor3 = color
	tl.TextStrokeTransparency = 0
	tl.TextStrokeColor3 = Color3.new(0, 0, 0)
	tl.Text = name .. "\n-- m"
end

local function addESPList(list, color, nameFn)
	for i, inst in ipairs(list) do
		local part = getESPPart(inst)
		if part and inst.Parent then
			addESP(nameFn(inst, i), part, color)
		end
	end
end

local function refreshESP()
	for _, child in ipairs(espfolder:GetChildren()) do
		child:Destroy()
	end

	if ItemESP then
		addESPList(getCarryables(), ITEM_COLOR, function(inst)
			return inst.Name
		end)
	end

	if CrateESP then
		addESPList(getCrates(), CRATE_COLOR, function(inst, i)
			return inst.Name .. " #" .. i
		end)
	end

	if GiftESP then
		addESPList(getGifts(), GIFT_COLOR, function(inst)
			return "Gift " .. inst.Name
		end)
	end

	if RaftESP then
		local raft = getRaft()
		if raft then
			addESPList({raft}, RAFT_COLOR, function()
				return "Raft"
			end)
		end
	end

	if SharkESP then
		addESPList(getSharks(), SHARK_COLOR, function(inst, i)
			return "Shark #" .. i
		end)
	end
end

local function startESPUpdate()
	if espConn then espConn:Disconnect() end
	espConn = RunService.Heartbeat:Connect(function()
		local hrp = getHRP()
		if not hrp then return end
		for i = #espfolder:GetChildren(), 1, -1 do
			local bb = espfolder:GetChildren()[i]
			if bb:IsA("BillboardGui") then
				if bb.Adornee and bb.Adornee.Parent then
					local tl = bb:FindFirstChild("TextLabel")
					if tl then
						local dist = (hrp.Position - bb.Adornee.Position).Magnitude
						tl.Text = bb.Name .. "\n" .. math.floor(dist) .. " m"
					end
				else
					bb:Destroy()
				end
			end
		end
	end)
end

startESPUpdate()

local function updatePlayerStats()
	local char = player.Character
	if char then
		local hum = char:FindFirstChild("Humanoid")
		if hum then
			hum.WalkSpeed = WalkSpeedValue
			hum.JumpPower = JumpPowerValue
		end
	end
end

player.CharacterAdded:Connect(updatePlayerStats)
if player.Character then
	updatePlayerStats()
end

local function toggleFly(state)
	flying = state
	if state then
		local char = getCharacter()
		local hrp = char:WaitForChild("HumanoidRootPart")
		local bg = Instance.new("BodyGyro")
		bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
		bg.P = 9e4
		bg.Parent = hrp
		local bv = Instance.new("BodyVelocity")
		bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
		bv.P = 9e4
		bv.Parent = hrp
		repeat
			task.wait()
			if not flying then break end
			local vel = Vector3.new(0, 0, 0)
			local dir = workspace.CurrentCamera.CFrame
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel = vel + (dir.LookVector) end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel = vel - (dir.LookVector) end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel = vel - (dir.RightVector) end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel = vel + (dir.RightVector) end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + (Vector3.new(0, 1, 0)) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - (Vector3.new(0, 1, 0)) end
			bv.Velocity = vel * FlySpeedValue
			bg.CFrame = dir
		until not flying or not hrp.Parent
		if bg then bg:Destroy() end
		if bv then bv:Destroy() end
	end
end

local function toggleNoclip(state)
	noclipping = state
	if clipConn then clipConn:Disconnect() end
	if state then
		clipConn = RunService.Stepped:Connect(function()
			local char = player.Character
			if char then
				for _, part in ipairs(char:GetDescendants()) do
					if part:IsA("BasePart") and part.CanCollide then
						part.CanCollide = false
					end
				end
			end
		end)
	end
end

UserInputService.JumpRequest:Connect(function()
	if InfJump then
		local char = player.Character
		local hum = char and char:FindFirstChild("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

local function killAllSharks()
	for _, shark in ipairs(getSharks()) do
		local hum = shark:FindFirstChildOfClass("Humanoid")
		if hum then
			hum.Health = 0
		end
	end
end

local function setFullbright(state)
	if state then
		Lighting.Brightness = 1
		Lighting.ClockTime = 12
		Lighting.FogEnd = 100000
		Lighting.GlobalShadows = false
	else
		Lighting.Brightness = 2
		Lighting.ClockTime = 0
		Lighting.FogEnd = 100
		Lighting.GlobalShadows = true
	end
end

local function serverHop()
	local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
	local serverId = servers.data[math.random(1, #servers.data)].id
	TeleportService:TeleportToPlaceInstance(game.PlaceId, serverId)
end

createSection("Main")
createButton("Teleport To Raft", teleportToRaft)
createButton("Teleport To Closest Item", function()
	teleportToInstance(getClosestCarryable())
end)
createButton("Teleport To Closest Crate", function()
	teleportToInstance(getClosestCrate())
end)
createButton("Teleport To Closest Gift", function()
	teleportToInstance(getClosestGift())
end)
createButton("Teleport To Closest Shark", function()
	teleportToInstance(getClosestShark())
end)

createSection("Auto Farm")
createToggle("Auto Farm Items", false, function(v)
	AutoItemFarm = v
end)
createInput("Item Delay", 1.5, function(v)
	ItemDelay = v
end)
createToggle("Auto Farm Crates", false, function(v)
	AutoCrateFarm = v
end)
createInput("Crate Delay", 2, function(v)
	CrateDelay = v
end)
createToggle("Auto Farm Gifts", false, function(v)
	AutoGiftFarm = v
end)
createInput("Gift Delay", 3, function(v)
	GiftDelay = v
end)
createToggle("Auto Kill Sharks", false, function(v)
	AutoKillSharks = v
end)
createButton("Refresh Lists & ESP", refreshESP)

createSection("ESP")
createToggle("Item ESP", false, function(v)
	ItemESP = v
	refreshESP()
end)
createToggle("Crate ESP", false, function(v)
	CrateESP = v
	refreshESP()
end)
createToggle("Gift ESP", false, function(v)
	GiftESP = v
	refreshESP()
end)
createToggle("Raft ESP", false, function(v)
	RaftESP = v
	refreshESP()
end)
createToggle("Shark ESP", false, function(v)
	SharkESP = v
	refreshESP()
end)

createSection("Player")
createInput("Walk Speed", 16, function(v)
	WalkSpeedValue = v
	updatePlayerStats()
end)
createInput("Jump Power", 50, function(v)
	JumpPowerValue = v
	updatePlayerStats()
end)
createInput("Fly Speed", 50, function(v)
	FlySpeedValue = v
end)
createInput("Kill Aura Range", 50, function(v)
	KillAuraRange = v
end)
createToggle("Fly", false, toggleFly)
createToggle("Noclip", false, toggleNoclip)
createToggle("Infinite Jump", false, function(v)
	InfJump = v
end)
createToggle("Godmode", false, function(v)
	Godmode = v
end)
createToggle("No Shark Damage", false, function(v)
	NoSharkDamage = v
end)
createToggle("Kill Aura", false, function(v)
	KillAura = v
end)
createToggle("God Mode Aura", false, function(v)
	GodModeAura = v
end)
createToggle("Infinite Resources", false, function(v)
	InfResources = v
end)
createButton("Kill All Sharks", killAllSharks)

createSection("Misc")
createButton("Rejoin Server", function()
	TeleportService:Teleport(game.PlaceId, player)
end)
createButton("Server Hop", serverHop)
createToggle("Fullbright", false, setFullbright)

spawn(function()
	while task.wait(0.1) do
		if Godmode then
			local char = player.Character
			local hum = char and char:FindFirstChild("Humanoid")
			if hum then
				hum.Health = hum.MaxHealth
			end
		end
		if KillAura then
			local hrp = getHRP()
			if hrp then
				for _, shark in ipairs(getSharks()) do
					if shark.Parent then
						local dist = (hrp.Position - getPivotPos(shark)).Magnitude
						if dist <= KillAuraRange then
							local hum = shark:FindFirstChild("Humanoid")
							if hum then
								hum.Health = 0
							end
						end
					end
				end
			end
		end
		if AutoKillSharks then
			killAllSharks()
		end
	end
end)

spawn(function()
	while true do
		task.wait(ItemDelay)
		if AutoItemFarm then
			local target = getClosestCarryable()
			if target then
				teleportToInstance(target)
				task.wait(0.5)
				teleportToRaft()
			end
		end
	end
end)

spawn(function()
	while true do
		task.wait(CrateDelay)
		if AutoCrateFarm then
			local target = getClosestCrate()
			if target then
				teleportToInstance(target)
				task.wait(0.5)
				teleportToRaft()
			end
		end
	end
end)

spawn(function()
	while true do
		task.wait(GiftDelay)
		if AutoGiftFarm then
			local target = getClosestGift()
			if target then
				teleportToInstance(target)
				task.wait(0.5)
				teleportToRaft()
			end
		end
	end
end)

spawn(function()
	while task.wait(0.1) do
		if GodModeAura then
			pcall(function()
				local char = player.Character
				local tool = char and char:FindFirstChildWhichIsA("Tool")
				for _, obj in ipairs(workspace:GetDescendants()) do
					if obj:IsA("Model") and obj ~= char and obj:FindFirstChild("Humanoid") and obj.Humanoid.Health > 0 then
						local enemyHrp = obj:FindFirstChild("HumanoidRootPart")
						if enemyHrp then
							enemyHrp.Size = Vector3.new(150, 150, 150)
							enemyHrp.CanCollide = false
							if tool and char:GetPivot().Position and (char:GetPivot().Position - enemyHrp.Position).Magnitude <= 160 then
								tool:Activate()
							end
						end
					end
				end
			end)
		end
	end
end)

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
