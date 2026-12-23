-- Tiruan Roblox yang SANGAT sederhana. Hanya untuk menangkap error alur, bukan pengganti Studio.
local V2 = {}
V2.__index = V2
local function vec(x, y) return setmetatable({ X = x, Y = y }, V2) end
V2.__add = function(a, b) return vec(a.X + b.X, a.Y + b.Y) end
V2.__div = function(a, n) return vec(a.X / n, a.Y / n) end

local function signal(queueing)
	local listeners, queue = {}, {}
	return {
		Connect = function(_, fn)
			table.insert(listeners, fn)
			for _, args in queue do fn(table.unpack(args, 1, args.n)) end
			queue = {}
		end,
		Fire = function(_, ...)
			if queueing and #listeners == 0 then table.insert(queue, table.pack(...)) end
			for _, fn in listeners do fn(...) end
		end,
	}
end

local SIGNALS = { InputBegan = true, InputChanged = true, InputEnded = true, WindowFocusReleased = true, Activated = true,
	Heartbeat = true, RenderStepped = true, PlayerRemoving = true }

local Node = {}
local function node(className, name)
	local self = { ClassName = className, _props = { Name = name or className, Visible = true }, _children = {} }
	return setmetatable(self, Node)
end
local methods = {}
function methods.GetChildren(self) return table.clone(self._children) end
function methods.IsA(self, class) return self.ClassName == class end
function methods.FindFirstChild(self, name)
	for _, child in self._children do
		if child.Name == name then return child end
	end
	return nil
end
function methods.WaitForChild(self, name) return assert(self:FindFirstChild(name), "WaitForChild gagal: " .. name) end
function methods.Destroy(self) self.Parent = nil end
function methods.GetPropertyChangedSignal() return signal() end
Node.__index = function(self, key)
	if methods[key] then return methods[key] end
	if self._props[key] ~= nil then return self._props[key] end
	if SIGNALS[key] then
		self._props[key] = signal()
		return self._props[key]
	end
	if key == "AbsoluteSize" then return vec(800, 360) end
	if key == "AbsolutePosition" then return vec(35, 205) end
	return methods.FindFirstChild(self, key)
end
Node.__newindex = function(self, key, value)
	if key == "Parent" then
		local old = self._props.Parent
		if old then
			table.remove(old._children, table.find(old._children, self))
		end
		if value then table.insert(value._children, self) end
	end
	self._props[key] = value
end

local enum = {}
local function enumNode(path)
	return setmetatable({}, { __index = function(t, k)
		local full = path .. "." .. k
		enum[full] = enum[full] or enumNode(full)
		rawset(t, k, enum[full])
		return enum[full]
	end })
end

return { node = node, signal = signal, vec = vec, Enum = enumNode("Enum") }
