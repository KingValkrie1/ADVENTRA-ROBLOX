--!strict
-- Tes modul murni. Jalankan: luau tests/run.luau
local Loader = require("../src/shared/Framework/Loader")
local RateLimiter = require("../src/shared/Framework/RateLimiter")
local Validate = require("../src/shared/Framework/Validate")
local Rules = require("../src/shared/Character/UsernameRules")
local Registry = require("../src/server/Services/Character/UsernameRegistry")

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

print(`{passed} tes lulus`)
