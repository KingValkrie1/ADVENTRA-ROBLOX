--!strict
-- Membongkar data gambar di World/Images (dibuat tools/world_art.py).

export type Packed = { width: number, height: number, palette: string, checksum: number, data: { string } }

local ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"

local ImageCodec = {}

local function fromBase64(text: string): buffer
	local values = buffer.create(256)
	for index = 1, 64 do
		buffer.writeu8(values, string.byte(ALPHABET, index), index - 1)
	end
	local source = buffer.fromstring(text)
	local out = buffer.create(#text // 4 * 3)
	local length, bits, count = 0, 0, 0
	for index = 0, #text - 1 do
		local code = buffer.readu8(source, index)
		if code == 61 then -- "="
			break
		end
		bits = bit32.band(bit32.lshift(bits, 6) + buffer.readu8(values, code), 0xFFFFFF)
		count += 6
		if count >= 8 then
			count -= 8
			buffer.writeu8(out, length, bit32.band(bit32.rshift(bits, count), 255))
			length += 1
		end
	end
	local result = buffer.create(length)
	buffer.copy(result, 0, out, 0, length)
	return result
end

-- Nomor warna tiap piksel.
function ImageCodec.indices(packed: Packed): buffer
	local input = fromBase64(table.concat(packed.data))
	local out = buffer.create(packed.width * packed.height)
	local read, write = 0, 0
	while read < buffer.len(input) do
		local control = buffer.readu8(input, read)
		read += 1
		if control < 128 then
			buffer.copy(out, write, input, read, control + 1)
			read += control + 1
			write += control + 1
		else
			local length = control - 125
			local from = write - buffer.readu16(input, read)
			read += 2
			-- Satu per satu karena sumber dan tujuan boleh tumpang tindih.
			for offset = 0, length - 1 do
				buffer.writeu8(out, write + offset, buffer.readu8(out, from + offset))
			end
			write += length
		end
	end
	assert(write == packed.width * packed.height, "data gambar rusak")
	return out
end

-- Piksel RGBA siap dipakai EditableImage:WritePixelsBuffer.
function ImageCodec.pixels(packed: Packed): buffer
	local colors = {}
	for start = 1, #packed.palette, 8 do
		local function byte(offset: number): number
			return tonumber(string.sub(packed.palette, start + offset, start + offset + 1), 16) :: number
		end
		colors[(start - 1) // 8] = byte(0) + byte(2) * 0x100 + byte(4) * 0x10000 + byte(6) * 0x1000000
	end
	local indices = ImageCodec.indices(packed)
	local count = packed.width * packed.height
	local out = buffer.create(count * 4)
	for index = 0, count - 1 do
		buffer.writeu32(out, index * 4, colors[buffer.readu8(indices, index)])
	end
	return out
end

return ImageCodec
