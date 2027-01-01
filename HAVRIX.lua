--[[==============================================================
    ZAKA CONTROL MENU  —  Roblox Luau (Delta / executor)
    Cấu trúc:  [0] Services  [1] Logic  [2] UI  [3] Gắn nút
    Chức năng:  Fly Air (speed) · No Clip · Fix Lag · ESP Line Player
================================================================]]

local ok, err = pcall(function()

--==============================================================
-- 0. SERVICES + HÀM TIỆN ÍCH
--==============================================================
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local CoreGui          = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

-- Chỗ đặt GUI: gethui() (executor) -> PlayerGui (Studio) -> CoreGui
local guiParent
do
    local okH, hui = pcall(function()
        return (gethui and gethui()) or nil
    end)
    if okH and hui then
        guiParent = hui
    else
        guiParent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or CoreGui
    end
end

local function make(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        inst[k] = v
    end
    if parent then inst.Parent = parent end
    return inst
end

-- Trạng thái chung của 4 chức năng
local State = {
    Fly    = false,
    NoClip = false,
    FixLag = false,
    ESP    = false,
}
local FlySpeed = 50
local FLY_MIN, FLY_MAX = 10, 500

local syncUI = function() end   -- sẽ gán ở phần UI

--==============================================================
-- 1. LOGIC
--==============================================================

-- ---------------- 1.1 FLY AIR ----------------
local flyConn = nil
local flyUp, flyDown = false, false

local function stopFly()
    if flyConn then
        flyConn:Disconnect()
        flyConn = nil
    end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
    flyUp, flyDown = false, false
end

local function startFly()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then
        return false
    end

    if flyConn then
        flyConn:Disconnect()
        flyConn = nil
    end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = true end

    flyConn = RunService.RenderStepped:Connect(function(dt)
        local c = LocalPlayer.Character
        local root = c and c:FindFirstChild("HumanoidRootPart")
        local h = c and c:FindFirstChildOfClass("Humanoid")

        -- Nhân vật chết / respawn -> tự tắt, dọn sạch
        if not root or not h or h.Health <= 0 then
            stopFly()
            State.Fly = false
            syncUI("Fly", false)
            return
        end

        if not h.PlatformStand then h.PlatformStand = true end

        local cam = workspace.CurrentCamera
        if not cam then return end

        local cf  = cam.CFrame
        local dir = Vector3.new(0, 0, 0)
        local K   = Enum.KeyCode

        -- PC: WASD theo hướng camera + Space/Ctrl để lên xuống
        if UserInputService:IsKeyDown(K.W) then dir = dir + cf.LookVector  end
        if UserInputService:IsKeyDown(K.S) then dir = dir - cf.LookVector  end
        if UserInputService:IsKeyDown(K.A) then dir = dir - cf.RightVector end
        if UserInputService:IsKeyDown(K.D) then dir = dir + cf.RightVector end
        if UserInputService:IsKeyDown(K.Space) or flyUp then
            dir = dir + Vector3.new(0, 1, 0)
        end
        if UserInputService:IsKeyDown(K.LeftShift)
            or UserInputService:IsKeyDown(K.LeftControl) or flyDown then
            dir = dir - Vector3.new(0, 1, 0)
        end

        -- Mobile: không bấm phím thì lấy hướng joystick (MoveDirection)
        if dir.Magnitude < 0.01 then
            local md = h.MoveDirection
            if md.Magnitude > 0.1 then
                local look = cf.LookVector
                local flat = Vector3.new(look.X, 0, look.Z)
                if flat.Magnitude > 0.001 then flat = flat.Unit end
                local f = md:Dot(flat)
                local r = md:Dot(cf.RightVector)
                dir = flat * f + cf.RightVector * r
                if f > 0 then
                    dir = dir + Vector3.new(0, look.Y, 0)   -- ngẩng camera là bay lên
                end
            end
        end

        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)

        if dir.Magnitude > 0.01 then
            local speed = math.clamp(FlySpeed, FLY_MIN, FLY_MAX)
            root.CFrame = root.CFrame + dir.Unit * (speed * dt)
        end
    end)

    return true
end

-- ---------------- 1.2 NO CLIP ----------------
local noClipParts = {}     -- [BasePart] = CanCollide gốc
local noClipConns = {}

local function applyNoClip(char)
    if not char then return end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") then
            if noClipParts[d] == nil then
                noClipParts[d] = d.CanCollide
            end
            d.CanCollide = false
        end
    end
end

local function stopNoClip()
    -- Trả collision gốc về đúng như lúc bật
    for part, orig in pairs(noClipParts) do
        if part and part.Parent then
            pcall(function() part.CanCollide = orig end)
        end
    end
    table.clear(noClipParts)

    for _, c in ipairs(noClipConns) do
        if c.Connected then c:Disconnect() end
    end
    table.clear(noClipConns)
end

local function startNoClip()
    local char = LocalPlayer.Character
    if not char then return false end

    stopNoClip()
    applyNoClip(char)

    -- Bộ phận mới thêm vào nhân vật (mũ, giáp...) cũng tắt va chạm
    table.insert(noClipConns, char.DescendantAdded:Connect(function(d)
        if State.NoClip and d:IsA("BasePart") then
            if noClipParts[d] == nil then
                noClipParts[d] = d.CanCollide
            end
            d.CanCollide = false
        end
    end))

    -- Respawn xong tự áp lại
    table.insert(noClipConns, LocalPlayer.CharacterAdded:Connect(function(newChar)
        task.wait(0.15)
        if State.NoClip then applyNoClip(newChar) end
    end))

    return true
end

-- ---------------- 1.3 FIX LAG ----------------
local lagStored  = {}      -- { obj, prop, val }
local lagConn    = nil
local lagOrigQuality = nil
local lagScanning = false

local function isLocalCharPart(obj)
    local c = LocalPlayer.Character
    if not c then return false end
    return obj:IsDescendantOf(c)
end

local function lagApply(obj)
    if not obj or not obj.Parent then return end

    if obj:IsA("ParticleEmitter") or obj:IsA("Fire") or obj:IsA("Smoke")
        or obj:IsA("Sparkles") or obj:IsA("Trail") or obj:IsA("Beam") then
        if obj.Enabled then
            table.insert(lagStored, {obj = obj, prop = "Enabled", val = true})
            obj.Enabled = false
        end
    elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        if obj.Enabled then
            table.insert(lagStored, {obj = obj, prop = "Enabled", val = true})
            obj.Enabled = false
        end
    elseif obj:IsA("BasePart") then
        if obj.CastShadow then
            table.insert(lagStored, {obj = obj, prop = "CastShadow", val = true})
            obj.CastShadow = false
        end
    elseif obj:IsA("Decal") then   -- Decal + Texture đều đi vào đây
        if obj.Transparency < 1 then
            table.insert(lagStored, {obj = obj, prop = "Transparency", val = obj.Transparency})
            obj.Transparency = 1
        end
    end
end

local function stopFixLag()
    if lagConn then
        lagConn:Disconnect()
        lagConn = nil
    end

    -- Trả lại nguyên trạng (không xoá gì cả)
    for i = #lagStored, 1, -1 do
        local e = lagStored[i]
        if e.obj then
            pcall(function() e.obj[e.prop] = e.val end)
        end
    end
    table.clear(lagStored)

    if lagOrigQuality then
        pcall(function() settings().Rendering.QualityLevel = lagOrigQuality end)
        lagOrigQuality = nil
    end

    lagScanning = false
end

local function startFixLag()
    if lagScanning then return true end
    lagScanning = true

    pcall(function()
        lagOrigQuality = settings().Rendering.QualityLevel
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    end)

    if Lighting.GlobalShadows then
        table.insert(lagStored, {obj = Lighting, prop = "GlobalShadows", val = true})
        Lighting.GlobalShadows = false
    end

    task.spawn(function()
        local okD, desc = pcall(function() return workspace:GetDescendants() end)
        if okD and desc then
            for i = 1, #desc do
                if not State.FixLag then break end
                local d = desc[i]
                if not isLocalCharPart(d) then
                    pcall(lagApply, d)
                end
                if i % 400 == 0 then task.wait() end   -- chia nhỏ để không đứng hình
            end
        end
        lagScanning = false
    end)

    if lagConn then lagConn:Disconnect() end
    lagConn = workspace.DescendantAdded:Connect(function(d)
        if State.FixLag and not isLocalCharPart(d) then
            pcall(lagApply, d)
        end
    end)

    return true
end

-- ---------------- 1.4 ESP LINE PLAYER ----------------
local espLines = {}       -- [Player] = { handle = ... }
local espConn  = nil
local espGui   = nil

local function espCreateLine()
    -- Ưu tiên Drawing API (nhẹ, vẽ thẳng trên màn hình)
    if Drawing and Drawing.new then
        local okD, line = pcall(function()
            local l = Drawing.new("Line")
            l.Color       = Color3.fromRGB(0, 255, 150)
            l.Thickness   = 1
            l.Transparency = 1
            l.Visible     = false
            return l
        end)
        if okD and line then
            return {kind = "drawing", obj = line}
        end
    end

    -- Fallback: không có Drawing thì dùng Frame xoay góc
    if not espGui then
        espGui = make("ScreenGui", {
            Name = "ZakaESP",
            ResetOnSpawn = false,
            IgnoreGuiInset = true,
        }, guiParent)
    end
    local f = make("Frame", {
        BackgroundColor3 = Color3.fromRGB(0, 255, 150),
        BorderSizePixel = 0,
        Visible = false,
    }, espGui)
    return {kind = "frame", obj = f}
end

local function espShow(handle, from, to)
    if handle.kind == "drawing" then
        local l = handle.obj
        l.From = from
        l.To = to
        l.Visible = true
    else
        local f = handle.obj
        local delta = to - from
        local len = delta.Magnitude
        if len < 1 then
            f.Visible = false
            return
        end
        local center = (from + to) * 0.5
        f.Size = UDim2.fromOffset(len, 2)
        f.Position = UDim2.fromOffset(center.X - len * 0.5, center.Y - 1)
        f.Rotation = math.deg(math.atan2(delta.Y, delta.X))
        f.Visible = true
    end
end

local function espHide(handle)
    if handle and handle.obj then
        handle.obj.Visible = false
    end
end

local function espDestroy(handle)
    if not handle or not handle.obj then return end
    if handle.kind == "drawing" then
        pcall(function() handle.obj:Remove() end)
    else
        pcall(function() handle.obj:Destroy() end)
    end
end

local function startESP()
    if espConn then return true end

    espConn = RunService.RenderStepped:Connect(function()
        local cam = workspace.CurrentCamera
        if not cam then return end

        local vp = cam.ViewportSize
        local from = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

        -- Điểm bắt đầu: vị trí nhân vật mình (nếu đang trên màn hình)
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local sp, onScreen = cam:WorldToViewportPoint(hrp.Position)
            if onScreen then
                from = Vector2.new(sp.X, sp.Y)
            end
        end

        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local entry = espLines[plr]
                if not entry then
                    entry = {handle = espCreateLine()}
                    espLines[plr] = entry
                end

                local c = plr.Character
                local h = c and c:FindFirstChildOfClass("Humanoid")
                local part = c and (c:FindFirstChild("Head") or c:FindFirstChild("HumanoidRootPart"))

                if part and h and h.Health > 0 then
                    local pos, onScreen = cam:WorldToViewportPoint(part.Position)
                    if onScreen and pos.Z > 0 then
                        espShow(entry.handle, from, Vector2.new(pos.X, pos.Y))
                    else
                        espHide(entry.handle)
                    end
                else
                    espHide(entry.handle)
                end
            end
        end
    end)

    return true
end

local function stopESP()
    if espConn then
        espConn:Disconnect()
        espConn = nil
    end
    for _, entry in pairs(espLines) do
        espDestroy(entry.handle)
    end
    table.clear(espLines)
end

-- Người chơi thoát -> dọn line của họ luôn
Players.PlayerRemoving:Connect(function(plr)
    local entry = espLines[plr]
    if entry then
        espDestroy(entry.handle)
        espLines[plr] = nil
    end
end)

-- Bảng điều phối: bật/tắt từng chức năng
local Logic = {
    Fly = function(on)
        if on then return startFly() else stopFly() return true end
    end,
    NoClip = function(on)
        if on then return startNoClip() else stopNoClip() return true end
    end,
    FixLag = function(on)
        if on then return startFixLag() else stopFixLag() return true end
    end,
    ESP = function(on)
        if on then return startESP() else stopESP() return true end
    end,
}

--==============================================================
-- 2. UI
--==============================================================
local ScreenGui = make("ScreenGui", {
    Name = "ZakaControl",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, guiParent)

local Main = make("Frame", {
    Size = UDim2.fromOffset(280, 386),
    Position = UDim2.new(0.5, -140, 0.5, -193),
    BackgroundColor3 = Color3.fromRGB(18, 20, 26),
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, Main)
make("UIStroke", {Color = Color3.fromRGB(58, 64, 82), Thickness = 1}, Main)

-- ---- Thanh tiêu đề (kéo được) ----
local TitleBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(26, 29, 38),
    BorderSizePixel = 0,
    Active = true,
}, Main)

make("TextLabel", {
    Text = "⚡ ZAKA CONTROL",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = Color3.fromRGB(235, 240, 250),
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 14, 0, 0),
    Size = UDim2.new(1, -60, 1, 0),
}, TitleBar)

