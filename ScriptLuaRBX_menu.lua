-- ===================== Copy key site to clipboard =====================
pcall(function()
	if setclipboard then
		setclipboard('https://t.me/Lua_Rbx')
	end
end)

-- ===================== Services =====================
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")

local function getCharacter()
	return player.Character or player.CharacterAdded:Wait()
end

-- ===================== HARD TELEPORT =====================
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

local function teleportToRaft()
	local raft = workspace:FindFirstChild("_Raft")
	if raft then
		teleportToInstance(raft)
	end
end

-- ===================== CLOSEST FUNCTIONS =====================
local function getClosestCarryable()
	local char = getCharacter()
	if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
	local hrp = char.HumanoidRootPart
	local closest, minDist = nil, math.huge
	local carryables = workspace:FindFirstChild("_Carryables")
	if carryables then
		for _, model in ipairs(carryables:GetChildren()) do
			if model:IsA("Model") and model.Parent then
				local pos = model:GetPivot().Position
				local dist = (hrp.Position - pos).Magnitude
				if dist < minDist then
					minDist = dist
					closest = model
				end
			end
		end
	end
	return closest
end

local function getClosestCrate()
	local char = getCharacter()
	if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
	local hrp = char.HumanoidRootPart
	local closest, minDist = nil, math.huge
	local crates = workspace:FindFirstChild("_Crates")
	if crates then
		for _, inst in ipairs(crates:GetChildren()) do
			if inst.Parent then
				local pos
				if inst:IsA("BasePart") then
					pos = inst.Position
				else
					pos = inst:GetPivot().Position
				end
				local dist = (hrp.Position - pos).Magnitude
				if dist < minDist then
					minDist = dist
					closest = inst
				end
			end
		end
	end
	return closest
end

local function getClosestGift()
	local char = getCharacter()
	if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
	local hrp = char.HumanoidRootPart
	local closest, minDist = nil, math.huge
	local debris = workspace:FindFirstChild("_Debris")
	if debris then
		local islands = debris:FindFirstChild("Islands")
		if islands then
			for _, gift in ipairs(islands:GetDescendants()) do
				if gift:IsA("Model") and gift.Name:match("^Gift") and gift.Parent then
					local pos = gift:GetPivot().Position
					local dist = (hrp.Position - pos).Magnitude
					if dist < minDist then
						minDist = dist
						closest = gift
					end
				end
			end
		end
	end
	return closest
end

local function getClosestShark()
	local char = getCharacter()
	if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
	local hrp = char.HumanoidRootPart
	local closest, minDist = nil, math.huge
	local sharksf = workspace:FindFirstChild("_Sharks")
	if sharksf then
		for _, shark in ipairs(sharksf:GetChildren()) do
			if shark:IsA("Model") and shark.Parent then
				local pos = shark:GetPivot().Position
				local dist = (hrp.Position - pos).Magnitude
				if dist < minDist then
					minDist = dist
					closest = shark
				end
			end
		end
	end
	return closest
end

-- ===================== DATA for DROPDOWNS =====================
local CarryableNames = {}
local CrateMap = {}
local CrateNames = {}
local GiftMap = {}
local GiftNames = {}

