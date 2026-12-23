--!strict
-- Posisi semua entity dipadatkan ke buffer: 7 byte per entity.
-- UnreliableRemoteEvent punya batas ukuran (sekitar 900 byte), jadi satu paket maksimal 120 entity.

local Snapshot = {}

Snapshot.MAX_PER_PACKET = 120
local SIZE = 7

export type Entity = { id: number, x: number, y: number, direction: number, moving: boolean }

-- x dan y harus di bawah 256 tile.
function Snapshot.encode(entities: { any }): buffer
	local data = buffer.create(#entities * SIZE)
	for index, entity: Entity in entities do
		local at = (index - 1) * SIZE
		buffer.writeu16(data, at, entity.id)
		buffer.writeu16(data, at + 2, math.round(entity.x * 256))
		buffer.writeu16(data, at + 4, math.round(entity.y * 256))
		buffer.writeu8(data, at + 6, entity.direction + (if entity.moving then 8 else 0))
	end
	return data
end

function Snapshot.decode(data: buffer): { Entity }
	local entities: { Entity } = {}
	for at = 0, buffer.len(data) - SIZE, SIZE do
		local flags = buffer.readu8(data, at + 6)
		table.insert(entities, {
			id = buffer.readu16(data, at),
			x = buffer.readu16(data, at + 2) / 256,
			y = buffer.readu16(data, at + 4) / 256,
			direction = flags % 8,
			moving = flags >= 8,
		})
	end
	return entities
end

return Snapshot