local MinBtn = make("TextButton", {
    Text = "—",
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = Color3.fromRGB(205, 215, 232),
    BackgroundColor3 = Color3.fromRGB(26, 29, 38),
    AutoButtonColor = false,
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.new(1, -38, 0, 2),
}, TitleBar)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, MinBtn)

-- ---- Icon thu nhỏ ----
local Mini = make("TextButton", {
    Text = "⚡",
    Font = Enum.Font.GothamBold,
    TextSize = 22,
    TextColor3 = Color3.fromRGB(0, 220, 150),
    BackgroundColor3 = Color3.fromRGB(18, 20, 26),
    AutoButtonColor = false,
    Size = UDim2.fromOffset(46, 46),
    Position = UDim2.new(0, 24, 0, 80),
    Visible = false,
}, ScreenGui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, Mini)
make("UIStroke", {Color = Color3.fromRGB(0, 190, 130), Thickness = 1}, Mini)

-- ---- Kéo menu ----
local function makeDraggable(frame, handle)
    local dragging, dragStart, startPos = false, nil, nil

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging  = true
            dragStart = input.Position
            startPos  = frame.Position

            local c
            c = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if c then c:Disconnect() end
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            local d = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

makeDraggable(Main, TitleBar)
makeDraggable(Mini, Mini)

