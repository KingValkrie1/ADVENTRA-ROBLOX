--!strict
-- Satu-satunya pintu remote di server: membuat remote, membatasi, dan memvalidasi.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Remotes = require(Shared.Net.Remotes)
local RateLimiter = require(Shared.Framework.RateLimiter)
local Validate = require(Shared.Framework.Validate)

local ServerNet = {}

local definitions = Remotes.all()
local events: { [string]: any } = {}
local handled: { [string]: boolean } = {}

function ServerNet.setup()
	local folder = Instance.new("Folder")
	folder.Name = Remotes.FOLDER_NAME
	for name, definition in definitions do
		local event: any = Instance.new(if definition.unreliable then "UnreliableRemoteEvent" else "RemoteEvent")
		event.Name = name
		event.Parent = folder
		events[name] = event
	end
	folder.Parent = ReplicatedStorage
end

function ServerNet.on(name: string, handler: (player: Player, ...any) -> ())
	local definition = definitions[name]
	assert(definition and definition.direction == "toServer", `Bukan remote toServer: {name}`)
	assert(not handled[name], `Handler ganda: {name}`)
	handled[name] = true

	local limiter = RateLimiter.new(definition.rate or 5, definition.burst or 10)
	local spec = definition.args or {}

	events[name].OnServerEvent:Connect(function(player: Player, ...: any)
		if not limiter.allow(player, os.clock()) then
			return
		end
		if not Validate.args(spec, ...) then
			return
		end
		handler(player, ...)
	end)

	Players.PlayerRemoving:Connect(limiter.forget)
end

function ServerNet.send(player: Player, name: string, ...: any)
	local definition = definitions[name]
	assert(definition and definition.direction == "toClient", `Bukan remote toClient: {name}`)
	events[name]:FireClient(player, ...)
end

return ServerNet
