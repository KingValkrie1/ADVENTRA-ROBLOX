--!strict
-- Tes modul murni. Jalankan: luau tests/run.luau
local Loader = require("../src/shared/Framework/Loader")
local RateLimiter = require("../src/shared/Framework/RateLimiter")
local Validate = require("../src/shared/Framework/Validate")
local Rules = require("../src/shared/Character/UsernameRules")
local Registry = require("../src/server/Services/Character/UsernameRegistry")
local MapConfig = require("../src/shared/World/MapConfig")
local WorldRules = require("../src/shared/World/WorldRules")
local Snapshot = require("../src/shared/World/Snapshot")
local Sprites = require("../src/shared/World/Sprites")

local passed = 0
local function check(condition: boolean, label: string)
	assert(condition, "GAGAL: " .. label)
	passed += 1
end

local log: { string } = {}
local errors = Loader.run({
	{ name = "B", module = { Init = function() table.insert(log, "initB") end, Start = function() table.insert(log, "startB") end } },
	{ name = "A", module = { Init = function() table.insert(log, "initA") end } },
	{ name = "C", module = { Init = function() error("rusak") end, Start = function() table.insert(log, "startC") end } },
}, nil)
check(table.concat(log, ",") == "initA,initB,startB", "urutan Init lalu Start, modul rusak dilewati")
check(#errors == 1, "satu error dilaporkan")

local limiter = RateLimiter.new(1, 2)
check(limiter.allow("p", 0), "token 1")
check(limiter.allow("p", 0), "token 2")
check(not limiter.allow("p", 0), "ditolak saat habis")
check(limiter.allow("p", 1), "pulih setelah 1 detik")
check(limiter.allow("q", 0), "pemain lain terpisah")

check(Validate.args({}), "tanpa argumen")
check(not Validate.args({}, 1), "argumen berlebih")
check(Validate.args({ "string", "number" }, "a", 1), "tipe benar")
check(not Validate.args({ "number" }, "1"), "tipe salah")
check(not Validate.args({ "number" }, 0 / 0), "NaN")
check(not Validate.args({ "number" }, math.huge), "tak hingga")
check(not Validate.args({ "string" }, string.rep("x", 201)), "string terlalu panjang")
check(not Validate.args({ "table" }, {}), "table ditolak")
check(not Validate.args({ "number" }, nil), "nil")

-- Username
check(Rules.isValid("abc") and Rules.isValid(string.rep("a", 16)), "panjang 3 dan 16 sah")
check(not Rules.isValid("ab") and not Rules.isValid(string.rep("a", 17)), "panjang 2 dan 17 ditolak")
check(not Rules.isValid("a b") and not Rules.isValid("abc!") and not Rules.isValid("abc\n"), "karakter terlarang")

local failNext: string? = nil
local function store(label: string)
	local data: { [string]: any } = {}
	return {
		data = data,
		GetAsync = function(_, key: string)
			return data[key]
		end,
		UpdateAsync = function(_, key: string, transform: (any) -> any)
			local value = transform(data[key])
			if failNext == label and value ~= nil then
				failNext = nil
				error("DataStore mati")
			end
			if value ~= nil then
				data[key] = value
			end
			return value
		end,
		RemoveAsync = function(_, key: string)
			data[key] = nil
		end,
	}
end

local names, profiles = store("names"), store("profiles")
local registry = Registry.new(names, profiles, Rules)
check(registry.register(1, "Aria") == "ok", "daftar pertama")
check(registry.get(1) == "Aria", "nama tersimpan dengan huruf asli")
check(registry.register(2, "ARIA") == "taken", "tidak case-sensitive")
check(registry.register(1, "Lain") == "exists" and names.data.lain == nil, "nama permanen")
check(registry.register(3, "x") == "invalid", "server menolak nama pendek")
check(registry.register(2, "Bima") == "ok", "pemain yang ditolak bisa pilih nama lain")

failNext = "names"
check(not pcall(registry.register, 4, "Citra") and registry.get(4) == nil, "gagal saat reservasi")
check(registry.register(4, "Citra") == "ok", "coba lagi berhasil")

-- Gagal tepat saat pengesahan: reservasi menggantung harus dilepas saat ganti nama.
local original = profiles.UpdateAsync
local calls = 0
profiles.UpdateAsync = function(self, key, transform)
	calls += 1
	if calls == 2 then
		error("DataStore mati")
	end
	return original(self, key, transform)
end
check(not pcall(registry.register, 5, "Dewa"), "gagal saat pengesahan")
profiles.UpdateAsync = original
check(registry.register(5, "Eka") == "ok" and names.data.dewa == nil, "reservasi lama dilepas")

-- Atlas harus punya gambar untuk setiap huruf map (X = bagian Pohon Induk, tanpa gambar).
local Atlas = require("../src/shared/World/Atlas")
for _, row in MapConfig.rows do
	for x = 1, #row do
		local kind = string.sub(row, x, x)
		check(kind == "X" or Atlas[kind] ~= nil, "gambar tile " .. kind)
	end
end
for direction = 1, 4 do
	for _, frame in { "idle", "stepA", "stepB" } do
		check(Atlas[`hero{direction}{frame}`] ~= nil, "gambar karakter")
	end
end

-- Dunia 2D
for y, row in MapConfig.rows do
	check(#row == #MapConfig.rows[1], "lebar baris map sama " .. y)
	check(MapConfig.solid[string.sub(row, 1, 1)] == true and MapConfig.solid[string.sub(row, -1)] == true, "pinggir map tertutup " .. y)
end
check(not WorldRules.blocked(MapConfig, MapConfig.spawn.x, MapConfig.spawn.y), "spawn bisa dilewati")
local seen: { [string]: boolean } = {}
local stack = { { math.floor(MapConfig.spawn.x), math.floor(MapConfig.spawn.y) } }
while #stack > 0 do
	local cell = table.remove(stack) :: { number }
	local tx, ty = cell[1], cell[2]
	local kind = WorldRules.tileAt(MapConfig, tx, ty)
	if kind and not MapConfig.solid[kind] and not seen[`{tx},{ty}`] then
		seen[`{tx},{ty}`] = true
		for _, step in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do
			table.insert(stack, { tx + step[1], ty + step[2] })
		end
	end
end
for y, row in MapConfig.rows do
	for x = 1, #row do
		if not MapConfig.solid[string.sub(row, x, x)] then
			check(seen[`{x - 1},{y - 1}`] == true, `tile bisa dicapai dari spawn {x},{y}`)
		end
	end
end
local room = { rows = { "#####", "#...#", "#.#.#", "#####" }, solid = { ["#"] = true } }
local x, y = WorldRules.step(room, 1.5, 1.5, 3, 0.1)
check(math.abs(x - 1.9) < 1e-6 and y == 1.5, "gerak kanan sesuai kecepatan")
x = WorldRules.step(room, 1.5, 1.5, 3, 10)
check(x > 3.6 and x < 3.71, "berhenti di tembok kanan, tidak tembus")
x = WorldRules.step(room, 1.5, 1.5, 2, 10)
check(x >= 1.29 and x < 1.36, "tembok kiri")
local _, down = WorldRules.step(room, 2.5, 1.5, 1, 10)
check(down < 1.81, "tidak masuk blok tengah")
check(WorldRules.blocked(room, -1, 1), "luar map tertutup")
check(WorldRules.isDirection(0) and WorldRules.isDirection(4) and not WorldRules.isDirection(5) and not WorldRules.isDirection(1.5), "arah sah")
check(WorldRules.directionFromOffset(1, 1, 14) == 0 and WorldRules.directionFromOffset(30, 5, 14) == 3 and WorldRules.directionFromOffset(-30, 5, 14) == 2 and WorldRules.directionFromOffset(0, -30, 14) == 4 and WorldRules.directionFromOffset(0, 30, 14) == 1, "joystick 4 arah")

local decoded = Snapshot.decode(Snapshot.encode({ { id = 7, x = 12.5, y = 3.25, direction = 4, moving = true } }))
check(#decoded == 1 and decoded[1].id == 7 and decoded[1].x == 12.5 and decoded[1].y == 3.25 and decoded[1].direction == 4 and decoded[1].moving, "snapshot bolak-balik")

for direction = 1, 4 do
	for _, frame in { "idle", "stepA", "stepB" } do
		local rows = Sprites.rows(direction, frame)
		check(#rows == Sprites.HEIGHT, `tinggi sprite {direction} {frame}`)
		for _, row in rows do
			check(#row == Sprites.WIDTH, `lebar sprite {direction} {frame}: {row}`)
		end
		for _, run in Sprites.runs(rows) do
			check((Sprites.COLORS :: any)[run.color] ~= nil, "warna dikenal " .. run.color)
		end
	end
end
check(Sprites.pose(true, 0) == "stepA" and Sprites.pose(true, 0.26) == "stepB" and Sprites.pose(false, 0) == "idle", "animasi")

print(`{passed} tes lulus`)