MinBtn.MouseButton1Click:Connect(function()
    Main.Visible = false
    Mini.Visible = true
end)

Mini.MouseButton1Click:Connect(function()
    Mini.Visible = false
    Main.Visible = true
end)

-- ---- Vùng nội dung ----
local Content = make("Frame", {
    Size = UDim2.new(1, 0, 1, -38),
    Position = UDim2.new(0, 0, 0, 38),
    BackgroundTransparency = 1,
}, Main)
make("UIListLayout", {
    Padding = UDim.new(0, 8),
    FillDirection = Enum.FillDirection.Vertical,
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, Content)
make("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 12),
    PaddingRight = UDim.new(0, 12),
}, Content)

local RowRefs = {}

local function createRow(order, title)
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = Color3.fromRGB(28, 31, 40),
        BorderSizePixel = 0,
        LayoutOrder = order,
    }, Content)
    make("UICorner", {CornerRadius = UDim.new(0, 9)}, row)

    make("TextLabel", {
        Text = title,
        Font = Enum.Font.GothamMedium,
        TextSize = 14,
        TextColor3 = Color3.fromRGB(228, 234, 245),
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 12, 0, 0),
        Size = UDim2.new(1, -92, 1, 0),
    }, row)

    local btn = make("TextButton", {
        Text = "OFF",
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundColor3 = Color3.fromRGB(88, 94, 110),
        AutoButtonColor = false,
        Position = UDim2.new(1, -72, 0.5, -13),
        Size = UDim2.fromOffset(60, 26),
    }, row)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, btn)

    return row, btn
