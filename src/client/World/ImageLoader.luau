--!strict
-- Membuat gambar di memori (EditableImage) dari data di World/Images, jadi tidak perlu upload asset.
-- Butuh "Allow Mesh / Image APIs" bila Roblox memintanya (Experience Settings > Security).

local AssetService = game:GetService("AssetService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local World = ReplicatedStorage.Shared.World
local ImageCodec = require(World.ImageCodec)

local cache: { [string]: any } = {}
local ImageLoader = {}

-- Mengembalikan Content untuk ImageLabel.ImageContent, atau nil bila gagal.
function ImageLoader.load(name: string): any
	if cache[name] == nil then
		local ok, result = pcall(function(): any
			local packed = (require :: any)((World :: any).Images[name])
			local size = Vector2.new(packed.width, packed.height)
			local image = AssetService:CreateEditableImage({ Size = size })
			assert(image, "memori gambar penuh")
			image:WritePixelsBuffer(Vector2.new(0, 0), size, ImageCodec.pixels(packed))
			return (Content :: any).fromObject(image)
		end)
		if not ok then
			warn(`[ImageLoader] gambar "{name}" gagal dibuat: {result}`)
		end
		cache[name] = if ok then result else false
	end
	return cache[name] or nil
end

return ImageLoader
