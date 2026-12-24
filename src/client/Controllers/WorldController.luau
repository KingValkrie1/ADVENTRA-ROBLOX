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
local Atlas = require(World.Atlas)
local AssetConfig = require(World.AssetConfig)

local useAtlas = AssetConfig.atlas ~= ""
local ART = if useAtlas then 24 else 16 -- piksel gambar per tile
local CHARACTER = if useAtlas then Vector2.new(32, 40) else Vector2.new(Sprites.WIDTH, Sprites.HEIGHT)

-- Objek yang digambar di atas tanah: huruf = nama gambar tanah di bawahnya.
local OBJECTS: { [string]: string } = {
	T = ".", b = ".", o = ".", F = ".",
	P = "p", h = "p", m = "p", k = "p", n = "p", G = "p", X = "p",
}

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

-- Warna dasar lalu kotak hiasan { x, y, lebar, tinggi, warna } dalam perenambelasan tile.
local TILES: { [string]: { base: Color3, parts: { any } } } = {
	["."] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 3, 4, 1, 2, rgb(88, 150, 64) },
			{ 11, 11, 1, 2, rgb(88, 150, 64) },
			{ 8, 8, 1, 1, rgb(140, 204, 98) },
		},
	},
	[";"] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 2, 3, 1, 3, rgb(88, 150, 64) },
			{ 4, 4, 1, 2, rgb(88, 150, 64) },
			{ 3, 4, 1, 2, rgb(140, 204, 98) },
			{ 10, 9, 1, 3, rgb(88, 150, 64) },
			{ 12, 10, 1, 2, rgb(88, 150, 64) },
			{ 11, 10, 1, 2, rgb(140, 204, 98) },
		},
	},
	["f"] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 2, 2, 4, 4, rgb(240, 138, 176), 0.5 },
			{ 3, 3, 2, 2, rgb(255, 230, 128), 0.5 },
			{ 9, 6, 4, 4, rgb(255, 255, 255), 0.5 },
			{ 10, 7, 2, 2, rgb(255, 230, 128), 0.5 },
			{ 4, 10, 4, 4, rgb(184, 144, 240), 0.5 },
			{ 5, 11, 2, 2, rgb(255, 230, 128), 0.5 },
		},
	},
	[","] = {
		base = rgb(210, 176, 116),
		parts = {
			{ 2, 3, 3, 2, rgb(188, 154, 98), 0.5 },
			{ 10, 8, 4, 3, rgb(226, 198, 144), 0.5 },
			{ 5, 12, 2, 2, rgb(180, 144, 88), 0.5 },
		},
	},
	["p"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 0, 0, 16, 1, rgb(168, 161, 144) },
			{ 0, 8, 16, 1, rgb(168, 161, 144) },
			{ 4, 0, 1, 8, rgb(168, 161, 144) },
			{ 12, 8, 1, 8, rgb(168, 161, 144) },
			{ 5, 2, 6, 2, rgb(216, 210, 192) },
		},
	},
	["T"] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 2, 12, 12, 4, rgb(80, 130, 60), 0.5 },
			{ 6, 9, 4, 6, rgb(120, 80, 47) },
			{ 0, -3, 16, 15, rgb(36, 92, 48), 0.5 },
			{ 1, -2, 14, 12, rgb(62, 150, 62), 0.5 },
			{ 3, -1, 8, 6, rgb(120, 200, 80), 0.5 },
		},
	},
	["b"] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 1, 11, 14, 4, rgb(80, 130, 60), 0.5 },
			{ 1, 4, 14, 10, rgb(44, 108, 54), 0.5 },
			{ 2, 4, 11, 8, rgb(74, 164, 70), 0.5 },
			{ 4, 5, 5, 3, rgb(134, 208, 90), 0.5 },
			{ 10, 8, 2, 2, rgb(224, 72, 72), 0.5 },
		},
	},
	["o"] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 2, 11, 13, 4, rgb(80, 130, 60), 0.5 },
			{ 2, 4, 12, 10, rgb(110, 110, 124), 0.4 },
			{ 3, 4, 9, 7, rgb(154, 154, 168), 0.4 },
			{ 5, 5, 4, 2, rgb(196, 196, 208), 0.5 },
		},
	},
	["~"] = {
		base = rgb(60, 134, 208),
		parts = {
			{ 2, 4, 5, 1, rgb(156, 205, 242) },
			{ 9, 11, 5, 1, rgb(156, 205, 242) },
			{ 10, 3, 3, 1, rgb(98, 166, 228) },
		},
	},
	["F"] = {
		base = rgb(111, 176, 76),
		parts = {
			{ 2, 3, 3, 12, rgb(138, 92, 52), 0.3 },
			{ 11, 3, 3, 12, rgb(138, 92, 52), 0.3 },
			{ 0, 6, 16, 2, rgb(184, 132, 80) },
			{ 0, 10, 16, 2, rgb(184, 132, 80) },
		},
	},
	["G"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 3, 0, 13, 16, rgb(138, 90, 52) },
			{ 0, -20, 16, 22, rgb(46, 122, 52), 0.5 },
		},
	},
	["X"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 0, 0, 16, 16, rgb(138, 90, 52) },
		},
	},
	["P"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 7, 2, 2, 13, rgb(130, 86, 50) },
			{ 4, 2, 8, 9, rgb(196, 56, 52) },
		},
	},
	["h"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 1, 4, 14, 3, rgb(176, 120, 70) },
			{ 1, 8, 14, 3, rgb(202, 148, 90) },
		},
	},
	["m"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 2, 4, 12, 9, rgb(190, 134, 80), 0.5 },
		},
	},
	["k"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 3, 9, 10, 4, rgb(130, 82, 48) },
			{ 5, 3, 6, 9, rgb(240, 110, 40), 0.5 },
			{ 6, 6, 4, 5, rgb(255, 206, 70), 0.5 },
		},
	},
	["n"] = {
		base = rgb(201, 194, 174),
		parts = {
			{ 3, 3, 10, 8, rgb(190, 134, 80) },
			{ 5, 11, 2, 4, rgb(110, 72, 46) },
			{ 10, 11, 2, 4, rgb(110, 72, 46) },
		},
	},
	["A"] = {
		base = rgb(196, 71, 60),
		parts = {
			{ 0, 4, 16, 1, rgb(142, 44, 44) },
			{ 0, 9, 16, 1, rgb(142, 44, 44) },
			{ 0, 14, 16, 2, rgb(142, 44, 44) },
			{ 3, 5, 1, 4, rgb(142, 44, 44) },
			{ 11, 10, 1, 4, rgb(142, 44, 44) },
			{ 0, 0, 16, 3, rgb(232, 120, 106) },
		},
	},
	["R"] = {
		base = rgb(196, 71, 60),
		parts = {
			{ 0, 4, 16, 1, rgb(142, 44, 44) },
			{ 0, 9, 16, 1, rgb(142, 44, 44) },
			{ 0, 14, 16, 2, rgb(142, 44, 44) },
			{ 3, 5, 1, 4, rgb(142, 44, 44) },
			{ 11, 10, 1, 4, rgb(142, 44, 44) },
			{ 7, 0, 1, 4, rgb(142, 44, 44) },
		},
	},
	["V"] = {
		base = rgb(63, 111, 180),
		parts = {
			{ 0, 4, 16, 1, rgb(42, 74, 128) },
			{ 0, 9, 16, 1, rgb(42, 74, 128) },
			{ 0, 14, 16, 2, rgb(42, 74, 128) },
			{ 3, 5, 1, 4, rgb(42, 74, 128) },
			{ 11, 10, 1, 4, rgb(42, 74, 128) },
			{ 0, 0, 16, 3, rgb(116, 164, 224) },
		},
	},
	["B"] = {
		base = rgb(63, 111, 180),
		parts = {
			{ 0, 4, 16, 1, rgb(42, 74, 128) },
			{ 0, 9, 16, 1, rgb(42, 74, 128) },
			{ 0, 14, 16, 2, rgb(42, 74, 128) },
			{ 3, 5, 1, 4, rgb(42, 74, 128) },
			{ 11, 10, 1, 4, rgb(42, 74, 128) },
			{ 7, 0, 1, 4, rgb(42, 74, 128) },
		},
	},
	["W"] = {
		base = rgb(232, 213, 174),
		parts = {
			{ 0, 0, 16, 2, rgb(122, 90, 64) },
			{ 0, 13, 16, 3, rgb(154, 154, 166) },
			{ 0, 2, 1, 11, rgb(196, 171, 128) },
			{ 7, 4, 1, 7, rgb(210, 188, 146) },
		},
	},
	["J"] = {
		base = rgb(232, 213, 174),
		parts = {
			{ 0, 0, 16, 2, rgb(122, 90, 64) },
			{ 0, 13, 16, 3, rgb(154, 154, 166) },
			{ 0, 2, 1, 11, rgb(196, 171, 128) },
			{ 3, 3, 10, 9, rgb(122, 90, 64), 0.2 },
			{ 4, 4, 8, 7, rgb(142, 208, 240) },
			{ 7, 4, 2, 7, rgb(122, 90, 64) },
			{ 2, 11, 12, 2, rgb(184, 132, 80) },
		},
	},
	["D"] = {
		base = rgb(232, 213, 174),
		parts = {
			{ 0, 0, 16, 2, rgb(122, 90, 64) },
			{ 0, 13, 16, 3, rgb(154, 154, 166) },
			{ 0, 2, 1, 11, rgb(196, 171, 128) },
			{ 3, 3, 10, 13, rgb(92, 58, 36), 0.3 },
			{ 4, 4, 8, 12, rgb(150, 100, 58), 0.2 },
			{ 10, 9, 2, 2, rgb(255, 216, 96), 0.5 },
		},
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
local slots: { { frame: Frame, parts: { Frame }, corners: { any }, ground: any, object: any } } = {}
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

local function sprite(parent: Instance, name: string): any
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.Image = AssetConfig.atlas
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	local rect = Atlas[name]
	image.ImageRectOffset = Vector2.new(rect[1], rect[2])
	image.ImageRectSize = Vector2.new(rect[3], rect[4])
	image.Parent = parent
	return image
end

local function buildPose(entity: Entity, direction: number, frameName: string): Frame
	local key = `{direction}{frameName}`
	local pose = entity.poses[key]
	if pose then
		return pose
	end
	if useAtlas then
		local image = sprite(entity.frame, `hero{direction}{frameName}`)
		image.Size = UDim2.fromScale(1, 1)
		entity.poses[key] = image
		return image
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
	pixel = math.max(1, math.floor(math.min(size.X, size.Y) / (if useAtlas then 160 else 112)))
	tile = ART * pixel
	columns = math.ceil(size.X / tile) + 2
	rows = math.ceil(size.Y / tile) + (if useAtlas then 6 else 2) -- objek tinggi di bawah layar

	for _, slot in slots do
		slot.frame:Destroy()
		if slot.object then
			slot.object:Destroy()
		end
	end
	slots = {}
	for _ = 1, columns * rows do
		local frame = box(world, VOID)
		frame.Size = UDim2.fromOffset(tile, tile)
		local parts, corners, ground, object = {}, {}, nil, nil
		if useAtlas then
			ground = sprite(frame, ".")
			ground.Size = UDim2.fromScale(1, 1)
			-- Objek berada di lapisan dunia supaya bisa diurutkan dengan pemain.
			object = sprite(world, "T")
			object.AnchorPoint = Vector2.new(0.5, 1)
		else
			for index = 1, 8 do
				parts[index] = box(frame, VOID)
				corners[index] = Instance.new("UICorner")
				corners[index].Parent = parts[index]
			end
		end
		table.insert(slots, { frame = frame, parts = parts, corners = corners, ground = ground, object = object })
	end
	originX, originY = math.huge, math.huge

	for _, entity in entities do
		for _, pose in entity.poses do
			pose:Destroy()
		end
		entity.poses = {}
		entity.shown = nil
		entity.frame.Size = UDim2.fromOffset(CHARACTER.X * pixel, CHARACTER.Y * pixel)
	end
end

-- Hanya tile yang terlihat yang ada; kotaknya dipakai ulang saat kamera bergerak.
local function drawTiles(firstX: number, firstY: number)
	originX, originY = firstX, firstY
	for index, slot in slots do
		local tx = firstX + (index - 1) % columns
		local ty = firstY + (index - 1) // columns
		local kind = WorldRules.tileAt(MapConfig, tx, ty)
		if useAtlas then
			local under = OBJECTS[kind or ""]
			local rect = kind and Atlas[under or kind]
			slot.frame.Position = UDim2.fromOffset(tx * tile, ty * tile)
			slot.frame.BackgroundColor3 = VOID
			slot.ground.Visible = rect ~= nil
			if rect then
				slot.ground.ImageRectOffset = Vector2.new(rect[1], rect[2])
				slot.ground.ImageRectSize = Vector2.new(rect[3], rect[4])
			end
			local shape = under and Atlas[kind :: string]
			slot.object.Visible = shape ~= nil
			if shape then
				-- Pohon Induk (128px) selebar 2 tile dan lebih, jadi titik tengahnya di tepi kanan tile G.
				local center = if kind == "G" then tx + 1 else tx + 0.5
				slot.object.ImageRectOffset = Vector2.new(shape[1], shape[2])
				slot.object.ImageRectSize = Vector2.new(shape[3], shape[4])
				slot.object.Size = UDim2.fromOffset(shape[3] * pixel, shape[4] * pixel)
				slot.object.Position = UDim2.fromOffset(center * tile, (ty + 1) * tile)
				slot.object.ZIndex = 10 + math.floor((ty + 0.8) * 10)
			end
			continue
		end
		local style = TILES[kind or ""]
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
	frame.Size = UDim2.fromOffset(CHARACTER.X * pixel, CHARACTER.Y * pixel)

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