local function refreshLists()
	table.clear(CarryableNames)
	table.clear(CrateMap)
	table.clear(CrateNames)
	table.clear(GiftMap)
	table.clear(GiftNames)

	-- Carryables
	local carryables = workspace:FindFirstChild("_Carryables")
	if carryables then
		local seen = {}
		for _, model in ipairs(carryables:GetChildren()) do
			if model:IsA("Model") and not seen[model.Name] then
				seen[model.Name] = true
				table.insert(CarryableNames, model.Name)
			end
		end
	end
	table.sort(CarryableNames)
	if #CarryableNames == 0 then
		table.insert(CarryableNames, "No Items Available")
	end

	-- Crates
	local crates = workspace:FindFirstChild("_Crates")
	if crates then
		for i, inst in ipairs(crates:GetChildren()) do
			if (inst:IsA("Model") or inst:IsA("BasePart")) and inst.Parent then
				local label = inst.Name .. " [" .. i .. "]"
				CrateMap[label] = inst
				table.insert(CrateNames, label)
			end
		end
	end
	if #CrateNames == 0 then
		table.insert(CrateNames, "No Crates Available")
	end

	-- Gifts
	local debris = workspace:FindFirstChild("_Debris")
	local islands = debris and debris:FindFirstChild("Islands")
	if islands then
		for _, island in ipairs(islands:GetChildren()) do
			for _, place in ipairs(island:GetChildren()) do
				local special = place:FindFirstChild("SpecialSpawns")
				if special then
					for _, gift in ipairs(special:GetChildren()) do
						if gift:IsA("Model") and gift.Name:match("^Gift") then
							local label = island.Name .. " | " .. place.Name .. " | " .. gift.Name
							GiftMap[label] = gift
							table.insert(GiftNames, label)
						end
					end
				end
			end
		end
	end
	if #GiftNames == 0 then
		table.insert(GiftNames, "No Gifts Available")
	end
end

refreshLists()

local function findCarryableByName(name)
	if name == "No Items Available" then return nil end
	local carryables = workspace:FindFirstChild("_Carryables")
	if carryables then
		for _, model in ipairs(carryables:GetChildren()) do
			if model:IsA("Model") and model.Name == name and model.Parent then
				return model
			end
		end
	end
	return nil
end

-- ===================== ESP =====================
local espfolder = Instance.new("Folder")
espfolder.Name = "LuaRBX_ESP"
espfolder.Parent = game:GetService("CoreGui")

local ItemESP = false
local CrateESP = false
local GiftESP = false
local RaftESP = false
local SharkESP = false

