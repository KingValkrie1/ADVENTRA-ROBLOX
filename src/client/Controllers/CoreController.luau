--!strict
local CoreController = {}

local net: any

function CoreController.Init(context: any)
	net = context.net
	net.on("Welcome", function(version: string)
		print(`[ADVENTRA] Tersambung ke server, versi {version}`)
	end)
end

function CoreController.Start()
	net.send("ClientReady")
end

return CoreController
