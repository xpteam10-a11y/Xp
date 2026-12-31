-- Remote Logger: debug và kiểm tra bảo mật Remote trong game CỦA BẠN
-- Yêu cầu executor có: hookmetamethod, hookfunction, newcclosure, checkcaller, getnamecallmethod
-- Tùy chọn: getnilinstances (tìm Remote không có Parent), getcallingscript (xác định script gọi)

local RemoteLogger = {}

RemoteLogger.Config = {
	MaxLogs = 1000,         -- số log tối đa giữ trong bộ nhớ
	MaxDepth = 4,           -- độ sâu serialize bảng lồng nhau
	MaxTableEntries = 50,   -- số phần tử tối đa in ra mỗi bảng
	MaxStringLength = 200,  -- cắt chuỗi quá dài
	PrintToConsole = true,
	LogIncoming = true,     -- log OnClientEvent (server -> client)
}

RemoteLogger.Logs = {}
RemoteLogger.Remotes = {}
RemoteLogger.Started = false

local cfg = RemoteLogger.Config
local OUTGOING = { FireServer = true, InvokeServer = true }
local logCount = 0
local inOriginalCall = false -- tránh log trùng khi namecall gọi xuống hàm gốc

-- ===== Serialize =====
local serialize

local function serializeTable(value, depth, seen)
	if seen[value] then return "<cycle>" end
	if depth >= cfg.MaxDepth then return "{...}" end
	seen[value] = true
	local parts, count = {}, 0
	for k, v in pairs(value) do
		count += 1
		if count > cfg.MaxTableEntries then
			table.insert(parts, "...")
			break
		end
		table.insert(parts, "[" .. serialize(k, depth + 1, seen) .. "]=" .. serialize(v, depth + 1, seen))
	end
	seen[value] = nil
	return "{" .. table.concat(parts, ", ") .. "}"
end

serialize = function(value, depth, seen)
	depth = depth or 0
	seen = seen or {}
	local t = typeof(value)
	if t == "nil" then
		return "nil"
	elseif t == "boolean" or t == "number" then
		return tostring(value)
	elseif t == "string" then
		local s = value
		if #s > cfg.MaxStringLength then
			s = s:sub(1, cfg.MaxStringLength) .. "...(" .. #value .. " bytes)"
		end
		return string.format("%q", s)
	elseif t == "Instance" then
		return string.format("Instance<%s>(%s)", value.ClassName, value:GetFullName())
	elseif t == "table" then
		return serializeTable(value, depth, seen)
	elseif t == "EnumItem" then
		return tostring(value)
	elseif t == "function" then
		return "function"
	else
		return t .. "(" .. tostring(value) .. ")" -- Vector3, CFrame, Color3, ...
	end
end

local function serializeArgs(pack)
	local out = {}
	for i = 1, pack.n or #pack do
		out[i] = serialize(pack[i])
	end
	return "(" .. table.concat(out, ", ") .. ")"
end

-- ===== Metadata =====
local function getCaller()
	if getcallingscript then
		local ok, script = pcall(getcallingscript)
		if ok and typeof(script) == "Instance" then
			return script:GetFullName()
		end
	end
	return "unknown"
end

local function record(entry)
	logCount += 1
	entry.id = logCount
	entry.time = os.date("%H:%M:%S")
	entry.clock = os.clock()
	entry.caller = entry.caller or getCaller()
	table.insert(RemoteLogger.Logs, entry)
	if #RemoteLogger.Logs > cfg.MaxLogs then
		table.remove(RemoteLogger.Logs, 1)
	end

	if cfg.PrintToConsole then
		local line = string.format("[RemoteLogger #%d %s] %s %s via=%s %s args=%s",
			entry.id, entry.time, entry.kind, entry.remote, entry.via, entry.method,
			serializeArgs(entry.args))
		if entry.returns then
			line = line .. " ret=" .. serializeArgs(entry.returns)
		end
		if entry.error then
			line = line .. " ERROR=" .. entry.error
		end
		line = line .. " caller=" .. entry.caller
		print(line)
	end
end

