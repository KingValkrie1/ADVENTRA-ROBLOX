--!strict
-- Layar pembuatan karakter SEMENTARA. Tampilan final dikerjakan AI 3.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UsernameRules = require(ReplicatedStorage.Shared.Character.UsernameRules)

local MESSAGES: { [string]: string } = {
	none = "Pilih nama karaktermu",
	invalid = "3-16 karakter: huruf, angka, atau _",
	taken = "Nama sudah dipakai, pilih yang lain",
	filtered = "Nama tidak diizinkan, pilih yang lain",
	error = "Server bermasalah, coba lagi",
}

local CharacterController = {}

local net: any
local events: any

local function make(className: string, parent: Instance, properties: { [string]: any }): any
	local object = Instance.new(className)
	for key, value in properties do
		(object :: any)[key] = value
	end
	object.Parent = parent
	return object
end

function CharacterController.Init(context: any)
	net = context.net
	events = context.events

	local gui = make("ScreenGui", Players.LocalPlayer:WaitForChild("PlayerGui"), {
		Name = "CharacterScreen",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 10,
	})
	local background = make("Frame", gui, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(24, 28, 40),
	})

	local function text(className: string, y: number, label: string): any
		return make(className, background, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, y),
			Size = UDim2.new(0.8, 0, 0, 48),
			Text = label,
			TextSize = 22,
			TextWrapped = true,
			Font = Enum.Font.Arcade,
			TextColor3 = Color3.new(1, 1, 1),
			BackgroundColor3 = Color3.fromRGB(55, 65, 95),
		})
	end

	-- Posisi di bagian atas supaya tidak tertutup keyboard HP.
	local status = text("TextLabel", 0.15, "Memuat...")
	local input = text("TextBox", 0.28, "")
	input.PlaceholderText = "Nama karakter"
	input.ClearTextOnFocus = false
	local button = text("TextButton", 0.41, "Buat Karakter")

	button.Activated:Connect(function()
		if UsernameRules.isValid(input.Text) then
			status.Text = "Memeriksa..."
			net.send("RegisterUsername", input.Text)
		else
			status.Text = MESSAGES.invalid
		end
	end)

	net.on("CharacterState", function(state: string, username: string)
		if state == "ok" or state == "exists" then
			gui.Enabled = false
			events.fire("characterReady", username)
		else
			status.Text = MESSAGES[state] or MESSAGES.error
		end
	end)
end

function CharacterController.Start()
	net.send("RequestCharacter")
end

return CharacterController
