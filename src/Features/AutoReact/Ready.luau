-- Whether the game would start a parry for you right now. It ignores the key while you're mid
-- swing, using a skill, or for about a second after a parry that met nothing
local Ready = {}

-- only used when the game's own "attacking" state can't be found
local SWING_TIME = 0.4
-- a swing's attack state lasts about this long unless it's feinted or cut short
local ATTACK_TIME = 0.65
local LONGEST_SWING = 1
-- a feint counts for about this long once the game opens it, 0.19 s into a katana swing
local FEINT_OPEN = 0.16
local FEINT_DELAY = 0.19
-- how long a parry that met nothing keeps you blocking. The Unrelenting perk makes it about 0.78 s,
-- so it's measured on your own. One that's cut short or held down says nothing about it
local MISS_TIME = 0.9
local MISS_SHORTEST = 0.65
local MISS_LONGEST = 1
-- the game takes the next parry this long after that
local RECOVERY = 0.19
-- a parry that stops something is over sooner than this, and has no cooldown
local WORKED = 0.3

local BUSY = {
	{ "UsingSkill", "skill" },
	{ "Blocking", "cooldown" },
	{ "Disabled", "disabled" },
	{ "PauseCharacter", "disabled" },
}

-- a dash is refused in these. A parry still starts while you're stunned
local NO_DASH = {
	{ "Stun", "stun" },
	{ "UsingSkill", "skill" },
	{ "isDashing", "disabled" },
	{ "Disabled", "disabled" },
	{ "PauseCharacter", "disabled" },
}

-- the attacking state has a scrambled name that changes every server, so it's told apart from these
local OTHER_STATES = {
	Blocking = true,
	Running = true,
	ClientRunning = true,
	M1 = true,
	S = true,
}

-- your last three, as lag can stretch or shorten one
local misses = {}
local blockedAt = 0
local readyAt = 0
local swing
local swingAt = 0
local attacking
local feintAt
local feintDelay = FEINT_DELAY

local function missTime()
	local sorted = table.clone(misses)
	table.sort(sorted)

	return sorted[math.ceil(#sorted / 2)] or MISS_TIME
end

function Ready.watch(trove, character)
	readyAt = 0
	swing, attacking, feintAt = nil, nil, nil

	trove:Connect(character.ChildAdded, function(child)
		if child.Name == "Blocking" then
			blockedAt = os.clock()
			readyAt = blockedAt + missTime() + RECOVERY
		elseif child.Name == "feintTrigger" then
			feintAt = os.clock()
			-- slower weapons open it later
			if swing and swing.IsPlaying then
				feintDelay = feintAt - swingAt
			end
		end
	end)
	trove:Connect(character.ChildRemoved, function(child)
		if child.Name == "Blocking" then
			local now = os.clock()
			local lasted = now - blockedAt
			if lasted < WORKED then
				readyAt = 0
			elseif lasted > MISS_SHORTEST and lasted < MISS_LONGEST then
				table.insert(misses, lasted)
				if #misses > 3 then
					table.remove(misses, 1)
				end
				readyAt = now + RECOVERY
			end
		elseif child.Name == "feintTrigger" then
			feintAt = nil
		end
	end)
end

local function attackState(character)
	local states = character and character:FindFirstChild("States")
	for _, state in states and states:GetChildren() or {} do
		if state:IsA("BoolValue") and state.Value and not OTHER_STATES[state.Name] then
			return state
		end
	end

	return nil
end

function Ready.swung(track, character)
	swing = track
	swingAt = os.clock()
	attacking = attackState(character)
end

-- seconds until your own swing lets you parry, or 0
function Ready.swingLeft(now)
	if not swing or now > swingAt + LONGEST_SWING then
		return 0
	elseif attacking then
		return attacking.Value and math.max(swingAt + ATTACK_TIME - now, 0.01) or 0
	end

	return swing.IsPlaying and math.max(swingAt + SWING_TIME - now, 0) or 0
end

-- seconds until a feint pressed now would end your swing, or nil if it wouldn't. One pressed
-- before the game allows it counts as soon as it does, if the button is still down
function Ready.feintIn(character, now, ping)
	if Ready.swingLeft(now) == 0 or character:FindFirstChild("FeintCD") then
		return nil
	elseif feintAt then
		return now - feintAt + ping <= FEINT_OPEN and ping or nil
	end

	local wait = swingAt + feintDelay - now

	return wait > 0 and wait + ping or nil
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
	if Ready.swingLeft(now) > 0 then
		return "swinging"
	end

	return now < readyAt and "cooldown" or nil
end

return Ready
