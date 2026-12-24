--!strict
-- HUD bergaya MMORPG klasik. Tombol dan angka BELUM terhubung ke sistem apa pun:
-- combat, skill, inventory, dan level belum dibuat. Nantinya diteruskan AI 3.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Sprites = require(ReplicatedStorage.Shared.World.Sprites)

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

	-- Kiri atas: HP, MP, potret, level, nama.
	for index, bar in { { "HP", Color3.fromRGB(226, 62, 62) }, { "MP", Color3.fromRGB(40, 158, 232) } } do
		local back = panel(gui, UDim2.fromOffset(52, 8 + (index - 1) * 21), UDim2.fromOffset(142, 19), DARK, 0.5)
		local fill = panel(back, UDim2.fromOffset(2, 2), UDim2.new(1, -4, 1, -4), bar[2] :: Color3, 0.5)
		label(fill, `{bar[1]} -- / --`, 12)
	end
	local portrait = panel(gui, UDim2.fromOffset(8, 4), UDim2.fromOffset(52, 52), Color3.fromRGB(150, 196, 232), 0.5)
	drawPortrait(portrait)
	local level = panel(gui, UDim2.fromOffset(14, 52), UDim2.fromOffset(40, 17), DARK, 0.4)
	label(level, "Lv 1", 12)
	local name = label(gui, "", 13, {
		Position = UDim2.fromOffset(64, 50),
		Size = UDim2.fromOffset(150, 18),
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

	local function button(position: UDim2, size: number, color: Color3, text: string, feature: string)
		local object = make("TextButton", gui, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = position,
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.1,
			Text = text,
			TextSize = if size > 70 then 18 else 12,
			Font = Enum.Font.GothamBold,
			TextColor3 = WHITE,
			TextStrokeTransparency = 0.3,
			AutoButtonColor = true,
		})
		round(object, 0.5)
		make("UIStroke", object, { Color = WHITE, Thickness = 2, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
		object.Activated:Connect(function()
			toast.Text = `{feature} belum tersedia`
			toast.Visible = true
			remaining = 1.5
		end)
	end

	-- Kanan atas: menu.
	local menus = { { "★", "Event" }, { "$", "Shop" }, { "✚", "Map" }, { "▣", "Inventory" }, { "≡", "Menu" } }
	for index, menu in menus do
		local x = -30 - (#menus - index) * 54
		button(UDim2.new(1, x, 0, 24), 40, Color3.fromRGB(150, 98, 52), menu[1], menu[2])
		label(gui, menu[2], 11, { Position = UDim2.new(1, x - 30, 0, 44), Size = UDim2.fromOffset(60, 14) })
	end
	button(UDim2.new(1, -30, 0, 86), 38, Color3.fromRGB(80, 90, 130), "Chat", "Chat")

	-- Kanan bawah: serang di pojok, skill melingkar di sekitarnya.
	button(UDim2.new(1, -58, 1, -62), 84, Color3.fromRGB(70, 130, 140), "Serang", "Serangan")
	button(UDim2.new(1, -142, 1, -36), 52, Color3.fromRGB(150, 60, 50), "Skill 1", "Skill")
	button(UDim2.new(1, -146, 1, -94), 52, Color3.fromRGB(50, 100, 180), "Skill 2", "Skill")
	button(UDim2.new(1, -112, 1, -144), 52, Color3.fromRGB(150, 60, 50), "Skill 3", "Skill")
	button(UDim2.new(1, -52, 1, -144), 52, Color3.fromRGB(90, 140, 90), "Ambil", "Ambil item")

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
