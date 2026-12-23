--!strict
-- Character Username: server yang memutuskan, client hanya meminta.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local UsernameRules = require(ReplicatedStorage.Shared.Character.UsernameRules)
local UsernameRegistry = require(script.Parent.Character.UsernameRegistry)
local Stores = require(script.Parent.Character.Stores)

local UsernameService = {}

local net: any
local events: any
local registry: any = nil
local busy: { [Player]: boolean } = {}

local function getRegistry()
	if not registry then
		local names, profiles = Stores.open()
		-- Bisa saja request lain sudah membuatnya selagi kita menunggu.
		registry = registry or UsernameRegistry.new(names, profiles, UsernameRules)
	end
	return registry
end

-- Teks buatan pemain yang dilihat pemain lain wajib lolos filter Roblox.
local function passesFilter(player: Player, name: string): boolean
	local result = TextService:FilterStringAsync(name, player.UserId)
	return result:GetNonChatStringForBroadcastAsync() == name
end

local function handle(player: Player, action: () -> (string, string?))
	if busy[player] then
		return
	end
	busy[player] = true
	local ok, status, username = pcall(action)
	busy[player] = nil
	if not ok then
		warn(`[ADVENTRA] Username {player.UserId}: {status}`)
		status, username = "error", nil
	end
	if player.Parent then
		net.send(player, "CharacterState", status, username or "")
		if status == "ok" or status == "exists" then
			events.fire("characterReady", player, username)
		end
	end
end

function UsernameService.Init(context: any)
	net = context.net
	events = context.events

	net.on("RequestCharacter", function(player: Player)
		handle(player, function()
			local username = getRegistry().get(player.UserId)
			return if username then "exists" else "none", username
		end)
	end)

	net.on("RegisterUsername", function(player: Player, name: string)
		handle(player, function()
			if not UsernameRules.isValid(name) then
				return "invalid", nil
			end
			local existing = getRegistry().get(player.UserId)
			if existing then
				return "exists", existing
			end
			if not passesFilter(player, name) then
				return "filtered", nil
			end
			return getRegistry().register(player.UserId, name)
		end)
	end)

	Players.PlayerRemoving:Connect(function(player)
		busy[player] = nil
	end)
end

return UsernameService
