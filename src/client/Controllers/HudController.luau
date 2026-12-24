--!strict
-- HUD bergaya MMORPG klasik. Tombol dan angka BELUM terhubung ke sistem apa pun:
-- combat, skill, inventory, dan level belum dibuat. Nantinya diteruskan AI 3.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Sprites = require(ReplicatedStorage.Shared.World.Sprites)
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

local function drawPortrait(parent: Instance)
	local rows = Sprites.rows(1, "idle")
	for _, run in Sprites.runs(rows) do
		if run.y < 12 then
			local color = (Sprites.COLORS :: any)[run.color]
			make("Frame", parent, {
				Position = UDim2.fromOffset(2 + run.x * 3, 8 + run.y * 3),
				Size = UDim2.fromOffset(run.length * 3, 3),
				BackgroundColor3 = Color3.fromRGB(color[1], color[2], color[3]),
				BorderSizePixel = 0,
			})
		end
	end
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
		local back = panel(gui, UDim2.fromOffset(40, 12 + (index - 1) * 19), UDim2.fromOffset(150, 16), DARK, 0.5)
		stroke(back, WHITE, 1.5)
		local fill = panel(back, UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4), WHITE, 0.5)
		shade(fill, bar[2] :: Color3, bar[3] :: Color3)
		label(back, bar[1] :: string, 11)
	end
	local portrait = panel(gui, UDim2.fromOffset(8, 6), UDim2.fromOffset(52, 52), WHITE, 0.5)
	shade(portrait, Color3.fromRGB(190, 228, 255), Color3.fromRGB(92, 142, 204))
	stroke(portrait, WHITE, 3)
	drawPortrait(portrait)
	local level = panel(gui, UDim2.fromOffset(16, 49), UDim2.fromOffset(36, 16), DARK, 0.5)
	stroke(level, Color3.fromRGB(255, 208, 72), 1.5)
	label(level, "Lv --", 11)
	local name = label(gui, "", 13, {
		Position = UDim2.fromOffset(68, 50),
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
		local x = -34 - (#menus - index) * 58
		local object = touchArea(UDim2.new(1, x, 0, 30), UDim2.fromOffset(52, 58), `{menu[2]} belum tersedia`)
		Icons.draw(object, menu[1], 2).Position = UDim2.new(0.5, 0, 0, 24)
		label(object, menu[2], 12, { Position = UDim2.fromOffset(-6, 46), Size = UDim2.fromOffset(64, 14) })
	end
	local chat = touchArea(UDim2.new(1, -34, 0, 92), UDim2.fromOffset(48, 48), "Pakai tombol chat Roblox di bar atas")
	Icons.draw(chat, "chat", 2)

	-- Kanan bawah: serang di pojok, tiga skill dan ambil item melingkar (radius 112, jarak 30 derajat).
	orb(UDim2.new(1, -58, 1, -64), 88, "sword", 3, "Serangan belum tersedia")
	orb(UDim2.new(1, -170, 1, -44), 54, "fire", 2, "Skill belum tersedia")
	orb(UDim2.new(1, -154, 1, -119), 54, "ice", 2, "Skill belum tersedia")
	orb(UDim2.new(1, -111, 1, -165), 54, "bolt", 2, "Skill belum tersedia")
	orb(UDim2.new(1, -46, 1, -176), 56, "hand", 2, "Ambil item belum tersedia")

	-- Bawah: EXP.
	local track = panel(gui, UDim2.new(0, 0, 1, -5), UDim2.new(1, 0, 0, 5), DARK, 0)
	panel(track, UDim2.fromOffset(0, 1), UDim2.new(0, 0, 0, 3), Color3.fromRGB(248, 200, 72), 0)
	label(gui, "EXP --", 11, { Position = UDim2.new(0, 190, 1, -22), Size = UDim2.fromOffset(80, 14) })

	context.events.on("characterReady", function(username: string)
		name.Text = username
		gui.Enabled = true
	end)
end

return HudController