local espConn
local function startESPUpdate()
	if espConn then espConn:Disconnect() end
	espConn = RunService.Heartbeat:Connect(function()
		local char = player.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then return end
		local hrp = char.HumanoidRootPart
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

local function refreshESP()
	for _, child in ipairs(espfolder:GetChildren()) do
		child:Destroy()
	end

	-- Items Green
	if ItemESP then
		local carryables = workspace:FindFirstChild("_Carryables")
		if carryables then
			for _, model in ipairs(carryables:GetChildren()) do
				if model:IsA("Model") and model.Parent then
					local part = model.PrimaryPart or model:FindFirstChildOfClass("BasePart")
					if part then
						local bb = Instance.new("BillboardGui")
						bb.Name = model.Name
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
						tl.TextColor3 = Color3.fromRGB(0, 255, 0)
						tl.TextStrokeTransparency = 0
						tl.TextStrokeColor3 = Color3.new(0, 0, 0)
						tl.Text = bb.Name .. "\n-- m"
					end
				end
			end
		end
	end

	-- Crates Blue
	if CrateESP then
		local crates = workspace:FindFirstChild("_Crates")
		if crates then
			for i, inst in ipairs(crates:GetChildren()) do
				if inst.Parent then
					local part = inst:IsA("BasePart") and inst or (inst.PrimaryPart or inst:FindFirstChildOfClass("BasePart"))
					if part then
						local bb = Instance.new("BillboardGui")
						bb.Name = inst.Name .. " #" .. i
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
						tl.TextColor3 = Color3.fromRGB(0, 162, 255)
						tl.TextStrokeTransparency = 0
						tl.TextStrokeColor3 = Color3.new(0, 0, 0)
						tl.Text = bb.Name .. "\n-- m"
					end
				end
			end
		end
	end

	-- Gifts Purple
	if GiftESP then
		local debris = workspace:FindFirstChild("_Debris")
		local islands = debris and debris:FindFirstChild("Islands")
		if islands then
			for _, gift in ipairs(islands:GetDescendants()) do
				if gift:IsA("Model") and gift.Name:match("^Gift") and gift.Parent then
					local part = gift.PrimaryPart or gift:FindFirstChildOfClass("BasePart")
					if part then
						local bb = Instance.new("BillboardGui")
						bb.Name = "Gift " .. gift.Name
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
						tl.TextColor3 = Color3.fromRGB(163, 53, 238)
						tl.TextStrokeTransparency = 0
						tl.TextStrokeColor3 = Color3.new(0, 0, 0)
						tl.Text = bb.Name .. "\n-- m"
					end
				end
			end
		end
	end

	-- Raft Yellow
	if RaftESP then
		local raft = workspace:FindFirstChild("_Raft")
		if raft then
			local part = raft:IsA("BasePart") and raft or (raft.PrimaryPart or raft:FindFirstChildOfClass("BasePart"))
			if part then
				local bb = Instance.new("BillboardGui")
				bb.Name = "Raft"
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
				tl.TextColor3 = Color3.fromRGB(255, 255, 0)
				tl.TextStrokeTransparency = 0
				tl.TextStrokeColor3 = Color3.new(0, 0, 0)
				tl.Text = bb.Name .. "\n-- m"
			end
		end
	end

	-- Sharks Red
	if SharkESP then
		local sharksf = workspace:FindFirstChild("_Sharks")
		if sharksf then
			for i, shark in ipairs(sharksf:GetChildren()) do
				if shark:IsA("Model") and shark.Parent then
					local part = shark.PrimaryPart or shark:FindFirstChildOfClass("BasePart")
					if part then
						local bb = Instance.new("BillboardGui")
						bb.Name = "Shark #" .. i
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
						tl.TextColor3 = Color3.fromRGB(255, 0, 0)
						tl.TextStrokeTransparency = 0
						tl.TextStrokeColor3 = Color3.new(0, 0, 0)
						tl.Text = bb.Name .. "\n-- m"
					end
				end
			end
		end
	end
end

startESPUpdate()

-- ===================== PLAYER HACKS =====================
local WalkSpeedValue = 16
local JumpPowerValue = 50
local FlySpeedValue = 50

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

local flying = false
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
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel = vel + (Vector3.new(0,1,0)) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel = vel - (Vector3.new(0,1,0)) end
			bv.Velocity = vel * FlySpeedValue
			bg.CFrame = dir
		until not flying or not hrp.Parent
		if bg then bg:Destroy() end
		if bv then bv:Destroy() end
	end
end

local noclipping = false
local clipConn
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

local Godmode = false
local KillAura = false
local KillAuraRange = 50
local InfJump = false
local NoSharkDamage = false
local InfResources = false -- Placeholder, may not work if server-sided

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
	local sharksf = workspace:FindFirstChild("_Sharks")
	if sharksf then
		for _, shark in ipairs(sharksf:GetChildren()) do
			local hum = shark:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.Health = 0
			end
		end
	end
end

-- ===================== UI FRAMEWORK =====================
local UIParent = player:WaitForChild("PlayerGui")
pcall(function()
	UIParent = (gethui and gethui()) or game:GetService("CoreGui")
end)

local MENU_WIDTH = 300
local MENU_HEIGHT = 380
local TITLE_HEIGHT = 36

local function newButton(parent, text, color)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 30)
	button.BackgroundColor3 = color or Color3.fromRGB(55, 55, 65)
	button.BorderSizePixel = 0
	button.Text = text or ""
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamSemibold
	button.TextSize = 14
	button.AutoButtonColor = true
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Parent = parent
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = button
	return button
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LuaRBX_Menu"
ScreenGui.ResetOnSpawn = false
ScreenGui.DisplayOrder = 999
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, MENU_WIDTH, 0, MENU_HEIGHT)
MainFrame.Position = UDim2.new(0.5, -MENU_WIDTH / 2, 0.5, -MENU_HEIGHT / 2)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 8)
MainCorner.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, TITLE_HEIGHT)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 8)
TitleCorner.Parent = TitleBar

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -50, 1, 0)
TitleLabel.Position = UDim2.new(0, 10, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Auto Farm | LuaRBX"
TitleLabel.TextColor3 = Color3.new(1, 1, 1)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextSize = 15
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local MinimizeButton = newButton(TitleBar, "-", Color3.fromRGB(70, 70, 80))
MinimizeButton.Size = UDim2.new(0, 28, 0, 28)
MinimizeButton.Position = UDim2.new(1, -34, 0, 4)

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 1, -TITLE_HEIGHT)
Content.Position = UDim2.new(0, 0, 0, TITLE_HEIGHT)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -12, 0, 30)
TabBar.Position = UDim2.new(0, 6, 0, 4)
TabBar.BackgroundTransparency = 1
TabBar.Parent = Content

