--!strict
-- Handshake: bukti bahwa server dan client tersambung.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GameConfig = require(ReplicatedStorage.Shared.Config.GameConfig)

local CoreService = {}

local net: any

function CoreService.Init(context: any)
	net = context.net
	net.on("ClientReady", function(player: Player)
		print(`[ADVENTRA] {player.Name} siap`)
		net.send(player, "Welcome", GameConfig.Version)
	end)
end

return CoreService
