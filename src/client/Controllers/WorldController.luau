--!strict
-- Menggambar dunia 2D: tanah, benda, NPC, pemain, dan kamera.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local World = ReplicatedStorage.Shared.World
local MapConfig = require(World.MapConfig)
local WorldRules = require(World.WorldRules)
local Snapshot = require(World.Snapshot)
local Art = require(World.Art)
local ImageLoader = require(script.Parent.Parent.World.ImageLoader)

local VOID = Color3.fromRGB(20, 24, 30)
local NPC_COLOR = Color3.fromRGB(255, 222, 110)

type Entity = {
	x: number,
	y: number,
	targetX: number,
	targetY: number,
	direction: number,
	facing: number,
	moving: boolean,
	mine: boolean,
	class: string,
	frame: Frame,
	image: any,
	label: any,
	shown: string,
}

local WorldController = {}

local net: any
local events: any
local entities: { [number]: Entity } = {}
local view: Frame
local world: Frame
local atlas: any = nil
local grounds: { any } = {}
local props: { { image: any, item: Art.Item } } = {}
local folk: { { frame: Frame, image: any, label: any, npc: Art.Npc, shown: string } } = {}
local pixel = 2 -- ukuran satu piksel gambar di layar
local tile = Art.tile * 2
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

local function imageLabel(parent: Instance, content: any): any
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.ResampleMode = Enum.ResamplerMode.Pixelated
	if content then
		(image :: any).ImageContent = content
	end
	image.Parent = parent
	return image
end

local function setSprite(image: any, name: string)
	local rect = Art.sprites[name]
	image.ImageRectOffset = Vector2.new(rect[1], rect[2])
	image.ImageRectSize = Vector2.new(rect[3], rect[4])
end

local function nameTag(parent: Instance, text: string, color: Color3): any
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(0.5, 0)
	label.Size = UDim2.fromOffset(160, 16)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = text
	label.Parent = parent
	return label
end

local function sizeCharacter(image: any, label: any)
	image.Size = UDim2.fromOffset(Art.frame.w * pixel, Art.frame.h * pixel)
	image.Position = UDim2.fromOffset(-Art.frame.ax * pixel, -Art.frame.ay * pixel)
	label.Position = UDim2.fromOffset(0, 3 * pixel)
end

-- Ukuran mengikuti layar: kira-kira 10 tile pada sisi terpendek, dibulatkan per setengah piksel.
local function layout()
	local size = view.AbsoluteSize
	pixel = math.max(1, math.floor(math.min(size.X, size.Y) / 240 * 2) / 2)
	tile = Art.tile * pixel
	for index, image in grounds do
		local chunk = Art.ground[index]
		image.Position = UDim2.fromOffset(chunk.x * tile, chunk.y * tile)
		image.Size = UDim2.fromOffset(chunk.w * tile, chunk.h * tile)
	end
	for _, prop in props do
		local rect = Art.sprites[prop.item.name]
		prop.image.Size = UDim2.fromOffset(rect[3] * pixel, rect[4] * pixel)
		prop.image.Position = UDim2.fromOffset(math.round(prop.item.x * tile), math.round(prop.item.y * tile))
	end
	for _, someone in folk do
		someone.frame.Position = UDim2.fromOffset(math.round(someone.npc.x * tile), math.round(someone.npc.y * tile))
		sizeCharacter(someone.image, someone.label)
	end
	for _, entity in entities do
		sizeCharacter(entity.image, entity.label)
	end
end

