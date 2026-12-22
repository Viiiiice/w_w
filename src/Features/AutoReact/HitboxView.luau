local Services = require("Util/Services")
local Config = require("Config")
local Trove = require("Packages/Trove")
local Reactions = require("Features/AutoReact/Reactions")

local RunService = Services.RunService
local LocalPlayer = Services.Players.LocalPlayer

local HitboxView = {
	SHAPES = { "Box", "Ball" },
	enabled = false,
	mine = true,
	onTop = false,
	shape = "Box",
	range = Config.AutoReact.HitboxViewRange,
	transparency = Config.AutoReact.HitboxViewTransparency,
	colors = {
		inside = Color3.fromRGB(255, 70, 70),
		outside = Color3.fromRGB(110, 180, 255),
		mine = Color3.fromRGB(90, 230, 120)
	}
}

local SHOW_BEFORE = 0.6
local SHOW_AFTER = 0.2
local ACTIVE_BEFORE = 0.05
local WINDUP_FADE = 0.55
local MAX_TIME = 5
local MAX_ACTIVE = 32
local CIRCLE_POINTS = 32

local folder
local pool = {}
local active = {}
local trove = Trove.new()

local function rootOf(model)
	return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
end

local function getFolder()
	if not folder or not folder.Parent then
		folder = Instance.new("Folder")
		folder.Name = "w_wHitboxes"
		folder.Parent = gethui and gethui() or Services.CoreGui
	end

	return folder
end

local function adorn(class)
	local adornment = Instance.new(class)
	adornment.Adornee = workspace.Terrain
	adornment.Parent = getFolder()

	return adornment
end

local function addBoxLines(wire)
	local corners = {}
	for _, x in { -0.5, 0.5 } do
		for _, y in { -0.5, 0.5 } do
			for _, z in { -0.5, 0.5 } do
				table.insert(corners, Vector3.new(x, y, z))
			end
		end
	end

	for i, a in corners do
		for j = i + 1, #corners do
			if (a - corners[j]).Magnitude < 1.01 then
				wire:AddLine(a, corners[j])
			end
		end
	end
end

local function addBallLines(wire)
	local flat, front, side = {}, {}, {}
	for i = 1, CIRCLE_POINTS do
		local angle = i / CIRCLE_POINTS * math.pi * 2
		local a, b = math.cos(angle) / 2, math.sin(angle) / 2
		flat[i] = Vector3.new(a, 0, b)
		front[i] = Vector3.new(a, b, 0)
		side[i] = Vector3.new(0, a, b)
	end

	wire:AddPath(flat, true)
	wire:AddPath(front, true)
	wire:AddPath(side, true)
end

local function makeDrawing(shape)
	return {
		shape = shape,
		fill = adorn(shape == "Ball" and "SphereHandleAdornment" or "BoxHandleAdornment"),
		wire = adorn("WireframeHandleAdornment")
	}
end

local function paint(drawing, color)
	if drawing.color == color then
		return
	end

	drawing.color = color
	drawing.fill.Color3 = color
	drawing.wire:Clear()
	drawing.wire.Color3 = color
	if drawing.shape == "Ball" then
		addBallLines(drawing.wire)
	else
		addBoxLines(drawing.wire)
	end
end

local function takeDrawing(entry)
	local shape = entry.hit.shape == "Ball" and HitboxView.shape or "Box"
	local drawing
	for i, spare in pool do
		if spare.shape == shape then
			drawing = table.remove(pool, i)
			break
		end
	end
	drawing = drawing or makeDrawing(shape)

	local size = entry.hit.size
	if shape == "Ball" then
		drawing.fill.Radius = size[1] / 2
	else
		drawing.fill.Size = Vector3.new(size[1], size[2], size[3])
	end
	drawing.wire.Scale = Vector3.new(size[1], size[2], size[3])

	for _, adornment in { drawing.fill, drawing.wire } do
		adornment.AlwaysOnTop = HitboxView.onTop
		adornment.Visible = true
	end
	entry.drawing = drawing

	return drawing
end

local function dropDrawing(entry)
	local drawing = entry.drawing
	if drawing then
		drawing.fill.Visible = false
		drawing.wire.Visible = false
		table.insert(pool, drawing)
		entry.drawing = nil
	end
end

local function positionOf(entry, now)
	if now >= entry.expires or not entry.track.IsPlaying then
		return nil
	end

	local position = entry.started and now - entry.started or entry.track.TimePosition

	return position <= entry.hit.t + SHOW_AFTER and position or nil
end

local function colorOf(entry, cf, mine)
	local colors = HitboxView.colors
	if entry.mine then
		return colors.mine
	end

	return mine and Reactions.inside(cf, entry.hit, mine.Position, entry.padding) and colors.inside or colors.outside
end

local function draw(entry, root, position, mine)
	local drawing = entry.drawing or takeDrawing(entry)
	local cf = Reactions.hitCFrame(root, entry.hit)
	local transparency = HitboxView.transparency
	if position < entry.hit.t - ACTIVE_BEFORE then
		transparency += (1 - transparency) * WINDUP_FADE
	end

	paint(drawing, colorOf(entry, cf, mine))
	drawing.fill.CFrame = cf
	drawing.fill.Transparency = transparency
	drawing.wire.CFrame = cf
end

local function step()
	local now = os.clock()
	local mine = rootOf(LocalPlayer.Character)

	for i = #active, 1, -1 do
		local entry = active[i]
		local root = rootOf(entry.model)
		local position = root and positionOf(entry, now)

		if not position then
			table.remove(active, i)
			dropDrawing(entry)
		elseif position < entry.hit.t - SHOW_BEFORE then
			dropDrawing(entry)
		else
			draw(entry, root, position, mine)
		end
	end

	if #active == 0 then
		trove:Set("step", nil)
	end
end

local function add(entry)
	if #active >= MAX_ACTIVE then
		return
	end

	table.insert(active, entry)
	if not trove:Get("step") then
		trove:Set("step", RunService.RenderStepped:Connect(step))
	end
end

function HitboxView.follow(model, track, r, padding, elapsed, mine)
	local now = os.clock()
	for _, hit in r.hits do
		add({
			model = model,
			track = track,
			hit = hit,
			mine = mine,
			started = elapsed and now - elapsed,
			expires = now + MAX_TIME,
			padding = padding or 0
		})
	end
end

function HitboxView.redraw()
	for _, entry in active do
		dropDrawing(entry)
	end
end

function HitboxView.clear()
	table.clear(active)
	table.clear(pool)
	trove:Clean()
	if folder then
		folder:Destroy()
		folder = nil
	end
end

return HitboxView
