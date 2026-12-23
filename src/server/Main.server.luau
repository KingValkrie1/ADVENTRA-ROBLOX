--!strict
-- Titik masuk server. AI lain TIDAK perlu mengubah file ini:
-- cukup tambahkan ModuleScript baru langsung di folder Services.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Loader = require(ReplicatedStorage.Shared.Framework.Loader)
local Events = require(ReplicatedStorage.Shared.Framework.Events)
local ServerNet = require(script.Parent.Net.ServerNet)

ServerNet.setup()

local entries = {}
local loadErrors = {}
for _, child in script.Parent.Services:GetChildren() do
	if child:IsA("ModuleScript") then
		local ok, result = pcall(require, child)
		if ok then
			table.insert(entries, { name = child.Name, module = result :: any })
		else
			table.insert(loadErrors, `{child.Name}: {result}`)
		end
	end
end

for _, message in Loader.run(entries, { net = ServerNet, events = Events.new() }) do
	table.insert(loadErrors, message)
end
for _, message in loadErrors do
	warn(`[ADVENTRA] {message}`)
end

print(`[ADVENTRA] Server jalan, {#entries} service, {#loadErrors} error`)