local minimized = false
MinimizeButton.MouseButton1Click:Connect(function()
	minimized = not minimized
	Content.Visible = not minimized
	MainFrame.Size = minimized and UDim2.new(0, MENU_WIDTH, 0, TITLE_HEIGHT) or UDim2.new(0, MENU_WIDTH, 0, MENU_HEIGHT)
	MinimizeButton.Text = minimized and "+" or "-"
end)

local OpenButton = newButton(ScreenGui, "LuaRBX", Color3.fromRGB(40, 40, 50))
OpenButton.Size = UDim2.new(0, 80, 0, 30)
OpenButton.Position = UDim2.new(0, 10, 0, 120)
OpenButton.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.K then
		MainFrame.Visible = not MainFrame.Visible
	end
end)

local Rayfield = {}
function Rayfield:Notify(opts)
	local note = Instance.new("TextLabel")
	note.Size = UDim2.new(0, 260, 0, 34)
	note.Position = UDim2.new(0.5, -130, 1, -60)
	note.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
	note.TextColor3 = Color3.new(1, 1, 1)
	note.Font = Enum.Font.Gotham
	note.TextSize = 14
	note.TextWrapped = true
	note.Text = tostring(opts.Title or "") .. ": " .. tostring(opts.Content or "")
	note.Parent = ScreenGui
	local noteCorner = Instance.new("UICorner")
	noteCorner.CornerRadius = UDim.new(0, 6)
	noteCorner.Parent = note
	task.delay(opts.Duration or 2, function()
		note:Destroy()
	end)
end

local TabMeta = {}
TabMeta.__index = TabMeta

local function placeElement(tab, element)
	tab.Order = tab.Order + 1
	element.LayoutOrder = tab.Order
	element.Parent = tab.Page
	return element
end

function TabMeta:CreateSection(text)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 24)
	label.BackgroundTransparency = 1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(120, 180, 255)
	label.Font = Enum.Font.GothamBold
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	return placeElement(self, label)
end

function TabMeta:CreateButton(opts)
	local button = newButton(nil, opts.Name)
	button.MouseButton1Click:Connect(function()
		if opts.Callback then opts.Callback() end
	end)
	return placeElement(self, button)
end

function TabMeta:CreateToggle(opts)
	local state = opts.CurrentValue == true
	local button = newButton(nil, "")
	local function render()
		button.Text = opts.Name .. ": " .. (state and "ON" or "OFF")
		button.BackgroundColor3 = state and Color3.fromRGB(50, 150, 85) or Color3.fromRGB(70, 70, 80)
	end
	render()
	button.MouseButton1Click:Connect(function()
		state = not state
		render()
		if opts.Callback then opts.Callback(state) end
	end)
	return placeElement(self, button)
end

