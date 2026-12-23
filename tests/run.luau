--!strict
-- Tes modul murni. Jalankan: luau tests/run.luau
local Loader = require("../src/shared/Framework/Loader")
local RateLimiter = require("../src/shared/Framework/RateLimiter")
local Validate = require("../src/shared/Framework/Validate")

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

print(`{passed} tes lulus`)
