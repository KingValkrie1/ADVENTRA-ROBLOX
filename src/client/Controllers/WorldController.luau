--!strict
-- Menggambar dunia 2D: tile, pemain, dan kamera.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local World = ReplicatedStorage.Shared.World
local MapConfig = require(World.MapConfig)
local WorldRules = require(World.WorldRules)
local Snapshot = require(World.Snapshot)
local Sprites = require(World.Sprites)

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Warna dasar lalu kotak hiasan { x, y, lebar, tinggi, warna } dalam perenambelasan tile.
local TILES: { [string]: { base: Color3, parts: { any } } } = {
	["."] = { base = rgb(108, 168, 78), parts = { { 3, 4, 1, 2, rgb(88, 144, 64) }, { 11, 10, 1, 2, rgb(88, 144, 64) } } },
	[","] = { base = rgb(196, 164, 112), parts = { { 4, 9, 2, 1, rgb(166, 136, 92) }, { 11, 3, 2, 1, rgb(166, 136, 92) } } },
	["T"] = {
		base = rgb(108, 168, 78),
		-- { x, y, lebar, tinggi, warna, kebulatan sudut }
		parts = {
			{ 2, 12, 12, 4, rgb(86, 138, 64), 0.5 },
			{ 6, 9, 4, 6, rgb(120, 80, 48), 0 },
			{ 0, -3, 16, 15, rgb(36, 92, 48), 0.5 },
			{ 1, -2, 14, 12, rgb(62, 150, 62), 0.5 },
			{ 3, -1, 8, 6, rgb(120, 200, 80), 0.5 },
		},
	},
	["~"] = { base = rgb(64, 132, 200), parts = { { 2, 4, 5, 1, rgb(140, 196, 236) }, { 9, 11, 5, 1, rgb(140, 196, 236) } } },
	["#"] = {
		base = rgb(128, 128, 140),
		parts = { { 0, 0, 16, 3, rgb(170, 170, 182) }, { 0, 9, 16, 1, rgb(90, 90, 102) }, { 7, 3, 1, 6, rgb(90, 90, 102) } },
	},
}
local VOID = rgb(20, 24, 30)

type Entity = {
	x: number,
	y: number,
	targetX: number,
	targetY: number,
	direction: number,
	moving: boolean,
	mine: boolean,
	frame: Frame,
	poses: { [string]: Frame },
	shown: Frame?,
}

local WorldController = {}

local net: any
local events: any
local entities: { [number]: Entity } = {}
local view: Frame
local world: Frame
local slots: { { frame: Frame, parts: { Frame }, corners: { any } } } = {}
local pixel = 3 -- ukuran satu piksel sprite di layar
local tile = 48
local columns, rows = 0, 0
local originX, originY = math.huge, math.huge
local input = 0
local idleFor = 0

local function box(parent: Instance, color: Color3?): Frame
	local frame = Instance.new("Frame")
	frame.BorderSizePixel = 0
	if color then
		frame.BackgroundColor3 = color
	else
		frame.BackgroundTransparency = 1
	end
	frame.Parent = parent
	return frame
end

local function buildPose(entity: Entity, direction: number, frameName: string): Frame
	local key = `{direction}{frameName}`
	local pose = entity.poses[key]
	if pose then
		return pose
	end
	local holder = box(entity.frame, nil)
	holder.Size = UDim2.fromScale(1, 1)
	for _, run in Sprites.runs(Sprites.rows(direction, frameName)) do
		local color = (Sprites.COLORS :: any)[run.color]
		local part = box(holder, rgb(color[1], color[2], color[3]))
		part.Position = UDim2.fromOffset(run.x * pixel, run.y * pixel)
		part.Size = UDim2.fromOffset(run.length * pixel, pixel)
	end
	entity.poses[key] = holder
	return holder
end

-- Ukuran mengikuti layar: kira-kira 7 tile pada sisi terpendek, piksel tetap bulat.
local function layout()
	local size = view.AbsoluteSize
	pixel = math.max(1, math.floor(math.min(size.X, size.Y) / 112))
	tile = 16 * pixel
	columns = math.ceil(size.X / tile) + 2
	rows = math.ceil(size.Y / tile) + 2

	for _, slot in slots do
		slot.frame:Destroy()
	end
	slots = {}
	for _ = 1, columns * rows do
		local frame = box(world, VOID)
		frame.Size = UDim2.fromOffset(tile, tile)
		local parts, corners = {}, {}
		for index = 1, 5 do
			parts[index] = box(frame, VOID)
			corners[index] = Instance.new("UICorner")
			corners[index].Parent = parts[index]
		end
		table.insert(slots, { frame = frame, parts = parts, corners = corners })
	end
	originX, originY = math.huge, math.huge

	for _, entity in entities do
		for _, pose in entity.poses do
			pose:Destroy()
		end
		entity.poses = {}
		entity.shown = nil
		entity.frame.Size = UDim2.fromOffset(Sprites.WIDTH * pixel, Sprites.HEIGHT * pixel)
	end
end