function TabMeta:CreateSlider(opts)
	local minValue, maxValue = opts.Range[1], opts.Range[2]
	local step = opts.Increment or 1
	local suffix = opts.Suffix or ""

	local function snap(v)
		return math.clamp(math.floor(v / step + 0.5) * step, minValue, maxValue)
	end

	local value = snap(opts.CurrentValue or minValue)

	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 30)
	row.BackgroundTransparency = 1

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -156, 1, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Parent = row

	local minusButton = newButton(row, "-")
	minusButton.Size = UDim2.new(0, 30, 0, 30)
	minusButton.Position = UDim2.new(1, -150, 0, 0)

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.new(0, 60, 0, 30)
	valueLabel.Position = UDim2.new(1, -116, 0, 0)
	valueLabel.BackgroundTransparency = 1
	valueLabel.TextColor3 = Color3.new(1, 1, 1)
	valueLabel.Font = Enum.Font.GothamSemibold
	valueLabel.TextSize = 14
	valueLabel.Parent = row

	local plusButton = newButton(row, "+")
	plusButton.Size = UDim2.new(0, 30, 0, 30)
	plusButton.Position = UDim2.new(1, -52, 0, 0)

	local function render()
		label.Text = opts.Name
		valueLabel.Text = string.format("%g", value) .. suffix
	end

	local function setValue(v)
		value = snap(v)
		render()
		if opts.Callback then opts.Callback(value) end
	end

	render()
	minusButton.MouseButton1Click:Connect(function()
		setValue(value - step)
	end)
	plusButton.MouseButton1Click:Connect(function()
		setValue(value + step)
	end)

	return placeElement(self, row)
end

function TabMeta:CreateDropdown(opts)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, 0, 0, 30)
	container.BackgroundTransparency = 1

	local header = newButton(container, "")
	header.Size = UDim2.new(1, 0, 0, 30)

	local list = Instance.new("ScrollingFrame")
	list.Size = UDim2.new(1, 0, 0, 120)
	list.Position = UDim2.new(0, 0, 0, 34)
	list.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 4
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.Visible = false
	list.Parent = container

	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 2)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	local selected = opts.CurrentOption and opts.CurrentOption[1] or nil
	local isOpen = false

	local function renderHeader()
		header.Text = opts.Name .. ": " .. tostring(selected or "-")
	end

	local function setOpen(v)
		isOpen = v
		list.Visible = v
		container.Size = v and UDim2.new(1, 0, 0, 156) or UDim2.new(1, 0, 0, 30)
	end

	header.MouseButton1Click:Connect(function()
		setOpen(not isOpen)
	end)

	local dropdown = {}

	function dropdown:Refresh(newOptions)
		for _, child in ipairs(list:GetChildren()) do
			if child:IsA("TextButton") then
				child:Destroy()
			end
		end
		local found = false
		for index, optionName in ipairs(newOptions) do
			if optionName == selected then found = true end
			local optionButton = newButton(list, optionName, Color3.fromRGB(55, 55, 65))
			optionButton.Size = UDim2.new(1, -6, 0, 26)
			optionButton.LayoutOrder = index
			optionButton.MouseButton1Click:Connect(function()
				selected = optionName
				renderHeader()
				setOpen(false)
				if opts.Callback then opts.Callback({optionName}) end
			end)
		end
		if not found then
			selected = newOptions[1]
		end
		renderHeader()
		if opts.Callback and selected then
			opts.Callback({selected})
		end
	end

	placeElement(self, container)
	dropdown:Refresh(opts.Options or {})
	return dropdown
end

local tabButtons = {}
local tabPages = {}

local function showTab(name)
	for tabName, page in pairs(tabPages) do
		page.Visible = (tabName == name)
	end
	for tabName, button in pairs(tabButtons) do
		button.BackgroundColor3 = (tabName == name) and Color3.fromRGB(70, 120, 220) or Color3.fromRGB(55, 55, 65)
	end
end