-- ===== Remote helpers =====
local function isRemote(obj)
	return typeof(obj) == "Instance" and (obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction"))
end

function RemoteLogger.ScanRemotes()
	local found = {}
	local function add(obj)
		if isRemote(obj) then
			found[obj] = true
		end
	end

	for _, obj in ipairs(game:GetDescendants()) do
		add(obj)
	end

	-- Remote không có Parent (nil-parented) chỉ tìm được qua getnilinstances
	if getnilinstances then
		for _, obj in ipairs(getnilinstances()) do
			add(obj)
			for _, d in ipairs(obj:GetDescendants()) do
				add(d)
			end
		end
	end

	RemoteLogger.Remotes = found
	return found
end

-- Chạy hàm gốc, ghi log kết quả, rồi trả lại đúng giá trị hoặc lỗi gốc
local function runOriginal(original, remote, method, via, ...)
	local args = table.pack(...)
	local previous = inOriginalCall
	inOriginalCall = true
	local ok, results = pcall(function(...)
		return table.pack(original(remote, ...))
	end, ...)
	inOriginalCall = previous

	record({
		kind = "outgoing",
		via = via,
		remote = remote:GetFullName(),
		method = method,
		args = args,
		returns = ok and results or nil,
		error = (not ok) and tostring(results) or nil,
	})

	if not ok then
		error(results, 0)
	end
	return table.unpack(results, 1, results.n)
end

-- ===== Start =====
function RemoteLogger.Start()
	if RemoteLogger.Started then return end
	assert(hookmetamethod and hookfunction and newcclosure and checkcaller and getnamecallmethod,
		"[RemoteLogger] Executor không hỗ trợ các hàm cần thiết")
	RemoteLogger.Started = true

	local count = 0
	for remote in pairs(RemoteLogger.ScanRemotes()) do
		count += 1
	end
	print("[RemoteLogger] Tìm thấy " .. count .. " remote")

	-- 1) Hook __namecall: remote:FireServer(...) / remote:InvokeServer(...)
	local oldNamecall
	oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
		-- checkcaller(): bỏ qua lệnh gọi từ chính executor/logger, tránh log đệ quy
		if checkcaller() then
			return oldNamecall(self, ...)
		end
		local method = getnamecallmethod() -- phải đọc trước mọi namecall khác
		if not OUTGOING[method] or not isRemote(self) then
			return oldNamecall(self, ...)
		end
		return runOriginal(oldNamecall, self, method, "namecall", ...)
	end))

	-- 2) Hook hàm trực tiếp: remote.FireServer(remote, ...) (gọi không qua namecall)
	local probeEvent = Instance.new("RemoteEvent")
	local probeFunc = Instance.new("RemoteFunction")
	local fireFn = probeEvent.FireServer
	local invokeFn = probeFunc.InvokeServer
	probeEvent:Destroy()
	probeFunc:Destroy()

	local oldFire
	oldFire = hookfunction(fireFn, newcclosure(function(self, ...)
		if inOriginalCall or checkcaller() or not isRemote(self) then
			return oldFire(self, ...)
		end
		return runOriginal(oldFire, self, "FireServer", "direct", ...)
	end))

	local oldInvoke
	oldInvoke = hookfunction(invokeFn, newcclosure(function(self, ...)
		if inOriginalCall or checkcaller() or not isRemote(self) then
			return oldInvoke(self, ...)
		end
		return runOriginal(oldInvoke, self, "InvokeServer", "direct", ...)
	end))

	-- 3) Log chiều server -> client (RemoteEvent)
	if cfg.LogIncoming then
		for remote in pairs(RemoteLogger.Remotes) do
			if remote:IsA("RemoteEvent") then
				local name = remote:GetFullName()
				remote.OnClientEvent:Connect(function(...)
					record({
						kind = "incoming",
						via = "OnClientEvent",
						remote = name,
						method = "OnClientEvent",
						args = table.pack(...),
					})
				end)
			end
		end
	end

	print("[RemoteLogger] Đã bật. Log lưu tại RemoteLogger.Logs")
end

RemoteLogger.Start()

return RemoteLogger