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
	label(level, "1", 12)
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

	local function press(object: any, feature: string)
		object.Activated:Connect(function()
			toast.Text = `{feature} belum tersedia`
			toast.Visible = true
			remaining = 1.5
		end)
	end

	local function touchArea(position: UDim2, size: UDim2, feature: string): any
		local object = make("TextButton", gui, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			Size = size,
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
		})
		press(object, feature)
		return object
	end

	-- Tombol bulat: cincin terang, isi bergradasi, ikon di tengah.
	local function orb(position: UDim2, size: number, top: Color3, bottom: Color3, icon: string, feature: string)
		local object = touchArea(position, UDim2.fromOffset(size, size), feature)
		object.BackgroundColor3 = WHITE
		object.BackgroundTransparency = 0.12
		round(object, 0.5)
		shade(object, top, bottom)
		stroke(object, Color3.fromRGB(244, 236, 210), 3, 0.1)
		Icons.draw(object, icon, math.floor(size * 0.66 / 12))
	end

	-- Kanan atas: menu berupa ikon dengan nama di bawahnya.
	local menus = { { "event", "Event" }, { "shop", "Shop" }, { "map", "Map" }, { "bag", "Inventory" }, { "menu", "Menu" } }
	for index, menu in menus do
		local x = -32 - (#menus - index) * 54
		local object = touchArea(UDim2.new(1, x, 0, 26), UDim2.fromOffset(48, 48), menu[2])
		Icons.draw(object, menu[1], 3).Position = UDim2.fromScale(0.5, 0.4)
		label(object, menu[2], 11, { Position = UDim2.fromOffset(-6, 34), Size = UDim2.fromOffset(60, 14) })
	end
	local chat = touchArea(UDim2.new(1, -30, 0, 78), UDim2.fromOffset(44, 44), "Chat")
	Icons.draw(chat, "chat", 3)

	-- Kanan bawah: serang di pojok, skill melingkar di sekitarnya.
	orb(UDim2.new(1, -56, 1, -60), 84, Color3.fromRGB(150, 196, 214), Color3.fromRGB(56, 90, 120), "sword", "Serangan")
	orb(UDim2.new(1, -134, 1, -36), 50, Color3.fromRGB(255, 176, 80), Color3.fromRGB(150, 36, 36), "fire", "Skill")
	orb(UDim2.new(1, -137, 1, -91), 50, Color3.fromRGB(176, 232, 255), Color3.fromRGB(40, 80, 180), "ice", "Skill")
	orb(UDim2.new(1, -104, 1, -137), 50, Color3.fromRGB(196, 150, 255), Color3.fromRGB(80, 40, 140), "bolt", "Skill")
	orb(UDim2.new(1, -46, 1, -142), 46, Color3.fromRGB(150, 214, 150), Color3.fromRGB(40, 110, 80), "hand", "Ambil item")

	-- Bawah: EXP.
	local track = panel(gui, UDim2.new(0, 0, 1, -5), UDim2.new(1, 0, 0, 5), DARK, 0)
	panel(track, UDim2.fromOffset(0, 1), UDim2.new(0, 0, 0, 3), Color3.fromRGB(248, 200, 72), 0)
	label(gui, "EXP 0%", 11, { Position = UDim2.new(0, 190, 1, -22), Size = UDim2.fromOffset(80, 14) })

	context.events.on("characterReady", function(username: string)
		name.Text = username
		gui.Enabled = true
	end)
end

return HudController