local function createTab(name, index)
	local button = newButton(TabBar, name)
	button.Size = UDim2.new(0.25, -4, 1, 0)
	button.Position = UDim2.new((index - 1) * 0.25, 2, 0, 0)

	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -12, 1, -48)
	page.Position = UDim2.new(0, 6, 0, 42)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.AutomaticCanvasSize = Enum.AutomaticSize.Y
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Visible = false
	page.Parent = Content

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = page

	local tab = setmetatable({Page = page, Order = 0}, TabMeta)
	tabButtons[name] = button
	tabPages[name] = page
	button.MouseButton1Click:Connect(function()
		showTab(name)
	end)
	return tab
end

-- ===================== UI ELEMENTS =====================
local MainTab = createTab("Main", 1)
local PlayerTab = createTab("Player", 2)
local ESPTab = createTab("ESP", 3)
local MiscTab = createTab("Misc", 4)
showTab("Main")

MainTab:CreateSection("Teleports")

local SelectedCarryable = nil
local CarryableDropdown = MainTab:CreateDropdown({
	Name = "Select Item",
	Options = CarryableNames,
	CurrentOption = {CarryableNames[1] or "No Items Available"},
	Callback = function(Option)
		SelectedCarryable = Option[1]
	end
})

MainTab:CreateButton({
	Name = "Teleport To Selected Item",
	Callback = function()
		if not SelectedCarryable or SelectedCarryable == "No Items Available" then return end
		local target = findCarryableByName(SelectedCarryable)
		if target then
			teleportToInstance(target)
		else
			Rayfield:Notify({Title = "Teleport", Content = "Item not found!", Duration = 2})
		end
	end
})

local SelectedCrate = nil
local CrateDropdown = MainTab:CreateDropdown({
	Name = "Select Crate",
	Options = CrateNames,
	CurrentOption = {CrateNames[1] or "No Crates Available"},
	Callback = function(Option)
		SelectedCrate = Option[1]
	end
})

MainTab:CreateButton({
	Name = "Teleport To Selected Crate",
	Callback = function()
		if not SelectedCrate or SelectedCrate == "No Crates Available" then return end
		local crate = CrateMap[SelectedCrate]
		if crate and crate.Parent then
			teleportToInstance(crate)
		else
			Rayfield:Notify({Title = "Teleport", Content = "Crate not found!", Duration = 2})
		end
	end
})

local SelectedGift = nil
local GiftDropdown = MainTab:CreateDropdown({
	Name = "Select Gift",
	Options = GiftNames,
	CurrentOption = {GiftNames[1] or "No Gifts Available"},
	Callback = function(Option)
		SelectedGift = Option[1]
	end
})

MainTab:CreateButton({
	Name = "Teleport To Selected Gift",
	Callback = function()
		if not SelectedGift or SelectedGift == "No Gifts Available" then return end
		local gift = GiftMap[SelectedGift]
		if gift and gift.Parent then
			teleportToInstance(gift)
		else
			Rayfield:Notify({Title = "Teleport", Content = "Gift not found!", Duration = 2})
		end
	end
})

MainTab:CreateButton({
	Name = "Teleport To Raft",
	Callback = teleportToRaft
})

MainTab:CreateButton({
	Name = "Teleport To Closest Item",
	Callback = function()
		local target = getClosestCarryable()
		if target then
			teleportToInstance(target)
		else
			Rayfield:Notify({Title = "Teleport", Content = "No items found!", Duration = 2})
		end
	end
})

MainTab:CreateButton({
	Name = "Teleport To Closest Crate",
	Callback = function()
		local target = getClosestCrate()
		if target then
			teleportToInstance(target)
		else
			Rayfield:Notify({Title = "Teleport", Content = "No crates found!", Duration = 2})
		end
	end
})

MainTab:CreateButton({
	Name = "Teleport To Closest Gift",
	Callback = function()
		local target = getClosestGift()
		if target then
			teleportToInstance(target)
		else
			Rayfield:Notify({Title = "Teleport", Content = "No gifts found!", Duration = 2})
		end
	end
})

