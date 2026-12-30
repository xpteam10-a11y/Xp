-- ===================== Copy key site to clipboard =====================
pcall(function()
	if setclipboard then
		setclipboard('https://t.me/Lua_Rbx')
	end
end)

-- ===================== Load Rayfield UI =====================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ===================== UI =====================
local Window = Rayfield:CreateWindow({
	Name = 'Auto Farm | LuaRBX',
	LoadingTitle = 'LuaRBX Auto Farm',
	LoadingSubtitle = 'LuaRBX',
	Theme = 'Default',
	ShowText = 'Auto Farm GUI',
	ToggleUIKeybind = 'K',
	KeySystem = false,
})

local MainTab = Window:CreateTab('Main', 4483362458)
local PlayerTab = Window:CreateTab('Player', 4483362458)
local ESPTab = Window:CreateTab('ESP', 4483362458)
local MiscTab = Window:CreateTab('Misc', 4483362458)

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

-- ===================== UI ELEMENTS =====================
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
