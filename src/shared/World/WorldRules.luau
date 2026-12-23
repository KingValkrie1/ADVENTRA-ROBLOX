--!strict
-- Aturan gerak 2D. Dipakai server (penentu) dan client (prediksi). Satuan: tile, y ke bawah.

local WorldRules = {}

WorldRules.SPEED = 4 -- tile per detik
WorldRules.TICK = 1 / 20 -- langkah simulasi server
-- Kotak tabrakan di sekitar kaki karakter.
local HALF_W = 0.3
local HALF_H = 0.2

export type Map = { rows: { string }, solid: { [string]: boolean } }

-- Arah: 0 diam, 1 bawah, 2 kiri, 3 kanan, 4 atas.
local VECTORS = {
	[0] = { 0, 0 },
	[1] = { 0, 1 },
	[2] = { -1, 0 },
	[3] = { 1, 0 },
	[4] = { 0, -1 },
}

function WorldRules.isDirection(value: any): boolean
	return type(value) == "number" and VECTORS[value] ~= nil
end

function WorldRules.tileAt(map: Map, tx: number, ty: number): string?
	local row = map.rows[ty + 1]
	if not row or tx < 0 or tx >= #row then
		return nil
	end
	return string.sub(row, tx + 1, tx + 1)
end

function WorldRules.blocked(map: Map, x: number, y: number): boolean
	for ty = math.floor(y - HALF_H), math.floor(y + HALF_H) do
		for tx = math.floor(x - HALF_W), math.floor(x + HALF_W) do
			local tile = WorldRules.tileAt(map, tx, ty)
			if tile == nil or map.solid[tile] then
				return true
			end
		end
	end
	return false
end

-- Menggerakkan posisi selama dt detik, berhenti di depan penghalang.
function WorldRules.step(map: Map, x: number, y: number, direction: number, dt: number): (number, number)
	local vector = VECTORS[direction]
	local remaining = WorldRules.SPEED * dt
	while remaining > 0 do
		local distance = math.min(remaining, 0.05)
		local nx, ny = x + vector[1] * distance, y + vector[2] * distance
		if WorldRules.blocked(map, nx, ny) then
			break
		end
		x, y = nx, ny
		remaining -= distance
	end
	return x, y
end

-- Arah 4 penjuru dari geseran joystick.
function WorldRules.directionFromOffset(dx: number, dy: number, deadZone: number): number
	if dx * dx + dy * dy < deadZone * deadZone then
		return 0
	end
	if math.abs(dx) > math.abs(dy) then
		return if dx > 0 then 3 else 2
	end
	return if dy > 0 then 1 else 4
end

return WorldRules
