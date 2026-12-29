print("HAVRIX test")
local g = Instance.new("ScreenGui")
g.Parent = gethui and gethui() or game:GetService("CoreGui")
local f = Instance.new("Frame")
f.Size = UDim2.fromScale(1, 1)
f.BackgroundColor3 = Color3.new(1, 0, 0)
f.Parent = g
task.wait(3)
g:Destroy()