end

local function paint(btn, on)
    btn.Text = on and "ON" or "OFF"
    btn.BackgroundColor3 = on and Color3.fromRGB(0, 190, 130) or Color3.fromRGB(88, 94, 110)
end

-- Cập nhật giao diện khi logic tự tắt (vd: nhân vật chết)
syncUI = function(name, on)
    local r = RowRefs[name]
    if r then paint(r.btn, on) end
end

-- ---- Hàng 1: Fly Air ----
local _, flyBtn = createRow(1, "✈  Fly Air")
RowRefs.Fly = {btn = flyBtn}

-- ---- Hàng 2: Tốc độ bay ----
local speedRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = Color3.fromRGB(28, 31, 40),
    BorderSizePixel = 0,
    LayoutOrder = 2,
}, Content)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, speedRow)

make("TextLabel", {
    Text = "Tốc độ bay (10–500)",
    Font = Enum.Font.GothamMedium,
    TextSize = 13,
    TextColor3 = Color3.fromRGB(190, 198, 214),
    TextXAlignment = Enum.TextXAlignment.Left,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 12, 0, 0),
    Size = UDim2.new(1, -92, 1, 0),
}, speedRow)

local speedBox = make("TextBox", {
    Text = tostring(FlySpeed),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundColor3 = Color3.fromRGB(44, 48, 60),
    BorderSizePixel = 0,
    ClearTextOnFocus = false,
    Position = UDim2.new(1, -72, 0.5, -13),
    Size = UDim2.fromOffset(60, 26),
}, speedRow)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, speedBox)

