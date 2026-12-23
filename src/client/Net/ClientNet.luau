--!strict
-- Pintu remote di client.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Remotes = require(ReplicatedStorage.Shared.Net.Remotes)

local ClientNet = {}

local function get(name: string): any
	local folder = ReplicatedStorage:WaitForChild(Remotes.FOLDER_NAME)
	return folder:WaitForChild(name)
end

function ClientNet.on(name: string, handler: (...any) -> ())
	get(name).OnClientEvent:Connect(handler)
end

function ClientNet.send(name: string, ...: any)
	get(name):FireServer(...)
end

return ClientNet
