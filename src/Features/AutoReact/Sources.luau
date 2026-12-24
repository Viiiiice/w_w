local Config = require("Config")
local Path = require("Util/Path")
local Names = require("Features/AnimationLogger/Names")
local GameMoves = require("Features/AutoReact/GameMoves")

local SWINGS = "Combat swings"
local COMPONENTS = "Components"
local NPCS = "NPC attacks"
local SKILLS = "Other skills"
local REST = "Everything else"

local RANK = {
	[SWINGS] = 5,
	[COMPONENTS] = 4,
	[NPCS] = 3,
	[SKILLS] = 2,
	[REST] = 1
}

local NPC_MOVEMENT = {
	"^Idle",
	"^Walk",
	"^Run",
	"^Rest",
	"^Stagger",
	"^Death"
}

local Sources = {
	GROUPS = { SWINGS, COMPONENTS, NPCS, SKILLS, REST },
	SWINGS = SWINGS,
	attacks = {},
	ready = false
}

local groups = {}
local families = {}
local parries = {}
local swings = {}
local breaks = {}

local function isNpcAttack(name)
	for _, pattern in NPC_MOVEMENT do
		if name:find(pattern) then
			return false
		end
	end

	return true
end

local function fullName(anim)
	return anim.Parent.Name .. " / " .. anim.Name
end

local function cantParry(anim)
	local list = Config.AutoReact.Unparryable

	return table.find(list, anim.Name) ~= nil
		or table.find(list, fullName(anim)) ~= nil
		or GameMoves.breaksParry(anim.Name)
end

local function put(anim, group, isParry)
	local ids = { Names.idOf(anim.AnimationId) }
	for _, value in anim:GetAttributes() do
		table.insert(ids, Names.idOf(value))
	end

	for _, id in ids do
		if not groups[id] or RANK[group] > RANK[groups[id]] then
			groups[id] = group
			families[id] = (group == SWINGS or group == NPCS) and anim.Parent.Name or nil
		end
		if isParry then
			parries[id] = true
		end
		if cantParry(anim) then
			breaks[id] = true
		elseif anim.Name:find("^Swing") then
			swings[id] = true
		end
	end
end

local function readFolder(root, name, classify)
	local folder = root:FindFirstChild(name)
	if not folder then
		return
	end

	for _, anim in folder:GetDescendants() do
		if anim:IsA("Animation") then
			local group, title, isParry = classify(anim)
			put(anim, group, isParry)

			local id = title and Names.idOf(anim.AnimationId)
			if id and not Sources.attacks[id] then
				Sources.attacks[id] = title
			end
		end
	end
end

function Sources.load()
	if Sources.ready then
		return true
	end

	local root = Path.find(Config.AutoReact.MoveAnimations)
	if not root or not root:FindFirstChild("Combat") then
		return false
	end

	readFolder(root, "Combat", function(anim)
		if anim.Name:find("Swing") then
			return SWINGS, fullName(anim)
		end

		return REST, nil, anim.Name:find("Parry") ~= nil
	end)
	readFolder(root, "StyleAnimOverrides", function(anim)
		return COMPONENTS, fullName(anim)
	end)
	readFolder(root, "Skills", function(anim)
		if GameMoves.isMove(anim.Name) then
			return COMPONENTS, anim.Name
		end

		return SKILLS
	end)
	readFolder(root, "NPCAnimPacks", function(anim)
		return isNpcAttack(anim.Name) and NPCS or REST
	end)

	Sources.ready = true

	return true
end

function Sources.groupOf(id)
	return Sources.ready and (groups[id] or REST) or nil
end

function Sources.familyOf(id)
	return families[id], groups[id]
end

function Sources.isAttack(id)
	return Sources.groupOf(id) ~= REST
end

function Sources.isParry(id)
	return parries[id] == true
end

-- a guard break, smash or other attack that goes through parries
function Sources.breaksParry(id)
	return breaks[id] == true
end

-- a normal swing, which can always be parried
function Sources.isSwing(id)
	return swings[id] == true
end

function Sources.allowed(id, picked)
	local group = Sources.groupOf(id)

	return group == nil or picked[group] == true
end

return Sources
