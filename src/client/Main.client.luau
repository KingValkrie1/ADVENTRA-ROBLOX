--!strict
-- Titik masuk client. Tambahkan ModuleScript baru langsung di folder Controllers.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Loader = require(Shared:WaitForChild("Framework"):WaitForChild("Loader"))
local Events = require(Shared:WaitForChild("Framework"):WaitForChild("Events"))
local ClientNet = require(script.Parent:WaitForChild("Net"):WaitForChild("ClientNet"))

local entries = {}
for _, child in script.Parent:WaitForChild("Controllers"):GetChildren() do
	if child:IsA("ModuleScript") then
		local ok, result = pcall(require, child)
		if ok then
			table.insert(entries, { name = child.Name, module = result :: any })
		else
			warn(`[ADVENTRA] {child.Name}: {result}`)
		end
	end
end

for _, message in Loader.run(entries, { net = ClientNet, events = Events.new() }) do
	warn(`[ADVENTRA] {message}`)
end
