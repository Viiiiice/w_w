-- Texture
-- The fine striped pattern behind the pages and the selected tab.
-- Container: ReplicatedStorage.Sense

local AssetService = game:GetService("AssetService")

local Theme = require(script.Parent.Theme)
local Util = require(script.Parent.Util)

local SIZE = 8
local FILE = "texture.png"

local Texture = {
	Size = SIZE
}

local function shades(): {number}
	local list = {}
	local seed = 7

	for i = 1, SIZE * SIZE do
		seed = (seed * 75 + 74) % 65537
		local x = (i - 1) % SIZE
		list[i] = (if x % 2 == 1 then 3 else -3) + seed % 7 - 3
	end

	return list
end

local function channels(shade: number): (number, number, number)
	local base = Theme.Background

	return math.clamp(math.round(base.R * 255) + shade, 0, 255),
		math.clamp(math.round(base.G * 255) + shade, 0, 255),
		math.clamp(math.round(base.B * 255) + shade, 0, 255)
end

local function crc32(data: string): number
	local crc = 0xFFFFFFFF

	for i = 1, #data do
		crc = bit32.bxor(crc, string.byte(data, i))
		for _ = 1, 8 do
			if bit32.band(crc, 1) == 1 then
				crc = bit32.bxor(bit32.rshift(crc, 1), 0xEDB88320)
			else
				crc = bit32.rshift(crc, 1)
			end
		end
	end

	return bit32.bnot(crc)
end

local function adler32(data: string): number
	local a, b = 1, 0

	for i = 1, #data do
		a = (a + string.byte(data, i)) % 65521
		b = (b + a) % 65521
	end

	return b * 65536 + a
end

local function chunk(kind: string, data: string): string
	return string.pack(">I4", #data) .. kind .. data .. string.pack(">I4", crc32(kind .. data))
end

local function png(): string
	local list = shades()
	local rows = {}

	for y = 0, SIZE - 1 do
		local row = {"\0"}

		for x = 1, SIZE do
			local r, g, b = channels(list[y * SIZE + x])
			table.insert(row, string.char(r, g, b, 255))
		end

		table.insert(rows, table.concat(row))
	end

	local raw = table.concat(rows)
	local zlib = "\120\1\1" .. string.pack("<I2<I2", #raw, bit32.bxor(#raw, 0xFFFF)) .. raw .. string.pack(">I4", adler32(raw))

	return "\137PNG\r\n\26\n"
		.. chunk("IHDR", string.pack(">I4>I4", SIZE, SIZE) .. "\8\6\0\0\0")
		.. chunk("IDAT", zlib)
		.. chunk("IEND", "")
end

local function fromFile(library: any): string?
	if not (writefile and getcustomasset) then
		return nil
	end

	local folder = library.AssetFolder
	if isfolder and makefolder and not isfolder(folder) then
		makefolder(folder)
	end

	local path = folder .. "/" .. FILE
	writefile(path, png())

	return getcustomasset(path)
end

local function fromEditable(library: any): Content
	local image = AssetService:CreateEditableImage({
		Size = Vector2.new(SIZE, SIZE)
	})
	library._trove:Add(image, "Destroy")

	local pixels = buffer.create(SIZE * SIZE * 4)

	for i, shade in shades() do
		local r, g, b = channels(shade)
		local offset = (i - 1) * 4

		buffer.writeu8(pixels, offset, r)
		buffer.writeu8(pixels, offset + 1, g)
		buffer.writeu8(pixels, offset + 2, b)
		buffer.writeu8(pixels, offset + 3, 255)
	end

	image:WritePixelsBuffer(Vector2.zero, image.Size, pixels)

	return Content.fromObject(image)
end

local function load(library: any): {[string]: any} | false
	local ok, asset = pcall(fromFile, library)
	if ok and asset then
		return {
			Image = asset
		}
	end

	local made, content = pcall(fromEditable, library)
	if made then
		return {
			ImageContent = content
		}
	end

	return false
end

function Texture.label(library: any, props: {[string]: any}): ImageLabel?
	if library._texture == nil then
		library._texture = load(library)
	end

	local source = library._texture
	if not source then
		return nil
	end

	local merged = {
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(SIZE, SIZE),
		ResampleMode = Enum.ResamplerMode.Pixelated,
	}

	for key, value in source do
		merged[key] = value
	end

	for key, value in props do
		merged[key] = value
	end

	return Util.create("ImageLabel", merged)
end

return Texture
