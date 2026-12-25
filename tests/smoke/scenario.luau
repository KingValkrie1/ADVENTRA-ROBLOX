local problems = {}
local function warnings(message)
	if not string.find(message, "DataStore tidak tersedia") then table.insert(problems, message) end
	print("WARN", message)
end

local Shared = M.node("Folder", "Shared")
local Server = M.node("Folder", "Server")
local Client = M.node("Folder", "Client")
local paths = {}
local roots = { shared = Shared, server = Server, client = Client }
for path in SOURCES do
	local parts = string.split(path, "/")
	local parent = roots[parts[1]]
	for index = 2, #parts - 1 do
		local folder = parent:FindFirstChild(parts[index])
		if not folder then
			folder = M.node("Folder", parts[index])
			folder.Parent = parent
		end
		parent = folder
	end
	local file = parts[#parts]
	local class = if string.find(file, ".server.", 1, true) then "Script" elseif string.find(file, ".client.", 1, true) then "LocalScript" else "ModuleScript"
	local module = M.node(class, string.split(file, ".")[1])
	module.Parent = parent
	paths[module] = path
end

local ReplicatedStorage = M.node("ReplicatedStorage")
Shared.Parent = ReplicatedStorage
local RunServer = { Heartbeat = M.signal(), IsStudio = function() return true end }
local Players = { PlayerRemoving = M.signal() }
local DataStores = { GetDataStore = function() error("belum dipublish") end }
local TextService = { FilterStringAsync = function(_, text) return { GetNonChatStringForBroadcastAsync = function() return text end } end }

local clients = {}
local written = 0
local AssetService = { CreateEditableImage = function()
	return { WritePixelsBuffer = function() written += 1 end }
end }

local function udim2(x, ox, y, oy) return { X = { Scale = x, Offset = ox }, Y = { Scale = y, Offset = oy } } end
local UDim2 = { new = udim2, fromScale = function(x, y) return udim2(x, 0, y, 0) end, fromOffset = function(x, y) return udim2(0, x, 0, y) end }
local Color3 = {
	new = function(r, g, b) return { (r or 0) * 255, (g or 0) * 255, (b or 0) * 255 } end,
	fromRGB = function(r, g, b) return { r, g, b } end,
}
local ColorSequence = { new = function(a, b) return { a, b } end }
local Vector2 = { new = M.vec }
local UDim = { new = function() return {} end }

local function environment(game, Instance)
	local cache = {}
	local function load(module)
		if cache[module] == nil then
			local source = SOURCES[paths[module]]
			cache[module] = source(module, load, game, Instance, M.Enum, UDim2, UDim, Vector2, Color3, warnings, ColorSequence) or true
		end
		return cache[module]
	end
	return load
end

local function makeRemote(class)
	local remote = M.node(class)
	remote.OnServerEvent = M.signal(true)
	local perClient = {}
	remote._props.channel = function(player)
		perClient[player] = perClient[player] or M.signal(true)
		return perClient[player]
	end
	remote._props.FireClient = function(_, player, ...) remote.channel(player):Fire(...) end
	return remote
end

local serverServices = { Players = Players, ReplicatedStorage = ReplicatedStorage, RunService = RunServer, DataStoreService = DataStores, TextService = TextService }
local serverGame = { GetService = function(_, name) return assert(serverServices[name], name) end }
local serverInstance = { new = function(class)
	return if string.find(class, "RemoteEvent") then makeRemote(class) else M.node(class)
end }
environment(serverGame, serverInstance)(Server.Main)

local function join(userId, name)
	local player = { UserId = userId, Name = name, Parent = Players }
	local playerGui = M.node("PlayerGui")
	player.WaitForChild = function() return playerGui end
	local run = { Heartbeat = M.signal(), RenderStepped = M.signal() }
	local input = M.node("UserInputService")

	-- Remote dilihat dari sisi client.
	local folder = M.node("Folder", "Remotes")
	for _, remote in ReplicatedStorage.Remotes:GetChildren() do
		local proxy = M.node(remote.ClassName, remote.Name)
		proxy.OnClientEvent = remote.channel(player)
		proxy._props.FireServer = function(_, ...) remote.OnServerEvent:Fire(player, ...) end
		proxy.Parent = folder
	end
	local storage = { Shared = Shared, WaitForChild = function(_, child) return if child == "Remotes" then folder else Shared end }
	local services = { Players = { LocalPlayer = player }, ReplicatedStorage = storage, RunService = run, UserInputService = input, AssetService = AssetService }
	local game = { GetService = function(_, service) return assert(services[service], service) end }

	-- Salinan folder Client untuk tiap pemain tidak perlu: modul dimuat ulang per environment.
	environment(game, { new = M.node })(Client.Main)

	local client = { player = player, gui = playerGui, run = run, input = input }
	table.insert(clients, client)
	return client
end

local function find(root, predicate)
	for _, child in root:GetChildren() do
		if predicate(child) then return child end
		local found = find(child, predicate)
		if found then return found end
	end
	return nil
end

local function avatar(client, name)
	local label = find(client.gui.World, function(n) return n.ClassName == "TextLabel" and n.Text == name end)
	return label and label.Parent
end

local function frames(seconds)
	for _ = 1, math.round(seconds * 60) do
		RunServer.Heartbeat:Fire(1 / 60)
		for _, client in clients do
			client.run.Heartbeat:Fire(1 / 60)
			client.run.RenderStepped:Fire(1 / 60)
		end
	end
end

local checks = 0
local function check(ok, label)
	assert(ok, "GAGAL: " .. label)
	checks += 1
end

local function register(client, name)
	local screen = client.gui.CharacterScreen
	find(screen, function(n) return n.ClassName == "TextBox" end).Text = name
	find(screen, function(n) return n.ClassName == "TextButton" end).Activated:Fire()
end

local a = join(1, "akun1")
check(a.gui.CharacterScreen.Enabled ~= false, "layar nama tampil")
check(written == 5, "lima gambar dibuat di memori")
register(a, "Aria")
check(a.gui.CharacterScreen.Enabled == false, "layar nama ditutup")
check(a.gui.Keypad.Enabled == true, "keypad tampil")
check(a.gui.Hud.Enabled == true, "HUD tampil")
find(a.gui.Hud, function(n) return n.ClassName == "TextButton" end).Activated:Fire()
frames(0.5)
check(find(a.gui.Hud, function(n) return n.Text == "Event belum tersedia" end) ~= nil, "tombol kosong memberi tahu")
check(avatar(a, "Aria") ~= nil, "karakter sendiri tergambar")
local startX = avatar(a, "Aria").Position.X.Offset

local b = join(2, "akun2")
register(b, "Bima")
frames(0.5)
check(avatar(a, "Bima") ~= nil and avatar(b, "Aria") ~= nil and avatar(b, "Bima") ~= nil, "dua pemain saling terlihat")

local key = { KeyCode = M.Enum.KeyCode.D, UserInputType = M.Enum.UserInputType.Keyboard }
a.input.InputBegan:Fire(key, false)
frames(1)
a.input.InputEnded:Fire(key, false)
frames(1)
local moved = avatar(a, "Aria").Position.X.Offset - startX
check(moved > 3 * 36 and moved < 5 * 36, "WASD: maju sekitar 4 tile, dapat " .. moved)
check(math.abs(avatar(b, "Aria").Position.X.Offset - avatar(a, "Aria").Position.X.Offset) <= 4, "pemain lain melihat posisi yang sama")

-- Keypad: tekan di bawah pusat pad lalu lepas.
local pad = a.gui.Keypad:GetChildren()[1]
pad.AbsoluteSize, pad.AbsolutePosition = M.vec(130, 130), M.vec(35, 205)
local touch = { UserInputType = M.Enum.UserInputType.Touch, Position = { X = 100, Y = 310 }, KeyCode = M.Enum.KeyCode.Unknown }
local beforeY = avatar(a, "Aria").Position.Y.Offset
pad.InputBegan:Fire(touch)
frames(0.5)
a.input.InputEnded:Fire(touch, false)
frames(1)
check(avatar(a, "Aria").Position.Y.Offset > beforeY + 36, "keypad bergerak ke bawah")

local rest = avatar(a, "Aria").Position.Y.Offset
frames(1)
check(avatar(a, "Aria").Position.Y.Offset == rest, "diam setelah dilepas")

-- Tahan ke kanan lama: harus berhenti di tembok/pohon, tidak keluar map (48 tile).
a.input.InputBegan:Fire(key, false)
frames(12)
check(avatar(a, "Aria").Position.X.Offset < 47 * 36, "tabrakan menahan pemain")

Players.PlayerRemoving:Fire(b.player)
check(avatar(a, "Bima") == nil, "pemain keluar dihapus")
check(#problems == 0, "tidak ada peringatan selain DataStore")
print(`{checks} cek simulasi lulus`)