-- Hanya tile yang terlihat yang ada; kotaknya dipakai ulang saat kamera bergerak.
local function drawTiles(firstX: number, firstY: number)
	originX, originY = firstX, firstY
	for index, slot in slots do
		local tx = firstX + (index - 1) % columns
		local ty = firstY + (index - 1) // columns
		local style = TILES[WorldRules.tileAt(MapConfig, tx, ty) or ""]
		slot.frame.Position = UDim2.fromOffset(tx * tile, ty * tile)
		slot.frame.BackgroundColor3 = if style then style.base else VOID
		for number, part in slot.parts do
			local shape = style and style.parts[number]
			part.Visible = shape ~= nil
			if shape then
				part.Position = UDim2.fromOffset(shape[1] * pixel, shape[2] * pixel)
				part.Size = UDim2.fromOffset(shape[3] * pixel, shape[4] * pixel)
				part.BackgroundColor3 = shape[5]
				slot.corners[number].CornerRadius = UDim.new(shape[6] or 0, 0)
			end
		end
	end
end

local function render(dt: number)
	local now = os.clock()
	local blend = 1 - math.exp(-15 * dt)
	local cameraX, cameraY = MapConfig.spawn.x, MapConfig.spawn.y
	idleFor = if input == 0 then idleFor + dt else 0

	for _, entity in entities do
		if entity.mine then
			-- Prediksi: langsung bergerak, lalu samakan dengan server.
			local x, y = WorldRules.step(MapConfig, entity.x, entity.y, input, math.min(dt, 0.1))
			entity.moving = x ~= entity.x or y ~= entity.y
			entity.x, entity.y = x, y
			if input ~= 0 then
				entity.direction = input
			end
			local dx, dy = entity.targetX - x, entity.targetY - y
			if dx * dx + dy * dy > 4 then
				entity.x, entity.y = entity.targetX, entity.targetY
			elseif idleFor > 0.4 then
				entity.x += dx * blend
				entity.y += dy * blend
			end
			cameraX, cameraY = entity.x, entity.y
		else
			entity.x += (entity.targetX - entity.x) * blend
			entity.y += (entity.targetY - entity.y) * blend
		end
	end

	local size = view.AbsoluteSize
	local left = math.round(size.X / 2 - cameraX * tile)
	local top = math.round(size.Y / 2 - cameraY * tile)
	world.Position = UDim2.fromOffset(left, top)

	local firstX, firstY = math.floor(-left / tile), math.floor(-top / tile)
	if firstX ~= originX or firstY ~= originY then
		drawTiles(firstX, firstY)
	end

	for _, entity in entities do
		local frameName, bob = Sprites.pose(entity.moving, now)
		local pose = buildPose(entity, entity.direction, frameName)
		if entity.shown ~= pose then
			if entity.shown then
				entity.shown.Visible = false
			end
			pose.Visible = true
			entity.shown = pose
		end
		pose.Position = UDim2.fromOffset(0, bob * pixel)
		entity.frame.Position = UDim2.fromOffset(math.round(entity.x * tile), math.round(entity.y * tile))
		entity.frame.ZIndex = 10 + math.floor(entity.y * 10)
	end
end

local function addEntity(id: number, name: string, userId: number, x: number, y: number, direction: number)
	if entities[id] then
		entities[id].frame:Destroy()
	end
	local frame = box(world, nil)
	frame.AnchorPoint = Vector2.new(0.5, 1)
	frame.Size = UDim2.fromOffset(Sprites.WIDTH * pixel, Sprites.HEIGHT * pixel)

	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 1)
	label.Position = UDim2.fromScale(0.5, 0)
	label.Size = UDim2.fromOffset(160, 18)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.Arcade
	label.TextSize = 15
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0
	label.Text = name
	label.Parent = frame

	entities[id] = {
		x = x,
		y = y,
		targetX = x,
		targetY = y,
		direction = direction,
		moving = false,
		mine = userId == Players.LocalPlayer.UserId,
		frame = frame,
		poses = {},
		shown = nil,
	}
end

function WorldController.Init(context: any)
	net = context.net
	events = context.events

	local gui = Instance.new("ScreenGui")
	gui.Name = "World"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	view = box(gui, VOID)
	view.Size = UDim2.fromScale(1, 1)
	view.ClipsDescendants = true
	world = box(view, nil)

	net.on("EntityAdd", addEntity)
	net.on("EntityRemove", function(id: number)
		local entity = entities[id]
		if entity then
			entity.frame:Destroy()
			entities[id] = nil
		end
	end)
	net.on("Snapshot", function(data: buffer)
		for _, state in Snapshot.decode(data) do
			local entity = entities[state.id]
			if entity then
				entity.targetX, entity.targetY = state.x, state.y
				if not entity.mine then
					entity.direction, entity.moving = state.direction, state.moving
				end
			end
		end
	end)

	events.on("moveDirection", function(direction: number)
		input = direction
	end)
end

function WorldController.Start()
	layout()
	view:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
	RunService.RenderStepped:Connect(render)

	-- Kirim arah hanya saat berubah, maksimal sekitar 15 kali per detik.
	local sent, elapsed = 0, 1
	RunService.Heartbeat:Connect(function(dt: number)
		elapsed += dt
		if input ~= sent and elapsed >= 1 / 15 then
			sent, elapsed = input, 0
			net.send("MoveInput", input)
		end
	end)
end

return WorldController
