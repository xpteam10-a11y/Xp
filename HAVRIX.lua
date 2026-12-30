--[[ Menu khung trống: đã xoá toàn bộ toggle, tab và logic chức năng.
     Chạy 1 lần là đủ; chạy lại sẽ tự dọn bản cũ. ]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local LP = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

if _G.__MenuCleanup then pcall(_G.__MenuCleanup) end

---------------------------------------------------------------- Maid (dọn kết nối/đối tượng)
local function newMaid()
	local m = { items = {} }
	function m:Give(x) table.insert(self.items, x) return x end
	function m:Clean()
		for _, i in ipairs(self.items) do
			local t = typeof(i)
			if t == "RBXScriptConnection" then i:Disconnect()
			elseif t == "Instance" then pcall(i.Destroy, i)
			elseif t == "function" then pcall(i) end
		end
		table.clear(self.items)
	end
	return m
end
local Root = newMaid() -- dọn toàn bộ khi chạy lại

---------------------------------------------------------------- StateManager
local State = {
	Flags = {}, Listeners = {}, OnChanged = {},
	Config = { ScanRange = 150, SafeHeight = 12, DroneHeight = 6, FlySpeed = 50,
		WalkSpeed = 32, HitboxSize = 15, WeaponReach = 15, HitboxDepth = 6, AimSmooth = 0.35 },
}
function State:Get(k) return self.Flags[k] == true end
function State:Set(k, v)
	v = v == true
	if (self.Flags[k] == true) == v then return end
	self.Flags[k] = v
	local f = self.Listeners[k]
	if f then local ok, e = pcall(f, v) if not ok then warn("[Menu]", k, e) end end
	for _, cb in ipairs(self.OnChanged) do pcall(cb, k, v) end
end
function State:Bind(k, f) self.Listeners[k] = f end

---------------------------------------------------------------- UIController
local parentGui = (gethui and gethui()) or LP:WaitForChild("PlayerGui")
local sg = Root:Give(Instance.new("ScreenGui"))
sg.Name, sg.ResetOnSpawn, sg.IgnoreGuiInset, sg.DisplayOrder = "M" .. math.random(1e5, 9e5), false, true, 100
sg.Parent = parentGui
local BG, ACC = Color3.fromRGB(24, 24, 30), Color3.fromRGB(60, 120, 255)

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o) new("UICorner", { CornerRadius = UDim.new(0, 6) }, o) end

local win = new("Frame", { Size = UDim2.fromOffset(300, 390), Position = UDim2.fromOffset(40, 80), BackgroundColor3 = BG, BorderSizePixel = 0 }, sg)
corner(win)
local bar = new("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Color3.fromRGB(35, 35, 45), BorderSizePixel = 0 }, win)
corner(bar)
new("TextLabel", { Size = UDim2.new(1, -40, 1, 0), Position = UDim2.fromOffset(10, 0), BackgroundTransparency = 1, Text = "Menu",
	TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, bar)
local collapse = new("TextButton", { Size = UDim2.fromOffset(28, 24), Position = UDim2.new(1, -32, 0, 4), Text = "–",
	BackgroundColor3 = ACC, TextColor3 = Color3.new(1, 1, 1), Font = Enum.Font.GothamBold, TextSize = 16 }, bar)
corner(collapse)

local body = new("Frame", { Size = UDim2.new(1, 0, 1, -32), Position = UDim2.fromOffset(0, 32), BackgroundTransparency = 1 }, win)

local fullSize = win.Size
collapse.MouseButton1Click:Connect(function()
	body.Visible = not body.Visible
	win.Size = body.Visible and fullSize or UDim2.fromOffset(300, 32)
	collapse.Text = body.Visible and "–" or "+"
end)

-- Kéo thả cửa sổ (chuột + cảm ứng)
local dragging, dStart, sPos
local function isPtr(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
Root:Give(bar.InputBegan:Connect(function(i) if isPtr(i) then dragging, dStart, sPos = true, i.Position, win.Position end end))
Root:Give(UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local d = i.Position - dStart
		win.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
	end
end))
Root:Give(UIS.InputEnded:Connect(function(i) if isPtr(i) then dragging = false end end))

_G.__MenuCleanup = function()
	for k in pairs(State.Flags) do State.Flags[k] = nil end
	Root:Clean()
	_G.__MenuCleanup = nil
end