MainTab:CreateButton({
	Name = "Teleport To Closest Shark",
	Callback = function()
		local shark = getClosestShark()
		if shark then
			teleportToInstance(shark)
		else
			Rayfield:Notify({Title = "Teleport", Content = "No sharks found!", Duration = 2})
		end
	end
})

MainTab:CreateSection("Auto Farm")

local AutoItemFarm = false
local ItemDelay = 1.5
MainTab:CreateToggle({
	Name = "Auto Farm Items",
	CurrentValue = false,
	Callback = function(state)
		AutoItemFarm = state
	end
})
MainTab:CreateSlider({
	Name = "Item Delay",
	Range = {0.1, 10},
	Increment = 0.1,
	Suffix = "s",
	CurrentValue = 1.5,
	Callback = function(v)
		ItemDelay = v
	end
})

local AutoCrateFarm = false
local CrateDelay = 2
MainTab:CreateToggle({
	Name = "Auto Farm Crates",
	CurrentValue = false,
	Callback = function(state)
		AutoCrateFarm = state
	end
})
MainTab:CreateSlider({
	Name = "Crate Delay",
	Range = {0.1, 10},
	Increment = 0.1,
	Suffix = "s",
	CurrentValue = 2,
	Callback = function(v)
		CrateDelay = v
	end
})

local AutoGiftFarm = false
local GiftDelay = 3
MainTab:CreateToggle({
	Name = "Auto Farm Gifts",
	CurrentValue = false,
	Callback = function(state)
		AutoGiftFarm = state
	end
})
MainTab:CreateSlider({
	Name = "Gift Delay",
	Range = {0.1, 10},
	Increment = 0.1,
	Suffix = "s",
	CurrentValue = 3,
	Callback = function(v)
		GiftDelay = v
	end
})

local AutoKillSharks = false
MainTab:CreateToggle({
	Name = "Auto Kill Sharks",
	CurrentValue = false,
	Callback = function(state)
		AutoKillSharks = state
	end
})

MainTab:CreateButton({
	Name = "Refresh Lists & ESP",
	Callback = function()
		refreshLists()
		CarryableDropdown:Refresh(CarryableNames, true)
		CrateDropdown:Refresh(CrateNames, true)
		GiftDropdown:Refresh(GiftNames, true)
		refreshESP()
	end
})

-- Player Tab
PlayerTab:CreateSection("Movement")

PlayerTab:CreateSlider({
	Name = "Walk Speed",
	Range = {16, 500},
	Increment = 1,
	Suffix = "",
	CurrentValue = 16,
	Callback = function(v)
		WalkSpeedValue = v
		updatePlayerStats()
	end
})

PlayerTab:CreateSlider({
	Name = "Jump Power",
	Range = {50, 500},
	Increment = 1,
	Suffix = "",
	CurrentValue = 50,
	Callback = function(v)
		JumpPowerValue = v
		updatePlayerStats()
	end
})

PlayerTab:CreateSlider({
	Name = "Fly Speed",
	Range = {1, 200},
	Increment = 1,
	Suffix = "",
	CurrentValue = 50,
	Callback = function(v)
		FlySpeedValue = v
	end
})

PlayerTab:CreateToggle({
	Name = "Fly",
	CurrentValue = false,
	Callback = toggleFly
})

PlayerTab:CreateToggle({
	Name = "Noclip",
	CurrentValue = false,
	Callback = toggleNoclip
})

PlayerTab:CreateToggle({
	Name = "Infinite Jump",
	CurrentValue = false,
	Callback = function(state)
		InfJump = state
	end
})

PlayerTab:CreateSection("Combat & Survival")

PlayerTab:CreateToggle({
	Name = "Godmode",
	CurrentValue = false,
	Callback = function(state)
		Godmode = state
	end
})

PlayerTab:CreateToggle({
	Name = "No Shark Damage",
	CurrentValue = false,
	Callback = function(state)
		NoSharkDamage = state
	end
})

