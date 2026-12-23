--!strict
-- Memeriksa data kiriman client. Client tidak pernah dipercaya.

local Validate = {}

Validate.MAX_STRING = 200

local function isValid(value: any, expected: string): boolean
	if typeof(value) ~= expected then
		return false
	end
	if expected == "number" then
		-- tolak NaN dan tak hingga
		return value == value and math.abs(value) ~= math.huge
	end
	if expected == "string" then
		return #value <= Validate.MAX_STRING
	end
	-- table harus divalidasi khusus, jadi tidak diterima di sini
	return expected ~= "table"
end

-- spec: daftar tipe argumen, contoh { "string", "number" }
function Validate.args(spec: { string }, ...: any): boolean
	if select("#", ...) ~= #spec then
		return false
	end
	for index, expected in spec do
		if not isValid((select(index, ...)), expected) then
			return false
		end
	end
	return true
end

return Validate
