local Config = require("Config")
local Path = require("Util/Path")
local Signal = require("Packages/Signal")
local Names = require("Features/AnimationLogger/Names")

local GameMoves = {
	count = 0,
	animations = 0,
	forward = Config.AutoReact.GameHitboxForward,
	Changed = Signal.new()
}

local moves
local weapons
local byId = {}
local cache = {}

local function loadData(path)
	local module = Path.find(path)
	if not module or not module:IsA("ModuleScript") then
		return nil
	end

	local ok, data = pcall(require, module)

	return ok and type(data) == "table" and data or nil
end

local function isMove(name)
	local move = moves and moves[name]

	return type(move) == "table" and typeof(move.Hitbox) == "Vector3"
end

-- whether the game's own text for a move says it can't be parried
function GameMoves.breaksParry(name)
	local move = moves and moves[name]
	local text = type(move) == "table" and type(move.Description) == "string" and move.Description:lower() or ""

	return text:find(Config.AutoReact.BreaksParry, 1, true) ~= nil
end

local function weaponStats(weapon, name)
	local info = weapon and weapons and weapons[weapon]
	local stats = type(info) == "table" and info.BreathingStats
	if type(stats) ~= "table" then
		return 1, 0
	end

	local scale = tonumber(stats.HitboxSizeMultiplier) or 1
	if type(stats.GetHitboxSizeMultiplier) == "function" then
		local ok, value = pcall(stats.GetHitboxSizeMultiplier, { components = { name } })
		scale = ok and tonumber(value) or scale
	end

	local setbacks = stats.ComponentHitboxSetbackFractions
	local setback = type(setbacks) == "table" and tonumber(setbacks[name]) or 0

	return scale, setback
end

function GameMoves.load()
	table.clear(byId)
	table.clear(cache)
	GameMoves.count, GameMoves.animations = 0, 0

	moves = loadData(Config.AutoReact.MoveData)
	local weaponData = loadData(Config.AutoReact.WeaponData)
	weapons = weaponData and type(weaponData.List) == "table" and weaponData.List or nil

	local folder = Path.find(Config.AutoReact.MoveAnimations)
	if not moves or not folder then
		GameMoves.Changed:Fire()

		return false
	end

	local overrides = folder:FindFirstChild("StyleAnimOverrides")
	local found = {}
	for _, anim in folder:GetDescendants() do
		if anim:IsA("Animation") and isMove(anim.Name) then
			local weapon = overrides and anim:IsDescendantOf(overrides) and anim.Parent.Name or nil
			local values = { anim.AnimationId }
			for _, value in anim:GetAttributes() do
				table.insert(values, value)
			end

			for _, value in values do
				local id = Names.idOf(value)
				if id and (not byId[id] or weapon) then
					byId[id] = {
						name = anim.Name,
						weapon = weapon
					}
				end
			end

			found[anim.Name] = true
		end
	end

	for _ in byId do
		GameMoves.animations += 1
	end
	for _ in found do
		GameMoves.count += 1
	end
	GameMoves.Changed:Fire()

	return GameMoves.count > 0
end

function GameMoves.setForward(value)
	GameMoves.forward = value
	table.clear(cache)
	GameMoves.Changed:Fire()
end

function GameMoves.reaction(id)
	local r = cache[id]
	if r then
		return r
	end

	local entry = byId[id]
	if not entry then
		return nil
	end

	local move = moves[entry.name]
	local scale, setback = weaponStats(entry.weapon, entry.name)
	local size = math.max(move.Hitbox.X, move.Hitbox.Y, move.Hitbox.Z) * scale
	local t = tonumber(move.Windup) or 0.3
	local back = size * math.max(0, GameMoves.forward - setback)
	local unparryable = GameMoves.breaksParry(entry.name)
	r = {
		name = entry.weapon and (entry.weapon .. " / " .. entry.name) or entry.name,
		game = true,
		realTime = true,
		breaksParry = unparryable,
		markers = {
			{ t = t, action = unparryable and "Dash" or "Parry" }
		},
		hits = {
			{
				t = t,
				shape = "Ball",
				size = { size, size, size },
				offset = { 0, 0, back > 0 and -back or 0 }
			}
		}
	}
	cache[id] = r

	return r
end

GameMoves.isMove = isMove

return GameMoves
