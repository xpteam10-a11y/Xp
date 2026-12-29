print("CanvasGroup test")
local g = Instance.new("ScreenGui")
g.Parent = gethui and gethui() or game:GetService("CoreGui")
local cg = Instance.new("CanvasGroup")
cg.Size = UDim2.fromScale(1, 1)
cg.BackgroundColor3 = Color3.new(0, 1, 0)
cg.GroupTransparency = 1
cg.Parent = g
task.wait(0.5)
game:GetService("TweenService"):Create(cg, TweenInfo.new(1), {GroupTransparency = 0}):Play()
task.wait(3)
g:Destroy()
