local TweenService = game:GetService("TweenService")
local g = Instance.new("ScreenGui")
g.IgnoreGuiInset = true
g.DisplayOrder = 9999
g.Parent = gethui and gethui() or game:GetService("CoreGui")
local root = Instance.new("CanvasGroup")
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = Color3.fromRGB(8, 6, 16)
root.GroupTransparency = 1
root.Parent = g
local welcome = Instance.new("TextLabel")
welcome.AnchorPoint = Vector2.new(0.5, 0.5)
welcome.Position = UDim2.fromScale(0.5, 0.5)
welcome.Size = UDim2.fromOffset(900, 50)
welcome.BackgroundTransparency = 1
welcome.Text = "CHÀO MỪNG ĐẾN VỚI HAVRIX"
welcome.Font = Enum.Font.GothamBold
welcome.TextSize = 32
welcome.TextColor3 = Color3.fromRGB(235, 225, 255)
welcome.TextTransparency = 1
welcome.Parent = root
TweenService:Create(root, TweenInfo.new(0.8), {GroupTransparency = 0}):Play()
task.wait(0.3)
TweenService:Create(welcome, TweenInfo.new(0.8), {TextTransparency = 0}):Play()
task.wait(3)
g:Destroy()
