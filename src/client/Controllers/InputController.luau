--!strict
-- Joystick 4 arah (HP/mouse) dan WASD/panah (PC). Mengabarkan "moveDirection".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local WorldRules = require(ReplicatedStorage.Shared.World.WorldRules)

local KEYS: { [any]: number } = {
	[Enum.KeyCode.S] = 1,
	[Enum.KeyCode.Down] = 1,
	[Enum.KeyCode.A] = 2,
	[Enum.KeyCode.Left] = 2,
	[Enum.KeyCode.D] = 3,
	[Enum.KeyCode.Right] = 3,
	[Enum.KeyCode.W] = 4,
	[Enum.KeyCode.Up] = 4,
}

local InputController = {}

local events: any
local held: { any } = {} -- tombol yang sedang ditekan; yang terakhir menang
local touch: InputObject? = nil
local stick = 0
local current = 0

local function update()
	local last = held[#held]
	local direction = if stick ~= 0 then stick elseif last then KEYS[last] else 0
	if direction ~= current then
		current = direction
		events.fire("moveDirection", direction)
	end
end

local function release(key: any)
	local index = table.find(held, key)
	if index then
		table.remove(held, index)
	end
end

local function circle(parent: Instance, size: number, transparency: number): Frame
	local frame = Instance.new("Frame")
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(size, size)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	frame.BackgroundTransparency = transparency
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.5, 0)
	corner.Parent = frame
	frame.Parent = parent
	return frame
end

function InputController.Init(context: any)
	events = context.events

	-- Sengaja memakai inset bawaan, supaya koordinat sentuhan dan posisi GUI sama.
	local gui = Instance.new("ScreenGui")
	gui.Name = "Joystick"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Enabled = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local pad = circle(gui, 130, 0.75)
	pad.Position = UDim2.new(0, 100, 1, -90)
	local knob = circle(pad, 52, 0.3)

	local function drag(input: InputObject)
		local center = pad.AbsolutePosition + pad.AbsoluteSize / 2
		local dx, dy = input.Position.X - center.X, input.Position.Y - center.Y
		stick = WorldRules.directionFromOffset(dx, dy, 14)
		local scale = math.min(1, 40 / math.max(1, math.sqrt(dx * dx + dy * dy)))
		knob.Position = UDim2.new(0.5, dx * scale, 0.5, dy * scale)
		update()
	end

	local function letGo()
		touch = nil
		stick = 0
		knob.Position = UDim2.fromScale(0.5, 0.5)
		update()
	end

	pad.InputBegan:Connect(function(input: InputObject)
		local kind = input.UserInputType
		if kind == Enum.UserInputType.Touch or kind == Enum.UserInputType.MouseButton1 then
			touch = input
			drag(input)
		end
	end)

	UserInputService.InputChanged:Connect(function(input: InputObject)
		if not touch then
			return
		end
		local mouse = touch.UserInputType == Enum.UserInputType.MouseButton1
		if input == touch or (mouse and input.UserInputType == Enum.UserInputType.MouseMovement) then
			drag(input)
		end
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if not processed and KEYS[input.KeyCode] then
			release(input.KeyCode)
			table.insert(held, input.KeyCode)
			update()
		end
	end)

	UserInputService.InputEnded:Connect(function(input: InputObject)
		if touch and (input == touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
			letGo()
		elseif KEYS[input.KeyCode] then
			release(input.KeyCode)
			update()
		end
	end)

	UserInputService.WindowFocusReleased:Connect(function()
		table.clear(held)
		letGo()
	end)

	context.events.on("characterReady", function()
		gui.Enabled = true
	end)
end

return InputController
