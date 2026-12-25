--!strict
-- HUD bergaya MMORPG klasik. Tombol dan angka BELUM terhubung ke sistem apa pun:
-- combat, skill, inventory, dan level belum dibuat. Nantinya diteruskan AI 3.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Art = require(ReplicatedStorage.Shared.World.Art)
local ImageLoader = require(script.Parent.Parent.World.ImageLoader)
local Icons = require(script.Parent.Parent.UI.Icons)

local HudController = {}

local WHITE = Color3.new(1, 1, 1)
local DARK = Color3.fromRGB(40, 34, 48)

local function make(className: string, parent: Instance, properties: { [string]: any }): any
	local object = Instance.new(className)
	for key, value in properties do
		(object :: any)[key] = value
	end
	object.Parent = parent
	return object
end

local function round(parent: Instance, radius: number)
	make("UICorner", parent, { CornerRadius = UDim.new(radius, 0) })
end

local function panel(parent: Instance, position: UDim2, size: UDim2, color: Color3, radius: number): any
	local frame = make("Frame", parent, { Position = position, Size = size, BackgroundColor3 = color, BorderSizePixel = 0 })
	round(frame, radius)
	return frame
end

local function label(parent: Instance, text: string, textSize: number, properties: { [string]: any }?): any
	local object = make("TextLabel", parent, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = text,
		TextSize = textSize,
		Font = Enum.Font.GothamBold,
		TextColor3 = WHITE,
		TextStrokeTransparency = 0.3,
	})
	for key, value in properties or {} do
		object[key] = value
	end
	return object
end

-- Potret = potongan kepala dari sprite kelas pemain.
local function drawPortrait(parent: Instance, class: string)
	local rect = Art.sprites[`{class}1idle`]
	local content = ImageLoader.load("atlas")
	if not content then
		return
	end
	local image = make("ImageLabel", parent, {
		Position = UDim2.fromOffset(2, 2),
		Size = UDim2.new(1, -4, 1, -4),
		BackgroundTransparency = 1,
		ResampleMode = Enum.ResamplerMode.Pixelated,
		ImageRectOffset = Vector2.new(rect[1] + 14, rect[2] + 5),
		ImageRectSize = Vector2.new(32, 32),
	});
	(image :: any).ImageContent = content
end

