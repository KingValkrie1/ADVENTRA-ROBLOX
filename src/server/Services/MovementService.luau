--!strict
-- Server memegang posisi semua pemain. Client hanya mengirim arah.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local World = ReplicatedStorage.Shared.World
local MapConfig = require(World.MapConfig)
local WorldRules = require(World.WorldRules)
local Snapshot = require(World.Snapshot)

type State = { id: number, name: string, x: number, y: number, direction: number, input: number, moving: boolean }

local MovementService = {}

local net: any
local states: { [Player]: State } = {}
local nextId = 0

local function sendEntity(to: Player, owner: Player, state: State)
	net.send(to, "EntityAdd", state.id, state.name, owner.UserId, state.x, state.y, state.direction)
end

local function add(player: Player, username: string)
	if states[player] then
		return
	end
	nextId = nextId % 65535 + 1
	local state: State = {
		id = nextId,
		name = username,
		x = MapConfig.spawn.x,
		y = MapConfig.spawn.y,
		direction = 1,
		input = 0,
		moving = false,
	}
	states[player] = state
	for other, otherState in states do
		sendEntity(other, player, state)
		if other ~= player then
			sendEntity(player, other, otherState)
		end
	end
end

local function remove(player: Player)
	local state = states[player]
	if not state then
		return
	end
	states[player] = nil
	for other in states do
		net.send(other, "EntityRemove", state.id)
	end
end

local function tick()
	local entities: { State } = {}
	for _, state in states do
		local x, y = WorldRules.step(MapConfig, state.x, state.y, state.input, WorldRules.TICK)
		state.moving = x ~= state.x or y ~= state.y
		state.x, state.y = x, y
		if state.input ~= 0 then
			state.direction = state.input
		end
		table.insert(entities, state)
	end
	for first = 1, #entities, Snapshot.MAX_PER_PACKET do
		local last = math.min(first + Snapshot.MAX_PER_PACKET - 1, #entities)
		local packet = Snapshot.encode(table.move(entities, first, last, 1, {}))
		for player in states do
			net.send(player, "Snapshot", packet)
		end
	end
end

function MovementService.Init(context: any)
	net = context.net
	context.events.on("characterReady", add)
	net.on("MoveInput", function(player: Player, direction: number)
		local state = states[player]
		if state and WorldRules.isDirection(direction) then
			state.input = direction
		end
	end)
	Players.PlayerRemoving:Connect(remove)
end

function MovementService.Start()
	local accumulator = 0
	RunService.Heartbeat:Connect(function(dt: number)
		accumulator = math.min(accumulator + dt, 0.25)
		while accumulator >= WorldRules.TICK do
			accumulator -= WorldRules.TICK
			tick()
		end
	end)
end

return MovementService
