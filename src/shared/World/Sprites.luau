--!strict
-- Sprite pemain sementara (16x18 piksel) sebagai data, jadi tidak perlu upload gambar.
-- AI 3 nantinya mengganti dengan sprite sheet.

local Sprites = {}

Sprites.WIDTH = 16
Sprites.HEIGHT = 18

Sprites.COLORS = {
	o = { 38, 26, 40 },
	h = { 120, 80, 170 },
	H = { 82, 52, 128 },
	l = { 172, 130, 220 },
	s = { 255, 214, 170 },
	b = { 52, 120, 168 },
	B = { 34, 80, 122 },
	y = { 248, 200, 72 },
	r = { 168, 48, 64 },
	n = { 128, 84, 52 },
	e = { 60, 140, 170 },
}

local BODY = {
	down = {
		".....oooooo.....",
		"...oohhhhhhoo...",
		"..ohhllhhhhhho..",
		"..ohlhhhhhhhho..",
		".ohhhhhhhhhhhho.",
		".ohhhshhhhshhho.",
		".oHhssssssssHho.",
		".oHssossssossHo.",
		".oHssessssesHHo.",
		"..ossssssssssoo.",
		"...oossssssoo...",
		"...obbyyyybbo...",
		"..obobbyybbobo..",
		"..osobbbbbboso..",
		"...oonnyynnoo...",
	},
	up = {
		".....oooooo.....",
		"...oohhhhhhoo...",
		"..ohhllhhhhhho..",
		"..ohlhhhhhhhho..",
		".ohhhhhhhhhhhho.",
		".ohhhhhhhhhhhho.",
		".oHhhhhhhhhhhHo.",
		".oHhhhhhhhhhhHo.",
		".oHHhhhhhhhhHHo.",
		"..oHHhhhhhhHHo..",
		"...oHHHHHHHHo...",
		"...orrrrrrrro...",
		"..oborrrrrrobo..",
		"..osorrrrrroso..",
		"...oorrrrrroo...",
	},
	left = {
		".....oooooo.....",
		"...oohhhhhhoo...",
		"..ohllhhhhhhho..",
		"..ohlhhhhhhhhho.",
		".ohhhhhhhhhhhho.",
		".ohhhshhhhhhhho.",
		".ohssssshhhhhHo.",
		".osossssshhhhHo.",
		".osesssssHhhHHo.",
		"..osssssssHHHo..",
		"...oossssooo....",
		"....obyybbrro...",
		"....obbsobrrro..",
		"....obbsobrrro..",
		"....onnnnnorro..",
	},
}

local LEGS = {
	front = {
		idle = { "....oBBooBBo....", "....onnoonno....", "....oooooooo...." },
		stepA = { "....oBBooBBo....", "....onnoooo.....", "....oooo........" },
		stepB = { "....oBBooBBo....", ".....oooonno....", "........oooo...." },
	},
	side = {
		idle = { ".....oBBBBo.....", ".....onnnno.....", ".....oooooo....." },
		stepA = { "....oBBooBBo....", "...onno..onno...", "...ooo....ooo..." },
		stepB = { "......oBBo......", "......onno......", "......oooo......" },
	},
}

export type Run = { x: number, y: number, length: number, color: string }

-- direction: 1 bawah, 2 kiri, 3 kanan, 4 atas. frame: "idle" | "stepA" | "stepB".
function Sprites.rows(direction: number, frame: string): { string }
	local view = if direction == 4 then "up" elseif direction == 1 then "down" else "left"
	local legs = if view == "left" then LEGS.side else LEGS.front
	local rows = table.clone((BODY :: any)[view])
	for _, row in (legs :: any)[frame] do
		table.insert(rows, row)
	end
	if direction == 3 then
		for index, row in rows do
			rows[index] = string.reverse(row)
		end
	end
	return rows
end

-- Piksel sewarna yang berjejer digabung, supaya jumlah objek di layar sedikit.
function Sprites.runs(rows: { string }): { Run }
	local runs: { Run } = {}
	for y, row in rows do
		local x = 1
		while x <= #row do
			local color = string.sub(row, x, x)
			local finish = x
			while string.sub(row, finish + 1, finish + 1) == color do
				finish += 1
			end
			if color ~= "." then
				table.insert(runs, { x = x - 1, y = y - 1, length = finish - x + 1, color = color })
			end
			x = finish + 1
		end
	end
	return runs
end

-- Mengembalikan frame dan geseran vertikal (piksel sprite) untuk waktu tertentu.
function Sprites.pose(moving: boolean, time: number): (string, number)
	if moving then
		local cycle = { "stepA", "idle", "stepB", "idle" }
		return cycle[math.floor(time * 8) % 4 + 1], 0
	end
	return "idle", math.floor(time * 2) % 2
end

return Sprites
