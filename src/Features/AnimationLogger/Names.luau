local Services = require("Util/Services")
local Signal = require("Packages/Signal")

local ReplicatedStorage = Services.ReplicatedStorage

local Names = {
	map = {},
	ready = false,
	Updated = Signal.new(),
}

local shorts = {}

local GENERIC = {
	[""] = true,
	Animation = true,
	Animations = true,
	Anims = true,
	Assets = true,
	AnimationRequests = true,
	ReplicatedStorage = true,
}

local function idOf(value)
	if type(value) ~= "string" then
		return nil
	end

	return value:match("rbxassetid://(%d+)") or value:match("[?&]id=(%d+)") or value:match("^(%d%d%d%d%d+)$")
end

local function folderName(inst)
	local parent = inst.Parent
	if
		not parent
		or parent.Parent == game
		or GENERIC[parent.Name]
		or parent:IsA("Humanoid")
		or parent:IsA("AnimationController")
	then
		return nil
	end

	return parent.Name
end

local function put(id, full, short)
	if not id then
		return false
	end

	local old = Names.map[id]
	if not old then
		Names.map[id] = full
		shorts[id] = short

		return true
	end

	if old ~= full and old ~= short and shorts[id] == short then
		Names.map[id] = short

		return true
	end

	return false
end

function Names.add(inst)
	local folder = folderName(inst)
	local short = not GENERIC[inst.Name] and inst.Name or folder
	if not short then
		return false
	end

	local full = folder and short ~= folder and (folder .. " / " .. short) or short
	local added = put(idOf(inst.AnimationId), full, short)
	for _, value in inst:GetAttributes() do
		added = put(idOf(value), full, short) or added
	end

	return added
end

Names.idOf = idOf

function Names.get(id)
	return Names.map[id]
end

function Names.start(trove)
	trove:Connect(ReplicatedStorage.DescendantAdded, function(inst)
		if inst:IsA("Animation") and Names.add(inst) and Names.ready then
			Names.Updated:Fire()
		end
	end)

	trove:Spawn(function()
		for i, inst in ipairs(ReplicatedStorage:GetDescendants()) do
			if inst:IsA("Animation") then
				Names.add(inst)
			end

			if i % 4000 == 0 then
				task.wait()
			end
		end

		Names.ready = true
		Names.Updated:Fire()
	end)
end

return Names
