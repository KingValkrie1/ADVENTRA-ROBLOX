--!strict
-- Ikon piksel 12x12 buatan sendiri, disimpan sebagai teks supaya tidak perlu upload gambar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Sprites = require(ReplicatedStorage.Shared.World.Sprites)

local COLORS: { [string]: { number } } = {
	o = { 40, 28, 40 },
	w = { 255, 255, 255 },
	g = { 196, 204, 220 },
	y = { 255, 208, 72 },
	Y = { 214, 146, 40 },
	r = { 224, 74, 66 },
	R = { 160, 44, 52 },
	b = { 96, 180, 244 },
	B = { 48, 112, 196 },
	n = { 164, 108, 62 },
	N = { 112, 70, 42 },
	e = { 108, 196, 90 },
	s = { 255, 214, 170 },
	k = { 96, 92, 110 },
}

local DATA: { [string]: { string } } = {
	up = { "............", "............", "............", ".....kk.....", "....kkkk....", "...kkkkkk...", "..kkkkkkkk..", ".kkkkkkkkkk.", "kkkkkkkkkkkk", "............", "............", "............" },
	down = { "............", "............", "............", "kkkkkkkkkkkk", ".kkkkkkkkkk.", "..kkkkkkkk..", "...kkkkkk...", "....kkkk....", ".....kk.....", "............", "............", "............" },
	left = { "........k...", ".......kk...", "......kkk...", ".....kkkk...", "....kkkkk...", "...kkkkkk...", "...kkkkkk...", "....kkkkk...", ".....kkkk...", "......kkk...", ".......kk...", "........k..." },
	right = { "...k........", "...kk.......", "...kkk......", "...kkkk.....", "...kkkkk....", "...kkkkkk...", "...kkkkkk...", "...kkkkk....", "...kkkk.....", "...kkk......", "...kk.......", "...k........" },
	event = { ".....oo.....", "....oyyo....", "....oyyo....", "oooooyyooooo", "oyyyyyyyyyyo", ".oYyyyyyyYo.", "..oyyyyyyo..", "..oyyyyyyo..", ".oyyYooYyyo.", ".oyYo..oYyo.", ".ooo....ooo.", "............" },
	shop = { "............", ".oooooooooo.", "orwwrrwwrrwo", "orwwrrwwrrwo", ".oooooooooo.", ".onnnnnnnno.", ".onooonbbno.", ".onoNonbbno.", ".onoNonnnno.", ".onoNonnnno.", ".oooooooooo.", "............" },
	map = { "............", ".ooo....ooo.", "oyyyooooyyyo", "oyeyyyyyyryo", "oyeeyyyyryyo", "oyyeerrryyyo", "oyyyyryyybyo", "oyyrryyybbyo", "oyryyyyybyyo", "oyyyooooyyyo", ".ooo....ooo.", "............" },
	bag = { "....oooo....", "...oNooNo...", "..ooooooooo.", ".onnnnnnnnno", ".onNNNNNNNno", ".onnnyynnnno", ".onnnYYnnnno", ".onnnnnnnnno", ".oNnnnnnnnNo", "..oNNNNNNNo.", "...ooooooo..", "............" },
	menu = { "............", ".oooooooooo.", ".oRrrrrrrro.", ".oRryyyyrro.", ".oRrrrrrrro.", ".oRryyyyrro.", ".oRrrrrrrro.", ".oRrrrrrrro.", ".owwwwwwwwo.", ".oooooooooo.", "............", "............" },
	chat = { "............", "..oooooooo..", ".owwwwwwwwo.", "owwwwwwwwwwo", "owBwwBwwBwwo", "owwwwwwwwwwo", ".owwwwwwwwo.", "..ooowwoooo.", "....owwo....", "....owo.....", "....oo......", "............" },
	sword = { ".........ooo", "........owwo", ".......owgwo", "......owgwo.", ".....owgwo..", ".oo.owgwo...", ".oyoowwo....", "..oyywo.....", "...oyyo.....", "..onooyo....", ".onoo.oo....", ".oo........." },
	hand = { "............", "....oo.oo...", "...osso.sso.", ".oo.sso.sso.", "osso.oo..oo.", "osso........", ".oo.ooooo...", "...osssssso.", "..ossssssso.", "..osssssso..", "...oossoo...", "............" },
	fire = { "......o.....", ".....oro....", ".....orro...", "..o.orrro...", ".oroorrrro..", ".orrrryrro..", "orrryyyrrro.", "orryyyyyrro.", "orryywyyrro.", ".oryywwyro..", "..orrrrro...", "...ooooo...." },
	ice = { ".....oo.....", ".o..obbo..o.", "obo.obbo.obo", ".obbobbobbo.", "..obbwwbbo..", "obbbwwwwbbbo", "obbbwwwwbbbo", "..obbwwbbo..", ".obbobbobbo.", "obo.obbo.obo", ".o..obbo..o.", ".....oo....." },
	bolt = { ".......ooo..", "......oyyo..", ".....oyyo...", "....oyyo....", "...oyyyooo..", "..oyyyyyyo..", "..oooyyyo...", ".....oyyo...", "....oyyo....", "....oyo.....", "...oyo......", "...oo......." },
}

local Icons = {}

-- Menggambar ikon di tengah parent. pixel = ukuran satu piksel ikon.
function Icons.draw(parent: Instance, name: string, pixel: number, transparency: number?): Frame
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(12 * pixel, 12 * pixel)
	holder.BackgroundTransparency = 1
	for _, run in Sprites.runs(DATA[name]) do
		local color = COLORS[run.color]
		if color then
			local part = Instance.new("Frame")
			part.BorderSizePixel = 0
			part.BackgroundColor3 = Color3.fromRGB(color[1], color[2], color[3])
			part.BackgroundTransparency = transparency or 0
			part.Position = UDim2.fromOffset(run.x * pixel, run.y * pixel)
			part.Size = UDim2.fromOffset(run.length * pixel, pixel)
			part.Parent = holder
		end
	end
	holder.Parent = parent
	return holder
end

return Icons
