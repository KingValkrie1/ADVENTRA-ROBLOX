--!strict
-- Keypad 4 arah (HP/mouse) dan WASD/panah (PC). Mengabarkan "moveDirection".

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local WorldRules = require(ReplicatedStorage.Shared.World.WorldRules)
local Icons = require(script.Parent.Parent.UI.Icons)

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

local PAD_SIZE = 150

-- Posisi tombol panah di dalam kotak 3x3, urut sesuai arah 1-4.
local ARROWS = {
	{ icon = "down", x = 1, y = 2 },
	{ icon = "left", x = 0, y = 1 },
	{ icon = "right", x = 2, y = 1 },
	{ icon = "up", x = 1, y = 0 },
}

local PAPER = Color3.fromRGB(246, 242, 230)

local function corner(parent: Instance, radius: number)
	local object = Instance.new("UICorner")
	object.CornerRadius = UDim.new(radius, 0)
	object.Parent = parent
end

local function plate(parent: Instance, position: UDim2, size: UDim2, radius: number, transparency: number): Frame
	local frame = Instance.new("Frame")
	frame.Position = position
	frame.Size = size
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = PAPER
	frame.BackgroundTransparency = transparency
	corner(frame, radius)
	frame.Parent = parent
	return frame
end

local function arrow(parent: Instance, info: { icon: string, x: number, y: number }): Frame
	local frame = plate(parent, UDim2.new(info.x / 3, 2, info.y / 3, 2), UDim2.new(1 / 3, -4, 1 / 3, -4), 0.25, 0.2)
	Icons.draw(frame, info.icon, 3)
	return frame
end

function InputController.Init(context: any)
	events = context.events

	-- Sengaja memakai inset bawaan, supaya koordinat sentuhan dan posisi GUI sama.
	local gui = Instance.new("ScreenGui")
	gui.Name = "Keypad"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 5
	gui.Enabled = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	local pad = Instance.new("Frame")
	pad.AnchorPoint = Vector2.new(0, 1)
	pad.Position = UDim2.new(0, 20, 1, -16)
	pad.Size = UDim2.fromOffset(PAD_SIZE, PAD_SIZE)
	pad.BackgroundTransparency = 1
	pad.Parent = gui

	plate(pad, UDim2.fromScale(-0.04, -0.04), UDim2.fromScale(1.08, 1.08), 0.5, 0.8)
	plate(pad, UDim2.new(1 / 3, 0, 1 / 3, 0), UDim2.fromScale(1 / 3, 1 / 3), 0.2, 0.45)
	local buttons = {}
	for direction, info in ARROWS do
		buttons[direction] = arrow(pad, info)
	end

	local function highlight()
		for direction, button in buttons do
			button.BackgroundTransparency = if direction == stick then 0 else 0.2
		end
	end

	local function drag(input: InputObject)
		local center = pad.AbsolutePosition + pad.AbsoluteSize / 2
		local dx, dy = input.Position.X - center.X, input.Position.Y - center.Y
		stick = WorldRules.directionFromOffset(dx, dy, 14)
		highlight()
		update()
	end

	local function letGo()
		touch = nil
		stick = 0
		highlight()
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
