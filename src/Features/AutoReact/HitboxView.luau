local Services = require("Util/Services")
local Config = require("Config")
local Trove = require("Packages/Trove")
local Reactions = require("Features/AutoReact/Reactions")

local RunService = Services.RunService
local LocalPlayer = Services.Players.LocalPlayer

local HitboxView = {
	enabled = false,
	range = Config.AutoReact.HitboxViewRange,
	transparency = 0.3,
	colors = {
		inside = Color3.fromRGB(255, 70, 70),
		outside = Color3.fromRGB(110, 180, 255),
		mine = Color3.fromRGB(80, 220, 120)
	}
}

local SHOW_BEFORE = 0.6
local SHOW_AFTER = 0.15
local MAX_TIME = 5
local MAX_ACTIVE = 32

local folder
local pool = {}
local active = {}
local trove = Trove.new()

local function rootOf(model)
	return model and (model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart)
end

local function takeBox(entry)
	local box = table.remove(pool)
	if not box or not box.Parent then
		if not folder or not folder.Parent then
			folder = Instance.new("Folder")
			folder.Name = "w_wHitboxes"
			folder.Parent = workspace.CurrentCamera
		end

		box = Instance.new("Part")
		box.Anchored = true
		box.CanCollide = false
		box.CanQuery = false
		box.CanTouch = false
		box.CastShadow = false
		box.Material = Enum.Material.ForceField
		box.Parent = folder
	end

	local size = entry.hit.size
	box.Shape = entry.hit.shape == "Ball" and Enum.PartType.Ball or Enum.PartType.Block
	box.Size = Vector3.new(size[1], size[2], size[3])
	box.Transparency = HitboxView.transparency
	entry.box = box

	return box
end

local function dropBox(entry)
	local box = entry.box
	if box then
		box.CFrame = CFrame.new(0, -10000, 0)
		table.insert(pool, box)
		entry.box = nil
	end
end

local function status(entry, now)
	if now >= entry.expires then
		return "done"
	end

	local track = entry.track
	if not track then
		return "show"
	end

	if not track.IsPlaying then
		return "done"
	end

	local position = entry.started and now - entry.started or track.TimePosition
	if position > entry.to then
		return "done"
	end

	return position >= entry.from and "show" or "wait"
end

local function step()
	local now = os.clock()
	local mine = rootOf(LocalPlayer.Character)
	local colors = HitboxView.colors

	for i = #active, 1, -1 do
		local entry = active[i]
		local root = rootOf(entry.model)
		local current = root and status(entry, now) or "done"

		if current == "done" then
			table.remove(active, i)
			dropBox(entry)
		elseif current == "wait" then
			dropBox(entry)
		else
			local box = entry.box or takeBox(entry)
			local cf = Reactions.hitCFrame(root, entry.hit)
			box.CFrame = cf

			local color = entry.color
			if not color then
				local inside = mine and Reactions.inside(cf, entry.hit, mine.Position, entry.padding)
				color = inside and colors.inside or colors.outside
			end
			if box.Color ~= color then
				box.Color = color
			end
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
		trove:Set("step", RunService.Heartbeat:Connect(step))
	end
end

function HitboxView.follow(model, track, r, padding, elapsed)
	if not HitboxView.enabled then
		return
	end

	local now = os.clock()
	for _, hit in r.hits do
		add({
			model = model,
			track = track,
			hit = hit,
			from = hit.t - SHOW_BEFORE,
			to = hit.t + SHOW_AFTER,
			started = elapsed and now - elapsed,
			expires = now + MAX_TIME,
			padding = padding or 0
		})
	end
end

function HitboxView.show(model, hit, duration, padding, mine)
	if not HitboxView.enabled then
		return
	end

	add({
		model = model,
		hit = hit,
		expires = os.clock() + duration,
		padding = padding or 0,
		color = mine and HitboxView.colors.mine or nil
	})
	step()
end

function HitboxView.setTransparency(value)
	HitboxView.transparency = value
	for _, entry in active do
		if entry.box then
			entry.box.Transparency = value
		end
	end
end

function HitboxView.clear()
	for i = #active, 1, -1 do
		dropBox(table.remove(active, i))
	end

	trove:Clean()
	if folder then
		folder:Destroy()
		folder = nil
	end

	table.clear(pool)
end

return HitboxView