-- Dipakai bila gambar detail tidak bisa dibuat: beri tahu pemain dan tampilkan peta polos.
local function buildFallback()
	for ty, row in MapConfig.rows do
		for tx = 1, #row do
			local kind = string.sub(row, tx, tx)
			if MapConfig.solid[kind] then
				local block = box(world, if kind == "~" then Color3.fromRGB(62, 140, 214) else Color3.fromRGB(46, 96, 52))
				block.Position = UDim2.fromScale((tx - 1) / #row, (ty - 1) / #MapConfig.rows)
				block.Size = UDim2.fromScale(1 / #row, 1 / #MapConfig.rows)
			end
		end
	end
	local notice = nameTag(view, "Gambar detail gagal dimuat. Aktifkan Allow Mesh / Image APIs, lalu Play lagi.", NPC_COLOR)
	notice.Position = UDim2.new(0.5, 0, 0.28, 0)
	notice.Size = UDim2.new(0.9, 0, 0, 40)
	notice.TextWrapped = true
	notice.ZIndex = 1000
end

local function buildScenery()
	atlas = ImageLoader.load("atlas")
	local complete = atlas ~= nil
	for _, chunk in Art.ground do
		local content = ImageLoader.load(chunk.name)
		complete = complete and content ~= nil
		local image = imageLabel(world, content)
		image.ZIndex = 1
		table.insert(grounds, image)
	end
	if not complete then
		buildFallback()
		return
	end
	for _, item in Art.objects do
		local image = imageLabel(world, atlas)
		image.AnchorPoint = Vector2.new(0.5, 1)
		setSprite(image, item.name)
		image.ZIndex = if item.flat then 2 else 10 + math.floor(item.y * 10)
		table.insert(props, { image = image, item = item })
	end
	for _, npc in Art.npcs do
		local frame = box(world, nil)
		frame.ZIndex = 10 + math.floor(npc.y * 10)
		local image = imageLabel(frame, atlas)
		setSprite(image, `npc_{npc.id}1`)
		local label = nameTag(frame, npc.title, NPC_COLOR)
		table.insert(folk, { frame = frame, image = image, label = label, npc = npc, shown = "" })
	end
end

local function frameName(entity: Entity, now: number): string
	if entity.moving then
		return `{entity.class}{entity.facing}walk{math.floor(now * 8) % 4 + 1}`
	end
	return `{entity.class}{entity.facing}{if math.floor(now * 2) % 2 == 0 then "idle" else "idle2"}`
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

	-- Kamera mengikuti pemain tetapi tidak keluar dari peta.
	local size = view.AbsoluteSize
	local mapWidth, mapHeight = #MapConfig.rows[1] * tile, #MapConfig.rows * tile
	local left = math.round(math.clamp(size.X / 2 - cameraX * tile, math.min(0, size.X - mapWidth), 0))
	local top = math.round(math.clamp(size.Y / 2 - cameraY * tile, math.min(0, size.Y - mapHeight), 0))
	world.Position = UDim2.fromOffset(left, top)
	world.Size = UDim2.fromOffset(mapWidth, mapHeight)

	for _, entity in entities do
		if entity.direction >= 1 and entity.direction <= 4 then
			entity.facing = entity.direction
		end
		local name = frameName(entity, now)
		if entity.shown ~= name then
			entity.shown = name
			setSprite(entity.image, name)
		end
		entity.frame.Position = UDim2.fromOffset(math.round(entity.x * tile), math.round(entity.y * tile))
		entity.frame.ZIndex = 10 + math.floor(entity.y * 10)
	end

	for index, someone in folk do
		local name = `npc_{someone.npc.id}{math.floor(now * 1.5 + index * 0.37) % 2 + 1}`
		if someone.shown ~= name then
			someone.shown = name
			setSprite(someone.image, name)
		end
	end
end

local function addEntity(id: number, name: string, userId: number, x: number, y: number, direction: number)
	if entities[id] then
		entities[id].frame:Destroy()
	end
	local frame = box(world, nil)
	local mine = userId == Players.LocalPlayer.UserId
	-- Penampilan sementara bergantung pada nomor pemain sampai pemilihan kelas dibuat.
	local class = Art.classes[(id - 1) % #Art.classes + 1]
	local image = imageLabel(frame, atlas)
	local label = nameTag(frame, name, Color3.new(1, 1, 1))
	sizeCharacter(image, label)
	if not atlas then
		image.BackgroundTransparency = 0.3
	end

	entities[id] = {
		x = x,
		y = y,
		targetX = x,
		targetY = y,
		direction = direction,
		facing = 1,
		moving = false,
		mine = mine,
		class = class,
		frame = frame,
		image = image,
		label = label,
		shown = "",
	}
	if mine then
		events.fire("appearance", class)
	end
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
	buildScenery()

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
