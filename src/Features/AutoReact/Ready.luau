-- Whether the game would start a parry for you right now. It ignores the key while you're mid
-- swing, using a skill, or for about a second after a parry that met nothing
local Ready = {}

local SWING_TIME = 0.4
local COOLDOWN = 0.97
-- a parry that stops something is over sooner than this, and has no cooldown
local WORKED = 0.3

local BUSY = {
	{ "UsingSkill", "skill" },
	{ "Blocking", "cooldown" },
	{ "Disabled", "disabled" },
	{ "PauseCharacter", "disabled" },
}

-- a dash is refused in these, but a parry still starts while you're stunned
local NO_DASH = {
	{ "Stun", "stun" },
	{ "UsingSkill", "skill" },
	{ "isDashing", "disabled" },
	{ "Disabled", "disabled" },
	{ "PauseCharacter", "disabled" },
}

local blockedAt = 0
local readyAt = 0
local swing
local swingAt = 0

function Ready.watch(trove, character)
	readyAt = 0
	swing = nil

	trove:Connect(character.ChildAdded, function(child)
		if child.Name == "Blocking" then
			blockedAt = os.clock()
			readyAt = blockedAt + COOLDOWN
		end
	end)
	trove:Connect(character.ChildRemoved, function(child)
		if child.Name == "Blocking" and os.clock() - blockedAt < WORKED then
			readyAt = 0
		end
	end)
end

function Ready.swung(track)
	swing = track
	swingAt = os.clock()
end

local function stateIn(character, states)
	for _, state in states do
		if character:FindFirstChild(state[1]) then
			return state[2]
		end
	end

	return nil
end

-- what is stopping a dash, or nil when nothing is
function Ready.noDash(character)
	return stateIn(character, NO_DASH)
end

-- seconds until you can parry again after one that met nothing, or nil. While the last parry is
-- still up it could yet stop something, so that doesn't count
function Ready.cooldown(character, now)
	if now >= readyAt or character:FindFirstChild("Parry") then
		return nil
	end

	return readyAt - now
end

-- what is stopping a parry, or nil when nothing is
function Ready.busy(character, now)
	local state = stateIn(character, BUSY)
	if state then
		return state
	end
	if swing and swing.IsPlaying and now < swingAt + SWING_TIME then
		return "swinging"
	end

	return now < readyAt and "cooldown" or nil
end

return Ready