PlayerTab:CreateToggle({
	Name = "Kill Aura (Sharks)",
	CurrentValue = false,
	Callback = function(state)
		KillAura = state
	end
})

PlayerTab:CreateSlider({
	Name = "Kill Aura Range",
	Range = {10, 200},
	Increment = 5,
	Suffix = "",
	CurrentValue = 50,
	Callback = function(v)
		KillAuraRange = v
	end
})

PlayerTab:CreateButton({
	Name = "Kill All Sharks",
	Callback = killAllSharks
})

PlayerTab:CreateToggle({
	Name = "Infinite Resources (Client)",
	CurrentValue = false,
	Callback = function(state)
		InfResources = state
		-- Implement if possible, e.g., hook local inventory
	end
})

-- ESP Tab
ESPTab:CreateToggle({
	Name = "Item ESP",
	CurrentValue = false,
	Callback = function(state)
		ItemESP = state
		refreshESP()
	end
})

ESPTab:CreateToggle({
	Name = "Crate ESP",
	CurrentValue = false,
	Callback = function(state)
		CrateESP = state
		refreshESP()
	end
})

ESPTab:CreateToggle({
	Name = "Gift ESP",
	CurrentValue = false,
	Callback = function(state)
		GiftESP = state
		refreshESP()
	end
})

ESPTab:CreateToggle({
	Name = "Raft ESP",
	CurrentValue = false,
	Callback = function(state)
		RaftESP = state
		refreshESP()
	end
})

ESPTab:CreateToggle({
	Name = "Shark ESP",
	CurrentValue = false,
	Callback = function(state)
		SharkESP = state
		refreshESP()
	end
})

-- Misc Tab
MiscTab:CreateButton({
	Name = "Rejoin Server",
	Callback = function()
		TeleportService:Teleport(game.PlaceId, player)
	end
})

MiscTab:CreateButton({
	Name = "Server Hop",
	Callback = function()
		local servers = game.HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
		local serverId = servers.data[math.random(1, #servers.data)].id
		TeleportService:TeleportToPlaceInstance(game.PlaceId, serverId)
	end
})

MiscTab:CreateToggle({
	Name = "Fullbright",
	CurrentValue = false,
	Callback = function(state)
		if state then
			game.Lighting.Brightness = 1
			game.Lighting.ClockTime = 12
			game.Lighting.FogEnd = 100000
			game.Lighting.GlobalShadows = false
		else
			game.Lighting.Brightness = 2
			game.Lighting.ClockTime = 0
			game.Lighting.FogEnd = 100
			game.Lighting.GlobalShadows = true
		end
	end
})

-- ===================== LOOPS =====================
spawn(function()
	while task.wait(0.1) do
		if Godmode then
			local char = player.Character
			local hum = char and char:FindFirstChild("Humanoid")
			if hum then
				hum.Health = hum.MaxHealth
			end
		end
		if NoSharkDamage then
			-- Assuming shark damage is applied to humanoid, prevent health loss
			-- May need to hook damage events
		end
		if KillAura then
			local char = player.Character
			if char and char:FindFirstChild("HumanoidRootPart") then
				local hrp = char.HumanoidRootPart
				local sharksf = workspace:FindFirstChild("_Sharks")
				if sharksf then
					for _, shark in ipairs(sharksf:GetChildren()) do
						if shark.Parent then
							local pos = shark:GetPivot().Position
							local dist = (hrp.Position - pos).Magnitude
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
		end
		if AutoKillSharks then
			killAllSharks()
		end
		if InfResources then
			-- If local player has backpack or inventory, set counts high
			-- Example: player.Backpack:FindFirstChild("Tool").Count.Value = 999
			-- But need specific game knowledge
		end
	end
end)

-- Auto Farms
spawn(function()
	while true do
		task.wait(ItemDelay)
		if AutoItemFarm then
			local target = getClosestCarryable()
			if target then
				teleportToInstance(target)
				task.wait(0.5) -- Increased wait to pick up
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