speedBox.FocusLost:Connect(function()
    local n = tonumber(speedBox.Text)
    if not n then n = FlySpeed end
    n = math.clamp(math.floor(n), FLY_MIN, FLY_MAX)
    FlySpeed = n
    speedBox.Text = tostring(n)
end)

-- ---- Hàng 3: nút lên / xuống (cho mobile) ----
local udRow = make("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundTransparency = 1,
    LayoutOrder = 3,
}, Content)

local upBtn = make("TextButton", {
    Text = "▲ LÊN",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(230, 236, 246),
    BackgroundColor3 = Color3.fromRGB(44, 48, 60),
    AutoButtonColor = false,
    Position = UDim2.new(0, 0, 0, 0),
    Size = UDim2.new(0.5, -4, 1, 0),
}, udRow)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, upBtn)

local downBtn = make("TextButton", {
    Text = "▼ XUỐNG",
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(230, 236, 246),
    BackgroundColor3 = Color3.fromRGB(44, 48, 60),
    AutoButtonColor = false,
    Position = UDim2.new(0.5, 4, 0, 0),
    Size = UDim2.new(0.5, -4, 1, 0),
}, udRow)
make("UICorner", {CornerRadius = UDim.new(0, 7)}, downBtn)

upBtn.MouseButton1Down:Connect(function() flyUp = true end)
upBtn.MouseButton1Up:Connect(function() flyUp = false end)
upBtn.MouseLeave:Connect(function() flyUp = false end)

downBtn.MouseButton1Down:Connect(function() flyDown = true end)
downBtn.MouseButton1Up:Connect(function() flyDown = false end)
downBtn.MouseLeave:Connect(function() flyDown = false end)

-- ---- Hàng 4: No Clip ----
local _, noclipBtn = createRow(4, "🚪  No Clip")
RowRefs.NoClip = {btn = noclipBtn}

-- ---- Hàng 5: Fix Lag ----
local _, lagBtn = createRow(5, "⚡  Fix Lag")
RowRefs.FixLag = {btn = lagBtn}

-- ---- Hàng 6: ESP ----
local _, espBtn = createRow(6, "👁  ESP Line Player")
RowRefs.ESP = {btn = espBtn}

--==============================================================
-- 3. GẮN NÚT BẬT/TẮT
--==============================================================
local function bindToggle(name, btn)
    btn.MouseButton1Click:Connect(function()
        local want = not State[name]
        local okRun, res = pcall(Logic[name], want)

        if not okRun or res == false then
            -- Bật thất bại (chưa có nhân vật, thiếu API...) -> giữ OFF
            State[name] = false
            paint(btn, false)
            return
        end

        State[name] = want
        paint(btn, want)
    end)
end

bindToggle("Fly", flyBtn)
bindToggle("NoClip", noclipBtn)
bindToggle("FixLag", lagBtn)
bindToggle("ESP", espBtn)

end) -- pcall

if not ok then
    warn("[ZakaMenu] lỗi: " .. tostring(err))
end