function HudController.Init(context: any)
	local gui = make("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "Hud",
		ResetOnSpawn = false,
		DisplayOrder = 4,
		Enabled = false,
	})

	-- Kiri atas: potret, level, nama, HP, MP.
	local function shade(object: Instance, top: Color3, bottom: Color3)
		make("UIGradient", object, { Color = ColorSequence.new(top, bottom), Rotation = 90 })
	end
	local function stroke(object: Instance, color: Color3, thickness: number, transparency: number?)
		make("UIStroke", object, {
			Color = color,
			Thickness = thickness,
			Transparency = transparency or 0,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
	end

	local bars = {
		{ "HP", Color3.fromRGB(255, 112, 100), Color3.fromRGB(196, 32, 48) },
		{ "MP", Color3.fromRGB(96, 206, 255), Color3.fromRGB(24, 112, 208) },
	}
	for index, bar in bars do
		local back = panel(gui, UDim2.fromOffset(38, 10 + (index - 1) * 15), UDim2.fromOffset(120, 12), DARK, 0.5)
		stroke(back, WHITE, 1.5)
		local fill = panel(back, UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4), WHITE, 0.5)
		shade(fill, bar[2] :: Color3, bar[3] :: Color3)
		label(back, bar[1] :: string, 9)
	end
	local portrait = panel(gui, UDim2.fromOffset(8, 5), UDim2.fromOffset(44, 44), WHITE, 0.5)
	shade(portrait, Color3.fromRGB(190, 228, 255), Color3.fromRGB(92, 142, 204))
	stroke(portrait, WHITE, 3)
	context.events.on("appearance", function(class: string)
		drawPortrait(portrait, class)
	end)
	local level = panel(gui, UDim2.fromOffset(13, 42), UDim2.fromOffset(34, 14), DARK, 0.5)
	stroke(level, Color3.fromRGB(255, 208, 72), 1.5)
	label(level, "Lv --", 10)
	local name = label(gui, "", 13, {
		Position = UDim2.fromOffset(56, 40),
		Size = UDim2.fromOffset(150, 16),
		TextXAlignment = Enum.TextXAlignment.Left,
	})

	-- Pesan singkat di tengah bawah.
	local toast = label(gui, "", 15, {
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -28),
		Size = UDim2.fromOffset(260, 30),
		BackgroundColor3 = DARK,
		BackgroundTransparency = 0.3,
		Visible = false,
	})
	local remaining = 0
	RunService.Heartbeat:Connect(function(dt: number)
		if remaining > 0 then
			remaining -= dt
			toast.Visible = remaining > 0
		end
	end)

	local function press(object: any, message: string)
		object.Activated:Connect(function()
			toast.Text = message
			toast.Visible = true
			remaining = 1.8
		end)
	end

	local function touchArea(position: UDim2, size: UDim2, message: string): any
		local object = make("TextButton", gui, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			Size = size,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		})
		press(object, message)
		return object
	end

	local function circle(parent: Instance, size: number, color: Color3, transparency: number): any
		local frame = panel(parent, UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(size, size), color, 0.5)
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.BackgroundTransparency = transparency
		return frame
	end

	-- Tombol bulat berlapis: bayangan luar gelap, cincin emas, bagian dalam, lalu ikon.
	local function orb(position: UDim2, size: number, icon: string, pixel: number, message: string)
		local object = touchArea(position, UDim2.fromOffset(size, size), message)
		local outer = circle(object, size, DARK, 0.25)
		stroke(outer, Color3.fromRGB(255, 226, 140), 2)
		local inner = circle(object, size - 8, WHITE, 0.15)
		shade(inner, Color3.fromRGB(124, 150, 190), Color3.fromRGB(36, 44, 72))
		stroke(inner, DARK, 2)
		Icons.draw(object, icon, pixel)
	end

	-- Kanan atas: menu berupa ikon dengan nama di bawahnya.
	local menus = { { "event", "Event" }, { "shop", "Shop" }, { "map", "Map" }, { "bag", "Inventory" }, { "menu", "Menu" } }
	for index, menu in menus do
		local x = -28 - (#menus - index) * 46
		local object = touchArea(UDim2.new(1, x, 0, 24), UDim2.fromOffset(42, 46), `{menu[2]} belum tersedia`)
		Icons.draw(object, menu[1], 1).Position = UDim2.new(0.5, 0, 0, 16)
		label(object, menu[2], 10, { Position = UDim2.fromOffset(-4, 30), Size = UDim2.fromOffset(50, 12) })
	end
	local chat = touchArea(UDim2.new(1, -28, 0, 72), UDim2.fromOffset(40, 40), "Pakai tombol chat Roblox di bar atas")
	Icons.draw(chat, "chat", 1)

	-- Kanan bawah: serang di pojok, tiga skill dan tombol bicara melingkar.
	orb(UDim2.new(1, -48, 1, -52), 68, "sword", 2, "Serangan belum tersedia")
	orb(UDim2.new(1, -132, 1, -34), 44, "fire", 1, "Skill belum tersedia")
	orb(UDim2.new(1, -119, 1, -93), 44, "ice", 1, "Skill belum tersedia")
	orb(UDim2.new(1, -77, 1, -127), 44, "bolt", 1, "Skill belum tersedia")
	local talk = touchArea(UDim2.new(1, -26, 1, -132), UDim2.fromOffset(46, 46), "Belum bisa bicara: dialog NPC belum dibuat")
	local talkBack = circle(talk, 46, Color3.fromRGB(248, 200, 72), 0.1)
	stroke(talkBack, DARK, 2)
	Icons.draw(talk, "hand", 1)
	label(talk, "Bicara", 10, { Position = UDim2.new(0, 0, 1, -8), Size = UDim2.new(1, 0, 0, 12) })

	-- Bawah: EXP.
	local track = panel(gui, UDim2.new(0, 0, 1, -5), UDim2.new(1, 0, 0, 5), DARK, 0)
	panel(track, UDim2.fromOffset(0, 1), UDim2.new(0, 0, 0, 3), Color3.fromRGB(248, 200, 72), 0)
	label(gui, "EXP --", 11, { Position = UDim2.new(0, 160, 1, -20), Size = UDim2.fromOffset(80, 14) })

	context.events.on("characterReady", function(username: string)
		name.Text = username
		gui.Enabled = true
	end)
end

return HudController
